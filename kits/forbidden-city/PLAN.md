# kits/forbidden-city: plan and scope

The Forbidden City of Fulcrum: the walled court city of the True Heirs at the centre of the Eternian capital. Asked for by
the owner on 2026-12-08, after the Star Arcology (`kits/star-arcology`): "make a fork of it, and scope the forbidden city at
the center of Fulcrum off of it. I want it to use six pointed stars and hexagons to form various courtyards corresponding
to functions of the eternian state and heirs' affairs, using the large buildings design skills. Look at latest versions on
main too and make reference to prior Eternian lore and props. Make the architectural style/coloration midway between
current and Sanctum's white/bronzed style. Include some latter-day and older architectural additions - this place has
been inhabited continuously for over 1000 years."

This is a scope with a first drawn pass: the plan is data and passes its audit, the page draws every building as a
massing in its stratum's style, two sheets show it to the owner. No interiors are drawn and no settlement stands round it
yet (section 9).

**What is canon and what is proposed here.** Canon, from `LORE.md` section 6.19 and the Eternian kit's papers: the capital
stands round the arcology Fulcrum (5.1 px 409,621); that arcology is the Sanctum (`kits/ancients/targets/sanctum`); the True
Heirs, their metal skin, the Call, the withdrawn, the carved heads with closed eyes, the Six Ministries on the podium's
corners, the principles of `kits/eternian/palace/BLUEPRINT.md`, and that "the Heirs have made [the Sanctum] a forbidden
city, their inner sanctum, height for rank": in canon the forbidden city is the arcology itself. **Proposed by this plan, for the owner to rule on:** that the
Forbidden City is more than the arcology, a court city of the Heirs' own building at the Sanctum's foot, its hexagram form, every court, hall, gate and island name, the five
strata and their dates, the bureaus under each ministry, the islands' purposes. Nothing here was written into `LORE.md` as
fact; section 6.19 carries a flagged pointer to this file.

## 0. Core adoption

Written before the first fragment (README.md, "CORE MODULES ARE NOT OPTIONAL"; `tools/check_core_use.py`).

| Module | How the kit uses it |
|---|---|
| `core/rand` | `KRAND.hash`, `KRAND.unit`, `KRAND.child`, `KRAND.gfbm`: window rhythm, lit windows, head metals, tree picks, the plain's relief. No `Math.random`, no sine hash |
| `core/space` | `KSPACE` is loaded because the Star Arcology's plan fragment, read in place, calls it. This plan has no scattered placement of its own: its trees stand in rows set out by rule (avenue rows, court rows), so it makes no grid query |
| `core/tags` | `KTAGS`: the Sanctum (landmark), every court, yard, star and tier, range, gate, wall, tower, bridge, island, water, terrace, head, statue, lamp, mast and tree, registered before it is drawn, and every ground-floor room (1,297 records); each furnished piece when its room is furnished (6,665 in all) |
| `core/drawn` | `KDRAWN.grid` for the plain, `KDRAWN.fromObject` for the paving and turf, so the eye checks measure the drawn ground |
| `core/walk` | `KWALK`: floors as polygons, stairs and bridges as strips, blocks along walls and ranges |
| `core/biome` | `buildlib.CORE_BIOME_MIN` and the fragments the Northwestern Lowlands builders need: the court trees are the State's own biome (`biomes/nwlowlands`: ginkgo, needle cypress, paperbark, birch, glow willow), read in place and baked |
| `core/materials` | `KMAT` + `materials.json` + `tools/textures/pack.py`: fifteen library families, tinted per stratum (`FC.mat`) |
| `core/atmos` | `ATMOS.skyBiome` at Fulcrum's pin (5.1 px 409,621: humid, 1.5 atm), day / dawn / night |
| `core/water` | `WATER.still` + `WATER.drawStill`: the Mirror Moat and the outer moat, each one ring polygon |
| `core/host` | `khost.FULL` + the polygon tool: camera, walker, inspector, marks, minimap, views, the probe |
| `core/shadow` | `KSHADOW`, off by default |
| `core/furnish` | `KFURN.create` on the page's catalogue and placer: every furnished piece is a `KFURN` record and a `core/tags` record (`fcfurn_` ids) before it is drawn (`src/57-fc-interiors.js`) |
| `kits/interiors` | `KratorInteriors` bundled (`ib.bundle(['eternian'])`): `ROOM`, `furnishRoom`, `audit`. The precinct adds four programmes of its own to the page's furnisher (`FC.PROGRAMS`: `fc_audience`, `fc_archive`, `fc_shrine`, `fc_office`), mapped onto the catalogue's room names by `KIND_ALIAS`; the rest are the kit's and the Eternian set's kinds |
| `kits/catalog` | `KratorFurniture` bundled for the cultures `eternian`, `generic`, `generic-goods` (`furniture_bundle.bundle`, its detail maps in a sidecar): 82% of the 5,384 pieces are the Eternians' own |
| `core/export`, `core/edits` | the export container; the plan takes `{set: {id: {...}}}` deltas by star id |

