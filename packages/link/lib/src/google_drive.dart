import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

enum DriveProblem {
  /// This copy of the program was built without Google's client.
  notSetUp,
  offline,

  /// The person closed Google's page, or said no.
  refused,

  /// Google does not know the program any more: it has to be connected again.
  signedOut,
  full,
  failed,

  /// Not the recovery code of this copy.
  wrongCode,
}

class DriveException implements Exception {
  const DriveException(this.problem, [this.detail = '']);
  final DriveProblem problem;
  final String detail;

  @override
  String toString() => 'DriveException: ${problem.name} $detail';
}

/// The program as Google knows it, and where Google is.
class DriveClient {
  const DriveClient({
    required this.id,
    required this.secret,
    this.signIn = 'https://accounts.google.com/o/oauth2/v2/auth',
    this.token = 'https://oauth2.googleapis.com',
    this.api = 'https://www.googleapis.com',
  });

  final String id, secret;
  final String signIn, token, api;

  bool get isSetUp => id.isNotEmpty;
}

typedef DriveFile = ({String id, String name, DateTime at, String? resource});

/// The shop's Google account. The program sees only the files it made itself.
class GoogleDrive {
  GoogleDrive(this._client, this.refreshToken);

  static const _scope = 'https://www.googleapis.com/auth/drive.file';

  final DriveClient _client;
  final String refreshToken;
  final _http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  String? _access;
  DateTime _until = DateTime(0);

  void close() => _http.close(force: true);

  /// Connecting ---------------------------------------------------------------

