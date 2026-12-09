import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_theme.dart';

/// The calibration grid of tool/compare_native's CalibrationScene: a 48-point
/// glyph-free circle of control glass (`GlassSurface.control`, the material
/// every kit control and app pill uses) over each of 54 flat grounds, six
/// columns of 70 points by nine rows of 74 from y 40, the circle centred in
/// its cell. Rows 0-3 are 24 greys, rows 4-8 ten hues 36 degrees apart at
/// full saturation and brightness, at brightness 0.55 and at saturation 0.5.
class CalibrationScene extends StatelessWidget {
  const CalibrationScene({super.key});

  static const greys = [
    0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, //
    128, 144, 160, 176, 192, 208, 224, 232, 240, 248, 252, 255,
  ];
  static const cell = Size(70, 74);
  static const top = 40.0;
  static const diameter = 48.0;

  static List<Color> get grounds => [
    for (final v in greys) Color.fromARGB(255, v, v, v),
    for (final (s, v) in const [(1.0, 1.0), (1.0, 0.55), (0.5, 1.0)])
      for (var i = 0; i < 10; i++)
        HSVColor.fromAHSV(1, i * 36.0, s, v).toColor(),
  ];

  @override
  Widget build(BuildContext context) {
    final grounds = CalibrationScene.grounds;
    return ColoredBox(
      color: Colors.black,
      child: Theme(
        data: LabTheme.build(liquid: true),
        child: Stack(
          children: [
            for (var i = 0; i < grounds.length; i++)
              Positioned(
                left: (i % 6) * cell.width,
                top: top + (i ~/ 6) * cell.height,
                width: cell.width,
                height: cell.height,
                child: ColoredBox(
                  color: grounds[i],
                  child: Center(
                    child: SizedBox.square(
                      dimension: diameter,
                      child: GlassSurface.control(
                        borderRadius: BorderRadius.circular(diameter / 2),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
