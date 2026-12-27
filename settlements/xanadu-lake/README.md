# settlements/xanadu-lake: the lake towns of Erewhon's lake

One shared target for the twenty lake towns (`PLAN.md`; the owner, 2026-11-22: "Shared target + regions"). One build makes
each town's records from its tune row (`XAN_TUNE.lake`, read in place) and its design row (`XL.SPECS[key]`); one page,
`dist/xanadu-lake.html`, draws the town its query names: `?town=<key>`, the default `mouth`. The open-world regions take the
same ground (`core/world/bake_towns.py`). Built so far: **Māuṭh** (`mouth`, step L0: `mouth/PLAN.md`); **Ōlḍ-Thalaba**
(`old-thalaba`, step L1: the village and its empty old town, `old-thalaba/PLAN.md`) and **Ḍāiyar** (`dyer`, step L1: the dyers'
town, `dyer/PLAN.md`); Phēr's north-west round, step L2: **Qōqō** (`cocoa`), **Nēṭ** (`net`), **Malbari** (`mulberry`) and
**Hāibh** (`hive`), their sites added to `openworld/SITES.json` and the region re-cut. Erehwon's south-east round, step L3, on `openworld/xanadu-lake-shore`: **Boṭ-Yārḍ** (`boatyard`), **Wībhar** (`weaver`), **Saphran** (`saffron`), **Pāṭari** (`pottery`), **Ṭī-Ṭeras** (`tea-terraces`) and **Ālph-Hēḍ** (`alph-head`); **Hoṭ-Bāṭh** (`hot-bath`) has its spec but is held (`KNOWN_ISSUES.md`). Erehwon's west round, step L4: **Gārḍan** (`garden`), **Qorī** (`quarry`), **Ōrcharḍ** (`orchard`), **Lōṭas** (`lotus`), **Phīsh-Mārkiṭ** (`fish-market`) and **Siṭāq** (`stack`); the three small isles are villages of the region's spec (`settlements/xanadu/HAMLETS-PLAN.md` H1).

## Core adoption

Written before the first fragment (CLAUDE.md, "Start a new build from the nearest finished one"; `PLAN.md` section 7).
`tools/check_core_use.py` passes on it.

