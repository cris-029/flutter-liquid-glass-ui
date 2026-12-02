import 'package:material_ui/material_ui.dart';
import '../core/surface.dart';
import '../core/theme.dart';

enum GlassButtonGroupSize { sm, md, lg }

enum GlassButtonGroupOrientation { horizontal, vertical }

/// Share — related actions in one body of glass.
class GlassButtonGroup extends StatelessWidget {
  const GlassButtonGroup({
    super.key,
    required this.children,
    this.orientation = GlassButtonGroupOrientation.horizontal,
    this.size = GlassButtonGroupSize.md,
    this.material = GlassMaterial.tinted,
    this.tint,
    this.disabled = false,
    this.loop = true,
    this.semanticLabel,
  });

  final List<Widget> children;
  final GlassButtonGroupOrientation orientation;
  final GlassButtonGroupSize size;
  final GlassMaterial material;
  final double? tint;
  final bool disabled;
  final bool loop;
  final String? semanticLabel;

  double get _cross => switch (size) {
        GlassButtonGroupSize.sm => 32,
        GlassButtonGroupSize.md => 40,
        GlassButtonGroupSize.lg => 48,
      };

  @override
  Widget build(BuildContext context) {
    final horizontal =
        orientation == GlassButtonGroupOrientation.horizontal;
    return Semantics(
      label: semanticLabel,
      container: true,
      enabled: !disabled,
      child: LiquidGlassSurface(
        radius: _cross / 2,
        height: horizontal ? _cross : null,
        width: horizontal ? null : _cross,
        material: material,
        tintStrength: tint,
        enabled: !disabled,
        padding: const EdgeInsets.all(2),
        child: Flex(
          direction: horizontal ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

/// A pressable item inside a [GlassButtonGroup]. Never nest a [GlassButton].
class GlassButtonGroupItem extends StatelessWidget {
  const GlassButtonGroupItem({
    super.key,
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: DefaultTextStyle(
            style: TextStyle(
              color: theme.foregroundColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            child: IconTheme(
              data: IconThemeData(color: theme.foregroundColor, size: 16),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline separator between group items.
class GlassButtonGroupSeparator extends StatelessWidget {
  const GlassButtonGroupSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final color = theme.foregroundColor.withValues(alpha: 0.18);
    return Container(
      width: 1,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: color,
    );
  }
}

/// Static text inside a group (for example a value label).
class GlassButtonGroupText extends StatelessWidget {
  const GlassButtonGroupText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          color: theme.mutedForegroundColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
