import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';
import '../core/tokens.dart';

enum GlassSlideState { idle, pending, success, error }

enum GlassSlideSize { sm, md, lg }

/// Drag — drag the glass thumb to the end to confirm a deliberate action.
class GlassSlideToConfirm extends StatefulWidget {
  const GlassSlideToConfirm({
    super.key,
    required this.child,
    required this.onConfirm,
    this.onConfirmError,
    this.pendingLabel = 'Sending',
    this.successLabel = 'Sent',
    this.errorLabel = 'Failed',
    this.threshold = 0.85,
    this.resetAfter,
    this.hint = true,
    this.fill = true,
    this.disabled = false,
    this.size = GlassSlideSize.md,
    this.fillColor,
  });

  /// Instruction shown on the track (a string in the upstream API).
  final String child;
  final Future<void> Function() onConfirm;
  final void Function(Object error, StackTrace stack)? onConfirmError;
  final String pendingLabel;
  final String successLabel;
  final String errorLabel;
  final double threshold;
  final Duration? resetAfter;
  final bool hint;
  final bool fill;
  final bool disabled;
  final GlassSlideSize size;
  final Color? fillColor;

  @override
  State<GlassSlideToConfirm> createState() => _GlassSlideToConfirmState();
}

class _GlassSlideToConfirmState extends State<GlassSlideToConfirm>
    with TickerProviderStateMixin {
  late final AnimationController _pos;
  late final AnimationController _hint;
  GlassSlideState _state = GlassSlideState.idle;

  @override
  void initState() {
    super.initState();
    _pos = AnimationController.unbounded(vsync: this);
    _hint = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pos.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    if (widget.hint) {
      _hint.repeat(reverse: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (glassReduceMotion(context) || !widget.hint || _state != GlassSlideState.idle) {
      if (_hint.isAnimating) {
        _hint.stop();
      }
    } else if (widget.hint && !_hint.isAnimating) {
      _hint.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    _hint.dispose();
    super.dispose();
  }

  double get _height => switch (widget.size) {
        GlassSlideSize.sm => 48,
        GlassSlideSize.md => 56,
        GlassSlideSize.lg => 64,
      };

  Future<void> _confirm() async {
    setState(() => _state = GlassSlideState.pending);
    _hint.stop();
    try {
      await widget.onConfirm();
      if (!mounted) {
        return;
      }
      setState(() => _state = GlassSlideState.success);
      final reset = widget.resetAfter;
      if (reset != null && reset > Duration.zero) {
        await Future<void>.delayed(reset);
        if (mounted) {
          _reset();
        }
      }
    } catch (error, stack) {
      widget.onConfirmError?.call(error, stack);
      if (mounted) {
        setState(() => _state = GlassSlideState.error);
        _snapTo(0);
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (mounted) {
          _reset();
        }
      }
    }
  }

  void _reset() {
    _state = GlassSlideState.idle;
    _snapTo(0);
    if (widget.hint && !glassReduceMotion(context)) {
      _hint.repeat(reverse: true);
    }
    setState(() {});
  }

  void _snapTo(double target) {
    if (glassReduceMotion(context)) {
      _pos.value = target;
      return;
    }
    _pos.animateWith(SpringSimulation(GlassSprings.slide, _pos.value, target, 0));
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final fill = widget.fillColor ?? theme.accentColor;
    final thumb = _height - 8;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final travel = (width - thumb - 8).clamp(1, width);
        final hint = (_state == GlassSlideState.idle && widget.hint)
            ? _hint.value * 0.08
            : 0.0;
        final t = (_pos.value + hint).clamp(0.0, 1.0);
        final label = switch (_state) {
          GlassSlideState.idle => widget.child,
          GlassSlideState.pending => widget.pendingLabel,
          GlassSlideState.success => widget.successLabel,
          GlassSlideState.error => widget.errorLabel,
        };

        return Semantics(
          button: true,
          enabled: !widget.disabled && _state == GlassSlideState.idle,
          label: widget.child,
          value: label,
          child: SizedBox(
            height: _height,
            width: width,
            child: LiquidGlassSurface(
              radius: _height / 2,
              tintStrength: 0.4,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.fill)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: _height,
                        width: 4 + t * width,
                        decoration: BoxDecoration(
                          color: fill.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(_height / 2),
                        ),
                      ),
                    ),
                  Text(
                    label,
                    style: TextStyle(
                      color: theme.foregroundColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_state == GlassSlideState.idle ||
                      _state == GlassSlideState.error)
                    Positioned(
                      left: 4 + t * travel,
                      top: 4,
                      child: GestureDetector(
                        onHorizontalDragUpdate: widget.disabled
                            ? null
                            : (details) {
                                final next =
                                    (_pos.value + details.delta.dx / travel)
                                        .clamp(0.0, 1.0);
                                _pos.value = next;
                              },
                        onHorizontalDragEnd: widget.disabled
                            ? null
                            : (_) {
                                if (_pos.value >= widget.threshold) {
                                  _pos.value = 1;
                                  _confirm();
                                } else {
                                  _snapTo(0);
                                }
                              },
                        child: LiquidGlassSurface(
                          radius: thumb / 2,
                          width: thumb,
                          height: thumb,
                          material: GlassMaterial.clear,
                          tintStrength: 0.4,
                          elevation: 4,
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: theme.foregroundColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
