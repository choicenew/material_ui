# material_ui (choicenew fork)

Mirrored standalone Flutter `material_ui` package synced from [`flutter/packages` (`packages/material_ui`)](https://github.com/flutter/packages/tree/main/packages/material_ui), extended with a **zero-dependency external surface decorator hook** (`MaterialSurfaceDecorator`).

## Design Goals

1. **Zero Private Dependencies**: Does not depend on `pyro_theme` or any `pyro_*` package (avoiding circular dependencies).
2. **Zero Downstream Code Changes**: Keeps the package name `material_ui` so all downstream micro-packages continue using `import 'package:material_ui/material_ui.dart';` unchanged.
3. **Automated Upstream Sync**: `.github/workflows/upstream_sync.yml` automatically pulls upstream `flutter/packages` (`packages/material_ui`), re-applies `scripts/apply_patch.dart`, runs `flutter analyze` & `flutter test`, and pushes to `main`.

## External Injection Usage (e.g. from `pyro_theme`)

Inject `MaterialSurfaceDecorator` into `ThemeData.extensions`:

```dart
ThemeData(
  extensions: [
    MaterialSurfaceDecorator(
      cardBuilder: (context, child, shape) => ClipRRect(...),
      dialogBuilder: (context, child, shape) => ClipRRect(...),
      bottomSheetBuilder: (context, child, shape) => ClipRRect(...),
    ),
  ],
)
```

When `MaterialSurfaceDecorator` is not present in `ThemeData.extensions`, `Card`, `Dialog`, and `BottomSheet` render 100% identically to upstream `material_ui`.