Read in place from other kits (nothing copied): the Star Arcology's `40-sa-geom.js`, `41-sa-plan.js`, `50-sa-kit.js`,
`52-sa-star.js` (the star prism, its tiers, the gate: this is the fork); the Sanctum's `8ar0-sanctum-plan.js` (its
dimensions, gate axes, star tiers, faces, bands, windows and ministries are read, never restated); the Eternian kit's
statuary (`42-et-head.js`, `42b-et-head-cast.js`, `43b-et-statue-cast.js`: the MakeHuman cast heads and the deco-robed
cast statues, `kits/eternian/heads/HEADS.md`); the Northwestern Lowlands flora fragments.

Not taken, one line each:

- `core/engine`: a pre-planned precinct of star prisms is drawn by the Star Arcology's merged-bucket builder; `defBuilding` is for kits of many small buildings.
- `core/city`, `core/hamlet`, `core/camp`: the precinct is one planned complex; Fulcrum's streets (a `core/city` plan, not yet made) join it at `FC.portals()`.
- `core/simulation`, `core/sched`: the life layer runs in the host city; `FC.sizing()` hands it floor, people and residents by use.
- `core/world`, `core/coast`: the page stands on a flat plain; Fulcrum is pinned on the map but has no ground cut yet.
- `core/ruins`: nothing here is ruined (the Sanctum is kept; the oldest Heir building stands).
- `core/mask`, `core/lod`, `core/terrain`: analytic geometry; 349k triangles with the roofs on; one analytic heightfield.
- `core/modhouse`, `core/hall`: no ordinary houses; the bureaus are a candidate for `KHALL` programmes (section 10): today each has a chamber and six point rooms from `FC.rooms`.

## 1. What the lore gives, and how firmly

| From | What it fixes |
|---|---|
| `LORE.md` 6.19 [the owner] | The capital stands round Fulcrum; the arcology is the Sanctum: a hexagonal podium 800 m across, six gates, a stalk, a solid; about 85,000 people in the capital |
| `kits/ancients/targets/sanctum` (built) | Corner radius 400 m; gates on the faces at 30° + 60°k; the Six Ministries on the corners at 60°k: Works, Revenue, Rites, Justice, War, Offices |
| `kits/eternian/palace/BLUEPRINT.md` | Written for an earlier form of the palace; its principles hold and are kept: height is rank; emptiness is the display; the State is run from small rooms; every gate has a meaning; the ancestors live inside the palace; moat, wall and corner pavilions; the yearly first furrow |
| `kits/eternian` (built) and its PLAN | The style: Gothic verticality, Deco setbacks, Soviet monumental mass; stepped pier bundles; alabaster and onyx in bronze tracery; "the Heirs' roofs are their skin" (metal fish-scale); celadon tile and pale buff brick for the bureaucracy; cyan only on Ancient hosts; no red, no sun rays |
| Lore on the Heirs | 5,000 of them (the owner, 2026-12-08; 1,000 to 1,500 before), many living in Lux's arcology or elsewhere; skin of gold, silver, bronze or gunmetal; the Call; withdrawal instead of death; the dead leave by the north; carved heads have closed eyes, their metal is the dead Heir's rank, stone is a human, some are veiled |

