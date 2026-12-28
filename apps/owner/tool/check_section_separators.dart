// Files under lib/features/{cubit,screens,widgets}/ longer than [minLines] must contain
// a doc section separator: /// Title ###...
// Run: dart run tool/check_section_separators.dart

import 'dart:io';

const int minLines = 80;
final RegExp _separatorPattern = RegExp(r'^\s+/// .+#+');

void main(List<String> args) {
  final root = Directory.current;
  final libFeatures = Directory('${root.path}/lib/features');
  if (!libFeatures.existsSync()) {
    stderr.writeln('lib/features not found');
    exitCode = 1;
    return;
  }

  final failures = <String>[];

  for (final entity in libFeatures.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final normalized = entity.path.replaceAll('\\', '/');
    if (!normalized.contains('/cubit/') &&
        !normalized.contains('/screens/') &&
        !normalized.contains('/widgets/')) {
      continue;
    }

    final lines = entity.readAsLinesSync();
    if (lines.length <= minLines) continue;

    final hasSeparator = lines.any(_separatorPattern.hasMatch);
    if (!hasSeparator) {
      failures.add(
        '${entity.path} (${lines.length} lines, need /// Section ###...)',
      );
    }
  }

  if (failures.isEmpty) {
    stdout.writeln('Section separators OK (files > $minLines lines).');
    return;
  }

  stderr.writeln('Missing section separators:\n${failures.join("\n")}');
  exitCode = 1;
}
