# RESULT — Twins Lava Tubes in `xanadu_open.tscn --drawn` (`gemini/twins-tubes`)

- **Branch:** `gemini/twins-tubes` (branched from local `claude/merge-1205`; **no push, no merge**)
- **Commits:** `6fdf1b2bf` (17 baked KCAVERN legs + core pipeline), `6c771aaa1` (handoff doc), `986956d95` (polish pass), `35a4215c9` (A4 East Arch sculpted escarpment, glacier shader uniforms, 3 Stair ruined Ancient tunnels), plus this commit (A4 throat 0-green fix & defunct Ancient Line twin train tracks across all 3 Stair tunnels)
- **Zero-impact defaults:** Shared edits in `godot/esper/es_ground.gdshader`, `godot/krator/eh_region_ground.gd`, `godot/krator/xa_region_ground.gd`, `godot/krator/kcavern.gd`, and `godot/krator/kcavern.gdshader` sit behind zero-impact defaults for every other region (`skylight_holes` empty, `lv <= 1` only, `suppress_fog = 0.0`, `twins_ice_a`/`twins_ice_b` `z = 0.0`).
- **Submodule note:** Local `godot/assets/third-party/licensed` checked out read-only via `--reference C:/Users/travi/Documents/krator-stage8/godot/assets/third-party/licensed` (clean, not staged). `core/materials/library/rock.basalt.vesicular/**` smudged via `git lfs pull --include=...`.

## 1. Baked Network (`godot/tools/build_twins_tubes.py`, `COVER_M = 8.6`)

41 files under `godot/data/xanadu-sphere/tubes/` (`twins-tubes.json` + **20 accessible `.json`/`.bin` pairs** + 2 sealed master tube records = **22 legs**). `build_twins_tubes.py --check`: **`ALL CHECKS PASSED!`**

| Leg | Group | Length | Min cover | Max grade | `.bin` | Portals | Skylights |
|---|---|---:|---:|---:|---:|---:|---:|
| `a1_w` | `route_a` | `550.0 m` | `13.0 m` | `9.5°` | `3.19 MB` | 2 | 0 |
| `a1_m1` | `route_a` | `1,246.0 m` | `8.6 m` | `9.5°` | `7.79 MB` | 1 | 0 |
| `a1_m2` | `route_a` | `1,246.0 m` | `8.6 m` | `9.5°` | `7.75 MB` | 1 | 0 |
| `a1_e` | `route_a` | `405.3 m` | `13.5 m` | `8.8°` | `3.29 MB` | 1 | 1 (First Breath, `r=7.5+2.0 m`) |
| `a2_w` | `route_a` | `1,046.0 m` | `8.6 m` | `9.5°` | `5.43 MB` | 1 | 0 |
| `a2_e` | `route_a` | `1,037.2 m` | `8.6 m` | `9.5°` | `5.61 MB` | 1 | 0 |
| `a3_main` | `route_a` (double-deck) | `722.7 m` | `8.6 m` | `9.5°` | `6.45 MB` | 2 | 0 |
| `a4_w` | `route_a` | `360.0 m` | `8.6 m` | `9.5°` | `2.02 MB` | 2 | 0 |
| `a4_e` | `route_a` | `1,007.9 m` | `8.6 m` | `9.5°` | `6.40 MB` | 2 | 0 |
| `decoy_l1` | `decoy_feeder` | `619.7 m` | `8.6 m` | `9.0°` | `1.87 MB` | 1 | 0 |
| `se10_feeder_w` | `decoy_feeder` | `1,110.0 m` | `8.6 m` | `9.5°` | `2.85 MB` | 1 | 0 |
| `se10_feeder_e` | `decoy_feeder` | `1,118.3 m` | `8.6 m` | `9.5°` | `2.89 MB` | 1 | 0 |
| `trap_l2_crucible` | `decoy_feeder` | `110.0 m` | `10.0 m` | `0.0°` | `0.54 MB` | 0 | 1 |
| `cav_alph_headwater` | `region_cavern` | `124.0 m` | `10.0 m` | `0.0°` | `0.51 MB` | 0 | 1 (offset `+48, +78 m` off `a1_w_p0`) |
| `cav_erebus_ice_field` | `region_cavern` | `116.0 m` | `10.0 m` | `0.0°` | `0.58 MB` | 0 | 1 |
| `cav_bitta_spring` | `region_cavern` | `84.0 m` | `10.0 m` | `0.0°` | `0.50 MB` | 0 | 1 |
| `cav_lasso_spring` | `region_cavern` | `96.0 m` | `10.0 m` | `0.0°` | `0.62 MB` | 0 | 1 |
| `stair_theodiga_e` | `ancient_ruined` | `636.4 m` | `10.1 m` | `9.0°` | `3.58 MB` | 1 (`Ancient_StairBorePortal`) | 0 |
| `stair_theodiga_w` | `ancient_ruined` | `677.1 m` | `28.2 m` | `0.0°` | `3.62 MB` | 1 (`Ancient_BorePortal`) | 0 |
| `stair_parabola_s` | `ancient_ruined` | `750.3 m` | `14.5 m` | `0.0°` | `4.35 MB` | 1 (`Ancient_BorePortal`) | 0 |
| `tube_xanadu_nw_09` | `sealed` | `7,032.5 m` | — | — | record only | 0 | 0 |
| `tube_xanadu_se_10` | `sealed` | `3,887.0 m` | — | — | record only | 0 | 0 |

