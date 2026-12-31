# The Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat (`godot/maiti_bathhouse.tscn`)

A standalone, multi-tiered Godot 4.7.2 walkable Xanadui landmark descending in travertine sinter terraces down to Lake Erehwon — combining a public pilgrimage bathhouse, the White Lily medical dispensary, an invitation-only Aristocratic Retreat with 7-day traveling noble delegations, an open-air Dulcimer & Sorbet Loggia with a Stargazing Roof, and a subterranean geothermal hypocaust & smugglers' sea-cave.

Built to the Fulcrum Sanctum / Black Monastery / Thalaba Dalab architecture, simulation, and automated audit contract.

---

## Architecture & Spatial Hierarchy (8 Zones · 34 Rooms · 43 Links · 7 Levels)

Footprint: `82.0 m` E–W (`X ∈ [-40, +42]`) × `80.0 m` N–S (`Z ∈ [-36, +44]`), rising from the subterranean Geothermal Hypocaust (`y = -3.6 m`) up to the Grand Hammam double-shell dome finial (`y = +23.2 m`) and Stargazing Roof (`y = +10.8 m`).

| # | Zone | Elevation | Key Rooms & Hero Spaces |
|---|---|---|---|
| I | `ghat_launch_quay` | `0.0 m` (lake `-0.35 m`) | Lake Erehwon Noble Launch Quay, moored curved-hull aristocratic launch, Mooring Bell Pavilion, curtained court palanquin, public Lustral Ghat Steps, covered 10%-grade Palanquin Ramp (`0.0 -> +3.2 m`), Ālph Bridgehead Toll Booth |
| II | `fountain_forecourt` | `+1.2 m` / `+2.4 m` | Stepped opaline travertine sinter cascades, 3-tier Mighty Fountain with 12 arcing water jets & pressure gauge, shaded Samovar Tea Arbor, low Sandal Vestibule compression threshold (`2.6 m` ceiling -> `14.5 m` dome, `5.58×` release) |
| III | `grand_hammam` | `+2.4 m` | Octagonal double-shell pierced dome (`r = 12.0 m`) over annular thermal pool & central heated *Göbek Taşı* navel-stone, recessed *Kurna* basins, Caldarium steam chamber, Cold Plunge, vaulted Tepidarium |
| IV | `white_lily_annex` | `+1.2 m` / `+2.4 m` | Luminous turquoise White Lily Cure Pool, Consultation Cloister, Petition Desk, alabaster-clad Apothecary Dispensary with copper herbal alembic, celadon condenser, marble compounding bench, and 27 lathed apothecary flasks |
| V | `retreat_lobby` | `+1.2 m` / `+3.2 m` | Guard Anteroom, Palanquin Gatehouse, invitation-gated Crimson Retreat Lobby with Jade Tally Desk, Silk Wardrobe Hall, and glowing incense braziers |
| VI | `aristocratic_suites` | `+3.2 m` / `+4.2 m` | Emerald *Salsabil* Suite (inclined scalloped emerald waterfall chute), Burnished-Copper Soaking Tub Suite, and Veiled Envoy's Moonlit *Harem* Lattice Suite (full-height *mashrabiya* screen & inner soaking pool) |
| VII | `dulcimer_pavilion` | `+7.4 m` / `+10.8 m` | Panoramic Dulcimer & Sorbet Loggia (hammered dulcimer dais, *Nard* backgammon & snow-sorbet salon, Parley Balcony) and open-air Stargazing Roof (machined brass armillary astrolabe & splayed-tripod equatorial telescope) |
| VIII | `sulfur_hypocaust` | `-3.6 m` / `0.0 m` | Settling Cistern & backlit cyan Under-Pool Glass Eye, Geothermal Spring-Head Diverter Manifold (3-wheel collector with floor-to-ceiling collared risers & magma hearths), Contraband Sulfur Sluice, and vaulted Smugglers' Sea-Cave with moored curved-hull skiff exiting directly onto Lake Erehwon |

---

## Controls & Interactive Systems

