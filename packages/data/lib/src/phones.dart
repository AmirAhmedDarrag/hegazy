import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'users.dart';

/// A paired phone as the admin sees it.
typedef PairedPhone = ({
  String id,
  String name,
  String? user,
  bool owner,
  DateTime pairedAt,
  DateTime seenAt,
});

/// The phones that work with this computer, and what each asked to record.
class PhoneBook {
  PhoneBook(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final DateTime Function() _clock;

  /// How long an answer is kept for a phone that did not get it.
  static const answersKept = Duration(days: 30);

  int get _now => _clock().millisecondsSinceEpoch;

  Future<String> add({
    required String name,
    required String secretHash,
    bool owner = false,
  }) async {
    final id = const Uuid().v4();
    await _db
        .into(_db.phones)
        .insert(
          PhonesCompanion.insert(
            id: id,
            name: name,
            secretHash: secretHash,
            owner: Value(owner),
            pairedAt: _now,
            seenAt: _now,
          ),
        );
    return id;
  }

  /// Whether anyone watches the shop from outside.
  Future<bool> hasOwner() async =>
      (await (_db.select(_db.phones)
                ..where((p) => p.owner)
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<Phone?> find(String id) =>
      (_db.select(_db.phones)..where((p) => p.id.equals(id))).getSingleOrNull();

  /// Notes that the phone was here, and drops answers nobody will ask for.
  Future<void> seen(String id) async {
    await (_db.update(_db.phones)..where((p) => p.id.equals(id))).write(
      PhonesCompanion(seenAt: Value(_now)),
    );
    await (_db.delete(_db.phoneRequests)..where(
          (r) => r.at.isSmallerThanValue(_now - answersKept.inMilliseconds),
        ))
        .go();
  }

  Future<void> signedIn(String id, String? userId) =>
      (_db.update(_db.phones)..where((p) => p.id.equals(id))).write(
        PhonesCompanion(userId: Value(userId)),
      );

  /// The phone's connection has to be looked at again after any of these.
  Stream<void> get changes =>
      _db.changesOf({_db.phones, _db.users, _db.userPermissions});

  /// The admin's work ---------------------------------------------------------

  Stream<List<PairedPhone>> watchAll({required String by}) async* {
    await UserBook(_db).requireAdmin(by);
    final query = _db.select(_db.phones).join([
      leftOuterJoin(_db.users, _db.users.id.equalsExp(_db.phones.userId)),
    ])..orderBy([OrderingTerm.desc(_db.phones.pairedAt)]);
    yield* query.watch().map(
      (rows) => [
        for (final r in rows)
          (
            id: r.readTable(_db.phones).id,
            name: r.readTable(_db.phones).name,
            owner: r.readTable(_db.phones).owner,
            user: r.readTableOrNull(_db.users)?.name,
            pairedAt: DateTime.fromMillisecondsSinceEpoch(
              r.readTable(_db.phones).pairedAt,
            ),
            seenAt: DateTime.fromMillisecondsSinceEpoch(
              r.readTable(_db.phones).seenAt,
            ),
          ),
      ],
    );
  }

  /// The phone is out at once and has to be paired again.
  Future<void> cancel(String id, {required String by}) =>
      _db.transaction(() async {
        await UserBook(_db).requireAdmin(by);
        await (_db.delete(_db.phones)..where((p) => p.id.equals(id))).go();
      });

  /// Requests -----------------------------------------------------------------

  /// What [requestId] was answered; null when it was never recorded.
  Future<String?> answerOf(String phoneId, String requestId) async {
    final row =
        await (_db.select(
              _db.phoneRequests,
            )..where((r) => r.id.equals(requestId) & r.phoneId.equals(phoneId)))
            .getSingleOrNull();
    return row?.answer;
  }

  /// Runs [work] once for [requestId], whatever number of times it is asked.
  /// What it writes and its answer are saved together or not at all.
  Future<String> once(
    String phoneId,
    String requestId,
    String userId,
    Future<String> Function() work,
  ) => _db.transaction(() async {
    if ((await find(phoneId))?.userId != userId) throw const NotSignedIn();
    if (await answerOf(phoneId, requestId) case final before?) return before;
    final answer = await work();
    await _db
        .into(_db.phoneRequests)
        .insert(
          PhoneRequestsCompanion.insert(
            id: requestId,
            phoneId: phoneId,
            at: _now,
            answer: answer,
          ),
        );
    return answer;
  });
}
