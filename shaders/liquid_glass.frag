// Liquid Glass for the floating control layer on iOS and macOS.
//
// Runs in a BackdropFilter nested inside a blur BackdropFilter
// (RenderLiquidGlass), because composing the two shifts the shader's
// coordinates. The input texture is the blurred backdrop under the surface,
// with the surface centred in it.
//
// Effects: refraction with dispersion in a narrow band at the rim, a
// luminosity wash (hue kept, dark luminance lifted toward a target), adaptive
// tint (the tint alpha rises with the brightest backdrop luma near each
// pixel), an optional frost (luminance pulled toward a grey, chroma kept), a
// specular rim lit from above and below with side rims or a dark side line, and a
// hairline on every edge, an inner glow along the top and bottom, volume
// shading (lighter toward the sides, darker toward the ends), and a press
// glow centred on the pointer.
//
// Refraction maths adapted from liquid_glass_renderer
// (https://github.com/whynotmake-it/flutter_liquid_glass, MIT).
//
// Uniform order is load-bearing: LiquidGlassUniforms.toFloats writes them
// starting at float index 2, after uSize, which the engine sets.

#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;        // input texture size, physical px (engine)
uniform vec2 uSurface;     // surface size, physical px
uniform float uRadius;     // corner radius, physical px
uniform float uEdge;       // edge band width, physical px
uniform float uRefraction; // displacement at the rim, physical px
uniform float uDispersion; // red/blue spread, fraction of uRefraction
uniform float uSaturation;
uniform float uBrightness;
uniform float uSpecular;
uniform float uRimWidth;   // physical px
uniform vec2 uLight;       // light position, 0..1 of the surface
uniform vec4 uTint;        // straight rgba
uniform float uInnerGlow;   // light across the edge band on top and bottom
uniform float uAdaptiveMax; // tint alpha over a bright backdrop
uniform float uLumaLow;     // backdrop luma where adaptation starts
uniform float uLumaHigh;    // backdrop luma where it reaches uAdaptiveMax
uniform float uGlow;        // press glow strength
uniform float uGlowRadius;  // press glow radius, fraction of the short side
uniform float uAdaptRadius; // physical px
uniform float uHairline;    // rim light on every edge, fraction of uSpecular
uniform float uBottomLight; // bottom highlight relative to the top
uniform float uSideLight;   // rim light on the left and right, relative to top
uniform float uVolumeSide;  // interior lift toward the left and right
uniform float uVolumeEnds;  // interior darkening toward the top and bottom
uniform float uLumaTarget;  // luminance the backdrop is pulled toward
uniform float uLumaMix;     // how far (0 keeps the backdrop's luminance)
uniform float uLumaPull;    // share of uLumaMix that also pulls bright down
uniform float uRimFalloff;  // 0 squared smoothstep, 1 Gaussian
uniform float uSideShade;   // dark hairline on the left and right edges
uniform float uFrostTarget; // luma the frost pulls toward
uniform float uFrostMix;    // how far (0 is no frost)
uniform float uFrostChroma; // chroma kept by the frost
uniform float uGlowWidth;   // inner glow e-fold, physical px (0: the edge band)

uniform sampler2D uTexture;

out vec4 fragColor;