Not found in the lore, so proposed here: how the palace grew era by era; nursery, tutors and betrothal; which bureau sits
under which ministry; a Censorate keep; the islands. `kits/eternian/PLAN.md`'s text on the capital is stale, and
`PROPOSAL-ETERNIANS` calls Fulcrum's host a "terraced pyramid-arcology": the built Sanctum is followed.

## 2. The idea

The Sanctum is the Ancients': a white hexagon the Heirs inherited and cannot alter. The Forbidden City is what the Heirs
built in a thousand years at its foot, and its plan is the Sanctum's own geometry drawn outward: extend the podium's
six faces and they close into a **six-pointed star**. Each point of the star stands on a gate axis; each inward valley
stands under a ministry. Inscribe a hexagon in each point and it becomes a great court; what is left of the point is two
triangles, one against each neighbouring valley, and those are the bureau yards of the ministries standing over them.

So the geometry does the filing. A ministry on the Sanctum looks down at exactly two yards, one in each point beside it. A
gate of the Sanctum opens onto exactly one court. Stars are buildings and hexagons are courts, everywhere, at every scale:
the precinct is a star, its courts are hexagons, each hall is a six-pointed star (the Star Arcology's prism with n = 6)
turned so its points aim at its court's corners, each island is a hexagon carrying a star pavilion.

## 3. Frame and measures (`src/42b-fc-plan.js`, `[G data]`)

x east, z south, angles from +x toward +z. `FC.W(k, lx, lz)` is point k's local frame: +z out along its axis
(30° + 60°k), +x toward ministry k's valley. Module A = 520 m.

| Thing | Measure |
|---|---|
| The hexagram | valleys at 520 m under the ministries; tips at 900.7 m on the gate axes, cut flat for the outer gates at 850 m; 139.6 ha inside the wall |
| A great court | the hexagon inscribed in a point: corner radius 173.3 m (apothem 150 m, 7.8 ha), centred 600.4 m out |
| A bureau yard | the triangle between a court and a valley; twelve of them |
| A barbican | the trapezoid between a court and the cut tip |
| Inner hexagon | the Sanctum's apron to 362 m; the Mirror Moat (apothems 362 to 418 m, 56 m of water); the Ring Avenue (418 to 450 m) |
| Six islands | hexagons of radius 25 m in the Mirror Moat on the ministry axes, each joined to the Sanctum's side only |
| Outer moat | berm 10 m, water 36 m, dike 10 m, following the star |
| Levels | plain 0, platform +4.0, islands +4.6, Mirror Moat +2.6, outer moat +1.2 |
| Walls | 10 to 13 m by stratum; twelve gate towers and six corner pavilions at the valleys |

Every point has three gates on its axis: the outer gate (through the wall), the court gate (barbican to court), the inner
gate (court to Ring Avenue), then a bridge over the Mirror Moat to the matching gate of the Sanctum.

## 4. The programme: functions of the State and of the Heirs

Three courts are the State's and three are the Heirs', alternating round the star. `FC.FUNCTIONS` lists 22 functions of
the State and 21 of the Heirs; the audit fails unless each is housed exactly once.

| Point | Court | Whose | Hall (stratum) | Also in the court | Gates: outer, court, inner |
|---|---|---|---|---|---|
| S | **Court of Petitions** | State | **The Hall of Supreme Accord** (High Court, gilt, on three terraces): audience | The Answering Head (a talking head gives the Heirs' answers); the Tube Station of Petitions; the Halls of Petition round the court | Gate of Petitions, Gate of Proxies, Gate of the Closed Eye |
| SW | **Court of the Brush** | State | **The Examination Hall** (Paper State) in a ring of examination cells | The Printing House; the Tube Exchange; archive ranges | Gate of Candidates, Gate of the Brush, Gate of Seals |
| NW | **Court of Wardens** | State | **The Keep of the Censorate** (Founding, blind walls) | The Armoury; the Quiet House (the gaol); Wardens' barracks; the Listening Arches | Wardens Gate, Iron Gate, Gate of Dossiers |
| N | **Court of Ancestors** | Heirs | **The Old Gallery** (Founding: the oldest thing the Heirs built) | The Withdrawal House (no door out); the Carvers' Lodge; the House of the Veiled; the Spirit Way of heads; a colossus being carved | Gate of Last Light, Gate of Withdrawal, Gate of Ancestors: **out only** |
| NE | **Court of the Call** | Heirs | **The Star of the Call** (Ancient, kept: a star whose systems still answer the blood) | The Relic Hall; the Quarantine House; the Restorers' ranges; the Clock on its gate | Gate of the Valley (Ancient), Clock Gate (Ancient), Gate of the Call |
| SE | **Court of the Household** | Heirs | **The Stewards' Hall** (Paper State) | The Old Kitchens; the Jar Stores; the Bondservants' Hall; the Wash Houses; the Physicians' House; the Dynamo House | Provision Gate, Tally Gate, Stewards' Gate |

**Bureau yards**, two per ministry, in the points either side of its valley:

| Ministry (corner) | Yard a | Yard b |
|---|---|---|
| Works (E) | Bureau of Stores and Repairs | Office of the Relic Censors |
| Revenue (SE) | Census and Land Register | Granary Tally and Canal Intendancy |
| Rites (SW) | Bureau of Examinations | Bureau of Audience and Protocol |
| Justice (W) | The New Dossier House (Latter-day, under scaffold) | Bureau of the Code and of Measures |
| War (NW) | Guard of the Spirit Way | Levy and Armoury Bureau |
| Offices (NE) | Bureau of Charters and Seals | Registry of Lineages |

**Islands in the Mirror Moat** (Heirs only; no bridge from the Ring Avenue):

| Island | For |
|---|---|
| The First Furrow | the yearly first furrow: a field the size of a room, ploughed once a year by an Heir |
| The Four Metals | where the four lineages settle descent and betrothal |
| The Mask | the regalia: proxy masks, haloes of ancestor discs, visors |
| Abstinence | the retreat kept before the Call, and by elders "in retreat" |
| The Tutors | where young Heirs are taught the forbidden letters (burnt and rebuilt in the latter days) |
| Names | the roll of every Heir born, and the names struck from it |

**Depth is rank** (`FC.reach`, checked): the city is 0, a barbican 1, a court 2, the Ring Avenue and the yards 3, the
Sanctum 4. The Court of Ancestors cannot be entered from the city at all: it is reached from the Ring Avenue (depth 4),
and its gates only let out. No subject can reach an island; an Heir reaches all six from the Sanctum.

## 5. A thousand years: five strata (`FC.ERAS`, `src/42-fc-style.js`)

Each stratum has a position t between the Star Arcology (0) and the Sanctum (1), a palette computed from it, a roof and
wall material, and its own proportions (tier ratio, wall height, roof pitch, bay and window rhythm).

| Stratum | Years ago | t | Share of floor | What it builds |
|---|---|---:|---:|---|
| Ancient | before the Cataclysm | 0 | 9% | Kept, never patched: the Star of the Call, the Gate of the Valley, the Clock Gate. Dark hull, gold circuit lines, live cyan. The only cyan in the precinct |
| Founding | 1000 to 850 | 0.30 | 22% | The first Heirs copying the relics in stone: cyclopean dark blocks, low, blind, gunmetal fish-scale. The Old Gallery, the Keep of the Censorate, the north and north-west walls, the Old Kitchens |
| High Court | 850 to 500 | 0.50 | 26% | The court at its height: the true six-pointed star in ashlar the midway grey, bronze fish-scale, alabaster in bronze tracery; gilt on the Hall of Supreme Accord and nowhere else of size |
| Paper State | 500 to 150 | 0.65 | 40% | The bureaucracy builds: stepped pier bundles in pale brick, verdigris ribs, celadon tile on the bureaus and only there. The Examination Hall, most ranges, most bureaus |
| Latter-day | 150 to now | 0.82 | 3% | The dynamo age: board-marked concrete and white render under plain bronze sheet, electric light behind the alabaster. The Dynamo House, the Physicians' House, the Tube Exchange, the Quarantine House, the Listening Arches, electric standards on the Ring Avenue, the New Dossier House still in scaffold |

The mix is uneven on purpose: old work survives where rank protected it (the ancestors, the Censorate) and was replaced
where the paperwork grew. A wall and the gate through it are often of different strata.

## 6. The style: midway between the Star Arcology and the Sanctum

"Current" is the Star Arcology (dark hull 0x2f3338, steel roofs, pale gold lines, cyan gems); the Sanctum is white and
bronze (0xe8e3d8, 0x8c6a34). The house palette is the linear midpoint, role by role (`FC.STYLE.house`, checked by
`FC.midway` to a tolerance of 6 in 255):

| Role | Star Arcology | **Forbidden City** | Sanctum |
|---|---|---|---|
| wall | #2f3338 | **#8c8b88** | #e8e3d8 |
| roof | #9aa0a6 | **#93856d** | #8c6a34 |
| trim | #ffd890 | **#ecc56d** | #d8b24a |
| stone | #4a4a4c | **#908c85** | #d6cebd |
| paving | #a8a6a0 | **#b3aea2** | #bdb5a4 |

A precinct in one mid grey would be dull and would not look a thousand years old, so the midpoint is where the *whole*
sits, not each building: the strata spread from t = 0.30 to 0.82 either side of it, and the audit holds the
floor-weighted mean between 0.40 and 0.60 (it is 0.48). Form is midway as well: from the Star Arcology the star prism,
the folded tier roofs and the gable gate; from the Sanctum the hexagon, the battered drum and pyramid roof of the corner
pavilions, and alabaster and onyx lancets in place of glass.

Three roofs stand outside the mix on purpose, as the lore's "the Heirs' roofs are their skin" asks: the Founding's
gunmetal scales, the one gilt roof, and the bureaus' celadon tile. Every other roof is bronze fish-scale or bronze sheet
at its stratum's mixed colour; the Paper State's ribs and ridges are copper gone green.

Seven drawn styles (`FC.STYLES`) map the Star Arcology's material buckets onto fifteen library families: `anc`, `found`,
`court`, `gilt`, `paper`, `celadon`, `late`.

## 7. Buildings and props: what exists, what is new

The kit draws massing, and (2026-12-08) every storey's rooms and their furniture (section 7b). Each room kind
takes these existing pieces (culture `eternian`):

| Place | Existing building in `kits/eternian` it is a great version of | Existing furniture (`kits/catalog`) |
|---|---|---|
| Hall of Supreme Accord | `et_heir_pavilion` | `et_court_withdrawn_screen`, `eternian_court_alabaster_lamp`, `eternian_court_petition_stand` |
| The Answering Head, Halls of Petition | `et_talking_head` | `et_court_talking_head_niche`, `eternian_court_petition_stand`, `eternian_common_register_desk` |
| Examination Hall and cells | `et_examination_hall` | `eternian_common_exam_desk` |
| Archive ranges, registries, bureaus | `et_registry`, `et_ministry` | `eternian_common_archive_shelf`, `eternian_common_register_desk`, `et_court_hall_of_names_vault` |
| Tube Station, Tube Exchange | `et_tube_station` | `et_court_pneumatic_pedestal`, `eternian_common_tube_rack` |
| Keep of the Censorate | `et_ministry` | `et_court_censorate_chair` |
| Barracks, Armoury | `et_barracks` | `eternian_common_arms_rack`, `eternian_common_bunk` |
| Old Gallery, Galleries of heads | `et_ancestor_gallery`, `et_heir_gallery` | `eternian_court_ancestor_niche`, `eternian_court_gallery_bench` |
| Withdrawal House | `et_withdrawal_house` | `et_court_withdrawn_screen`, `eternian_court_canopy_bed` |
| Island of the Mask | | `eternian_court_visor_case`, `eternian_common_mask_shelf` |
| Relic Hall | `et_relic_hall` | |
| The Clock | `et_clock` | `et_court_anker_horologium` (the sun, the giant, six moons, no planets: the Clock Gate's face follows it) |
| Walls, towers, gates | `et_wall`, `et_wall_tower`, `et_gate` | |

Heads and statues (2026-12-08, the owner: "bring in new makehuman derived statues and heads"): every head is the
Eternian kit's cast head (`etHeadGeo`, twelve MakeHuman sculpts, planar at 8 m and over, the 400-triangle level under
it; a veiled head goes bare under `etVeilGeo`) and every statue its cast statue (`etFigureGeo`, deco-robed, nine
poses), drawn by `src/54-fc-cast.js` into the site's buckets by rank metal: 397 heads and 24 statues, 250 k triangles.
The statues are new records: four keepers in each court (`fc.<court>.keeper.*`), the outward pair in the pose of the
court's office (`FC.STATUE_POSE`: petition offers, the Household blesses, the Brush holds a tablet, the Censorate
crosses its arms, the Ancestors pray, the Call stands orans), closed eyes as the rule has it (`FC.audit`, 8b).

### 7b. Rooms and furniture (`src/42c-fc-rooms.js` `[G data]`, `src/57-fc-interiors.js`)

`FC.rooms(plan)` gives every storey as plain records in the `kits/interiors` `ROOM` shape, keyed by stable ids
(`<building>.room.<n>`): 2,830 rooms in 104 buildings on five storeys (1,441 on the ground, 1,195 on the second, 194
above), 240,000 m2.

| Building | Its rooms, on each storey of each tier |
|---|---|
| A star (hall, bureau, house, pavilion) | a hexagonal chamber set in the star's valleys (15 m to a corner; in a court's great hall as wide as leaves a ring of rooms, to 26 m, and two storeys tall); an aisle between each two points and each point itself cut across into rooms of about 9 m, a tip room at each point; ways out on the points its kind opens. A tier too small for that is one star-shaped room |
| A court's great hall also | in its chamber two rows of five columns along the hall's axis; in an audience hall (Supreme Accord, the Censorate's keep) a dais toward the Sanctum, dressed with three onyx screens, the seat before them and four alabaster lamps. Columns and dais are the room's `fixtures` (the furnisher keeps off them), the pieces on the dais its `dress` (`FC.HALL`) |
| A range | a room to a bay, a door on the court; on an upper storey a gallery along the court side and a room to a bay off it |
| The candidates' cells, the Withdrawn's cells | two cells to a bay, a door each, none over 36 m2 |
| Stairs | 88 flights and one ladder, each a `stair` fixture in the room below and a `stairwell` in the room above, the two rooms in each other's `links`; a range's is a steep flight along its back wall |
| Roof spaces | 129 `loft` records (`roof: true`, not furnished): the void under each ring roof, crown and pitched roof |

The chamber's kind follows the building's function (`FC.ROOM_KINDS`): `fc_audience` (the Hall of Supreme Accord, the
Hall of Petitions, the Keep of the Censorate), `fc_shrine`, `fc_archive`, `fc_office`, and the furnisher's own
`living`, `bedroom`, `kitchen`, `store`, `workshop`, `barracks`, `dormitory`, `school`, `antechamber`,
`et_exam_cell`, `et_withdrawn_cell`; the rooms round it cycle through the building's list. `FC.auditRooms` checks, on
the records alone, that every room lies inside its tier, every door is given in both rooms it joins and lies on a wall
of each, no two rooms of a storey overlap, every stair stands in its rooms clear of their doors, and every room is
reached from a way out through doors and stairs. `FC.openings` gives the doorways the shells are cut for (1,062); the
star and range drawers cut them (`SA.wallWithDoors`: jambs, lintel, a bronze leaf).

The page draws a court's rooms whole (floor, walls with their door gaps, doorways through the walls' depth, ceilings,
stairs) and shows them roofs off, cut 2 m over one storey's floor (the Interiors control, key I; Storey, key U); a
building lower than the storey stays open at its own top. A room over 75 m2 takes its kind's programme scaled by its
floor (`FC.FURN`). Furnished whole: 2,653 rooms, 45,067 pieces, 36,793 of them Eternian (82%), none unreachable from
its door (`IX.audit`), no required piece missing. A court's storey is 190 rooms, 4,400 pieces and 1.8 M triangles, so
the furniture comes by distance (`FC.LOD`): batched in 36 m cells, every piece of a cell within 140 m of the camera,
its large pieces to 360 m, nothing beyond (55 and 110 m for an eye under the cut).

