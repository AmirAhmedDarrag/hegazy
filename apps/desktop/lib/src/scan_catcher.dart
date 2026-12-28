import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Tells a scanner from a person: a scanner presses its keys faster than
/// anyone types, then Enter.
class ScanBurst {
  static const _gap = Duration(milliseconds: 60);
  static const _shortest = 4;

  final _typed = StringBuffer();
  var _keys = 0;
  Duration? _last;

  /// Whether the next key at [at] would begin a new burst.
  bool startsAt(Duration at) => _last == null || at - _last! > _gap;

  void add(String character, Duration at) {
    if (startsAt(at)) _clear();
    _typed.write(character);
    _keys++;
    _last = at;
  }

  /// What was scanned, when Enter at [at] ends a scan.
  String? end(Duration at) {
    final code = _keys >= _shortest && !startsAt(at) ? '$_typed' : null;
    _clear();
    return code;
  }

  void _clear() {
    _typed.clear();
    _keys = 0;
    _last = null;
  }
}

/// Gives [onScan] what is scanned while the cursor is not in the search field
/// [search]: a scan into a price would otherwise become the price. Such a
/// field gets back what it held.
class ScanCatcher extends StatefulWidget {
  const ScanCatcher({
    super.key,
    required this.search,
    required this.onScan,
    this.enabled = true,
    required this.child,
  });

  final FocusNode search;
  final ValueChanged<String> onScan;

  /// False while the page is behind another.
  final bool enabled;
  final Widget child;

  @override
  State<ScanCatcher> createState() => _ScanCatcherState();
}

class _ScanCatcherState extends State<ScanCatcher> {
  final _burst = ScanBurst();
  TextEditingController? _field;
  TextEditingValue? _before;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    if (event is! KeyDownEvent ||
        widget.search.hasFocus ||
        !widget.enabled ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      final code = _burst.end(event.timeStamp);
      if (code == null) return false;
      final (field, before) = (_field, _before);
      // The field may still be getting the last of the keys.
      Timer(const Duration(milliseconds: 60), () {
        if (!mounted) return;
        if (field != null && before != null) field.value = before;
        widget.onScan(code);
      });
      return true;
    }
    final character = event.character;
    if (character == null ||
        character.isEmpty ||
        character.codeUnitAt(0) < 32) {
      return false;
    }
    if (_burst.startsAt(event.timeStamp)) {
      _field = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>()
          ?.controller;
      _before = _field?.value;
    }
    _burst.add(character, event.timeStamp);
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
