# core/modhouse: the draw list (P7) and the player's houses (P8)

`PROPOSALS.md` P7 and P8, built 2026-12-14 (Travis: "do p1 to p11"). P7 is the route the proposal kept "for the builder":
the towns still take P3's menu of protos.

## The idea

A kit's drawer draws a record through a frame `F` (`F.box`, `F.fr8`, `F.cone`, `F.window`, `F.door`...). The draw list runs
that drawer, **unchanged**, on a recording frame that keeps every call as a primitive in the house's own frame (origin at
the lot centre on the ground, +z the front, metres). So the parts protocol is the kit's own drawing, kept as data, and
Godot draws the primitives natively. No GDScript twin of any kit.

For the builder, every edit the rules allow is recorded once, at export, as a delta against the house as drawn. Godot
composes the player's edits from those deltas at run time. The composition is exact, not approximate:
`kits/yuni/tests/test-modular-drawlist.js` draws 3,424 edited Yuni houses (single edits and pairs, with a style on every
third) through `apply()` and through the kit's own drawer, and they match primitive for primitive.

## The pieces

| Path | What |
|---|---|
| `core/modhouse/70-modhouse-drawlist.js` | `KMODHOUSE.drawlist` (`[G data]`): the recording frame, `diff`, `recolour` (a style as a map of looks), `bill`, the interior's structure from a kits/interiors plan (`ixPrims`), `pack`, `apply` |
| `core/modhouse/test-drawlist.js` | the toy kit: every frame call, diff, map, bill, wall and slab cut, and 2,396 edit pairs drawn as the kit draws them; clashes refused |
| `tools/modhouse/adapters/<kit>.js` | what a kit's drawer cannot say for itself (below). Yuni is the first |
| `tools/modhouse/export_drawlists.js` | writes `godot/data/modhouse/<kit>.json` (the menu of houses as packs) and `<kit>.expect.json` (fixtures for the GDScript twin) |
| `kits/yuni/tests/test-modular-drawlist.js` | Yuni's packs: nothing unkept, every wall box found, rooms planned, every allowed edit and sampled pair drawn exactly |
| `godot/krator/modhouse/kmod_draw.gd` | `KModDraw`: loads a pack, `apply()` (the twin of the JS), `draw()` on KBuild (a mesh a look, volumetric collision, lamps), `bill()`, `slot_boxes()` and `pick()` for clicking a slot |
| `openworld/outposts/src/20-outposts-houses.js` | `KOHOUSE` (`[G data]`, P8): house ops on the settlements' op log |
| `godot/krator/modhouse/kmod_builder.gd` | `KModBuilder`: the twin of KOHOUSE, and `draw()` of a house where it stands |
| `godot/modhouse_builder.tscn` | the builder, a first working scene: plan, select a slot, change it, reroll, re-wash, deliver, finish |
| `godot/tests/kmod_draw_test.gd`, `kmod_builder_test.gd` | headless: the twins against the JS fixtures, every house drawn, picking, the bill (`tools/test_all.py` `GODOT_TESTS`) |

## A pack

