# Blakhed Meeting Grounds (`godot/blakhed_meeting_grounds.tscn`)

High-altitude West Rift rim civic precinct, neutral Market Peace sanctuary, and Autumn Fair grounds built for Krator in Godot 4.7.2 (`+3,653 m`, `1.01 atm`, `Dsb` `+3 °C`, Day `262`, crisp `09:36` morning sun; Scale Model 5.1 px `(441.0, 1400.0)`).

- **Blind-Critic Verdict (Round 6):** `VERDICT: PASS` — **Architect `9.2 / 10` · Game Designer `9.1 / 10` · Atmosphere `9.0 / 10`** (`0` P0s, `0` Major P1s)
- **Footprint & Elevation Span:** `160 m × 184 m` (`X[-78..+82], Z[-68..+116]`) spanning **8 zones, 31 continuously walkable rooms, 44 face-aligned links, and 7 floor datums from `-3.2 m` (subterranean Dugout Ice-House) to `+4.2 m` (Double Hall Cable-Tension Gallery)**.

---

## 1. Zone & Architecture Map

| # | Zone ID | Elevation | Key Architectural & Narrative Features | Active Lamps |
|---|---|---:|---|---:|
| 1 | `bm_truce_square` | `0.0 m` | 16 cable-bound `3.5 m` Truce Monoliths (cardinal weapon-binding rails & water-and-salt basins), `7.4 m` inlaid Peace Ring, Uncarved Cable-Bound Peace Stone, Perpetual Hospitality Hearth, Timber-Framed Bronze Truce Bell, 16 stocked Autumn Fair stalls, wind-swept triangular pennants, hitched Traveller bay cob, 360° West Rift alpine amphitheater | 3 |
| 2 | `bm_double_hall` | `0.0 m` / `+4.2 m` | Corbeled double rail-plate portal, boulder-weighted mossy turf gable lashed by braided gale-cables to deadmen stones, 4 sunken peat hearths under hung iron smoke hoods, Bigun's horned seat & chained rulebook, **West 72-Peg Fowlers' Rope Wall (chalk-circled Empty Peg `#19`)**, **East 48-Slat Ice-Cutters' Tally Board (red-chalk Dalab `12%` toll mark)**, `+4.2 m` cable-winch & drum gallery | 6 |
| 3 | `bm_market_hall` | `0.0 m` | Hung iron balance weigh-beam, 4 rock-salt/cheese/grain/rolled-wool counters, `38 m` Ropewalk Twister-Jack track with **blade-nicked Peg `#19` rope sample**, charcoal-lit Salvage-Smithy with inverted mine-rail anvil & forged tool rack | 5 |
| 4 | `bm_heads_house` | `0.0 m` / `+3.6 m` | Coffered-ceiling Hearth Parlor with recessed stone fireplace, copper broth crane, suspended wrought-iron council ring-lanterns & 4-legged council table; framed arch to **10% Blaktol Compact Deeds Wall** & accord box; East Granary switchback stair climbing to open `+3.6 m` Lookout Porch | 3 |
| 5 | `bm_icehouse` | `0.0 m` / `-3.2 m` | Timber-and-turf Loading Bay portico with bolted iron hoist gantry & glacier sledges; insulated double airlock & `20`-riser sawdust ramp descending to `-3.2 m` earth-bermed Blue-Ice Vault lit **strictly by cold-blue bioluminescent `lanternlobelia` lamps (ZERO flame!)** | 3 |
| 6 | `bm_halting` | `0.0 m` | Airtight gable-sealed four-room hostel: Strangers' Common Hearth & feasting trestles, salvage-plate bunks, Traveller Coppersmith stake-anvil shed (warm forge light), and **Kradz Cavers' Vent-Tripod Cartography Alcove** (isolated cyan fungus-lamps & rim-adit contour maps) | 3 |
| 7 | `bm_cairn_hall` | `0.0 m` / `+1.8 m` | Approach steps to square drum with exterior stone squinches carrying an 11-course **corbeled rim-slate beehive dome** & zenith sky oculus; unbroken central floor medallion, Old-Compact Reading Stone, and Dead-Tally Shrine with **Tablet `#19` & crimson Wildcat's Feather** | 2 |
| 8 | `bm_fairfell` | `+0.6 m` / `+2.4 m` | Raised masonry Fair Judges' Stand (`+2.4 m`, Bigun fair seat, war-drum, tally slate, pitched mossy turf roof), hurdle-ringed Cob-Trotting Oval with 4 animated trotting cobs, caravan pens housing striped `2.4 m` Dalab pack-lizards & shaggy unnamed rim herds, and **Winterings Traveller Edge** (curved bow-top vardos, ribbed canvas bender tents, tethered cobs) | 1 |
| **Total** | **8 zones / 31 rooms** | **`-3.2..+4.2 m`** | **25 `[E]` interactables (`things.json`), 3 cross-zone mechanical links, 0 English in 3D** | **26 / 26** |

