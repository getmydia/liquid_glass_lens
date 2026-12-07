import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The two colours a tinted glass surface fills with: the ground behind
/// content (the toolbar's scroll edge) and the surface glass chrome takes.
@immutable
class GlassTintColors {
  const GlassTintColors({required this.ground, required this.surface});

  final Color ground;
  final Color surface;

  @override
  bool operator ==(Object other) =>
      other is GlassTintColors &&
      other.ground == ground &&
      other.surface == surface;

  @override
  int get hashCode => Object.hash(ground, surface);
}

/// Wraps a kit control to show keyboard or D-pad focus. [radius] is the
/// control's corner radius; [circular] is set for round controls.
typedef GlassFocusBuilder = Widget Function(
  BuildContext context,
  Widget child,
  BorderRadius radius, {
  bool circular,
});

/// Wraps a Frosted kit control to give it press feedback.
typedef GlassPressBuilder = Widget Function(
  BuildContext context,
  Widget child, {
  required bool enabled,
});

/// The colours, sizes and hooks the glass kit reads from the app.
///
/// Every field is optional: unset, it resolves to the default below, so
/// `GlassTheme()` (or no `GlassTheme` at all, see [of]) renders the kit with
/// a dark neutral look. The default colours are Mydia's default dark preset.
@immutable
class GlassTheme extends ThemeExtension<GlassTheme> {
  const GlassTheme({
    this.foreground,
    this.foregroundSecondary,
    this.foregroundDisabled,
    this.accent,
    this.background,
    this.surface,
    this.surfaceVariant,
    this.surfaceHigh,
    this.border,
    this.hairline,
    this.hairlineSubtle,
    this.error,
    this.controlRadius,
    this.modalRadius,
    this.buttonHeight,
    this.prominentButtonHeight,
    this.fontFamily,
    this.ambientTintOf,
    this.focusBuilder,
    this.pressBuilder,
    this.directionalInput = false,
  });

  // Defaults. The colours are Mydia's `Palettes.projectionBooth`
  // (palette.dart), `SurfaceRoles.fromPalette` (surface_roles.dart),
  // `AppColors` (colors.dart) and `AppTheme` (app_theme.dart), all at
  // 3c5740959.

  /// `Palettes.projectionBooth.textPrimary`.
  static const Color defaultForeground = Color(0xFFF0EFED);

  /// `Palettes.projectionBooth.textSecondary`.
  static const Color defaultForegroundSecondary = Color(0xFF9A9894);

  /// `Palettes.projectionBooth.textDisabled`.
  static const Color defaultForegroundDisabled = Color(0xFF7A7975);

  /// `Palettes.projectionBooth.primary`.
  static const Color defaultAccent = Color(0xFFE9A23B);

  /// `Palettes.projectionBooth.background`.
  static const Color defaultBackground = Color(0xFF0C0B0A);

  /// `Palettes.projectionBooth.surface`.
  static const Color defaultSurface = Color(0xFF151413);

  /// `Palettes.projectionBooth.surfaceVariant`.
  static const Color defaultSurfaceVariant = Color(0xFF1F1E1D);

  /// `Palettes.projectionBooth.surfaceHigh`.
  static const Color defaultSurfaceHigh = Color(0xFF1B1A19);

  /// `Palettes.projectionBooth.border`.
  static const Color defaultBorder = Color(0xFF2F2E2D);

  /// `SurfaceRoles.hairlineStrong`.
  static const Color defaultHairline = Color(0x24FFFFFF);

  /// `SurfaceRoles.hairline`.
  static const Color defaultHairlineSubtle = Color(0x14FFFFFF);

  /// `AppColors.error`.
  static const Color defaultError = Color(0xFFF04D4D);

  /// `SurfaceRoles.radiusControl`.
  static const double defaultControlRadius = 10;

  /// `SurfaceRoles.radiusModal`.
  static const double defaultModalRadius = 20;

  /// `AppTheme.secondaryButtonHeight`.
  static const double defaultButtonHeight = 40;

  /// `AppTheme.primaryButtonHeight`.
  static const double defaultProminentButtonHeight = 44;

  /// `AppTheme.displayFamily`.
  static const String defaultFontFamily = 'Outfit';

  /// Text and icons on glass and Frosted controls.
  final Color? foreground;

  /// Secondary text (dialog content).
  final Color? foregroundSecondary;

  /// A disabled control's label.
  final Color? foregroundDisabled;

  /// Focus sides and the Frosted dialog's icon.
  final Color? accent;

