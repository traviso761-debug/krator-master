# Yuni modular houses: the plan (2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is `core/modhouse` (`KMODHOUSE.create(spec)`, its README), lifted from Xanadu's `extra/88p` before any second kit starts. Yuni's record is a spec on it: the kit writes its parts, menus, frame, style, slots, rules and interior, and takes `house`, `validate`, `edit`, `signature` and the fit hook from the engine. Where this plan says otherwise (an engine split inside `kits/xanadu/extra`, `XMOD_ENGINE`, `core/facade`, a lift later, or copying the API rather than the code), read `core/modhouse`. (b) **Mix:** modular houses fill ordinary streets; the kit's fixed houses stay as landmarks and variety. The canon questions stay open: the owner answers them for this kit when it starts.

The same treatment the Xanadu kit got (`kits/xanadu/PLAN-MODULAR-HOUSES.md`, M0-M3 and M1b done): Yuni houses at poor, middle
and rich wealth made from a frame cut into **slots**, a small catalogue of socketed **parts** (doors, windows, bays and
balconies, rooflines, awnings, ornaments, roof tops) and a **style sheet** drawn per house, so a few parts give a very large
number of coherent houses. Every house carries its own interior, made from its record, and is drawn hollow by construction.
Nothing is built yet; the steps are in section 6 (Y-M0 to Y-M5). This is a plan only: no page, baseline or engine file changes
until a step is taken.

## 1. What exists now

**Houses by wealth** (every one a fixed `ASSET` with 1-4 hand-made variants, drawn through the frame `F`):

