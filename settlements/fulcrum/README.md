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
| The fill | 180 buildings and 59 yards: 149 on the seven combs and 31 on four of the ward's five strips (the quay rows). Two `dense` combs (three comb houses each round a court, shops and cells on the lots left), one common comb, one `store` comb (a comb granary on its middle flower, nearest the landing), one `market` comb (the market hall, the next nearest), one `tower` comb (a suite tower of the Favored on a flower), one `garden` comb (a villa or a tea house). The strips (the lots the First Water cut off its combs) take the `quay` grammar: shops and houses along the water, turned to face it, with gaps of open apron; the fifth strip has a lot past 300 m from the landing and stays open |
| The pieces | Houses and shops mixed from the kit's fixed pieces and its modular ones (`ETMOD`, each seeded by its own lot, so no two alike; `40-fu-plan.js` `SPREAD`): `et_hex_house` 21, `et_shophouse` 26, `et_hex_hut` 14; modular common houses 66 (the lantern house 26, the Deco-bay house 23, the canal arcade 17), modular poor houses 28 (the long hex row 14, the silt cell 7, the canal slot shophouse 7), a ministry palace on the garden comb's flower; `et_mod_comb` (the comb house) 6, 5 bakehouses, 3 printers, 2 each of brewhouse and tube station, a weaver, a smithy, a shrine, the market hall, the comb granary (`et_mod_granary`), the suite tower. Every trade is its hexagonal variant |
| The people | 1,360 residents and 301 jobs (164 of the people on the quay rows): 194 a comb (the belt needs 148 a comb to hold its 52,000). A dense comb holds about 250 |
| The store | 2,031 t of grain in the granary's seven bins: about nine years of this ward's bread at 165 kg a head a year, or about 60 days for a city of 75,000 (which needs six such for a year's reserve) |
| The waters | the First Water (a trunk) and the ward canals round the ward: 11 reaches, 4 basins, at -1.4 m under the quay, bed at -3.6 m |
| The works | quay walls to the bed, 4 bridges (`KCANAL.draw.bridge`), the landing's quay with an `et_canal_barge` and an `et_tow_scow` moored |
| The size | about 1.67 M triangles in 122 calls at full detail, 1,414 pieces of furniture, a 3.3 MB page |
| Level of detail | `core/lod` (2026-12-08): 101 meshes managed in 140 chunks, applied in 0.6 s (SwiftShader). Off and on, triangles drawn: Overview 1.67 M to 0.81 M (52% fewer), A comb street 1.66 M to 1.46 M (12%), From the First Water 1.67 M to 1.53 M (8%); calls within four either way. `?lod=0` or the `l` key turns it off |

## Files

| File | Tag | What |
|---|---|---|
| `src/26z-fu-kit.js` | `[G data]` | the page's id, title and fog |
| `src/40-fu-plan.js` | `[G data]` | `FU`: the plan (`KCITY.hex.plan`), the ward, the pieces and the comb grammars, the fill (`KCITY.hex.infill`), the waters of the ward and its neighbours' edges, the ground `FU.h(x, z)` and `FU.edge(x, z)` |
| `src/89-rows.js` | `[G data]` | the ground hook and the views (the street view finds the widest gap between combs) |
| `src/90z-fu-world.js` | `[draw]` | the ground, the water sheets, the quay walls, the bridges, the landing and its craft, the yards' trees; `SITES` from `FU.F.sites` |
| `src/99-host-z-fu-api.js` | `[web]` | the page's checks (`_api.fuChecks()`) and the camera's reach |
| `tests/test-fulcrum.js` | | 26 checks on the records, three of them paired with a fault |

## The grammars

A comb grammar says what stands where in a comb of 37 lots (`core/city/hex/README.md`, "The fill"): a `flower` piece on
the seven centre lots, a `court` piece on the centre lot, `quota` pieces a comb must have, then weighted draws for the
`rim` (which faces the street) and the `inner` lots (which face the court). A `null` in a draw is a yard. `PLAN.md`
section 6 names eleven grammars; this ward uses six. `dense` lays `blocks`: three comb houses (`et_mod_comb`, six houses
in a ring round a court on seven lots) on alternate corners of the comb's second ring, which is all a comb of 37 lots
holds beside its middle lot.

## Checks

`verify.py --assert` runs the harness's universal and survey asserts and the page's own eleven: `fill-rules` (the fill
against the kit's declared footprints), `every-site-drawn`, `no-site-on-water`, `ward-grammars`, `granary` (one, a valid record, 1,800 t or more), `dense-combs` (six comb houses, each a valid record), `suite-tower` (under the
62 m cap), `waters-drawn`, `bridges-and-landing` (the craft lie in the water), `landing-reach` (no building farther than
300 m from the landing), `people`.

## Not here yet

See `KNOWN_ISSUES.md`. In short: one ward of 127, a plain ground, no far forms, no people, no sim.
