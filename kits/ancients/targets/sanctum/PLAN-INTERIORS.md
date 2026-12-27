# The Sanctum: a plan for its interiors

> **Built in part, 2026-12-23, in Godot:** `godot/sanctum.tscn`, one continuous walk through one worked example of each grammar
> below (15 zones, 52 rooms). `godot/sanctum/PLAN.md` holds the audit of this plan (18 findings), what was changed for each and why.
> Where the two differ, the built one is the later proposal; this file is left as it was written.

**A plan, nothing built.** The owner's brief (2026-12-08): "design a plan for the Sanctum itself. This will be one of the
technological refuges of the True Heirs, occupied by their own individual suites and ceremonial chambers. Different areas
of the structure should have clear functions defined by their room massing, furnishing, and residents, including suites
with robotic servants, cybernetics bays, funerary chambers, ancestor galleries, meeting and public space, arcology
infrastructure, and governmental functions", and: "take lessons from the results of this iteration" (the Forbidden
City's four as-built runs, `kits/forbidden-city/asbuilt/REVIEW.md`).

**Canon it stands on.** `LORE.md` 6.19: the Sanctum's form, "height for rank", the Call, the Withdrawn, the heads'
rules, the tube network, and (the owner, 2026-12-08, while this was being written): **the Heirs are 5,000 in the whole
State; each has a suite in the Sanctum by right, but many live in an arcology in Lux or elsewhere.**

**Proposed, not canon**: every zone, count, name and rite below, until the owner rules (section 11 lists the forks,
the default taken first). `kits/eternian/palace/BLUEPRINT.md` was written for the first form (the drum that is
now the Podium); this plan carries its ladder and its suite over to the star and replaces it for this building.

## 1. What the Forbidden City's iteration taught, and the rule each lesson becomes here

| # | What happened there | The rule here |
|---|---|---|
| 1 | The first run found 2,472 faults because the page drew a plan cut, not rooms: no ceilings (430), no doorway cut in any shell (562), so no room reached (512) | The as-built adapter is written with the first room record, and its run is the gate of every step (section 10). Nothing is called done on the page's own checks alone |
| 2 | 365 of the 968 unclaimed volumes were not rooms at all: wall cores, eaves, slabs, gatehouse piers | Every cubic metre is a record from the start: a room, or a declared `solid`, `shaft`, `void` (a well, a tall hall's air) or `sealed`. The frame (section 3) is those records before any room exists |
| 3 | Doors were records the shells did not know about; the drawers had to be taught to cut them afterwards (`SA.wallWithDoors`) | The Sanctum's drawer (`8ar3`) takes `openings` from the rooms for every gate, terrace door and balcony, in the same step that makes the rooms |
| 4 | 427 rooms were too bare: the floor plate was cut by geometry (a chamber, aisles, points) and a programme poured in after. A 600 m2 aisle held one desk | A room's size comes from what it must hold: a programme of counted things sets the rooms (`core/hall`'s way), and the plate is fitted to them, never the other way round |
| 5 | Room kinds cycle round a chamber, so a bureau and a kitchen differ only in their furniture. Nothing reads as a place | **Each function has its own plan grammar** (section 5): a suite, a bay, a gallery and a machine floor cannot be mistaken in plan, in section, or empty of furniture |
| 6 | Stairs were searched for after the rooms: one ladder where none fitted, a stairhead that opened on a wall (found only by the full furnishing run), slabs never cut | Vertical circulation is placed first, as shafts through every slab (section 3); rooms are laid round them. A stair has both landings in its record |
| 7 | A court's storey is 190 rooms, 4,400 pieces, 1.8 M triangles (a piece is 400; the detail setting does not lower it). LOD by cells was added last | The budget and the LOD are in the first drawing step: furniture in cells by distance, a cheap sheeted form for what is far or held (section 6), rooms generated per zone on demand |
| 8 | The record audit takes half a second in node; the as-built run nine minutes; furnishing every room three. One room of 2,653 failed only in the full run | Three tiers of check, each affordable at 40 times the floor: all zones in node, the as-built tool by unit (`--units`), a full furnishing of every kept room before any claim |
| 9 | A silent fallback (a link with no stair, a ladder) hid a failure until a later check fell over it | No fallback without a failing audit line. A zone that cannot be set out fails; it is not papered |
| 10 | Claim records laid over one another (30 overlaps) until masonry was laid first and soft claims shaped round it | Order of claims: structure, shafts, wells, then rooms, then soft claims (terraces, eaves) |
| 11 | Furniture densities were tuned by a sparse target per kind (9 to 16 m2 a piece) | Each zone declares its density with its grammar (section 5); the adapter's sparse targets are that table |

