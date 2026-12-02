# Liquid Glass UI for Flutter

**Flutter 3.47+ / Dart 3.13+** port of [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass).

Apple-style glass components drawn with a custom GLSL fragment shader (fresnel / specular rim, subtle chromatic dispersion, organic edge distortion) plus a frosted `BackdropFilter`. When shaders are unavailable (headless tests, software renderers) the same surfaces fall back to a `CustomPainter` rim and sheen — no hard failures.

This repository is a Flutter package. It is no longer a React 19 + Tailwind CSS v4 + Vite project.

## Install

In your app `pubspec.yaml`:

```yaml
dependencies:
  flutter_liquid_glass_ui:
    git:
      url: https://github.com/cris-029/flutter-liquid-glass-ui.git
      ref: main
```

Then:

```sh
flutter pub get
```

The package registers `shaders/liquid_glass.frag` itself. You do not need to add the shader to your app's `pubspec.yaml`.

## Quick start

```dart
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';

final glass = LiquidGlassThemeData.dark(); // or .light()

LiquidGlassTheme.scope(
  data: glass,
  child: MaterialApp(
    theme: ThemeData(
      brightness: Brightness.dark,
      extensions: [glass],
    ),
    home: Scaffold(
      body: Center(
        child: GlassButton(
          onPressed: () {},
          child: const Text('Get started'),
        ),
      ),
    ),
  ),
);
```

Customize through documented props and `LiquidGlassThemeData` (`tintColor` is the `--glass-tint` equivalent, plus refraction, IOR, rim intensity, blur, dispersion, press scale). Do not edit the shader to "simplify" it — the look comes from its constants.

## The set

One verb each, matching the upstream catalog. Nothing overlaps.

| Verb | Component | What it does |
| --- | --- | --- |
| Press | `GlassButton` | Clear or tinted glass button with press-compression. |
| Merge | `GlassActionButton` | Async action: a trailing droplet melts in through pending → success. |
| Travel | `GlassTabs` / `GlassLens` | Segmented control whose selection travels as a lens. |
| Flow | `GlassBadge` | One-word badge whose label streams through the glass. |
| Drag | `GlassSlideToConfirm` | Drag the glass thumb to confirm a deliberate action. |
| Hold | `GlassCard` | Frosted card that holds content while its rim bends the backdrop. |
| Share | `GlassButtonGroup` | Related actions in one body of glass. |
| Slide | `GlassSlider` (`GlassRangeSlider`) | Range slider with a glass thumb. |
| Flip | `GlassSwitch` | On/off switch whose knob slides as glass. |
| Tick | `GlassCheckbox` | Checkbox under a cap of clear glass. |
| Stretch | `GlassSelect` | Select whose list opens out of its button. |
| Open | `GlassDropdownMenu` | Menu of actions that swells out of a button. |
| Unfold | `GlassPopover` | Small surface its trigger unfolds into. |
| Grow | `GlassMenu` | Structured menu (groups, checkboxes, shortcuts). |
| Find | `GlassSearch` | One field that searches several layers at once. |
| Rise | `GlassDialog` / `showGlassDialog` / `showGlassConfirm` | Frosted pane that rises over the page. |
| Part | `GlassAccordion` | Pills or tiles that part to reveal an answer. |

Building blocks: `LiquidGlassSurface`, `LiquidGlassContainer`, `GlassLayer`, `GlassPopup` / `GlassPopupController`.

Site-only shadcn chrome from the React docs site (`src/components/ui/*`) is **not** part of the kit and was not ported.

## Agent skill

Point your assistant at:

- [`skills/flutter-liquid-glass/SKILL.md`](skills/flutter-liquid-glass/SKILL.md)
- [`skills/liquid-glass/SKILL.md`](skills/liquid-glass/SKILL.md) (same Flutter skill, for `npx skills add cris-029/flutter-liquid-glass-ui`)

```sh
npx skills add cris-029/flutter-liquid-glass-ui
```

## Example

```sh
cd example
flutter run
```

The showcase toggles dark and light mode and demonstrates every official component.

## Develop

```sh
flutter pub get
flutter analyze
flutter test
```

Requirements: Flutter 3.47+ / Dart 3.13+. Prefer Impeller on iOS and Android for the shader path. Tests use the painter fallback automatically.

## License

MIT. The original Liquid Glass UI is copyright © 2026 Bilal Abdullah Gürşen ([bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)). This Flutter port preserves that license and attribution.
