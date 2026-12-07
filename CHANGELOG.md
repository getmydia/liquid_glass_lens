## 0.1.0-dev

Initial release.

- `LiquidGlassFilter`, a refracting lens shader with adaptive tint, specular
  rim, volume shading and a press glow, and `DryLiquidGlass` for surfaces that
  cannot sample their backdrop.
- `GlassSurface`, `GlassStyle` and `GlassTheme`: glass surfaces that fall back
  to a frosted recipe where the shader is unavailable.
- A control kit: `GlassButton`, `GlassIconButton`, `GlassChip`, `GlassBadge`,
  `GlassSlider`, `GlassDialog`, `showGlassSheet` and `GlassPopoverSurface`.
- `GlassAccessibilityHost`, with an iOS and macOS plugin that reports Reduce
  Transparency and Increase Contrast.
- Origin: extracted from the Mydia player.
