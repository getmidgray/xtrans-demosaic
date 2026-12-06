import assert from "node:assert/strict";
import { test } from "node:test";
import { librawHexagons } from "../ts/librawXtrans.ts";

const PATTERN = ["GBGGRG", "RGRBGB", "GBGGRG", "GRGGBG", "BGBRGR", "GRGGBG"];
const color = (row: number, col: number) => "RGB".indexOf(PATTERN[row % 6][col % 6]);

test("the six nearest sites around a red or blue site are green, and the solitary green has no green neighbour", () => {
  const { hex, solitary } = librawHexagons(color);
  const at = (row: number, col: number) => color((row + 600) % 6, (col + 600) % 6);
  for (let row = 0; row < 3; row++)
    for (let col = 0; col < 3; col++) {
      if (at(row, col) === 1) continue;
      for (let c = 0; c < 6; c++) {
        const i = ((row * 3 + col) * 8 + c) * 2;
        assert.equal(at(row + hex[i + 1], col + hex[i]), 1, `site ${row},${col} offset ${c}`);
      }
    }
  const [sc, sr] = solitary;
  assert.equal(at(sr, sc), 1);
  for (const [dr, dc] of [
    [0, 1],
    [0, -1],
    [1, 0],
    [-1, 0],
  ])
    assert.notEqual(at(sr + dr, sc + dc), 1);
});