## 2. The governing fact: five thousand suites, most of them waiting

From `SANCTUM.plan()` (storeys of 5 m):

| Part | Height | Storeys | Floor of a storey | Floor |
|---|---|---|---|---|
| Podium (less six atria and twelve courts) | 0 to 30 m | 6 | 376,600 m2 | 2.26 M m2 |
| Stalk and its corbel | 30 to 75 m | 9 | 9,300 m2 (to 26,000 at the corbel) | 0.12 M |
| Solid, tier 0 (less six wells) | 75 to 195 m | 24 | 136,700 m2 | 3.28 M |
| Solid, tier 1 | 195 to 285 m | 18 | 115,300 m2 | 2.08 M |
| Solid, tier 2 | 285 to 345 m | 12 | 95,500 m2 | 1.15 M |
| Six Ministries (two star tiers each) | 30 to 190 m | 32 | 5,300 and 2,450 m2 | 0.71 M |
| Spire and six roof towers | 345 to 455 m (its roof to 501) | 22 and 9 | | 0.08 M |
| | | | | **9.7 M m2** |

That is forty times the Forbidden City's floor (0.24 M m2, 2,830 rooms, 44,635 pieces). Two facts shape everything:

**Five thousand suites do not fit as palaces.** BLUEPRINT's suite (2,000 to 4,000 m2, one to an Heir) was sized for
1,500; at 5,000 it would be 15 M m2. So a suite's size is its rank (the metal, 6.19: gold, silver, bronze, gunmetal),
and the suites are the largest thing in the building all the same:

| Rank | Suites (proposed) | A suite | Net floor | Lives here (proposed) |
|---|---|---|---|---|
| Gold | 250 | 2,000 m2 on three storeys, the lancet wall | 0.50 M m2 | 200 |
| Silver | 750 | 1,000 m2 on two, the wall or a well | 0.75 M | 450 |
| Bronze | 1,500 | 480 m2 on one, a well or a light court | 0.72 M | 500 |
| Gunmetal | 2,500 | 240 m2 on one, a light court | 0.60 M | 350 |
| | **5,000** | | **2.57 M** (3.6 M with their streets, cores and depots) | **1,500** |

**Most suites are waiting for someone.** An Heir in Lux's arcology keeps a suite here they may not have entered in a
century. So a zone has one of five states, and the state is as legible as the function:

| State | What it is | Drawn as | Share (proposed) |
|---|---|---|---|
| `kept` | lit, served, furnished: the Heirs' retrofit over the Ancient fabric (`kits/eternian/PLAN.md` section 7) | rooms whole, furniture by distance | 4.1 M m2 (42%) |
| `held` | **a suite whose Heir is away**: complete, shut, every piece under a sheet, its steward in its cradle, a mender on its round, one lamp left burning in the gallery of heads | the same rooms; each piece as its sheeted form (a draped box, a dozen triangles) | 1.9 M (20%) |
| `machine` | the arcology running itself: plant, farms, stores, the servitors' own floors | few large rooms, plant as fixtures, catwalks; no furniture programme | 1.5 M (16%) |
| `dormant` | Ancient floors no one was given: clean, dark, doors shut but not sealed | the Ancient plate (`kits/ancients-interiors`), bare, drawn only near the camera | 1.3 M (13%) |
| `sealed` | closed by the Wardens: tainted, or holding what the State does not name (6.19: "sealed wings, elders in retreat, a house nobody names") | a record that claims its volume, a bronze veil over each door, nothing inside | 0.9 M (9%) |

