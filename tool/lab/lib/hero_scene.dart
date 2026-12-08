import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

import 'lab_glass.dart';
import 'lab_theme.dart';

/// The README hero: a large lens panel and a round lens over a poster of
/// flat bands and a giant invented word, with a row of kit controls below.
/// Flat colours only (gradients render unevenly under Xvfb), nothing
/// animating. Not part of `tool/glass-diff.sh`.
class HeroScene extends StatelessWidget {
  const HeroScene({super.key});

  // Laid out for the lab's 1280x720 window.
  static const _panel = Rect.fromLTWH(56, 186, 820, 360);
  static const double _panelRadius = 56;
  static const _orb = Rect.fromLTWH(950, 262, 250, 250);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: LabTheme.build(liquid: true),
      child: Material(
        color: const Color(0xFF08080E),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _HeroBackdropPainter()),
            ),
            Positioned.fromRect(
              rect: _panel,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_panelRadius),
                  boxShadow: labShowcaseProfile.shadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_panelRadius),
                  child: LiquidGlassFilter(
                    radius: _panelRadius,
                    tint: const Color(0xFF0C0C14).withValues(alpha: 0.42),
                    profile: labShowcaseProfile,
                    child: const _PanelContent(),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: _orb,
              child: ClipOval(
                child: LiquidGlassFilter(
                  radius: _orb.width / 2,
                  tint: const Color(0x10FFFFFF),
                  profile: labShowcaseProfile,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              left: _panel.left,
              top: _panel.bottom + 40,
              child: Row(
                children: [
                  GlassButton(
                    label: 'Play',
                    icon: Icons.play_arrow_rounded,
                    onPressed: _noop,
                  ),
                  const SizedBox(width: 14),
                  GlassIconButton(
                    icon: const Icon(Icons.favorite_border),
                    onPressed: _noop,
                  ),
                  const SizedBox(width: 14),
                  GlassIconButton(
                    icon: const Icon(Icons.download_rounded),
                    onPressed: _noop,
                  ),
                  const SizedBox(width: 22),
                  GlassChip(
                    label: const Text('Drama'),
                    selected: true,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 10),
                  GlassChip(
                    label: const Text('Mystery'),
                    selected: false,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 26),
                  SizedBox(
                    width: 240,
                    height: 40,
                    child: GlassSlider(value: 0.62, onChanged: (_) {}),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelContent extends StatelessWidget {
  const _PanelContent();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(52, 84, 52, 40),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SEASON 2  ·  8 EPISODES',
          style: TextStyle(
            color: Color(0xCCFFFFFF),
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: 14),
        Text(
          'The Lantern Coast',
          style: TextStyle(
            color: Colors.white,
            fontSize: 58,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            height: 1.05,
          ),
        ),
        SizedBox(height: 18),
        Text(
          'A keeper counts the tides of Velmora while the harbour bells '
          'answer from across the bay.',
          style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 20, height: 1.4),
        ),
      ],
    ),
  );
}

/// Flat saturated bands on a near-black ground, a giant word and fine
/// lines: straight, sharp edges for the lens rims to bend.
class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter();

  static const _bands = [
    Color(0xFFE94F8A),
    Color(0xFF39C6E8),
    Color(0xFFF2B33D),
    Color(0xFF6CE07A),
    Color(0xFF8E5BD0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Bands falling to the right, from behind the giant word to below the
    // control row.
    for (var i = 0; i < _bands.length; i++) {
      final top = 250.0 + i * 120;
      final path = Path()
        ..moveTo(0, top)
        ..lineTo(size.width, top - 260)
        ..lineTo(size.width, top - 260 + 64)
        ..lineTo(0, top + 64)
        ..close();
      canvas.drawPath(path, Paint()..color = _bands[i]);
    }
    // Fine white lines across the upper half.
    final line = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..strokeWidth = 2;
    for (var x = -600.0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x + 520, 260), line);
    }
    final word = TextPainter(
      text: const TextSpan(
        text: 'VELMORA',
        style: TextStyle(
          color: Colors.white,
          fontSize: 200,
          fontWeight: FontWeight.w900,
          letterSpacing: 6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    word.paint(canvas, const Offset(36, 20));
  }

  @override
  bool shouldRepaint(_HeroBackdropPainter oldDelegate) => false;
}

void _noop() {}
