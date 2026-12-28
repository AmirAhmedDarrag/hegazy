# Setup guide

Supplement to the root [README.md](../README.md). Follow that file first; this page expands **rename**, **env**, **keystore**, and **Makefile** details.

## 1. Clone

```bash
git clone <repo-url>
cd beetleware-arch
flutter pub get
```

## 2. Change package / application id

### Android

1. Open `android/app/build.gradle.kts` — set `namespace` and `applicationId` (e.g. `com.yourcompany.yourapp`).
2. Update `package` in `MainActivity.kt` and move the file from `android/app/src/main/kotlin/com/beetleware/bw/` to the matching folder.
3. Keep `AndroidManifest.xml` using `.MainActivity`.

### iOS

1. Xcode → target → **Bundle Identifier** = your id.
2. After changing `env/dev.json` or `env/prod.json`, run `make ios-config` so iOS xcconfig stays in sync.

### Flutter `pubspec.yaml`

Change `name:` if you want a different package name. Then replace imports `package:beetleware/...` across `lib/` (or keep `beetleware` as the Dart package name and only change native ids).

### Search and replace

Native Kotlin path: e.g. `com.beetleware.bw` → your application id.

## 3. Environment (`env/*.json`)

There is **no** runtime `.env` file. Values are baked in via `--dart-define-from-file`:

- [`env/dev.json`](../env/dev.json)
- [`env/prod.json`](../env/prod.json)

Keys are read in [`lib/core/config/env_config.dart`](../lib/core/config/env_config.dart): `ENV`, `BASE_URL`, `BASE_IMAGE_URL`, `APP_NAME`, `MAPS_API_KEY`, `ENABLE_CHUCKER`, `TMDB_API_KEY`.

Always run and build through **`make run-dev`**, **`make run-prod`**, or the other `make build-*` targets so these files are applied.

## 4. Code generation (Injectable)

```bash
make gen
```

Equivalent: `dart run build_runner build --delete-conflicting-outputs`.

Generates [`lib/core/di/injection.config.dart`](../lib/core/di/injection.config.dart) (and any other `build_runner` outputs you add). There is **no** Freezed code generation in this template by default.

## 5. Android release keystore

