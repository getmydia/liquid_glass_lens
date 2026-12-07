import 'package:flutter/widgets.dart';

/// Whether decorative motion should be suppressed in [context]: the platform
/// asks for no animations, or accessible navigation (a screen reader, switch
/// access) is on. Reads `MediaQuery`, so the caller rebuilds when it flips.
bool reduceMotionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.accessibleNavigationOf(context);

/// [duration], or [Duration.zero] when motion is suppressed.
Duration motionDuration(BuildContext context, Duration duration) =>
    reduceMotionOf(context) ? Duration.zero : duration;
