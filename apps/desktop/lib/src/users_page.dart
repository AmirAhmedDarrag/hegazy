import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'form_dialog.dart';
import 'pieces.dart';
import 'user_form.dart';
import 'words.dart';

/// One line of the permissions: seeing a section, and recording in it.
const _rows = <(String, Permission, Permission?)>[
  ('البيع', Permission.salesView, Permission.salesRecord),
  ('الأجهزة والإكسسوارات', Permission.productsView, Permission.productsRecord),
  ('أسعار الشراء', Permission.costsView, null),
  ('الصيانة', Permission.repairsView, Permission.repairsRecord),
  ('فودافون كاش', Permission.vodafoneView, Permission.vodafoneRecord),
  ('إنستا باي', Permission.instapayView, Permission.instapayRecord),
  ('المكن', Permission.machinesView, Permission.machinesRecord),
  ('المناديب', Permission.agentsView, Permission.agentsRecord),
  ('النقدية', Permission.cashView, Permission.cashRecord),
  ('الآجل', Permission.creditView, Permission.creditRecord),
  ('الحركات', Permission.movementsView, null),
  ('تقفيل اليوم', Permission.closingView, Permission.closingRecord),
  ('الأرباح والتقارير', Permission.profitView, null),
];

/// The admin's page: who uses the program, and what each may do.
class UsersPage extends StatefulWidget {
  const UsersPage({super.key, required this.users, required this.admin});

  final UserBook users;
  final SignedInUser admin;

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final _all = widget.users.watchAll(by: widget.admin.id);
  String? _chosen;

  Future<void> _add() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: const DialogTitle('مستخدم جديد'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              const Text(
                'هيقدر يعمل كل حاجة ما عدا الأرباح والإعدادات، وتقدر تعدّل '
                'صلاحياته بعد الإضافة.',
              ),
              UserForm(
                action: 'إضافة',
                onSubmit: (username, name, password) async {
                  final id = await widget.users.add(
                    by: widget.admin.id,
                    username: username,
                    name: name,
                    password: password,
                  );
                  if (dialog.mounted) closeDialog(dialog, id);
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (id != null && mounted) setState(() => _chosen = id);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _all,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      final all = snapshot.data ?? const <User>[];
      final chosen = all.where((u) => u.id == _chosen).firstOrNull;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('مستخدم جديد'),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      for (final u in all)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            key: ValueKey(u.id),
                            selected: u.id == _chosen,
                            tileColor: HColors.surface,
                            selectedTileColor: HColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: u.id == _chosen
                                    ? Theme.of(context).colorScheme.primary
                                    : HColors.rule,
                                width: u.id == _chosen ? 2 : 1,
                              ),
                            ),
                            title: Text(u.name),
                            subtitle: Text(
                              u.username,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                            ),
                            trailing: u.isAdmin
                                ? const Text('الأدمن')
                                : u.active
                                ? null
                                : const Text(
                                    'موقوف',
                                    style: TextStyle(color: HColors.moneyOut),
                                  ),
                            onTap: () => setState(() => _chosen = u.id),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: chosen == null
                ? const EmptyHint(
                    'اختار مستخدم عشان تشوف صلاحياته وتعدّلها.',
                    icon: Icons.manage_accounts_outlined,
                  )
                : _UserPanel(
                    key: ValueKey(chosen.id),
                    users: widget.users,
                    adminId: widget.admin.id,
                    user: chosen,
                  ),
          ),
        ],
      );
    },
  );
}

class _UserPanel extends StatefulWidget {
  const _UserPanel({
    super.key,
    required this.users,
    required this.adminId,
    required this.user,
  });

  final UserBook users;
  final String adminId;
  final User user;

  @override
  State<_UserPanel> createState() => _UserPanelState();
}

