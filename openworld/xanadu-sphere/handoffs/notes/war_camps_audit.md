# War & War Camps: read-only audit (branch `gemini-garments`, 2026-12-03)

Repo: `C:\Users\travi\Documents\krator-garments`. Nothing in the repo was changed (`git status --porcelain` showed 0 before and after). No Meshy calls were made. Scratch scripts are in `<brain>/scratch/audit1-4.py`.

**Bottom line.** War is *designed but deferred*. Raids are built and tested. **Armies, sieges, `rows` castra and fronts are not built anywhere.** `core/camp/PLAN.md:525-530` says "Armies (later) … waits until ventures and raids are proved". Raids are now proved (`test-camp-raid.js` 11/11 and `test-raids.js` pass, both run today), so the gate is open. The strongest asset base is the **Izani Legion**: a full garment set, a weapon set, war-walkers (Castra, Turris), and a lore anchor (*a legion camp under Hook's pyramid at game start*). Godot already has a working precedent for handing a sim battle to live combat in **Esper** (`godot/esper/es_fight.gd`).

---

## A. Canon

### A1. LORE.md
| Fact | Cite |
|---|---|
| Firearms are musket and cannon level. The Republic is best at them. Ancient automatics are kept going but ammo is scarce. **Izani shields made projectiles useless for centuries. They are coming back since the shields fell.** This sets the doctrine: pike/shield lines plus emerging guns and rockets. | `LORE.md:212` |
| Vehicles are rare. Izani mechs are the main war machines. Terrain limits wheels. | `LORE.md:211` |
| Big beasts do most of the work. Mounts and draught animals = horse-line equivalents (millipedes, beetles, salamanders). | `LORE.md:210` |
| **Reconquest of Hook.** Vinzenda IX reformed the military and took Hook a few months before game start. Mechs breached the wall. At game start Hook has *"a legion camp under the pyramid and two war-walkers on the Hook"*, a curfew, and a Vothic fleet over the horizon. | `LORE.md:335`; `settlements/hook/PLAN.md:163,168,313-314` |
| **Veterans' enclaves** (Dilihan, Shell, Nusidi): every settler is bound to muster. This is a natural levy/muster system. | `LORE.md:337` |
| Mutiny of the 3rd Legion founded the Iron Republic. Roketstad was the munitions hub. | `LORE.md:319,353` |
| Talovolci tribute was recruits for the Legion. | `LORE.md:346-348` |
| Rishtowar VII's expedition (Xanadu army plus hired Yuni riflemen) was destroyed by a Lizardmen rising. This is the template for a campaign that fails. | `LORE.md:1021-1026` |
| Kimr Hawrog war-king, champion feuds, *mara*/*ffiwd* houses. War is fought by champions where possible. | `LORE.md:1328-1352` |
| Hexahedron tribe: autarchic out-villages and **war-camps**. | `LORE.md:438` |
| Shumari Mamluk inversion: slave-soldiers, then open recruitment through the Ordeal. | `LORE.md:1152-1153` |

### A2. Simulation and region scopes
- **`core/camp/PLAN.md`** is the master design:
  - Every venture follows `muster → march → assault/work → return → disband` (`:335-341`).
  - The planned `rows` formation is *"a war camp or an army. Tents in streets by unit, mount lines, a feasting or command tent at the head, no herds … Later, the Izani castra"* (`:182-184`).
  - Raid strength = warriors × arms × mounts × morale. Defence = militia, garrison, walls and allies (`:374-381`).
  - Balance rules: standing, 15 % / 2 % caps, sack only below the 0.4 "broken" threshold, budgets, retaliation, the contested Nusidi (`:383-401`). The *"only something else (the player, **a war**…) brings a town to 0.4"* line (`:390-392`) is the hook for war.
  - Armies are tens of thousands at most, laid out as castra, with a supply train that is a chain of caravans. A siege camps for weeks (`:525-530`).
  - The `venture.kind` enum already includes `'army'`. Phases include `'muster'`. `band.kind` includes `'warband'|'army'`. `site.kind` includes `'muster'` (`:109-118`).
  - Phase table: "Later | Armies and sieges (`rows` castra); Painted Men and Free Giant war camps" (`:665`). Culture gaps: Painted Men, Screamers and Giants have no tents (`:160-162,670`).
- **`core/simulation/PLAN-POLITICS.md:67-80`** has the contest kinds:
  - **Front** (always live): Hook (Voth/Iziz), the eastern Rift (Xanadu/Lizardmen), Leng (Eternians/yetis), Nusidi and Port Goto (Beast Riders/Iziz). A handover changes the flag, garrison and taxes, *never the people*. Losses are capped.
  - **Latent war** list: Republic/Dilihan or Ardent, Hykkousoi/Voth, Dalab/Tungangs …
  - **Rising**.
  - Open questions on fronts' cycles and whether wars can wake without the player (`:81-91`).
  - Refugee camps are core/camp camps (`:98-101`).
- **`core/region/MERCENARIES-SCOPE.md`**:
  - Companies are KCAMP bands of 24-120 fighters plus smith, chirurgeon and quartermaster (`:12`).
  - Contract kinds `garrison | field_campaign | siege_assault | anti_raid_sweep` (`:21`).
  - MC-01..12 table (`:44-57`). 10 bourses (`:73-82`).
  - Pay/advance/retainer and the finite pool of ~3,800-5,500 fighters (`:88-95`).
  - Closed interiors: Eternia and Dalab (`:96-98`).
  - **Heavy walkers and siege mechs are a state monopoly. Mercenaries get at most 1 light walker or one bronze/spin-rocket battery** (`:99-100`, Ruling #88).
  - Unpaid for more than 14 days: guild companies break off, freebooters flip to outlaw (`:101-104`).
  - Player as employer or captain, including `siege_assault` contracts (`:105-107`).
- **`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md:9-38`**: `orderliness` 0..1. **A city conquest drops it by 0.45-0.60 at once and spawns deserter/looter splinter bands** (`:27-30`). This is the war-aftermath link to bandits BF-01..10. It is already coded: `SIM.onCityConquered` at `core/simulation/77-sim-6-outlaws.js:23,270`.
- **`core/region/CONVOY-LOGISTICS-SCOPE.md`**: `grand_convoy` of 40-120 beasts with an MC escort (`:27`). Three-tier world/abstract/presented execution (`:29-36`). Escort vs. ambush (`:112-118`). This becomes the army supply-train model.
- **`core/region/CONTINENTAL-SCOPE.md`**:
  - Soldiers are census trade #19 (`barracks`, `fort`). Inputs are arms, armour, gunpowder, shot and mess rations (`:232`).
  - The gunpowder chokepoint is saltpetre + sulfur (`:101`, Ruling #72).
  - Giant muster towns: Daridel (`:62`) and Daranch (`:67`).
- **`core/simulation/PROPOSAL-RAIDING-FACTIONS.md`**: Scyvoi have ~240 KCAMP bands (`:62`). Screamers have **54 bush war-camps** (`:101`) and need a foot-only `screamer` culture row (`:115`). War paints are listed for the Painted Men (`:145`).
- **`openworld/*.json`** has **no armies, fronts, garrisons or musters**. A regex pass found only `fort` (7 in SITES, 24 in world-pins, 101 in populations, 36 in net51) and one each of `garrison` and `muster` in SITES. Fronts and garrisons will need a new data file.

---

## B. What exists

### B1. Sim (JS `[G data]`, all node-tested)
| Piece | State | Cite |
|---|---|---|
| `KCAMP.census/pitch`, formations `ring`/`horseshoe` only | built | `core/camp/30-camp-pitch.js:7,99,118` (**`rows` and `ordo` are not implemented**) |
| `KCAMP.halt` laager/line | built, 25 culture rows | `core/camp/50-camp-tents.js:154-201`; `test-tents.js` ALL PASS (laager and line for 25 dresses) |
| `KCAMP.CULTURES.outlaw` generic war-camp, lookouts | built | `core/camp/50-camp-outlaw.js:47`, README `:28` |
| Raid resolution plus caps | built | `55-camp-raid.js`, `66-camp-raid.js`; host `core/region/52-region-raid.js` |
| World tick, hand-over, caravans | built | `60-camp-world.js`, `65-camp-trade.js` |
| Beasts' appetite, pack and pace (supply math) | built | `50-camp-beasts.js` |
| `SIM.stance` | built | `core/simulation/77-sim-1-world.js:25` |
| `SIM.outlaws`, `orderliness`, `onCityConquered` | built | `77-sim-6-outlaws.js:13,270` |
| `SIM.contract` (mercenaries), `SIM.convoy` | **not built** (grep finds only "contract" in comment headers) | — |
| Army venture, siege, front, battle resolver | **not built** | — |
| GDScript KCAMP port | **only** `KCAMP.fleetWorld` twin | `godot/deep_ward/dw_sim.gd:6` |

### B2. Godot systems
- **Combat stack** (`godot/krator/combat/`):
  - `KCombatBrain` handles stances, parry and dodge.
  - `KCombatDirector` gives attack slots: *default 2, configurable 1..3 per defender*, plus paired exchanges and RTWP pause (`kcombat_director.gd:1-3`).
  - `KCombatAI` gives orders `attack/hold_at/no_orders` (`kcombat_ai.gd:1-15`).
  - Cultural AI doctrines: 4 maritime ones, including a *shield-wall* and a *volley-then-rush* (`combat_ai.gd:1-8`).
  - `KCombatArms` covers gun/throw/beam/shield (`kcombat_arms.gd`). `KCombatStats` covers 7-limb health and bleed.
  - `KWeaponsData` is maritime/Andarū-centric (`weapons_data.gd:1-9`). **There are no land-army weapon rows (pike, musket line, rocket).**
  - Headless suite: `combat/test_combat_headless.gd`.
- **`godot/krator/party/kparty_combat.gd`** runs a party fight with stances `player/ally/neutral/hostile` and eases shoulders apart (`:23-43`). It is built for squads, not for 100s.
- **Esper (the model to copy).**
  - `es_sim_layer.gd` has `MUSTER`/`DEFEND`/`SALLY` acts: militia to the wall, lancers sally (`:1290,1478-1499,1538-1540`) and `_strike()` (`:1554`).
  - `es_fight.gd` hands the sim raid to live `KPartyCombat` within `LIVE_M=260 m`, with `TIMEOUT_S=150` and stat blocks for LANCER/RAIDER (`:20-34`). The sim's books receive the outcome.
  - Tests: `godot/tests/esper_test.gd:292-316` (raid calendar, cooldown, forced raid).
- **`godot/krator/sim_crowd.gd`** (~150 KB): culture crowds with `step_crowd_lod` cadence-jittered far/near LOD (`:320-368,1026`) and tier-outfit records (`:1229-1245`). A "Palanquin party formation" exists (`:1588-1592`). **There is no formation or marching-block logic.** It is the likely base for battle LOD.
- **`godot/krator/caravan_spawner.gd`**: no escort, guard, mercenary or ambush code (grep returns empty).
- **Tents in Godot**:
  - `godot/data/kits/tents.glb` (33 MB) plus `.json`.
  - Already used in `esper/es_town.gd:220` (refugee tents), `crater_fire.gd:163` and `catch_bowl_network.gd:24`.
  - Kit facts: 25 `tn-<form>-<size>` defs, including `ridge` ("army ridge tent"), `marquee`, `roundend` (mess), `fly` (stables), `screen` (latrine), `wagon`. There are 11 roles including guard, mess, stable and latrine, and dresses including `iziz` and `republican` olive army canvas (`kits/tents/README.md`).
  - The guard role furnishes a weapon rack and a training dummy (`kits/tents/src/46-tn-roles.js:29`).

### B3. Content inventory
**Soldier tiers** (regex over tier ids in `godot/data/characters/godot_native_peoples.json`, 63 peoples). Roughly 215 military-pattern tiers out of about 1,150 (counts are approximate; the regex catches some false positives such as `steward`). Per culture:

| Culture | Military tiers |
|---|---|
| izani | 11 (legionary, `izn_legion_pilum_oval_hastatus`, `izn_legion_pugio_optio`, `shl_siege_guard`, watch, …) |
| chichani (Voth) | 11 (janissary, ordinator, …) |
| tabisti | 10 (incl. 3 `tab_merc_*` companies) |
| iron_republic | 3 (`line_musketeer`, `artillerist_rocketeer`, `tunnel_sapper`) |
| scyvoi | 4 (chariot fire-lancer, horse archer, …) |
| talovolci | 4 (incl. `izani_legion_comandaros`) |
| beast_riders | 5 |
| painted_men | 5 |
| dalabites | 3 |
| kimr | 3 |
| bandits | 4 (incl. `ih_legion_deserter`) |

**Thin or empty for soldiers:** fellgangs 1, lizardmen 1, yusar 0, korona 0, throne_kipuka 0, extraplanar 0. The legacy `peoples.json` has 0 for dalabites, kimr, fellgangs and lizardmen.

**Garment pieces** (`godot/data/characters/pieces/**`):
- 16,604 GLBs. About 2,478 match armour tokens.
- **Izani legion is complete:**
  - `iziz_*_legion_{galea,segmentata,manica,pteruges,caligae,sarcina}`
  - `izn_*_{hastatus,optio,princeps,plumbata,explorator}_*`
  - `iziz_*_praetorian_*`, `iziz_*_pc_legatus_*` plus `_vexillum`
  - `shl_*_siege_lorica`, `pyl_*_decurion_lorica`
- **Weapons:** `msh_izani_legion_{scutum,pilum,gladius,hasta,plumbata,manuballista,clipeus,parma,pugio}`, `msh_iziz_talia_*`.

**Siege and artillery** (`godot/data/vehicles/vehicles-manifest.json`, 21 "war machine" entries):
- `iz_castra` *"walking camp: deck ballista"* (`:2574`)
- **`iz_turris` *"walking siege tower: three ballistae", crew 12, variant "Siege Works"*** (`:3056`)
- A pile-driver *"Now it breaks gates … IX Cohort"* walker (just above `:3056`)
- `hl_rep_rocket_rack` (republican, `:40572`)
- `ancients_aa_battery` (`:37044`)
- `hykHexareme` siege warship (`:520`)
- `godot/data/vehicles/frontier_barges_wagons_artillery.glb` (1.47 MB, no sidecar json)
- Props: `msh_izani_legion_manuballista`, `relic_*_cannon/turret` (`godot/data/characters/props.json`)
- **Missing:** no trebuchet, field cannon, wheeled ballista, battering ram or mantlet line as standalone emplacement props.

**Banners:** 47 `family: banner` entries, e.g. `fellgang_court_war_standard` (`:20972`), `*_court_banner` and `*_common_banner` per culture. `vehicles_loader.gd:352` paints *"Iziz legion banners"* as generated canvas textures. There is no heraldry/unit-vexillum system.

**Hero Stations** (`godot/krator/hero_station_rig.gd`, ~122 entries). Martial-adjacent:

| Station | Line |
|---|---|
| `ard_tolbooth_muster_bell_rig` *"summons pike companies to contract"* | `:226` |
| `ard_bronze_bell_gun_casting_pit` | `:174` |
| `ard_saltpeter_bronze_stamp_mill` | `:200` |
| `stalker_pneumatic_gategun_turret` | `:375` |
| `fg_barricade_rail_portcullis_rig` | `:498` |
| `drum_cauldron_arena_portcullis_rig` | `:1177` |
| `noahs_regret_lantaka_proofing_battery_rig` | `:1596` |
| forges: `htalei_burdinola_forge_station` | `:632` |
| forges: `valapo_twin_bellows_iron_hearth_rig` | `:1505` |
| forges: `fb_paktong_bellows_smelt_hearth_rig` | `:1374` |
| signals: `iziz_palace_signal_heliograph_rig` | `:280` |
| signals: `dalab_span_pillar_signal_watch_rig` | `:483` |

**Missing camp stations:** forge wain, siege-engine crank, field kitchen, surgeon's table, command map table.

**Clips and activities:**
- Exists: `DRILL` (`activities.json:2557`), `WARDEN_DRILL` (`:3756`), `GUARD` (`:2328`), `PATROL` (`:2483`), `HEAL` (`:1967`), `COOK` (`:1764`), `PITCH_TENT`/`STRIKE_TENT` (`:3276/3267`), `QUENCH_FORGE` (`:3575`).
- Clips include `spear_walk` (`clips.json:414`), `spear_thrust`, `shield_raised`, `reload_kneel` (`:654`), `voth_tufek_kneel_aim_fire`, `pirate_lantaka_swivel_brace_fire`, `hayrant_repeating_crossbow_burst`, `crank_windlass`, `tent_pole_raise`, `tent_peg_hammer`, `hammer_anvil`, `forge_pump_bellows`, `cook_stir`, `sweep`, `slave_chaingang_trudge_haul`, and "Sweep world map table & place theater pins" (a command-tent clip).
- **Missing:** pike *set* / brace-for-charge, volley-rank fire/step-back, march-in-step, salute/present arms, bandage/stretcher carry, ram swing, ballista wind-and-loose, sentry challenge, horse-line grooming.

**Catalog and interiors:**
- Room programs `guard`, `war_room`, `armoury` (`kits/interiors/src/30-programs.js:57-59`).
- Catalog keys hit `barracks` 248×, `armoury` 82×, `palisade` 17×, `weapon rack` 5×, `stockade` 3×.

---

## C. Recommended scope

### C0. Design stance (to confirm with owner)
War = **ventures of kind `army`** on the existing KCAMP machine, bounded by PLAN-POLITICS "Front" rules: off-screen it only moves within bands, and conquest needs the player. Battles resolve abstractly and are fought live only near the player, as in Esper. A battle is never 1:1 at scale: **at most 24-40 live brains per side; the rest are crowd-LOD blocks.**

### C1. Phased plan
| Phase | Deliverable | Reuse | Test contract |
|---|---|---|---|
| **W0 data** | `core/camp/67-camp-army.js`: the `KCAMP.army(spec)` venture (muster from towns/bands/MC contracts, march with supply = days of food from `50-camp-beasts` pack/pace, siege, battle, disband). `KCAMP.WAR` caps. `openworld/fronts.json` (Hook, Nusidi, E-Rift, Leng; garrison sizes per fort pin). | `66-camp-raid` resolve plus caps, `60-camp-world` tick/books, `SIM.stance`, `onCityConquered` | `test-army.js`: muster leaves towns' labour short then returns it; books balance (rations consumed = carried + foraged + bought); 10-yr no-player run with no conquests and fronts staying in band; a negative with caps off |
| **W1 castra** | Implement **`rows`** in `30-camp-pitch.js`: streets by unit (contubernium → century blocks of 8-10 ridge tents), via principalis/praetoria, principia (command marquee) at the head, horse/beast lines, forge, mess `roundend`, latrines (`screen`) downwind, field hospital, ditch + palisade loop with 4 gates. Size by census (100 → 5,000). Variants: Izani castra (square), Republic line camp, nomad `rows` (Scyvoi great-tent head), outlaw `rows` (MC freebooters). | `KCAMP.pitch` boxes, `tentDims`, `KCAMP.check`, tents roles | Extend `test-camp.js`: no overlap, all inside the palisade, latrines downwind of the mess, principia at the head, gates on the streets, deterministic ids, 5,000-person camp under 2 s in node |
| **W2 MVP Godot scene** | **Hook legion camp** (canon `LORE.md:335`): a GDScript port of `rows` (or a node-baked JSON like Esper's `esper-laid.json`) drawn from `tents.glb` with the `iziz` dress. 2 war-walkers (`iz_castra`, plus the pile-driver or Turris parked). Legion crowd via `sim_crowd` tiers (`legionary`, `izn_legion_*`). Daily cycle: reveille, `DRILL`, `PATROL`, `COOK`, `QUENCH_FORGE`, `HEAL`, watch rotation. | `es_town.gd` build-plan pattern, `sim_crowd`, `hero_station_rig` | A headless `warcamp_test.gd` with PASS/FAIL lines: every tent on ground (probe), no clip with the walkers, ≥95 % of crowd slots resolve outfits, the watch roster covers 24 h, plus a Vulkan contact sheet |
| **W3 muster and sally live** | Muster bell rings, then soldiers walk to the parade ground and form blocks. A raid or a Vothic landing is handed to `KPartyCombat` à la `es_fight.gd`. New `KCombatFormation` helper: rank/file slots, hold, wheel, advance, pike-set, volley-rank (drives `KCombatAI.hold_at`). | `es_fight.gd`, `es_sim_layer` MUSTER/DEFEND/SALLY, `ard_tolbooth_muster_bell_rig` | Formation keeps spacing ≥ `SHOULDER_M`; a volley rank rotates; the outcome is written back to sim books; timeout calls it |
| **W4 battle LOD** | Three tiers: **live brains** (≤40/side near the player) → **animated crowd blocks** (`sim_crowd` far-LOD figures marching in formation, MultiMesh impostors beyond 150 m) → **abstract resolver** (Lanchester-style on strength = men × arms × morale × terrain, morale break at a threshold). Casualties feed `KCombatStats` for the live tier and counts for the rest. | `sim_crowd.step_crowd_lod`, `KCombatDirector` slots | 2,000 per side at ≥60 fps target on dev GPU; the same seed gives the same abstract outcome; the live tier's kills add up to the block totals |
| **W5 siege** | A siege venture camps for weeks (`PLAN.md:528`): circumvallation lines, sapping (`tunnel_sapper`, MC-11 Kradz), Turris/pile-driver assault on `wall` records, starvation via the target's stocks, surrender or sack (standing < 0.4). Aftermath goes to `onCityConquered`, then orderliness and bandit surge; refugees go to a camp (`PLAN-POLITICS.md:98`). | `66-camp-raid` sack rule, `77-sim-6-outlaws`, refugee camps | Starvation timeline matches the stocks math; no sack above 0.4; the surge fires once per conquest |
| **W6 cultures and mercs** | War-camp rows per culture (below). `SIM.contract` per MERCENARIES-SCOPE §4: the MC retainer, the 14-day default flip to freebooter `rows`/outlaw camp, Ruling #88 equipment caps. | `50-camp-outlaw`, MC table | Pay conservation; flip after 14 days unpaid; no MC fields a heavy walker |

### C2. War camps per culture (layout notes)
| Culture | Camp | Kit or gap |
|---|---|---|
| Izani Legion | square castra, ditch + stake palisade (*pila muralia*), principia, walker park | `tents` iziz dress plus mechs: **ready** |
| Iron Republic | line camp, gabioned battery, rocket park, powder magazine (downwind, isolated) | `republican` dress, `hl_rep_rocket_rack`; **need gabions, powder hut, field gun** |
| Voth / Chichani | janissary orta tents round the kazan (cauldron) and mehter drum | **gap**: no Voth tent dress (tents test lists `voth` rows: verify dress depth) |
| Scyvoi | `rows` war band led by the Tibetan great tent (`PLAN.md:183`), salamander lines, chariot park | `kits/scyvoi` |
| Beast Riders | mount roosts/lines, canopy war-camp | `beast-rider` dress; canopy not built |
| Screamers | 54 bush war-camps, foot only, **no tents** | **gap**: needs a `screamer` row (`PROPOSAL-RAIDING-FACTIONS.md:115`) |
| Painted Men | lean-tos, totem, war-canoe cache (`PLAN.md:670`) | **gap** |
| Free Giants / Talovolci | giant-scale rows (1.42×/2.0×) | **gap** (scale dims) |
| Lizardmen | `lc-hide/shield/seer/sail` war camps (`PLAN.md:160`) | partial |
| MC companies / bandits | `rows` or outlaw ring, lookouts | `50-camp-outlaw` |

### C3. Content lists
**Fits (new tiers or outfits).** The Izani already have a full set; for them the work is assembly only: legionary, optio, centurion, signifer/vexillarius, medicus, cornicen, camp prefect, plus a calo (servant) camp-follower. Other cultures need actual work:

| Culture | New fits |
|---|---|
| Iron Republic | pikeman (*jern'knekt*), drummer, battery officer |
| Voth | mehter drummer, kazan cook |
| Fellgangs, Lizardmen | ≥3 soldier tiers each |
| Kimr | Hawrog war-host (horned champion exists) |
| Camp followers (generic, culture-dressed) | sutler, laundress, farrier, surgeon's mate, water carrier, chaplain/priest, refugee |

**Props (catalog/trade, culture-socketed):**
- Fortification: palisade run + gate, ditch-and-stake (`pila`), gabion, fascine, mantlet, chevaux-de-frise, caltrops
- Arms storage: weapon/pike rack (exists 5×; extend), armour stand, powder keg + magazine, shot pyramid, arrow sheaves
- Camp gear: camp kettle/kazan, ration crates, bedroll rows, field-hospital cot + stretcher, latrine screen (exists in tents)
- Command: command map table, standards/vexilla
- Artillery: field cannon, wheeled ballista/scorpion, trebuchet/onager, ram with penthouse

**Hero Stations (new):**
1. Forge wain: mobile farrier-and-armourer cart, bellows plus anvil (clips `forge_pump_bellows`, `hammer_anvil`)
2. Siege-engine crew: ballista or trebuchet winch and loose (`crank_windlass` plus a new loose clip)
3. Field kitchen (`cook_stir`, ladle ration line)
4. Surgeon's tent table (`HEAL`, new bandage clip)
5. Command map table (existing "Sweep world map table" clip)
6. Muster drum/bell: reuse `ard_tolbooth_muster_bell_rig`, plus a legion cornu post

**Textures:** a heraldry system (per culture/unit field + charge + border, painted like the `vehicles_loader.gd:352` legion-banner canvas), unit vexillum numbers ("IX Cohort" already in canon), shield blazons per century, tent wear (exists), war paint (Painted Men/Screamers).

**Animations (new):** pike set/brace, push of pike, volley-rank fire + countermarch, march-in-step (block), present arms/salute, sentry challenge, ballista wind/loose, ram swing, sapper dig (reuse `dig`), stretcher carry pair, horse-line groom/water, camp chores (exist: peg, pole, sweep, cook, haul).

### C4. Reuse map (key)
`KCAMP.pitch/halt/check` → `rows` · `66-camp-raid.resolve` → battle resolver · `50-camp-beasts` → supply · `60-camp-world` → army tick/books · `SIM.onCityConquered` → aftermath · `tents.glb` + `46-tn-roles` → camp drawing · `es_fight.gd` + `KPartyCombat` → live battle · `sim_crowd` LOD → blocks · `hero_station_rig` → camp stations · `iz_castra/iz_turris` → siege · MC table → hired armies · BF-01..10 → deserter bands.

### C5. Open design questions (owner)
1. Can a latent war wake without the player (`PLAN-POLITICS.md:83`)? What is Hook's front cycle (`:90`)?
2. Max live soldiers per side, and should the player command formations (RTWP via `KCombatDirector`) or only fight in them?
3. Is the castra a static settlement layer at Hook (canon), or always a procedural `rows` camp?
4. Do Izani shields (`LORE.md:212`) still exist in the field? This changes the gun/volley value in the resolver.
5. Are mechs allowed in abstract battles (state monopoly, Ruling #88) as a multiplier, or only on-screen?
6. Casualties: wounded vs. dead split, field-hospital recovery rate, and the effect on town population (2 % raid cap analogue for war?).
7. Who gets tents first among the culture gaps (Screamers, Painted Men, Giants, Voth)?
8. Do campaigns use world-map columns (`SIM.group`) or the abstract `KCAMP.at` only until the player is near?
