# X-Trans demosaic for WebGL

A GLSL (WebGL 2) port of the X-Trans demosaic in [LibRaw](https://github.com/LibRaw/LibRaw), Frank Markesteijn's algorithm for Fujifilm X-Trans sensors, one pass with four directions. These are the files Midgray, a RAW photo editor that runs in the browser, uses for X-Trans; they are published here because the licence they were taken under requires it.

## Licence and origin

- Licence: [CDDL-1.0](LICENSE). LibRaw is offered under LGPL-2.1 or CDDL-1.0; these files were taken under CDDL-1.0.
- Source: `src/demosaic/xtrans_demosaic.cpp` of LibRaw at revision `db16f5e6c681b37225c7ab5c1f6fa987a0b630ad`.
- Copyright: 1997-2018 Dave Coffin (dcraw.c); 2019-2026 LibRaw LLC (info@libraw.org); 2026 Midgray contributors for the modification. Each file carries these notices as SPDX lines.

Only the files derived from LibRaw are here. The rest of Midgray is not covered by this licence and is not part of this repository.

## Files

| File | Step |
|---|---|
| `ts/librawXtrans.ts` | The table of green hexagons for the 6×6 pattern, the position of the solitary green, and the order of the passes |
| `glsl/lx.glsl` | Shared declarations: the hexagon table and the phase of a site in the 3×3 cell |
| `glsl/lx_minmax.glsl` | Lowest and highest green around each red or blue site |
| `glsl/lx_green.glsl` | Four directional green estimates, clamped to that range |
| `glsl/lx_solitary.glsl` | Red and blue at the solitary green sites, per direction |
| `glsl/lx_redblue.glsl` | Red at blue sites and blue at red sites |
| `glsl/lx_block.glsl` | Red and blue in the 2×2 blocks of green |
| `glsl/lx_drv.glsl` | CIELab second differences per direction |
| `glsl/lx_homo.glsl` | Homogeneity counts |
| `glsl/lx_final.glsl` | The mean of the most homogeneous directions |

## What the shaders expect from the host

The shaders are fragments: the host prepends a preamble and supplies the helpers and inputs below. These are not derived from LibRaw and are not included.

- `#version 300 es`, high precision, `out vec4 o`.
- `ivec2 here()`: the integer fragment coordinate.
- `ivec2 raw()`: the position of the fragment in the mosaic.
- `ivec2 mirror(ivec2 p)`: `p` reflected into the mosaic.
- `int colourAt(ivec2 p)`: the filter colour at a mosaic position, 0 red, 1 green, 2 blue.
- `vec4 at(sampler2D t, ivec2 d)`: `texelFetch` of the texel at the fragment plus `d`.
- `float sq(float)`, `uniform ivec2 u_rawSize`, `uniform vec3 u_wb`.
- `u_cfa`: one-channel float texture of the mosaic, normalized to 0 to 1 and multiplied by the white balance.
- 32-bit float render targets; every pass covers the output region plus an 18 px border.

## Differences from the source

- Values are floats in 0 to 1 and are not clipped at the top.
- LibRaw's tiles and their overlap are replaced by the host's regions with a border.
- CIELab is computed from the white-balanced camera values as if they were sRGB; LibRaw uses the camera matrix.
- The lowest and highest green of a pair of red and blue sites always come from the left or upper site; the loop in the source makes an exception for the first pair of a row.
- The 8 px at the image edge are a distance-weighted mean of the same colour over 5×5, instead of LibRaw's border interpolation.
- Only the one-pass variant is ported.

## Use

```
npm install github:getmidgray/xtrans-demosaic#v1.0.0
```

Import the shaders as text with your bundler (`@getmidgray/xtrans-demosaic/glsl/lx_green.glsl`) and the table and pass order from `@getmidgray/xtrans-demosaic/librawXtrans.ts`.

## Versions

Midgray pins a tag of this repository, so the files it ships are the files at that tag.
