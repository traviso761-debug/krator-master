# kits/korona: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 13 (11%) | 0 (0%) | 0 (0%) | 9 (7%) | 100 (82%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 4.2 | [web] | 0 | 0 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/10-kor-data.js` | 13.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KOR_SUBTRADITIONS, KOR_ROWS, korHamParse (6-tone Hām parser), KOR_CENTRE, KOR_TRADES |
| `src/20-kor-kit.js` | 23.9 | [draw] | 10 | 0 | 0 | 0 | 0 | 46 | 0 | 0 | 0 | 0 | 0 | palette, trimmed walls, plinths, 3D Hām grooves, liana lashings, silk canopies, turf & reed vaults |
| `src/30-kor-tepui.js` | 26.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 95 | 0 | 0 | 0 | 0 | 0 | 7 KT7 Tepui Quartzite & Liana ASSET buildings (0 metal, 0 alphabet letters) |
| `src/40-kor-hoar.js` | 12.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 40 | 0 | 0 | 0 | 0 | 0 | 4 K7 Hoar-Table Cold-Turf (+3,825 m) ASSET buildings |
| `src/50-kor-toad.js` | 13.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 35 | 0 | 0 | 0 | 0 | 0 | 4 K4/K5 Inner-Lake Toad-Men Stilt & Reed Pile ASSET buildings |
| `src/60-sh-silkhead.js` | 23.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 76 | 0 | 0 | 0 | 0 | 0 | 5 KH6 Silkhead Guild Entrepôt ASSET buildings (0 iron fasteners in sh_magnet_assay) |
| `src/90-kor-sheet.js` | 4.7 | [web] | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | sheet layout & window._kit probe |
| `src/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page tail |

## Notes

- `src/10-kor-data.js` is pure `[G data]` with zero DOM, canvas, or `THREE` references.
- `extra/61-sh-chapter.js` ([draw]: Silkhead's dress and the `sh_order_chapter` ASSET on `KHALL.drawChapter`; `SHHALL` and the record
  are core/hall's `[G data]`) and `extra/92-sh-chapter-sheet.js` ([web]: the chapters page's sheet) are read by `build.py --chapters`
  only; the audit covers `src/`.
