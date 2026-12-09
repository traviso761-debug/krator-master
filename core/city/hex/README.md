# core/city/hex: the hexagonal grid (`KCITY.hex`)

A site generator for a city laid out on hexagons round a central landmark, as plain records (`[G data]`): asked of
`core/city` for Fulcrum by the owner, 2026-12-08 (`settlements/fulcrum/PLAN.md` sections 3 and 4). It stands in its
own folder, as `cavern` and `float` do, because several builds seal every numbered fragment of `core/city` into their
pages; a build that wants it names `core/city/hex/38-city-hex.js`.

| File | Tag | What |
|---|---|---|
| `38-city-hex.js` | [G data] | `KCITY.hex.plan(o)`: lots, combs, wards, the ring canals (waters), trunks, inlets, harbours, reaches and their basins, bridges, landings, gate squares, Ways, closes; `norm`, `cellOf`, `partOf`. Nothing random, no THREE, no DOM. The record shapes are in its header |
| `39-city-hex-infill.js` | [G data] | `KCITY.hex.infill(S, o)`: which kit piece stands on which lot, by the grammar of its comb (a big piece on the middle nineteen lots, a flower on seven, the court, a quota, then the edge and the inside by weighted draws), every choice seeded from (world, the comb's id numbers, the lot's slot, a salt); `KCITY.hex.fillCheck`, the rules. Needs `core/rand` |
| `test-city-hex-infill.js` | test | 24 checks: determinism, a ward filled alone equal to the ward in the whole city, the grammars, seven negatives |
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
  for rows and quays. Its lots are **rows** (`S.rows`, with `lots: true`): each turned by sixths to face the nearest
  corridor that cut its comb (`on` names it), or out from the comb's centre when none did (`on: null`).
- The **canals are a graph**: `reaches` between nodes, `forks` where three or more meet, a `bridge` at the middle of
  every ward canal, where a Way crosses a water, at each quay ward and each harbour; a `landing` for every belt ward
  on the trunk-gauge water it fronts (two for a Way ward, which fronts both).

```js
var S = KCITY.hex.plan({ id: 'fu' });        /* Fulcrum's defaults: waters at 5, 7 and 9 (decreed) */
S.count;                                     /* {cells: 55, wards: 72, combs: 543, lots: 19778, reaches: 120, ...} */
KCITY.hex.partOf(S, x, z);                   /* {part: 'belt', sector: 'sw'} */
```

## The fill

```js
var F = KCITY.hex.infill(S, {
  world: 75000, wards: ['fu:w.n1.3.b.s'],              /* one ward, or leave out for the whole city (21 ms) */
  grammarOf: function (ward, comb, S) { return 'comb'; },
  grammars: { comb: {
    court: [[{ key: 'et_shrine_niche', use: 'faith' }, 60], [null, 40]],        /* the centre lot; null an open court */
    quota: [{ piece: { key: 'et_bakehouse', v: 1, use: 'food', jobs: 4 }, n: 1, ring: 'rim' }],
    rim:   [[{ key: 'et_hex_house', people: 6 }, 70], [{ key: 'et_shophouse', use: 'shop' }, 20], [null, 10]],
    inner: [[{ key: 'et_hex_house', people: 6 }, 60], [null, 40]] } } });
F.sites;   /* {id, ward, comb, lot, lots, kind: 'lot' | 'flower' | 'block' | 'big', key, v, use, x, z, ry, people, jobs} */
KCITY.hex.fillCheck(S, F, { dims: function (key) { return { w: 11, d: 11 }; }, lane: 0 });   /* [] */
```

A grammar may also give `flower` (a weighted list: one piece on the comb's middle seven lots, turned 30° from the lots as a
comb is, no wider than `KCITY.hex.FLOWER`, 30 m) and `big` (one piece on the middle nineteen, `KCITY.hex.BIG`). A lot's
piece turns by sixths so its hexagon lies on the lot's: on the comb's edge it faces the street, inside it faces the court.

`blocks` (a weighted list) lays up to three pieces of seven lots each, kind `block`, on alternate corners of the comb's
second ring: a trefoil round the middle lot, each block its corner lot and the six round it, turned as a flower is. A comb
of 37 lots holds no more than three such flowers beside its middle lot (21 lots; the middle lot and fifteen single lots are
left to `court`, `quota`, `rim` and `inner`). The seed picks which three corners; a corner whose seven lots are not all
there and free (a cut comb) is left to the single lots. `fillCheck` holds a block to `FLOWER`, to its seven neighbouring
lots and to the flower's turn. Fulcrum's `dense` combs are three comb houses (`et_mod_comb`) laid this way.

`faceOf(ward, comb, kind, S)` (an option of `infill`, 2026-12-08) gives a point a comb's middle piece (a flower or a big
piece) is to face: of the turns its kind allows (a flower's odd twelfths, a big piece's sixths) it takes the one whose front
points nearest the point, in place of the seed's. Nothing else in the fill moves. Fulcrum turns its granary's leg and its
market hall's front to the landing this way.

`rowGrammarOf(ward, strip, S)` (an option of `infill`, 2026-12-08) names the grammar a strip's rows take, or null to
leave the strip open (the default: every strip open, so a fill without it is what it was). The grammar's `row` list fills
a row that faces a corridor (a quay, a Way's frontage), its `back` list a row that faces none; each piece is kind `row`,
on its one lot, turned as the row record is, with `comb: null` and `strip` its strip's id. `F.strips` holds each filled
strip's summary, and `F.count.people` and `jobs` count them. `fillCheck` holds a row's piece to its row, its turn and a
lot's width. Fulcrum's quay rows are built this way.

## Not written yet

The steps that stamp the plan on a bound `KCITY` instance's raster (the city host's three levels). Lanes between lots
are the gaps between buildings and have no records. A strip's lots are rows, one piece each: no terrace of joined fronts
along a quay yet. A comb other than 7 lots across, or a ward other than
5 combs, throws.

## The test

```
node core/city/hex/test-city-hex.js
node core/city/hex/test-city-hex-infill.js
```
