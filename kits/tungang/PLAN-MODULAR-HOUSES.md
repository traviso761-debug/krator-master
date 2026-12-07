# Fellgang modular houses: the plan (2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is `core/modhouse` (`KMODHOUSE.create(spec)`, its README), lifted from Xanadu's `extra/88p` before any second kit starts. The Fellgangs' record is a spec on it: the kit writes its parts, menus, frame, style, slots, rules and interior, and takes `house`, `validate`, `edit`, `signature` and the fit hook from the engine. Where this plan says otherwise (an engine split inside `kits/xanadu/extra`, `XMOD_ENGINE`, `core/facade`, a lift later, or copying the API rather than the code), read `core/modhouse`. (b) **Mix:** modular houses fill ordinary streets; the kit's fixed houses stay as landmarks and variety. (c) **The `core/engine/91i-interiors.js` line** (an interior the record carries) is in `TODO.md`, "Ride along with the next all-builds rebuild", and goes in with that rebuild, not on its own. The canon questions stay open: the owner answers them for this kit when it starts.

The Xanadu kit got modular houses on 2026-12-05 (`kits/xanadu/PLAN-MODULAR-HOUSES.md`, M0-M3 and M1b built): a frame cut into
slots, a small catalogue of parts, a style chosen first, and the interior made from the same record. This plan scopes the same
treatment for **the Fellgangs' houses**. Nothing is built yet; the steps are in section 6.

