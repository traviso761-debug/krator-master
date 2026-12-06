# Lizardmen modular houses: the plan (2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is `core/modhouse` (`KMODHOUSE.create(spec)`, its README), lifted from Xanadu's `extra/88p` before any second kit starts. The Lizardmen's record is a spec on it: the kit writes its parts, menus, frame, style, slots, rules and interior, and takes `house`, `validate`, `edit`, `signature` and the fit hook from the engine. Where this plan says otherwise (an engine split inside `kits/xanadu/extra`, `XMOD_ENGINE`, `core/facade`, a lift later, or copying the API rather than the code), read `core/modhouse`. (b) **Mix:** modular houses fill ordinary streets; the kit's fixed houses stay as landmarks and variety. (c) **The `core/engine/91i-interiors.js` line** (an interior the record carries) is in `TODO.md`, "Ride along with the next all-builds rebuild", and goes in with that rebuild, not on its own. The canon questions stay open: the owner answers them for this kit when it starts.

The Xanadu kit has just been given modular houses (`kits/xanadu/PLAN-MODULAR-HOUSES.md`, M0-M3 and M1b done): a frame cut into
slots, a small catalogue of socketed parts, a style sheet chosen first, interiors made from the record. This plan scopes the
same treatment for the Lizardmen kit. **Nothing is built yet**; the steps are in section 6 (L-M0 to L-M6). The questions in
section 9 need answers before L-M3. The biggest one is the first: the Lizardmen have no rich and no poor.

## 1. What exists now

**Houses.** Five fixed dwellings, one per caste group (`src/50-lz-dwell.js`, seeds 7001-7005), plus the capital's stone forms
(`src/62-lk-capital.js`, `src/64-lk-variety.js`):

| Def | Caste (body height) | Form | `tags.wealth` | Holds |
|---|---|---|---|---|
| `lz-warren` | 1 Tenders (1.22 m) | seven earth domes in a whorl, each 1.25x the last, turned 105 degrees (`ldCell`, `lzDome`) | middle | 28 |
| `lz-makers` | 2 Makers (1.53 m) | cane `lzBatterRoom` under a 7-rib hide carapace (`lzRibRoof`) | middle | 10 |
| `lz-longhouse` | 3 Drovers (1.92 m) | 11-bay reed rib house | middle | 33 |
| `lz-lodge` | 4 + 6 (2.41, 3.80 m) | 7-pair tusk vault (`lzTuskVault`), two doors | middle | 30 |
| `lz-tower` | 5 Interpreters (3.03 m) | battered hall under five twisted courses, spiral eyes | rich | 7 |
| `lk-warren`, `lk-makers`, `lk-longhouse`, `lk-lodge`, `lk-tower`, `lk-rowhouse`, `lk-terrace`, `lk-insula`, `lk-caravanserai`, `lk-kilnhouse`, `lk-bastion` | the same castes | the village forms in brick and polygonal basalt; the capital's two-storey terrace, rowhouse and court types | (court in the interiors set) | |

There is **no wealth axis** in the canon: "There is no poor tier: a caste has what its caste has" (`src/42-lz-dress.js`); the
dwellings are "mostly communal, one per caste group" (`DESIGN.md` section 4); there are no shops (section 4, "Trades"). What
varies today is the caste (sizes), the material tier (reed and hide in the villages, baked brick for the middle, polygonal
basalt in Basilisk: `DESIGN.md` 2.3) and the winding of the spiral street (`kits/lizardmen/settle/82-lzv-site.js` gives the
spiral blocks `wealth: 0.8 / 0.55 / 0.45` by winding, inner to outer).

