# Claude Code Guide for Fonkhana License

This guide explains how to use Claude Code in this repository so generated code matches Fonkhana License standards.

## What is configured

The project includes a `.claude/` setup with:
- `CLAUDE.md`: always-on architecture and style rules.
- `settings.json`: hooks for Dart formatting and ARB parity checks.
- `agents/code-reviewer.md`: subagent for standards-focused code review.
- `agents/feature-scaffolder.md`: subagent for feature folder scaffolding.
- `skills/rename-package/SKILL.md`: workflow for Android/iOS/package rename.
- `skills/new-feature/SKILL.md`: workflow for creating a new feature module.

## What Claude now auto-enforces

1. `dart format` runs automatically after file writes/edits for `.dart` files.
2. ARB parity check runs at stop and warns/fails when keys differ between:
   - `lib/l10n/app_ar.arb`
   - `lib/l10n/app_en.arb`
3. Architecture/style constraints from `.claude/CLAUDE.md`, including:
   - Use `AppNavigation` only.
   - Use screen extensions (`.width/.height/.radius/.fontSize`) for sizing.
   - Use shared components and theme extensions.
   - Use `runRequest` in cubits under APIs section.
   - English-only comments.

## How to use subagents

### 1) `@code-reviewer`
Use when you want strict review against Fonkhana License rules.

Example prompt:
```text
Review my recent changes with @code-reviewer.
Focus on architecture violations, navigation usage, responsive sizing, cubit runRequest usage, and missing localization keys.
```

### 2) `@feature-scaffolder`
Use when you want a full feature skeleton.

Example prompt:
```text
Use @feature-scaffolder to create a new "orders" feature under lib/features/orders.
Include data/domain/presentation layers, cubit/state/screen, and follow Fonkhana License section markers.
```

## How to use skills

### `/rename-package`
Use for app id / bundle id renaming.

Example prompt:
```text
Run /rename-package:
old package: com.fonkhana.license
new package: com.example.shop
also rename Dart package in pubspec: no
```

### `/new-feature`
Use for clean-architecture feature creation.

Example prompt:
```text
Run /new-feature for feature "wishlist".
Create full scaffold and wire basic cubit + screen + repository contracts.
```

## Prompting tips for best results

- Start with clear scope: one feature or one bug per prompt.
- Mention constraints explicitly if critical (example: "no direct Navigator usage").
- Ask for verification steps:
  - `dart analyze`
  - `make gen` when DI/codegen changes
  - ARB parity confirmation
- Ask Claude to list changed files at the end.

## Recommended prompt templates

### Add feature safely
```text
Implement <feature-name> in Fonkhana License architecture.
Must follow .claude/CLAUDE.md rules exactly.
Use BaseCubit runRequest for requests, AppNavigation only, and responsive sizing extensions.
After changes, run analysis and report changed files.
```

### Refactor existing screen
```text
Refactor <screen-path> to use project components and theme extensions only.
Remove hardcoded TextStyle and non-responsive sizing.
If list items exist, extract them to widgets/ with class names ending in Widget.
```

### Localization-safe change
```text
Add new localized strings for <feature>.
Update both app_en.arb and app_ar.arb with matching keys and placeholders.
Then use generated l10n keys in UI.
```

## Daily prompt library (copy/paste)

### Bug fix with root-cause report
```text
Fix this bug: <describe bug + repro steps>.
Before coding, identify root cause in codebase and mention affected files.
Apply minimal safe fix following .claude/CLAUDE.md rules.
After fix, run dart analyze and summarize what changed and why.
```

### API integration in existing cubit
```text
Integrate endpoint <endpoint-name> into <feature> cubit.
Use BaseCubit.runRequest in "/// APIs & Requests ##########".
Use repository + remote data source helpers, and map failures with existing pattern.
Keep left fold as (_) {} unless custom handling is required.
```

### UI implementation with design system only
```text
Build <screen/widget> using Fonkhana License design system only.
Do not use inline TextStyle; use context.textTheme/context.textStyles.
Use context.colorScheme/context.appColors for colors.
All spacing and sizing must be responsive via screen extensions.
```

### List + pagination + pull-to-refresh
```text
Implement list UI for <feature> with pagination and pull-to-refresh.
Use AppSwipeRefresh for refresh/load-more flow and AppListView for list rendering.
Extract list item widget to presentation/widgets and end class name with Widget.
Keep empty/loading/error states aligned with existing project components.
```

### Strict architecture review before merge
```text
Run @code-reviewer on my branch.
Focus on: architecture boundaries, AppNavigation usage, runRequest usage, responsive sizing,
theme extensions usage, localization parity, and naming conventions.
Return findings by severity and mark whether safe to merge.
```

### Generate a new feature skeleton
```text
Use @feature-scaffolder to scaffold feature "<feature-name>".
Create data/domain/presentation layers and starter cubit/state/screen files.
Apply Fonkhana License section markers and naming conventions.
Then list created files and remaining business TODOs.
```

## Notes

- Keep this guide and `.claude/CLAUDE.md` aligned as standards evolve.
- If team conventions change, update rules first, then prompts/skills.
