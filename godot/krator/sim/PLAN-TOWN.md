# PLAN: the town sim in Godot (Skywatch first, Xanadu next)

The owner, 2026-12-11: "Rewrite for skywatch; Xanadu will use containers and carriers", and "We can abstract Jimjam
as the 'town nobody is watching' for now". The code is in `krator/sim/town/` (its `README.md` lists each file and
what is wired where). This plan is the design those files follow.

## The design

1. **A rewrite, not a twin.** Each rule of `core/simulation` (governor, spoilage and keeping, money M1/M2, the rota,
   the abstract level, trade between towns) is taken as a rule and rewritten for Godot settlements. No golden-vector
   parity with the JS. The exact JS-parity money twin (443 events matched) is kept as a reference only, outside the
   repo, in the side-session notes folder `money-twin-reference/`.
2. **Containers by kg and m³.** A town's goods sit in real stores: a store, a cart, a caravan's wagon hold what their
   mass and volume allow (`min(cap_kg / unit_kg, cap_m3 / unit_m3)`), as `krator/CARGO.md` says. No rule makes or
   lands goods past a store's room; what does not fit stays with the carrier or is reported as an overflow.
3. **Carriers only.** Goods move between places and towns only on a carrier: a porter, a cart, a caravan, a ship. No
   timer imports, and no goods appearing at a store. A watched town drives its own carriers (Skywatch's carts and
   caravans); `ktown_trade.gd` is the carrier between two abstract towns.
4. **The host keeps its world.** The rules are pure functions and small books on plain data. The settlement keeps
   its places, people, accounts (`krator/items/kmoney.gd`) and ledger, and calls the rules: the governor sets its
   workshops' rates, spoilage rots its stores, the day books read its running totals.
5. **The town nobody is watching.** A town off-screen runs as books (`ktown_abstract.gd`): its people use goods by
   the day, its trades work on the rota, the governor sets their pace, its stores are bounded by kg and m³, and its
   goods rot. It trades with the watched town only by caravan. Jimjam is the first: the royal caravan's load is drawn
   from Jimjam's stores, and what the caravan takes from Skywatch lands there.

## Order

1. Skywatch: governor, spoilage, wages by the hour, cost prices, the rota, Jimjam (written; being tested).
2. Xanadu: its towns on the same modules. The watched town on its own containers and carriers, the others abstract,
   linked by `ktown_trade.gd` or its own caravans.
3. The rest of the JS sim, as opt-in rules in `krator/sim/town/`: building and upkeep, refugees, founding, hamlets,
   herders, seasons, decrees, pilgrims, outlaws and raids, the thieves' guild, expeditions, merchant houses.
