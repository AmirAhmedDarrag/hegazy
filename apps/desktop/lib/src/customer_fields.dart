import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'money_page.dart';

/// Who will pay later: someone from the list, or a name typed for the first
/// time.
class CustomerChoice extends ChangeNotifier {
  CustomerChoice() {
    name.addListener(_nameChanged);
  }

  final name = TextEditingController();
  final phone = TextEditingController();
  final focus = FocusNode();
  CustomerDebt? _chosen;

  /// Null once the name or the number is changed to another.
  CustomerDebt? get chosen => _chosen;

  void choose(CustomerDebt customer) {
    _chosen = customer;
    name.text = customer.name;
    phone.text = customer.phone ?? '';
    notifyListeners();
  }

  void _nameChanged() {
    if (_chosen != null && name.text != _chosen!.name) {
      _chosen = null;
      phone.clear();
      notifyListeners();
    }
  }

  void phoneChanged() {
    if (_chosen != null && phone.text.trim() != (_chosen!.phone ?? '')) {
      _chosen = null;
      notifyListeners();
    }
  }

  void clear() {
    _chosen = null;
    name.clear();
    phone.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    focus.dispose();
    super.dispose();
  }
}

class CustomerFields extends StatelessWidget {
  const CustomerFields({
    super.key,
    required this.choice,
    required this.customers,
  });

  final CustomerChoice choice;
  final List<CustomerDebt> customers;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, size) => RawAutocomplete<CustomerDebt>(
            textEditingController: choice.name,
            focusNode: choice.focus,
            displayStringForOption: (c) => c.name,
            optionsBuilder: (typed) => matching(customers, typed.text).take(6),
            onSelected: choice.choose,
            fieldViewBuilder: (context, text, focus, submit) => TextField(
              controller: text,
              focusNode: focus,
              onSubmitted: (_) => submit(),
              decoration: const InputDecoration(labelText: 'اسم العميل'),
            ),
            optionsViewBuilder: (context, select, options) => Align(
              alignment: AlignmentDirectional.topStart,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: size.maxWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final c in options)
                        ListTile(
                          key: ValueKey('option ${c.id}'),
                          title: Text(c.name),
                          subtitle: phoneText(c.phone),
                          trailing: Amount(c.owed),
                          onTap: () => select(c),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: TextField(
          controller: choice.phone,
          onChanged: (_) => choice.phoneChanged(),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.end,
          decoration: const InputDecoration(labelText: 'تليفون العميل'),
        ),
      ),
    ],
  );

  /// Those whose name or number holds [typed].
  static Iterable<CustomerDebt> matching(
    List<CustomerDebt> customers,
    String typed,
  ) {
    final text = typed.trim();
    return customers.where(
      (c) => c.name.contains(text) || (c.phone ?? '').contains(text),
    );
  }

  static Widget? phoneText(String? phone) => (phone ?? '').isEmpty
      ? null
      : Text(
          phone!,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          style: const TextStyle(color: HColors.muted),
        );
}
