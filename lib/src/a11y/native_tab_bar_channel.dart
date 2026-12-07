import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';

/// What the native bar tells Flutter. Trimmed from Mydia's
/// `native_tab_bar_channel.dart` to the glass accessibility push.
sealed class NativeTabBarEvent {
  const NativeTabBarEvent();
}

/// iOS and macOS: Reduce Transparency or Increase Contrast changed.
final class NativeGlassAccessibilityChanged extends NativeTabBarEvent {
  const NativeGlassAccessibilityChanged(this.value);
  final GlassAccessibility value;
}

/// The Dart end of `mydia/native-tab-bar`, trimmed to what
/// `GlassAccessibilityNotifier` uses.
class NativeTabBarChannel {
  NativeTabBarChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('mydia/native-tab-bar') {
    _channel.setMethodCallHandler(_onCall);
  }

  final MethodChannel _channel;
  final _events = StreamController<NativeTabBarEvent>.broadcast();

  Stream<NativeTabBarEvent> get events => _events.stream;

  /// iOS and macOS: the accessibility flags the glass follows, or null when
  /// native cannot answer.
  Future<GlassAccessibility?> queryGlassAccessibility() async {
    try {
      final answer = await _channel.invokeMethod<Object?>('glassAccessibility');
      return GlassAccessibility.fromChannel(answer);
    } on MissingPluginException catch (e) {
      debugPrint('[NativeTabBar] glassAccessibility: plugin missing: $e');
    } on PlatformException catch (e) {
      debugPrint('[NativeTabBar] glassAccessibility failed: $e');
    }
    return null;
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_events.close());
  }

  Future<Object?> _onCall(MethodCall call) async {
    final arguments = call.arguments;
    final NativeTabBarEvent? event = switch (call.method) {
      'glassAccessibilityChanged' => switch (GlassAccessibility.fromChannel(
        arguments,
      )) {
        final value? => NativeGlassAccessibilityChanged(value),
        null => null,
      },
      _ => null,
    };
    if (event == null) {
      debugPrint('[NativeTabBar] ignored ${call.method}($arguments)');
    } else if (!_events.isClosed) {
      _events.add(event);
    }
    return null;
  }
}

/// The one channel the shell's bar and the cast accessory share.
final nativeTabBarChannelProvider = Provider<NativeTabBarChannel>((ref) {
  final channel = NativeTabBarChannel();
  ref.onDispose(channel.dispose);
  return channel;
});
