# Path packages (extracted modules)

**Summary table:** root [README.md — Path packages](../README.md#path-packages-local-modules).

Developer guide for the local packages under the repo root. Add each as a `path:` dependency in `pubspec.yaml` (already wired in this template).

**Per-package documentation:** Each module has its own `README.md` at the package root (what it’s for, how to add it, and how to use it). Screenshots and GIFs live in that package’s `docs/images/` when provided.

---

## `app_loaders`

**Purpose:** Shared loading indicators (Flutter widgets).

**Import:** `package:app_loaders/app_loaders.dart`

**API:** `AppLoaders.threeArchedCircle(color: ..., size: ...)` — matches the previous `LoadingAnimationWidget.threeArchedCircle` behavior.

**App wrapper:** `AppLoader` in `lib/core/widgets/loaders/app_loader.dart` applies theme primary and default size.

**Preview GIFs (documentation):** See [LOADERS.md](LOADERS.md) for the ordered list of loader names and where to place GIF assets for docs or an in-app gallery.

---

## `app_swipe_refresh`

**Purpose:** Pull-to-refresh and load-more around `pull_to_refresh`, with coordinated sounds/haptics so the header finishes before audio.

**Import:** `package:app_swipe_refresh/app_swipe_refresh.dart`

**Typical usage:**

```dart
AppSwipeRefresh(
  controller: _refreshController,
  onRefresh: () async {
    await cubit.refresh();
    return true;
  },
  onLoadMore: hasMore
      ? () async {
          await cubit.loadMore();
          return true;
        }
      : null,
  enablePullUp: hasMore,
  child: listOrScrollView,
)
```

Key knobs: `enablePullDown`, `enablePullUp`, `playSounds`, `enableHapticFeedback`, `headerLoader`, `headerIdleIcon`, `wrapInScrollView`.

---

## `app_dio_logger`

**Purpose:** Colorized, framed Dio request/response logs in the terminal.

**Import:** `package:app_dio_logger/app_dio_logger.dart`

**Usage:** Add `AppDioLoggingInterceptor()` to `dio.interceptors` (usually dev-only).

---

## `app_chucker`

**Purpose:** Dev HTTP inspector — Dio interceptor, in-memory store, optional notification + UI list.

**Import:** `package:app_chucker/app_chucker.dart`

**Usage:** Call `AppChucker.instance.install(navigatorKey: key, enabled: EnvConfig.enableChucker)` once, then add `AppChucker.instance.dioInterceptor` to Dio when non-null. Use `kAppChuckerOpenPayload` for notification routing if needed.

---

## `app_connectivity_manager`

**Purpose:** Maps `connectivity_plus` + HTTP probe into `offline` / `online` / `slow`.

**Import:** `package:app_connectivity_manager/app_connectivity_manager.dart`

**Usage:** Construct `AppConnectivityManager()`, call `start(onStateChanged: ...)` or pass `AppConnectivityCallbacks`. Tune `slowLatencyThreshold`, `probeUri`, `debounce`, `periodicCheckInterval`. Call `dispose()` when done.

---

## `app_firebase`

**Purpose:** One-shot Firebase init, FCM helpers, Crashlytics hooks.

**Import:** `package:app_firebase/app_firebase.dart`

**Usage:** `AppFirebase.init(options: ...)` after `WidgetsFlutterBinding.ensureInitialized()`. Register background handler with `AppFirebase.onBackgroundMessage(...)` before `runApp`. Use `onMessage`, `onMessageOpenedApp`, `getToken`, `onTokenRefresh`, and Crashlytics static helpers as needed.

---

## `app_local_notification`

**Purpose:** Thin wrapper over `flutter_local_notifications` (init, channel, show, cancel, tap callback).

**Import:** `package:app_local_notification/app_local_notification.dart`

**Usage:** `AppLocalNotification.init(onTap: ...)` then `show(...)`, `cancel(...)`, etc. See class API for channel IDs and platform settings.

---

## `app_pin_code`

**Purpose:** PIN / OTP digit field with configurable digit animations.

**Import:** `package:app_pin_code/app_pin_code.dart`

**Usage:** `AppPinCodeField(length: 6, onCompleted: ..., digitAnimation: AppPinCodeDigitAnimation.fade, ...)`.

---

## `app_media_picker`

**Purpose:** Image/video picking with permission checks (camera / gallery / multi / file picker).

**Import:** `package:app_media_picker/app_media_picker.dart`

**Usage:** `AppMediaPicker().pickImage(source: AppMediaSource.gallery)`, `pickImages`, `pickVideo`, `pickVideos`, etc.

---

## `app_image_viewer`

**Purpose:** Full-screen image viewer (network or file) with page swipe; uses `cached_network_image` and `app_loaders` for loading.

**Import:** `package:app_image_viewer/app_image_viewer.dart`

**Usage:** `AppImageViewer.show(context, input: urlOrList, sourceType: AppImageSourceType.auto, initialIndex: 0, heroTag: ...)`.

---

## `beetleware_lints`

**Purpose:** Project-specific static checks (run as a CLI, not an analyzer plugin).

**Import:** N/A (dev_dependency).

**Usage:** From the **main app** package root (folder with the app’s `pubspec.yaml`): `dart run beetleware_lints`. See [`beetleware_lints/README.md`](../beetleware_lints/README.md).

---

## AI / tooling note

For automated assistants: prefer importing these packages by their `package:<name>/...` entrypoints above; the app’s `lib/core` re-exports are not guaranteed — follow real usage in `main.dart`, `dio` setup, and feature screens.
