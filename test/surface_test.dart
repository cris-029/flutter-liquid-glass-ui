import 'package:material_ui/material_ui.dart';
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('LiquidGlassSurface renders its child and uses a RepaintBoundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        child: const LiquidGlassSurface(
          semanticLabel: 'Glass surface',
          child: Text('Inside'),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Inside'), findsOneWidget);
    expect(find.byType(RepaintBoundary), findsWidgets);
    expect(tester.getSemantics(find.byType(LiquidGlassSurface)), isNotNull);
  });

  testWidgets('LiquidGlassContainer lays out with width, padding and margin', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        child: const LiquidGlassContainer(
          width: 200,
          height: 80,
          margin: EdgeInsets.all(8),
          semanticLabel: 'Box',
          child: Text('Card body'),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Card body'), findsOneWidget);
    final size = tester.getSize(find.byType(LiquidGlassContainer));
    expect(size.width, 216); // 200 + 8*2 margin
  });

  testWidgets('interactive surface fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        child: LiquidGlassSurface(
          interactive: true,
          onPressed: () => taps++,
          semanticLabel: 'Press me',
          child: const SizedBox(width: 80, height: 40, child: Text('Go')),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Go'));
    await settle(tester);
    expect(taps, 1);
  });

  testWidgets('surface respects light and dark tint recipes', (tester) async {
    await tester.pumpWidget(
      harness(
        brightness: Brightness.light,
        child: const LiquidGlassSurface(child: Text('Light')),
      ),
    );
    await settle(tester);
    expect(find.text('Light'), findsOneWidget);

    await tester.pumpWidget(
      harness(
        brightness: Brightness.dark,
        child: const LiquidGlassSurface(child: Text('Dark')),
      ),
    );
    await settle(tester);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('shader fallback still paints a rim when forced off', (tester) async {
    LiquidGlassShader.debugReset(available: false);
    await tester.pumpWidget(
      harness(
        child: const LiquidGlassSurface(
          child: SizedBox(width: 100, height: 40, child: Text('Fallback')),
        ),
      ),
    );
    await settle(tester);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('Fallback'), findsOneWidget);
    LiquidGlassShader.debugReset();
  });

  testWidgets('GlassLayer is a LiquidGlassSurface', (tester) async {
    await tester.pumpWidget(
      harness(child: const GlassLayer(child: Text('Layer'))),
    );
    await settle(tester);
    expect(find.byType(GlassLayer), findsOneWidget);
    expect(tester.widget(find.byType(GlassLayer)), isA<LiquidGlassSurface>());
  });
}
