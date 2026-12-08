import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/kit/glass_dialog.dart';
import 'package:liquid_glass_lens/src/kit/glass_modal_surface.dart';
import 'package:liquid_glass_lens/src/kit/glass_popover.dart';
import 'package:liquid_glass_lens/src/kit/glass_sheet.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

const _marker = ValueKey<String>('modal-content');

Widget _mark(BuildContext context, Widget child) =>
    KeyedSubtree(key: _marker, child: child);

const _glass = GlassTheme(modalContentBuilder: _mark);

Widget _host(
  Widget child, {
  bool liquid = true,
  GlassAccessibility access = GlassAccessibility.none,
}) => MaterialApp(
  theme: glassTestTheme(liquid: liquid, glass: _glass),
  home: GlassAccessibilityScope(
    value: access,
    child: Scaffold(body: Center(child: child)),
  ),
);

Finder _wrapped(String text) =>
    find.descendant(of: find.byKey(_marker), matching: find.text(text));

void main() {
  tearDown(() => LiquidGlassSupport.debugOverride = null);

  group('GlassModalContent', () {
    testWidgets('wraps the child while the glass is liquid', (tester) async {
      LiquidGlassSupport.debugOverride = true;
      await tester.pumpWidget(
        _host(const GlassModalContent(child: Text('body'))),
      );
      expect(_wrapped('body'), findsOneWidget);
    });

    testWidgets('leaves Frosted content alone', (tester) async {
      LiquidGlassSupport.debugOverride = true;
      await tester.pumpWidget(
        _host(const GlassModalContent(child: Text('body')), liquid: false),
      );
      expect(find.text('body'), findsOneWidget);
      expect(find.byKey(_marker), findsNothing);
    });

    testWidgets('leaves content alone without the shader', (tester) async {
      LiquidGlassSupport.debugOverride = false;
      await tester.pumpWidget(
        _host(const GlassModalContent(child: Text('body'))),
      );
      expect(find.byKey(_marker), findsNothing);
    });

    testWidgets('leaves content alone under Reduce Transparency', (
      tester,
    ) async {
      LiquidGlassSupport.debugOverride = true;
      await tester.pumpWidget(
        _host(
          const GlassModalContent(child: Text('body')),
          access: const GlassAccessibility(reduceTransparency: true),
        ),
      );
      expect(find.byKey(_marker), findsNothing);
    });

    testWidgets('without a builder the child is unchanged', (tester) async {
      LiquidGlassSupport.debugOverride = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: glassTestTheme(liquid: true),
          home: const GlassModalContent(child: Text('body')),
        ),
      );
      expect(find.text('body'), findsOneWidget);
      expect(find.byKey(_marker), findsNothing);
    });
  });

  group('the kit applies it on modal glass', () {
    setUp(() => LiquidGlassSupport.debugOverride = true);

    testWidgets('glassModalSurface', (tester) async {
      await tester.pumpWidget(
        _host(
          glassModalSurface(
            borderRadius: BorderRadius.circular(20),
            child: const Text('panel'),
          ),
        ),
      );
      expect(_wrapped('panel'), findsOneWidget);
    });

    testWidgets('the sheet', (tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassSheet<void>(
                context: context,
                origin: context,
                builder: (_) => const Text('sheet'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(_wrapped('sheet'), findsOneWidget);
    });

    testWidgets('the dialog', (tester) async {
      await tester.pumpWidget(
        _host(const GlassDialog(title: Text('title'), content: Text('dialog'))),
      );
      expect(_wrapped('dialog'), findsOneWidget);
    });

    testWidgets('the popover panel', (tester) async {
      await tester.pumpWidget(
        _host(const GlassPopoverSurface(child: Text('menu'))),
      );
      expect(_wrapped('menu'), findsOneWidget);
    });
  });
}
