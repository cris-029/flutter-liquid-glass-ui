import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';

/// Flow — a one-word badge whose label streams through the glass.
class GlassBadge extends StatefulWidget {
  const GlassBadge({
    super.key,
    required this.label,
    this.dotColor,
    this.speed = 0.35,
    this.tint,
  });

  final String label;
  final Color? dotColor;
  final double speed;
  final double? tint;

  @override
  State<GlassBadge> createState() => _GlassBadgeState();
}

class _GlassBadgeState extends State<GlassBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    final period = widget.speed <= 0 ? 8.0 : (1 / widget.speed);
    _loop = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (period * 1000).round()),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (glassReduceMotion(context)) {
      _loop.stop();
      _loop.value = 0;
    } else if (!_loop.isAnimating && widget.speed > 0) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final color = theme.foregroundColor;
    return LiquidGlassSurface(
      radius: 999,
      height: 24,
      tintStrength: widget.tint ?? 0.55,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      semanticLabel: widget.label,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) {
            final t = _loop.value;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: widget.dotColor ?? color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Transform.translate(
                  offset: Offset((t - 0.5) * 8, 0),
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
