import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';
import '../core/tokens.dart';

enum GlassControlSize { sm, md, lg }

/// Flip — an on/off switch whose knob swells into clear glass as it crosses.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.color,
    this.size = GlassControlSize.md,
    this.labelSide = LabelSide.right,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? description;
  final Color? color;
  final GlassControlSize size;
  final LabelSide labelSide;
  final bool enabled;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

enum LabelSide { left, right }

class _GlassSwitchState extends State<GlassSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController.unbounded(vsync: this)
      ..value = widget.value ? 1 : 0;
    _slide.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant GlassSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final target = widget.value ? 1.0 : 0.0;
      if (glassReduceMotion(context)) {
        _slide.value = target;
      } else {
        _slide.animateWith(
          SpringSimulation(GlassSprings.slide, _slide.value, target, 0),
        );
      }
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  double get _trackW => switch (widget.size) {
        GlassControlSize.sm => 44,
        GlassControlSize.md => 52,
        GlassControlSize.lg => 60,
      };

  double get _trackH => switch (widget.size) {
        GlassControlSize.sm => 28,
        GlassControlSize.md => 32,
        GlassControlSize.lg => 36,
      };

  void _toggle() {
    if (!widget.enabled || widget.onChanged == null) {
      return;
    }
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final t = _slide.value.clamp(0.0, 1.0);
    final accent = widget.color ?? theme.accentColor;
    final knob = _trackH - 6;
    final travel = _trackW - knob - 6;
    final switcher = Semantics(
      label: widget.label ?? 'Switch',
      toggled: widget.value,
      enabled: widget.enabled,
      button: true,
      onTap: _toggle,
      child: SizedBox(
          width: _trackW,
          height: _trackH,
          child: LiquidGlassSurface(
            radius: _trackH / 2,
            tint: Color.lerp(
              theme.tintColor,
              accent,
              t,
            ),
            tintStrength: 0.7 + 0.25 * t,
            material: GlassMaterial.tinted,
            child: Stack(
              children: [
                Positioned(
                  left: 3 + travel * t,
                  top: 3,
                  width: knob,
                  height: knob,
                  child: LiquidGlassSurface(
                    radius: knob / 2,
                    material: GlassMaterial.clear,
                    tintStrength: 0.35 + 0.4 * (1 - t),
                    elevation: 2,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
    );

    if (widget.label == null && widget.description == null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: switcher,
      );
    }
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null)
          Text(
            widget.label!,
            style: TextStyle(
              color: theme.foregroundColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        if (widget.description != null)
          Text(
            widget.description!,
            style: TextStyle(color: theme.mutedForegroundColor, fontSize: 12),
          ),
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: widget.labelSide == LabelSide.left
            ? [text, const SizedBox(width: 10), switcher]
            : [switcher, const SizedBox(width: 10), text],
      ),
    );
  }
}
