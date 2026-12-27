# Hand-off 06: game mode, the party in the sphere, fights on the road (milestone X3)

Sub-session 06, 2026-12-03. Branch `claude/xs06-game-mode-fdf45f` (cut from `godot-unity` bb1a067f7 + 5dcc6d725),
not pushed. Brief: `briefs/06-brief.md`; area: `06-PARTY-COMBAT-MODES.md`.

## What is done

| Step | Where | Proof |
|---|---|---|
| 1. One dev/game toggle for any open-world scene | `godot/krator/game_mode.gd` (`KGameMode`, F9, `--mode=game|dev`); Party Yard (`party_yard.gd`) and the coarse sphere (`xanadu_sphere.gd`) on it | `tests/game_mode_test.gd` 25/25: two Party Yards stepped side by side on a fixed dt, one toggled twice (also mid-fight), equal digests; negatives: an `on_change` that moves the party, a held clock |
| 2. A party of Xanadu people at a town of the sphere, walking its ground and roads | `godot/xsphere/xs_towns.gd` (stand-in town table in 01's row shape), `xs_party.gd` (the Party Yard's KParty, KPartyCombat, KPartyLaw, KCaptives, PartyHud; road graph over `meta.routes`; floating-origin frame) | `tests/xanadu_party_test.gd` 58/58 with 01's table, 57/57 on the stand-in |
| 3. Fights the sim rolls on the road | `xs_encounters.gd` (the interface, stand-in Tin-Skulls BF-07), `xs_world_sim.gd` (clock, KNews, KCorpses, ledger, town bearers), `xs_party.gd` `begin_fight` / `_finish` | same test; GPU shots below |
| 4. Hazards and weather in fights | the fight's air from the sphere (`temp_c_at`, dust when the weather is dust); a Tin-Skull's wax pot thrown as `KPartyCombat.incendiary` (KHazardWorld fire) | same test (`wax_fire` off is the negative) |
| 5. Hire, bounty, trade, talk, petition | named hooks only in `xs_party.gd` (`hire`, `take_bounty`, `trade`, `talk`, `petition`): each says it waits on 04's records and changes nothing | same test (hooks present, change nothing; negative) |

Regression, headless: `xanadu_sphere_test` 20/0, `party_test` 46/0, `party_combat_test` 38/0.

GPU shots (RTX lane, Vulkan Forward+, RTX 5060), inspected: `tests/xanadu_party_shot.gd` (`XS_PARTY_OUT=<stem>`),
copies in the shared notes folder `xs06-shots/`: leaving Erehwon; on the Qiblai road; a sim-rolled fight (four
Tin-Skulls 5 km from Gihon on the Qiblai trunk, day 3 about 22:00, the wax pot's fire); after it, the party halted by
the fallen, the outcome on the world line ("Tin-Skulls on the road 5 km from Gihon: beaten off by a party of
travellers, 1 of theirs dead and 1 struck senseless").

## The hook for 01 (`xanadu_open.gd`)

1. In `xanadu_open.gd`'s `_ready`, after its world is built, call `KGameMode.attach(self, ...)` (`godot/krator/game_mode.gd`, the one shared copy): `game_mode = KGameMode.attach(self, {"dev": [<dev panels, tuner>], "game": [xs_party.hud], "dev_camera": <fly cam>,
   "game_camera": xs_party.cam, "on_change": <spawn the party the first time; xs_party.draw_near(game)>})`.
2. `XsParty.setup(host, world_sim, towns)` asks the host for: `meta` (with `routes`), `px_to_world(px, py)`,
   `drawn_height_at(x, z)` (the drawn mesh, not the grid), `coast_c_at(x, z)`, `temp_c_at(x, z)`, `current_weather`.
3. The town table: `XsTowns.table(host)` (`godot/xsphere/xs_towns.gd`) reads 01's `res://data/xanadu-sphere/towns.json`
   (commit f4bd6c16e on `claude/xs01-terrain-d60096`; not copied here, it comes with 01's branch) and falls back to the
   stand-in while the checkout lacks it. Each pin goes through the host's `px_to_world(pin_px)`, not 01's `x, z`:
   01's frame (px 960,1540) is the coarse sphere's world (box origin px 744,1272) shifted by (-432000, -536000) m;
   the test checks the shift is one constant for all 39 rows. `seat_m` is kept as `seat_y` but nothing stands on it
   (feet use `drawn_height_at`); `sim_id` is THE town's key for encounters, news and burial: 01's final table (f4a8ebbfb) gives each town its own id (Erehwon `s57bkv9741`, the city, with `parts` [xan.citadel, xan.dome]; Gihon [xan.gihon.fort]). `tune_id` is never read; the stand-in uses the same rule. `polity` is 01's `polity_node`. Tested on f4a8ebbfb's table: 58/0.
   Tested both ways: 58/0 with 01's table in the checkout, 57/0 without.
4. **One floating origin, 01's** (the coordinator, 2026-12-03). The swap at the merge is one line in
   `xanadu_open.gd`, after `xs_party.setup(...)`:
   `xs_party.follow_origin(region_ground, Vector2(432000.0, 536000.0))`
   (`region_ground`: 01's `krator/xa_region_ground.gd`, with `origin`, `rebase_to` and `rebased`; the vector is 01's
   scene zero in the party's frame). From then on the party's own rebases (march, idle, ride, going ashore) ask 01's
   ground, 01's `rebased` moves the party's nodes, and the party's frame node stays at zero (01 moves the world under its
   anchor). The coarse sphere keeps the party's own origin as the stand-in. Tested with a stand-in ground that snaps to
   64 m (`tests/xanadu_travel_test.gd`, "one origin").
5. **Which frame each record uses.** World frame = the coarse sphere's (box origin px 744,1272); 01's scene frame =
   world - (432000, 536000) m.
   - World frame: town rows' `pin` (through `px_to_world`), the road graph, `march` waypoints, `leader_world()`,
     encounter positions (`at`), ledger and news `at`, the ride's `track`, `stops[].pier`, `KRide` poses, `relic_teleport`'s `to`.
   - 01's scene frame: 01's `x, z` in `towns.json` (kept on each row as `xz01`; nothing places by it).
   - The party's local frame (world - `origin`): every node under `xs_party.frame` (members, foes, the ship, hazards,
     the fallen), `KParty.things[].pos`, the members' paths, `_ship_t`.
   - Pixels: `pin_px` and the sources' `along` (through `px_to_world`).
