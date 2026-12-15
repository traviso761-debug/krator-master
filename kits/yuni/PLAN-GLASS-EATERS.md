# The Glass-Eaters' camps (BF-06): the plan (2026-12-14)

A proposal: nothing is built. The owner's doc with the open questions and their defaults is
[Glass-Eaters camp kit (BF-06): proposal](https://claude.ai/artifact/BVx2XH5BP21iJcvJdKNnQm).

The Glass-Eaters (`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`, `BF-06`; boss "Cracked Davo" (Travis, 2026-12-14; the scope said "The Cracked Retort")) are runaway
alchemist apprentices and desert outlaws who crack stolen Geomancer kerosene into bootleg naphtha in fireclay retorts and
fight with clay fire-pots and sulfur smoke. This plan gives them a camp kit: **`GEMOD`**, a third modular tier in
`kits/yuni` beside `YMOD` and the frontier tier `YFMOD` (`PLAN-FRONTIER.md`), on `core/modhouse`; seven fixed pieces; and
a `KCAMP.CULTURES` row for their sub-camps. The HQ programme is the shared one every bandit kit fills.

## 0. Status (2026-12-14)

Travis agreed every default in section 10 and named the boss **Cracked Davo** (2026-12-14). **G0 is built**:
`core/camp/52-camp-outlaw-hq.js` and `core/camp/test-camp-outlaw-hq.js` (23 checks, 10,000 seeds a form), to
`core/camp/PLAN-OUTLAW-HQ.md`. Choices the contract left open, made there:

- `bought-back` takes the `established` band (80-120); `shattered` is 0 people with every slot kept, to draw the ruin;
  a faction's own end state can pass its band in `o.stages`.
- Roles: 1 boss; lieutenants total/25; smiths total/40; cooks total/30; scouts 8-12%; followers 8-16%; captives 8% (at
  least 2) or `o.captives`; raiders the rest. Riders = boss, lieutenants, raiders, scouts; mounts 0.5 a rider.
- Store: water 10 and grain 0.6 kg a head a day for 14 days, plus the kit's `o.goods`; vault silver 1.5 kg a head; all
  guesses in `TUNE`. The store rule runs when the kit passes the containers it draws (`o.containers`).
- The forge's hazard is `{kind: 'fire', gap: 20}` unless the kit overrides it. Hazard gaps are edge to edge (along the
  spine in a canyon).
- Default fills: `ol_cache` (vault), `ol_cage` (cages), else `<prefix><kind>`. The fence stands outside the mouth.
- A shell bay may carry `at {x, z}`; a hazard slot goes into a bay only with one and its gap held, else outside.

The tents kit's page (`kits/tents`) reads all of `core/camp`, so it carries the new fragment; it was rebuilt and passes
`verify.py --assert` (SwiftShader). The sim's `bossTitle` rename waits for the all-builds rebuild (`TODO.md`).

**G1 to G5 are built** (Travis: "commence rest of build", 2026-12-14). What was built, and where it differs from the
sections below:

