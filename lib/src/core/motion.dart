import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import 'tokens.dart';

/// Whether motion should be reduced for this build.
bool glassReduceMotion(BuildContext context) {
  return MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
}

/// A press-compression controller using the kit's press spring.
class GlassPressController {
  GlassPressController({required TickerProvider vsync})
      : _controller = AnimationController.unbounded(vsync: vsync);

  final AnimationController _controller;

  Animation<double> get animation => _controller;

  double get value => _controller.value;

  void dispose() => _controller.dispose();

  void down({required bool reduceMotion, double target = 1}) {
    if (reduceMotion) {
      _controller.value = target;
      return;
    }
    _controller.animateWith(
      SpringSimulation(GlassSprings.press, _controller.value, target, 0),
    );
  }

  void up({required bool reduceMotion}) {
    if (reduceMotion) {
      _controller.value = 0;
      return;
    }
    _controller.animateWith(
      SpringSimulation(GlassSprings.press, _controller.value, 0, 0),
    );
  }
}

/// Slides a 0–1 (or arbitrary) value with the kit's slide spring.
class GlassSlideController {
  GlassSlideController({required TickerProvider vsync, double initial = 0})
      : _controller = AnimationController.unbounded(vsync: vsync)
          ..value = initial;

  final AnimationController _controller;

  Animation<double> get animation => _controller;

  double get value => _controller.value;

  void dispose() => _controller.dispose();

  void to(double target, {required bool reduceMotion}) {
    if (reduceMotion) {
      _controller.value = target;
      return;
    }
    _controller.animateWith(
      SpringSimulation(GlassSprings.slide, _controller.value, target, 0),
    );
  }
}
