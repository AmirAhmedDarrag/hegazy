import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'form_dialog.dart';
import 'money_page.dart';
import 'words.dart';

/// Asks for a picture file. Tests put their own in its place.
Future<Uint8List?> Function() choosePicture = () async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'صور',
        extensions: ['png', 'jpg', 'jpeg'],
        uniformTypeIdentifiers: ['public.png', 'public.jpeg'],
      ),
    ],
  );
  return file?.readAsBytes();
};

/// [file] no larger than paper needs, on white.
Future<Uint8List> smallPicture(Uint8List file) async {
  const most = 720.0;
  final codec = await ui.instantiateImageCodec(file);
  final whole = (await codec.getNextFrame()).image;
  codec.dispose();
  final scale = [
    1.0,
    most / whole.width,
    most / whole.height,
  ].reduce((a, b) => a < b ? a : b);
  final width = (whole.width * scale).ceil();
  final height = (whole.height * scale).ceil();
  final area = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(area, Paint()..color = Colors.white)
    ..drawImageRect(
      whole,
      Rect.fromLTWH(0, 0, whole.width.toDouble(), whole.height.toDouble()),
      area,
      Paint()..filterQuality = FilterQuality.high,
    );
  final small = await recorder.endRecording().toImage(width, height);
  final png = await small.toByteData(format: ui.ImageByteFormat.png);
  whole.dispose();
  small.dispose();
  return png!.buffer.asUint8List();
}

/// The shop's logo, with a button to choose another.
class ShopLogoField extends StatefulWidget {
  const ShopLogoField({super.key, required this.logo, required this.onChosen});

  final Uint8List? logo;
  final ValueChanged<Uint8List?> onChosen;

  @override
  State<ShopLogoField> createState() => _ShopLogoFieldState();
}

class _ShopLogoFieldState extends State<ShopLogoField> {
  String? _problem;

  Future<void> _choose() async {
    String? problem;
    try {
      final file = await choosePicture();
      if (file == null) return;
      final small = await smallPicture(file);
      if (!mounted) return;
      widget.onChosen(small);
    } catch (error) {
      debugPrint('The logo was not read: $error');
      problem = 'الملف ده مش صورة. اختار صورة PNG أو JPG';
    }
    if (mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final logo = widget.logo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            if (logo != null)
              Image.memory(
                logo,
                height: 56,
                width: 120,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            OutlinedButton.icon(
              onPressed: _choose,
              icon: const Icon(Icons.image_outlined),
              label: Text(logo == null ? 'اختار لوجو المحل' : 'غيّر اللوجو'),
            ),
            if (logo != null)
              TextButton(
                onPressed: () => widget.onChosen(null),
                child: const Text('شيل اللوجو'),
              )
            else
              const Expanded(
                child: Text(
                  'صورة PNG أو JPG. اللوجو الغامق على خلفية بيضا بيطلع أوضح',
                  style: TextStyle(color: HColors.muted),
                ),
              ),
          ],
        ),
        if (_problem case final problem?) ProblemText(problem),
      ],
    );
  }
}

/// The colours the program may have.
class ShopColorField extends StatelessWidget {
  const ShopColorField({
    super.key,
    required this.chosen,
    required this.onChosen,
  });

  final ShopColor chosen;
  final ValueChanged<ShopColor> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('لون البرنامج'),
      for (final c in ShopColor.values)
        ChoiceChip(
          key: ValueKey(c),
          avatar: CircleAvatar(backgroundColor: c.action),
          label: Text(c.label),
          showCheckmark: false,
          selected: c == chosen,
          onSelected: (_) => onChosen(c),
        ),
    ],
  );
}

/// The first day: what the shop is called and how its program looks. All of it
/// is in the settings later.
class ShopSetup extends StatefulWidget {
  const ShopSetup({
    super.key,
    required this.shop,
    required this.admin,
    required this.onDone,
  });

  final ShopBook shop;
  final SignedInUser admin;
  final VoidCallback onDone;

  @override
  State<ShopSetup> createState() => _ShopSetupState();
}

class _ShopSetupState extends State<ShopSetup> {
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _address = TextEditingController(),
      _footer = TextEditingController();
  Uint8List? _logo;
  var _color = ShopColor.blue;
  var _busy = false;
  String? _problem;

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _footer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_name.text.trim().isEmpty) {
      return setState(() => _problem = 'اكتب اسم المحل');
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.shop.save(
        ShopSettings(
          name: _name.text,
          phone: _phone.text,
          address: _address.text,
          footer: _footer.text,
          logo: _logo,
          color: _color.action.toARGB32(),
        ),
        by: widget.admin.id,
      );
      widget.onDone();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = wordsFor(error);
        });
      }
    }
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool first = false,
  }) => TextField(
    controller: controller,
    autofocus: first,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label),
  );

  // The colour is seen as soon as it is chosen.
  @override
  Widget build(BuildContext context) => Theme(
    data: fonkhanaTheme(_color),
    child: Builder(
      builder: (context) => Scaffold(
        backgroundColor: Theme.of(context).colorScheme.inverseSurface,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 640,
              child: PageCard(
                title: 'بيانات المحل',
                children: [
                  const Text(
                    'بتظهر في البرنامج وعلى الفواتير والملصقات. تقدر تغيّرها '
                    'بعدين من الإعدادات.',
                    style: TextStyle(color: HColors.muted),
                  ),
                  ShopLogoField(
                    logo: _logo,
                    onChosen: (logo) => setState(() => _logo = logo),
                  ),
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(child: _text(_name, 'اسم المحل', first: true)),
                      Expanded(child: _text(_phone, 'التليفون')),
                    ],
                  ),
                  _text(_address, 'العنوان'),
                  _text(_footer, 'كلام آخر الفاتورة (زي مدة الاسترجاع)'),
                  ShopColorField(
                    chosen: _color,
                    onChosen: (c) => setState(() => _color = c),
                  ),
                  if (_problem case final problem?) ProblemText(problem),
                  Row(
                    spacing: 12,
                    children: [
                      FilledButton(
                        onPressed: _busy ? null : _save,
                        child: const Text('حفظ وابدأ'),
                      ),
                      TextButton(
                        onPressed: _busy ? null : widget.onDone,
                        child: const Text('بعدين'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