- **Movement & Camera:** `WASD` walk, `Shift` sprint, mouse look, `V` toggle first/third-person, `Esc` pause/release mouse.
- **Interaction & Inspection:**
  - `[E]` Use nearby gadget, ring bell, open ledger/chest, or speak with citizens.
  - `[Alt]` Hold to highlight all nearby interactive props (`to use`, amber), storage chests (`to open`, teal), and citizens (`to speak to`, white) with a bottom legend bar (`things.json` baked via `outline_boxes.gd`).
  - `[Ctrl]` Toggle tactical overview / camera helpers; `[I]` Open inventory (`KInventory` + conserved `KMoney` ledger).
  - `[T]` / CLI `--day=N --hour=H` Advance or jump across the 7-day cycle (`Mōndē` through `Sūndē`).

### 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages
1. **Geothermal Diverter Manifold (`sulfur_hypocaust`) -> Upper Pools & Mighty Fountain (`fountain_forecourt`, `grand_hammam`, `aristocratic_suites`):** Turning the 3 spring-head wheels shifts thermal pressure and jet/temperature state across the Mighty Fountain gauge, Grand Hammam *kurna* mixing spigots, and Emerald *Salsabil* waterfall valve.
2. **Noble Launch Mooring Bell (`ghat_launch_quay`) -> Retreat Steward Summons (`retreat_lobby`):** Ringing the pierhead bronze bell summons the Retreat Steward (`Līsā Dast`) down to the quay to greet arriving delegations.
3. **Contraband Sulfur Sluice Damper (`sulfur_hypocaust`) -> Apothecary & Bridgehead Toll Ledgers (`white_lily_annex`, `ghat_launch_quay`):** Inspecting the sluice and waxed sulfur casks cross-links with the Ālph Bridgehead corrosion ledger and White Lily apothecary supply books.

Plus 16 additional interactive stations: Lustral Ghat Steps, Bridgehead Toll Ledger, Harbour Strongbox, Mighty Fountain Gauge, Samovar Tea Tap, *Göbek Taşı* Wash Bowls, *Kurna* Mixing Taps, Oil-Rub Bench, White Lily Petition Desk, Herbal Alembic, Dispensary Strongbox, Jade Tally Desk, Silk Wardrobe, Wardrobe Strongbox, *Salsabil* Waterfall Valve, *Harem* Lattice Screen, Hammered Dulcimer Mode Selector, *Nard* & Sorbet Table, Under-Pool Glass Eye & Dropped Signet Grille, and Smugglers' Sulfur Cask Strongbox.

---

## 68-Citizen 7-Day Simulation & Opt-In `KQuestFlags`

- **Population (`mb_sim_layer.gd`, `mb_sim_plan.gd`, `mb_sim_bodies.gd`):** 68 uniquely named (`KSimNames`) citizens including 16 visiting aristocrats across rotating delegations, 10 White Lily healers/patients, bathhouse stewards, musicians, engineers, stokers, and nocturnal smugglers.
- **Weekly Schedule & Rituals:**
  - *Tyusdē*: Goldsmith guild launch arrival at the Noble Quay (`5/5`).
  - *Vēnsdē*: White Lily public petition assembly in the Forecourt (`6/6`).
  - *Tarsdē* (night): Incognito Heir parley inside the Veiled Envoy's *Harem* Lattice Suite (`3/3`).
  - *Firāidē*: Vizier's *Nard* & Dulcimer Loggia salon (`4/4` seated).
  - *Saardē* (night): Contraband sulfur boat transfer in the Sea-Cave (`2/2`).
