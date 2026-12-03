# Hero Station Self-Clipping Audit & Runtime Hardening (2026-12-01)

This note summarizes the 44-station self-clipping audit requested alongside the print-shop press handle fix, for the dedicated prop session.

---

## 1. Audit Scope & Verification

- **Scope**: All **44** hero stations defined in `STATION_SPECS` inside `godot/krator/hero_station_rig.gd`:
  - **28 Family B procedural `Pivot_*` rigs** (`godot/tools/build_xanadu_oidong_hero_stations.py` — 8 stations, and `godot/tools/build_frontier_ardent_jimjam_stations.py` — 20 stations) stepped dynamically by `KratorHeroStationRig.step_station`.
  - **16 Family A baked `AnimationPlayer` glTF rigs** (`godot/tools/build_rift_dalab_fell_kimr_stations.py`).
- **Geometric Sweep**:
  - Local-frame 3D triangle-centroid / surface point-cloud dynamic clearance check comparing animated phases against rest-pose contact pairs (eliminating false positives from rotating joints inside their own bearings while flagging non-rest collisions across animation cycles) plus ground-penetration (`y < 0`) checks.
  - Result across all 44 `.glb` exports after rebuilds: **44/44 CLEAN** (`dirty=0`, excluding non-solid ambient `UpwardDustMotesGeom` particles on `liz_reliquary_coil_armillary_rig`).
- **Runtime Regression Check**:
  - Added an automated 44-station spawn + 8-phase `step_station` test in `godot/tests/world_plan/waves_abc_integration_test.gd` asserting finite transforms for every `Node3D` child across all 44 rigs and enforcing front-arc clearance (`absf(tip_pos.x) < 0.46`, `tip_pos.z > 0.05`, `absf(plt.rotation.y) <= 1e-4`) on `jj_kauntavan_block_press_rig` and `longsong_woodblock_press`.
  - Headless verification (`waves_abc_integration_test.gd`): `[PASS] All 44/44 Hero Stations spawned & stepped cleanly across 8 phases (finite=true, press_clearance=true)`.

---

## 2. Systemic Root Causes & Prop Authoring Rules

1. **Coupled Press Levers & Platens (`spin_y` sweeping handles through posts)**
   - *Cause*: Parenting `PlatenBlock` under a rotary `CapstanBar` / `PullBar` pivot spun the square platen block inside the cheek guides while sweeping the press lever `360°` through the side structural uprights (`jj_kauntavan_block_press_rig`, `longsong_woodblock_press`).
   - *Rule*: Keep `Pivot_PlatenBlock` as a **sibling** translating strictly vertically along `-Y` (`platen_drop_y`), and restrict press levers (`Pivot_CapstanBar`, `Pivot_PullBar`) to a bounded front `+Z` reciprocating arc (`press_bar_y`: `sin(t * 2.4) * 0.48 rad`, ~`±27.5°`).

2. **Family B `_classify_pivot_mode` Substring Collisions**
   - *Cause*: Broad substring checks (`"arm"`, `"wheel"`, `"door"`, `"shutter"`) in `_classify_pivot_mode` assigned `360°` `spin_x` rotations or unconstrained `±0.28 rad` swings to horizontal waterwheels, bounded levers, hinged flaps, and sliding carriages.
   - *Rule*: Match compound tokens before generic ones in `_classify_pivot_mode` (`hero_station_rig.gd`):
     - `spin_z` (`vernier`, `escapementwheel`, `escapementwaterwheel`, `waterwheel`, `cabledrum`, `maindrum`, `sheavepulley`, `windlasscrank`, `bleedvalve`, `lynevalve`)
     - `spin_y_local` (`screwbarrel`) vs `spin_y` (`wheelshaft`, `globe`, `drawbarsweep`, `crowngear`, `brakedwheel`, `caskshell`, `corebarrel`)
     - `platen_drop_y` (`pivot_platenblock`), `press_bar_y` (`pullbar`, `capstanbar`), `whip_bar_y` (`flybar`)
     - `striker_z` (`chimestriker`), `bell_yoke_x` (`bellyoke`, `0.14 rad`), `lever_osc_z` (`beamtilt`, `balancebeam`)
     - Bounded vertical hoists: `hoist_tiny_y` (`floatbucket`), `hoist_small_y` (`decksettle`), `hoist_up_y` (`pressurebell`, `+0.04 m`), `hoist_down_y` (`basaltslab`, `-0.16 m`), `hoist_y` (`divercage`, `bosunchair`, `bucketrope`, `counterweightblock`, `pullrope`, `0.14 m`)
     - Linear slides: `slide_x` (`riflingcarriage`, `counterweightslide`, `hourjack`) vs `slide_z` (`recoil`)
     - Bounded flaps/shutters/yaws: `door_osc_y` (`fireboxdoor`, `peatfiredoor`), `door_flap_out_x` (`draftshutter`), `shutter_gang_y` (`soundgridshutter`), `lever_osc_x_tiny` (`elevationtrunnion`, `speculummirror`, `sweepbeam`, `cradlepitch`, `0.05 rad`), `lever_osc_x_small` (`0.14 rad`).

3. **Support Frame, Yoke, Concentric Ring & Ground Clearances**
   - Provide explicit geometric margin (`>= 3–5 cm`) across full dynamic travel for trunnion yokes, cam stamps, water-clock float buckets, cable/hawser catenaries, tripod hatch doors, and nested armillary rings, and ensure ground-level rest bounds stay `y >= 0.000`.

---

## 3. Complete Per-File Changelog

