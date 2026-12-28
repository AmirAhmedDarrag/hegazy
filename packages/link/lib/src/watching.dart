import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show SqliteException, sqlite3;

import 'calls.dart';
import 'client.dart';
import 'codec.dart';
import 'pairing.dart';
import 'problems.dart';
import 'sealed.dart';

/// Why the copy on the phone could not be brought up to date.
enum WatchProblem {
  /// The computer has not said yet where the copy is.
  notSetUp,
  offline,

  /// The admin made another one: the phone has to be in the shop once.
  gone,

  /// The app has to be updated first.
  newer,
  failed,
}

/// What the owner sees now, and where it is from.
class WatchState {
  const WatchState({
    this.link = const LinkState(LinkStage.starting),
    this.isLive = false,
    this.copyAt,
    this.isFetching = false,
    this.problem,
  });

  final LinkState link;

  /// Straight from the computer, as it happens.
  final bool isLive;

  /// When the copy on the phone was made; null when there is none.
  final DateTime? copyAt;
  final bool isFetching;
  final WatchProblem? problem;

  bool get hasRecords => isLive || copyAt != null;
}

/// The shop owner's phone. In the shop it is connected to the computer; away
/// it reads the sealed copy in the shop's Drive; with neither it keeps showing
/// the last copy it brought.
class ShopWatch implements ShopSource {
  ShopWatch(
    this._store,
    this._folder, {
    this.every = const Duration(minutes: 5),
    this.patience = const Duration(seconds: 4),
    Uri Function(String file, String? resource)? address,
    this.keepToWifi,
  }) : _address = address ?? _google;

  final LinkStore _store;

  /// Asked for when it is first needed.
  final Future<Directory> Function() _folder;
  final Duration every;

  /// How long a lost connection may take to come back before the older copy
  /// takes its place on the screen.
  final Duration patience;
  final Uri Function(String file, String? resource) _address;

  /// Android keeps the app on the Wi-Fi, where the computer is. Drive is
  /// reached by whatever has internet, so it is let go while downloading.
  final Future<void> Function({required bool keep})? keepToWifi;

  static const _remoteKey = 'watch.remote';

  late final _link = ShopLink(_store, owner: true, onRemote: _told);
  final _states = StreamController<WatchState>.broadcast();
  final _moved = StreamController<void>.broadcast();
  StreamSubscription<LinkState>? _linked;
  Timer? _timer, _lost;
  Json? _remote;
  FonkhanaDatabase? _db;
  Books? _books;
  late Directory _place;
  var _live = false, _closed = false;
  DateTime? _copyAt;
  WatchProblem? _problem;
  Future<void>? _fetch;
  Future<void> _work = Future.value();

  WatchState get state => WatchState(
    link: _link.state,
    isLive: _live,
    copyAt: _copyAt,
    isFetching: _fetch != null,
    problem: _problem,
  );
  Stream<WatchState> get states => _states.stream;

  void _tell() {
    if (!_closed) _states.add(state);
  }

  /// One change of the copy at a time.
  Future<void> _then(Future<void> Function() work) {
    final done = _work.then((_) => work());
    _work = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  /// Being open ---------------------------------------------------------------

  Future<void> open() async {
    _place = await _folder();
    if (await _store.read(_remoteKey) case final kept?) {
      _remote = jsonDecode(kept) as Json;
    }
    _linked = _link.states.listen(_linkChanged);
    await _link.open();
    // Without a pairing nothing of a shop may be left.
    if (_link.state.stage == LinkStage.unpaired) {
      await _wipe();
    } else {
      await _then(_openCopy);
    }
    _tell();
    unawaited(_keepUp());
    _timer = Timer.periodic(every, (_) => unawaited(_keepUp()));
  }

  Future<void> pair(PairingCode code, {required String name}) async {
    await _link.pair(code, name: name);
    // It may have been another shop's.
    await _wipe();
    unawaited(refresh());
  }

  Future<void> forget() async {
    await _link.forget();
    await _wipe();
  }

  /// The app is in front again.
  Future<void> wake() async {
    await _link.wake();
    final at = _copyAt;
    if (at == null || DateTime.now().difference(at) >= every) {
      unawaited(_keepUp());
    }
  }

  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    _lost?.cancel();
    await _linked?.cancel();
    await _link.close();
    await _moved.close();
    await _then(() async => _db?.close());
    await _states.close();
  }

