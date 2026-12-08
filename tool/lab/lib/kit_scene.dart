import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

import 'artwork_scene.dart';
import 'lab_env.dart';
import 'lab_theme.dart';

/// Every widget of the kit over the artwork backdrop, once with
/// `GlassStyle(liquid: true)` (left) and once with `liquid: false` (right).
/// Fixed sizes and positions, nothing animating, the popover and dialog drawn
/// inline instead of through routes, so two renders of one build match.
///
/// With [controls] false only the backdrop is drawn: what
/// tool/compare_native puts Apple's own glass controls on.
///
/// With [phone] true only the liquid column is drawn, at the positions of the
/// iPhone app in tool/compare_native: the dialog stacked at (24, 280) and the
/// menu at (24, 470), over the same diagonal stripes, so
/// compare-controls.png sets like against like. The right column is
/// backdrop only.
class KitScene extends StatelessWidget {
  const KitScene({super.key, this.controls = true, this.phone = false});

  final bool controls;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ArtworkBackdrop()),
        Positioned.fill(
          child: Row(
            children: [
              for (final liquid in const [true, false])
                Expanded(
                  child: controls && (liquid || !phone)
                      ? _KitColumn(liquid: liquid, phone: phone)
                      : const Stack(children: [_band]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KitColumn extends StatelessWidget {
  const _KitColumn({required this.liquid, this.phone = false});

  final bool liquid;

  /// The iPhone app's layout: no caption, dialog and menu stacked.
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final dark = LabTheme.build(liquid: liquid);
    final theme = labLight ? _light(dark) : dark;
    assert(theme.extension<GlassStyle>()?.liquid == liquid);
    final column = Theme(
      data: theme,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            if (!phone) _band,
            if (!phone)
              Positioned(
                top: 16,
                left: 24,
                child: Text(
                  liquid ? 'liquid: true' : 'liquid: false',
                  style: TextStyle(
                    color: labInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Positioned(
              // On the phone the rows sit where the iPhone app's glass sits:
              // the kit's 44 pt touch targets add 5 pt above each 34 pt
              // control, which SwiftUI keeps out of layout.
              top: phone ? 43 : 48,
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
              top: phone ? 107 : 112,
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
                  GlassBadge(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    fallbackDecoration: BoxDecoration(
                      color: labLight
                          ? const Color(0xCCFFFFFF)
                          : const Color(0x99000000),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(999),
                      ),
                    ),
                    child: Text(
                      'Next Up',
                      style: TextStyle(color: labInk, fontSize: 12),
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
              top: phone ? 470 : 400,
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
              top: phone ? 280 : 400,
              left: phone ? 24 : 248,
              width: 340,
              // The iPhone app draws its alert as a 340 pt glass box at this
              // corner; with no dialog inset and a 340 pt width the kit's
              // fills the same box.
              child: phone
                  ? Builder(builder: (context) => _noInset(context, _dialog()))
                  : _dialog(),
            ),
          ],
        ),
      ),
    );
    // On the phone the band sits outside the theme, as in the backdrop-only
    // scene the iPhone draws over: inside Material its text took the theme's
    // font, so the text behind the kit was not the text behind SwiftUI's.
    return phone ? Stack(children: [_band, column]) : column;
  }

  Widget _dialog() => GlassDialog(
    title: const Text('Remove item'),
    content: const Text('This removes the item from the list.'),
    // Liquid Glass actions are glass buttons, as in an iOS alert;
    // the Frosted card restyles the app's own Material buttons.
    actions: liquid
        ? const [
            GlassButton(label: 'Cancel', onPressed: _noop),
            GlassButton(label: 'Remove', prominent: true, onPressed: _noop),
          ]
        : [
            TextButton(onPressed: _noop, child: const Text('Cancel')),
            FilledButton(onPressed: _noop, child: const Text('Remove')),
          ],
  );

  static Widget _noInset(BuildContext context, Widget dialog) => Theme(
    data: Theme.of(context).copyWith(
      dialogTheme: const DialogThemeData(
        insetPadding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: 340),
      ),
    ),
    child: dialog,
  );

  /// The prominent button: the accent capsule on Liquid Glass, the app's
  /// [FilledButton] on Frosted.
  Widget _prominent() {
    if (!liquid) {
      return FilledButton(onPressed: _noop, child: const Text('Prominent'));
    }
    return const GlassButton(
      label: 'Prominent',
      prominent: true,
      onPressed: _noop,
    );
  }
}

/// [dark] with a light colour scheme, dark text and [labLightGlassTheme], for
/// `LAB_THEME=light`. The dark lab never calls it.
ThemeData _light(ThemeData dark) {
  final glass = labLightGlassTheme;
  final ink = glass.resolvedForeground;
  // Frosted buttons and chips are the app's Material buttons and chips, so
  // their colours come from here, not from the GlassTheme.
  final inkOrDisabled = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled)
        ? glass.resolvedForegroundDisabled
        : ink,
  );
  return dark.copyWith(
    brightness: Brightness.light,
    // The canvas a Frosted chip paints when unselected.
    canvasColor: glass.resolvedSurface,
    textButtonTheme: TextButtonThemeData(
      style: dark.textButtonTheme.style?.copyWith(
        foregroundColor: inkOrDisabled,
      ),
    ),
    // The Liquid Glass dialog's primary action is the app's FilledButton.
    filledButtonTheme: FilledButtonThemeData(
      style: dark.filledButtonTheme.style?.copyWith(
        backgroundColor: WidgetStatePropertyAll(glass.resolvedProminentFill),
        foregroundColor: WidgetStatePropertyAll(glass.resolvedBackground),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: dark.outlinedButtonTheme.style?.copyWith(
        foregroundColor: inkOrDisabled,
        backgroundColor: const WidgetStatePropertyAll(Color(0xB3FFFFFF)),
      ),
    ),
    colorScheme: dark.colorScheme.copyWith(
      brightness: Brightness.light,
      surface: glass.resolvedSurface,
      surfaceContainer: glass.resolvedSurface,
      surfaceContainerHigh: glass.resolvedSurfaceHigh,
      surfaceContainerHighest: glass.resolvedSurfaceVariant,
      onSurface: ink,
      onSurfaceVariant: glass.resolvedForegroundSecondary,
      outline: glass.resolvedBorder,
    ),
    textTheme: dark.textTheme.apply(bodyColor: ink, displayColor: ink),
    listTileTheme: dark.listTileTheme.copyWith(textColor: ink, iconColor: ink),
    iconTheme: dark.iconTheme.copyWith(color: ink),
    extensions: [dark.extension<GlassStyle>()!, glass],
  );
}

/// The busy band's place in each column, under the buttons, chips and
/// slider.
const _band = Positioned(
  top: 40,
  left: 0,
  right: 0,
  height: 190,
  child: BusyBand(),
);

/// High-contrast content behind the small controls: saturated vertical bands
/// crossed by black and white text lines, so a change in refraction or blur
/// moves many pixels. Static, invented words only.
class BusyBand extends StatelessWidget {
  const BusyBand({super.key});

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
              for (final c in _colors) Expanded(child: ColoredBox(color: c)),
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
