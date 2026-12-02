import 'package:material_ui/material_ui.dart';

import 'surface.dart';
import 'theme.dart';

/// A layout-friendly glass box built on [LiquidGlassSurface].
///
/// Use this as the general-purpose container; use [LiquidGlassSurface] when
/// you need tighter control over interactivity or semantics.
class LiquidGlassContainer extends StatelessWidget {
  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.radius = 22,
    this.blur,
    this.tint,
    this.tintStrength,
    this.refraction,
    this.rimIntensity,
    this.dispersion,
    this.elevation = 8,
    this.material = GlassMaterial.clear,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.constraints,
    this.interactive = false,
    this.onPressed,
    this.semanticLabel,
  });

  final Widget child;
  final double radius;
  final double? blur;
  final Color? tint;
  final double? tintStrength;
  final double? refraction;
  final double? rimIntensity;
  final double? dispersion;
  final double elevation;
  final GlassMaterial material;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;
  final bool interactive;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget box = LiquidGlassSurface(
      radius: radius,
      blur: blur,
      tint: tint,
      tintStrength: tintStrength,
      refraction: refraction,
      rimIntensity: rimIntensity,
      dispersion: dispersion,
      elevation: elevation,
      material: material,
      padding: padding,
      width: width,
      height: height,
      alignment: alignment,
      interactive: interactive || onPressed != null,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      child: child,
    );
    if (constraints != null) {
      box = ConstrainedBox(constraints: constraints!, child: box);
    }
    if (margin != null) {
      box = Padding(padding: margin!, child: box);
    }
    return box;
  }
}
