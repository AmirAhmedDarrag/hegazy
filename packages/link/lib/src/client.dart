import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:uuid/uuid.dart';

import 'codec.dart';
import 'pairing.dart';
import 'problems.dart';

/// Where the phone keeps its secrets. A null value forgets one.
abstract interface class LinkStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

enum LinkStage {
  /// Not read from the phone yet.
  starting,
  unpaired,

  /// Looking for the computer.
  searching,
  online,

  /// The admin cancelled this phone.
  cancelled,

  /// The app or the program has to be updated first.
  versions,
}

class LinkState {
  const LinkState(
    this.stage, {
    this.shop = '',
    this.color,
    this.user,
    this.locked = false,
  });

  final LinkStage stage;
  final String shop;

  /// The colour the shop chose, as ARGB.
  final int? color;

  /// Who is signed in, as last heard from the computer.
  final SignedInUser? user;

  /// The program's licence ended.
  final bool locked;

  bool get isOnline => stage == LinkStage.online;

  LinkState _with({LinkStage? stage, String? shop, bool? locked}) => LinkState(
    stage ?? this.stage,
    shop: shop ?? this.shop,
    color: color,
    user: user,
    locked: locked ?? this.locked,
  );
  LinkState _of(SignedInUser? user) =>
      LinkState(stage, shop: shop, color: color, user: user, locked: locked);
  LinkState _named(String shop, int? color) =>
      LinkState(stage, shop: shop, color: color, user: user, locked: locked);
}

/// What became of an operation whose answer was lost with the connection.
typedef Settled = ({String what, bool recorded});

/// Where a screen's records come from.
abstract interface class ShopSource {
  /// Now, and again after every change.
  Stream<Object?> follow(String name, [Json args]);
  Future<Object?> read(String name, [Json args]);
  Future<Object?> record(String name, Json args, {required String what});
}

/// The phone's connection to the shop's computer. It finds it again by itself,
/// and trusts only the certificate that was in the pairing code.
class ShopLink implements ShopSource {
  ShopLink(
    this._store, {
    this.answerWait = const Duration(seconds: 20),
    this.owner = false,
    this.onRemote,
  });

  final LinkStore _store;

  /// How long an answer may take before the connection is given up.
  final Duration answerWait;

  /// Whether this is the shop owner's phone.
  final bool owner;

  /// Hears where the shop is found from outside, on the owner's phone.
  final void Function(Json? remote)? onRemote;

  static const _pairingKey = 'link.pairing', _pendingKey = 'link.pending';

  /// How long a lost answer is waited for before the person is told.
  static const _settleWait = Duration(seconds: 8);

  final _states = StreamController<LinkState>.broadcast();
  final _settled = StreamController<Settled>.broadcast();
  final _followed = <int, _Followed>{};
  var _state = const LinkState(LinkStage.starting);
  Pairing? _pairing;
  _Line? _line;
  _Pending? _pending;
  Completer<void>? _woken;
  Future<void> _recording = Future.value();
  var _turn = 0, _next = 0;

  LinkState get state => _state;
  Stream<LinkState> get states => _states.stream;

  /// Operations nobody waits for any more, once the computer has said what
  /// became of them.
  Stream<Settled> get settled => _settled.stream;