- **Locomotion & Accounting:** `KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups across 7.5 simulated days, `0` route failures), `KMoney` double-entry conservation (`errors=[]`), and sulfur harvest mass conservation (`185.0 -> 226.4 kg`).
- **Character Rigs:** Full MakeHuman MPFB2 `KratorSimCrowd` (`external_sim_driven = true`, verified `68/68` post-override outfits and standing+seated clips). Automatically falls back to sculpted Xanadui procedural figures (`mb_folk.gd`, with hinged seated skirts) when gitignored `godot/data/characters/pieces/` assets are absent.
- **Opt-In Role Flags (`core/quest/roles/maiti-phauntan-bathhouse.json` via `KQuestFlags`):**
  - Default (`flags = {}`): Steward and Veiled Envoy treat the player as an ordinary bather/stranger (`steward_generic_bather`, `envoy_generic_dismissal`).
  - Pass `--role-flag=quest.maiti_noble_invitation` (or `--role-flag=quest.orchard_laureate`) to unlock `maiti.aristocratic_retreat_pass` (`steward_noble_retreat_welcome`).
  - Pass `--role-flag=quest.maiti_noble_invitation --role-flag=quest.gihon_heir_summons` to unlock `maiti.heir_incognito_parley` at the *Harem* Lattice Suite.

---

## Automated Verification Suite

Run all 5 gates + outline-box verification from the repo root:

```bash
# 1. Architectural plan & budget audit (32/32 PASS)
python3 godot/maiti_bathhouse/tools/audit_plan.py

# 2. Godot zone/room/link topology audit (8 zones, 34 rooms, 43 links, 0 faults)
/tmp/godot --headless --path godot --script res://tests/maiti_bathhouse_plan_test.gd

# 3. 7.5-day simulation, MPFB2 outfits/clips, KMover, KMoney, & paired KQuestFlags test (20/20 PASS)
/tmp/godot --headless --path godot --script res://tests/maiti_bathhouse_sim_test.gd

# 4. Walk flood, 34/34 rooms, 23/23 prompts, LookAudit (0 holes/backs/insides), & 20/20 gadgets (10/10 PASS)
/tmp/godot --headless --path godot --script res://tests/maiti_bathhouse_walk_test.gd -- --no-gi

# 5. Coplanar / Z-fighting check across all 8 zones (0 pairs >= 0.50 m^2)
rm -rf /tmp/mb_tris && \
/tmp/godot --headless --path godot --script res://maiti_bathhouse/tools/dump_tris.gd -- --no-gi --out=/tmp/mb_tris && \
python3 godot/sanctum/tools/coplanar.py /tmp/mb_tris --min=0.50

# 6. Interactive outline bounding boxes (things.json)
/tmp/godot --headless --path godot --script res://sanctum/tools/outline_boxes.gd -- --no-gi --scene=res://maiti_bathhouse.tscn
```

---

## Ideal Meshy Hero-Prop Slots (`MESHY_API_KEY` Unset in Cloud VM)

All hero furniture and maritime vessels are currently crafted with smooth lathed/procedural geometry (`mb_parts.gd`) and Krator PBR materials (`mb_mats.gd`). When `MESHY_API_KEY` is available, the highest-impact sculpted drop-in replacements are:

1. `xanadu_noble_launch` (`Parts.noble_launch`) — Gilded curved-hull lake launch with carved prow finial & silk awning tassels (`ghat_launch_quay`).
2. `xanadu_court_palanquin` (`Parts.palanquin`) — Silk-curtained cedar & brass palanquin at the foot of the ramp (`ghat_launch_quay`).
3. `xanadu_mighty_fountain_tiers` (`Parts.mighty_fountain`) — Fluted lotus-carved travertine fountain bowls with lion/water-bird spouts (`fountain_forecourt`).
4. `xanadu_herbal_alembic` (`Parts.herbal_alembic`) — Riveted swan-neck copper still & embossed apothecary jars (`white_lily_annex`).
5. `xanadu_bath_copper_tub` (`Parts.copper_bath_tub`) — Repoussé hammered burnished-copper soaking tub with dragon-neck spigots (`aristocratic_suites`).
6. `xanadu_court_dulcimer` (`Parts.hammered_dulcimer`) — Mother-of-pearl inlaid *santur* dulcimer & carved wooden hammers (`dulcimer_pavilion`).
7. `xanadu_armillary_telescope` (`Parts.armillary_astrolabe`, `Parts.brass_telescope`) — Engraved zodiac-ring brass armillary sphere & refracting telescope (`dulcimer_pavilion`).
8. `xanadu_flame_cypress` (`Parts.cypress_planter`, `Parts.landscape_cypress`) — Layered organic botanical frond clusters replacing lathed foliage silhouettes.
