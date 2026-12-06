// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_buf;

float spread(ivec2 d) {
  float g = at(u_buf, ivec2(0)).g;
  return abs(g - at(u_buf, d).g) + abs(g - at(u_buf, -d).g);
}

void main() {
  ivec2 p = raw();
  vec4 v = at(u_buf, ivec2(0));
  int own = colourAt(p);
  if (own == 1) {
    o = v;
    return;
  }
  int f = 2 - own;
  bool horizontal = phase(p).y == 0;
  ivec2 c = horizontal ? ivec2(1, 0) : ivec2(0, 1);
  ivec2 h = 3 * c.yx;
  bool near = u_buffer > 1 || ((u_buffer & 1) == 1) != horizontal || spread(c) < 2.0 * spread(h);
  ivec2 i = near ? c : h;
  vec4 a = at(u_buf, i);
  vec4 b = at(u_buf, -i);
  v[f] = max((a[f] + b[f] + 2.0 * v.g - a.g - b.g) / 2.0, 0.0);
  o = v;
}
