# Qiblai modular houses: the plan (2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is `core/modhouse` (`KMODHOUSE.create(spec)`, its README), lifted from Xanadu's `extra/88p` before any second kit starts. Qiblai's record is a spec on it: the kit writes its parts, menus, frame, style, slots, rules and interior, and takes `house`, `validate`, `edit`, `signature` and the fit hook from the engine. Where this plan says otherwise (an engine split inside `kits/xanadu/extra`, `XMOD_ENGINE`, `core/facade`, a lift later, or copying the API rather than the code), read `core/modhouse`. (b) **Mix:** modular houses fill ordinary streets; the kit's fixed houses stay as landmarks and variety. The canon questions stay open: the owner answers them for this kit when it starts.

The Xanadu kit has just been given modular houses (`kits/xanadu/PLAN-MODULAR-HOUSES.md`; M0-M3 and M1b built in
`kits/xanadu/extra/88p-88r`). This plan scopes the same work for the Qiblai kit: houses at poor, middle and rich wealth, built from a
small set of socketed parts (doors, windows, bay windows, balcony doors, rooflines, awnings, ornaments, roof tops). Each house
takes its interior from its own record, has a key unique to it, and is checked by node tests. Nothing here is built yet; the steps
are in section 6.

## 1. What exists now

**Houses** (`src/89q1-qb-houses.js`, 11 KB, seeds 33101-33143). All five are fixed builders with three variants each (`o.v`):

| Def | Wealth | Builder | Frame | Notes |
|---|---|---|---|---|
| `qb_row_poor` | poor | `buildQbRowPoor` | 7.2 x 10, 2-3 storeys (2.8/2.6/2.5), rubble footing 0.45 | shuttered or glazed windows, door with no valance, fodder and firewood on the parapet, a flag mast, V1 a roof hut, a dark `vDarkB` hatch |
| `qb_row_mid` | middle | `buildQbRowMid` | 9 x 12, 3-4 storeys (3.2/3.0/2.9/2.8), ashlar plinth 0.5 | valances on every storey, V1 a Tibetan shop window with a counter, a set-back roof room, a planter |
| `qb_corner_house` | middle | `buildQbCorner` | 12 x 12, 3 storeys | two shop windows meeting at the corner, `vnAwning`, two street faces (front and +x) |
| `qb_row_rich` | rich | `buildQbRowRich` | 13 x 12.5 at z -1.75, 3-4 storeys, ashlar plinth 0.9 | `xnPortico`, a red double-width door, `xnFlight`, a `xnJharokha` on the piano nobile, two set-back roof rooms (family room, prayer room), electric lamps |
| `qb_court_house` | rich | `buildQbCourt` | 26 x 24, four ranges round a court | gate portico, hall range with a jharokha over the court, a fountain, a tree, an incense burner |

Row types take `o.ends` (`qnEnds`): a side that is not named is a party wall, finished but blank (`settlements/iziz/VASSAL-KITS.md`,
"Party walls"). The mixed street (`src/89q9-qb-street.js`) puts them in runs between Xanadu houses; `verify.py --assert` fails two
neighbours that overlap by more than 0.3 m (`QB_streetAudit`).