**Why this folder.** The Fellgang buildings have no folder of their own: they are the `fg` set of the Tungang kit
(`kits/tungang/src/40-fg-kit.js` to `60-fg-road.js`, host `80-fg-host.js`, sheet `89-rows.js`, `91t-fg-sheet.js`; Wildcat
`44`-`46`, `82-wc-host.js`; Barricade `47`-`48`). `core/camp/fellgang/` is a camp row and `core/hamlet/fellgang/` the village row;
neither draws a house. So the plan sits here, beside `PLAN.md` (whose section 3.3 is the set's design).

## 1. What exists now

**Houses by wealth** (`src/50-fg-dwell.js`; keys and boxes are riftrim's stand-ins', `TG.fg.BOX` in `src/26k-kit.js`, an upper
bound each building fills 65-100 % of):

| Key | Box (m) | Wealth (interiors set) | Families (by seed or the village's character) | Budget |
|---|---|---|---|---|
| `fg-hut` | 6 x 5 x 4.2 | poor | gable, black(house), beehive, croft, cab | 4,200 |
| `fg-house` | 9 x 6 x 4.8 | middle | gable + stack, black, burst(abaer), croft, twin (double pile) | 6,500 |
| `fg-longhouse` | 15 x 6.5 x 5.2 | middle | gable, bow, welsh, black, croft; the byre at the low end | 9,000 |
| `fg-headhouse` | 13 x 8 x 5.8 | rich | porch, burst, twin, bow + beehive, halfhip + outshot | 8,500 |
| `fg-wc-block` | Wildcat row block | middle | a `core/pueblo` room block (stores below, homes above, the hero's on top) | per block |

**The builders** are already half a parts system (`src/42-fg-mass.js`): `fgHouse(B, C, fams, inner, spec)` picks a family,
sizes it inside the box, and calls `fgRange` (plan `rect | round | bow`, roof `gable | halfhip | hip | bow | twin | black | mono`,
doors and windows in its front), then the additions `fgPorch`, `fgCab`, `fgContainer`, `fgOutshot`, `fgBeehive`, `fgLean`,
`fgRopes`, `fgHood` or a gable stack. `src/40-fg-kit.js` has the pieces: `fgWall(s)`, `fgPlinth` (the stepped drystone footing
to the lowest corner), `fgDoor` (a `KDOOR` plate leaf on fir posts via `svLeaf`), `fgPatch`/`fgSpike`/`fgLash` (salvage lashed
on), `fgSign`/`fgText`/`fgMark` (slogans and family marks as geometry), `fgHearth`, `fgFurn*`. Every draw is
`KRAND.hash(def seed, v, salt)` (`fgU`). The furniture is placed by hand per def (`fgFurnishHome`) from the catalog's
`kits/catalog/krator-master-furniture-fellgang.js` (tiers `poor`, `common`, `court` = the bigun's hall).

**The engine** is `core/engine` (`defBuilding`, merged buckets by material key, `36o-open.js` doors and glass), read in place;
the houses are `cut: true` and **already hollow by construction**: `fgRange` draws four real drystone walls, a turf roof with
an underside, and the room inside. What they lack is any partition: the cross wall, box-bed room, byre and store loft of
`README.md`'s table are furniture and props in one volume, not rooms.

**Interiors items.** `kits/interiors/sets/fellgang.js` (Wildcat, Blakhed, "Chimes-Gorge", "Copper-Glacier", Kradz) has one
item per key with **fixed shells** (`fg-longhouse`: `rect(14.6, 6.2)`, two doors at fixed x) and seven room kinds (`fg_hut`,
`fg_pueblo_living`, `fg_bigun_hall`, `fg_cold_smithy`, `fg_ropewalk`, `fg_icehouse`, `fg_waystation`). Those shells do not match
what the massing families draw (a black house is round and 75-86 % of the box's height; a croft is 65-72 % of its width): the
"matched to fixed shells" problem the Xanadu M1b avoided. **The Tungang kit does not opt into `core/engine`'s interiors**
(`91i-interiors.js`; only Eternian does); Blakhed furnishes its Fellgang buildings through `TG.fg.draw`'s own furniture on
Xanadu's page (`settlements/blakhed/targets/town/90c-bk-build.js`, the `ix-fellgang` check). The pueblos are furnished by
`KPUEBLO.furnish` (`src/45-fg-wc-furn.js`), not `kits/interiors`.

**Textures**: `kits/tungang/materials.json`: `stone` (`rock.old_stone_wall`), `turf` (`roof.turf`), `pole` (`bark.spruce`),
`wood`, `plate` (`metal.ancient.white`), `rust`, `scrap`, `paint`, `tin` (`metal.corrugated.rusty`), `iron`, `rope`, `cord`,
`hide`, `fur`, `horn`, `skull`, `tyre`, `straw`, and nine furniture detail maps.

**Who places them.** riftrim's Fowlers and Ice-cutters stations (`KHAMLET.village`, `TG.fg.draw`); Blakhed (~820 hearths of
`fg-longhouse`, `fg-house`, `fg-hut`, "richer houses near the Market": `settlements/blakhed/PLAN.md`); Wildcat's hamlets; the
bundle (`tungang_bundle.py`, `TG`) also reaches Nulab, Ledge, Lightwall and Xanadu-works.

## 2. What is reused

- **From the Xanadu modular code**: the *shape*, not the code. The API (`house`, `validate`, `edit`, `signature`,
  `interior`, `PARTS`, `WEALTH`, `CAP`, `RULES`), the order-free draws (`u(seed, name, salt)` over `KRAND.child`), the rules as
  plain functions returning what broke, edits as deltas by slot id, the interior item made from the record and keyed
  `<def>@<seed>`, and the three node tests' layout. Xanadu's frame is a **bayed facade on storeys** (faces, bays, batter);
  a Fellgang house is **one or more ranges along a ridge** with gables, end additions and a loft, so `frameOf`, `fill`,
  `storeysOf` and the slot ids do not carry over.
- **A shared record engine?** Only the generic ~60 lines would be shared (the seeded chooser, `pickW`, the rule runner,
  `edit`, `signature`, the interior key). Xanadu's plan (section 9) leaves the move to a core module to the owner "when a
  second kit wants it"; this is that second kit. Proposed: write `FGMOD` with the same API now, and lift the generic helpers
  into a small `core/modhouse` only if the owner says so (question 10), so neither kit waits on a core change.
- **From the kit**: every part wraps a helper that exists (section 3); the box contract (`TG.fg.BOX`, `box-within-contract`),
  the seating (floor at the highest corner, plinth to the lowest), the village character (`stony`, `low`), the states
  (`kept`, `worn`), `fgNote` counts for `verify.py`.
- **From `core/pueblo`**: a Wildcat family house is **a `KPUEBLO.house` plan, not a new record**: `shape: 'line'` with 1-3
  columns (`along`, `deep`, `maxStoreys` from the wealth menu), its rooms, hatches, ladders, reach graph and `KPUEBLO.furnish`
  as they are. `FGMOD` adds only what KPUEBLO leaves to the kit: the facing per storey and face, the vigas, the parapet, the
  T-door frame, the dress. The drawing stays `src/46-fg-wc-draw.js`'s column code. No second pueblo planner.
- **From `kits/interiors`**: the planner and residence audit (`IX.sets.instantiate`, `IX.sets.auditResidence`), the
  existing `fg_*` kinds, and `IX.walk` for the loft ladders.

## 3. New pieces

**Frames** (inside the key's box; the box is the lot, so a village's layout never moves):

| Frame | Wealth | What |
|---|---|---|
| `hut` | poor | one range, one room; plan rect or round (black) |
| `cell` | poor | a hut with a beehive cell or croft outshot at one end (a second room) |
| `house` | middle | one range, a cross wall: hearth room and inner (box-bed) room; a store loft over one end |
| `long` | middle | one long range: byre at the low end, a cross passage (opposed doors), hearth room, inner room |
| `double` | middle, rich | twin ridges (a double pile): front and back rooms |
| `burst` | middle, rich | 2-4 gabled fronts side by side, a passage range behind (`fgBurst`) |
| `porched` | rich | front set back behind a fir-post porch; hearing room, hearth room, inner room, loft |
| `pueblo` | all (Wildcat) | a `KPUEBLO` `line` plan of 1-3 columns, 1-3 storeys over a store storey |

**Slots** (ids stable, in the house frame: x along the front, +z out of the lane face): `F.door`, `B.door` (the cross
passage's back door), `F.win.<n>`, `B.win.<n>`, `<range>.roof`, `<range>.top` (ridge), `G.<end>` (each gable: `E`, `W`),
`A.<end>` (end addition), `A.back`, `F.front` (porch or awning over the door), `D.<n>` (dress), and for `pueblo`
`P.<col>.<storey>.<face>` (facing), `P.viga`, `P.parapet`, `P.tdoor`.

| Slot | Parts (wealth) | Wraps | New |
|---|---|---|---|
| door | hide curtain (poor), rusted plate (poor, middle), white Ancient plate on cable hinges (all), plank (middle), double plate (byre, barn end), opposed pair (`long`) | `fgDoor`, `svLeaf` | the hide curtain as a `KDOOR` cloth leaf (never a dark panel) |
| window | none, sailwort parchment (poor), visor-glass slit (all), plate shutter (middle), salvage panel glass (rich) | `fgRange` wins, `svPane` | the parchment pane (`svPane` frosted, a parchment tint) |
| roof | gable, halfhip, hip, black (roped, stone-weighted), bow, twin, mono (outshots) | `fgRoofF`, `fgTurfRoof`, `fgRopes` | none |
| ridge top | smoke hood, louvre, gable stack, spiked gable, fan-blade ridge sheet, aurochs skull (Wildcat, rich) | `fgHood`, `fgSpike`, `fgPatch` | the fan-blade sheet as a part |
| gable | drystone, painted timber (`burst`), plate-faced, spiked | `fgRange` gables, `fgPatch` | none |
| end addition | outshot, beehive cell, plate lean-to, half-buried container, peat stack (poor) | `fgOutshot`, `fgBeehive`, `fgLean`, `fgContainer` | the peat stack |
| front | none, wreck's cab porch, fir-post turf porch (rich), hide awning on poles, plate hood | `fgCab`, `fgPorch` | hide awning, plate hood |
| dress | slogan plate, family mark plate, rope coil badge, lantern-lobelia can by the door, rusted patches | `fgSign`, `fgMark`, `fgPatch` | the lobelia can (`fg-lantern-post`'s head) |
| pueblo facing | raw drystone, rammed earth, corrugated sheet, rusted plate, white plate, car shell, container panel | `46-fg-wc-draw.js` | facing as a slot per storey and face |
| pueblo viga, parapet, T-door | fir or rail ends; plain, sheet-capped, skull crest; plank, plate, mammoth ivory (rich, hero) | `46-fg-wc-draw.js` | none |

About 45 parts, 8 of them new geometry.

**Style axes per place** (the village's character today is `stony` or `low`; the record takes a `place`):

| Place | Character |
|---|---|
| Fowlers | stony: beehive cells, black houses, steep roofs, spiked gables, rope coils |
| Ice-cutters | low: hips and crofts, sunk walls, ice tallies chalked, sledge-runner patches |
| Blakhed | town: burstabaer fronts painted, trade ends near the Market, more white plate, both peoples' marks |
| Wildcat | pueblo frames only; spikes, trophies, NO SKABS man-high |
| drovers, pass-keepers, coppersmiths (*proposed*) | byre-heavy longhouses and felt; low roped roofs and coursed slate weights; copper patches and verdigris |
| Kradz (*proposed*, question 4) | dug into a bank: front only, way-marks, lamp racks |

**Rules** (plain functions on the record): the byre is at the low end (the record takes the footing's fall as an input);
a loft lies over one end room and **shares that room's gable wall**, so its ladder stands inside that room; a trade end
never takes the only hearth room (**the home stays with the shop**, behind it, Fellgang houses being one storey); one door
family a house; no porch or cab on a poor house; trophies on Wildcat houses only; every window clear of a door by 0.6 m;
the house inside its key's box (65-100 % of w and d, 75-100 % of h); every door reachable from the lane; under its cap.

## 4. Record shape

```js
FGMOD.house({id:'bk:h:0412', world:7, wealth:'middle', place:'blakhed', box:'fg-longhouse', fall:-1, seed})
// -> {id, world, wealth, place, seed, box:{w:15,d:6.5,h:5.2},
//     frame:{kind:'long', w:13.8, d:6.1, H:4.9, wh:2.0, th:.7, plan:'rect', roof:'halfhip', byre:'W',
//            rooms:['byre','passage','hearth','inner'], xwalls:[-3.1,-1.7,2.4], loft:{over:'inner'}},
//     style:{turf:'patchy', door:'plate', win:'slit', paint:null},
//     slots:{'F.door':'plate', 'B.door':'plate', 'F.win.0':'slit', 'R0.roof':'halfhip', 'R0.top':'hood',
//            'G.W':'drystone', 'A.E':'peat', 'F.front':'none', 'D.0':'slogan'},
//     need:{w, d, h}, tris, interior:{key:'fg-mod-middle@<seed>', ...}}
```

The seed is `KRAND.hash(world, record id)` (a `KHAMLET` record or a `core/city` lot), so a house stays the same build after
build; slot draws are `KRAND.child(seed, slot id)`.

## 5. Interiors

- **Bodies**: none planned. The item uses **explicit rooms** (as `fg-wc-kiva` already does): each room's polygon is the inner
  face the drawer draws (inside the drystone, between the record's cross walls; a round black house's room a rounded
  polygon), so nothing is matched and the planner draws no partitions the kit would have to copy. The drawer draws the cross
  walls and the loft floor from `frame.xwalls` and `frame.loft`: hollow by construction, one source.
- **Doors**: the street door at its slot's x on the front wall's inner face; the cross passage's back door opposite;
  a doorway in each cross wall the record names; the byre's own door when the frame has one. Every one a `KDOOR` leaf.
- **Loft**: a room at level 1 over its end room, `h` clamped to what the turf roof leaves (at least 1.6 m at the middle),
  reached by a ladder record inside the room below (`IX.walk` strip); a store loft or a sleeping loft by wealth.
- **Program by wealth**: poor `hut`/`cell`: `fg_hut` (+ `store` in the cell); middle: `fg_hearth`, `fg_inner` (box beds,
  chest), `fg_byre` (`long`), loft `fg_loft`; rich: + `fg_hearing` (the head's bench and table, the rulebook) and a second
  inner room; Blakhed's trade end `fg_trade` (counter, shelves, goods) with the hearth room behind it.
- **New room kinds** in `kits/interiors/sets/fellgang.js`: `fg_hearth`, `fg_inner`, `fg_byre` (alias `stable`), `fg_loft`
  (alias `store`, `bedroom`), `fg_trade` (alias `shop`), `fg_hearing` (alias `hall`, `office`; question 9 on `fg_bigun_hall`).
- **Residence**: `residence: true`, `units: 1` (a pueblo house: its homes); `IX.sets.auditResidence` must find a bed, a food
  container and an item container per unit. The pueblo frame's interiors stay `KPUEBLO.furnish` (its rooms already exist).
- **The key** is `fg-mod-<wealth>@<seed>`, unique per house. **The engine path**: `core/engine/91i-interiors.js`'s
  `svixItem` looks up `<key>#<v>`; it gains one line taking an item the record carries (`rec.ix`), as Xanadu's
  `89y-xa-interiors.js` takes `G.userData.xmod.interior`. That is a `core/engine` change: rebuild every engine kit and run
  `python3 core/engine/fingerprint.py` (every page `same`). The kit sheet then opts in (`kengine.interiors(['fellgang'])` in
  `build.py`).
- **Furniture once**: with the interiors on, the modular drawer places no hand furniture (`fgFurnishHome` stays for the fixed
  keys); with them off it places the record's pieces from its rooms, so a world without `kits/interiors` (the bundle) still
  gets a furnished house.

## 6. Steps

| Step | What | Done when |
|---|---|---|
| F-M0 | `FGMOD` (record, frames, parts metadata, wealth menus, places, rules, edit, signature) in `opt/51m-fg-mod-record.js`, `[G data]`; `tests/test-fg-modular.js` (`tools/ktest.js`) | over 10,000 seeds a wealth and 8 places every rule holds, records are plain data, a one-slot edit changes only that slot, the distinct count is printed; `T.neg`: a porch on a poor hut, a byre up-slope |
| F-M1 | the parts wrapping the helpers (`opt/51n-fg-mod-parts.js`) and the drawer (`opt/51p-fg-mod-houses.js`): frames `hut`, `cell`, `house`, `long`; defs `fg-mod-poor`, `fg-mod-middle`, `fg-mod-rich` (`o.seed`, `o.v` mapped to a seed); a "Modular houses" row of 24 seeds a wealth (`89m-fg-mod-rows.js`); `tests/test-fg-modular-draw.js` headless through the bundle | the row draws headless inside the boxes and caps; every door a `KDOOR` leaf; no dark panel (`SV_OPEN.cards` 0) |
| F-M1b | the interiors: `FGMOD.interior(H)` (explicit rooms, doors, loft, ladder); the drawer's cross walls and loft from it; the new kinds; `91i` takes `rec.ix`; the sheet opts in; `tests/test-fg-modular-interiors.js` (kits/interiors `kit_bundle(['fellgang'])`) | over 2,000 seeds a wealth: plans clean, every street door on its room's outline into a ground room, every room reached, the loft's ladder inside its room, a residence per unit, keys unique; negatives: a door 2 m off, no bed, two houses one key |
| F-M2 | the new parts (hide curtain, parchment pane, fan-blade ridge, peat stack, hide awning, plate hood, lobelia can) and the frames `double`, `burst`, `porched` | each part in at least one house of the rows; three rows; the owner looks at one shot a row |
| F-M3 | the `pueblo` frame on `KPUEBLO.house({shape:'line'})` with the facing, viga, parapet and T-door slots; Wildcat's hamlets may ask for it | `KPUEBLO.check` (reach, no ground doors, ids) clean over 2,000 seeds; furnished by `KPUEBLO.furnish` |
| F-M4 | in worlds: `TG.fg.draw(V, {modular:true})` draws a modular record in a stand-in key's box (wealth from the key, seed from the record id); `tungang_bundle.bundle(mod=True)`; Blakhed's houses, then riftrim's two stations | `box-within-contract`, `plinth-on-slope`, Blakhed's `ix-fellgang` pass with the modular houses on |
| F-M5 | Godot: a fixed menu of seeds as protos with rooms in their meta, later `KBuild` reading the record | the same record draws the same house in Godot |

The files go in `opt/` (as the `tg` set's do) so `dist/tungang.html` and every bundle page stay byte-identical until a build
asks; numbered `51m`-`51p`, **before the rows fragment** (`89-rows.js`) and the sheet (`91t`), the lesson of Xanadu's `88p`-`88r`
rename. Each step: `python3 tools/test_all.py` before a merge; the GPU `verify.py --assert` on the sheet is the building
session's, not this plan's.

## 7. Textures owed

None for F-M0 to F-M3: every part draws with a family `materials.json` already has. To wire, not to source:
- **`patterns/fellgang/daub` is delivered** (`core/materials/patterns/fellgang/daub/`) but not in `materials.json`;
  `KNOWN_ISSUES.md` still calls it owed (two entries, sections 58 and 59 of `PROMPTS-NEEDED.md`, where section 59 is now
  empty). Wire it as a `daub` family for the slogans and family marks, drop the stale entries.
- The parchment pane: `paper.parchment` or `card.fin.membrane`; the hide curtain and awning: `hide` (in the kit) or
  `cloth.hide.canopy`; the peat stack: `ground.peat.black`; pueblo facing: `earth.rammed`, `metal.corrugated`,
  `metal.container`; slate weights (pass-keepers): `wall.slate.coursed`; ivory frames: `bone.ivory`.
- **A possible gap**: a cold-hammered copper sheet for the coppersmiths' patches and roofs. Try `metal.bronze.verdigris`
  (Eternian's copper sheet) first; if it reads as cast bronze, add `metal.copper.hammered` to
  `core/materials/PROMPTS-NEEDED.md` with a paste-ready prompt (the section 59 slot).

## 8. Rough size

Record ~25 KB, parts ~15 KB (mostly wrappers), drawer ~12 KB, pueblo frame ~8 KB, interiors kinds ~3 KB in `sets/fellgang.js`,
three node tests ~20 KB, the `91i` line and the bundle flag. Caps for the hollow build with cross walls and lofts: poor 5,000,
middle 11,000, rich 13,000 triangles, a pueblo house 9,000 (the fixed keys' budgets 4,200-9,000 plus ~15 %). Combinations:
a middle `long` alone is about 3 roofs x 4 doors x 3 window families x 5 end additions x 4 tops x 4 fronts x 5 dress x 4 turfs,
~10^5 before rules; the test measures it. About three sessions to F-M2, one more for F-M3 and F-M4.

**Status (2026-12-05).** Owner's canon answers recorded below; F-M0 to F-M4 built in `opt/` (`opt/51m-fg-mod-record.js`, `opt/51n-fg-mod-parts.js`, `opt/51p-fg-mod-houses.js`), new room kinds (`fg_hearth`, `fg_inner`, `fg_byre`, `fg_loft`, `fg_trade`, `fg_hearing`) added to `kits/interiors/sets/fellgang.js`, and all three node tests (`test-fg-modular.js`, `test-fg-modular-draw.js`, `test-fg-modular-interiors.js`) passing. `core/engine/91i-interiors.js` `rec.ix` line remains parked for the next all-builds rebuild (`TODO.md`).

## 9. Questions for the owner (answered 2026-12-05)

1. **Standing axis:** **Size / standing** (`small`, `common`, `welloff`, `hero`); well-off houses have glass panes (`salvageGlass`), painted gables (`paintedTimber`), and bigger byres.
2. **Wildcat standing:** **Yes `hero`** — horned skull crest (`paraSkull`) and mammoth ivory T-door frames (`tdoorIvory`).
3. **Replace or mix:** **Mix** with the fixed house keys.
4. **The Kradz:** **Only wagons and halts** (out of scope here; excluded from `FGMOD.PLACES`).
5. **Western Fellgangs:** **Approved** — drovers, passkeepers, and coppersmiths (who roof in **copper**, `roof: 'copper'`).
6. **Storeys outside Wildcat:** One storey + loft, except **well-off Blakhed houses may have a full upper storey**.
7. **Blakhed trade end:** **Yes** — trade end in front with hearth/home behind on one floor.
8. **Trophies:** **Only Wildcat and other raiders**, never village houses.
9. **Room rename:** **Yes** — `fg_hearing` for the villages' head room (bands keep `fg_bigun_hall`).
10. **Engine:** Settled (`core/modhouse`).
11. **Chimes-Gorge:** Separate arcology model is out of scope; added **`place: 'chimes'`** with a **scrap-heavier** Fellgang style for its attached settlement.
12. **Literacy / signs (2026-12-05):** Fellgangs are not literate in modern English; modular dress boards draw painted clan/tally marks (`fgMark`) with zero English text.