  void _become(LinkState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  /// Being connected ----------------------------------------------------------

  Future<void> open() async {
    final kept = await _store.read(_pairingKey);
    if (kept == null) return _become(const LinkState(LinkStage.unpaired));
    _pairing = Pairing.fromJson(jsonDecode(kept) as Json);
    if (await _store.read(_pendingKey) case final pending?) {
      final json = jsonDecode(pending) as Json;
      _pending = _Pending(json['id']! as String, json['what']! as String)
        ..waited = false;
    }
    _become(
      LinkState(
        LinkStage.searching,
        shop: _pairing!.shop,
        color: _pairing!.color,
      ),
    );
    unawaited(_stay(++_turn));
  }

  /// Uses [code] to become one of the computer's phones.
  Future<void> pair(PairingCode code, {required String name}) async {
    if (code.owner != owner) throw const FormatException('for another app');
    // An iPhone refuses the first tries while it asks the person whether the
    // app may use the network.
    var line = await _reach(code.hosts, code.port, code.fingerprint);
    for (var i = 0; line == null && i < 4; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      line = await _reach(code.hosts, code.port, code.fingerprint);
    }
    if (line == null) throw const LinkException(LinkProblem.offline);
    final reached = line;
    try {
      final made = await reached.ask('pair', {
        'v': linkVersion,
        'token': code.token,
        'name': name,
      }, wait: answerWait) as Json;
      final pairing = Pairing(
        hosts: [reached.host, ...code.hosts.where((h) => h != reached.host)],
        port: code.port,
        fingerprint: code.fingerprint,
        phoneId: made['phone']! as String,
        secret: made['secret']! as String,
        shop: '',
      );
      await _store.write(_pendingKey, null);
      await _store.write(_pairingKey, jsonEncode(pairing.toJson()));
    } on _Dropped {
      throw const LinkException(LinkProblem.offline);
    } finally {
      reached.close();
    }
    _turn++;
    _line?.close();
    _pending = null;
    await open();
  }

  /// Forgets the computer.
  Future<void> forget() async {
    _turn++;
    _line?.close();
    _line = null;
    _pairing = null;
    _pending = null;
    await _store.write(_pairingKey, null);
    await _store.write(_pendingKey, null);
    _become(const LinkState(LinkStage.unpaired));
  }

  Future<void> close() async {
    _turn++;
    _line?.close();
    await _states.close();
    await _settled.close();
  }

  /// The app is in front again: what was thought connected may be long gone.
  Future<void> wake() async {
    if (_woken case final waiting? when !waiting.isCompleted) {
      waiting.complete();
    }
    final line = _line;
    if (line == null) return;
    try {
      await line.ask('ping', const {}, wait: const Duration(seconds: 2));
    } catch (_) {
      line.close();
    }
  }

  /// Keeps one connection for as long as [turn] is the last one started.
  Future<void> _stay(int turn) async {
    for (var tries = 0; turn == _turn; tries++) {
      final pairing = _pairing!;
      final line = await _find(pairing, scan: tries % 3 == 1);
      if (turn != _turn) return line?.close();
      if (line != null) {
        try {
          await _greet(line, pairing);
          if (turn != _turn) return line.close();
          tries = -1;
          await line.done;
        } on LinkException catch (e) {
          line.close();
          if (turn != _turn) return;
          if (e.problem == LinkProblem.cancelled) {
            return _become(
              LinkState(
                LinkStage.cancelled,
                shop: pairing.shop,
                color: pairing.color,
              ),
            );
          }
          if (e.problem == LinkProblem.versions) {
            return _become(_state._with(stage: LinkStage.versions));
          }
        } on _Dropped {
          // Tried again below.
        }
        _line = null;
        if (turn != _turn || _state.stage == LinkStage.cancelled) return;
        _become(_state._with(stage: LinkStage.searching));
      }
      final woken = _woken = Completer();
      await Future.any([
        woken.future,
        Future<void>.delayed(Duration(milliseconds: tries < 1 ? 300 : 2000)),
      ]);
    }
  }

  Future<void> _greet(_Line line, Pairing pairing) async {
    line.onEvent = (event) => _heard(line, event);
    line.onFollowed = (n, message) => _followed[n]?.heard(message);
    final hello = await line.ask('hello', {
      'v': linkVersion,
      'phone': pairing.phoneId,
      'secret': pairing.secret,
    }, wait: answerWait) as Json;
    final shop = hello['shop']! as String;
    final color = hello['color'] as int?;
    if (pairing.hosts.first != line.host ||
        pairing.shop != shop ||
        pairing.color != color) {
      await _keep(
        pairing.at(
          [line.host, ...pairing.hosts.where((h) => h != line.host).take(5)],
          shop: shop,
          color: color,
        ),
      );
    }
    await _settle(line);
    _line = line;
    if (hello.containsKey('remote')) onRemote?.call(hello['remote'] as Json?);
    _become(
      LinkState(
        LinkStage.online,
        shop: shop,
        color: color,
        user: switch (hello['user']) {
          final Json user => userFromJson(user),
          _ => null,
        },
        locked: hello['locked']! as bool,
      ),
    );
    _followAll();
  }

  Future<void> _keep(Pairing pairing) {
    _pairing = pairing;
    return _store.write(_pairingKey, jsonEncode(pairing.toJson()));
  }

  void _heard(_Line line, Json event) {
    if (line != _line) return;
    switch (event['event']) {
      case 'user':
        _become(_state._of(userFromJson(event['user']! as Json)));
      case 'shop':
        final shop = event['shop']! as String, color = event['color'] as int?;
        final pairing = _pairing!;
        unawaited(_keep(pairing.at(pairing.hosts, shop: shop, color: color)));
        _become(_state._named(shop, color));
      case 'remote':
        onRemote?.call(event['remote'] as Json?);
      case 'signedOut':
        _become(_state._of(null));
      case 'locked':
        _become(_state._with(locked: true));
      case 'unlocked':
        _become(_state._with(locked: false));
        _followAll();
      case 'cancelled':
        _become(
          LinkState(
            LinkStage.cancelled,
            shop: _state.shop,
            color: _state.color,
          ),
        );
    }
  }

  /// Finding the computer -----------------------------------------------------

  Future<_Line?> _find(Pairing pairing, {required bool scan}) async {
    final known = await _reach(
      pairing.hosts,
      pairing.port,
      pairing.fingerprint,
    );
    if (known != null || !scan) return known;
    // The network gave the computer another address.
    final found = await _listening(pairing);
    return _reach(found, pairing.port, pairing.fingerprint);
  }

  /// Another program may hold the computer's usual port, so the others it
  /// takes are tried as well.
  static Future<_Line?> _reach(List<String> hosts, int port, String trusted) {
    if (hosts.isEmpty) return Future.value();
    final ports = {port, ...PairingCode.ports};
    final first = Completer<_Line?>();
    var left = hosts.length * ports.length;
    for (final (host, port) in [
      for (final h in hosts)
        for (final p in ports) (h, p),
    ]) {
      _Line.to(
        host,
        port,
        trusted,
      ).then<_Line?>((l) => l, onError: (_) => null).then((line) {
        left--;
        if (line != null && first.isCompleted) return line.close();
        if (line != null || (left == 0 && !first.isCompleted)) {
          first.complete(line);
        }
      });
    }
    return first.future;
  }

  /// The addresses on the phone's networks with something at the computer's
  /// port. Which of them is the computer, only its certificate says.
  static Future<List<String>> _listening(Pairing pairing) async {
    String net(String address) =>
        address.substring(0, address.lastIndexOf('.') + 1);
    final own = <String>{};
    try {
      for (final i in await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      )) {
        for (final a in i.addresses) {
          if (!a.isLoopback) own.add(net(a.address));
        }
      }
    } on SocketException {
      // Only where it was before, then.
    }
    final nets = {...own, for (final h in pairing.hosts) net(h)}.take(3);
    final found = <String>[];
    for (final n in nets) {
      for (var from = 1; from < 255 && found.isEmpty; from += 64) {
        await Future.wait([
          for (var i = from; i < from + 64 && i < 255; i++)
            Socket.connect(
              '$n$i',
              pairing.port,
              timeout: const Duration(milliseconds: 700),
            ).then((s) {
              found.add('$n$i');
              s.destroy();
            }, onError: (_) {}),
        ]);
      }
    }
    return found;
  }

