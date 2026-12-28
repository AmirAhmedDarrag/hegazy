import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:material_ui/material_ui.dart';

import 'license_page.dart';
import 'licensing/licensing.dart';
import 'user_form.dart';

/// For an admin who forgot how to sign in: a request for the program's owner,
/// then the answer, then a new username and password. Nothing else changes.
class ResetForm extends StatefulWidget {
  const ResetForm({
    super.key,
    required this.licensing,
    required this.users,
    required this.onDone,
  });

  final Licensing licensing;
  final UserBook users;
  final ValueChanged<SignedInUser> onDone;

  @override
  State<ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<ResetForm> {
  final _answer = TextEditingController();
  String? _error, _username;
  var _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_answer.text.trim().isEmpty) {
      return setState(() => _error = 'الصق كود الرجوع الأول.');
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error, username;
    try {
      await widget.licensing.checkReset(_answer.text);
      username = await widget.users.adminUsername();
    } on LicenseException catch (e) {
      error = switch (e.problem) {
        LicenseProblem.malformed =>
          'الكود ناقص أو مش كود رجوع. انسخه كله تاني.',
        LicenseProblem.otherComputer =>
          'الكود ده لطلب تاني أو اتستعمل قبل كده. ابعت الطلب اللي فوق.',
        final other => wordsForLicense(other),
      };
    } catch (e) {
      debugPrint('The answer was not checked: $e');
      error = 'حصلت مشكلة. جرّب تاني.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _username = username;
    });
  }

  Future<void> _save(String username, String _, String password) async {
    final admin = await widget.users.resetAdmin(
      username: username,
      password: password,
    );
    try {
      await widget.licensing.resetUsed();
    } catch (e) {
      debugPrint('The request was not renewed: $e');
    }
    if (mounted) widget.onDone(admin);
  }

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    if (_username case final username?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const Text(
            'ده اسم المستخدم بتاع الأدمن. سيبه أو غيّره، واكتب كلمة سر جديدة.',
          ),
          UserForm(
            action: 'احفظ وادخل',
            asksName: false,
            username: username,
            onSubmit: _save,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const Text(
          'ده لحساب الأدمن. لو انت مستخدم تاني، الأدمن يغيّر لك كلمة السر من '
          'الإعدادات. بيانات المحل ما بتتغيرش.',
        ),
        Text('1. ابعت الطلب ده لصاحب البرنامج', style: type.titleMedium),
        CodeBox(
          read: widget.licensing.resetRequest,
          copied: 'الطلب اتنسخ',
          textKey: const ValueKey('reset-request'),
        ),
        Text('2. الصق الكود اللي يوصلك', style: type.titleMedium),
        TextField(
          controller: _answer,
          minLines: 2,
          maxLines: 4,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: 'كود الرجوع',
            errorText: _error,
            errorMaxLines: 3,
            alignLabelWithHint: true,
          ),
        ),
        FilledButton(
          onPressed: _busy ? null : _check,
          child: const Text('كمّل'),
        ),
      ],
    );
  }
}
