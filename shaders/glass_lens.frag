#version 460 core

#include <flutter/runtime_effect.glsl>

// Tier 2 of Glass: the edges of the pane bend what lies behind them. The
// first uniform and the first sampler are the ImageFilter.shader contract: the
// engine sets u_size to the size of the input and binds the input to
// u_texture. The other uniforms are in device pixels and are set once per
// pane: u_pane is its rect (x, y the origin, z, w the size) in the space of
// the input, u_band and u_strength the lens.
uniform vec2 u_size;
uniform vec4 u_pane;
uniform float u_band;
uniform float u_strength;
uniform sampler2D u_texture;

out vec4 frag_color;

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 half_size = u_pane.zw * 0.5;
  vec2 offset = pos - (u_pane.xy + half_size);

  // Per axis, how far the pixel is from the nearest edge of the pane on that
  // axis, turned into a pull that is 1 on the edge and fades to 0 at the inner
  // end of the band. Each axis pulls on its own, so a corner bends on both.
  vec2 depth = half_size - abs(offset);
  vec2 pull = 1.0 - smoothstep(vec2(0.0), vec2(u_band), depth);

  // What lies outside the pane passes through unchanged.
  vec2 inside = step(vec2(0.0), depth);
  pull *= inside.x * inside.y;

  // The sample is taken further out than the pixel, so the content near the
  // edge is drawn pressed towards it, as through the rim of a lens.
  vec2 source = pos + sign(offset) * pull * pull * u_strength;
  vec2 uv = clamp(source / u_size, vec2(0.0), vec2(1.0));

#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif

  frag_color = texture(u_texture, uv);
}
