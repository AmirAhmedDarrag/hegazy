# Loaders (`app_loaders`)

**Package docs & GIF grid:** [`app_loaders/README.md`](../app_loaders/README.md) (previews live in `app_loaders/docs/images/`).

## Implemented in code

| Name | API |
| --- | --- |
| `threeArchedCircle` | `AppLoaders.threeArchedCircle(color: color, size: size)` |

App shell: `AppLoader` (`lib/core/widgets/loaders/app_loader.dart`) defaults to this variant.

## Documentation GIFs (preview catalog)

For **repository / package documentation**, GIFs are kept next to the package: **`app_loaders/docs/images/`** (see the grid in `app_loaders/README.md`).

If you build an **in-app** loader gallery, copy or symlink GIFs into the **app** asset tree (e.g. `assets/images/loader_docs/`) and register them under `flutter: assets:` in the **app** `pubspec.yaml`.

**Suggested filenames** (snake_case, match the catalog order below):

1. `wave_dots.gif`
2. `ink_drop.gif`
3. `twisting_dots.gif`
4. `three_rotating_dots.gif`
5. `staggered_dots_wave.gif`
6. `four_rotating_dots.gif`
7. `falling_dot.gif`
8. `progressive_dots.gif`
9. `discrete_circular.gif`
10. `three_arched_circle.gif`
11. `bouncing_ball.gif`
12. `flickr.gif`
13. `hexagon_dots.gif`
14. `beat.gif`
15. `two_rotating_arc.gif`
16. `horizontal_rotating_dots.gif`
17. `newton_cradle.gif`
18. `stretched_dots.gif`
19. `half_triangle_dot.gif`
20. `dots_triangle.gif`

**Ordered names** (camelCase, for labels in a gallery or docs):

`waveDots`, `inkDrop`, `twistingDots`, `threeRotatingDots`, `staggeredDotsWave`, `fourRotatingDots`, `fallingDot`, `progressiveDots`, `discreteCircular`, `threeArchedCircle`, `bouncingBall`, `flickr`, `hexagonDots`, `beat`, `twoRotatingArc`, `horizontalRotatingDots`, `newtonCradle`, `stretchedDots`, `halfTriangleDot`, `dotsTriangle`

If your GIF set order differs, rename files to match this list or adjust the table above so labels stay aligned with the correct animation.

**Note:** Only `threeArchedCircle` is implemented as a live widget in `app_loaders` today. The GIFs are for **documentation / design reference** (or a future in-app sample screen) until additional constructors are added to `AppLoaders`.
