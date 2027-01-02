# Summit of Mt. Abora Pilgrimage Shrine

**Scene:** `godot/mt_abora_shrine.tscn`  
**Host Script:** `godot/mt_abora_shrine.gd`  
**Blueprint:** `docs/xanadu-landmark-plans/plan_mt_abora_summit_shrine.md`  
**Registered Role Flags:** `core/quest/roles/mt-abora-summit-shrine.json` (site `"mt-abora-summit-shrine"`)

A multi-level, fully walkable Xanadui summit sanctuary perched atop the extinct volcanic caldera rim of Mount Abora (`+2,480 m` ASL 1:1 on Grēṭ-Āil, `site_px = (840.25, 1498.4)`), built to Citadel (`godot/citadel.tscn`) and The Black Ninth (`godot/black_ninth.tscn`) architectural, simulation, and section-cut standards.

---

## 1. Canon Physics & Alpine Biome

- **Atmosphere & Climate:** `1.174 atm` dense Earth-plus summit air (`+7.4 °C` mean / `-7.0 °C` winter pre-dawn rime wind), sitting `161 m` below tree line and `1,025 m` below permanent winter snowline.
- **Ecology & Materials:** Bare charcoal volcanic andesite, ruddy ochre-red tuff, dark basalt scree, wind-bent alpine scrub, and the still reed-ringed `640 m` extinct volcanic Crater Lake (*"Mirror of the Dome in Air"*).
- **Canon Invariants:** Strictly zero hypoxia/oxygen equipment, zero permanent glaciers or snowbanks, strictly zero English signage or modern UI fonts in 3D (only sculpted 3D brass graduation ticks, harmonic proportion bars, and Tocharian/Eight-Spoked Wheel reliefs).

---

## 2. Architecture & Spatial Layout (`8` Zones · `31` Rooms · `45` Links)

Vertical span: **`-8.4 m`** (Crater-Edge Mirror Terrace & Blue-Lotus Vigil Pier) to **`+5.6 m`** (Station-Watch Brass Armillary & Ephemeris Spire), with solid `>= 1.18 m` carved basalt safety parapets on every exterior cliff, balcony, and stair drop.

