# Flutter Liquid Glass — component API

Exact Dart APIs for `flutter_liquid_glass_ui`. Customize through these props and `LiquidGlassThemeData`. Do not re-implement the shader.

## Setup

```yaml
dependencies:
  flutter_liquid_glass_ui:
    git:
      url: https://github.com/cris-029/flutter-liquid-glass-ui.git
      ref: main
```

```dart
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';

final glass = LiquidGlassThemeData.fromBrightness(Brightness.dark);

LiquidGlassTheme.scope(
  data: glass,
  child: MaterialApp(
    theme: ThemeData(brightness: Brightness.dark, extensions: [glass]),
    home: child,
  ),
);
```

### LiquidGlassThemeData

Factories: `light()`, `dark()`, `fromBrightness(brightness)`.

Fields: `brightness`, `tintColor`, `tintStrength`, `refraction`, `ior`, `rimIntensity`, `blurSigma`, `dispersion`, `pressScale`, `accentColor`, `foregroundColor`, `mutedForegroundColor`, `isDark`.

Methods: `copyWith(...)`, `lerp(...)`. Resolve with `LiquidGlassTheme.of(context)`.

### LiquidGlassSurface / LiquidGlassContainer / GlassLayer

```dart
LiquidGlassSurface(
  radius: 18,
  blur: 3,
  tint: null,              // defaults to theme.tintColor
  tintStrength: null,      // 0–1, defaults to theme.tintStrength
  refraction: null,
  rimIntensity: null,
  dispersion: null,
  ior: null,
  elevation: 0,
  material: GlassMaterial.clear, // or GlassMaterial.tinted
  interactive: false,      // press-compression
  onPressed: null,
  enabled: true,
  padding: null,
  width: null,
  height: null,
  semanticLabel: 'Glass surface',
  semanticButton: false,
  child: child,
);

LiquidGlassContainer(      // layout-friendly box, elevation 8 by default
  radius: 22,
  padding: const EdgeInsets.all(16),
  margin: null,
  child: child,
);
```

## GlassButton (press)

```dart
GlassButton(
  onPressed: () {},
  material: GlassMaterial.clear,
  size: GlassButtonSize.md, // sm, md, lg, xl
  icon: const Icon(Icons.arrow_forward),
  iconPosition: IconPosition.start, // or end
  tint: null,
  enabled: true,
  child: const Text('Get started'),
);
```

## GlassActionButton (merge)

```dart
GlassActionButton(
  onAction: deploy,                // Future<void> Function()
  onActionError: (error, stack) {},
  pendingLabel: const Text('Deploying'),
  successLabel: const Text('Deployed'),
  resetAfter: const Duration(seconds: 2),
  resetKey: null,
  material: GlassMaterial.tinted,
  size: GlassButtonSize.md,
  child: const Text('Deploy'),
);
```

`GlassActionState`: `idle`, `pending`, `success`.

## GlassTabs / GlassLens (travel)

```dart
GlassTabs<String>(
  semanticLabel: 'Range',
  value: value,
  options: const [
    GlassTabOption(value: 'day', label: Text('Day')),
    GlassTabOption(value: 'week', label: Text('Week'), icon: Icon(Icons.date_range)),
  ],
  onValueChange: setValue,
  size: GlassTabsSize.md,
);

GlassLens(
  itemCount: 3,
  activeIndex: 1,
  visible: true,
  radius: 16,
  child: yourTabsRow,
);
```

## GlassBadge (flow)

```dart
const GlassBadge(label: 'New', speed: 0.35, tint: 0.55);
```

## GlassSlideToConfirm (drag)

```dart
GlassSlideToConfirm(
  onConfirm: send,
  pendingLabel: 'Sending',
  successLabel: 'Sent',
  errorLabel: 'Failed',
  threshold: 0.85,
  resetAfter: const Duration(seconds: 2),
  hint: true,
  fill: true,
  size: GlassSlideSize.md,
  child: 'Slide to send \$240',
);
```

`GlassSlideState`: `idle`, `pending`, `success`, `error`.

## GlassCard (hold)

```dart
const GlassCard(
  material: GlassMaterial.clear,
  tint: null,
  blur: 3,
  live: false,
  radius: 24,
  child: Text('Now playing'),
);
```

## GlassButtonGroup (share)

