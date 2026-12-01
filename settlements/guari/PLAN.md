# Guari: the capital of the Four Benches (G6)

The Guari's capital on the eastern highlands' puna (`kits/guari/PLAN.md` sections 2-7; `biomes/ehighlands/PLAN-PLATEAU.md`
section 7, phase G6). Built natively in Godot like Esper (`settlements/esper/PLAN.md`): the ground baked here
(`tools/bake_ground.py`, G1), the town laid out on `core/city` in node and baked to records, Godot drawing the records with the
kit's native builders (`godot/guari/gu_arch.gd` on `godot/krator/kbuild.gd`, G2). The props, the furniture and the interiors
are the garment session's (G3); the people G4; the clips G5; the life G7.

## 1. Core adoption (written first, CLAUDE.md)

| Need | Module | How Guari takes it |
|---|---|---|
| The layout: streets, lots, infill | `core/city` (`KCITY.create`, `rand: 'krand'`) | `src/40-gu-town.js`, run in node by `gu-load.js` (Esper's loader shape), baked by `bake_guari.js` to `godot/data/guari/guari-laid.json`; `test-gu-town.js` |
| Seeds | `core/rand` (`KRAND`), `godot/tests/rand/krand.gd` | every placement a hash of (site, index, salt); no `Math.random`, no sin hash |
| Spatial occupancy | `core/space` (`KSPACE`, through core/city) | no grid of Guari's own |
| The ground | `godot/esper/es_ground.gd` on `godot/data/guari` | `height_at`, `wet_at`, `lake_at`; the laid records carry their ground |
| The buildings | `godot/guari/gu_arch.gd`, `godot/krator/kbuild.gd` | one `draw_*` per kind into a builder; the town draws its lots chunk by chunk (one KBuild a 120 m cell) |
| Materials | `kits/guari/materials.json` (the library pack) | Skywatch's world-metre triplanar PBR (`gu_materials.gd`) |
| Water | `shaders/water_still.gdshader` (core/water's still water) | the canals and the plaza's basin, gravity-fed from the streams above the basin |
| In-world writing | `krator/kscript_plaques.gd` | khipu panels in the Qori script; no English anywhere |
| The flora off the town | `guari/gu_puna.gd` (Esper's desert exclusion), `guari/gu_sampler.gd` | the laid zone, the plots and the extras marked; the sward reads `keep_outs` |
| The roads out | `core/world` (`ROADS`, 42-world-roads.js) | `src/42-gu-country.js`, in node on a `WORLD` made of the baked ground (`gu-load.js`) |
| Hamlets (camps later) | `core/hamlet` (`KHAMLET.village`; the Guari's row `core/hamlet/ext/21-hamlet-guari.js`), `core/camp` | **G6c** | the roads out and the hamlets | **done (2026-12-01)**: four roads routed on the land by core/world's `ROADS` (a 6 m llama road held to 10 %): south to Qoripata (22 km, it reaches the town), north to Kallpamarca, east to Chakipunku, west and north to Tiguantin Viejo (43-45 km, to the bake's edge on the line to their towns); drawn as earth to 9 km (the near and mid rings; beyond, the wide ring's 160 m cells are too coarse for a strip, and the records keep the whole road for the open world). Four hamlets on core/hamlet with the Guari's row (compounds, a wayside shrine, the headman's hall, storehouses, llama corrals, chuño floors): three herders' by bofedales on the north, west and east roads, one chuño hamlet on the south road, 1.5 km apart, 404 people, each joined to its road by a lane. `test-gu-town.js` 30/30; `guari_test.gd` 41/41 (a walk from the road into a hamlet). Fixed on the way: the ground module's coarser collision maps stood over the finer ground where it dips (a ceiling 6 km out); their samples inside the finer map now sink (`esper/es_ground.gd` `_sunk`) |

## 2. The site

The seat, scale model px 1095,911, about 3,500 m (`godot/data/guari/ground.json`: the frame is metres east (x) and south (z) of
the seat). The bake eased the basin's relief to 15 % over 700 m round the seat and cut no stream through it; the megabreccia's
blocks rise round it. Dsb-ET, about 800 mm. The Apu (the Lesser Throne) stands to the north-east.

## 3. The town (the layout's brief; proposals, the owner may move them)

About **8,400 people**. Andean, not walled: a dense town of **canchas** (walled compounds of two to four houses round a
courtyard, the llamas' corral in a corner) on a grid bent to the ground, quartered by four roads that meet at the plaza.

| Part | Where | Fabric |
|---|---|---|
| **The plaza and the huaca** | the centre | the great painted platform (`platform`) on the plaza's west side, its ramp and face toward the Apu over the plaza (east); the plaza open, about 120 x 90 m (the duels, the Double Dark); a stone basin fed by the canal |
| **The Four Benches' halls** | on the plaza's north (two), east and south sides | `hall`: each bench's hall fronting the plaza on its own quarter's side (Hanan Tiguantin north-west and Hatun Puna north-east, Chaki Punku east, Qollana Guari south; the huaca holds the west side) |
| **The four quarters** | between the roads | the lords' compounds (`cancha_lord`) next to the plaza, the larger households' (`cancha`) round them, the commoners' (`cancha_small`, `house`) outward; a quarter is its bench's |
| **The roads** | N, E, S, W from the plaza | north to Kallpamarca and the Apu's Pasture, east to Chakipunku, south to Qoripata (the Izani road), west down toward Viejo and the cloud forest |
| **The Izani tollhouse** | on the south road at the town's edge | `tollhouse`: Talia-style, lime-washed white |
| **The storehouses** | the rise north of the town | rows of `qollqa` (stone storehouses) along the contour |
| **Crafts** | the town's edges, downwind (east) | the lime kilns, the gourd-burners, the weavers' yards |
| **Outside** | round the town | `terraces` on the basin's slopes, `canal`s along the contours from the streams above the basin to them and to the plaza, the llama corrals, the chuño grounds |

## 4. The stages

| Stage | What | Done when |
|---|---|---|
| **G6a** | the layout (core/city) and its bake; the town drawn in chunks by the kit's builders; the plaza, the huaca, the halls, the canchas, the tollhouse; the flora off it; a walk from the edge to the plaza and up the huaca | **done (2026-12-01)**: 823 compounds (33 lords', 196 larger households', the rest commoners') for 8,719 people, the huaca, four halls, the tollhouse; drawn in 55 chunks (829k triangles, 440 draws, 22,100 volumetric shapes) in about 6 s; `test-gu-town.js` 16/16; `guari_test.gd` walks 578 m in by the south road, across the plaza and up into the huaca's shrine; GPU shots read |
| **G6b** | the blocks denser, the streets, the storehouses, the terraces and the canals outside | **done (2026-12-01)**: fewer and narrower streets (side streets 130 m apart, 3.6 m wide; main 5 m) and the **cancha lanes** (a step after core/city's own: a lane from the nearest way through each void, both its sides lined with compounds): 784 compounds for 8,516 people now cover 38.6 % of a 46 ha town (they covered 29 % of 62 ha); the streets and the plaza as packed earth (Esper's street strips, `esper/es_town.gd`); 72 **qollqa** (round stone storehouses) in four rows on the rise north of the town; two **canals** tapping the streams upstream and traced 780 m each along the contour with a 3 mm/m fall (130 segments, each its water's level), 19 **terrace** flights hung below them; the puna and the sward kept off all of it. `test-gu-town.js` 24/24 (density, gravity, terraces under their water, nothing outside in the town); `guari_test.gd` 38/38 |
| G6c | the roads out (to Qoripata, Kallpamarca, Chakipunku, Viejo) on the ground, the hamlets (`core/hamlet`) | roads walkable to the bake's edge |

**The town's water (the owner, 2026-12-01: "add the spring").** No stream and no wet ground stood above the town in the bake
(the nearest stream runs 973 m south-west, 110 m under the plaza), so the ground bake now gives one: a contact spring at the foot
of the block face north of the basin, where a permeable block rests on a tight one (`tools/bake_ground.py` 8b, `spring_site`:
found on the ground, at (78, -484), 31.5 m over the plaza, its seep a bofedal with a tongue down the slope; `ground.json`
`springs`; the heights are unchanged, only the wet field and the record). The town takes it: a spring-house over the outlet, a
stone trough, and a canal down the middle of the north road (Inca street canals: a lane each side to the compounds' gates, a
slab bridge with its ramps where a street meets the road) to a stone basin on the plaza's north side; its water never rises.
`test-gu-town.js` 26/26 (the spring above the plaza feeding the basin, the bridges); `guari_test.gd` walks across a bridge.

## 5. Checks

The town is rebuilt from its records: `node settlements/guari/bake_guari.js` after any change to `src/40-gu-town.js` or the
ground (`--check` says whether the committed `guari-laid.json` is fresh).

**Node** (`test-gu-town.js`): no two lots cross; every lot on ground under `maxSlope`; the plaza open; every road reaches the
plaza; the census within 8,000-8,800. **Headless** (`godot/tests/guari_test.gd`): every laid lot drawn; volumetric colliders
only; no Label3D; the walker walks from the town's edge to the plaza and climbs the huaca. **GPU**: shots through
`tools/harness.py lock` on a lane, every PNG read.
