import 'dart:async';
import 'dart:io';

import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'src/backup_page.dart';
import 'src/gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = await getApplicationSupportDirectory();
  final file = File(p.join(folder.path, 'hegazy.db'));
  final db = HegazyDatabase.open(file);
  runApp(HegazyApp(db: db, users: UserBook(db), file: file));
}

class HegazyApp extends StatefulWidget {
  const HegazyApp({
    super.key,
    required this.db,
    required this.users,
    this.file,
  });

  final HegazyDatabase db;
  final UserBook users;

  /// Where [db] is kept. Null for one in memory, which has nothing to copy.
  final File? file;

  @override
  State<HegazyApp> createState() => _HegazyAppState();
}

class _HegazyAppState extends State<HegazyApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late var _db = widget.db;
  late var _users = widget.users;
  late var _backups = _booksOf(_db);
  Timer? _hourly;
  var _restoring = false;

  Backups? _booksOf(HegazyDatabase db) => switch (widget.file) {
    null => null,
    final file => Backups(BackupBook(db, file), _restore),
  };

  @override
  void initState() {
    super.initState();
    if (widget.file == null) return;
    _keepToday();
    _hourly = Timer.periodic(const Duration(hours: 1), (_) => _keepToday());
  }

  @override
  void dispose() {
    _hourly?.cancel();
    super.dispose();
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
  Widget build(BuildContext context) => MaterialApp(
    title: 'حجازي',
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: _messenger,
    theme: hegazyTheme(),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: _restoring
        ? const Scaffold(body: Center(child: Text('بنرجّع النسخة…')))
        : Gate(key: ObjectKey(_db), db: _db, users: _users, backups: _backups),
  );
}
