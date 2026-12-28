# Battered Isle and Bè-tõ-pò in Godot, on the open world (plan, 2026-12-02)

The owner, 2026-12-02: *"combining this repo and godot-unity, port battered isle fully, sim and biome, onto the open world
with full Godot and core implementation, with Skywatch-parity host and party yard / Esper combat integrated"*.

Branch `claude/batteredisle-open`: `origin/godot-unity` (bf0ddb260) with `claude/integration-4` (c79d5f65b) merged in. Neither
source branch moves. The scale model's two edit 45s clashed: godot-unity's `edit_545_south_rim_benches.py` (key `edit_545`,
`5.1e45`) is kept, and integration-4's Rim Post volcano edits were re-run on top of it, keyed `edit_545r` and `edit_545b`.

## 1. What it becomes

The native Godot pipeline, as Esper and Guari use it (`openworld/catch-bowl/PLAN-BLUEPRINTS.md`, "Native Godot, no HTML
step"). The data side is made once in node and Python from the core modules and the two builds' `[G data]` fragments. Godot
builds everything from those records and runs the sim:

| Piece | Made by (node / Python) | Data | Godot |
|---|---|---|---|
| The region: the isle, the sound, the Shroudhills shore | `openworld/battered-isle/tools/export_godot.py` (scale model 5.1, 2 km) | `godot/data/battered-isle/` (`height.f32`, `meta.json`, climate) | far ring of the ground (`es_ground.gd`) |
| The site's ground: the worn cone, the Kettle lagoon, the dike jaws, the plug | `settlements/battered-port/tools/bake_ground.py` (Guari's v2) with `BP_SITE` (`src/40-bp-cinder-site.js`) sampled in node | `godot/data/battered-port/ground.json`, `near/mid/wide*.bin` | `es_ground.gd` |
| The town: rim D1-D5, the cove D6-D7, the hoists, the boom, the fleet | `settlements/battered-port/bake_bp.js` (`BP_CITY.buildPlans` on core/city, `BP_EXILE`, `55-bp-hoists-fleet.js`) | `battered-port-laid.json` (`krator-laid-town`) | `battered_port/bp_town.gd` (`eternian.glb` through `KratorMultikitCity`, hoist rigs, lagoon water, vessels) |
| What people walk on round the Kettle: the paths and causeways to the boom towers, the vault's quays, the stairs, the flights up to the hoists' platforms, the steps at the quays, terraces and landings | `settlements/battered-port/bp-shore.js` (in `bake_bp.js`) | `extras.shore`, the lots' `steps`, the hoists' `boardWay`, `footWay` and `headWay`, and the ways `shore:*` and `walk:*` in `battered-port-laid.json` | `battered_port/bp_shore.gd`; a way of class `path` is laid on the ground as it is drawn (`bp_town.gd` `_trodden`) |
| The ways from the streets to each door and standing place, round what stands between | `godot/tools/bake_battered_port_legs.gd` (`KTownFooting.way` on the town as it is built; after `bake_bp.js`) | `battered-port-legs.json` | `battered_port/bp_legs.gd`, walked by `bp_sim_layer.gd` |
| The sim's tune: roles, places, economy, trade lines, factions | `settlements/battered-port/bake_bp_sim.js` (`BP_SIM`, `60-bp-sim.js`, on core/simulation) | `bp-sim.json` | `battered_port/bp_sim_layer.gd` |
| The biome: 25 species, `BATTER_PHYS`, four stations | `godot/tools/export_biome_testbed.py` (batteredisle in `BIOME_CATALOG`); `tests/test-batter-phys.js --golden` | `godot/data/biome-testbed/batteredisle/` | `krator/biome/batter_phys.gd` (the twin), the isle's flora |

## 2. The scene

`godot/battered_port.tscn` / `battered_port.gd`, `extends "res://esper.gd"` as Guari, Solta and Oidong do: the site hooks
(`_site_px` 435,259, `_site_data_dir`, `_site_laid_file`, `_make_town`, `site_title`, `_settlement_polity_id`).