**The as-built tool** (`tools/asbuilt`, adapter `forbidden-city`; `asbuilt/REVIEW.md`): 2,472 findings on the first run, 6 on the last.

New pieces this scope would need (not made): a dynamo and switchboard set, a printing press, an examination cell, a
carver's scaffold and half-cut colossus, a wash house, a kitchen range at palace scale, a quarantine cage for relics, a
first-furrow plough.

## 8. Sizing (`src/43-fc-audit.js`: `FC.sizing`, `FC.audit`)

Floor is counted from every tier and range; people from floor at a density per use (m2 a head: office 16, guard 16,
household 20, works 28, archive 70, shrine 90, store 120, ceremony 400).

| | |
|---|---:|
| Floor | 339,009 m2 |
| People by day | 12,593 |
| of them living in | 2,847 |
| Open ground in each court | 71% to 78% |
| Named star buildings | 51 |
| Ranges | 54 |
| Gates | 18 |
| Carved heads | 241 (7 veiled), beside the Sanctum's own |

About 15% of an 85,000 capital working inside the wall: a court city, not a residence. The Heirs (5,000 in the State, each with a suite in the Sanctum,
many of them living elsewhere) live in the Sanctum; those living in here are bondservants, guards and the watch. `AREAS.md` has the tables by use, stratum and
court, and every named building.

