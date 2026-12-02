import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'rim_painter.dart';
import 'shader.dart';
import 'theme.dart';

/// Base liquid-glass primitive: frosted backdrop, refractive / specular
/// overlay, optional press-compression, and accessibility semantics.
///
/// Each instance is wrapped in a [RepaintBoundary] so glow, blur and shader
/// layers do not dirty the rest of the tree.
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.radius = 18,
    this.blur,
    this.tint,
    this.tintStrength,
    this.refraction,
    this.rimIntensity,
    this.dispersion,
    this.ior,
    this.elevation = 0,
    this.material = GlassMaterial.clear,
    this.interactive = false,
    this.onPressed,
    this.onLongPress,
    this.enabled = true,
    this.padding,
    this.width,
    this.height,
    this.alignment,
    this.clipBehavior = Clip.antiAlias,
    this.semanticLabel,
    this.semanticButton = false,
    this.semanticToggled,
    this.semanticEnabled,
  });

  final Widget child;

  /// Corner radius in logical pixels.
  final double radius;

  /// Backdrop blur sigma. Defaults to [LiquidGlassThemeData.blurSigma].
  final double? blur;

  /// Tint color. Defaults to theme `--glass-tint`.
  final Color? tint;

  /// 0–1 cover of [tint] over the backdrop.
  final double? tintStrength;

  /// Refractive overlay strength.
  final double? refraction;

  /// Specular rim intensity.
  final double? rimIntensity;

  /// Chromatic dispersion along the rim.
  final double? dispersion;

  /// Index of refraction.
  final double? ior;

  /// Soft drop shadow depth in logical pixels (0 = none).
  final double elevation;

  /// Clear (backdrop frost + tint) or tinted (solid-tinted glass).
  final GlassMaterial material;

  /// When true, the surface uses press-compression physics.
  final bool interactive;

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final bool enabled;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final Clip clipBehavior;
  final String? semanticLabel;
  final bool semanticButton;
  final bool? semanticToggled;
  final bool? semanticEnabled;

  @override
  State<LiquidGlassSurface> createState() => _LiquidGlassSurfaceState();
}

class _LiquidGlassSurfaceState extends State<LiquidGlassSurface>
    with TickerProviderStateMixin {
  late final GlassPressController _press;
  late final AnimationController _time;
  ui.FragmentShader? _shader;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _press = GlassPressController(vsync: this);
    _time = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _press.animation.addListener(_onTick);
    _time.addListener(_onTick);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await LiquidGlassShader.ensureLoaded();
    if (!mounted) {
      return;
    }
    final shader = LiquidGlassShader.createShader();
    setState(() {
      _shader = shader;
      _loaded = true;
    });
    _syncTime();
  }

  void _syncTime() {
    if (!mounted) {
      return;
    }
    final reduce = glassReduceMotion(context);
    if (_shader != null && !reduce) {
      if (!_time.isAnimating) {
        _time.repeat();
      }
    } else if (_time.isAnimating) {
      _time.stop();
    }
  }

  void _onTick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) {
      _syncTime();
    }
  }

  @override
  void dispose() {
    _press.animation.removeListener(_onTick);
    _time.removeListener(_onTick);
    _press.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _setPressed(bool down) {
    if (!widget.interactive || !widget.enabled) {
      return;
    }
    if (down) {
      _press.down(reduceMotion: glassReduceMotion(context));
    } else {
      _press.up(reduceMotion: glassReduceMotion(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final blur = widget.blur ?? theme.blurSigma;
    final tintStrength = widget.tintStrength ?? theme.tintStrength;
    final baseTint = widget.tint ?? theme.tintColor;
    final tint = baseTint.withValues(alpha: baseTint.a * tintStrength);
    final refraction = widget.refraction ?? theme.refraction;
    final rim = widget.rimIntensity ?? theme.rimIntensity;
    final dispersion = widget.dispersion ?? theme.dispersion;
    final ior = widget.ior ?? theme.ior;
    final pressed = _press.value.clamp(0.0, 1.0);
    final scale = 1 - (1 - theme.pressScale) * pressed;
    final useShader = _shader != null;

    Widget content = widget.child;
    if (widget.alignment != null) {
      content = Align(alignment: widget.alignment!, child: content);
    }
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
    );

    Widget surface = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      clipBehavior: widget.clipBehavior,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (widget.material == GlassMaterial.clear && blur > 0)
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: const SizedBox.expand(),
              ),
            ),
          Positioned.fill(
            child: useShader
                ? CustomPaint(
                    painter: LiquidGlassShaderPainter(
                      shader: _shader!,
                      theme: theme,
                      radius: widget.radius,
                      tint: tint,
                      refraction: refraction,
                      rimIntensity: rim,
                      dispersion: dispersion,
                      ior: ior,
                      pressed: pressed,
                      time: _time.value * 8,
                    ),
                  )
                : CustomPaint(
                    painter: LiquidGlassRimPainter(
                      theme: theme,
                      radius: widget.radius,
                      tint: tint,
                      rimIntensity: rim,
                      dispersion: dispersion,
                      pressed: pressed,
                    ),
                  ),
          ),
          content,
        ],
      ),
    );

    if (widget.elevation > 0) {
      surface = DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape,
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: theme.isDark ? 0.45 : 0.16,
              ),
              blurRadius: widget.elevation * 2.4,
              offset: Offset(0, widget.elevation * 0.45),
            ),
          ],
        ),
        child: surface,
      );
    }

    surface = Transform.scale(scale: scale, child: surface);

    if (widget.width != null || widget.height != null) {
      surface = SizedBox(
        width: widget.width,
        height: widget.height,
        child: surface,
      );
    }

    final canPress = widget.onPressed != null || widget.interactive;
    if (canPress) {
      surface = MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
          onTapUp: widget.enabled
              ? (_) {
                  _setPressed(false);
                  widget.onPressed?.call();
                }
              : null,
          onTapCancel: widget.enabled ? () => _setPressed(false) : null,
          onLongPress: widget.enabled ? widget.onLongPress : null,
          child: surface,
        ),
      );
    }

    surface = Semantics(
      label: widget.semanticLabel,
      button: widget.semanticButton || widget.onPressed != null,
      enabled: widget.semanticEnabled ?? widget.enabled,
      toggled: widget.semanticToggled,
      child: surface,
    );

    return RepaintBoundary(child: surface);
  }
}

/// Thin alias matching the upstream `GlassLayer` building block.
class GlassLayer extends LiquidGlassSurface {
  const GlassLayer({
    super.key,
    required super.child,
    super.radius,
    super.blur,
    super.tint,
    super.tintStrength,
    super.refraction,
    super.rimIntensity,
    super.material,
    super.interactive,
    super.onPressed,
    super.padding,
    super.semanticLabel,
  });
}
