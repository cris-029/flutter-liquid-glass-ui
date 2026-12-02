import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'button.dart';
import 'popup.dart';

/// One option in a [GlassSelect].
@immutable
class GlassSelectOption<T> {
  const GlassSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Stretch — a select whose list opens out of its button as one body of glass.
class GlassSelect<T> extends StatefulWidget {
  const GlassSelect({
    super.key,
    required this.options,
    required this.onChanged,
    this.value,
    this.label,
    this.placeholder = 'Select',
  });

  final List<GlassSelectOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final String placeholder;

  @override
  State<GlassSelect<T>> createState() => _GlassSelectState<T>();
}

class _GlassSelectState<T> extends State<GlassSelect<T>> {
  final GlassPopupController _controller = GlassPopupController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _caption {
    if (widget.value == null) {
      return widget.placeholder;
    }
    for (final option in widget.options) {
      if (option.value == widget.value) {
        return option.label;
      }
    }
    return widget.placeholder;
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              widget.label!,
              style: TextStyle(
                color: theme.mutedForegroundColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        GlassPopup(
          controller: _controller,
          opening: GlassPopupOpening.stretch,
          anchor: GlassButton(
            onPressed: _controller.toggle,
            semanticLabel: widget.label ?? 'Select',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_caption),
                const SizedBox(width: 8),
                const Icon(Icons.expand_more_rounded, size: 18),
              ],
            ),
          ),
          surface: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200, maxHeight: 280),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 6),
              shrinkWrap: true,
              children: [
                for (final option in widget.options)
                  _SelectTile<T>(
                    option: option,
                    selected: option.value == widget.value,
                    onTap: () {
                      widget.onChanged(option.value);
                      _controller.close();
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectTile<T> extends StatelessWidget {
  const _SelectTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final GlassSelectOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: TextStyle(
                  color: theme.foregroundColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 16, color: theme.accentColor),
          ],
        ),
      ),
    );
  }
}
