import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/kit/glass_dialog.dart';
import 'package:liquid_glass_lens/src/kit/glass_popover.dart';
import 'package:liquid_glass_lens/src/kit/glass_sheet.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

Widget _host(Widget child, {required bool liquid}) => MaterialApp(
  theme: glassTestTheme(liquid: liquid),
  home: Scaffold(body: Center(child: child)),
);

BorderRadius _radiusOf(WidgetTester tester) =>
    tester.widget<GlassSurface>(find.byType(GlassSurface)).borderRadius;

void main() {
  testWidgets('Liquid Glass: a dialog takes the kit alert radius', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const GlassDialog(title: Text('Remove account?')), liquid: true),
    );
    expect(_radiusOf(tester), BorderRadius.circular(34));
    expect(LiquidGeometry.dialogRadius, 34);
  });

  testWidgets('Liquid Glass: a popover takes the kit menu radius', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const GlassPopoverSurface(child: Text('Rows')), liquid: true),
    );
    expect(_radiusOf(tester), BorderRadius.circular(32));
  });

  testWidgets('Liquid Glass: popover menu rows are 48 points', (tester) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 200,
          child: GlassPopoverSurface(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [ListTile(title: Text('Original'))],
            ),
          ),
        ),
        liquid: true,
      ),
    );
    expect(tester.getSize(find.byType(ListTile)).height, 48);
  });

  testWidgets('Frosted: the popover keeps its 12 point Material card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const GlassPopoverSurface(child: Text('Rows')), liquid: false),
    );
    expect(find.byType(GlassSurface), findsNothing);
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(GlassPopoverSurface),
        matching: find.byType(Material),
      ),
    );
    expect(material.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('Liquid Glass: a sheet rounds its top corners to 34', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: glassTestTheme(liquid: true),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassSheet<void>(
                context: context,
                builder: (_) => const Text('Sheet body'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      _radiusOf(tester),
      const BorderRadius.vertical(top: Radius.circular(34)),
    );
  });
}
