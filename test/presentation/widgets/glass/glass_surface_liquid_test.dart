import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/kit/glass_modal_surface.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

Widget _host(
  Widget child, {
  GlassAccessibility access = GlassAccessibility.none,
  bool liquid = true,
}) => MaterialApp(
  theme: glassTestTheme(liquid: liquid),
  home: GlassAccessibilityScope(
    value: access,
    child: Scaffold(
      body: Center(child: SizedBox(width: 120, height: 48, child: child)),
    ),
  ),
);

const _box = SizedBox.expand();

/// The kit's modal glass (popover, sheet, dialog) at the host app's modal radius.
GlassSurface _modal() =>
    glassModalSurface(borderRadius: BorderRadius.circular(20), child: _box);

/// A plain tinted surface that takes Liquid Glass with an adaptive tint: the
/// vehicle for the generic recipe tests.
const _tinted = GlassSurface(
  blurSigma: GlassTokens.chromeBlurSigma,
  tint: GlassTint.surface,
  liquidTintOpacity: GlassTokens.chromeTintOpacity,
  liquidAdaptiveMax: GlassTokens.chromeAdaptiveMax,
  child: _box,
);

/// A toolbar surface: the ground tint as Apple's scroll edge on Liquid Glass
/// (the host app's `GlassSurface.appBar`).
const _scrollEdge = GlassSurface(
  blurSigma: GlassTokens.chromeBlurSigma,
  tint: GlassTint.ground,
  liquidTintOpacity: GlassTokens.chromeTintOpacity,
  liquidScrollEdge: true,
  child: _box,
);

