import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

/// A LAB_* value from the process environment, else from --dart-define.
String labDefine(String key, String compiled) =>
    Platform.environment[key] ?? compiled;

/// `LAB_THEME=light`: a daylight backdrop, light glass tints and dark labels.
/// Anything else (the default) is the dark lab every glass-diff baseline was
/// rendered with.
final bool labLight =
    labDefine('LAB_THEME', const String.fromEnvironment('LAB_THEME')) ==
    'light';

/// `LAB_A11Y=reduceTransparency|increaseContrast`: the scene under a
/// [GlassAccessibilityScope] with that flag set. Anything else, none.
final GlassAccessibility labAccessibility =
    switch (labDefine('LAB_A11Y', const String.fromEnvironment('LAB_A11Y'))) {
      'reduceTransparency' => const GlassAccessibility(
        reduceTransparency: true,
      ),
      'increaseContrast' => const GlassAccessibility(increaseContrast: true),
      _ => GlassAccessibility.none,
    };

/// The dark lab's glass tint.
const Color labDarkGround = Color(0xFF101014);

/// The light lab's glass tint: a near-white with a cool cast.
const Color labLightGround = Color(0xFFF7F7FA);

/// The light lab's labels and glyphs.
const Color labLightInk = Color(0xFF17171C);

/// The tint ordinary glass takes in the current theme.
Color get labGround => labLight ? labLightGround : labDarkGround;

/// Labels and glyphs on glass in the current theme.
Color get labInk => labLight ? labLightInk : Colors.white;

/// The [GlassTheme] the light kit renders under: dark text, white surfaces,
/// black hairlines. `background` is the label colour on a white selected chip
/// and a prominent dialog action, so it stays dark here.
const GlassTheme labLightGlassTheme = GlassTheme(
  foreground: labLightInk,
  foregroundSecondary: Color(0xFF4A4A52),
  foregroundDisabled: Color(0xFF8C8C94),
  accent: Color(0xFFB4690E),
  background: labLightInk,
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFF2F2F5),
  surfaceHigh: Color(0xFFFAFAFC),
  border: Color(0xFFD0D0D6),
  hairline: Color(0x29000000),
  hairlineSubtle: Color(0x17000000),
);
