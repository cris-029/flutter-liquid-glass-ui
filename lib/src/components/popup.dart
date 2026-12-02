import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';

/// How a [GlassPopup] opens out of its anchor.
enum GlassPopupOpening { stretch, morph, grow }

/// Controller for a glass popup (select lists, menus, popovers).
class GlassPopupController extends ChangeNotifier {
  bool _open = false;
  bool get isOpen => _open;

  void open() {
    if (_open) {
      return;
    }
    _open = true;
    notifyListeners();
  }

  void close() {
    if (!_open) {
      return;
    }
    _open = false;
    notifyListeners();
  }

  void toggle() => _open ? close() : open();
}

/// A surface that swells out of [anchor] as one body of glass.
class GlassPopup extends StatefulWidget {
  const GlassPopup({
    super.key,
    required this.anchor,
    required this.surface,
    this.controller,
    this.opening = GlassPopupOpening.stretch,
    this.barrierDismissible = true,
  });

  final Widget anchor;
  final Widget surface;
  final GlassPopupController? controller;
  final GlassPopupOpening opening;
  final bool barrierDismissible;

  @override
  State<GlassPopup> createState() => _GlassPopupState();
}

class _GlassPopupState extends State<GlassPopup> {
  late final GlassPopupController _controller =
      widget.controller ?? GlassPopupController();
  OverlayEntry? _entry;
  final LayerLink _link = LayerLink();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_sync);
  }

  @override
  void didUpdateWidget(covariant GlassPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller &&
        widget.controller != null) {
      _controller.removeListener(_sync);
      // Keep using the original if a new one is passed after init — rare.
    }
  }

  void _sync() {
    if (_controller.isOpen) {
      _present();
    } else {
      _dismiss();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _present() {
    if (_entry != null) {
      return;
    }
    final reduce = glassReduceMotion(context);
    _entry = OverlayEntry(
      builder: (context) {
        final theme = LiquidGlassTheme.of(context);
        return Stack(
          children: [
            if (widget.barrierDismissible)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _controller.close,
                  child: const SizedBox.expand(),
                ),
              ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              offset: const Offset(0, 8),
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0.85, end: 1),
                duration: reduce
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.scale(
                      alignment: Alignment.topCenter,
                      scale: widget.opening == GlassPopupOpening.stretch
                          ? 0.94 + 0.06 * value
                          : value,
                      child: child,
                    ),
                  );
                },
                child: Material(
                  color: Colors.transparent,
                  child: LiquidGlassSurface(
                    radius: 18,
                    blur: 14,
                    tintStrength: theme.isDark ? 0.72 : 0.92,
                    elevation: 16,
                    child: widget.surface,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  void _dismiss() {
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _controller.removeListener(_sync);
    _dismiss();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(link: _link, child: widget.anchor);
  }
}
