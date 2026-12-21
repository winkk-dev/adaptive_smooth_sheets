## 0.2.1

- Fix an endless rebuild loop: an `AdaptiveSheetPopScope` notified the sheet navigator on every rebuild, so a widget that built the scope and had looked up the navigator with its own context rebuilt every frame. The scope now notifies only when `canPop` changes or when `onPopInvokedWithResult` switches between null and non-null.

## 0.2.0

> [!IMPORTANT]
> **Breaking change:** Version 0.2.0 requires migration to `material_ui`.
> Use its `MaterialApp` and `ThemeData` when registering `AdaptiveSheetThemeData`.
> See the migration guide in the README before upgrading.

- **[Breaking]** Migrate Material widgets, themes, and localizations to the standalone `material_ui` package, matching `smooth_sheets` 1.3.0.
- `AdaptiveSheetThemeData` now extends `material_ui`'s `ThemeExtension`. Applications must use `material_ui`'s `MaterialApp` and `ThemeData` when registering the sheet theme.
- Require Dart 3.13.0 or later and Flutter 3.47.0 or later.
- Limit Smooth Sheets to `>=1.3.0 <1.4.0` because smooth_sheets version 1.3.0 introduced breaking changes in a minor release, which broke this package. By pinning the version, we allow patch updates while requiring us to check compatibility before accepting another minor release.
- See the README migration guide before upgrading from 0.1.x.

## 0.1.2

- Fix an endless rebuild loop: an `AdaptiveSheetPopScope` notified the sheet navigator on every rebuild, so a widget that built the scope and had looked up the navigator with its own context rebuilt every frame. The scope now notifies only when `canPop` changes or when `onPopInvokedWithResult` switches between null and non-null.

## 0.1.1

- Pin `smooth_sheets` to exactly `1.2.1` to prevent incompatible dependency updates from breaking existing applications.
- Require Flutter 3.41.0 or later to match Smooth Sheets 1.2.1; the Dart requirement remains unchanged at `^3.12.2`.
- Preserve the Flutter Material API; no migration to `material_ui` is required.

## 0.1.0

- Initial release with responsive bottom-sheet and dialog presentations.
- Live presentation changes preserve modal navigation, widget, form, and scroll state.
- Includes configurable presentation policies, internal page navigation, dismissal guards, and primary sheet scrolling.
