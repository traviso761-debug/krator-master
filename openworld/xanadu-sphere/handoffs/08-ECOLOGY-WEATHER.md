# Xanadu sphere 08: fauna, ecosystem and weather

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X7**. The ecology's and the weather's rules
belong to the Sim master (its hazards and weather sub-session, and needs/economy where animals are food and labour);
this session places, embodies and wires them in the sphere.

## Goal

The open world has animals that live there: herds that graze and move, predators that hunt them (and sometimes
people), fish in the lakes, birds over the water, the Stalkers of the Catch buried on the rim, and their numbers held
in bands by a simple food web. Weather comes and goes in cells, and it matters: travel, crops, fights, fire and moods.

## What exists

- Fauna kits: `kits/fauna/BIOME-FAUNA-PLAN.md`: Xanadu yak, plateau kiang, cloud leopard, bone-eater, ice-lake char
  (wave 1 built); Oidong moon bear, pool deer, mist crane, petal moth, lotus carp; Opal valley opal tahr and mussel.
  `openworld/PLAN-FAUNA.md` (says Xanadu has few animals and Oidong none: update it), `kits/fauna/fauna-lands.js`
  (placement by biome tag). No food-web code anywhere.
- Godot fauna: `xanadu/xa_fauna.gd` + `xanadu/xa_fauna_world.gd` + `godshearth/gh_fauna.gd` + `oidong/ov_village.gd`
  (**ready to flip on across 5 biomes** — all **41 species** across polygons `1` Xanadu, `2` Opal Valley, `3` Oidong Valley
  with strict zero-predator/zero-aggression enforcement, `5` God's Hearth with 1K-PBR diurnal-glow hexapods, and `7` High Rift
  embodied with 1K-PBR rigs, `64 m` deterministic sphere-cell ring streamer wired into `xanadu_open.gd` behind `--fauna`,
  standalone Oidong hamlet fishpond/apiary/pen yard fauna in `oidong.gd`, 7 `XsDanger` `cloud_leopard`/`gapebill`/`hearth_stalker`
  stretches with `0` in Oidong, 33-population 365-day trade-good food-web ledger, and 425-check `tests/xanadu_fauna_test.gd`;
  see `HANDOFF-08-XANADU-FAUNA.md` for drop-in `08` activation); `guari/gu_fauna.gd` + `gu_fauna_rigs.gd` (herds from
  `fauna.glb`, rigged at run time by `krator/fauna_autorig.gd`), `krator/caravan_spawner.gd`, `krator/kmotion.gd` (baked
  motion), `creature_arena.gd`, `kcombat_creature`, `kcombat_bestiary`. The sphere spawns only caravan glyptodont, camel
  and yak until `08` flips `--fauna` default-on and mounts `XaFaunaWorld.register_encounter_sources` in `xs_world_sim.gd`.
- The Stalkers (`st_harpooner`, `st_blade`): `kits/mechs/krator-mechs-stalker*.js`; Godot `kcombat_stalker.gd`
  (BURIED → RISING → ACTIVE, the harpoon reel, `data/mechs/stalker_rigs.glb`) via `kparty_combat.enlist_mech`; used
  only in the Party Yard; no buried pose in the kit (`kits/mechs/KNOWN_ISSUES.md`).
- Biomes: `biomes/xanadu` (cloud, descent, floor, gills, ranges), `opalvalley`, `twins`, `godshearth`, `catch`
  (fan, gills-candles, lake, oasis), oidong, highrift; the populator streams some of their testbed GLBs.
- Weather: `krator/atmos_wx_host.gd` (weather cells), `weather_fx.gd`, `krator/kweather.gd` (surface weathering),
  Oidong's volumetric clouds and snow modes, `krator/fire/` and `crater_fire.gd`, `KHazardWorld` exposure.

## Owns

The sphere's fauna roster and placement (by biome, from the kits), herd and predator behaviour in Godot (on the Sim
master's ecology rules), the Stalkers' placement on the Catch rim, the weather's hookup to travel, crops (via 03/04),
fights (06) and the look; `tests/xanadu_ecology_test.gd`, `xanadu_weather_test.gd`.

## Steps

1. **Ask the Sim master for the ecology rules** (or propose them): populations per species per range, grazing and
   predation rates, migration, what people hunt and herd. Plain records, the same for every region: a herd isn't
   tuned per place except through a ledger entry.
2. **Place and embody** the roster per biome; herds move and graze; predators stalk; birds and fish where they belong;
   rigged at run time as Guari's; level of detail like 03 (bodies near, numbers far).
3. **The Stalkers:** buried in the Catch's rim sands (the kit's missing buried pose goes to 09 as an ask), rising on
   the party's approach; an ambush the sim can roll for caravans on the Trans-Catch road.
4. **Weather cells** across the sphere from `atmos_wx_host.gd`; their effects as hazard inputs: slow roads, closed
   passes, barges held, crops hurt in a bad year (X5), fire spread, fights in rain or dust.
5. **People and animals together:** herders, hunters, caravan beasts, the bone-eaters at the sky burials, fishing on
   the lake; each a link between this session's animals and 03's people.

## Done when

The ecology test: over a replayed year every species stays inside its band, and removing a predator lets its prey grow
(the negative). The weather test: a storm cell closes a pass and delays a caravan in the sim. In game mode, a herd, a
hunt and a Stalker ambush seen in GPU shots.

## Hands to

The Sim master: ecology rules and weather effects as proposed mechanics. 09: missing fauna models and clips, the
Stalker's buried pose, animal and weather audio. The master: the knowledge sweep.