  /// Working ------------------------------------------------------------------

  Future<SignedInUser> signIn(String username, String password) async {
    final user = userFromJson(
      await _ask('signIn', {'username': username, 'password': password})
          as Json,
    );
    _become(_state._of(user));
    _followAll();
    return user;
  }

  Future<void> signOut() async {
    await _ask('signOut', const {});
    _become(_state._of(null));
  }

  /// Asks something that changes nothing.
  @override
  Future<Object?> read(String name, [Json args = const {}]) => _ask(name, args);

  Future<Object?> _ask(String name, Json args) async {
    final line = _line;
    if (line == null) throw const LinkException(LinkProblem.offline);
    try {
      return await line.ask(name, args, wait: answerWait);
    } on _Dropped {
      throw const LinkException(LinkProblem.offline);
    }
  }

  /// What the computer shows now, and again whenever it changes. It goes on by
  /// itself after the connection was lost; meanwhile nothing comes.
  @override
  Stream<Object?> follow(String name, [Json args = const {}]) {
    final n = _next++;
    late final StreamController<Object?> out;
    out = StreamController(
      onListen: () {
        _followed[n] = _Followed(name, args, out);
        if (_line case final line? when _isIn) _followed[n]!.ask(line, n);
      },
      onCancel: () {
        _followed.remove(n);
        _line?.send({'stop': _Line.followBase + n});
      },
    );
    return out.stream;
  }

  bool get _isIn => _state.user != null && !_state.locked;

  void _followAll() {
    final line = _line;
    if (line == null || !_isIn) return;
    for (final MapEntry(key: n, value: f) in _followed.entries) {
      f.ask(line, n);
    }
  }

