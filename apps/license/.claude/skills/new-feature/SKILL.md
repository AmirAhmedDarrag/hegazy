---
description: Create a new Clean Architecture feature module following Fonkhana License conventions
allowed_tools: [Read, Write, Edit, Bash, Glob, Grep]
---

# New Feature Skill

Use this skill when user asks to create a new feature in `lib/features/<feature_name>/`.

## Mandatory conventions
- Follow `.claude/CLAUDE.md`.
- Use `BaseScreen`, `BaseCubit`, `BaseRepository`, `RemoteDataSource.safeApiCall`.
- Use section markers with `##########`.
- API calls go in `/// APIs & Requests ##########` and use `runRequest`.
- Use `AppNavigation` only from screens/widgets (no direct `Navigator`/`GoRouter`); do not navigate from cubits.
- Use responsive screen extensions for all sizes.
- Use theme extensions (`colorScheme`, `appColors`, `textTheme`, `textStyles`); never `ColorPrimitives` from UI.
- No Arabic comments.
- Validators: `ValidationUtils`. Padding: `AppPaddings`. Lists: `AppListView` only.
- Models: composition, not inheritance.
- Screens extend `BaseScreen` — do not create a `StatefulWidget`.

## Standard scaffold
Create:
- `lib/features/<feature>/data/data_sources/<feature>_remote_data_source.dart`
- `lib/features/<feature>/data/repositories/<feature>_repository_impl.dart`
- `lib/features/<feature>/data/models/` (if needed)
- `lib/features/<feature>/domain/entities/`
- `lib/features/<feature>/domain/repositories/<feature>_repository.dart`
- `lib/features/<feature>/domain/use_cases/`
- `lib/features/<feature>/presentation/cubit/<feature>_cubit.dart`
- `lib/features/<feature>/presentation/cubit/<feature>_state.dart`
- `lib/features/<feature>/presentation/screens/<feature>_screen.dart`
- `lib/features/<feature>/presentation/widgets/`

If screen contains list items:
- extract each item to `presentation/widgets/`
- class names must end with `ItemWidget`.
- other local UI stays as private methods on the screen.

## Implementation order
1. Domain contracts (entities + repository interface + use case).
2. Data implementation (remote data source + repository impl).
3. DI wiring (`injectable` annotations or module updates).
4. Cubit + state.
5. Screen + widgets using shared components.
6. Localization keys in both ARB files.
7. Run:
   - `dart format` for changed Dart files
   - `make gen` if DI/codegen is impacted
   - `dart analyze`

## Output format
- Created file tree
- What logic is placeholder vs fully implemented
- Any TODOs for API mapping or UI polish
