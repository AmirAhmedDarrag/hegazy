# Network & API layer

How HTTP works in this repo. Overview: root [README.md](../README.md) (Network section). Source of truth: `lib/core/network/`.

## Stack

```text
Dio (from NetworkModule)
  → AuthInterceptor (Bearer, Accept-Language, JSON)
  → [optional] AppChucker interceptor (dev)
  → ErrorInterceptor (401 refresh, retries, logout signal)
  → [dev] AppDioLoggingInterceptor
RemoteDataSource.safeApiCall
  → parses Map → ApiResponse → throws ServerException / NetworkException
BaseRepository.execute
  → Either<Failure, T>
Cubit folds Either → emits BaseState
```

There is **no** `DioClient` class. The main client is a **`@lazySingleton` `Dio`** from [`network_module.dart`](../lib/core/di/network_module.dart). Token refresh uses a separate **`@Named('refreshDio')`** instance without `ErrorInterceptor` (see [`RefreshTokenService`](../lib/core/network/refresh_token_service.dart)).

## `ApiResponse<T>`

Defined in [`api_response.dart`](../lib/core/network/models/api_response.dart). JSON keys used by `fromJson`:

- `data` — mapped with your `mapper`; if `data` is null, `mapper` receives the **whole** JSON root
- `message`, `code`, `statusCode` (HTTP status can also come from Dio)

`isSuccess` is true when HTTP status is in **2xx** (from response or JSON).

If your backend uses different field names, change `ApiResponse.fromJson` or parse manually in the data source and throw `ServerException` / `NetworkException` consistently.

## `safeApiCall`

[`RemoteDataSource`](../lib/core/network/remote_data_source.dart) subclasses call:

```dart
return safeApiCall(
  apiCall: () => dio.get(ApiRoutes.somePath),
  mapper: (json) => MyModel.fromJson(json as Map<String, dynamic>),
);
```

On failure this **throws**; `BaseRepository.execute` turns exceptions into **`Left(Failure)`**.

## `BaseRepository`

```dart
@override
Future<Either<Failure, User>> login(String email, String password) {
  return execute(() async {
    final model = await _remote.login(email, password);
    return model.toEntity();
  });
}
```

## `Failure` types

- **`ServerFailure`** — carries `ApiResponse<dynamic>` (message/code from API)
- **`NetworkFailure`** — message **key** for localization (`NetworkErrorKeys`, etc.)
- **`UnknownFailure`** — fallback

Map to user-visible strings with [`failureUserMessage`](../lib/core/domain/failure_user_message.dart). `BaseScreen` uses it for error toasts when state is `ErrorState`.

## Interceptors (summary)

| Interceptor | Role |
| --- | --- |
| [`AuthInterceptor`](../lib/core/network/interceptors/auth_interceptor.dart) | Authorization header, locale header, JSON content type |
| [`ErrorInterceptor`](../lib/core/network/interceptors/error_interceptor.dart) | 401 + refresh flow, logout when refresh impossible, Dio errors → `NetworkException` |

## Dev tools

- **Console logs:** [`app_dio_logger`](../app_dio_logger/README.md) — registered in `NetworkModule` for dev builds.
- **Session inspector UI:** [`app_chucker`](../app_chucker/README.md) — gated by `EnvConfig.enableChucker` and `main` install.

There is **no** Alice integration in this template.

## Pagination

There is no shared `DioClient.addPaginationParams`. Add `queryParameters` (e.g. `page`, `pageSize`) in your data source to match your API. Shared types: [`PaginatedResult`](../lib/core/domain/paginated_result.dart) / models under `lib/core/data/models/` as used by movies.

## Cubit example

```dart
final either = await runRequest(
  request: () => _useCase(page),
);
either?.fold(
  (failure) { /* ErrorState may already be emitted if showError: true */ },
  (data) => emit(SuccessState(data)),
);
```

Or fold manually with `showError: false` and emit your own states (see `CategoriesCubit`).