**Skywatch parity** (the systems Skywatch's host has, `godot/skywatch.gd`, `sw_sim_layer.gd`):

- staged load with `krator/load_screen.gd` (sky, materials, terrain, town, crowd, sim, walker, weather, ui, view);
- the town's citizens embodied through `KratorSimCrowd` (no box NPCs), households, beds, schedules, needs, a zero ledger;
- porters and carts as `krator/wheeled.gd` vehicles between the quay, the cave vaults, the hoists and the rim's stores;
- items: a `KInventory` per citizen, porters' loads;
- the trade lines as ships: the four `SIM.trade` lines (`ring:farport_night`, `ring:yonni_strait`, `ring:crook_whalerun`,
  `ring:delta_silkbypass`) arriving through the jaws' throat, docking in the Kettle or the cave vault, hoisted;
- `KNews` (who has heard what), `KUnrest`, `KCrime` (the town's law over the player), prices moving with stock and news;
- interiors: at least the Council of Bare Lintels' hall and a factor's counting house, furnished from the catalog;
- `--perf` and the perf gate Esper's `tests/esper_perf.gd` holds (under 1,200 MeshInstance3D, 2,500 draws, 6M primitives,
  p95 under 16.7 ms on the RTX lane).

**Party and combat** (Esper's: `krator/party/*`, `krator/combat/*`):

- two recruitable heroes on `RECRUITABLE_PC_SPECS` (the Unpainted exiles' wardrobe from `godot_native_peoples.json`);
- the venture: an **Eternal State censorate landing** (a revenue cutter's boarding party come for the Ring's ledgers) fought
  for real near the player through `KPartyCombat` as `es_fight.gd` fights a raid, the sim deciding it when the player is far;
- the fallen through `kcorpses.gd` and `kcaptives.gd`; `KPartyLaw` for looting; the party HUD, inventory and equipment windows.

## 3. Order

1. Merge (done in this branch).
2. In parallel: the region and the ground; the town and the sim's tune; the biome's export and its Godot twin.
3. The scene and the town in Godot; then the sim layer, the party and the combat.
4. Tests: node (`test-bp-town.js`, `test-batter-phys.js`), headless Godot (`battered_port_test.gd`, `battered_port_fight_test.gd`,
   `battered_port_fight_end_test.gd`, `batter_phys_test.gd`), GPU shots and the perf gate on a lane, looked at.

Nothing is pushed or merged into godot-unity without the owner's word.

## 4. Running the tests

Node, from the repo root:
- `node settlements/battered-port/test-bp-town.js` covers the town and sim bakes, overlaps, ways, the yards and the census.
- `node settlements/battered-port/tests/test-bp-ground.js` covers the ground rings against `BP_SITE`.
- `node biomes/batteredisle/tests/test-batter-phys.js` covers the biome's physics against the page.

Godot 4.7.2 headless runs from `godot/`, as `godot --headless --path . --script res://tests/<name>.gd`. The tests are
`battered_port_test`, `battered_port_sim_test`, `battered_port_ways_test` (can every way be walked, and were the ways to the
doors looked up in this town), `battered_port_fight_test`, `battered_port_fight_end_test`, `battered_port_party_test`,
`landing_walk_test` (`-- battered_port`), `batter_phys_test` and `biome_testbed_test`, with `esper_fight_test` and `party_test`
as Esper's controls. In a fresh checkout, run `--import` once first.

The figures need assets that git ignores: the garment pieces (the Battered Isle `bti_*` and the Eternian `etn_*`) and
the kit packs. Link them in from another checkout with
`python3 godot/tools/link_pieces.py --from <checkout> [--from <checkout>]`.
`python3 godot/tools/link_pieces.py --check` lists what the kits name that is missing.
Without them the figure checks say SKIP and name the tool. The rest still runs.

Perf: `godot --path . --script res://tests/battered_port_perf.gd` (a window, the GPU), under `python3 tools/harness.py
lock --lane rtx -- ...` with `KRATOR_GL=gpu`, so timings come from one lane. Each view prints its frame time, then the
frame's split (scripts, physics, the renderer's CPU, the GPU) and the scene script's parts (sim, heroes, host, clock) as
p50/p95. `BP_PERF_PROC=1` switches each script's `_process` off in turn; `BP_PERF_PRIMS=1` hides each root in turn.

On the RTX lane (2026-12-03), every gate passes: p95 8.3 ms (night), 8.7 (stair head), 10.8 (quay), 11.0 (rim avenue),
13.8 (from above, where the GPU is 11.6 ms of it). The scripts were the cost, not the drawing: party and hero figures
were posed twice a frame (`kparty_member.gd` and `player_avatar.gd` now switch the figure's own `_process` off once it is
ready), the host read every citizen five times a second (now once), a hero's post scanned 5,000 citizens a frame (now
cached), and a hero far off or out of view is stepped every fourth frame with his cloth still (`esper/es_heroes.gd`).
