/// Control sizes, bar heights and corner radii, in logical pixels, taken from
/// the iOS 27 design kit.
///
/// The glass controls in this package read these only when
/// `GlassStyle.liquid` is on. They are public so that layouts built next to
/// the kit (a tab bar, a prominent button) can match its metrics instead of
/// keeping their own copy that can drift. Each constant's trailing comment
/// names the kit component it was measured from.
abstract final class LiquidGeometry {
  static const double buttonSmall = 28; // kit Buttons / Small
  static const double buttonMedium = 34; // kit Buttons / Medium and Regular
  static const double buttonLarge = 50; // kit Buttons / Large
  static const double toolbarButton = 44; // kit Toolbars / Buttons
  static const double minHitTarget = 44;
  static const double tabBarHeight = 62; // kit Tab Bars / iPhone
  static const double tabSelectionHeight = 54;
  static const double tabSelectionInset = 4;
  static const double dialogRadius = 34; // kit Alerts
  static const double sheetRadius = 34; // kit Sheets / iPhone
  static const double menuRadius = 32; // kit Menus
  static const double sliderKnobWidth = 37; // kit Sliders / Knob
  static const double sliderKnobHeight = 24;
}
