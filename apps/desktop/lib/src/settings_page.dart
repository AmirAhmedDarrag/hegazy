import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/server.dart';
import 'package:material_ui/material_ui.dart';

import 'accounts_page.dart';
import 'backup_page.dart';
import 'drive_page.dart';
import 'import_page.dart';
import 'license_page.dart';
import 'phone_host.dart';
import 'phones_page.dart';
import 'pieces.dart';
import 'printing_page.dart';
import 'users_page.dart';

enum SettingsPart {
  accounts(
    'الخطوط والمكن والمناديب',
    'ضيف خطوطك ومكنك ومناديبك، واكتب رصيد أول المدة',
    Icons.account_balance_wallet_outlined,
  ),
  excel(
    'استيراد من إكسل',
    'املا شيت واحد ودخّل كل بياناتك مرة واحدة',
    Icons.table_view_outlined,
  ),
  users(
    'المستخدمين والصلاحيات',
    'ضيف موظف، وحدد يشوف إيه ويسجّل إيه',
    Icons.groups_outlined,
  ),
  printing(
    'المحل والطابعات',
    'اسم المحل واللوجو واللون، والفاتورة والملصقات',
    Icons.storefront_outlined,
  ),
  phones(
    'الموبايلات',
    'اربط موبايل موظف بـQR عشان يسجّل من عليه',
    Icons.smartphone_outlined,
  ),
  owner(
    'صاحب المحل وDrive',
    'متابعة المحل من أي مكان، ونسخة على Google Drive',
    Icons.add_to_drive,
  ),
  backups(
    'النسخ الاحتياطي',
    'احفظ نسخة من بياناتك، أو رجّع نسخة قديمة',
    Icons.backup_outlined,
  ),
  license('التفعيل', 'مدة تفعيل البرنامج على الكمبيوتر ده', Icons.key_outlined);

  const SettingsPart(this.title, this.about, this.icon);
  final String title, about;
  final IconData icon;
}

/// The admin's settings: all the parts, then one of them at a time.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.users,
    required this.admin,
    required this.ledger,
    required this.book,
    required this.shop,
    required this.phones,
    required this.imports,
    this.backups,
    this.host,
    this.drive,
    this.part,
  });

  final UserBook users;
  final SignedInUser admin;
  final Ledger ledger;
  final AccountBook book;
  final ShopBook shop;
  final PhoneBook phones;
  final ImportBook imports;
  final Backups? backups;
  final PhoneHost? host;
  final DriveKeeper? drive;

  /// The one to begin with.
  final SettingsPart? part;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late var _part = widget.part;

  bool _has(SettingsPart part) => switch (part) {
    SettingsPart.phones => widget.host != null,
    SettingsPart.owner => widget.host != null && widget.drive != null,
    SettingsPart.backups => widget.backups != null,
    SettingsPart.license => LicenseScope.of(context) != null,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final part = _part;
    if (part == null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16),
        child: EvenGrid(
          least: 300,
          children: [
            for (final p in SettingsPart.values)
              if (_has(p))
                BigChoice(
                  icon: p.icon,
                  label: p.title,
                  about: p.about,
                  onTap: () => setState(() => _part = p),
                ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Row(
          spacing: 14,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => _part = null),
              icon: const Icon(Icons.arrow_back),
              label: const Text('كل الإعدادات'),
            ),
            Text(part.title, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        Expanded(child: _content(part)),
      ],
    );
  }

  Widget _content(SettingsPart part) => switch (part) {
    SettingsPart.users => UsersPage(users: widget.users, admin: widget.admin),
    SettingsPart.accounts => AccountsPage(
      ledger: widget.ledger,
      book: widget.book,
    ),
    SettingsPart.excel => ImportPage(book: widget.imports),
    SettingsPart.printing => PrintingPage(
      shop: widget.shop,
      admin: widget.admin,
    ),
    SettingsPart.phones => PhonesPage(
      host: widget.host!,
      phones: widget.phones,
      admin: widget.admin,
    ),
    SettingsPart.owner => OwnerPage(
      host: widget.host!,
      drive: widget.drive!,
      phones: widget.phones,
      admin: widget.admin,
    ),
    SettingsPart.license => LicenseSettings(
      licensing: LicenseScope.of(context)!,
    ),
    SettingsPart.backups => BackupPage(
      backups: widget.backups!,
      drive: widget.drive,
      admin: widget.admin,
    ),
  };
}
