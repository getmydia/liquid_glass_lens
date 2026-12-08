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

/// Wraps the app content that sits on modal glass.
typedef GlassContentBuilder = Widget Function(
  BuildContext context,
  Widget child,
);

/// The colours, sizes and hooks the glass kit reads from the app.
///
/// Every field is optional: unset, it resolves to the default below, so
/// `GlassTheme()` (or no `GlassTheme` at all, see [of]) renders the kit with
/// a dark neutral look.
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
    this.onGlass,
    this.prominentFill,
    this.onAccent,
    this.controlRadius,
    this.modalRadius,
    this.buttonHeight,
    this.prominentButtonHeight,
    this.fontFamily,
    this.ambientTintOf,
    this.focusBuilder,
    this.pressBuilder,
    this.modalContentBuilder,
    this.directionalInput = false,
  });

  // Defaults: a warm dark neutral palette.

  /// The default [foreground].
  static const Color defaultForeground = Color(0xFFF0EFED);

  /// The default [foregroundSecondary].
  static const Color defaultForegroundSecondary = Color(0xFF9A9894);

  /// The default [foregroundDisabled].
  static const Color defaultForegroundDisabled = Color(0xFF7A7975);

  /// The default [accent].
  static const Color defaultAccent = Color(0xFFE9A23B);

  /// The default [background].
  static const Color defaultBackground = Color(0xFF0C0B0A);

  /// The default [surface].
  static const Color defaultSurface = Color(0xFF151413);

  /// The default [surfaceVariant].
  static const Color defaultSurfaceVariant = Color(0xFF1F1E1D);

  /// The default [surfaceHigh].
  static const Color defaultSurfaceHigh = Color(0xFF1B1A19);

  /// The default [border].
  static const Color defaultBorder = Color(0xFF2F2E2D);

  /// The default [hairline].
  static const Color defaultHairline = Color(0x24FFFFFF);

  /// The default [hairlineSubtle].
  static const Color defaultHairlineSubtle = Color(0x14FFFFFF);

  /// The default [error].
  static const Color defaultError = Color(0xFFF04D4D);

  /// The default [onGlass].
  static const Color defaultOnGlass = Color(0xFFFFFFFF);

  /// The default [prominentFill].
  static const Color defaultProminentFill = Color(0xFFFFFFFF);

  /// The default [controlRadius].
  static const double defaultControlRadius = 10;

  /// The default [modalRadius].
  static const double defaultModalRadius = 20;

  /// The default [buttonHeight].
  static const double defaultButtonHeight = 40;

  /// The default [prominentButtonHeight].
  static const double defaultProminentButtonHeight = 44;

  /// Text and icons on glass and Frosted controls.
  final Color? foreground;

  /// Secondary text (Frosted dialog content). Liquid Glass dialogs draw
  /// their secondary text as [foreground] at
  /// `GlassTokens.glassSecondaryAlpha` instead, Apple's vibrant secondary
  /// label, which the modal legibility sweep rates.
  final Color? foregroundSecondary;

  /// A disabled control's label. Unset, a disabled Liquid Glass button fades
  /// its label to 40% of its enabled colour, as Apple's do, and Frosted
  /// controls use [defaultForegroundDisabled].
  final Color? foregroundDisabled;

  /// The tint colour: the fill of a prominent `GlassButton` and the active
  /// track of a `GlassSlider` on Liquid Glass (Apple draws both in the app's
  /// tint), focus sides, and the Frosted dialog's icon.
  final Color? accent;

  /// The app ground; also the label colour on [prominentFill] (a selected
  /// chip, a dialog's primary action).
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

  /// The label of an enabled `GlassButton` on Liquid Glass. Default white;
  /// set it dark for a light theme.
  final Color? onGlass;

  /// The fill of a selected `GlassChip` (prominent glass on Liquid Glass,
  /// the chip colour when Frosted) and of a dialog's primary action. Labels
  /// on it take [background]. Default white.
  final Color? prominentFill;

  /// The label on an [accent] fill (a prominent `GlassButton`). Unset, white
  /// on a dark accent and [background] on a light one, whichever
  /// `ThemeData.estimateBrightnessForColor` picks for the accent.
  final Color? onAccent;

  /// Corner radius of Frosted buttons and dialog actions.
  final double? controlRadius;

  /// Corner radius of Frosted sheets and dialogs.
  final double? modalRadius;

  /// Height of a Frosted [GlassButton].
  final double? buttonHeight;

  /// Height of a Frosted dialog action.
  final double? prominentButtonHeight;

  /// Font family of glass button labels. Unset, labels inherit the ambient
  /// [DefaultTextStyle] font; the package ships no font of its own.
  final String? fontFamily;

  /// The tint glass follows in [context], for an app that tints its chrome
  /// with the artwork on screen. Unset, [background] and [surface].
  final GlassTintColors Function(BuildContext context)? ambientTintOf;

  /// Focus decoration around kit controls. Unset, none.
  final GlassFocusBuilder? focusBuilder;

  /// Press feedback around Frosted kit controls. Unset, none.
  final GlassPressBuilder? pressBuilder;

  /// Wraps the app content on modal glass (the sheet, dialog and popover
  /// panel, and any surface that wraps its child in [GlassModalContent])
  /// while that glass renders as Liquid Glass. Liquid modal glass is nearly
  /// clear, so the app's own secondary text, drawn for opaque surfaces, can
  /// fall under 3:1 over a mid-grey backdrop; an app lightens it here, as iOS
  /// brightens secondary labels on glass. Frosted, unavailable and Reduce
  /// Transparency glass is denser and skips it. Unset, content is unchanged.
  final GlassContentBuilder? modalContentBuilder;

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
  Color get resolvedOnGlass => onGlass ?? defaultOnGlass;
  Color get resolvedProminentFill => prominentFill ?? defaultProminentFill;
  Color get resolvedOnAccent =>
      onAccent ??
      (ThemeData.estimateBrightnessForColor(resolvedAccent) == Brightness.dark
          ? const Color(0xFFFFFFFF)
          : resolvedBackground);
  double get resolvedControlRadius => controlRadius ?? defaultControlRadius;
  double get resolvedModalRadius => modalRadius ?? defaultModalRadius;
  double get resolvedButtonHeight => buttonHeight ?? defaultButtonHeight;
  double get resolvedProminentButtonHeight =>
      prominentButtonHeight ?? defaultProminentButtonHeight;
  String? get resolvedFontFamily => fontFamily;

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

  /// [child] wrapped by [modalContentBuilder], or [child] when it is unset.
  Widget modalContent(BuildContext context, Widget child) {
    final builder = modalContentBuilder;
    if (builder == null) return child;
    return builder(context, child);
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
    Color? onGlass,
    Color? prominentFill,
    Color? onAccent,
    double? controlRadius,
    double? modalRadius,
    double? buttonHeight,
    double? prominentButtonHeight,
    String? fontFamily,
    GlassTintColors Function(BuildContext context)? ambientTintOf,
    GlassFocusBuilder? focusBuilder,
    GlassPressBuilder? pressBuilder,
    GlassContentBuilder? modalContentBuilder,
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
    onGlass: onGlass ?? this.onGlass,
    prominentFill: prominentFill ?? this.prominentFill,
    onAccent: onAccent ?? this.onAccent,
    controlRadius: controlRadius ?? this.controlRadius,
    modalRadius: modalRadius ?? this.modalRadius,
    buttonHeight: buttonHeight ?? this.buttonHeight,
    prominentButtonHeight: prominentButtonHeight ?? this.prominentButtonHeight,
    fontFamily: fontFamily ?? this.fontFamily,
    ambientTintOf: ambientTintOf ?? this.ambientTintOf,
    focusBuilder: focusBuilder ?? this.focusBuilder,
    pressBuilder: pressBuilder ?? this.pressBuilder,
    modalContentBuilder: modalContentBuilder ?? this.modalContentBuilder,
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
      onGlass: c(resolvedOnGlass, other.resolvedOnGlass),
      prominentFill: c(resolvedProminentFill, other.resolvedProminentFill),
      onAccent: c(resolvedOnAccent, other.resolvedOnAccent),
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
      modalContentBuilder: near.modalContentBuilder,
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
      other.onGlass == onGlass &&
      other.prominentFill == prominentFill &&
      other.onAccent == onAccent &&
      other.controlRadius == controlRadius &&
      other.modalRadius == modalRadius &&
      other.buttonHeight == buttonHeight &&
      other.prominentButtonHeight == prominentButtonHeight &&
      other.fontFamily == fontFamily &&
      other.ambientTintOf == ambientTintOf &&
      other.focusBuilder == focusBuilder &&
      other.pressBuilder == pressBuilder &&
      other.modalContentBuilder == modalContentBuilder &&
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
    onGlass,
    prominentFill,
    onAccent,
    controlRadius,
    modalRadius,
    buttonHeight,
    prominentButtonHeight,
    fontFamily,
    ambientTintOf,
    focusBuilder,
    pressBuilder,
    modalContentBuilder,
    directionalInput,
  ]);
}
