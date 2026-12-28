# Architecture

This template uses **Clean Architecture** with **Cubit**, **Dartz `Either`**, and **Injectable/GetIt**. The canonical overview lives in the root [README.md](../README.md); this page summarizes layers and base types.

## Layers

| Layer | Responsibility |
| --- | --- |
| **Presentation** | `BaseScreen`, widgets, `Cubit` — UI and state emission |
| **Domain** | Entities, repository interfaces, use cases — no Flutter/Dio imports |
| **Data** | Repository implementations, remote data sources, DTOs |
| **Infrastructure** | `Dio`, `GoRouter`, secure storage, shared preferences, DI registration |

**Rule:** domain does not depend on data or presentation.

## Data flow

```text
User action
  → Screen (BaseScreen / BlocBuilder)
  → Cubit (BaseCubit)
  → UseCase (optional)
  → Repository.execute → Either<Failure, T>
  → RemoteDataSource.safeApiCall → Dio
```

Repositories catch `ServerException` / `NetworkException` and return `Left(Failure)` or `Right(data)`. Cubits **fold** the `Either` and **emit** `BaseState` subclasses.

There is **no** `Resource<T>` or `executeRequest` API — use **`BaseRepository.execute`** and **`runRequest`** on **`BaseCubit`**.

## Base types (see `lib/core/base/`)

### `BaseState`

Shared states in [`base_state.dart`](../lib/core/base/base_state.dart): `IdleState`, `LoadingState`, `EmptyState`, `ErrorState`, `SuccessState<T>`. Features may add classes like `MoviesReadyState` for typed “ready” UI.

### `BaseCubit<S extends BaseState>`

[`runRequest`](../lib/core/base/base_cubit.dart) runs a `Future<Either<Failure, T>>` and optionally emits `ErrorState` on failure.

### `BaseScreen<C, S>`

[`BaseScreen`](../lib/core/base/base_screen.dart) builds scaffold + app bar from `ScreenOptions`, wraps body in `BlocListener`: **`ErrorState` → `ToastManager.showError`**. Override `buildBody`, `onInit`, `onBlocStateChanged`. The Cubit is provided by **`GoRouter`** / `BlocProvider` on the route, not by `BaseScreen`.

### `BaseRepository`

[`execute`](../lib/core/base/base_repository.dart) wraps async work and maps exceptions to `Either<Failure, T>` via [`ErrorMapper`](../lib/core/domain/error_mapper.dart).

## State modeling (two styles)

1. **Phase / union:** e.g. `LoadingState` → `MoviesReadyState` → `ErrorState`; UI uses `switch (state)`.
2. **Single class + `copyWith`:** e.g. `CategoriesState` with `isLoading`, `movies`, `isGrid`.

See [README.md § State modeling](../README.md).

## Example shape (auth / movies)

- **Entity** in `features/*/domain/entities/`
- **Repository interface** in `domain/repositories/`
- **Use case** in `domain/use_cases/` (`@injectable`)
- **Remote data source** in `data/datasources/` (`@LazySingleton` or as registered)
- **Repository impl** extends `BaseRepository`, implements interface (`@LazySingleton(as: …)`)
- **Cubit** `@injectable`, extends `BaseCubit<BaseState>`
- **Screen** extends `BaseScreen<MyCubit, BaseState>`

Refer to `lib/features/auth/` and `lib/features/movies/` for working code.

## Best practices

1. Keep domain free of `BuildContext`, `Dio`, and JSON parsing details.
2. Parse HTTP JSON in `RemoteDataSource` using [`ApiResponse`](../lib/core/network/models/api_response.dart) and `safeApiCall`, or custom parsing that still throws `ServerException` / `NetworkException`.
3. Do not show dialogs from Cubits; use `emit(ErrorState)` (toast from `BaseScreen`) or navigate, or call `OverlayManager` / `ToastManager` from appropriate layers if already injected.