---

## 2. Canon & Craft Invariants

- **Strict Fauna Canon:** Travellers breed/race **cobs & ponies**, Dalab brings `2.4 m` **pack-lizards**, Fowlers trade cliff-flyer **eggs**, and the Fellgangs' rim herd beast is **strictly unnamed** (`"rim herds"` / `"fell-beasts"` only — enforced by `audit_plan.py`).
- **Character Lineage Canon:** Visiting **Dalab factors** use canonical green skin (`#9cae78..#4c6436`); visiting **Tungang Fixers** are strictly `0.94×` scale, pale, clean-shaven (`beard: 0`), zero braids (`braids: 0`).
- **Zero-Flame Ice-House:** `bm_z_icehouse.gd` contains strictly zero flame materials and zero warm lights; only cold-blue `lanternlobelia` chill-lamps illuminate the translucent pond-ice vault.
- **Zero-English-in-3D:** All 16 Truce Monoliths, Fowlers'/Ice-Cutters' plaques, Blaktol Deeds Wall, Cairn tablets, and Fairfell markers use non-literate carved/painted Fellgang pictograms and 5-notch shepherds' scores (`0` `Label3D` English strings).

---

## 3. Simulation, Cross-Zone Links & `KQuestFlags` Role Gates

- **70 Embodied Citizens (`bm_sim_layer.gd`, `bm_sim_bodies.gd`, `bm_sim_plan.gd`):** 34 Fellgangs, 14 Winterings Travellers (all 9 canonical clans), 4 Kradz Cavers, 6 disarmed Wildcat's Pack Envoys, 4 green-skin Dalab Factors, 4 Golden Tears Merchants, 2 `0.94×` beardless Tungang Fixers, and 2 Kimr Drovers — routed via `KMover` + `KTownWalk` (`0` catchups, `0` route failures over 7.5 continuous days) with conserved double-entry `KMoney` books (`0` residuals).
- **7-Day Rhythm & Shortcuts:** `[1]` Sa'arḍē Autumn Fair (`09:36` Day 262 / `11:00–16:00` Cob-Racing), `[2]` Vensḍē Weekly Truce Moot (`11:30` Peace Ring), `[3]` Sanḍē Double Meeting (`17:30` 4-Hearth Assembly).
- **3 Cross-Zone Mechanical Links:**
  1. **Bronze Truce Bell (`bm_truce_square`):** Summons envoys to the Peace Ring and shifts `market_peace`.
  2. **Double Hall War-Drum (`bm_double_hall`):** Calls the 4-hearth Double Meeting and updates the Town Head's Accord Archive sentiment.
  3. **Fairfell Judges' Drum (`bm_fairfell`):** Launches a live animated Cob-Trotting Heat and draws spectators south from the Square.
- **Opt-In Role Gates (`core/quest/roles/blakhed-meeting-grounds.json`):** Default `flags = {}` keeps all 3 gates closed with hospitable generic gallery/caver/fair fallbacks:
  - `blakhed_meeting.double_hall_floor_voice` — unlocked live in-scene by binding your weapon at a Truce Monolith rail and swearing at the Peace Stone (`quest.blakhed_truce_sworn`).
  - `blakhed_meeting.glazier_tungang_kinship` — opt-in via `--role-flag=origin.glazier_apprentice`.
  - `blakhed_meeting.fairfell_caravan_arbitration` — opt-in via `--role-flag=quest.pher_caravan_champion`.

---

## 4. Verification Suite (All 5 Automated Gates)

Run from the repository root:

