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
      if (mounted) Navigator.pop(context, result);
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
    title: Text(widget.title),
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
