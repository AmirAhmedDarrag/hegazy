# UI components

Reusable widgets live under [`lib/core/widgets/`](../lib/core/widgets/). Prefer these over ad-hoc `ElevatedButton` / raw `Image.network` where semantics match.

**Design system:** [`lib/core/theme/`](../lib/core/theme/) — use `context.colorScheme`, `context.appColors`, `context.textStyles` (see [README.md](../README.md)).

## Responsive sizing

Use **[`screen_extensions.dart`](../lib/core/utils/screen_extensions.dart)** on `num`:

- `.width`, `.height`, `.radius`, `.fontSize`

Do **not** use raw ScreenUtil `.w` / `.h` / `.sp` / `.r` in app code (project convention / `beetleware_lints`).

## Buttons

Import from [`buttons.dart`](../lib/core/widgets/buttons/buttons.dart).

| Widget | Use |
| --- | --- |
| `AppButton` | Primary filled; `isLoading` shows `AppLoader` |
| `AppButton.iconLeading` / `.svgLeading` / `.pngLeading` | Leading icon or asset |
| `AppOutlinedButton` | Bordered variant |
| `AppTextButton` | Text-only actions |
| `AppIconButton` | Icon-only tap targets |

Example:

```dart
AppButton(
  label: l10n.login,
  isLoading: loading,
  onPressed: loading ? null : () => cubit.submit(),
)
```

## Images

[`AppImage`](../lib/core/widgets/images/app_image.dart) — network (cached), asset, file, SVG; constructors like `.avatar` for circular avatars. Optional tap can open full-screen viewer via [`ImageUtil`](../lib/core/utils/image_util.dart).

## Form fields

- [`AppTextField`](../lib/core/widgets/form_fields/app_text_field.dart)
- [`AppDropdown`](../lib/core/widgets/form_fields/app_dropdown.dart)
- [`AppCheckbox`](../lib/core/widgets/form_fields/app_checkbox.dart)
- [`DatePickerFormField`](../lib/core/widgets/form_fields/date_picker_form_field.dart)

## Loading & skeleton

- [`AppLoader`](../lib/core/widgets/loaders/app_loader.dart) — uses [`app_loaders`](../app_loaders/README.md)
- [`LoadingPage`](../lib/core/widgets/loaders/loading_page.dart) — full-screen placeholder
- [`ShimmerBlock`](../lib/core/widgets/shimmer/shimmer_block.dart), [`ShimmerWrapper`](../lib/core/widgets/shimmer/shimmer_wrapper.dart) — import [`shimmer.dart`](../lib/core/widgets/shimmer/shimmer.dart)

## Lists

- [`AppListView`](../lib/core/widgets/app_list_view.dart)
- [`AppGridView`](../lib/core/widgets/app_grid_view.dart)

## Pull to refresh / load more

Use **[`AppSwipeRefresh`](../app_swipe_refresh/README.md)** from the `app_swipe_refresh` package (see `MoviesTab` / `ProfileTab` in `lib/features/`).

## App bar

[`AppAppBar`](../lib/core/widgets/app_app_bar.dart) is driven by [`ScreenOptions`](../lib/core/base/screen_options.dart) on `BaseScreen`.

## Overlays and toasts

**Without `BuildContext`:** resolve from GetIt:

- [`OverlayManager`](../lib/core/overlays/overlay_manager.dart) — `successDialog`, `errorDialog`, `confirmationDialog`, `infoSheet`, `confirmationSheet`, `successSheet`, plus generic `dialog` / `bottomSheet`
- [`ToastManager`](../lib/core/overlays/toast_manager.dart) — `show`, `showSuccess`, `showError`

`BaseScreen` automatically shows an **error toast** when the Cubit emits **`ErrorState`**.

**With context:** you can still use the widget classes under `lib/core/widgets/overlays/` inside your own `showDialog` / `showModalBottomSheet` if needed.

## Best practices

1. Reuse `App*` widgets for consistent padding, radius, and theme.
2. Use foundation tokens (`AppSpacing`, `AppRadius`, `AppPaddings`) instead of magic numbers.
3. Keep business logic in Cubits; widgets stay declarative.