**Helpers** (`src/89q0-qb-helpers.js`, prefix `qn`):
- massing: `qnCube` and `qnStack`, with a light batter from `qnBatK` (the top is 98 %, or 96 % on a tall block; items `qCube*98`, `xBat*96`, `qCubeA*`);
- `qnPlinth` (ashlar with a cap), `qnEnds`;
- `qnWins`: the strict window grid, its columns set by the top storey so they run plumb;
- roofs and doors: `qnRoof` (parapet, flag corner, band, frieze), `qnTerraces` (set-back cubes, each with its parapet), `qnDoor` (a `vnDoor` in lacquered `qLacqB`, splayed black members, a lintel on corbels, a pleated valance);
- flags and paving: `qnFlags`, `qnPave`;
- colour: `qnRingC` / `QRING` (the ring's colours: houses are `lay`, white wash with blue, red, turquoise or green trim) and `QSTONE`.

The shop front is `qnShopFront` (`src/89q2-qb-trades.js`): a `vDarkB` bay, lacquered posts and a counter.

From the Xanadu kit the houses take:
- openings: `xnTibWin` (the black trapezoid window: `glass`, `lit`, `shut`, valance), `xnJharokha`, `xnPortico`;
- the roof and stair: `xnFlatRoof`, `xnFodder`, `xnFlight`;
- `xnCorbels`, `xnPennants`, `vnAwning`, `vnPlanter`, `vnLamp`, the `x*` and `v*` items, `XPAL`, and `xLit()`.

**Interiors today:**
- **Hand-written items:** `kits/interiors/sets/qiblai.js` (set `qiblai`, 28.6 KB) has one item per house variant (`qb_row_poor`,
  `#1`, `#2` ... `qb_court_house`), with fixed rectangles, doors and programmes. The steep stair is `STEEP`. The Qiblai room kinds
  `qb_dukhang` and `qb_hospital` (`kits/interiors/src/30-programs.js`) are monastic.
- **Shells in the city:** in the city page, `src/89q5s-qb-shells.js` matches interiors to shells. `QB_SHELLREC` records every
  `qnStack`, `xnStack` and `xnWall`, `qnShellOf` picks the biggest, and `qnIxType` plans it. `settlements/qiblai/targets/city/90u-qc-lot-interiors.js`
  then shares one type among the lots with the same `key|shell sig|door`.
- **The problem:** this is the shell matching the Xanadu work moved away from. Two modular seeds with the same shell and door
  would get one plan.

**Textures used:**
- the Xanadu pack: wash, earth, rubble, timber, cloth, the valance and twig patterns;
- the kit's own (`materials.json`): `qAshlar` (`stone.sandstone.ashlar`), the ground sets, and for the rooms `qGilt`, `qLacq`, `qMarble`, `qPlank`, `qRug`.

## 2. What is reused

**From the Xanadu modular code:**

| Piece | Where | Reuse |
|---|---|---|
| order-free draws `u`, `pickW`, `rng`, `irng` (`KRAND.child(seed, name)`) | `extra/88p` | as is |
| `house`, `validate`, `edit`, `clone`, `signature`, the slot ids `<face>.<storey>.<bay>`, `F.roof`, `F.awn.<b>`, `top.<n>` | `extra/88p` | as is |
| generic rules: known part, part in its slot, wealth, bay width, one front door, nothing beside a bay, span covers, no awning under a bay, a walked roof keeps its parapet, light on the rich only, on its lot, under its cap | `extra/88p` `RULES` | as is |
| `storeysOf`, `bayX`, the interior assembly (INSET bodies, `levels[i].poly` for a smaller upper storey that keeps the back wall, door at its bay, `balconies`, `roofStair`, key `<def>@<seed>`) | `extra/88p` `interior` | as is, given Qiblai's batter and programme |
| the hollow drawing: `vnBody` per storey (`k` = 1 - batter), `vnFaceOf` cuts, `vnHollowFlush`, `vnIxStructure(C, H.interior)` | `extra/88r`, `kits/iziz-vernacular/src/69e-vern-hollow.js` | as is |
| `xmodAt`, `xmodCut`, `xmodFlight`, `xmodAwnPoles`; the parts `cloth` and `mat` (awnings), `balcony`, `rabsel` (with `xyRabsel` from `extra/88m`) | `extra/88q` | as is, called from Qiblai's parts |
| the furnishing pass from `G.userData.xmod.interior` | `settlements/xanadu/src/89y-xa-interiors.js` | as is, if Qiblai's drawer sets the same field |
| the tests (`tests/test-modular.js`, `-draw.js`, `-interiors.js`): rules over 10 000 seeds, JSON round trip, one-slot edits, the distinct count, the `T.neg` faults, the draw bounds and caps, plans, doors on the outline, reach, `auditResidence` | `kits/xanadu/tests` | copied as Qiblai's three tests, with Qiblai's negatives |

**From the kit:**
- the `qn*` helpers above; `qnWins`'s column rule becomes a record rule.
- **Parts to adapt:**
  - the roof room and prayer room from `buildQbRowMid` and `buildQbRowRich` become a terrace step in the frame;
  - the Tibetan shop window and its counter become a `shopWin` part;
  - `qnShopFront` becomes a `shop` part, drawn hollow;
  - the roof's fodder and firewood become a `fodder` roofline;
  - the flag mast and the incense burner (`xDrumS` + `xBulbG` from `buildQbCourt`) become tops.
- **Unchanged:** `QB.def` and `QTAG`, the seed block (houses 33100-33299; **33200-33299 is free** for the modular drawer), and the
  mixed street audit.

**Recommendation: share one engine, do not copy it.** All of `88p`'s machinery is culture-free except its tables:
- `PARTS`, `WEALTH`, `CAP`, `FRAME_TRIS`;
- `frameOf` and `styleOf`;
- `batK` (Xanadu's 96-80 % against Qiblai's 98/96 %);
- `WALL_T`, `DOOR_W`, `programOf`;
- the key prefix and set name.

Copying 27 KB would mean two copies of the rules and of the lessons in them (the shop keeps the home above, the upper storey keeps
a common wall, the unique key) to keep in step. Qiblai is always built on Xanadu's page (`settlements/xanadu/build.py --kit`), so
the engine costs it nothing to read in place. So:
- **Q-M0 splits `88p`** into `kits/xanadu/extra/88o-xa-mod-engine.js`, which is `XMOD_ENGINE(spec)` returning the API above.
- **Xanadu's spec stays in `88p`**, as `const XMOD=XMOD_ENGINE({...})`.
- **The proof is the records:** Xanadu's records must not move. A digest of `JSON.stringify(XMOD.house(...))` over 10 000 seeds per
  wealth is taken before the split and checked after it. `xanadu-modular.html` changes bytes on purpose (rewrite its baseline only).
- **`core/facade` comes later.** Xanadu's plan (section 9) says the record and rules move to `core/facade` when a second kit wants
  facades. Qiblai is that kit, but it is on the same page, so a factory in `kits/xanadu/extra` is enough now. The move to core is a
  rename for the owner to decide (question 6).

## 3. The new pieces

**Files** (all after `89q5s` and before `89q9-qb-street.js` and `targets/kit/89z-rows.js`, so the street can place them and the
sheet lays out their rows at load):
- `src/89q6a-qb-mod-record.js` (`[G data]`): `QMOD=XMOD_ENGINE(QSPEC)`;
- `src/89q6b-qb-mod-parts.js`: `QMOD_DRAW`;
- `src/89q6c-qb-mod-houses.js`: the drawer and the three defs;
- `kit.json` `files` adds `kits/xanadu/extra` `88o` (and `88m`, `88q` for the shared parts).

**Frames:**

| Frame | What | Wealth |
|---|---|---|
| `row` | a stack on party walls; the record takes `ends` (`'l'`, `'r'`, `''`, or both) as an input, not a seeded pick; only the faces that are ends get slots | all |
| `corner` | `row` with the +x side a second street face (slots `E.<s>.<b>`, a shop on the corner bay of each face) | middle, rich |
| `court` | four ranges round a court (later, as Xanadu's: the fixed `qb_court_house` stands meanwhile) | rich |

**Every frame:**
- **storeys:** poor 2-3, middle 3-4, rich 3-4, at the heights of the fixed houses;
- **sizes:** the lot and the footprint classes are the fixed houses' (poor 7.2 x 10, middle 9 x 12, corner 12 x 12, rich 13 x 12.5 on a 13 x 16 lot);
- **plinth:** rubble 0.45 for the poor; ashlar 0.5-0.9 otherwise;
- **terrace steps:** 0-2 set-back roof rooms (`steps`), each flush with the back wall.

**The parts** (about 26; most wrap an existing helper):

| Slot | Part | Wealth | Wraps / notes |
|---|---|---|---|
| window | `tib` (glazed trapezoid, valance on the ground storey) | all | `xnTibWin` `glass`/`lit` |
| window | `tibVal` (valance on every storey) | middle, rich | `xnTibWin` with a valance |
| window | `tibShut` | poor, middle | `xnTibWin` `shut` |
| window | `slit` (a store's slit) | poor | new, small: a `xnTibWin` 0.25 x 0.6 |
| window | `blank` (the store storey: Tibetan ground floors are stores) | all | none; ground only |
| window | `covered` | all | under a span (engine) |
| bay | `jharokha` | rich | `xnJharokha`, upper storey 1, the door's bay, hollow as in `88q` |
| bay | `rabsel` (the timber gallery over two bays) | middle, rich | `xyRabsel` (`extra/88m`); canon question 1 |
| upper door | `balcony` (a cantilevered timber balcony, rail 1.0 m) | middle, rich | `88q`'s balcony; canon question 1 |
| ground door | `door` (valance), `doorPlain` (none) | all / poor | `qnDoor` |
| ground door | `double` (red frame, dark leaf, 1.5-2.4 m) | rich | `qnDoor` |
| ground door | `portico` | rich | `xnPortico` + `qnDoor` + `xnFlight` (from `buildQbRowRich`) |
| ground door | `shopWin` (the Tibetan shop window and counter, door beside it) | poor, middle | from `buildQbRowMid` V1 |
| ground door | `shop` (open shop front into a `shop` room) | poor, middle | `qnShopFront`, its `vDarkB` bay replaced by a wall cut when hollow |
| roofline | `parapet`, `flagCorner` | all / middle, rich | `qnRoof` (`corner:'flag'`) |
| roofline | `fodder` (fodder and firewood on the front parapet) | poor | `xnFodder` + the `vWood` stack |
| step | `hut`, `room` (one step), `room2` (a room and a prayer room over it) | poor / middle / rich | `qnTerraces` with `qnDoor` onto the terrace; windows by `qnWins` |
| top | `mast` (a pole with wind-horse flags), `flags` (strings to the corners) | all | `vPst` + `qnFlags` |
| top | `burner` (an incense burner on the roof) | middle, rich | `xDrumS` + `xBulbG` |
| top | `planter`, `woodpile` | middle / poor | `vnPlanter`, the `vWood` stack |
| top | `hatch` | poor | when hollow a real roof stair (a hut or a ladder in the item), never the `vDarkB` void |
| awning | `cloth`, `mat` | all / poor | `vnAwning`; `88q`'s `cloth`, `mat` |
| ornament | string course (black or none), valance colour, trim colour, plinth kind, lamps | style | `qnStack` `lineC`, `XPAL`, `QRING.lay`, `vnLamp` with `xLit()` (rich) |

**Style axes:**
- frame (`row` or `corner`, plus `ends` given);
- storeys and steps;
- the window size (pitch 2.2-2.5 m, the window 0.6-0.95 by 0.8-1.3 m by wealth);
- the window family (one for the house);
- the valance rule (`none`, `ground`, `all`) and the valance colour (white, saffron, red);
- the trim (`QRING.lay.trim`);
- the plinth;
- the string course;
- the door type and the shop;
- the roofline, the tops, the awnings;
- lit (rich).

**Qiblai rules** (added to the engine's, as plain functions):
- **plumb columns:** one bay count a face for every storey (`qnWins`'s grid), so every column runs from the ground to the roof;
- **one window family a house**, not a storey: `tib`, `tibVal` or `tibShut`; `slit` and `blank` are allowed only on the ground storey;
- **no openings on a party face**, and no projection within 0.4 m of a party line: the street audit's 0.3 m with a margin;
- **the house vocabulary only** (PLAN.md section 4): no cumba, iwan, jali, dome or gilt crown on a house; the jharokha on the rich
  only (the Xanadu parts that break this are absent from `QSPEC.PARTS`, and a test checks it);
- **a step shares the back wall:** a roof room is flush with the back wall of the storey under it, so the stair from below lands in
  it (the roof court's lesson), and its door faces the terrace;
- **every roof is reached:** a walked roof has a parapet of at least 0.9 m and a stair (through a step or a hut), never a dark hatch;
- **an honest footprint:** the def's `fw` and `fd` hold everything drawn, including the portico and the flight. The draw test
  measures this, so the mixed street never meets the `xa_rich_c` problem (`KNOWN_ISSUES.md`).

## 4. The record shape

```js
QMOD.house({wealth:'middle', seed:883201, ends:'l', world:0, id:'qb-lot-412'}) ->
{id:'qb-lot-412', world:0, wealth:'middle', seed:883201, ends:{l:true,r:false},
 lot:{w:9,d:12}, frame:{kind:'row', W:9, D:12, cx:0, cz:0, plinth:.5, plinthKind:'ashlar', bays:3, bayW:2.9,
   storeys:3, hs:[3.2,3.0,2.9], steps:[{w:4.95,d:4.8,h:2.5,back:true}], party:['R']},
 style:{family:'tibVal', valance:'all', valC:'saffron', trim:'turquoise', course:'black', door:'door', doorBay:0, lit:false},
 slots:{'F.0.0':'door','F.0.1':'tib','F.0.2':'tib','F.1.0':'tibVal','F.1.1':'balcony','F.1.2':'tibVal','F.2.0':'tibVal',
   'F.2.1':'tibVal','F.2.2':'tibVal','L.1.0':'tibVal', ... ,'F.roof':'flagCorner','step.0':'room','top.0':'mast','F.awn.0':'none'},
 need:{w:9,front:.6}, tris:7400, interior:{key:'qb_mod_middle@883201', set:'qiblai-mod', ...}}
```

The defs are `qb_mod_poor`, `qb_mod_middle` and `qb_mod_rich` on `QB.def`. Each takes:
- `o.seed`, or else `o.v` mapped to a seed by `KRAND.hash(33201, wealthIndex, v)`;
- `o.ends`, `o.id`, `o.world`;
- `o.house`, an edited record.

Every placed part is registered in core/tags before it is drawn. The record rides on `G.userData.xmod`, the same field as Xanadu's,
so the furnishing pass and an exporter read both kits alike.

## 5. Interiors

- **Bodies:** `row` and `corner` are one INSET body on the stack's top plan, using Qiblai's batter (`qnBatK`, so the record's
  storeys match the drawn ones). Each terrace step is a `levels[i].poly` flush with the back wall, as Xanadu's roof court is, so the
  planner's stair from the storey below fits. `court` (later) has four bodies, like the hand-written `qb_court_house` item.
- **Drawing:** with `VERN.interiors` on, the drawer draws each storey through `vnBody` (the flat items `xWashB`, `xRubB`, `qAshB`,
  with `k` = 1 - batter). The parts cut the walls (`xmodCut`), and `vnIxStructure(C, H.interior)` plans the record's rooms inside.
  The hollow drawer never calls `qnStack`, so `QB_SHELLREC` never lists a modular house.
- **The city:** `90u` must take a modular lot's own `G.userData.xmod.interior` (its key is `qb_mod_<wealth>@<seed>`), never
  `qnShellOf`. Its type key `key|shell|door` would give two seeds one plan: the `VHOLLOW.plans` bug again.
- **Doors:**
  - the street door stands at its bay `F.0.<b>` on the front edge;
  - a `shop` opens into a `shop`, and a `shopWin` house has its door beside the window;
  - a corner shop also gets a side door on `E`;
  - a `balcony` and a roof-room door are `to:'balcony'` or `to:'terrace'` records for M4;
  - a door leaf is drawn open in timber (`vnDoor`), and no opening is a dark plate.
- **The programme by wealth** (seeded `KRAND.hash(world, seed)`, `'ix.*'`):

| Wealth | Ground | Middle storeys | Top storey / step |
|---|---|---|---|
| poor | `living`+`kitchen`, or `store`+`cottage`; a shop house: `shop`+`store`, and the home above (a poor shop house is never one storey) | `bedroom`(+`store`) | hut: `store` |
| middle | `living`+`kitchen`; a shop: `shop`+`kitchen`, with `cottage`/`living` above | `bedroom`,`bedroom` / `study` | room: `shrine` |
| rich | `hall`+`kitchen`+`store` | `living` or `audience`, `bedroom`, `study` | room: `bedroom`; prayer room: `shrine` |

- **Room kinds:** no new kind is needed. The house shrine (`shrine`, with an altar and a hand prayer wheel) is the Qiblai touch
  (canon question 3). `qb_dukhang` and `qb_hospital` stay monastic.
- **Furniture and cargo:** the culture chain is the set's (`qiblai`, then `xanadu`, `order`, `eastabyss`, `generic`). Stores hold
  only what their drawn containers hold (`godot/krator/CARGO.md`). If the sim ever reads the roof's fodder and firewood as stock,
  they get densities and a declared capacity (`cargo_amounts.json`).
- **Residence:** every house passes `IX.sets.auditResidence` (a bed, food and an item container per unit), and every room is
  reached.
- **Item records:** `kits/interiors/sets/qiblai.js` gains no items; they come from the records.

## 6. Steps

| Step | What | Done when |
|---|---|---|
| Q-M0 | Split `88p` into `88o` `XMOD_ENGINE` and Xanadu's spec. Write `89q6a` `QSPEC` (parts, menus, frames with `ends` and `steps`, `qnBatK`, caps poor 5k, middle 12k, rich 30k for the hollow build) and the Qiblai rules. Write `kits/qiblai/tests/test-modular.js`. | Xanadu's record digest is unchanged and its three tests pass; Qiblai's rules hold over 10 000 seeds a wealth for each `ends`; the negatives (a jharokha on a middle house, a window on a party face, a roof room off the back wall, two window families) each fail then pass; the distinct count is reported |
| Q-M1 | `89q6b` parts wrapping the helpers, `89q6c` drawer, the `row` frame, `qb_mod_middle`, a "Modular houses" family on the sheet. `tests/test-modular-draw.js` seals XAK (`kit_bundle.bundle(scrap=True)`) with the Qiblai helpers and the `89q6*` files (the seed of Q7's `kit_bundle.py`). | 120 seeds a wealth draw headless with no throw, inside `fw` x `fd`, under the cap |
| Q-M1b | The interiors: `QMOD.interior` (key `qb_mod_<wealth>@<seed>`, set `qiblai-mod`), hollow through `vnBody`, the shop with the home above, steps flush with the back wall, `tests/test-modular-interiors.js`, `90u` taking the record's item. | over 2000 seeds a wealth: plans clean, every street door on the outline into a ground room, every room reached, every house a residence |
| Q-M2 | The rest of the parts: `shop` hollow, `balcony`, `rabsel` (if allowed), `hut`, `room2`, `burner`, `mast`, awnings, lamps. | each part in at least one house of the row |
| Q-M3 | The `corner` frame, `qb_mod_poor` and `qb_mod_rich`, three sheet rows; modular runs on the mixed street (`89q9`). | `KRATOR_GL=gpu verify.py dist/qiblai.html --assert` (with `?interiors=1`) passes, the street audit included; the owner looks at the shots |
| Q-M4 | Walk floors: terraces and balconies as walk floors (every Qiblai roof is lived on), the roof room's stair in the item; core/city infill passes the lot id as the seed and the run's `ends`. | a city lot in `settlements/qiblai` draws a modular house you can walk into |
| Q-M5 | Godot: Xanadu's M5 reader (`KBuild`) with Qiblai's part tables. | the same record draws the same house in Godot |

## 7. Textures owed

**None for M0-M4.** Every part draws in sets already bound:
- the Xanadu pack: wash, earth, rubble, timber, the `qLacqB` lacquer, cloth (`cloth.canvas.striped`), `patterns/common/valance-scallop`;
- thatch for the reed mat;
- Qiblai's own sets: `qAshlar`, and for the rooms `qPlank`, `qLacq`, `qRug`.

**Delivered but not wired:**
- **The gold and copper sets.** `kits/qiblai/KNOWN_ISSUES.md` still lists the beaten-gold sheet and the mantra copper as owed.
  Both are in the library (`metal.gold.sheet.beaten`, `metal.copper.mantra`; `PROMPTS-archived.md` section 58), unwired in
  `materials.json`. Houses carry no gilt, so they are not this plan's work. That entry should be corrected when the kit is next
  touched.
- **The house shrine's walls.** `wall.mural.temple` and `cloth.rug.temple` (delivered 2026-11-16, `core/materials/PLAN.md`) would
  suit the shrine's walls. Wiring them is a `materials.json` entry.

Nothing goes to `PROMPTS-NEEDED.md`.

## 8. Rough size

| Piece | KB |
|---|---|
| `88o` engine | about 15, moved out of `88p` (no net growth to Xanadu) |
| `89q6a` spec and rules | 12 |
| `89q6b` parts | 10 |
| `89q6c` drawer and defs | 9 |
| three tests | 16 |
| `90u` change | 1 |
| sheet row | under 1 |
| **total** | about 50 new KB in the repo; `dist/qiblai.html` grows by about 45 KB |

**Sessions:**
- Q-M0: 1 (the split and its proof is the careful part);
- Q-M1 + M1b: 1-2;
- Q-M2 + M3: 1;
- Q-M4: 1;
- Q-M5 is shared with Xanadu's.

That is about 4-5 sessions in all. The page rebuild and the GPU verify wait for the coordinator's rebuild slot, as Xanadu's did.

**Status (2026-12-05, branch `gemini/modhouse-qiblai`).** Owner's canon answers recorded below; Q-M0 through Q-M4 built in source and passing headless:
- `src/89q6a-qb-mod-record.js` (`QMOD`, `[G data]` on `KMODHOUSE.create`), `src/89q6b-qb-mod-parts.js` (`QMOD_DRAW`), `src/89q6c-qb-mod-houses.js` (`qb_mod_poor`, `qb_mod_middle`, `qb_mod_rich`).
- `src/89q9-qb-street.js` mixes modular and fixed houses on the mixed streets; `settlements/qiblai/targets/city/` (`89zq`, `90r`, `90u`) mixes modular houses into lay & clergy blocks (wearing `o.sp` spoke colours), shares party-wall runs, plans each modular lot from `G.userData.xmod.interior` (keyed `qb_mod_<wealth>@<seed>`), and registers roof terrace decks in `KWALK`.
- `tests/test-modular.js` (30,000 seeds), `tests/test-modular-draw.js` (360 headless Three.js draws), and `tests/test-modular-interiors.js` (6,000 planned interiors, 0 shut roof steps) all pass. Owed: page rebuild (`kits/qiblai` and `settlements/qiblai`) and GPU verify on coordinator's go; Q-M5 (Godot reader) rides with Xanadu M5.

## 9. Questions for the owner (canon first — answered 2026-12-05)

1. **Balconies and the rabsel on lay houses:** **Flush facade** — no projecting balconies or `rabsel` on lay houses; only the rich house's `jharokha` projects.
2. **Gold on houses:** **Small gold ornament** — rich houses may carry small gilt finials (`giltFinial`) or corner victory banners (`victoryBanner`) on the roof; no holy gilt crowns.
3. **A shrine room in every house:** **Yes** — every middle and rich house has a `shrine` room (in its roof step / prayer room), and every poor house has a shrine niche (`shrineNiche: true`).
4. **The inner ring:** **Modular houses wear the spoke colour** (`o.sp` from `QSPOKE` when placed in a spoke sector, lay white wash otherwise).
5. **Poor ground storeys:** **Some can keep a stable** — poor non-shop houses mix living ground storeys with Tibetan byre/stable and store ground storeys (`blank`/`slit` windows, `stable`/`store` rooms below, `cottage` above).
6. **The engine:** **Decided (`core/modhouse`)** — `KMODHOUSE.create` is shared by all kits.
7. **Replace or mix:** **Mix** — modular houses fill ordinary streets alongside the fixed houses.
8. **One run, one look?** **Share plinth line and storey heights** — fixed per-wealth plinths & storey heights (and optional `o.run`) keep party-wall string courses aligned.
9. **Parapet height:** **Leave fixed houses as-is** — modular walked roofs use 0.9 m parapets; fixed houses stay untouched.
