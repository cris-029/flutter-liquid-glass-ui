import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'button.dart';
import 'popup.dart';

/// Open — a menu of actions that swells out of a button.
class GlassDropdownMenu extends StatefulWidget {
  const GlassDropdownMenu({
    super.key,
    required this.items,
    this.trigger,
    this.semanticLabel = 'Menu',
  });

  final List<Widget> items;
  final Widget? trigger;
  final String semanticLabel;

  @override
  State<GlassDropdownMenu> createState() => _GlassDropdownMenuState();
}

class _GlassDropdownMenuState extends State<GlassDropdownMenu> {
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
      opening: GlassPopupOpening.stretch,
      anchor: widget.trigger ??
          GlassButton(
            onPressed: _controller.toggle,
            semanticLabel: widget.semanticLabel,
            child: const Icon(Icons.more_horiz_rounded),
          ),
      surface: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in widget.items)
                _MenuScope(
                  close: _controller.close,
                  child: item,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuScope extends InheritedWidget {
  const _MenuScope({required this.close, required super.child});

  final VoidCallback close;

  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MenuScope>()?.close;

  @override
  bool updateShouldNotify(_MenuScope oldWidget) => close != oldWidget.close;
}

/// One action in a [GlassDropdownMenu] or [GlassMenu].
class GlassDropdownMenuItem extends StatelessWidget {
  const GlassDropdownMenuItem({
    super.key,
    required this.child,
    required this.onSelect,
    this.destructive = false,
    this.shortcut,
    this.icon,
  });

  final Widget child;
  final VoidCallback onSelect;
  final bool destructive;
  final String? shortcut;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final color = destructive ? const Color(0xFFFF453A) : theme.foregroundColor;
    return InkWell(
      onTap: () {
        onSelect();
        _MenuScope.of(context)?.call();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: DefaultTextStyle(
          style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 14),
          child: IconTheme(
            data: IconThemeData(color: color, size: 16),
            child: Row(
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                Expanded(child: child),
                if (shortcut != null)
                  Text(
                    shortcut!,
                    style: TextStyle(
                      color: theme.mutedForegroundColor,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline divider in a glass menu.
class GlassDropdownMenuSeparator extends StatelessWidget {
  const GlassDropdownMenuSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: theme.foregroundColor.withValues(alpha: 0.12),
    );
  }
}
