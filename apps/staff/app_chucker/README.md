# app_chucker

## What it’s for

A **development HTTP inspector** for apps using **Dio**. It records requests for the current session, shows a **persistent notification** (Android/iOS) with the latest call summary, and opens a **full-screen list + detail** UI where you can inspect headers, bodies, and share logs.

It is **not for production** traffic logging—use it behind a dev flag (as in the Beetleware template).

---

## Add to your app

```yaml
dependencies:
  app_chucker:
    path: app_chucker
```

**Transitive stack:** `dio`, `flutter_local_notifications`, `share_plus`.

Run `flutter pub get`. Ensure your app already has notification permissions / channels configured similarly to other apps using `flutter_local_notifications` (Android channel is created inside `install`).

---

## Setup

### 1. Navigator key

`AppChucker` pushes Material routes; pass the same `GlobalKey<NavigatorState>` your `MaterialApp` uses.

### 2. Install before first Dio use

Call `install` once from `main` (or bootstrap) when the feature is enabled:

```dart
import 'package:app_chucker/app_chucker.dart';

await AppChucker.instance.install(
  navigatorKey: yourNavigatorKey,
  enabled: true,
);
```

### 3. Cold start from notification (optional)

If the user opens the app by tapping the inspector notification, call after `runApp`:

```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  AppChucker.instance.handleColdStartNotificationTap();
});
```

### 4. Attach the Dio interceptor

After `install`, `AppChucker.instance.dioInterceptor` is non-null. Add it to your `Dio` instance **before** heavy error handling if you want complete request/response traces:

```dart
final chuck = AppChucker.instance.dioInterceptor;
if (chuck != null) {
  dio.interceptors.add(chuck);
}
```

**Note:** On **web** or when `enabled: false`, `install` returns early and `dioInterceptor` stays `null`.

### In the Beetleware template (`lib/`)

1. **`main.dart`** — after `configureDependencies()`, when `EnvConfig.isDev && EnvConfig.enableChucker`:

```dart
await AppChucker.instance.install(
  navigatorKey: AppContext.navigatorKey,
  enabled: true,
);
```

2. **`lib/core/di/network_module.dart`** — Chucker runs **before** `ErrorInterceptor` so retries stay visible:

```dart
if (EnvConfig.isDev && EnvConfig.enableChucker) {
  final chuck = AppChucker.instance.dioInterceptor;
  if (chuck != null) {
    dio.interceptors.add(chuck);
  }
}
```

3. **`lib/app.dart`** — first frame after `runApp`, handle opening the list from a notification tap:

```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  getIt<AppConnectivityBootstrap>().init();
  AppChucker.instance.handleColdStartNotificationTap();
});
```

---

## Screenshots

| List | Detail |
| --- | --- |
| ![Chucker list](./docs/images/chucker1.jpeg) | ![Chucker detail](./docs/images/chucker2.jpeg) |

| Share / extras |
| --- |
| ![Chucker share](./docs/images/chucker3.jpeg) |

---

## Useful API surface

| Symbol | Role |
| --- | --- |
| `AppChucker.instance` | Singleton |
| `install(...)` | Notifications + interceptor factory |
| `dioInterceptor` | `Interceptor?` for Dio |
| `session` / `store` | `ChuckerStore` holding `ChuckerHttpLog` entries |
| `openListScreen()` | Programmatically open the list UI |
| `kAppChuckerOpenPayload` | Notification payload constant |
| `kAppChuckerRequestId` | Key in `RequestOptions.extra` for log correlation |

---

## Uninstall

```dart
await AppChucker.instance.uninstall();
```

Cancels the persistent notification and clears the interceptor reference.
