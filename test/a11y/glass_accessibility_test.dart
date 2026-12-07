import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/a11y/accessibility_channel.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';

const _name = 'test/glass-accessibility';
const _channel = MethodChannel(_name);

const _contrast = GlassAccessibility(increaseContrast: true);
const _transparency = GlassAccessibility(reduceTransparency: true);

Map<String, bool> _flags({bool transparency = false, bool contrast = false}) => {
  'reduceTransparency': transparency,
  'increaseContrast': contrast,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Future<void> fromNative(String method, Object? arguments) =>
      messenger.handlePlatformMessage(
        _name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );

  // The listener asserts on skipped states, so walk the real sequence.
  void suspendAndResume() {
    final binding = TestWidgetsFlutterBinding.instance;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
  }

  late GlassAccessibilityChannel channel;
  late GlassAccessibility seen;

  Future<void> pump(WidgetTester tester, {bool isApple = true}) async {
    channel = GlassAccessibilityChannel(channel: _channel);
    addTearDown(channel.dispose);
    await tester.pumpWidget(
      GlassAccessibilityHost(
        channel: channel,
        isApple: isApple,
        child: Builder(
          builder: (context) {
            seen = GlassAccessibilityScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
  }

  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('fromChannel parses the map and rejects anything else', () {
    expect(
      GlassAccessibility.fromChannel(_flags(transparency: true)),
      _transparency,
    );
    expect(GlassAccessibility.fromChannel(null), isNull);
    expect(GlassAccessibility.fromChannel('nope'), isNull);
  });

  testWidgets('the scope defaults to none', (tester) async {
    late GlassAccessibility outside;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          outside = GlassAccessibilityScope.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(outside, GlassAccessibility.none);
  });

  testWidgets('the initial query reply applies, then pushes follow', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(_channel, (call) async {
      return call.method == 'glassAccessibility'
          ? _flags(contrast: true)
          : null;
    });
    await pump(tester);
    expect(seen, GlassAccessibility.none);
    await tester.pump();
    expect(seen, _contrast);

    await fromNative(
      'glassAccessibilityChanged',
      _flags(transparency: true, contrast: true),
    );
    await tester.pump();
    expect(
      seen,
      const GlassAccessibility(reduceTransparency: true, increaseContrast: true),
    );
  });

  testWidgets('no reply within 2 s leaves none, and a later push applies', (
    tester,
  ) async {
    final never = Completer<void>();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      await never.future;
      return null;
    });
    await pump(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(seen, GlassAccessibility.none);

    await fromNative('glassAccessibilityChanged', _flags(transparency: true));
    await tester.pump();
    expect(seen, _transparency);
  });

  testWidgets('a push during an in-flight query wins over its reply', (
    tester,
  ) async {
    final reply = Completer<void>();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method != 'glassAccessibility') return null;
      await reply.future;
      return _flags();
    });
    await pump(tester);
    await tester.pump();

    await fromNative('glassAccessibilityChanged', _flags(transparency: true));
    await tester.pump();
    expect(seen, _transparency);

    reply.complete();
    await tester.pump();
    await tester.pump();
    expect(seen, _transparency);
  });

  testWidgets('a missing plugin yields none', (tester) async {
    messenger.setMockMethodCallHandler(_channel, (call) async {
      throw MissingPluginException();
    });
    await pump(tester);
    await tester.pump();
    await tester.pump();
    expect(seen, GlassAccessibility.none);
    expect(tester.takeException(), isNull);
  });

  testWidgets('off Apple it is none and never asks native', (tester) async {
    var asked = false;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      asked = true;
      return null;
    });
    await pump(tester, isApple: false);
    await tester.pump();
    suspendAndResume();
    await tester.pump();
    expect(asked, isFalse);
    expect(seen, GlassAccessibility.none);
  });

  testWidgets('resuming the app re-queries the flags', (tester) async {
    var answer = _flags(contrast: true);
    messenger.setMockMethodCallHandler(_channel, (call) async {
      return call.method == 'glassAccessibility' ? answer : null;
    });
    await pump(tester);
    await tester.pump();
    expect(seen, _contrast);

    answer = _flags(transparency: true);
    suspendAndResume();
    await tester.pump();
    await tester.pump();
    expect(seen, _transparency);
  });

  testWidgets('a push and a late reply after dispose raise no error', (
    tester,
  ) async {
    final reply = Completer<void>();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method != 'glassAccessibility') return null;
      await reply.future;
      return _flags(contrast: true);
    });
    await pump(tester);
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    await fromNative('glassAccessibilityChanged', _flags(transparency: true));
    reply.complete();
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
