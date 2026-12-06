// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform ivec2 u_hex[72];
uniform ivec2 u_solitary;
uniform int u_buffer;

int wrap3(int v) {
  return ((v % 3) + 3) % 3;
}

ivec2 hexAt(ivec2 p, int c) {
  return u_hex[(wrap3(p.y) * 3 + wrap3(p.x)) * 8 + c];
}

ivec2 phase(ivec2 p) {
  return ivec2(wrap3(p.x - u_solitary.x), wrap3(p.y - u_solitary.y));
}