**Engine.** `core/engine` read in place (`build.py`; forked from `kits/islanders`), `defBuilding({key, seed, caste, cut, w, d,
h, budget, tags, build(o)})`; `place()`, `FURNISH`, the cut-away (`cut: true`). The toolkit is `src/40-lz-kit.js` (41 KB: grep
`^function`): `lzWall` (a leaning face of two sheets with real triangular openings: already hollow), `lzBatterRoom` (four leaning
walls), `lzRibRoof`, `lzTuskVault`, `lzDome` (a lathe with an inner shell and real doorways), `lzPassage`, `lzDoor(c, s)`,
`lzVent`, `lzPortal` (nested frames), `lzLeaf` (the biparting carapace valves, KDOOR records), `lzLeiwen`, `lzEye`,
`lzGlyphSpiral`, `lzHorn`, `lzTwist`, `lzCourseRing`, `lzSlab`, `lzThreshold`. `LZ_CASTE`, `lzDoorH(c)` (1.15 x the body),
`LZ_DW` 0.74 are in `src/26k-kit.js`.

**Interiors today.** Two routes, not joined:
- the kit's own: `lzFurnRoom(w, d, y, tier)` (`src/42-lz-dress.js`) lays the catalog's `lizardmen_common_*` / `lizardmen_court_*`
  pieces in each def's build;
- `kits/interiors/sets/lizardmen.js` (27 KB): one fixed item per def key (`lz-warren`'s biggest dome only, `lz-makers`,
  `lz-longhouse` as two cottages, ...), its own room kinds (`lz_nursery`, `lz_seer_hall`, `lz_foundry`, `lz_butchery`,
  `lz_garrison`), doors `swing: 'none'`. The kit's page does **not** load it: `build.py` never calls `kengine.interiors(...)`
  (Eternian and Shumari do), so `core/engine/91i-interiors.js` is off here. It is read by the interiors sheet and `tools/kit_pack.py`.
- `src/91g-lz-interior-lod.js` streams the indoor pieces by cell on settlement pages (Basilisk: about 23,000 pieces).

**Where the houses go.** Not Voth: Voth reads only the trades table (`LZ_TRADES`, `src/59-lz-trades.js`). The six Lizardmen
settlements build on this kit's page (`build.py --settlement`, `kits/lizardmen/settle/`): Basilisk, Gila, Komodo, Tuatara,
Iguana, Skink. Each picks a dwelling per caste and winding (`settlements/gila/src/89g-gl-site.js` `w0: [['lz-warren', 1]]`...) and
counts its people from fixed holds (`82-lzv-site.js` `HOLDS`). `core/city`'s infill classes are `lz-makers` only. Godot gets
the kit through `tools/kit_pack.py` (`defaultDoorH: 2.4`).

**Textures.** `materials.json`, 42 families (reed, mat, cane, two lacquers, iridescent chitin, bone, ivory, horn, skull, ossuary,
bronze, three basalts, ochre brick, two earths, hides, scales, cedar shingle, rope, jade, the owner's leiwen, glyph and
spiral-eye sheets). Nothing for the kit is open in `core/materials/PROMPTS-NEEDED.md`.

## 2. What is reused

**From the kit, all of it.** Every part draws through the existing helpers; nothing is drawn again. Walls are hollow already
(`lzWall`'s two sheets, `lzDome`'s inner shell): the modular drawer only has to give the planner the same bodies it draws.

**From `kits/xanadu/extra/88p-xa-mod-record.js` (`XMOD`), the pattern, not the code:**
- the order-free seeding (`u(seed, name, salt)` over `KRAND.child`), `pickW`, `rng`, `irng`;
- `house()` -> `{id, world, seed, lot, frame, style, slots, need, tris, interior}`; `validate()` over `RULES` (plain functions);
  `edit()` (a delta by slot id); `signature()` (for the distinct-house count);
- `interior(H)`: a kits/interiors item built from the record (bodies from the drawn stack, doors at the door slots, the program,
  the key unique per house);
- the three tests' shape (`kits/xanadu/tests/test-modular.js`, `-draw.js`, `-interiors.js`, on `tools/ktest.js`).

