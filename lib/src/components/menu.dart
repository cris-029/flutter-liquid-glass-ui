import 'package:material_ui/material_ui.dart';

import 'button.dart';
import 'dropdown_menu.dart';
import 'popup.dart';

/// Grow — a structured menu (groups, shortcuts, checkbox / radio items)
/// that grows out of its button on any side.
class GlassMenu extends StatefulWidget {
  const GlassMenu({
    super.key,
    required this.items,
    this.trigger,
    this.semanticLabel = 'Menu',
  });

  final List<Widget> items;
  final Widget? trigger;
  final String semanticLabel;

  @override
  State<GlassMenu> createState() => _GlassMenuState();
}

class _GlassMenuState extends State<GlassMenu> {
  final GlassPopupController _controller = GlassPopupController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassPopup(
      controller: _controller,
      opening: GlassPopupOpening.grow,
      anchor: widget.trigger ??
          GlassButton(
            onPressed: _controller.toggle,
            semanticLabel: widget.semanticLabel,
            child: const Icon(Icons.menu_rounded),
          ),
      surface: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.items,
          ),
        ),
      ),
    );
  }
}

/// Group heading inside a [GlassMenu].
class GlassMenuLabel extends StatelessWidget {
  const GlassMenuLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Checkbox row inside a [GlassMenu].
class GlassMenuCheckboxItem extends StatelessWidget {
  const GlassMenuCheckboxItem({
    super.key,
    required this.child,
    required this.checked,
    required this.onChanged,
  });

  final Widget child;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassDropdownMenuItem(
      onSelect: () => onChanged(!checked),
      icon: Icon(checked ? Icons.check_box : Icons.check_box_outline_blank),
      child: child,
    );
  }
}

/// Re-export familiar names so the Dart API mirrors the upstream catalog.
typedef GlassMenuItem = GlassDropdownMenuItem;
typedef GlassMenuSeparator = GlassDropdownMenuSeparator;
