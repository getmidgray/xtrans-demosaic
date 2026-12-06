// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_cfa;
uniform sampler2D u_greens;

float value(ivec2 d) {
  return at(u_cfa, d).r;
}

float green(ivec2 d) {
  return colourAt(raw() + d) == 1 ? value(d) : at(u_greens, d)[u_buffer];
}

vec3 along(ivec2 e, int h) {
  vec3 colour = vec3(0.0);
  float difference = 0.0;
  for (int c = 0; c < 2; c++) {
    ivec2 d = e * (c + 1);
    float g = 2.0 * green(ivec2(0)) - green(d) - green(-d);
    colour[c == 0 ? h : 2 - h] = g + value(d) + value(-d);
    difference += sq(green(d) - green(-d) - value(d) + value(-d)) + sq(g);
  }
  colour.g = difference;
  return colour;
}

void main() {
  ivec2 p = raw();
  int own = colourAt(p);
  vec3 rgb = vec3(0.0);
  rgb[own] = value(ivec2(0));
  rgb.g = green(ivec2(0));
  if (phase(p) == ivec2(0)) {
    int h = colourAt(p + ivec2(1, 0));
    vec3 across = along(ivec2(1, 0), h);
    vec3 down = along(ivec2(0, 1), 2 - h);
    bool horizontal = u_buffer == 0 || (u_buffer > 1 && across.g < down.g);
    vec3 pick = horizontal ? across : down;
    rgb.r = max(pick.r / 2.0, 0.0);
    rgb.b = max(pick.b / 2.0, 0.0);
  }
  o = vec4(rgb, 1.0);
}
