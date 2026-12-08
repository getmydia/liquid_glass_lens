// Renders a set of glass controls over the lab kit's busy band, through
// one of several Flutter glass libraries, and writes it to a PNG. Driven by
// tool/screenshots.sh; not part of the package.
//
//   COMPARE_PANEL=<baseline|liquid_glass_lens|liquid_glass_renderer|
//                  flutter_liquid_glass|liquid_glass_kit|glassmorphism|
//                  showcase_blur|showcase_lens>
//   LAB_SNAPSHOT=<path.png>
//   COMPARE_CAPTION=<text>   the caption under the controls
//   COMPARE_NOTE=<text>      an optional second caption line
//
// Every library draws the same controls at the same place over the same
// backdrop: a Play and a Shuffle button over three icon buttons (previous,
// pause, next). Each uses its own button widgets at their documented
// defaults. liquid_glass_renderer and glassmorphism ship no buttons, so
// theirs are their glass shape (a LiquidGlass, a GlassmorphicContainer) at
// button size holding the same icon and label, and the baseline is a
// BackdropFilter blur in the same shapes.
//
// The two showcase panels are a pair of their own: a 360x220 panel (radius
// 40) over diagonal stripes, once as a BackdropFilter blur and once through
// this package's lens with a light blur, both at sigma 4 under the same
// tint, so the only difference is the lens: the stripes bend at the rim.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_gpu/gpu.dart' as gpu;
import 'package:flutter_liquid_glass/liquid_glass.dart' as fl;
import 'package:glassmorphism/glassmorphism.dart';
import 'package:liquid_glass_kit/liquid_glass_kit.dart' as kit;
import 'package:liquid_glass_lab/kit_scene.dart';
import 'package:liquid_glass_lab/lab_glass.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as lgr;
import 'package:material_ui/material_ui.dart';

String _env(String key, String compiled) =>
    Platform.environment[key] ?? compiled;

final String _panel = _env(
  'COMPARE_PANEL',
  const String.fromEnvironment('COMPARE_PANEL'),
);
final String _snapshotPath = _env(
  'LAB_SNAPSHOT',
  const String.fromEnvironment('LAB_SNAPSHOT'),
);

/// The caption under the panel (library and version), and an optional second
/// line saying how the panel rendered.
final String _caption = _env(
  'COMPARE_CAPTION',
  const String.fromEnvironment('COMPARE_CAPTION'),
);
final String _note = _env(
  'COMPARE_NOTE',
  const String.fromEnvironment('COMPARE_NOTE'),
);

/// Height of the caption bar under the backdrop window.
const double _captionHeight = 48;

/// The capture: a 360x150 window filled with the lab kit's busy band
/// (saturated vertical bands under black and white text lines), the
/// backdrop the kit's own controls and compare-controls.png sit on.
const Size _capture = Size(360, 150);

/// The showcase pair: a larger capture over stripes, the panel centred.
final bool _showcase = _panel.startsWith('showcase_');
const Size _showcaseCapture = Size(480, 320);
const double _showcaseWidth = 360;
const double _showcaseHeight = 220;
const double _showcaseRadius = 40;
const double _showcaseBlur = 4;
const Color _showcaseTint = Color(0x590C0C14);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassSupport.initialize();
  await lgr.LiquidGlass.precache();
  debugPrint(
    'COMPARE panel=$_panel '
    'shaderFilters=${ui.ImageFilter.isShaderFilterSupported} '
    'flutterGpu=${_flutterGpuAvailable()} '
    'lensShader=${LiquidGlassSupport.available}',
  );
  runApp(const _CompareApp());
}

/// Whether the Flutter GPU context exists, which liquid_glass_renderer needs
/// for its full (refracting) glass.
bool _flutterGpuAvailable() {
  try {
    gpu.gpuContext;
    return true;
  } catch (_) {
    return false;
  }
}

class _CompareApp extends StatefulWidget {
  const _CompareApp();

  @override
  State<_CompareApp> createState() => _CompareAppState();
}

