import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'backup_page.dart';
import 'closing_page.dart';
import 'credit_page.dart';
import 'home_page.dart';
import 'license_page.dart';
import 'money_page.dart';
import 'movements_page.dart';

import 'package:fonkhana_link/server.dart';

import 'phone_host.dart';
import 'products_page.dart';
import 'repairs_page.dart';
import 'reports_page.dart';
import 'sales_page.dart';
import 'settings_page.dart';
import 'shop_scope.dart';
import 'user_report_page.dart';

/// The sections of the program, in the order of the side menu.
enum Section {
  home('الرئيسية', 'المحل واقف فين دلوقتي', Icons.home_outlined),
  sales(
    'البيع',
    'بيع أجهزة وإكسسوارات، والفواتير والمرتجع',
    Icons.shopping_cart_outlined,
    needs: [Permission.salesView],
    heading: 'شغل كل يوم',
  ),
  wallets(
    'فودافون كاش وإنستا باي',
    'استقبال وإرسال التحويلات على خطوطك',
    Icons.phone_android_outlined,
    needs: [Permission.vodafoneView, Permission.instapayView],
  ),
  machines(
    'المكن',
    'خدمات وفواتير وسحب فيزا من المكن',
    Icons.point_of_sale_outlined,
    needs: [Permission.machinesView],
  ),
  repairs(
    'الصيانة',
    'استلام الأجهزة وتسليمها، واللي مدفوع واللي باقي',
    Icons.build_outlined,
    needs: [Permission.repairsView],
  ),
  products(
    'الأجهزة والإكسسوارات',
    'الأصناف وأسعارها والكمية اللي في المحل',
    Icons.inventory_2_outlined,
    needs: [Permission.productsView],
  ),
  cash(
    'النقدية',
    'مصاريف أو فلوس دخلت الدرج أو خرجت منه',
    Icons.payments_outlined,
    needs: [Permission.cashView],
    heading: 'الفلوس',
  ),
  credit(
    'الآجل',
    'مين عليه فلوس، وتحصيلها منه',
    Icons.schedule_outlined,
    needs: [Permission.creditView],
  ),
  agents(
    'المناديب',
    'شحن المكن من المندوب، والدفع له',
    Icons.groups_outlined,
    needs: [Permission.agentsView],
  ),
  movements(
    'الحركات',
    'كل عملية اتسجلت: دوّر عليها، عدّلها، أو الغيها',
    Icons.receipt_long_outlined,
    needs: [Permission.movementsView],
    heading: 'المتابعة',
  ),
  closing(
    'تقفيل اليوم',
    'عدّ الفلوس آخر اليوم وقارنها بالبرنامج',
    Icons.lock_outline,
    needs: [Permission.closingView],
  ),
  reports(
    'الأرباح والتقارير',
    'المحل كسب كام ومن إيه',
    Icons.bar_chart_outlined,
    needs: [Permission.profitView],
  ),
  staff(
    'شغل الموظفين',
    'كل مستخدم باع إيه، وسجّل إيه، وغيّر إيه',
    Icons.badge_outlined,
    needs: [],
  ),
  settings(
    'الإعدادات',
    'اختار اللي عايز تظبطه',
    Icons.settings_outlined,
    needs: [],
  );

  /// Any of [needs] opens it. Null: everyone's. Empty: the admin's alone.
  const Section(this.label, this.about, this.icon, {this.needs, this.heading});
  final String label, about;

  /// Over the first of a group in the side menu.
  final String? heading;
  final IconData icon;
  final List<Permission>? needs;

  bool isFor(SignedInUser user) =>
      user.isAdmin || (needs?.any(user.can) ?? true);
}

