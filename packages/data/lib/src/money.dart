/// The largest amount one field takes: 99,999,999.99 pounds.
const maxAmount = 9999999999;

/// Piasters from what someone typed in pounds, in Arabic or English digits;
/// null when it is not an amount.
int? parsePounds(String typed) {
  final text = String.fromCharCodes([
    for (final c in latinDigits(typed.trim()).runes)
      if (c == 0x66B) 0x2E else if (c != 0x2C && c != 0x66C) c,
  ]);
  final match = RegExp(r'^(\d{1,8})(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  return int.parse(match[1]!) * 100 +
      int.parse((match[2] ?? '').padRight(2, '0'));
}

/// [text] with its Arabic digits turned into English ones.
String latinDigits(String text) => String.fromCharCodes([
  for (final c in text.runes)
    if (c >= 0x660 && c <= 0x669)
      c - 0x660 + 0x30
    else if (c >= 0x6F0 && c <= 0x6F9)
      c - 0x6F0 + 0x30
    else
      c,
]);

/// `1,234.50`; whole pounds without the decimals.
String formatPounds(int piasters) {
  final size = piasters.abs();
  final pounds = '${size ~/ 100}'.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  final rest = size % 100;
  return '${piasters < 0 ? '-' : ''}$pounds'
      '${rest == 0 ? '' : '.${'$rest'.padLeft(2, '0')}'}';
}
