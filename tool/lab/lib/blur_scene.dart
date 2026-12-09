import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_theme.dart';
import 'lens_scene.dart';

/// tool/compare_native's BlurScene: grey 30 left of x 215 and grey 225 right
/// of it, and a circle of control glass at a different distance from that
/// step in each row ([distances], centre to step, positive on the dark
/// side), eight rows 110 points apart from y 40. Its body traces the
/// profile of the glass's wide average across the step.
class BlurScene extends StatelessWidget {
  const BlurScene({super.key});

  static const step = 215.0;
  static const distances = [188.0, 120, 80, 56, 40, 32, -40, -120];
  static const rowHeight = 110.0;
  static const top = 40.0;
  static const diameter = LensScene.target == 'mac' ? 48.0 : 54.0;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: LabTheme.build(liquid: true),
      child: Stack(
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: step,
                child: ColoredBox(color: Color.fromARGB(255, 30, 30, 30)),
              ),
              Expanded(
                child: ColoredBox(color: Color.fromARGB(255, 225, 225, 225)),
              ),
            ],
          ),
          for (var i = 0; i < distances.length; i++)
            Positioned(
              left: step - distances[i] - diameter / 2,
              top: top + (i + 0.5) * rowHeight - diameter / 2,
              width: diameter,
              height: diameter,
              child: GlassSurface.control(
                borderRadius: BorderRadius.circular(diameter / 2),
              ),
            ),
        ],
      ),
    );
  }
}