Residents the plan must seat (proposed): 1,500 Heirs in suites and 60 Withdrawn above them; 6,500 machines awake and
3,500 in their cradles in held suites; and below the stalk the human court, 9,000 by day in the podium and the
ministries, of whom 120 masked proxies and 80 Forgemasters ever go above it.

## 3. The frame: what is fixed before any room

1. **Storeys and modules.** A storey is 5 m. The solid's balcony bands stand every 30 m, so six storeys make a
   **module**, and each band is the outside face of a concourse floor: nine modules, A to D in tier 0, E to G in tier 1,
   H and I in tier 2. A module is the unit of function, of drawing and of the as-built tool.
2. **Sectors.** The solid's six points stand over the six gates, so each point takes the name and the leaning of the
   Forbidden City's court on its axis: **S Petitions, SW the Brush, NW Wardens, N Ancestors, NE the Call, SE the
   Household**. The six valleys face the Six Ministries. A place is `<module>.<sector>.<band>`, as `F.S.perimeter`.
3. **Bands of a storey, by daylight.** `perimeter` (the outer 18 m behind the long walls and their lancets: the only
   rooms with a view), `well` (12 m round each of the six light wells: daylight from above), `deep` (everything else: no
   daylight, the larger share), `core`. Living rooms go on the perimeter and the wells; galleries, funerary chambers,
   machines and stores take the deep plan because they want no window.
4. **Shafts, placed first, cutting every slab** (`shaft` records): **the Trunk** up the stalk and the middle of the
   solid to the spire (twelve lifts, the risers, the tube mains); **six well cores**, one on each well's inner side
   (local lifts and stairs, opening on the well's galleries); **six prow cores** behind the points (a house's own lift
   and stair); **six seam cores** in the valleys (goods, machines, never people). 19 cores; a stair is a pair of
   landings in a core, never a fixture found afterwards.
5. **Concourses.** At each module's band storey a ring walk joins the six wells and a spine runs out along each point
   to its prow core: the streets. Everything else is reached from them.
6. **Structure and slabs** as `solid` records (the star's outer wall 3 m, a column grid of 15 m in the deep plan, each
   slab), **wells** and tall halls' air as `void`. `SANCTUM.inSolid`, `outline(tier)` and the wells' records already
   give the outlines.

The frame alone is about 300 records and must pass the as-built tool with no room in it (step S1).

## 4. Zoning: height is rank, the point is the office

