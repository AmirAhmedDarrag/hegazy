/// Central registry of Flutter asset bundle paths for UI sounds.
///
/// Binary files live in their owning packages; paths use
/// `packages/<package_name>/assets/...` (no leading `assets/`).
abstract final class SwipeRefreshSounds {
  SwipeRefreshSounds._();

  /// Pull threshold / refresh-start (e.g. `pull.mp3` in app_swipe_refresh).
  static const String swipeTrigger =
      'packages/app_swipe_refresh/assets/sounds/pull.mp3';

  /// Refresh completed (e.g. `loaded.wav` in app_swipe_refresh).
  static const String swipeLoaded =
      'packages/app_swipe_refresh/assets/sounds/loaded.wav';
}
