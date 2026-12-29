import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import 'calls.dart';
import 'certificate.dart';
import 'codec.dart';
import 'pairing.dart';
import 'problems.dart';

String secretHash(String secret) =>
    sha256.convert(utf8.encode(secret)).toString();

String _random() {
  final random = Random.secure();
  return base64Url
      .encode([for (var i = 0; i < 32; i++) random.nextInt(256)])
      .replaceAll('=', '');
}

/// Lets paired phones work with the shop over its own network. Every phone
/// holds one encrypted connection, so what changes reaches it at once.
class PhoneServer {
  PhoneServer(
    this._db, {
    required this.users,
    required this.certificate,
    required this.isOpen,
    this.remote,
    this.onSend,
    DateTime Function()? clock,
  }) : _phones = PhoneBook(_db, clock: clock),
       _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;

  /// The program's own, so wrong passwords count together wherever they are
  /// typed.
  final UserBook users;
  final ServerCertificate certificate;

  /// Whether the program has a licence now.
  final bool Function() isOpen;

  /// Where the owner's phone finds the shop from outside; null when nowhere.
  final Json? Function()? remote;

  /// Someone in the shop wants what is new sent on to the owner now.
  final void Function()? onSend;
  final PhoneBook _phones;
  final DateTime Function() _clock;

  /// Connections that have not said who they are.
  static const _strangers = 16;

  HttpServer? _http;
  StreamSubscription<void>? _changes;
  final _connections = <_Connection>{};
  ({String token, DateTime until, bool owner, void Function() used})? _pairing;

  /// The shop's name and colour, as phones were last told.
  StreamSubscription<ShopSettings>? _shop;
  (String, int?)? _named;

  /// What is being recorded now, by request, whichever connection asked.
  final _running = <String, Future<void>>{};

  int get port => _http!.port;

  /// Listens where phones know the computer, or on the next free port.
  Future<void> start({InternetAddress? address, int? at}) async {
    final ports = at != null
        ? [at]
        : {?certificate.port, ...PairingCode.ports}.toList();
    for (final port in ports) {
      try {
        _http = await HttpServer.bindSecure(
          address ?? InternetAddress.anyIPv4,
          port,
          certificate.context,
        );
        break;
      } on SocketException {
        if (port == ports.last) rethrow;
      }
    }
    _http!.listen(_arrived, onError: (_) {});
    _changes = _phones.changes.listen((_) {
      for (final c in [..._connections]) {
        unawaited(c.lookAgain());
      }
    }, onError: (_) {});
    _shop = ShopBook(_db).watch().listen((shop) {
      final now = (shop.name, shop.color);
      if (now == _named) return;
      _named = now;
      for (final c in [..._connections]) {
        if (c.phoneId == null) continue;
        c._send({'event': 'shop', 'shop': shop.name, 'color': ?shop.color});
      }
    }, onError: (_) {});
  }

  Future<void> stop() async {
    _pairing = null;
    await _changes?.cancel();
    await _shop?.cancel();
    final all = [..._connections];
    await Future.wait([for (final c in all) c.close()]);
    await _http?.close(force: true);
    // What was being recorded ends before the database is closed.
    await Future.wait([..._running.values]);
  }

  /// Tells every phone that the licence ended, or that it is back.
  void licenseChanged() {
    for (final c in [..._connections]) {
      c.licenseChanged();
    }
  }

  /// Tells the owner's phones where the shop is found from outside now.
  void remoteChanged() {
    for (final c in [..._connections]) {
      if (c._owner) c._send({'event': 'remote', 'remote': remote?.call()});
    }
  }

  /// The phones connected now.
  Set<String> get connected => {for (final c in _connections) ?c.phoneId};

  /// A code for one phone. A new one ends the one before it.
  PairingCode offer(
    List<String> hosts, {
    required void Function() onPaired,
    bool owner = false,
  }) {
    final token = _random();
    _pairing = (
      token: token,
      until: _clock().add(PairingCode.lifetime),
      owner: owner,
      used: onPaired,
    );
    return PairingCode(
      hosts: hosts,
      port: port,
      fingerprint: certificate.fingerprint,
      token: token,
      owner: owner,
    );
  }

  void endOffer() => _pairing = null;

