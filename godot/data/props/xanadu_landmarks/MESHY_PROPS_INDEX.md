# Xanadu Landmarks Meshy PBR Hero Props Index (`xanadu-landmarks-wave1`)

Curated library of **36 watertight PBR hero props** generated via Meshy Text-to-3D v2 (`preview` + `refine` PBR), vertex-baked to exact real-world floor-grounded metrics (`min_y == 0.0000`, XZ centered at `(0, 0)` or pedestal-centered for articulated swivel turrets, exact target `height_m`), compacted to `<= 1024px` PBR textures (`751.6 KB – 1,165.1 KB` each), audited (`0` NaN/Inf, `0` empty primitives), and visually inspected across 72 turntable studio renders plus a 6-panel articulation & firing audit for Prop #24.

## 1. Credit Ledger & Pipeline Verification

| Metric | Value |
|---|---|
| Starting Meshy Balance | `5,126` (`3,000` monthly + `2,126` permanent) |
| Credits Spent | `1,110` (`36` initial props × `30` credits + `1` regen of Prop #30 × `30` credits; Prop #24 articulation spent `0` credits) |
| **Remaining Meshy Balance** | **`4,016`** (`1,890` monthly + `2,126` permanent — **0 permanent credits touched**) |
| Resumable Job Log | `godot/data/props/xanadu_landmarks/_jobs.json` |
| Machine Manifest | `godot/data/props/xanadu_landmarks/manifest.json` |
| Generator / Normalizer / Auditor | `tools/meshy_landmark_props.py` |
| Gate-Gun Articulation Builder | `tools/articulate_pneumatic_gategun.py` |
| Reusable Godot Runtime Loader | `godot/data/props/xanadu_landmarks/kmeshy_props.gd` |
| Visual QA Contact Sheets | 6 turntable sheets (72 views) + 6-panel Gate-Gun articulation/firing sheet inspected — 36/36 passed, zero accidental English text, 100% cultural taboo compliance |

### Cultural Taboo & Hygiene Audit
- **Zero English text / letters / watermarks / baseplates** across all 36 props.
- **Sekriḍ (`meshy_sekrid_four_arm_statue`)**: Unarmed serene four-armed gilded bronze temple statue holding two polished bronze signal mirrors in upper hands and open palms below on a lotus pedestal — zero weapons, zero iron.
- **Dalab / Nulab / Thalaba (`meshy_thalaba_biogel_vat`, `meshy_nulab_gene_altar`)**: Dark weathered volcanic basalt stone and riveted bronze/copper only — zero white plastic, zero sleek sci-fi.
- **Mount Abora (`meshy_abora_broken_wheel_relief`)**: Dark volcanic andesite eight-spoked wheel medallion with a clearly fractured broken spoke and inlaid gilded bronze lotus hub.
- **Jabal & Mantis (`meshy_jabal_*`, `meshy_mantis_*`)**: Carved dark hardwood/teak, hammered brass, sandstone, and crimson-gold textiles. Prop #30 (`meshy_mantis_resin_steelyard`) was regenerated with a cross-braced teak pillar, arched top yoke, single cast-brass bell counterweight, and four-chain woven rattan amber basket (zero floating pots or dangling strings).

---

## 2. Runtime Loader Contract (`kmeshy_props.gd`)

```gdscript
const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")

# Static grounded placement:
# static func place(
#     parent: Node3D,
#     prop_id: String,
#     pos: Vector3,
#     yaw: float = 0.0,
#     target_h: float = -1.0,
#     indoor_layers: bool = true,
#     add_collider: bool = false,
#     layer_mask: int = -1,
# ) -> Node3D

# Articulated Pneumatic Gate-Gun (Prop #24 — 5-node hierarchy + AnimationPlayer + steam/cyan-flask VFX):
# static func place_articulated_gategun(
#     parent: Node3D,
#     pos: Vector3,
#     yaw: float = 0.0,
#     target_h: float = 1.65,
#     indoor_layers: bool = false,
#     add_collider: bool = false,
#     layer_mask: int = -1,
# ) -> Dictionary
# static func set_gategun_aim(rig: Dictionary, yaw_rad: float, pitch_rad: float) -> void  # pitch clamped to [-18°, +32°]
# static func fire_gategun(rig: Dictionary, seek_sec: float = -1.0) -> void              # plays fire_shot + live VFX
# static func update_gategun_vfx(rig: Dictionary, fire_t: float) -> void
#
# Interactive Combat Turret Wrapper (`KPneumaticGateGunTurret` + shared `KLodgedProjectiles`):
# static func spawn_interactive_gategun_turret(
#     parent: Node3D,
#     pos: Vector3,
#     yaw: float = 0.0,
#     cfg: Dictionary = {},  # target_h, yaw_min_deg/yaw_max_deg, pitch_min_deg/pitch_max_deg, slew_rate_rps, ground_y, turret_id
# ) -> KPneumaticGateGunTurret
```

- **GLB loading**: Uses `GLTFDocument.new()` + `GLTFState.new()` via `append_from_buffer` (never `load()`), LFS-pointer safe (`> 512 bytes` + `"glTF"` binary magic). Returns `null` (or `{}` for `place_articulated_gategun`) cleanly if a GLB is absent so callers fall back seamlessly to procedural geometry.
- **Template caching**: Caches sanitized templates as `RefCounted` `PackedScene` objects (preserving full node hierarchy & `AnimationPlayer`, 0 leaked nodes at shutdown) and instantiates per placement.
- **Zone lighting layers**: When `layer_mask >= 0`, applies `layer_mask`. When `layer_mask < 0` and `parent` is a Sanctum zone (`parent.has_method("layers")`), automatically applies `int(parent.call("layers"))`; otherwise applies `3` when `indoor_layers == true` or `1` when `false`.
- **Material safety**: Strips accidental `emission_enabled` on opaque non-luminous imported PBR materials so dark interiors stay grounded at night.
- **Articulated Gate-Gun Rig (`meshy_ranger_pneumatic_gategun.glb`)**: Built by `tools/articulate_pneumatic_gategun.py` into 5 watertight articulated nodes (`Base_Pedestal -> Pivot_Yaw -> Pivot_Pitch -> Pivot_RecoilBarrel -> Pivot_Harpoon` plus `Muzzle_Socket`) with embedded glTF 2.0 clips `idle_loop` (`2.4 s`), `aim_sweep` (`4.0 s`), and `fire_shot` (`1.65 s`: charge tremor -> `+1.75 m` harpoon launch + `-0.14 m` barrel recoil + `+5°` muzzle climb -> hydraulic recovery -> smooth winch reload). `place_articulated_gategun` attaches `Muzzle_Steam` compressed-air burst rings and `Cyan_Flask_Glow` flush pressure-gauge ports + pulsing `OmniLight3D`, plus an inline `GateGunController` preserving held aim across shots.
- **Interactive Gate-Gun Turret (`godot/krator/combat/kpneumatic_gategun_turret.gd`) & Shared Lodged Projectiles (`godot/krator/combat/klodged_projectiles.gd`)**:
  - Any PC or NPC can mount via `man_turret(...)` (standing grounded at `Operator_Stand` inside `Pivot_Yaw`, orbiting naturally behind the breech) and leave via `dismount_turret()`. PCs aim with `aim_delta(...)` / `aim_at_world(...)`, read live stats from `get_aim_hud(...)`, and fire with `fire(...)`; NPCs run autonomous perception-scaled scanning, moving-target ballistic lead, slewing, friendly-fire exclusion, and firing via `step_npc_gunner(...)`.
  - **Exact Stalker Harpoon Parity** (synced live to `combat-links.json` `stalker_harpoon_reel` & `st_harpooner`): `45.0 m/s` muzzle velocity, `9.8 m/s²` gravity, `30.0 m` optimal range (`75.0 m` max ballistic flight from elevated ramparts), `34.0` base `"pierce"` damage with `0.80` `armor_pen`, `46.0` poise damage + `STAGGER`, `1.65 s` reload cycle, and `ranged` + `perception` XP gain.
  - **Skill + Perception Hit Chance & Dispersion**: `compute_hit_chance` weighs operator `ranged` (`0.60`), `perception` (`0.25`), and `dexterity` (`0.15`) against target `dodge` and distance over a perception-stretched effective sighting range (`HARPOON_RANGE_M * (0.70 + 0.60 * perception/100)`); `compute_spread_rad` tightens ballistic spread from `0.085 rad` (novice) down to `0.012 rad` (elite).
  - **Persistent Impaling & Automatic Clutter Cleanup (`KLodgedProjectiles`)**: Struck enemies retain the `1.0 m` barbed steel harpoon buried `0.24 m` deep (`~0.76 m` visibly protruding) bound via `BoneAttachment3D` to the struck limb bone on any `Skeleton3D` (MPFB2 / Stalker / generic) or locally on non-skeletal `Node3D`s. Shared across harpoons, arrows, javelins, bolts, darts, throwing knives, and spears: lodged projectiles automatically disappear and free when the target is healed (`KLodgedProjectiles.on_healed` from `KPartyCombat._do_tend` or automatic limb HP / `KCombatWounds` detection in `tick`) or after **1/2 an in-game day** (`12.0` game hours = `KGamePace.DAY_REAL_MIN * 30.0` = `2160.0 s` at `72 min/day`).
- **LookAudit discipline**: When replacing procedural geometry inside a Sanctum site, preserve the exact original `sol_box`/`sol_cyl` collider (or use `add_collider = true` on new standalone placements) and wire Meshy props onto focal centerpieces (1–8 per site) rather than mass filler.

---

## 3. Complete 36-Prop Roster

*All props are normalized to `min_y = 0.0000` (floor-grounded) and centered in XZ (or centered on the pedestal swivel axis for articulated turrets). Unless noted otherwise, the primary front face faces `+Z` (`yaw = 0.0`).*

### Group A — Shared Cross-Landmark Masterworks (10 props)

| # | Prop ID | Height | Footprint X × Z (m) | Tris | Size (KB) | Front / Orientation Note | Target Sites |
|---:|---|---:|---:|---:|---:|---|---|
| 1 | `meshy_xanadu_brass_armillary` | 1.85 m | 1.206 × 1.051 | 14,000 | 1,022.4 | Radial tripod; ornate meridian ring faces `+Z` | `mt_abora`, `gardans_brait`, `maiti_bathhouse`, `lightwall_temple`, `golden_tears_hq` |
| 2 | `meshy_xanadu_grand_dulcimer` | 0.92 m | 1.352 × 0.564 | 14,000 | 1,090.1 | Long trapezoidal edge spans X; player side `+Z` | `mt_abora`, `maiti_bathhouse`, `gardans_brait`, `gihon_mint`, `jabal_citadel` |
| 3 | `meshy_xanadu_copper_samovar` | 0.68 m | 0.472 × 0.597 | 14,000 | 839.4 | Brass pouring tap & teacups face `+Z` | `maiti_bathhouse`, `gardans_brait`, `pher_fairground`, `lightwall_temple` |
| 4 | `meshy_xanadu_fifth_assay_scale` | 0.82 m | 0.832 × 0.263 | 14,000 | 1,097.5 | Balance beam spans X; front dial faces `+Z` | `gihon_mint`, `landing_dockyards`, `pher_fairground`, `lightwall_temple`, `sinyuas_shrine`, `erewhon_iziz`, `golden_tears_hq` |
| 5 | `meshy_xanadu_copper_cauldron` | 0.95 m | 0.831 × 0.527 | 14,000 | 785.6 | Tripod cauldron over embers; front `+Z` | `mt_abora`, `sekrid_monastery`, `blakhed_meeting`, `pher_fairground` |
| 6 | `meshy_xanadu_prayer_wheel` | 1.75 m | 1.224 × 0.657 | 14,000 | 1,006.2 | Carved cedar yoke spans X; lotus drum faces `±Z` | `mt_abora`, `sekrid_monastery`, `gardans_brait`, `sinyuas_shrine`, `lightwall_temple` |
| 7 | `meshy_xanadu_bullion_coffer` | 0.78 m | 1.260 × 0.863 | 14,000 | 878.7 | Long axis X; triple brass locks face `+Z` | `gihon_mint`, `landing_dockyards`, `pher_fairground`, `gardans_brait`, `lightwall_temple`, `golden_tears_hq`, `erewhon_iziz` |
| 8 | `meshy_xanadu_incense_brazier` | 1.05 m | 0.803 × 0.791 | 14,000 | 1,121.4 | Symmetric lion-paw tripod with pierced dome finial | `mt_abora`, `sekrid_monastery`, `sinyuas_shrine`, `gihon_mint`, `maiti_bathhouse`, `pher_fairground` |
| 9 | `meshy_xanadu_copper_alembic` | 1.65 m | 1.776 × 1.037 | 14,000 | 1,007.7 | Boiler & condenser span X; firebox faces `+Z` | `thalaba_dalab`, `maiti_bathhouse`, `orchard_estate` |
| 10 | `meshy_xanadu_lotus_fountain_bowl` | 1.35 m | 0.971 × 0.964 | 14,000 | 919.9 | Radial fluted travertine lotus basin + water-bird spout | `sinyuas_shrine`, `maiti_bathhouse`, `gardans_brait`, `jabal_citadel` |

### Group B — Recent Committed Landmarks Signature Centerpieces (10 props)

| # | Prop ID | Height | Footprint X × Z (m) | Tris | Size (KB) | Front / Orientation Note | Wired Site |
|---:|---|---:|---:|---:|---:|---|---|
| 11 | `meshy_sekrid_four_arm_statue` | 3.40 m | 2.470 × 1.888 | 14,000 | 836.2 | Seated unarmed statue faces `+Z` | `sekrid_monastery` |
| 12 | `meshy_sinyuas_damsel_statue` | 2.45 m | 0.986 × 0.991 | 14,000 | 958.9 | Celadon river goddess & pouring urn face `+Z` | `sinyuas_shrine` |
| 13 | `meshy_gihon_qud_screw_press` | 2.35 m | 2.417 × 0.873 | 14,000 | 958.4 | Arch & counterweight fly-bar span X; die faces `+Z` | `gihon_mint` |
| 14 | `meshy_gihon_heir_throne` | 2.15 m | 2.436 × 0.968 | 14,000 | 918.2 | Diwan width spans X; seat faces `+Z` (use `yaw = -PI*0.5` to face West `-X`) | `gihon_mint` |
| 15 | `meshy_maiti_copper_soaking_tub` | 0.92 m | 1.506 × 0.733 | 14,000 | 856.6 | Tub long axis spans X; spigots at end | `maiti_bathhouse` |
| 16 | `meshy_landing_fresnel_beacon` | 2.10 m | 0.928 × 0.899 | 14,000 | 1,049.9 | Cylindrical bronze Fresnel lens housing; radial | `landing_dockyards` |
| 17 | `meshy_lightwall_prism_orrery` | 1.95 m | 1.270 × 0.852 | 14,000 | 836.6 | Obsidian plinth & crystal gimbals face `+Z` | `lightwall_temple` |
| 18 | `meshy_thalaba_biogel_vat` | 2.40 m | 1.753 × 1.136 | 14,000 | 965.6 | Basalt+bronze vat; valve pipes span X, glass cylinder faces `+Z` | `thalaba_dalab` |
| 19 | `meshy_pher_ringmaster_podium` | 1.65 m | 0.847 × 0.750 | 14,000 | 999.8 | Ornate herald front & chimes face `+Z`; speaker desk faces `-Z` | `pher_fairground` |
| 20 | `meshy_abora_broken_wheel_relief` | 2.20 m | 1.628 × 0.524 | 14,000 | 945.5 | Andesite medallion faces `±Z` (use `yaw = 0.0` facing South `+Z`) | `mt_abora` |

### Group C — Active & Queued Landmarks Signature Centerpieces (16 props)

| # | Prop ID | Height | Footprint X × Z (m) | Tris | Size (KB) | Front / Orientation Note | Target Site |
|---:|---|---:|---:|---:|---:|---|---|
| 21 | `meshy_iziz_gear_sun_emblem` | 2.10 m | 0.998 × 0.674 | 14,000 | 1,042.9 | Sun-gear diplomatic lectern faces `+Z` | `erewhon_iziz` |
| 22 | `meshy_blakhed_peace_stone` | 2.30 m | 0.643 × 0.490 | 14,000 | 980.2 | Granite tally stele; 16 notches face `±Z` | `blakhed_meeting` |
| 23 | `meshy_golden_tears_cipher_wheel` | 1.45 m | 1.085 × 0.559 | 14,000 | 994.4 | Concentric cipher cabinet faces `+Z` | `golden_tears_hq` |
| 24 | `meshy_ranger_pneumatic_gategun` | 1.65 m | 0.969 × 2.134 | 18,424 | 1,013.3 | **Articulated 5-node rig** (`Base_Pedestal`->`Pivot_Yaw`->`Pivot_Pitch`->`Pivot_RecoilBarrel`->`Pivot_Harpoon`); muzzle aims **`+Z`** at `yaw = 0.0`; embedded `idle_loop`/`aim_sweep`/`fire_shot` clips; pitch `[-18°, +32°]` | `ranger_outpost` |
| 25 | `meshy_ranger_geothermal_manifold` | 1.85 m | 2.404 × 0.563 | 14,000 | 1,159.2 | Pipe wall bank spans X; handwheels & dial gauges face `+Z` | `ranger_outpost` |
| 26 | `meshy_mothers_ruin_bar_taps` | 1.55 m | 1.318 × 0.725 | 14,000 | 930.1 | Bar tap manifold spans X; taps face `+Z` | `mothers_ruin` |
| 27 | `meshy_mothers_ruin_card_table` | 0.88 m | 1.214 × 1.214 | 14,000 | 814.4 | Octagonal gambling table; radial | `mothers_ruin` |
| 28 | `meshy_mothers_ruin_salvage_chandelier` | 1.35 m | 1.220 × 1.099 | 14,000 | 1,094.1 | **Ceiling-hung**: place at `pos.y = ceil_y - target_h` so top chain meets ceiling! | `mothers_ruin` |
| 29 | `meshy_nulab_gene_altar` | 1.25 m | 3.051 × 1.607 | 14,000 | 1,002.9 | Cyclopean stepped dark basalt slab; long axis X | `nulab_dalab` |
| 30 | `meshy_mantis_resin_steelyard` | 2.30 m | 2.647 × 1.505 | 14,000 | 1,042.8 | Regenerated cross-braced teak steelyard crane; brass bell left, rattan amber basket right; front `+Z` | `mantis_market` |
| 31 | `meshy_jabal_sheikh_majlis_divan` | 2.25 m | 2.310 × 1.363 | 13,640 | 1,165.1 | Canopy throne & coffee dallahs span X; seat faces `+Z` | `jabal_citadel` |
| 32 | `meshy_jabal_qanat_water_basin` | 0.95 m | 2.240 × 2.161 | 14,000 | 867.3 | Octagonal sandstone cooling basin; radial | `jabal_citadel` |
| 33 | `meshy_orchard_cider_press` | 1.90 m | 1.560 × 1.183 | 14,000 | 971.1 | Twin-screw press frame spans X; spout faces `+Z` | `orchard_estate` |
| 34 | `meshy_wibhar_jacquard_loom` | 2.15 m | 2.093 × 1.741 | 14,000 | 1,089.5 | Draw-loom frame spans X; weaver bench/cloth front faces `+Z` | `wibhar_looms` |
| 35 | `meshy_qori_basalt_colossus_bust` | 2.60 m | 2.095 × 1.587 | 14,000 | 751.6 | Monumental deity bust emerging from quarry block faces `+Z` | `qori_quarry` |
| 36 | `meshy_qoqo_royal_sugar_tower` | 1.40 m | 1.434 × 1.434 | 14,000 | 1,047.9 | Tiered crystalline sugar pavilion on brass salver; radial | `qoqo_confectionery` |

---

## 4. Wired & Tested Committed Sites (10 / 10 PASS)

Every committed site keeps its complete procedural fallback if `KMeshyProps.place(...) == null`, preserves exact collider envelopes and interactive rig return dictionaries, and passed both `*_plan_test.gd` (0 faults) and `*_walk_test.gd` (0 walk leaks, `LookAudit holes=0, backs=0, insides=0`) on Godot 4.7.2 headless:

| # | Site | Files Modified | Meshy Props Wired | Plan Test | Walk & LookAudit Test |
|---:|---|---|---|---|---|
| 1 | `mt_abora` | `ab_parts.gd`, `ab_z_meridian_gate.gd`, `ab_z_refuge.gd` | `meshy_abora_broken_wheel_relief`, `meshy_xanadu_brass_armillary`, `meshy_xanadu_grand_dulcimer`, `meshy_xanadu_prayer_wheel`, `meshy_xanadu_copper_cauldron`, `meshy_xanadu_incense_brazier` | PASS (0 faults) | **12/12 PASS** (8.4 s, leaks=0, 31/31 rooms, 33/33 prompts, holes=0/backs=0/insides=0) |
| 2 | `sekrid_monastery` | `sk_parts.gd`, `sk_z_open_kora_court.gd` | `meshy_sekrid_four_arm_statue`, `meshy_xanadu_prayer_wheel`, `meshy_xanadu_copper_cauldron`, `meshy_xanadu_incense_brazier` | PASS (0 faults) | **10/10 PASS** (9.8 s, leaks=0, 32/32 rooms, 29/29 prompts, holes=0/backs=0/insides=0) |
| 3 | `sinyuas_shrine` | `sr_parts.gd`, `sr_z_blue_lotus_ponds.gd`, `sr_z_azure_hermit_cove.gd` | `meshy_sinyuas_damsel_statue`, `meshy_xanadu_fifth_assay_scale`, `meshy_xanadu_lotus_fountain_bowl`, `meshy_xanadu_incense_brazier` | PASS (0 faults) | **12/12 PASS** (9.6 s, leaks=0, 32/32 rooms × 4 berths, 27/27 prompts, holes=0/backs=0/insides=0) |
| 4 | `thalaba_dalab` | `td_parts.gd`, `td_z_biogel_vat.gd` | `meshy_thalaba_biogel_vat` (4 front gallery vats), `meshy_xanadu_copper_alembic` | PASS (0 faults) | **12/12 PASS** (8.5 s, leaks=0, 30/30 rooms, 37/37 prompts, Giant checks PASS, holes=0/backs=0/insides=0) |
| 5 | `gihon_mint` | `gm_parts.gd`, `gm_z_heirs_throne_hall.gd`, `gm_z_assay_court.gd`, `gm_z_royal_mint.gd` | `meshy_gihon_qud_screw_press`, `meshy_gihon_heir_throne`, `meshy_xanadu_fifth_assay_scale`, `meshy_xanadu_incense_brazier`, `meshy_xanadu_bullion_coffer` | PASS (0 faults) | **10/10 PASS** (10.7 s, leaks=0, 32/32 rooms, 33/33 prompts, holes=0/backs=0/insides=0) |
| 6 | `maiti_bathhouse` | `mb_parts.gd`, `mb_z_aristocratic_suites.gd`, `mb_z_dulcimer_pavilion.gd`, `mb_z_fountain_forecourt.gd`, `mb_z_white_lily_annex.gd`, `mb_z_retreat_lobby.gd` | `meshy_maiti_copper_soaking_tub`, `meshy_xanadu_lotus_fountain_bowl`, `meshy_xanadu_copper_samovar`, `meshy_xanadu_copper_alembic`, `meshy_xanadu_grand_dulcimer`, `meshy_xanadu_brass_armillary`, `meshy_xanadu_incense_brazier` | PASS (0 faults) | **10/10 PASS** (9.0 s, leaks=0, 34/34 rooms, 23/23 prompts, holes=0/backs=0/insides=0) |
| 7 | `landing_dockyards` | `ld_parts.gd` | `meshy_landing_fresnel_beacon`, `meshy_xanadu_bullion_coffer` (intact coffers), `meshy_xanadu_fifth_assay_scale` | PASS (0 faults) | **11/11 PASS** (10.9 s, leaks=0, 34/34 rooms, 27/27 prompts, holes=0/backs=0/insides=0) |
| 8 | `pher_fairground` | `pf_parts.gd`, `pf_z_fair_oval.gd`, `pf_z_customs_horns.gd` | `meshy_pher_ringmaster_podium`, `meshy_xanadu_fifth_assay_scale`, `meshy_xanadu_copper_samovar`, `meshy_xanadu_incense_brazier`, `meshy_xanadu_bullion_coffer` | PASS (0 faults) | **11/11 PASS** (12.9 s, leaks=0, 35/35 rooms, 28/28 prompts, holes=0/backs=0/insides=0) |
| 9 | `gardans_brait` | `gb_parts.gd`, `gb_z_villa_pavilion_annex.gd`, `gb_z_singers_amphitheater.gd` | `meshy_xanadu_brass_armillary`, `meshy_xanadu_prayer_wheel`, `meshy_xanadu_copper_samovar`, `meshy_xanadu_grand_dulcimer`, `meshy_xanadu_bullion_coffer` | PASS (0 faults) | **11/11 PASS** (10.2 s, leaks=0, 31/31 rooms, 29/29 prompts, holes=0/backs=0/insides=0) |
| 10 | `lightwall_temple` | `lw_parts.gd`, `lw_z_count_wall_temple.gd`, `lw_z_glaziers_tea_hall.gd`, `lw_z_moonglass_glassworks.gd` | `meshy_lightwall_prism_orrery`, `meshy_xanadu_fifth_assay_scale`, `meshy_xanadu_copper_samovar`, `meshy_xanadu_bullion_coffer` | PASS (0 faults) | **10/10 PASS** (11.5 s, leaks=0, 27/27 rooms, 29/29 prompts, holes=0/backs=0/insides=0) |

---

## 5. Ready-to-Paste Integration Snippets for Active & Upcoming Sites

Add once at the top of `<site>_parts.gd`:
```gdscript
const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
```

### A. 3 Currently Active Sites

#### 1. Erewhon Iziz Embassy (`godot/erewhon_iziz/`)
```gdscript
# Diplomatic audience hall lectern centerpiece (front faces +Z; adjust yaw to face visitors):
if KMeshyProps.place(z, "meshy_iziz_gear_sun_emblem", pos, 0.0, 2.10, true, true, lmask) == null:
	# fallback procedural lectern
	pass

# Embassy trade-seal assay counter & diplomatic treaty strongbox:
KMeshyProps.place(z, "meshy_xanadu_fifth_assay_scale", counter_top_pos, 0.0, 0.88, true, false, lmask)
KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", coffer_pos, 0.0, 0.78, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_copper_samovar", tea_table_top_pos, 0.0, 0.68, true, false, lmask)
```

#### 2. Blakhed Meeting Grounds (`godot/blakhed_meeting/`)
```gdscript
# Sixteen-Notch Truce Standing Stone centerpiece (keep outdoor indoor_layers=false if under sky):
if KMeshyProps.place(z, "meshy_blakhed_peace_stone", stone_pos, 0.0, 2.35, true, true, lmask) == null:
	# fallback procedural standing stone
	pass

# Hearth butter-tea cauldron & ceremonial council braziers:
KMeshyProps.place(z, "meshy_xanadu_copper_cauldron", hearth_pos, 0.0, 0.95, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_incense_brazier", brazier_pos, 0.0, 1.05, true, true, lmask)
```

#### 3. Golden Tears HQ (`godot/golden_tears_hq/`)
```gdscript
# Chancellery Cipher-Disk Cabinet centerpiece (front faces +Z):
if KMeshyProps.place(z, "meshy_golden_tears_cipher_wheel", cipher_pos, 0.0, 1.45, true, true, lmask) == null:
	# fallback procedural cipher cabinet
	pass

# Treasury bullion coffers, assay scale & observatory armillary:
KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", vault_pos, 0.0, 0.78, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_fifth_assay_scale", table_top_pos, 0.0, 0.85, true, false, lmask)
KMeshyProps.place(z, "meshy_xanadu_brass_armillary", study_pos, 0.0, 1.85, true, true, lmask)
```

### B. Queued Wave-2 / Wave-3 Landmarks

#### 4. Ranger Outpost (`ranger_outpost`)
```gdscript
# Interactive Pneumatic Repeating Harpoon Gate-Gun Turret (PC & NPC mountable, Stalker harpoon parity, persistent impale):
var turret := KMeshyProps.spawn_interactive_gategun_turret(z, turret_pos, 0.0, {
	"turret_id": "ranger_gate_gun_w",
	"target_h": 1.65,
	"indoor_layers": false,
	"add_collider": true,
	"layer_mask": lmask,
	"yaw_min_deg": -75.0,
	"yaw_max_deg": 75.0,
})
# PC or NPC mounts behind breech (Operator_Stand inside Pivot_Yaw):
turret.man_turret(gunner_node, gunner_stats, gunner_brain, "party", is_player)
# Per-tick combat loop: NPCs auto-scan, lead moving targets & fire; PCs call aim_delta/aim_at_world + fire:
turret.step_npc_gunner(dt, enemies, clock_s, solids)
turret.step(dt, enemies, solids)

# Or static/scripted articulation only (no combat controller):
# var gun_rig := KMeshyProps.place_articulated_gategun(z, turret_pos, 0.0, 1.65, false, true, lmask)
# KMeshyProps.set_gategun_aim(gun_rig, deg_to_rad(15.0), deg_to_rad(12.0))
# KMeshyProps.fire_gategun(gun_rig)

# Geothermal Steam Pipe Manifold along boiler wall (handwheels & dials face +Z):
KMeshyProps.place(z, "meshy_ranger_geothermal_manifold", manifold_pos, 0.0, 1.85, true, true, lmask)
```

#### 5. Mother's Ruin Cantina (`mothers_ruin`)
```gdscript
# Salvaged Cantina Bar Tap Dispenser (set on bar counter top, taps face +Z):
KMeshyProps.place(z, "meshy_mothers_ruin_bar_taps", bar_top_pos, 0.0, 1.55, true, false, lmask)
# Scarred Octagonal Gambling Table (floor-grounded, radial):
KMeshyProps.place(z, "meshy_mothers_ruin_card_table", table_pos, 0.0, 0.88, true, true, lmask)
# CEILING-HUNG Salvage Chandelier — drop pos.y by target_h from ceiling soffit!
var chand_h := 1.35
KMeshyProps.place(z, "meshy_mothers_ruin_salvage_chandelier", Vector3(cx, ceil_y - chand_h, cz), 0.0, chand_h, true, false, lmask)
```

#### 6. Nulab Dalab (`nulab_dalab`)
```gdscript
# Cyclopean Dark Volcanic Basalt Ceremonial Slab Altar (long axis X; zero white surfaces):
KMeshyProps.place(z, "meshy_nulab_gene_altar", altar_pos, 0.0, 1.25, true, true, lmask)
# Optional shared basalt biogel vat & copper alembic for auxiliary chambers:
KMeshyProps.place(z, "meshy_thalaba_biogel_vat", vat_pos, 0.0, 2.40, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_copper_alembic", lab_pos, 0.0, 1.65, true, true, lmask)
```

#### 7. Mantis Market (`mantis_market`)
```gdscript
# Tall Carved Dark Teak & Brass Amber-Resin Steelyard Crane (beam spans X; front +Z):
KMeshyProps.place(z, "meshy_mantis_resin_steelyard", market_pos, 0.0, 2.30, true, true, lmask)
# Shared merchant assay scale & bullion coffers:
KMeshyProps.place(z, "meshy_xanadu_fifth_assay_scale", booth_top_pos, 0.0, 0.82, true, false, lmask)
KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", strongbox_pos, 0.0, 0.78, true, true, lmask)
```

#### 8. Jabal Citadel (`jabal_citadel`)
```gdscript
# Yemeni Carved Hardwood & Brocade Sheikh's Majlis Canopy Divan (seat faces +Z):
KMeshyProps.place(z, "meshy_jabal_sheikh_majlis_divan", majlis_pos, 0.0, 2.25, true, true, lmask)
# Octagonal Carved Sandstone Indoor Courtyard Qanat Cooling Water Basin:
KMeshyProps.place(z, "meshy_jabal_qanat_water_basin", court_pos, 0.0, 0.95, true, true, lmask)
# Shared court dulcimer, incense braziers & lotus fountain bowl:
KMeshyProps.place(z, "meshy_xanadu_grand_dulcimer", music_pos, 0.0, 0.92, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_incense_brazier", brazier_pos, 0.0, 1.05, true, true, lmask)
```

#### 9. Orchard Estate (`orchard_estate`)
```gdscript
# Heavy Weathered Oak & Iron Twin-Screw Orchard Cider Press (spout faces +Z):
KMeshyProps.place(z, "meshy_orchard_cider_press", press_pos, 0.0, 1.90, true, true, lmask)
# Shared copper distillation alembic (brandy still) & hearth cauldron:
KMeshyProps.place(z, "meshy_xanadu_copper_alembic", still_pos, 0.0, 1.65, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_copper_cauldron", kitchen_pos, 0.0, 0.95, true, true, lmask)
```

#### 10. Wibhar Silk Looms (`wibhar_looms`)
```gdscript
# Intricate Carved Hardwood Asian-Persian Silk Draw-Loom (weaver front faces +Z):
KMeshyProps.place(z, "meshy_wibhar_jacquard_loom", loom_pos, 0.0, 2.15, true, true, lmask)
# Shared tea samovar & merchant treasure coffer:
KMeshyProps.place(z, "meshy_xanadu_copper_samovar", tea_pos, 0.0, 0.68, true, false, lmask)
KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", ledger_pos, 0.0, 0.78, true, true, lmask)
```

#### 11. Qori Basalt Quarry (`qori_quarry`)
```gdscript
# Monumental Half-Carved Serene Dark Basalt Colossus Bust (face looks +Z):
KMeshyProps.place(z, "meshy_qori_basalt_colossus_bust", quarry_pos, 0.0, 2.60, true, true, lmask)
# Shared hearth cauldron & incense braziers for quarry shrine:
KMeshyProps.place(z, "meshy_xanadu_copper_cauldron", camp_pos, 0.0, 0.95, true, true, lmask)
KMeshyProps.place(z, "meshy_xanadu_incense_brazier", shrine_pos, 0.0, 1.05, true, true, lmask)
```

#### 12. Qoqo Royal Confectionery (`qoqo_confectionery`)
```gdscript
# Tiered Crystalline Amber & Ivory Royal Sugar-Art Pavilion Centerpiece (radial):
KMeshyProps.place(z, "meshy_qoqo_royal_sugar_tower", banquet_table_top_pos, 0.0, 1.40, true, false, lmask)
# Shared copper samovar & copper sugar-boiling cauldron:
KMeshyProps.place(z, "meshy_xanadu_copper_samovar", parlor_top_pos, 0.0, 0.68, true, false, lmask)
KMeshyProps.place(z, "meshy_xanadu_copper_cauldron", kitchen_pos, 0.0, 0.95, true, true, lmask)
```
