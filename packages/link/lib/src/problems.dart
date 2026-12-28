import 'package:fonkhana_data/fonkhana_data.dart';

/// What goes wrong between a phone and the computer, apart from what the
/// shop's own rules refuse.
enum LinkProblem {
  /// The computer was not reached, so nothing was asked of it.
  offline,

  /// The connection dropped, and the computer says it recorded nothing.
  notRecorded,

  /// The connection dropped before the answer. It is asked about as soon as
  /// the computer is back.
  unsure,

  /// The pairing code was used, or its time is over.
  codeExpired,

  /// The admin cancelled this phone.
  cancelled,

  /// The program's licence ended.
  locked,

  /// One side is older than the other.
  versions,
  failed,
}

class LinkException implements Exception {
  const LinkException(this.problem);
  final LinkProblem problem;

  @override
  String toString() => 'LinkException: ${problem.name}';
}

/// A refusal as it is sent. The phone throws the same one the book threw.
Map<String, Object?> problemToJson(Object error) => switch (error) {
  MoneyException(:final problem) => {'t': 'money', 'p': problem.name},
  UserException(:final problem) => {'t': 'user', 'p': problem.name},
  RepairException(:final problem) => {'t': 'repair', 'p': problem.name},
  StockException(:final problem, :final code, :final item) => {
    't': 'stock',
    'p': problem.name,
    'code': ?code,
    'item': ?item,
  },
  AccessDenied(:final permission) => {'t': 'denied', 'p': ?permission?.name},
  NotSignedIn() => {'t': 'signedOut'},
  LinkException(:final problem) => {'t': 'link', 'p': problem.name},
  _ => {'t': 'link', 'p': LinkProblem.failed.name},
};

Object problemFromJson(Map<String, Object?> json) {
  final name = json['p'] as String?;
  T? of<T extends Enum>(List<T> all) => all.asNameMap()[name];
  return switch (json['t']) {
        'money' => switch (of(MoneyProblem.values)) {
          final p? => MoneyException(p),
          null => null,
        },
        'user' => switch (of(UserProblem.values)) {
          final p? => UserException(p),
          null => null,
        },
        'repair' => switch (of(RepairProblem.values)) {
          final p? => RepairException(p),
          null => null,
        },
        'stock' => switch (of(StockProblem.values)) {
          final p? => StockException(
            p,
            code: json['code'] as String?,
            item: json['item'] as String?,
          ),
          null => null,
        },
        'denied' => AccessDenied(of(Permission.values)),
        'signedOut' => const NotSignedIn(),
        'link' => switch (of(LinkProblem.values)) {
          final p? => LinkException(p),
          null => null,
        },
        _ => null,
      } ??
      const LinkException(LinkProblem.failed);
}
