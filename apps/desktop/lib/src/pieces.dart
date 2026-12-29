import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'words.dart';

/// One of a few things to choose, large enough to be read from a distance:
/// an icon, its name, and what it means in plain words.
class BigChoice extends StatelessWidget {
  const BigChoice({
    super.key,
    required this.icon,
    required this.label,
    this.about,
    this.selected = false,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? about;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: 0.08),
                HColors.surface,
              )
            : HColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? colors.primary : HColors.rule,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 12,
              children: [
                IconGround(icon),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (about case final about?)
                        Text(
                          about,
                          style: const TextStyle(
                            fontSize: 13,
                            color: HColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Its children side by side, all of one width and height, in as many rows as
/// they need.
class EvenGrid extends StatelessWidget {
  const EvenGrid({super.key, required this.least, required this.children});

  /// The narrowest a child may be.
  final double least;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      const gap = 12.0;
      final fit = ((space.maxWidth + gap) / (least + gap)).floor();
      final across = fit.clamp(1, children.isEmpty ? 1 : children.length);
      return Column(
        spacing: gap,
        children: [
          for (var i = 0; i < children.length; i += across)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (var j = i; j < i + across; j++)
                    Expanded(
                      child: j < children.length
                          ? children[j]
                          : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// An icon on a light ground of the shop's colour.
class IconGround extends StatelessWidget {
  const IconGround(this.icon, {super.key, this.size = 42});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

/// What to do in a place that is still empty.
class EmptyHint extends StatelessWidget {
  const EmptyHint(this.words, {super.key, required this.icon, this.action});

  final String words;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          IconGround(icon, size: 72),
          Text(
            words,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: HColors.muted),
          ),
          ?action,
        ],
      ),
    ),
  );
}

class EditButton extends StatelessWidget {
  const EditButton({super.key, required this.onPressed, this.label = 'تعديل'});

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.edit_outlined, size: 18),
    label: Text(label),
  );
}

/// Deletes or takes back; it always asks first.
class DeleteButton extends StatelessWidget {
  const DeleteButton({
    super.key,
    required this.onPressed,
    this.label = 'مسح',
    this.icon = Icons.delete_outline,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: HColors.moneyOut),
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

/// Where a repair stands. One that waits for its owner stands out.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final RepairStatus status;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final (ground, text) = switch (status) {
      RepairStatus.ready => (color, Colors.white),
      RepairStatus.received => (color.withValues(alpha: 0.12), color),
      _ => (HColors.page, HColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        wordsForStatus(status),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

IconData iconForKind(OperationKind kind) => switch (kind) {
  OperationKind.opening => Icons.flag_outlined,
  OperationKind.walletIn => Icons.call_received,
  OperationKind.walletOut => Icons.call_made,
  OperationKind.machineService => Icons.receipt_outlined,
  OperationKind.cardWithdrawal => Icons.credit_card,
  OperationKind.machineTopUp => Icons.add_card,
  OperationKind.agentTopUp => Icons.person_add_alt,
  OperationKind.agentPayment => Icons.payments_outlined,
  OperationKind.creditCollection => Icons.volunteer_activism_outlined,
  OperationKind.cashIn => Icons.add,
  OperationKind.cashOut => Icons.remove,
  OperationKind.goodsPurchase => Icons.inventory_2_outlined,
  OperationKind.sale => Icons.shopping_cart_outlined,
  OperationKind.saleReturn => Icons.assignment_return_outlined,
  OperationKind.repairPayment ||
  OperationKind.repairRefund => Icons.build_outlined,
  OperationKind.adjustment => Icons.balance,
  OperationKind.cancellation => Icons.undo,
};

IconData iconForAction(UserAction action) => switch (action) {
  UserAction.signedIn => Icons.login,
  UserAction.itemAdded ||
  UserAction.accountAdded ||
  UserAction.customerAdded ||
  UserAction.userAdded => Icons.add,
  UserAction.itemDeleted ||
  UserAction.repairDeleted ||
  UserAction.accountDeleted ||
  UserAction.customerDeleted ||
  UserAction.userDeleted => Icons.delete_outline,
  UserAction.itemStopped ||
  UserAction.accountClosed ||
  UserAction.userStopped => Icons.pause,
  UserAction.itemResumed ||
  UserAction.accountOpened ||
  UserAction.userResumed => Icons.play_arrow_outlined,
  _ => Icons.edit_outlined,
};
