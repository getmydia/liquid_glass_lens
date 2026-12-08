import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_utils/glass_test_theme.dart';
import '../../../test_utils/app_fixtures/depth_tokens.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/render/dry_liquid_glass.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/surface/osd_glass.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

const _child = SizedBox(width: 80, height: 40);

// The host app's `GlassSurface.osd` and `GlassSurface.osdPill` at 3c5740959, built
// on the package's plain constructor with [GlassSurface.osdRole]. The
// constructors stay in the host app; these exercise the package's OSD path with the
// same arguments they pass.

GlassSurface _osd({
  OsdElevation elevation = OsdElevation.panel,
  Widget? child,
}) => GlassSurface(
  blurSigma: DepthTokens.osdBlurSigma,
  fillColor: DepthTokens.osdTint.withValues(alpha: DepthTokens.osdFillOpacity),
  borderRadius: const BorderRadius.all(
    Radius.circular(DepthTokens.radiusOsdPanel),
  ),
  border: Border.all(
    color: DepthTokens.osdHairline,
    width: DepthTokens.rimWidth,
  ),
  shadows: elevation.shadows,
  liquidProfile: LiquidGlassProfile.panel,
  liquidAdaptiveMax: GlassTokens.modalAdaptiveMax,
  osdRole: OsdRole.panel,
  child: child,
);

GlassSurface _osdPill({Widget? child}) => GlassSurface(
  blurSigma: DepthTokens.blurNone,
  live: false,
  fillColor: DepthTokens.osdTint.withValues(alpha: DepthTokens.osdFillOpacity),
  borderRadius: const BorderRadius.all(
    Radius.circular(DepthTokens.radiusOsdPill),
  ),
  border: Border.all(
    color: DepthTokens.osdHairline,
    width: DepthTokens.rimWidth,
  ),
  shadows: OsdElevation.pill.shadows,
  liquidAdaptiveMax: GlassTokens.controlAdaptiveMax,
  osdRole: OsdRole.pill,
  child: child,
);

Widget _host(
  Widget surface, {
  bool liquid = true,
  bool surfaceOutput = false,
  GlassAccessibility access = GlassAccessibility.none,
}) => MaterialApp(
  theme: glassTestTheme(liquid: liquid),
  home: GlassAccessibilityScope(
    value: access,
    // The app resolves the mode and mounts it; the package no longer does.
    child: Builder(
      builder: (context) => OsdGlassScope(
        mode: resolveOsdGlassMode(
          liquidStyle: GlassStyle.of(context),
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
          reduceTransparency: access.reduceTransparency,
          shaderAvailable: LiquidGlassSupport.available,
          surfaceOutput: surfaceOutput,
        ),
        child: Scaffold(body: Center(child: surface)),
      ),
    ),
  ),
);

Future<void> _on(
  WidgetTester tester,
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  LiquidGlassSupport.debugOverride = true;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
    LiquidGlassSupport.debugOverride = null;
  }
}

List<BoxShadow> _shadows(WidgetTester tester) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(GlassSurface),
      matching: find.byType(DecoratedBox),
    ),
  );
  for (final b in boxes) {
    final d = b.decoration;
    if (d is BoxDecoration && d.boxShadow != null) return d.boxShadow!;
  }
  return const [];
}