```bash
# 1. Static plan, canon, zero-flame Ice-House, unnamed-herd & lamp-budget audit (23/23 PASS)
python3 godot/blakhed_meeting/tools/audit_plan.py

# 2. Architectural plan & link audit (8 zones, 31 rooms, 44 links, 0 faults)
/tmp/godot --headless --path godot --script res://tests/blakhed_meeting_plan_test.gd

# 3. 70-NPC MPFB2 outfits/clips, 7.5-day KMover/KMoney & paired neg+pos KQuestFlags test (17/17 PASS)
/tmp/godot --headless --path godot --script res://tests/blakhed_meeting_sim_test.gd

# 4. Human 1.74 m floor flood (-3.2..+4.2 m), 25/25 prompts, LookAudit & 3 cross-zone links (11/11 PASS)
/tmp/godot --headless --path godot --script res://tests/blakhed_meeting_walk_test.gd

# 5. Coplanar triangle check across all 8 zones (0 pairs across 492,817 triangles)
rm -rf /tmp/bm_tris && \
/tmp/godot --headless --path godot --script res://blakhed_meeting/tools/dump_tris.gd -- --out=/tmp/bm_tris --no-gi && \
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/bm_tris
```

---

## 5. Optional Meshy Hero Prop Slots

All hero props render with procedural PBR geometry today (`MESHY_API_KEY` was unset during VM construction). High-value swap-in `.glb` slots if Meshy sculpting is later enabled:

| Slot ID | Zone & Placement | Procedural Fallback | Notes |
|---|---|---|---|
| `bm_hero_peace_stone` | `bm_truce_square` `(-1.8, 0.0, 0.0)` | `Parts.peace_stone()` | Uncarved rim-slate monolith lashed in braided steel hawser |
| `bm_hero_truce_bell` | `bm_truce_square` `(-4.4, 2.5, -4.8)` | `Parts.bronze_truce_bell()` | Salvage-cast bronze bell with iron yoke & clapper (animated pivot) |
| `bm_hero_bigun_seat` | `bm_double_hall` `(-60.8, 0.54, -13.6)` | `Parts.biguns_seat_and_rulebook()` | Riveted rail-plate horned assembly chair & chained rulebook lectern |
| `bm_hero_weigh_beam` | `bm_market_hall` `(54.0, 2.6, 0.0)` | `bm_z_market_hall.gd` rig | Forged iron balance beam with chains & brass pans (animated tilt) |
| `bm_hero_mine_rail_anvil` | `bm_market_hall` `(54.0, 0.85, -21.2)` | `Parts.salvage_smithy_anvil()` | Inverted Ancient Tungang railway rail bolted to banded bellfir block |
| `bm_hero_copper_kettle` | `bm_halting` `(-56.5, 0.9, 43.5)` | `bm_z_halting.gd` display | Planished burnished copper kettle & Traveller coppersmith stake anvil |
| `bm_hero_pack_lizard` | `bm_fairfell` `(-24.2, 0.6, 81.8)` | `Parts.make_pack_lizard()` | `2.4 m` striped Dalab pack-lizard with strapped Nulab grain panniers |
| `bm_hero_rim_herd_beast` | `bm_fairfell` `(-26.2, 0.6, 80.2)` | `Parts.make_rim_herd_beast()` | Shaggy highland rim herd beast (canonically unnamed!) |
| `bm_hero_winterings_vardo` | `bm_fairfell` `(-56.5, 0.6, 94.0)` | `Parts.winterings_vardo_wagon()` | Painted bow-top Traveller vardo with spoked wheels & stove pipe |
| `bm_hero_wildcat_feather` | `bm_cairn_hall` `(47.74, 2.82, 48.18)` | `Parts.cairn_dead_tally_shrine()` | Barred crimson-and-white Wildcat's Feather laid beside Tablet `#19` |

---

## 6. File Manifest

- Scene & Host: `godot/blakhed_meeting_grounds.tscn`, `godot/blakhed_meeting_grounds.gd`
- Core Architecture & Materials: `godot/blakhed_meeting/bm_{plan,kit,mats,parts,zone,wares,words,touch,audio}.gd`, `godot/blakhed_meeting/things.json`
- 8 Zone Builders: `godot/blakhed_meeting/bm_z_{truce_square,double_hall,market_hall,heads_house,icehouse,halting,cairn_hall,fairfell}.gd`
- 70-NPC Living Sim: `godot/blakhed_meeting/bm_{sim_plan,sim_layer,sim_bodies,folk}.gd`
- Audit & Test Suite: `godot/blakhed_meeting/tools/{audit_plan.py,dump_tris.gd}`, `godot/tests/blakhed_meeting_{plan,sim,walk}_test.gd`
