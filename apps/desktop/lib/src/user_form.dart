import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'words.dart';

/// The fields of a user: for signing in, for the first admin, for a new user
/// and for a new password.
class UserForm extends StatefulWidget {
  const UserForm({
    super.key,
    required this.action,
    required this.onSubmit,
    this.asksName = true,
    this.asksUsername = true,
    this.username = '',
  });

  final String action;
  final bool asksName, asksUsername;

  /// Already typed when the form opens.
  final String username;

  /// What it throws is told under the fields.
  final Future<void> Function(String username, String name, String password)
  onSubmit;

  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _name = TextEditingController();
  late final _username = TextEditingController(text: widget.username);
  final _password = TextEditingController();
  var _hidden = true, _busy = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.onSubmit(_username.text, _name.text, _password.text);
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (widget.asksName)
        TextField(
          controller: _name,
          autofocus: true,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الاسم'),
        ),
      if (widget.asksUsername)
        TextField(
          controller: _username,
          autofocus: !widget.asksName,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'اسم المستخدم'),
        ),
      TextField(
        controller: _password,
        autofocus: !widget.asksName && !widget.asksUsername,
        obscureText: _hidden,
        textDirection: TextDirection.ltr,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'كلمة السر',
          suffixIcon: IconButton(
            tooltip: _hidden ? 'إظهار كلمة السر' : 'إخفاء كلمة السر',
            icon: Icon(
              _hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      ),
      if (_problem case final problem?)
        Semantics(
          liveRegion: true,
          child: Text(problem, style: const TextStyle(color: HColors.moneyOut)),
        ),
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: Text(_busy ? 'لحظة…' : widget.action),
      ),
    ],
  );
}