  /// Records an operation on the computer, once. [what] names it for the
  /// person if its answer is lost.
  ///
  /// It returns only when the computer has written it. It throws
  /// [LinkProblem.offline] or [LinkProblem.notRecorded] when it certainly has
  /// not, and [LinkProblem.unsure] when that is not known yet: then [settled]
  /// tells later.
  @override
  Future<Object?> record(String name, Json args, {required String what}) {
    final done = _recording.then((_) => _record(name, args, what));
    _recording = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  Future<Object?> _record(String name, Json args, String what) async {
    if (_line == null) throw const LinkException(LinkProblem.offline);
    final pending = _Pending(const Uuid().v4(), what);
    // Kept before it is sent, so an app that is closed meanwhile asks too.
    await _store.write(
      _pendingKey,
      jsonEncode({'id': pending.id, 'what': what}),
    );
    final line = _line;
    if (line == null) {
      await _store.write(_pendingKey, null);
      throw const LinkException(LinkProblem.offline);
    }
    _pending = pending;
    try {
      final answer = await line.ask(
        name,
        args,
        request: pending.id,
        wait: answerWait,
      );
      await _forgetPending();
      return answer;
    } on _Dropped {
      final outcome = await pending.outcome.future.timeout(
        _settleWait,
        onTimeout: () {
          pending.waited = false;
          return const (answered: false, recorded: false, answer: null);
        },
      );
      if (outcome.recorded) return outcome.answer;
      throw LinkException(
        outcome.answered ? LinkProblem.notRecorded : LinkProblem.unsure,
      );
    } catch (_) {
      await _forgetPending();
      rethrow;
    }
  }

  Future<void> _forgetPending() async {
    _pending = null;
    await _store.write(_pendingKey, null);
  }

  /// Asks what became of the operation whose answer was lost.
  Future<void> _settle(_Line line) async {
    final pending = _pending;
    if (pending == null) return;
    final outcome = await line.ask('outcome', {
      'request': pending.id,
    }, wait: answerWait) as Json;
    final recorded = outcome['recorded']! as bool;
    await _forgetPending();
    if (pending.waited) {
      pending.outcome.complete((
        answered: true,
        recorded: recorded,
        answer: outcome['answer'],
      ));
    } else {
      _settled.add((what: pending.what, recorded: recorded));
    }
  }
}

class _Pending {
  _Pending(this.id, this.what);

  final String id, what;
  final outcome = Completer<({bool answered, bool recorded, Object? answer})>();

  /// Whether the screen that asked still waits.
  var waited = true;
}

class _Followed {
  _Followed(this.name, this.args, this.out);

  final String name;
  final Json args;
  final StreamController<Object?> out;

  void ask(_Line line, int n) =>
      line.send({'i': _Line.followBase + n, 'follow': name, 'a': args});

  void heard(Json message) {
    if (out.isClosed) return;
    if (message['no'] case final Json problem) {
      out.addError(problemFromJson(problem));
    } else {
      out.add(message['ok']);
    }
  }
}

/// The connection was lost before the answer.
class _Dropped implements Exception {
  const _Dropped();
}

/// One open connection.
class _Line {
  _Line._(this.host, this._socket, this._http) {
    _socket.pingInterval = const Duration(seconds: 4);
    _socket.listen(_heard, onDone: close, onError: (_) => close());
  }

  /// Answers and followed streams share one way in, told apart by number.
  static const followBase = 1 << 40;

  static Future<_Line> to(String host, int port, String trusted) async {
    final http = HttpClient(context: SecurityContext(withTrustedRoots: false))
      ..connectionTimeout = const Duration(seconds: 3)
      ..findProxy = ((_) => 'DIRECT')
      // With nothing else trusted, every certificate comes here.
      ..badCertificateCallback = (c, _, _) =>
          sha256.convert(c.der).toString() == trusted;
    try {
      final connecting = WebSocket.connect(
        'wss://$host:$port/',
        customClient: http,
      );
      final socket = await connecting.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          unawaited(connecting.then((s) => s.close(), onError: (_) {}));
          throw const _Dropped();
        },
      );
      return _Line._(host, socket, http);
    } catch (_) {
      http.close(force: true);
      rethrow;
    }
  }

  final String host;
  final WebSocket _socket;
  final HttpClient _http;
  final _asked = <int, Completer<Object?>>{};
  final _done = Completer<void>();
  void Function(Json event)? onEvent;
  void Function(int n, Json message)? onFollowed;
  var _next = 0;

  Future<void> get done => _done.future;

  void close() {
    if (_done.isCompleted) return;
    _done.complete();
    for (final c in _asked.values) {
      c.completeError(const _Dropped());
    }
    _asked.clear();
    unawaited(_socket.close().catchError((_) {}));
    _http.close(force: true);
  }

  void send(Json message) {
    if (!_done.isCompleted) _socket.add(jsonEncode(message));
  }

  Future<Object?> ask(
    String name,
    Json args, {
    String? request,
    required Duration wait,
  }) {
    if (_done.isCompleted) return Future.error(const _Dropped());
    final n = _next++;
    final answer = _asked[n] = Completer();
    send({'i': n, 'do': name, 'a': args, 'r': ?request});
    return answer.future.timeout(
      wait,
      onTimeout: () {
        // Too late to be trusted: whatever comes after is asked about anew.
        close();
        throw const _Dropped();
      },
    );
  }

  void _heard(Object? data) {
    final Json message;
    try {
      message = jsonDecode(data! as String) as Json;
    } catch (_) {
      return close();
    }
    if (message['event'] != null) {
      onEvent?.call(message);
      return;
    }
    final n = message['i']! as int;
    if (n >= followBase) {
      onFollowed?.call(n - followBase, message);
      return;
    }
    final asked = _asked.remove(n);
    if (message['no'] case final Json problem) {
      asked?.completeError(problemFromJson(problem));
    } else {
      asked?.complete(message['ok']);
    }
  }
}
