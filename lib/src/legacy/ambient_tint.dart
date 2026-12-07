import 'package:flutter/widgets.dart';

import 'ambient_tint_colors.dart';
import 'palette.dart';

/// The tint in effect for this subtree. Only widgets that call [of] rebuild
/// when it changes.
class AmbientTint extends InheritedWidget {
  const AmbientTint({super.key, required this.colors, required super.child});

  final AmbientTintColors colors;

  /// The nearest tint, or the palette's neutral outside any scope.
  static AmbientTintColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AmbientTint>()?.colors ??
      AmbientTintColors.neutralFor(context.palette);

  @override
  bool updateShouldNotify(AmbientTint oldWidget) => oldWidget.colors != colors;
}
