import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_theme.dart';

/// One cell of [LensScene]: a control of [shape] over bands [band] points
/// wide of greys [low] and [high], vertical (edges along x) or horizontal,
/// with an edge [phase] points past the cell's centre; flat grey 128 when
/// [band] is 0.
class LensCell {
  const LensCell(
    this.shape, {
    this.vertical = true,
    this.band = 4,
    this.phase = 0,
    this.low = 30,
    this.high = 225,
  });

  final int shape;
  final bool vertical;
  final double band;
  final double phase;
  final int low;
  final int high;
}

/// The lens grid of tool/compare_native's LensScene: control glass over
/// stripes, to measure where the glass samples its backdrop and how much of
/// it stays sharp. Three columns of 140 by 110 points from y 40, eight rows,
/// cells in [cells] order.
///
/// The glass takes the native button's measured size, which pads its label
/// differently on each platform: `--dart-define=LENS_TARGET=mac` for the
/// macOS capture, the iPhone's otherwise.
class LensScene extends StatelessWidget {
  const LensScene({super.key});

  static const cells = [
    LensCell(0), LensCell(0, phase: 1), LensCell(0, phase: 2), //
    LensCell(0, phase: 3), LensCell(1), LensCell(1, phase: 1),
    LensCell(1, phase: 2), LensCell(1, phase: 3), LensCell(2),
    LensCell(2, phase: 1), LensCell(2, phase: 2), LensCell(2, phase: 3),
    LensCell(2, vertical: false), LensCell(2, vertical: false, phase: 1),
    LensCell(2, vertical: false, phase: 2),
    LensCell(2, vertical: false, phase: 3),
    LensCell(0, low: 80, high: 175), LensCell(0, band: 8),
    LensCell(0, band: 0), LensCell(1, band: 0), LensCell(2, band: 0),
    LensCell(0, band: 2), LensCell(1, low: 80, high: 175), LensCell(2, band: 8),
  ];
  static const cellSize = Size(140, 110);
  static const top = 40.0;
  static const target = String.fromEnvironment(
    'LENS_TARGET',
    defaultValue: 'ios',
  );
  static const sizes = target == 'mac'
      ? [Size(48, 48), Size(72, 72), Size(121, 48)]
      : [Size(54, 54), Size(78, 78), Size(121, 54)];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Theme(
        data: LabTheme.build(liquid: true),
        child: Stack(
          children: [
            for (var i = 0; i < cells.length; i++)
              Positioned(
                left: (i % 3) * cellSize.width,
                top: top + (i ~/ 3) * cellSize.height,
                width: cellSize.width,
                height: cellSize.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: cells[i].band > 0
                          ? CustomPaint(painter: _Stripes(cells[i]))
                          : const ColoredBox(
                              color: Color.fromARGB(255, 128, 128, 128),
                            ),
                    ),
                    Center(
                      child: SizedBox.fromSize(
                        size: sizes[cells[i].shape],
                        child: GlassSurface.control(
                          borderRadius: BorderRadius.circular(
                            sizes[cells[i].shape].shortestSide / 2,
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

/// Bands across the cell; band k covers [centre + phase + k * band, + band)
/// and is light for even k.
class _Stripes extends CustomPainter {
  const _Stripes(this.cell);

  final LensCell cell;

  @override
  void paint(Canvas canvas, Size size) {
    final length = cell.vertical ? size.width : size.height;
    final start = length / 2 + cell.phase;
    final n = (length / cell.band).ceil() + 2;
    final low = Color.fromARGB(255, cell.low, cell.low, cell.low);
    final high = Color.fromARGB(255, cell.high, cell.high, cell.high);
    for (var k = -n; k < n; k++) {
      final a = start + k * cell.band;
      final rect = cell.vertical
          ? Rect.fromLTWH(a, 0, cell.band, size.height)
          : Rect.fromLTWH(0, a, size.width, cell.band);
      canvas.drawRect(rect, Paint()..color = k.isEven ? high : low);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.cell != cell;
}
