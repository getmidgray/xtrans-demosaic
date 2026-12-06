// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_cfa;
uniform sampler2D u_minmax;

float g(ivec2 d) {
  return at(u_cfa, d).r;
}

void main() {
  ivec2 p = raw();
  float c0 = g(ivec2(0));
  if (colourAt(p) == 1) {
    o = vec4(c0);
    return;
  }
  ivec2 h0 = hexAt(p, 0);
  ivec2 h1 = hexAt(p, 1);
  ivec2 h2 = hexAt(p, 2);
  ivec2 h3 = hexAt(p, 3);
  float colour[4];
  colour[0] = (174.0 * (g(h1) + g(h0)) - 46.0 * (g(2 * h1) + g(2 * h0))) / 256.0;
  colour[1] = (223.0 * g(h3) + 33.0 * g(h2) + 92.0 * (c0 - g(-h2))) / 256.0;
  for (int c = 0; c < 2; c++) {
    ivec2 h = hexAt(p, 4 + c);
    colour[2 + c] = (164.0 * g(h) + 92.0 * g(-2 * h) + 33.0 * (2.0 * c0 - g(3 * h) - g(-3 * h))) / 256.0;
  }
  vec2 limit = at(u_minmax, ivec2(0)).rg;
  int flip = phase(p).y == 0 ? 1 : 0;
  vec4 greens = vec4(0.0);
  for (int c = 0; c < 4; c++) greens[c ^ flip] = clamp(colour[c], limit.x, limit.y);
  o = greens;
}
