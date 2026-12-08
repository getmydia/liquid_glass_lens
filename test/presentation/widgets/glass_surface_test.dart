import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/kit/glass_modal_surface.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

BackdropFilter _backdropOf(WidgetTester tester) {
  return tester.widget<BackdropFilter>(find.byType(BackdropFilter));
}

/// Extracts the blur sigma from a [BackdropFilter]'s image filter by matching
/// against a freshly built blur filter (ImageFilter equality is value-based).
bool _hasBlurSigma(BackdropFilter f, double sigma) {
  return f.filter == ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
}

DecoratedBox _decoratedBoxOf(WidgetTester tester) {
  return tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(BackdropFilter),
      matching: find.byType(DecoratedBox),
    ),
  );
}

void main() {
  group('GlassSurface ground tint', () {
    testWidgets('fills with the theme background at the chrome opacity', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.ground,
            child: SizedBox(width: 50, height: 50),
          ),
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(_hasBlurSigma(_backdropOf(tester), 10), isTrue);

      final decoration = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        decoration.color,
        GlassTheme.defaultBackground.withValues(alpha: 0.8),
      );
    });

    testWidgets('honors an explicit opacity override (0.85)', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.ground,
            tintOpacity: 0.85,
            child: SizedBox(),
          ),
        ),
      );
      final decoration = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        decoration.color,
        GlassTheme.defaultBackground.withValues(alpha: 0.85),
      );
    });
  });

  group('kit modal surface', () {
    testWidgets('renders border + radius 20 + sigma 8 fill at 0.6', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          glassModalSurface(
            borderRadius: BorderRadius.circular(20),
            child: const SizedBox(),
          ),
        ),
      );

      expect(_hasBlurSigma(_backdropOf(tester), 8), isTrue);

      final decoration = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        decoration.color,
        GlassTheme.defaultSurface.withValues(alpha: 0.6),
      );
      expect(decoration.border, isNotNull);
      expect(decoration.borderRadius, BorderRadius.circular(20));
    });
  });

  group('GlassSurface.faux (R8)', () {
    testWidgets('renders no BackdropFilter while painting fill + rim', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          GlassSurface.faux(
            fillColor: GlassTheme.defaultSurface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(width: 50, height: 50),
          ),
        ),
      );

      // The whole point of faux-glass: zero live blur passes.
      expect(find.byType(BackdropFilter), findsNothing);

      final decorated = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(ClipRRect),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = decorated.decoration as BoxDecoration;
      expect(
        decoration.color,
        GlassTheme.defaultSurface.withValues(alpha: 0.5),
      );
      // Rim is applied by default.
      expect(decoration.border, isNotNull);
    });

    testWidgets('still wraps in a RepaintBoundary', (tester) async {
      await tester.pumpWidget(
        _host(const GlassSurface.faux(child: SizedBox())),
      );
      expect(
        find.ancestor(
          of: find.byType(ClipRRect),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
    });

    testWidgets('showRim: false drops the rim border', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface.faux(
            showRim: false,
            gradient: LinearGradient(
              colors: [Colors.black, Colors.transparent],
            ),
            child: SizedBox(),
          ),
        ),
      );
      final decorated = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(ClipRRect),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = decorated.decoration as BoxDecoration;
      expect(decoration.border, isNull);
      expect(decoration.gradient, isA<LinearGradient>());
    });

    testWidgets('a faux surface and a real-blur surface co-render; only the '
        'real one adds a blur pass', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassSurface(blurSigma: 10, child: Text('real')),
              GlassSurface.faux(child: Text('faux')),
            ],
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('real'), findsOneWidget);
      expect(find.text('faux'), findsOneWidget);
    });
  });

  group('grouped rendering', () {
    testWidgets('a BackdropGroup wrapping two grouped surfaces builds and '
        'both render', (tester) async {
      await tester.pumpWidget(
        _host(
          BackdropGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlassSurface(
                  blurSigma: GlassTokens.chromeBlurSigma,
                  grouped: true,
                  child: Text('one'),
                ),
                GlassSurface.control(
                  borderRadius: BorderRadius.circular(12),
                  grouped: true,
                  child: const Text('two'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(BackdropGroup), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNWidgets(2));
      expect(find.text('one'), findsOneWidget);
      expect(find.text('two'), findsOneWidget);
    });
  });

  group('child rendering', () {
    testWidgets('renders its child in every preset', (tester) async {
      for (final surface in [
        const GlassSurface(
          blurSigma: GlassTokens.chromeBlurSigma,
          child: Text('plain'),
        ),
        glassModalSurface(
          borderRadius: BorderRadius.circular(20),
          child: const Text('modal'),
        ),
        GlassSurface.control(
          borderRadius: BorderRadius.circular(12),
          child: const Text('control'),
        ),
      ]) {
        await tester.pumpWidget(_host(surface));
        await tester.pump();
      }
      // Last pump is the control.
      expect(find.text('control'), findsOneWidget);
    });

    testWidgets('wraps the blur region in a RepaintBoundary', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            child: SizedBox(),
          ),
        ),
      );
      expect(
        find.ancestor(
          of: find.byType(BackdropFilter),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
    });
  });

  group('tinted fills', () {
    const warm = GlassTintColors(
      ground: Color(0xFF2E1A12),
      surface: Color(0xFF3A2218),
    );

    Widget tinted(Widget child) => MaterialApp(
      theme: ThemeData(extensions: [GlassTheme(ambientTintOf: (_) => warm)]),
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('a ground-tinted surface fills with the tinted ground', (
      tester,
    ) async {
      await tester.pumpWidget(
        tinted(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.ground,
            child: SizedBox(width: 50, height: 50),
          ),
        ),
      );
      final box = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        box.color,
        warm.ground.withValues(alpha: GlassTokens.chromeFillOpacity),
      );
    });

    testWidgets('a surface-tinted surface fills with the tinted surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        tinted(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            tint: GlassTint.surface,
            child: SizedBox(width: 50, height: 50),
          ),
        ),
      );
      final box = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        box.color,
        warm.surface.withValues(alpha: GlassTokens.chromeFillOpacity),
      );
    });

    testWidgets('the kit modal fills with the tinted surface', (tester) async {
      await tester.pumpWidget(
        tinted(
          glassModalSurface(
            borderRadius: BorderRadius.circular(20),
            child: const SizedBox(width: 50, height: 50),
          ),
        ),
      );
      final box = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        box.color,
        warm.surface.withValues(alpha: GlassTokens.modalFillOpacity),
      );
    });
  });

  group('borderAlpha', () {
    testWidgets('draws a one-pixel theme border at that alpha', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            borderAlpha: 0.5,
            child: SizedBox(width: 50, height: 50),
          ),
        ),
      );
      final box = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(
        box.border,
        Border.all(color: GlassTheme.defaultBorder.withValues(alpha: 0.5)),
      );
    });

    testWidgets('an explicit border wins over borderAlpha', (tester) async {
      final explicit = Border.all(color: const Color(0xFFFF0000));
      await tester.pumpWidget(
        _host(
          GlassSurface(
            blurSigma: GlassTokens.chromeBlurSigma,
            border: explicit,
            borderAlpha: 0.5,
            child: const SizedBox(width: 50, height: 50),
          ),
        ),
      );
      final box = _decoratedBoxOf(tester).decoration as BoxDecoration;
      expect(box.border, explicit);
    });
  });
}
