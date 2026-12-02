import 'package:material_ui/material_ui.dart';

import '../core/surface.dart';
import '../core/theme.dart';

/// Visual size of a [GlassButton].
enum GlassButtonSize { sm, md, lg, xl }

/// Press — a glass button that swells under the pointer and bends the page
/// behind it. Port of upstream `GlassButton`.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.child,
    this.onPressed,
    this.material = GlassMaterial.clear,
    this.size = GlassButtonSize.md,
    this.icon,
    this.iconPosition = IconPosition.start,
    this.tint,
    this.pull = true,
    this.enabled = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final GlassMaterial material;
  final GlassButtonSize size;
  final Widget? icon;
  final IconPosition iconPosition;
  final double? tint;
  final bool pull;
  final bool enabled;
  final String? semanticLabel;

  double get _height => switch (size) {
        GlassButtonSize.sm => 32,
        GlassButtonSize.md => 40,
        GlassButtonSize.lg => 48,
        GlassButtonSize.xl => 56,
      };

  double get _radius => switch (size) {
        GlassButtonSize.sm => 12,
        GlassButtonSize.md => 14,
        GlassButtonSize.lg => 16,
        GlassButtonSize.xl => 18,
      };

  double get _font => switch (size) {
        GlassButtonSize.sm => 13,
        GlassButtonSize.md => 15,
        GlassButtonSize.lg => 16,
        GlassButtonSize.xl => 17,
      };

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final label = DefaultTextStyle(
      style: TextStyle(
        color: theme.foregroundColor,
        fontSize: _font,
        fontWeight: FontWeight.w600,
        height: 1.1,
      ),
      child: IconTheme(
        data: IconThemeData(color: theme.foregroundColor, size: _font + 3),
        child: child,
      ),
    );
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && iconPosition == IconPosition.start) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Flexible(child: label),
        if (icon != null && iconPosition == IconPosition.end) ...[
          const SizedBox(width: 8),
          icon!,
        ],
      ],
    );
    return LiquidGlassSurface(
      radius: _radius,
      height: _height,
      material: material,
      tintStrength: tint,
      interactive: true,
      enabled: enabled && onPressed != null,
      onPressed: enabled ? onPressed : null,
      semanticButton: true,
      semanticLabel: semanticLabel,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      elevation: 4,
      child: row,
    );
  }
}

/// Where a [GlassButton] icon sits relative to its label.
enum IconPosition { start, end }