  void _linkChanged(LinkState link) {
    final live = link.isOnline && !link.locked && link.user != null;
    if (live) {
      _lost?.cancel();
      _lost = null;
      if (!_live) _become(live: true);
    } else if (link.stage == LinkStage.cancelled) {
      _become(live: false);
      unawaited(_wipe());
    } else if (_live && _lost == null) {
      _lost = Timer(link.locked ? Duration.zero : patience, () {
        _lost = null;
        _become(live: false);
      });
    }
    _tell();
  }

  void _become({required bool live}) {
    final left = _live && !live;
    _live = live;
    if (left) unawaited(refresh());
    if (!_moved.isClosed) _moved.add(null);
    _tell();
  }

  /// The computer says where it is watched from outside.
  void _told(Json? remote) {
    if (jsonEncode(remote) == jsonEncode(_remote)) return;
    _remote = remote;
    unawaited(
      _store.write(_remoteKey, remote == null ? null : jsonEncode(remote)),
    );
    unawaited(refresh());
  }

  Future<void> _wipe() => _then(() async {
    await _closeCopy();
    _remote = null;
    _copyAt = null;
    _problem = null;
    await _store.write(_remoteKey, null);
    for (final name in ['watch.db', 'watch-new.db']) {
      await _remove(name);
    }
    _tell();
  });

  Future<void> _remove(String name) async {
    for (final tail in ['', '-wal', '-shm', '-journal', '.at']) {
      final file = File(p.join(_place.path, '$name$tail'));
      if (await file.exists()) await file.delete();
    }
  }

  /// The copy -----------------------------------------------------------------

  File get _copy => File(p.join(_place.path, 'watch.db'));
  File get _madeAt => File('${_copy.path}.at');

  Future<void> _closeCopy() async {
    final db = _db;
    _db = null;
    _books = null;
    // Whoever follows lets go first.
    if (!_moved.isClosed) _moved.add(null);
    await Future<void>.delayed(Duration.zero);
    await db?.close();
  }

  Future<void> _openCopy() async {
    if (_closed || !await _copy.exists() || !await _madeAt.exists()) return;
    final db = FonkhanaDatabase.open(_copy);
    try {
      final viewer = await UserBook(db).viewer();
      _copyAt = DateTime.fromMillisecondsSinceEpoch(
        int.parse(await _madeAt.readAsString()),
      );
      _db = db;
      _books = Books(db, viewer.id);
      if (!_moved.isClosed) _moved.add(null);
    } catch (_) {
      await db.close();
      _copyAt = null;
      _problem = WatchProblem.failed;
    }
  }

  /// While it is connected to the computer the copy is not on the screen. It is
  /// only kept from growing old, not downloaded at every turn.
  Future<void> _keepUp() async {
    final at = _copyAt;
    if (_live &&
        at != null &&
        DateTime.now().difference(at) < const Duration(hours: 1)) {
      return;
    }
    await refresh();
  }

  /// Brings a newer copy when there is one.
  Future<void> refresh() => _fetch ??= () async {
    _tell();
    final asked = _remote;
    try {
      _problem = await _bring();
    } catch (_) {
      _problem = WatchProblem.failed;
    }
    _fetch = null;
    _tell();
    // Another file was named meanwhile.
    if (!_closed && !identical(asked, _remote)) unawaited(refresh());
  }();

  /// The address anyone with the link may download from.
  static Uri _google(String file, String? resource) =>
      Uri.https('drive.usercontent.google.com', '/download', {
        'id': file,
        'export': 'download',
        'confirm': 't',
        'resourcekey': ?resource,
      });

