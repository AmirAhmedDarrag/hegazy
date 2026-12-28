# Navigation

The app uses [go_router](https://pub.dev/packages/go_router) with a thin wrapper: [`AppNavigation`](../lib/core/navigation/app_navigation.dart). Paths live in [`routes.dart`](../lib/core/navigation/routes.dart); route → screen wiring is in [`app_router.dart`](../lib/core/navigation/app_router.dart).

Full overview: root [README.md](../README.md) (Navigation section).

## API

- `AppNavigation.go(path, extra: …)` — replace stack
- `AppNavigation.push` / `pushReplacement` / `replace` / `pop` / `canPop` / `refresh` / `restore`

## Tab shell (home)

Bottom tabs are implemented with **`ShellRoute`**: one shell provides [`HomeScreen`](../lib/features/home/presentation/screens/home_screen.dart) + [`HomeCubit`](../lib/features/home/presentation/cubit/home_cubit.dart). Child routes:

- `Routes.moviesTab` → `MoviesCubit` + `MoviesTab`
- `Routes.categoriesTab` → `CategoriesCubit` + `CategoriesTab`
- `Routes.profileTab` → `ProfileCubit` + `ProfileTab`

Add a new tab by extending the shell’s `routes` and `HomeScreen` bottom bar.

## Passing data

Use `extra` on push/go, then read in the target screen:

```dart
final extra = GoRouterState.of(context).extra;
// e.g. cast: extra as Movie
```

Path and query parameters:

```dart
final pathParams = GoRouterState.of(context).pathParameters;
final q = GoRouterState.of(context).uri.queryParameters;
```

## Without `BuildContext`

Use [`AppContext.get()`](../lib/core/utils/app_context.dart) and pass `context: ctx` into `AppNavigation` methods that support it.

## Transitions

Custom page transitions use [`NavPage` / `PageTransitionType`](../lib/core/navigation/page_transitions.dart) in `app_router.dart`.
