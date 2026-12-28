# beetleware_lints

## What it’s for

**Project-specific static analysis** and lightweight checks for the Fonkhana License template (and forks): rules around **ScreenUtil shorthands**, **navigation outside overlays**, **naming suffixes**, and other conventions enforced without `custom_lint` (see below).

Run it in CI or locally to catch drift from team standards early.

---

## Add to your project

```yaml
dev_dependencies:
  beetleware_lints:
    path: beetleware_lints
```

```bash
flutter pub get
```

---

## Usage

From the **app root** (where `lib/` lives):

```bash
dart run beetleware_lints
```

### In the Fonkhana License template

The main app package (**`beetleware`**, same folder as `lib/` and the root `pubspec.yaml`) lists this under `dev_dependencies` with `path: beetleware_lints`. Run `dart run beetleware_lints` from **that** directory, not from inside `beetleware_lints/`.

Wire the same command into your CI pipeline after `flutter analyze` if you want both analyzer rules and this runner.

---

## Why not `custom_lint`?

`custom_lint` currently does not resolve alongside **`injectable_generator`** when it requires **`analyzer ^9`**. When the ecosystem aligns, rules can migrate to `custom_lint` + `analyzer.plugins` and this runner may shrink or disappear.

---

## Docs images

None by default; add under `docs/images/` if you document rule output examples.