  /// The app ground; also the label colour on a white selected chip or
  /// prominent dialog action.
  final Color? background;

  /// The surface tinted glass fills with, unless [ambientTintOf] says
  /// otherwise.
  final Color? surface;

  /// The Frosted popover card.
  final Color? surfaceVariant;

  /// Frosted sheets and dialogs.
  final Color? surfaceHigh;

  /// The modal glass edge and the Frosted sheet handle.
  final Color? border;

  /// The edge of interactive Frosted controls (buttons, chips).
  final Color? hairline;

  /// The resting edge of Frosted sheets and dialogs.
  final Color? hairlineSubtle;

  /// Destructive dialog actions.
  final Color? error;

  /// Corner radius of Frosted buttons and dialog actions.
  final double? controlRadius;

  /// Corner radius of Frosted sheets and dialogs.
  final double? modalRadius;

  /// Height of a Frosted [GlassButton].
  final double? buttonHeight;

  /// Height of a Frosted dialog action.
  final double? prominentButtonHeight;

  /// Font family of glass button labels.
  final String? fontFamily;

  /// The tint glass follows in [context], for an app that tints its chrome
  /// with the artwork on screen. Unset, [background] and [surface].
  final GlassTintColors Function(BuildContext context)? ambientTintOf;

  /// Focus decoration around kit controls. Unset, none.
  final GlassFocusBuilder? focusBuilder;

  /// Press feedback around Frosted kit controls. Unset, none.
  final GlassPressBuilder? pressBuilder;

  /// Whether the viewer drives the app with a directional pad (a
  /// television). The focus decoration then owns the focus look, so Frosted
  /// buttons keep their hairline when focused.
  final bool directionalInput;

  /// The nearest [GlassTheme], or the defaults when the theme carries none.
  static GlassTheme of(BuildContext context) =>
      Theme.of(context).extension<GlassTheme>() ?? const GlassTheme();

  Color get resolvedForeground => foreground ?? defaultForeground;
  Color get resolvedForegroundSecondary =>
      foregroundSecondary ?? defaultForegroundSecondary;
  Color get resolvedForegroundDisabled =>
      foregroundDisabled ?? defaultForegroundDisabled;
  Color get resolvedAccent => accent ?? defaultAccent;
  Color get resolvedBackground => background ?? defaultBackground;
  Color get resolvedSurface => surface ?? defaultSurface;
  Color get resolvedSurfaceVariant => surfaceVariant ?? defaultSurfaceVariant;
  Color get resolvedSurfaceHigh => surfaceHigh ?? defaultSurfaceHigh;
  Color get resolvedBorder => border ?? defaultBorder;
  Color get resolvedHairline => hairline ?? defaultHairline;
  Color get resolvedHairlineSubtle => hairlineSubtle ?? defaultHairlineSubtle;
  Color get resolvedError => error ?? defaultError;
  double get resolvedControlRadius => controlRadius ?? defaultControlRadius;
  double get resolvedModalRadius => modalRadius ?? defaultModalRadius;
  double get resolvedButtonHeight => buttonHeight ?? defaultButtonHeight;
  double get resolvedProminentButtonHeight =>
      prominentButtonHeight ?? defaultProminentButtonHeight;
  String get resolvedFontFamily => fontFamily ?? defaultFontFamily;

  /// The tint glass follows in [context].
  GlassTintColors ambientTint(BuildContext context) =>
      ambientTintOf?.call(context) ??
      GlassTintColors(ground: resolvedBackground, surface: resolvedSurface);

  /// [child] with the focus decoration.
  Widget focus(
    BuildContext context,
    Widget child,
    BorderRadius radius, {
    bool circular = false,
  }) {
    final builder = focusBuilder;
    if (builder == null) return child;
    return builder(context, child, radius, circular: circular);
  }

  /// [child] with the press feedback.
  Widget press(BuildContext context, Widget child, {required bool enabled}) {
    final builder = pressBuilder;
    if (builder == null) return child;
    return builder(context, child, enabled: enabled);
  }

