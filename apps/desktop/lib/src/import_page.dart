import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'excel/shop_sheet.dart';
import 'excel/xlsx.dart';
import 'form_dialog.dart';
import 'money_page.dart';
import 'words.dart';

const _excel = XTypeGroup(
  label: 'Excel',
  extensions: ['xlsx'],
  uniformTypeIdentifiers: ['org.openxmlformats.spreadsheetml.sheet'],
);

/// The system's windows for files; the tests put their own.
Future<bool> Function(Uint8List sheet) saveSheet = (sheet) async {
  final place = await getSaveLocation(
    suggestedName: 'fonkhana-data.xlsx',
    acceptedTypeGroups: const [_excel],
  );
  if (place == null) return false;
  final path = place.path.toLowerCase().endsWith('.xlsx')
      ? place.path
      : '${place.path}.xlsx';
  await File(path).writeAsBytes(sheet, flush: true);
  return true;
};
Future<Uint8List?> Function() chooseSheet = () async =>
    (await openFile(acceptedTypeGroups: const [_excel]))?.readAsBytes();

/// What the shop already has, from one Excel sheet, all at once.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key, required this.book});

  final ImportBook book;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  var _busy = false;
  String? _problem, _done;
  ReadSheet? _sheet;
  ImportResult? _seen;

  Future<void> _work(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
      _done = null;
    });
    try {
      await work();
    } catch (error) {
      _problem = switch (error) {
        NotExcel() =>
          'الملف ده مش شيت البرنامج. نزّل الشيت من الخطوة الأولى، واملاه، '
              'واحفظه بصيغة Excel (xlsx)',
        FileSystemException() =>
          'الملف ما اتقراش أو ما اتحفظش. لو مفتوح في إكسل اقفله وجرّب تاني',
        _ => wordsFor(error),
      };
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() => _work(() async {
    if (await saveSheet(shopSheet())) {
      _done = 'الشيت اتحفظ. افتحه بإكسل واملاه، وبعدها ارجع هنا وارفعه.';
    }
  });

  Future<void> _choose() => _work(() async {
    final file = await chooseSheet();
    if (file == null) return;
    _sheet = null;
    _seen = null;
    final sheet = readShopSheet(file);
    final seen = await widget.book.check([for (final l in sheet.lines) l.line]);
    _sheet = sheet;
    _seen = seen;
  });

  Future<void> _bringIn() => _work(() async {
    final result = await widget.book.run([
      for (final l in _sheet!.lines) l.line,
    ]);
    // Something changed in the shop since it was checked.
    if (result.problems.isNotEmpty) {
      _seen = result;
      return;
    }
    _done = 'تمام، دخلوا كلهم: ${_counts(result.added)}.';
    _sheet = null;
    _seen = null;
  });

  String _counts(List<int> places) {
    final lines = [for (final i in places) _sheet!.lines[i].line];
    final items = {
      for (final l in lines)
        if (l is ImportItem) (l.section, l.used, l.name.trim()),
    };
    return [
      for (final (n, label) in [
        (items.length, 'أصناف'),
        (lines.whereType<ImportAccount>().length, 'حسابات'),
        (lines.whereType<ImportCustomer>().length, 'عملا'),
        (lines.whereType<ImportRepair>().length, 'أجهزة صيانة'),
      ])
        if (n > 0) '$label: $n',
    ].join('، ');
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.only(top: 16),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            PageCard(
              title: '1. نزّل الشيت واملاه',
              children: [
                const Text(
                  'شيت إكسل جاهز فيه أمثلة: البضاعة، وأرصدة الخطوط والمكن '
                  'والمناديب والدرج، والعملا واللي عليهم، وأجهزة الصيانة '
                  'اللي في المحل. املا اللي محتاجه وسيب الباقي فاضي.',
                ),
                _button(
                  Icons.download_outlined,
                  'نزّل شيت الإكسل',
                  _download,
                  isMain: _sheet == null,
                ),
              ],
            ),
            PageCard(
              title: '2. ارفع الشيت بعد ما تملاه',
              children: [
                const Text(
                  'البرنامج هيراجعه ويوريك اللي هيدخل الأول. ومش هيدخل حاجة '
                  'قبل ما توافق.',
                ),
                _button(
                  Icons.upload_file_outlined,
                  'اختار الشيت',
                  _choose,
                  isMain: false,
                ),
                if (_busy) const LinearProgressIndicator(),
                if (_problem case final problem?) ProblemText(problem),
                if (_done case final done?)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      done,
                      style: const TextStyle(
                        color: HColors.moneyIn,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if ((_sheet, _seen) case (final sheet?, final seen?))
              _review(sheet, seen),
          ],
        ),
      ),
    ),
  );

  Widget _button(
    IconData icon,
    String label,
    VoidCallback onPressed, {
    required bool isMain,
  }) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: (isMain ? FilledButton.icon : OutlinedButton.icon)(
      onPressed: _busy ? null : onPressed,
      icon: Icon(icon),
      label: Text(label),
    ),
  );

  Widget _review(ReadSheet sheet, ImportResult seen) {
    final problems = [
      ...sheet.problems,
      for (final MapEntry(:key, :value) in seen.problems.entries)
        '${sheet.lines[key].place} (${sheet.lines[key].name}): '
            '${wordsFor(value)}',
    ];
    final skipped = [
      for (final i in seen.skipped)
        '${sheet.lines[i].place}: ${sheet.lines[i].name}',
    ];
    return PageCard(
      title: '3. راجع ودخّل',
      children: [
        if (problems.isNotEmpty) ...[
          Text(
            'فيه ${problems.length} صفوف محتاجة تتصلّح. صلّحها في الشيت '
            'واحفظه، وارفعه تاني. مفيش حاجة دخلت لسه.',
            style: const TextStyle(
              color: HColors.moneyOut,
              fontWeight: FontWeight.w600,
            ),
          ),
          _list(problems),
        ] else if (seen.added.isEmpty)
          const Text('مفيش حاجة جديدة في الشيت ده تدخل.')
        else ...[
          Text(
            'هيدخل: ${_counts(seen.added)}.',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          _button(Icons.check, 'دخّل الداتا', _bringIn, isMain: true),
        ],
        if (skipped.isNotEmpty) ...[
          Text(
            'موجودين في البرنامج قبل كده، وهيفضلوا زي ما هم '
            '(${skipped.length}):',
          ),
          _list(skipped),
        ],
      ],
    );
  }

  /// Long lists scroll by themselves.
  Widget _list(List<String> rows) => Container(
    constraints: const BoxConstraints(maxHeight: 220),
    decoration: BoxDecoration(
      color: HColors.page,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.all(14),
      itemCount: rows.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(rows[i]),
      ),
    ),
  );
}
