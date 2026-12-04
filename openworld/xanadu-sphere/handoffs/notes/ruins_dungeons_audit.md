# Ruins & Dungeon Exploration — Read-only Audit (branch `gemini-garments`, 2026-12-03)

Repo root `R = C:\Users\travi\Documents\krator-garments`. All paths are relative to R. Nothing in the repo was changed and no Meshy calls were made. The only scratch scripts are in this brain dir.

---

## TL;DR

- **Canon wants this system.** LORE's three pillars all lead into delves. Exploration → "an arcology holding lost Ancient technology". Stealth/platforming → "delve into the arcology… traps the ancients laid… hazards from 1000 years of decay". Base-building → "set up a camp or outpost to support the delvers" (`LORE.md` L9, L11, L13).
- **The world simulation for relics is already designed.** `core/region/RELICS-SCOPE.md` has 4 ruin hazard tiers with pinned sites (L35-44), relic classes RC-1 to RC-6 and five player verbs. It is approved and locked.
- **Godot already has more building blocks than expected:**
  - KCavern Surface-Nets caverns with volumetric colliders
  - KRuin collapsing storeys with perception-spotted weak floors
  - hazard states for traps, lava, tunnels (rockburst, inrush, seal) and water
  - a cliff lift and 124 Hero Stations (several winches, shafts and a vault governor)
  - the Tiguantin Viejo **lava tube + buried First Monastery vault + Historians' winch camp** (V3/V4), already built and tested
- **Missing pieces:**
  - **player traversal**: no climb, ledge, rope, swim or crawl on the walker (`world_walk.gd`, `player_avatar.gd`: 0 hits)
  - **a Godot port of `core/cavelight`** (dark/light): 0 hits in `godot/`
  - **a save-game system**: only `user://` preset and thumbnail caches exist
  - a loot/relic runtime
  - the Ancient-mech roster in Godot: only `stalker_rigs.glb` is ported
  - rope-descent, lockpick and crawl clips
