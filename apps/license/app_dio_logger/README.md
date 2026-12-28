# app_dio_logger

## What it’s for

A **Dio `Interceptor`** that prints **framed, colorized HTTP logs** to the console (ANSI colors). Ideal for **debug / dev** builds when you want readable request + response traces without a full UI inspector.

It does not persist logs; pair with **app_chucker** if you need session storage and UI.

---

## Add to your app

```yaml
dependencies:
  app_dio_logger:
    path: app_dio_logger
```

```bash
flutter pub get
```

---

## Usage

Add after you construct `Dio` (order matters relative to other interceptors):

```dart
import 'package:app_dio_logger/app_dio_logger.dart';

final dio = Dio();

dio.interceptors.add(
  AppDioLoggingInterceptor(
    innerWidth: 72,
    logRequestHeaders: true,
    logResponseHeaders: true,
    // Optional: route logs through your logger instead of print
    // log: (line) => debugPrint(line),
  ),
);
```

### Constructor options

| Parameter | Purpose |
| --- | --- |
| `innerWidth` | Width of the framed text block |
| `logRequestHeaders` / `logResponseHeaders` | Toggle header dumps |
| `log` | Custom sink per line (defaults to `print`) |

### In the Fonkhana License template (`lib/`)

Wiring is **injectable**: `NetworkModule` registers a lazy singleton and injects it into the main `Dio` factory — `lib/core/di/network_module.dart`:

```dart
@lazySingleton
AppDioLoggingInterceptor appDioLoggingInterceptor() {
  return AppDioLoggingInterceptor(
    innerWidth: 72,
    logRequestHeaders: true,
    logResponseHeaders: true,
  );
}

@lazySingleton
Dio dio(
  AuthInterceptor authInterceptor,
  ErrorInterceptor errorInterceptor,
  AppDioLoggingInterceptor appDioLoggingInterceptor,
) {
  // ...
  if (EnvConfig.isDev) {
    dio.interceptors.add(appDioLoggingInterceptor);
  }
  return dio;
}
```

So you get console logs automatically in **dev** whenever code resolves `Dio` from GetIt; no manual `interceptors.add` in feature layers.

---

## Console output

Terminal sample (colors appear in supported consoles / IDE run windows):

![Dio logger sample 1](./docs/images/dio1.png)

![Dio logger sample 2](./docs/images/dio2.png)

---

## Notes

- Large JSON bodies are truncated for safety.  
- `FormData` is summarized (fields + file count).  
- Enable only in non-production builds if logs may contain sensitive data.