The audit's rules (each a plain function on the records; the node test holds a fault and a fix for ten of them): on the
Sanctum's axes; courts inscribed in their points; every tier inside the terrace under it; every building on its own
ground, clear of the others and dry; each court at least 55% open (65% for the Court of Petitions); every function housed
once; two yards per ministry, beside its valley; depth is rank; islands for Heirs only; the north gate out only; bridges
on axis and landing at a Sanctum gate; every head closed-eyed, of a rank's metal, some veiled; all five strata present;
cyan only on what is kept, celadon only on bureaus, at most two gilt roofs; kept floor at most 15%; the mean midway;
people and floor inside the brief.

## 9. Open forks for the owner (the default taken is first)

1. **The Sanctum stays and the Forbidden City is the Sanctum with a court city at its foot** (taken), or the forbidden
   city is the Sanctum alone (as 6.19 reads today, and this precinct is the open city's government quarter), or the
   star-and-hexagon complex *is* Fulcrum's arcology and replaces the Sanctum. Taken because 6.19 names the Sanctum on the owner's ruling and the request said
   "at the center of Fulcrum", and because an Ancient hexagon with a thousand years of Heir stars round it is the
   continuity asked for.
2. **Scale: 1.8 km across the tips, 140 ha** (taken; Beijing's is 72 ha, but this one wraps an 800 m arcology), or a
   tighter star (A = 460 m would lose the Ring Avenue trees and narrow the Mirror Moat to 30 m).
3. **Three courts each for State and Heirs, alternating** (taken), or the State on the south half and the Heirs on the north.
4. **Names and dates** are all proposed; the strata could be renamed for reigns or events once the State has a history.
5. **The Court of the Call keeps an Ancient star** (taken: a relic the caste's power is demonstrated in), or all Ancient
   work is inside the Sanctum and that court is High Court.
6. **Factions** (Restorers, Wardens, Withdrawn) are housed as proposed in the lore digest: Restorers in the Court of the
   Call, Wardens in their court, the Withdrawn in the north. If the factions are dropped, only range names change.

## 10. Next steps (not done)

1. The owner's rulings on section 9, then names into `LORE.md` 6.19 as fact.
2. Interiors, further: rooms laid out for their office (the bureaus as `core/hall` programmes, in place of kinds
   cycled round a chamber); stairwells cut through their slabs; rooms in the gatehouses and corner towers; the plan cut
   in `core/walk`; a cheaper far form of a piece (today a piece past its range is not drawn); a throne of the Heirs' own
   (the dais takes the catalogue's Censorate chair today) and the other new pieces of section 7.
3. The Sanctum in full in place of its stand-in (the target's own fragments read in place), and its interiors:
   `kits/ancients/targets/sanctum/PLAN-INTERIORS.md` (2026-12-08), written from what this kit's as-built runs taught. The stand-in is now drawn
   from the target's star records (tiers, faces, terraces, bands, windows), so it follows the target as it changes.
4. Fulcrum itself (scoped 2026-12-08: `settlements/fulcrum/PLAN.md`): a `core/city` plan round the outer moat joined at `FC.portals()` (six ramp feet, one of them out only), on ground cut from the scale model.
5. A Godot exporter for the plan records (they are engine-neutral already).
