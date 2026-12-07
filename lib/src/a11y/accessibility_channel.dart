import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';

/// The Dart end of the plugin's `liquid_glass_lens/accessibility` channel:
/// one query for the current flags and a stream of native pushes.
class GlassAccessibilityChannel {
  GlassAccessibilityChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    _channel.setMethodCallHandler(_onCall);
  }

  static const channelName = 'liquid_glass_lens/accessibility';

  final MethodChannel _channel;
  final _changes = StreamController<GlassAccessibility>.broadcast();

  /// Reduce Transparency or Increase Contrast changed natively.
  Stream<GlassAccessibility> get changes => _changes.stream;

  /// The flags native reports now, or null when native cannot answer.
  Future<GlassAccessibility?> query() async {
    try {
      final answer = await _channel.invokeMethod<Object?>('glassAccessibility');
      return GlassAccessibility.fromChannel(answer);
    } on MissingPluginException catch (e) {
      debugPrint('[LiquidGlassLens] glassAccessibility: plugin missing: $e');
    } on PlatformException catch (e) {
      debugPrint('[LiquidGlassLens] glassAccessibility failed: $e');
    }
    return null;
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_changes.close());
  }

  Future<Object?> _onCall(MethodCall call) async {
    if (call.method == 'glassAccessibilityChanged') {
      final value = GlassAccessibility.fromChannel(call.arguments);
      if (value != null && !_changes.isClosed) _changes.add(value);
    }
    return null;
  }
}
