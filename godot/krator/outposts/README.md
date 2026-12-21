# krator/outposts: the player's pieces

`kpk_outpost.gd` (`KPkOutpost`) makes the Building and Placement Kit (`addons/building_kit`, MIT) the hand of a
player settlement (`openworld/outposts`, `KOUTPOST`; the houses are `krator/modhouse/kmod_builder.gd`). The kit
previews, ghosts, snaps and checks a piece. When the player commits, the piece becomes an op in the settlement's
log: the same `oplog` Array as the houses' (`KModBuilder.oplog`). A save is rebuilt by replaying those ops. The
kit's own save format (`to_data`) is not used.

| Op | Fields |
|---|---|
| `PIECE_ADD` | `id` (`pp-<n>`, never reused), `outpost`, `key` (`<set>/<piece>`), `at` `[x, y, z]`, `ry` (degrees), `flip`, `paid` `{good: kg}`, `day` |
| `PIECE_MOVE` | `id`, `at`, `ry`, `flip`, `day` |
| `PIECE_REMOVE` | `id`, `refund` `{good: kg}`, `day` (a demolish or an undo) |

These ops are Godot-only: the HTML builds are retired.

**Pieces** (`PIECES`): the Quaternius medieval fences, crate, wagon and stairs and the Wooden Docks' deck, bollard,
barrel, bench and table (CC0, retextured from the library), and, when the licensed submodule is present, the Egypt City
harbour kit's wooden and stone docks, crane and pergola, Aurelia Rome's market stalls, amphora rack and bench, and the
tavern's barrel.
A piece's origin is the middle of its footprint, on the ground. A dock's origin is at the water, with its deck
`DOCK_DECK` above it.

**The bill**: a piece costs the kilograms of one good its box holds: its box volume × a fill share × the good's bulk
density in `KratorItemCatalog`. The bill is paid from the settlement's store (`{good: kg}`). In the game, that store
is bounded by its drawn containers (`krator/CARGO.md`); the scene passes in its stock. Demolishing refunds 80 %; an
undo refunds in full.

**Rules**, on top of the kit's own (overlap, slope, zones):
- inside the claim (`outside_claim`);
- clear of the settlement's house lots (`on_a_house`);
- docks only on water, everything else only on land (`wrong_zone`, through the kit's zone rule and `water_at`).

In the other direction, `clear_of(footprint, builder)` refuses a house planned over a piece.

**Where it runs**: `modhouse_builder.tscn` (B toggles pieces mode; `--shot-pieces=<png>` scripts a yard, a quay
and a pier). `--demo`, or the Gallery's Krator Objects card "Settlement Builder", lays out the same camp and leaves it
open to build on (F2 back to the Gallery). Without the submodule the pier is the CC0 Wooden Docks' deck and the market
corner its tables, benches and barrels; with it, the Egypt harbour's quay and Aurelia Rome's stalls. Test: `godot --headless --path godot -s res://tests/outposts/kpk_outpost_test.gd` (each check has its
negative).

**Next**: put it in the open world's player settlements (the founding flow of `KOUTPOST`) on the region's
`height_at` and water. Add Krator's own kit packs as pieces, with sockets for walls and roofs (the kit's
`PKSocket`). Pay from real containers.
