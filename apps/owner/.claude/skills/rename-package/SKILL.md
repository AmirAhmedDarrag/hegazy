---
description: Rename Flutter package and bundle IDs across Android, iOS, and Dart imports
allowed_tools: [Read, Write, Edit, Bash, Glob, Grep]
---

# Rename Package Skill

Use this skill when user asks to change package name, applicationId, namespace, or iOS bundle identifier.

## Inputs required
- Old package id (example: `com.beetleware.bw`)
- New package id (example: `com.company.app`)
- Whether to also rename Dart package in `pubspec.yaml` (`yes`/`no`)

## Steps
1. Read `docs/SETUP.md` section: "Change package / application id".
2. Update Android IDs:
   - `android/app/build.gradle.kts`: `namespace`, `applicationId`
   - `android/app/src/main/AndroidManifest.xml` (only if package-specific usage exists)
   - `android/app/src/main/kotlin/.../MainActivity.kt` package declaration
3. Move Kotlin directory tree to match new package:
   - from `android/app/src/main/kotlin/<old/path>/`
   - to `android/app/src/main/kotlin/<new/path>/`
4. Keep manifest activity as `.MainActivity` (project convention).
5. Update iOS bundle id:
   - `ios/Runner.xcodeproj/project.pbxproj`
   - any `.xcconfig` or signing files that explicitly reference old id.
6. If Dart package rename is requested:
   - update `name:` in `pubspec.yaml`
   - replace `package:old_name/...` imports across `lib/` and tests.
7. Re-sync iOS config if env changed:
   - run `make ios-config`.
8. Run validation:
   - `flutter pub get`
   - `dart analyze`
   - optionally `make run-dev` smoke check.

## Output format
- Changed files list
- Any manual Xcode actions still required
- Verification command results