float sdRoundRect(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec2 sdNormal(vec2 p, vec2 b, float r) {
  vec2 e = vec2(0.5, 0.0);
  vec2 g = vec2(
      sdRoundRect(p + e.xy, b, r) - sdRoundRect(p - e.xy, b, r),
      sdRoundRect(p + e.yx, b, r) - sdRoundRect(p - e.yx, b, r));
  float len = length(g);
  return len > 1e-5 ? g / len : vec2(0.0);
}

vec3 sampleAt(vec2 px) {
  vec2 clamped = clamp(px, vec2(0.5), uSize - vec2(0.5));
  return texture(uTexture, clamped / uSize).rgb;
}

// Brightest luma of the unbent backdrop near this fragment: a 3x3 grid
// uAdaptRadius apart, centred on it. The max, not the mean, so a bright
// patch under a glyph always raises the tint there.
float backdropLuma(vec2 frag) {
  float brightest = 0.0;
  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      vec2 offset = vec2(float(i), float(j)) * uAdaptRadius;
      brightest = max(brightest, dot(sampleAt(frag + offset),
                                     vec3(0.2126, 0.7152, 0.0722)));
    }
  }
  return brightest;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 origin = (uSize - uSurface) * 0.5;
  vec2 halfSize = uSurface * 0.5;
  vec2 p = frag - origin - halfSize;
  float r = min(uRadius, min(halfSize.x, halfSize.y));
  float inside = -sdRoundRect(p, halfSize, r);
  vec2 n = sdNormal(p, halfSize, r);

  // Lens: 1 at the rim, easing cubically to 0 across the edge band, so the
  // bend stays in the last few points of the edge.
  float t = clamp(inside / max(uEdge, 1.0), 0.0, 1.0);
  float lens = (1.0 - t) * (1.0 - t) * (1.0 - t);

  // n points outward; samples are pulled inward, so they stay in the texture.
  vec2 shift = -n * lens * uRefraction;
  vec3 color = vec3(
      sampleAt(frag + shift * (1.0 + uDispersion)).r,
      sampleAt(frag + shift).g,
      sampleAt(frag + shift * (1.0 - uDispersion)).b);

  float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
  color = clamp(mix(vec3(luma), color, uSaturation) + vec3(uBrightness),
                0.0, 1.0);
  // Luminosity wash (the kit's luminosity-blended fill): pull a luminance
  // below uLumaTarget up toward it, keeping the hue by scaling the colour.
  // Brighter backdrop is pulled down only by uLumaPull's share (0 for the
  // kit's panel, so colour behind it keeps its brightness as on iOS; 1 for
  // the OSD panel, 0.1.0's two-way wash). At uLumaTarget the washed colour equals
  // the colour, so the cut is continuous. Near black scaling has no hue to
  // keep, so it blends to a neutral grey instead.
  // Frost (the lens): iOS control glass compresses the backdrop's luminance
  // toward a light grey and keeps most of its chroma, a milky layer rather
  // than a blur. Two-way: dark content lifts, bright content dims.
  float fl = dot(color, vec3(0.2126, 0.7152, 0.0722));
  vec3 frosted = vec3(mix(fl, uFrostTarget, uFrostMix)) +
                 uFrostChroma * (color - vec3(fl));
  color = mix(color, clamp(frosted, 0.0, 1.0), step(1e-4, uFrostMix));

  float l = dot(color, vec3(0.2126, 0.7152, 0.0722));
  vec3 washed = mix(vec3(uLumaTarget),
                    color * (uLumaTarget / max(l, 1e-3)),
                    smoothstep(0.0, 0.05, l));
  float washMix = l < uLumaTarget ? uLumaMix : uLumaMix * uLumaPull;
  color = clamp(mix(color, washed, washMix), 0.0, 1.0);
  // Adaptive tint: the base alpha over dark content, rising to uAdaptiveMax
  // over bright content so the label keeps its contrast (mirrored by
  // liquidAdaptiveAlpha in Dart).
  float adapt = smoothstep(uLumaLow, uLumaHigh, backdropLuma(frag));
  float tintAlpha = mix(uTint.a, max(uAdaptiveMax, uTint.a), adapt);
  color = mix(color, uTint.rgb, tintAlpha);

  // Specular rim, lit from above and below: n points outward and y grows
  // downward, so the top edge has n.y < 0. The light is brightest at the edge
  // and fades inward over 1.5 x uRimWidth with a squared falloff: a soft glow
  // along the top and bottom, as on iOS, not a drawn stroke. uHairline lights
  // every edge.
  float top = pow(max(-n.y, 0.0), 2.0);
  float bottom = uBottomLight * pow(max(n.y, 0.0), 2.0);
  float rimStep = 1.0 - smoothstep(0.0, uRimWidth * 1.5, inside);
  rimStep *= rimStep;
  // Gaussian falloff: a thin line at the edge with no inner boundary.
  float rimGauss = exp(-pow(inside / max(uRimWidth, 1.0), 2.0));
  float rim = mix(rimStep, rimGauss, uRimFalloff);
  float side = uSideLight * pow(abs(n.x), 2.0);
  color += vec3(uSpecular * (uHairline + top + bottom + side) * rim);
  // iOS darkens the left and right edges of a control in a hairline instead
  // of lighting them.
  color -= vec3(uSideShade * pow(abs(n.x), 3.0) * rimGauss);

  // Thickness: a soft glow across the edge band along the top and bottom.
  float glow = uGlowWidth > 0.0 ? exp(-max(inside, 0.0) / uGlowWidth) : lens;
  color += vec3(uInnerGlow * glow * (top + bottom));

  // Volume: lighter toward the sides, darker toward the ends, so a capsule
  // reads as rounded rather than flat. `ends` uses the straight distance to
  // the top and bottom edges, not the rounded outline, which is fine because
  // pixels outside the clip are never seen.
  float sideness = smoothstep(0.4, 1.0, abs(p.x) / max(halfSize.x, 1.0));
  float ends = 1.0 - smoothstep(0.0, max(uEdge, 1.0), halfSize.y - abs(p.y));
  color += vec3(uVolumeSide * sideness);
  color -= vec3(uVolumeEnds * ends);

  vec2 lightPos = (uLight - vec2(0.5)) * uSurface;

  // Press glow centred on the light (the pointer while pressed).
  float glowR = max(uGlowRadius * min(uSurface.x, uSurface.y), 1.0);
  float d = length(p - lightPos) / glowR;
  color += vec3(uGlow * exp(-d * d));

  fragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