- **G1** `src/59i-yu-glasseater-record.js` (`GEMOD`, `[G data]`): a `KMODHOUSE.create` spec composed on the frontier tier.
  A Glass-Eater house is a `YFMOD` outlaw house (same grid, span cap, frames, openings, annex spots and rules) that the band
  made its own. **Four frames, not six:** `ledge` (a frontier longhouse on basalt; the plan's `bunkrow` is a ledge), `cave`
  (a frontier dugout cut into basalt: walls `cut`, roof `rock`, `frame.rock`), `claim`, `towerhouse`; the `works` frame is
  the retort row, a fixed piece. Roles raider (poor), apprentice (middle ledge), lieutenant (middle tower), boss (rich).
  Seventeen parts added to `YFMOD.PARTS` (YFMOD's own fill never picks them): `cut`, `rock`, `tin`, `ironStrap`, `smoked`,
  `grate` (new: the frontier's dark `vents` become an iron grate over a shut shutter), `flue`, `signal`, `smokePots`,
  `potRack`, `jarStack`, `shardWall`, `cullet`, `glassMosaic` (the plan's `trencadis`; that name is YFMOD's civic part),
  `sootBand`, `sulfurStain`, `warnMark`. The frontier's sunk cistern (a dark jar mouth) becomes a jar stack. Rules: YFMOD's,
  plus no void openings, one stolen part, smoked glass only middle and rich and never on the front, the boss's signal,
  the band's mark, no Yuni dress, a cave in rock. Test `tests/test-glasseater.js` (29 checks, 10,000 seeds a wealth).
- **G2** `src/59j` (the parts' drawers, and two hooks 59h now reads: `YFMOD_DRAW.roof`, `YFMOD_DRAW.yard`) and `src/59k`
  (defs `yu_ge_poor`, `yu_ge_middle`, `yu_ge_rich`, eight variants each, and nine solid fixed pieces: `yu_ge_gatewall`,
  `yu_ge_booth`, `yu_ge_vault`, `yu_ge_cages`, `yu_ge_retort`, `yu_ge_kiln`, `yu_ge_magazine`, `yu_ge_sulfur`,
  `yu_ge_tribute`; keys `yu_ge_<piece>`, not `ge_<piece>`). A "glass-eaters" row on the frontier page (`build.py
  --frontier`), whose verify passes. Test `tests/test-glasseater-draw.js` (51 checks: nothing in the `dark` family).
- **G3** The interiors are the frontier's, planned on the GEMOD record (`set: 'glass-eaters'`, keys `yu_ge_*`). **No
  furniture culture or interiors set of their own yet:** they furnish from the frontier's chains (`yuni-poor`,
  `yuni-common`). `asbuilt/REVIEW.md` has the run: 154 rooms all reached, budgets unchanged, 134 doors planned and cut.
  Test `tests/test-glasseater-interiors.js` (27 checks).
- **G4** `core/camp/outlaws/53-camp-glass-eaters.js` (opt-in, reaches no page): `KCAMP.CULTURES.glass_eaters` (12-30) and
  `KCAMP.glassEaters.hq(o)` (a 150 m side slot by default; fills, the kiln and sulfur slots, the magazine's containers).
  Test `core/camp/outlaws/test-camp-glass-eaters.js` (11 checks, 2,000 HQ draws). naphtha (700) and kerosene (800) are in
  `godot/krator/item_catalog.gd`'s tier-2 goods map (the canonical map is held at 123 goods by a test). The sim template's
  camp row waits for the all-builds rebuild (`TODO.md`, with the `bossTitle` rename).
- **G5** `tools/modhouse/adapters/glass-eaters.js`: the draw-list adapter (nine houses). The draw-list tools are on PR 34
  (not on this branch): run against PR 34's branch it exports 9 houses, 818 edits, and `--check 30` draws 269 pairs, all
  exact; with this branch's 59h edits the frontier's pack exports unchanged. **Owed when PR 34 lands:** commit the pack
  (`godot/data/modhouse/glass-eaters.json`, `index.json`) and add the kit to `kmod_kits_test`.
- **Open issues, worked 2026-12-14** (Travis: "work on open issues"):
  - The magazine is drawn hollow with every container its store counts inside it, each at a size that holds its cap
    (`GEMOD.MAGAZINE`: 40 naphtha and 8 kerosene jars on a two-tier shelf, 32 sulfur sacks, 30 grain sacks; the 25 m3
    cistern cut beside it under a shut plank lid). `KCAMP.glassEaters.CONTAINERS` must equal its list (the kit test checks).
  - The sub-camp's seven keys are drawn (`yu_ge_camp_*`, `KCAMP.glassEaters.PIECES`), each def the size of its key's box.
  - Their furniture (15 pieces, keys `ge_*`) is now the BF-06 rows of the shared `outlaw` culture (2026-12-14, W5 of
    `core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md`), **staged** in
    `core/camp/outlaws/staged/krator-master-furniture-outlaw.js`, with its interiors chain `outlaw-bf06` (outlaw,
    yuni-poor, yuni-common, scrap, generic) in `outlaw-interiors.js` beside it. A new catalog culture reaches about 700
    pages, so it enters with the next all-builds rebuild, when GEMOD.interior's culture becomes `outlaw-bf06` (`TODO.md`;
    the staged files' headers say the steps).
  - **Blocked:** laying the HQ on the Stalker Gate's ground. `biomes/stalker-gate` has only its plan and no open-world region
    covers it; the scale model's height grid is about 4 km a cell, too coarse for a 150 m slot.
  - **The shared programme moved on another branch:** the BF-13 Goldclaws thread (PR 42) added opt-in options to
    `52-camp-outlaw-hq.js` (`o.absent`, `o.castes`, `o.vault` goods, `o.water`, `o.grain`, a `reforming` stage, a cold
    forge); `PLAN-OUTLAW-HQ.md` section 8 logs them. When PR 38 and PR 42 meet, take the union.

## 1. Where they live

- **HQ pin (1385, 1110)** is inside the Stalker Gate's polygon (`rmvstalkergate`, px 1333-1554 x 1093-1422), at its NW
  corner, about 120 px east of Yuni (1263, 1089) on the Yuni to Stalker Gate road; `core/region/data/stalker-tune.js`
  places BF-06 on that approach (`zone: 'mid-basin-gate'`, orderliness 0.36). The scope says "Mid Basin / Loom Chasms";
  the Loom's own station is at 1664, 1161. **Default: keep the pin**, a graben side slot at the basin's western mouth.
- Ground (`biomes/stalker-gate/PLAN.md`): graben floors +1,680 to +2,450 m, about 1.1 to 1.2 atm, basalt horsts with
  colonnade walls, the pass gale down the slots. The HQ's slot: a side slot 30 to 80 m wide, 100 to 150 m deep (guess),
  hidden from the road by `KCAMP.outlawCamp`'s rule.
- Hazards: flash floods on slot floors, falls, cold, Stalkers out of the peaks.
- Sub-camps: the Yuni to Stalker Gate road (basalt) and the Jabal desert tracks (gravel, sand).
- Default origin (to confirm): runaways from the Geomancers' retort works at Locus (GH-01, 1267, 1043) and Yuni city's
  lamp-oil and dye shops. `LORE.md` gives an Alchemists' guild to the Iron Republic and Xanadu, not to Yuni.

## 2. The shared base

The HQ is `KCAMP.outlawHQ` (`core/camp/52-camp-outlaw-hq.js`), to the contract in **`core/camp/PLAN-OUTLAW-HQ.md`**
(written on branch `claude/project-thread-z373z2` for the five bandit kits; whichever builds first writes the code).
This kit does not restate it. What it uses:

- `site.form: 'canyon'`: slots on a spine from mouth to head, gate and tribute at the mouth, boss and vault toward the head;
- `hazard: {kind, gap}` on `forge`, `ge_retort`, `ge_kiln`, `ge_magazine`, `ge_sulfur`;
- the required slots (boss, vault, store, cages, fence, forge, beds, mounts, lookouts, gate, tribute);
- `store` goods: water, grain, kerosene, naphtha, sulfur, fireclay;
- fills: `{fill:'room', house, room}` for `boss` and `vault` (rooms of the boss's hold), `{fill:'piece', key}` for the rest;
- prefix `ge_`.

**Siting:** a slot whose gale blows in at the mouth, so beds are upwind of every hazard slot. If none near the pin, the
hazard slots go into a side branch off the head.

## 3. Grid and record

As `YFMOD` (PLAN-FRONTIER.md section 3): 0.6 m plan module, 0.3 m course, clear span 2.4 to 3.6 m (4.2 m in the boss's
hold with a post), slots keyed by cell (`<cell>.<edge>.<n>`, `<cell>.roof`, `<cell>.top.<n>`, `ann.<n>`, `yard.<edge>.<n>`,
`dress.<n>`). Wealth keys `poor` / `middle` / `rich` read as raider, lieutenant or apprentice, boss. Occupants: `raider`,
`apprentice`, `lieutenant`, `boss`, `fence`. Style axes: `ground` (graben, desert), `wear` (sound, sooted, failing:
failing on a shattered HQ), `stage` (from the HQ record).

| Frame | Cells | Wealth | Reads as |
|---|---|---|---|
| `ledge` | 1-4 on a wall ledge, back cell rock-cut | poor, middle | the slot's bedrooms, by ladder or hoist |
| `cave` | 1-2 rock-cut rooms, built front | poor, middle | a dugout in basalt |
| `bunkrow` | 3-5 under one sod or tin roof | poor | barracks |
| `claim` | 1 pole cell under felt or hide (`YFMOD`'s) | poor | recruits, sub-camps |
| `towerhouse` | 2-3 storeys against the wall, 1-3 low cells | rich | Cracked Davo's hold |
| `works` | 2-4 open-sided cells over furnace benches | works | the retort row's sheds |

| Slot | Parts (`YFMOD`'s unless new) |
|---|---|
| wall body | `rubble`, `rammed`, `banco`, `plank`, `felt`; new `cut` |
| door | `plank`, `felt`, `hide`, `slab`, `barred`, `salvage`; new `ironStrap` |
| window | `slit`, `shuttered`, `gut`; new `smoked` (cast smoked retort glass, middle and rich) |
| roof | `sod`, `mud`, `felt`; new `tin` |
| roof top | `chimney`, `potChimney`, `ladder`; new `flue`, `signal`, `smokePots` |
| annex | `leanTo`, `cistern`; new `potRack`, `jarStack` |
| yard | `drystone`, `abatis`, `gate`; new `shardWall` (glass-shard coping) |
| dress | `dungStack`, `patch`; new `cullet`, `trencadis` (retort glass, middle and rich), `sootBand`, `sulfurStain`, `warnMark` |

**Fixed pieces (7):** gate wall with fire-pot gallery (`gate`); fence's booth (`fence`); loot vault (`vault`); cages
(`cages`: rail-iron cages and a grated pit, lit from behind); retort row (`ge_retort`); kiln yard (`ge_kiln`); naphtha
magazine with the sulfur shed (`ge_magazine`, `ge_sulfur`). The tribute is a cairn by the road (`ge_tribute`).
Catalog furniture to reuse: `geo_works_fractional_test_still`, `geo_works_naphtha_drum_cradle`, `zeijani_retort_bench`,
`ard_apothecary_bronze_alembic_bench`, `pa_prisoner_cage`, `pa_stocks`.

## 4. Materials

Library sets only (checked present 2026-12-14): `rock.basalt.vesicular`, `stone.corbel.slab`, `stone.flag.basalt`,
`earth.rammed`, `earth.banco`, `roof.turf`, `cloth.felt.boiled`, `cloth.hide.canopy`, `brick.dark`, `brick.buff`,
`ceramic.terracotta.sooty`, `earth.clay.raw`, `glass.bottle`, `glass.bottle.wall`, `glass.frosted`, `metal.rail.rusted`,
`metal.corrugated.rusty`, `metal.scrap`, `metal.copper.weathered.streaked`, `wall.limewash.scorched`, `metal.scorched`,
`ground.sulfur.crust`, `ground.tar.seep`, `cloth.oilskin.tarred_seams`, `wood.tarred`. The four frontier families stay on
the frontier page until the all-builds rebuild (TODO.md), so GEMOD draws on that page (`tools/build.py kits/yuni --frontier`).

New goods for the cargo rule (`godot/krator/CARGO.md`): `naphtha` (about 700 kg/m3, 20 L jars) and `kerosene` (about
800 kg/m3) in `item_catalog.gd`; `sulfur` (1,100) and `fireclay` (1,200) exist.

## 5. Rules (plain functions, `validate`; each a `T.neg` with a fault and a fix)

- no black void: every door, window and vent slot holds a door, shutter, gut pane, smoked pane or grate (owner, 2026-12-10);
- every hazard slot downwind of every bed and at least 40 m from it (guess);
- the magazine in its own cave, slab door and blast baffle, at least 25 m from any furnace (guess);
- no bed, vault or magazine floor below 3 m over the slot floor (guess);
- the gate wall the only ground entry; a ladder or cord climb at the head the back way;
- cages in view of the yard and the boss's hold;
- no span over 3.6 m (4.2 m in the boss's hold, with a post);
- stolen parts: at most one a house, about one house in three (guess);
- caps: poor 3,000, middle 7,000, rich 14,000, fixed pieces 20,000 triangles (guess; measured in G2);
- every store holds only what its drawn containers hold (`min(cap_kg, cap_m3 x density)`), drawn with
  `KratorItemCatalog.instantiate_cargo`.

## 6. Interiors

`GEMOD.interior(H)`: a `kits/interiors` item per house, culture `glass-eaters`, one body per cell inset by its wall, a door
at every door slot, every planned door cut and counted in `KDOORCUT`. Rooms: bunk room, hearth cell, apprentice's bench
room, lieutenant's room, boss's hall and bedroom, guard room, vault, magazine. Furniture set
`kits/interiors/sets/glass-eaters.js`. As built: an adapter in `tools/asbuilt/adapters/`, `kits/yuni/asbuilt/REVIEW.md`,
`ASBUILT_NIGHTLY`, counts in `tools/asbuilt/budgets.json`.

## 7. Sub-camps

`core/camp/outlaws/53-camp-glass-eaters.js` (opt-in subfolder, as `core/camp/fellgang`): `KCAMP.CULTURES.glass_eaters`,
`band: [12, 30]`, keys `ge_tent_chief` (chief), `ge_tent` and `ge_leanto` (sleep), `ge_cache` (council: the fire-pot cache),
`ge_still_cart` (trade: a portable retort), `ge_mount_line` (pen), `ge_tribute`. Two dresses: graben (basalt, turf) and
desert (felt, hide, tarps; the cache dug into gravel). Pending boxes until G4 draws them.

## 8. Files

| File (new) | What | Tag |
|---|---|---|
| `kits/yuni/src/59i-yu-glasseater-record.js` | `GEMOD`: parts, menus, frames, style, fill, rules, interior item | `[G data]` |
| `kits/yuni/src/59j-yu-glasseater-parts.js` | the new parts; reuses `59g` and `59n` parts | draw |
| `kits/yuni/src/59k-yu-glasseater-houses.js` | the drawer, per-cell shell, the seven fixed pieces, defs `yu_ge_<wealth>` and `yu_ge_<piece>` | draw |
| `kits/yuni/tests/test-glasseater*.js` | record, headless draw, interiors | test |
| `core/camp/outlaws/53-camp-glass-eaters.js` | sub-camp row, HQ kit slots | `[G data]` |

Opt-in through `yunikit.FRONTIER` as `59f`-`59h`, never `yunikit.FILES`.

## 9. Steps

| Step | What | Done when |
|---|---|---|
| G0 (shared) | `core/camp/52-camp-outlaw-hq.js` and `test-camp-outlaw-hq.js` to `PLAN-OUTLAW-HQ.md`; skipped if a sibling kit lands it first | its test passes |
| G1 | `59i` record and `tests/test-glasseater.js` | every rule over 10,000 seeds a wealth, each `T.neg` caught |
| G2 | `59j`, `59k`; a `glass-eaters` row on the frontier page; the fixed pieces | 24 seeds a wealth draw under the caps; no void openings |
| G3 | interiors, furniture set, as-built adapter | every door cut, every room reached, counts gated |
| G4 | `core/camp/outlaws/53`; an HQ laid by `KCAMP.outlawHQ` in a slot; the two densities; BF-06's template names the row | an HQ and two sub-camps draw from records; `verify.py --assert` on a GPU lane |
| G5 | Godot: a `tools/modhouse/captured.json` row and pack | draws natively; `kmod_kits_test` passes |

## 10. Open questions (defaults stand unless the owner changes them)

The pin (keep); the origin (Locus and Yuni lamp-oil runaways); the name story (sworn in by chewing retort glass); smoked
panes on lieutenants and the boss (yes, they make the glass); retort-glass trencadis (yes); mounts (stolen pack beasts, no
riders); where it draws (the frontier page); writing the shared base here if first (yes); the guessed numbers (use them).
