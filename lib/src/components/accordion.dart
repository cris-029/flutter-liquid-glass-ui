import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';

enum GlassAccordionVariant { pills, tiles }

/// Part — glass tiles or pills that part to reveal an answer.
class GlassAccordion extends StatefulWidget {
  const GlassAccordion({
    super.key,
    required this.children,
    this.variant = GlassAccordionVariant.pills,
    this.multiple = false,
    this.collapsible = true,
    this.bounce = true,
    this.initialValues = const <String>{},
    this.tint,
  });

  final List<GlassAccordionItem> children;
  final GlassAccordionVariant variant;
  final bool multiple;
  final bool collapsible;
  final bool bounce;
  final Set<String> initialValues;
  final double? tint;

  @override
  State<GlassAccordion> createState() => _GlassAccordionState();
}

class _GlassAccordionState extends State<GlassAccordion> {
  late final Set<String> _open = {...widget.initialValues};

  void _toggle(String value) {
    setState(() {
      final isOpen = _open.contains(value);
      if (isOpen) {
        if (widget.collapsible) {
          _open.remove(value);
        }
      } else {
        if (!widget.multiple) {
          _open.clear();
        }
        _open.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gap = widget.variant == GlassAccordionVariant.tiles ? 10.0 : 8.0;
    return Column(
      children: [
        for (var i = 0; i < widget.children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          _AccordionTile(
            item: widget.children[i],
            open: _open.contains(widget.children[i].value),
            variant: widget.variant,
            bounce: widget.bounce,
            tint: widget.tint,
            onToggle: () => _toggle(widget.children[i].value),
          ),
        ],
      ],
    );
  }
}

/// One row of a [GlassAccordion].
class GlassAccordionItem {
  const GlassAccordionItem({
    required this.value,
    required this.trigger,
    required this.content,
  });

  final String value;
  final Widget trigger;
  final Widget content;
}

class _AccordionTile extends StatelessWidget {
  const _AccordionTile({
    required this.item,
    required this.open,
    required this.variant,
    required this.bounce,
    required this.tint,
    required this.onToggle,
  });

  final GlassAccordionItem item;
  final bool open;
  final GlassAccordionVariant variant;
  final bool bounce;
  final double? tint;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final reduce = glassReduceMotion(context);
    final duration = reduce
        ? Duration.zero
        : Duration(milliseconds: bounce ? 450 : 280);
    const curve = Curves.easeOutCubic;
    return LiquidGlassSurface(
      radius: variant == GlassAccordionVariant.tiles ? 18 : 22,
      tintStrength: tint ?? 0.6,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: DefaultTextStyle(
                        style: TextStyle(
                          color: theme.foregroundColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        child: item.trigger,
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: duration,
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: theme.foregroundColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (reduce)
            open
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DefaultTextStyle(
                      style: TextStyle(
                        color: theme.mutedForegroundColor,
                        height: 1.4,
                      ),
                      child: item.content,
                    ),
                  )
                : const SizedBox.shrink()
          else
            ClipRect(
              child: AnimatedAlign(
                duration: duration,
                curve: curve,
                heightFactor: open ? 1 : 0,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: theme.mutedForegroundColor,
                      height: 1.4,
                    ),
                    child: item.content,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
