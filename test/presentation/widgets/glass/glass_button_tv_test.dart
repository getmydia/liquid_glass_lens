// With directional input (a television) a focused Frosted GlassButton keeps
// its hairline: the theme's focus builder draws the focus ring outside it,
// so a focus side would be a second ring inside the first.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/src/kit/glass_button.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

import '../../../test_utils/glass_test_theme.dart';

void main() {
  testWidgets('a focused Frosted GlassButton keeps the hairline', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: glassTestTheme(
          liquid: false,
          glass: const GlassTheme(directionalInput: true),
        ),
        home: Scaffold(
          body: Center(
            child: GlassButton(label: 'All episodes', onPressed: () {}),
          ),
        ),
      ),
    );

    final style = tester
        .widget<OutlinedButton>(find.byType(OutlinedButton))
        .style!;
    const hairline = BorderSide(color: Color(0x24FFFFFF));
    expect(style.side!.resolve({}), hairline);
    expect(style.side!.resolve({WidgetState.focused}), hairline);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(OutlinedButton),
            matching: find.byType(Material),
          )
          .first,
    );
    expect((material.shape! as OutlinedBorder).side, hairline);
  });
}
