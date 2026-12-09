import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_theme.dart';

/// The lens grid of tool/compare_native's LensScene: control glass over
/// linear grey ramps, to measure where the glass samples its backdrop.
/// Three columns of 140 by 110 points from y 40; rows are a circle, a
/// larger circle and a capsule; column 0 ramps left to right, column 1 top
/// to bottom (grey 30 to 225 across the native label plus 22 points per
/// side, flat beyond), column 2 is flat grey 128.
///
/// [sizes] are the glass sizes measured on the native capture (the native
/// button pads its label, so they are not the labels); [labels] are the
/// native labels, which set the ramps.
class LensScene extends StatelessWidget {
  const LensScene({super.key});

  static const cell = Size(140, 110);
  static const top = 40.0;
  static const low = 30;
  static const high = 225;
  static const labels = [Size(40, 40), Size(64, 64), Size(96, 40)];
  static const sizes = [Size(48, 48), Size(72, 72), Size(104, 48)];

  static double halfSpan(double label) => label / 2 + 16 + 6;

  Widget _ground(int column, Size label) {
    const lo = Color.fromARGB(255, low, low, low);
    const hi = Color.fromARGB(255, high, high, high);
    switch (column) {
      case 0:
        final s = halfSpan(label.width);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: const [lo, hi],
              begin: Alignment((-s * 2) / cell.width, 0),
              end: Alignment((s * 2) / cell.width, 0),
            ),
          ),
        );
      case 1:
        final s = halfSpan(label.height);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: const [lo, hi],
              begin: Alignment(0, (-s * 2) / cell.height),
              end: Alignment(0, (s * 2) / cell.height),
            ),
          ),
        );
      default:
        return const ColoredBox(color: Color.fromARGB(255, 128, 128, 128));
    }
  }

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
                    _ground(i % 3, labels[i ~/ 3]),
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
