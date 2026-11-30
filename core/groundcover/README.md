# core/groundcover: where grass may grow inside a settlement (`KGCOVER`)

The owner's ask (`HANDOFF-REBUILD.md`, top section, B1): 3D grass inside settlements where it belongs (lawns, parks,
orchards, unpaved courtyards and yards, roadside verges), and strictly never on paved streets and alleys, building
footprints, indoor floors or water channels. The owner's constraint: **the mask is data**, so Godot reads the same
records later. Nothing three.js-only decides where grass goes.

So the module is two halves:

| File | Tag | What |
|---|---|---|
| `10-gcover-core.js` | `[G data]` | the cover grid: classes, stamping, queries, the wear, export and load |
| `20-gcover-city.js` | `[G data]` | `KGCOVER.fromCity`: a core/city plan (its raster, ways, lots, greens) to a cover |
| `22-gcover-tags.js` | `[G data]` | `KGCOVER.fromTags`: core/tags records (plus the host's ways and shapes) to a cover |
| `50-gcover-host.js` | host | `KGCOVER.sward`: the cover bound to core/biome's sward; `KGCOVER.auditSward` for verify |
| `test-gcover.js` | | the node test (`node core/groundcover/test-gcover.js`) |

The data files touch no THREE, DOM or canvas: plain arrays and functions on records. The host file is the only one
that knows about `BIO`.

## The cover

A grid over the settlement (default cell 1 m, its bounds from the records), one byte a cell, one class a cell:

| Code | Class | Grass | Where |
|---|---|---|---|
| 0 | `none` | the host's | outside the cover, or ground the settlement does not claim (the open country, water the raster leaves out) |
| 1 | `open` | .5 | open town ground no record claims (core/city's FREE and RESERVE cells) |
| 2 | `yard` | .7 | a lot's unbuilt ground behind and beside its building |
| 3 | `lawn` | 1 | parks |
| 4 | `verge` | .6 | the strip core/city keeps beside a highway (VERGE) |
| 5 | `orchard` | .8 | grass under fruit trees |
| 6 | `bare` | 0 | worked ground: fields, kitchen gardens, works yards |
| 7 | `court` | **never** | paved courts: a shop's or a civic lot's forecourt, a house's path to its street, plazas, markets |
| 8 | `street` | **never** | every way (street, alley, lane, highway) out to its kerb |
| 9 | `foot` | **never** | a building's footprint and its drip strip, walls, furniture, landmarks |
| 10 | `floor` | **never** | an indoor floor a host names apart from a footprint (a roofless court's floor, a hall open to the sky) |
| 11 | `water` | **never** | channels, pools, fountains |

The grass column is the density table (`KGCOVER.DENSITY`, overridable per cover: `opt.density = {yard: .5}`). The
last five are the strict set (`KGCOVER.DENY`): the check in every `verify.py` is that no grass instance stands on one.

**Stamping has a priority** (`none < open < yard = verge < lawn = orchard < bare < court < street < foot < floor <
water`): a later stamp never turns a denied cell back into grass, whatever order the host stamps in.

**The guarantee is geometric, not per cell centre.** A denied shape is stamped grown by half the cell's diagonal (plus
its own margin: the kerb, the drip), so every point of a grass cell, not just its centre, is clear of the shape. A
blade the sward scatters anywhere inside a yard cell cannot stand on the street or the wall beside it. The node test
proves it by throwing random points into grass cells and measuring them against the records.

**The wear**: grass thins toward a denied cell, over `KGCOVER.WEAR` (2.5 m): a two-pass chamfer distance over the
grid, so a lawn runs thick in its middle and thin at the kerb, the way a trodden edge does. `KGCOVER.density(C, x, z)`
is the class's density times the wear; `null` on `none` (the host decides), 0 on every non-grass class.

There is no randomness in the cover: it is geometry. The sward scatters its blades on its own KRAND lattice
(core/biome), so the same cover gives the same grass in three.js and Godot.

## core/city settlements: `KGCOVER.fromCity(o)`

```
const C = KGCOVER.fromCity({ R: SL.R, OCC: OCC, plan: PLAN, cell: 1,
  free: (x, z) => VC.outside([x, z]) ? 'none' : 'open',   // what FREE ground is (default 'open')
  extra: { foot: [...], court: [...], street: [...], bare: [...], orchard: [...], water: [...] },
  water: (x, z) => baseH(x, z) < 0.6 });
```

`OCC` may be left out: core/city's codes are fixed (`KGCOVER.CITY_OCC`), which matters on the pages whose city is
bundled in a closure (`kcity_bundle`) that exports `KCITY` but not `OCC`. `R` and `plan` still have to be reached
from inside that closure, or exported by it.

1. **The raster's base** (`R.at`, `R.own` at each cell centre): FREE and RESERVE as `o.free`; STREET and ALLEY
   `street`; LOT `yard` (split in 2); HARD `court` (civic lots and reserved ground: split in 2 when a lot owns it);
   GREEN by its green's kind (a park `lawn`, a plaza, market or muster `court`); VERGE `verge`; OUT `none`.
2. **Each standing lot is split** (`L.died == null`) in its own frame (`L.lot`: centre, frontage axis `u`, depth axis
   `v`): the side toward its street is the side of `v` its way's nearest point lies on. Then:
   - the whole lot `yard` (it replaces only the raster's yard, court and open cells: a street through it stays);
   - the **front strip** (from the building's front face to the lot's street edge): a paved `court` for the classes in
     `o.court` (default shop, tavern, inn, civic, landmark, market, temple), else a `court` path `o.path` wide (1.4 m)
     from the door to the street, the rest of the strip a front garden (`yard`);
   - the **footprint** (`L.bo`) grown by the drip strip `o.drip` (0.4 m): `foot`.
3. **Greens** again from their records (the raster's cell is coarse): a park's polygon `lawn`; a plaza's, market's
   or muster's `court`; a plaza's art `foot`.
4. **Every way** (`plan.ways`, highways too) `street` out to `w / 2 + o.kerb` (0.3 m) from its centreline.
5. **The host's extras** (`o.extra`): shapes by class (below), for what the plan does not hold (Voth's cantons, its
   wall, lamps, furniture, park walks, landmarks, fields, the orchard).
6. **Water** (`o.water(x, z)`): a grass cell whose centre is wet becomes `water`.

`KGCOVER.cityExact(plan, o)` is the independent check: a predicate `(x, z) -> reason | null` read straight from the
ways and the lots' footprints, with no grid. The tests and `verify.py` measure grass against it, not against the cover.

## Other settlements: `KGCOVER.fromTags(o)`

Any build that registers what it places in core/tags gets a cover from its records:

```
const C = KGCOVER.fromTags({ records: KTAGS.page, within: townPoly, base: 'open',
  ways: ROADS, extra: { court: [...], foot: [...] }, exact: OCC.list });
```

- `within` (a polygon) is the settlement's ground: inside it `o.base` (default `open`), outside `none`.
- **Each live record** (not removed, not an item set) by its class: `building`, `landmark`, `infrastructure`,
  `fixture`, `furniture`, `prop` `foot`; a `feature` by its types and key (`park` `lawn`; `plaza`, `fountain`,
  `market` `court`; anything named or keyed orchard `orchard`; `farm`, `garden` `bare`); `part`, `flora`, `life`,
  `vessel`, `vehicle` claim nothing (a part is inside its building; grass grows under a tree). Its shape: `size` and
  `ry` an oriented box, else `r` a disc.
- `o.exact`: the host's own exact footprints (`{x, z, hx, hz, ry}` boxes). A record whose base centre lies inside one
  takes that box instead of its disc: core/tags records are often inspector volumes (a disc round the building), and a
  town of discs loses its yards.
- `o.ways` (`{pts, w}`) `street` out to the kerb, then the extras, then water, as above.

`KGCOVER.tagsExact(o)` is its independent check (the ways, the records' and the exact boxes' footprints).

## Shapes (the extras)

`o.extra[class]` is a list of shapes, each one of: `{poly: [[x, z], ...]}` (or a bare polygon), `{pts, w}` (a
polyline of width w), `{x, z, r}` (a disc), `{x, z, hx, hz, ry}` (an oriented box, three's yaw: local x turns to
`(cos ry, -sin ry)`), `{c, u, hw, hd}` (core/city's OBB). `grow` on any shape grows it.

## Drawing it: `KGCOVER.sward(C, o)` (host)

core/biome's sward (`BIO.sward`, `30-core-foliage.js`) already scatters grass clumps on a KRAND lattice round the
camera and asks the host for a density and a skip. `KGCOVER.sward` starts it with:

- `density(x, z)`: the cover's, and outside the cover (`none`) the sward's own grid (where the kits placed grass);
- `skip(x, z)`: true on every non-grass class;
- the host's mask (`BIO.host.mask`) wrapped so it reads 1 on the cover's grass and 0 on the rest, the page's own mask
  outside. **Call it after the bake**: the placement passes read the mask too, and the town's trees are not the
  grass's business.

`o.camera`, `o.ground`, `o.maxTris` pass through to `BIO.sward`. One workaround lives here until the all-builds
rebuild: core/biome's update stops a ring at its first tile with no grass (TODO.md, the ride-along entry), and a town
is full of such tiles, so `KGCOVER.sward` gives an empty tile one zero-size placeholder far off the map. Nothing in the host decides where grass goes: it
reads `KGCOVER.density` and `KGCOVER.at`.

`KGCOVER.auditSward(C, o)` reads every grass instance the sward has made (its tile cache) plus a spread of fresh
tiles across the cover, and counts the ones standing on each class, and on `o.exact(x, z)` (the independent check).
`verify.py --assert` fails on any instance on `court`, `street`, `foot`, `floor` or `water`, or on the exact check,
and runs the negative: the same tiles made with the cover's skip and density switched off must find instances on
the street (a check that cannot fail measures nothing).

## Export (Godot)

`KGCOVER.export(C)` -> `{format: 'krator-gcover', version: 1, x0, z0, cell, nx, nz, names, density, wear, rle}`:
`rle` is the grid row by row (z then x) as `[code, run, code, run, ...]`. `KGCOVER.load(rec)` rebuilds the cover
(and its wear) from it; the test round-trips it. A Godot reader takes the same record: the class at a point is the run
holding `floor((z - z0) / cell) * nx + floor((x - x0) / cell)`.

## Which settlements take it

The pilots: **Voth** (`settlements/voth`, on core/city: `38-vc-flora.js` builds the cover, `55-vc-host.js` draws
it) and **Roketstad** (`settlements/highlands --target roketstad`, on core/tags: `92-rk-cover.js`). Another build
takes it by listing the four fragments and calling `fromCity` or `fromTags` once its records are in, then
`KGCOVER.sward` after its bake.
