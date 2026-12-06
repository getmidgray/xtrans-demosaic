// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_cfa;

void main() {
  ivec2 p = raw();
  if (colourAt(p) == 1) {
    o = vec4(0.0);
    return;
  }
  int row = phase(p).y;
  ivec2 lead = ivec2(0);
  if (row == 0 && colourAt(p + ivec2(-1, 0)) != 1) lead = ivec2(-1, 0);
  if (row == 2) lead = ivec2(0, -1);
  float low = 1e9;
  float high = -1e9;
  for (int c = 0; c < 6; c++) {
    float v = at(u_cfa, lead + hexAt(p + lead, c)).r;
    low = min(low, v);
    high = max(high, v);
  }
  o = vec4(low, high, 0.0, 1.0);
}
