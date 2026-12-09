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

// Packed four floats to a vec4, in the order toFloats writes them: Metal
// gives every uniform its own buffer slot and allows 31, and one float per
// uniform overran that in 0.2.0, so the pipeline never built on Apple
// devices. The names below read the packed values back.
uniform vec2 uSize;  // input texture size, physical px (engine)
uniform vec4 uGeom;  // surface size (xy), corner radius, edge band width
uniform vec4 uOptic; // refraction, dispersion, saturation, brightness
uniform vec4 uRim;   // specular, rim width, light position (zw)
uniform vec4 uTint;  // straight rgba
uniform vec4 uAdapt; // inner glow, adaptive max, luma low, luma high
uniform vec4 uPress; // press glow, glow radius, adapt radius, hairline
uniform vec4 uShade; // bottom light, side light, volume side, volume ends
uniform vec4 uWash;  // luma target, luma mix, luma pull, rim falloff
uniform vec4 uFrost; // side shade, frost target, frost mix, frost chroma
uniform vec4 uLight2; // inner glow e-fold (px, 0: the edge band), rim exponent,
                      // light dim top, light dim bottom
uniform vec4 uBody;   // frost curve, frost chroma over light, dome, bottom shade
uniform float uBottomShadeWidth; // bottom shade e-fold, physical px
uniform float uLensExponent;     // lens falloff power across the edge band
uniform vec4 uWide; // pass (0 single, 1 sharp, 2 wide), sharp weight, zoom