class _CompareAppState extends State<_CompareApp> {
  final GlobalKey _captureKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (_snapshotPath.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Long enough for every library's first-use shader loads.
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        // Paint whatever changed since the last frame (a focus request
        // after the first frame, say): the engine does not always draw one
        // on its own in time, and toImage reuses the last painted layers.
        WidgetsBinding.instance.scheduleFrame();
        await WidgetsBinding.instance.endOfFrame;
        await _snapshot();
      });
    }
  }

  Future<void> _snapshot() async {
    try {
      final boundary =
          _captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      // The view's own ratio: the lens shader maps its uniforms in device
      // pixels, so a capture at any other ratio misplaces the lens.
      final image = await boundary.toImage(
        pixelRatio: View.of(context).devicePixelRatio,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(_snapshotPath).writeAsBytes(data!.buffer.asUint8List());
      debugPrint('COMPARE wrote $_snapshotPath');
      exit(0);
    } catch (e) {
      debugPrint('COMPARE failed: $e');
      exit(1);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      extensions: const [
        GlassStyle(liquid: true),
        GlassTheme(fontFamily: 'Outfit'),
      ],
    ),
    home: Scaffold(
      backgroundColor: Colors.black,
      body: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: _captureKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_showcase)
                _showcaseWindow()
              else
                SizedBox.fromSize(
                  size: _capture,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        const Positioned.fill(child: BusyBand()),
                        Positioned.fill(child: _controls(_panel)),
                      ],
                    ),
                  ),
                ),
              _CaptionBar(caption: _caption.isEmpty ? _panel : _caption),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CaptionBar extends StatelessWidget {
  const _CaptionBar({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) => Container(
    width: _showcase ? _showcaseCapture.width : _capture.width,
    height: _captionHeight,
    color: const Color(0xFF1C1C20),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          caption,
          style: TextStyle(
            color: Colors.white,
            fontSize: _showcase ? 15 : 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (_note.isNotEmpty)
          Text(
            _note,
            style: TextStyle(
              color: const Color(0xFFB0B0B8),
              fontSize: _showcase ? 11 : 10,
            ),
          ),
      ],
    ),
  );
}

const Widget _label = Center(
  child: Text(
    'Glass label',
    style: TextStyle(
      color: Colors.white,
      fontSize: 22,
      fontWeight: FontWeight.w600,
    ),
  ),
);

/// The controls every library draws: two labelled buttons over a row of
/// three icon buttons.
const List<(String, IconData)> _buttons = [
  ('Play', Icons.play_arrow_rounded),
  ('Shuffle', Icons.shuffle_rounded),
];
const List<IconData> _icons = [
  Icons.skip_previous_rounded,
  Icons.pause_rounded,
  Icons.skip_next_rounded,
];

/// Button height and icon button diameter: the other libraries' default,
/// which this package's buttons and the libraries with no button widget are
/// set to.
const double _buttonHeight = 48;
const double _buttonWidth = 132;

void _noop() {}

/// A button's icon and label, for the libraries whose button takes a child.
Widget _buttonContent(String label, IconData icon) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Icon(icon, size: 20, color: Colors.white),
    const SizedBox(width: 8),
    Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  ],
);

Widget _icon(IconData icon) => Icon(icon, size: 24, color: Colors.white);

const _glassmorphismFill = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0x1AFFFFFF), Color(0x0DFFFFFF)],
  stops: [0.1, 1],
);
const _glassmorphismBorder = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0x80FFFFFF), Color(0x80FFFFFF)],
);

/// A BackdropFilter blur in [shape], Flutter's own glass with nothing else.
Widget _blurred(ShapeBorder shape, Widget child) => ClipPath(
  clipper: ShapeBorderClipper(shape: shape),
  child: BackdropFilter(
    filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
    child: child,
  ),
);

/// [panel]'s labelled button.
Widget _button(String panel, String label, IconData icon) => switch (panel) {
  'baseline' => _blurred(
    const StadiumBorder(),
    SizedBox(
      width: _buttonWidth,
      height: _buttonHeight,
      child: Center(child: _buttonContent(label, icon)),
    ),
  ),
  // This package's button. Its default is SwiftUI's size, smaller than the
  // other libraries' 48, so it is set to theirs.
  'liquid_glass_lens' => GlassButton(
    label: label,
    icon: icon,
    height: _buttonHeight,
    onPressed: _noop,
  ),
  // No button widget: a LiquidGlass shape with its own layer at the default
  // settings, holding the label.
  'liquid_glass_renderer' => lgr.LiquidGlass.withOwnLayer(
    shape: const lgr.LiquidRoundedSuperellipse(borderRadius: _buttonHeight / 2),
    child: SizedBox(
      width: _buttonWidth,
      height: _buttonHeight,
      child: Center(child: _buttonContent(label, icon)),
    ),
  ),
  // README "Buttons": LiquidGlassButton with text and an icon, default config.
  'flutter_liquid_glass' => fl.LiquidGlassButton(
    text: label,
    icon: icon,
    onPressed: _noop,
  ),
  // README "Glass Button": no theme extension, so the light defaults apply.
  'liquid_glass_kit' => kit.LiquidGlassButton(
    onPressed: _noop,
    child: _buttonContent(label, icon),
  ),
  // No button widget: a GlassmorphicContainer at the README's example values.
  'glassmorphism' => GlassmorphicContainer(
    width: _buttonWidth,
    height: _buttonHeight,
    borderRadius: _buttonHeight / 2,
    blur: 20,
    border: 2,
    linearGradient: _glassmorphismFill,
    borderGradient: _glassmorphismBorder,
    child: Center(child: _buttonContent(label, icon)),
  ),
  _ => throw ArgumentError('unknown COMPARE_PANEL "$panel"'),
};

