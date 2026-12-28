# app_loaders

## What it’s for

Shared **loading indicators** (spinners) for the app and other path packages. Use it anywhere you need a small, consistent progress animation—buttons, overlays, image placeholders, or custom refresh headers.

Today the package ships one live implementation: **`threeArchedCircle`**. Additional loader styles below are documented with **reference GIFs** so designers and developers can align on names and motion before new widgets are added to code.

---

## Add to your app

In the host app `pubspec.yaml`:

```yaml
dependencies:
  app_loaders:
    path: app_loaders   # adjust relative path from your app root
```

Then:

```bash
flutter pub get
```

**Requirements:** Flutter SDK compatible with `environment.sdk` in this package’s `pubspec.yaml`.

---

## Usage

```dart
import 'package:app_loaders/app_loaders.dart';

AppLoaders.threeArchedCircle(
  color: Theme.of(context).colorScheme.primary,
  size: 28,
);
```

Typical pattern in a host app: wrap in a fixed `SizedBox` if the parent does not constrain size.

### In the Fonkhana License template (`lib/`)

The shared **button-sized** loader wraps `AppLoaders.threeArchedCircle` with theme primary and `ScreenUtil` sizing — see `lib/core/widgets/loaders/app_loader.dart`:

```dart
// lib/core/widgets/loaders/app_loader.dart
return SizedBox(
  width: d,
  height: d,
  child: AppLoaders.threeArchedCircle(
    color: color ?? context.colorScheme.primary,
    size: d,
  ),
);
```

`app_image_viewer` and `app_swipe_refresh` also import `app_loaders` for in-widget placeholders.

---

## Implemented API

| Loader | Code |
| --- | --- |
| **threeArchedCircle** | `AppLoaders.threeArchedCircle(color: …, size: …)` |

### Live preview (`threeArchedCircle`)

![threeArchedCircle animation](./docs/images/threeArchedCircle.gif)

---

## Reference catalog (design & naming)

These GIFs live under `docs/images/`. They match the naming used in the repo-wide loader catalog; **only `threeArchedCircle` is wired in Dart today**—the rest are for documentation or a future in-app gallery.

Grid (3 columns): each cell is preview + name.

|  |  |  |
| --- | --- | --- |
| ![waveDots](./docs/images/waveDots.gif)<br/>`waveDots` | ![inkDrop](./docs/images/inkDrop.gif)<br/>`inkDrop` | ![twistingDots](./docs/images/twistingDots.gif)<br/>`twistingDots` |
| ![threeRotatingDots](./docs/images/threeRotatingDots.gif)<br/>`threeRotatingDots` | ![staggeredDotsWave](./docs/images/staggeredDotsWave.gif)<br/>`staggeredDotsWave` | ![fourRotatingDots](./docs/images/fourRotatingDots.gif)<br/>`fourRotatingDots` |
| ![fallingDot](./docs/images/fallingDot.gif)<br/>`fallingDot` | ![progressiveDots](./docs/images/progressiveDots.gif)<br/>`progressiveDots` | ![discreteCircular](./docs/images/discreteCircular.gif)<br/>`discreteCircular` |
| ![threeArchedCircle](./docs/images/threeArchedCircle.gif)<br/>`threeArchedCircle` *(implemented)* | ![bouncingBall](./docs/images/bouncingBall.gif)<br/>`bouncingBall` | ![flickr](./docs/images/flickr.gif)<br/>`flickr` |
| ![hexagonDots](./docs/images/hexagonDots.gif)<br/>`hexagonDots` | ![beat](./docs/images/beat.gif)<br/>`beat` | ![twoRotatingArc](./docs/images/twoRotatingArc.gif)<br/>`twoRotatingArc` |
| ![horizontalRotatingDots](./docs/images/horizontalRotatingDots.gif)<br/>`horizontalRotatingDots` | ![newtonCradle](./docs/images/newtonCradle.gif)<br/>`newtonCradle` | ![stretchedDots](./docs/images/stretchedDots.gif)<br/>`stretchedDots` |
| ![halfTriangleDot](./docs/images/halfTriangleDot.gif)<br/>`halfTriangleDot` | ![dotsTriangle](./docs/images/dotsTriangle.gif)<br/>`dotsTriangle` |  |

---

## Adding a new loader in code

1. Implement the widget under `lib/src/`.
2. Expose a static helper on `AppLoaders` in `lib/app_loaders.dart`.
3. Add a GIF under `docs/images/` and a cell in the grid above (and the app repo catalog if you maintain one).

---

## See also

- Host app wrapper: `AppLoader` (uses `threeArchedCircle` by default).
