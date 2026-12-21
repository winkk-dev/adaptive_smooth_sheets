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