## 2. User Review & Rework Fixes

1. **Legacy floating Tally Hall & First Breath diorama GLBs removed:** `ctb_caravans_and_fauna.gd` stores compound roots directly as `MeshInstance3D` nodes. `_clear_children()` now clears `mesh = null` and `material_override = null`, replacing them with grounded floor-seated Tally Hall furnishings and a continuous 28.4 m First Breath ladder reaching the surface rim (`682.1 -> 712.3 m` against floor `683.0` / rim `711.0`).
2. **Grass cleared from skylight holes & portal aprons:** Registered all 22 openings with `XaSampler.pave_bins` (`_stamp_disk_pave`), because `MeadowSward` and `NearBushes` read `pave_bins` rather than `flora.trail_bins`.
3. **Proper fire shaders implemented:**
   - Added `godot/krator/fx/torch_flame.gdshader` (cylindrical Y-billboard, exact integer-hash 3-octave FBM, per-instance flicker phase from `INSTANCE_ID`, draft sway, blackbody AgX HDR gradient, rising ember sparks, `FOG = vec4(0.0)`) on tapered wrought-iron sconce cups.
   - Filtered tube wall torches out of hall footprints, portals (`< 18 m`), and skylights (`< r + 4 m`), removing the floating centerline torch in Tally Hall.
   - Upgraded Tally Hall flanking tripod braziers, central campfire hearth, two frame torches, and First Breath ladder lanterns to Krator's raymarched 3D-noise volumetric fire (`KRayFire` / `spatial_fire.gdshader`).
4. **Pit in front of `a1_w_p0` fixed:** Offset `cav_alph_headwater` `(+48, +78 m)` (~92 m perpendicular off `a1_w_p0`), completely clearing the Vale portal threshold (`01b-a1w-vale-portal.png`).
5. **First Breath hillside rim cutout fixed:** Restricted `skylight_holes` shader overrides to `lv <= 1` in `eh_region_ground.gd`, ringed skylight mouths with 14 sculpted `godot-rock-pack-1` basalt rim boulders, and waited for `region.is_settled()` in shots.
6. **Mannequins removed:** Removed all 6 placeholder `spawn_guide_or_drover` calls in `godot/catch_twins_bowl/tw_station_look.gd`.
7. **Realistic rock arch (`Canyon_Arch.glb`):** Replaced stepped-block `Twins_NorthBasaltArchMouth` at both `a4_e_p1` and `route-a-north-arch` with `desert-canyon`'s `Canyon_Arch.glb` retextured in triplanar `rock.basalt.vesicular` plus flanking `godot-rock-pack-1` boulders and `BoxShape3D` pillar colliders (trimeshes stripped so `concave = 0`; `GLTFDocument` fallback when `.import` absent).
8. **Organic Brimstone Tarn:** Replaced rectangular `BrimstoneColloidalTarn` `BoxMesh`es in `tw_station_look.gd` with a sculpted 36-lobe `SurfaceTool` `ArrayMesh` sampling `terrain_h` and skirting `-2.2 m` into the slope.

