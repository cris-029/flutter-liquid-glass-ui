import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'button.dart';
import 'popup.dart';

/// Unfold — a small surface its button unfolds into.
class GlassPopover extends StatefulWidget {
  const GlassPopover({
    super.key,
    required this.trigger,
    required this.child,
    this.title,
    this.description,
  });

  final Widget trigger;
  final Widget child;
  final Widget? title;
  final Widget? description;

  @override
  State<GlassPopover> createState() => _GlassPopoverState();
}

class _GlassPopoverState extends State<GlassPopover> {
  final GlassPopupController _controller = GlassPopupController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return GlassPopup(
      controller: _controller,
      opening: GlassPopupOpening.morph,
      anchor: GestureDetector(
        onTap: _controller.toggle,
        child: widget.trigger,
      ),
      surface: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.title != null)
                DefaultTextStyle(
                  style: TextStyle(
                    color: theme.foregroundColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  child: widget.title!,
                ),
              if (widget.description != null) ...[
                const SizedBox(height: 4),
                DefaultTextStyle(
                  style: TextStyle(
                    color: theme.mutedForegroundColor,
                    fontSize: 13,
                  ),
                  child: widget.description!,
                ),
              ],
              if (widget.title != null || widget.description != null)
                const SizedBox(height: 10),
              widget.child,
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: GlassButton(
                  size: GlassButtonSize.sm,
                  onPressed: _controller.close,
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
