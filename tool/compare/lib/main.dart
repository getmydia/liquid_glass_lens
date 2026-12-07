// Renders one glass panel over the lab's artwork backdrop, through one of
// several Flutter glass libraries, and writes it to a PNG. Driven by
// tool/screenshots.sh; not part of the package.
//
//   COMPARE_PANEL=<baseline|liquid_glass_lens|liquid_glass_renderer|
//                  flutter_liquid_glass|liquid_glass_kit|glassmorphism>
//   LAB_SNAPSHOT=<path.png>
//   COMPARE_CAPTION=<text>   the caption under the panel
//   COMPARE_NOTE=<text>      an optional second caption line
//
// Every panel is the same 320x200 rounded rectangle (radius 28) with the same
// white label, at the same place over the same backdrop. Each library draws
// it through its main glass widget at its documented defaults; only the size
// and the corner radius are set.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_gpu/gpu.dart' as gpu;
import 'package:flutter_liquid_glass/liquid_glass.dart' as fl;
import 'package:glassmorphism/glassmorphism.dart';
import 'package:liquid_glass_kit/liquid_glass_kit.dart' as kit;
import 'package:liquid_glass_lab/artwork_scene.dart';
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
      extensions: const [GlassStyle(liquid: true), GlassTheme()],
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
    width: _capture.width,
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