## 3. Test Results

| Test | Result | Notes |
|---|---|---|
| `xanadu_twins_tubes_test` (final 20-leg post-edit, `task-1677`) | **`26 passed, 0 failed`** (`exit=0`) | `20/20` mounted, `concave=0`, `474` cover samples `0 bad`, `19/19` portals `<= 0.3 m`, `legacy_mesh_left=0`, `floating=0`, ladder `682.1..712.3 m`, `29/29` grass keep-out (`holes=29`), `twins_ice_a`/`twins_ice_b` bound cleanly, `torch_flame.gdshader` `hall_hits=0`, grounded cresset pedestals `groups=14 stands_bad=0`, zero `Caravaneer_*` mannequins (`count=0 []`), `tally_fires=5`, `stair_legs=3 stair_ok=3` (with `AncientTrackRails` + `AncientTrackTies`), skylight ray `683.0 vs 711.0`, walk `3589/3648 clear`, neg `3628/3648 outside` |
| `xanadu_twins_test` (20-leg run, `task-1389`) | **`18 passed, 0 failed`** (`exit=0`) | `21/21` stations, `102/102` elements seated, `102/102` lift negatives caught, `5/5` under ground |
| `xanadu_twins_tubes_neg_off` (`task-640`) | **`1 passed, 0 failed`** | `tt=false holes=0 hole_mats=0` |
| `tiguantin_viejo_test` (`task-640`) | **`25 passed, 0 failed`** | `exit=0` |
| `loj_twenny_test` (`task-640`) | **`0 failed`** | `exit=0` |
| `crystal_caves_quality_test` (`task-640`) | **`14 passed, 0 failed`** | `exit=0` |
| `kways_test` (`task-640`) | **`0 failed`** | `exit=0` |
| `xs_lake_towns_mount_test` (`task-640`) | `401 passed, 20 failed` | Pre-existing un-smudged LFS assets outside `godot/**` (`kdoor_leaf:xanadu`, `handle`, `hardware` `untextured` / `ERR_FILE_CORRUPT`) |
| `ground_holes_test` (`task-640`) | `3 passed, 1 failed` | Pre-existing headless settle-timing assertion (`last at frame 603 of 604 (99%)`; mid-ring holes = 0, both negatives PASS) |

## 4. RTX Performance (`xanadu_open_perf.gd --drawn --twins-tubes`)

