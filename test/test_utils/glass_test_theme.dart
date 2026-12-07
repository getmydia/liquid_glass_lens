import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

/// A dark Material 3 theme carrying [GlassStyle] and [glass]: the theme the
/// kit tests pump under.
ThemeData glassTestTheme({
  required bool liquid,
  GlassTheme glass = const GlassTheme(),
}) => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  extensions: [
    GlassStyle(liquid: liquid),
    glass,
  ],
);

/// Wraps the kit's focus decoration so a test can find it.
const glassFocusMarker = ValueKey<String>('glass-focus');

/// Wraps the kit's press feedback so a test can find it.
const glassPressMarker = ValueKey<String>('glass-press');

Widget _markFocus(
  BuildContext context,
  Widget child,
  BorderRadius radius, {
  bool circular = false,
}) => KeyedSubtree(key: glassFocusMarker, child: child);

Widget _markPress(
  BuildContext context,
  Widget child, {
  required bool enabled,
}) => KeyedSubtree(key: glassPressMarker, child: child);

/// The default [GlassTheme] with focus and press builders that only mark
/// where the kit puts them ([glassFocusMarker], [glassPressMarker]).
const markedGlassTheme = GlassTheme(
  focusBuilder: _markFocus,
  pressBuilder: _markPress,
);