class _UserPanelState extends State<_UserPanel> {
  Set<Permission>? _held;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final held = await widget.users.permissionsOf(widget.user.id);
    if (mounted) setState(() => _held = held);
  }

  /// Runs [work] and tells its problem, if any.
  Future<void> _try(Future<void> Function() work) async {
    try {
      await work();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(wordsFor(error))));
      await _load();
    }
  }

  void _set(Permission permission, bool on) {
    final held = on
        ? Permission.complete({..._held!, permission})
        : Permission.without(_held!, permission);
    setState(() => _held = held);
    _try(
      () =>
          widget.users.setPermissions(widget.user.id, held, by: widget.adminId),
    );
  }

  Future<void> _edit() => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => EditDialog(
      title: 'تعديل ${widget.user.name}',
      fields: [
        (label: 'الاسم', value: widget.user.name, isLatin: false),
        (label: 'اسم المستخدم', value: widget.user.username, isLatin: true),
      ],
      onSave: (typed) => widget.users.edit(
        widget.user.id,
        name: typed[0],
        username: typed[1],
        by: widget.adminId,
      ),
    ),
  );

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: 'مسح ${widget.user.name}؟',
      body:
          'هيخرج من البرنامج والموبايل في ساعتها، ومش هيقدر يدخل تاني. اللي '
          'سجّله قبل كده هيفضل باسمه. لو عايز توقفه شوية بس، استخدم «إيقاف '
          'الحساب».',
      button: 'مسح المستخدم',
    );
    if (!sure) return;
    await _try(() => widget.users.delete(widget.user.id, by: widget.adminId));
  }

  Future<void> _password() => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) => AlertDialog(
      title: DialogTitle('كلمة سر جديدة: ${widget.user.name}'),
      content: SizedBox(
        width: 380,
        child: UserForm(
          action: 'حفظ',
          asksName: false,
          asksUsername: false,
          onSubmit: (_, _, password) async {
            await widget.users.setPassword(
              widget.user.id,
              password,
              by: widget.adminId,
            );
            if (dialog.mounted) closeDialog<void>(dialog);
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final held = _held;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: HColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HColors.rule),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(user.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(width: 10),
                EditButton(onPressed: _edit),
                OutlinedButton(
                  onPressed: _password,
                  child: const Text('كلمة سر جديدة'),
                ),
                if (!user.isAdmin) ...[
                  OutlinedButton(
                    onPressed: () => _try(
                      () => widget.users.setActive(
                        user.id,
                        active: !user.active,
                        by: widget.adminId,
                      ),
                    ),
                    child: Text(user.active ? 'إيقاف الحساب' : 'تشغيل الحساب'),
                  ),
                  DeleteButton(onPressed: _delete),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (user.isAdmin)
              const Text('الأدمن يقدر يعمل كل حاجة، وصلاحياته ما بتتغيرش.')
            else if (held != null) ...[
              const _Line('القسم', Text('مشاهدة'), Text('تسجيل')),
              for (final (name, view, record) in _rows) ...[
                const Divider(height: 1),
                _Line(
                  name,
                  _box(name, 'مشاهدة', view, held),
                  record == null ? null : _box(name, 'تسجيل', record, held),
                ),
              ],
              const Divider(height: 1),
              _Line(
                'إلغاء عملية',
                null,
                _box('إلغاء عملية', 'تسجيل', Permission.cancel, held),
              ),
              const SizedBox(height: 12),
              const Text(
                'التغيير بيتحفظ لوحده وبيشتغل في ساعتها.',
                style: TextStyle(color: HColors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _box(
    String section,
    String what,
    Permission permission,
    Set<Permission> held,
  ) => Checkbox(
    key: ValueKey(permission),
    semanticLabel: '$section: $what',
    value: held.contains(permission),
    onChanged: (on) => _set(permission, on!),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.name, this.view, this.record);

  final String name;
  final Widget? view, record;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: Row(
      children: [
        Expanded(child: Text(name)),
        for (final cell in [view, record])
          SizedBox(width: 90, child: Center(child: cell)),
      ],
    ),
  );
}
