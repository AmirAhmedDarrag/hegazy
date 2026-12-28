import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';

import 'backup_page.dart';
import 'closing_page.dart';
import 'credit_page.dart';
import 'home_page.dart';
import 'license_page.dart';
import 'money_page.dart';
import 'movements_page.dart';

import 'package:hegazy_link/server.dart';

import 'phone_host.dart';
import 'products_page.dart';
import 'repairs_page.dart';
import 'reports_page.dart';
import 'sales_page.dart';
import 'settings_page.dart';

/// The sections of the program, in the order of the side menu.
enum Section {
  home('الرئيسية', Icons.home_outlined),
  wallets('فودافون كاش وإنستا باي', Icons.phone_android_outlined, [
    Permission.vodafoneView,
    Permission.instapayView,
  ]),
  machines('المكن', Icons.point_of_sale_outlined, [Permission.machinesView]),
  agents('المناديب', Icons.groups_outlined, [Permission.agentsView]),
  cash('النقدية', Icons.payments_outlined, [Permission.cashView]),
  credit('الآجل', Icons.schedule_outlined, [Permission.creditView]),
  sales('البيع', Icons.shopping_cart_outlined, [Permission.salesView]),
  products('الأجهزة والإكسسوارات', Icons.inventory_2_outlined, [
    Permission.productsView,
  ]),
  repairs('الصيانة', Icons.build_outlined, [Permission.repairsView]),
  movements('الحركات', Icons.receipt_long_outlined, [Permission.movementsView]),
  closing('تقفيل اليوم', Icons.lock_outline, [Permission.closingView]),
  reports('الأرباح والتقارير', Icons.bar_chart_outlined, [
    Permission.profitView,
  ]),
  settings('الإعدادات', Icons.settings_outlined, []);

  /// Any of [needs] opens it. Null: everyone's. Empty: the admin's alone.
  const Section(this.label, this.icon, [this.needs]);
  final String label;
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
  final HegazyDatabase db;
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
  var _chosen = Section.home;

  /// Home, once the chosen section is taken from the user.
  Section get _section => _chosen.isFor(widget.user) ? _chosen : Section.home;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: Row(
        children: [
          Material(
            color: HColors.navy,
            child: SizedBox(
              width: 250,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      spacing: 12,
                      children: [
                        const HegazyMark(size: 48),
                        Text(
                          'حجازي',
                          style: type.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final s in Section.values)
                          if (s.isFor(widget.user))
                            ListTile(
                              key: ValueKey(s),
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              selected: s == _section,
                              selectedTileColor: Colors.white,
                              selectedColor: HColors.navy,
                              textColor: Colors.white,
                              iconColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              leading: Icon(s.icon),
                              title: Text(
                                s.label,
                                style: const TextStyle(fontSize: 15),
                              ),
                              onTap: () => setState(() => _chosen = s),
                            ),
                      ],
                    ),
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
                  Expanded(
                    child: switch (_section) {
                      Section.wallets => _money(const {
                        AccountKind.line,
                        AccountKind.instapay,
                      }),
                      Section.machines => _money(const {AccountKind.machine}),
                      Section.agents => _money(const {AccountKind.agent}),
                      Section.credit => CreditPage(
                        user: widget.user,
                        ledger: _ledger,
                      ),
                      Section.cash => _money(const {AccountKind.drawer}),
                      Section.sales => SalesPage(
                        user: widget.user,
                        sales: _sales,
                        stock: _stock,
                        book: _book,
                        ledger: _ledger,
                      ),
                      Section.repairs => RepairsPage(
                        user: widget.user,
                        repairs: _repairs,
                      ),
                      Section.products => ProductsPage(
                        user: widget.user,
                        stock: _stock,
                      ),
                      Section.movements => MovementsPage(
                        user: widget.user,
                        ledger: _ledger,
                        days: _days,
                      ),
                      Section.closing => ClosingPage(
                        user: widget.user,
                        days: _days,
                      ),
                      Section.settings => SettingsPage(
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
                        onOpen: (s) => setState(() => _chosen = s),
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _money(Set<AccountKind> kinds) => MoneyPage(
    key: ValueKey(_section.name),
    kinds: kinds,
    user: widget.user,
    ledger: _ledger,
    book: _book,
  );
}
