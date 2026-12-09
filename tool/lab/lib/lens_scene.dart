import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_theme.dart';

/// The lens grid of tool/compare_native's LensScene: control glass over
/// stripes, to measure where the glass samples its backdrop. Three columns
/// of 140 by 110 points from y 40; rows are a circle, a larger circle and a
/// capsule; column 0 has vertical bands, column 1 horizontal bands, 4 points
/// wide, grey 30 and 225, with an edge through the centre; column 2 is flat
/// grey 128.
///
/// The glass takes the native button's measured size, which pads its label
/// differently on each platform: `--dart-define=LENS_TARGET=mac` for the
/// macOS capture, the iPhone's otherwise.
class LensScene extends StatelessWidget {
  const LensScene({super.key});

  static const cell = Size(140, 110);
  static const top = 40.0;
  static const band = 4.0;
  static const low = Color.fromARGB(255, 30, 30, 30);
  static const high = Color.fromARGB(255, 225, 225, 225);
  static const target = String.fromEnvironment(
    'LENS_TARGET',
    defaultValue: 'ios',
  );
  static const sizes = target == 'mac'
      ? [Size(48, 48), Size(72, 72), Size(121, 48)]
      : [Size(54, 54), Size(78, 78), Size(121, 54)];

  Widget _ground(int column) => switch (column) {
    0 => const CustomPaint(painter: _Stripes(vertical: true)),
    1 => const CustomPaint(painter: _Stripes(vertical: false)),
    _ => const ColoredBox(color: Color.fromARGB(255, 128, 128, 128)),
  };

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Theme(
        data: LabTheme.build(liquid: true),
        child: Stack(
          children: [
            for (var i = 0; i < 9; i++)
              Positioned(
                left: (i % 3) * cell.width,
                top: top + (i ~/ 3) * cell.height,
                width: cell.width,
                height: cell.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ground(i % 3),
                    Center(
                      child: SizedBox.fromSize(
                        size: sizes[i ~/ 3],
                        child: GlassSurface.control(
                          borderRadius: BorderRadius.circular(
                            sizes[i ~/ 3].shortestSide / 2,
                          ),
                        ),
                      ),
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

/// Bands across the cell; band k covers [centre + k * band, + band) and is
/// light for even k.
class _Stripes extends CustomPainter {
  const _Stripes({required this.vertical});

  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final length = vertical ? size.width : size.height;
    final mid = length / 2;
    final n = (mid / LensScene.band).ceil();
    for (var k = -n; k < n; k++) {
      final a = mid + k * LensScene.band;
      final rect = vertical
          ? Rect.fromLTWH(a, 0, LensScene.band, size.height)
          : Rect.fromLTWH(0, a, size.width, LensScene.band);
      canvas.drawRect(
        rect,
        Paint()..color = k.isEven ? LensScene.high : LensScene.low,
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.vertical != vertical;
}