| Wealth | Keys | File |
|---|---|---|
| poor | `poor_mud_house` (banco block, 4 v), `poor_compound` (mud rooms round a yard, 2), `poor_musgum`, `poor_egg_hut`, `poor_cone_cluster` (shells, huts, cones: not facade houses), `poor_shack` | `src/57-poor.js` (29 KB) |
| middle | `mid_washed_house` (the reference asset, 4), `mid_bluewash_townhouse` (rounded body, mashrabiya bay, 4), `mid_djenne_house` (potige front, 3), `mid_stacked_cubes` (M'zab, 3), `mid_round_tower_house` (3), `mid_courtyard_house` (2); `trade_shop_house` (4) | `src/55-mid-example.js`, `src/56-mid.js` (64 KB, big) |
| rich | `rich_family_compound` (4), `rich_merchant_palace` (3), `rich_terrace_apartments` (2), `rich_tower_house` (3), `rich_emir_palace` (1, a set piece) | `src/58-rich.js` (48 KB, big) |

**Helpers.** Each fragment keeps its own, local to it: `56-mid.js` has `rbody` (a rounded, battered body with a sunken roof
terrace, and its `F.mass` for the planner), `rband` (a frieze round it), `parapet`, `pdoor` (the parabolic door: `F.door`
behind an `F.archwall`), `parch` (a parabolic window or loggia), `awning` (striped cloth on poles), `ladder`, `laundry`, `pot`;
`57-poor.js` has `mudRoom`, `doorPt`, `ladder`, `forkPost`, `granary`; `58-rich.js` has `pwin`, `balcony`, `butt`
(buttress), `horn`/`hornRow` (Sahel crenel horns), `wavy` and `curveWall` (Gaudi), `finial`, `coping`, `dado`, `torons`. None is
callable from another fragment today.

**The engine** is Yuni's fork, read in place from `settlements/yuni/src` (not a core module, MODULARITY-PLAN.md step 4b):
`05-palette.js` (`PAL`, the families `FAMMAT`), `10-core.js` (`rnd`/`reseed`, the owner's exception to core/rand), `45-kit.js`
(instanced buckets `BOX`, `FR8` (leans to 84 % at its top), `FR5`, merged `MQUAD`/`MTRI`), `51-fixtures.js` (tagged doors and
windows), `53-assets.js` (`ASSET`, the frame `F`: `F.box/fr8/quad/lathe/archwall`, `F.door` (a KDOOR leaf with a `ROOMC`
reveal), `F.window` (KGLASS pane over a room card; `opt.noReveal` exists), `F.opening`, `F.card`, `F.toron`, `F.mass`, and the
body capture). Locus has its own fork (`settlements/locus/src/53-assets.js`) and reads the kit on it; Mungo and Verge read it
through Locus. Girder and Mav's Refuge run forks but do not take this kit. Note `assetFrame`'s `seed: opt.seed||1` (seed 0
becomes 1): the modular defs pass their own seed, never `F.seed`.

**Interiors today: two systems, neither from a record.**
- **Yuni's city** plans its own (`settlements/yuni/src/64-interiors.js`, 80 KB): `buildAsset` captures every big wall volume a
  builder draws (`F.box`/`fr8`/`cyl`/`dome`/`lathe` in a wall family, h >= 2.2, min(w,d) >= 2.4; `F.mass` for the rest), each
  exterior door is traced to the body behind it, and rooms are fitted inside, built lazily near the player; `76-doors.js` hides the
  solid shell in a cutaway. Overrides are per asset key (`INTERIOR_PLANS[key]`).
- **The Locus fork's pages** (Locus, Mungo, Verge, Qiblai's oil field) use kits/interiors through core/furnish:
  `settlements/locus/src/66-locus-furnish.js` looks up `<key>` or `<key>#<v>` in `kits/interiors/sets/yuni.js` (the six middle
  houses, every variant, outlines read back from the builders' bodies by hand) and `yuni-town.js` (civic, trade, poor, rich),
  plans and furnishes with `?interiors=1`, and unlocks the doors that meet a planned floor. The bodies stay solid: "the kit
  draws no hollow walls". Those items are exactly the shell matching the Xanadu lessons say not to repeat.
- The kit's own sheet (`dist/yuni.html`, `targets/sheet/`) has no interiors: every door into a room is locked.

**Textures.** The library pack is Yuni's (`settlements/yuni/materials.json`, `tex/`): `adobe` earth.banco, `plaster`,
`relief`/`paintbw`/`paintcol` (patterns/yuni), `mosaic` mosaic.trencadis, `timber` wood.beam, `plank`, `thatch`, `cloth`
cloth.weave.plain, `rust`, `metal`, `tile`, and the interiors' `fl-adobe`, `fl-tile`, `rug`, `reedmat`, `clay`, `basket`. Locus's
`materials.json` has the same building families (no interior floor families).

## 2. What is reused

**From the Xanadu modular code** (`kits/xanadu/extra/88p-88r`, its tests): the record's shape (`{id, world, wealth, seed, lot,
frame, style, slots, need, tris}`), slots keyed `<face>.<storey>.<bay>` / `F.roof` / `top.<n>` / `F.awn.<bay>`, the weighted
menus by wealth, `pickW`/`u`/`rng` on `KRAND.hash(KRAND.child(seed, name), salt)`, the RULES as plain functions and
`validate`/`edit`/`signature`, `storeysOf` (the drawn stack, batter repeated so the record needs no drawing code), `programOf`
(a shop keeps the home above; a smaller upper storey shares a wall), `interior(H)` returning a kits/interiors item keyed
`<def>@<seed>`, the caps set for the hollow build, and the three tests (`test-modular.js`, `test-modular-draw.js`,
`test-modular-interiors.js`, all on `tools/ktest.js`).

**From the kit**: every part wraps an existing helper (section 3), lifted out of its fragment's local scope into one shared
helpers fragment, so the fixed houses and the modular parts draw the same geometry.

**A shared record engine?** Yes for the machinery, no for the content. Culture-neutral: the pickers, slot keys, the rules
runner, edit/signature, the levels and doors of the interior item, the program table's form. Per kit: PARTS, WEALTH, the
frame kinds, the style axes, the culture's rules, the drawer. Xanadu's plan (section 9) said the record moves to a core module
(`core/facade`) when a second kit wants facades; Yuni is that kit. Recommendation: write `YMOD` with Xanadu's API shape
exactly, its neutral functions kept apart in the file, and take the lift (`core/facade`, Xanadu's 88p and Yuni's record both on
it) as its own step once the owner agrees (question 1). Not before: the lift changes Xanadu's pages.

## 3. New pieces

**Files** (opt-in, never in `yunikit.FILES`, so no taker's page changes until it asks: `yunikit.MOD = [...]`):
`src/55h-yu-helpers.js` (the lifted helpers, `yu*` names), `src/59m-yu-mod-record.js` (`YMOD`, `[G data]`),
`src/59n-yu-mod-parts.js` (`YMOD_DRAW`), `src/59o-yu-mod-houses.js` (the drawer, the shell, the defs). They sort after
`53-assets.js` and `59c` and **before the sheet's rows fragment `targets/sheet/70-ys-sheet.js`**, which lays out `ASSETS` by family
at load; and before Locus's `66-locus-furnish.js`, which wraps every `ASSET`'s build at load. The record draws on `KRAND` only;
the drawer never calls `rnd()`, `F.rnd()` or `F.pick()` (no `reseed` needed; sheetbuild's seed rule holds), colours come
from the record's style.

**Frames**: `block` (fr8-style battered box, square corners: the washed house, Djenne), `round` (rbody: rounded corners
rc 0.8-1.4, sunken terrace: the blue-wash townhouse), `cubes` (M'zab: the upper storey set back over one side, the lower roof a
terrace; it keeps one wall in common), `tower` (a block with a round corner tower: the round-tower and courtyard houses),
`row` (party walls, front face only), and for the poor `compound` (two or three mud rooms round a walled yard, `mudRoom`).
Storeys 3.2 m floor to floor (as `sets/yuni.js`), mud walls 0.35 (poor) to 0.45 m, doors 2.0-2.25 m, parapets on a used roof 0.9 m.

**Parts** (about 40):

| Slot | Part | Wealth | Wraps / notes |
|---|---|---|---|
| ground door | plank door | all | `F.door`, plank leaf |
| | mat door | poor | `F.door` style `mat` (cloth) |
| | parabolic door | middle, rich | `pdoor` (`F.archwall` pointed arch); Gaudi or mixed |
| | potige door | middle, rich | Djenne raised panel over the door with its pinnacles (`mid_djenne_house`); Sahel |
| | studded double door | rich | `F.door` style `double` + `studs` (`59-civic.js`) |
| | shop front | poor, middle | open front into a `shop` room, with an awning slot over it |
| upper door | balcony door | middle, rich | `58-rich balcony`: timber rail (Sahel) or iron rail on a wavy slab (Gaudi) |
| window | small deep window | all | `F.window` with trim box (the blue-wash `win`) |
| | shuttered window | poor, middle | plank shutters, no glass (question 4) |
| | parabolic window | middle, rich | `parch` glazed |
| | round window | middle, rich | `F.roundWindow`; Gaudi |
| | triangle vents | all | the washed house's pyramid vents; on a hollow wall real holes, no card |
| | blank | all | |
| bay | mashrabiya box | middle, rich | the blue-wash townhouse's timber bay on beams |
| | Gaudi oriel | rich | a curved trencadis bay on a bone bracket (`curveWall` + `mosaic`) |
| | loggia | rich | an open arcade storey (`F.arcade`, `parch`); upper only |
| roofline | plain parapet | all | `parapet` / rbody's own |
| | pinnacle pilasters | all | the washed house's buttress piers with cones; Sahel; they own the bay boundaries |
| | crenel horns | middle, rich | `hornRow`; Sahel |
| | wavy parapet | middle, rich | `wavy`; Gaudi |
| | tile frieze crown | middle, rich | `rband` in `mosaic`; money only |
| roof top | stair kiosk | middle, rich | the blue-wash bulkhead with its door (the roof's reach) |
| | outside ladder | poor | `ladder` against the wall (the roof's reach) |
| | jars and laundry | all | `pot`, `laundry` |
| | reed pergola | all | mat on fork posts (`forkPost`) |
| | trencadis chimney or cupola | rich | lathe in `mosaic`; Gaudi |
| | roof pavilion | rich | a canopy on posts over the terrace |
| awning | striped cloth | all | `awning` |
| | reed mat | poor | mat on fork posts |
| | timber hood | middle, rich | plank hood on brackets |
| ornament | tarred base band | all | the washed house's base |
| | relief frieze | all | `rband` in `relief` (Hausa relief) |
| | Tiebele paint | poor, middle | `paintbw`/`paintcol` band or panel |
| | toron rows | all | `F.toron`; Sahel; skip any bay with a bay or balcony at their height |
| | lantern | middle, rich | `F.lantern` by the door |

**Style axes** (drawn first, then the slots from them):
1. **form**: `sahel` (straight battered faces, square corners, pinnacles, torons, triangle vents, horns), `gaudi` (round frame,
   parabolic openings, round windows, wavy parapet, trencadis, iron rails), or `mixed` (Sahel walls with Gaudi openings: what
   most fixed houses already are). The weight leans Gaudi with wealth (question 2).
2. **wall**: raw banco (`adobe`), lime wash, blue wash, ochre or red earth (`ADOBEC`, `WHITEC`, `BLUELC`/`BLUEDC`, `ADOBEREDC`).
3. **dress**: plain, relief, paint (Tiebele), tile.
4. **window family per storey** (bays the exceptions), a **rhythm** (symmetric, paired, shop ground, single feature), a
   **door** and a **roofline** that agree (a potige door wants pilasters or horns; a parabolic door a wavy or plain parapet).

**Yuni rules** (plain functions on the record, beside Xanadu's door, wealth, family, span, clearance, lot and cap rules):
- every face part sits on the face **at its own height** (the batter: `zf(y)`), and its projection is measured from there;
- on a `round` frame, openings only on the straight runs (|u| <= W/2 - rc - w/2 - 0.2);
- pilasters own the bay boundaries: an opening keeps 0.3 m clear of one; torons keep clear of bays and balconies;
- form agrees: wavy parapets, round windows, trencadis need `gaudi` or `mixed`; pinnacles, horns, torons, vents `sahel` or `mixed`;
- tile only where there is money (middle with `dress: tile`, rich), as the fixed houses' `F.wealth > 0.5` rule;
- a used roof (jars, laundry, pergola, pavilion) has a reach (a stair kiosk, or a poor house's outside ladder) and a 0.9 m parapet;
- a shop keeps the home above it (a poor shop-house is two storeys); a set-back upper storey keeps one wall in common with the
  storey below, so its stair fits;
- awnings over ground openings only, 2.2 m clear, poles inside the lot;
- under the hollow cap of its wealth (section 8).

## 4. The record

```js
YMOD.house({id:'ym-4411', world:0, wealth:'middle', seed:4411}) ->
{id:'ym-4411', world:0, wealth:'middle', seed:4411, lot:{w:14,d:14},
 frame:{kind:'round', bays:3, bayW:2.9, W:8.7, D:7.4, cx:0, cz:-.6, rc:1.2, k:.93, plinth:.3, hs:[3.2,3.2], storeys:2},
 style:{form:'mixed', wall:'blue', dress:'relief', door:'parabolic', doorBay:1, roof:'wavy', fam:{0:'deep',1:'parabolic'},
        rhythm:'ABA', top:['kiosk','jars']},
 slots:{'F.0.0':'deep','F.0.1':'parabolic','F.0.2':'deep','F.1.0':'parabolic','F.1.1':'mashrabiya','F.1.2':'parabolic',
        'F.roof':'wavy','top.0':'kiosk','top.1':'jars','F.awn.0':'cloth','F.band.0':'relief'},
 need:{front:1.1}, tris:7400}
```

An edit is a delta by slot id (`YMOD.edit(H, {set:'F.1.1', part:'balcony'})`); `YMOD.validate(H)` lists the broken rules.

## 5. Interiors

**The item.** `YMOD.interior(H)` gives a kits/interiors set item (the `sets/README.md` shape, as `XMOD.interior`), keyed
`yu_mod_<wealth>@<seed>`, unique per house (one key for every house would hand them all the first one's plan):
- **bodies per frame**: `block`, `round` (the outline an octagon chamfered half way to the arcs, as `sets/yuni.js` does),
  `row`: one body; `cubes`: one body whose upper level's `poly` is the set-back block, sharing its back or side wall;
  `tower`: the house plus a `tower` body (one room a storey, its own stair); `compound`: one body per mud room, the yard open.
  Bodies are INSET on the top of the drawn stack (the batter's top footprint), so the rooms stay inside the leaning walls.
- **doors**: one at every ground door slot `F.0.<bay>`, at the slot's x on the front outline; the shop front's width into a
  `shop`; a compound's room doors onto the yard, the yard gate on the street.
- **program by wealth**: poor `cottage` (+ `store`), shop-house `shop` + `store` / `cottage` above; middle `living`, `kitchen`,
  `bedroom` x1-2, `store`; rich adds `hall`, `study`, more bedrooms (question 3 on the zaure and the roof as a sleeping room).
- **residence**: `residence:true`, culture `yuni-common` (`yuni-poor`, `yuni-court` by wealth), wealth 0.2 / 0.5 / 0.8.
- **for M4**: `balconies` (an upper door `to:'balcony'`) and `roofReach` (the kiosk's stair or the ladder) carried, not planned.

**The hollow-drawing route for this engine.** The Vernacular's route (`vnBody` intercepting `vnDoor`/`vnWin`, 69e) does not
exist here, and is not needed: the record already knows every opening. So:
1. `YMOD.openings(H)` (record side, `[G data]`): every door, window, vent and bay opening as `{face, u, y0, y1, w}` on its
   storey. The node test checks each part's rectangle lies inside its cut.
2. `ymodShell(F, body, cuts, o)` (59o) draws each storey as four walls of thickness t through `F.quad` (both faces leaning by
   the batter, as `vnBody`'s `k`), split round the cuts; on `round` the corner arcs are solid quads (openings never fall on
   them). Thin slabs are below the body capture's size, so Yuni's own planner never mistakes them for a solid body. With the
   interiors off, the drawer draws the solid `F.fr8`/`rbody` it always would.
3. **No dark voids**: `F.window(..., {noReveal:true})`; vents as plain cuts with no `ROOMC` card; `F.door` needs the same
   option. That is the one engine change: `o.noReveal` in `F.door` in both forks that read the kit
   (`settlements/yuni/src/53-assets.js`, `settlements/locus/src/53-assets.js`), with the old call unchanged byte for byte.
4. **The structure inside** (floors with their stair wells, partitions with doorways, stairs or ladders): core/furnish's
   `R.interior` plans, furnishes and writes KWALK floors but draws no structure, so 59o draws it from the planned result through
   `F` (`ymodIxStructure`, a port of 69e's `vnIxStructure` onto `F.box`/`F.beam`).
5. **Who plans it**: the def's build sets `F.ixItem = H.interior`; `66-locus-furnish.js`'s `buildAsset` wrapper takes
   `F.ixItem || LOCF.item(key, v)` (one line), so every Locus-fork page furnishes the record's own rooms. Yuni's city takes
   them later (Y-M5: its planner reads `b.ixRecord` in place of fitting captured bodies), or never places modular houses
   (question 5).
6. **Where it is shown**: the Yuni kit sheet has no interiors core. The modular page with interiors on is the Yuni kit plus
   YMOD on Locus's frame (`sheetbuild.LOCUS_ENGINE`, which already brings `66-locus-furnish.js`, `95-locus-doors.js` and the
   bundles), `dist/yuni-mod.html`, with `?interiors=1` on; Yuni's own sheet shows the rows solid. (Or a bundle on Yuni's sheet
   with a furnish glue of its own: more code, question 6.)

## 6. Steps

| Step | What | Done when |
|---|---|---|
| Y-M0 | `59m-yu-mod-record.js`: PARTS, WEALTH, frames, style, fill, RULES, edit, signature; `tests/test-modular.js` (`T.neg`: a loggia forced onto the ground, a wavy parapet on a `sahel` house) | every rule holds over 10 000 seeds a wealth; the distinct count is reported |
| Y-M1 | lift the helpers to `55h-yu-helpers.js` (56-58 call them; geometry unchanged: `_midTris`/`_richTris` and the buckets identical per variant); `59n` parts and `59o` drawer; `block` and `round`; defs `yu_mod_poor`, `yu_mod_middle`, `yu_mod_rich` (family `mod`, `districts:[]`, `variants:24`, v mapped to a seed by KRAND); `YS_FAM_ORDER` gets `mod`; `tests/test-modular-draw.js` runs each def on a recording `F` (no engine: builders draw only through `F`) | 24 seeds a wealth draw headless, on their lot, under the caps; the row on the sheet |
| Y-M1b | the interiors: `YMOD.interior`, `YMOD.openings`, `ymodShell`, `ymodIxStructure`, `F.door` `noReveal` in both forks, the `F.ixItem` hook; `tests/test-modular-interiors.js` plans every item with the interiors core (kit_bundle `src/`, as Xanadu's test) | keys unique; every street door on its outline into a ground room; every room reached; every house a residence; over 2000 seeds a wealth |
| Y-M2 | the new parts: balcony door (both rails), shop front, Gaudi oriel, loggia, wavy parapet, trencadis cupola, pergola, roof pavilion, the three awnings | each part in at least one house of the rows |
| Y-M3 | `cubes`, `tower`, `row`, `compound`; `dist/yuni-mod.html` on Locus's frame; `verify.py --assert` with `?interiors=1` (residence audit, `tools/ix_reach_audit.js`, no overlaps, KDOOR doors, caps) on a GPU lane | three rows verify; the owner looks at one shot a row |
| Y-M4 | balcony slabs as walk floors, the roof's reach in the item, the shop room; a city lot or `core/hamlet`'s Yuni row (`ext/21-hamlet-yuni.js`) passing its lot id as the seed | a lot draws a modular house the same build after build |
| Y-M5 | Yuni's city planner reads the record (if the owner wants them in Yuni); Godot protos (`yu_mod_middle#0..23` with rooms in meta) | the city places one, its interior from the record |

Rebuilds: Y-M1's helper lift and Y-M1b's `F.door` option change the bytes of Yuni, Locus, Mungo, Verge and the kits' sheets
(not their geometry): take them with the next all-builds rebuild (`TODO.md`, "Ride along"), then `tools/port_baseline.py`.

## 7. Textures owed

None for Y-M0 to Y-M3; nothing new for `core/materials/PROMPTS-NEEDED.md`, which owes no Yuni set today. Every part draws in a
family both packs have (`adobe`, `plaster`, `relief`, `paintbw`, `paintcol`, `mosaic`, `timber`, `plank`, `cloth`, `thatch`,
`rust`). Two choices for the owner, not gaps: the Gaudi iron rails have no iron family (`FAMMAT`); the library has `metal.iron`
and `metal.iron.pitted`, which would mean a family in both forks' `05-palette.js` and both `materials.json`; until then they draw
in `rust`. A worn poor banco could take `earth.banco.eroded` as a second adobe family. The hollow structure's floors on the
Locus fork draw in `adobe` and `plank` (its pack has no `fl-*` families).

## 8. Rough size

Record about 25 KB, parts about 15 KB, drawer with the shell and the structure about 20 KB, helpers moved about 10 KB (no new
geometry), tests about 20 KB, engine edits a few lines in three files. Caps, set for the hollow build and measured in Y-M1
against the fixed houses' own counts (`_midTris`, `_richTris`): start at poor 4 000, middle 10 000, rich 24 000. Variety, from a
3-bay two-storey `round` house with about 6 window parts, 5 doors, 5 rooflines, 4 awnings, 4 dresses, 6 walls and 3 forms:
about 10^4-10^5 coherent houses a frame after the style sheet; the node test measures it. Three to four sessions to Y-M3.

## 9. Questions for the owner (canon first)

1. **core/facade now?** Lift the record machinery to core with Yuni as the second kit (Xanadu's 88p moves too, its pages
   rebuild), or keep YMOD in the kit with the same API and lift later?
2. **Sahel and Gaudi in Yuni's story**: is the Gaudi manner the Order's and the rich's newer fashion (trencadis where there is
   money, as the fixed houses have it) and the Sahel the old and poor way, or is it by district or age of the street?
3. **The house program**: does a Yuni house keep a Hausa entrance hall (zaure) and a private inner court or women's quarters;
   is the roof terrace a sleeping room in the hot season (so a roof counts for the residence audit)?
4. **Glass**: every Yuni window today is a KGLASS pane; do the poor glaze, or have shutters and open vents only?
5. **Placement**: do modular houses replace or mix with the fixed houses, and does Yuni's own city place them (Y-M5), or only
   the worlds on Locus's frame (Locus, Mungo, Verge) and hamlets?
6. **The modular page**: on Locus's frame (reuses its interiors glue), or the kits/interiors bundle on Yuni's own sheet (a glue
   of its own)?
7. **Iron**: an `iron` family for the Gaudi rails (`metal.iron`), or `rust`?
