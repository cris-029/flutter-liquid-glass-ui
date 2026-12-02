import 'package:material_ui/material_ui.dart';

import '../core/container.dart';
import '../core/theme.dart';

/// Hold — a frosted glass card that holds content while its rim bends
/// what slides behind. Port of upstream `GlassCard`.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.material = GlassMaterial.clear,
    this.tint,
    this.blur,
    this.live = false,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
    this.semanticLabel,
  });

  final Widget child;
  final GlassMaterial material;

  /// Clear glass: how much tint covers the backdrop (0–1).
  final double? tint;
  final double? blur;

  /// When true, the backdrop is expected to move; the surface keeps its
  /// shader time loop running (already the default when shaders load).
  final bool live;
  final double radius;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      radius: radius,
      material: material,
      tintStrength: tint,
      blur: blur,
      padding: padding,
      elevation: 10,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}
