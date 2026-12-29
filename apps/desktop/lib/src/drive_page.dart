import 'dart:async';

import 'package:flutter/services.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_link/server.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'day_picker.dart';
import 'form_dialog.dart';
import 'money_page.dart';
import 'phone_host.dart';
import 'phones_page.dart';
import 'words.dart';

/// Given when the program is built: `--dart-define-from-file=private/google.json`.
const googleClient = DriveClient(
  id: String.fromEnvironment('GOOGLE_CLIENT_ID'),
  secret: String.fromEnvironment('GOOGLE_CLIENT_SECRET'),
);

/// The person's own browser; the tests put their own.
Future<void> Function(Uri page) openBrowser = (page) async {
  if (!await launchUrl(page, mode: LaunchMode.externalApplication)) {
    throw const DriveException(DriveProblem.refused);
  }
};

/// Waits for the person to finish on Google's page. True once it is connected.
Future<bool> connectDrive(BuildContext context, DriveKeeper drive) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ConnectDialog(drive: drive),
    ) ??
    false;

class _ConnectDialog extends StatefulWidget {
  const _ConnectDialog({required this.drive});

  final DriveKeeper drive;

  @override
  State<_ConnectDialog> createState() => _ConnectDialogState();
}

class _ConnectDialogState extends State<_ConnectDialog> {
  final _stop = Completer<void>();
  String? _problem;

  @override
  void initState() {
    super.initState();
    unawaited(_connect());
  }

  @override
  void dispose() {
    if (!_stop.isCompleted) _stop.complete();
    super.dispose();
  }

  Future<void> _connect() async {
    try {
      await widget.drive.connect(browser: openBrowser, cancelled: _stop.future);
      if (mounted) closeDialog(context, true);
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const DialogTitle('ربط Google Drive'),
    content: SizedBox(
      width: 420,
      child: switch (_problem) {
        final problem? => ProblemText(problem),
        null => const Text(
          'فتحنالك صفحة Google في المتصفح. ادخل بحساب المحل، ووافق إن البرنامج '
          'يحفظ ملفاته. البرنامج ما بيشوفش أي ملف تاني في الحساب.',
        ),
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(_problem == null ? 'إلغاء' : 'قفل'),
      ),
    ],
  );
}

/// Lets the admin choose one of the daily copies in Drive and open it with the
/// recovery code. The path of the copy on this computer, or null.
Future<String?> bringFromDrive(BuildContext context, DriveKeeper drive) async {
  if (!drive.isConnected && !await connectDrive(context, drive)) return null;
  final all = await drive.backups();
  if (!context.mounted) return null;
  if (all.isEmpty) throw const Typo('مفيش نسخ في حساب Google ده.');
  return showDialog<String>(
    context: context,
    builder: (_) => _BringDialog(drive: drive, all: all),
  );
}

class _BringDialog extends StatefulWidget {
  const _BringDialog({required this.drive, required this.all});

  final DriveKeeper drive;
  final List<DriveFile> all;

  @override
  State<_BringDialog> createState() => _BringDialogState();
}

class _BringDialogState extends State<_BringDialog> {
  late var _chosen = widget.all.first.id;
  late final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<String>(
    title: 'نسخة من Google Drive',
    button: 'هات النسخة',
    onSave: () async =>
        (await widget.drive.bring(_chosen, code: _code.text)).path,
    children: [
      DropdownMenu<String>(
        label: const Text('النسخة'),
        expandedInsets: EdgeInsets.zero,
        initialSelection: _chosen,
        onSelected: (id) => _chosen = id ?? _chosen,
        dropdownMenuEntries: [
          for (final f in widget.all)
            DropdownMenuEntry(value: f.id, label: wordsForTime(f.at)),
        ],
      ),
      TextField(
        controller: _code,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(
          labelText: 'رمز الاسترجاع',
          helperText: 'اللي البرنامج إدّاهولك لما ربطت Google Drive',
        ),
      ),
    ],
  );
}

/// The admin's page: the shop's Drive, and the phones of its owner.
class OwnerPage extends StatefulWidget {
  const OwnerPage({
    super.key,
    required this.host,
    required this.drive,
    required this.phones,
    required this.admin,
  });

  final PhoneHost host;
  final DriveKeeper drive;
  final PhoneBook phones;
  final SignedInUser admin;

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  var _showCode = false;

