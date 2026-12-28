# Fonkhana License

Flutter **Clean Architecture** template: feature-first `lib/features`, shared `lib/core`, **Cubit** state, **Dio** networking, **GoRouter** navigation, **GetIt + Injectable** DI, and a token-based **design system**.

This README is the **primary onboarding guide** for this repository. Files under [`docs/`](docs/) are **kept in sync** as focused supplements (setup detail, API/network, components, architecture, loaders, Dart style); if anything conflicts, trust **this README + source code**.

---

## Tech stack

| Area | Packages / tools |
| --- | --- |
| **UI** | Flutter, `flutter_screenutil`, `flutter_svg`, `shimmer`, `cached_network_image`, `cupertino_icons` |
| **State** | `flutter_bloc` (Cubit), `dartz` (`Either`, `Failure`) |
| **DI** | `get_it`, `injectable`, `build_runner` + `injectable_generator` |
| **Navigation** | `go_router` |
| **Network** | `dio` (+ local path packages for logging / dev inspector) |
| **Storage** | `flutter_secure_storage`, `shared_preferences` |
| **i18n** | `flutter_localizations`, generated ARB (`intl`) |
| **Logging** | `logger` (see `AppLogger`) |
| **Analysis** | `very_good_analysis`, project runner `beetleware_lints` |

