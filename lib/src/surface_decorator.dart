// Copyright 2026 The Choicenew Authors.
// Zero-dependency external surface decorator hook for Material components.

import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'theme_data.dart';

/// Signature for decorating a Material surface widget (e.g., [Card], [Dialog],
/// [BottomSheet]) with an external wrapper such as a glassmorphism
/// [BackdropFilter].
typedef MaterialSurfaceBuilder =
    Widget Function(BuildContext context, Widget child, ShapeBorder? shape);

/// A [ThemeExtension] that allows an external theme package (such as
/// `pyro_theme`) to inject custom surface decorators into core `material_ui`
/// components without modifying downstream business packages.
@immutable
class MaterialSurfaceDecorator extends ThemeExtension<MaterialSurfaceDecorator> {
  /// Creates a [MaterialSurfaceDecorator].
  const MaterialSurfaceDecorator({
    this.cardBuilder,
    this.dialogBuilder,
    this.bottomSheetBuilder,
  });

  /// Optional wrapper applied around [Card]'s inner [Material] surface.
  final MaterialSurfaceBuilder? cardBuilder;

  /// Optional wrapper applied around [Dialog]'s inner [Material] surface.
  final MaterialSurfaceBuilder? dialogBuilder;

  /// Optional wrapper applied around [BottomSheet]'s inner [Material] surface.
  final MaterialSurfaceBuilder? bottomSheetBuilder;

  /// Wraps [child] using [cardBuilder] from the ambient [ThemeData] if present.
  static Widget wrapCard(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final MaterialSurfaceBuilder? builder =
        Theme.of(context).extension<MaterialSurfaceDecorator>()?.cardBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  /// Wraps [child] using [dialogBuilder] from the ambient [ThemeData] if present.
  static Widget wrapDialog(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final MaterialSurfaceBuilder? builder =
        Theme.of(context).extension<MaterialSurfaceDecorator>()?.dialogBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  /// Wraps [child] using [bottomSheetBuilder] from the ambient [ThemeData] if present.
  static Widget wrapBottomSheet(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final MaterialSurfaceBuilder? builder =
        Theme.of(context).extension<MaterialSurfaceDecorator>()?.bottomSheetBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  @override
  MaterialSurfaceDecorator copyWith({
    MaterialSurfaceBuilder? cardBuilder,
    MaterialSurfaceBuilder? dialogBuilder,
    MaterialSurfaceBuilder? bottomSheetBuilder,
  }) {
    return MaterialSurfaceDecorator(
      cardBuilder: cardBuilder ?? this.cardBuilder,
      dialogBuilder: dialogBuilder ?? this.dialogBuilder,
      bottomSheetBuilder: bottomSheetBuilder ?? this.bottomSheetBuilder,
    );
  }

  @override
  MaterialSurfaceDecorator lerp(
    covariant ThemeExtension<MaterialSurfaceDecorator>? other,
    double t,
  ) {
    if (other is! MaterialSurfaceDecorator) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
