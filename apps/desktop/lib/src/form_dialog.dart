import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'words.dart';

class ProblemText extends StatelessWidget {
  const ProblemText(this.problem, {super.key});

  final String problem;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(problem, style: const TextStyle(color: HColors.moneyOut)),
  );
}

/// The title of every dialog, with a button that closes it and changes nothing.
class DialogTitle extends StatelessWidget {
  const DialogTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(child: Text(title)),
      IconButton(
        onPressed: () => closeDialog<void>(context),
        icon: const Icon(Icons.close),
        tooltip: 'إغلاق',
      ),
    ],
  );
}

/// Closes the dialog [context] is in, unless it is already closing: what was
/// being saved can end just after the person closed it, and a second pop would
/// take the page under it.
void closeDialog<T>(BuildContext context, [T? result]) {
  if (!context.mounted) return;
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.pop(context, result);
  }
}

/// Something typed that cannot be used.
class Typo implements Exception {
  const Typo(this.words);
  final String words;
}

/// A form in a dialog. [onSave] returns what the dialog gives back; what it
/// throws is shown, and the dialog stays.
class FormDialog<T> extends StatefulWidget {
  const FormDialog({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.button = 'حفظ',
  });

  final String title, button;
  final List<Widget> children;
  final Future<T> Function() onSave;

  @override
  State<FormDialog<T>> createState() => FormDialogState<T>();
}

class FormDialogState<T> extends State<FormDialog<T>> {
  var _busy = false;
  String? _problem;

  Future<void> save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final result = await widget.onSave();
      if (mounted) closeDialog(context, result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _problem = error is Typo ? error.words : wordsFor(error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: DialogTitle(widget.title),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: widget.children,
        ),
      ),
    ),
    actionsOverflowButtonSpacing: 8,
    actions: [
      // Beside the button, so that it is seen however long the form is.
      if (_problem case final problem?)
        SizedBox(width: 480, child: ProblemText(problem)),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('رجوع'),
      ),
      FilledButton(onPressed: _busy ? null : save, child: Text(widget.button)),
    ],
  );
}

Widget poundsField(TextEditingController controller, String label) => TextField(
  controller: controller,
  textDirection: TextDirection.ltr,
  textAlign: TextAlign.end,
  textInputAction: TextInputAction.next,
  decoration: InputDecoration(labelText: label, suffixText: 'جنيه'),
);

/// The piasters typed in [field]; null when it is empty.
int? amountIn(TextEditingController field, String what) {
  if (field.text.trim().isEmpty) return null;
  return parsePounds(field.text) ?? (throw Typo('اكتب $what بالأرقام'));
}

/// Asks before something is deleted or undone. [body] says what goes with it.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String button,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: DialogTitle(title),
        content: SizedBox(width: 400, child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(button),
          ),
        ],
      ),
    ) ??
    false;

/// Runs [work] and tells its problem, if any. True once it is done.
Future<bool> attempt(BuildContext context, Future<void> Function() work) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await work();
    return true;
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(wordsFor(error))));
    return false;
  }
}

typedef EditedField = ({String label, String value, bool isLatin});

/// Corrects a few words or amounts of something already there. [onSave] is
/// given them in the order of [fields].
class EditDialog extends StatefulWidget {
  const EditDialog({
    super.key,
    required this.title,
    required this.fields,
    required this.onSave,
    this.about,
  });

  final String title;
  final String? about;
  final List<EditedField> fields;
  final Future<void> Function(List<String> typed) onSave;

  @override
  State<EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<EditDialog> {
  final _form = GlobalKey<FormDialogState<void>>();
  late final _typed = [
    for (final f in widget.fields) TextEditingController(text: f.value),
  ];

  @override
  void dispose() {
    for (final t in _typed) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    key: _form,
    title: widget.title,
    onSave: () => widget.onSave([for (final t in _typed) t.text]),
    children: [
      if (widget.about case final about?) Text(about),
      for (final (i, f) in widget.fields.indexed)
        TextField(
          controller: _typed[i],
          autofocus: i == 0,
          textDirection: f.isLatin ? TextDirection.ltr : null,
          textInputAction: i == _typed.length - 1
              ? TextInputAction.done
              : TextInputAction.next,
          onSubmitted: i == _typed.length - 1
              ? (_) => _form.currentState?.save()
              : null,
          decoration: InputDecoration(labelText: f.label),
        ),
    ],
  );
}
