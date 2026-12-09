import 'dart:ui' as ui;
import 'dart:ui' show SemanticsAction;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/glass_test_theme.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/kit/glass_slider.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

const _width = 300.0;

/// The kit test theme with a themed track height (the host app's 4.5), so the
/// knob's track inset reads the theme rather than the slider's fallback.
ThemeData _theme({required bool liquid}) =>
    glassTestTheme(liquid: liquid)
        .copyWith(sliderTheme: const SliderThemeData(trackHeight: 4.5));

Widget _host({
  required bool liquid,
  double value = 0.5,
  ValueChanged<double>? onChanged,
  bool reduceTransparency = false,
  bool enabled = true,
  TextDirection textDirection = TextDirection.ltr,
}) => MaterialApp(
  theme: _theme(liquid: liquid),
  home: Directionality(
    textDirection: textDirection,
    child: GlassAccessibilityScope(
      value: GlassAccessibility(reduceTransparency: reduceTransparency),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: _width,
            child: GlassSlider(
              value: value,
              onChanged: enabled ? (onChanged ?? (_) {}) : null,
            ),
          ),
        ),
      ),
    ),
  ),
);

/// The node the Material slider reports its value on: a descendant of the
/// node `getSemantics` returns for the slider's finder, which is only a
/// container.
SemanticsNode _sliderNode(WidgetTester tester) {
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    if (node.getSemanticsData().value.isNotEmpty) {
      found = node;
      return false;
    }
    node.visitChildren(visit);
    return found == null;
  }

  visit(tester.getSemantics(find.byType(Slider)));
  return found!;
}

double _knobCentreX(WidgetTester tester) =>
    tester.getCenter(find.byType(LiquidGlassFilter)).dx;

/// A zero size thumb that records where Material asks it to paint, in global
/// coordinates.
class _RecordingThumb extends SliderComponentShape {
  Offset? center;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.zero;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    this.center = parentBox.localToGlobal(center);
  }
}