  Future<WatchProblem?> _bring() async {
    final remote = _remote;
    if (remote == null) {
      return _link.state.stage == LinkStage.unpaired
          ? null
          : WatchProblem.notSetUp;
    }
    final file = remote['file']! as String;
    final result = await _download(
      _address(file, remote['resource'] as String?),
    );
    final sealed = result.sealed;
    if (sealed == null) return result.problem;
    // Another one was named meanwhile; it is brought right after.
    if (!identical(remote, _remote)) return null;

    final fresh = File(p.join(_place.path, 'watch-new.db'));
    WatchProblem? problem;
    await _then(() async {
      if (_closed || !identical(remote, _remote)) return;
      await _remove('watch-new.db');
      if (!await Sealed.open(sealed, fresh, remote['key']! as String)) {
        problem = WatchProblem.gone;
        return;
      }
      problem = _look(fresh);
      if (problem != null) return _remove('watch-new.db');
      final at = Sealed.timeOf(sealed)!;
      await _closeCopy();
      await _remove('watch.db');
      await fresh.rename(_copy.path);
      await _madeAt.writeAsString('${at.millisecondsSinceEpoch}', flush: true);
      await _openCopy();
    });
    return problem;
  }

  static WatchProblem? _look(File file) {
    try {
      final db = sqlite3.open(file.path);
      try {
        return db.userVersion > FonkhanaDatabase.version
            ? WatchProblem.newer
            : null;
      } finally {
        db.close();
      }
    } on SqliteException {
      return WatchProblem.failed;
    }
  }

  /// Nothing in both when the phone already has the newest.
  Future<({Uint8List? sealed, WatchProblem? problem})> _download(
    Uri from,
  ) async {
    final http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    await keepToWifi?.call(keep: false);
    try {
      final request = await http.getUrl(from);
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode == 404) {
        return (sealed: null, problem: WatchProblem.gone);
      }
      if (response.statusCode != 200) {
        return (sealed: null, problem: WatchProblem.failed);
      }
      final all = BytesBuilder(copy: false);
      var looked = false;
      final start = <int>[];
      await for (final some in response.timeout(const Duration(seconds: 30))) {
        all.add(some);
        if (looked) continue;
        start.addAll(some.take(Sealed.headLength - start.length));
        if (start.length < Sealed.headLength) continue;
        looked = true;
        final at = Sealed.timeOf(start);
        // A page for people instead of the file.
        if (at == null) return (sealed: null, problem: WatchProblem.failed);
        // The rest is not worth its bytes.
        if (at == _copyAt) return (sealed: null, problem: null);
      }
      return looked
          ? (sealed: all.takeBytes(), problem: null)
          : (sealed: null, problem: WatchProblem.failed);
    } on IOException {
      return (sealed: null, problem: WatchProblem.offline);
    } on TimeoutException {
      return (sealed: null, problem: WatchProblem.offline);
    } finally {
      await keepToWifi?.call(keep: true);
      http.close(force: true);
    }
  }

  /// Being asked --------------------------------------------------------------

  /// As it would have come from the computer.
  static Object? _sent(Object? value) => jsonDecode(jsonEncode(value));

  @override
  Stream<Object?> follow(String name, [Json args = const {}]) {
    StreamSubscription<void>? moves;
    StreamSubscription<Object?>? now;
    late final StreamController<Object?> out;
    void take() {
      unawaited(now?.cancel());
      final books = _books;
      now = _live
          ? _link.follow(name, args).listen(out.add, onError: out.addError)
          : books == null
          ? null
          : follows[name]!(
              books,
              args,
            ).map(_sent).listen(out.add, onError: out.addError);
    }

    out = StreamController(
      onListen: () {
        moves = _moved.stream.listen((_) => take());
        take();
      },
      onCancel: () async {
        await moves?.cancel();
        await now?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<Object?> read(String name, [Json args = const {}]) async {
    if (_live) return _link.read(name, args);
    final books = _books;
    if (books == null) throw const LinkException(LinkProblem.offline);
    return _sent(await reads[name]!(books, args));
  }

  @override
  Future<Object?> record(String name, Json args, {required String what}) =>
      throw const AccessDenied(null);
}