  /// The addresses a phone in the shop may find this computer at.
  static Future<List<String>> addresses() async {
    final found = <String>[
      for (final i in await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      ))
        for (final a in i.addresses)
          if (!a.isLoopback && !a.isLinkLocal) a.address,
    ];
    // The usual home and shop networks first.
    int place(String a) => a.startsWith('192.168.')
        ? 0
        : a.startsWith('10.')
        ? 1
        : 2;
    found.sort((a, b) => place(a).compareTo(place(b)));
    return found.take(6).toList();
  }

  Future<void> _arrived(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request) ||
        _connections.where((c) => c.phoneId == null).length >= _strangers) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }
    try {
      final socket = await WebSocketTransformer.upgrade(request);
      _connections.add(_Connection(this, socket));
    } on WebSocketException {
      // It left while it was coming in.
    }
  }

  Future<({String id, String secret})> _pair(String token, String name) async {
    final open = _pairing;
    if (open == null || token != open.token || !_clock().isBefore(open.until)) {
      throw const LinkException(LinkProblem.codeExpired);
    }
    // Before anything is awaited, so two phones cannot both use it.
    _pairing = null;
    final secret = _random();
    final id = await _phones.add(
      name: name.length > 60 ? name.substring(0, 60) : name,
      secretHash: secretHash(secret),
      owner: open.owner,
    );
    open.used();
    return (id: id, secret: secret);
  }
}

class _Connection {
  _Connection(this._server, this._socket) {
    // A phone that walked away is noticed.
    _socket.pingInterval = const Duration(seconds: 5);
    _late = Timer(const Duration(seconds: 15), () {
      if (phoneId == null) unawaited(close());
    });
    _socket.listen(_heard, onDone: _gone, onError: (_) => _gone());
  }

  static const _followed = 40;

  final PhoneServer _server;
  final WebSocket _socket;
  late final Timer _late;
  final _streams = <int, StreamSubscription<Object?>>{};

  String? phoneId;
  SignedInUser? _user;
  Books? _books;
  var _closed = false;
  var _open = true;

  /// The shop owner's phone: always in, and only looks.
  var _owner = false;

  Future<void> close() async {
    _gone();
    await _socket.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
  }

  void _gone() {
    if (_closed) return;
    _closed = true;
    _late.cancel();
    _stopAll();
    _server._connections.remove(this);
  }

  void _stopAll() {
    for (final s in _streams.values) {
      unawaited(s.cancel());
    }
    _streams.clear();
  }

  void _send(Map<String, Object?> message) {
    if (!_closed) _socket.add(jsonEncode(message));
  }

  Future<void> _heard(Object? data) async {
    if (_closed) return;
    final Json message;
    try {
      message = jsonDecode(data! as String) as Json;
    } catch (_) {
      return close();
    }
    if (message['stop'] case final int stopped) {
      unawaited(_streams.remove(stopped)?.cancel());
      return;
    }
    final n = message['i'];
    if (n is! int) return close();
    final args = message['a'] as Json? ?? const {};
    try {
      if (message['follow'] case final String name) {
        _follow(n, name, args);
        return;
      }
      final answer = await _do(
        message['do']! as String,
        args,
        message['r'] as String?,
      );
      _send({'i': n, 'ok': answer});
    } catch (error) {
      _send({'i': n, 'no': problemToJson(error)});
    }
  }

  void _follow(int n, String name, Json args) {
    final books = _mustBeIn();
    final of = follows[name];
    if (of == null || _streams.length >= _followed) {
      throw const LinkException(LinkProblem.failed);
    }
    String? last;
    void send(Map<String, Object?> message) {
      final text = jsonEncode(message);
      if (text == last || _closed) return;
      last = text;
      _socket.add(text);
    }

    unawaited(_streams.remove(n)?.cancel());
    _streams[n] = of(books, args).listen(
      (now) => send({'i': n, 'ok': now}),
      onError: (Object e) => send({'i': n, 'no': problemToJson(e)}),
    );
  }

  Books _mustBeIn() {
    if (!_server.isOpen()) throw const LinkException(LinkProblem.locked);
    return _books ?? (throw const NotSignedIn());
  }

