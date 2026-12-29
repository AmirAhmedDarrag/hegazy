import 'dart:convert';
import 'dart:io';

import 'package:fonkhana_link/server.dart';

/// Google, as far as the program knows it: signing in, and files.
class FakeGoogle {
  FakeGoogle._(this._server);

  static Future<FakeGoogle> start() async {
    final google = FakeGoogle._(await HttpServer.bind('127.0.0.1', 0));
    google._server.listen(google._answer);
    return google;
  }

  final HttpServer _server;
  final files = <String, Map<String, Object?>>{};
  final contents = <String, List<int>>{};
  final shared = <String>{};
  final _codes = <String, Map<String, String>>{};
  final _uploads = <String, String>{};
  var _next = 0;
  var down = false, revoked = false, sayNo = false, full = false;

  /// The account may not give files to anyone with the link.
  var noSharing = false;
  var uploads = 0, downloads = 0;

  String get _here => 'http://127.0.0.1:${_server.port}';
  DriveClient client() => DriveClient(
    id: 'client',
    secret: 'secret',
    signIn: '$_here/auth',
    token: _here,
    api: _here,
  );
  Uri address(String file, String? resource) =>
      Uri.parse('$_here/public/$file');
  Future<void> close() => _server.close(force: true);

  /// The person's browser: opens the page and goes where Google sends it.
  Future<void> browser(Uri page) async {
    final http = HttpClient();
    final response = await (await http.getUrl(page)).close();
    await response.drain<void>();
    http.close();
  }

  Future<void> _answer(HttpRequest request) async {
    final body = <int>[];
    try {
      await for (final some in request) {
        body.addAll(some);
      }
    } on HttpException {
      // The program was closed while it was asking.
      return;
    }
    final response = request.response;
    if (down) {
      (await response.detachSocket(writeHeaders: false)).destroy();
      return;
    }
    final path = request.uri.path, query = request.uri.queryParameters;
    void say(Object? json, [int status = 200]) {
      response.statusCode = status;
      if (json != null) response.write(jsonEncode(json));
    }

    if (path == '/auth') {
      final code = 'code${_next++}';
      _codes[code] = query;
      final back = Uri.parse(query['redirect_uri']!).replace(
        queryParameters: {
          'state': query['state'],
          if (sayNo) 'error': 'access_denied' else 'code': code,
        },
      );
      await response.redirect(back);
      return;
    }
    if (path == '/token') {
      final form = Uri.splitQueryString(utf8.decode(body));
      if (form['grant_type'] == 'refresh_token') {
        revoked
            ? say({'error': 'invalid_grant'}, 400)
            : say({'access_token': 'access', 'expires_in': 3600});
      } else {
        final asked = _codes.remove(form['code']);
        if (asked == null ||
            asked['redirect_uri'] != form['redirect_uri'] ||
            (form['code_verifier'] ?? '').length < 43) {
          say({'error': 'invalid_request'}, 400);
        } else {
          say({
            'access_token': 'access',
            'expires_in': 3600,
            'refresh_token': 'refresh',
            'scope': asked['scope'],
          });
        }
      }
    } else if (path.startsWith('/public/')) {
      final id = path.split('/').last;
      if (!shared.contains(id) || !contents.containsKey(id)) {
        say(null, 404);
      } else {
        downloads++;
        response.add(contents[id]!);
      }
    } else if (path == '/revoke') {
      revoked = true;
    } else if (request.headers.value('authorization') != 'Bearer access' &&
        !path.startsWith('/session/')) {
      say({'error': 'unauthorized'}, 401);
    } else if (path == '/drive/v3/about') {
      say({
        'user': {'emailAddress': 'shop@example.com'},
      });
    } else if (path.startsWith('/upload/drive/v3/files')) {
      final parts = path.split('/');
      final json = jsonDecode(utf8.decode(body)) as Map<String, Object?>;
      if (full) {
        say({'error': 'storageQuotaExceeded'}, 403);
      } else if (parts.length > 5 && !files.containsKey(parts[5])) {
        say(null, 404);
      } else {
        final id = parts.length > 5 ? parts[5] : 'file${_next++}';
        files[id] = {...?files[id], ...json, 'id': id};
        _uploads['s$_next'] = id;
        response.headers.set('location', '$_here/session/s${_next++}');
      }
    } else if (path.startsWith('/session/')) {
      final id = _uploads.remove(path.split('/').last)!;
      uploads++;
      contents[id] = body;
      files[id]!['modifiedTime'] = DateTime.now().toUtc().toIso8601String();
      say(files[id]);
    } else if (path == '/drive/v3/files') {
      final kind = RegExp("value='(.*?)'").firstMatch(query['q']!)![1];
      final found = [
        for (final f in files.values)
          if ((f['appProperties'] as Map?)?['kind'] == kind) f,
      ]..sort((a, b) => '${b['name']}'.compareTo('${a['name']}'));
      say({'files': found});
    } else {
      final id = path.split('/')[4];
      if (!files.containsKey(id)) {
        say(null, 404);
      } else if (path.endsWith('/permissions')) {
        if (noSharing) {
          say({'error': 'sharingNotAllowed'}, 403);
        } else {
          shared.add(id);
          say({});
        }
      } else if (request.method == 'DELETE') {
        files.remove(id);
        contents.remove(id);
        response.statusCode = 204;
      } else {
        response.add(contents[id]!);
      }
    }
    await response.close();
  }
}
