import 'package:flutter/widgets.dart';

/// How the playback OSD draws its glass.
enum OsdGlassMode {
  /// No glass: the OSD renders exactly as it does without Liquid Glass.
  off,

  /// Glass that samples the video behind it through the shader.
  sampled,

  /// Glass that cannot sample the video (iOS/macOS surface output, or no
  /// shader): the dry recipe without refraction of the picture.
  dry,
}

/// Decides the [OsdGlassMode]. Glass is only on iOS and macOS, never on the
/// web, only when the app is in the liquid style and never under Reduce
/// Transparency. Native video surfaces (`AppKitView` on macOS, `UiKitView` on
/// iOS) cannot be sampled by the shader.
OsdGlassMode resolveOsdGlassMode({
  required bool liquidStyle,
  required bool isWeb,
  required TargetPlatform platform,
  required bool reduceTransparency,
  required bool shaderAvailable,
  required bool surfaceOutput,
}) {
  if (!liquidStyle || isWeb || reduceTransparency) return OsdGlassMode.off;
  return switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS =>
      shaderAvailable && !surfaceOutput
          ? OsdGlassMode.sampled
          : OsdGlassMode.dry,
    _ => OsdGlassMode.off,
  };
}

/// Tells [OsdGlass.of] whether [mode]'s video is drawn to a native surface
/// the shader cannot sample. The app resolves that and mounts this above the
/// OSD; outside a scope [OsdGlass.of] reads [OsdGlassMode.off].
class OsdGlassScope extends InheritedWidget {
  const OsdGlassScope({super.key, required this.mode, required super.child});

  final OsdGlassMode mode;

  @override
  bool updateShouldNotify(OsdGlassScope oldWidget) => oldWidget.mode != mode;
}

abstract final class OsdGlass {
  static OsdGlassMode of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OsdGlassScope>()?.mode ??
      OsdGlassMode.off;
}
