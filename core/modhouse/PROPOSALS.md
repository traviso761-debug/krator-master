# core/modhouse: proposals for growing the modular system (2026-12-07)

**Status (2026-12-14, Travis: "do P1 to P11"):** P1, P2, P4 (the data side), P5, P6, P9, P10 and P11 are built as opt-in fragments
(README.md, "The opt-in helpers"); P3's packer side is `tools/kit_rooms.py --mod-record` with Qiblai as the example; P7 and P8 are
in their own work. **2026-12-13 (the owner: "activate p1-11 for all modular kits"): every kit in README's table has adopted
them** (README.md, "The opt-in helpers": each kit's `mod-p.js` and `tests/test-mod-p.js` on `kit-p.js`), overriding "What not to
do"'s one-kit-at-a-time rule as declarations and checks only: every record's digest is unchanged, and no town, drawer or
facade was migrated.

Proposals when written (2026-12-07): nothing here was built or agreed. They come from planning Xanadu's cities on the modular kits
(`settlements/xanadu/PLAN-MODULAR-CITIES.md`), but each is meant for every kit on `KMODHOUSE` (25 specs on main, README's table).
Ranked by value against cost. **Value** is what it unlocks for the game and the towns; **cost** is session-sized pieces of work
and the number of builds it reaches.

**The owner's rulings that bear on these (2026-12-07, answering the Xanadu cities plan):**
- the lot seed stays in each town's code, not in `core/city` (this reshapes P1);
- Godot takes a menu of seeds (P3), and a native drawer for every record (P7) is not planned for the towns;
- each house draws its own style, with mixes a district may favour;
- 25 % of houses on ordinary streets stay fixed, favouring the fixed types least like the modular ones;
- awnings are each kit's own.

## What the system is today, in one paragraph

A house is a record: a frame cut into slots, a style chosen first, one part per slot from menus by wealth (or by standing or
caste), rules as plain functions, edits as deltas by slot id, and an interior as a `kits/interiors` set item made from the
same record, so its walls are hollow by construction. Each kit writes a spec on `KMODHOUSE.create` and draws the record with
its own three.js helpers.

- **Two shapes of spec:**
  - **facade grammars** (Xanadu, Qiblai, Yuni, Talia, Marr...): per-bay slots such as `F.1.2`;
  - **massing delegates** (Kimr, Warden Cliff, the Fellgangs' pueblos): `KPUEBLO` makes the massing, and the slots are whole-house choices.
- **Cross-kit mixing** is opt-in: `buildingMix` (one whole kit per lot) and `detailMix` (accent grafts on declared slots).
- **What it lacks:**
  - a bridge to `core/city` lots;
  - a Godot reader;
  - shared help for the interior;
  - any notion of state (ruin, construction) or of stacking.

## The ranking

| # | Proposal | Value | Cost | Rank |
|---|---|---|---|---|
| P1 | The lot pick as a `KMODHOUSE` helper, for each town's code to call: the fixed share with `distinct` weights, district mixes, the seed menu (core/city unchanged, as ruled) | very high: every town on core/city picks its houses the same way, with a few lines of its own | low: one session | **1** |
| P2 | Stable ids for rooms, beds, work places and stores, handed to the sim and to quests | very high: the embodied sim (sphere 03), NPC homes and work, quests, logistics | low: ids are already stable by construction; it is a naming rule and an export | **2** |
| P3 | Godot: a menu of seeds exported as protos, rooms in the proto meta (**chosen**, 2026-12-07) | high: modular towns in the game soon | medium: `kit_pack.py`, `kit_rooms.py --from-records`, one loader | **3** |
| P4 | Part-level instancing and per-signature impostors (LOD and batching) | high: dense capitals (Erehwon's 25 M triangle budget, Voth) | medium | **4** |
| P5 | A shared interior helper (`KMODHOUSE.ix`): bodies from storeys, doors from door slots, the program by wealth | high: every kit writes this today, and the bugs repeat (stairs, reach) | medium: one helper, then kits opt in | **5** |
| P6 | States as an edit layer: `intact`, `worn`, `ruined`, `reclaimed`, `building` | high: ruins and dungeons (sphere 07), sieges, scrap towns, construction sites | medium | **6** |
| P7 | Godot, step 2: `KBuild` draws any record natively from a parts pack (not planned for the towns, 2026-12-07; kept for the builder) | very high for the player builder; the towns are served by P3 | high: a GDScript twin of each kit's drawer, or a parts protocol | **7** |
| P8 | The player settlement builder on records (outposts) | very high in the long run | high, and it needs P7 | **8** |
| P9 | Library materials per part and per palette | medium: an end to untextured faces, one place to audit | low-medium | **9** |
| P10 | A shared facade grammar (rhythm, window families, storey bands) as opt-in helpers | medium: new kits start faster and read as designed | medium; the risk is migrating 25 kits, so migrate none | **10** |
| P11 | Vertical stacking: houses on houses, terraced blocks, arcology cells | medium now, high for Hook, Ledge, Strongbow and the metropolis | high | **11** |

The recommended order follows the ranks:
1. P1 and P2 come first: small, with everything else on top of them.
2. Then P3, the soonest way to see modular towns in the game.
3. Then P5 and P4 as the towns grow.
4. P6 when sphere 07 starts its ruins.
5. P7 and P8 together, when the owner wants the builder (the towns do not need P7: they take P3).

## The proposals

### P1. The lot pick, as a helper each town calls

**Today:**
- A core/city lot has no seed, and its box is `kit.dims(key, v)`, one per key.
- A town that wants modular houses writes its own glue, as Blakhed does (`settlements/blakhed/src/69bn-bk-town.js`): fixed lot boxes for the modular keys, and a `seed` written into the output lot.

**The owner's ruling (2026-12-07):** the lot seed stays in each town's code; core/city is not changed. A town's own plan writes its lots' seeds and houses.

**The proposal** keeps that and moves only the part that is the same in every town into `core/modhouse` (`[G data]`, opt-in):
- `KMODHOUSE.lotPick(lot, {world, fixedShare, fixed, mix, menu})` returns `{modular, key, v, seed}` for one lot:
  - `seed = KRAND.hash(world, lot.id, 'mod')`;
  - fixed or modular by `fixedShare` (25 % for Xanadu);
  - a fixed def weighted by its `distinct` weight;
  - the kit (with `pickBuildingKit` when the district mixes kits);
  - the menu entry `v` when the town is meant for Godot.
- `KMODHOUSE.distinctWeights(E, fixedDefs, opts)` measures, over N seeds, which fixed defs have a near modular twin (the same frame kind, storeys, roof kind, footprint within a tolerance), so the fixed share favours the types that look least like the modular ones.
- **District mixes:** `{id, frame weights, part weights, fixedShare, fixed weights, buildingMix}` multiply a spec's menu weights through `E.house({..., mix})`. Every house still draws its own style; the engine needs only to pass `mix` through to `frameOf`, `styleOf` and `fill` (it already passes `o`).
- A town's code is then a few lines: for each lot of a house class, `lotPick`, and write the result into the lot.

**Cost:** one session in `core/modhouse` and its test; each town adopts it in its own stage.

**Value:** 25 kits' towns pick houses the same way, with no core/city change.

**Later, only if asked:** core/city could read a record's own footprint (`kit.dimsFor(key, v, lot)`) to pack modular houses tighter. That needs the city-layout work's yes and the owner's.

### P2. Stable ids for the sim, NPCs and quests

`H.id` is the lot's; the interior's rooms have ids inside the record. **The proposal is a naming rule and an export:**
- A house is `<town sim_id>/<lot id>`.
- A room is `<house>/<room id>`.
- A bed, seat, work place, stall or container is `<room>/<kind>.<n>`. It is made from the furniture plan's own keys, never by draw order.
- `KMODHOUSE.exportHouse(H)` writes `{id, key, seed, edits, interior:{rooms, beds, work, stores}}` for the sim and for Godot.
- Stores carry their capacity from their containers (`min(cap_kg, cap_m3 x density)`, CARGO.md). No room stores more than its drawn containers hold.
- **Quests and NPC placement** through core/city: a quest names a house by a query, not by coordinates. The query `{town, district, wealth, trade, has:'shop'}` resolves to a lot id at run time, and the record's rooms give the spot. Because records are stable by lot id, a quest written today still finds its house after a rebuild.

**Cost:** low. The ids already exist; this writes them down and exports them. A node test checks that a rebuild keeps every id.

**Value:** it is what sphere 03 (the embodied sim) and 04 (guilds, crime, petitions) need from the towns.

### P3. Godot, step 1: a menu of seeds as protos

This is the hollow-interiors note's route 1 (`kits/xanadu/PLAN-MODULAR-HOUSES.md` section 8), made general:
- Per kit and wealth, N seeds (24) are packed as protos `<def>#0..N-1` by `tools/kit_pack.py`, each with `userData.rooms` and `userData.walk` in its proto meta (`tools/kit_rooms.py --from-records`).
- A town meant for Godot picks each lot's house from the menu (P1's `lotPick` with `menu`), and its laid json carries `key` and `v`. Godot draws exactly that proto, so the page and Godot draw the same house.
- It keeps sphere D10 ("towns and kit packs as exported places") as it stands.

**Cost:** medium.
- Each kit's protos add about 50 MB of glb per 72 protos (git-ignored).
- One loader change (look rooms up by proto, not by def key).
- `xa_rooms.gd` and `xa_furnish.gd` stay unchanged.

**Value:** modular towns in the game within a session or two.

**The limit:** variety is the menu's size times the frames, the fixed share and the district mixes. A big town grows its menu (Erehwon takes 48 a wealth), at about 0.7 MB of git-ignored glb a proto.

### P4. Batching and LOD

A modular town repeats parts, not houses. **The proposal:**
- **Part instancing:** the drawer emits one instance per placed part per material (`partId x material`), not merged house meshes.
  - One `InstancedMesh` per part draws every jharokha in a town.
  - `core/lod`'s instanced path (drop the smallest instances by screen size, simpler shapes far off) applies as it is.
- **Impostors by signature:** houses with the same `signature` class share a far impostor (a box with a baked facade card per wealth, palette and storeys). Thousands of far houses become a few dozen cards.
- **Godot:** the same through `MultiMeshInstance3D` per part, which also makes P7 cheaper.

**Cost:** medium.
- A drawer change per kit, opt-in.
- Proven first on Xanadu's lake towns, then Erehwon.
- The inspector must still name the part (raycast the originals, as core/lod already does).

**Value:** high for the capitals; low for small towns.

### P5. A shared interior helper

Every spec writes the same interior code: bodies from the frame's storeys, the wall thickness, a ground door at the door slot, a program by wealth, stairs and reach. 25 kits wrote it 25 times, and "functioning stairs across all 25 modular kits" (`731c09308`) was one sweep to fix it everywhere. **The proposal:**
- `KMODHOUSE.ix.bodies(frame, opts)` gives bodies from storeys and footprints.
- `KMODHOUSE.ix.doors(slots, opts)` gives the doors from the door slots: a balcony's door `to:'balcony'`, a shop's into a `shop` room.
- `KMODHOUSE.ix.program(wealth, table, seed)`.
- `KMODHOUSE.ix.roofAccess(...)` uses the fit hook.
- Kits opt in one at a time, each with its digest unchanged, or changed on purpose and checked.

**Cost:** medium (a helper and its tests, then one kit at a time).

**Value:** fewer repeated bugs, and new kits get rooms on their first day.

### P6. States as an edit layer

**Today:**
- Ruins are separate defs (scrap, the Ancient ruins) or kit-specific axes (`IZANC_MOD`'s `intact`/`ruined`/`reclaimed`/`rehab`).
- Construction is `kits/construction` wrapping a flattened piece.

**The proposal:** a state is a set of deltas over the record, applied by rule:
- **`worn`:** faded palette, shut windows, missing awnings.
- **`ruined`:** roofs and upper storeys gone by a seeded collapse order; doors and windows open holes; rubble from `KRUBBLE` heaps; every wreck watched by `KRUINS.watch` (the CLAUDE.md rule); the interior's rooms open to the sky and still walkable.
- **`reclaimed`:** a ruin with salvage parts from a donor kit (Scrap Xanadu's panels on a Xanadu frame) through `detailMix` and `graftSlots`.
- **`building`:** the record revealed in build order (footing, frame, infill, roof) by `KCITY.constructOrder`, slot by slot instead of by mesh bands.

The state is one more delta on the record, so it survives edits and exports. A town's history (a siege, a fire, a boom) is a list of state deltas by lot id.

**Cost:** medium.
- The rules are generic.
- Each kit declares which slots fall first and what a ruined part draws (often nothing).

**Value:** ruins and dungeons for sphere 07, sacked towns from raids (05), construction sites for the builder, and Scrap Xanadu as a state of Xanadu rather than a second catalogue (for new work; XSMOD stays).

### P7. Godot, step 2: `KBuild` draws records

Godot reads the record and draws the parts from a parts pack. That makes every lot's house its own, as on the page, with hollow walls and colliders from the record itself.

**Two ways:**
- **A GDScript twin of each kit's drawer.** Faithful, but 25 twins to keep in step.
- **A parts protocol.** Each part is exported once as a proto with its socket frame. The record gives `{part, slot frame, size}` per slot (the spec computes the frames, so they are `[G data]`). Godot only places parts in frames and stretches the parametric ones (wall runs, slabs).
  - This is recommended: one Godot drawer for every kit.
  - The kit's work is to make its frames and part sizes explicit.

**Precedent:** `godot/krator/kbuild.gd` (Guari's town on core/city), `godot/kimr/km_arch.gd`.

**Cost:** high.
- A parts protocol, `KMODHOUSE.layout(H)` (the frames per slot as data), the Godot drawer and a compare test (the same record makes the same footprint, doors and part list in both).
- It amends sphere D10, which needs the owner's yes.

**Value:** full fidelity, P8, and edits at run time (a player paints a door).

### P8. The player settlement builder

Records already are what a builder needs: an edit is a delta by slot id, and a house is `{kit, seed, edits}`.

**The proposal:**
- The player's outposts (`openworld/outposts`, `KOUTPOST`) store houses as `{id:'ps-...', kit, wealth, seed, edits[]}` in the op log.
- The builder's UI offers:
  - **"pick a house"**, which rerolls the seed;
  - **"change this slot"**, which offers only the parts the rules allow for that slot;
  - **"change the style"**.
- The rules are the validation, and the interior comes free.
- Costs in goods come from the parts (a part declares its bill: kg of stone, timber, glass). That ties it to realistic logistics: a house cannot be built without the goods delivered and stored.

**Cost:** high, and it needs P7 for Godot.

**Value:** the long-term goal the owner named for core/city.

### P9. Library materials per part

**Today:** each kit maps its parts to its own materials, and gaps are papered over.

**The proposal:**
- A part declares material roles (`wall`, `trim`, `timber`, `metal`, `glass`, `cloth`).
- A palette maps roles to `core/materials/library` sets through the kit's `materials.json`.
- A check lists every role with no library set; each gap goes to `core/materials/PROMPTS-NEEDED.md` with its prompt.
- Awnings want a cloth set; Xanadu's cholet paint wants patterned plaster.

**Cost:** low-medium. **Value:** no untextured faces on the GODOT-LOOK route, and one audit for every kit.

### P10. Shared facade helpers

The rhythm (`ABA`, `AABB`, a feature bay), "one window family a storey", storey bands and projection clearance are culture-neutral. Xanadu wrote them first, and Qiblai, Yuni and Talia wrote them again. **The proposal:**
- `KMODHOUSE.facade.rhythm(seed, bays, kind)`, `.family(...)` and `.clearance(...)` as opt-in helpers.
- No existing kit is migrated; new kits use them. (This is the `core/facade` the house plan's section 9 deferred; it lives in core/modhouse instead.)

**Cost:** medium. **Value:** medium: faster new kits, fewer repeated rule bugs.

### P11. Vertical stacking

Houses on houses: a terrace of dwellings over shops, cells in an arcology's shell, the stepped hill towns.

**The proposal:**
- A frame may name a **host** record and a host slot (`roof.top` or a shell cell).
- The child record's ground storey sits on the host's roof deck, its door onto the host's walk floor, and its interior joins the host's reach graph.
- `KPUEBLO` already stacks room cells, and the metropolis kit's `KSHELL` has shell heightfields. This joins them: a pueblo block, a shell cell or a house's roof court can host a modular house.

**Cost:** high (reach across records, loads, the triangle caps).

**Value:** medium for Xanadu (the terraced hillside is mostly MC1's `terrace` frame); high for Hook, Ledge, Shelf, Strongbow and the metropolis.

## What not to do

- **No second engine.** Every proposal is an opt-in helper on `KMODHOUSE` or a city-side hook (the owner's ruling, 2026-12-05).
- **No migration sweeps.** Kits opt in one at a time, each with its digest unchanged or changed on purpose and checked. Sweeps that rebuild everything ride with an all-builds rebuild (`TODO.md`).
- **No core/city change for the pick** (the owner, 2026-12-07). core/city places lots; each town's code says which district a lot is in and picks its house; the kits choose the look.
