# kits/korona: port audit

*Written for `tools/check_port.py` (GODOT-PLAN.md, section 3). `[G data]` fragments remain 100% free of browser/THREE APIs.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 8 (11%) | 0 (0%) | 0 (0%) | 7 (9%) | 60 (80%) |

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 2.6 | [web] | 0 | 0 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/10-kor-data.js` | 7.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KOR_SUBTRADITIONS, KOR_ROWS, korHamParse (6-tone Hām parser), KOR_CENTRE, KOR_TRADES |
| `src/20-kor-kit.js` | 15.2 | [draw] | 4 | 0 | 0 | 0 | 0 | 42 | 0 | 0 | 0 | 0 | 0 | palette, trimmed walls, plinths, 3D Hām grooves, liana lashings, silk canopies, turf & reed vaults |
| `src/30-kor-tepui.js` | 16.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 95 | 0 | 0 | 0 | 0 | 0 | 7 KT7 Tepui Quartzite & Liana ASSET buildings (0 metal, 0 alphabet letters) |
| `src/40-kor-hoar.js` | 10.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 64 | 0 | 0 | 0 | 0 | 0 | 4 K7 Hoar-Table Cold-Turf (+3,825 m) ASSET buildings |
| `src/50-kor-toad.js` | 10.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 68 | 0 | 0 | 0 | 0 | 0 | 4 K4/K5 Inner-Lake Toad-Men Stilt & Reed Pile ASSET buildings |
| `src/60-sh-silkhead.js` | 14.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 88 | 0 | 0 | 0 | 0 | 0 | 5 KH6 Silkhead Guild Entrepôt ASSET buildings (0 iron fasteners in sh_magnet_assay) |
| `src/90-kor-sheet.js` | 4.2 | [web] | 0 | 0 | 3 | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | sheet layout & window._kit probe |
| `src/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page tail |

## Notes

- `src/10-kor-data.js` is pure `[G data]` with zero DOM, canvas, or `THREE` references.
