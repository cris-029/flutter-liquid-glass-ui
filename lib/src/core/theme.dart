import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Clear glass bends what sits behind it; tinted glass takes [tintColor].
enum GlassMaterial { clear, tinted }

/// Visual configuration for Liquid Glass, used as a [ThemeExtension] and
/// provided through the [LiquidGlassTheme] inherited widget.
@immutable
class LiquidGlassThemeData extends ThemeExtension<LiquidGlassThemeData> {
  const LiquidGlassThemeData({
    required this.brightness,
    required this.tintColor,
    required this.tintStrength,
    required this.refraction,
    required this.ior,
    required this.rimIntensity,
    required this.blurSigma,
    required this.dispersion,
    required this.pressScale,
    required this.accentColor,
    required this.foregroundColor,
    required this.mutedForegroundColor,
  });

  factory LiquidGlassThemeData.light({
    Color? tintColor,
    Color? accentColor,
  }) {
    return LiquidGlassThemeData(
      brightness: Brightness.light,
      tintColor: tintColor ?? const Color(0xF2FFFFFF),
      tintStrength: 0.85,
      refraction: 1.0,
      ior: 1.45,
      rimIntensity: 1.0,
      blurSigma: 3.0,
      dispersion: 0.35,
      pressScale: 0.97,
      accentColor: accentColor ?? const Color(kGlassAccentValue),
      foregroundColor: const Color(0xFF111118),
      mutedForegroundColor: const Color(0xFF5C5C68),
    );
  }

  factory LiquidGlassThemeData.dark({
    Color? tintColor,
    Color? accentColor,
  }) {
    return LiquidGlassThemeData(
      brightness: Brightness.dark,
      tintColor: tintColor ?? const Color(0xA614141A),
      tintStrength: 0.62,
      refraction: 1.0,
      ior: 1.45,
      rimIntensity: 1.15,
      blurSigma: 3.0,
      dispersion: 0.45,
      pressScale: 0.97,
      accentColor: accentColor ?? const Color(kGlassAccentValue),
      foregroundColor: const Color(0xFFF4F4F7),
      mutedForegroundColor: const Color(0xFFA0A0AB),
    );
  }

  factory LiquidGlassThemeData.fromBrightness(
    Brightness brightness, {
    Color? tintColor,
    Color? accentColor,
  }) {
    return brightness == Brightness.dark
        ? LiquidGlassThemeData.dark(tintColor: tintColor, accentColor: accentColor)
        : LiquidGlassThemeData.light(tintColor: tintColor, accentColor: accentColor);
  }

  /// Light or dark glass recipe.
  final Brightness brightness;

  /// Equivalent of `--glass-tint`.
  final Color tintColor;

  /// How much [tintColor] covers the backdrop (0–1).
  final double tintStrength;

  /// Strength of the refractive overlay (0–2 typical).
  final double refraction;

  /// Index of refraction used by the fragment shader.
  final double ior;

  /// Specular rim highlight intensity.
  final double rimIntensity;

  /// Frosted blur sigma for [BackdropFilter] (CSS `blur()` px equivalent).
  final double blurSigma;

  /// Chromatic dispersion along the rim.
  final double dispersion;

  /// Interactive press-compression scale (e.g. 0.97).
  final double pressScale;

  /// Fill color for switch, checkbox and slider.
  final Color accentColor;

  /// Primary text/icon color on glass.
  final Color foregroundColor;

  /// Secondary text color on glass.
  final Color mutedForegroundColor;

  bool get isDark => brightness == Brightness.dark;

  @override
  LiquidGlassThemeData copyWith({
    Brightness? brightness,
    Color? tintColor,
    double? tintStrength,
    double? refraction,
    double? ior,
    double? rimIntensity,
    double? blurSigma,
    double? dispersion,
    double? pressScale,
    Color? accentColor,
    Color? foregroundColor,
    Color? mutedForegroundColor,
  }) {
    return LiquidGlassThemeData(
      brightness: brightness ?? this.brightness,
      tintColor: tintColor ?? this.tintColor,
      tintStrength: tintStrength ?? this.tintStrength,
      refraction: refraction ?? this.refraction,
      ior: ior ?? this.ior,
      rimIntensity: rimIntensity ?? this.rimIntensity,
      blurSigma: blurSigma ?? this.blurSigma,
      dispersion: dispersion ?? this.dispersion,
      pressScale: pressScale ?? this.pressScale,
      accentColor: accentColor ?? this.accentColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      mutedForegroundColor: mutedForegroundColor ?? this.mutedForegroundColor,
    );
  }

  @override
  LiquidGlassThemeData lerp(ThemeExtension<LiquidGlassThemeData>? other, double t) {
    if (other is! LiquidGlassThemeData) {
      return this;
    }
    return LiquidGlassThemeData(
      brightness: t < 0.5 ? brightness : other.brightness,
      tintColor: Color.lerp(tintColor, other.tintColor, t)!,
      tintStrength: lerpDouble(tintStrength, other.tintStrength, t)!,
      refraction: lerpDouble(refraction, other.refraction, t)!,
      ior: lerpDouble(ior, other.ior, t)!,
      rimIntensity: lerpDouble(rimIntensity, other.rimIntensity, t)!,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t)!,
      dispersion: lerpDouble(dispersion, other.dispersion, t)!,
      pressScale: lerpDouble(pressScale, other.pressScale, t)!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      foregroundColor: Color.lerp(foregroundColor, other.foregroundColor, t)!,
      mutedForegroundColor:
          Color.lerp(mutedForegroundColor, other.mutedForegroundColor, t)!,
    );
  }
}

/// Inherited configuration. Falls back to the [ThemeExtension], then to a
/// brightness-derived default.
class LiquidGlassTheme extends InheritedWidget {
  const LiquidGlassTheme({
    super.key,
    required this.data,
    required super.child,
  });

  final LiquidGlassThemeData data;

  /// Resolves theme data from the nearest [LiquidGlassTheme], then the
  /// [ThemeExtension], then a default for the current [Theme] brightness.
  static LiquidGlassThemeData of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<LiquidGlassTheme>();
    if (inherited != null) {
      return inherited.data;
    }
    final ext = Theme.of(context).extension<LiquidGlassThemeData>();
    if (ext != null) {
      return ext;
    }
    return LiquidGlassThemeData.fromBrightness(Theme.of(context).brightness);
  }

  /// Wraps [child] with both the inherited widget and a [ThemeExtension].
  static Widget scope({
    Key? key,
    required LiquidGlassThemeData data,
    required Widget child,
  }) {
    return LiquidGlassTheme(
      key: key,
      data: data,
      child: _ThemeExtensionHook(data: data, child: child),
    );
  }

  @override
  bool updateShouldNotify(LiquidGlassTheme oldWidget) => data != oldWidget.data;
}

class _ThemeExtensionHook extends StatelessWidget {
  const _ThemeExtensionHook({required this.data, required this.child});

  final LiquidGlassThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(extensions: [data]),
      child: child,
    );
  }
}
