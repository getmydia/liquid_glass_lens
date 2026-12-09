import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'kit_scene.dart';
import 'lab_theme.dart';

/// The liquid kit's control row over seven backdrops, one 112-point band
/// each, at the positions of tool/compare_native's BackdropsScene, so the
/// two can be set side by side: an app's dark background (#0C0B0A), a lifted
/// dark surface (#1C1B1A), mid grey, near white, a red-to-blue hue gradient,
/// a dark-to-light ramp and the kit's busy band. Each row starts at (24, 34)
/// in its band: a large glass button with a play icon, two 56-point circular
/// icon buttons and a glass badge.
class BackdropsScene extends StatelessWidget {
  const BackdropsScene({super.key});

  static const double band = 112;
  static const double width = 430;

  /// SwiftUI's red, orange, yellow, green and blue in dark mode.
  static const _hues = [
    Color(0xFFFF453A),
    Color(0xFFFF9F0A),
    Color(0xFFFFD60A),
    Color(0xFF30D158),
    Color(0xFF0A84FF),
  ];

  static Color _grey(int v) => Color.fromARGB(255, v, v, v);

  static final List<Widget> _grounds = [
    const ColoredBox(color: Color(0xFF0C0B0A)),
    const ColoredBox(color: Color(0xFF1C1B1A)),
    ColoredBox(color: _grey(90)),
    ColoredBox(color: _grey(242)),
    // Four two-colour segments: one five-stop gradient stops at its second
    // stop under the lab's Impeller (Linux, llvmpipe).
    Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _hues.length - 1; i++)
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [_hues[i], _hues[i + 1]]),
              ),
            ),
          ),
      ],
    ),
    DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [_grey(12), _grey(200)],
        ),
      ),
    ),
    // The kit backdrop's left column from y 40, where its busy band starts.
    const OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: 640,
      maxWidth: 640,
      minHeight: 190,
      maxHeight: 190,
      child: BusyBand(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final row = Theme(
      data: LabTheme.build(liquid: true),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassButton(
              label: 'Resume',
              icon: Icons.play_arrow_rounded,
              height: LiquidGeometry.buttonLarge,
              onPressed: _noop,
            ),
            const SizedBox(width: 12),
            const _Circle(icon: Icons.favorite_border),
            const SizedBox(width: 12),
            const _Circle(icon: Icons.info_outline),
            const SizedBox(width: 12),
            const GlassBadge(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              fallbackDecoration: BoxDecoration(
                color: Color(0x99000000),
                borderRadius: BorderRadius.all(Radius.circular(999)),
              ),
              child: Text('1080p', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          for (var i = 0; i < _grounds.length; i++) ...[
            Positioned(
              top: i * band,
              left: 0,
              width: width,
              height: band,
              child: ClipRect(child: _grounds[i]),
            ),
            Positioned(top: i * band + 34, left: 24, child: row),
          ],
        ],
      ),
    );
  }
}

void _noop() {}

/// A 56-point circle of control glass with an icon: GlassIconButton caps its
/// diameter at [GlassTokens.iconButtonSize], under the native scene's 56.
class _Circle extends StatelessWidget {
  const _Circle({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 56,
    child: GlassSurface.control(
      borderRadius: BorderRadius.circular(28),
      child: Center(child: Icon(icon, color: Colors.white)),
    ),
  );
}
