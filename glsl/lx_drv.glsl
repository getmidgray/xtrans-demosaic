// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to GLSL. Contributor of this modification: Midgray contributors.
uniform sampler2D u_b0;
uniform sampler2D u_b1;
uniform sampler2D u_b2;
uniform sampler2D u_b3;

float curve(float t) {
  return t > 0.008856 ? pow(max(t, 1e-6), 1.0 / 3.0) : 7.787 * t + 16.0 / 116.0;
}

vec3 lab(vec3 c) {
  float x = curve(dot(c, vec3(0.4124, 0.3576, 0.1805)) / 0.9505);
  float y = curve(dot(c, vec3(0.2126, 0.7152, 0.0722)));
  float z = curve(dot(c, vec3(0.0193, 0.1192, 0.9505)) / 1.089);
  return vec3(116.0 * y - 16.0, 500.0 * (x - y), 200.0 * (y - z));
}

float derivative(sampler2D t, ivec2 e) {
  vec3 d = 2.0 * lab(at(t, ivec2(0)).rgb) - lab(at(t, e).rgb) - lab(at(t, -e).rgb);
  return sq(d.x) + sq(d.y + d.x * 500.0 / 232.0) + sq(d.z - d.x * 500.0 / 580.0);
}

void main() {
  o = vec4(
    derivative(u_b0, ivec2(1, 0)),
    derivative(u_b1, ivec2(0, 1)),
    derivative(u_b2, ivec2(1, 1)),
    derivative(u_b3, ivec2(-1, 1))
  );
}
