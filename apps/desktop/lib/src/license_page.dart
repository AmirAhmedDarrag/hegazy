import 'package:barcode/barcode.dart';
import 'package:flutter/services.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:hegazy_license_format/hegazy_license_format.dart';
import 'package:material_ui/material_ui.dart';

import 'licensing/licensing.dart';
import 'money_page.dart';

/// The licence, for the pages that show it. None in most tests.
class LicenseScope extends InheritedNotifier<Licensing> {
  const LicenseScope({super.key, super.notifier, required super.child});

  static Licensing? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LicenseScope>()?.notifier;
}

String _day(DateTime utc) {
  final d = utc.toLocal();
  return '${d.day}/${d.month}/${d.year}';
}

String wordsForDaysLeft(int days) => switch (days) {
  <= 1 => 'فاضل أقل من يوم',
  2 => 'فاضل يومين',
  <= 10 => 'فاضل $days أيام',
  _ => 'فاضل $days يوم',
};

String _wordsForType(LicenseType type) => switch (type) {
  LicenseType.trial => 'تجربة',
  LicenseType.month => 'شهر',
  LicenseType.quarter => '3 شهور',
  LicenseType.year => 'سنة',
  LicenseType.custom => 'مدة محددة',
  LicenseType.lifetime => 'مدى الحياة',
};

String wordsForLicense(LicenseProblem problem) => switch (problem) {
  LicenseProblem.malformed => 'الكود ناقص أو مش كود تفعيل. انسخه كله تاني.',
  LicenseProblem.notOurs => 'الكود ده مش صحيح أو اتعدّل.',
  LicenseProblem.otherComputer => 'الكود ده معمول لكمبيوتر تاني.',
  LicenseProblem.ended => 'مدة الكود ده خلصت. اطلب كود جديد.',
  LicenseProblem.older => 'فيه تفعيل أحدث منه شغال على الكمبيوتر ده.',
  LicenseProblem.clockBehind =>
    'تاريخ الكمبيوتر متأخر. اظبط التاريخ والساعة وجرّب نفس الكود تاني.',
  LicenseProblem.locked =>
    'الكود ده اتقفل لأن تاريخ الكمبيوتر رجع لورا. اطلب كود جديد.',
};

/// All that opens without a licence.
class ActivationPage extends StatelessWidget {
  const ActivationPage({super.key, required this.licensing});

  final Licensing licensing;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final status = licensing.status;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 640,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: HColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HColors.rule),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                const Center(child: HegazyMark(size: 72)),
                Text(
                  'تفعيل البرنامج',
                  textAlign: TextAlign.center,
                  style: type.headlineSmall,
                ),
                if (status.state != LicenseState.none)
                  _Notice(switch (status.state) {
                    LicenseState.clockBack =>
                      'البرنامج اتقفل لأن تاريخ الكمبيوتر رجع لورا. اظبط '
                          'التاريخ والساعة واطلب كود تفعيل جديد. '
                          'بياناتك كلها محفوظة.',
                    _ =>
                      'مدة التفعيل خلصت يوم ${_day(status.license!.endsAt!)}. '
                          'بياناتك كلها محفوظة وترجع أول ما تجدّد.',
                  }),
                Text('1. ابعت كود الجهاز ده', style: type.titleMedium),
                DeviceCodeBox(licensing: licensing),
                Text('2. الصق كود التفعيل اللي يوصلك', style: type.titleMedium),
                LicenseInput(licensing: licensing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: HColors.moneyOutGround,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: const TextStyle(color: HColors.moneyOut)),
  );
}

/// This computer's code.
class DeviceCodeBox extends StatelessWidget {
  const DeviceCodeBox({super.key, required this.licensing});
  final Licensing licensing;

  @override
  Widget build(BuildContext context) => CodeBox(
    read: licensing.deviceCode,
    copied: 'كود الجهاز اتنسخ',
    textKey: const ValueKey('device-code'),
  );
}

