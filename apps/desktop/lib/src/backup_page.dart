import 'package:file_selector/file_selector.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_link/server.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'drive_page.dart';
import 'form_dialog.dart';
import 'money_page.dart';
import 'words.dart';

/// The copies of the shop's file, and how the program takes one back.
class Backups {
  const Backups(this.book, this.restore);

  final BackupBook book;

  /// Replaces the shop's file and starts again at signing in.
  final Future<void> Function(CheckedBackup backup, String? by) restore;
}

const _files = [
  XTypeGroup(
    label: 'نسخة فون خانة',
    extensions: ['db'],
    // Without it macOS shows the file but does not let it be chosen.
    uniformTypeIdentifiers: ['public.data'],
  ),
];

/// The system's windows for files; the tests put their own.
Future<String?> Function() chooseBackup = () async =>
    (await openFile(acceptedTypeGroups: _files))?.path;
Future<String?> Function(String name) choosePlace = (name) async =>
    (await getSaveLocation(suggestedName: name))?.path;

/// Looks at the copy at [path], asks, and takes it back.
Future<void> _restore(
  BuildContext context,
  Backups backups,
  String path,
  String? by,
) async {
  final checked = await backups.book.check(path, by: by);
  if (!context.mounted) return;
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const DialogTitle('ترجّع النسخة دي؟'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(switch (checked.last) {
              final last? => 'آخر عملية فيها: ${wordsForTime(last)}',
              null => 'مفيهاش عمليات.',
            }, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              'عدد العمليات: ${checked.operations} · '
              'عدد المستخدمين: ${checked.users}',
            ),
            if (by != null)
              const Text(
                'بيانات البرنامج كلها هترجع زي ما هي في النسخة، وأي حاجة '
                'اتسجلت بعدها مش هتبقى موجودة. قبلها البرنامج هيحفظ نسخة من '
                'البيانات الحالية، وتلاقيها في القايمة.',
              ),
            const Text('بعدها هتدخل بمستخدم وكلمة سر من اللي في النسخة.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('رجوع'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('رجّع النسخة'),
        ),
      ],
    ),
  );
  if (sure == true) await backups.restore(checked, by);
}

/// For a new program, before it has an admin.
class RestoreButton extends StatefulWidget {
  const RestoreButton({super.key, required this.backups, this.drive});

  final Backups backups;
  final DriveKeeper? drive;

  @override
  State<RestoreButton> createState() => _RestoreButtonState();
}

class _RestoreButtonState extends State<RestoreButton> {
  String? _problem;
  var _busy = false;

  Future<void> _choose(Future<String?> Function() from) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final path = await from();
      if (path != null && mounted) {
        await _restore(context, widget.backups, path, null);
      }
    } catch (error) {
      _problem = wordsFor(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      TextButton(
        onPressed: _busy ? null : () => _choose(chooseBackup),
        child: const Text('عندي نسخة احتياطية، رجّعها'),
      ),
      if (widget.drive case final drive? when drive.client.isSetUp)
        TextButton(
          onPressed: _busy
              ? null
              : () => _choose(() => bringFromDrive(context, drive)),
          child: const Text('رجّع نسخة من Google Drive'),
        ),
      if (_problem case final problem?) ProblemText(problem),
    ],
  );
}

class BackupPage extends StatefulWidget {
  const BackupPage({
    super.key,
    required this.backups,
    required this.admin,
    this.drive,
  });

  final Backups backups;
  final DriveKeeper? drive;
  final SignedInUser admin;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  late Future<List<KeptBackup>> _kept = _load();
  String? _problem, _saved;
  var _busy = false;

  Future<List<KeptBackup>> _load() =>
      widget.backups.book.kept(by: widget.admin.id);

  Future<void> _do(Future<void> Function() work) async {
    setState(() {
      _busy = true;
      _problem = _saved = null;
    });
    try {
      await work();
    } catch (error) {
      _problem = wordsFor(error);
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _kept = _load();
      });
    }
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final path = await choosePlace(
      'fonkhana-${now.year}-${'${now.month}'.padLeft(2, '0')}-'
      '${'${now.day}'.padLeft(2, '0')}.db',
    );
    if (path == null) return;
    await widget.backups.book.saveTo(path, by: widget.admin.id);
    _saved = path;
  }

  Future<void> _take([String? path]) async {
    final chosen = path ?? await chooseBackup();
    if (chosen == null || !mounted) return;
    await _restore(context, widget.backups, chosen, widget.admin.id);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        PageCard(
          title: 'نسخة على فلاشة أو مكان تاني',
          children: [
            const Text(
              'الملف فيه كل بيانات المحل، فاحفظه في مكان أمين. '
              'لو الكمبيوتر حصل له حاجة، النسخة دي ترجّع كل حاجة.',
            ),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _do(_save),
                  icon: const Icon(Icons.save_alt),
                  label: const Text('احفظ نسخة'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _do(_take),
                  icon: const Icon(Icons.restore),
                  label: const Text('رجّع نسخة من ملف'),
                ),
                if (widget.drive case final drive? when drive.client.isSetUp)
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _do(() async {
                            final path = await bringFromDrive(context, drive);
                            if (path != null) await _take(path);
                          }),
                    icon: const Icon(Icons.cloud_download_outlined),
                    label: const Text('رجّع نسخة من Google Drive'),
                  ),
              ],
            ),
            if (_problem case final problem?) ProblemText(problem),
            if (_saved case final path?) ...[
              const Text(
                'النسخة اتحفظت واتراجعت.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                path,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: HColors.muted),
              ),
            ],
          ],
        ),
        PageCard(
          title: 'النسخ اللي على الكمبيوتر ده',
          children: [
            const Text(
              'البرنامج بيحفظ نسخة كل يوم لوحده، ويسيب آخر '
              '${BackupBook.daysKept} يوم.',
            ),
            FutureBuilder(
              future: _kept,
              builder: (context, kept) {
                if (kept.hasError) return Text(wordsFor(kept.error!));
                if (!kept.hasData) return const SizedBox();
                final all = kept.requireData;
                if (all.isEmpty) return const Text('مفيش نسخ لسه.');
                return Column(
                  children: [
                    for (final copy in all)
                      Row(
                        key: ValueKey(copy.path),
                        children: [
                          Expanded(
                            child: Text(
                              [
                                wordsForTime(copy.at),
                                if (copy.beforeRestore) 'قبل ما ترجّع نسخة',
                              ].join(' · '),
                            ),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _do(() => _take(copy.path)),
                            child: const Text('رجّعها'),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    ),
  );
}