class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.user,
    required this.db,
    required this.users,
    required this.onSignOut,
    this.backups,
    this.host,
    this.drive,
  });

  final SignedInUser user;
  final FonkhanaDatabase db;
  final UserBook users;
  final VoidCallback onSignOut;
  final Backups? backups;
  final PhoneHost? host;
  final DriveKeeper? drive;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late final _ledger = Ledger(widget.db, userId: widget.user.id);
  late final _book = AccountBook(widget.db, userId: widget.user.id);
  late final _sales = SaleBook(widget.db, userId: widget.user.id);
  late final _repairs = RepairBook(widget.db, userId: widget.user.id);
  late final _stock = StockBook(widget.db, userId: widget.user.id);
  late final _shop = ShopBook(widget.db);
  late final _phones = PhoneBook(widget.db);
  late final _days = DayBook(widget.db, userId: widget.user.id);
  late final _reports = ReportBook(widget.db, userId: widget.user.id);
  late final _activity = ActivityBook(widget.db, userId: widget.user.id);
  late final _imports = ImportBook(widget.db, userId: widget.user.id);
  var _chosen = Section.home;

  /// What the section opens with. [_opened] counts the times it was asked for,
  /// so that the page begins again each time.
  OperationKind? _start;
  SettingsPart? _part;
  var _opened = 0;

  void _open(Section section, {OperationKind? start, SettingsPart? part}) =>
      setState(() {
        _chosen = section;
        _start = start;
        _part = part;
        _opened++;
      });

  /// Home, once the chosen section is taken from the user.
  Section get _section => _chosen.isFor(widget.user) ? _chosen : Section.home;

  /// These stay as they were left while another section is open: a sale that
  /// was begun, and money that was counted.
  static const _kept = {Section.sales, Section.closing};
  final _visited = <Section>{};

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    if (_kept.contains(_section)) _visited.add(_section);
    return Scaffold(
      body: Row(
        children: [
          Material(
            color: colors.inverseSurface,
            child: SizedBox(
              width: 250,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: _ShopName(ShopScope.of(context)),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final (heading, sections) in _menu()) ...[
                          if (heading != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 16,
                                top: 10,
                                bottom: 2,
                              ),
                              child: Text(
                                heading,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          for (final s in sections) _item(s),
                        ],
                      ],
                    ),
                  ),
                  if (Section.settings.isFor(widget.user))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                      child: _item(Section.settings),
                    ),
                  const Divider(color: Colors.white24, height: 1),
                  ListTile(
                    textColor: Colors.white,
                    iconColor: Colors.white,
                    title: Text(
                      widget.user.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'خروج',
                      icon: const Icon(Icons.logout),
                      onPressed: widget.onSignOut,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LicenseReminder(),
                  Text(_section.label, style: type.headlineMedium),
                  Text(
                    _section.about,
                    style: type.bodyMedium?.copyWith(color: HColors.muted),
                  ),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final s in _visited)
                          if (s.isFor(widget.user))
                            Offstage(
                              key: ValueKey('kept ${s.name}'),
                              offstage: s != _section,
                              child: ExcludeFocus(
                                excluding: s != _section,
                                child: _page(s),
                              ),
                            ),
                        if (!_kept.contains(_section)) _page(_section),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// What the user may open, group by group. A heading stays when the first of
  /// its group is taken from them.
  List<(String?, List<Section>)> _menu() {
    final groups = <(String?, List<Section>)>[];
    for (final s in Section.values) {
      if (s == Section.settings) continue;
      if (groups.isEmpty || s.heading != null) groups.add((s.heading, []));
      if (s.isFor(widget.user)) groups.last.$2.add(s);
    }
    return groups.where((g) => g.$2.isNotEmpty).toList();
  }

  Widget _item(Section s) => ListTile(
    key: ValueKey(s),
    dense: true,
    visualDensity: const VisualDensity(vertical: -3),
    selected: s == _section,
    selectedTileColor: Colors.white,
    selectedColor: Theme.of(context).colorScheme.inverseSurface,
    textColor: Colors.white,
    iconColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    leading: Icon(s.icon),
    title: Text(s.label, style: const TextStyle(fontSize: 15)),
    // Pressed again, the settings show all their parts.
    onTap: () => s == _section && s != Section.settings ? null : _open(s),
  );

  Widget _page(Section section) => switch (section) {
    Section.wallets => _money(const {AccountKind.line, AccountKind.instapay}),
    Section.machines => _money(const {AccountKind.machine}),
    Section.agents => _money(const {AccountKind.agent}),
    Section.credit => CreditPage(
      user: widget.user,
      ledger: _ledger,
      book: _book,
    ),
    Section.cash => _money(const {AccountKind.drawer}),
    Section.sales => SalesPage(
      user: widget.user,
      sales: _sales,
      stock: _stock,
      book: _book,
      ledger: _ledger,
      shown: section == _section,
    ),
    Section.repairs => RepairsPage(
      key: ValueKey('repairs $_opened'),
      user: widget.user,
      repairs: _repairs,
      receives: _start == OperationKind.repairPayment,
    ),
    Section.products => ProductsPage(user: widget.user, stock: _stock),
    Section.movements => MovementsPage(
      user: widget.user,
      ledger: _ledger,
      days: _days,
    ),
    Section.closing => ClosingPage(user: widget.user, days: _days),
    Section.staff => UserReportPage(
      users: widget.users,
      admin: widget.user,
      activity: _activity,
    ),
    Section.settings => SettingsPage(
      key: ValueKey('settings $_opened'),
      part: _part,
      imports: _imports,
      users: widget.users,
      admin: widget.user,
      ledger: _ledger,
      book: _book,
      shop: _shop,
      phones: _phones,
      backups: widget.backups,
      host: widget.host,
      drive: widget.drive,
    ),
    Section.reports => ReportsPage(reports: _reports),
    Section.home => HomePage(
      user: widget.user,
      ledger: _ledger,
      book: _book,
      repairs: _repairs,
      days: _days,
      reports: _reports,
      stock: _stock,
      users: widget.users,
      onOpen: _open,
    ),
  };

  Widget _money(Set<AccountKind> kinds) => MoneyPage(
    key: ValueKey('${_section.name} $_opened'),
    kinds: kinds,
    start: _start,
    onAdd: widget.user.isAdmin
        ? () => _open(Section.settings, part: SettingsPart.accounts)
        : null,
    user: widget.user,
    ledger: _ledger,
    book: _book,
  );
}

/// The shop's own logo and name over the menu; the program's until it has them.
class _ShopName extends StatelessWidget {
  const _ShopName(this.shop);

  final ShopSettings shop;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final named = shop.name.isNotEmpty;
    return Row(
      spacing: 12,
      children: [
        if (shop.logo case final logo?)
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.memory(
              logo,
              fit: BoxFit.contain,
              gaplessPlayback: true,
            ),
          )
        else
          FonkhanaMark(size: 48, color: Theme.of(context).colorScheme.primary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                named ? shop.name : 'فون خانة',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (named ? type.titleMedium : type.headlineSmall)
                    ?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (named)
                Text(
                  'فون خانة',
                  style: type.bodySmall?.copyWith(color: Colors.white70),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
