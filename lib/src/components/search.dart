import 'package:material_ui/material_ui.dart';

import '../core/surface.dart';
import '../core/theme.dart';

/// One result in a [GlassSearch] layer.
@immutable
class GlassSearchItem {
  const GlassSearchItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });

  final Object value;
  final String label;
  final String? subtitle;
  final Widget? icon;
}

/// A searchable source inside [GlassSearch].
@immutable
class GlassSearchLayer {
  const GlassSearchLayer({
    required this.value,
    required this.label,
    this.icon,
    this.items,
    this.search,
  });

  final String value;
  final String label;
  final Widget? icon;
  final List<GlassSearchItem>? items;
  final Future<List<GlassSearchItem>> Function(String query)? search;
}

/// Find — one field that searches several layers at once.
class GlassSearch extends StatefulWidget {
  const GlassSearch({
    super.key,
    required this.layers,
    this.onAction,
    this.placeholder = 'Search',
    this.label,
  });

  final List<GlassSearchLayer> layers;
  final void Function(GlassSearchItem item, GlassSearchLayer layer)? onAction;
  final String placeholder;
  final String? label;

  @override
  State<GlassSearch> createState() => _GlassSearchState();
}

class _GlassSearchState extends State<GlassSearch> {
  final TextEditingController _text = TextEditingController();
  final Map<String, List<GlassSearchItem>> _async = {};
  bool _open = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _onQuery(String query) async {
    setState(() => _open = query.isNotEmpty);
    for (final layer in widget.layers) {
      final search = layer.search;
      if (search == null) {
        continue;
      }
      final results = await search(query);
      if (!mounted || _text.text != query) {
        continue;
      }
      setState(() => _async[layer.value] = results);
    }
  }

  List<GlassSearchItem> _itemsFor(GlassSearchLayer layer, String query) {
    final q = query.toLowerCase();
    final local = (layer.items ?? const <GlassSearchItem>[])
        .where((item) =>
            q.isEmpty ||
            item.label.toLowerCase().contains(q) ||
            (item.subtitle?.toLowerCase().contains(q) ?? false))
        .toList();
    final remote = _async[layer.value] ?? const <GlassSearchItem>[];
    return [...local, ...remote];
  }

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    final query = _text.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
        LiquidGlassSurface(
          radius: 16,
          height: 48,
          tintStrength: 0.45,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          semanticLabel: widget.label ?? widget.placeholder,
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.mutedForegroundColor),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _text,
                  onChanged: _onQuery,
                  style: TextStyle(color: theme.foregroundColor, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: widget.placeholder,
                    hintStyle: TextStyle(color: theme.mutedForegroundColor),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LiquidGlassSurface(
              radius: 16,
              tintStrength: 0.85,
              elevation: 10,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final layer in widget.layers) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                        child: Text(
                          layer.label.toUpperCase(),
                          style: TextStyle(
                            color: theme.mutedForegroundColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      for (final item in _itemsFor(layer, query))
                        ListTile(
                          dense: true,
                          leading: item.icon,
                          title: Text(item.label),
                          subtitle: item.subtitle == null
                              ? null
                              : Text(item.subtitle!),
                          onTap: () => widget.onAction?.call(item, layer),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
