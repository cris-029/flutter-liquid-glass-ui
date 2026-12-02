#version 460 core
#include <flutter/runtime_effect.glsl>

// Apple-style liquid glass overlay: fresnel/specular rim, subtle chromatic
// dispersion, organic edge distortion, and press compression shading.
// Backdrop frost is applied in Dart via BackdropFilter; this shader paints
// the refractive highlight layer on top.

uniform vec2 uSize;         // 0,1
uniform vec4 uTint;         // 2-5  (premultiplied-friendly rgba)
uniform vec2 uRadius;       // 6,7  (corner radius, unused pad for alignment)
uniform vec4 uParams;       // 8-11 refraction, rim, dispersion, ior
uniform vec4 uState;        // 12-15 pressed, time, brightness (0 light / 1 dark), pad

out vec4 fragColor;

float sdRoundRect(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 size = max(uSize, vec2(1.0));
  vec2 uv = frag / size;
  vec2 centered = (frag - size * 0.5);
  float radius = clamp(uRadius.x, 0.0, min(size.x, size.y) * 0.5);
  vec2 halfSize = size * 0.5;
  float sdf = sdRoundRect(centered, halfSize, radius);

  // Outside the rounded rect: fully transparent.
  if (sdf > 1.5) {
    fragColor = vec4(0.0);
    return;
  }

  float refraction = uParams.x;
  float rim = uParams.y;
  float dispersion = uParams.z;
  float ior = max(uParams.w, 1.0);
  float pressed = clamp(uState.x, 0.0, 1.0);
  float time = uState.y;
  float dark = uState.z;

  // Organic edge wobble (very subtle).
  float wobble = sin(uv.x * 18.0 + time * 1.4) * sin(uv.y * 14.0 - time * 0.9);
  float sdfW = sdf + wobble * 0.65 * refraction;

  // Fake surface normal from the SDF gradient.
  float e = 1.25;
  float dx = sdRoundRect(centered + vec2(e, 0.0), halfSize, radius) -
             sdRoundRect(centered - vec2(e, 0.0), halfSize, radius);
  float dy = sdRoundRect(centered + vec2(0.0, e), halfSize, radius) -
             sdRoundRect(centered - vec2(0.0, e), halfSize, radius);
  vec3 normal = normalize(vec3(-dx, -dy, 2.0 / max(ior, 1.0)));

  float fresnel = pow(clamp(1.0 - normal.z, 0.0, 1.0), 5.0);
  float edge = 1.0 - smoothstep(-2.5, 1.2, sdfW);

  // Specular highlight — upper-left, press compresses it downward.
  vec2 highlight = vec2(-0.28, -0.38 + pressed * 0.12);
  float spec = exp(-pow(length((uv - 0.5) - highlight) * 2.6, 2.0)) * (0.55 - pressed * 0.12);

  // Soft inner fill.
  float fill = smoothstep(1.2, -8.0, sdfW);
  vec3 tint = uTint.rgb;
  float tintA = clamp(uTint.a, 0.0, 1.0);

  // Chromatic rim: slight RGB split along the normal.
  float chroma = dispersion * fresnel * rim;
  vec3 chromaCol = vec3(
      0.55 + 0.45 * (0.5 + 0.5 * normal.x),
      0.70,
      0.85 + 0.15 * (0.5 - 0.5 * normal.x)
  );

  vec3 glass = tint * tintA * fill;
  vec3 light = vec3(1.0, 0.99, 0.97);
  if (dark > 0.5) {
    light = vec3(0.92, 0.95, 1.0);
  }

  glass += light * spec * (0.55 + 0.35 * refraction);
  glass += light * fresnel * rim * 0.85;
  glass += chromaCol * chroma * 0.55;

  // Press: slightly denser, less specular.
  glass = mix(glass, glass * 0.86 + tint * 0.08, pressed);

  float alpha = clamp(tintA * fill + fresnel * rim * 0.45 + spec * 0.25, 0.0, 0.92);
  alpha *= edge;

  fragColor = vec4(glass * alpha, alpha);
}