  Future<Object?> _do(String name, Json args, String? request) async {
    switch (name) {
      case 'pair':
        _sameVersion(args);
        final made = await _server._pair(
          args['token']! as String,
          args['name']! as String,
        );
        return {'phone': made.id, 'secret': made.secret};
      case 'hello':
        return _hello(args);
    }
    final phone = phoneId;
    if (phone == null) throw const LinkException(LinkProblem.cancelled);
    switch (name) {
      case 'ping':
        return null;
      case 'signIn' || 'signOut' when _owner:
        throw const AccessDenied(null);
      case 'signIn':
        if (!_server.isOpen()) throw const LinkException(LinkProblem.locked);
        final user = await _server.users.signIn(
          args['username']! as String,
          args['password']! as String,
        );
        // Nobody is in while the phone's row changes hands.
        _leave();
        await _server._phones.signedIn(phone, user.id);
        _enter(user);
        return userToJson(user);
      case 'signOut':
        _leave();
        await _server._phones.signedIn(phone, null);
        return null;
      case 'outcome':
        final id = args['request']! as String;
        // An earlier connection may still be writing it.
        await _server._running[id];
        final answer = await _server._phones.answerOf(phone, id);
        return {
          'recorded': answer != null,
          if (answer != null) 'answer': jsonDecode(answer),
        };
    }
    final books = _mustBeIn();
    if (name == 'received' && !_owner) _server.onSend?.call();
    if (reads[name] case final read?) return read(books, args);
    if (_owner) throw const AccessDenied(null);
    final write = writes[name];
    if (write == null || request == null) {
      throw const LinkException(LinkProblem.failed);
    }
    final done = _server._phones.once(
      phone,
      request,
      _user!.id,
      () async => jsonEncode(await write(books, args)),
    );
    _server._running[request] = done.then<void>((_) {}, onError: (_) {});
    try {
      return jsonDecode(await done);
    } finally {
      unawaited(_server._running.remove(request));
    }
  }

  static void _sameVersion(Json args) {
    if (args['v'] != linkVersion) {
      throw const LinkException(LinkProblem.versions);
    }
  }

  Future<Object?> _hello(Json args) async {
    _sameVersion(args);
    final phone = await _server._phones.find(args['phone']! as String);
    // Hashes are compared, so the time taken says nothing about the secret.
    if (phone == null ||
        phone.secretHash != secretHash(args['secret']! as String)) {
      throw const LinkException(LinkProblem.cancelled);
    }
    // One connection for each phone: whatever an older one still carries is
    // not read any more, so what is asked about now cannot change later.
    for (final c in [..._server._connections]) {
      if (c != this && c.phoneId == phone.id) unawaited(c.close());
    }
    phoneId = phone.id;
    _late.cancel();
    _open = _server.isOpen();
    _owner = phone.owner;
    if (_owner) {
      _enter(await _server.users.viewer());
    } else if (phone.userId case final id? when _user == null) {
      try {
        _enter(await _server.users.current(id));
      } on NotSignedIn {
        // Stopped meanwhile.
      }
    }
    await _server._phones.seen(phone.id);
    final shop = await ShopBook(_server._db).watch().first;
    return {
      'shop': shop.name,
      'color': ?shop.color,
      'locked': !_open,
      if (_user case final user?) 'user': userToJson(user),
      if (_owner) 'remote': _server.remote?.call(),
    };
  }

  void _enter(SignedInUser user) {
    if (_user?.id != user.id) _stopAll();
    _user = user;
    _books = Books(_server._db, user.id);
  }

  void _leave() {
    _user = null;
    _books = null;
    _stopAll();
  }

  /// After a change to phones or users: this one may be out, or may do other
  /// things now.
  Future<void> lookAgain() async {
    final id = phoneId;
    if (id == null || _closed) return;
    final user = _user;
    final phone = await _server._phones.find(id);
    if (phone == null) {
      _send({'event': 'cancelled'});
      return close();
    }
    if (_owner || user == null || !identical(user, _user)) return;
    try {
      if (phone.userId != user.id) throw const NotSignedIn();
      final now = await _server.users.current(user.id);
      if (_closed || !identical(user, _user)) return;
      _user = now;
      _send({'event': 'user', 'user': userToJson(now)});
    } on NotSignedIn {
      if (!identical(user, _user)) return;
      _leave();
      _send({'event': 'signedOut'});
    }
  }

  void licenseChanged() {
    final open = _server.isOpen();
    if (open == _open || phoneId == null) return;
    _open = open;
    if (!open) _stopAll();
    _send({'event': open ? 'unlocked' : 'locked'});
  }
}