void main() {
  tearDown(() {
    LiquidGlassSupport.debugOverride = null;
  });

  final liquidVariants = <String, Widget>{
    'tinted': _tinted,
    'modal': _modal(),
    'control': GlassSurface.control(
      borderRadius: BorderRadius.circular(24),
      child: _box,
    ),
  };

  final neverLiquid = <String, Widget>{
    'faux': const GlassSurface.faux(child: _box),
  };

  group('when Liquid Glass is available', () {
    setUp(() => LiquidGlassSupport.debugOverride = true);

    liquidVariants.forEach((name, surface) {
      testWidgets('$name takes the Liquid Glass recipe', (tester) async {
        await tester.pumpWidget(_host(surface));
        expect(find.byType(LiquidGlassFilter), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
      });
    });

    testWidgets('a scroll edge surface takes the scroll edge band', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_scrollEdge));
      expect(find.byType(LiquidGlassFilter), findsNothing);
      final backdrop = tester.widget<BackdropFilter>(
        find.byType(BackdropFilter),
      );
      expect(
        backdrop.filter,
        ImageFilter.blur(
          sigmaX: GlassTokens.scrollEdgeBlurSigma,
          sigmaY: GlassTokens.scrollEdgeBlurSigma,
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(BackdropFilter),
          matching: find.byType(DecoratedBox),
        ),
      );
      final gradient =
          (box.decoration as BoxDecoration).gradient! as LinearGradient;
      expect(
        gradient.colors.first.a,
        closeTo(GlassTokens.scrollEdgeTopOpacity, 0.002),
      );
      expect(
        gradient.colors.last.a,
        closeTo(GlassTokens.scrollEdgeBottomOpacity, 0.002),
      );
    });

    LiquidGlassFilter filterOf(WidgetTester tester) =>
        tester.widget<LiquidGlassFilter>(find.byType(LiquidGlassFilter));

    testWidgets('modal is a panel; control is a lens', (tester) async {
      await tester.pumpWidget(_host(_modal()));
      expect(filterOf(tester).profile, same(LiquidGlassProfile.panel));

      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            child: _box,
          ),
        ),
      );
      expect(filterOf(tester).profile, same(LiquidGlassProfile.lens));
    });

    testWidgets('modal and control frost instead of adapting', (tester) async {
      await tester.pumpWidget(_host(_modal()));
      var f = filterOf(tester);
      expect(f.tint.a, closeTo(GlassTokens.modalTintOpacity, 0.002));
      expect(f.adaptiveTintMax, isNull);
      expect(f.profile, same(LiquidGlassProfile.panel));

      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            child: _box,
          ),
        ),
      );
      f = filterOf(tester);
      expect(f.tint.a, closeTo(GlassTokens.controlTintOpacity, 0.002));
      expect(f.adaptiveTintMax, isNull);
      expect(f.profile, same(LiquidGlassProfile.lens));
    });

    testWidgets('prominent white control never adapts', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            prominentColor: Colors.white,
            child: _box,
          ),
        ),
      );
      expect(filterOf(tester).adaptiveTintMax, isNull);
    });

    // The outermost DecoratedBox inside the GlassSurface is its shadow
    // wrapper, so a host widget's shadow cannot satisfy the check.
    List<BoxShadow>? outerShadow(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).boxShadow;
    }

    testWidgets('a control casts the lens shadow', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            child: _box,
          ),
        ),
      );
      // The lens shadow is painted outside the glass only, so the glass
      // does not frost it: a painter with the shape clipped out, not a
      // DecoratedBox under the glass.
      final paint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint &&
                    w.painter.runtimeType.toString() == '_OutsideShadowPainter',
              ),
            )
            .first,
      );
      expect(
        (paint.painter as dynamic).shadows,
        LiquidGlassProfile.lens.shadow,
      );
      expect(LiquidGlassProfile.lens.shadowUnderGlass, isFalse);
    });

    testWidgets('a modal casts the panel shadow', (tester) async {
      await tester.pumpWidget(_host(_modal()));
      expect(outerShadow(tester), LiquidGlassProfile.panel.shadow);
    });

    testWidgets('explicit shadows win over the profile shadow', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.surface,
            liquidTintOpacity: GlassTokens.chromeTintOpacity,
            shadows: [BoxShadow(blurRadius: 3)],
            child: _box,
          ),
        ),
      );
      expect(outerShadow(tester), const [BoxShadow(blurRadius: 3)]);
    });

    testWidgets('Increase Contrast boosts the adaptive max too', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _tinted,
          access: const GlassAccessibility(increaseContrast: true),
        ),
      );
      expect(
        filterOf(tester).adaptiveTintMax,
        closeTo(
          (GlassTokens.chromeAdaptiveMax + GlassTokens.highContrastTintBoost)
              .clamp(0.0, 1.0),
          0.002,
        ),
      );
    });

    testWidgets('Reduce Transparency on a scroll edge surface is solid', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _scrollEdge,
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(LiquidGlassFilter), findsNothing);
    });

    neverLiquid.forEach((name, surface) {
      testWidgets('$name never takes the Liquid Glass recipe', (tester) async {
        await tester.pumpWidget(_host(surface));
        expect(find.byType(LiquidGlassFilter), findsNothing);
      });
    });

    testWidgets('the tint carries the liquid opacity, not the frosted one', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.surface,
            tintOpacity: 0.9,
            liquidTintOpacity: GlassTokens.chromeTintOpacity,
            child: _box,
          ),
        ),
      );
      final filter = tester.widget<LiquidGlassFilter>(
        find.byType(LiquidGlassFilter),
      );
      expect(filter.tint.a, closeTo(GlassTokens.chromeTintOpacity, 0.002));
    });

    testWidgets('prominent control is tinted its colour', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            prominentColor: Colors.white,
            child: _box,
          ),
        ),
      );
      final filter = tester.widget<LiquidGlassFilter>(
        find.byType(LiquidGlassFilter),
      );
      expect(
        filter.tint,
        Colors.white.withValues(alpha: GlassTokens.prominentTintOpacity),
      );
    });

    testWidgets('Reduce Transparency keeps the control lift', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            child: _box,
          ),
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      expect(find.byType(LiquidGlassFilter), findsNothing);
      expect(outerShadow(tester), LiquidGlassProfile.lens.shadow);
    });

    testWidgets('Reduce Transparency gives a solid fill, no backdrop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _tinted,
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      expect(find.byType(LiquidGlassFilter), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      // The shadow wrapper is outermost; the solid fill is the last box.
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      final color = (box.decoration as BoxDecoration).color;
      expect(color?.a, 1.0);
    });

    testWidgets('Reduce Transparency keeps the modal theme border', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _modal(),
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      // The shadow wrapper is outermost; the solid fill is the last box.
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      expect((box.decoration as BoxDecoration).border, isNotNull);
    });

    testWidgets('Increase Contrast raises the tint and draws a rim', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _tinted,
          access: const GlassAccessibility(increaseContrast: true),
        ),
      );
      final filter = tester.widget<LiquidGlassFilter>(
        find.byType(LiquidGlassFilter),
      );
      expect(
        filter.tint.a,
        closeTo(
          GlassTokens.chromeTintOpacity + GlassTokens.highContrastTintBoost,
          0.002,
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(LiquidGlassFilter),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).border, isNotNull);
    });
  });

  group('the Frosted setting on a device where the shader works', () {
    setUp(() => LiquidGlassSupport.debugOverride = true);

    liquidVariants.forEach((name, surface) {
      testWidgets('$name stays frosted', (tester) async {
        await tester.pumpWidget(_host(surface, liquid: false));
        expect(find.byType(LiquidGlassFilter), findsNothing);
        expect(find.byType(BackdropFilter), findsOneWidget);
      });
    });

    testWidgets('Reduce Transparency on the frosted style casts no shadow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _modal(),
          access: const GlassAccessibility(reduceTransparency: true),
          liquid: false,
        ),
      );
      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(GlassSurface),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        boxes.where(
          (b) => ((b.decoration as BoxDecoration).boxShadow ?? const [])
              .isNotEmpty,
        ),
        isEmpty,
      );
    });

    testWidgets('the Liquid Glass setting takes the shader', (tester) async {
      await tester.pumpWidget(_host(_tinted, liquid: true));
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
    });
  });

  group('when Liquid Glass is not available', () {
    testWidgets('a liquid-styled control still casts the lens shadow', (
      tester,
    ) async {
      LiquidGlassSupport.debugOverride = false;
      await tester.pumpWidget(
        _host(
          GlassSurface.control(
            borderRadius: BorderRadius.circular(24),
            child: _box,
          ),
        ),
      );
      expect(find.byType(LiquidGlassFilter), findsNothing);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassSurface),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).boxShadow,
        LiquidGlassProfile.lens.shadow,
      );
    });

    testWidgets('a scroll edge surface keeps its frosted recipe', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_scrollEdge));
      expect(find.byType(LiquidGlassFilter), findsNothing);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    liquidVariants.forEach((name, surface) {
      testWidgets('$name keeps its frosted recipe', (tester) async {
        await tester.pumpWidget(_host(surface));
        expect(find.byType(LiquidGlassFilter), findsNothing);
        expect(find.byType(BackdropFilter), findsOneWidget);
      });
    });

    testWidgets('Reduce Transparency still applies on Apple', (tester) async {
      await tester.pumpWidget(
        _host(
          _tinted,
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });
}