Path packages (`app_*`) are documented in each package’s [`README.md`](app_loaders/README.md) and summarized [below](#path-packages-local-modules).

---

## Getting started

### 1. Clone and install

```bash
git clone <repo-url>
cd beetleware-arch
flutter pub get
```

Use a Flutter SDK compatible with `environment.sdk` in [`pubspec.yaml`](pubspec.yaml) (Dart **3.11+**).

### 2. Rename the app (Android, iOS, Flutter)

- **Android** — In `android/app/build.gradle.kts`, set `namespace` and `applicationId` to your id (e.g. `com.company.app`). Move `MainActivity.kt` from `android/app/src/main/kotlin/com/beetleware/bw/` to the matching folder, update its `package` line, and keep `AndroidManifest.xml` pointing at `.MainActivity`.
- **iOS** — In Xcode, set **Bundle Identifier** to the same id. After changing env JSON, run `make ios-config` (see [Makefile](Makefile)).
- **Flutter package name** — Change `name:` in root [`pubspec.yaml`](pubspec.yaml) and replace imports `package:fonkhana_license/...` across `lib/` (or keep the name and only change native ids—consistent naming is recommended).

Search/replace example for native folders: `com.fonkhana.license` → your application id.

### 3. Environment (`env/*.json`)

Configuration is **compile-time** via `--dart-define-from-file` (no `.env` file at runtime). Edit:

- [`env/dev.json`](env/dev.json)
- [`env/prod.json`](env/prod.json)

| JSON key | Purpose |
| --- | --- |
| `ENV` | `dev` or `prod` → [`EnvConfig.isDev`](lib/core/config/env_config.dart) / `isProd` |
| `BASE_URL` | Dio `baseUrl` |
| `BASE_IMAGE_URL` | CDN / image host base (if you use it in code) |
| `APP_NAME` | Display name / branding |
| `MAPS_API_KEY` | Maps (also wired into Android/iOS manifests where configured) |
| `ENABLE_CHUCKER` | `"true"` / `"false"` — dev HTTP inspector ([`app_chucker`](app_chucker/README.md)) |

Dart access: [`lib/core/config/env_config.dart`](lib/core/config/env_config.dart) (`String.fromEnvironment`).

**Run / build** using the Makefile so defines are applied:

```bash
make run-dev    # development flavor + env/dev.json
make run-prod   # production flavor + env/prod.json
```

### 4. Align `ApiResponse` with your backend

[`ApiResponse<T>`](lib/core/network/models/api_response.dart) expects a **JSON object** with optional keys:

- `data` — passed to your `mapper`, or if `data` is null the **whole JSON** is passed to `mapper`
- `message`, `code`, `statusCode` (fallback to HTTP status from Dio)

[`RemoteDataSource.safeApiCall`](lib/core/network/remote_data_source.dart) builds `ApiResponse` from `response.data` and throws [`ServerException`](lib/core/network/exceptions/app_exceptions.dart) when `!apiResponse.isSuccess` (HTTP status not in 2xx).

If your API shape differs, adjust `ApiResponse.fromJson` or parse inside a dedicated data source method, then throw `ServerException` / `NetworkException` consistently so [`BaseRepository.execute`](lib/core/base/base_repository.dart) can map to `Failure`.

### 5. Code generation (Injectable)

```bash
make gen
# or: dart run build_runner build --delete-conflicting-outputs
```

Regenerate after adding/changing `@injectable`, `@lazySingleton`, `@module`, or `@Named` registrations. Generated file: [`lib/core/di/injection.config.dart`](lib/core/di/injection.config.dart).

### 6. Run the app

```bash
make run-dev
```

### Makefile reference

| Target | Description |
| --- | --- |
| `make gen` | `build_runner` build (injectable, etc.) |
| `make gen-watch` | Watch mode |
| `make run-dev` / `make run-prod` | Run with flavor + env JSON |
| `make build-apk-dev` / `make build-apk-prod` | Android APK |
| `make build-appbundle-dev` / `make build-appbundle-prod` | Android App Bundle |
| `make ios-config` | Regenerate iOS xcconfig from `env/*.json` |
| `make build-ios-dev` / `make build-ios-prod` | iOS build |
| `make build-ipa-prod` | IPA (production) |

### Troubleshooting

```bash
flutter clean
flutter pub get
dart run build_runner clean
make gen
```

---

## Project structure (`lib/`)

```
lib/
├── main.dart
├── app.dart
├── l10n/                      # Generated localizations (ARB output)
├── core/
│   ├── assets/                # Asset path registries (images, fonts, SVG, lottie, sounds)
│   ├── auth/                  # AuthenticationService, AuthEventBus
│   ├── base/                  # BaseScreen, BaseCubit, BaseState, BaseRepository, ScreenOptions
│   ├── config/                # EnvConfig (dart-define)
│   ├── data/models/           # Shared models (e.g. pagination)
│   ├── di/                    # get_it + injectable modules
│   ├── domain/                # Failure, ErrorMapper, PaginatedResult, user-facing messages
│   ├── localization/          # LocalizationService, l10n helpers, message keys
│   ├── navigation/            # GoRouter, Routes, AppNavigation, transitions
│   ├── network/               # Dio, RemoteDataSource, ApiResponse, interceptors, API routes
│   ├── overlays/              # ToastManager, OverlayManager
│   ├── responsive/            # ScreenDesign (ScreenUtil design size)
│   ├── services/              # App-level wiring (e.g. connectivity + toasts)
│   ├── settings/              # AppSettingsCubit (theme, etc.)
│   ├── storage/               # Secure + preferences abstractions
│   ├── theme/                 # Tokens, foundations, ThemeData, extensions
│   ├── utils/                 # Logger, screen extensions, helpers
│   └── widgets/               # AppButton, AppImage, lists, shimmer, dialogs/sheets
└── features/
    ├── auth/                  # data / domain / presentation (full clean layers)
    ├── home/                  # Shell host + tabs (presentation)
    ├── movies/                # data / domain / presentation
    ├── profile/               # presentation
    └── splash/                # splash flow (flat under feature)
```

---

## Architecture overview

```mermaid
flowchart TB
  subgraph presentation [Presentation]
    screens[Screens_BaseScreen]
    cubits[Cubits_BaseCubit]
    widgets[Widgets]
  end
  subgraph domain [Domain]
    entities[Entities]
    usecases[UseCases]
    reposAbstr[Repository_interfaces]
  end
  subgraph data [Data]
    reposImpl[Repository_impl]
    ds[RemoteDataSource]
    models[DTO_Models]
  end
  subgraph infra [Infrastructure]
    dio[Dio]
    storage[SecureStorage_Prefs]
    router[GoRouter]
  end
  screens --> cubits
  cubits --> usecases
  usecases --> reposAbstr
  reposAbstr -.-> reposImpl
  reposImpl --> ds
  ds --> dio
  reposImpl --> models
  cubits --> widgets
  dio --> storage
  screens --> router
```

**Dependency rule:** domain does not import Flutter or Dio; data sources implement network access; repositories translate exceptions into `Either<Failure, T>`.

### Data flow (happy path)

```mermaid
sequenceDiagram
  participant UI as Screen
  participant C as Cubit
  participant UC as UseCase
  participant R as Repository
  participant DS as RemoteDataSource
  participant D as Dio
  UI->>C: user action
  C->>UC: call
  UC->>R: call
  R->>DS: await API
  DS->>D: HTTP
  D-->>DS: Response
  DS-->>R: model or throws
  R-->>C: Either Right or Left
  C-->>UI: emit state
```

[`BaseRepository.execute`](lib/core/base/base_repository.dart) runs an async action and returns **`Right(result)`** or **`Left(Failure)`** after mapping `ServerException` / `NetworkException` via [`ErrorMapper`](lib/core/domain/error_mapper.dart).

---

## Base classes and how they connect

| Class | Role |
| --- | --- |
| [`BaseState`](lib/core/base/base_state.dart) | Common states: `IdleState`, `LoadingState`, `EmptyState`, `ErrorState`, `SuccessState<T>`; features may add subclasses (e.g. `MoviesReadyState`). |
| [`BaseCubit<S>`](lib/core/base/base_cubit.dart) | `runRequest` runs `Future<Either<Failure, T>>` from repos; optional auto-emit `ErrorState` on `Left`. |
| [`BaseScreen<C, S>`](lib/core/base/base_screen.dart) | Scaffold + `AppAppBar` from [`ScreenOptions`](lib/core/base/screen_options.dart); **`BlocListener`** shows **error toast** on `ErrorState`; override `onInit` / `onBlocStateChanged` / `buildBody`. |
| [`BaseRepository`](lib/core/base/base_repository.dart) | `execute(() async { ... })` → `Either<Failure, T>`. |

```mermaid
flowchart LR
  subgraph screenFlow [BaseScreen]
    L[BlocListener_ErrorState_to_ToastManager]
    B[buildBody_BlocBuilder]
  end
  subgraph cubitFlow [BaseCubit]
    RR[runRequest_repo_Either]
  end
  subgraph repoFlow [BaseRepository]
    EX[execute_try_catch_Failure]
  end
  B --> cubitFlow
  L --> cubitFlow
  cubitFlow --> repoFlow
```

Cubits are **provided** at the route level (see [`app_router.dart`](lib/core/navigation/app_router.dart)), not inside `BaseScreen`.

---

## State modeling (two styles)

### Approach A — Phase states + optional feature state (union-style)

Use shared states (`LoadingState`, `EmptyState`, `ErrorState`, `SuccessState<T>`) plus a dedicated ready state when you need typed data.

**Example:** [`MoviesCubit`](lib/features/movies/presentation/cubit/movies_cubit.dart) emits `LoadingState`, `MoviesReadyState`, `EmptyState`, `ErrorState`; UI uses `switch (state) { ... }` in [`movies_tab.dart`](lib/features/movies/presentation/screens/movies_tab.dart).

**When:** list screens, auth steps, flows where **distinct UI phases** are clearest as separate state types.

### Approach B — Single mutable state + `copyWith`

One class extends `BaseState` and holds flags + data; update with `copyWith`.

**Example:** [`CategoriesCubit`](lib/features/movies/presentation/cubit/categories_cubit.dart) + [`CategoriesState`](lib/features/movies/presentation/cubit/categories_state.dart) (`isLoading`, `movies`, `isGrid`).

**When:** one screen keeps **several fields in sync** (tabs, toggles, detail + similar list).

You can **mix** both (e.g. form state + `LoadingState` on submit) — see signup flow.

---

## Dependency injection

- **Locator:** [`getIt`](lib/core/di/injection.dart) (`GetIt.instance`)
- **Bootstrap:** `await configureDependencies()` → `@InjectableInit()` extension on `GetIt`
- **Modules:**
  - [`AppModule`](lib/core/di/app_module.dart) — `AppConnectivityManager`
  - [`NetworkModule`](lib/core/di/network_module.dart) — `Dio`, `@Named('refreshDio')`, `AppDioLoggingInterceptor`
  - [`StorageModule`](lib/core/di/storage_module.dart) — `FlutterSecureStorage`, `SharedPreferences` (`@preResolve`)

**Registering new types:**

- `@injectable` — new instance per resolution (typical for **Cubits**, **UseCases**).
- `@lazySingleton` — one shared instance (services, `Dio`, `ToastManager`, data sources as configured).
- `@LazySingleton(as: Interface)` on implementation — bind abstraction (e.g. `AuthRepository`).

Then run `make gen`.

### DI overview (simplified)

```mermaid
flowchart TB
  subgraph netMod [NetworkModule]
    dioMain[Dio]
    dioRefresh["Dio_refreshDio"]
    logI[AppDioLoggingInterceptor]
  end
  subgraph storMod [StorageModule]
    sec[FlutterSecureStorage]
    prefs[SharedPreferences]
  end
  authI[AuthInterceptor]
  errI[ErrorInterceptor]
  authDS[AuthRemoteDataSource]
  movDS[MoviesRemoteDataSource]
  authRepo[AuthRepository_impl]
  movRepo[MoviesRepository_impl]
  dioMain --> authDS
  dioMain --> movDS
  authI --> dioMain
  errI --> dioMain
  logI --> dioMain
  sec --> SecureDataStorage
  prefs --> AppPreferencesStorage
  authDS --> authRepo
  movDS --> movRepo
```

---

## Network layer

**Pipeline:** `Dio` → **interceptors** (`AuthInterceptor`, optional Chucker, `ErrorInterceptor`, dev-only `AppDioLoggingInterceptor`) → **`RemoteDataSource.safeApiCall`** → **`BaseRepository.execute`** → **Cubit** folds `Either`.

- **Auth:** [`AuthInterceptor`](lib/core/network/interceptors/auth_interceptor.dart) — Bearer token, `Accept-Language`, JSON headers.
- **Errors / refresh:** [`ErrorInterceptor`](lib/core/network/interceptors/error_interceptor.dart) — 401 + refresh contract, avoids loops with `@Named('refreshDio')` via [`RefreshTokenService`](lib/core/network/refresh_token_service.dart); connection/timeout mapped to `NetworkException` with keys from [`NetworkErrorKeys`](lib/core/network/constants/network_error_keys.dart).
- **Failures:** [`ServerFailure`](lib/core/domain/failure.dart) carries `ApiResponse<dynamic>`; `NetworkFailure` carries a message key; `UnknownFailure` for the rest. Map to UI strings with [`failureUserMessage`](lib/core/domain/failure_user_message.dart).

---

## Navigation

- **Router:** [`AppRouter`](lib/core/navigation/app_router.dart) — `GoRouter` + `AppContext.navigatorKey`
- **Paths:** [`Routes`](lib/core/navigation/routes.dart)
- **API:** [`AppNavigation`](lib/core/navigation/app_navigation.dart) — `go`, `push`, `pushReplacement`, `replace`, `pop`, `canPop`, optional `context:` or use `AppContext.get()`

**Tab shell:** `ShellRoute` wraps [`HomeScreen`](lib/features/home/presentation/screens/home_screen.dart) and provides [`HomeCubit`](lib/features/home/presentation/cubit/home_cubit.dart); child routes are `Routes.moviesTab`, `Routes.categoriesTab`, `Routes.profileTab` with their own `BlocProvider` per tab.

**Pass data:** `AppNavigation.push(Routes.movieDetails, extra: movie)` — read with `GoRouterState.of(context).extra`.

---

## Design system and theme

Layers: **primitives** → **tokens** → **foundations** (`AppSpacing`, `AppRadius`, `AppTypography`, …) → **`ThemeData`** + **`ThemeExtension`** (`AppColors`, `AppTextStyles`).

**Access in widgets:**

```dart
context.colorScheme
context.textTheme
context.appColors   // ThemeExtension — must be registered in AppTheme
context.textStyles
```

Update brand colors in [`lib/core/theme/tokens/colors.dart`](lib/core/theme/tokens/colors.dart) and [`lib/core/theme/primitives/color_primitives.dart`](lib/core/theme/primitives/color_primitives.dart). Wire fonts in [`pubspec.yaml`](pubspec.yaml) under `flutter.fonts` and name them in [`lib/core/assets/fonts/app_fonts.dart`](lib/core/assets/fonts/app_fonts.dart).

---

## Responsive sizing (ScreenUtil)

- Design reference: [`ScreenDesign`](lib/core/responsive/screen_design.dart) — **375 × 812**.
- [`App`](lib/app.dart) should wrap the app with `ScreenUtilInit` using that size (see existing code).

**Do not use** raw ScreenUtil `.w` / `.h` / `.sp` / `.r` in feature UI. Use **[`screen_extensions.dart`](lib/core/utils/screen_extensions.dart):**

| Extension | Meaning |
| --- | --- |
| `.width` | logical width scale |
| `.height` | logical height scale |
| `.radius` | corner radius |
| `.fontSize` | text size |

This is enforced by project conventions / `beetleware_lints`.

---

## Assets

Physical folders (see [`pubspec.yaml`](pubspec.yaml) `flutter.assets`):

- `assets/images/`, `assets/icons/svg/`, `assets/animations/`, `assets/sounds/`, `assets/json/`
- Fonts under `assets/fonts/` (declared in `pubspec.yaml`)

Register new files or folders in **`pubspec.yaml`**. Central constants live under [`lib/core/assets/`](lib/core/assets/) (`AppImages`, `SvgIcons`, `AppLotties`, `AppFonts`, `AppSounds`, [`assets.dart`](lib/core/assets/assets.dart)).

---

## Components (core widgets)

Import from barrels where possible (`widgets/buttons/buttons.dart`, `widgets/shimmer/shimmer.dart`).

| Widget | Notes |
| --- | --- |
| `AppButton` | Filled primary; variants `.iconLeading`, `.svgLeading`, `.pngLeading`; loading uses `AppLoader` |
| `AppOutlinedButton`, `AppTextButton`, `AppIconButton` | Same family |
| `AppImage` | Asset / network / file / SVG; `.avatar` helper; tap opens viewer via `ImageUtil` when configured |
| `AppTextField`, `AppDropdown`, `AppCheckbox`, `DatePickerFormField` | Form controls |
| `AppLoader` | Shared spinner ([`app_loaders`](app_loaders/README.md)) |
| `AppListView`, `AppGridView` | List/grid with consistent spacing |
| `ShimmerBlock`, `ShimmerWrapper` | Loading placeholders |

**Overlays (no `BuildContext` required):** resolve [`OverlayManager`](lib/core/overlays/overlay_manager.dart) from `getIt`:

- `successDialog`, `errorDialog`, `confirmationDialog`
- `infoSheet`, `confirmationSheet`, `successSheet`
- Lower-level: `dialog`, `bottomSheet`

**Toasts:** [`ToastManager`](lib/core/overlays/toast_manager.dart) — `show`, `showSuccess`, `showError` (used by `BaseScreen` for `ErrorState`).

---

## Localization

- Source: ARB files + [`l10n.yaml`](l10n.yaml); `flutter gen-l10n` produces `lib/l10n/`.
- App entry uses `AppLocalizations` + [`LocalizationService`](lib/core/localization/localization_service.dart).
- **Default locale:** `ar_EG`; **supported:** `en_US`, `ar_EG`.
- In widgets, prefer the `l10n` getter from [`app_l10n.dart`](lib/core/localization/app_l10n.dart) (e.g. `l10n.login`) after `AppL10n` is wired for the current `BuildContext`.

---

## Storage

| API | Implementation | Use for |
| --- | --- | --- |
| [`SecureDataStorage`](lib/core/storage/secure_data_storage.dart) | [`SecureStorage`](lib/core/storage/secure_storage.dart) (`flutter_secure_storage`) | Access tokens, refresh token, user id |
| [`AppPreferencesStorage`](lib/core/storage/app_preferences_storage.dart) | [`PreferencesStorage`](lib/core/storage/preferences_storage.dart) | Theme mode, locale, non-sensitive prefs |

Key enums: [`StorageKey`](lib/core/storage/storage_keys.dart), [`PreferencesKey`](lib/core/storage/storage_keys.dart).

---

## Naming conventions

- **Files:** `snake_case.dart`
- **App widgets:** `App*` (`AppButton`, `AppImage`)
- **Theme types:** `AppColors`, `AppSpacing`, `AppRadius`, …
- **Features:** `{Feature}Cubit`, `{Feature}Screen`, `*Repository`, `*RemoteDataSource`, `*UseCase`
- **Routes:** `Routes.camelCasePath` constants

---

## Linting

- Analyzer: [`analysis_options.yaml`](analysis_options.yaml) includes `very_good_analysis`.
- Project CLI: `dart run beetleware_lints` from the **app root** (same directory as this `pubspec.yaml`).
- Dart **3.11+** dot shorthands: see [`docs/FLUTTER_DART_STYLE.md`](docs/FLUTTER_DART_STYLE.md).

---

## Path packages (local modules)

Each package has its own `README.md` with setup and **in-repo usage** examples.

| Package | Purpose | Doc |
| --- | --- | --- |
| `app_loaders` | Loading indicators | [app_loaders/README.md](app_loaders/README.md) |
| `app_swipe_refresh` | Pull-to-refresh + load more (haptics/sound) | [app_swipe_refresh/README.md](app_swipe_refresh/README.md) |
| `app_dio_logger` | Dio console logging (dev) | [app_dio_logger/README.md](app_dio_logger/README.md) |
| `app_chucker` | Dev HTTP inspector (Dio + UI) | [app_chucker/README.md](app_chucker/README.md) |
| `app_connectivity_manager` | Offline / online / slow detection | [app_connectivity_manager/README.md](app_connectivity_manager/README.md) |
| `app_firebase` | Firebase bootstrap helpers | [app_firebase/README.md](app_firebase/README.md) |
| `app_local_notification` | Local notifications facade | [app_local_notification/README.md](app_local_notification/README.md) |
| `app_pin_code` | PIN / OTP fields | [app_pin_code/README.md](app_pin_code/README.md) |
| `app_media_picker` | Media & file picking | [app_media_picker/README.md](app_media_picker/README.md) |
| `app_image_viewer` | Full-screen image viewer | [app_image_viewer/README.md](app_image_viewer/README.md) |
| `beetleware_lints` | Custom project lints (dev) | [beetleware_lints/README.md](beetleware_lints/README.md) |

Index of path deps in prose: [`docs/MODULES.md`](docs/MODULES.md).

---

## Further reading (`docs/`)

| Doc | Topic |
| --- | --- |
| [`docs/SETUP.md`](docs/SETUP.md) | Rename, env, keystore, Makefile, troubleshooting |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Layers, base classes, data flow |
| [`docs/API.md`](docs/API.md) | Dio, `ApiResponse`, interceptors, `Either` / `Failure` |
| [`docs/COMPONENTS.md`](docs/COMPONENTS.md) | `App*` widgets, overlays, screen extensions |
| [`docs/NAVIGATION.md`](docs/NAVIGATION.md) | `AppNavigation`, shell tabs, `extra` |
| [`docs/MODULES.md`](docs/MODULES.md) | Path packages index + links to each `README.md` |
| [`docs/LOADERS.md`](docs/LOADERS.md) | Loader naming + optional in-app GIF assets |
| [`docs/FLUTTER_DART_STYLE.md`](docs/FLUTTER_DART_STYLE.md) | Dot shorthands, release builds |
| [`docs/CONTRIBUTING.md`](docs/CONTRIBUTING.md) | Style, naming, PR process |

---

## License

Add your license here.
