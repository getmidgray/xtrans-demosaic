// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_buf;

void main() {
  ivec2 p = raw();
  vec4 v = at(u_buf, ivec2(0));
  ivec2 at3 = phase(p);
  if (colourAt(p) != 1 || at3.x == 0 || at3.y == 0) {
    o = v;
    return;
  }
  ivec2 first = hexAt(p, 2 * u_buffer);
  ivec2 second = hexAt(p, 2 * u_buffer + 1);
  vec4 a = at(u_buf, first);
  vec4 b = at(u_buf, second);
  vec2 rb;
  if (first + second != ivec2(0)) {
    float g = 3.0 * v.g - 2.0 * a.g - b.g;
    rb = (g + 2.0 * a.rb + b.rb) / 3.0;
  } else {
    float g = 2.0 * v.g - a.g - b.g;
    rb = (g + a.rb + b.rb) / 2.0;
  }
  rb = max(rb, vec2(0.0));
  o = vec4(rb.x, v.g, rb.y, 1.0);
}