| Need | Module | How |
|---|---|---|
| The ground at 1:1 | `core/world` (`WORLD.Hbare`) | `tools/fit_lake_town.py` reads the region's land round the town's pin in node (the rasters, the world's fields, the coast) and fits the closed form `89zp-xl-site.js` draws (`89zm-xl-fit.js`); `core/world/bake_towns.py` carries the page's ground back into the region |
| The shore | `core/coast` (`KCOAST`, through `core/world/44c`) | The coast class at the landing is the region's (`WORLD.coast.at`), recorded by the fit: Māuṭh's reads `sand` (the plan proposed shingle) |
| The lake and the stream | `core/water` | The lake: `WATER.open` at the level, its bed baked round the town; the stream: `WATER.flow` down its ravine (`90q-xl-world.js`), through kit.json `files` |
| The streets and lots | `core/city` (`KCITY`), `core/space` (`KSPACE`) | One `KCITY.create` instance a town (`rand:'krand'`, `index:{order:'insertion'}`), sealed in `gen/69p-kcity-bundle.js` as Phēr's; the blocks filled by core/city's `frontage-courts`; the flora mask's indexes are `KSPACE`'s. No spatial hash or occupancy grid of the build's own |
| Placement | `core/rand` (`KRAND`), `core/tags` | Every town's seed `KRAND.child(XL.SEED, 'xanadu-lake:' + key)`; the blocks from their own cells (core/city), the boats and stalls from named streams and hashes; the kit's `XA.def` records registered in `core/tags` (through Xanadu's page) before the page draws them |
| Masks | `core/mask` | None yet: the benches' fields and the flora's mask are polygons and indexes of the plan's records (no canvas is read back); `KMASK` comes in with the reed beds (L1-L4) |
| The drawn ground | `core/drawn` (`KDRAWN`) | Both ground meshes registered (`KDRAWN.grid`), through kit.json `files` |
| The buildings | `kits/xanadu` | The kit through Xanadu's page; its opt-in pieces read in place (kit.json `external`): `extra/69dz, 88c, 88d, 88e, 88f, 88g, 88h` (88h: the landing stair `xa_ghat` and the governor's house `xa_governor`, L0; the ruins, L1; the net loft `xa_net_loft` and the orchard plot `xa_orchard_plot`, L2; 88i: the timber yard `xa_timber_yard`, L3) and `src/87k-xa-lake-trades.js` (the fish racks) |
| The ruins | `core/ruins` (`KRUINS`) | Ōlḍ-Thalaba's old town (L1): the ruined houses and the caravan market are the kit's ruin pieces (`kits/xanadu/extra/88h`: roofless shells whose every wall section and heap sits on the page's ground), each ruin chunk `KRUINS.watch`ed once baked (`90r-xl-build.js`); the harness asserts them. `core/ruins` through kit.json `files` |
| Interiors | `kits/interiors`, `kits/catalog` | kit.json `interiors` as Phēr's (the furniture bundle, the `xanadu` sets); the towns' rooms are L5 |
| The sky and hour | `core/atmos`, `core/host`, `core/door` | Through Xanadu's build and kit.json `files` |
| Life | `core/charactermodels` | L5 (the crowds by the tune's census) |
| The crops | `kits/crops` (`CROPS`) | A spec naming a bucket (`layout.fields.bucket`: Ḍāiyar's `dye`) sows its benches from what the Vale of Xanadu grows by rain (`CROPS.forBiome('xanadu')`), the field plants of that bucket, a seeded pick a field; read in place at every build, sealed in one closure (`gen/89zc-crops-bundle.js`) |
| The economy | `core/region` | `XAN_TUNE` read in place at every build (`gen/89zk-xl-tune.js`), never copied: the people, px, trade, hub and province, and the household size (`T.farm.hh`) |

## The fragments (`targets/town/`)

| Fragment | Tag | What |
|---|---|---|
| `89z-rows.js` | `[G data]` | The target's switch (no sheet rows) |
| `89zl-xl-specs.js` | `[G data]` | `XL.SPECS[key]`: the town's design row (PLAN.md section 4) and its layout; `XL.tune(key)`, `XL.households(key)` |
| `89zm-xl-fit.js` | `[G data]` | GENERATED by `tools/fit_lake_town.py`: each town's ground fitted to its region's |
| `89zn-xl-days.js` | `[G data]` | The week (step L5): the page's day (`?day=N`, else 122), each town's market day from its round (`XAN_TUNE.rounds`), the fair's days (`T.fairDays`, `T.loops`): `XL_DAYS` |
| `89zp-xl-site.js` | `[G data]` | The ground in closed form: `xlH(key, x, z)`, `xlShoreZ`, `xlStream`, `xlWorldFrame`, `xlToWorld` |
| `89zq-xl-plan.js` | `[G data]` | One core/city instance a town: the landing, the beach's works, the landmarks (by the landing, or hosts of their quarter's block on the slope), the streets, the quarters' blocks and their houses (a ruined quarter's ruins), the fields and their crops, the boats (`XL_TOWN`) |
| `90q-xl-world.js` | `[web]` | The sky, the painted ground and the far ground, the lake and the stream |
| `90r-xl-build.js` | `[web]` | The records drawn with the kit, chunk by chunk; the flora; the entry flights |
| `90s-xl-boats.js` | `[draw]` | The boats |
| `89zu-xl-people.js` | `[G data]` | The people for core/simulation (step L5, as Thalaba's): every house's household, the tune's crews, the roles and their week, the walk graph from the plan's ways, the places: `xlPeople(T)`, `XLL` |
| `90t-xl-life.js` | `[web]` | The people drawn from `SIM.pose` (placeholder figures); `window._life` |
| `91z-views.js` | `[G data]` | The views and the budget |

## The modular houses and the lake's temples (MC3, 2026-12-08)

`settlements/xanadu/PLAN-MODULAR-CITIES.md` MC3, built by Xanadu sphere 02:
- **The pools** (`89zq`, `xlPools`): each wealth's modular def (`xa_mod_poor`, `xa_mod_middle`, `xa_mod_rich`) takes 1 - `XL.FIXED`
  (0.25: the owner, 2026-12-07) of the wealth's share in a quarter's pool, and the fixed houses the rest, split as before (the
  Andean share now of the fixed houses). core/city's pool draw makes the fixed-or-modular choice, not `XMODCITY.lotPick`'s
  lot-seed draw: a fixed house (14-32 m) needs its lot cut for it, so the choice comes before the lot. The poor modular weight
  takes `XL.POOR_W` (0.6): the small lot fits gaps a middling house does not, and without it the poor ran 0.1 over the spec.
- **Built small** (section 2.2): the lot boxes are `XL.MOD_DIMS`, the poor's 10 x 10 small lot, the middle's 16, the rich's 22.
- **Each modular lot's house** (`xlModLot`): `XMODCITY.lotPick` on the lot's id with the town's options: every poor house
  `small`, the frame (`ghat` for a harbour quarter's shore row of poor houses, else `block`; the middling `block` or `ell` by the
  lot's own draw; the rich their own menu: the lots stand apart, so no party-walled `row`, whose blind sides stood bare), and the town's trade's yard (`XMODCITY.LAKE_TRADE`) on `XL.TRADE_SHARE` (half) of
  the poor and middling. The menu entry (`kits/xanadu/mod-menu.json`, sealed as `gen/89zj-xl-mod-menu.js`) gives `gkey`
  (`<key>~<tag>`) and `v`: the page draws `XMOD.house` for exactly the record Godot's pack holds. `P.hid` is the sim's house
  id, `lk.<town>/<lot>`.
- **The menu** is filled from the towns: `node tools/lake_mod_menu.js` lays every town, collects the option sets its lots ask
  for (16 poor, 18 middle) and writes them into `mod-menu.json`; `--check` fails when a set is missing.
- **The lake's temples** (section 2.7): `XL.temples()`, one of each Order round the twenty (`XMODCITY.lakeTemples` by bearing,
  the affinities `XL.TEMPLE_AFFINITY`: green the tea terraces, blue a fishing town, white the baths, which spacing overrides:
  the baths neighbour the tea terraces). The town that holds one hosts `xa_temple_town` (2,000 people and over) or
  `xa_temple_chapel` on a civic block deep enough for it; a town whose slope rows stand too close takes the chapel's plan
  (`XL_TOWN.temple.drawn`).
- **A fixed piece's variant** is its def's `v` mod its count (`xlDims`): the works spread `i%3` over two-variant defs (the fish racks).
- **For Godot**: `tools/export_godot_lake_towns.js` lays every town through `tools/xl_node.js` and writes its lots (key and v,
  the Order on a temple) the page's ground (`godot/data/xanadu-lake/ground/<key>.f32`) and its ways into `towns.json`;
  `godot/xanadu_lake_town.gd` draws them from the lake pack (`godot/data/xanadu-lake/kits/`, git-ignored: `python3
  tools/kit_pack.py --export-glb xanadu --only <the towns' keys> --variants 4 --out godot/data/xanadu-lake/kits`).

## Fitted to the open world's ground (2026-12-08)

Godot is canonical, so the towns are fitted to the ground the player walks: xs01's bake (`godot/data/xanadu-ground`,
git-ignored; hard-link it from xs01's worktree), read through `krator/xa_region_ground.gd`, not core/world's region rasters.

```
& <godot> --headless --path godot --script res://tests/export/xs_lake_ground_dump.gd     # -> ground-xs01/ (git-ignored)
python3 tools/fit_lake_town.py --all --ground xs01                                     # every fitted town; a row says `ground:'xs01'`
node settlements/xanadu-lake/tools/export_godot_lake_towns.js                          # towns.json's frame.fit, ground/<key>.f32 at +-2 km
& <godot> --headless --path godot --script res://tests/xs_lake_town_ground_test.gd
```

- **What a fit holds.** The 40 m rest grid reproduces xs01's ground to 0.2-0.4 m (p90) round every town: the bake's 16 m tiles
  hold nothing finer, so a denser grid buys nothing. What departs from it is the page's core, where the profile and the benches
  stand in for the land. On xs01's ground the core is drawn in to the town (`89zp` xlGeo: the layout's or benches' half-width
  and 60 m, faded over 150 m), and its depth is measured from the shore at the town's own stretch (a shore bending up a valley
  beyond it moved the rest in by a step). After the refit, the page's ground sits a median of 0.1-2 m off xs01's in most towns.
- **The town cut.** In the open world each town fitted so lays the page's own ground round its lots and ways, eased into xs01's
  over 250 m (`godot/xsphere/xs_lake_mount.gd` cut_records, `xa_region_ground.gd` set_town_cuts): the ground under every lot is
  the page's to the millimetre, and the rim meets xs01's exactly.
- **Contour rows (layout.hug, 2026-12-09; the owner: "less grid-like, hugging its canyon as it slopes upward").** On an
  own-ground town the plan's row depths are nominal: `xlDw(key, x, d)` (`89zp`) moves each row to where the land at x reaches
  the height depth d has across the town, so the rows, stairs, blocks and benches run up a valley and round a spur as contours
  do (`hug.k` the share, `hug.max` the most a row moves, `hug.smooth` the bend's smoothing along the shore). Weaver takes it
  (`{k:.85,max:160,smooth:70}`): its rows climb up to 155 m up the canyon and draw back up to 60 m round the spurs. A town
  without `hug` is laid as before, bit for bit (its export unchanged). A check measuring a depth takes `xlDwInv` (the nominal
  depth of a point). Where two rows part further than `hug.fill` m (Weaver's mouth: 40 to 236 m) canyon lanes run between them
  (`xlCanyonLanes`, ending at a stair within 70 m, broken round a civic piece) and the blocks there split at them (`xlBandW`),
  so the canyon floor is built, not a field. `layout.cut {k, max}` sets a town's own cut of its regular houses into the slope
  (Weaver 0.6 and 4.5 m: their plinths 3.3 m at the median, from 6.3), and Weaver's regular houses stand in the landing and
  looms quarters on the canyon floor, not on the steep flanks (`fixedSkip`). `layout.halfE` ends the blocks short of the
  half-width on the east (Weaver 300: its census keeps the houses nearest the landing, and its far-east blocks held only two
  loom houses its rows ran on to); the streets-only-where-the-town-is pass trims the canyon lanes too. Two-row regular blocks:
  `layout.omit [[row, x0, x1]]` leaves a row's street out between two x and merges the bands either side into one block (its
  room in the quarters' take scaled by `omitRoom`, 0.6: a merged block fronts two streets as a band does), and `hug.skip [j]`
  keeps a band whole of canyon lanes. Weaver drops row 4 (208 m) and keeps band 2 (124-180) whole: its regular blocks hold a
  house each side back to back (15, 13 and 21 houses where 7 to 9 stood one row deep), the cut 0.7 and 5.5 m.
  `hug.snapIn` (m) draws a canyon lane's end in to the stair inside it when no stair lies within 70 m outward, so no 45-55 m strip
  of a column is left beside the lane; `layout.remnant` lets go whole the census's last, thinned block when fewer than that many
  houses would stand in it. Weaver: snapIn 60, remnant 8 (its canyon's east side one block, 77 houses wall to wall).
  `layout.terrace {gap, lat, ry, works}` (`xlTerraceLots`): regular houses (and inline works when `works` is set) side by side along
  their contour row or stair form an ordered chain on their canonical downhill yaw (`pry`, `tord`, `pw`, `pdu` in the export), drawn in
  Godot (`godot/xsphere/xs_lake_plinths.gd`) as one continuous battered lake-stone retaining wall per row with mitered joints, broad
  stepped terrace plots across climbing row gaps, projecting flagstone coping, a paved terrace ledge (`FRONT_PAD`, trimmed automatically
  where lower-row houses stand close), dressed flagstone inter-bay steps along the front walkway, and battered-wall-hugging stone access
  flights down to the street or hillside (also on solo regular houses, works and civic terraces). Weaver takes
  `{gap:36,lat:7.5,ry:.52,works:true}` (69 of 83 regular houses + 2 inline shore works in 26 runs), with `marginQ:{dyes:.8}`,
  `worksNear:true`, `benchE:105` and `cut.works:true` so every canyon block is filled, all ten loom houses stand inside populated blocks,
  and the east spur keeps its natural relief free of empty bench cuts and orphan tracks. Physical walk audit:
  `godot/tests/xs_lake_weaver_walk_test.gd` drives `esper.gd` `CharacterBody3D` walkers across all 19 ways (both directions), landmark
  routes, all 56 elevated terrace access climbs, and all 26 along-row terrace walkways (both directions) with `>= 2.2 m` headroom.
- **The mount (2026-12-09).** `xanadu_open` mounts every town fitted to the ground it draws (`frame.fit` `drawn` on `--drawn`,
  `xs01` on the sphere's): `godot/xsphere/xs_lake_towns_mount.gd` sets the cut before the first chunks, puts the lots and ways
  in the plants' keep-out bins, and builds the town with the lake scene's own builder (`xs_lake_town_build.gd`, which
  `xanadu_lake_town.gd` runs too) on a worker at the table's `mount_r`, dropped past `drop_r`. The 0.5 GB pack takes 110-140 s
  to parse, so it is parsed on the worker from 2.5 x `mount_r` on; the town then builds in about a second. Shot jobs take
  `"lake_town": "<key>"` to give eye, at and walk_pos in the town's frame. Test: `tests/xs_lake_towns_mount_test.gd` (`--sphere`
  for xs01's). On the drawn world only Weaver is fitted so far: the other towns' profile layouts fail the site checks there
  (2026-12-09), and eleven overlap a neighbour at the drawn points' 1.1 km spacing. Not yet in the open world: the scene's
  craft, crowd and garden placer (`xs_lake_flora.gd`; the world's plants plant the ring round each town instead).
- **Not fitted.** Cocoa (Milk-Pāradāis) and Net stand on 833 m and 1,074 m of xs01's ground with no water by their pins: they keep
  the region's fit and get no cut until the table re-pins them. Orchard (Sīdarn-Kabhar) is fitted and cut, but its plan's bearing
  (90) and one cross-shore profile cannot hold both xs01's ridge on its west and an inlet on its east: its page ground drops 200 m
  at its east edge (the ground test's KNOWN_STEP). It wants re-siting along xs01's shore.
- **The plan's guard.** A host (a work, a landmark) is placed only where its box, turned as `xlPlaceCivic` will turn it to the
  shore's line, clears every civic piece by 3 m and stays between its block's rows (`89zq` placedClash): on a bent shore the box
  at the block's middle unturned had let drying floors overlap and reach the streets.
- **A town's own bearing on xs01.** `world.xs01: {brg, at}` overrides `world.brg`/`world.at` for the open world's fit (none set:
  a plan is laid on its bearing, and Orchard's census fell apart on the land's own).

## Packed and turned (2026-12-08)

The owner: "denser and more chaotic", with the hill towns of Lake Atitlán as the reference. The households are the tune's, so a
town cannot gain houses: it packs the same ones into less ground (`89zq`).
- **The courts' fill** (`XL.GAPS`, `XL.GARDEN`, `XL.COURTS`): 0.4-3 m between neighbours along a street (were 3-7), a garden in
  every 25 frontages (every 10), plots that may stand 0.8 m apart, and the blocks' middles packed on a 7 m lattice whose houses
  front a street up to 34 m off (they had stopped at 22 m, leaving each 57 m block a grass middle).
- **The census by block.** A quarter keeps its blocks nearest the landing whole and lets the farthest go whole (it had let houses
  go one by one, leaving every block half empty); `XL.MARGIN` 1.15 (1.4), `XL.DENSITY` 1/520 (1/1100). Romāntik-Kāzam: 14 blocks
  (18), 34 % of their ground under a roof (26 %).
- **The rows trimmed.** A contour row runs only as far as the buildings that line it (`XL.ROW_REACH`); the shore road, the stairs
  and the bench lanes stay whole.
- **The turn** (`xlTurn`): each court house off its street's square by up to 8 degrees (a seeded draw by lot id), kept only where
  the turned box clears every footprint by 0.3 m and every street; else half, else square.
- A ghat house of a trade with no ghat entry in Godot's menu (the dyers', the farmers') is a boatman's: the boat store, no yard.

What this pass does not reach: the towns are 1,500-8,000 people, and the houses 10-22 m on a side, so a town is a few hundred
buildings, and the rows stay 66 m apart (the benches, the works and the temples are sized to them). Closer rows, smaller and
taller houses on terraced plots, and narrower stairs are the next step.
## Build and verify

```
python3 tools/lfs_needs.py settlements/xanadu-lake --pull
python3 tools/build.py settlements/xanadu-lake
node settlements/xanadu-lake/tests/test-xl-towns.js
node settlements/xanadu-lake/tests/test-xl-site.js
node settlements/xanadu-lake/tests/test-xl-life.js
python3 tools/fit_lake_town.py mouth --check
KRATOR_GL=gpu python3 settlements/xanadu-lake/verify.py "settlements/xanadu-lake/dist/xanadu-lake.html?town=mouth" --assert   # &day=N for another weekday
```

The node tests check the specs against the tune and each town's plan and ground (`tests/`, their headers); the verify runs
Xanadu's page checks and the town's own (`verify.py`'s docstring).

The governor's court is walked in Godot (`godot/xanadu/xa_governor_court.gd`: its boxes, Erewhon's too). Where the hill would cross
the way from its gate to its door, `xlTerraceLots` stands the house higher: Saffron, Alph-head. After moving one,
`godot/tests/lake_governor_court_test.gd` walks a player up each terrace, through the gate to the door and back.

## Adding a town (L1 to L4)

1. Its row in `89zl-xl-specs.js` under its tune key (its plan's quarters, landmarks, works, craft and layout; `world` its
   region and site).
2. `python3 tools/fit_lake_town.py <key>`; `node tests/test-xl-site.js <key>` until it passes.
3. `node tests/test-xl-towns.js` (the census, the footprints, the shore); the page with `?town=<key>`.
4. Its entry in `core/world/bake_towns.py` comes from the spec (`LAKE_TOWNS`); list it under `towns` in `openworld/SITES.json`'s
   region row, bake it (`python3 core/world/bake_towns.py <key>`) and rebuild the region.
