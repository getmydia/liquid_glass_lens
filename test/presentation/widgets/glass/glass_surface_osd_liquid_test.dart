import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/src/legacy/app_theme.dart';
import 'package:liquid_glass_lens/src/legacy/depth_tokens.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/legacy/palette.dart';
import 'package:liquid_glass_lens/src/render/dry_liquid_glass.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/surface/osd_glass.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

const _child = SizedBox(width: 80, height: 40);

Widget _host(
  Widget surface, {
  bool liquid = true,
  bool surfaceOutput = false,
  GlassAccessibility access = GlassAccessibility.none,
}) => MaterialApp(
  theme: AppTheme.build(Palettes.projectionBooth, liquid: liquid),
  home: GlassAccessibilityScope(
    value: access,
    child: OsdGlassScope(
      surfaceOutput: surfaceOutput,
      child: Scaffold(body: Center(child: surface)),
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
        await tester.pumpWidget(_host(GlassSurface.osdPill(child: _child)));
        final f = tester.widget<LiquidGlassFilter>(
          find.byType(LiquidGlassFilter),
        );
        expect(f.profile, LiquidGlassProfile.lens);
        expect(
          f.tint,
          DepthTokens.osdTint.withValues(
            alpha: GlassTokens.controlTintOpacity,
          ),
        );
        expect(f.adaptiveTintMax, GlassTokens.controlAdaptiveMax);
        expect(find.byType(DryLiquidGlass), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPill);
      });
    });

    testWidgets('osd takes the panel and the modal tokens', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(_host(GlassSurface.osd(child: _child)));
        final f = tester.widget<LiquidGlassFilter>(
          find.byType(LiquidGlassFilter),
        );
        expect(f.profile, LiquidGlassProfile.panel);
        expect(
          f.tint,
          DepthTokens.osdTint.withValues(
            alpha: GlassTokens.modalTintOpacity,
          ),
        );
        expect(f.adaptiveTintMax, GlassTokens.modalAdaptiveMax);
        expect(_shadows(tester), DepthTokens.osdShadowPanel);
      });
    });

    testWidgets('a sheet keeps no shadow', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(
          _host(GlassSurface.osd(elevation: OsdElevation.none, child: _child)),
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
          _host(GlassSurface.osdPill(child: _child), surfaceOutput: true),
        );
        var d = tester.widget<DryLiquidGlass>(find.byType(DryLiquidGlass));
        expect(d.profile, LiquidGlassProfile.lens);
        expect(
          d.tint,
          DepthTokens.osdTint.withValues(alpha: GlassTokens.dryTintOpacity),
        );
        expect(find.byType(LiquidGlassFilter), findsNothing);
        expect(_shadows(tester), DepthTokens.osdShadowPill);

        await tester.pumpWidget(
          _host(GlassSurface.osd(child: _child), surfaceOutput: true),
        );
        d = tester.widget<DryLiquidGlass>(find.byType(DryLiquidGlass));
        expect(d.profile, LiquidGlassProfile.panel);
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
            GlassSurface.osdPill(child: _child),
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
        await tester.pumpWidget(
          _host(GlassSurface.osdPill(child: _child), liquid: false),
        );
        expectToday(tester);
      });
    });

    testWidgets('android', (tester) async {
      await _on(tester, TargetPlatform.android, () async {
        await tester.pumpWidget(_host(GlassSurface.osd(child: _child)));
        expectToday(tester);
        expect(find.byType(BackdropFilter), findsOneWidget);
      });
    });

    testWidgets('reduce transparency', (tester) async {
      await _on(tester, TargetPlatform.iOS, () async {
        await tester.pumpWidget(
          _host(
            GlassSurface.osdPill(child: _child),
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
      await tester.pumpWidget(_host(GlassSurface.osdPill(child: _child)));
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
      await tester.pumpWidget(
        _host(GlassSurface.osdPill(child: _child), liquid: false),
      );
      // MaterialApp animates the theme change.
      await tester.pumpAndSettle();
      expect(find.byType(LiquidGlassFilter), findsNothing);
      await tester.pumpWidget(_host(GlassSurface.osdPill(child: _child)));
      await tester.pumpAndSettle();
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
    });
  });
}