  DriveKeeper get _drive => widget.drive;

  Future<void> _connect() async {
    // The code is of no use to someone who never saw it.
    if (await connectDrive(context, _drive) && mounted) {
      setState(() => _showCode = true);
    }
  }

  Future<void> _disconnect() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const DialogTitle('فصل Google Drive؟'),
        content: const Text(
          'المتابعة من بره المحل وتحديث النسخة اللي على Drive هيقفوا. '
          'آخر نسخة هتفضل في الحساب.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('افصل'),
          ),
        ],
      ),
    );
    if (sure == true) await _drive.disconnect();
  }

  Future<void> _pair() async {
    final server = widget.host.server;
    if (server == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => PairDialog(server: server, owner: true),
    );
    // A new phone finds its copy without waiting for the next turn.
    unawaited(_drive.sendNow());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.host,
    builder: (context, _) => StreamBuilder(
      stream: _drive.changes,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.only(top: 16),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  PageCard(
                    title: 'موبايل صاحب المحل',
                    children: [
                      const Text(
                        'صاحب المحل ينزّل تطبيق «فون خانة المالك»، ويعمل scan '
                        'للـQR مرة واحدة وهو على واي فاي المحل. بيشوف كل حاجة '
                        'حتى الأرباح، وما يقدرش يسجّل ولا يعدّل.',
                      ),
                      if (!_drive.isConnected)
                        const Text(
                          'من غير Google Drive هيشوف وهو في المحل بس.',
                          style: TextStyle(color: HColors.muted),
                        ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.icon(
                          onPressed: widget.host.server == null ? null : _pair,
                          icon: const Icon(Icons.qr_code_2),
                          label: const Text('ربط موبايل صاحب المحل'),
                        ),
                      ),
                      PhoneList(
                        host: widget.host,
                        phones: widget.phones,
                        admin: widget.admin,
                        owner: true,
                        onCancelled: _drive.renewWatching,
                      ),
                    ],
                  ),
                  PageCard(title: 'Google Drive', children: _account()),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _account() {
    if (!_drive.client.isSetUp) {
      return [Text(wordsForDrive(DriveProblem.notSetUp))];
    }
    if (!_drive.isConnected) {
      return [
        const Text(
          'بحساب Google للمحل: صاحب المحل يتابع من أي مكان بفرق حوالي 5 دقايق، '
          'ونسخة احتياطية واحدة بره الكمبيوتر، بتتحدّث لوحدها. الملفات مشفّرة.',
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _connect,
            icon: const Icon(Icons.add_to_drive),
            label: const Text('ربط حساب Google'),
          ),
        ),
      ];
    }
    String when(DateTime? at) => at == null ? 'لسه' : wordsForTime(at);
    return [
      Text(
        'مربوط بحساب \u2068${_drive.email}\u2069',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      Text(
        'آخر نسخة متابعة: ${when(_drive.watchedAt)}\n'
        'آخر نسخة احتياطية: ${when(_drive.backedUpAt)}',
      ),
      if (_drive.problem case final problem?)
        ProblemText(wordsForDrive(problem)),
      if (_showCode) ...[
        const Text(
          'رمز الاسترجاع: اكتبه على ورقة واحفظه بره الكمبيوتر. من غيره النسخة '
          'اللي على Drive ما تتفتحش لو الكمبيوتر ضاع.',
        ),
        SelectableText(
          _drive.recoveryCode ?? '',
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ],
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          if (_drive.problem == DriveProblem.signedOut)
            FilledButton(
              onPressed: _connect,
              child: const Text('اربط الحساب تاني'),
            ),
          OutlinedButton(
            onPressed: _drive.sendNow,
            child: const Text('ابعت دلوقتي'),
          ),
          if (_showCode)
            OutlinedButton(
              onPressed: () => Clipboard.setData(
                ClipboardData(text: _drive.recoveryCode ?? ''),
              ),
              child: const Text('انسخ الرمز'),
            )
          else
            OutlinedButton(
              onPressed: () => setState(() => _showCode = true),
              child: const Text('رمز الاسترجاع'),
            ),
          TextButton(onPressed: _disconnect, child: const Text('افصل')),
        ],
      ),
    ];
  }
}
