import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

/// The same tree as `example/lib/main.dart`, built from the barrel alone.
void main() {
  testWidgets('the public API composes the example tree', (tester) async {
    var selected = true;
    var slider = 0.4;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: const [GlassTheme(), GlassStyle(liquid: true)],
        ),
        builder: (context, child) => GlassAccessibilityHost(child: child!),
        home: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B2A49), Color(0xFF8E4585)],
              ),
            ),
            child: Center(
              child: StatefulBuilder(
                builder: (context, setState) => GlassSurface.control(
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GlassButton(label: 'Press', onPressed: () {}),
                        GlassChip(
                          label: const Text('Chip'),
                          selected: selected,
                          onSelected: (v) => setState(() => selected = v),
                        ),
                        SizedBox(
                          width: 240,
                          child: GlassSlider(
                            value: slider,
                            onChanged: (v) => setState(() => slider = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(GlassButton), findsOneWidget);
    expect(find.byType(GlassChip), findsOneWidget);
    expect(find.byType(GlassSlider), findsOneWidget);
    expect(find.byType(GlassSurface), findsWidgets);
  });
}
