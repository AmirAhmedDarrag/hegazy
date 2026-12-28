import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:path/path.dart' as p;

import 'codec.dart';
import 'google_drive.dart';
import 'sealed.dart';

/// What the computer remembers about the shop's Drive. Like the certificate it
/// stays out of the database: a copy of the shop must not open its account.
class _Kept {
  _Kept.fromJson(Json json)
    : refresh = json['refresh'] as String?,
      email = json['email'] as String? ?? '',
      code = json['code'] as String?,
      watchKey = json['watchKey'] as String?,
      watchId = json['watchId'] as String?,
      resource = json['resource'] as String?,
      shared = json['shared'] as bool? ?? json['watchId'] != null,
      renewing = json['renewing'] as bool? ?? false,
      backupId = json['backupId'] as String?,
      backupName = json['backupName'] as String?,
      watched = _time(json['watched']),
      backedUp = _time(json['backedUp']),
      doomed = [for (final d in json['doomed'] as List? ?? []) d as String];

  static DateTime? _time(Object? at) =>
      at == null ? null : DateTime.fromMillisecondsSinceEpoch(at as int);

  String? refresh, code, watchKey, watchId, resource;

  /// Whether the owner's phone may read the watching file.
  bool shared;

  /// A phone was cancelled, and what it knows still has to be changed.
  bool renewing;

  /// The day's copy this computer made. One that another computer made is never
  /// written over.
  String? backupId, backupName;
  String email;
  DateTime? watched, backedUp;

  /// Watching files of cancelled phones, still to be deleted.
  final List<String> doomed;

  Json toJson() => {
    'refresh': refresh,
    'email': email,
    'code': code,
    'watchKey': watchKey,
    'watchId': watchId,
    'resource': resource,
    'shared': shared,
    'renewing': renewing,
    'backupId': backupId,
    'backupName': backupName,
    'watched': watched?.millisecondsSinceEpoch,
    'backedUp': backedUp?.millisecondsSinceEpoch,
    'doomed': doomed,
  };
}