6. In game mode route input to `xs_party.handle_input(ev)`. Step `world_sim` and `xs_party` through the clock every frame:
   `game_clock.advance(delta, step_world)`, then `xs_party.view(delta)`. The coarse sphere's `_process` shows how.

## Not verified / not done

- **Riding is wired** (2026-12-05; section "Riding" below). Not done: a beast's own needs (fodder, water, rest), mounts in
  a save, a rider walked by hand (first person) at the beast's pace, an astride clip (a seated rider plays `sit`), a mounted
  charge or a height bonus (none: a strike from the saddle is rolled as on foot).
- **Esper is not on KGameMode** (Party Yard and the sphere are); one `attach` call in `es_host.gd` when wanted.
- **Esper is not on the shared clock** either (same `attach` call, with `"clock": {}`).
- Save/load was out of pass. The ferry's route is drawn on the coarse sphere's water (1 km cells); on 01's town table it
  calls at 22 stops (438 km, about 21 h a round), on the stand-in at 3.
- **Looks**: the coarse sphere ground (4 km triangles; its shader glare reads like water at the party's scale) is 01's;
  the coarse 110x caravans and watercraft are hidden in game mode (they write `global_transform` and break under the
  floating origin); the burning-ground mark is a dark disc.
- The floating origin is a stand-in for 01's world stream.
- Temperature in a fight is the export's mean for the place, not the hour's.

## Proposed mechanics (for the Sim master; each behind a switch)

| Switch | What | Numbers |
|---|---|---|
| `standin` (`xs_world_sim.gd`) | the Tin-Skulls on the Gihon-Qiblai-Strongbow trunk and the Catch's rim | per hour 0.12 within 3 km of the stretch; band 3-5; skill 0.55; stats (melee 54/46, dodge 50, toughness 52...); outfits 2x `bf07_tin_skull_mimic`, 1x `bf07_godsgate_scrap_sniper` |
| `wax_fire` | a Tin-Skull throws a wax pot | once a fight, after 5 s, from within 18 m, lands 2.5 m off its target |
| `burial` | a town's bearers take the dead on its ground | fetched after 90 game min, buried (friend) or the pit (enemy) by 240 |
| (in `xs_party.gd`) | a fight's end | the band flees when every foe is past 70 m for 4 s; a fight times out at 180 s; outcome words beaten_off / overrun / broke_off |
| (in `xs_world_sim.gd`) | the news of it | kind `bandits`, weight 0.5, tone -0.2 (beaten off) or -0.4, power -0.3 / +0.3, 10 days, learned at the nearest town |
| `clock.day_real_min` (the Sim master's registry, `core/simulation/params/params.json`, read through `godot/krator/game_pace.gd`, KGamePace, a thin adapter that falls back to these values until `claude/sim-master-1203` is merged) | the base clock | a game day in 48 real minutes at 1x (half a game minute per world second; it was a game minute per real second). The day starts at 08:00. The sim reads it as `rate` |
| `clock.steps` | the player's clock (D12) | pause, 1x, 2x, 5x. Space pauses, `=` and `-` step up and down, plus a HUD row. KGameClock reads it |
| `travel.run_ms`, `travel.walk_ms` | the party's pace | **Run by default** (the owner, 2026-12-04): a member on the move runs everywhere, in towns too, at base 4.4 x (1 + 0.25 x (athletics - 50) / 50) x (1 - 0.25 x burden). That is 3.3 m/s at athletics 0, 5.5 at 100, and 3.3 fully laden at 50; never above 5.5, and below 3.3 it trudges (1.1). ONE PACE (the owner, 2026-12-04; the Sim master 3d7908894): these are the speeds a body has in a scene too: `KPartyMember` and `KFightBody` read WALK from travel.walk_ms (1.9), RUN from travel.run_ms base (4.4) and RUN_OVER from movement.run_over (6 m), all through KGamePace. Walking (1.9) is the player's toggle: R for the selected characters, the HUD's Walk button for the whole party (`xs_party.toggle_walk`, `travel_mps`). Past the load limit a member trudges whatever the toggle says. In a fight the combat code's speeds apply; aboard, pulling a cart or sneaking, a member keeps its own pace. Switch `xs_party.overland` |
| `encounter.standin_per_h` | the stand-in's odds | A STAND-IN, flat: 0.12 an hour, only where the registry or `danger.json` is not in the checkout (`danger_rule` is on) |
| `encounter.rule`, `.kinds`, `.party` + `danger.json` | encounters by region danger (the owner, 2026-12-04) | `godot/xsphere/xs_danger.gd`, the GDScript twin of `KPARAMS.encounterRate` (8cfcc8b79). The meeting rate per game hour: groups / area x 2 x sight width x sqrt(v_party^2 + v_group^2) x activity[hour] x engage x min(1, size / (party x nerve)), and p = 1 - exp(-rate). It is summed over the danger sources whose ground the party is on (`xs_world_sim.danger_fn`) and is the Tin-Skulls' `roll_fn`. SIGNED OFF by the Sim master (a2e2030d6): `danger_rule` is ON. The party gives its size, stealth (a STUB, 0) and speed (`xs_party.encounter_ctx`). **The rule's ground is world km** (the scale model's: kmh, along, reach_km): `xs_world_sim.compress` (at) -> world m a ground m (1 on today's 1:1 sphere; on 01's compressed ground travel.compress.far, 30, out, 1 inside a town's 0.5 km apron) scales the party's speed and the reach gate's distance before the rule; wire it to 01's ground when that lands. The hour is floored, as the JS. `tests/xanadu_danger_test.gd` 16/0: parity against the Sim master's golden (`res://tests/sim/golden-parity.json`, encounter.rows, 28 rows, worst 1e-14) when `sync_core.py` has copied it, else 8cfcc8b79's pinned rows; the compression, with a negative. `danger.json` reaches Godot when `sync_core.py` copies it to `res://krator/sim/danger.json`; until then the stand-in stands |
| `travel.trudge_ms` | the trudge | 1.1 m/s (the registry, at labour 1). Taken when the run falls under its floor (4.5), and past the load limit (the owner) whatever the toggle says |
| `travel.labour` (not read) | needs on the march | 0.6 running, 0.3 walking: for when the sphere's party has needs |
| `on_event` | the drop-back | an encounter, arriving, boarding, going ashore drop it to 1x (`"normal"`) or pause it (`"pause"`), the player's option |
| `fight_cap` | a fight's speed | no faster than 2x while a fight is on, whatever the level set |
| `max_sub` | the step | the world stepped in sub-steps of at most 0.25 s at any speed (5x: 20 a frame at 60 fps) |
| `max_frame` | a slow frame | a frame advances at most 0.1 s of real time: a frame slower than that slows the world instead of spiralling into ever more sub-steps (the ferry shot stalled on it once) |
| `SPEED_MPS`, `DWELL_GAME_S`, `ACCEL_S` (`xs_ride.gd`) | the lake ferry | 7 m/s of world time, half a game hour at each stop (60 world s), 20 s to gather way and to take it off. The round starts at Erehwon, nearest stop first, then 2-opt. The ride runs on the sim's `world_s`; waits are said in game time |
| `QUAY_M` | where it calls | a town within 4 km of the lake's water has a quay |
| `medium` (`xs_encounters.gd`) | whose risk | a source is `"road"` or `"water"`; a party aboard rolls the water's only. No water source ships yet: the test adds one |
| (in `xs_party.gd`) | after a fight on the march | the party halts until the player says go on (N) |
| `travel.mount` (new, STAND-INS) | a beast's pace | horse walk 1.8, run 4.0, in a fight 6.0 m/s; yak 1.3, 2.6, 4.0 (`KMount.GAIT`, read through KGamePace). A rider goes at it whatever her athletics or pack |
| `travel.labour.mount` (new, STAND-IN) | a rider's needs | 0.15 (half a walk's), `xs_party.MOUNT_LABOUR` until the registry has it |
| `items.mounts` (new, STAND-INS) | a beast's price | horse 6000 units or 3 Dagod's Tokens; yak 4000 or 2 (`xs_party.MOUNT_PRICE`). Hiring takes nothing yet: the days are kept in `hire_book` (from, to, where given back, or lost) for the price to be set |
| (in `KPartyCombat`) | a blow on a ridden beast | reaches its rider at the open-seat walker's odds (CREW_HIT_OPEN 0.3, CREW_HIT_SHARE 0.6), on a leg |
| (in `KMount`) | a beast's girth | horse 0.9 m, yak 1.0 m: added to a strike's distance for and against a rider or her beast (KCombatAI.girth_of; the director) |
| (in `xs_party.gd`) | the ferry and beasts | the lake ferry takes no beasts (a STAND-IN rule): give back the hired, stable the party's own (H), fetch them at that town later |

No combat, morale or needs number of KPartyCombat was changed; a fight with no beast in it is fought as before (girth 0).

## Content gaps (for 09)

- A throw clip and a wax-pot projectile (the pot is the incendiary's fire only); its cue.
- A bury clip and a grave marker; the party's B buries by record.
- Town bearers as figures (records only now: 03's).
- Samyu's talk lines for the road (the `said` hook prints plain lines).
- Tin-Skull camp props for their sub-camp on the Qiblai road.
- A lake ferry: **the Xanadu long-tail ferry (`xanadu_longtail_ferry`, Godot-native, `krator/xa_longtail_ferry.gd`, the props
  session `props-longtail`'s 2f1a51067, after the owner's Thai long-tail references) is the party's ride**: `XsRide.HULL`, its
  deck `XsRide.DECK` (x +-0.95, z +-2.25, y 0.10), the gangway on side +1, the hull's pivots stepped by
  `RideCars._step_watercraft_hull` from `XsParty._place_ship`. **The drive is the stern sweep** (the owner, 2026-12-04):
  `XsRide.HULL` is `xanadu_longtail_ferry_sweep`, the engine build (`xanadu_longtail_ferry`) kept for others. The Sim master
  (2026-12-04): a ride goes at its vessel's own speed_mps, `XsRide.hull_speed` on (the sweep 3 m/s; SPEED_MPS 7 only the
  fallback). Its time is the foot's rule: the DRAWN track at that speed in real seconds (`XsRide.leg_s`), so on 01's
  1:30 ground a world km takes a thirtieth as long, ride or foot alike. The Lake Erehwon round on 1:30 ground: 28.0 real
  min at 1x (5.6 at 5x), 14 game h; on the 1:1 dev sphere 12.1 real h (a dev view, not a game case).
  The registry (8574789a3): `KGamePace.RIDE` (travel.ride, its fallback_ms SPEED_MPS) and `RIDE_LABOUR` (travel.labour.ride
  0.1, a passenger near rest). NEEDS THROUGH TRAVEL (the coordinator, 2026-12-04): `XsParty._step_needs` raises each
  member's needs every frame step by its gait's `travel.labour` (`gait_of`: run, walk or sneak, trudge or cart, ride
  aboard, idle standing at 0), in game hours; none in a fight; `travel_needs` the switch. A member not yet enlisted keeps
  its meters on a stand-in (`needs_stats`), handed to its fighting stats when enlisted (begin_fight, the ability bar):
  enlisting outside a fight would hand its pace to its stance. Thirst a game hour: idle 5.0, ride 5.4, walk 6.2, run
  7.4, trudge 9.0. Wounds, stamina and poise stay `pass_hours`' (camp).
  OARSMEN (the owner: "give it some oarmen"; props-longtail 35eb82627, cherry-picked): three Xanadu scullers on the
  sweep's `rowers` seats (`XsParty._seat_rowers`), held at the hull's row clock every frame in `_place_ship`. The party
  stands on the mid-deck clear of them (the RTX bow shot). Its standing pose is the shared `idle` clip (a lean, a hand on
  the hip), the same ashore; `sit_floor` aboard was tried and dropped (its hips half a metre over the deck; it sits on
  the ground since 2026-12-25, `krator/character/kchar_ground.gd`, and has not been tried aboard again). GAP: a
  cleaner standing idle (the animation owner), or bench seats in the hull for a seated party (props).
- FAR-FIELD VILLAGES HIDDEN IN GAME MODE (the coordinator, 2026-12-04): `krator/xanadu_sphere_populator.gd`'s lakeside
  villages are boxes 180-320 m across on the unscaled height (raw_height_at); from the Erehwon quay one wall filled a third
  of the ferry's bow shot. `xanadu_sphere.gd` hides Villages_Walls, Villages_Roofs and Villages_Jetties in game mode
  (`_show_villages`, on a mode change and after each populate_subregion); dev mode draws them. 01 brings them to house
  scale on the drawn height; then set `game_villages` true. The sphere's lake traffic on Erehwon and Gihon still runs the Xanadu Bullion Carrack
  (`xanaduCarrack`, bound in `RideCars.WATERCRAFT_SPECS`), the interim hull. **The owner (2026-12-04): the real thing uses
  Xanadui watercraft**, never another culture's. Still wanted: a crew (figures) and the ferry's cue (engine or sweep,
  hull, the call at a quay).
- Quays, piers and a gangway at the lake towns: boarding places the party on the deck from the shore.
- The lake's raiders: a `"water"` encounter source with its band, outfits and boats (03's band, 09's look).
- More rides: a Lake Gihon ferry, caravans (KCAMP's land carriers) and the Ancient Transit as ride sources of the same
  shape.

## Travel (D12, the owner's rule)

- **The clock** (`godot/krator/game_clock.gd`, `KGameClock`): one shared control beside KGameMode; a scene takes it with
  `KGameMode.attach(host, {"clock": {}})` and steps its world with `clock.advance(delta, step_world)`. Party Yard and the
  sphere are on it. `march_skip` is gone: a march at 150x is the same walk, stepped, as at 1x
  (`tests/xanadu_travel_test.gd`: two spheres, equal digests).
- **Hitching a ride** (`godot/xsphere/xs_ride.gd`, `XsRide`): the Erehwon lake ferry as a KRide-shaped source
  (`track`, `timeline`, `cars`, `stops`), posed by `KRide.car_pose`. G at a lake town: down to the quay, wait (speed up),
  aboard when it stands in, G again to get off at the next stop. A fight aboard is fought on the moving deck.
- **The one teleport** (for 04 and the Sim master): `xs_party.relic_teleport(item, to)`, off (`relic_teleport_on`),
  callable only with an item record carrying `relic_teleport: true`, and not built. 04 makes the relic; the Sim master
  sets its cost and the switch.
- **What the defaults make of a trip** (for the Sim master): a 55 km gap at 6 m/s takes 9,200 world seconds. That is
  2.5 real hours at 1x, 30 real minutes at 5x, and 76 game hours (3.2 game days). The owner's 1.5-2 days wants about
  half that: the space between towns (01's parameter), a faster run, or a slower day. Each is one number in KGamePace or
  01's table. The encounter odds are per game hour, so a party covers 720 m per game hour at 6 m/s (4.9 km before). The
  stand-in's 0.12 per hour now meets about 7x more bands per km of road; the Sim master sets the odds.
- **Game time everywhere**: the dead (KCorpses), the bearers, the hour's encounter roll and news run on the sim's
  `clock_min`; distance and real time enter only through `KGamePace`. The sphere's party has no needs yet (KParty
  keeps none); when they come they step on `clock_min` too. A fight's stamina and bleeding are KPartyCombat's, in world
  seconds (a fight is capped at 2x and runs in real bodies' time). The tests assert in game time (`xanadu_travel_test.gd`: the
  sim's clock equals world time x the rate; the crossing's game hours equal its world time x the rate).
- Fixed on the way: `spawn_at` loads KItems (`KCombatUses.ensure_items`) before it hands out the kit, so the first
  party's items stack like every later one's.

## Known failures not chased

`seats_test` (4) and `godot_native_kits_test` (2) on the base; `kchar_skirt.gd:846 !is_inside_tree()` when
`KParty.add_member` spawns a figure (prints, does not fail); RID leak messages at headless exit.

## Learned (for the knowledge sweep)

Written into `godot-worldbuilding/references/pitfalls.md` section 28 (`.claude`, `.agents`, `.codex`):
one dev/game switch proven by side-by-side digests; drawn ground vs the height grid (343 m); the floating-origin frame
with `y = 0` and idle rebase, and nodes writing `global_transform` breaking under it; hour-and-cell hashed encounter
rolls; halt the march after a fight; band outfits by `preset_kind "pc"` and tier; the fallen are `KCaptives`'; a new
`class_name` needs `--import`; heredoc `"\n"`.

## Fixed on the way (2026-12-04)

- The lake drew no water in game mode. Two faults: `xanadu_sphere.water_y_at` left out `terrain_root`'s vertical
  exaggeration (the ferry floated 218 m over the drawn lake), and `catch_bowl_water.gdshader` read its coast and climate
  maps at the camera's render-frame position, so with the sphere drawn at -origin it sampled the coast 194 km away, found
  land and discarded the lake. Now `water_y_at` scales as `drawn_height_at` does, and the shader takes
  `cb_frame_from_model` (the sphere sets it; the Catch Bowl keeps it off) and `salt_below_y` (the sphere's lakes are
  fresh; the Catch Bowl keeps its -350 m). `xanadu_travel_test` checks the ship against the water mesh's own triangles,
  with a negative.

## The Sim master's rulings, wired (2026-12-04, c41bdb6ee and 3d7908894 on claude/sim-master-1203)

All read through `KGamePace.read` (kparams.gd when it is on the line; the registry's values as fallbacks till then):
- One pace: `KPartyMember` and `KFightBody` WALK = travel.walk_ms (1.9), RUN = travel.run_ms base (4.4), RUN_OVER =
  movement.run_over (6 m; the member's was 9, the fight body's run 4.2). The overland run 3.3-5.5.
- sense.notice_m (14): `KCombatAI.AGGRO_M`, `KPartyLaw.SEE_M`.
- `KPartyLaw`'s held day is a game day on the clock (`DAY_S` = clock.day_real_min x 60; it was 6 s).
- One day for every scene, 48 real minutes at 1x: `sky.gd` `day_seconds`, `hazard/states/breath.gd` `DAY_SECONDS` (both
  4320 before), `catch_bowl.gd` and `ehighlands_world.gd` (their clock rate now a step on the 48-minute day; the Catch
  Bowl's default play speed 1x, it was 60).
- No scene's own crime reach or sentence: `party_yard.gd`, `esper.gd`, `bp_sim_layer.gd`, `sw_sim_layer.gd` take
  crime.arrest and crime.jail as they are (Skywatch's line no longer says "for running" of a quiet arrest).

## New Game and Load Game (the owner, 2026-12-04)

The home screen's menu bar has **New Game** and **Load Game**:
- **New Game** opens the character creator in New Game mode (`KGame.creating`, or `--new-game`): a fresh draft, the
  **Pick Origin** panel over it (`krator/origin_picker.gd`: each origin's text, starting location, gear and stats; Choose),
  then a strip at the bottom (Change Origin (O), Begin). The look (people, ancestry, face, build) is the player's; the
  origin sets the clothes, the stats and the kit, and stays applied whatever body or people is picked after.
- **Begin** writes the game (`krator/kgame.gd`: `user://saves/<slot>.json`) and opens its place through the gallery's
  loader (entry `game:<slot>`). **Load Game** lists the saves, the newest first.
- Origins are data: `godot/data/origins/origins.json` (`krator/korigins.gd`). The first is **History Monk Novice**:
  the owner's text word for word; any people; the novice's shirt, wrap skirt and sandals (`order_{m,f}_novice_*`,
  `order_{m,f}_sandals`); low stats (martial arts 32, strength 40 ...: a preset's `stats` replace the build's in
  `build_combat_spec_from_preset`, only for a preset that has them); a **white belt** (a new item, `rank: novice`), 4
  bandages (Tend wounds), 3 trail rations, 2 bread, a full waterskin (6 draughts); starts at Longsong (`oidong.tscn`,
  station longsong) just inside the ward's outer gatehouse, facing up the avenue to the rock (monastery-sim.json `w48_0`);
  objective "Talk to Brother Tenzin".
- In the place (`krator/kgame_session.gd`, made by `oidong.gd` when `KGame.for_scene()` gives a game): the player is
  the party's one member (Esper's `_make_party("", preset)`), the kit in the inventory (a load: the saved inventory),
  the opening text once (Begin / Enter), the objective top right of centre, **F5 saves** (inventory, where she stands,
  the hour and day, the waterskin).
- Esper on the way: `_make_party` and `_step_party` run with no town sim (Oidong has none). The first-person camera
  stays at feet + 1.62 m with her own figure not drawn (the session sets `own_body = false` and `set_first_person`:
  the first shots showed her lips and lids from inside her head).
- Tests: `tests/new_game_test.gd` 51/0 (negatives: unknown origin, no origin no Begin, not-a-game files and records,
  a gallery page is no game, a load gives the saved inventory not a fresh kit). Shots: `tests/new_game_shot.gd`.

Gaps (proposals, not built): Brother Tenzin is in Longsong now (below). The white belt, bandages and rations have no inventory thumbnails (placeholder squares). Only the
Oidong scene starts a game so far (a new origin elsewhere needs its scene to make a `KGameSession` the same way).

## Brother Tenzin and Traveling Phil (the owner, 2026-12-04)

**Brother Tenzin** (an origin's `npcs`, `data/origins/origins.json`): a senior monk, Master of Novices, standing on the
ward's avenue about 16 m up from the novice's start (monastery-sim.json `w47_5`, page frame [-3, -7.5, -172]), facing
the gate. His figure is a KParty member no party steps (the session does); his talk is the shared talk window
(`krator/npc_talk.gd` `extra_npcs`; the session makes its own where the host has none). E within 3.5 m talks (the
session takes E before the monastery's own E). An origin NPC's `talks` are keyed by objective: the first whose
objective is open is said; heard to its LAST line (not closed early) it marks its `done` objective done and opens
`next` ("At dawn, meet Brother Tenzin at the training ground for your first lesson"), redraws the corner and saves;
then his after-line ("Dawn, novice ..."). The lines are mine, for the owner to change in the json.
Not built: the dawn lesson itself (the training ground, Tenzin there at dawn, what the novice does), Tenzin's schedule.

**Traveling Phil** (`krator/kphil.gd`, a plain record; `data/game/phil.json` his look, spots and talk; drawn by
`krator/kgame_session.gd` where the host gives `game_towns()` and `game_highways()`: `oidong.gd` gives Longsong (the
monastery case's origin, a monastery's mount radius) and its fifteen hamlets, and the Xanadu sphere's highways (meta
routes of kind highway, px to this frame: the Xanadu-Oidong trunk ends at Longsong's seat)).
- A game starts with Phil in the town or settlement nearest the start (Longsong: by the outer gatehouse, where the
  pilgrims come in), after rest, drink and a good time; his talk by mood (here, restless after 10 days, leaving).
- He despawns when the player leaves his town (once the player has been in it), and at the end of his walk out. Every
  despawn rolls (seeded: `KNews.h32(seed:despawn:n)`): under 33% he turns up in the next town the player comes to
  (never the one he went from); otherwise he is gone for good.
- A player more than 14 game days in his town sees him set off: to the nearest point of the nearest highway, then
  along it away from the town (Longsong: west along the trunk toward Strongbow). He strolls (a member runs any route
  over 6 m: the session keeps him walking). Past the abstract distance from the player he despawns.
- Saved with the game (`rec.phil`: state, town, route, the ops log of spawns, set-offs and despawns with their rolls).
- Tests: `tests/phil_test.gd` 38/0 (negatives: no towns, the switch off, a player never in his town, 13 days, not
  back in the town he left, not between towns, gone for good stays gone, E from afar, not drawn once gone, a load
  keeps the saved Phil). `tests/new_game_test.gd` 65/0 with Tenzin's (negatives: no talk from afar, walked off before
  the last line moves nothing, his after-line and a second welcome finish nothing).

**Proposals for the Sim master** (behind the switch `npc.phil.on`; the numbers read from the registry with these
fallbacks): `npc.phil` = {on: true, respawn_p: 0.33, linger_days: 14, restless_days: 10, abstract_m:
krator/sim_crowd.gd CULL_DIST (98 m, where the crowd stops drawing people: no "abstract sim distance" number exists in
Godot yet; the owner's words name one: the Sim master's to set), walk_mps: 0.75 x travel.walk_ms}. Open questions: is
"abstract sim distance" the crowd's draw distance, a town's mount radius, or a sim level boundary? Should Phil away
from the player keep travelling on the world tick (core/camp's world level) rather than wait for the next town? A
place for him in a monastery (Longsong has no tavern: he stands by the gatehouse); his drinking and music as activities.

**Portraits** (the owner, 2026-12-04: a new character, or one recruited, gets a thumbnail portrait): `krator/kportrait.gd`
draws a head-and-shoulders portrait at run time in a studio of its own (a SubViewport with its own world), framed as
`tools/portrait_thumbs.gd` frames the built-ins (that tool now calls the shared framing), and saves it as the preset's
user thumbnail. `KParty.add_member` and `adopt` ask for one when the preset has none drawn (a built-in's is kept); the
HUD's button and the status panel take it when it is made (`portrait_made`). A new game's character has its own preset
id (`game_<slot>`), so its portrait is drawn in the origin's clothes. Headless nothing is drawn (the silhouette card).
The talk window now says when a talk closes and whether its last line was shown (`closed(entry, heard_to_end)`): the
session moves an objective on from that (a talk pressed through in one frame was missed before; shot d13-7 showed it).

## Growth with use, levels, feats; training equipment; Longsong's dojo (the owner, 2026-12-04)

The owner: "stats and skills increase with use similar to Kenshi, with a level system unlocking feats on an occasional
basis. Make some training equipment for each stat and test it in the party yard; then, add a dojo room to Longsong in
the main monastery, close to an exterior entrance and marked with a sign: a sparring floor with ongoing sparring
contest that player can participate in, and a nearby gym with the training equipment".

What there was before: `KCombatStats` already had Kenshi's stronger-opponent XP (`xp_multiplier`, `grant_combat_xp`), the
fight director granting it for the fighting skills, but a fight's stats were built fresh from the preset at `enlist` and
thrown away after: nothing was kept. Strength, athletics and stealth never grew; there were no levels or feats.

- **`krator/kprogress.gd`** (a plain record on the member, meta `progress`; in the game's save `rec.progress`): the
  fourteen skills of the fight spec, from the preset the first time (an origin's stats). `use(skill, base, opp, cap)` is
  any use at `KCombatStats.skill_gain` (the fight's own rule, now one static: more against the stronger, less as the
  skill rises), none past a cap; `add` takes a gain already worked out (a fight's: `KPartyCombat.enlist` connects
  `xp_gained` for one that grows, so the fight's gains are kept). `travel(metres, running, sneaking, load)`: the road's
  teaching (athletics by moving, more running; strength carrying over half the load; stealth sneaking), a use every
  40 m (15 m sneaking). The level from the points gained (one per 5), a feat point every 3 levels; `apply` puts the skills
  (feats counted) on the member: meta `combat_stats` (what `enlist` reads), strength, athletics, stealth, the carry.
  `data/game/feats.json`: fifteen feats (a level, skill needs, a bonus the fight reads, an `effect` nothing reads yet).
  **K** in a game opens the progress window (`krator/kprogress_panel.gd`): level, skills and gains, feats to take.
- **`krator/ktraining.gd`**, `data/game/training.json`: a station per skill, Godot-native from library sets on the
  vessel triplanar shader (lifting stones, running lane, conditioning post, wooden man, pell, quintain with a turning
  arm, swinging bags, speed bag, gravel walk hung with bells, sand table, practice cot, mechanism bench, drill gong,
  archery butt with its mark at 8 m). A party thing of kind `train`: a click sends one; she works it a rep at a time
  (`rep_s`, its clips in turn), each rep a `use` to its `cap` (40; she is told when it has nothing left to teach and an
  order past the cap is refused); a lane is run or walked sneaking end to end; any other order takes her off it. In
  the party yard along the north wall (`--demo=train`).
- **`krator/kdojo.gd`**, `data/game/dojo.json`: Longsong's dojo is the White Palace's drill hall (`wp.k0.drill`, the
  page's "drill hall (mats, the wall of forms, staves)", 36.4 x 7.4 m on the front range's ground storey), whose door
  opens straight onto the Debate Court's gallery. The Order's door tablet over it outside and in (`KScript.order_sign_mat`,
  a port of Longsong's `63-ls-signs.js` `sign()`: its sigil and seeded seal-script glyphs, no English). The floor in the
  middle (straw mat, red felt border, two marks); the gym's fourteen stations west and east of it (the archery butt on
  the west wall, shooting from the middle of the west half; the running lane down the west half's middle). The room's
  box takes in the Lower Gate's west drum (`64-ls-monastery.js`: centre about page (-46.6, 25), R 3.6): nothing stands
  east of x -50.5, and `dojo_test` fails a piece or a stand inside it. Four oil lamps hung down the hall
  (`dojo.json` `lamps`) light the pieces warm on the indoor layer; without them they read blue-grey from the sky. The
  contest: Sister Pema, master of the floor, and four monks (`historians`, the novice's clothes); winner stays on, the
  two at the head of the line spar to 3 points, an exchange every 1.7 s, strike / guard / evade resolved on their skills
  and a seeded roll; nobody is hurt (a touch is a point); every exchange a `use` of what it used against the other's
  skill, no cap (the floor teaches past the dummies). E by the floor joins the line (again: leave it, or yield a bout);
  at her turn she is stood on her mark facing her opponent and each exchange waits up to 3 s for 1 strike, 2 guard,
  3 evade. E at a station works it (a lane walks her along it; a move key stops it). The panel on the right while she is
  in the hall: the line with wins and losses, the bout's score, the last calls.

**Registered by the Sim master, paced by the owner's ruling** (cd64f8077 on claude/sim-master-1203; the owner,
2026-12-04: training 0.2-0.4 of real use, capped at half the max skill with diminishing returns before it; real use takes
10 to 100 in at least 3 game months). Read as `growth.progress` (the road is real use: run_base 0.00538, walk 0.00179,
carry 0.00897, sneak 0.00538), `growth.training` (per_s 0.0001776 = k 0.3 of use, cap 50, the gong 35; a rep's base =
per_s x rep_s, x the taper 1 - (skill/cap)^2 in `KProgress.train`, none at or past cap) and `growth.dojo` (base 0.000402
an exchange, cap 50 and the same taper: sparring is training). A dummy takes 10 to 30 in 88 game days and never reaches
50. **A fight is real use** (the coordinator, 2026-12-04, no combat owner active: 06 made it): `kcombat_director`'s
grants, 0.85-1.2 an exchange (about 1,100x the ruling), are now weights: an exchange grants `growth.use.per_s` (0.0005919,
`KCombatStats.use_per_s()`) x its seconds (contact_t + 0.12) x its weight, the stronger rule unchanged. `party_combat_test`
bounds every gain of a real fight by the registry's pace and catches the old rate. My first proposals, for the record
(the shape kept, the rates as first written):
- `progress.on` (true); `progress.level_gain` 5 skill points a level, `feat_every` 3, `max_level` 60; the road:
  `travel_m` 40, `walk_base` 0.06, `run_base` 0.18, `carry_from` 0.5 of the carry, `carry_base` 0.3, `sneak_m` 15,
  `sneak_base` 0.18.
- `training.*` per station (training.json): `cap` 40 (the gong 35), `base` 0.4-0.6, `rep_s` 2.4-4.
- `dojo.on` (true); `dojo.to_win` 3, `exchange_s` 1.7, `choose_s` 3, `rest_s` 4, `base` 0.35, `guard_bonus` 10,
  `evade_bonus` 5, `counter_margin` 12, `spread` 22.
- The feats' `effect`s (limb damage, carry, stamina regen, recovery, hit chance, poise, aim, sneak pace, notice range,
  heal, repair, morale, focus) are written for a later piece to read: none is wired.
- A fight's gains are now kept for one with a `progress` record (the game's character); the party yard's sisters and
  the sphere's party get a record the first time a station or the floor sees them.
- Open: the hall's south wall is 1.7 m thick (rays: inner face z 29.15, outer 30.84), and from the gallery the wall under
  the outside tablet reads solid in the GPU shot (d20-9d-sign): the case's door to the Debate Court's gallery
  (`wp.k0.drill`, x -61, w 2) may not be cut through the drawn wall, or a closed leaf stands in it. The dojo works from
  inside either way; the door is the monastery's to open.

## Stat mods (the owner, 2026-12-04, through the Sim master 38ed38d97)

- **`krator/kmods.gd`**, the catalogue `krator/sim/mods.json` (the Sim master's file, copied unchanged from 38ed38d97:
  the merge takes it as one), the rules `items.mods` (read through `KGamePace`, its values the fallback). 28 mods, a
  cyber and a bio for each skill, 16 visible with a look. A mod is in its own store, the progress record's `mods` (in
  install order, saved with it), never in the inventory or on the worn slots: nothing drags, drops, trades or loots it.
  `KMods.install` / `remove` take a fitter (`{at: cyber_clinic | flesh_shaper, skill}`, the kind's place and at least
  40) and a purse (`{units}`: trade units, no currency yet). The n-th mod costs 100 x 2^(n-1); one out costs half its
  place's fee and frees the place; n counts the prosthetic arms (`KCombatStats.PROSTHETIC_HP` ids in the record's
  `mods`), not a people's own parts. `KProgress.effective` = (skill + feats) x (1 + 0.10 x mods on it), never past 100;
  the fight reads it. The progress window (K) lists them and the next fee. `tests/mods_test.gd` 25/0.
- **The owner's ruling (2026-12-05):** a flesh-shaper is planned at **the Dalab mission in Thalaba**
  (`settlements/thalaba/PLAN.md` section 3). Until then, a mod is bought **either with an exorbitant sum of money or with
  Dagod's Tokens**, a pseudo-currency Dalab's representatives give for favours and quests. The prices and the token's
  worth are the Sim master's numbers to set (`items.mods`); the purse is to carry `{units, dagod_tokens}`.
- Open: no fitter stands in the world yet (the Thalaba flesh-shaper is planned; a cyber clinic has no place yet), and no
  purse is the party's (no currency, no tokens yet). `KMods.visible_looks(m)` gives the figure the visible mods' looks; the meshes are the
  character-modelling side's (body mods in `core/charactermodels`), so nothing is drawn yet.

## Riding (the owner, 2026-12-05)

The owner's rulings: **a yak or a horse** (there are no riding spiders or flyers in Xanadu); **hired at a town's stable
or bought with money or Dagod's Tokens**; **fought from the saddle**.

- **`krator/party/kmount.gd`** (`KMount`): a beast is a fauna rig of `caravan_spawner.gd` (`fauna_rigged.glb`'s horse
  and yak) made a fighter (`KCombatCreature.fauna`). **The rider stays the mover**: the party member walks the roads, the
  march and the fight as before (KPartyMember, KCombatAI), at the beast's pace (`speed_now` reads it); the beast is placed
  under her each frame (`follow`), its walk, trot or run by its speed over the ground. Her figure is raised to the saddle
  (horse 1.36 m, yak 1.22 m) and plays `sit`; **`KCharFigure.seat_legs("sit")`** holds her hips and legs as the sit clip
  has them whatever clip plays (a Godot-only hook, off unless asked: the thighs keep their way in the world as the clip
  turns the hips), so she strikes, flinches and turns from the waist up. Unridden, a beast is led 2.4 m behind and 0.9 m
  beside the one it belongs to.
- **The sphere** (`xs_party.gd`, "riding"): **H** at a city, town, fort or arcology opens the stable: hire a horse or a
  yak (no money yet: `hire_book` keeps species, town, from and to day, where it was given back, or that it was lost),
  buy one from the purse (`{units, dagod_tokens}`, `items.mounts`; nothing fills the purse yet), give the hired back
  (any town's stable), stable the party's own and fetch them at that town again. **M**: the selected (or the leader) up
  into a near beast's saddle (her own first; within 8 m) or down. The world line says how many beasts and how many are
  ridden. `travel_mps` gives a rider the beast's walk or run (R still toggles), her needs go at `travel.labour.mount`.
  The ferry refuses a party with beasts (a stand-in rule).
- **In a fight** (`KPartyCombat`, "riding beasts"): the beasts are enlisted on the party's side (`enlist_mount`), not
  walked or struck with by their own heads, not counted as standing for the side (a fight ends when the riders are
  down). A rider strikes from the saddle; foes on foot stand the beast's girth further off (horse 0.9, yak 1.0 m: KCombatAI
  `girth_of`, added to the stand distance and to the exchange's distance), so no one stands inside the horse. A blow on a
  ridden beast may reach its rider (the walker's open-seat odds); a rider struck down falls from the saddle; a beast
  struck down throws its rider, who staggers and fights on on foot. After the fight a dead beast is gone (a hired one
  marked `lost` in the book), the living let go and led or ridden on. A rider and her own beast are never eased apart.
- `tests/mount_test.gd`: the beasts, the stable (hire, buy with tokens; negatives: an empty purse, no stable away from a
  town), the saddle (raised, sat, legs held), the pace (run and walk, the beast under her, its gait, her labour), led and
  remounted (negative: a beast 30 m off), a fight from the saddle (strikes with the legs held, the girth kept, a beast
  struck down throwing its rider, a rider falling), the hired given back, the ferry's refusal.
- Open: the beasts' own needs; mounts in a save; an astride clip and a shot of a rider on the GPU lane (the saddle
  heights are from the rigs' sizes, not yet seen); a charge or a height bonus for a mounted strike (the Sim master's, if
  wanted); the purse filled (trade, quests: Dagod's Tokens).
