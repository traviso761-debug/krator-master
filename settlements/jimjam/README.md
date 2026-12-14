# Jimjam City Kit

Jimjam is the exotic city of red and yellow brick with white marble trim: many domes, thick staged spires,
raised plazas, Tudor-style ornamental brick chimneys, and at its centre a temple whose arch frames the sun
at sunset on the summer solstice. This build is the **building kit**: every Jimjam building type, laid out
on one sheet for review. A city layout is a later phase.

```
python3 build.py                      # src/ + targets/kit/ -> dist/jimjam-kit.html (prints "syntax OK" when node is present)
python3 build.py --vendor-check       # vendored fragments still identical upstream?
python3 verify.py dist/jimjam-kit.html --assert --views "Opening,Overview" --out shots
python3 verify.py dist/jimjam-kit.html --views "Solstice — through the arch" --eval "()=>JSON.stringify(window._api.solsticeCheck())" --out shots
```

What is on the sheet: 39 buildings (9 houses in three wealth tiers, 8 shops, inn, tavern, caravanserai,
library, school, amphitheater, the solstice temple, Raja's palace and its sunray plaza, fortress,
barracks, four modular wall pieces plus a demo run, farm field, two farmhouses, granary, animated windmill,
two warehouses), plus the helper gallery, 9 furniture pieces and 2 placeholder plants. Every building has a
front view and an eye-level view in the view menu, every row has an aerial, and several have their own
(courts, the wall joints, the solstice sightline).

**The Order's chapterhouse on core/hall** (2026-12-07; `core/hall/PLAN-CHAPTERHOUSES.md`, HM-13, step C4): `jj_hall_chapter`
(`src/87hr-jj-hall-record.js`, `JJHALL`, a `KHALL.spec`; `src/87hs-jj-halls.js`, the dress) is the Long Count chapter of forty-five
monks in the Order's common form, drawn by the Iziz Vernacular's chapter drawer (`kits/iziz-vernacular/extra/87hc`, `vncDraw`, read
in place with its helpers 69b/69c, the hall drawer 87ha and the halls' furnishing pass 94h) in Jimjam's dress: banded red and yellow
brick, Cut-marble sills, jambs and copings, a cobalt mosaic string course, flat roofs behind banded parapets, the drum in banded
brick under the Order's terracotta cone, a marble jharokha over the inner passage, and the tower a Tudor clustered chimney stack (six
shafts in the six reliefs under one cap, the tallest at the outer corner carrying the aerial). The sheet stands it whole, cut at
the ground and cut at the upper storey east of the Civic row's end (`targets/kit/89z-rows.js`: a def marked `apart` is not laid in
a row, so no site moved), beside the older `jj_order_chapterhouse` (CH_G, `74b-jj-celestial.js`, untouched). The cuts' Oidong
benches and radio console come from the catalog (the kit page bundles `jimjam` and `oidong`). Views: `Order chapterhouse on
core-hall — whole and cuts`, `— gate`, `— three quarter`, `— tower`, `— ground cut above`, `— upper cut above`, `— beside the older
one`. Checks: `verify.py dist/jimjam-kit.html --assert` runs `hall-records`, `hall-layouts` and `chapterhouses`
(`kits/iziz-vernacular/hall_verify.py`). `src/69a5-jj-xf-keep.js` and `69c5-jj-xf-restore.js` keep the sheet's own group transform
round the Vernacular's helpers (KNOWN_ISSUES.md).

* `DESIGN.md`: the style brief as built (palette, materials, wealth tiers, lighting, the solstice rule).
* `API.md`: the contract: registry, layout, helpers, constants, how to add a building.
* `AGENT-BRIEF.md`: the brief the building agents worked from (helper conventions, materials, verification).
* `KNOWN_ISSUES.md`: what is weak or unfinished. `NOTES.md`: round by round.

Dev tools (project rule): core/host's (since 2026-10-15): inspector (I hover, a click: the core/tags record), marks (P),
minimap (M), walk mode (F), the pin (double-click); and the page's labels.

## Textures (the material library)

Since 2026-10-06 Jimjam takes its surfaces from the shared material library (`core/materials/PLAN.md`, "How a build
adopts the library"): `materials.json` maps each `JMAT` family (bricks, marble, ochre plaster, the three dome scales,
the sunray, the six shaft reliefs) to a library set in full colour; `python3 tools/textures/pack.py settlements/jimjam`
writes `tex/`, and `build.py` inlines it (generated fragment `46-matlib-pack.js`). The end of `src/60-jj-mat.js` swaps
the maps in; `?mat=proc` shows the procedural canvases. `window._materials` is the material table for the export.
Untextured materials (gold, iron, wood, canvas, glass, water) are unchanged.

## Level of detail

The page takes the shared LOD from `core/lod/` (read `core/lod/README.md`): `build.py` adds `09-lod.js` and
`97-lod-auto.js` to the fragment list, and 97 applies it to the finished scene. Big merged meshes are cut into
frustum-culled chunks that switch to clustered proxies with distance; instanced sets keep one draw call and drop their
smallest instances by screen size. The originals stay the raycast targets, so the inspector and `_api` see full detail.
The `LOD` panel (bottom right; `l` toggles it, `measure` renders the view both ways) reads draw calls and triangles.
`LOD.enabled=false` (or `?lod=0`) puts back the exact scene the build made; `LOD.stats()` and `LOD.measure()` are
there for verify.

Measured 2026-10-01, 1000x640, SwiftShader on a shared 4-core machine (`LOD.flush()` then `LOD.measure()`; triangles and
draw calls as three.js counts them. Frame times were too noisy under the shared load to quote):

| View | LOD off: calls / triangles | LOD on: calls / triangles |
|---|---|---|
| Overview | 538 / 1.78 M | 344 / 0.56 M |
| Furniture and flora, eye level | 537 / 1.78 M | 401 / 0.86 M |

The kit sheet is mostly instanced detail (furniture, ornament, plants) spread over a long sheet, so far rows drop their
small pieces and simplify their bigger ones. The eye-level view looks the same with LOD on and off.

## Modular houses (JJMOD)

`python3 tools/build.py settlements/jimjam --modular` writes `dist/jimjam-modular.html`: the ordinary houses of the city and
its hanḍu farm belt on `core/modhouse` (`PLAN-MODULAR-HOUSES.md`). The record is `extra/88p-jj-mod-record.js` (`JJMOD`: ten
frames, five wards, the census trades, storeys, the states new, kept and worn, and the household's birth-reading as colour;
growth by a storey, `JJMOD.grow`), the planner `extra/88q-jj-mod-plan.js` (`JJPLAN`), the drawer `extra/88r-jj-mod-draw.js`.
The page is on the Iziz Vernacular's sheet contract (`modular.py`), not the kit sheet: its houses are hollow, every door cut
and every room furnished. Jimjam's `src/` is not read, so the kit sheet, the city and Dilihan's pages are untouched. Checks:
`node tests/test-jj-mod.js`, `python3 verify.py dist/jimjam-modular.html --assert --interiors`, the as-built
(`asbuilt/modular/REVIEW.md`).
