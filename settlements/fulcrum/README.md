# Fulcrum: the first ward

The Eternian capital on a hexagonal grid (`PLAN.md`). This page is step F3, "one ward": a quay ward of the Petitions
sextant on the First Water, laid by `KCITY.hex.infill` and drawn with the Eternian kit read in place. It proves the plan,
the fill, the new towers and the canal works together on one page before the other 126 wards are drawn.

```
python3 tools/lfs_needs.py settlements/fulcrum --pull     # a fresh checkout: the Eternian texture pack
python3 tools/build.py settlements/fulcrum                # dist/fulcrum.html
cd settlements/fulcrum && python3 verify.py dist/fulcrum.html --assert
node settlements/fulcrum/tests/test-fulcrum.js            # the records, no page
```

## What is on the page

| | |
|---|---|
| The ward | `fu:w.n1.3.b.s`, a quay ward of the belt: 7.64 ha, 7 combs, 259 lots of 12 m pitch |
| The fill | 192 buildings and 49 yards. Four common combs, one `store` comb (the market hall on a flower, nearest the landing), one `tower` comb (a suite tower of the Favored on a flower), one `garden` comb (a villa or a tea house) |
| The pieces | `et_hex_house` 110, `et_shophouse` 38, `et_hex_hut` 16, `et_mod_poor` (the silt cell) 8, bakehouse, brewhouse and weaver 4 each, 2 tube stations, a printer, a smithy, a shrine, a tea house, the market hall, the suite tower. Every trade is its hexagonal variant |
| The people | 1,106 residents and 225 jobs: 158 a comb (the belt needs 148 a comb to hold its 52,000) |
| The waters | the First Water (a trunk) and the ward canals round the ward: 11 reaches, 4 basins, at -1.4 m under the quay, bed at -3.6 m |
| The works | quay walls to the bed, 4 bridges (`KCANAL.draw.bridge`), the landing's quay with an `et_canal_barge` and an `et_tow_scow` moored |
| The size | about 1.56 M triangles in 119 calls, 1,120 pieces of furniture, a 3.3 MB page; every building at full detail |

## Files

| File | Tag | What |
|---|---|---|
| `src/26z-fu-kit.js` | `[G data]` | the page's id, title and fog |
| `src/40-fu-plan.js` | `[G data]` | `FU`: the plan (`KCITY.hex.plan`), the ward, the pieces and the comb grammars, the fill (`KCITY.hex.infill`), the waters of the ward and its neighbours' edges, the ground `FU.h(x, z)` and `FU.edge(x, z)` |
| `src/89-rows.js` | `[G data]` | the ground hook and the views (the street view finds the widest gap between combs) |
| `src/90z-fu-world.js` | `[draw]` | the ground, the water sheets, the quay walls, the bridges, the landing and its craft, the yards' trees; `SITES` from `FU.F.sites` |
| `src/99-host-z-fu-api.js` | `[web]` | the page's checks (`_api.fuChecks()`) and the camera's reach |
| `tests/test-fulcrum.js` | | 23 checks on the records, three of them paired with a fault |

## The grammars

A comb grammar says what stands where in a comb of 37 lots (`core/city/hex/README.md`, "The fill"): a `flower` piece on
the seven centre lots, a `court` piece on the centre lot, `quota` pieces a comb must have, then weighted draws for the
`rim` (which faces the street) and the `inner` lots (which face the court). A `null` in a draw is a yard. `PLAN.md`
section 6 names eleven grammars; this ward uses four. `dense`, the grammar of the inner wards, waits on the comb house
(`et_mod_comb`), which is not built yet.

## Checks

`verify.py --assert` runs the harness's universal and survey asserts and the page's own nine: `fill-rules` (the fill
against the kit's declared footprints), `every-site-drawn`, `no-site-on-water`, `ward-grammars`, `suite-tower` (under the
62 m cap), `waters-drawn`, `bridges-and-landing` (the craft lie in the water), `landing-reach` (no building farther than
300 m from the landing), `people`.

## Not here yet

See `KNOWN_ISSUES.md`. In short: one ward of 127, a plain ground, no far forms, no people, no sim.
