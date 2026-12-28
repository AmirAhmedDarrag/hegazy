# app_swipe_refresh

## What it’s for

A **`SmartRefresher` wrapper** (`pull_to_refresh`) with opinionated **header / footer** UI, optional **haptics**, and optional **sound** on pull and refresh complete. It ensures **`refreshCompleted` / `refreshFailed`** run at the right time so the header never “hangs” waiting on audio.

Use it for **pull-to-refresh** lists and **pull-up load more** with consistent UX across the app.

**Depends on** `app_loaders` for the default spinner and ships **sound assets** under `assets/sounds/`.

---

## Add to your app

```yaml
dependencies:
  app_swipe_refresh:
    path: app_swipe_refresh
```

The package declares:

```yaml
flutter:
  assets:
    - assets/sounds/pull.mp3
    - assets/sounds/loaded.wav
```

If your app depends on this path package, those assets resolve from **this package**—no need to duplicate paths in the app unless you override sounds.

```bash
flutter pub get
```

---

## Usage

```dart
import 'package:app_swipe_refresh/app_swipe_refresh.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

final controller = RefreshController();

AppSwipeRefresh(
  controller: controller, // omit to let the widget own one
  enablePullDown: true,
  enablePullUp: true,
  enableHapticFeedback: true,
  playSounds: true,
  soundVolume: 0.02,
  onRefresh: () async {
    await loadFirstPage();
    return true; // false => refreshFailed
  },
  onLoadMore: () async {
    if (!hasMore) return false;
    await loadNextPage();
    return true;
  },
  child: ListView.builder(
    itemCount: items.length,
    itemBuilder: (_, i) => ListTile(title: Text(items[i])),
  ),
);
```

### `wrapInScrollView`

Set `true` when `child` is **not** scrollable (e.g. a short column) but you still want pull-to-refresh—internally wraps with `CustomScrollView` + `SliverFillRemaining`.

### Disable load more

```dart
AppSwipeRefresh(
  enablePullUp: false,
  onRefresh: () async => true,
  onLoadMore: null,
  child: ...,
);
```

### Custom header

- `headerIdleIcon` — static icon while pulling (default is a bolt with pull animation).  
- `headerLoader` — widget while refreshing.  
- `headerBuilder` — full control over the header.  
- `headerBackgroundColor` — header surface color.

### Typedef alias

`SwipeToRefresh` is a typedef for `AppSwipeRefresh` for gradual renames.

### In the Beetleware template (`lib/`)

**Movies list** — pull-to-refresh + load more driven by cubit methods and `hasMore` — `lib/features/movies/presentation/screens/movies_tab.dart`:

```dart
MoviesReadyState(:final movies, :final hasMore) => AppSwipeRefresh(
  enablePullUp: hasMore,
  onRefresh: cubit.refresh,
  onLoadMore: cubit.loadMore,
  child: AppListView.builder(
    // ...
  ),
),
```

**Profile** — short non-scroll body with `wrapInScrollView: true` so pull-to-refresh still works — `lib/features/profile/presentation/screens/profile_tab.dart`:

```dart
AppSwipeRefresh(
  wrapInScrollView: true,
  onRefresh: () => context.read<ProfileCubit>().refresh(),
  child: Padding(
    padding: EdgeInsets.all(AppSpacing.lg),
    child: Column(
      // ...
    ),
  ),
)
```

---

## Return values

| Callback | `true` | `false` |
| --- | --- | --- |
| `onRefresh` | `refreshCompleted()` | `refreshFailed()` |
| `onLoadMore` | `loadComplete()` | `loadFailed()` |

---

## Docs images

Add under `docs/images/` if you capture the pull header or list footers; none bundled in this package yet.