**A shared record engine?** The spine of `XMOD` (seeding, rules runner, edit, signature, the interior scaffold) is
culture-neutral, about 120 of its 296 lines. Its frames are not: Xanadu's are facades on a bay grid (`<face>.<storey>.<bay>`),
the Lizardmen's are whorls of domes, rib bays and tusk pairs. So: **write `LMOD` in the kit, on the same API, and extract the
common spine only when both run** (L-M6, `core/modhouse` or the `core/facade` the Xanadu plan's section 9 names). Xanadu's plan
says the move comes "once a second kit wants facades"; this is that second kit, so the owner decides (question 10).

## 3. New pieces

**Two axes replace wealth.** `caste` (1-6) sets every size from `LZ_CASTE[c].h` (H below); `standing` (`outer`, `middle`,
`inner`: the winding, and village vs capital) sets the menus. Standing maps to `tags.wealth` `poor / middle / rich` and to the
interiors' weights 0.28 / 0.54 / 0.86 so `core/city`, the census and the residence audit keep working unchanged.

| Standing | Materials | Spiral eyes | Lacquer | Ribs | Furniture tier |
|---|---|---|---|---|---|
| outer | reed, cane, mat, earth, hide | 0-1 | black | cane, reed bundle | common |
| middle | baked brick podium, earth, hide, bone | 1-3 | black, oxblood | bone | common |
| inner | polygonal basalt, brick, iridescent lacquer | 3-7 (odd) | oxblood, iridescent | ivory tusk, horn | court |

**Frames** (all sizes are multiples of H, so one frame serves every caste it is allowed for):

| Frame | Castes | Draw | Units |
|---|---|---|---|
| `whorl` | 1, 2 | 3, 5 or 7 `lzDome` cells, each 1.25x the last, turned 75 or 105 degrees, joined by `lzPassage`; the street door in the largest | 1 |
| `carapace` | 2, 3 | `lzBatterRoom` 5-9 x H by 3-4 x H under `lzRibRoof` (5, 7, 9 ribs) | 1 |
| `ribhall` | 3 | the long house: 7-13 bays (odd), door on the long side | 1-2 |
| `vault` | 4 + 6 | `lzTuskVault`, 5 or 7 tusk pairs, one door per caste housed | 1 |
| `tower` | 5 | battered hall + 3, 5 or 7 twisted courses (`lzCourseRing`, `lzTwist`) | 1 |
| `terrace` | 2, 3 (inner) | two storeys, the upper stepped back, **keeping one wall flush with the lower** so its ramp fits (Xanadu's roof-court lesson); `lk-terrace`'s plan | 1-2 |
| `court` | 2, 3 (inner) | three ranges round a yard (`lk-insula`, `lk-caravanserai`) | 2-3 |

**Slots.** Faces are named `F`, `B`, `L`, `R` (and `C<n>` for a whorl's cells); ids `<face>.<storey>.<n>` for openings,
`roof`, `top.<n>`, `bask`, `shade.<n>`, `orn.<n>`, `plinth`. Each slot's frame is x along the face, y up, z out, as in Xanadu.

| Slot | Part | Standing | Notes |
|---|---|---|---|
| door (ground) | `casteDoor` (`lzDoor(c)`) | all | the house's own caste; valves by `lzLeaf` |
| | `twinDoor` | all | two castes housed (the lodge's 4 + 6): two triangles |
| | `nestedPortal` (`lzPortal`) | middle, inner | a house that admits other castes; frames from the largest down by 1/1.25 to 1.2 m |
| | `hoodedDoor` | middle, inner | the doorway taller than the wall: `lzWall`'s gable hood |
| | `slitDoor` | outer | caste 1 only: the 1.4 m slit |
| vent (above eye height) | `slit` (`lzVent`) | all | |
| | `screenVent` | middle, inner | triangle with a brick claustra or cane lattice screen (rain) |
| | `rhombVent` | all | rhombic, paired mirrored |
| | `eye` (`lzEye`, glow at night) | middle, inner | counts toward the standing's eyes |
| | `leiwenPanel` (`lzLeiwen`), `glyphBand` | all | blind; one flaw each |
| roof | `ribRoof` (skin hide, reed, mat or shingle) | all | odd ribs, run past the ridge by 0.2-0.6 m |
| | `tuskVault`, `dome`, `slabRoof` (`lzSlab` + `lzCourseRing`), `twistCrown` | by frame | the slab roof is walkable: a 0.9 x H parapet |
| roof top | `hornCrown` (5 or 7), `crossedTusks` (gables), `eyeFinial`, `baskPergola` (bone and mat) | middle, inner | no bells with clappers, no banners or signal gear |
| bask | `baskSlab` (a raised stone slab on the sun side), `baskTerrace` (on the plinth), `baskBalcony` (upper, `lk-rowhouse`'s) | outer, middle, inner | sun-facing (from the site's sun), clear of the shade |
| shade | `ribPorch` (3 ribs carried past the gable over the door), `hideSail` (on bone poles, the `lc-sail` look), `matScreen` | all | over doors and vents only, clear 1.15 x H underneath |
| ornament | `hornButtress` (odd), `stelaPair` (mirrored chirality, beside the door), `taotieMask` (over the door), `lacquerRings` (on ribs), `leiwenBand` | by menu | |
| plinth | `earthMound`, `brickPodium` (with drains), `basaltBase` | outer, middle, inner | height from the site's rain (below) |
| yard | `goadRack`, `dryingRack`, `yamMound`, `beastTie` | outer, middle | by caste trade |

About 40 parts, most of them one call to an existing helper.

**Style axes** (drawn first, per house): standing's menu; `chirality` (cw or ccw: the whorl's turn, the leiwen's mirror, which
face of a pair leads); `turn` (75 or 105 degrees); `count` (the odd number the house repeats: 5, 7, 9, 11 or 13); `lean` (which
faces lean in and which out); `skin` (hide, reed, mat, shingle); `lacquer`; `flaw` (where each band breaks); later `phase` (the
two-way weathering, half-built or half-ruined: `KNOWN_ISSUES.md`, open).

**Lizardmen rules** (plain functions on the record; `validate(H)` returns the broken ones):
- *Body.* Door height `lzDoorH(c)` for every caste housed; base width `LZ_DW` x that (wide at the floor, where the tail goes).
  A house holding castes a and b has a door for each, or a nested portal reaching the larger. The street door of a shared house
  reaches 1.2 m (the wicket).
- *Headroom.* The clear height under the lowest rib, tie or slab is at least 1.25 x H of the largest caste housed (the kit's
  ratio; `lk-rowhouse` has 1.35).
- *Tail.* A sleeping trough (`lizardmen_common_caste_trough`, variant c-1: about 1.07 x H long) keeps 0.6 x H clear at its foot
  (its notch is for the tail); a room keeps a turning circle 0.9 x H across clear of floor pieces; the walk agent's radius is
  0.2 x H / 1.75 (0.14 m for a Tender, 0.43 m for a Bulwark). The tail ratio is the character mod's (`mod_tail`, about
  0.57 x the body: `core/charactermodels/NONHUMAN.md`); question 4.
- *Levels.* An upper storey is reached by a ramp or a stair scaled to the caste (riser at most 0.1 x H, tread at least 0.17 x H),
  inside a wall the upper storey shares with the lower, or outside on the plinth; never a ladder for castes 5 and 6.
- *Openings.* Triangles or rhombi only; no vent's sill below 0.9 x H of the caste housed (no window at eye height); no glass
  unless question 7 says so.
- *Form.* Every count odd; at least one face leaning in and one out; nothing at 90 degrees in plan (a whorl turns 75 or 105;
  a rectangle frame may skew to the street's 75/105 frame); spirals in mirrored pairs; one flaw per band; spiral eyes within
  the standing's range, 3 or more on a tower.
- *Canon.* No iron (bronze only); no banners, drums, horns blown, gongs, signal fires; no shop: a Makers' house with a
  workroom keeps its sleeping room (Xanadu's "a shop keeps the home above it").
- *Climate* (the site passes `{rain, sun}`; Komodo has 4,000 mm in a hypertropic jungle at 2.17 atm): plinth at least 0.3 m
  over 2,000 mm of rain; every door and vent under an eave or a shade at least 0.5 m deep; the bask slot faces the sun.
- *Envelope.* The def's `w d h` contain everything, horns and spikes included (the kit's rule, 1.6 m slack); projections keep
  0.4 m apart; the house stays under its standing's triangle cap.

## 4. The record

```js
LMOD.house({caste: 3, standing: 'middle', seed: 70311, world: 4})   // ->
{ id: 'lmod-70311', world: 4, caste: 3, standing: 'middle', seed: 70311, lot: {w: 18.4, d: 11.2},
  frame: {kind: 'ribhall', H: 1.92, bays: 9, L: 14.4, W: 6.1, wall: 2.0, ridge: 5.9, plinth: .45, lean: {F: .1, B: -.07, L: -.04, R: .09}},
  style: {chirality: 'ccw', turn: 105, count: 9, skin: 'hide', lacquer: 'oxblood', flaw: 4},
  slots: {'F.0.4': 'casteDoor', 'F.0.1': 'slit', 'F.0.7': 'eye', 'B.0.3': 'screenVent', roof: 'ribRoof',
          'top.0': 'crossedTusks', bask: 'baskTerrace', 'shade.0': 'ribPorch', 'orn.0': 'stelaPair', plinth: 'brickPodium'},
  holds: {3: 22}, tris: 61000,
  interior: {key: 'lz-mod-drover@middle.70311', ...} }
```

Edits are deltas by slot id (`{set: 'F.0.7', part: 'leiwenPanel'}`), as `core/city` keeps its edits.

## 5. Interiors

From the record, never matched to a fixed shell (Xanadu's M1b):
- **Bodies.** `whorl`: one circular body per cell (the dome's inner radius, its own height), the passages as doors between them;
  `carapace`, `ribhall`, `vault`: one body, its rect skewed with the frame; `tower`: the hall (the courses above stay solid
  unless question 5 opens them); `terrace`: two levels, the upper's poly flush with one lower wall; `court`: a body per range.
- **Doors.** One at every door slot, on the outline, its width `LZ_DW x lzDoorH(c)`, `swing: 'none'` (the valves fold outward,
  nothing sweeps the room); a twin door gives two; a nested portal one at its largest frame.
- **Program, by caste and standing.** New room kinds in `kits/interiors/sets/lizardmen.js`, beside the five it has:
  `lz_bask` (the sleeping hall: a caste trough per occupant, a warming hearth, chests, jugs), `lz_work` (a Maker's bench room;
  never replaces the `lz_bask`), `lz_store` (yams, grain, goods in drawn containers, bounded by them: `godot/krator/CARGO.md`),
  `lz_eye` (an Interpreter's room: seal desk, model or shrine, the oculus over it). Drovers `lz_bask` + `lz_store`; warriors
  `lz_garrison`; Interpreters `lz_eye` + `lz_bask`; Tenders a `lz_bask` per lived cell, the small cells `lz_store`.
- **Bodies of the occupants.** The item names its castes; the planner picks variant c-1 of a per-caste piece (the troughs, the
  armour stands) and the walk agent's radius by H (section 3). Both are small knobs owed in `kits/interiors` (`plan.agent`
  exists; variant-by-caste does not).
- **Residence.** `IX.sets.auditResidence`: a trough per head (the house's `holds`), a food container, an item container (a
  scale-inlaid chest: no clothes chests in the canon). The house's holds come from its planned troughs, and the settlement's
  census reads them instead of `HOLDS`.
- **The key** carries every input that changes the record: `<def>@<standing>.<seed>` (`lz-mod-drover@middle.70311`), so no two
  houses share a plan.
- **The route on core/engine.** The page opts in with `kengine.interiors(['lizardmen'])` behind `--modular` (as Eternian and
  Shumari do). `91i-interiors.js`'s `svixItem(rec)` looks up `<key>#<v>` or `<key>`; it gets one line: a record that carries its
  own item (`rec.ix`, set by the modular def's build) uses it. That is a core/engine change, so it reaches every core/engine kit:
  rebuild them and run `python3 core/engine/fingerprint.py` (every page `same`). The planned rooms replace `lzFurnRoom`'s pieces
  inside the body (`svixInside`), so a room is furnished once. Hollow openings never show a dark void: a vent on a planned body
  opens into the room; the room card (`svRoom`) only stands behind a solid body's opening.

## 6. Steps

| Step | What | Done when |
|---|---|---|
| L-M0 | `kits/lizardmen/extra/88p-lz-mod-record.js` (`LMOD`, `[G data]`): parts metadata, the menus by standing, frames from H, style, fill, rules, edit, signature; `kits/lizardmen/tests/test-modular.js` (`tools/ktest.js`) | every rule holds over 10,000 seeds per caste x standing; a one-slot edit changes only that slot; the distinct count is printed; `T.neg`: a vent forced to 1.2 m on a caste-3 house fails, its fix passes |
| L-M1 | `88q-lz-mod-parts.js` (each part over the 40-lz helpers), `88r-lz-mod-houses.js` (the drawer, defs `lz-mod-maker`, `lz-mod-drover`, seeds 7006-7012); frames `carapace`, `ribhall`; opt-in by `build.py --modular` (`dist/lizardmen-modular.html`), so the kit page and the six settlements stay byte-identical. The files sort before `89-rows.js` | a "Modular houses" row of 24 seeds per def draws; `tests/test-modular-draw.js` passes headless |
| L-M1b | the interiors: `LMOD.interior(H)`, the new room kinds, the `rec.ix` line in `core/engine/91i-interiors.js`, `kengine.interiors(['lizardmen'])` under `--modular`, the caste variant and agent knobs in `kits/interiors`; `tests/test-modular-interiors.js` | over 2,000 seeds per caste x standing: keys unique, plans clean, every street door on its outline into a ground room, every room reached, every house a residence with troughs equal to its holds; then `verify.py --assert` with `?interiors=1` on a GPU lane |
| L-M2 | the Lizardmen parts: bask slab, terrace and balcony; shade (rib porch, hide sail, mat screen); nested portal; horn crown; eye oculi; claustra vents; taotie; stela pair | each part in at least one house of the rows |
| L-M3 | the frames `whorl` (multi-body), `vault` (two castes), `tower`, `terrace` (two storeys, flush wall, ramp), `court`; defs `lz-mod-tender`, `lz-mod-warrior`, `lz-mod-seer`; the triangle caps measured | six rows verify; the owner looks at one shot per row |
| L-M4 | the towns: `82-lzv-site.js` and each settlement's records may name `lz-mod-*` per caste and winding, the lot id as seed, standing from the winding; holds from the record; `core/city` infill classes take them | one settlement (Gila) draws them, its census and `LZ_TUNE` stocks unchanged unless meant; the other five are rebuilt with the next all-builds rebuild |
| L-M5 | Godot: a fixed menu of seeds as protos through `tools/kit_pack.py` (`lz-mod-drover#0..23`, rooms in `userData.rooms`), later a Godot drawer reading the record | the protos import and their rooms load |
| L-M6 | (owner's call) the shared spine of `XMOD` and `LMOD` to a core module | both kits' tests pass on it, pages byte-identical |

**Caps** (the hollow build: walls are already two sheets here, so the margin is the planned rooms and their pieces): measure
the five fixed dwellings at L-M1 (their `budget` is 70,000-110,000), set each standing's cap at the measured median plus 30%,
and have `verify.py --assert` check the drawn houses against it.

## 7. Textures owed

None for L-M0 to L-M3: every part draws with the kit's 42 families. Library sets the parts could take, to be judged in the
material demo before `materials.json` takes them (then `python3 tools/textures/pack.py kits/lizardmen`):
`brick.claustra.screen` (screen vents), `brick.mud.coursed` (outer plinths), `hide.panels.sewn` (the hide sail),
`roof.thatch.reed` (outer roof skin), `fibre.bamboo.lattice` or `organic.lattice.cage` (cane and bone vent screens),
`bone.antler` (horn crowns).

Gaps to put to the owner, only if the demo shows the library cannot serve (then a prompt goes in `PROMPTS-NEEDED.md`):
1. **Overlapping hide-scale shingle**, edges lacquered (the 2026-10-16 references' "shaggy shingle skins"): today
   `roof.shingle.cedar` tinted oxblood stands in on the `lk-` roofs and would on the modular ones.
2. **A triangular-lattice screen** (cane or bronze, triangles, not squares): the claustra set's holes are square; until then the
   lattice is geometry.

## 8. Rough size

| Piece | Size |
|---|---|
| `88p-lz-mod-record.js` | about 28 KB (Xanadu's is 27 KB; the frames are more varied, the facade grid simpler) |
| `88q-lz-mod-parts.js` | about 14 KB (wrappers over `40-lz-kit.js`) |
| `88r-lz-mod-houses.js` | about 14 KB (the whorl and terrace frames are the long ones) |
| three tests | about 20 KB |
| `kits/interiors/sets/lizardmen.js` | +3 KB (four room kinds) |
| `core/engine/91i-interiors.js` | one line, plus the rebuild of every core/engine kit and `fingerprint.py` |
| `kits/lizardmen/settle`, a settlement | under 2 KB each |

About four sessions: L-M0; L-M1 + L-M1b; L-M2 + L-M3; L-M4 + L-M5. The settlements' pages wait for the all-builds rebuild.

## 9. Canon rulings (owner, 2026-12-05 — LOCKED)

1. **Standing instead of wealth:** **`standing`** (`outer`, `middle`, `inner` winding), mapped to `poor`, `middle`, `rich` only for shared engine/census hooks.
2. **Household size & odd counts:** **Odd counts only** (3, 5, 7, 9, 11, 13, 15) across cells, bays, ribs, horns, eyes, courses, and headcounts; includes **smaller work gangs / reborn lines** alongside communal cohorts.
3. **Mixed castes & entrance:** Houses **may mix castes** as attendants (Tenders) or guards (Warriors/Bulwarks). **No `nestedPortal`** — every house uses **one clean triangular street entrance sized for the largest caste housed** (`lzDoorH(maxCaste)`).
4. **Tails & seating:** Keep `~0.57 x H` tail clearance (`0.6 x H` at sleeping-trough feet); **stools are permitted**.
5. **Upper storeys & green stone:** **Two-storey houses (`terrace`) are permitted** on `middle` and `inner` (caste-scaled stairs/ramps, never ladders for castes 5/6; tower upper twisted courses stay solid), **but green/polygonal basalt stone construction (`basalt`, `cyclo`, `stoneP`) is reserved strictly for Caiman, The Tubes, and Basilisk**.
6. **Basking:** **Yes** — ectotherms: every house carries a sun-facing basking slab/terrace/balcony and an indoor warming hearth.
7. **Openings & rain:** **Unglazed** (zero glass anywhere); high vents (`>= 0.9 x H`) may carry **cane lattice or brick claustra rain screens**.
8. **Door leaves:** **Open unvalved triangles** (`openOnly: true`, `swing: 'none'`).
9. **Weathering & procedural massing:** Half-built / half-ruined weathering deferred to next pass; **procedural massing variation** enabled across `whorl`, `carapace`, `ribhall`, `vault`, `tower`, `terrace`, and `court` frames.
10. **Engine:** Spec on `core/modhouse` (`KMODHOUSE.create`).
11. **Mix:** Modular houses mix with fixed landmarks; Basilisk waits until page caps are measured.
