import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Graceful fallback when the fragment shader is unavailable: a specular rim,
/// soft inner sheen and slight chromatic edge drawn with [Canvas].
class LiquidGlassRimPainter extends CustomPainter {
  const LiquidGlassRimPainter({
    required this.theme,
    required this.radius,
    required this.tint,
    required this.rimIntensity,
    required this.dispersion,
    required this.pressed,
  });

  final LiquidGlassThemeData theme;
  final double radius;
  final Color tint;
  final double rimIntensity;
  final double dispersion;
  final double pressed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rrect);

    final fill = Paint()
      ..color = tint
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, fill);

    final highlightCenter = Offset(
      size.width * 0.28,
      size.height * (0.18 + pressed * 0.08),
    );
    final highlight = Paint()
      ..shader = RadialGradient(
        colors: [
          (theme.isDark ? Colors.white : Colors.white).withValues(
            alpha: (theme.isDark ? 0.28 : 0.42) * (1 - pressed * 0.25),
          ),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: highlightCenter,
          radius: size.longestSide * 0.65,
        ),
      );
    canvas.drawRRect(rrect, highlight);

    final inset = rrect.deflate(0.6);
    final rimColor = theme.isDark
        ? Colors.white.withValues(alpha: 0.38 * rimIntensity)
        : Colors.white.withValues(alpha: 0.62 * rimIntensity);
    final rim = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawRRect(inset, rim);

    if (dispersion > 0) {
      final chroma = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF7EC8FF).withValues(alpha: 0.22 * dispersion);
      canvas.drawRRect(inset.deflate(0.7), chroma);
      final magenta = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFFF8AD4).withValues(alpha: 0.14 * dispersion);
      canvas.drawRRect(inset.inflate(0.4), magenta);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.tint != tint ||
        oldDelegate.radius != radius ||
        oldDelegate.rimIntensity != rimIntensity ||
        oldDelegate.dispersion != dispersion ||
        oldDelegate.pressed != pressed ||
        oldDelegate.theme != theme;
  }
}
