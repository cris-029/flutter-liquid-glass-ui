import 'package:material_ui/material_ui.dart';
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget harness({
  required Widget child,
  Brightness brightness = Brightness.dark,
  bool disableAnimations = true,
}) {
  final data = LiquidGlassThemeData.fromBrightness(brightness);
  return MaterialApp(
    theme: ThemeData(brightness: brightness, extensions: <ThemeExtension<dynamic>>[data]),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: LiquidGlassTheme.scope(
        data: data,
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
