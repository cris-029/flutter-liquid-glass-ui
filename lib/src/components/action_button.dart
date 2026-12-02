import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import 'button.dart';

/// Async action states for [GlassActionButton].
enum GlassActionState { idle, pending, success }

/// Merge — an async action button whose trailing droplet melts into the body
/// when pressed and stays merged through pending → success.
class GlassActionButton extends StatefulWidget {
  const GlassActionButton({
    super.key,
    required this.child,
    required this.onAction,
    this.onActionError,
    this.pendingLabel,
    this.successLabel,
    this.resetAfter,
    this.resetKey,
    this.icon,
    this.material = GlassMaterial.tinted,
    this.size = GlassButtonSize.md,
    this.tint,
    this.enabled = true,
  });

  final Widget child;
  final Future<void> Function() onAction;
  final void Function(Object error, StackTrace stack)? onActionError;
  final Widget? pendingLabel;
  final Widget? successLabel;
  final Duration? resetAfter;
  final Object? resetKey;
  final Widget? icon;
  final GlassMaterial material;
  final GlassButtonSize size;
  final double? tint;
  final bool enabled;

  @override
  State<GlassActionButton> createState() => _GlassActionButtonState();
}

class _GlassActionButtonState extends State<GlassActionButton>
    with SingleTickerProviderStateMixin {
  GlassActionState _state = GlassActionState.idle;
  late final AnimationController _merge;

  @override
  void initState() {
    super.initState();
    _merge = AnimationController.unbounded(vsync: this);
    _merge.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant GlassActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey != widget.resetKey) {
      _goIdle();
    }
  }

  @override
  void dispose() {
    _merge.dispose();
    super.dispose();
  }

  void _animateMerge(bool merged) {
    final target = merged ? 1.0 : 0.0;
    if (glassReduceMotion(context)) {
      _merge.value = target;
      return;
    }
    final spring = merged ? GlassSprings.dropletIn : GlassSprings.dropletOut;
    _merge.animateWith(SpringSimulation(spring, _merge.value, target, 0));
  }

  void _goIdle() {
    _state = GlassActionState.idle;
    _animateMerge(false);
    setState(() {});
  }

  Future<void> _run() async {
    if (_state != GlassActionState.idle || !widget.enabled) {
      return;
    }
    setState(() => _state = GlassActionState.pending);
    _animateMerge(true);
    try {
      await widget.onAction();
      if (!mounted) {
        return;
      }
      setState(() => _state = GlassActionState.success);
      final reset = widget.resetAfter;
      if (reset != null && reset > Duration.zero) {
        await Future<void>.delayed(reset);
        if (mounted) {
          _goIdle();
        }
      }
    } catch (error, stack) {
      widget.onActionError?.call(error, stack);
      if (mounted) {
        _goIdle();
      }
    }
  }

  double get _height => switch (widget.size) {
        GlassButtonSize.sm => 32,
        GlassButtonSize.md => 40,
        GlassButtonSize.lg => 48,
        GlassButtonSize.xl => 56,
      };

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final t = _merge.value.clamp(0.0, 1.0);
    final Widget label = switch (_state) {
      GlassActionState.idle => widget.child,
      GlassActionState.pending =>
        widget.pendingLabel ?? widget.child,
      GlassActionState.success =>
        widget.successLabel ?? widget.child,
    };
    final icon = switch (_state) {
      GlassActionState.pending => SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: theme.foregroundColor,
          ),
        ),
      GlassActionState.success => Icon(
          Icons.check_rounded,
          size: 18,
          color: theme.foregroundColor,
        ),
      GlassActionState.idle =>
        widget.icon ?? Icon(Icons.arrow_forward_rounded, size: 18, color: theme.foregroundColor),
    };

    return LiquidGlassSurface(
      radius: _height / 2,
      height: _height,
      material: widget.material,
      tintStrength: widget.tint,
      interactive: _state == GlassActionState.idle,
      enabled: widget.enabled && _state == GlassActionState.idle,
      onPressed: _state == GlassActionState.idle ? _run : null,
      semanticButton: true,
      semanticLabel: 'Action',
      padding: const EdgeInsets.only(left: 16, right: 6),
      alignment: Alignment.center,
      elevation: 4,
      child: DefaultTextStyle(
        style: TextStyle(
          color: theme.foregroundColor,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: label),
            SizedBox(width: 8 + (1 - t) * 8),
            Transform.translate(
              offset: Offset((1 - t) * 6, 0),
              child: Transform.scale(
                scale: 0.86 + 0.14 * t,
                child: icon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