`DL.pack(E, H, adapter)` gives, for one house:
- `prims`: the primitives (kinds in the fragment's header), each with `c` (0xRRGGBB) and `m` (material family);
- `runs`: the hollow walls as runs `{a, b, y, h, t, c, m, ops: [{slot, u, w, y0, y1}]}`. Godot cuts them itself
  (`run_boxes`, the same cut as `DL.wallBoxes`), so two edits on one wall compose;
- `doors`, `ix` (the planned rooms and the floors, partitions and stair treads as primitives), `bill` (`{kg, m3}`);
- `alts[target][part]`: `{del, add, ops, bill, ix?, runs?}` for every slot and every group (slots a rule changes together:
  Yuni's storey of windows) and every part the rules allow there;
- `styleAlts[axis][value]`: a map of looks (`"c|m" -> [c, m]`) plus a shape diff, or `whole: true` when it cannot compose;
- `clash`: pairs each sound alone and unsound together (rules across slots), which `apply()` refuses;
- `own[slot]`: the primitives a slot's alternatives replace (for picking).

`apply(P, edits)` refuses, in JS and in Godot alike: a part with no recorded alternative, a style that cannot compose, a
slot inside a group already edited, a clashing pair, and a second edit that re-plans the interior (the pack planned each
such edit alone: on Yuni only the front door's kind and a shop front do).

## Adding a kit

Write `tools/modhouse/adapters/<kit>.js` on the Yuni one:
- `draw(F, H)`: the kit's drawer;
- `shell(H)`: its hollow walls as runs, and `strip(prims)` taking the drawn wall boxes out (it must find every one, or it
  throws: the test catches a drawer that moved);
- `plan(H)`: the interior through kits/interiors (memoised), and `withoutPlanner(f)` for the clash check;
- `styleAxes`, `groups`, `seedBase`, `defPrefix`.

The recording frame speaks the Yuni engine's vocabulary (`settlements/yuni/src/53-assets.js`), which the Yuni-engine forks
share. A kit on another engine (core/engine, the Ancients core, Xanadu's helpers) needs its frame's calls added to
`frame()`; anything the frame cannot keep is counted in `unsupported`, never dropped, and the exporter refuses it.

## Captured kits: every other modular kit (2026-12-14)

Travis: "can we add godot nativity for all modular sets". A recording frame a kit would mean one frame per engine (core/engine,
the Vernacular, Xanadu's helpers, the catalog engine, Highlands). Instead, `tools/modhouse/kit_capture.js` runs the kit's
**real def through its sealed bundle** (`tools/kit_pack.py`, the kit read in place) in node on three.js and keeps what it drew:

- core/engine kits: every `emit()` as it is made, before the merge by material (the base geometry, its matrix, colour, key);
- the Vernacular, Xanadu and catalog lineages: every instance of every InstancedMesh, by its item's geometry and matrix;
- any other mesh (door leaves, glass) by its geometry and matrix; lights as lamps.

Each shape is a `g` primitive, `{k: 'g', g, M, c, m}`: a geometry of the pack's library (`pack.lib[g] = {v, n, i, vol, tris}`,
normalised to a unit box so every box of a kit is one entry, id a hash of its content) through a 3x4 matrix. `m` is the
material family read from the kit's material key (`famOf`), so the bill and Godot's looks work as for Yuni; `c` is the display
colour (three r128 shades in linear light, `core/shader/06b-core-kcolor.js`; the product is converted back). Godot draws `g` in
`KModDraw._shape` (normals through the inverse transpose; a solid shape of up to 64 corners collides as its convex hull).

The record drawn is the def's own: the kit's engine (`E`, its KMODHOUSE spec, found by name inside the bundle) has its
`house()` wrapped, so the base draw catches the record and an edit hands the edited record back while the def runs. A def that
draws without asking `E.house` is an error (a memoised record: `captured.json`'s `patch`).

| Path | What |
|---|---|
| `tools/modhouse/kit_capture.js` | the sandbox, the hooks (`emit`, `flushBuckets`), the drawer, the library, `mods()` (the defs that draw one record), `adapter()` |
| `tools/modhouse/captured.json` | a row a kit: `bundle`, `E`, `defs` or `match`, `per`, `budget`; for a tier no bundle holds, `inject` its files beside the engine named by `after` (and `ev`, `patch`), or `spec` a kit_pack spec |
| `tools/modhouse/adapters/yuni-frontier.js` | the Yuni frontier on the recording frame (it speaks the Yuni engine's frame), hollow, rooms planned |
| `godot/data/modhouse/<kit>.json.gz` | a captured kit's pack, gzipped (`decompress_dynamic`, GZIP); `index.json` lists every kit |
| `godot/tests/kmod_kits_test.gd` | every kit: the fixtures against the JS, every house draws on its lot, an edit draws, refusals, negatives |
| `godot/tests/kmod_kits_shots.gd` | a picture a kit: four houses and the first one edited (not headless) |

**Composition.** A captured kit has no shell runs: its walls are shapes. Two edits that take away the same shape are a clash
(`overlapClash` in 70, only when the adapter has no `shell`, so Yuni's pack is byte-for-byte what it was), and the exporter
draws the pairs `apply()` would accept for real (`exactPairs`) and makes each that does not compose a clash. A drawer that
reads two slots together does so whatever their parts, so it goes by target pairs (two slots, or a slot and a style axis):
first every target pair once, with the two parts that change the most; then every pair of parts of a target pair found
not to compose; then every pair giving two slots the same part (a balcony on two walls, which a drawer's "only one" rule
reads); then every target pair of at most 30 pairs of parts, smallest first; then the other pairs whose edits'
shapes come within 0.5 m, then an even sample of the rest, up to `budget` a house (3000; less for a kit whose draw is slow).
`P.pairs = {total, targets, targetsDrawn, drawn, refused}` says how much was drawn, so a pack with `drawn < total` may still
let an undrawn pair through that does not compose; `--check N` draws N more at random after and fails the export on one.
A drawing is compared with `apply()` at 1 cm and the same look, the shape's library id left out: a kit that transforms a
cached geometry in place drifts in float32 from draw to draw (Fellgangs: a box 1.0597 m wide, then 1.0598 m after forty
draws).

**Kits.** `node tools/modhouse/export_drawlists.js --kit all` (or a list). Rows: Kimr, Warden cliff, Lizardmen, Eternian (houses,
towers, the comb, the granary), Yusar, Zeijani, Dasri, Shumari, Chichani, Ringsea pirates, Talovolci, Vrivolci, Fellgangs,
Archmen (sealed from a spec: kit_pack does not list it yet), Iziz Vernacular, the Iziz desert tier, Pylon, Talia, Marr, Dilihan,
the Dilihan frontier and the Highlander frontier (read in beside their kits' bundles, with the north-basin hulks), Shell, Iziz
Ancient, Highlands Republican and Rustic, Xanadu and its scrap houses, Qiblai, Dalab, Voth, Voth scrap, the Voth colonies.
Not yet: the guild and mercenary halls (KHALL specs; no bundle holds core/hall), Jimjam and the Islanders (PR 30 builds them).

**What the capture shows about the kits.** An edit the rules allow that draws the same house is kept as an empty alternative:
the kit's drawer does not show that slot in this drawing (Dilihan's window kinds, Zeijani's lintels and many vents), worth a
look in each kit. Kits that pick colours from the page's random stream (Xanadu's helpers) redraw more than the slot on an edit.

## The player's houses (P8)

A house is `{id: 'ph-...', outpost, kit, menu, wealth, at: {x, z, ry}, lot, edits, stage, delivered}` in the same op log as
the settlements. Ops: `HOUSE_ADD` (inside a live claim, clear of the other lots), `HOUSE_EDIT` (what the pack allows),
`HOUSE_REROLL` (another house of the menu, while planned), `HOUSE_DELIVER`, `HOUSE_FINISH` (only with the whole bill
delivered: godot/krator/CARGO.md, and the work done), `HOUSE_REMOVE`. The bill is the drawn solid volume by material family
times its density, as trade goods (`brick`, `timber`, `glass`, `fine-ceramics`...); an edit's bill delta rides on its alternative.

Labour (Travis, 2026-12-13): `HOUSE_WORK {crew: [{by, skill}], hours}`. The work a house needs is its bill's kilograms over
what an ordinary hand lays an hour (`KOHOUSE.KG_PER_H`: brick 120, timber 25, glass 5...); each worker adds hours x
`workRate(skill)` (0.4 at 0, 1 at 50, 1.6 at 100), so a crew's progress is in proportion to its number and construction
skill; the work never runs past the least delivered share of the bill. A Yuni poor house is about 550 h, a middle one
2,800 h, a rich one 5,800 h at an ordinary hand.

## Furniture (`KOFURN`, openworld/outposts/src/22-outposts-furniture.js; Godot `KModFurniture`)

A piece in a built house is `{id: 'pf-...', house, piece, level, at (house metres), on?, by, stage, ...}`: PLACED (it exists;
`from` a character's own inventory or a store, the host's `has` check) or BUILT in place (`FURN_DELIVER` its goods,
`FURN_WORK` the crafters' labour by the same rate on its `work_h`, `FURN_FINISH`). `FURN_MOVE`, `FURN_TAKE` (into an inventory
or store), `FURN_REMOVE` (a build given up). The fit: inside one room of the storey, under its ceiling, a wall piece's back
on the room's wall, over a slab above the ground storey, clear of the doors, partitions, stairs and other pieces; a surface
piece on another's top; a flat piece (a rug) under everything. A house with furniture refuses `HOUSE_REMOVE` and any edit
that moves its rooms. The pieces' goods and hours are an estimate from the catalog's sizes (`tools/modhouse/export_furniture.js`)
until its SPEC carries masses. The builder scene's `M` is the furniture mode (storey cutaway: `KModDraw.draw` `opts.cut_y`).

## Limits, for now

- Yuni has the full treatment (shell runs, every pair composing); the captured kits export one house a def by default
  (`per` in captured.json, `--per` grows it), their walls as shapes. Textures are not captured: flat looks by family and colour.
- Style `form` is a reroll, not an edit (it re-dresses the parts themselves). Moving the front door to another bay is a
  reroll too: no single edit is sound on the way.
- Furniture pieces draw as box proxies until the catalog's glbs (Git LFS) are fetched for the scene.
- Skills: `construction` and `crafting` are KProgress work skills (`WORK_SKILLS`, Travis 2026-12-13: learnt only on the
  job, no gym station, no mod), beside harvesting, mining, hunting, cooking (baking), electronics, smithing, fishing,
  herding and tailoring. `KModFurniture.crew_of` reads them; `credit` raises them by the hours worked (`work_use`).
- Materials are flat StandardMaterial3D by look unless the page passes library materials (`opts.mats`); P9's roles will
  give the library sets.
- `KOUTPOST` (settlements) has no GDScript twin yet: `KModBuilder` keeps only the place and state its rules read.
