---
name: flutter-liquid-glass
description: Add Liquid Glass UI to a Flutter 3.47+ / Dart 3.13+ app — Apple-style refracting glass components ported from bilalgursen/liquid-glass. Use when the user asks for liquid glass, glassmorphism with real refraction, Apple-style glass, glass cards or widgets, glass sliders, switches / toggles or checkboxes, glass dialogs or modals, gooey/droplet buttons, slide to confirm, or mentions Liquid Glass UI or flutter_liquid_glass_ui. Installs the official Flutter package instead of re-implementing the engine or shader.
---

> This skill folder is the Flutter 3.47+ / Dart 3.13+ Liquid Glass UI skill (package `flutter_liquid_glass_ui`). It is no longer a React 19 + Tailwind skill. The same content lives in `skills/flutter-liquid-glass/`.


# Liquid Glass UI for Flutter

Copy-ready Flutter 3.47+ / Dart 3.13+ glass components, one verb each. Package: `flutter_liquid_glass_ui`. Upstream design language: https://github.com/bilalgursen/liquid-glass. This repository: https://github.com/cris-029/flutter-liquid-glass-ui.

## Non-negotiable rules

1. **Install the official package, never re-implement.** Add the git (or path) dependency below. Do not write your own shader, port the engine to another library, or "simplify" `shaders/liquid_glass.frag`. The look depends on exact constants.
2. **Do not edit files in the package (`lib/src/core/`, `shaders/`).** Customize only through documented props and `LiquidGlassThemeData` (`tintColor` is the `--glass-tint` equivalent, plus refraction, IOR, rim intensity, blur, dispersion, press scale, `GlassMaterial`).
3. **Check the platform before you add it.** This package requires **Flutter 3.47+ / Dart 3.13+**. It is not a React 19 + Tailwind CSS v4 kit. There is no shadcn CLI, Vite, pnpm, or `@ui-sdk/*`.
4. **Preserve upstream component source.** Prefer `GlassButton`, `GlassCard`, and the rest of the catalog over custom recreations of the same verb.
5. **Performance.** Surfaces already wrap glow/blur/custom-paint in `RepaintBoundary`. Avoid putting `BackdropFilter` inside every row of a long scrolling list.
6. **Accessibility and motion.** Widgets expose `Semantics`. Honour `MediaQuery.disableAnimations` / accessible navigation.
7. **Test** responsiveness, accessibility, performance, and both the shader path (Impeller) and the painter fallback (tests / software renderers).
8. **Never replace existing application architecture** (routing, state, data) without justification. This is a UI package you compose into a Flutter app.

## Install

In the app `pubspec.yaml`:

```yaml
dependencies:
  flutter_liquid_glass_ui:
    git:
      url: https://github.com/cris-029/flutter-liquid-glass-ui.git
      ref: main
```

```sh
flutter pub get
```

The package registers `shaders/liquid_glass.frag` itself. Do **not** add that shader to the app's `pubspec.yaml`.

## Theme

```dart
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';

final glass = LiquidGlassThemeData.dark(); // or .light() / .fromBrightness(brightness)

LiquidGlassTheme.scope(
  data: glass,
  child: MaterialApp(
    theme: ThemeData(
      brightness: Brightness.dark,
      extensions: [glass],
    ),
    home: const MyHome(),
  ),
);

// Later:
final theme = LiquidGlassTheme.of(context);
// theme.tintColor, tintStrength, refraction, ior, rimIntensity,
// blurSigma, dispersion, pressScale, accentColor, foregroundColor, isDark
```

`LiquidGlassTheme` is an `InheritedWidget`. `LiquidGlassThemeData` is also a `ThemeExtension`, so either (or both) work. Customize `--glass-tint` with `tintColor` / `tintStrength`.

## Which component

Pick by the verb. They never overlap.

| Verb | Need | Use |
| --- | --- | --- |
| Press | One glass button | `GlassButton` (`material`: `clear` \| `tinted`; `size`: `sm` \| `md` \| `lg` \| `xl`; `icon`, `iconPosition`, `tint`, `onPressed`) |
| Merge | One async action whose result shows on the button | `GlassActionButton` (`onAction`, `pendingLabel`, `successLabel`, `resetAfter`, `resetKey`) |
| Travel | Tabs / segmented control with a sliding glass lens | `GlassTabs` + `GlassTabOption`; for your own tabs, `GlassLens` |
| Flow | A one-word "New" badge | `GlassBadge` (`label`, `dotColor`, `speed`, `tint`) |
| Drag | A deliberate action a stray tap must not trigger | `GlassSlideToConfirm` (`onConfirm`, `threshold`, `pendingLabel`, `successLabel`, `child` is the instruction string) |
| Hold | A small card of content over colour or motion | `GlassCard` (`material`, `tint`, `blur`, `live`) |
| Share | Two to five related actions in one body of glass | `GlassButtonGroup` with `GlassButtonGroupItem`, `GlassButtonGroupSeparator`, `GlassButtonGroupText` |
| Slide | Picking a value on a range | `GlassSlider` / `GlassRangeSlider` (`value`, `onChanged`, `min`, `max`, `step`) |
| Flip | An on/off setting | `GlassSwitch` (`value`, `onChanged`, `label`) |
| Tick | Choosing items in a list or a form | `GlassCheckbox` (`value`, `onChanged`, `label`, `shape`) |
| Stretch | Picking one option from a list | `GlassSelect` + `GlassSelectOption` |
| Open | A menu of actions out of a button | `GlassDropdownMenu` + `GlassDropdownMenuItem` |
| Unfold | A little more about one control | `GlassPopover` (`trigger`, `title`, `description`, `child`) |
| Grow | A structured menu | `GlassMenu` + `GlassMenuItem` / `GlassMenuLabel` / `GlassMenuCheckboxItem` |
| Find | One field that searches several kinds of things | `GlassSearch` (`layers`, `onAction`) |
| Rise | A task the whole page should wait for | `GlassDialog`, `showGlassDialog`, `showGlassConfirm` |
| Part | Questions and answers | `GlassAccordion` + `GlassAccordionItem` (`variant`: `pills` \| `tiles`) |

Building blocks: `LiquidGlassSurface`, `LiquidGlassContainer`, `GlassLayer`, `GlassPopup` / `GlassPopupController` (`opening`: `stretch` \| `morph` \| `grow`).

See `references/components.md` for the exact Dart API of every component.

## Engine notes

- Shader path: `FragmentProgram.fromAsset('shaders/liquid_glass.frag')` inside the package. Overlay only (fresnel, specular rim, chromatic dispersion, organic edge, press shading). Frost is `BackdropFilter` + `ImageFilter.blur`.
- Fallback: `LiquidGlassRimPainter` when the shader cannot compile (widget tests, software backends).
- Press physics: kit springs (`GlassSprings.press`, omega 16 / zeta 0.6) scale the surface to `pressScale` (default 0.97).
- Dark and light recipes ship as `LiquidGlassThemeData.dark()` / `.light()`.
