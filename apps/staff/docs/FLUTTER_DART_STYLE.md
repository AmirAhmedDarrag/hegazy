# Flutter & Dart style

Project overview: root [README.md](../README.md). This file covers **Dart 3.11+ dot shorthands** and **release build** notes only.

## Dot shorthands (Dart 3.11+)

When the **context type** is known, use shorthand static / enum access (see [Dot shorthands](https://dart.dev/language/dot-shorthands)):

```dart
// Preferred
Column(
  mainAxisAlignment: .start,
  crossAxisAlignment: .center,
  children: [...],
);

// Avoid when shorthand is unclear or unsupported
```

**Requirements:** `environment: sdk: ^3.11.0` (or higher) in each `pubspec.yaml`.

**Not valid with dot shorthand:** `CurvedAnimation(..., curve: …)` expects a `Curve`. Static easing lives on **`Curves`** (e.g. `Curves.easeInOut`), not on the `Curve` type — use the full `Curves.*` name there.

There is **no official `flutter_lints` rule yet** that enforces shorthands; use code review and IDE assists (`dart.fix.convert.toDotShorthand` when available). This doc is the project convention.

`analysis_options.yaml` includes a short header comment pointing to this doc.

## Release builds (obfuscation & icon tree-shaking)

Production artifacts must use **obfuscation** and **split debug info**, and **tree-shake icon fonts**:

```bash
./tool/build_release.sh apk
./tool/build_release.sh appbundle
./tool/build_release.sh ipa
```

Symbols are written under `build/symbols/` (see `.gitignore`).

**Note:** Full Dart tree-shaking applies to **AOT release** builds. `--tree-shake-icons` is on all **production** Makefile / `tool/build_release.sh` targets. **`flutter run` (debug)** keeps a larger JIT bundle for hot reload.

Optional smaller **debug APK** (icons only):

```bash
./tool/build_debug_apk.sh
```