  /// Asks the person in their browser, and waits for Google's answer to come
  /// back to this computer.
  static Future<GoogleDrive> connect(
    DriveClient client, {
    required Future<void> Function(Uri page) browser,
    Future<void>? cancelled,
    Duration wait = const Duration(minutes: 5),
  }) async {
    if (!client.isSetUp) throw const DriveException(DriveProblem.notSetUp);
    final back = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      final random = Random.secure();
      String secret() => base64Url
          .encode([for (var i = 0; i < 48; i++) random.nextInt(256)])
          .replaceAll('=', '');
      final verifier = secret(), state = secret();
      final redirect = 'http://127.0.0.1:${back.port}';
      final code = _codeFrom(back, state);
      // Waited for below, or never when the browser does not open.
      unawaited(code.then<void>((_) {}, onError: (_) {}));
      await browser(
        Uri.parse(client.signIn).replace(
          queryParameters: {
            'client_id': client.id,
            'redirect_uri': redirect,
            'response_type': 'code',
            'scope': _scope,
            'state': state,
            'code_challenge': base64Url
                .encode(sha256.convert(ascii.encode(verifier)).bytes)
                .replaceAll('=', ''),
            'code_challenge_method': 'S256',
            // Without it Google gives no lasting token the second time.
            'access_type': 'offline',
            'prompt': 'consent',
          },
        ),
      );
      final got = await Future.any([
        code.timeout(
          wait,
          onTimeout: () => throw const DriveException(DriveProblem.refused),
        ),
        ?cancelled?.then<String>(
          (_) => throw const DriveException(DriveProblem.refused),
        ),
      ]);
      final made = GoogleDrive(client, '');
      try {
        final answer = await made._ask(
          'POST',
          '${client.token}/token',
          form: {
            'client_id': client.id,
            'client_secret': client.secret,
            'code': got,
            'code_verifier': verifier,
            'grant_type': 'authorization_code',
            'redirect_uri': redirect,
          },
        );
        // The person may leave the box for the files unticked.
        if (!'${answer['scope']}'.contains(_scope) ||
            answer['refresh_token'] is! String) {
          throw const DriveException(DriveProblem.refused);
        }
        return GoogleDrive(client, answer['refresh_token']! as String)
          .._took(answer);
      } finally {
        made.close();
      }
    } finally {
      await back.close(force: true);
    }
  }

  static Future<String> _codeFrom(HttpServer back, String state) async {
    await for (final request in back) {
      final asked = request.uri.queryParameters;
      final ours = asked['state'] == state;
      final code = ours ? asked['code'] : null;
      request.response
        ..statusCode = ours ? 200 : 404
        ..headers.contentType = ContentType.html;
      if (ours) {
        request.response.write(
          '<!doctype html><html dir="rtl" lang="ar"><meta charset="utf-8">'
          '<title>فون خانة</title><body style="font:22px sans-serif;'
          'text-align:center;padding-top:20vh">'
          '${code != null ? 'تمام. ارجع لبرنامج فون خانة.' : 'الربط ما تمش. ارجع لبرنامج فون خانة وجرّب تاني.'}'
          '</body></html>',
        );
      }
      await request.response.close();
      if (code != null) return code;
      if (ours) throw const DriveException(DriveProblem.refused);
    }
    throw const DriveException(DriveProblem.refused);
  }

  /// Gives the permission back to Google.
  Future<void> leave() =>
      _ask('POST', '${_client.token}/revoke', form: {'token': refreshToken});

  void _took(Map<String, Object?> answer) {
    _access = answer['access_token']! as String;
    _until = DateTime.now().add(
      Duration(seconds: (answer['expires_in']! as int) - 60),
    );
  }

  Future<String> _token() async {
    if (_access case final access? when DateTime.now().isBefore(_until)) {
      return access;
    }
    _took(
      await _ask(
        'POST',
        '${_client.token}/token',
        form: {
          'client_id': _client.id,
          'client_secret': _client.secret,
          'refresh_token': refreshToken,
          'grant_type': 'refresh_token',
        },
      ),
    );
    return _access!;
  }

  /// Files --------------------------------------------------------------------

  static const _fields = 'id,name,modifiedTime,resourceKey';

  Future<String> email() async {
    final about = await _ask(
      'GET',
      '${_client.api}/drive/v3/about?fields=user(emailAddress)',
      signed: true,
    );
    return (about['user']! as Map)['emailAddress'] as String? ?? '';
  }

  /// Puts [content] in Drive, in place of [id] when it is given. A file that
  /// is not there any more throws [DriveFileGone].
  Future<DriveFile> put(
    File content, {
    String? id,
    required String name,
    required String kind,
  }) async {
    final length = await content.length();
    late final String place;
    await _ask(
      id == null ? 'POST' : 'PATCH',
      '${_client.api}/upload/drive/v3/files${id == null ? '' : '/$id'}'
      '?uploadType=resumable&fields=$_fields',
      signed: true,
      json: {
        'name': name,
        if (id == null) 'appProperties': {'kind': kind},
      },
      headers: {
        'X-Upload-Content-Type': 'application/octet-stream',
        'X-Upload-Content-Length': '$length',
      },
      onHeaders: (h) => place = h.value('location')!,
    );
    return _file(await _ask('PUT', place, content: content));
  }

  /// Lets whoever has the file's address read it.
  Future<void> share(String id) => _ask(
    'POST',
    '${_client.api}/drive/v3/files/$id/permissions',
    signed: true,
    json: {'role': 'reader', 'type': 'anyone', 'allowFileDiscovery': false},
  );

  /// Newest first.
  Future<List<DriveFile>> all(String kind) async {
    final found = <DriveFile>[];
    String? page;
    do {
      final answer = await _ask(
        'GET',
        Uri.parse('${_client.api}/drive/v3/files')
            .replace(
              queryParameters: {
                'q':
                    "appProperties has { key='kind' and value='$kind' } "
                    'and trashed = false',
                'fields': 'nextPageToken,files($_fields)',
                'orderBy': 'name desc',
                'pageSize': '100',
                'pageToken': ?page,
              },
            )
            .toString(),
        signed: true,
      );
      found.addAll([
        for (final f in answer['files']! as List)
          _file(f as Map<String, Object?>),
      ]);
      page = answer['nextPageToken'] as String?;
    } while (page != null);
    return found;
  }

  Future<List<int>> read(String id) async {
    final all = BytesBuilder(copy: false);
    await _ask(
      'GET',
      '${_client.api}/drive/v3/files/$id?alt=media',
      signed: true,
      into: all,
    );
    return all.takeBytes();
  }

  /// For good. One that is already gone is as wished.
  Future<void> remove(String id) async {
    try {
      await _ask('DELETE', '${_client.api}/drive/v3/files/$id', signed: true);
    } on DriveFileGone {
      return;
    }
  }

  static DriveFile _file(Map<String, Object?> json) => (
    id: json['id']! as String,
    name: json['name']! as String,
    at: DateTime.parse(json['modifiedTime']! as String).toLocal(),
    resource: json['resourceKey'] as String?,
  );

  /// Asking -------------------------------------------------------------------

  Future<Map<String, Object?>> _ask(
    String method,
    String address, {
    bool signed = false,
    Map<String, Object?>? json,
    Map<String, String>? form,
    File? content,
    Map<String, String> headers = const {},
    void Function(HttpHeaders headers)? onHeaders,
    BytesBuilder? into,
  }) async {
    final access = signed ? await _token() : null;
    try {
      final request = await _http.openUrl(method, Uri.parse(address));
      if (access != null) {
        request.headers.set('Authorization', 'Bearer $access');
      }
      headers.forEach(request.headers.set);
      if (json != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(json)));
      } else if (form != null) {
        request.headers.contentType = ContentType(
          'application',
          'x-www-form-urlencoded',
        );
        request.write(Uri(queryParameters: form).query);
      } else if (content != null) {
        request.headers.contentType = ContentType.binary;
        request.contentLength = await content.length();
        await request.addStream(content.openRead());
      } else {
        request.contentLength = 0;
      }
      final response = await request.close().timeout(_wait);
      final ok = response.statusCode ~/ 100 == 2;
      if (ok && into != null) {
        await for (final some in response.timeout(_wait)) {
          into.add(some);
        }
        return const {};
      }
      final text = await utf8.decodeStream(response.timeout(_wait));
      if (!ok) throw _refusal(response.statusCode, text, signed: signed);
      onHeaders?.call(response.headers);
      return text.trim().isEmpty
          ? const {}
          : jsonDecode(text) as Map<String, Object?>;
    } on DriveException {
      rethrow;
    } on IOException {
      throw const DriveException(DriveProblem.offline);
    } on TimeoutException {
      throw const DriveException(DriveProblem.offline);
    } on FormatException {
      // A network that answers with its own page before it lets anyone out.
      throw const DriveException(DriveProblem.offline);
    }
  }

  static const _wait = Duration(minutes: 2);

  DriveException _refusal(int status, String text, {required bool signed}) {
    final short =
        '$status ${text.length > 300 ? text.substring(0, 300) : text}';
    if (text.contains('invalid_grant')) {
      return DriveException(DriveProblem.signedOut, short);
    }
    if (signed && status == 401) {
      // The next try asks for another.
      _access = null;
      return DriveException(DriveProblem.failed, short);
    }
    if (status == 404) return DriveFileGone(short);
    if (text.contains('storageQuotaExceeded')) {
      return DriveException(DriveProblem.full, short);
    }
    return DriveException(DriveProblem.failed, short);
  }
}

/// The file was deleted, from Drive itself perhaps.
class DriveFileGone extends DriveException {
  const DriveFileGone(String detail) : super(DriveProblem.failed, detail);
}
