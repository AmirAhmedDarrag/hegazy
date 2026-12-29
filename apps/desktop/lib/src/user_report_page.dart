import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'days_choice.dart';
import 'money_page.dart';
import 'pieces.dart';
import 'words.dart';

/// All that each user did: totals first, then one thing after another.
class UserReportPage extends StatefulWidget {
  const UserReportPage({
    super.key,
    required this.users,
    required this.admin,
    required this.activity,
  });

  final UserBook users;
  final SignedInUser admin;
  final ActivityBook activity;

  @override
  State<UserReportPage> createState() => _UserReportPageState();
}

class _UserReportPageState extends State<UserReportPage> {
  late final _users = widget.users.watchAll(by: widget.admin.id);
  late String _who = widget.admin.id;
  var _days = ChosenDays(Period.today);
  late var _report = _follow();

  Stream<UserReport> _follow() =>
      widget.activity.watch(_who, from: _days.from!, to: _days.to);

  void _show({String? who, ChosenDays? days}) => setState(() {
    _who = who ?? _who;
    _days = days ?? _days;
    _report = _follow();
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      const SizedBox(height: 0),
      Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StreamBuilder(
            stream: _users,
            builder: (context, all) => DropdownMenu<String>(
              key: ValueKey(all.hasData),
              width: 240,
              menuHeight: 360,
              initialSelection: _who,
              label: const Text('المستخدم'),
              leadingIcon: const Icon(Icons.person_outline),
              onSelected: (id) => _show(who: id),
              dropdownMenuEntries: [
                for (final u in all.data ?? const <User>[])
                  DropdownMenuEntry(
                    value: u.id,
                    label: u.active ? u.name : '${u.name} (موقوف)',
                  ),
              ],
            ),
          ),
          DaysChoice(
            chosen: _days,
            onChosen: (days) => _show(days: days),
          ),
        ],
      ),
      Expanded(
        child: StreamBuilder(
          stream: _report,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(wordsFor(snapshot.error!));
            if (!snapshot.hasData) return const SizedBox();
            return _content(snapshot.requireData);
          },
        ),
      ),
    ],
  );

  Widget _content(UserReport r) {
    if (r.done.isEmpty) {
      return const EmptyHint(
        'ما سجّلش حاجة في المدة دي.',
        icon: Icons.event_busy_outlined,
      );
    }
    final totals = [
      for (final t in r.totals)
        (iconForKind(t.kind), wordsForKind(t.kind), t.count, t.amount),
      if (r.repairsTaken > 0)
        (Icons.build_outlined, 'أجهزة استلمها للصيانة', r.repairsTaken, null),
      if (r.repairsDelivered > 0)
        (
          Icons.check_circle_outline,
          'أجهزة سلّمها من الصيانة',
          r.repairsDelivered,
          null,
        ),
      if (r.cancellations > 0)
        (Icons.undo, 'عمليات لغاها', r.cancellations, null),
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: EvenGrid(
            least: 210,
            children: [
              for (final (icon, label, count, amount) in totals)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HColors.rule),
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      IconGround(icon),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: const TextStyle(color: HColors.muted),
                            ),
                            if (amount == null)
                              Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            else ...[
                              Amount(amount, size: 20),
                              Text('عدد: $count'),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(top: 24, bottom: 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              r.done.length == ActivityBook.limit
                  ? 'أحدث ${r.done.length} حاجة عملها. قصّر المدة عشان تشوف الأقدم'
                  : 'كل اللي عمله: ${r.done.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        DecoratedSliver(
          decoration: BoxDecoration(
            color: HColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: HColors.rule),
          ),
          sliver: SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverList.separated(
              itemCount: r.done.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) => _row(r.done[i]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(Activity a) {
    final (icon, title, about, amount) = switch (a) {
      MoneyActivity() => (
        iconForKind(a.kind),
        [
          a.undoes == null
              ? wordsForKind(a.kind)
              : 'إلغاء ${wordsForKind(a.undoes!)}',
          if (a.cancelled) '(ملغية)',
        ].join(' '),
        [a.account, ?a.note].join(' · '),
        a.amount,
      ),
      GoodsActivity() => (
        Icons.inventory_2_outlined,
        wordsForReason(a.reason),
        ['${a.item} × \u2066${a.quantity}\u2069', ?a.note].join(' · '),
        null,
      ),
      RepairActivity() => (
        Icons.build_outlined,
        'صيانة: ${wordsForRepair(a.event)}',
        a.repair,
        null,
      ),
      ClosingActivity() => (Icons.lock_outline, 'قفل اليوم', null, null),
      OtherActivity() => (
        iconForAction(a.action),
        wordsForAction(a.action),
        a.action == UserAction.signedIn ? null : a.subject,
        null,
      ),
    };
    final faded = a is MoneyActivity && a.cancelled;
    return Row(
      spacing: 14,
      children: [
        IconGround(icon, size: 34),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: faded ? HColors.muted : null,
                ),
              ),
              if (about != null && about.isNotEmpty)
                Text(about, style: const TextStyle(color: HColors.muted)),
            ],
          ),
        ),
        if (amount != null) Amount(amount, signed: !faded),
        SizedBox(
          width: 150,
          child: Text(
            wordsForTime(a.at),
            textAlign: TextAlign.end,
            style: const TextStyle(color: HColors.muted),
          ),
        ),
      ],
    );
  }
}
