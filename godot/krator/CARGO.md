# Goods: real storage, real logistics, drawn as they are

The standard for every build that holds, moves or shows goods: carts, caravans, ships, stalls, stores, moot tables
(owner, 2026-12-04). Two rules:

1. **Every good is a mass with a bulk density, and everything that holds it has a real capacity.** A container holds
   `min(holds_kg, holds_m3 x the good's kg_m3)`; a store holds what its drawn containers and floor hold; a cart, wagon
   or ship what its bed, hold and draught allow. Nothing is abstracted into a box of infinite holding: no store, chest,
   bay or hold whose stock is not bounded by the containers drawn for it.
2. **A prop is never scaled to mean "less".** An amount is drawn as full-size units on a bed: fewer parcels, fewer
   pieces of a stack, a lower heap in an unchanged bin.

```gdscript
var cat := KratorItemCatalog.shared()
var bed := {"bed": Vector2(1.1, 0.9), "height": 0.86}        # the cart's floor (W, D) and load depth, metres
var most := cat.cargo_bed_kg(good, bed["bed"], 1, bed["height"])   # the most of `good` this bed takes, kg
var cargo := cat.instantiate_cargo(good, kg, culture, bed)
mount.add_child(cargo)
...
cat.sync_cargo(cargo, new_kg)   # rebuilds units only when their count changes; a heap follows every change
```

- `good`: a trade good (`openworld/trade-gemini.json`'s ids, `cookingoil`, `petroleum`: `CANONICAL_TRADE_GOOD_MAP`),
  an item the catalog's specs list (Skywatch's `rice`, `salt`...), or a trade prop's own id.
