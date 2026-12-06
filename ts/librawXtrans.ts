// SPDX-FileCopyrightText: 1997-2018 Dave Coffin (dcraw.c)
// SPDX-FileCopyrightText: 2019-2026 LibRaw LLC (info@libraw.org)
// SPDX-FileCopyrightText: 2026 Midgray contributors
// SPDX-License-Identifier: CDDL-1.0
// SPDX-FileComment: Modification of LibRaw src/demosaic/xtrans_demosaic.cpp (revision db16f5e6c681b37225c7ab5c1f6fa987a0b630ad), Frank Markesteijn's algorithm for Fuji X-Trans sensors, ported to TypeScript. Contributor of this modification: Midgray contributors.
const ORTH = [1, 0, 0, 1, -1, 0, 0, -1, 1, 0, 0, 1];
const PATT = [
  [0, 1, 0, -1, 2, 0, -1, 0, 1, 1, 1, -1, 0, 0, 0, 0],
  [0, 1, 0, -2, 1, 0, -2, 0, 1, 1, -2, -2, 1, -1, -1, 1],
];

export function librawHexagons(color: (row: number, col: number) => number) {
  const at = (row: number, col: number) => color((row + 6) % 6, (col + 6) % 6);
  const hex = new Int32Array(3 * 3 * 8 * 2);
  const solitary: [number, number] = [0, 0];
  for (let row = 0; row < 3; row++)
    for (let col = 0; col < 3; col++) {
      let ng = 0;
      for (let d = 0; d < 10; d += 2) {
        const g = at(row, col) === 1 ? 1 : 0;
        ng = at(row + ORTH[d], col + ORTH[d + 2]) === 1 ? 0 : ng + 1;
        if (ng === 4) {
          solitary[0] = col;
          solitary[1] = row;
        }
        if (ng !== g + 1) continue;
        for (let c = 0; c < 8; c++) {
          const v = ORTH[d] * PATT[g][c * 2] + ORTH[d + 1] * PATT[g][c * 2 + 1];
          const h = ORTH[d + 2] * PATT[g][c * 2] + ORTH[d + 3] * PATT[g][c * 2 + 1];
          const i = ((row * 3 + col) * 8 + (c ^ ((g * 2) & d))) * 2;
          hex[i] = h;
          hex[i + 1] = v;
        }
      }
    }
  return { hex, solitary };
}

type Formats = "rg32f" | "rgba32f";
export type Step<T> = (
  name: string,
  format: Formats,
  inputs: Record<string, T>,
  buffer?: number,
  last?: boolean,
) => T;

export function librawXtransPasses<T>(cfa: T, step: Step<T>, release: (t: T) => void): T {
  const minmax = step("lxMinmax", "rg32f", { u_cfa: cfa });
  const greens = step("lxGreen", "rgba32f", { u_cfa: cfa, u_minmax: minmax });
  release(minmax);
  const bufs = [0, 1, 2, 3].map((k) => {
    const first = step("lxSolitary", "rgba32f", { u_cfa: cfa, u_greens: greens }, k);
    const second = step("lxRedblue", "rgba32f", { u_buf: first }, k);
    release(first);
    const third = step("lxBlock", "rgba32f", { u_buf: second }, k);
    release(second);
    return third;
  });
  release(greens);
  const all = { u_b0: bufs[0], u_b1: bufs[1], u_b2: bufs[2], u_b3: bufs[3] };
  const drv = step("lxDrv", "rgba32f", all);
  const homo = step("lxHomo", "rgba32f", { u_drv: drv });
  release(drv);
  const out = step("lxFinal", "rgba32f", { u_cfa: cfa, u_homo: homo, ...all }, 0, true);
  for (const t of [homo, ...bufs]) release(t);
  return out;
}
