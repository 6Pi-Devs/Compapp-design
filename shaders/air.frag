#version 460 core

// The Air ground of compapp_design, drawn in one pass: four pools of light
// over the ground colour, then a fine grain that only leans towards the
// ground. AirShaderPainter places the pools; the shader holds no clock.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uGround;

// Each pool: centre x, centre y, radius and blur sigma, in local pixels.
uniform vec4 uPool0;
uniform vec4 uPool1;
uniform vec4 uPool2;
uniform vec4 uPool3;

uniform vec4 uLight0;
uniform vec4 uLight1;
uniform vec4 uLight2;
uniform vec4 uLight3;

// The most the grain leans towards the ground.
uniform float uGrain;

out vec4 fragColor;

// The Gaussian edge of a blurred disc as the static mesh draws it: linear
// between the light left at radius + k * sigma, for k = -2 to 3.
float edgeLight(float d, float radius, float sigma) {
  float inner = radius - 2.0 * sigma;
  if (d <= inner) {
    return mix(1.0, 0.977, d / inner);
  }
  float k = (d - radius) / sigma;
  if (k < -1.0) {
    return mix(0.977, 0.841, k + 2.0);
  }
  if (k < 0.0) {
    return mix(0.841, 0.5, k + 1.0);
  }
  if (k < 1.0) {
    return mix(0.5, 0.159, k);
  }
  if (k < 2.0) {
    return mix(0.159, 0.023, k - 1.0);
  }
  if (k < 3.0) {
    return mix(0.023, 0.0, k - 2.0);
  }
  return 0.0;
}

vec3 pool(vec3 below, vec2 point, vec4 geometry, vec4 light) {
  float share = edgeLight(distance(point, geometry.xy), geometry.z, geometry.w);
  return mix(below, light.rgb, share);
}

float grain(vec2 point) {
  return fract(sin(dot(point, vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
  vec2 point = FlutterFragCoord().xy;
  vec3 color = uGround.rgb;
  color = pool(color, point, uPool0, uLight0);
  color = pool(color, point, uPool1, uLight1);
  color = pool(color, point, uPool2, uLight2);
  color = pool(color, point, uPool3, uLight3);
  color = mix(color, uGround.rgb, grain(floor(point)) * uGrain);
  fragColor = vec4(color, 1.0);
}