1. Generate a keystore if needed:
   ```bash
   keytool -genkey -v -keystore app.jks -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Place it under `android/app/` (or your chosen path).
3. Copy `android/keystore.properties.example` → `android/keystore.properties` and fill passwords and alias (match `build.gradle.kts` expectations).

## 6. Run and build

```bash
make run-dev
make run-prod
```

| Target | Use |
| --- | --- |
| `make gen` / `make gen-watch` | Injectable / build_runner |
| `make build-apk-dev` / `make build-apk-prod` | APK |
| `make build-appbundle-*` | Play Bundle |
| `make ios-config` | Regenerate iOS config from `env/*.json` |
| `make build-ios-dev` / `make build-ios-prod` | iOS |
| `make build-ipa-dev` / `make build-ipa-prod` | IPA |

## 7. Troubleshooting

```bash
flutter clean
flutter pub get
dart run build_runner clean
make gen
```

- **Android:** flavor names must be `development` / `production` (see `Makefile` and Gradle). Always pass `--flavor` (`make run-dev`, or the **Fonkhana License (main-dev)** launch config). A run without a flavor makes Gradle emit `app-development-debug.apk` / `app-production-debug.apk`, and Flutter then reports that it could not find an `.apk`.
- **iOS:** use the same schemes (`development` / `production`). Scheme **Pre-actions** run `./scripts/ios_env_xcconfig.sh` before Build / Run / Archive; you can still run `make ios-config` manually after editing `env/*.json`.

## 8. Branch sync: `dev` ↔ `arch-mason`

This repo maintains four branches:

| Branch | Purpose |
| --- | --- |
| **`dev`** | Runnable app template — **must never contain Mason bricks or Mason-only tooling**. Holds both Cursor and Claude rules. |
| **`arch-mason`** | Same shared app code + `bricks/`, Mason docs, and brick generator. Holds both Cursor and Claude rules (plus four brick mirrors). |
| **`arch-with-cursor`** | Cursor-only rules/skills (`.cursor/`). Must stay free of `.claude/`. |
| **`arch-with-claude`** | Claude-only rules/skills (`.claude/`). Must stay free of `.cursor/`. |

### Shared paths (sync both ways)

- `lib/`, all `app_*/` path packages
- `docs/` except Mason-only files (see below)
- `.cursor/rules/`, `.claude/`
- `.github/`, `android/`, `ios/`
- Root config: `pubspec.yaml`, `Makefile`, `env/`, `analysis_options.yaml`, etc.

### Mason-only (stay on `arch-mason` — never merge into `dev`)

- `bricks/` (entire tree)
- `docs/mason_bricks_guide_ar.md`
- `docs/assets/mason-beetleware-arch-questions.png`
- `tool/generate_module_bricks.dart`
- Extra `.gitignore` entries: `bricks/**/hooks/build/`, `bricks/**/hooks/pubspec.lock`
- Extra `.cursor/hooks/dart-format.sh` case block skipping `bricks/` / `__brick__/`

### When you change `dev` (normal app work)

1. Commit on `dev`, push `origin/dev`.
2. Merge into `arch-mason`:
   ```bash
   git checkout arch-mason
   git merge dev
   ```
3. Mirror touched shared paths into brick copies (merging `dev` does **not** update `bricks/`):
   ```bash
   BRICK='bricks/beetleware_arch/__brick__/fonkhana_license'

   # Example: after lib/ or app_* changes
   rsync -a lib/ "$BRICK/lib/"
   rsync -a app_swipe_refresh/ "$BRICK/app_swipe_refresh/"
   rsync -a app_swipe_refresh/ bricks/modules/app_swipe_refresh/__brick__/app_swipe_refresh/

   # Rules / skills (four brick mirrors)
   rsync -a .cursor/ "$BRICK/.cursor/"
   rsync -a .claude/ "$BRICK/.claude/"
   rsync -a .cursor/ bricks/modules/cursor_rules/__brick__/.cursor/
   rsync -a .claude/ bricks/modules/claude_rules/__brick__/.claude/
   # In brick copies only, replace "Beetleware" with Fonkhana License
   ```
   Rule of thumb:
   - `lib/**` → main brick `lib/**`
   - `app_<name>/**` → main brick + `bricks/modules/app_<name>/__brick__/app_<name>/` (if that module brick exists)
   - `.cursor/**` → main brick + `bricks/modules/cursor_rules/__brick__/.cursor/`
   - `.claude/**` → main brick + `bricks/modules/claude_rules/__brick__/.claude/`
4. Commit + push `arch-mason`.
5. Cursor-only variant:
   ```bash
   git checkout arch-with-cursor
   git checkout dev -- .cursor/
   # confirm no .claude/ files
   ```
6. Claude-only variant:
   ```bash
   git checkout arch-with-claude
   git checkout dev -- .claude/
   # confirm no .cursor/ files
   ```

### When you change `arch-mason` shared files (not bricks)

If you edit root `lib/`, `app_*/`, docs, or rules on `arch-mason`:

1. **Do not** `git merge arch-mason` into `dev` (that would pull in all Mason commits/files).
2. Selectively bring shared files only:
   ```bash
   git checkout dev
   git checkout arch-mason -- lib/ app_swipe_refresh/ app_loaders/ docs/ .cursor/rules/ .claude/
   # omit: bricks/, docs/mason*, tool/generate_module_bricks.dart
   ```
3. Verify `dev` has no Mason artifacts:
   ```bash
   test ! -d bricks && git diff --name-only | grep -E '^bricks/|mason' && echo FAIL || echo OK
   ```
4. Commit on `dev`, push.
5. Optionally merge `dev` back into `arch-mason` to keep histories aligned, then re-mirror brick copies if needed.

### Safety checklist before pushing `dev`

- [ ] No `bricks/` directory
- [ ] No `docs/mason_bricks_guide_ar.md`
- [ ] No `tool/generate_module_bricks.dart`
- [ ] `.cursor/hooks/dart-format.sh` has **no** `bricks/` / `__brick__` skip block
- [ ] `.gitignore` has **no** `bricks/**/hooks/` entries

### Conflict guidance

| Scenario | Resolution |
| --- | --- |
| Merge `dev` → `arch-mason` conflicts in shared files | Fix in favor of `dev` (source of truth for the runnable app), then mirror to bricks |
| Theme/colors differ again | Prefer `dev` token semantics unless intentionally changing Mason prompt defaults |
| Mason brick template uses Mustache (`#1D5FAE`) | Do **not** copy Mustache versions back to `dev` root `lib/` — only sync the non-templated runnable app on `dev` |
