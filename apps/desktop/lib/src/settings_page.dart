import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

import 'accounts_page.dart';
import 'backup_page.dart';

import 'package:fonkhana_link/server.dart';

import 'drive_page.dart';
import 'license_page.dart';
import 'phone_host.dart';
import 'phones_page.dart';
import 'printing_page.dart';
import 'users_page.dart';

enum _Part { users, accounts, printing, phones, owner, backups, license }

/// The admin's settings, one part at a time.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.users,
    required this.admin,
    required this.ledger,
    required this.book,
    required this.shop,
    required this.phones,
    this.backups,
    this.host,
    this.drive,
  });

  final UserBook users;
  final SignedInUser admin;
  final Ledger ledger;
  final AccountBook book;
  final ShopBook shop;
  final PhoneBook phones;
  final Backups? backups;
  final PhoneHost? host;
  final DriveKeeper? drive;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  var _part = _Part.users;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 12),
      SegmentedButton(
        showSelectedIcon: false,
        segments: [
          const ButtonSegment(
            value: _Part.users,
            label: Text('المستخدمين والصلاحيات'),
          ),
          const ButtonSegment(
            value: _Part.accounts,
            label: Text('الخطوط والمكن والمناديب'),
          ),
          const ButtonSegment(
            value: _Part.printing,
            label: Text('المحل والطابعات'),
          ),
          if (widget.host != null)
            const ButtonSegment(value: _Part.phones, label: Text('الموبايلات')),
          if (widget.host != null && widget.drive != null)
            const ButtonSegment(
              value: _Part.owner,
              label: Text('صاحب المحل وDrive'),
            ),
          if (widget.backups != null)
            const ButtonSegment(
              value: _Part.backups,
              label: Text('النسخ الاحتياطي'),
            ),
          if (LicenseScope.of(context) != null)
            const ButtonSegment(value: _Part.license, label: Text('التفعيل')),
        ],
        selected: {_part},
        onSelectionChanged: (chosen) => setState(() => _part = chosen.single),
      ),
      Expanded(
        child: switch (_part) {
          _Part.users => UsersPage(users: widget.users, admin: widget.admin),
          _Part.accounts => AccountsPage(
            ledger: widget.ledger,
            book: widget.book,
          ),
          _Part.printing => PrintingPage(
            shop: widget.shop,
            admin: widget.admin,
          ),
          _Part.phones => PhonesPage(
            host: widget.host!,
            phones: widget.phones,
            admin: widget.admin,
          ),
          _Part.owner => OwnerPage(
            host: widget.host!,
            drive: widget.drive!,
            phones: widget.phones,
            admin: widget.admin,
          ),
          _Part.license => LicenseSettings(
            licensing: LicenseScope.of(context)!,
          ),
          _Part.backups => BackupPage(
            backups: widget.backups!,
            drive: widget.drive,
            admin: widget.admin,
          ),
        },
      ),
    ],
  );
}
