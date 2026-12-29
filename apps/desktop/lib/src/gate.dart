import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'backup_page.dart';
import 'license_page.dart';

import 'package:fonkhana_link/server.dart';

import 'phone_host.dart';
import 'reset_form.dart';
import 'shell.dart';
import 'shop_look.dart';
import 'user_form.dart';

/// Nothing of the program shows until someone has signed in.
class Gate extends StatefulWidget {
  const Gate({
    super.key,
    required this.db,
    required this.users,
    this.backups,
    this.host,
    this.drive,
  });

  final FonkhanaDatabase db;
  final UserBook users;
  final Backups? backups;
  final PhoneHost? host;
  final DriveKeeper? drive;

  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  late final Future<bool> _needsAdmin = widget.users.needsAdmin();
  SignedInUser? _user;
  Stream<SignedInUser?>? _changes;

  void _enter(SignedInUser user) => setState(() {
    _user = user;
    _changes = widget.users.watch(user.id);
  });

  void _leave() => setState(() {
    _user = null;
    _changes = null;
  });

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user != null && _settingUp) {
      return ShopSetup(
        shop: ShopBook(widget.db),
        admin: user,
        onDone: () => setState(() => _settingUp = false),
      );
    }
    if (user != null) {
      return StreamBuilder(
        key: ValueKey(user.id),
        stream: _changes,
        initialData: user,
        builder: (context, now) => switch (now.data) {
          final user? => Shell(
            user: user,
            db: widget.db,
            users: widget.users,
            backups: widget.backups,
            host: widget.host,
            drive: widget.drive,
            onSignOut: _leave,
          ),
          // Stopped by the admin while signed in.
          null => _Welcome(
            title: 'الحساب ده موقوف',
            child: FilledButton(
              onPressed: _leave,
              child: const Text('دخول بحساب تاني'),
            ),
          ),
        },
      );
    }
    return FutureBuilder(
      future: _needsAdmin,
      builder: (context, isNew) {
        if (isNew.hasError) {
          return const _Welcome(
            title: 'ملف البيانات ما اتفتحش',
            child: Text('اقفل البرنامج وافتحه تاني.'),
          );
        }
        if (!isNew.hasData) return const Scaffold();
        // Someone who signs out goes to signing in, also on the first day.
        if (isNew.requireData && !_made) {
          return _Welcome(
            title: 'أول مرة: اعمل حساب الأدمن',
            // A new computer in place of a broken one.
            below: switch (widget.backups) {
              null => null,
              final backups => RestoreButton(
                backups: backups,
                drive: widget.drive,
              ),
            },
            child: UserForm(
              action: 'ابدأ',
              onSubmit: (username, name, password) async {
                final admin = await widget.users.createAdmin(
                  username: username,
                  name: name,
                  password: password,
                );
                _made = _settingUp = true;
                _enter(admin);
              },
            ),
          );
        }
        final licensing = LicenseScope.of(context);
        if (_forgot && licensing != null) {
          return _Welcome(
            title: 'نسيت بيانات الدخول',
            below: TextButton(
              onPressed: () => setState(() => _forgot = false),
              child: const Text('رجوع لتسجيل الدخول'),
            ),
            child: ResetForm(
              licensing: licensing,
              users: widget.users,
              onDone: (admin) {
                _forgot = false;
                _enter(admin);
              },
            ),
          );
        }
        return _Welcome(
          title: 'تسجيل الدخول',
          below: licensing == null
              ? null
              : TextButton(
                  onPressed: () => setState(() => _forgot = true),
                  child: const Text('نسيت اسم المستخدم أو كلمة السر؟'),
                ),
          child: UserForm(
            action: 'دخول',
            asksName: false,
            onSubmit: (username, _, password) async =>
                _enter(await widget.users.signIn(username, password)),
          ),
        );
      },
    );
  }

  var _forgot = false;

  /// The admin was just made, and says what the shop is called.
  var _settingUp = false;

  /// The admin was made since the program opened.
  var _made = false;
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.title, required this.child, this.below});

  final String title;
  final Widget child;
  final Widget? below;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          key: ValueKey(title),
          width: 420,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: HColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: HColors.rule),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: FonkhanaMark(
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              child,
              if (below case final below?) ...[
                const SizedBox(height: 12),
                below,
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
