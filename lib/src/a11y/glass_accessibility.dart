import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:liquid_glass_lens/src/a11y/accessibility_channel.dart';

/// The two system settings the glass follows. Flutter exposes neither
/// Reduce Transparency nor (on macOS) Increase Contrast, so native reports
/// them over `liquid_glass_lens/accessibility`.
@immutable
class GlassAccessibility {
  const GlassAccessibility({
    this.reduceTransparency = false,
    this.increaseContrast = false,
  });

  static const none = GlassAccessibility();

  final bool reduceTransparency;
  final bool increaseContrast;

  static GlassAccessibility? fromChannel(Object? value) => switch (value) {
    {
      'reduceTransparency': final bool reduceTransparency,
      'increaseContrast': final bool increaseContrast,
    } =>
      GlassAccessibility(
        reduceTransparency: reduceTransparency,
        increaseContrast: increaseContrast,
      ),
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is GlassAccessibility &&
      other.reduceTransparency == reduceTransparency &&
      other.increaseContrast == increaseContrast;

  @override
  int get hashCode => Object.hash(reduceTransparency, increaseContrast);

  @override
  String toString() =>
      'GlassAccessibility(reduceTransparency: '
      '$reduceTransparency, increaseContrast: $increaseContrast)';
}

/// Carries [GlassAccessibility] to `GlassSurface`.
class GlassAccessibilityScope extends InheritedWidget {
  const GlassAccessibilityScope({
    super.key,
    required this.value,
    required super.child,
  });

  final GlassAccessibility value;

  static GlassAccessibility of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<GlassAccessibilityScope>()
          ?.value ??
      GlassAccessibility.none;

  @override
  bool updateShouldNotify(GlassAccessibilityScope oldWidget) =>
      oldWidget.value != value;
}

/// Mount once above the glass, e.g. in `MaterialApp.builder`. Queries the
/// flags once, follows native pushes, and re-queries on app resume because
/// iOS does not replay notifications missed while suspended.
///
/// Mount it once, near the app root. A changed [channel] after mount is
/// ignored, and two hosts on the default channel would replace each other's
/// method-call handler.
class GlassAccessibilityHost extends StatefulWidget {
  const GlassAccessibilityHost({
    super.key,
    required this.child,
    @visibleForTesting this.channel,
    @visibleForTesting this.isApple,
  });

  final Widget child;

  /// The channel to use; by default the host owns one on the plugin channel.
  @visibleForTesting
  final GlassAccessibilityChannel? channel;

  /// Forces the platform check in tests.
  final bool? isApple;

  @override
  State<GlassAccessibilityHost> createState() => _GlassAccessibilityHostState();
}

class _GlassAccessibilityHostState extends State<GlassAccessibilityHost> {
  GlassAccessibility _value = GlassAccessibility.none;

  /// Counts applied native pushes so a late query reply can tell it was
  /// overtaken.
  int _pushes = 0;

  GlassAccessibilityChannel? _channel;
  bool _ownsChannel = false;
  StreamSubscription<GlassAccessibility>? _sub;
  AppLifecycleListener? _lifecycle;

  bool get _isApple =>
      widget.isApple ??
      (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS));

  @override
  void initState() {
    super.initState();
    if (!_isApple) return;
    _ownsChannel = widget.channel == null;
    final channel = _channel = widget.channel ?? GlassAccessibilityChannel();
    _sub = channel.changes.listen((value) {
      if (!mounted) return;
      _pushes++;
      setState(() => _value = value);
    });
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refresh()));
    unawaited(_refresh());
  }

  /// Bounded: no answer in 2 seconds keeps the current value, and a later
  /// push still applies.
  Future<void> _refresh() async {
    final channel = _channel;
    if (channel == null) return;
    final pushesBefore = _pushes;
    final value = await channel.query().timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    // A push that arrived while the query was in flight is newer than this
    // reply, so the reply must not overwrite it with stale values.
    if (value != null && mounted && _pushes == pushesBefore) {
      setState(() => _value = value);
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _lifecycle?.dispose();
    if (_ownsChannel) _channel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      GlassAccessibilityScope(value: _value, child: widget.child);
}
