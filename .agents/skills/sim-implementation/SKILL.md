---
name: sim-implementation
description: Architecture, implementation checklist, and bug-prevention runbook for building and auditing core-complete, full-embodied Krator settlement simulations in Godot (`godot/<site>/`) and HTML/JS (`core/`). Activate whenever designing, implementing, porting, upgrading, or auditing settlement sims, NPC crowds, ethnic naming (`KSimNames`/`KNames`), conservation ledgers, citizen needs/work schedules, room occupancy lighting, migratory/flyer nomad camps, or playable ground/flying mounts.
---

# Krator Core-Complete Simulation & Embodiment Runbook

A Krator settlement is **core-complete** only when its economy, demographics, naming, daily choreography, lighting, migratory traffic, politics, and playable interactions are all driven by unified state—never static set-dressing. Use this runbook as the checklist and file-pointer map whenever building or auditing a settlement sim.

---

## 1. Canonical File & Module Pointers

| Pillar | Godot Canonical Modules | JS / Shared Source of Truth |
|---|---|---|
| **Ethnic Naming & Kinship** | `godot/krator/ksim_names.gd` (`KSimNames`), `godot/tests/names/knames.gd` (`KNames`), `godot/tests/names/names.json` | `core/names/40-names-sim.js`, `core/names/names.json` (`sync_core.py`) |
| **Pace, Speeds & Diet Params** | `godot/krator/game_pace.gd` (`KGamePace`), `godot/krator/kparams.gd` | `core/data/params.json`; the town walk is `KGamePace.TOWN_WALK_MPS` (1.43 m/s, the owner's 2026-12-13 rule) |
| **Embodied 3D NPC Crowd** | `godot/krator/sim_crowd.gd` (`KratorSimCrowd` external pool), `godot/krator/player_avatar.gd` (`KratorPlayerAvatar`), `godot/krator/character/kchar_figure.gd` | `core/charactermodels/` (`KChar.activity`, `mpfb_male`/`mpfb_female`) |
| **Seating, Talk & Inspection** | `godot/krator/seats.gd` (`KSeats`), `godot/krator/npc_talk.gd` (`KratorNpcTalk`), `godot/krator/selection_status.gd` (`KratorSelectionStatus`) | `core/host/93-host-inspect.js` |
| **Cargo & Conserved Holds** | `godot/krator/item_catalog.gd` (`KratorItemCatalog`), `godot/krator/caravan_spawner.gd` (`KratorCaravanSpawner`) | `kits/catalog/`, `godot/data/props/trade/` |
| **Polities, Law, News & Unrest** | `godot/krator/sim/ksim_world_polities.gd`, `godot/krator/sim/ksim_polity_hud.gd`, `godot/krator/crime.gd` (`KCrime`), `godot/krator/news.gd` (`KNews`), `godot/krator/unrest.gd` (`KUnrest`) | `core/crime/`, `core/news/` |
| **Party, Combat & Mounts** | `godot/krator/party/kparty.gd`, `godot/krator/party/kmount.gd` (`KMount` ground + 3D flying steeds), `godot/krator/combat/kcombat_bestiary.gd`, `godot/krator/kgame_mode.gd` (`F9`) | Xanadu `06` Party & Mount spec |
| **Standardized Host UI** | `godot/krator/host_ui.gd` (`KratorHostUI` + `register_shortcut` for `Shortcuts ▾`), `godot/krator/interact_prompt.gd` | `core/host/92-host-panel.js` |
| **Reference Settlement Sims** | `godot/mavs_refuge/mr_sim_layer.gd`, `mr_nomad_camp.gd`, `mr_party_mode.gd`; `godot/girder/gi_sim_layer.gd`, `gi_nomad_camp.gd`, `gi_party_mode.gd` | `cities/` |

---

## 2. Demographic, Ethnic & Naming Fidelity (`KSimNames` — Mandatory)

Every person in a core-complete sim—council notables, town & rural citizens, haulers/porters, and visiting nomad band members—**must** carry a deterministic ethnic name from `KSimNames` (`godot/krator/ksim_names.gd`), never `"Citizen #42"` or a bare role string:

1. **Respect Assimilated & Visiting Ethnicities**:
   - Resolve `naming_culture` from the actor's actual heritage, not just the ruling polity!
   - *Example*: Assimilated Quetzal-Izani citizens in Mav's Refuge (`20%` of pop) and Talia-Ford (`35%`) draw `"izani"` names while wearing Izani attire (`people = "izani"`) and holding Beast-Rider tribal citizenship; Yuni Oil Enclave workers draw `"yuni"` names; visiting Silk Factors draw `"izani"` names; Beast-Rider clans draw `"riders"` names.
2. **4-Kin Household Kinship & Gender/Body Parity**:
   - Draw household heads `0` (`"m"`) and `1` (`"f"`), then pass `KSimNames.make_household_kin(father_rec, mother_rec)` when drawing household members `2..k` so patronymics, clan names, and family names propagate across kin.
   - Bind `"body": KSimNames.body_from_sex(sex, idx)` (`"mpfb_female"` / `"mpfb_male"`) so the 3D `KCharFigure` always matches the character's gendered name.
3. **Never Overwrite Personal Names on Dynamic Role Updates**:
   - Store `"person_name": nrec["typed"]`, `"name_gloss": nrec["gloss"]`, and `"name_culture": nrec["culture"]`. When rotating envoy titles or band assignments (`set_nomad_band_pitched`, `_update_band_positions_and_poses`), format `"%s · %s"` using `person_name` (or draw a fresh `KSimNames` record when a new inter-hub band rotates into a pad).
   - Expose `find_actors_by_name(query)` delegating to `KSimNames.find_by_name(...)`.

---

## 3. Strict `0.00000` Double-Entry Conservation Ledger & Pricing

1. **Closed Accounting Equation**:
   $$\text{Opening} + \text{Produced} + \text{Imported} - \text{Exported} - \text{Consumed} - \text{Spoiled} - \text{Stolen} = \text{Closing}$$
   where $\text{Closing} = \sum \text{Holds} + \sum \text{Market Stalls} + \sum \text{Household Pantries} + \sum \text{Nomad Pantries} + \text{In-Transit Convoys/Porters}$. Residual must remain `< 1e-4` (`0.00000` kg and `0.0000` Talents) across multi-day runs.
2. **Storehouse Bin Reservation (`_reserve_out_sections`) & Physical Container Capacity (`CARGO.md`)**:
   - Every good has real mass and packed bulk density (`kg_m3`), and every container, storehouse, cart bed, or vessel hold is bounded by physical volume and strength (`min(cap_kg, cap_m3 * density)` via `KratorItemCatalog.instantiate_cargo(good, kg, ...)`): **never** abstract stock into an unbounded "box of infinite holding", and **never** scale cargo props down (`scale < 1.0`) to represent smaller amounts (draw counted full-size parcels/pieces or lower storage bin heaps, treating bed overflow as an error).
   - Reserve dedicated output bins for every locally produced good so haulers/imports of raw inputs can never starve workshop output capacity (`KratorItemCatalog.instantiate_cargo` updates visual fill height when `hd["dirty"]` is flagged).
3. **Conserved In-Transit Convoys & Porters**:
   - Pack-beast convoys and bridge/tower porters move real `in_transit_stock[good]` between rural/ground holds and central markets at `KGamePace` speeds (`~1.25–1.65 m/s` at `1x`).
4. **72-Hour EMA Scarcity Pricing + `KNews` Bias**:
   - Recompute `dynamic_prices[good]` from `pow(target_stock / stock_ema_72h, 0.55)` plus urgent frontier/shortage `KNews` bias; wire prices into `KUnrest` (`dear:grain`), market barter, and NPC dialogue.

---

## 4. Citizen Needs, Diet Rules & Active Daytime Work Choreography

1. **7 Citizen Needs -> Non-Linear Pain -> Worker Efficiency**:
   - Track `eat`, `drink`, `sleep`, `socialize`, `relax`, `contemplate`, `material` (`0..100`).
   - **Walk `timeScale` Coupling (`secPerMinute`)**: When wiring `SIM.needs` and `SIM.items` (`core/simulation`), pass `secPerMinute = (dayLength / 1440) * walkTimeScale` (typically `3 * 6 = 18`, matching `VC.simSecPerMin` and `isle-demo`), **never** `dayLength / 1440` (`3`) alone—meters fill only after arrival (`minute + tripSeconds / secPerMinute`), so at `3` a `300 m` walk consumes `83` world minutes (the entire meal hour) and triggers a 2-day hunger spiral. Verify every new sim wiring with a 48-hour single-role hourly meter & activity trace before tuning rates.
   - Meal rule: **2 distinct food types = `3x` fill** (anti-monoculture household pantry draw).
   - Appetite rule: **Human appetite stays `1.0x` (`0.452 kg/day`) everywhere**; apply the `0.667` Low-G feed multiplier **only** to beasts/mounts, never humans.
2. **Eliminate Daytime Idle Crowds (Multi-Point Work Circuits + Held Tools)**:
   - **Pitfall to avoid**: Assigning all residents of a hamlet/precinct to random offsets around a village center with `"idle"` clip creates unnatural crowds standing in lanes during work hours.
   - **Required pattern**:
     - Assign every citizen distinct `work_pos` AND `work_pos_b` anchored at real work sites (crop rows, orchard terraces, kraal troughs, barns, smithies, looms, market stalls, salvage yards).
     - Alternate `work_pos <-> work_pos_b` on staggered per-citizen phases (`fposmod(hour * 5.0 + idx * 0.37, 2.0)`) so part of the workforce is actively hauling (`walk_carry` / `walk_sack`) while the rest performs trade-specific animations at stations!
     - Drive `_work_clip_and_prop(trade_key, act, seed, is_porter)` + `_sync_worker_prop(e, prop_spec)` on `KratorSimCrowd` pool entries:
       - `"farm"`: `dig` / `ual_plant` (`hoe`), `ual_harvest` (`sickle`), `ual_water` (`bucket`), `pick_fruit`
       - `"smith"`: `hammer_anvil` / `ual_repair` (`hammer`), `forge_pump_bellows`
       - `"salvage"` / `"quarry"`: `quarry_pick_face` (`pickaxe`), `axe_chop` (`axe`), `ual_repair` (`hammer`)
       - `"herd"`: `ual_water` (`bucket`), `sweep`, `pick_up`, `ual_carry`
       - `"market"`: `talk_open`, `give`, `take`, `ual_pickup_table`
       - `"craft"`: `craft_bench` / `ual_repair` (`hammer`), `saw`
3. **`0` Off-Bed Sleepers & Occupancy-Driven Room Lighting**:
   - Stagger `3` shifts (`~85%` day, `~15%` night watch/bakers/herders). Every `SLEEP` actor snaps within `< 0.45 m` of an assigned indoor/tent `bed_pos` (`off_bed_sleepers() == 0`).
   - Drive window/room lights (`sync_room_occupancy_lights`) with **warm amber (`~2500–2700 K`)** glow ONLY when a room has `awake_occupants > 0` during dusk/night/eclipse; rooms where everyone is asleep or away turn dark (`lit = false`). Never use cold blue night windows.

---

## 5. Embodied Nomad & Aerial Flyer-Band Lifecycle

1. **Rooted vs Inter-Hub Archetypes**:
   - Mix **Rooted local bands** (bound to `home_hub`, short local grazing/salvage sorties, returning to their customary pad) and **Inter-Hub migratory bands** (longer circuits linking regional hubs and rotating visiting caravans).
2. **Visible Rider Embark/Disembark & Staged Camp Setup/Takedown**:
   - Attach a culturally dressed seated 3D rider (`KCharFigure` in `"sit"` + `seat_legs("sit")` at `Vector3(0, saddle_y - 0.48, saddle_z)` with `set_process(false)` after initial pose bake) on every flyer mount, visible while airborne (`"arriving"` / `"departing"`) and hidden upon dismount!
   - Run the full 6-state slot machine (`mr_nomad_camp.gd` / `gi_nomad_camp.gd`):
     1. `"arriving"`: Approach along trail or 3D sky glide (`fly_soar` -> `fly_flap` landing flare) with rider visibly seated.
     2. `"claiming_setup"`: Rider dismounts at Hangar Bay / tether; embodied `nomad_members` spawn at the bay and walk to `pad_pos` (`"CLAIM"` -> `"SETUP"`), sequentially revealing `brazier_node` (`0.20`) -> `main_tent_node` (`0.50`) -> `side_tent_node` (`0.78`) -> `cargo_holder` (`0.92`), unpacking conserved rations (`imported -> nomad pantry`).
     3. `"pitched"`: Camp life, conserved barter (`_execute_band_trade`), diplomacy (`N` HUD), market walks, `0` off-bed sleepers.
     4. `"striking_boarding"`: Reverse takedown (`cargo` -> `side_tent` -> `main_tent` -> `brazier`) while members pack (`"STRIKE"`) and walk back to Hangar Bay / tether to embark (`pantry -> exported`).
     5. `"departing"`: Rider visible back in saddle; flyer banks out into the sky / caravan marches down trail.
     6. `"away"`: Off-map foraging or inter-hub transit; `[U]` War-Muster recalls all berths simultaneously.

---

## 6. Fauna Grounding, Playable Ground & Flying Mounts, and Standardized UI

1. **Grounded & Lively Fauna**:
   - Align ground/kraal beasts to terrain slope (`_aligned_ground_rot`) and cycle strolling/grazing/calling animations—never leave herds frozen or pitched forward.
   - Perch flyers on solid roost bay decks (`bay_deck`), never teetering on narrow launch spars; note `br_nightwing_bat` hangs upside-down in `idle_perch` (`y = -1.37..+2.47 m`) and must be lifted `+1.45 m` under roost rafters!
2. **Playable Ground & Flying Mounts (Both Host `[E]` & `F9` Party Mode)**:
   - Register all regional ground AND flying mounts (`br_quetzalcoatlus`, `br_wingclaw_archaeopteryx`, `br_nightwing_bat`, `br_giant_dragonfly`) in `KCombatBestiary.FAUNA` and `KMount.SPECIES` (`"flying": true`, `fly_alt`, `fly_flap`/`fly_soar` gait selection, banking roll).
   - In the Host controller (`mavs_refuge.gd` / `girder.gd`), support `[E]` mount/dismount on `mountable_beasts` with 3rd-person `avatar_rig.sync_mounted(...)`, `Space` takeoff/climb, `Q`/`Ctrl` descent/landing on any deck or terrain, and `WASD + Shift` soaring/galloping.
3. **Interaction, Quests, Locks & Loot on the Shared Contract (2026-12-17; `krator/interact/README.md`)**:
   - A town's [E] things are providers on its host's `KInteract.Picker` or `KInteractable` children, never a new picker; gates read the actor's `KInventory` (strength, lift, an item).
   - Loot is `KLoot.fill(inv, table, KLoot.seed_of(world, container, i))`: seeded by what it is for, bounded by the inventory, the overflow reported and left in the container (CARGO.md). A quest's money moves through the host's `KMoney` books from `KQuestRun.on_reward`, never minted by the quest; its "carry: N kg of <good>" needs are checked against the inventory's kilograms.
4. **Standardized UI & Complete `Shortcuts ▾` Menu**:
   - Every keyboard shortcut handled in `_unhandled_input` MUST also be registered via `host_ui.register_shortcut(...)` so it is both discoverable and clickable in `Shortcuts ▾`.
   - Keep `KratorSelectionStatus` non-overlapping below `HostPanel` on all viewport heights.

---
- **Bound flight in velocity** (Skyroost's rider, 2026-12-17): fade the outward part of the speed over the last 90 m, push
  back in, cap the height. Expose `step(dt, in_vec, climb, run)` so a headless test can mount, fly at the wall, climb to the
  ceiling, land and dismount; check for a floor before putting the rider down beside the mount.

## 7. Mandatory Verification Gates Before Shipping

1. **Compile Gate**: Run `Godot --headless --path godot --script <touched.gd> --check-only` on every edited script (`0` errors).
2. **Headless Sim Invariant Suite (`godot/tests/<site>_test.gd`)**:
   - Assert `ledger_report.max_residual < 1e-4` (`0.00000` kg & Talents) after multi-hour/day stepping + barter + theft + nomad cycles.
   - Assert `off_bed_sleepers() == 0` during sleep hours (`02:00`).
   - Assert ethnic `KSimNames` coverage across citizens, assimilated minorities, porters, and nomads (`find_actors_by_name` non-empty).
   - Assert active non-`"idle"` daytime worker clips, staged nomad camp transitions, working elevator roofs/cables, flora keepouts (`0` trees in pens/buildings), and playable flying mount takeoff + dismount.
3. **Locked Vulkan Forward+ Visual Audit**:
   - Render key daylight, night-occupancy, kraal, river, roost/lift, worker, and flight views under `python tools/harness.py lock --lane rtx '--' ...` and inspect every PNG with `read_file` before committing.
- **Step the test's clock at `KGamePace.game_min_per_s()`, never a rate of its own**, and print the share of each act's hours
  people spend at its place. Skyroost passed at 6x while its farmers made 8% of their meals at the game's 20x.
