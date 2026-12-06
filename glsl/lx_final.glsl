// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_cfa;
uniform sampler2D u_homo;
uniform sampler2D u_b0;
uniform sampler2D u_b1;
uniform sampler2D u_b2;
uniform sampler2D u_b3;

vec3 edge() {
  ivec2 p = raw();
  vec3 sum = vec3(0.0);
  vec3 weight = vec3(0.0);
  for (int y = -2; y <= 2; y++)
    for (int x = -2; x <= 2; x++) {
      ivec2 q = p + ivec2(x, y);
      if (q != mirror(q)) continue;
      int k = colourAt(q);
      float w = 1.0 / float(1 + x * x + y * y);
      sum[k] += w * at(u_cfa, ivec2(x, y)).r;
      weight[k] += w;
    }
  vec3 rgb = sum / max(weight, vec3(1e-6));
  rgb[colourAt(p)] = at(u_cfa, ivec2(0)).r;
  return rgb;
}

void main() {
  ivec2 p = raw();
  if (any(lessThan(p, ivec2(8))) || any(greaterThanEqual(p, u_rawSize - 8))) {
    o = vec4(edge() / u_wb, 1.0);
    return;
  }
  vec4 homo = vec4(0.0);
  for (int y = -2; y <= 2; y++)
    for (int x = -2; x <= 2; x++) homo += at(u_homo, ivec2(x, y));
  float most = max(max(homo.x, homo.y), max(homo.z, homo.w));
  most -= floor(most / 8.0);
  vec4 use = vec4(greaterThanEqual(homo, vec4(most)));
  vec3 rgb = use.x * at(u_b0, ivec2(0)).rgb + use.y * at(u_b1, ivec2(0)).rgb + use.z * at(u_b2, ivec2(0)).rgb + use.w * at(u_b3, ivec2(0)).rgb;
  o = vec4(rgb / (use.x + use.y + use.z + use.w) / u_wb, 1.0);
}