  @override
  GlassTheme copyWith({
    Color? foreground,
    Color? foregroundSecondary,
    Color? foregroundDisabled,
    Color? accent,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceHigh,
    Color? border,
    Color? hairline,
    Color? hairlineSubtle,
    Color? error,
    double? controlRadius,
    double? modalRadius,
    double? buttonHeight,
    double? prominentButtonHeight,
    String? fontFamily,
    GlassTintColors Function(BuildContext context)? ambientTintOf,
    GlassFocusBuilder? focusBuilder,
    GlassPressBuilder? pressBuilder,
    bool? directionalInput,
  }) => GlassTheme(
    foreground: foreground ?? this.foreground,
    foregroundSecondary: foregroundSecondary ?? this.foregroundSecondary,
    foregroundDisabled: foregroundDisabled ?? this.foregroundDisabled,
    accent: accent ?? this.accent,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    surfaceHigh: surfaceHigh ?? this.surfaceHigh,
    border: border ?? this.border,
    hairline: hairline ?? this.hairline,
    hairlineSubtle: hairlineSubtle ?? this.hairlineSubtle,
    error: error ?? this.error,
    controlRadius: controlRadius ?? this.controlRadius,
    modalRadius: modalRadius ?? this.modalRadius,
    buttonHeight: buttonHeight ?? this.buttonHeight,
    prominentButtonHeight: prominentButtonHeight ?? this.prominentButtonHeight,
    fontFamily: fontFamily ?? this.fontFamily,
    ambientTintOf: ambientTintOf ?? this.ambientTintOf,
    focusBuilder: focusBuilder ?? this.focusBuilder,
    pressBuilder: pressBuilder ?? this.pressBuilder,
    directionalInput: directionalInput ?? this.directionalInput,
  );

  /// Colours and sizes interpolate between the resolved values; the font,
  /// the hooks and [directionalInput] switch at the midpoint.
  @override
  GlassTheme lerp(covariant GlassTheme? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    double d(double a, double b) => lerpDouble(a, b, t) ?? b;
    final near = t < 0.5 ? this : other;
    return GlassTheme(
      foreground: c(resolvedForeground, other.resolvedForeground),
      foregroundSecondary: c(
        resolvedForegroundSecondary,
        other.resolvedForegroundSecondary,
      ),
      foregroundDisabled: c(
        resolvedForegroundDisabled,
        other.resolvedForegroundDisabled,
      ),
      accent: c(resolvedAccent, other.resolvedAccent),
      background: c(resolvedBackground, other.resolvedBackground),
      surface: c(resolvedSurface, other.resolvedSurface),
      surfaceVariant: c(resolvedSurfaceVariant, other.resolvedSurfaceVariant),
      surfaceHigh: c(resolvedSurfaceHigh, other.resolvedSurfaceHigh),
      border: c(resolvedBorder, other.resolvedBorder),
      hairline: c(resolvedHairline, other.resolvedHairline),
      hairlineSubtle: c(resolvedHairlineSubtle, other.resolvedHairlineSubtle),
      error: c(resolvedError, other.resolvedError),
      controlRadius: d(resolvedControlRadius, other.resolvedControlRadius),
      modalRadius: d(resolvedModalRadius, other.resolvedModalRadius),
      buttonHeight: d(resolvedButtonHeight, other.resolvedButtonHeight),
      prominentButtonHeight: d(
        resolvedProminentButtonHeight,
        other.resolvedProminentButtonHeight,
      ),
      fontFamily: near.fontFamily,
      ambientTintOf: near.ambientTintOf,
      focusBuilder: near.focusBuilder,
      pressBuilder: near.pressBuilder,
      directionalInput: near.directionalInput,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassTheme &&
      other.foreground == foreground &&
      other.foregroundSecondary == foregroundSecondary &&
      other.foregroundDisabled == foregroundDisabled &&
      other.accent == accent &&
      other.background == background &&
      other.surface == surface &&
      other.surfaceVariant == surfaceVariant &&
      other.surfaceHigh == surfaceHigh &&
      other.border == border &&
      other.hairline == hairline &&
      other.hairlineSubtle == hairlineSubtle &&
      other.error == error &&
      other.controlRadius == controlRadius &&
      other.modalRadius == modalRadius &&
      other.buttonHeight == buttonHeight &&
      other.prominentButtonHeight == prominentButtonHeight &&
      other.fontFamily == fontFamily &&
      other.ambientTintOf == ambientTintOf &&
      other.focusBuilder == focusBuilder &&
      other.pressBuilder == pressBuilder &&
      other.directionalInput == directionalInput;

  @override
  int get hashCode => Object.hashAll([
    foreground,
    foregroundSecondary,
    foregroundDisabled,
    accent,
    background,
    surface,
    surfaceVariant,
    surfaceHigh,
    border,
    hairline,
    hairlineSubtle,
    error,
    controlRadius,
    modalRadius,
    buttonHeight,
    prominentButtonHeight,
    fontFamily,
    ambientTintOf,
    focusBuilder,
    pressBuilder,
    directionalInput,
  ]);
}
