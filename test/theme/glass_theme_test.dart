import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/kit/glass_badge.dart';
import 'package:liquid_glass_lens/src/kit/glass_button.dart';
import 'package:liquid_glass_lens/src/kit/glass_chip.dart';
import 'package:liquid_glass_lens/src/kit/glass_dialog.dart';
import 'package:liquid_glass_lens/src/kit/glass_icon_button.dart';
import 'package:liquid_glass_lens/src/kit/glass_popover.dart';
import 'package:liquid_glass_lens/src/kit/glass_sheet.dart';
import 'package:liquid_glass_lens/src/kit/glass_slider.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

void main() {
  testWidgets('GlassTheme.of under a bare MaterialApp is the defaults', (
    tester,
  ) async {
    late GlassTheme theme;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            theme = GlassTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(theme, const GlassTheme());
    expect(theme.resolvedForeground, GlassTheme.defaultForeground);
    expect(theme.resolvedAccent, GlassTheme.defaultAccent);
    expect(theme.resolvedBackground, GlassTheme.defaultBackground);
    expect(theme.directionalInput, isFalse);
  });

  test('the defaults are the Mydia 3c5740959 values', () {
    const t = GlassTheme();
    expect(t.resolvedForeground, const Color(0xFFF0EFED));
    expect(t.resolvedForegroundSecondary, const Color(0xFF9A9894));
    expect(t.resolvedForegroundDisabled, const Color(0xFF7A7975));
    expect(t.resolvedAccent, const Color(0xFFE9A23B));
    expect(t.resolvedBackground, const Color(0xFF0C0B0A));
    expect(t.resolvedSurface, const Color(0xFF151413));
    expect(t.resolvedSurfaceVariant, const Color(0xFF1F1E1D));
    expect(t.resolvedSurfaceHigh, const Color(0xFF1B1A19));
    expect(t.resolvedBorder, const Color(0xFF2F2E2D));
    expect(t.resolvedHairline, const Color(0x24FFFFFF));
    expect(t.resolvedHairlineSubtle, const Color(0x14FFFFFF));
    expect(t.resolvedError, const Color(0xFFF04D4D));
    expect(t.resolvedControlRadius, 10);
    expect(t.resolvedModalRadius, 20);
    expect(t.resolvedButtonHeight, 40);
    expect(t.resolvedProminentButtonHeight, 44);
    expect(t.resolvedFontFamily, 'Outfit');
  });

  testWidgets('the default ambient tint is the background and surface', (
    tester,
  ) async {
    late GlassTintColors tint;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            tint = GlassTheme.of(context).ambientTint(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      tint,
      const GlassTintColors(
        ground: GlassTheme.defaultBackground,
        surface: GlassTheme.defaultSurface,
      ),
    );
  });

  final styles = <String, List<ThemeExtension<dynamic>>>{
    'GlassStyle(liquid: true)': const [GlassStyle(liquid: true)],
    'GlassStyle(liquid: false)': const [GlassStyle(liquid: false)],
    'no GlassStyle': const [],
  };
  styles.forEach((name, extensions) {
    testWidgets('every kit widget pumps and taps with no GlassTheme and no '
        'accessibility host, $name', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: extensions),
          home: Scaffold(
            body: Builder(
              builder: (context) => ListView(
                children: [
                  GlassButton(label: 'Button', onPressed: () => taps++),
                  GlassIconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => taps++,
                  ),
                  GlassChip(
                    label: const Text('Chip'),
                    selected: false,
                    onSelected: (_) => taps++,
                  ),
                  const GlassBadge(
                    padding: EdgeInsets.all(4),
                    fallbackDecoration: BoxDecoration(),
                    child: Text('Badge'),
                  ),
                  SizedBox(
                    height: 40,
                    child: GlassSlider(value: 0.5, onChanged: (_) {}),
                  ),
                  const GlassPopoverSurface(child: Text('Popover')),
                  SizedBox(
                    height: 260,
                    child: GlassDialog(
                      title: const Text('Dialog'),
                      actions: [
                        TextButton(
                          onPressed: () => taps++,
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => showGlassSheet<void>(
                      context: context,
                      builder: (_) => const Text('Sheet'),
                    ),
                    child: const Text('Open sheet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Button'));
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.text('Chip'));
      await tester.tap(find.text('OK'));
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
      expect(taps, 4);
      expect(tester.takeException(), isNull);
    });
  });

  test('lerp interpolates colours, and lerp(null) returns this', () {
    const a = GlassTheme(accent: _red);
    const b = GlassTheme(accent: _blue);
    expect(a.lerp(b, 0.5).resolvedAccent, Color.lerp(_red, _blue, 0.5));
    expect(identical(a.lerp(null, 0.5), a), isTrue);
  });

  testWidgets('a custom focusBuilder wraps GlassButton', (tester) async {
    Widget focus(
      BuildContext context,
      Widget child,
      BorderRadius radius, {
      bool circular = false,
    }) => KeyedSubtree(key: const ValueKey('focus'), child: child);
    for (final liquid in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              GlassStyle(liquid: liquid),
              GlassTheme(focusBuilder: focus),
            ],
          ),
          home: Scaffold(
            body: Center(
              child: GlassButton(label: 'Go', onPressed: () {}),
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(GlassButton),
          matching: find.byKey(const ValueKey('focus')),
        ),
        findsOneWidget,
        reason: 'liquid: $liquid',
      );
    }
  });
}
