import 'package:material_ui/material_ui.dart';
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';

void main() => runApp(const ShowcaseApp());

class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key});

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  var _brightness = Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final glass = LiquidGlassThemeData.fromBrightness(_brightness);
    final isDark = _brightness == Brightness.dark;
    return LiquidGlassTheme.scope(
      data: glass,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Liquid Glass UI',
        theme: ThemeData(
          brightness: _brightness,
          useMaterial3: true,
          scaffoldBackgroundColor:
              isDark ? const Color(0xFF0A0A0C) : const Color(0xFFE8EAF0),
          extensions: <ThemeExtension<dynamic>>[glass],
        ),
        home: ShowcaseHome(
          brightness: _brightness,
          onToggleTheme: () {
            setState(() {
              _brightness =
                  isDark ? Brightness.light : Brightness.dark;
            });
          },
        ),
      ),
    );
  }
}

class ShowcaseHome extends StatefulWidget {
  const ShowcaseHome({
    super.key,
    required this.brightness,
    required this.onToggleTheme,
  });

  final Brightness brightness;
  final VoidCallback onToggleTheme;

  @override
  State<ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<ShowcaseHome> {
  var _tab = 'day';
  var _on = true;
  var _checked = true;
  var _volume = 6.0;
  String? _chamber = 'a';

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.isDark
                ? const [Color(0xFF0A0A0C), Color(0xFF1A1430), Color(0xFF0E1C2A)]
                : const [Color(0xFFE8EAF0), Color(0xFFD9E4F5), Color(0xFFF0E4D9)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Row(
                children: [
                  Text(
                    'Liquid Glass',
                    style: TextStyle(
                      color: theme.foregroundColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  GlassButton(
                    size: GlassButtonSize.sm,
                    onPressed: widget.onToggleTheme,
                    child: Icon(
                      theme.isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Flutter 3 port of bilalgursen/liquid-glass',
                style: TextStyle(color: theme.mutedForegroundColor),
              ),
              const SizedBox(height: 24),
              const _Section(title: 'Press  ·  GlassButton'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  GlassButton(
                    onPressed: () {},
                    child: const Text('Get started'),
                  ),
                  const GlassButton(
                    material: GlassMaterial.tinted,
                    child: Text('Continue'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Merge  ·  GlassActionButton'),
              GlassActionButton(
                pendingLabel: const Text('Deploying'),
                successLabel: const Text('Deployed'),
                resetAfter: const Duration(seconds: 2),
                onAction: () async {
                  await Future<void>.delayed(const Duration(milliseconds: 900));
                },
                child: const Text('Deploy'),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Travel  ·  GlassTabs'),
              GlassTabs<String>(
                semanticLabel: 'Range',
                value: _tab,
                options: const [
                  GlassTabOption(value: 'day', label: Text('Day')),
                  GlassTabOption(value: 'week', label: Text('Week')),
                  GlassTabOption(value: 'month', label: Text('Month')),
                ],
                onValueChange: (value) => setState(() => _tab = value),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Flow  ·  GlassBadge'),
              const Align(
                alignment: Alignment.centerLeft,
                child: GlassBadge(label: 'New'),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Hold  ·  GlassCard'),
              const GlassCard(
                child: ListTile(
                  title: Text('Now playing'),
                  subtitle: Text('Liquid Glass — Showcase'),
                  trailing: Icon(Icons.graphic_eq_rounded),
                ),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Share  ·  GlassButtonGroup'),
              GlassButtonGroup(
                semanticLabel: 'Playback',
                children: [
                  GlassButtonGroupItem(
                    onPressed: () {},
                    child: const Icon(Icons.skip_previous_rounded),
                  ),
                  GlassButtonGroupItem(
                    onPressed: () {},
                    child: const Icon(Icons.play_arrow_rounded),
                  ),
                  GlassButtonGroupItem(
                    onPressed: () {},
                    child: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Flip / Tick  ·  Switch & Checkbox'),
              GlassSwitch(
                label: 'Notifications',
                value: _on,
                onChanged: (value) => setState(() => _on = value),
              ),
              const SizedBox(height: 12),
              GlassCheckbox(
                label: 'Remember this device',
                value: _checked,
                onChanged: (value) => setState(() => _checked = value),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Slide  ·  GlassSlider'),
              GlassSlider(
                label: 'Volume',
                showValue: true,
                min: 0,
                max: 10,
                step: 1,
                value: _volume,
                onChanged: (value) => setState(() => _volume = value),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Drag  ·  GlassSlideToConfirm'),
              GlassSlideToConfirm(
                pendingLabel: 'Sending',
                successLabel: 'Sent',
                resetAfter: const Duration(seconds: 2),
                onConfirm: () async {
                  await Future<void>.delayed(const Duration(milliseconds: 600));
                },
                child: 'Slide to send \$240',
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Stretch  ·  GlassSelect'),
              GlassSelect<String>(
                label: 'Chamber',
                value: _chamber,
                options: const [
                  GlassSelectOption(value: 'a', label: 'Downtown'),
                  GlassSelectOption(value: 'b', label: 'Uptown'),
                ],
                onChanged: (value) => setState(() => _chamber = value),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Open / Grow / Unfold'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  GlassDropdownMenu(
                    items: [
                      GlassDropdownMenuItem(
                        onSelect: () {},
                        child: const Text('Copy'),
                      ),
                      GlassDropdownMenuItem(
                        onSelect: () {},
                        child: const Text('Share'),
                      ),
                      const GlassDropdownMenuSeparator(),
                      GlassDropdownMenuItem(
                        destructive: true,
                        onSelect: () {},
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                  GlassMenu(
                    items: [
                      const GlassMenuLabel(label: 'View'),
                      GlassMenuItem(
                        onSelect: () {},
                        child: const Text('Settings'),
                      ),
                    ],
                  ),
                  GlassPopover(
                    title: const Text('Hint'),
                    description: const Text('A little more about this control.'),
                    trigger: GlassButton(
                      size: GlassButtonSize.sm,
                      onPressed: () {},
                      child: const Text('Popover'),
                    ),
                    child: const Text('Popover body'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Find  ·  GlassSearch'),
              GlassSearch(
                placeholder: 'Search files',
                layers: const [
                  GlassSearchLayer(
                    value: 'files',
                    label: 'Files',
                    items: [
                      GlassSearchItem(value: 'a', label: 'Alpha.pdf'),
                      GlassSearchItem(value: 'b', label: 'Beta.doc'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Rise  ·  GlassDialog'),
              GlassButton(
                onPressed: () {
                  showGlassDialog<void>(
                    context: context,
                    builder: (context) {
                      return GlassDialog(
                        title: const Text('Rename'),
                        description: const Text('Pick a new name for this file.'),
                        actions: [
                          GlassButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          GlassButton(
                            material: GlassMaterial.tinted,
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Save'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text('Open dialog'),
              ),
              const SizedBox(height: 20),
              const _Section(title: 'Part  ·  GlassAccordion'),
              const GlassAccordion(
                children: [
                  GlassAccordionItem(
                    value: 'shipping',
                    trigger: Text('Shipping'),
                    content: Text('Arrives tomorrow if you order before 4pm.'),
                  ),
                  GlassAccordionItem(
                    value: 'returns',
                    trigger: Text('Returns'),
                    content: Text('30-day window on unopened items.'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: theme.mutedForegroundColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