| Where | Name (proposed) | Function | State | Who is there |
|---|---|---|---|---|
| Podium, storeys 1-2, the six gate sectors | **the Paper Floor** | **public space and the State's face**: behind each atrium the hall its gate is for. S the Halls of Petition (talking heads) and the Hall of the Screen; SW the Master Register and the Tube Exchange; NW the Censorate's dossiers and the Closed Eye guard; N the hall of the dead's gate; NE relic intake and its decontamination; SE the Household Department | kept | subjects by day, clerks, guards, bondservants |
| Podium, storeys 3-5 | | the offices over those halls; stores | kept, dormant toward the middle | clerks |
| Podium, the middle (under the stalk, 120 m) | **the Undercroft** | **infrastructure**: intake of power and water, the Trunk's foot, the tube mains | machine | menders, porters |
| The Six Ministries | | **government by paper**: each ministry's summit over its chancery on the podium; the highest room of each is a screen room where a proxy sits | kept | the human bureaucracy; one proxy each |
| Stalk | **the Throat** | the one way up, and three thresholds in nine storeys: the Closed Eye (subjects stop), the Robing (proxies take the mask), the Visor (the blood is asked) | kept | wardens, proxies; no subject passes |
| Corbel | **the Cistern** | **infrastructure**: water, the transfer of loads and services into the star | machine | |
| A (75-105 m) | **the Works** | **infrastructure**: power, air, water, the farms on the wells, the servitors' foundry and depots, stores | machine | the building's machines |
| B (105-135 m) | **the Refuge** | **the technological floors**: NE the Hall of the Call and the **cybernetics bays**; N and NW relic laboratories and the quarantine; the rest sealed | kept in three sectors, sealed else | Heirs under the knife, Forgemasters, Restorers |
| C to G (135-285 m), thirty storeys | **the Houses** | **the suites**: thirty houses (a module of a point), **rank by height and by daylight**: gunmetal in C and the foot of D, bronze through D into E, silver through E and F, gold in G. Gold takes the lancet walls, silver the walls and the wells, bronze the wells and light courts, gunmetal the deep plan on borrowed light | kept and held, house by house | 1,500 Heirs, 4,350 servitors awake |
| C, on its six wells | **the Forum** | **meeting and public space of the Heirs**, at the foot of the Houses: the six wells as six squares, the Conclave, the faction halls, the banquet hall, the baths, the library of the forbidden letters | kept | every resident Heir |
| D, the prow ends of S, SW and NW, and the lower terrace | **the Seals** | **the Heirs' own government**: the Council of Wardens, the Hall of the Screen's upper side, the Seals, the Offices of the Valley and of the Sea, the Hall of Names (5,000 names and the names struck) | kept | councillors, proxies |
| H (285-315 m) and the upper terrace | **the Galleries** | **ancestor galleries** round the wells and down each point; **funerary chambers** in the N point | kept, unlit | carvers' machines; mourners |
| I (315-345 m) | **the Long Quiet** | the Withdrawn's suites, opening only inward; in N **the Sealed House** | kept and sealed | 60 Withdrawn, their proxies, their machines |
| Roof, spire, towers | **the Lantern** | the garden; in the spire the eldest's council room and the lantern; a shrine in each tower | kept | |

Depth is rank, carried on from `FC.reach` (the Sanctum is 4 there): the Paper Floor 5, its offices 6, the Throat 7, the
Works, the Refuge, the Forum and the Seals 8, the Houses 9, the Galleries and the Long Quiet 10. The Sealed House has no depth: no door opens
into it. The N sector's way is one-way from H down to the dead's gate, as the Court of Ancestors' gates only let out.

## 5. Seven grammars: a function is known by its plan, its section and its residents

Each is a generator of its own (a pure function of the zone record and the seed), with its own furniture set and
density. The test of this section: a storey sheet with the furniture layer off must still say which function it is.

### 5.1 Suites with robotic servants (the Houses; the Withdrawn's variant in the Long Quiet)

- **One sentence at four lengths.** A suite is an **enfilade**: tall rooms in a line along its light, doors in line.
  Gold says all of it; each rank below drops rooms from the far end and a storey from the height.

  | Rank | The enfilade | Then | Height |
  |---|---|---|---|
  | Gold | proxies' antechamber, audience room cut by an onyx screen, gallery of heads, visor room, library | its own light court; bedchamber, bath, tending room, wardrobe of masks and haloes | three storeys, rooms 10 m high |
  | Silver | antechamber, audience room and its screen, gallery of heads, visor room | bedchamber, bath, tending room | two |
  | Bronze | antechamber, audience room and its screen, a wall of heads | chamber, bath, a tending alcove | one, the audience room 5 m |
  | Gunmetal | one room cut by a screen (the proxy's side, the Heir's side), a shelf of heads | chamber, bath | one |

- **The served and the serving are two plans in one.** Every suite has a second network no Heir walks: a **servitors'
  passage** 1.2 m wide inside the party walls, a **between-deck** 1.4 m high under the raised floors, a dumb-lift from
  the house's depot at the seam core, and a **cradle niche** behind a panel. This is what makes a suite read as served
  by machines: narrow doors beside the wide ones, a floor plan with a shadow.
- **A house** is a module of a point: its spine from the concourse to the prow core, suites off it by their light, its
  depot at the seam. A gold house is 42 suites; a gunmetal house 400.
