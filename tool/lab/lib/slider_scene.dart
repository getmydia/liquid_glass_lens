import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_env.dart';
import 'lab_theme.dart';

/// tool/compare_native's SliderScene: a 300-point GlassSlider at 0.5 over a
/// 4-point checkerboard of greys 30 and 225, vertical 2-point stripes of the
/// same greys, flat grey 128 and black, rows 140 points apart from y 40,
/// each ground 120 points tall with the slider centred on it.
/// `LAB_SLIDER_HELD=1` draws every knob as a finger holding it.
class SliderScene extends StatelessWidget {
  const SliderScene({super.key});

  static const rows = 4;
  static const top = 40.0;
  static const pitch = 140.0;
  static const groundHeight = 120.0;
  static const width = 300.0;

  static bool get held =>
      labDefine(
        'LAB_SLIDER_HELD',
        const String.fromEnvironment('LAB_SLIDER_HELD'),
      ) ==
      '1';

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: LabTheme.build(liquid: true),
      child: ColoredBox(
        color: const Color(0xFF000000),
        child: Stack(
          children: [
            for (var row = 0; row < rows; row++) ...[
              Positioned(
                left: 0,
                top: top + row * pitch,
                width: 430,
                height: groundHeight,
                child: CustomPaint(painter: _Ground(row)),
              ),
              Positioned(
                left: (430 - width) / 2,
                top: top + row * pitch,
                width: width,
                height: groundHeight,
                child: Center(
                  child: GlassSlider(
                    value: 0.5,
                    onChanged: (_) {},
                    // The lab measures the held knob without a finger.
                    // ignore: invalid_use_of_visible_for_testing_member
                    debugHeld: held,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Ground extends CustomPainter {
  _Ground(this.row);
  final int row;

  static const low = Color.fromARGB(255, 30, 30, 30);
  static const high = Color.fromARGB(255, 225, 225, 225);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    switch (row) {
      case 0:
        for (var i = 0; i * 4 < size.width; i++) {
          for (var j = 0; j * 4 < size.height; j++) {
            paint.color = (i + j).isEven ? high : low;
            canvas.drawRect(Rect.fromLTWH(i * 4.0, j * 4.0, 4, 4), paint);
          }
        }
      case 1:
        for (var i = 0; i * 2 < size.width; i++) {
          paint.color = i.isEven ? high : low;
          canvas.drawRect(Rect.fromLTWH(i * 2.0, 0, 2, size.height), paint);
        }
      case 2:
        canvas.drawRect(
          Offset.zero & size,
          paint..color = const Color.fromARGB(255, 128, 128, 128),
        );
      default:
        canvas.drawRect(
          Offset.zero & size,
          paint..color = const Color(0xFF000000),
        );
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.row != row;
}
