# core/city/hex: the hexagonal grid (`KCITY.hex`)

A site generator for a city laid out on hexagons round a central landmark, as plain records (`[G data]`): asked of
`core/city` for Fulcrum by the owner, 2026-12-08 (`settlements/fulcrum/PLAN.md` sections 3 and 4). It stands in its
own folder, as `cavern` and `float` do, because several builds seal every numbered fragment of `core/city` into their
pages; a build that wants it names `core/city/hex/38-city-hex.js`.

| File | Tag | What |
|---|---|---|
| `38-city-hex.js` | [G data] | `KCITY.hex.plan(o)`: lots, combs, wards, the ring canals (waters), trunks, inlets, harbours, reaches and their basins, bridges, landings, gate squares, Ways, closes; `norm`, `cellOf`, `partOf`. Nothing random, no THREE, no DOM. The record shapes are in its header |
| `test-city-hex.js` | test | 28 checks on Fulcrum's numbers, each fault with its fix (`tools/ktest.js`); `--write` rewrites `golden-hex.json` |

## The grid

Four sizes of hexagon, each turned 30° from the one below.

| Level | Pitch | Holds |
|---|---|---|
| lot | 12 m | one building |
| comb (the block) | 84 m = 7 lots | 37 lots in a hexagon of side 4, round a court lot |
| ward | 420 m = 5 combs | 19 combs in a hexagon of side 3; an island, a canal on every edge |
| water (a ring canal) | corners *k* ward radii out, *k* odd | exactly *k* × *k* ward cells, halves along its edges |

Two families of axes: six **gate** axes (30° + 60° *j*, from +x towards +z; north is −z, so the south gate is at 90°:
the Forbidden City's `FC.portals` convention) and six **water** axes between them. Wards neighbour along the gate axes;
a Way runs out each gate axis from the core's ramp foot, a trunk canal out each water axis.

- The **core** is the landmark: a six-pointed star with its valleys on the water axes, a moat, and each point cut flat
  where a ramp lands (`KCITY.hex.CORE`, the Forbidden City's numbers; or `core.poly`, 18 corners).
- The **close** is the ground between the core and the first water, in six parts, one a water axis, each with an inlet
  and a basin. The **belt** is the ground between the first water and the last built one, in six sextants, one a gate.
  A water that is listed but not built (`built: false`) is decreed: the Ways run out to it and nothing is laid there.
- A **ward record** is one cell's ground in one part and one sector, so a cell a water or a trunk splits is two
  records. A Way ward sits on a gate axis, a harbour ward on a water axis (the trunk's basin runs through it), a quay
  ward on a water.
- A **lot is dropped** where it would touch a canal's right of way, a harbour, a Way, a gate square or the core, or
  straddle two parts. A comb left with fewer than `minLots` (19) is a **strip**: ground beside the water or the Way,
  for rows and quays.
- The **canals are a graph**: `reaches` between nodes, `forks` where three or more meet, a `bridge` at the middle of
  every ward canal, where a Way crosses a water, at each quay ward and each harbour; a `landing` for every belt ward
  on the trunk-gauge water it fronts (two for a Way ward, which fronts both).

```js
var S = KCITY.hex.plan({ id: 'fu' });        /* Fulcrum's defaults: waters at 5, 7 and 9 (decreed) */
S.count;                                     /* {cells: 55, wards: 72, combs: 543, lots: 19778, reaches: 120, ...} */
KCITY.hex.partOf(S, x, z);                   /* {part: 'belt', sector: 'sw'} */
```

## Not written yet

The laying half: the steps that stamp the plan on a bound `KCITY` instance's raster, and the infill that gives each
comb a grammar and each lot a kit piece (`settlements/fulcrum/PLAN.md` section 6, step F3). Lanes between lots are
the gaps between buildings and have no records. A comb other than 7 lots across, or a ward other than 5 combs, throws.

## The test

```
node core/city/hex/test-city-hex.js
```
