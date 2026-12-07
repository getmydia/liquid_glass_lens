import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/kit/glass_badge.dart';
import 'package:liquid_glass_lens/src/kit/glass_button.dart';
import 'package:liquid_glass_lens/src/kit/glass_chip.dart';
import 'package:liquid_glass_lens/src/kit/glass_dialog.dart';
import 'package:liquid_glass_lens/src/kit/glass_icon_button.dart';
import 'package:liquid_glass_lens/src/kit/glass_popover.dart';
import 'package:liquid_glass_lens/src/kit/glass_slider.dart';
import 'package:liquid_glass_lens/src/legacy/app_theme.dart';
import 'package:liquid_glass_lens/src/legacy/palette.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';

import 'artwork_scene.dart';

/// Every widget of the kit over the artwork backdrop, once with
/// `GlassStyle(liquid: true)` (left) and once with `liquid: false` (right).
/// Fixed sizes and positions, nothing animating, the popover and dialog drawn
/// inline instead of through routes, so two renders of one build match.
class KitScene extends StatelessWidget {
  const KitScene({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ArtworkBackdrop()),
        Positioned.fill(
          child: Row(
            children: [
              for (final liquid in const [true, false])
                Expanded(child: _KitColumn(liquid: liquid)),
            ],
          ),
        ),
      ],
    );
  }
}

class _KitColumn extends StatelessWidget {
  const _KitColumn({required this.liquid});

  final bool liquid;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.build(Palettes.projectionBooth, liquid: liquid);
    assert(theme.extension<GlassStyle>()?.liquid == liquid);
    return Theme(
      data: theme,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            const Positioned(
              top: 40,
              left: 0,
              right: 0,
              height: 190,
              child: _BusyBand(),
            ),
            Positioned(
              top: 16,
              left: 24,
              child: Text(
                liquid ? 'liquid: true' : 'liquid: false',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Positioned(
              top: 48,
              left: 24,
              child: Row(
                children: [
                  GlassButton(
                    label: 'Enabled',
                    icon: Icons.play_arrow_rounded,
                    onPressed: _noop,
                  ),
                  const SizedBox(width: 12),
                  const GlassButton(label: 'Disabled', onPressed: null),
                  const SizedBox(width: 12),
                  _prominent(),
                ],
              ),
            ),
            Positioned(
              top: 112,
              left: 24,
              child: Row(
                children: [
                  GlassIconButton(
                    icon: const Icon(Icons.favorite_border),
                    onPressed: _noop,
                  ),
                  const SizedBox(width: 12),
                  GlassChip(
                    label: const Text('Selected'),
                    selected: true,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 8),
                  GlassChip(
                    label: const Text('Plain'),
                    selected: false,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 12),
                  const GlassBadge(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    fallbackDecoration: BoxDecoration(
                      color: Color(0x99000000),
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                    ),
                    child: Text(
                      'Next Up',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 176,
              left: 24,
              width: 260,
              height: 40,
              child: GlassSlider(value: 0.4, onChanged: (_) {}),
            ),
            Positioned(
              top: 400,
              left: 24,
              width: 200,
              child: GlassPopoverSurface(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    ListTile(title: Text('Original')),
                    ListTile(title: Text('Director cut')),
                    ListTile(title: Text('Extended')),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 400,
              left: 248,
              width: 340,
              child: GlassDialog(
                title: const Text('Remove item'),
                content: const Text('This removes the item from the list.'),
                actions: [
                  TextButton(onPressed: _noop, child: const Text('Cancel')),
                  FilledButton(onPressed: _noop, child: const Text('Remove')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The white prominent pill: a [GlassSurface.control] with a prominent
  /// colour, as the kit has no prominent button of its own.
  Widget _prominent() {
    final radius = BorderRadius.circular(17);
    if (!liquid) {
      return FilledButton(onPressed: _noop, child: const Text('Prominent'));
    }
    return SizedBox(
      height: 34,
      child: GlassSurface.control(
        borderRadius: radius,
        prominentColor: Colors.white,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
          child: Center(
            child: Text(
              'Prominent',
              style: TextStyle(
                color: Color(0xFF101014),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// High-contrast content behind the small controls: saturated vertical bands
/// crossed by black and white text lines, so a change in refraction or blur
/// moves many pixels. Static, invented words only.
class _BusyBand extends StatelessWidget {
  const _BusyBand();

  static const _colors = [
    Color(0xFFC8446E),
    Color(0xFF2FA8C8),
    Color(0xFFCF9A38),
    Color(0xFF5DBF6B),
    Color(0xFFFFFFFF),
    Color(0xFF8E5BD0),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final c in _colors)
                Expanded(child: ColoredBox(color: c)),
            ],
          ),
        ),
        Positioned.fill(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < 8; i++)
                Text(
                  'Harbour bells answer the lantern keeper at dusk',
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: i.isEven ? Colors.black : Colors.white,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

void _noop() {}
