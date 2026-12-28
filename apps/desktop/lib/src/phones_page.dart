import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:hegazy_link/server.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'money_page.dart';
import 'phone_host.dart';
import 'qr.dart';
import 'words.dart';

/// The admin's page: the phones of the shop's people, and pairing another.
class PhonesPage extends StatefulWidget {
  const PhonesPage({
    super.key,
    required this.host,
    required this.phones,
    required this.admin,
  });

  final PhoneHost host;
  final PhoneBook phones;
  final SignedInUser admin;

  @override
  State<PhonesPage> createState() => _PhonesPageState();
}

class _PhonesPageState extends State<PhonesPage> {
  late final _all = widget.phones.watchAll(by: widget.admin.id);

  Future<void> _cancel(PairedPhone phone) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('إلغاء ربط الموبايل؟'),
        content: Text(
          '${_nameOf(phone)} هيخرج في ساعتها، ولازم QR جديد عشان يرجع. '
          'اللي اتسجل منه هيفضل زي ما هو.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('إلغاء الربط'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await widget.phones.cancel(phone.id, by: widget.admin.id);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(wordsFor(error))));
    }
  }

  static String _nameOf(PairedPhone phone) =>
      [phone.user ?? 'لسه محدش دخل', phone.name].join(' · ');

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.host,
    builder: (context, _) {
      final server = widget.host.server;
      return ListView(
        padding: const EdgeInsets.only(top: 16),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: PageCard(
                title: 'موبايلات الموظفين',
                children: [
                  const Text(
                    'الموظف ينزّل تطبيق «حجازي الموظفين»، ويكون على نفس واي فاي '
                    'المحل، ويعمل scan للـQR، ويدخل باسم المستخدم وكلمة السر '
                    'بتوعه. البرنامج لازم يفضل مفتوح على الكمبيوتر.',
                  ),
                  if (widget.host.failed)
                    const Text(
                      'الموبايلات مش هتقدر توصل للكمبيوتر دلوقتي. اقفل البرنامج '
                      'وافتحه تاني.',
                      style: TextStyle(color: HColors.moneyOut),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      onPressed: server == null
                          ? null
                          : () => showDialog<void>(
                              context: context,
                              builder: (_) => PairDialog(server: server),
                            ),
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('ربط موبايل'),
                    ),
                  ),
                  StreamBuilder(
                    stream: _all,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text(wordsFor(snapshot.error!));
                      }
                      final all = snapshot.data ?? const <PairedPhone>[];
                      if (snapshot.hasData && all.isEmpty) {
                        return const Text('لسه مفيش موبايلات مربوطة.');
                      }
                      return Column(
                        children: [for (final p in all) _row(p, server)],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _row(PairedPhone phone, PhoneServer? server) {
    final on = server?.connected.contains(phone.id) ?? false;
    return ListTile(
      key: ValueKey(phone.id),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.phone_android,
        color: on ? HColors.moneyIn : HColors.muted,
      ),
      title: Text(_nameOf(phone)),
      subtitle: Text(
        on ? 'متصل دلوقتي' : 'آخر اتصال ${wordsForTime(phone.seenAt)}',
      ),
      trailing: TextButton(
        onPressed: () => _cancel(phone),
        child: const Text('إلغاء الربط'),
      ),
    );
  }
}

/// The QR one phone scans, until it is used or its time is over.
class PairDialog extends StatefulWidget {
  const PairDialog({super.key, required this.server});

  final PhoneServer server;

  @override
  State<PairDialog> createState() => _PairDialogState();
}

class _PairDialogState extends State<PairDialog> {
  PairingCode? _code;
  var _noNetwork = false, _paired = false, _copied = false;
  Timer? _clock;
  late DateTime _until;

  @override
  void initState() {
    super.initState();
    unawaited(_offer());
  }

  @override
  void dispose() {
    _clock?.cancel();
    widget.server.endOffer();
    super.dispose();
  }

  Future<void> _offer() async {
    final hosts = await PhoneServer.addresses();
    if (!mounted) return;
    setState(() {
      _noNetwork = hosts.isEmpty;
      if (_noNetwork) return;
      _copied = false;
      _until = DateTime.now().add(PairingCode.lifetime);
      _code = widget.server.offer(
        hosts,
        onPaired: () {
          _clock?.cancel();
          if (mounted) setState(() => _paired = true);
        },
      );
    });
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= Duration.zero) _clock?.cancel();
      setState(() {});
    });
  }

  Duration get _left => _until.difference(DateTime.now());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_paired ? 'الموبايل اتربط' : 'ربط موبايل'),
    content: SizedBox(width: 380, child: _body()),
    actions: [
      if (_noNetwork || (_code != null && !_paired && _left <= Duration.zero))
        FilledButton(onPressed: _offer, child: const Text('QR جديد')),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(_paired ? 'تمام' : 'قفل'),
      ),
    ],
  );

  Widget _body() {
    if (_paired) {
      return const Text(
        'دلوقتي الموظف يدخل من الموبايل باسم المستخدم وكلمة السر بتوعه.',
      );
    }
    if (_noNetwork) {
      return const Text('الكمبيوتر مش متوصل بأي شبكة. وصّله براوتر المحل.');
    }
    final code = _code;
    if (code == null) return const SizedBox(height: 280);
    final left = _left;
    if (left <= Duration.zero) return const Text('وقت الـQR خلص.');
    final seconds = '${left.inSeconds % 60}'.padLeft(2, '0');
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        QrBox(code.encode(), size: 260),
        const Text(
          'من تطبيق «حجازي الموظفين»: ربط بالكمبيوتر، وصوّر الـQR.',
          textAlign: TextAlign.center,
        ),
        Text(
          'صالح لموبايل واحد، وباقي ${left.inMinutes}:$seconds',
          style: const TextStyle(color: HColors.muted),
        ),
        // For a phone whose camera does not work.
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: code.encode()));
            if (mounted) setState(() => _copied = true);
          },
          icon: Icon(_copied ? Icons.check : Icons.copy),
          label: Text(_copied ? 'الكود اتنسخ' : 'انسخ الكود'),
        ),
      ],
    );
  }
}
