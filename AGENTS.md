# Liquid Glass UI for Flutter — working on this repo

A Flutter 3.47+ / Dart 3.13+ port of [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass). MIT.

Agents that *use* the kit in another Flutter project: read `skills/flutter-liquid-glass/SKILL.md` (or `skills/liquid-glass/SKILL.md`).

## Layout

| Path | What |
| --- | --- |
| `lib/src/core/` | Engine: `LiquidGlassTheme` / `LiquidGlassThemeData`, `LiquidGlassSurface`, `LiquidGlassContainer`, shader loader, rim fallback painter, motion / spring tokens. |
| `lib/src/components/` | The official component catalog (Button, ActionButton, Tabs, Badge, Card, …). |
| `shaders/liquid_glass.frag` | GLSL overlay (fresnel, specular rim, dispersion, organic edge). Registered in `pubspec.yaml`. |
| `example/` | Showcase app, dark and light. |
| `test/` | Unit and widget tests. |
| `skills/flutter-liquid-glass/` | Flutter agent skill. `skills/liquid-glass/` is the same skill under the historical folder name. |

## Rules

- Prefer official Liquid Glass components over custom recreations.
- Follow the official installation instructions in the README (`pubspec.yaml` git / path dependency). Do not copy shader files into the app unless you are vendoring the whole package.
- Preserve upstream component source files and this package's engine. Do not modify the internal fragment shader's look-defining constants to "simplify" it.
- Customize using documented props, `GlassMaterial`, and `LiquidGlassThemeData` (`tintColor` / tint strength, refraction, IOR, rim intensity, blur, dispersion).
- This is Flutter, not React 19 + Tailwind CSS v4. There is no shadcn CLI, no Vite, no pnpm, no `@/` alias, and no `@ui-sdk/*`.
- Wrap glow, blur and custom-paint layers in `RepaintBoundary` (surfaces already do). Do not put an expensive `BackdropFilter` inside every scrolling list *row* unless necessary — prefer one surface around a section.
- Respect `MediaQuery.disableAnimations` / accessible navigation: springs settle immediately, badge and shader time loops stop.
- Test responsiveness, accessibility semantics, performance, and (for apps) Impeller vs. the painter fallback.
- Never replace an existing application's architecture without justification. This kit is a UI package you compose into a Flutter app; it does not replace routing, state management, or data layers.
- `flutter analyze` must stay at 0 errors and 0 warnings. `flutter test` must pass.
- Do not reintroduce Node/React/Vite/Tailwind files into this repository.