- **Furnishing.** Sparse and large: one piece to 22 m2 (the Forbidden City's rooms are one to 5). The catalogue's court
  set (`eternian_court_*`, `et_court_*`), wealth by rank (fine for gunmetal, sumptuous for gold). A held suite has the
  same pieces, sheeted.
- **Residents.** One Heir. Servitors by rank, the Ancients' own machines kept, not feral (`kits/mechs`, the `an_` set
  in a kept dress). Gold has six: a **lamplighter** (the blank white mask: the steward, and the one that speaks), a
  **courier**, a **porter**, a **mender**, a **gardener** in the light court, a **watcher**. Silver four, bronze two (a
  lamplighter and a mender), gunmetal a lamplighter and the house's pool. A held suite keeps its lamplighter, cradled.
  *Proposed*: one suite in twelve has a servitor that listens and is deranged, and repeats a day a thousand years old
  (6.19, the Call); in a held suite no one has noticed.
- **The Withdrawn's suite** is the same turned inside out: no enfilade, no window, rooms in a ring round a life-support
  bay, one door, and the proxy's mask room outside it. The suite they left below stays held, a head carved in its
  gallery.

### 5.2 Cybernetics bays (the Refuge, NE)

- **Massing.** A bay is a **theatre and its cells**: a double-height hexagonal theatre (the chair under a manipulator
  rig, a gallery round it at the upper storey), ringed by small cells on both storeys (assessment, where the eyes are
  read first; preparation; rebuild cells with one cradle each; the parts vault), and a back range with its own door for
  the Forgemasters. Six bays round one well; the Hall of the Call on the well's axis.
- **Furnishing.** Dense and technical: one piece to 6 m2. Nearest existing pieces are another culture's
  (`yw_cyber_surgical_chair`, `yw_porcelain_chassis_rack`, `yw_neural_busbar_console`, `ancients_med_bed`,
  `ancients_server_rack`): an Eternian set is owed (section 8).
- **Residents.** Heirs as patients; the **Forgemasters** (6.19's cybernetics tribe: "despised, indispensable and
  heretical"), who live in the back range and speak their avoidance speech so the room cannot follow them; menders.

### 5.3 Funerary chambers (the Galleries, N)

- **The rite sets the plan.** "An Heir is carved at withdrawal, not death" (6.19), so the funerary way is walked by the
  living: a **one-way axial sequence** of centred rooms, each smaller and darker than the last. The Hall of Last Light
  (the last window), the Unrobing, the **Carving Room** (the Heir sits; the machine takes the head), the Chamber of
  Withdrawal, and two doors out: up to the Long Quiet, or down the Trunk to the dead's gate.
- **Massing.** Hexagonal and round rooms on one axis, 30 m to 9 m, each with a single door in and a single door out,
  never facing each other; beside the axis the **Still Rooms**, cells of one bier each in ranks, for the dead proper.
- **Furnishing.** Almost none: one piece to 40 m2. A bier, a lamp, a head on a plinth. No Eternian bier or urn exists
  (section 8).
- **Residents.** No one lives here. A carver (a machine), a lamplighter, mourners by rite.

### 5.4 Ancestor galleries (the Galleries)

- **Massing.** **Long and narrow, without windows**: 8 m wide, 10 m high, 120 to 300 m long, a ring round the six
  wells and a run down each point on each of the module's storeys (12 km of gallery); niches every 3 m both sides, each
  a head or a standing figure. The showpiece room
  of the Eternian plan (`kits/eternian/PLAN.md` section 9).
- **Furnishing.** The heads are the furniture: the kit's cast heads and statues (`42b-et-head-cast.js`,
  `43b-et-statue-cast.js`) by rank's metal, closed eyes, some veiled; a bench every 30 m, a lamp at every tenth niche.
  8,000 niches (the withdrawn and the dead of a thousand years of a long-lived caste of 5,000), a tenth veiled, the
  newest end empty.
- **Residents.** The dead. A lamplighter walks it.

### 5.5 Meeting and public space (the Forum above; the Paper Floor below)