Baseline 6/6 pass (`task-559`, prior to `KRayFire` in Tally Hall): **`6 of 6 stops-and-hours at >= 50 fps`**
- `twins_a1` `12.00 h`: **`51.7 fps`** (p50 `19.36 ms`, gpu `16.0 ms`, rcpu `4.8 ms`, 1346 draws, 2.79M prims)
- `twins_a1` `22.00 h`: **`52.3 fps`** (p50 `19.13 ms`, gpu `15.9 ms`, rcpu `4.7 ms`, 1545 draws, 3.20M prims)
- `twins_skylight` `12.00 h`: **`50.2 fps`** (p50 `19.93 ms`, gpu `16.3 ms`, rcpu `4.1 ms`, 940 draws, 3.20M prims)
- `twins_skylight` `22.00 h`: **`54.0 fps`** (p50 `18.53 ms`, gpu `14.8 ms`, rcpu `4.6 ms`, 741 draws, 3.08M prims)
- `twins_hall` `12.00 h`: **`57.2 fps`** (p50 `17.47 ms`, gpu `14.1 ms`, rcpu `4.5 ms`, 1470 draws, 3.03M prims)
- `twins_hall` `22.00 h`: **`61.6 fps`** (p50 `16.24 ms`, gpu `13.5 ms`, rcpu `6.6 ms`, 1630 draws, 3.41M prims)
- Ablation showed `TwinsTubes` itself costs ~`0.49 ms` render CPU / `588K` prims; hiding `XanaduFlora` while `is_deep_underground()` saves ~`7 ms` GPU.
- Post-polish `twins_hall` re-check (`task-1198`, `exit=0`): **`2 of 2 stops-and-hours at >= 50 fps`**
  - `twins_hall` `12.00 h`: **`66.8 fps`** (p50 `14.97 ms`, 1% worst `25.65 ms`, gpu `12.5 ms`, rcpu `5.5 ms`, 1393 draws, 2.86M prims)
  - `twins_hall` `22.00 h`: **`72.0 fps`** (p50 `13.89 ms`, 1% worst `15.38 ms`, gpu `11.1 ms`, rcpu `4.2 ms`, 1484 draws, 3.16M prims)
- Final Stair + Arch escarpment `twins_hall` gate (`task-1593`, `exit=0`): **`2 of 2 stops-and-hours at >= 50 fps`**
  - `twins_hall` `12.00 h`: **`64.7 fps`** (p50 `15.45 ms`, 1% worst `17.04 ms`, gpu `12.6 ms`, rcpu `2.6 ms`, 1393 draws, 2.86M prims)
  - `twins_hall` `22.00 h`: **`69.1 fps`** (p50 `14.48 ms`, 1% worst `28.52 ms`, gpu `12.0 ms`, rcpu `3.2 ms`, 1486 draws, 3.16M prims)

## 5. Inspected Shot Directories

- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\stair_and_arch_shots\` (final settled RTX shots: `04b-a4-east-arch.png` organic basalt escarpment, `11-trap-shroud-vale.png` blue glacier ice, `13-stair-theodiga-portal.png`, `14-stair-theodiga-interior.png`, `15-stair-parabola-portal.png`, `16-stair-theodiga-west-portal.png` settled `lv=0` `is_settled=true hole_mats=1`)

- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\twins_polish_shots\` (11 settled RTX polish shots with live grass & flora ON, incl. 5 targeted fix-up re-shoots: `01`, `03`, `03b`, `03c` grounded torch cresset, `04` dark basalt North Arch, `04b` dark basalt A4 East Arch + cave-mouth mound, `06`, `07`, `08`, `10` animated magma + organic crust rafts, `11`, `12` bare Erebus ground)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\twins_stations_shots\` (17 settled RTX shots: all 12 Twins stations + `01b-a1w-vale-portal`, `02b-route-a-first-breath-ladder`, `03b-route-a-tally-hall-22`, `03c-tube-wall-torch-22`, `04b-a4-east-arch`)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\rework_shots\` (8 views incl. live-grass skylight clearing `01-skylight-grass-above-12.png`, Decoy L1 magma sump `10-decoy-l1-sump-12.png`)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots\` (12 full-pass RTX views)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots_baseline\` (3 `--no-twins-tubes` baseline comparison views)

## 6. Polish Pass Completed (2026-12-21)

1. **Grounded floor-standing wrought-iron torch cressets (`xa_twins_tubes_mount.gd`):** Replaced mid-air tube torches with 4-part `MultiMeshInstance3D` stands (`TorchBases` + `TorchBrackets` + `TorchCups` + `TorchFlames`), projected onto `pts_scene` and clamped to `±0.34 * width_m` (`cup_y = floor_y + 2.35 m`, verified in `03c-tube-wall-torch-22.png` and `xanadu_twins_tubes_test` `stands_bad=0`).
2. **Tally Hall carved tally marks & frame torches (`xa_twins_tubes_mount.gd`):** Added 120 pale chalk/ochre tally-mark strokes (`TallyMarks` `MultiMeshInstance3D`, 4 rows × 6 five-tally bundles) on the front face of the basalt stele and bumped `FrameTorchFire_L/R` to `0.36 × 0.78 m` (`03`/`03b-route-a-tally-hall-*.png`).
3. **Dark vesicular basalt tint & A4 East Arch cave-mouth mound (`xa_twins_tubes_mount.gd`):** Added `_twins_basalt_rock_mat()` (dark `rock.basalt.vesicular` tint without changing shared `"basalt_bare"`) for `Canyon_Arch` and boulders; replaced peeking `PortalHood` slabs and floating side-boulders on `a4_e_p1` with a sculpted dark basalt `BasaltCaveMound` + `CaveThroatShadow` recessed behind the arch piers and 6 low grounded talus boulders (`04`, `04b`).
4. **Remaining mannequins removed (`tw_station_look.gd`):** Replaced all 10 remaining `"two_horns_guide"` args with `""` across moving convoys and `erebus-rime-twin`'s halted caravan (`Caravaneer_*` count verified `0`).
5. **Upgraded `RedCisternMoltenLavaPond` (`tw_station_look.gd`):** Replaced static cylinder/octagons with an irregular 36-lobe animated integer-hash magma basin (`cull_disabled`, CW upward winding, `y = 0.30`), 6 organic 24-vertex jagged basalt pahoehoe crust rafts (`y = 0.22`), and a widened contoured dark basalt `CalderaRimCollar` (`lr - 2.2` to `lr + 9.5`, verified in `10-trap-red-cistern.png`).
6. **Lowland flora & live grass excluded from surface Twins stations (`xa_twins_sites.gd`, `xa_sampler.gd`):** Expanded `POND_KEEP` to all 8 surface volcanic/alpine/oasis Twins stations in `region.site_keeps`, and registered `ground.site_keeps` into `XaSampler._keep_bins` inside `_bin_keeps()` so `MeadowSward` actually evaluates `kept_out()` → `dam_keep()` (verified bare in `10-trap-red-cistern.png` and `12-erebus-rime-twin.png`; zero lowland trees inside `06`/`07`/`08`/`11`/`12`).

## 7. A4 East Arch Sculpted Escarpment, Glacier Shader & Stair Ancient Tunnels (2026-12-21)

1. **A4 East Arch sculpted escarpment (`xa_twins_tubes_mount.gd`):** Removed the crude procedural `BasaltCaveMound` and replaced blocky `Canyon_Butte_3` / `Canyon_Scree` / `ROCK_Clf_Wall_CanyonMesa_A` tests with organic `godot-rock-pack-1` cliffs (`cliff_a/b/e/f/g/h`), boulders (`boulder_a..f`), and rubble piles (`pile_a/b`) plus hexagonal basalt pillars (`ROCK_Her_Pillar_HexBasalt_A`) strictly clear of `|x| < 8.8 m, y < 11.2 m, z ∈ [-15.8, +4.0]`. Aligned `m_off = 8.5, m_rad = 8.6` and widened/darkened `PortalSlab_` (`20 × 24 m`, `Color(0.11, 0.10, 0.105)`), eliminating the thin teal/green throat strip (`04b-a4-east-arch.png`).
2. **Erebus & Shroud-Vale glacier shader uniforms (`es_ground.gdshader`, `xanadu_open.gd`):** Added zero-impact optional `twins_ice_a` (Erebus rime-snow & basalt) and `twins_ice_b` (Shroud-Vale `-34 °C` blue glacier ice with drift contrast) guarded by `twr_on > 0.5 && (twins_ice_a.z > 0.0 || twins_ice_b.z > 0.0)` and bound in `_bind_twins_ice_shader()`. Verified visually in `12-erebus-rime-twin.png` and `11-trap-shroud-vale.png`.
3. **Stair arcology ruined Ancient tunnels (`build_twins_tubes.py`, `xa_twins_tubes_mount.gd`, `twins-tubes.json`):** Surveyed via `scratch/stair_tunnels_survey.gd` and baked 3 new `KCAVERN` legs (`stair_theodiga_e` `636.4 m`, `stair_theodiga_w` `677.1 m`, `stair_parabola_s` `750.3 m`; `ALL CHECKS PASSED!`). Dressed with `scifi-cave` `Sci-Fi_Industrial_Support_Arch` ribs every `20 m` embedded flush into walls/ceiling/floor (~30% quake tilt), utility junction walls, ceiling vents every `40 m`, collapsed girders/rubble, continuous concrete/basalt roadway deck + twin steel conduit curbs, grounded torch cressets, and `CataclysmMegabrecciaSeal` rockfall bulkheads. Portals use double overlapping `skylight_holes` cutouts (`29` total `<= 32`), front approach abutment (`z ∈ [-1.0, +8.5]`) plus flanking cliff retaining piers (`±(hw + 4.2)`), and compact deep-rooted volcanic cliffs (`13`–`16`). Cleared legacy `Setpiece_Catch_StairTheodigaBorePortal` when `stair_theodiga_e` is present.
4. **A4 East Arch 0-green throat fix & defunct Ancient Line twin train tracks (`xa_twins_tubes_mount.gd`, `xanadu_twins_tubes_test.gd`):**
   - Replaced A4 East Arch's single mouth cutout (`m_off=8.5, m_rad=8.6`) with two overlapping `skylight_holes` circles (`r=9.4 @ 6.5 m`, `r=9.8 @ 13.5 m`, bringing total holes to `29 <= 32`), widened `PortalSlab_` (`22 × 26 m`), and added low inner pier boulders (`boulder_f`/`boulder_c` at `±8.7, -0.45, -1.6`). Verified `0` green pixels strictly inside the arch throat (`y ∈ [340, 548]`) in `04b-a4-east-arch.png`.
   - Installed canonical defunct Ancient Line twin train tracks (`tx = ±3.0 m`, `6.0 m` centers, `2.6 × 0.38 m` concrete guideways, `1.44 m` gauge rusted steel rails, unlit oxidized bronze central power slots, cross-ties every `2.2 m`, ~18% Cataclysm-buckled rail stubs + missing ties deeper in the bores, weathered safety-ochre buffer stops `~14 m` ahead of `CataclysmMegabrecciaSeal`, batched into 4 `MultiMeshInstance3D` nodes per leg with zero physics bodies) across all 3 Stair tunnels (`14-stair-theodiga-interior.png`).
   - Raised `AncientTrack*` `visibility_range_end` from `240.0` to `550.0` (preventing midpoint culling from portal exteriors), skipped horizontal `PortalSlab_` on Ancient portals, trimmed the front abutment to `z ∈ [-1.0, +8.5]` with flanking retaining piers under cliff wings, and aligned exterior tracks cleanly to `pts[0]` (`z = 0.0`). Verified continuous tracks emerging seamlessly through both portals in `13-stair-theodiga-portal.png` and `15-stair-parabola-portal.png`.

## 8. Owner Proposals, Defaults & Remaining Notes

- **Tally Hall location (A1 vs A3):** Placed station sits in A1 (`979.16, 1467.46`); `PLAN.md` places it in A3 (`1014, 1464`). Default executed encloses A1 (preserving `xanadu_twins_test.gd`) AND carves A3's empty cistern hall ready for relocation if desired.
- **`route-a-north-arch` pin (`1056.2, 1462.0` vs `1038, 1452`):** Currently sits freestanding in a meadow 2.22 km east-southeast of A4's east mouth (`04-route-a-north-arch.png` vs `04b-a4-east-arch.png`).
- **Remaining minor notes (outside this lane's scope):**
  - `01-route-a-choke-portal.png` fix-up shot script camera landed behind `CliffCutPassingBay`'s side wall (framing note only, not a world bug).
  - Un-smudged LFS assets outside `godot/**` leave white tree skeletons in far-distance `XaFlora` outside our station keep-outs in this worktree.