```dart
GlassButtonGroup(
  semanticLabel: 'Playback',
  orientation: GlassButtonGroupOrientation.horizontal,
  size: GlassButtonGroupSize.md,
  material: GlassMaterial.tinted,
  children: [
    GlassButtonGroupItem(onPressed: play, child: const Icon(Icons.play_arrow)),
    const GlassButtonGroupSeparator(),
    const GlassButtonGroupText(text: '1:24'),
  ],
);
```

## GlassSlider (slide)

```dart
GlassSlider(
  value: volume,
  onChanged: setVolume,
  min: 0,
  max: 10,
  step: 1,
  label: 'Volume',
  showValue: true,
  size: GlassSliderSize.md,
);
```

`typedef GlassRangeSlider = GlassSlider;`

## GlassSwitch (flip)

```dart
GlassSwitch(
  value: on,
  onChanged: setOn,
  label: 'Notifications',
  description: 'Queue and invite alerts',
  size: GlassControlSize.md,
  labelSide: LabelSide.right,
);
```

## GlassCheckbox (tick)

```dart
GlassCheckbox(
  value: checked,
  onChanged: setChecked,
  label: 'Remember me',
  shape: GlassCheckboxShape.rounded, // or circle
  size: GlassControlSize.md,
);
```

## GlassSelect (stretch)

```dart
GlassSelect<String>(
  label: 'Chamber',
  value: value,
  placeholder: 'Select',
  options: const [
    GlassSelectOption(value: 'a', label: 'Downtown'),
    GlassSelectOption(value: 'b', label: 'Uptown'),
  ],
  onChanged: setValue,
);
```

## GlassDropdownMenu (open)

```dart
GlassDropdownMenu(
  items: [
    GlassDropdownMenuItem(onSelect: copy, child: const Text('Copy')),
    const GlassDropdownMenuSeparator(),
    GlassDropdownMenuItem(
      destructive: true,
      onSelect: remove,
      child: const Text('Delete'),
    ),
  ],
);
```

## GlassPopover (unfold)

```dart
GlassPopover(
  trigger: const Text('Info'),
  title: const Text('Hint'),
  description: const Text('A little more about this control.'),
  child: const Text('Body'),
);
```

## GlassMenu (grow)

```dart
GlassMenu(
  items: [
    const GlassMenuLabel(label: 'View'),
    GlassMenuCheckboxItem(
      checked: showSidebar,
      onChanged: setShowSidebar,
      child: const Text('Show sidebar'),
    ),
    GlassMenuItem(onSelect: openSettings, child: const Text('Settings')),
  ],
);
```

## GlassSearch (find)

```dart
GlassSearch(
  placeholder: 'Search',
  layers: [
    GlassSearchLayer(
      value: 'files',
      label: 'Files',
      items: const [GlassSearchItem(value: 'a', label: 'Alpha.pdf')],
      search: (query) async => networkHits(query),
    ),
  ],
  onAction: (item, layer) {},
);
```

## GlassDialog (rise)

```dart
showGlassDialog<void>(
  context: context,
  builder: (context) {
    return GlassDialog(
      title: const Text('Rename'),
      description: const Text('Pick a new name.'),
      actions: [
        GlassButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        GlassButton(
          material: GlassMaterial.tinted,
          onPressed: () => Navigator.pop(context),
          child: const Text('Save'),
        ),
      ],
    );
  },
);

final ok = await showGlassConfirm(
  context: context,
  title: 'Delete file?',
  description: 'This cannot be undone.',
  confirmLabel: 'Confirm',
  cancelLabel: 'Cancel',
);
```

## GlassAccordion (part)

```dart
const GlassAccordion(
  variant: GlassAccordionVariant.pills, // or tiles
  multiple: false,
  collapsible: true,
  bounce: true,
  children: [
    GlassAccordionItem(
      value: 'shipping',
      trigger: Text('Shipping'),
      content: Text('Arrives tomorrow.'),
    ),
  ],
);
```

## GlassPopup

```dart
final controller = GlassPopupController();

GlassPopup(
  controller: controller,
  opening: GlassPopupOpening.stretch, // morph, grow
  anchor: GlassButton(onPressed: controller.toggle, child: const Text('Open')),
  surface: const Padding(padding: EdgeInsets.all(12), child: Text('List')),
);
```
