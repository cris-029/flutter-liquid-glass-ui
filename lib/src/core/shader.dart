import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Loads `shaders/liquid_glass.frag` once. Headless / software test
/// environments typically fail to compile the shader; callers must use the
/// [BackdropFilter] + [CustomPainter] fallback when [isAvailable] is false.
class LiquidGlassShader {
  LiquidGlassShader._();

  static ui.FragmentProgram? _program;
  static bool _tried = false;
  static bool _available = false;
  static Future<void>? _loading;

  /// Whether a compiled fragment program is ready.
  static bool get isAvailable => _available && _program != null;

  /// Best-effort load. Never throws; failures disable the shader path.
  static Future<void> ensureLoaded() {
    if (_tried) {
      return Future<void>.value();
    }
    return _loading ??= _load();
  }

  static Future<void> _load() async {
    _tried = true;
    try {
      _program = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      _available = true;
    } catch (_) {
      _program = null;
      _available = false;
    }
  }

  /// For tests that want to force the fallback path.
  @visibleForTesting
  static void debugReset({bool? available}) {
    _program = null;
    _tried = available != null;
    _available = available ?? false;
    _loading = null;
  }

  static ui.FragmentShader? createShader() {
    final program = _program;
    if (!_available || program == null) {
      return null;
    }
    return program.fragmentShader();
  }
}

/// Paints the refractive / specular overlay with a fragment shader.
class LiquidGlassShaderPainter extends CustomPainter {
  LiquidGlassShaderPainter({
    required this.shader,
    required this.theme,
    required this.radius,
    required this.tint,
    required this.refraction,
    required this.rimIntensity,
    required this.dispersion,
    required this.ior,
    required this.pressed,
    required this.time,
  });

  final ui.FragmentShader shader;
  final LiquidGlassThemeData theme;
  final double radius;
  final Color tint;
  final double refraction;
  final double rimIntensity;
  final double dispersion;
  final double ior;
  final double pressed;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, tint.r)
      ..setFloat(3, tint.g)
      ..setFloat(4, tint.b)
      ..setFloat(5, tint.a)
      ..setFloat(6, radius)
      ..setFloat(7, 0)
      ..setFloat(8, refraction)
      ..setFloat(9, rimIntensity)
      ..setFloat(10, dispersion)
      ..setFloat(11, ior)
      ..setFloat(12, pressed)
      ..setFloat(13, time)
      ..setFloat(14, theme.isDark ? 1.0 : 0.0)
      ..setFloat(15, 0);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant LiquidGlassShaderPainter oldDelegate) {
    return oldDelegate.tint != tint ||
        oldDelegate.radius != radius ||
        oldDelegate.refraction != refraction ||
        oldDelegate.rimIntensity != rimIntensity ||
        oldDelegate.dispersion != dispersion ||
        oldDelegate.ior != ior ||
        oldDelegate.pressed != pressed ||
        oldDelegate.time != time ||
        oldDelegate.theme != theme;
  }
}
