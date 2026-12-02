import 'package:material_ui/material_ui.dart';
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  test('light and dark recipes differ and lerp', () {
    final l = LiquidGlassThemeData.light();
    final d = LiquidGlassThemeData.dark();
    expect(l.isDark, isFalse);
    expect(d.isDark, isTrue);
    expect(l.tintStrength, 0.85);
    expect(d.tintStrength, 0.62);
    expect(l.tintColor, isNot(d.tintColor));
    final mid = l.lerp(d, 0.5);
    expect(mid.tintStrength, closeTo(0.735, 0.001));
    expect(l.copyWith(refraction: 2).refraction, 2);
  });

  test('rubber-band and spring tokens are the upstream constants', () {
    expect(GlassPull.rubberBand(0, 10), 0);
    expect(GlassPull.rubberBand(100, 10) < 10, isTrue);
    expect(GlassSprings.press.stiffness, closeTo(16 * 16, 0.01));
    expect(GlassGlow.amount, 3.55);
    expect(GlassLight.strengthDark, 0.16);
  });

  testWidgets('InheritedWidget and ThemeExtension both resolve', (tester) async {
    late LiquidGlassThemeData resolved;
    await tester.pumpWidget(
      harness(
        child: Builder(
          builder: (context) {
            resolved = LiquidGlassTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(resolved.isDark, isTrue);

    late LiquidGlassThemeData fromLight;
    await tester.pumpWidget(
      harness(
        brightness: Brightness.light,
        child: Builder(
          builder: (context) {
            fromLight = LiquidGlassTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(fromLight.isDark, isFalse);
  });

  testWidgets('falls back to Theme brightness when no extension is present', (
    tester,
  ) async {
    late LiquidGlassThemeData resolved;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Builder(
          builder: (context) {
            resolved = LiquidGlassTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(resolved.isDark, isFalse);
  });
}
