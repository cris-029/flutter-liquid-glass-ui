/// Physics and optics tokens ported from `bilalgursen/liquid-glass` `engine.ts`.
/// These numbers define the look — do not tune them casually.
library;

import 'package:flutter/physics.dart';

/// Kit accent used by Switch, Checkbox and RangeSlider fills.
const int kGlassAccentValue = 0xFF0A84FF;

/// Press glow (GLOW).
abstract final class GlassGlow {
  static const double amount = 3.55;
  static const int stack = 3;
  static const double select = 0.45;
  static const double reach = 1.65;
  static const double spread = 3;
  static const double hold = 0.2;
  static const double riseSpeed = 60;
  static const double fadeSpeed = 5.5;
  static const double halo = 0.35;
}

/// Under-pointer light (LIGHT).
abstract final class GlassLight {
  static const bool on = true;
  static const double strength = 0.3;
  static const double strengthDark = 0.16;
  static const double press = 1;
  static const double size = 0.9;
  static const double sizeMin = 36;
  static const double sizeMax = 180;
  static const double rise = 0.24;
  static const double riseBounce = 0.2;
  static const double fade = 0.42;
}

/// Spring frequencies (omega) and damping ratios (zeta) from SPRINGS.
abstract final class GlassSprings {
  static const double pressOmega = 16;
  static const double pressZeta = 0.6;
  static const double hoverXOmega = 17;
  static const double hoverXZeta = 0.42;
  static const double hoverYOmega = 12;
  static const double hoverYZeta = 0.34;
  static const double dropletOutOmega = 5;
  static const double dropletOutZeta = 0.72;
  static const double dropletInOmega = 13;
  static const double dropletInZeta = 0.7;
  static const double slideOmega = 14;
  static const double slideZeta = 0.75;
  static const double dragOmega = 40;
  static const double dragZeta = 0.999;

  static SpringDescription of({
    required double omega,
    required double zeta,
    double mass = 1,
  }) {
    return SpringDescription(
      mass: mass,
      stiffness: omega * omega * mass,
      damping: 2 * zeta * omega * mass,
    );
  }

  static SpringDescription get press => of(omega: pressOmega, zeta: pressZeta);
  static SpringDescription get slide => of(omega: slideOmega, zeta: slideZeta);
  static SpringDescription get drag => of(omega: dragOmega, zeta: dragZeta);
  static SpringDescription get dropletOut =>
      of(omega: dropletOutOmega, zeta: dropletOutZeta);
  static SpringDescription get dropletIn =>
      of(omega: dropletInOmega, zeta: dropletInZeta);
  static SpringDescription get hoverX =>
      of(omega: hoverXOmega, zeta: hoverXZeta);
  static SpringDescription get hoverY =>
      of(omega: hoverYOmega, zeta: hoverYZeta);
}

/// Pull / rubber-band (PULL).
abstract final class GlassPull {
  static const bool on = true;
  static const double resistance = 0.55;
  static const double release = 0.5;
  static const double releaseBounce = 0.42;
  static const double smallUntil = 72;

  /// A rubber band: a short pull follows almost one to one, a long one nears [limit].
  static double rubberBand(
    double offset,
    double limit, [
    double bandResistance = resistance,
  ]) {
    if (!(limit > 0)) {
      return 0;
    }
    final sign = offset < 0 ? -1.0 : 1.0;
    return sign *
        limit *
        (1 - 1 / ((offset.abs() * bandResistance) / limit + 1));
  }
}