void main() {
  testWidgets('frosted renders the Material slider and no glass knob', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: false));
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(LiquidGlassFilter), findsNothing);
  });

  testWidgets('liquid hides the thumb and adds one clear 37x24 lens', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true));
    final theme = tester.widget<SliderTheme>(
      find
          .ancestor(of: find.byType(Slider), matching: find.byType(SliderTheme))
          .first,
    );
    expect(theme.data.thumbShape!.getPreferredSize(true, false), Size.zero);
    final filter = tester.widget<LiquidGlassFilter>(
      find.byType(LiquidGlassFilter),
    );
    expect(filter.profile, LiquidGlassProfile.clear);
    final box = find.ancestor(
      of: find.byType(LiquidGlassFilter),
      matching: find.byType(SizedBox),
    );
    expect(
      tester.getSize(box.first),
      const Size(
        LiquidGeometry.sliderKnobWidth,
        LiquidGeometry.sliderKnobHeight,
      ),
    );
  });

  testWidgets('liquid tracks default to the accent and a faint foreground', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true));
    final slider = tester.widget<Slider>(find.byType(Slider));
    const theme = GlassTheme();
    expect(slider.activeColor, theme.resolvedAccent);
    expect(
      slider.inactiveColor,
      theme.resolvedForeground.withValues(alpha: 0.25),
    );
    await tester.pumpWidget(_host(liquid: false));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).activeColor, isNull);
  });

  testWidgets('the knob centre tracks the value across the track', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true, value: 0));
    final left = _knobCentreX(tester);
    await tester.pumpWidget(_host(liquid: true, value: 1));
    final right = _knobCentreX(tester);
    // A rounded track keeps the thumb a track radius inside each end.
    final trackHeight = tester
        .widget<SliderTheme>(find.byType(SliderTheme).last)
        .data
        .trackHeight!;
    expect(
      right - left,
      closeTo(_width - LiquidGeometry.sliderKnobWidth - trackHeight, 1),
    );
  });

  testWidgets('dragging reports changes and presses the knob', (tester) async {
    final values = <double>[];
    await tester.pumpWidget(_host(liquid: true, onChanged: values.add));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(values, isNotEmpty);
    // Held, the knob grows in layout and its lens magnifies the track.
    const rest = Size(
      LiquidGeometry.sliderKnobWidth,
      LiquidGeometry.sliderKnobHeight,
    );
    expect(
      tester.getSize(find.byType(LiquidGlassFilter)),
      rest * GlassTokens.sliderHeldScale,
    );
    expect(
      tester.widget<LiquidGlassFilter>(find.byType(LiquidGlassFilter)).zoom,
      GlassTokens.sliderHeldZoom,
    );
    // Still centred on the track.
    expect(
      tester.getCenter(find.byType(LiquidGlassFilter)).dy,
      tester.getCenter(find.byType(Slider)).dy,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(LiquidGlassFilter)), rest);
    expect(
      tester.widget<LiquidGlassFilter>(find.byType(LiquidGlassFilter)).zoom,
      1,
    );
  });

  // The lens paints only with a child. 0.3.0 and earlier handed the dragged
  // knob none, so on device it drew its shadow and nothing else.
  testWidgets('the dragged knob keeps a child for the lens to paint', (
    tester,
  ) async {
    final program = await tester.runAsync(
      () => ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag'),
    );
    LiquidGlassSupport.debugProgram = program;
    addTearDown(() => LiquidGlassSupport.debugProgram = null);
    await tester.pumpWidget(_host(liquid: true));
    // flutter test has no Impeller, so painting the lens itself throws.
    tester.takeException();
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    tester.takeException();
    expect(find.byKey(const Key('glass-slider-knob-fill')), findsNothing);
    final filter = tester.widget<LiquidGlassFilter>(
      find.byType(LiquidGlassFilter),
    );
    expect(filter.child, isNotNull);
    await gesture.up();
    await tester.pumpAndSettle();
    tester.takeException();
  });

  testWidgets('Reduce Transparency swaps the lens for an opaque knob', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true, reduceTransparency: true));
    expect(find.byType(LiquidGlassFilter), findsNothing);
    final fill = tester.widget<DecoratedBox>(
      find.byKey(const Key('glass-slider-knob-fill')),
    );
    expect(
      (fill.decoration as BoxDecoration).color,
      Colors.white.withValues(alpha: GlassTokens.knobFillOpacity),
    );
  });

  testWidgets('without a shader the lens still paints the fallback fill', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true));
    expect(find.byType(LiquidGlassFilter), findsOneWidget);
    expect(find.byKey(const Key('glass-slider-knob-fill')), findsOneWidget);
  });

  testWidgets('in rtl the knob mirrors: value 0 sits right of centre', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(liquid: true, value: 0, textDirection: TextDirection.rtl),
    );
    final centre = tester.getCenter(find.byType(GlassSlider)).dx;
    expect(_knobCentreX(tester), greaterThan(centre));
    await tester.pumpWidget(
      _host(liquid: true, value: 1, textDirection: TextDirection.rtl),
    );
    expect(_knobCentreX(tester), lessThan(centre));
  });

  testWidgets('a discrete knob sits on the thumb centre at each division', (
    tester,
  ) async {
    var value = 10.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: true),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: _width,
              child: StatefulBuilder(
                builder: (context, setState) => GlassSlider(
                  value: value,
                  min: 10,
                  max: 50,
                  divisions: 4,
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final box = tester.getTopLeft(find.byType(GlassSlider));
    final trackStart = LiquidGeometry.sliderKnobWidth / 2;
    final trackWidth = _width - LiquidGeometry.sliderKnobWidth;
    final trackHeight = tester
        .widget<SliderTheme>(find.byType(SliderTheme).last)
        .data
        .trackHeight!;
    for (var i = 0; i <= 4; i++) {
      final t = i / 4;
      // Hit testing excludes the far edge, so land a hair inside it.
      await tester.tapAt(
        Offset(box.dx + trackStart + t * trackWidth - 0.1, box.dy + 12),
      );
      await tester.pumpAndSettle();
      expect(value, 10 + 10.0 * i);
      final expected =
          box.dx +
          trackStart +
          t * (trackWidth - trackHeight) +
          trackHeight / 2;
      expect(_knobCentreX(tester), closeTo(expected, 0.5));
    }
  });

  testWidgets('keeps the knob size in an unbounded-height parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(liquid: true),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  width: _width,
                  child: GlassSlider(value: 0.5, onChanged: (_) {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(GlassSlider)).height,
      greaterThanOrEqualTo(LiquidGeometry.sliderKnobHeight),
    );
    expect(
      tester.getSize(find.byType(LiquidGlassFilter)),
      const Size(
        LiquidGeometry.sliderKnobWidth,
        LiquidGeometry.sliderKnobHeight,
      ),
    );
  });

  testWidgets('keyboard focus rings the knob', (tester) async {
    await tester.pumpWidget(_host(liquid: true));
    expect(find.byKey(const Key('glass-slider-focus-ring')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('glass-slider-focus-ring')), findsOneWidget);
  });

  testWidgets('the knob is excluded from semantics', (tester) async {
    await tester.pumpWidget(_host(liquid: true));
    expect(
      find.ancestor(
        of: find.byType(LiquidGlassFilter),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a liquid slider exposes slider semantics with its value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(liquid: true));
    expect(
      _sliderNode(tester),
      matchesSemantics(
        isSlider: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        value: '50%',
        increasedValue: '55%',
        decreasedValue: '45%',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasFocusAction: true,
        textDirection: TextDirection.ltr,
      ),
    );
    handle.dispose();
  });

  testWidgets('a disabled liquid slider has no increase or decrease actions', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(liquid: true, enabled: false));
    final data = _sliderNode(tester).getSemanticsData();
    expect(data.value, '50%');
    expect(data.hasAction(SemanticsAction.increase), isFalse);
    expect(data.hasAction(SemanticsAction.decrease), isFalse);
    handle.dispose();
  });

  for (final discrete in [false, true]) {
    testWidgets('the knob centre equals the thumb centre Material paints '
        '(${discrete ? 'discrete' : 'continuous'})', (tester) async {
      final thumb = _RecordingThumb();
      for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: _theme(liquid: true),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: _width,
                  child: GlassSlider(
                    value: discrete ? 10 + 40 * t : t,
                    min: discrete ? 10 : 0,
                    max: discrete ? 50 : 1,
                    divisions: discrete ? 4 : null,
                    onChanged: (_) {},
                    debugThumbShape: thumb,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(thumb.center, isNotNull);
        expect(
          _knobCentreX(tester),
          closeTo(thumb.center!.dx, 0.5),
          reason: 't=$t',
        );
      }
    });
  }

  testWidgets('a disabled knob is half opaque and does not grow', (
    tester,
  ) async {
    await tester.pumpWidget(_host(liquid: true, enabled: false));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(LiquidGlassFilter)),
      const Size(
        LiquidGeometry.sliderKnobWidth,
        LiquidGeometry.sliderKnobHeight,
      ),
    );
    await gesture.up();
    await tester.pumpWidget(_host(liquid: true));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1.0);
  });

  testWidgets(
    'an unbounded width does not throw or place the knob at infinity',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme(liquid: true),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  height: 48,
                  child: GlassSlider(value: 0.5, onChanged: (_) {}),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(GlassSlider)).width.isFinite, isTrue);
    },
  );
}
