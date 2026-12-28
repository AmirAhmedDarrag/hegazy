import 'package:flutter/widgets.dart';
import 'package:hegazy_data/hegazy_data.dart';

/// The shop's settings, for whatever prints.
class ShopScope extends InheritedNotifier<ValueNotifier<ShopSettings>> {
  const ShopScope({super.key, required super.notifier, required super.child});

  static ShopSettings of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShopScope>()
          ?.notifier
          ?.value ??
      const ShopSettings();
}
