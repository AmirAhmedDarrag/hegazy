import 'dart:async';
import 'dart:io';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_link/server.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'src/backup_page.dart';
import 'src/drive_page.dart';
import 'src/gate.dart';
import 'src/license_page.dart';
import 'src/licensing/computer.dart';
import 'src/licensing/licensing.dart';
import 'src/phone_host.dart';
import 'src/shop_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = await getApplicationSupportDirectory();
  final file = File(p.join(folder.path, 'fonkhana.db'));
  final db = FonkhanaDatabase.open(file);
  final licensing = Licensing(
    places: await keptPlaces(folder),
    keys: trustedKeys(),
    fingerprint: computerFingerprint,
    lastRecorded: () => ReportBook.lastRecorded(db),
    resetPlace: filePlace(File(p.join(folder.path, 'reset.dat'))),
  );
  await licensing.check();
  runApp(
    FonkhanaApp(db: db, users: UserBook(db), file: file, licensing: licensing),
  );
}

class FonkhanaApp extends StatefulWidget {
  const FonkhanaApp({
    super.key,
    required this.db,
    required this.users,
    this.file,
    this.licensing,
    this.google = googleClient,
  });

  final FonkhanaDatabase db;
  final UserBook users;

  /// Where [db] is kept. Null for one in memory, which has nothing to copy.
  final File? file;

  /// Null opens the program without a licence, for the tests of its sections.
  final Licensing? licensing;

  /// The program as Google knows it.
  final DriveClient google;

  @override
  State<FonkhanaApp> createState() => _FonkhanaAppState();
}

class _FonkhanaAppState extends State<FonkhanaApp> {
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late var _db = widget.db;
  late var _users = widget.users;
  late var _backups = _booksOf(_db);
  Timer? _hourly, _licenseTimer;
  final _shop = ValueNotifier(const ShopSettings());
  StreamSubscription<ShopSettings>? _shopChanges;
  late var _open = widget.licensing?.status.isOpen ?? true;
  var _restoring = false;
  late final PhoneHost? _phones = switch (widget.file) {
    null => null,
    final file => PhoneHost(
      File(p.join(file.parent.path, 'phones.json')),
      isOpen: () => widget.licensing?.status.isOpen ?? true,
      remote: () => _drive?.remote,
      onSend: () => unawaited(_drive?.sendNow()),
    ),
  };
  late final DriveKeeper? _drive = switch (widget.file) {
    null => null,
    final file => DriveKeeper(
      File(p.join(file.parent.path, 'drive.json')),
      client: widget.google,
      onRemote: () => _phones?.remoteChanged(),
    ),
  };

  Backups? _booksOf(FonkhanaDatabase db) => switch (widget.file) {
    null => null,
    final file => Backups(BackupBook(db, file), _restore),
  };

  @override
  void initState() {
    super.initState();
    _followShop();
    widget.licensing?.addListener(_licenseChanged);
    if (widget.licensing case final licensing?) {
      _licenseTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => licensing.check(),
      );
    }
    if (widget.file == null) return;
    unawaited(_phones?.start(_db, _users));
    _startDrive();
    _keepToday();
    _hourly = Timer.periodic(const Duration(hours: 1), (_) => _keepToday());
  }

  @override
  void dispose() {
    _hourly?.cancel();
    _licenseTimer?.cancel();
    _shopChanges?.cancel();
    _shop.dispose();
    widget.licensing?.removeListener(_licenseChanged);
    final db = _db;
    final phones = _phones;
    final drive = _drive;
    unawaited(() async {
      await drive?.close();
      await phones?.stop();
      // What a restore opened is this widget's to close.
      if (!identical(db, widget.db)) await db.close();
    }());
    phones?.dispose();
    super.dispose();
  }

  void _startDrive() {
    if (_backups case final backups?) {
      unawaited(_drive?.start(backups.book, PhoneBook(_db)));
    }
  }

  void _followShop() => _shopChanges = ShopBook(_db).watch().listen(
    (settings) => _shop.value = settings,
    onError: (Object e) => debugPrint('The shop settings were not read: $e'),
  );

  void _licenseChanged() {
    final open = widget.licensing!.status.isOpen;
    // Nothing left open over a program that has shut.
    if (_open && !open) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
    }
    _phones?.licenseChanged();
    setState(() => _open = open);
  }

  /// The settings show when the last copy was made, so a failure is seen there.
  Future<void> _keepToday() async {
    if (_restoring) return;
    try {
      await _backups?.book.keepToday();
    } catch (error) {
      debugPrint('The daily copy failed: $error');
    }
  }

  /// The screens close first: they follow the database that is replaced.
  Future<void> _restore(CheckedBackup backup, String? by) async {
    final book = _backups!.book;
    setState(() => _restoring = true);
    await _shopChanges?.cancel();
    await _drive?.stop();
    await _phones?.stop();
    await WidgetsBinding.instance.endOfFrame;
    var restored = false;
    try {
      final result = await book.restore(backup, by: by);
      restored = result.restored;
      _db = result.db;
      _users = UserBook(_db);
      _backups = _booksOf(_db);
    } catch (error) {
      debugPrint('The restore failed: $error');
    }
    if (!mounted) return;
    unawaited(_phones?.start(_db, _users));
    _startDrive();
    _followShop();
    setState(() => _restoring = false);
    _messenger.currentState?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        content: Text(
          restored
              ? 'النسخة رجعت. ادخل بمستخدم وكلمة سر من اللي فيها.'
              : 'النسخة ما رجعتش، وبياناتك زي ما كانت.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _shop,
    builder: (context, shop, _) => _app(ShopColor.of(shop.color)),
  );

  Widget _app(ShopColor color) => MaterialApp(
    title: 'فون خانة',
    debugShowCheckedModeBanner: false,
    navigatorKey: _navigator,
    scaffoldMessengerKey: _messenger,
    builder: (context, child) => ShopScope(
      notifier: _shop,
      child: LicenseScope(notifier: widget.licensing, child: child!),
    ),
    theme: fonkhanaTheme(color),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: _restoring
        ? const Scaffold(body: Center(child: Text('بنرجّع النسخة…')))
        : !_open
        ? ActivationPage(licensing: widget.licensing!)
        : Gate(
            key: ObjectKey(_db),
            db: _db,
            users: _users,
            backups: _backups,
            host: _phones,
            drive: _drive,
          ),
  );
}
