import 'package:liquid_glass_lens/liquid_glass_lens.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassSupport.initialize();
  runApp(const GlassDemo());
}

class GlassDemo extends StatelessWidget {
  const GlassDemo({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Liquid Glass Lens',
    theme: ThemeData(
      brightness: Brightness.dark,
      extensions: const [GlassTheme(), GlassStyle(liquid: true)],
    ),
    builder: (context, child) => GlassAccessibilityHost(child: child!),
    home: const DemoPage(),
  );
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  bool _selected = true;
  double _value = 0.4;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A49), Color(0xFF8E4585), Color(0xFFE9A23B)],
        ),
      ),
      child: Center(
        child: GlassSurface.control(
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                GlassButton(label: 'Press me', onPressed: () {}),
                GlassChip(
                  label: const Text('Selected'),
                  selected: _selected,
                  onSelected: (v) => setState(() => _selected = v),
                ),
                SizedBox(
                  width: 240,
                  child: GlassSlider(
                    value: _value,
                    onChanged: (v) => setState(() => _value = v),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
