# Contributing

## Code style

- Follow [`analysis_options.yaml`](../analysis_options.yaml) (extends `very_good_analysis` where configured).
- Prefer **single quotes** for strings.
- Declare return types explicitly.
- Use `const` when possible.
- Dart **3.11+** [dot shorthands](FLUTTER_DART_STYLE.md) where readability is clear.

Run from the **app package root** (directory containing the main `pubspec.yaml`):

```bash
flutter analyze
dart run beetleware_lints
```

## Naming conventions

| Kind | Pattern | Example |
| --- | --- | --- |
| Dart files | `snake_case` | `login_screen.dart` |
| Cubits | `{Feature}Cubit` | `LoginCubit` |
| Screens | `{Feature}Screen` or `*Tab` | `LoginScreen`, `MoviesTab` |
| Repository (interface) | `{Feature}Repository` | `AuthRepository` |
| Repository (impl) | `{Feature}RepositoryImpl` | `AuthRepositoryImpl` |
| Remote data source | `{Feature}RemoteDataSource` or `*DataSource` | `AuthRemoteDataSource` |
| Use cases | `{Verb}{Noun}UseCase` | `LoginUseCase` |
| App widgets | `App*` | `AppButton`, `AppImage` |
| Theme / tokens | `App{Role}` | `AppColors`, `AppSpacing` |

### States

States extend **`BaseState`** from [`base_state.dart`](../lib/core/base/base_state.dart). This template does **not** require Freezed for feature states.

Common patterns:

- Shared primitives: `IdleState`, `LoadingState`, `EmptyState`, `ErrorState`, `SuccessState<T>`.
- Feature-specific: e.g. `MoviesReadyState`, `SignupFormState`.
- Single class + `copyWith`: e.g. `CategoriesState`, `HomeState`.

Pick one or combine per feature; see [README.md — State modeling](../README.md).

## Git workflow

1. Branch from `main` (or your team’s default branch).
2. Implement with tests where practical.
3. `flutter analyze` and `dart run beetleware_lints`.
4. `flutter test`.
5. Open a PR with a clear description.

## Documentation

If you change public patterns (DI, navigation, env keys), update the root **README.md** and any affected **docs/** page in the same PR.

## Tests

- Unit tests for Cubits and use cases.
- Widget tests for critical screens.
- Integration tests for main flows as the project grows.

## Pull requests

1. Keep diffs focused; avoid unrelated refactors.
2. Ensure CI / analyze passes.
3. Request review and address feedback before merge.