### `godot/tools/build_xanadu_oidong_hero_stations.py` (4 of 8 stations updated)
- `build_theodiga_great_prayer_wheel`: Widened frame columns, cleared bell/yoke envelope, and dialed `ChimeStrikerPivot` reach (`0.075`) clear of adjacent wheel/frame members.
- `build_beacon_shutter_searchlight`: Widened `AzimuthSteelUYoke`, positioned `ElevationTrunnionPivot` (`y = 1.01`) with `0.940` mirror hood and `1.84` trunnion pin clearing the U-yoke legs across elevation tilt.
- `build_longsong_woodblock_press`: Pointed `PullBarPivot` cleanly into `+Z` front arc and decoupled `Pivot_PlatenBlock` (`(0.0, 1.06, 0.22)`) as a vertical-only sibling.
- `build_longsong_hall_of_hours_clocks`: Adjusted `CelestialGlobePivot` (`y = 3.19`, `r = 0.250`) and shortened its vertical drive shaft (`2.66`) so the globe clears surrounding clockwork struts.

### `godot/tools/build_frontier_ardent_jimjam_stations.py` (10 of 20 stations updated)
- `build_01_jj_companion_bell_escapement_rig`: Re-spaced Wheel, StrikerArm, FloatBucket, and lowered water-basin disk (`2.06`) to eliminate escapement & float collisions.
- `build_02_jj_kauntavan_block_press_rig`: Re-oriented CapstanBar into `+Z` front arc (`press_bar_y`), decoupled `Pivot_PlatenBlock` as pure `-Y` vertical drop (`platen_drop_y`), and reclined `TympanFrame` (`-42°`) clear of cheek posts & press travel.
- `build_03_jj_kulam_shaduf_screw_rig`: Lowered trestle clearances (`0.95 / 1.72`), offset `Pivot_SweepBeam` (`-0.50`), and aligned screw crank top height (`y_top`).
- `build_08_ard_saltpeter_bronze_stamp_mill`: Re-spaced cam shaft, tappet guides, and stamp vertical travel.
- `build_10_ard_vaktberg_screamer_cresset_rig`: Re-sited `Pivot_DraftShutter` (`z = -0.68`, `-6°`) with outward flap travel (`door_flap_out_x`) clearing masonry flue.
- `build_11_dil_aidol_quiet_copy_lathe`: Adjusted headstock/tailstock and oscillating tracer clearances.
- `build_12_dil_kotgeta_tin_stamp_mill`: Re-positioned WaterWheel (`-1.86, R = 1.50`), shortened CamShaft (`3.00`), moved drive pinion (`-1.56`), and raised stamp clearances (`+1.30`).
- `build_18_dasri_saqiya_salt_rake_rig`: Tuned sweep/gear clearance relative to salt pan curb & center post.
- `build_19_stalker_pneumatic_gategun_turret`: Cleared recoil cradle, trunnion yoke, and breech reservoir envelope.
- `build_20_siphon_arete_rim_windlass`: Shifted `Pivot_MainDrum` (`+0.44`), gear (`0.23`), and static lead cable (`y = 1.04`) so rotating drum/crank clear frame stanchions and cable stays.

### `godot/tools/build_rift_dalab_fell_kimr_stations.py` (14 of 16 stations updated)
- `build_01_liz_panemone_reed_windmill_rig`: Cleared rotating sail vanes against wind-baffle uprights.
- `build_02_liz_reliquary_coil_armillary_rig`: Increased radial gap between `OuterRing`, `MidEccentricRing`, and `InnerDrosteCore` across compound rotation keyframes.
- `build_03_liz_bianzhong_silent_bell_rack_rig`: Adjusted suspended bell & striker swing envelopes clear of bronze rack crossbeams.
- `build_04_liz_nest_fermat_incubation_cradle_rig`: Cleared cradle pitch & pendulum gimbal rings inside the ribbed nest frame.
- `build_06_dalab_hall_of_reformation_vat_couch_rig`: Cleared suspended regulator/manifold arms against couch & vat rims.
- `build_07_dalab_ledge_cable_lift_winch_rig`: Cleared cable drum flanges, brake lever, and haul cable travel against A-frame struts.
- `build_08_dalab_span_pillar_signal_watch_rig`: Cleared rotating mirror/vane yoke above signal pillar crenellations.
- `build_09_fg_chimes_gorge_stair_gin_hoist_rig`: Spread gin-pole legs & hoist drum clear of suspended ice bucket travel.
- `build_10_fg_blakhed_ropewalk_twister_jack_rig`: Tuned `_lay_hawser` catenary lateral offset (`dx = 0.14 * u`) and flyer/bobbin clearance against traveling top sled.
- `build_11_fg_barricade_rail_portcullis_rig`: Cleared portcullis grate bars, counterweight, and winch pawl inside rail jambs.
- `build_12_fg_kradz_vent_shaft_tripod_rig`: Coordinated draft doors opening vs bosun cage lowering keyframes.
- `build_13_kimr_pueblo_night_ladder_hatch_rig`: Cleared hinged hatch & retractable rung ladder swing against roof collar.
- `build_15_kimr_lwgawd_herd_count_frame_rig`: Spaced tally counters & end toggles clear of frame rails across turn cycles.
- `build_16_kimr_melyn_stone_ferment_vat_rig`: Cleared heavy stone lid / press weight travel inside fermentation vat rim.

### `godot/krator/hero_station_rig.gd` & `godot/tests/world_plan/waves_abc_integration_test.gd`
- Refined `_classify_pivot_mode` and `step_station` match modes for decoupled axes, linear slides, and bounded arcs.
- Added runtime 44-rig instantiation + 8-phase finite-transform + block-press / woodblock-press clearance checks in `waves_abc_integration_test.gd`.