- **Massing.** **Great spans on the wells**: each well is a square six storeys deep with galleries at every storey;
  on them the Conclave (a stepped hexagon of 5,000 seats: the whole caste, never a third full), three faction halls, the
  banquet hall, the baths. On the Paper Floor the same grammar turned to the subject: a hall behind each atrium, 10 m
  high, and in the Halls of Petition and of the Screen the **two-sided room**: an onyx screen cuts the room in two, a
  door on each side, and no way round.
- **Furnishing.** Benches in ranks, a seat of state, screens, lamps; one piece to 12 m2. `core/hall` programmes.
- **Residents.** Above, the Heirs. Below, subjects, clerks and the talking heads; a proxy behind each screen.

### 5.6 Arcology infrastructure (the Undercroft, the Cistern, the Works, the seam cores)

- **Massing.** **Few rooms, very large, tall, deep in the plan**: plant halls 45 by 90 m and two or three storeys
  high on the column grid, catwalks, tank rooms; the farms as terraces round the wells; the servitors' foundry and
  thirty depots; stores. Reached by the seam cores only.
- **Furnishing.** Plant is fixtures of the room record, not catalogue pieces; `kits/ancients-interiors`' hall recipes
  (engine-room, greenhouse, store-hall) in the kept dress.
- **Residents.** Machines only: 2,100 menders, porters, lifters and sweepers. An Heir comes here to Call.

### 5.7 Governmental functions (the Ministries, the Seals, the Paper Floor's offices)

- **Massing.** **Small rooms round a screen room**: 6.19's State is run from small rooms. A bureau is a `core/hall`
  programme (clerks, a records room, a seal room, a tube station) set out as ranges round a hall; every bureau ends in
  a screen room. In the Seals the same, with the Heirs on the near side of the screen for once.
- **Furnishing.** Desks, archive shelves, the pneumatic pedestal, the petition stand: the pieces the Forbidden City's
  bureaus use; one piece to 7 m2.
- **Residents.** Humans in the ministries and the podium; councillors and proxies in the Seals.

## 6. What a held suite and a dormant floor are

A fifth of the building is held and an eighth dormant, so each needs a form or it will read as unfinished.

**Held** is the richer of the two and the one a visitor meets most: a suite generated exactly as a kept one (the same
records, the same furnisher, the same audit), then drawn in its sheeted form: every piece a draped box of its own
footprint and height, the lamps dark but one, the screen folded, the steward a shape in its niche. Waking a suite is a
change of state on one record. The sheeted form is also the far form of any kept piece (the Forbidden City has none:
past its range a piece is not drawn), so it is made once, in `core/furnish` or the catalogue, and both builds take it.

**Dormant** is the Ancients' own plate (`AI.gridPlate`, `ringPlate`), every door shut, no lamp but the cyan strips on
a few runs, nothing in the rooms, a sweeper on its round. Its rooms are records like any others and pass the same
audit; they are generated and drawn only for the cells near the camera.

## 7. Core adoption (what is taken, not written)

| Need | Module |
|---|---|
| the outlines, tiers, wells, terraces | `8ar0-sanctum-plan.js` as it stands (`SANCTUM.plan`, `inSolid`, `outline`) |
| rooms, the placer, the audit | `kits/interiors` (`ROOM`, `furnishRoom`, `IX.audit`); the existing kinds `audience`, `antechamber`, `gallery`, `clinic`, `library`, `bath`, `committee`, `et_withdrawn_cell` |
| a suite | `core/modhouse` (`KMODHOUSE.create`): a suite is a frame cut into slots, one part a slot, an edit a delta by slot id (waking a held suite is one). The spec is the Eternian kit's (`ETSUITE`), not this target's, so the arcology in Lux and any other refuge take the same suites |
| a bureau, a faction hall, the Conclave | `core/hall` (`KHALL`): a programme of counted rooms, and its fit into an Ancient shell (`20`) |
| the dormant plate, the plant halls | `kits/ancients-interiors` (`AI` plates, hall recipes) in the `kept` pass (`targets/kept/8aq5-kept-pass.js`) |
| furniture records and drawing | `core/furnish` (`KFURN`), the catalogue (`KF.batch` indexed), `core/tags` before drawing |
| servitors | `kits/mechs` (`KratorMechs`, the `an_` machines); a kept dress is new |
| the people | `core/charactermodels`: people `eternian`, caste `true_heir`, roles `withdrawn_proxy`, `heir_warden_elder`, `heir_restorer_lord`; the cyber arm mods for the Forgemasters |
| randomness, space | `core/rand`, `core/space` |
| the storey and shaft audit | `kits/metropolis` (`MP.storey`, its core-shaft audit; `KSHELL` if the cut needs a baked shell) |
| the check | `tools/asbuilt` with a `sanctum` adapter |

