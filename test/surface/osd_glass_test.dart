import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/surface/osd_glass.dart';

OsdGlassMode _resolve({
  bool liquidStyle = true,
  bool isWeb = false,
  TargetPlatform platform = TargetPlatform.iOS,
  bool reduceTransparency = false,
  bool shaderAvailable = true,
  bool surfaceOutput = false,
}) => resolveOsdGlassMode(
  liquidStyle: liquidStyle,
  isWeb: isWeb,
  platform: platform,
  reduceTransparency: reduceTransparency,
  shaderAvailable: shaderAvailable,
  surfaceOutput: surfaceOutput,
);

void main() {
  group('resolveOsdGlassMode', () {
    test('iOS with the shader is sampled', () {
      expect(_resolve(), OsdGlassMode.sampled);
    });

    test('macOS without surface output is sampled', () {
      expect(_resolve(platform: TargetPlatform.macOS), OsdGlassMode.sampled);
    });

    test('macOS with surface output is dry', () {
      expect(
        _resolve(platform: TargetPlatform.macOS, surfaceOutput: true),
        OsdGlassMode.dry,
      );
    });

    test('iOS with surface output is dry', () {
      expect(_resolve(surfaceOutput: true), OsdGlassMode.dry);
    });

    test('no shader is dry on iOS and macOS', () {
      for (final p in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        expect(_resolve(platform: p, shaderAvailable: false), OsdGlassMode.dry);
      }
    });

    test('non-liquid style is off', () {
      expect(_resolve(liquidStyle: false), OsdGlassMode.off);
    });

    test('reduce transparency is off', () {
      expect(_resolve(reduceTransparency: true), OsdGlassMode.off);
    });

    test('web is off on any platform', () {
      for (final p in TargetPlatform.values) {
        expect(_resolve(isWeb: true, platform: p), OsdGlassMode.off);
      }
    });

    test('other platforms are off', () {
      for (final p in [
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(_resolve(platform: p), OsdGlassMode.off);
      }
    });
  });

  group('OsdGlass.of', () {
    Future<OsdGlassMode> read(WidgetTester tester, OsdGlassMode? scoped) async {
      late OsdGlassMode mode;
      Widget probe = Builder(
        builder: (context) {
          mode = OsdGlass.of(context);
          return const SizedBox();
        },
      );
      if (scoped != null) probe = OsdGlassScope(mode: scoped, child: probe);
      await tester.pumpWidget(
        MaterialApp(theme: glassTestTheme(liquid: true), home: probe),
      );
      return mode;
    }

    testWidgets('reads the scope and is off outside one', (tester) async {
      expect(await read(tester, OsdGlassMode.dry), OsdGlassMode.dry);
      expect(await read(tester, OsdGlassMode.sampled), OsdGlassMode.sampled);
      expect(await read(tester, null), OsdGlassMode.off);
    });
  });
}
