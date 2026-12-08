// Renders one glass panel over the lab's artwork backdrop, through one of
// several Flutter glass libraries, and writes it to a PNG. Driven by
// tool/screenshots.sh; not part of the package.
//
//   COMPARE_PANEL=<baseline|liquid_glass_lens|liquid_glass_renderer|
//                  flutter_liquid_glass|liquid_glass_kit|glassmorphism|
//                  showcase_blur|showcase_lens|
//                  backdrop|showcase_backdrop|native|showcase_native>
//   LAB_SNAPSHOT=<path.png>
//   COMPARE_CAPTION=<text>   the caption under the panel
//   COMPARE_NOTE=<text>      an optional second caption line
//   COMPARE_IMAGE=<path.png> the native capture, for native and
//                            showcase_native
//
// Every panel is the same 320x200 rounded rectangle (radius 28) with the same
// white label, at the same place over the same backdrop. Each library draws
// it through its main glass widget at its documented defaults; only the size
// and the corner radius are set.
//
// The two showcase panels are a pair of their own: a 360x220 panel (radius
// 40) over diagonal stripes, once as a BackdropFilter blur and once through
// this package's lens with a light blur, both at sigma 4 under the same
// tint, so the only difference is the lens: the stripes bend at the rim.
//
// The other four serve the native reference (tool/compare_native), a SwiftUI
// app that draws the same scenes with Apple's glass on a Mac. backdrop and
// showcase_backdrop draw either backdrop with no panel, which the SwiftUI app
// bundles; native and showcase_native show that app's committed capture
// (COMPARE_IMAGE, at the same size and device pixel ratio) in place of the
// backdrop window, so its caption bar comes out like every other panel's.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_gpu/gpu.dart' as gpu;
import 'package:flutter_liquid_glass/liquid_glass.dart' as fl;
import 'package:glassmorphism/glassmorphism.dart';
import 'package:liquid_glass_kit/liquid_glass_kit.dart' as kit;
import 'package:liquid_glass_lab/artwork_scene.dart';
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

/// The native capture shown by the native and showcase_native panels.
final String _image = _env(
  'COMPARE_IMAGE',
  const String.fromEnvironment('COMPARE_IMAGE'),
);

/// Height of the caption bar under the backdrop window.
const double _captionHeight = 48;

const double _width = 320;
const double _height = 200;
const double _radius = 28;

/// The capture: a 400x280 window onto the backdrop, where the invented text
/// lines run through the panel and the first coloured band crosses its lower
/// third.
const Size _capture = Size(400, 280);

/// Where the capture window sits on the backdrop, and the backdrop's size
/// (the lab window's logical size under Xvfb, so the artwork matches the lab
/// scenes).
const Offset _window = Offset(400, 340);
const Size _backdrop = Size(1692, 1378);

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
              if (_panel == 'native' || _panel == 'showcase_native')
                _nativeCapture()
              else if (_showcase)
                _showcaseWindow()
              else
                SizedBox.fromSize(
                  size: _capture,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        Positioned(
                          left: -_window.dx,
                          top: -_window.dy,
                          width: _backdrop.width,
                          height: _backdrop.height,
                          child: const ArtworkBackdrop(),
                        ),
                        if (_panel != 'backdrop')
                          Positioned(
                            left: (_capture.width - _width) / 2,
                            top: (_capture.height - _height) / 2,
                            width: _width,
                            height: _height,
                            child: _glass(_panel),
                          ),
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (_note.isNotEmpty)
          Text(
            _note,
            style: const TextStyle(color: Color(0xFFB0B0B8), fontSize: 11),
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

Widget _glass(String panel) => switch (panel) {
  // Flutter's own frosted glass: a sigma 20 blur, nothing else.
  'baseline' => ClipRRect(
    borderRadius: BorderRadius.circular(_radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: _label,
    ),
  ),
  // This package, at the control role.
  'liquid_glass_lens' => GlassSurface.control(
    borderRadius: BorderRadius.circular(_radius),
    child: _label,
  ),
  // README quick start: a LiquidGlass shape with its own layer and default
  // settings.
  'liquid_glass_renderer' => const lgr.LiquidGlass.withOwnLayer(
    shape: lgr.LiquidRoundedSuperellipse(borderRadius: _radius),
    child: _label,
  ),
  // README "Simple Usage": LiquidGlassContainer with the default config, the
  // radius set through the config.
  'flutter_liquid_glass' => const fl.LiquidGlassContainer(
    config: fl.LiquidGlassConfig(
      borderRadius: BorderRadius.all(Radius.circular(_radius)),
    ),
    child: _label,
  ),
  // README "Glass Container": no theme extension, so the package's light
  // defaults apply.
  'liquid_glass_kit' => const kit.LiquidGlassContainer(
    borderRadius: _radius,
    child: _label,
  ),
  // README "Fixed size": every parameter is required, so the README's
  // example values.
  'glassmorphism' => GlassmorphicContainer(
    width: _width,
    height: _height,
    borderRadius: _radius,
    blur: 20,
    border: 2,
    linearGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x1AFFFFFF), Color(0x0DFFFFFF)],
      stops: [0.1, 1],
    ),
    borderGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x80FFFFFF), Color(0x80FFFFFF)],
    ),
    child: _label,
  ),
  _ => throw ArgumentError('unknown COMPARE_PANEL "$panel"'),
};

/// The showcase capture: stripes, and the panel for [_panel] centred on them.
Widget _showcaseWindow() => SizedBox.fromSize(
  size: _showcaseCapture,
  child: ClipRect(
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _StripesPainter())),
        if (_panel != 'showcase_backdrop')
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

/// The native capture (COMPARE_IMAGE) in place of the backdrop window: the
/// SwiftUI app's own pixels at the same size and device pixel ratio, drawn
/// one image pixel to one device pixel.
Widget _nativeCapture() => SizedBox.fromSize(
  size: _showcase ? _showcaseCapture : _capture,
  child: Image.file(
    File(_image),
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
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