void main() {
  group('sampled', () {
    testWidgets('osdPill takes the lens and the control tokens', (
      tester,
    ) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(_host(_osdPill(child: _child)));
        final f = tester.widget<LiquidGlassFilter>(
          find.byType(LiquidGlassFilter),
        );
        // The OSD keeps 0.1.0's lens, whatever the kit's controls take.
        expect(f.profile, LiquidGlassProfile.osdPill);
        expect(f.adaptiveRadius, GlassTokens.osdAdaptiveRadius);
        expect(
          f.tint,
          DepthTokens.osdTint.withValues(alpha: GlassTokens.osdPillTintOpacity),
        );
        expect(f.adaptiveTintMax, GlassTokens.controlAdaptiveMax);
        expect(find.byType(DryLiquidGlass), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPill);
      });
    });

    testWidgets('osd takes the panel and the modal tokens', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(_host(_osd(child: _child)));
        final f = tester.widget<LiquidGlassFilter>(
          find.byType(LiquidGlassFilter),
        );
        expect(f.profile, LiquidGlassProfile.osdPanel);
        expect(f.adaptiveRadius, GlassTokens.osdAdaptiveRadius);
        expect(
          f.tint,
          DepthTokens.osdTint.withValues(
            alpha: GlassTokens.osdPanelTintOpacity,
          ),
        );
        expect(f.adaptiveTintMax, GlassTokens.modalAdaptiveMax);
        // The OSD keeps the shared ramp: its labels are not the modal's
        // white-and-vibrant pair, so the modal's later ramp does not apply.
        expect(f.adaptiveLumaLow, GlassTokens.adaptiveLumaLow);
        expect(f.adaptiveLumaHigh, GlassTokens.adaptiveLumaHigh);
        expect(_shadows(tester), DepthTokens.osdShadowPanel);
      });
    });

    testWidgets('a sheet keeps no shadow', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(
          _host(_osd(elevation: OsdElevation.none, child: _child)),
        );
        expect(find.byType(LiquidGlassFilter), findsOneWidget);
        expect(_shadows(tester), isEmpty);
      });
    });
  });

  group('dry', () {
    testWidgets('osdPill and osd paint DryLiquidGlass, no filter', (
      tester,
    ) async {
      await _on(tester, TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(_osdPill(child: _child), surfaceOutput: true),
        );
        var d = tester.widget<DryLiquidGlass>(find.byType(DryLiquidGlass));
        expect(d.profile, LiquidGlassProfile.osdPill);
        expect(
          d.tint,
          DepthTokens.osdTint.withValues(alpha: GlassTokens.dryTintOpacity),
        );
        expect(find.byType(LiquidGlassFilter), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPill);

        await tester.pumpWidget(
          _host(_osd(child: _child), surfaceOutput: true),
        );
        d = tester.widget<DryLiquidGlass>(find.byType(DryLiquidGlass));
        expect(d.profile, LiquidGlassProfile.osdPanel);
        expect(
          d.tint,
          DepthTokens.osdTint.withValues(
            alpha: GlassTokens.dryPanelTintOpacity,
          ),
        );
        expect(find.byType(LiquidGlassFilter), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPanel);
      });
    });

    testWidgets('Increase Contrast reaches the dry glass', (tester) async {
      await _on(tester, TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(
            _osdPill(child: _child),
            surfaceOutput: true,
            access: const GlassAccessibility(increaseContrast: true),
          ),
        );
        expect(
          tester
              .widget<DryLiquidGlass>(find.byType(DryLiquidGlass))
              .increaseContrast,
          isTrue,
        );
      });
    });
  });

  group('off', () {
    void expectToday(WidgetTester tester) {
      expect(find.byType(LiquidGlassFilter), findsNothing);
      expect(find.byType(DryLiquidGlass), findsNothing);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      expect(
        (box.decoration as BoxDecoration).color,
        DepthTokens.osdTint.withValues(alpha: DepthTokens.osdFillOpacity),
      );
    }

    testWidgets('non-liquid theme', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(_host(_osdPill(child: _child), liquid: false));
        expectToday(tester);
      });
    });

    testWidgets('android', (tester) async {
      await _on(tester, TargetPlatform.android, () async {
        await tester.pumpWidget(_host(_osd(child: _child)));
        expectToday(tester);
        expect(find.byType(BackdropFilter), findsOneWidget);
      });
    });

    testWidgets('reduce transparency', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(
          _host(
            _osdPill(child: _child),
            access: const GlassAccessibility(reduceTransparency: true),
          ),
        );
        expectToday(tester);
        expect(find.byType(BackdropFilter), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPill);
      });
    });
  });

  testWidgets('flipping the theme between pumps switches trees', (
    tester,
  ) async {
    await _on(tester, TargetPlatform.iOS, () async {
      await tester.pumpWidget(_host(_osdPill(child: _child)));
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
      await tester.pumpWidget(_host(_osdPill(child: _child), liquid: false));
      // MaterialApp animates the theme change.
      await tester.pumpAndSettle();
      expect(find.byType(LiquidGlassFilter), findsNothing);
      await tester.pumpWidget(_host(_osdPill(child: _child)));
      await tester.pumpAndSettle();
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
    });
  });
}
