import 'package:flutter/widgets.dart';

import 'colors.dart';

/// The colours a shop may choose for its program. Each is dark enough for white
/// words on it. None is green or red: those say money in and money out.
enum ShopColor {
  blue('أزرق', HColors.action, HColors.navy),
  violet('بنفسجي', Color(0xFF6A35B5), Color(0xFF2A1A4A)),
  petrol('بترولي', Color(0xFF0B6E86), Color(0xFF0B3C49)),
  pink('فوشيا', Color(0xFFA8246C), Color(0xFF471231)),
  brown('بني', Color(0xFF8A5010), Color(0xFF3B2A12)),
  graphite('رمادي غامق', Color(0xFF3F4756), Color(0xFF17181D));

  const ShopColor(this.label, this.action, this.side);
  final String label;

  /// Buttons and what is chosen.
  final Color action;

  /// The side menu.
  final Color side;

  /// The one kept as [value]; the program's own when none was chosen.
  static ShopColor of(int? value) => values.firstWhere(
    (c) => c.action.toARGB32() == value,
    orElse: () => blue,
  );
}
