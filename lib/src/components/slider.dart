import 'package:material_ui/material_ui.dart';

import '../core/surface.dart';
import '../core/theme.dart';

enum GlassSliderSize { sm, md, lg, xl }

/// Slide — a range slider whose glass thumb opens into a wide lens.
class GlassSlider extends StatelessWidget {
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.step,
    this.label,
    this.color,
    this.size = GlassSliderSize.md,
    this.showValue = false,
    this.enabled = true,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final double? step;
  final String? label;
  final Color? color;
  final GlassSliderSize size;
  final bool showValue;
  final bool enabled;

  double get _height => switch (size) {
        GlassSliderSize.sm => 28,
        GlassSliderSize.md => 32,
        GlassSliderSize.lg => 36,
        GlassSliderSize.xl => 44,
      };

  double _quantize(double raw) {
    final stepped = step;
    if (stepped == null || stepped <= 0) {
      return raw.clamp(min, max);
    }
    final n = ((raw - min) / stepped).round();
    return (min + n * stepped).clamp(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final accent = color ?? theme.accentColor;
    final range = (max - min) == 0 ? 1.0 : (max - min);
    final t = ((value - min) / range).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null || showValue)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                if (label != null)
                  Expanded(
                    child: Text(
                      label!,
                      style: TextStyle(
                        color: theme.foregroundColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (showValue)
                  Text(
                    value.toStringAsFixed(step == null || step! >= 1 ? 0 : 2),
                    style: TextStyle(color: theme.mutedForegroundColor),
                  ),
              ],
            ),
          ),
        Semantics(
          label: label ?? 'Slider',
          value: value.toString(),
          increasedValue: _quantize(value + (step ?? range * 0.05)).toString(),
          decreasedValue: _quantize(value - (step ?? range * 0.05)).toString(),
          onIncrease: enabled && onChanged != null
              ? () => onChanged!(_quantize(value + (step ?? range * 0.05)))
              : null,
          onDecrease: enabled && onChanged != null
              ? () => onChanged!(_quantize(value - (step ?? range * 0.05)))
              : null,
          slider: true,
          enabled: enabled,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final thumb = _height - 4;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: !enabled || onChanged == null
                    ? null
                    : (details) {
                        final local = details.localPosition.dx / width;
                        onChanged!(_quantize(min + local * range));
                      },
                onTapDown: !enabled || onChanged == null
                    ? null
                    : (details) {
                        final local = details.localPosition.dx / width;
                        onChanged!(_quantize(min + local * range));
                      },
                child: SizedBox(
                  height: _height,
                  width: width,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      LiquidGlassSurface(
                        radius: 999,
                        height: 8,
                        width: width,
                        material: GlassMaterial.tinted,
                        tintStrength: 0.4,
                        child: const SizedBox.expand(),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 8,
                          width: (width * t).clamp(8, width),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (width - thumb) * t,
                        child: LiquidGlassSurface(
                          radius: thumb / 2,
                          width: thumb,
                          height: thumb,
                          material: GlassMaterial.clear,
                          tintStrength: 0.35,
                          elevation: 4,
                          interactive: true,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Alias matching the upstream `RangeSlider` export name, disambiguated from
/// Flutter's own [RangeSlider].
typedef GlassRangeSlider = GlassSlider;