/// A code to copy, or to scan with the licence app.
class CodeBox extends StatefulWidget {
  const CodeBox({
    super.key,
    required this.read,
    required this.copied,
    required this.textKey,
  });
  final Future<String> Function() read;
  final String copied;
  final Key textKey;

  @override
  State<CodeBox> createState() => _CodeBoxState();
}

class _CodeBoxState extends State<CodeBox> {
  late final _code = widget.read();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _code,
    builder: (context, read) {
      if (read.hasError) {
        return const _Notice('ما قدرناش نقرا كود الجهاز. كلّم صاحب البرنامج.');
      }
      final code = read.data;
      if (code == null) return const SizedBox(height: 132);
      return Row(
        spacing: 20,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: CustomPaint(
              size: const Size.square(116),
              painter: _Qr(code),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SelectableText(
                  code,
                  key: widget.textKey,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(widget.copied)));
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('انسخ الكود'),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _Qr extends CustomPainter {
  _Qr(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (final e in Barcode.qrCode().make(
      data,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Qr old) => old.data != data;
}

/// Takes the code of a new licence or a renewal.
class LicenseInput extends StatefulWidget {
  const LicenseInput({super.key, required this.licensing});
  final Licensing licensing;

  @override
  State<LicenseInput> createState() => _LicenseInputState();
}

class _LicenseInputState extends State<LicenseInput> {
  final _code = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _use() async {
    if (_code.text.trim().isEmpty) {
      return setState(() => _error = 'الصق كود التفعيل الأول.');
    }
    final say = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.licensing.activate(_code.text);
      final end = widget.licensing.status.license?.endsAt;
      say.showSnackBar(
        SnackBar(
          content: Text(
            end == null
                ? 'البرنامج اتفعّل مدى الحياة'
                : 'البرنامج اتفعّل لحد ${_day(end)}',
          ),
        ),
      );
      _code.clear();
    } on LicenseException catch (e) {
      error = wordsForLicense(e.problem);
    } catch (e) {
      debugPrint('The licence was not taken: $e');
      error = 'حصلت مشكلة وما اتفعّلش. جرّب تاني.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      TextField(
        controller: _code,
        minLines: 2,
        maxLines: 4,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: 'كود التفعيل',
          errorText: _error,
          alignLabelWithHint: true,
        ),
      ),
      FilledButton(
        onPressed: _busy ? null : _use,
        child: const Text('فعّل البرنامج'),
      ),
    ],
  );
}

/// In the settings: what is running, and its renewal.
class LicenseSettings extends StatelessWidget {
  const LicenseSettings({super.key, required this.licensing});
  final Licensing licensing;

  @override
  Widget build(BuildContext context) {
    final status = licensing.status;
    final license = status.license;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              if (license != null)
                PageCard(
                  title: 'التفعيل الحالي',
                  children: [
                    Text('باسم: ${license.customer}'),
                    Text('النوع: ${_wordsForType(license.type)}'),
                    Text(switch (license.endsAt) {
                      null => 'من غير نهاية',
                      final end =>
                        'لحد ${_day(end)} · ${wordsForDaysLeft(status.daysLeft!)}',
                    }),
                  ],
                ),
              PageCard(
                title: 'كود الجهاز',
                children: [DeviceCodeBox(licensing: licensing)],
              ),
              PageCard(
                title: 'تجديد التفعيل',
                children: [LicenseInput(licensing: licensing)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Over every section when the end is near.
class LicenseReminder extends StatelessWidget {
  const LicenseReminder({super.key});

  @override
  Widget build(BuildContext context) {
    final status = LicenseScope.of(context)?.status;
    if (status == null || !status.endsSoon) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _Notice(
        'مدة البرنامج قربت تخلص: ${wordsForDaysLeft(status.daysLeft!)}. '
        'التجديد من الإعدادات، وبياناتك محفوظة في كل الأحوال.',
      ),
    );
  }
}
