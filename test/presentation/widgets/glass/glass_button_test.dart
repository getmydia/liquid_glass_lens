import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/kit/glass_button.dart';
import 'package:liquid_glass_lens/src/render/glass_interaction.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

const _key = Key('glass-button-under-test');

ThemeData _theme({required bool liquid, GlassTheme? glass}) =>
    glassTestTheme(liquid: liquid, glass: glass ?? markedGlassTheme);

Widget _host(VoidCallback? onPressed, {bool liquid = true}) => MaterialApp(
  theme: _theme(liquid: liquid),
  home: Scaffold(
    body: Center(
      child: GlassButton(
        label: 'All episodes',
        onPressed: onPressed,
        buttonKey: _key,
      ),
    ),
  ),
);

void main() {
  testWidgets('liquid GlassButton is a 34pt capsule with a 44pt target', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_host(() => taps++));
    expect(
      tester.getSize(find.byType(GlassSurface)).height,
      LiquidGeometry.buttonMedium,
    );
    expect(
      tester.getSize(find.byType(GlassButton)).height,
      greaterThanOrEqualTo(LiquidGeometry.minHitTarget),
    );
    // A tap in the margin above the glass still lands.
    final glassTop = tester.getTopLeft(find.byType(GlassSurface));
    await tester.tapAt(glassTop + const Offset(20, -4));
    expect(taps, 1);
  });

  testWidgets('a large text scale grows the glass instead of clipping', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: true),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: GlassButton(label: 'All episodes', onPressed: () {}),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(GlassSurface)).height,
      greaterThan(LiquidGeometry.buttonMedium),
    );
  });

  testWidgets('an explicit height wins on Liquid Glass', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: true),
        home: Center(
          child: GlassButton(label: 'x', onPressed: () {}, height: 50),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GlassSurface)).height, 50);
  });

  testWidgets('on Liquid Glass it is a glass capsule that taps by key', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_host(() => taps++));
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(GlassInteraction), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.text('All episodes'), findsOneWidget);
    await tester.tap(find.byKey(_key));
    expect(taps, 1);
  });

  testWidgets('on Frosted it is the OutlinedButton, keyed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(() => taps++, liquid: false));
    expect(find.byType(GlassSurface), findsNothing);
    expect(find.byType(OutlinedButton), findsOneWidget);
    await tester.tap(find.byKey(_key));
    expect(taps, 1);
    expect(tester.getSize(find.byType(OutlinedButton)).height, 40);
  });

  testWidgets('Frosted: keyboard focus draws the 2px primary side', (
    tester,
  ) async {
    await tester.pumpWidget(_host(() {}, liquid: false));
    BorderSide side() {
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(OutlinedButton),
              matching: find.byType(Material),
            )
            .first,
      );
      return (material.shape! as OutlinedBorder).side;
    }

    expect(side(), const BorderSide(color: Color(0x24FFFFFF)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(side(), const BorderSide(color: GlassTheme.defaultAccent, width: 2));
  });

  testWidgets('Frosted is a 40pt hairline button in a press-scaled emphasis', (
    tester,
  ) async {
    await tester.pumpWidget(_host(() {}, liquid: false));
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    final style = button.style!;
    expect(style.side!.resolve({}), const BorderSide(color: Color(0x24FFFFFF)));
    // Without directional input the focus builder owns no ring, so keyboard
    // focus takes the 2px accent side (glass_button_tv_test pins the TV
    // hairline).
    expect(
      style.side!.resolve({WidgetState.focused}),
      const BorderSide(color: GlassTheme.defaultAccent, width: 2),
    );
    expect(
      find.descendant(
        of: find.byKey(glassFocusMarker),
        matching: find.byKey(glassPressMarker),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the focus builder gets the control radius', (tester) async {
    BorderRadius? radius;
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(
          liquid: false,
          glass: GlassTheme(
            focusBuilder: (context, child, r, {circular = false}) {
              radius = r;
              return child;
            },
          ),
        ),
        home: Scaffold(
          body: Center(
            child: GlassButton(label: 'x', onPressed: () {}),
          ),
        ),
      ),
    );
    expect(radius, BorderRadius.circular(10));
  });

  testWidgets('Frosted keeps a 48 hit target around the 40 visual', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_host(() => taps++, liquid: false));
    expect(tester.getSize(find.byType(OutlinedButton)).height, 40);
    expect(
      tester.getSize(find.byType(GlassButton)).height,
      greaterThanOrEqualTo(48),
    );
    final top = tester.getTopLeft(find.byType(OutlinedButton));
    await tester.tapAt(top + const Offset(20, -4));
    expect(taps, 1);
  });

  testWidgets('Frosted fills a tight width', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: false),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: double.infinity,
              child: GlassButton(label: 'x', onPressed: () {}),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(OutlinedButton)).width,
      tester.getSize(find.byType(Scaffold)).width,
    );
  });

  testWidgets('Frosted: an explicit height wins', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: false),
        home: Center(
          child: GlassButton(label: 'x', onPressed: () {}, height: 52),
        ),
      ),
    );
    expect(tester.getSize(find.byType(OutlinedButton)).height, 52);
  });

  testWidgets('a null onPressed disables the glass press', (tester) async {
    await tester.pumpWidget(_host(null));
    final interaction = tester.widget<GlassInteraction>(
      find.byType(GlassInteraction),
    );
    expect(interaction.enabled, isFalse);
  });

  testWidgets('the glass path is a labelled button, enabled by onPressed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(() {}));
    expect(
      tester.getSemantics(find.bySemanticsLabel('All episodes')),
      matchesSemantics(
        label: 'All episodes',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        isFocusable: false,
      ),
    );
    await tester.pumpWidget(_host(null));
    expect(
      tester.getSemantics(find.bySemanticsLabel('All episodes')),
      matchesSemantics(
        label: 'All episodes',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('a null onPressed fades the label into the glass', (
    tester,
  ) async {
    await tester.pumpWidget(_host(() {}));
    final enabled = tester.widget<Text>(find.text('All episodes')).style!.color;
    expect(enabled, Colors.white);
    await tester.pumpWidget(_host(null));
    expect(
      tester.widget<Text>(find.text('All episodes')).style!.color,
      Colors.white.withValues(alpha: 0.4),
    );
  });

  group('prominent', () {
    const accent = Color(0xFF0A84FF);
    Widget host({required bool liquid, VoidCallback? onPressed}) => MaterialApp(
      theme: _theme(
        liquid: liquid,
        glass: const GlassTheme(accent: accent),
      ),
      home: Scaffold(
        body: Center(
          child: GlassButton(
            label: 'Remove',
            prominent: true,
            onPressed: onPressed,
          ),
        ),
      ),
    );

    testWidgets('liquid fills the capsule with the accent, labelled onAccent', (
      tester,
    ) async {
      await tester.pumpWidget(host(liquid: true, onPressed: () {}));
      final surface = tester.widget<GlassSurface>(find.byType(GlassSurface));
      expect(
        surface.fillColor,
        glassProminentFill(accent)
            .withValues(alpha: GlassTokens.prominentTintOpacity),
      );
      expect(
        tester.widget<Text>(find.text('Remove')).style!.color,
        Colors.white,
      );
    });

    test('the prominent fill frosts a colour as iOS does and keeps white', () {
      // SwiftUI's glassProminent in system blue measures (67, 147, 247).
      final blue = glassProminentFill(const Color(0xFF0A84FF));
      expect((blue.r * 255).round(), closeTo(67, 4));
      expect((blue.g * 255).round(), closeTo(147, 6));
      expect((blue.b * 255).round(), closeTo(247, 4));
      expect(glassProminentFill(Colors.white), Colors.white);
    });

    testWidgets('frosted is a FilledButton', (tester) async {
      await tester.pumpWidget(host(liquid: false, onPressed: () {}));
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
    });
  });

  testWidgets('enabled or disabled, the glass frosts with no adaptive tint', (
    tester,
  ) async {
    await tester.pumpWidget(_host(() {}));
    final enabled = tester.widget<GlassSurface>(find.byType(GlassSurface));
    expect(enabled.liquidAdaptiveMax, isNull);
    await tester.pumpWidget(_host(null));
    final disabled = tester.widget<GlassSurface>(find.byType(GlassSurface));
    expect(disabled.liquidTintOpacity, GlassTokens.controlTintOpacity);
    expect(disabled.liquidAdaptiveMax, isNull);
  });

  testWidgets('disabled, a themed foregroundDisabled wins', (tester) async {
    const grey = Color(0xFF808080);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(
          liquid: true,
          glass: const GlassTheme(foregroundDisabled: grey),
        ),
        home: const Scaffold(
          body: Center(child: GlassButton(label: 'Off', onPressed: null)),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Off')).style!.color, grey);
  });

  testWidgets('grouped passes through to the glass surface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: true),
        home: BackdropGroup(
          child: GlassButton(label: 'x', onPressed: () {}, grouped: true),
        ),
      ),
    );
    expect(
      tester.widget<GlassSurface>(find.byType(GlassSurface)).grouped,
      isTrue,
    );
  });
}
