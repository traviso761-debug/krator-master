# kits/eternian: the Eternian kit

The building kit of **the Eternal State**, the civilization of the north-western lowlands (`LORE.md` §6.19). Catalog and
core/tags culture **`eternian`** (registered 2026-10-20). The design is `PLAN.md`; the capital's arcology and the True
Heirs' Sanctum are `kits/ancients/targets/sanctum` and `palace/BLUEPRINT.md`.

```
cd kits/eternian && python3 build.py                 # dist/eternian.html, the kit sheet
python3 build.py --vendor-check                      # the engine against kits/scyvoi (and the sky against Iziz)
python3 verify.py dist/eternian.html --assert        # footprints, doors, tags (zero unknowns), furniture, tiers, closed eyes, poses, trades
```

## How it is built

Forked from the Scyvoi engine as `kits/islanders` was (`PLAN.md` §0): the engine is `core/engine`, read in place
(`10-core 27-mat 30-geo 36-def 90-scene 91f-furnish 91n-night 92-world 93-anim 99-host-take 99-tail`; its README), the sky
`core/atmos/placeholder`, and `build.py --vendor-check` reports a `src/` copy as a shadow. The shared modules are read in
place: `core/rand`, `core/materials/record`, `core/tags`, `core/furnish`, `core/walk`, `core/atmos`, `core/host`, and the
catalog's `eternian`, `generic`, `generic-goods`, `jobs` and `scrap` furniture as one bundle. What is the kit's own:
`26k-kit.js` (identity, library families, palette), `37-wk-rec.js` (walk records: core/engine's, read in place), `40-et-kit.js`
(the toolkit), `44-et-roof.js` (the roofs), `50`-`53` (the dwellings and the court), `70-et-canal.js` (the canal street),
`89-rows.js` (the sheet's rows).

## Where it stands (P0, 2026-10-20)

- The scaffold, the toolkit's first pieces and the first building, **the canal house** (`et_canal_house`): two storeys of
  white lime on a dark plinth, a fluted bay with Deco steel glazing carried past the roof, shuttered windows under stepped
  heads, the household's mask over the door, the oculus in the stepped crown, a grey-tiled kitchen and a pattern-block
  yard. Furnished from the catalog's new Eternian pieces.
- The catalog culture file `kits/catalog/krator-master-furniture-eternian.js` (seven common-tier pieces) and the culture in
  `FURN_CULTURES` and `core/tags/52-core-tags-vocab.js`.
## P1 (2026-10-20)

- **The library:** `materials.json` maps every kit key to a library set (lime on white stucco, the block on cut stone,
  pale brick, dark stone, grey roof tile, celadon glaze, timber, painted shutters, flagstones, reed, pale adobe, iron,
  cast bronze, verdigris, gold) and the owner's Eternian sets (onyx, alabaster, the pierced screens, the circuit mazes, the
  face frieze, the sign): 26 keys, packed beside the page (`tex/`, `dist/eternian.tex.eternian*.js`).
- **Alternates:** a sheet's extra takes appear on different instances of the same building (the owner): `screen` has two
  takes, `maze` three; `src/38-et-alt.js` picks the take per placed instance by a hash of its seed, variant and place.
- **The profile helpers** (`src/41-et-profile.js`): the stepped pier bundle, the lancet and the lancet bundle, the
  tracery grid, the cast pattern block, the pierced screen, the maze band, the frieze, the banner; a test row of samples
  (`src/45-et-samples.js`).
- **The trades** (the owner: the Islanders route, so the set of trade buildings is complete): `ET_TRADES`
  (`src/68-et-trades.js`) in the repo's shape (`tools/check_trades.py`): all 44 trades of the Voth census, each `keys`
  (the defs that carry it), a `gap` naming the def and phase that will, or `na` with the reason (the embassy tabled until
  Farport's page). `verify.py --assert` `voth-trades` and `tools/test_all.py` run the shared check; KNOWN_ISSUES.md lists
  the gaps; `node kits/eternian/tests/test-trades.js` checks each gap names its def and phase.

## P2 (2026-10-20)

- **The head generator** (`src/42-et-head.js`, [G data]): a faceted head from planes, its proportions (long, broad, aged,
  soft), eyes (closed, the dead, by default; open, the living) and headdress (stepped, fan, ring, none) a pure function
  of a KRAND seed; a mask mode (a face shell with a flat back); figures in four poses (standing, seated, holding a lintel,
  hands folded), never striding, never armed. Plain arrays of numbers: a Godot importer reads the same.
- **The statuary** (`src/43-et-statue.js`): `etHead`, `etFigure`, `etMask` draw from it in the metal of rank (gold,
  silver, bronze, gunmetal; stone for humans' ancestors; terracotta or lead at the canal town's doors; titanium for a
  colossus), each face seeded by a hash of where it stands, and noted on its building's record. The toolkit's stand-in
  mask is gone; the pier bundle's niches carry heads.
- **The cast heads** (`src/42b-et-head-cast.js`, 2026-12-07; `heads/HEADS.md`): twelve heads cut from MakeHuman (MPFB2)
  bodies, six men and six women, at two levels (the planar pass, ~1300 triangles, for heads; 400 for the figures').
  With the fragment loaded every closed-eyed head and figure is one of them (`etHeadParams` `style: 'cast'`, picked
  by seed; `style: 'faceted'` keeps the old head), its headdress seated on its own crown; masks and open-eyed faces
  stay faceted. A build that reads `42-et-head.js` alone (the Sanctum, the Podium) draws faceted exactly as before
  (`heads/faceted-hash.js`).
- **The cast statues** (`src/43b-et-statue-cast.js`, 2026-12-07; `heads/HEADS.md`, "Statues"): the cast people posed on
  the MakeHuman rig, eyes closed, in a robe cut in large planes (the Deco robe: a 24-sided column with pleats fanning
  from the hip, a mantle and ring collar, sleeves mitred at the elbow); 26 statues in nine poses: `stand` and `folded`
  on six people each, `offer`, `pray`, `orans` (arms raised), `cross` (arms crossed on the breast, the head bowed),
  `heart`, `bless` and `tablet` on a man and a woman each, about 1800 triangles a statue. With the fragment loaded,
  `etFigure` draws a closed-eyed `stand`, `folded` or any of those poses as a statue (picked by seed, `o.sex` to hold
  to one), its headdress set on its own head (`etHeaddressGeo` in the statue's head frame); `seat`, `lintel`, open
  eyes and `style: 'faceted'` stay the generator's figure. The sample `et_sample_statue_poses` stands the nine poses.
- **The sheet's statuary row:** fifty heads by rank (three open-eyed, three veiled), the figures in the four poses, the
  door masks. `verify.py --assert` `closed-eyes`: open-eyed faces under a tenth (3 of 64).
- **The Sanctum** (`kits/ancients/targets/sanctum`) reads the generator in place: twelve instanced variants, a head's
  variant a hash of its record id, the colossus its own; the ridges' face-stones are mask shells.

## P3 (2026-10-20)

- **Every tier of dwelling:** the poor (`et_reed_house`: silt and reed, a painted face over the door; `et_block_hut`:
  cast block and a reed lean-to; `et_canal_row`: three block houses, a flat on each floor, a shared stair and gallery),
  the middle (`et_canal_house`; `et_court_house`: a court behind pierced block, the household shrine with the family's
  heads; `et_corner_turret`: a shop and two flats, a verdigris-capped turret and a lantern), the rich
  (`et_merchant_house`: pale brick piers, lancet bundles, a celadon hip, a gilt face over a bronze door;
  `et_official_villa`: a walled compound, hall, register room, servants' quarters, a covered gallery of the family's
  heads, a reflecting basin: the census's household service) and the court over water (`et_heir_pavilion`: an octagon of
  bronze tracery and alabaster, a fish-scale ogee roof in gilt, bronze or gunmetal by variant; `et_heir_gallery`: a
  segment of covered walk with a head in a niche every bay).
- **The canal street** (`et_canal_street`): a canal (`et_canal`) sunk between quays of made ground, a pointed-arch bridge
  (`et_bridge`) with a bronze head on each keystone, verdigris lamps, and ten dwellings of every tier facing the water
  as nested records.
- **The roofs** (`src/44-et-roof.js`): gable, hip (with tile rolls and turned-up tips), pent and the octagonal ogee, the
  library sheets mapped in metres. New library families `scale` (`metal.scale`, tinted) and `gilt` (`roof.scale.gilt`).
- **The catalog's poor and court pieces** (`kits/catalog/krator-master-furniture-eternian.js`): the reed mat, the
  cast-block bench, the clay hearth, the clay mask board; the alabaster lamp, the bronze gallery bench, the ancestor
  niche, the canopy bed, the visor case.
- **The owner's furniture and wall sets** (delivered the same day; `core/materials/PROMPTS-archived.md`): the cast
  block in five relief takes, one per instance (`ET_ALTS.block`); the celadon barrel tile on the rich roofs; crackle
  glaze; woven reed for the mats; maze damask for the cloth; brass stringing for the court's lacquer.

## P4 (2026-10-20)

- **The State** (`src/60-et-state.js`): the ministry (the stepped pier bundle, figures in its niches, a civic door held up
  by two ancestors), the registry (a long hall of lancets, its vault, the clerks and registers), the examination hall (a
  hexagon of cells round a court under a hexagonal tower: the Sanctum's six-fold plan, the owner), the customs house (an
  oculus wall over its gate, the weighing hall).
- **The wall** (`src/61-et-defence.js`): the city gate (two gold colossi holding up its lintel), the wall segment, the
  wall tower (the frontier's taller and blind: v 1), the barracks outside the wall.
- **The machine layer** (`src/62-et-machine.js`): the Clock (a dial in gold and verdigris over a balcony where six
  ancestors parade; the parade is data on its record, `clock`, which `src/91c-et-clock.js` draws and runs), the tube
  station (hexagonal) and pipe, the talking head (a cell of the owner's terminal sheet in a stepped bronze surround, the
  petition stand; its record carries `voice`), the relic hall (a turbine casing for a gate, an apse of Ancient white).
- **The ancestors** (`src/63-et-faith.js`): the ancestor gallery (the city's temple: rows of heads by rank, the veiled
  among them), the street shrine, the house of the Withdrawn, the mask house, the Historians' chapter house.
- **The civic toolkit** (`src/46-et-civic-kit.js`): `etHex`, `etHexFaces`, `etCivicDoor`, `etTubeHead`, `etPipeRun`,
  `etFaceScreen`. Six catalog pieces (archive shelf, examination desk, capsule rack, mask bench, weighing scale, petition
  stand). Ten more census trades carried (eleven of 44; 30 gaps, by phase in KNOWN_ISSUES.md).

## P5 (2026-10-20)

- **The kept state** on two Ancient bodies, Plymouth and Arcoindian I (the owner's choice): `kits/ancients/targets/kept`
  (`dist/kept.html`), a pass over the bodies' materials, so the Ancients kit's builders are not forked: every glazed
  opening alabaster in a bronze tracery grid, the shell cleaned toward the Ancient white, cyan strips alive on a fifth of
  their runs, nothing patched. The target's `NOTES.md` has the detail.
- **A quality pass on both bodies** (the owner): Plymouth's see-through voids closed (its liner, its light court's walls
  over the channel), both buildings' exterior stairs rebuilt as two flights with landings onto the deck above,
  Arcoindian's towers kept under the vault.

## P6 (2026-10-20)

- **Every census trade** in `ET_TRADES` is carried (40 of 44 then; the palace and canton staffs were left to the Sanctum;
  three na. 41 of 44 since the close-out, below). The owner asked for the hexagon to make the set distinct: the kiln works and the tile works are
  hexagonal courts round their kilns; the market hall, the granary, the warehouse (round windows, arch-34), the healer,
  the tea house, the farmstead and Farport's lighthouse are hexagonal; the shop trades (bakehouse, weaver, brewhouse,
  smithy, shophouse) and the inn come in the street's rectangle (v 0) and the hexagon (v 1).
- **Hexagonal houses** at every tier (`src/54-et-dwell-hex.js`): the poor's hut, the common town's two-storey house,
  the rich man's villa in its walled garden.
- **Hydraulics and harbour** (`src/71-et-harbour.js`): the lock and its bronze gear, the stepped reservoir wall, the
  spillway face (its water runs: the record's `spill`, drawn by `src/91d-et-water.js`), the canal, ferry and fish
  landings, Farport's quay, dockyard and walled factory quarter.
- **`etTrade`** (`src/64-et-trade-kit.js`): one generator for a trade building in either plan, storeys, shop opening,
  roof by tier, chimney, furniture and the trade's own features.

## P7 (2026-10-20)

- **The interiors set** (`kits/interiors/sets/eternian.js`): every closed body planned into rooms and furnished from the
  catalog (`eternian`, chained to `generic`): 75 items, 127 rooms, every household meeting the residence rule; the open
  and solid pieces skipped with their reasons. `python3 build.py --sets-page eternian` in `kits/interiors` is its working
  page; the sets sheet carries it.
- **The export** through core/export: `src/93e-et-export.js` gives the page's merged meshes as buckets (cropped to the
  tile, compacted), a `standard` material record for each (linked to its KMAT record and library set) and the ground as
  sampled terrain, beside core/tags' registry: `python3 tools/harness.py export kits/eternian/dist/eternian.html --out
  godot/data/world-eternian --box -30,-200,10,-165 --profile registry,buckets,materials,terrain`. The Godot case
  `godot/tests/export/eternian_test.gd` passes on Godot 4.7.2 (the meshes, their triangles and materials, every record's
  uid recomputed in GDScript, the cultures, the parents, the materials, the ground) and is in the nightly list.
- **Not done then:** the Krator Worlds gallery. A brand new kit goes to the gallery when it reaches `main` (CLAUDE.md,
  "Publishing"), and this branch was not pushed: the owner's call. It has since gone in (2026-10-20, KNOWN_ISSUES.md): its
  own artifact, linked from a card in the parts (`gallery/build_gallery.py` `LINKED` and `ELSEWHERE`).

## The owner's review pass (2026-10-20)

- **Z-fighting:** the roofs' undersides drop clear of the tiles (`ET_SOFFIT`), the ogee's underside follows its curve,
  every floor slab stands 3 cm proud of its plinth.
- **The interiors finished:** the ministry's hall is hollow, three floors of offices furnished; the examination hall's
  28 cells and the kiln works' five sheds are planned in the interiors set (167 rooms in all).
- **From the known issues:** the hexagonal roofs are six-faced hips with their tile rolls (`etHexHip`); the veils are
  cloth in folds over a bare head (`etVeilGeo`, the Sanctum's too); the figures have hands; the gate's colossi hold
  closer (`spread`); the canals' water is rougher and reads deep; the flutes are thicker; the pier bundle has dark joints;
  the Sanctum is classed 'mega' for the per-type guide (between Plymouth's mass and Hexahedron's); the export carries the meshes.

## The close-out (2026-11-09)

- **The census complete:** the palace and canton staffs are carried by the court over water (`et_heir_pavilion`,
  `et_heir_gallery`) and the ministries (`et_ministry`), the True Heirs' palace itself staying the Sanctum's: 41 of 44
  carried, no gap, three na (`ET_TRADES`; `node kits/eternian/tests/test-trades.js`).
- **Farside's works backported** (the owner, 2026-10-26): `src/69-et-coast.js` draws the coast's works as the kit's own
  defs, a row of the sheet: the kelp kiln (`et_kelp_kiln`: the stone-lined trench, its ash and embers, its smoke, a heap
  drying), the lime kiln (`et_lime_kiln`: whitewashed, a draw-arch, coral rubble), the wrack heap and the wrack cart, the
  walled terraces (`et_terraces`), the goat fold (`et_goat_fold`: no goats, the kit keeps no beasts) and the kelp drying
  rack (`et_kelp_rack`: kelp and wine weed). Their trades: the kelp kiln with the industrial workers, the lime kiln with
  the quarrymen and masons, the terraces, heap and cart with the farmhands, the fold with the dairymen.
  `biomes/farside` still draws its own (`86-host-works.js`) until it is moved onto these.
- **The owner's buff brick wired:** `brick` takes `brick.buff` (delivered 2026-10-26, `core/materials/PROMPTS-NEEDED.md`
  section 18) in place of the plain `brick` set the kit tinted. `card.tracery.bronze` is delivered too and not wired
  (KNOWN_ISSUES.md).
- **The statue rule held:** `verify.py --assert` `statue-poses` (no figure in a pose outside stand, seat, lintel and
  folded: none strides), beside `closed-eyes` (PLAN.md section 12, question 4).

Next: the capital's page (PLAN.md section 8) as its own plan; the second pass (KNOWN_ISSUES.md).

## Doors and glass (core/door, 2026-11-03)

The owner: "remove all dark voids and make all windows, doors and portals actual doors or windows that have transparency". The page loads `core/door` (KDOOR, KGLASS, KDOORHOST) and the engine draws it (`core/engine/36o-open.js`: `svLeaf`, `svDoorway`, `svPane`, `svRoom`). A door leaf is a KDOOR record with a stable id (`<def key>.<placement>.d<n>`), shut unless the builder drew it standing open; **E** opens or shuts the one within reach (walking or flying), and `KDOOR.open(id, {by: 'npc'})` does the same for a quest or an NPC. A door on a body with nothing behind it is locked. `_api.openings()`, `_api.doorExport()` and `_api.doorState()` are on the probe. Where the page has `core/walk`, each door's doorway is blocked while it is shut and clear while open (`KDOOR.walk`), and any wall box standing in an unlocked doorway is switched off (`svOpenWalk`).

What it changed here: `etWall` hangs each door as a leaf in the wall's middle that opens into the room (locked on a facade over a solid pier bundle: `o.solid`), its glass is KGLASS (`clear`, `lit`, the Deco steel grid over `smoked`), an unglazed poor window is a clear hole (a room card on a solid facade); glazed lancets and the oculus are glass over the room card; the civic doors are bronze double leaves (locked on the pier bundles; the Registry's opens, its front wall now cut for it); the fort's tower doors are locked and their slits room cards. The onyx and alabaster lights stay stone (they are the State's lights, not voids).

## The towers of Fulcrum (ETTOWER on core/modhouse, 2026-12-08)

The owner, scoping Fulcrum (`settlements/fulcrum/PLAN.md` sections 6 and 8): "a few lower rise skyscrapers ... accessory govt
buildings or suites of the favored human caste - we may want to make some additional modular models for this". Three programmes
on one hexagonal shaft, on the modular page (`python3 tools/build.py kits/eternian --modular`, the row "The towers of Fulcrum"):

| Def | Programme | Storeys | Roof | What |
|---|---|---|---|---|
| `et_tower_suite` | `suite` | 9 to 16 (variants 9, 12, 16) | 36 to 60 m | suites of the favoured caste: a podium hall, the shaft stepping back twice behind ledges (planted or lamped), one suite a floor or three, the grade rising with the floor; a crown stepped in alabaster, a lantern, an ogee or a roof garden |
| `et_tower_bureau` | `bureau` | 8 to 12 (variants 8, 12) | 31 to 44 m | accessory government: two shafts of offices back to back on a solid record bar, a door on each street |
| `et_tower_stack` | `stack` | 8 to 10 (variants 8, 10) | 29 to 35 m | the Registry's paper: a windowless shaft, an alabaster seam up each face, a reading room over the hall |

- **The record** is `extra/88t-et-tower-record.js` (`ETTOWER`, `[G data]`): `ETTOWER.house({seed, wealth: 'suite' | 'bureau' |
  'stack', storeys, capH})` on `KMODHOUSE.create`, the wealth axis carrying the programme (as `kits/iziz-ancient` carries its
  scale tier on it). A frame (plinth, a podium of two storeys, the shaft's bands and their radii, the crown), a style, a part a
  slot (`podium`, `door`, `flutes`, `band.<i>`, `terrace.<i>`, `crown`, `bridge`); an edit is a delta by slot id.
  `ETTOWER.floorsOf(H)` is the floors as data (level, radius, use, suites, grade): what a city's census and the sim's beds and
  desks read. `H.need` gives suites, people, jobs and the stack's floor area.
- **The rules** (`ETTOWER.validate`): the roof under the cap (`ETTOWER.CAP_H`, 62 m until the Sanctum podium's parapet is read:
  the Fulcrum plan's rule is a storey under it), the storeys in the programme's range, the shaft stepping back and never out, the
  podium on a flower of seven 12 m lots (`FLOWER_R` 16 m), every slot holding a part of its own slot and programme, a suite's
  grade rising with its floor, no window on a stack.
- **The drawer** is `extra/88u-et-tower-draw.js` (`etTowerDraw(H)`, `[draw]`): `etWall` faces on `etHexFaces`, window strips with
  verdigris spandrels between lime pilasters, a hollow floor a storey (`svFloor`), a straight flight a storey along the back face
  in one well through the setbacks, `FURNISH` by a floor's use. It draws a record and decides nothing; a city passes
  `{house: H}` or `{storeys, seed}` to the def.
- **Test:** `node kits/eternian/tests/test-tower.js` (24 checks: the sweep, the floors, determinism, an edit, six negatives).
- **Measured** (the modular page, 2026-12-08): the 16-storey suite tower about 61,000 triangles and 79 pieces of furniture, the
  12-storey bureau about 83,000 and 98, the 10-storey stack about 6,300 and 41.

## The comb house of Fulcrum (ETCOMB on core/modhouse, 2026-12-08)

Fulcrum's dense dwelling (`settlements/fulcrum/PLAN.md` sections 6 and 8): six houses in a hexagonal ring round a light
court, on a flower of seven 12 m lots, on the modular page (the row "The comb houses of Fulcrum").

| | |
|---|---|
| Def | `et_mod_comb`: variants 0, 1 and 3 the `common` dress (cast block or brick below, lime above, grey tile or celadon), 2 the `poor` (silt brick, reed or tile); `o.dress` overrides |
| Shape | a ring 13.4 to 14.6 m to its corner, a court 8.7 to 9.7 m across, wings 6.7 to 8.3 m deep, three storeys, the ridge under 14 m |
| A wing | a house: a shop, a workroom or a dwelling on the ground (wing 0 holds the gate hall), a household a storey above, a flight a storey against its party wall; its roof a tiled loft with a dormer, a drying roof or a roof garden |
| The ring | party walls on the six radial lines, each with a low firewall and a chimney stack at the ridge (the stoves stand against it); corner piers; one gate through the ring, its bay carried past the eaves under a stepped head |
| The record | `ETCOMB.house({seed, wealth: 'common' \| 'poor'})`: slots `gate`, `court`, `upper`, `ground.0`-`ground.5`, `roof.0`-`roof.5`; `H.need` gives households (12 to 17), people (60 to 85, the poor 72 to 102), jobs, shops, workrooms; `ETCOMB.roomsOf(H)` the eighteen rooms |
| Size | 15,000 to 21,000 triangles, about 95 pieces of furniture |

Files: `extra/88v-et-comb-record.js` (`[G data]`), `extra/88w-et-comb-draw.js` (the drawer and the def), `tests/test-comb.js`
(21 checks, six paired with a fault). A city lays it with `KCITY.hex.infill`'s `blocks` (three a comb). What it leaves out
is in `KNOWN_ISSUES.md`.

## The comb granary of Fulcrum (ETGRAN on core/modhouse, 2026-12-08)

Fulcrum's bulk store (`settlements/fulcrum/PLAN.md` sections 8 and 12): seven hexagonal bins in a honeycomb on a flower of
seven lots, on the modular page (the row "The comb granary of Fulcrum").

| | |
|---|---|
| Def | `et_mod_granary`: variants 0 and 1 the Granary Office's (`state`), 2 a ward's own (`ward`, lower bins, plain head, timber leg); `o.owner` overrides |
| Shape | seven bins of 4.4 to 5.0 m to the corner, face to face (their walls are one wall), on piers over a paved discharge floor 3.2 to 3.5 m clear; a hopper and a spout under each bin; a head house over the middle bin; the elevator leg, its boot and a jib crane on the quay side (+z); a chute from the head house to each outer bin's cap |
| The holding | real (`godot/krator/CARGO.md`): a bin's inner hexagon times its fill height (0.6 m of freeboard), and its hopper. `ETGRAN.binsOf(H)` gives each bin's place and cubic metres; `ETGRAN.holds(H, kgM3)` the tonnes of a good of that bulk density. At 770 kg/m3 the State's holds 1,950 to 2,350 t of grain, a ward's 1,250 to 1,650 t |
| The record | `ETGRAN.house({seed, wealth: 'state' \| 'ward'})`: slots `bins`, `head`, `leg`, `floor`; `H.need` gives `binM3`, `storeM3`, `grainT`, jobs |
| Size | 5,500 to 7,000 triangles |

Files: `extra/88x-et-granary-record.js` (`[G data]`), `extra/88y-et-granary-draw.js` (the drawer and the def),
`tests/test-granary.js` (19 checks, five paired with a fault). What it leaves out is in `KNOWN_ISSUES.md`.

## The Order of Historians at Lux (HM-16; core/hall, 2026-12-07)

`python3 tools/build.py kits/eternian --chapters` writes `dist/eternian-chapters.html` (manifest `build-manifest-chapters.json`;
the kit's sheet `dist/eternian.html` and the modular page are unchanged): the Order's chapterhouse at Lux
(`core/hall/PLAN-CHAPTERHOUSES.md`, the row HM-16), core/hall's record (`KHALL.chapter`, node HM-16, seed 39311) drawn by
`KHALL.drawChapter` through the core/engine adapter (`core/hall/host/90-hall-engine-chapter.js`, `hceDraw`) in Lux's dress
(`extra/chapter/73-et-hall-chapter.js`: `ETHALL`, the kit's spec on core/hall; `etHcDress`; the def `et_hall_chapter`, seed
39301). Muted, as the plan asks: no tower (the whisper cell sealed in a plain block, no bell frame: `D.noTower`), no band
(`D.noBand`), no glyph panels, banners or blue plaques (`D.noGlyphs`): the gate keeps its parabolic curve between dark stone
pylons, and the drum, in the Historians' house's pale brick under a grey tile cone and lantern. Dressed block walls on dark
stone plinths, grey tile hips with their rolls (`etHip`), lancets (`etLancet`) for windows, the pool a grey stone basin, the
Censorate's sentry box outside the gate. `et_historians_house` (`src/63-et-faith.js`) is unchanged; the chapters page lays it
out beside the chapter. The files are in `extra/chapter/`, not `extra/`, because `--modular` reads every `extra/*.js`. Variants:
whole, ground cut, upper cut (the Order's Oidong pieces placed with FURNISH; the page bundles `oidong`). The page's one row is
`extra/chapter/89-et-chapter-rows.js`. `python3 verify.py dist/eternian-chapters.html --assert` runs the kit's checks less those
that need the whole sheet (every def placed, the statues' eyes and poses) and the halls' own (`kits/iziz-vernacular/hall_verify.py`,
chapters mode).
