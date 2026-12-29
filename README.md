# Fonkhana · فون خانة

Management of a mobile phone shop. The plan and its steps are in [PLAN.md](PLAN.md).

| Folder | What it is |
|---|---|
| `apps/desktop` | The main program (Windows, and macOS for development). Holds the data |
| `apps/staff` | Phone application of the shop's staff |
| `apps/owner` | Phone application of the shop owner, view only |
| `apps/license` | Issues licences. Never given to customers |
| `packages/data` | The database and every money rule. No Flutter |
| `packages/design` | Colours, logo and font shared by all of them |
| `brand` | The logo, its icons, and the store icons |
| `docs` | The user guide, in Arabic |

`apps/desktop`, `packages/data` and `packages/design` are one pub workspace. Each phone application stands alone: it was generated from the `beetleware_arch` mason brick and brings its own path packages.

## Running
Desktop:
```bash
cd apps/desktop && flutter run -d macos
```
A phone application always needs its flavor and env file:
```bash
cd apps/staff && make run-dev
```

For Google Drive, build with the OAuth client of the shop's program (kept out of git):
```bash
cd apps/desktop && flutter build macos --release --dart-define-from-file=../../private/google.json
```

## Checking a phone application
```bash
cd apps/staff && dart analyze lib test && dart run beetleware_lints && flutter test
```

## Checking the money rules
```bash
cd packages/data && dart analyze && dart test
```
After changing a table in `packages/data/lib/src/database.dart`, run `dart run build_runner build` there.

## Windows
Windows is built by GitHub, since a Mac cannot: `.github/workflows/windows.yml` tests the program there, builds it, installs it, opens it and removes it. It runs when the Windows files change, or by hand:
```bash
gh workflow run windows.yml
```
The installer and the portable copy are kept in a draft release. The shop's data is in `%APPDATA%\com.fonkhana\Fonkhana`, and uninstalling keeps it.

## Names kept from before
The program was called Hegazy until version 0.2.0. Licences and the marks a computer is known by still begin with `HGZ` or `hegazy`: changing them would refuse the licences already issued.

## Icons
Every icon is drawn from `packages/design/lib/src/mark.dart`:
```bash
cd packages/design && flutter test tool/render_icons.dart
```