- `kg`: the amount. The sim's ledger is in units or kilograms; a page converts with the good's unit mass
  (`good_unit_kg`, or Skywatch's `get_item_unit_kg`) and passes kilograms.
- opts: `bed` (W, D in metres), `height` (the load's depth: parcels and stacked pallets go in as many layers as it
  takes; open bins do not stack), `layers` (a fixed layer count instead), `count` (that many full units, the amount
  ignored: a fixed deal, as on Skywatch's moot slabs).
- **The vehicle's limit is the bed.** A load is bounded by the vehicle's mass and volume limits *and* by
  `cargo_bed_kg`: a load the bed cannot show is a load the vehicle cannot carry. More than the bed takes is drawn as
  the bed full, and the rest is an **overflow**: `push_warning` once, and `cargo_overflow_kg` on the node. An overflow
  is an error the sim must not make, not a picture to fudge.
- A good that is not cargo (`"moves"` in the map: `mounts` walk, `ship-hulls` float) is refused with `push_error`.
- A prop that says nothing about what it holds (no rule, no container spec) holds 0 kg, and `instantiate_cargo`
  says so with `push_error`. The fix is to give it its holds, never a guess.

## The goods map

`CANONICAL_TRADE_GOOD_MAP` (`godot/krator/item_catalog.gd`): each good has `kg_m3` (its packed bulk density, as shipped
in its packaging: oil 850-920, copper as ingots 5000, wool 300) and, for a good counted in units (a book, a bale of
spice, a brick), `unit_kg`: a parcel holds whole units only. A new good gets both before it gets a prop.

## The three modes

Each cargo prop has one, from `godot/data/props/trade/cargo_amounts.json` (written by the prop builders, and by hand for
older props). A prop not listed there is **parcels**, and must then have a container spec (`BASE_CONTAINER_SPECS`:
`cap_m3`, `cap_kg`) saying what it holds.

| Mode | A unit is | It holds | Less of it is | For |
|---|---|---|---|---|
| parcels | the whole prop | `holds_m3` x density, up to `holds_kg` | fewer whole props | kegs, jars, sacks, drums, crates, bales |
| stack | a base and pieces at slots, in fill order | each piece its own mass (`piece_kg`: its volume x the solid's density) | the last unit has only the pieces its mass needs (goods are not cut) | ingots, sheets, planks, spars, bricks, turves, paper, cloth bolts, hides |
| storage | a bin and the heap in it | `holds_m3` x density, up to `holds_kg` | the last bin's heap stands lower (height scaled from the bin's floor); the bin never changes | coal, sand, ore, salt, grain in bulk: anything loose |

A store draws every container it has (`instantiate_storage_container(kind, {}, open, bay_count, culture, stack)`) and
what lies in them through `sync_container_loads` (each container's sections, each section's good as cargo). The older
`sync_container_contents` draws one sample of each good at `STORE_SAMPLE_SCALE`: a label for a page that keeps no stock
(the Character Lab's trade tab), never a store's stock.

## Writing a stack or a store (the prop builders)

`godot/tools/build_trade_goods_wave.py` has the pattern: `Stack(name, n_variants, solid)` with a `base`, its `pieces`
and `slot(x, y, z, yaw, variant)` calls in the order a loader lays them (bottom course first), and `extras` (ties,
bands) that only the full prop carries; each piece's mass is its mesh volume x `SOLID_KG_M3[solid]`.
`Storage(name, floor, room, holds_kg)` with a `bin` and a `heap`; a parcel prop's holds go in `PARCEL_HOLDS`, measured
off its inside. The builder assembles the full prop at its natural size (no envelope scaling, so the pieces the game
lays are the full prop's own), writes `<prop>__base.glb`, `<prop>__piece[N].glb` or `<prop>__bin.glb`,
`<prop>__heap.glb`, and merges the rule into `cargo_amounts.json`. Until all of a rule's parts are on disk the good is
drawn as parcels.

Tests: `godot/tests/cargo_amount_test.gd` (headless: every cargo good has a density and real holds; pieces by mass;
overflow; the Skywatch beds); pictures: `godot/tests/cargo_amount_shots.gd`.

## Where it is used, and what still breaks the rule (2026-12-04)

- **Skywatch** (`godot/skywatch/sw_sim_layer.gd`):
  - Carts' loads are bounded by their beds (`CART_BED`, `HANDCART_BED`: `_load_max_units`); a hand cart has its own box
    (`HANDCART_CAP_M3`), not a donkey cart's bed.
  - A store draws every container of every bay (`storage_grid`: closed ones stacked by the spec's `stack`, open bins
    never). Each container has `sections` (strips of its floor), a good to a section; a place's stock and pantry lie in
    them (`_place_hold`: a section keeps its good while the good needs it, more of a good takes empty sections), and the
    room for a good is what those sections have left (`get_place_remaining_units_for_good`). A works holds back one empty
    section for each good it makes that has none (`_reserve_out_sections`), so its inputs cannot fill every section and
    leave its make no room (2026-12-05: Skywatch's day fell to about 500 goods from 738 until it did). An open or opened bay
    draws its goods in their sections (`sync_container_loads`). Anyone living at their work keeps a larder there; a
    shopper whose larder is full carries the rest until there is room.
  - A caravan is six of the carts drawn for it (`CARAVAN_WAGONS`; `WAGON_BED`, two strips each; `CARAVAN_CAP_M3` 5.1,
    `CARAVAN_CAP_KG` 2700), three escorts walking by the first three. It is loaded at home with its manifest (`CARAVAN_IMPORTS`, part by part) as far as its wagons
    take it, lands only what it carries (`_unload_caravan`), and its exports go only into the room its wagons have
    (`_load_caravan`); each wagon draws its own strips.
  - The moot slabs' offers (`count: 2`). Tests: `godot/tests/skywatch_storage_test.gd`; pictures:
    `godot/tests/skywatch_storage_shots.gd`.
  - What a porter hauls on his own (2026-12-27; up to about 54 kg) is drawn on him as in Girder, below, and who has nothing has
    his hands free. Where he stands he sets it down: `crowd.loads_down = _load_stands` says whether it can stand in a place (level
    floor, nothing and nobody there), and without room he keeps it on. The sim gives it to him at the moment he sets off and
    takes it when he is done, so the figure, which first bends down for it, is a second or so late, and the sim is not. A crate
    between two (`team_role`) is drawn as before. Test: `godot/tests/skywatch_loads_test.gd`.
- **Girder and Mav's Refuge** (`godot/girder/gi_sim_layer.gd`, `godot/mavs_refuge/mr_sim_layer.gd`; 2026-12-27): what a porter
  has in transit (`carry_kg` of `good`) is drawn on him, and one who has nothing goes with his arms at his sides. A town opts in with
  `crowd.loads_from = item_catalog` (`KratorSimCrowd`, `krator/character/kchar_load.gd`), and says of each of its people, frame by
  frame, `load`, `load_kg` and `load_culture`. The bed is what two arms take, 0.7 by 0.5 m and one layer. What does not go into that,
  or weighs more than 25 kg, is roped to a frame on his back (`krator/character/kchar_pack.gd`), 1.1 m wide and 1.4 m high at the
  most, and what does not go onto that is an overflow, as on a cart. A sack hangs over the shoulder, a crate longer than 0.9 m lies
  on it, everything else is in both arms. Their 4 kg are one whole unit, though it would hold 16 to 50 kg. Tests:
  `godot/tests/porter_loads_test.gd`,
  `godot/tests/character/carried_load_test.gd`.
- **Not drawn by amount yet**: the pages that place a fixed trade prop as set dressing (Gihon, Lightwall, Qiblai,
  Strongbow, the Xanadu march post, Erewhon's interiors, Deep Ward) hold no stock and need none. `party_yard.gd`'s
  `copies` and `sim_crowd.gd`'s deposit piles (capped at 6) count whole props but not kilograms. `caravan_spawner.gd`'s
  Empty/Half/Full states and the ride cars' `Slot_Cargo` are baked, driven by no sim. The sims that track cargo without
  drawing it (the Battered Port's ships, Oidong's monastery economy, the isle sim, Esper, Deep Ward) must bound their
  holds by real capacities and draw through `instantiate_cargo` when they draw.
- **Props too small for the good**: `joinery_timber_plank_stack` (0.62 m planks) and `naval_spar_ship_timber_cradle`
  (0.6 m spars) are miniatures: a cart bed takes 75 kg of planks and 31 kg of ship timber. Real timber is 2-6 m long
  and goes on a long bed, a wagon or a drag.