- **Recommended MVP:** promote the Tiguantin Viejo First Monastery into a full **lava tube + Historians' vault** delve (Phase 1). Then build the Ancient's Valley **open tower lobby/climb** (KRuin.from_climb), then **flooded wrecks** (Tethis / Noah's Regret through `kits/ancients-interiors`).

---

## A. Canon

### A1. Pillars and the Ancients

| Fact | Cite |
|---|---|
| The pillars: an arcology full of tech; delve, traps, decay, inhabitants; a camp/outpost to support delvers; processing the spoils | `LORE.md` L9, L11, L13 |
| Every culture lives in, salvages, worships or fights over the Ancients' ruins | `LORE.md` L27 |
| House style: Cyclopean/Modernist/Organic; white seamed metal, blue glass, board-formed concrete, copper/bronze ring bands; after the fall the metal tarnishes, the glass goes, everything overgrows | `LORE.md` L144-147 |
| **Cyan light strips are always dead in a ruin, "but perhaps sometimes glow in forgotten corners"**: the core visual reward beat | `LORE.md` L148 |
| What they left: labs, factories, silos, data centres, robotics works, hospitals, libraries, police stations, starports, ports with container ships, drone carriers, **submarines**, bunkers, AA batteries | `LORE.md` L152-154 |
| Arcologies (Veladiga, Theodiga, **Hexahedron 1,100 m**, Arcube, Arcbeam, Plymouth, Arcoindians, Wing/Drum/Blades) | `LORE.md` L155 |
| Megaliths; a stone circle **half-buried in the lava tube of the First Monastery beneath Tiguantin Viejo**, only partly excavated | `LORE.md` L158 |
| War scars; "lost machines of war that still get unearthed" | `LORE.md` L162 |
| **Decay states**: intact, ruined, toppled, rehabilitated/reclaimed, worn. Reoccupiers' warm firelight against the dead cyan | `LORE.md` L164 |
| **Grand Vault** (Yuni): a working geothermal plant, "built not to keep people out, but to keep something *in*" | `LORE.md` L169 |
| Ancient's Valley: mutants, killer robots, bandits | `LORE.md` L173 |
| **Hub 01** and the Stalkers (harpoon and blade variants; a mad AI is the author's secret) | `LORE.md` L174-176 |
| **Rift line tunnels**, the Pile (the "reward for a player who braves the Lizardmen"), Chimes/Cthonos/The Tubes, the Pluton shafts up the Godthrone, the **Tungangs** (feral worker caste), natural caverns (lava tubes, gypsum and salt mazes, hydrothermal) joined to the bores | `LORE.md` L177 |
| Network of highways and bores; the Inner Wall route to the Valley is reachable by shafts/side galleries, including an Iron Republic-owned arcology | `LORE.md` L178 |
| Ruin attitudes per culture: Dalab worships; **Historians study and hide**; Salvagers' guilds strip; Screamers feed captives to one; abyssals recycle with pride; Hill Talei revere the Megaliths | `LORE.md` L182-188 |
| **Salvaged Ancient material is worn "as a relic, not as kit"** (a garment rule for delver fits) | `LORE.md` L204-205 |
| Relics and scrap are caravan goods | `LORE.md` L209 |
| Salvagers: Iziz's "the Reliquary" (in an Ancient lab); the Republic's Salvagers (formerly Scavengers); Roketstad shipbreakers | `LORE.md` L315, L365, L369 |
| A proposed rule: the Valley "must not make relics common" | `LORE.md` L859 |

### A2. Order of Historians

| Fact | Cite |
|---|---|
| They preserve relics and hide the dangerous ones. **Only they and the geomancers may enter the Vault.** Saffron is the Order's colour | `LORE.md` L730-732 |
| White Gills Hermitage, the Singing Gjár outpost, the Ear | `LORE.md` L734-742 |
| Origin as a pre-Cataclysm commune; Keepwell (Talia) is operational command | `LORE.md` L744 |
| **Longsong**: archive and containment, relic vaults, a sealed library | `LORE.md` L745 |
| **"Buddhist monks running the SCP Foundation"**: a register (designation, class, procedure), seals on every sealed door, the **Procrastinator** | `LORE.md` L746 |
| The most careful English, in a rounded book hand, with evidence margin marks (seen/said/inferred) | `LORE.md` L747 |

### A3. Salvage law and relic economics

- **`core/region/RELICS-SCOPE.md`** (approved, baseline locked):
  - Core loop: surface `scrap` vein depletes over 3-6 years, then sealed sub-vaults `veins[1..k]` hold relics (L11).
  - Physical **escort transit for 14-45 days** with interception (L12). Anti-snowball `relicThreat` (L13).
  - State diagram: Buried, then EscortTransit, then Installed, Diffused or **SealedVault (the Procrastinator, LS-008)** (L17-31).
  - **Tier table** (L39-44):
    - T1, domesticated: Iziz, Pylon, Hook, Drum, Theodiga…
    - T2, quarantined/flooded/frontier: Nazar, Wing, Cthonos, Chimes, Span, **Grrmp-Sump flooded bore**, **Tethis flooded gene-lab**, **Noah's Regret**, Stair, Quintagon, Hall of Heroes…
    - T3, megaruins: Babel, Necropolis, Dorado, Blade, Thera, the Pile, Hexahedron
    - T4, apex: Hub 01, Pluton, Wheel, the Grand Vault's six doors, the God sub-core, Sanctum
  - The T4 row says "player or elite expedition only".
  - RC-1 to RC-6 relic classes, each with home sites and upkeep.
  - Player verbs go to an append-only `relicEdits.json` (§4.2).
- **Contraband/penal law** (`core/region/CONTRABAND-LAW-PENAL-SCOPE.md`):
  - Voth crown salvage of Nazar/Wing (L51)
  - Dalab's **ancient-biogel temple monopoly** (L54)
  - relic-detecting scanner arches (L72)
  - **a penal pardon earned by "clearing a Tier 3 ruin vein"** (L137): a ready quest hook
- Other scopes with heavy ruin content (hit counts): `core/simulation/PROPOSAL-YUSAR-ANCIENTS-VALLEY.md` (53), `core/region/CONTINENTAL-SCOPE.md` (43), `MONASTERY-NETWORK-SCOPE.md` (15), `PROPOSAL-NORTH-DALAB-FROGMEN.md` (36), `PROPOSAL-VOTH.md` (37).

### A4. The English-markings law

- `godot/CLAUDE.md` L25: **zero English in-world signage**. English belongs only in the HUD. Use the scripts in `lore/tongues-of-krator.html`.
- The furniture skill (`krator-props-and-furniture/SKILL.md` L21) gives the exception: **pre-Cataclysm English is allowed *only* on salvaged Ancient chassis, radio, Procrastinator and Vault plates, paired with local calibration labels.**
- The plaque renderer is `godot/krator/kscript_plaques.gd` (L4).
- **What this means for ruins:** Ancient stencils inside ruins (door codes, hazard plates, deck numbers) are the one legitimate English surface. They need a decal set for it.

### A5. Ruin types already in canon or plans

| Requested type | Canon anchor | Cite |
|---|---|---|
| Ancient arcologies | Hexahedron, Hill, Tethis, Quintagon, Hall of Heroes (the Kimr bury their dead there), Valley towers | `LORE.md` L155; `biomes/labyrinth/PLAN.md` L162-180; `biomes/ancientsvalley/PLAN.md` §15 L479+ |
| Sunken ships | **Noah's Regret** (arcology ship), Ring Sea wrecks, Hookfleet salvage, LORE's "submarines" | `settlements/noahs-regret/`; `kits/ancients-interiors/README.md` L1-25 |
| Lava tubes | the First Monastery tube; the rim's vents; the Pluton tubes | `LORE.md` L158; `biomes/riftrim/PLAN.md` L319-343 |
| Labyrinths | **not a dungeon in canon.** The Labyrinth is a chaos-terrain biome (Kimr, Two-Snouts). The "labyrinth" dungeon fits **Babel "the House"** (interiors larger than their shells, loops, rewiring) and the **gypsum mazes** (Cube/Pile, 260 km analogues) | `biomes/labyrinth/PLAN.md` §1-6; `biomes/ancientsvalley/PLAN.md` L272-280; `riftrim/PLAN.md` L333 |
| Vaults | Grand Vault (six sealed doors), Longsong's forbidden depths, the God's sub-core, the "east/west reliquary" sites | `LORE.md` L169, L746; `openworld/SITES.json` |
| Caverns | the Dhelv cavern city plus 5 cavern pins; Loj Twenny; The Tubes; the Tungang holds; Cave of Crystals | `openworld/world-pins-gemini.json`; `openworld/ANCIENT-TUNNELS.md` §3 L58-77; `biomes/KARST-SITES-5.1.md` |

**Map pins** (from `openworld/world-pins-gemini.json`):
- Caverns: Dhelv (840,776), Loj Twenny (457,1269), The Tubes (608,1547), Šurpu-Dhelv (806,818), Qarnu-Tūbu (834,882), Nūru-Šaplu (876,802).
- Ruined arcologies: Hall of Heroes (365,1474), Quintagon (1358,945).
- Inhabited ruins: Carcosa, Henge, Leng, Stair, Noa's Regret, Port Visas.

**`openworld/SITES.json`** adds: east reliquary (790,1578), west reliquary (651.9,1486.7), Hub 01, The Arcades, Slice, Fort Kreia, Fort Ordo, Nusidi.

### A6. Hazard canon

- `ANCIENT-TUNNELS.md` §4 L79-85: heat+soak, gas pooling, drown (sumps), fall (shafts), crush. The owed items there (rockburst, inrush, seal) are now ported (see B).
- Valley per-city themes (`ancientsvalley/PLAN.md` L257-288):
  - `rad`: dose, soak, two thresholds, shield, mutation; geiger tell
  - portals; taint
  - one dominant hazard per place
  - **"hard to tell apart"**: shared silhouettes for mutants, entities and machines

---

## B. What exists

### B1. Godot systems

| System | File | What it gives a delve | Gap |
|---|---|---|---|
| **KCavern** | `godot/krator/kcavern.gd` L1-6 (+ `kcavern.gdshader`) | Loads baked `cavern.json` + `.bin` from `core/terrain/39-core-cavern.js`. Surface-Nets chunks, **0 trimesh**, Box/Cylinder collider shells | Bake only; no runtime digging (the JS header notes `sdf` is "the one query a game would port if it digs", `39-core-cavern.js` L11-13) |
| KCAVERN primitives (JS) | `core/terrain/39-core-cavern.js` L1-22 | tube (lava tubes braid via smooth-min), hall (light-well throat), room (flat/vault/dome), shaft, stair, trench, monoliths; floors written to `core/walk` from the plan; integer-hashed | It is the generator; Godot consumes its output |
| **KRuin** | `godot/krator/hazard/kruin.gd` L1-36 | Storeys, weak floor pieces (`give_s` by crack count), walker drops through, integrity, blast collapse, crush, rubble record. Weak pieces are **subtle hazards spotted by perception** (`KHazardSet.notice`). `from_climb()` reads `godot/data/valley/climbs.json` | The skin is a ring of columns (the metropolis shells are not ported) |
| Hazard core | `godot/krator/hazard/` (`khazard.gd`, `khazard_set.gd`, `khazard_world.gd`, `knav.gd`, `khazard_exposure.gd`, `khazard_air.gd`, `khazard_look.gd`, `hazard_ground.gdshader`) | Records, dose, nav cost/avoid, perception | — |
| Traps / fire / lava | `godot/krator/hazard/states/traps_fire_lava.gd` L1-26 | `KTRAPS.state` (pitfall, tank, flypaper, snap, suction, snare, grab; sizes up to "person"), `KFIRE.run`, `KLAVA.flow` | The traps are **carnivorous plants**, not Ancient mechanisms. Need dart/blade/pressure-plate/turret/door-crush kinds |
| Tunnels | `godot/krator/hazard/states/tunnels.gd` L1-30 | **rockburst, inrush (flood level over the feet), seal (pressure / door switch)** | — |
| Water, breath, env | `hazard/states/water.gd`, `breath.gd`, `env.gd`; `godot/krator/water.gd`; `underwater_fx.gd` | drown, breath, underwater optics | No swim locomotion |
| Nav | `godot/krator/dhelv_nav.gd` (Recast: radius 0.25, step 0.6, slope 50) + `dhelv_import.gd` (Dhelv walk/sim/lights stand-ins) | Navmesh source from walk floors, for AI pathing in caverns | — |
| Lifts | `godot/krator/cliff_lift.gd` L1-6 | AnimatableBody3D multi-stop lift, gates, walker carry (Strongbow, Ledge) | Reuse for shaft cages |
| Lights | `godot/krator/lamp_pool.gd`, `lamps_import.gd`, `kinteriors_light.gd` (53 KB), `kit_lighting.gd` | A fixed pool of OmniLights moved to the nearest lamps; indoor ambient layer | **`core/cavelight` (KCAVELIGHT: the underground switch, exposure ramp, Tungang lamp code, glow fungus, Ancient strips) has no Godot port** (`core/cavelight/README.md` L1-25) |
| **Tiguantin Viejo V3/V4** | `godot/tiguantin/tv_archive.gd` L1-6; `godot/tiguantin_viejo.gd` L91, L107, L219; test `godot/tests/tiguantin_viejo_test.gd` | **The 16 m skylight dig + History Monks' winch camp + lava tube `tube_lesser_06` + buried First Monastery archive `cav_monks_archive`**: KCavern rock, NAN-hole stone rim, spiral shaft stair, chronicle racks, winches, lanterns, megaliths | Static set dressing: no delve gameplay |
| Streaming | `godot/krator/world_stream.gd` L1-12 | Chunks + `open_place(id)` (seats arcology/monastery cases); interiors light layer (L525-567, L1323-1373) | No "underground place" or interior-cell concept; no portal/transition |
| Walker | `godot/krator/world_walk.gd` L1-13 | A CharacterBody3D walk/fly with a floating-origin rebase | **No climb, ladder, swim, crouch or rope** (0 hits) |
| Combat | `godot/krator/combat/` (`kcombat_brain/director/stalker/arthropod/creature/fourarms/bestiary/status…`); `kmech_crew.gd` L184 `_climbing` | AI, `mech_small/mid/large` bestiary profiles, a Stalker brain | — |
| Items | `godot/krator/items/kinventory.gd`, `inventory_window.gd`; `godot/data/items/items.json` (10,683 ids) | Inventory | No loot tables or relic runtime |
| Save | — | Only `user://character_presets.json`, thumbnail and cook caches (`player_avatar.gd` L16-17, `cook.gd` L28) | **No game save.** `core/edits/40-core-edits.js` (an append-only delta log) is the natural model |

**Tests that exist:** `godot/tests/hazard/ruin_test.gd` (headless collapse plus perception in `party_yard`), `godot/tests/hazard/nav_test.gd`, `godot/tests/dhelv/dhelv_nav_test.gd`, `dhelv_sim_test.gd`, `godot/tests/tiguantin_viejo_test.gd`, and the `traps_kits_test.gd` golden file (cited at `traps_fire_lava.gd` L15).

### B2. Kits and biomes

**Ported to Godot** (`godot/data/kits/`): `ancients.glb`, `post-apoc.glb`, `sw-arcology.glb`, plus a `skywatch.glb`.

**Not ported**: `kits/ancients-interiors`, `kits/tungang`, `kits/ancient-transit`, `kits/mechs` (only `godot/data/mechs/stalker_rigs.glb`), `kits/abyss-salvage` (only a `src` folder and `abysssalvage.py`).

| Kit | Use |
|---|---|
| `kits/ancients` | 60+ build manifests, including `hexahedron`, `hill`, `tethis`, `wheel`, `sanctum`, `worn`, `kept`, `interiors`, `engines` |
| `kits/ancients-interiors` | **Ship rooms** (sick bay, chart room, strongroom, armoury, brig…), 14 hall recipes (engine room, bridge, chain locker…), two dresses, **`ancient` vs `occupied`** (README L1-25). The core of sunken-ship delves |
| `kits/ancient-transit` | Highway, train and street wreckage in ruin states (PLAN L1-6) |
| `kits/tungang` | Tunnel people / Fellgangs / Glaziers (PLAN L1-6) |
| `kits/mechs` | Ancient service robots (courier, gardener, **lamplighter**, lifter, mender, porter, shroud, sweeper, tripod, trooper, wasp, **watcher**), Izani mechs, Stalker blade/harpooner. The ruin "inhabitants" |
| `kits/interiors` | The room placer, audits and walk; the base for vault rooms |

**Biomes:**
- `biomes/ancientsvalley/PLAN.md`: §9 hazards L257-288; §15 lobbies/climbs L479+; §17 the Stilled Ground L578+
- `biomes/riftrim/PLAN.md`: caverns L102-111, L319-343
- `biomes/deeps/PLAN.md`: underwater hazards §9, stations §11
- `biomes/siphon-pits/PLAN.md`: crystal caves L187
- `biomes/labyrinth/PLAN.md`: §6 Hall of Heroes
- `openworld/ANCIENT-TUNNELS.md`: §3 caves × livability L58-77; §5 build order L87+
- `biomes/KARST-SITES-5.1.md`

### B3. Hero Stations

`godot/krator/hero_station_rig.gd` has 124 stations. The ones relevant to delves:
- `catch_bab_al_hawa_shaft_winch` (L295, "Bore-Head Diving Winch")
- `dalab_ledge_cable_lift_winch_rig`
- `fg_kradz_vent_shaft_tripod_rig`
- `yuni_grand_vault_geothermal_governor`
- `fb_moonpool_nephrite_dive_winch_rig`
- `hookfleet_salvage_tug_careen_winch_rig`
- `eternian_canal_miter_lock_winch_rig`
- `torus_forest_ring_waterwheel_lift_rig`
- `locus_pumpjack_walking_beam_rig`

The NPC clip `crank_windlass` is already shared (L18, L31).

### B4. Gear, fits and peoples (already authored)

**Items** (`godot/data/items/items.json`; per-sex `xxx_f_`/`xxx_m_` prefixes stripped):
- Delvers and salvagers: `delver_{boots,breeches,brow_lamp,cap,hod,smock,wraps}`, `sulfur_delver_*`, `rad_delver_hood`, `lodestone_delver_coat`, `geo_20_geode_delver_*`, `salvager_{boots,cap,coat,gloves,harness,rig,vest,winch_basket,condenser…}`, `scav_{cap,jacket,pack}`
- Divers: `diver_*` (casque, frame, scrubber, lamp_bracers, salvage_pack…), `copper_diver_{helmet,dress,airtanks,leadboots}`, `car_bore_diver_lamp_hook`
- Winches: `winchman_*`, `surface_winch_pack`, `salvager_winch_basket`, `fg_stairman_rope_gin_hook`
- Climbing and prying: `prybar_coil_pack`, `grapnel_rack`, `copper_grapnel_pack`
- Light: `torch`, `lantern`, `msh_tungang_lamp_staff`, `msh_zeijani_glow_fungus_lantern`
- **Historians**: `monk_{kesa,pandita,bookpack,…}`, `order_*_chronomonk_*`, **`hist_lead_relic_caddy`**
- Relics and weapons: `stolen_relic_bundle`, `relic_futuristic_{carbine,gun,cannon}`, `relic_sniper_rifle`, `msh_ancient_pneumatic_harpoon_rifle`, `msh_stalker_salvaged_hook_blade`

**Outfits** (`godot/data/characters/peoples.json`, `godot_native_peoples.json`):
- Salvagers: `salvager`, `pyl_salvager`, `carcosa_scavenger`, `tethis_arcology_salvager`, `nazar_salvage_chaingang`, `under_drum_salvage_broker`, `abyss_salvage_scavenger`, `huk_salvage_wright`
- Delvers: `valley_rad_delver`, `potch_seam_delver`, `kam_peak_bronze_delver`, `geo_20_geode_delver`
- Divers: `stair_bore_diver`, `sump_diver`, `tethis_diver`, `copper_hardhat_diver`
- Winch: `rift_cable_winchman`
- Monks: `monk`, `chronomonk`, `visiting_monk_scholar`, `lu_tze_melon_monk`, `monk_*` colour orders
- Enemy: `reliquary_lich`

Activities: a `historians` group (`activities.json` L52+).

**Clips** (`godot/data/characters/clips.json`):
- Present: `ladder`, `ladder_on`, `ladder_off`, `ladder_slow`, `climb` / UAL2 `ClimbUp_1m` ("Climb up a ledge"), "Climb out of water", `crouch_walk`, UAL1 `Crouch_*`, `Swim` / `Swim_Fwd/Idle`, `lantern` / UAL2 `Idle_Lantern_Loop`, `pickaxe` / `dig`, `pick_up`, `open_door`, `push`, `hookfleet_salvage_torch_cut`, `cflit_vent_coral_pry` (prying with a lantern), `pirate_grapnel_pike_board_pull`, "Haul well-rope hand-over-hand", `cflit_moonpool_jackknife_dive`, `crank_windlass`
- **Missing**: rope descent / abseil, ledge shimmy / hang-traverse, prone crawl, **lockpick / mechanism work**, lever pull, torch wave / ignite, squeeze-through, swim-underwater with a lamp, a careful "probe the floor" step, a relic lift or cradle carry

---

## C. Recommended scope

### C1. Design principles (drawn from canon)

1. **Plan-first, deterministic.** The JS KCAVERN/interiors plan is the one source, baked to JSON/bin, and Godot consumes it (as KCavern and Dhelv already do). Seeded variation sits on top of authored skeletons. No runtime random generation.
2. **One dominant hazard per ruin**, plus the generic ones (`ancientsvalley` L272).
3. **Dead cyan, warm firelight.** Delvers bring the light. The lit cyan corner is the reward.
4. **Relics are rare and physical.** They go into escort transit and feed the RELICS-SCOPE verbs.
5. **Zero English, except** Ancient plates and stencils.
6. The **Historians compete**: they may claim, seal or bargain for RC-6 finds.

### C2. Phases

| Phase | Ruin type / site | Systems built | Reuse |
|---|---|---|---|
| **P1 MVP: Lava tube + Historians' vault** at **Tiguantin Viejo First Monastery** (canon L158; built V3/V4) | KCavern tube; the skylight shaft with a **winch descent**; a buried vault behind a **sealed Ancient door** (English plate); the half-buried megalith circle as a glowing set piece | (1) **KDelveMove**: crouch, ledge climb-up (1 m), ladder, a winch/rope "seat" descent as a carried ride. (2) **Port of KCAVELIGHT** (underground switch, exposure ramp, carried-light record, lamp fuel). (3) **KLoot**: deterministic tables by tier/RC and a relic item with `relicEdits` emission. (4) A **delve save delta** (`user://delve_edits.json`, append-only like `core/edits`) for looted, opened and collapsed state. (5) 2 trap kinds: pressure-plate dart, a deadfall from a `rockburst` record | `kcavern.gd`, `tv_archive.gd`, `cliff_lift.gd` (cage), `tunnels.gd` (rockburst/seal), `khazard_set.notice`, `lamp_pool.gd`, `hist_lead_relic_caddy`, monk/delver fits, `crank_windlass` |
| **P2 Ancient arcology tower** (Ancient's Valley open towers → Hexahedron later) | Lobbies, stair storeys, weak floors, rubble-blocked routes, roof loot | Climb/mantle on ruin edges; **perception-driven weak-floor spotting**; Ancient service robots (watcher, sweeper, lamplighter) as the "inhabitants"; collapse chase | `kruin.gd from_climb`, `godot/data/valley/climbs.json`, `ruin_test.gd`, `kits/ancients`, `kits/mechs` (needs a port), `kcombat_*` mech profiles |
| **P3 Flooded wreck / sunken ship** (Tethis flooded lab, Noah's Regret holds, Grrmp-Sump) | Flooded decks, air pockets, a pump-down station | Swim + breath, a diving-dress state (lead boots = walk the floor), `inrush`, **a pump Hero Station** that lowers the water level over time | `water.gd` (hazard), `breath.gd`, `underwater_fx.gd`, `kits/ancients-interiors` (`ancient` vs `occupied` dress), diver fits, `fb_moonpool…dive_winch_rig`, `catch_bab_al_hawa_shaft_winch` |
| **P4 Rift bores & caverns** (Rift line stations, Loj Twenny, The Tubes, gypsum maze under the Pile) | Long bores, a station void, crystal-cleft shrines, maze | Gas pooling, seal doors, Tungang NPCs (neutral/trader), **maze generation from KKARST** | `ANCIENT-TUNNELS.md` §5, `dhelv_nav.gd`, `kits/tungang` (needs a port) |
| **P5 Vault (apex)** | Grand Vault doors, Longsong depths, Hub 01 | Multi-stage seals, an SCP-style register UI (HUD English OK), RC-6 taint | RELICS-SCOPE T4 |
| **P6 "Labyrinth"**: Babel, the House | Non-Euclidean loops via portal rooms | Interior cells without world coordinates (`ancientsvalley` L263) | Streaming "no-coords place" |

### C3. Systems to build (specific)

1. **`godot/krator/delve/kdelve_move.gd`**: a traversal state machine layered on `world_walk.gd`'s CharacterBody3D.
   - States: walk, crouch, climb_up (≤1.2 m), ladder, rope/winch seat, shimmy, swim, crawl.
   - Uses volumetric marker shapes (Area3D) baked from cavern/walk records. No trimesh.
2. **`kcavelight.gd`**: the Godot twin of `core/cavelight/10-core-cavelight.js`.
   - Kinds table, underground test, exposure ramp, the openings' daylight.
   - Drives `lamp_pool.gd`. The player light is a record with fuel.
3. **`kdelve_site.gd`**: a site descriptor.
   - Fields: `{id, tier, theme, entrances, cells[], hazards[], loot_nodes[], stations[], relic_slots[]}`.
   - Loads KCavern/KRuin/interiors and registers with `world_stream.open_place`.
4. **`kloot.gd`**: deterministic `KRAND.hash(seed, site, node)` rolls.
   - Tier weights from RELICS-SCOPE L41-44; RC class from the site's home list.
   - Scrap/cell/biogel goods go to `kinventory`. A relic emits `relicEdits`.
5. **New `kmechanism` trap kinds** for Ancient traps. They sit beside KTRAPS and register into `KHazard.STATES` the same way:
   - pressure plate, dart wall, blade sweep, crush door, auto-turret (dormant/waking), sealed-gas room.
6. **Save:** `kdelve_edits.gd`, an append-only id-keyed delta log mirroring `core/edits`. It is replayed on site load and covers opened, looted, collapsed, flooded-level and seal state.
7. **Streaming:** a "below-ground" flag on a place. It switches cavelight and the sun mask, and pins site chunks while the player is inside. A portal-cell type covers P6.

### C4. Content lists

**Fits** (reuse first):
- **Salvager tier ladder**: poor `scav_*`, common `salvager_*`, guild `huk_salvage_wright` / `under_drum_salvage_broker`.
- **Delver**: `delver_*` + `delver_brow_lamp`; variants `rad_delver_hood` (Valley) and `sulfur_delver_*` (vents).
- **Historian field kit**: `monk_*` + `hist_lead_relic_caddy` + `chronomonk`. **New:** a Keepwell operative field habit (saffron, lead-lined satchel, seal stamps, a book-hand register board).
- **Diver**: `copper_diver_*` / `diver_*`.
- **New:** a winchman/rope-team harness with belay rings; a Tungang lamp-code headgear.
- All of these must follow "salvage worn as a relic" (L205).

**Props:**
- Ropes and gear: rope coil, belay stake, piton set, grapnel (exists), rope ladder, knotted descent line, prybar (exists), carbide lamp, oil torch (exists), glow-fungus lantern (exists), chalk/ochre waymark kit.
- **Relic objects**: energy cell, data slate, cyan strip fragment, Ancient chassis plate (English allowed), biogel cradle, RC-class hero relics.
- **Vault set**: the SCP-style register plaque (Krator script), seal wax disc, lead casket.
- Ancient door panels: sealed / jammed / powered.

**Hero Stations** (new, built on `hero_station_rig.gd` patterns):
- **Delve Shaft Winch** (a Historians variant of `catch_bab_al_hawa_shaft_winch`)
- **Bilge/Siphon Pump** (P3 water-level driver; `locus_pumpjack` pattern)
- **Counterweight Cage Lift** (`cliff_lift.gd` in a shaft)
- **Ancient Door Crank / Cell Socket** (insert an energy cell to power a door)
- **Expedition Camp Brazier & Map Table** (the pillar L13 camp)

**Textures:**
- tarnished seamed white metal, dead cyan strip (emissive off/on), board-formed concrete moss/stain, basalt tube wall (exists: `stone.basalt` in TV), gypsum crystal, rust-bloom hull plate, silt-coated deck, biofilm water line, Ancient English stencil decal atlas (exception law)
- Owed per `ANCIENT-TUNNELS.md` §5: a precast segment lining

**Animations:**
- New clips listed in B4 "Missing", plus the relic cradle carry and an "insert cell / turn crank" clip (`crank_windlass` covers the crank).

**Enemies and fauna per type:**

| Type | Enemies and fauna |
|---|---|
| Lava tube | cave fauna (`kits/fauna`), Tungangs (neutral) |
| Arcology | Ancient service mechs (watcher, sweeper, lamplighter, trooper), Stalkers near Hub 01, bandits / Nazar chain-gangs |
| Flooded wreck | Ring Sea depth fauna (`biomes/deeps` §7), Frogmen at Grrmp-Sump, pirates in the occupied dress |
| Valley | mutants, extraplanars, machines that share silhouettes (L281) |
| Hexahedron | Screamers |
| Pile | Lizardmen |
| Hub 01 | Stalker swarms |

### C5. Test contract (headless, matching existing style)

- `tests/delve/kdelve_move_test.gd`: climb-up succeeds at ≤1.2 m and fails at 1.5 m; ladder enter/exit; the winch ride carries the walker; swim breath drains, the `inrush` level rises over the feet and dose scales.
- `tests/delve/kcavelight_test.gd`: golden numbers against `core/cavelight/test-cavelight.js` (the under test, the exposure ramp, nearest-N), each with a negative control.
- `tests/delve/kloot_test.gd`: determinism (same seed, same rolls), tier weights within tolerance over N, no relic at T1 surface veins.
- `tests/delve/kdelve_edits_test.gd`: loot, collapse, reload, then the state persists; replay is idempotent.
- Site tests per phase, following the shape of `tiguantin_viejo_test.gd`:
  - every route from the entrance to the vault resolves on the navmesh (`dhelv_nav` pattern)
  - **0 trimesh**, 0 English `Label3D`
  - all loot nodes reachable
- Extend `ruin_test.gd` with mantle onto a weak piece and perception-gated avoidance.

### C6. Open questions for the owner

1. **Which MVP:** the Tiguantin First Monastery (Historians, lava tube; most already built) or the Stair / Bab al-Hawa bore divers (salvage economy; LORE L114)?
2. **What "labyrinths" means:** Babel "the House" (space anomaly), the gypsum mazes, or a new Ancient maze facility? In canon the "Labyrinth" is a biome.
3. **Generation:** authored skeleton plus seeded dressing (recommended), or fully procedural per visit? Can ruins **re-seed** (respawning loot) or are they finite, with the RELICS-SCOPE vein depletion persisting?
4. **Historians' stance on the player:** can they claim RC-6 finds by force? Does the Vault entry rule (L731) bar the player unless they join or ally?
5. **Salvage law:** who owns a ruin's salvage (claimant polity, first finder, guild charter)? Are unlicensed digs a contraband offence (no explicit "salvage law" text was found; only Voth crown salvage (L51) and the Dalab biogel monopoly (L54))?
6. **Canon colour clash:** the Historians' **saffron** is the Order's colour (L732), but Longsong uses "the Order's blue" (L745). Which one should the field kit use?
7. **Traversal depth:** a full climbing system (free-climb any marked surface) or contextual marked climbs only (cheaper, and fits the volumetric-collider rule)?
8. **Death/failure in a delve:** lose your carried loot? Can a camp at the entrance (pillar L13) act as a respawn/save point?
9. **Are the Ancient mechs hostile by default,** or "keepers at their routines" (Wheel, `ancientsvalley` L276) that only defend?
10. **Port budget:** port `kits/mechs`, `kits/ancients-interiors` and `kits/tungang` to `godot/data/kits` now? Disk is nearly full.