/// Keeps two things in the shop's Google Drive while the program is open: a
/// sealed copy for the owner's phone, and one a day in case the computer is
/// lost.
class DriveKeeper {
  DriveKeeper(
    this._file, {
    required this.client,
    this.onRemote,
    this.every = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final File _file;
  final DriveClient client;

  /// The owner's phones have to hear of another file or key.
  final void Function()? onRemote;

  /// How often what is new is sent.
  final Duration every;
  final DateTime Function() _clock;

  static const _watch = 'watch', _backup = 'backup';

  /// The day's copy is made again after this long, so an evening is not lost.
  static const backupEvery = Duration(hours: 3);

  final _changes = StreamController<void>.broadcast();
  _Kept _kept = _Kept.fromJson(const {});
  GoogleDrive? _drive;
  BackupBook? _book;
  PhoneBook? _phones;
  Timer? _timer;
  Future<void> _work = Future.value();
  int? _watchSeen, _backupSeen;

  /// How large the watching copy was, and when it was last sent.
  var _watchSize = 0;
  DateTime? _watchSent;
  DriveProblem? _problem;
  var _closed = false;

  /// After anything below changed.
  Stream<void> get changes => _changes.stream;
  bool get isConnected => _kept.refresh != null;
  String get email => _kept.email;
  DateTime? get watchedAt => _kept.watched;
  DateTime? get backedUpAt => _kept.backedUp;

  /// Why the last try sent nothing; null when it worked.
  DriveProblem? get problem => _problem;

  /// What opens the daily copies on another computer.
  String? get recoveryCode => _kept.code;

  /// What the owner's phone needs to watch from outside.
  Json? get remote =>
      _kept.watchId == null || !_kept.shared || _kept.renewing || !isConnected
      ? null
      : {
          'file': _kept.watchId,
          'key': _kept.watchKey,
          'resource': ?_kept.resource,
        };

  void _tell() {
    if (!_closed) _changes.add(null);
  }

  /// One thing at a time, in the order asked.
  Future<T> _then<T>(Future<T> Function() work) {
    final done = _work.then((_) => work());
    _work = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  /// Being open ---------------------------------------------------------------

  Future<void> start(BackupBook book, PhoneBook phones) => _then(() async {
    try {
      _kept = _Kept.fromJson(jsonDecode(await _file.readAsString()) as Json);
    } on PathNotFoundException {
      // Never connected.
    } catch (_) {
      // Unreadable: it is connected again.
    }
    // Left by a copy that was brought and looked at.
    final brought = File(p.join(_file.parent.path, 'brought.db'));
    if (await brought.exists()) await brought.delete();
    _book = book;
    _phones = phones;
    // Another database may stand where the last one was.
    _watchSeen = _backupSeen = null;
    // The program was closed before it was done.
    if (_kept.renewing) await _renew();
    if (_kept.refresh case final refresh? when client.isSetUp) {
      _drive ??= GoogleDrive(client, refresh);
    }
    _timer?.cancel();
    _timer = Timer.periodic(every, (_) => unawaited(_send(asked: false)));
    unawaited(sendNow());
    _tell();
  });

  /// Before the database is closed or replaced.
  Future<void> stop() {
    _timer?.cancel();
    // What is being sent now is not waited for: a slow network must not hold
    // the program.
    _drive?.close();
    return _then(() async {
      _drive = null;
      _book = null;
      _phones = null;
    });
  }

  Future<void> close() async {
    await stop();
    _closed = true;
    await _changes.close();
  }

  Future<void> _saving = Future.value();

  Future<void> _save() =>
      _saving = _saving.then((_) => _write(), onError: (_) => _write());

  Future<void> _write() async {
    final part = File('${_file.path}.part');
    await part.writeAsString(jsonEncode(_kept.toJson()), flush: true);
    // Windows keeps the user's folder from other users by itself.
    if (!Platform.isWindows) await Process.run('chmod', ['600', part.path]);
    await part.rename(_file.path);
  }

  /// The admin's work ---------------------------------------------------------

  Future<void> connect({
    required Future<void> Function(Uri page) browser,
    Future<void>? cancelled,
  }) async {
    final drive = await GoogleDrive.connect(
      client,
      browser: browser,
      cancelled: cancelled,
    );
    final email = await drive.email();
    await _then(() async {
      // Files of another account are out of reach from this one.
      if (email != _kept.email) {
        _kept
          ..watchId = null
          ..resource = null
          ..shared = false
          ..watched = null
          ..backedUp = null
          ..backupId = null
          ..backupName = null
          ..doomed.clear();
      }
      _drive?.close();
      _drive = drive;
      _kept
        ..refresh = drive.refreshToken
        ..email = email
        ..code ??= RecoveryCode.make()
        ..watchKey ??= Sealed.newKey();
      _watchSeen = _backupSeen = null;
      await _save();
    });
    _tell();
    unawaited(sendNow());
  }

  /// The daily copies stay in the account; the watching file does not.
  Future<void> disconnect() => _then(() async {
    final drive = _drive;
    try {
      for (final id in [?_kept.watchId, ..._kept.doomed]) {
        await drive?.remove(id);
      }
      await drive?.leave();
    } on DriveException {
      // Without the key the file says nothing, and it is never sent again.
    }
    drive?.close();
    _drive = null;
    _problem = null;
    _kept = _Kept.fromJson({'code': _kept.code});
    await _save();
    onRemote?.call();
    _tell();
  });

  /// After an owner's phone was cancelled: what it knows opens nothing new.
  Future<void> renewWatching() async {
    if (_kept.watchKey == null) return;
    // On the disk before anything that is being sent now is waited for.
    _kept.renewing = true;
    await _save();
    await _then(_renew);
    onRemote?.call();
    _tell();
    unawaited(sendNow());
  }

  Future<void> _renew() async {
    if (_kept.watchId case final old?) _kept.doomed.add(old);
    _kept
      ..watchId = null
      ..resource = null
      ..shared = false
      ..watched = null
      ..watchKey = Sealed.newKey()
      ..renewing = false;
    _watchSeen = null;
    await _save();
  }

  /// Sending ------------------------------------------------------------------

  /// A copy that grew with the years is sent less often than a small one, which
  /// goes at every turn: once more for each of these bytes.
  static const _aTurn = 6 * 1024 * 1024;

  /// Sends what is new, now instead of at the next turn.
  Future<void> sendNow() => _send(asked: true);

  Future<void> _send({required bool asked}) => _then(() async {
    final drive = _drive, book = _book, phones = _phones;
    if (drive == null || book == null || phones == null) return;
    DriveProblem? problem;
    // One that fails does not hold the others back.
    Future<void> step(Future<void> Function() work) async {
      if (!identical(_drive, drive)) return;
      try {
        await work();
      } on DriveException catch (e) {
        // Closed on purpose, not a problem.
        if (identical(_drive, drive)) problem ??= e.problem;
      } catch (_) {
        problem ??= DriveProblem.failed;
      }
    }

    await step(() async {
      while (_kept.doomed.isNotEmpty) {
        await drive.remove(_kept.doomed.first);
        _kept.doomed.removeAt(0);
        await _save();
      }
    });
    if (!await book.hasAdmin()) return;
    final changes = book.changes();
    final now = _clock();
    await step(() async {
      final last = _kept.backedUp;
      if (changes == _backupSeen ||
          last != null &&
              last.day == now.day &&
              now.difference(last).abs() < backupEvery) {
        return;
      }
      await _sendBackup(drive, book, now);
      _backupSeen = changes;
    });
    await step(() async {
      if (!await phones.hasOwner()) return;
      final sent = _watchSent;
      final due =
          asked ||
          sent == null ||
          now.difference(sent).abs() >= every * (_watchSize / _aTurn);
      if (changes != _watchSeen && due) {
        await _sendWatching(drive, book);
        _watchSeen = changes;
      }
      final id = _kept.watchId;
      if (id == null || _kept.shared) return;
      await drive.share(id);
      _kept.shared = true;
      await _save();
      onRemote?.call();
    });
    if (identical(_drive, drive)) _problem = problem;
    _tell();
  });

  Future<T> _sealed<T>(
    BackupBook book, {
    required bool forWatching,
    required String key,
    required DateTime at,
    required Future<T> Function(File sealed) use,
  }) async {
    final plain = File(p.join(_file.parent.path, 'sending.db'));
    final sealed = File(p.join(_file.parent.path, 'sending.fnk'));
    try {
      await book.copyTo(plain, forWatching: forWatching);
      await Sealed.seal(plain, sealed, key, at);
      return await use(sealed);
    } finally {
      for (final f in [plain, sealed]) {
        if (await f.exists()) await f.delete();
      }
    }
  }

  Future<void> _sendWatching(GoogleDrive drive, BackupBook book) async {
    final at = _clock();
    await _sealed(
      book,
      forWatching: true,
      key: _kept.watchKey!,
      at: at,
      use: (sealed) async {
        Future<DriveFile> put(String? id) =>
            drive.put(sealed, id: id, name: 'fonkhana-watch.fnk', kind: _watch);
        final before = _kept.watchId;
        DriveFile file;
        try {
          file = await put(before);
        } on DriveFileGone {
          if (before == null) rethrow;
          file = await put(null);
        }
        if (file.id != before) {
          _kept
            ..watchId = file.id
            ..resource = file.resource
            ..shared = false;
        }
        _kept.watched = at;
        _watchSent = at;
        _watchSize = await sealed.length();
        await _save();
      },
    );
  }

  Future<void> _sendBackup(
    GoogleDrive drive,
    BackupBook book,
    DateTime now,
  ) async {
    String two(int n) => '$n'.padLeft(2, '0');
    final name = 'fonkhana-${now.year}-${two(now.month)}-${two(now.day)}.fnk';
    final all = await drive.all(_backup);
    // Another computer may have made one today, with another code on paper.
    final mine =
        _kept.backupName == name && all.any((f) => f.id == _kept.backupId)
        ? _kept.backupId
        : null;
    final sent = await _sealed(
      book,
      forWatching: false,
      key: RecoveryCode.keyOf(_kept.code!)!,
      at: now,
      use: (sealed) => drive.put(sealed, id: mine, name: name, kind: _backup),
    );
    _kept
      ..backedUp = now
      ..backupId = sent.id
      ..backupName = name;
    await _save();
    final older = [
      for (final f in all)
        if (f.id != sent.id) f,
    ];
    for (final old in older.skip(BackupBook.daysKept - 1)) {
      await drive.remove(old.id);
    }
  }

  /// Taking one back ----------------------------------------------------------

  /// The daily copies in the account, newest first.
  Future<List<DriveFile>> backups() {
    final drive = _drive;
    if (drive == null) throw const DriveException(DriveProblem.signedOut);
    return drive.all(_backup);
  }

  /// Brings the copy [id] to this computer, opened with [code]. The caller
  /// deletes the file it returns.
  Future<File> bring(String id, {required String code}) async {
    final drive = _drive;
    if (drive == null) throw const DriveException(DriveProblem.signedOut);
    final key = RecoveryCode.keyOf(code);
    if (key == null) throw const DriveException(DriveProblem.wrongCode);
    final to = File(p.join(_file.parent.path, 'brought.db'));
    final sealed = Uint8List.fromList(await drive.read(id));
    if (!await Sealed.open(sealed, to, key)) {
      throw const DriveException(DriveProblem.wrongCode);
    }
    // A computer in place of a lost one goes on with the code already on paper.
    if (_book case final book? when !await book.hasAdmin()) {
      _kept.code = RecoveryCode.tidy(code);
      await _save();
    }
    return to;
  }
}
