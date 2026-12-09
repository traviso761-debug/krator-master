# kits/star-arcology: plan

The Star Arcology: an Ancient arcology of terraced, layered star-plan halls standing in a star fort. Asked for by the owner
on 2026-12-08 ("a new arcology, Star arcology, a terraced, layered array of star-like structures") with five references:
an Ancient gate elevation (a dark faceted gable with gold circuit lines, cyan gem diamonds and a pointed arch, flanked by
small star-roofed wings and pillar clusters); two aerials of chevron chains of gabled stars on a black volcanic plain; a
model of a stepped star of rotated faceted layers among geometric gardens; and a star-fort island city with radial arms.

The site is not yet on the scale model: the page stands it on a flat cinder plain inside a ring of cinder cones, and the
gardens borrow the Northern Highlands kit's trees as a placeholder biome (README.md: a building set with no biome takes a
placeholder and expects it replaced). Placing it is a decision for the owner (a site in `openworld/PLAN-SITES.md`, a polity
and a state: intact, ruined or reclaimed).

## 0. Core adoption

Written before the first fragment (README.md, "CORE MODULES ARE NOT OPTIONAL"; `tools/check_core_use.py`).

| Module | How the kit uses it |
|---|---|
| `core/rand` | `KRAND.hash`, `KRAND.unit`, `KRAND.child`, `KRAND.gfbm`: spire heights, turret heights, bed jitter, tree picks, lit windows, the cinder plain's relief and colour. No `Math.random`, no sine hash |
| `core/space` | `KSPACE`: the garden beds are kept clear of every star, of each other and of the avenues on one grid |
| `core/tags` | `KTAGS`: every star and each of its tiers (with its decks' uses), the plinths, parapet, turrets, gate, portal, pools, lamps, beds and trees, registered before they are drawn |
| `core/drawn` | `KDRAWN.grid` for the cinder plain, `KDRAWN.fromObject` for the terrace lawn and paving, so the eye checks measure the drawn ground |
| `core/walk` | `KWALK`: the two terraces (polygons), the gate and terrace stairs (strips), blocks along every star's ground-floor walls, the parapet and the pool copings |
| `core/biome` | `buildlib.CORE_BIOME_MIN` and the fragments the Northern Highlands builders need: the gardens' trees, baked |
| `core/materials` | `KMAT` + `materials.json` + `tools/textures/pack.py`: Ancient hull metal, brushed steel facets, gold, basalt flags, flagstone paving, turf, vitrophyre cinder |
| `core/atmos` | `ATMOS.skyBiome` (the standard sky, gas giant and sun, overcast, snow-streaked ridges), `ATMOS.skylight` for the pools, day / dawn / night |
| `core/water` | `WATER.still` + `WATER.drawStill`: the three reflecting pools on the processional |
| `core/host` | `khost.FULL` + the polygon tool: camera, walker, inspector, marks, minimap, views, the probe |
| `core/shadow` | `KSHADOW`, off by default |
| `core/export` | the export container (the page's records go out through it) |
| `core/edits` | `host.edits_js` inlines `edits.json`; the plan takes `{set: {id: {...}}}` deltas by star id (`SA.applyEdits`) |

Not taken, one line each:

- `core/engine`: a single megastructure of faceted star prisms is drawn by its own merged-bucket builder (`50-sa-kit.js`), as Cascade and Arcoforte are; core/engine's `defBuilding` sheet is for kits of many small buildings.
- `core/city`, `core/hamlet`, `core/camp`: one pre-planned complex; a host settlement's streets join it at `SA.portals()`.
- `core/simulation`, `core/sched`, `core/clock` (beyond the host's): the life layer runs in a host settlement; `SA.settlementSlots()` hands it households, population and jobs by deck use.
- `core/world`, `core/coast`: not yet placed on the scale model (above).
- `core/ruins`: the arcology is drawn intact; a ruined state would take `KRUINS.watch` (below, next steps).
- `core/furnish`, `kits/catalog`, `kits/interiors`: no interiors drawn yet (next steps); the decks are records.
- `core/mask`, `core/lod`, `core/terrain`: analytic star geometry needs no raster mask; 66k triangles need no LOD; the ground is one analytic heightfield.
- `kits/crops`: the gardens are ornamental parterres, not fields.

## 1. The plan (`src/41-sa-plan.js`, `[G data]`)

- **Plinths.** The fort terrace: a 12-point star (tips 640 m, valleys 545 m on the four axes), 4 m high, a lawn. The grand terrace: an 8-point star (250 / 168 m), 2 m higher, paved.
- **The Grand Star.** Eight points, tip to the south. Five tiers, each a star prism whose short wall carries a glazed deck or two, then a folded ring roof (a steep stepped skirt to a gold fold line, a shallower upper slope) up to a paved terrace on which the next tier stands; the top tier is turned half a point and wears a faceted crown and a 40 m spire. 200 m to the spire's tip.
- **Chevron spines.** Five overlapping six-point stars down each of the east, west and north avenues, diminishing outward: the references' chevron chains. Consecutive links overlap; the chain is one building.
- **Satellites.** Four three-tier six-point stars on the diagonals among the gardens.
- **Kiosks and gate wings.** Sixteen one-tier garden kiosks on the 470 m ring; two wing stars flanking the gate.
- **The gate and the portal.** The Star Gate in the fort's south re-entrant (a notched pointed gable: `SA.gateFace`, ear-clipped by `SA.earcut`), and its smaller twin as the Grand Star's south door.
- **The processional.** The gate stair, three reflecting pools with diamond inlays between them, lamps, the terrace stair.
- **Gardens.** Diamond parterres in six rings, kept clear by `KSPACE`, each with two or three trees by reference.
- **Decks.** Every tier's decks (4.3 m) through its wall and the lower roof, each with a use (living, work, market, civic, rec) and an area: 127 decks, about 53 ha of floor.

## 2. The audit (`src/43-sa-audit.js`)

Every tier stands inside the terrace its lower tier leaves (1.5 m margin), the top tier carries a crown and spire, the
Grand Star stands on its terrace and rises past 150 m, every other star stays inside the parapet and off the grand terrace,
no two stars overlap (except consecutive links of a spine), the pools are clear of every star. Negatives in the node test
and `_api.hostNegatives()`.

## 3. Next steps (not done)

1. Interiors: the decks as rooms on `kits/interiors` and `core/furnish`, culture `ancient`, with a cut-away (`99-host-cutaway`) per tier.
2. States: a ruined state on `core/ruins` (fallen points, broken spires, `KRUINS.watch`) and a reclaimed one, as Cascade has.
3. A site on the scale model and its own biome's flora; then a host settlement joined at `SA.portals()`.
4. A Godot exporter for the plan records (they are already engine-neutral).
