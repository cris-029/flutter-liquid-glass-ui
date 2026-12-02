import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';
import '../core/tokens.dart';

/// Travelling glass lens that can be placed over custom tab or radio markup.
/// Port of upstream `GlassLens`.
class GlassLens extends StatefulWidget {
  const GlassLens({
    super.key,
    required this.child,
    required this.itemCount,
    required this.activeIndex,
    this.visible = true,
    this.radius = 16,
  });

  final Widget child;
  final int itemCount;
  final int activeIndex;
  final bool visible;
  final double radius;

  @override
  State<GlassLens> createState() => _GlassLensState();
}

class _GlassLensState extends State<GlassLens>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide;

  @override
  void initState() {
    super.initState();
    final initial = _fraction(widget.activeIndex, widget.itemCount);
    _slide = AnimationController.unbounded(vsync: this)..value = initial;
    _slide.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant GlassLens oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeIndex != widget.activeIndex ||
        oldWidget.itemCount != widget.itemCount) {
      final target = _fraction(widget.activeIndex, widget.itemCount);
      if (glassReduceMotion(context)) {
        _slide.value = target;
      } else {
        _slide.animateWith(
          SpringSimulation(GlassSprings.slide, _slide.value, target, 0),
        );
      }
    }
  }

  double _fraction(int index, int count) {
    if (count <= 0) {
      return 0;
    }
    return index.clamp(0, count - 1) / count;
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final count = widget.itemCount <= 0 ? 1 : widget.itemCount;
        final pillW = width / count;
        final left = _slide.value * width;
        return Stack(
          children: [
            if (widget.visible)
              Positioned(
                left: left,
                top: 0,
                width: pillW,
                height: height,
                child: LiquidGlassSurface(
                  radius: widget.radius,
                  material: GlassMaterial.tinted,
                  tint: LiquidGlassTheme.of(context).tintColor,
                  tintStrength: 0.7,
                  elevation: 2,
                  child: const SizedBox.expand(),
                ),
              ),
            Positioned.fill(child: widget.child),
          ],
        );
      },
    );
  }
}
