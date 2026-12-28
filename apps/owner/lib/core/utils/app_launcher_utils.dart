import 'package:url_launcher/url_launcher.dart';

/// Opens common external targets (browser, sms, phone, maps, email).
abstract final class AppLauncherUtils {
  AppLauncherUtils._();

  static Future<bool> openInBrowser(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri(scheme: 'mailto', path: trimmed);
    return launchUrl(uri);
  }

  static Future<bool> openGmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;

    final gmailApp = Uri.parse(
      'googlegmail://co?to=${Uri.encodeComponent(trimmed)}',
    );
    if (await canLaunchUrl(gmailApp)) {
      return launchUrl(gmailApp);
    }

    final webUri = Uri.parse(
      'https://mail.google.com/mail/?view=cm&to=${Uri.encodeComponent(trimmed)}',
    );
    if (await launchUrl(webUri, mode: LaunchMode.externalApplication)) {
      return true;
    }

    return openEmail(trimmed);
  }

  static Future<bool> openPhone(String phone) async {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return false;
    final digits = trimmed.replaceAll(RegExp(r'[^\d+]+'), '');
    if (digits.isEmpty) return false;
    final uri = Uri(scheme: 'tel', path: digits);
    return launchUrl(uri);
  }

  static Future<bool> openSms(String phone, {String? body}) async {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return false;
    final digits = trimmed.replaceAll(RegExp(r'[^\d+]+'), '');
    if (digits.isEmpty) return false;
    final uri = Uri(
      scheme: 'sms',
      path: digits,
      queryParameters: body == null || body.isEmpty ? null : {'body': body},
    );
    return launchUrl(uri);
  }

  static Future<bool> openGoogleMaps({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openWhatsApp(String phone, {String? message}) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return false;

    final query = message != null && message.isNotEmpty
        ? '?text=${Uri.encodeComponent(message)}'
        : '';
    final uri = Uri.parse('https://wa.me/$digits$query');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