| # | Zone ID | Script | Elevation | Signature Architecture & Purpose |
|---|---|---|---|---|
| I | `ab_meridian_gate` | `ab_z_meridian_gate.gd` | `-3.2 / 0.0 m` | Terminus of `xd.trail.abora` switchback trail, Monumental South Meridian Arch crowned with the Broken Eight-Spoked Wheel relief (Object Met Three Times #1), dressed Arrival Court Devotional Niche, Climbers' Walking-Stave Wind Shelter & `1.174 atm` graduated Barometer Stone, SE Pack-Mule & Supply Hoist Davit with cliffside 3-bar safety gate overlooking Lake Erehwon |
| II | `ab_refuge` | `ab_z_refuge.gd` | `0.0 / -0.8 / -2.4 m` | Yak-felt-curtained wind airlock, Sunken Butter-Tea & Spiced-Milk Hearth (forged iron tripod, steaming hammered-copper cauldron, bronze smoke hood with exposed iron flue & fireproof ruddy-tuff ceiling thimble, `KMoney` provisions table), 8 wool-blanketed pilgrim sleeping alcoves, and `-2.4 m` Volcanic Geothermal Warm-Vent Cistern & steaming mineral soaking bath |
| III | `ab_kora_court` | `ab_z_kora_court.gd` | `0.0 m` | Open-sky Pan-Prismarchy *kora* court with interlocking 24-stone lowered-eye lotus ambulatory, 8 distinct color-banded Prismarchy Spoke-Chortens (Blue, Saffron, Gold, Crimson, Violet, Turquoise, White, Green), Broken-Wheel Meridian Sundial with cyan-igniting radial spokes & vertical Station refraction pillar, low aerodynamic wind-baffles, and overhead fluttering 8-spoke prayer ribbons |
| IV | `ab_wheel_tunnel` | `ab_z_wheel_tunnel.gd` | `-2.4 m` | Rock-cut 16-segment parabolic basalt barrel-vault tunnel bored beneath `4.80 m` of solid caldera bedrock (compression), full-height engaged pilasters, 16 spinning brass *Gīt* prayer drums, the Great *Gīt* Prayer Wheel centerpiece, and north Acoustic Whisper Alcoves ascending into the Rotunda (`2.79×` compression-to-release ratio) |
| V | `ab_dulcimer_rotunda` | `ab_z_dulcimer_rotunda.gd` | `0.0 m` | Cantilevered parabolic laminated Himalayan cedar acoustic dome with stenciled indigo/burnt-orange coffers hovering straight out over the 640 m Crater Lake on 6 stepped basalt cliff corbel buttresses; Grand 7-Bridge Summit Dulcimer with bare 8th string-peg (Object Met Three Times #2), Cantors' Soundboard Hatch, curved chanting steps, twin hammered-brass resonance gongs, symmetrical lecterns, and live Cyan/Amber volumetric Station prism beam |
| VI | `ab_armillary_spire` | `ab_z_armillary_spire.gd` | `0.0 -> +5.6 m` | Twin basalt crest ascent stairs to the open-sky Station-Watch Brass Armillary with live Glazier moonglass sighting vanes & vertical celestial intake beam, 4 latticed four-pane Glazier prism pylons, wind-hooded History Monk Ephemeris Loggia housing the Ephemeris Desk & removable 8th Calibration Vane (Object Met Three Times #3), and 360° Horizon Sighting Alidade |
| VII | `ab_cloister` | `ab_z_cloister.gd` | `0.0 / -1.6 m` | Azure-Dream Steward's Parlor (cobalt lotus dado, scroll bookcases, Blue-Lotus Herbarium, 8-Order Guest Register, Pan-Prismarchy Council Tea Table), Damsel Cantors' Dulcimer Workshop (stringing bench, wall-mounted dulcimers, seasoning cedar ribs), 4 Pan-Prismarchy Guest Cells, and vaulted `-1.6 m` Honey-and-Milk Cellar |
| VIII | `ab_mirror_terrace` | `ab_z_mirror_terrace.gd` | `0.0 -> -8.4 m` | Twin parapet-guarded zig-zag basalt crater stairs descending beneath the exposed stepped cantilever corbels to the wet-basalt Crater-Edge Mirror Terrace, carved Honey-and-Milk Libation Basin, and reed-ringed Blue-Lotus Vigil Pier launching radiant floating blue-lotus lanterns across the domain-warped reflective sapphire Crater Lake |

---

## 3. Live 3-Mode Station Orbital Ephemeris (`sky.state["station"]`)

The Brass Station-Watch Armillary, 4 Glazier Moonglass Prism Pylons, Rotunda Volumetric Prism Beam & Dulcimer Strings, Kora Sundial Gnomon & Radial Spokes, Prayer-Wheel Spin Cadence, and Crater Lake Mirror Reflection all track `sky.state["station"]` live (`2.4689 h` pass period):

- **Dormant Alpine Daylight (`--station-pass=dark`, Day 50 · 12:54 · Alt `-85.4°`):** Crisp highland light, quiescent basalt & warm hearth contrast (`pass_k = 0.00`).
- **Sunlit Cyan Station Pass (`--station-pass=overhead`, Day 50 · 11:36 · Alt `66.2°`, `lit = 1.00`):** Electric cyan Glazier moonglass vanes, vertical Armillary & Sundial cyan shafts, glowing radial meridian spokes, and diagonal volumetric Rotunda beam pouring from the South Oculus onto the Grand Dulcimer; triggers clockwise Kora procession (`35` participants).
- **Umbra Shadow Amber Pass (`--station-pass=shadow`, Day 270 · 22:30 · Alt `66.8°`, `lit = 0.00`):** Haunting amber Glazier refraction under the starfield & ringed giant planet with properly dark matte-indigo nocturnal lake water (strictly zero cyan night-glow); triggers Rotunda & Mirror Vigil (`34` participants).
- **Dusk Sapphire Blue-Lotus Vigil (`--station-pass=dusk`, Day 50 · 20:36):** Floating luminous blue-lotus lanterns drifting over twilight crater water reflecting the ringed gas giant.

---

## 4. All 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

1. **Cross-Zone Link #1 (Station-Watch Armillary ↔ Kora Sundial ↔ Rotunda Beam ↔ Crater Mirror):** Sighting or switching Station modes on the `+5.6 m` Brass Armillary shifts the Sundial gnomon & radial spoke emission, twin vertical cyan beacons, Rotunda prism shaft, prayer-drum speed, and Crater Lake reflection simultaneously.
2. **Cross-Zone Link #2 (Grand 7-Bridge Dulcimer → 16 Rock-Cut Prayer Drums → Mirror Basin):** Striking the Grand Summit Dulcimer rings out across the crater bowl, sympathetically accelerates all 16 brass *Gīt* drums in the tunnel behind, and shimmers the Crater Lake reflection.
3. **Cross-Zone Link #3 (Clockwise 8-Spoke Chorten Kora → `event.abora_rim_witness` → Cantor Verse Circle):** Touching or walking clockwise past all 8 color-banded Prismarchy Spoke-Chortens grants `event.abora_rim_witness` in `KQuestFlags`, unlocking the Lead Damsel Cantor's antiphonal eighth-string verse circle in the Rotunda.

All 19 core gadgets (`33` reachable prompts across all 8 zones, `30` highlightable AABBs in `things.json`; `[E]` Use, `[Alt]` Highlight All, `[Ctrl]` Highlight Loot, `[I]` Bag): Climbers' Walking-Stave Rack & `1.174 atm` Barometer Stone, SE Supply Hoist Davit Winch, Butter-Tea & Spiced-Milk Kettle, Geothermal Warm-Vent Grate & Steaming Mineral Soaking Cistern, Refuge Provisions Table (`KMoney`), 8 Color-Banded Prismarchy Spoke-Chortens, Broken-Wheel Meridian Sundial, Great *Gīt* Prayer Wheel, West & East 16-Drum Brass Prayer Galleries, Grand 7-Bridge Summit Dulcimer, Cantors' Acoustic Soundboard Hatch, Twin Resonance Gongs & Symmetrical Lecterns, Station-Watch Brass Armillary, Ephemeris Desk & 8th Calibration Vane, 360° Horizon Sighting Alidade, Luthiers' Dulcimer Stringing Bench, Blue-Lotus Herbarium & Tea Chest, Pan-Prismarchy Guest Register & Council Tea Table, Honey-and-Milk Libation Basin, and Floating Blue-Lotus Vigil Lantern Cradle.

---

## 5. Simulation Stack & Opt-In Role Flags (`KQuestFlags`)

- **Population:** `54` uniquely named citizens (`KSimNames`), verified `54/54` MPFB2 post-override outfits & pose clips via `KratorSimCrowd` (`external_sim_driven = true`), including `2/2` Glazier Keepers at symmetric `0.94×` scale, with sculpted procedural fallback figures (`ab_folk.gd`) when gitignored `godot/data/characters/pieces/` is absent.
- **Navigation & Economy:** `KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups across 7.5 simulated days, `0` route failures) + conserved `KMoney` books (`0` residual) + `KInventory` (`[I]`).
- **7-Day Weekly Choreography:** Sanḍē Dawn Kora, Manḍē SE Supply Hoist & Dawn Tuning, Ṭyūsḍē Glazier Moonglass Alignment, Vensḍē Mid-Week Phēr Pilgrim Ferry Wave (`6/6` hearth seated + `8` tunnel pilgrims), Tarsḍē Pan-Prismarchy Quiet Council (`4/4` seated in Steward's Parlor), Firaiḍē Damsel Cantors' Acoustic Rehearsal (`6/6` seated in Rotunda), and Sa'arḍē Station-Mirror Night Vigil (`25` vigil pilgrims + floating blue-lotus lanterns).
- **Opt-In Role Gates (`core/quest/roles/mt-abora-summit-shrine.json`):** Default `flags = {}` presents calm generic pilgrim hospitality and latches the 8th calibration vane & Cantor verse circle. Passing `--quest-flag=quest.gardans_station_watcher` (or `origin.glazier_apprentice`), `--quest-flag=event.orchard_laureate` (or completing the 8-spoke Kora for `event.abora_rim_witness`), or `--quest-flag=origin.xanadu_noble` / `origin.lake_boatman` unlocks the three registered role gates.

---

## 6. Ideal Meshy Hero-Prop Slots (When `MESHY_API_KEY` Is Available)

Because `MESHY_API_KEY` is unset in cloud VM/CI builds, all hero props use sculpted procedural lathed/kit geometry and `101` verified pulled PBR materials (`0` missing). Ideal future drop-in GLB hero upgrades:

1. **Grand 7-Bridge Summit Dulcimer** (`ab_dulcimer_rotunda`, `(0.0, 0.0, -47.0)`): Hand-carved trapezoidal Himalayan cedar soundbox with filigree pierced lotus rosettes, chased brass hitch-rails, scrolled bridges, and bare silver-inlaid 8th peg socket.
2. **Station-Watch Brass Armillary & Glazier Moonglass Vanes** (`ab_armillary_spire`, `(0.0, 5.6, -22.0)`): Engraved Tocharian celestial degree rings, articulated brass alidade gimbals, and faceted translucent cyan/amber moonglass sighting lenses.
3. **Hammered-Copper Butter-Tea Cauldron & Forged Tripod Crane** (`ab_refuge`, `(-31.0, -0.8, 7.0)`): Repoussé dimpled copper cauldron with dragon-scrolled iron pot-hooks and chased copper tea ewers.
4. **Broken Eight-Spoked Wheel Basalt Relief Medallion** (`ab_meridian_gate`, `(0.0, 6.95, 35.38)`): Deeply undercut weathered dark-andesite dharma-wheel sculpture with one jagged fractured north spoke and inlaid gilt lotus hub.
5. **Great *Gīt* Embossed Brass Prayer Wheel** (`ab_wheel_tunnel`, `(0.0, -2.4, -24.0)`): Hammered copper-and-gilt mantra cylinder etched with raised Tocharian syllabary bands in a carved cedar-and-iron yoke.
6. **Carved Basalt Honey-and-Milk Libation Basin & Floating Blue-Lotus Lanterns** (`ab_mirror_terrace`, `(-6.2, -8.4, -64.0)` / `(0.0, -8.4, -74.5)`): Fluted volcanic-stone lotus bowl with grooved drainage spout and translucent cobalt-silk floating vigil blossoms.

---

## 7. Blind Critique & Automated Verification Results

- **Independent Blind Visual Critic (Round 5 Final):** **Architect `9.0 / 10` · Game Designer `8.9 / 10` · Atmosphere & World Canon `9.2 / 10` -> `VERDICT: PASS`** (`0` P0, `0` P1-Major, `5/5` Canon checks PASS, judged against Citadel & The Black Ninth).
- **All 5 Automated Gates:** `audit_plan.py` (`25/25 PASS`), `mt_abora_plan_test.gd` (`0 faults`), `mt_abora_sim_test.gd` (`19/19 PASS`), `mt_abora_walk_test.gd -- --no-gi` (`12/12 PASS`, `31/31` rooms, `33/33` prompts, `leaks=0`, `LookAudit holes=0, backs=0, insides=0`), and `dump_tris.gd` + `coplanar.py --min=0.50` (**`0` coplanar pairs across all 8 zones**).

---

## 8. Verification & Launch Commands

```bash
# 1. Plan, canon physics (1.174 atm / zero glaciers), parapet & lamp budget audit (25/25 PASS)
python3 godot/mt_abora/tools/audit_plan.py

# 2. Spatial room graph & link alignment test (0 faults across 8 zones, 31 rooms, 45 links)
godot --headless --path godot --script res://tests/mt_abora_plan_test.gd

# 3. 7.5-day sim, 54/54 MPFB2 outfits/clips, 0.94x Glaziers, KMover, KMoney & KQuestFlags neg+pos test (19/19 PASS)
godot --headless --path godot --script res://tests/mt_abora_sim_test.gd

# 4. Physics flood (-8.4 m .. +5.6 m), LookAudit, 3-mode Station ephemeris & 19 gadgets / 3 links test (12/12 PASS)
godot --headless --path godot --script res://tests/mt_abora_walk_test.gd -- --no-gi

# 5. Coplanar triangle audit (0 pairs across all 8 zones)
rm -rf /tmp/ab_tris && mkdir -p /tmp/ab_tris
godot --headless --path godot --script res://mt_abora/tools/dump_tris.gd -- --out=/tmp/ab_tris --no-gi
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/ab_tris

# 6. Interactive launch (optional Station pass & opt-in quest flags)
godot --path godot res://mt_abora_shrine.tscn -- --station-pass=shadow
godot --path godot res://mt_abora_shrine.tscn -- --quest-flag=quest.gardans_station_watcher
```
