import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    LiquidGlassSupport.debugOverride = null;
    LiquidGlassSupport.debugReset();
  });

  test('not available before initialize', () {
    expect(LiquidGlassSupport.available, isFalse);
    expect(LiquidGlassSupport.program, isNull);
  });

  test(
    'initialize without shader filter support falls back, never throws',
    () async {
      // flutter test runs without Impeller, so shader filters are unsupported.
      await LiquidGlassSupport.initialize();
      expect(LiquidGlassSupport.available, isFalse);
    },
  );

  test('debugOverride forces availability', () {
    LiquidGlassSupport.debugOverride = true;
    expect(LiquidGlassSupport.available, isTrue);
  });

  test('the shader is loaded from the package asset key', () {
    expect(
      LiquidGlassSupport.assetKey,
      'packages/liquid_glass_lens/shaders/liquid_glass.frag',
    );
  });

  testWidgets('a shader that fails to load leaves surfaces frosted', (
    tester,
  ) async {
    LiquidGlassSupport.debugShaderFiltersSupported = true;
    LiquidGlassSupport.debugLoader = (_) => throw StateError('no shader');
    await LiquidGlassSupport.initialize();
    expect(LiquidGlassSupport.available, isFalse);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: const <ThemeExtension<dynamic>>[GlassStyle(liquid: true)],
        ),
        home: const GlassAccessibilityScope(
          value: GlassAccessibility.none,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 120,
                height: 48,
                child: GlassSurface(
                  blurSigma: 10,
                  tint: GlassTint.surface,
                  liquidTintOpacity: 0.3,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(BackdropFilter), findsWidgets);
    expect(find.byType(LiquidGlassFilter), findsNothing);
  });
}