New code is the zone table, the seven grammars, the cut drawing and the adapter. Nothing above is copied into the target.

## 8. Furniture and machines owed

The Eternian catalogue has 44 pieces and no throne, bier, urn, reliquary, cradle or surgical piece. A set
`et_sanctum_*` (proposed, 26 pieces), each beside the nearest thing that exists:

| For | New pieces | Pattern |
|---|---|---|
| Suites | servitor cradle niche; dumb-lift hatch; mask and halo wardrobe; visor stand; the Heir's couch of state; light-court basin | `yw_carcosa_drone_cradle`, `eternian_court_visor_case` |
| Bays | refitting chair and its rig; chassis rack; parts vault drawer wall; eye-reading stand; rebuild cradle; busbar console | `yw_cyber_surgical_chair`, `yw_porcelain_chassis_rack`, `yw_neural_busbar_console` |
| Funerary | bier; carving frame; last-light lamp; still-room casket; urn | `kimr_court_funeral_bier`, `yw_wheel_cryo_sarcophagus`, `iziz_court_urn` |
| Galleries | head niche with its veil; standing-figure niche; name tablet | `eternian_court_ancestor_niche` |
| Forum, Seals | the throne (the Forbidden City's dais still takes the Censorate chair); Conclave bench; two-sided screen with its speaking grille; seal press | `et_court_censorate_chair`, `et_court_withdrawn_screen` |
| Works | none: plant is fixtures | `ancients_server_rack`, `iziz_ancient_core` as dress |

Machines: a **kept dress** of six `an_` servitors (polished, the State's bronze, the lamplighter's mask closed-eyed) and
a carver. Textures: none asked for yet; onyx, alabaster and bronze are in the library, and a gap found in S3 goes in
`core/materials/PROMPTS-NEEDED.md`.

## 9. Budgets and how it is seen

- **Records at load**: the frame, the zones and the 5,000 suites' headers (id, rank, house, state), about 7,000. A
  zone's rooms are generated when it is first asked for (a pure function of its id and the seed); the node test
  generates every zone once.
- **Rooms** (estimates, to be replaced by S2's counts): 34,000 in the suites (14, 10, 7 and 5 a suite by rank), 35,000
  in the podium and the ministries, 6,000 elsewhere: 75,000, against the Forbidden City's 2,830.
- **Pieces**: 53,000 in the suites lived in, 64,000 sheeted in the held ones, 8,000 heads, and the bulk where the
  paper is: some 200,000 in the podium and the ministries. Never all at once, and the full furnishing check (lesson 8)
  is a nightly run by zone, about twenty minutes at the Forbidden City's rate.
- **Drawn**: one house, or one module of one sector, is the cut (a gold house is 3,800 pieces, 1.5 M triangles whole),
  its furniture in 36 m cells by distance from the first day (`FC.LOD`'s scheme, moved to a shared fragment), the
  sheeted form past the near range; the target is 0.7 M triangles of interior on screen.
- **Seen two ways.** From outside the interior is never drawn: a lit lancet is the kept state's sign, a dark one
  dormant, one lamp in a dark range held, a veiled one sealed (a table of faces by zone state, read by `8ar3`). Inside, a **section cut**: pick a
  module and a sector, the star opens at that band and its rooms show whole, a storey at a time.

## 10. Steps, each with its gate

| Step | What | Gate |
|---|---|---|
| S0 | The owner's rulings on section 11 | |
| S1 | `8ar1-sanctum-frame.js` `[G data]`: modules, sectors, bands, the 19 shafts, slabs, structure, wells, as records; the `sanctum` as-built adapter | node: every point of the solid is in exactly one record; as-built on the frame alone: no unclaimed volume, no overlap |
| S2 | `8ar2-sanctum-zones.js` `[G data]`: the zone table (function, state, residents, density), the 5,000 suites' headers, `SANCTUM.sizing` for `core/simulation`, `SANCTUM.reach` | node: every function of section 4 housed once; exactly 5,000 suites, each in one house, rank never falling with height; the shares of section 2 within a tenth; depth rises with height; the Sealed House unreachable |
| S3 | The suite at its four lengths (`ETSUITE` on `core/modhouse`), the sheeted form, and two houses: G.S (gold, 42 suites, most lived in) and C.S (gunmetal, 400, most held), their servitors' networks, furnished and drawn in the cut | the servitors' network reaches every room without crossing a served room; as-built on both houses: zero door and reach findings; sparse by the suite's own target; furnished whole with no failed audit; a held suite differs from a kept one by state alone; a storey sheet reads as suites, and as which rank, with the furniture off |
| S4 | The Forum and the Seals on `core/hall`; the two-sided room | no way from one side of a screen to the other inside its room (a negative test opens one) |
| S5 | The Refuge: the Hall of the Call, six bays, the quarantine | each bay's cells reach its theatre; the Forgemasters' range reaches the bay and not the concourse |
| S6 | The Galleries and the funerary way; the Long Quiet | the funerary axis is one-way (no path back); 8,000 niches, the veiled a tenth; the Withdrawn's suites have one door |
| S7 | The Works, the Cistern, the Undercroft; the dormant plate | machines' floors reached by seam cores only; a dormant floor passes the room audit |
| S8 | The Paper Floor and the Six Ministries | every bureau ends in a screen room; no subject's path passes the Closed Eye |
| S9 | The outside's faces by zone state; the whole-building runs; `PORT.md`, the Forbidden City's stand-in follows | as-built by unit over every kept zone; every kept room furnished once; the page inside its triangle guide |

S3 is the proof of the method: if the two houses cannot be made to pass, the grammars are wrong and the rest waits.

## 11. Forks for the owner (the default taken is first)

1. **The ranks' numbers**: 250 gold, 750 silver, 1,500 bronze, 2,500 gunmetal of the 5,000; or even quarters (then a
   gunmetal suite is no smaller than a bronze one and the Houses need tier 0 whole).
2. **Who lives here**: 1,500 of the 5,000 (most of the gold, a seventh of the gunmetal), the rest held; or fewer still,
   the Sanctum a place of rite the caste visits.
3. **Rank by height and daylight**: gunmetal lowest and deepest, gold highest on the lancet walls, the Withdrawn over
   all; or the four lineages side by side in the points, rank within each by height.
4. **Humans above the Throat**: proxies and Forgemasters only, service by machines; or bondservants in the suites as
   BLUEPRINT had it (then the servitors' network is a servants' stair, and "robotic servants" are a few).
5. **The dead**: carved at withdrawal and kept in still rooms in the Sanctum; or carried out by the north gate to the
   Court of Ancestors, the Sanctum keeping only heads.
6. **The Sealed House** in the N point of the top module, over the funerary way; or low, in the Refuge beside the
   quarantine.
7. **The cybernetics bays' staff**: the Forgemasters (humans of the cybernetics tribe) living in; or machines alone.
8. **The sectors' names** follow the Forbidden City's courts, themselves proposed.
9. **Where it is built**: in this target (`kits/ancients/targets/sanctum`, the Forbidden City's page reading it), or as
   a kit of its own beside `kits/forbidden-city`. Either way the suite, the bay and the sheeted form are the Eternian
   kit's, for Lux's arcology to use.
10. **Lux's arcology**: which one it is, and how many of the 5,000 it holds, are not in the lore yet.
