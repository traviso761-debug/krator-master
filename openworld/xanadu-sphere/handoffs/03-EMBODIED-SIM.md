# Xanadu sphere 03: the embodied sim

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X4**. Works on the Sim master's shared sim
(architecture doc, 2c): this session builds Xanadu's **data and embodiment**, not new rules. A rule it needs goes to the
Sim master as a proposed mechanic.

## Goal

The sphere lives at Skywatch's level near the player and stays consistent far from them: named, persistent citizens
with homes, beds, work and meals; porters, carts, caravans and barges moving real goods; a double-entry ledger whose
residual stays 0; every good a physical prop. Far away the same people are abstract rows of the same sim, so walking
into a town finds it as the sim left it.

## Read first

- `godot/skywatch/HANDOFF-2026-12-01.md`; `godot/skywatch/sw_sim_layer.gd` (494 KB: read by function: `_porters`,
  `_porter_unload_task`, `_dispatch_idle_cart`, `_route_cart`, `_cart_bay`, `_spawn_caravaneer_actors`,
  `_update_embodiment`); `sw_item_catalog.gd`; `godot/esper/es_sim_layer.gd` (the smaller copy: **the template to
  start from**).
- `godot/krator/sim_crowd.gd` (`KratorSimCrowd`: `make_skywatch`, `make_oidong`), `krator/wheeled.gd`, the Oidong
  monastery's 1,494-person sim through a 32-slot pool (`godot/oidong/ov_monastery*.gd`).
- `core/region/data/xan-tune.js` (`XAN_TUNE`), `core/region/xanadu-sim.js` if present, `south-join.js` (exports JSON to
  Godot), `core/simulation/PROPOSAL-XANADU.md`, `PLAN-PILGRIMS.md`, `77-sim-6p-pilgrims.js`.
- Skill: `godot-worldbuilding` pitfalls section 19 (embodied sims, split-axle vehicles, rigged beasts).

## Owns

`godot/xanadu/xa_sim_layer.gd` (or per-town layers that share one), the Xanadu crowd factory (`make_xanadu` in
`sim_crowd.gd`), the export of `XAN_TUNE` and the towns' rosters to Godot data, the sim level-of-detail rule, the
Xanadu item catalog entries, and `tests/xanadu_sim_*_test.gd`.

## Steps

1. **One source.** Export `XAN_TUNE` (provinces, dues, Treasury, fealty) and each town's roster to Godot data;
   `ksim_world_polities.gd` reads it instead of its own talents. The parity test (rule 10.5): the JS tune and the
   Godot reading give the same week.
2. **Level of detail.** Full embodiment inside the mounted town (Skywatch-grade: homes, schedules, porters, carts);
   a lighter tier for the next ring (caravans, barges, travellers on the road as bodies); abstract rows beyond. Moving
   a person between tiers keeps their state; a test walks a citizen out of range and back.
3. **Erehwon first,** from `godot/erewhon/`'s existing sim layer up to Skywatch's: named citizens with beds and work
   from 02's furnished interiors, meals, the lake trades, the citadel's household.
4. **Goods move as things.** Porters and carts between works, markets and quays; barges on the lake (Erehwon-Thalaba,
   Kirstabal-Qiblai); caravans on the five routes (the sphere's caravan splines become real trips with cargo).
5. **Pilgrims.** Wire `77-sim-6p-pilgrims.js`'s flows to the Xanadu Pilgrim Circuit (Erehwon → Theodiga → Qiblai →
   Lāiṭwāl → Chorten-Gate, ruling #79) and Longsong; walkers with packs on the roads, lodging at the stops. The rules
   are the Sim master's; the circuit and its stops are this session's data (04 owns the shrines' meaning).
6. **Then the rest of the towns,** one at a time, each passing the peer check before the next.

## Done when

- Ledger residual 0.00000 after a replayed week; 0 box NPCs; 0 ground sleepers; headway ≥ 4.8 m (Skywatch's audits).
- **The Sim master's peer check passes for every Xanadu settlement:** output, consumption and needs per head inside
  the range for its kind, or explained by a ledger entry with its reason. No town works only because it is tuned
  apart.
- A citizen followed for a day in game mode keeps their schedule with the player present.

## Hands to

The Sim master: proposed mechanics and ledger entries. 04: the people, places and goods its society runs on.
Animations (via 09): every action a citizen does without a clip. The master: the knowledge sweep.
