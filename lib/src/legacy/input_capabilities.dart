import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// What the viewer is pointing with. Trimmed from Mydia's
/// `input_capabilities.dart` to the directional-pad answer the glass reads.
class InputCapabilities {
  /// Developer override that forces the directional tier on.
  ///
  /// Exists so the television path can be exercised on a phone, a desktop
  /// host, or an emulator that does not declare leanback. Auto-detection is
  /// the default and this is never an end-user setting.
  static const bool forcedTv = bool.fromEnvironment('MYDIA_FORCE_TV');

  /// The leanback probe's cached answer. The probe stays in Mydia, so it is
  /// always false here, as it is under `flutter test`.
  static const bool _hasLeanback = false;

  /// Whether the viewer is driving the app with a directional pad.
  static bool get directionalPrimary => computeDirectionalPrimary(
    isNativeAndroid: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
    hasLeanback: _hasLeanback,
    forcedTv: forcedTv,
  );

  static bool computeDirectionalPrimary({
    required bool isNativeAndroid,
    required bool hasLeanback,
    required bool forcedTv,
  }) => forcedTv || (isNativeAndroid && hasLeanback);
}
