# Fonkhana License Claude Code Rules

This file is always-on guidance for Claude Code in this repository.
Read `README.md` and `docs/ARCHITECTURE.md` before implementing non-trivial changes.

## 1) Core Architecture
- Follow Clean Architecture: `presentation -> domain -> data`.
- Keep domain layer framework-agnostic.
- Prefer these base abstractions:
  - `BaseScreen`
  - `BaseCubit`
  - `BaseRepository`
  - `RemoteDataSource.safeApiCall`
- Keep flow: UI -> Cubit -> UseCase (if feature has it) -> Repository -> RemoteDataSource.
- Return failures using project `Failure` + `Either` conventions.
- Prefer **composition over inheritance** for models and entities. Example: `ArticleDetailsModel` holds an `ArticleModel` field instead of extending it.

## 2) Navigation (Hard Rule)
- Use only `lib/core/navigation/app_navigation.dart`.
- Do not call `Navigator.*` directly in feature code.
- Do not call `GoRouter.*` directly in feature code.
- Call `AppNavigation` only from presentation (screens/widgets, e.g. `BlocListener` after state changes). **Do not navigate from cubits** — cubits emit state; the UI decides routing.

## 3) Responsive Sizing (Hard Rule)
- Use only extensions from `lib/core/utils/screen_extensions.dart`:
  - `.width`, `.height`, `.radius`, `.fontSize`
- Do not use `.w`, `.h`, `.sp`, `.r` directly.
- Do not hard-code non-responsive sizing values.
- Prefer `AppSpacing` tokens.
- Padding/margins in feature UI must use `AppPaddings` (`symmetric`, `only`, `directional`). Do not write raw `EdgeInsets` / `EdgeInsetsDirectional` in features.
- Widget `.paddingAll` / `.paddingSymmetric` / `.paddingOnly` only when the widget has no `padding` property (never on `Container`, `Padding`, `ListView`).
- Use `spacing:` on `Row`/`Column` instead of `SizedBox` separators.
- Radii: t-shirt sizes (`AppRadius.xSm` … `xxxl`) or `N.radius`. Never `AppRadius.logo`-style getters.

## 4) Design System + Theming
- Color lookup order:
  1. `context.colorScheme` when a Material slot exists.
  2. `SemanticColors` for stable hues that do not change light/dark.
  3. `context.appColors` only for values that differ between light and dark.
- Widgets must never read `ColorPrimitives`.
- Do not use `SemanticColors` for mode-varying neutrals.
- Gradients only via `context.gradients`.
- Tint SVG/PNG with `AppColorFilter.tint(color)`.
- Typography: `context.textTheme` → `context.textStyles` → `.copyWith()`.
- `AppTextStyles` names must be Material role + color suffix (`displayLargePrimary`). Forbidden: `textButtonBold`, `languageChip`, `inputHint`.
- Font sizes are t-shirt (`FontSize.xs` … `xxxl`) or `N.fontSize`.
- Do not instantiate `TextStyle(...)` inline in feature UI.
- Default text color is `onSurface`.

## 5) UI Components
- Prefer shared components:
  - `AppButton`, `AppTextField`, `AppImage`
  - `AppSwipeRefresh`, `AppListView`, `AppGridView`
  - `ShimmerBlock` and existing app widgets
- If page contains list with refresh/pagination, use `AppSwipeRefresh`.
- Use `AppListView` only — do not use `ListView`, `ListView.builder`, or `ListView.separated` in feature code.
- Form validators must come from `ValidationUtils`.
- External launches (sms, phone, maps, email, browser) go through `AppLauncherUtils`.

## 6) Cubit Rules
- All async/API cubit requests must use `runRequest` from `BaseCubit`.
- Place API methods at the end under:
  - `/// APIs & Requests ##########`
- In `fold`, keep left side minimal:
  - use `(_) {}` unless custom error handling is required.
- Keep **navigation, dialogs, and SnackBars out of cubits**. Handle them in `BaseScreen` / widgets from emitted state (see `SplashScreen` + `LoadedState` + `SplashCubit.isLoggedIn`).
- Do not duplicate literals — expose getters/constants (`AppSettingsCubit.isEnglish`, `AppLocales.arabicLocale`).

Use section markers:
- Cubit:
  - `/// Constructor & Data ##########`
  - `/// Event Handlers ##########`
  - `/// Business Logic ##########`
  - `/// APIs & Requests ##########`
- Screen:
  - `/// Constructor & Data ##########`
  - `/// Lifecycle Methods ##########`
  - `/// Build Methods ##########`
  - `/// Event Handlers & UI Logic ##########`
- Simple widget:
  - `/// Constructor & Data ##########`
  - `/// Build Methods ##########`

## 7) Feature/File Structure
- Respect existing feature structure under `lib/features`.
- Never create a new `StatefulWidget` for a screen — `BaseScreen` is already stateful (`onInit` / `onDispose`).
- Create a separate widget class only when:
  1. It is a list item named `<Thing>ItemWidget` (example: `MovieItemWidget`) under `presentation/widgets/`.
  2. It is reused across multiple screens.
- Otherwise use a private method, e.g. `Widget _statusRow(BuildContext context) { ... }`.
- File naming must stay `snake_case.dart`.
- Naming conventions:
  - `{Feature}Cubit`
  - `{Feature}Screen`
  - `{Feature}Repository`
  - `{Feature}RemoteDataSource`
  - shared reusable widgets prefixed with `App`.

## 8) Localization (Hard Rule)
- No hardcoded user-facing strings in UI.
- Every key must exist in both:
  - `lib/l10n/app_en.arb`
  - `lib/l10n/app_ar.arb`
- Keep key names and placeholders aligned between both files.

## 9) Storage Rules
- Use `SecureDataStorage` for secrets/tokens/auth data.
- Use `AppPreferencesStorage` for normal app preferences.

## 10) Comment/Language Rules
- Write comments in English only.
- Never add Arabic comments.
- Keep comments short and only when logic is non-obvious.

## 11) Formatting and Quality
- Ensure changed Dart files are formatted with `dart format`.
- Keep imports clean and avoid dead code.
- Match existing style and patterns in nearby files.

## 12) Implementation Checklist
Before finalizing any task, verify:
1. Navigation only via `AppNavigation` from presentation, not from cubits.
2. Responsive sizing via screen extensions only; padding via `AppPaddings`.
3. Theme/style from `colorScheme` / `SemanticColors` / `appColors` / `textTheme` / `textStyles`.
4. Cubit API calls use `runRequest` in APIs section.
5. ARB keys synced in both languages.
6. Shared components preferred; `AppListView` instead of raw `ListView`.
7. Models use composition, not inheritance.