#define uSurface uGeom.xy     // surface size, physical px
#define uRadius uGeom.z       // corner radius, physical px
#define uEdge uGeom.w         // edge band width, physical px
#define uRefraction uOptic.x  // displacement at the rim, physical px
#define uDispersion uOptic.y  // red/blue spread, fraction of uRefraction
#define uSaturation uOptic.z
#define uBrightness uOptic.w
#define uSpecular uRim.x
#define uRimWidth uRim.y      // physical px
#define uLight uRim.zw        // light position, 0..1 of the surface
#define uInnerGlow uAdapt.x   // light across the edge band on top and bottom
#define uAdaptiveMax uAdapt.y // tint alpha over a bright backdrop
#define uLumaLow uAdapt.z     // backdrop luma where adaptation starts
#define uLumaHigh uAdapt.w    // backdrop luma where it reaches uAdaptiveMax
#define uGlow uPress.x        // press glow strength
#define uGlowRadius uPress.y  // press glow radius, fraction of the short side
#define uAdaptRadius uPress.z // physical px
#define uHairline uPress.w    // rim light on every edge, fraction of uSpecular
#define uBottomLight uShade.x // bottom highlight relative to the top
#define uSideLight uShade.y   // rim light on the left and right, relative to top
#define uVolumeSide uShade.z  // interior lift toward the left and right
#define uVolumeEnds uShade.w  // interior darkening toward the top and bottom
#define uLumaTarget uWash.x   // luminance the backdrop is pulled toward
#define uLumaMix uWash.y      // how far (0 keeps the backdrop's luminance)
#define uLumaPull uWash.z     // share of uLumaMix that also pulls bright down
#define uRimFalloff uWash.w   // 0 squared smoothstep, 1 Gaussian
#define uSideShade uFrost.x   // dark hairline on the left and right edges
#define uFrostTarget uFrost.y // luma the frost pulls toward
#define uFrostMix uFrost.z    // how far (0 is no frost)
#define uFrostChroma uFrost.w // chroma kept by the frost over black
#define uGlowWidth uLight2.x  // inner glow e-fold, physical px (0: the edge band)
#define uRimExponent uLight2.y // top and bottom light: (-n.y) to this power
#define uDimTop uLight2.z     // top light lost over light content, per unit luma
#define uDimBottom uLight2.w  // bottom light lost over light content
#define uFrostCurve uBody.x   // bow of the frost's luminance curve
#define uFrostChromaLight uBody.y // chroma kept by the frost over white
#define uDome uBody.z         // darkening toward the rim, times luma
#define uPass uWide.x
#define uSharp uWide.y
#define uZoom uWide.z     // magnification about the surface's centre
#define uBottomShade uBody.w  // dark band inside the bottom edge, times luma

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

  // Lens: 1 at the rim, easing to 0 across the edge band as
  // (1 - t)^uLensExponent, so the bend stays near the edge.
  float t = clamp(inside / max(uEdge, 1.0), 0.0, 1.0);
  float lens = pow(1.0 - t, uLensExponent);

  // Two-pass glass (uSharp < 1): pass 1 writes the bent, frosted backdrop;
  // pass 2 reads it blurred wide (the engine's blur, composed before this
  // shader), keeps uSharp of pass 1 through the blend (alpha 1 - beta), and
  // adds the lights on top. beta tracks pass 1's surviving share.
  float beta = 0.0;
  vec3 color;
  if (uPass > 1.5) {
    color = (1.0 - uSharp) * sampleAt(frag);
    beta = uSharp;
  } else {
  // n points outward; samples are pulled inward, so they stay in the texture.
  vec2 shift = -n * lens * uRefraction;
  // Zoom: read nearer the centre, so the backdrop shows uZoom times larger.
  vec2 seen = origin + halfSize + p / max(uZoom, 1e-3);
  color = vec3(
      sampleAt(seen + shift * (1.0 + uDispersion)).r,
      sampleAt(seen + shift).g,
      sampleAt(seen + shift * (1.0 - uDispersion)).b);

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
  // Measured on macOS glass over 54 flat grounds: the luminance curve bows
  // up by uFrostCurve (zero at black and white), and the chroma gain falls
  // from uFrostChroma over black to uFrostChromaLight over white.
  float fl = dot(color, vec3(0.2126, 0.7152, 0.0722));
  vec3 frosted = vec3(mix(fl, uFrostTarget, uFrostMix) +
                      uFrostCurve * fl * (1.0 - fl)) +
                 mix(uFrostChroma, uFrostChromaLight, fl) * (color - vec3(fl));
  color = mix(color, clamp(frosted, 0.0, 1.0), step(1e-4, uFrostMix));

  float l = dot(color, vec3(0.2126, 0.7152, 0.0722));
  vec3 washed = mix(vec3(uLumaTarget),
                    color * (uLumaTarget / max(l, 1e-3)),
                    smoothstep(0.0, 0.05, l));
  float washMix = l < uLumaTarget ? uLumaMix : uLumaMix * uLumaPull;
  color = clamp(mix(color, washed, washMix), 0.0, 1.0);
  }
  vec3 sharpPass = color;
  // Adaptive tint: the base alpha over dark content, rising to uAdaptiveMax
  // over bright content so the label keeps its contrast (mirrored by
  // liquidAdaptiveAlpha in Dart).
  float adapt = smoothstep(uLumaLow, uLumaHigh, backdropLuma(frag));
  float tintAlpha = mix(uTint.a, max(uAdaptiveMax, uTint.a), adapt);
  color = mix(color, uTint.rgb, tintAlpha);
  beta *= 1.0 - tintAlpha;

  // Specular rim, lit from above and below: n points outward and y grows
  // downward, so the top edge has n.y < 0. The light is brightest at the edge
  // and fades inward over 1.5 x uRimWidth with a squared falloff: a soft glow
  // along the top and bottom, as on iOS, not a drawn stroke. uHairline lights
  // every edge.
  // Over light content the light is weaker: uDimTop and uDimBottom take a
  // share of it per unit of the body's luma.
  float bodyLuma = dot(color, vec3(0.2126, 0.7152, 0.0722)) /
                   (uPass > 1.5 ? max(1.0 - uSharp, 1e-3) : 1.0);
  float topW = pow(max(-n.y, 0.0), uRimExponent);
  float bottomW = pow(max(n.y, 0.0), uRimExponent);
  float top = topW * (1.0 - uDimTop * bodyLuma);
  float bottom = uBottomLight * bottomW * (1.0 - uDimBottom * bodyLuma);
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
  // Dome: over light content the glass darkens toward its rim, by the square
  // of the distance from the centre line of the short side.
  float rimward = 1.0 - clamp(inside / max(min(halfSize.x, halfSize.y), 1.0),
                              0.0, 1.0);
  color -= vec3(uDome * bodyLuma * rimward * rimward);
  // A dark band inside the bottom edge over light content.
  color -= vec3(uBottomShade * bodyLuma * bottomW *
                exp(-max(inside, 0.0) / max(uBottomShadeWidth, 1e-3)));
  color -= vec3(uVolumeEnds * ends);

  vec2 lightPos = (uLight - vec2(0.5)) * uSurface;

  // Press glow centred on the light (the pointer while pressed).
  float glowR = max(uGlowRadius * min(uSurface.x, uSurface.y), 1.0);
  float d = length(p - lightPos) / glowR;
  color += vec3(uGlow * exp(-d * d));

  fragColor = uPass > 0.5 && uPass < 1.5
      ? vec4(sharpPass, 1.0)
      : vec4(clamp(color, 0.0, 1.0), 1.0 - beta);
}