/// [panel]'s icon button.
Widget _iconButton(String panel, IconData icon) => switch (panel) {
  'baseline' => _blurred(
    const CircleBorder(),
    SizedBox.square(dimension: _buttonHeight, child: _icon(icon)),
  ),
  'liquid_glass_lens' => GlassIconButton(
    icon: Icon(icon, size: 24),
    diameter: _buttonHeight,
    onPressed: _noop,
  ),
  'liquid_glass_renderer' => lgr.LiquidGlass.withOwnLayer(
    shape: const lgr.LiquidOval(),
    child: SizedBox.square(dimension: _buttonHeight, child: _icon(icon)),
  ),
  'flutter_liquid_glass' => fl.LiquidGlassButton.icon(
    icon: icon,
    onPressed: _noop,
  ),
  'liquid_glass_kit' => kit.LiquidGlassIconButton(
    onPressed: _noop,
    icon: _icon(icon),
  ),
  'glassmorphism' => GlassmorphicContainer(
    width: _buttonHeight,
    height: _buttonHeight,
    borderRadius: _buttonHeight / 2,
    blur: 20,
    border: 2,
    linearGradient: _glassmorphismFill,
    borderGradient: _glassmorphismBorder,
    child: _icon(icon),
  ),
  _ => throw ArgumentError('unknown COMPARE_PANEL "$panel"'),
};

/// [panel]'s controls, centred in the capture.
Widget _controls(String panel) {
  List<Widget> spaced(Iterable<Widget> children) => [
    for (final (i, child) in children.indexed) ...[
      if (i > 0) const SizedBox(width: 12),
      child,
    ],
  ];
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: spaced([
            for (final (l, i) in _buttons) _button(panel, l, i),
          ]),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: spaced([for (final i in _icons) _iconButton(panel, i)]),
        ),
      ],
    ),
  );
}

/// The showcase capture: stripes, and the panel for [_panel] centred on them.
Widget _showcaseWindow() => SizedBox.fromSize(
  size: _showcaseCapture,
  child: ClipRect(
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _StripesPainter())),
        Positioned(
          left: (_showcaseCapture.width - _showcaseWidth) / 2,
          top: (_showcaseCapture.height - _showcaseHeight) / 2,
          width: _showcaseWidth,
          height: _showcaseHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_showcaseRadius),
            child: switch (_panel) {
              // Flutter's own blur at the lens's sigma, under the same tint.
              'showcase_blur' => BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: _showcaseBlur,
                  sigmaY: _showcaseBlur,
                ),
                child: const ColoredBox(color: _showcaseTint, child: _label),
              ),
              // This package's lens: LiquidGlassFilter with the lens
              // profile at a light blur (tool/lab's labShowcaseProfile).
              'showcase_lens' => LiquidGlassFilter(
                radius: _showcaseRadius,
                tint: _showcaseTint,
                profile: labShowcaseProfile,
                child: const SizedBox.expand(child: _label),
              ),
              _ => throw ArgumentError('unknown COMPARE_PANEL "$_panel"'),
            },
          ),
        ),
      ],
    ),
  ),
);

/// Diagonal saturated and white stripes on black: straight, sharp edges
/// that cross the panel's rim at an angle, where the lens bends them.
class _StripesPainter extends CustomPainter {
  const _StripesPainter();

  static const _colors = [
    Color(0xFFE94F8A),
    Color(0xFFFFFFFF),
    Color(0xFF39C6E8),
    Color(0xFFFFFFFF),
    Color(0xFFF2B33D),
    Color(0xFFFFFFFF),
    Color(0xFF6CE07A),
    Color(0xFFFFFFFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
    const stripe = 9.0;
    const period = 24.0;
    var i = 0;
    for (var x = -size.height; x < size.width; x += period) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + size.height * 0.7, 0)
        ..lineTo(x + size.height * 0.7 + stripe, 0)
        ..lineTo(x + stripe, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = _colors[i++ % _colors.length]);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter oldDelegate) => false;
}
