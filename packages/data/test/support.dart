import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

/// Pounds to piasters.
int p(num pounds) => (pounds * 100).round();

Matcher refuses(MoneyProblem problem) =>
    throwsA(isA<MoneyException>().having((e) => e.problem, 'problem', problem));

Matcher refusesUser(UserProblem problem) =>
    throwsA(isA<UserException>().having((e) => e.problem, 'problem', problem));

Matcher denies(Permission? permission) => throwsA(
  isA<AccessDenied>().having((e) => e.permission, 'permission', permission),
);

/// The real hash is slow on purpose; tests that sign in often use this.
const quickHasher = PasswordHasher(memoryKiB: 8, iterations: 1);

Future<String> addAdmin(FonkhanaDatabase db) async => (await UserBook(
  db,
  hasher: quickHasher,
).createAdmin(username: 'admin', name: 'الأدمن', password: 'secret1')).id;
