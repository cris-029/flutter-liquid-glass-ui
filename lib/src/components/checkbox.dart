import 'package:material_ui/material_ui.dart';

import '../core/surface.dart';
import '../core/theme.dart';
import 'switch.dart';

/// Tick — a checkbox under a cap of clear glass.
class GlassCheckbox extends StatelessWidget {
  const GlassCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.color,
    this.shape = GlassCheckboxShape.rounded,
    this.size = GlassControlSize.md,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? description;
  final Color? color;
  final GlassCheckboxShape shape;
  final GlassControlSize size;
  final bool enabled;

  double get _box => switch (size) {
        GlassControlSize.sm => 20,
        GlassControlSize.md => 24,
        GlassControlSize.lg => 28,
      };

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final accent = color ?? theme.accentColor;
    final radius = shape == GlassCheckboxShape.circle ? _box / 2 : 7.0;
    final box = Semantics(
      label: label ?? 'Checkbox',
      checked: value,
      enabled: enabled,
      onTap: enabled && onChanged != null
          ? () => onChanged!(!value)
          : null,
      child: GestureDetector(
        onTap: enabled && onChanged != null
            ? () => onChanged!(!value)
            : null,
        child: SizedBox(
          width: _box,
          height: _box,
          child: LiquidGlassSurface(
            radius: radius,
            material: value ? GlassMaterial.tinted : GlassMaterial.clear,
            tint: value ? accent : theme.tintColor,
            tintStrength: value ? 0.95 : 0.45,
            interactive: true,
            enabled: enabled,
            child: Center(
              child: AnimatedOpacity(
                opacity: value ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  Icons.check_rounded,
                  size: _box * 0.72,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (label == null && description == null) {
      return box;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        box,
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: TextStyle(
                    color: theme.foregroundColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              if (description != null)
                Text(
                  description!,
                  style: TextStyle(
                    color: theme.mutedForegroundColor,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
    );
  }
}

enum GlassCheckboxShape { rounded, circle }
