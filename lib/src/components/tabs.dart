import 'package:material_ui/material_ui.dart';

import '../core/surface.dart';
import '../core/theme.dart';
import 'lens.dart';

/// One option in a [GlassTabs] control.
@immutable
class GlassTabOption<T> {
  const GlassTabOption({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  final T value;
  final Widget label;
  final Widget? icon;
  final String? semanticLabel;
}

/// Travel — tabs whose selection travels as a magnifying glass lens.
class GlassTabs<T> extends StatelessWidget {
  const GlassTabs({
    super.key,
    required this.options,
    required this.value,
    required this.onValueChange,
    required this.semanticLabel,
    this.size = GlassTabsSize.md,
  });

  final List<GlassTabOption<T>> options;
  final T? value;
  final ValueChanged<T> onValueChange;
  final String semanticLabel;
  final GlassTabsSize size;

  double get _height => switch (size) {
        GlassTabsSize.sm => 32,
        GlassTabsSize.md => 40,
        GlassTabsSize.lg => 48,
      };

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final index = value == null
        ? -1
        : options.indexWhere((o) => o.value == value);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: LiquidGlassSurface(
        radius: _height / 2,
        height: _height,
        tintStrength: 0.45,
        padding: const EdgeInsets.all(3),
        child: DefaultTextStyle(
          style: TextStyle(
            color: theme.foregroundColor,
            fontWeight: FontWeight.w600,
            fontSize: size == GlassTabsSize.sm ? 12 : 14,
          ),
          child: IconTheme(
            data: IconThemeData(color: theme.foregroundColor, size: 16),
            child: GlassLens(
              itemCount: options.length,
              activeIndex: index < 0 ? 0 : index,
              visible: index >= 0,
              radius: _height / 2 - 3,
              child: Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: _TabItem<T>(
                        option: option,
                        selected: option.value == value,
                        onSelect: () => onValueChange(option.value),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum GlassTabsSize { sm, md, lg }

class _TabItem<T> extends StatelessWidget {
  const _TabItem({
    required this.option,
    required this.selected,
    required this.onSelect,
  });

  final GlassTabOption<T> option;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: option.semanticLabel,
      onTap: onSelect,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelect,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (option.icon != null) ...[
                option.icon!,
                const SizedBox(width: 6),
              ],
              Flexible(child: option.label),
            ],
          ),
        ),
      ),
    );
  }
}
