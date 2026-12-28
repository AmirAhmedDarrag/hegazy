#!/usr/bin/env dart

// CLI prints to stdout/stderr; avoid_print does not apply to this executable.
// ignore_for_file: avoid_print

// Planned custom_lint rules as a CLI (custom_lint conflicts with injectable_generator
// analyzer ^9). Run from app root: dart run beetleware_lints

import 'dart:io';

import 'package:path/path.dart' as p;

/// ScreenUtil num extensions — use [ScreenX] (.width, .height, .fontSize, .radius).
final RegExp _forbiddenScreenUtil = RegExp(
  r'(?<![.\w])\d+\.(w|h|r|sp|sw|sh)\b',
);

final RegExp _directNavigation = RegExp(
  r'Navigator\.(of\s*\([^)]*\)\s*\.)?(push|pop|pushNamed)|'
  r'GoRouter\.of\s*\(|'
  r'context\.(go|push|pop|pushReplacement)\s*\(',
);

void main(List<String> args) {
  final root = Directory.current;
  final libDir = Directory(p.join(root.path, 'lib'));
  if (!libDir.existsSync()) {
    stderr.writeln('Run from beetleware project root (lib/ not found).');
    exitCode = 1;
    return;
  }

  final errors = <String>[];

  for (final file in _dartFiles(libDir)) {
    final rel = p.relative(file.path, from: root.path);
    final content = file.readAsStringSync();
    final relNorm = rel.replaceAll('\\', '/');

    if (!(relNorm.endsWith('screen_extensions.dart') &&
        relNorm.contains('/utils/'))) {
      final lines = content.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        for (final m in _forbiddenScreenUtil.allMatches(line)) {
          errors.add(
            '$rel:${i + 1} — forbidden ScreenUtil .${m.group(1)}; '
            'use .width / .height / .fontSize / .radius from screen_extensions.dart',
          );
        }
      }
    }

    if (_isNavigationChecked(relNorm)) {
      final linesForNav = content.split('\n');
      for (var i = 0; i < linesForNav.length; i++) {
        final line = linesForNav[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (_directNavigation.hasMatch(line)) {
          errors.add(
            '$rel:${i + 1} — use AppNavigation.go / .push / .pop instead of '
            'direct Navigator / GoRouter / context.go',
          );
        }
      }
    }

    _checkNaming(file, rel, errors);
  }

  if (errors.isEmpty) {
    print('beetleware_lints: no violations.');
    return;
  }

  stderr.writeln(errors.join('\n'));
  exitCode = 1;
}

Iterable<File> _dartFiles(Directory dir) sync* {
  for (final e in dir.listSync(recursive: true)) {
    if (e is File && e.path.endsWith('.dart')) {
      yield e;
    }
  }
}

bool _isNavigationChecked(String relativePathNorm) {
  return !relativePathNorm.contains('/widgets/overlays/');
}

void _checkNaming(File file, String rel, List<String> errors) {
  final name = p.basename(file.path);
  final content = file.readAsStringSync();

  bool hasPublicClass(String suffix) {
    final re = RegExp(r'class\s+(_?\w+)');
    for (final m in re.allMatches(content)) {
      final className = m.group(1)!;
      if (className.startsWith('_')) continue;
      if (className.endsWith(suffix)) return true;
    }
    return false;
  }

  if (name.endsWith('_cubit.dart')) {
    if (!hasPublicClass('Cubit')) {
      errors.add('$rel — expected a public class ending with Cubit');
    }
  } else if (name.endsWith('_screen.dart')) {
    if (!hasPublicClass('Screen')) {
      errors.add('$rel — expected a public class ending with Screen');
    }
  } else if (name.endsWith('_use_case.dart')) {
    if (!hasPublicClass('UseCase')) {
      errors.add('$rel — expected a public class ending with UseCase');
    }
  } else if (name.endsWith('_repository_impl.dart')) {
    if (!hasPublicClass('RepositoryImpl')) {
      errors.add('$rel — expected a public class ending with RepositoryImpl');
    }
  } else if (name.endsWith('_repository.dart') && rel.contains('domain')) {
    if (!content.contains('abstract class') &&
        !content.contains('abstract interface class')) {
      return;
    }
    final m = RegExp(
      r'abstract (?:interface )?class\s+(\w+)',
    ).firstMatch(content);
    if (m != null && !m.group(1)!.endsWith('Repository')) {
      errors.add('$rel — domain repository should be abstract *Repository');
    }
  }
}
