# RESULT — Twins Lava Tubes in `xanadu_open.tscn --drawn` (`gemini/twins-tubes`)

- **Branch:** `gemini/twins-tubes` (branched from local `claude/merge-1205`; **no push, no merge**)
- **Primary commit:** `6fdf1b2bf` (`50 files changed, 8356 insertions(+), 86 deletions(-)`)
- **Zero-impact defaults:** Shared edits in `godot/esper/es_ground.gdshader`, `godot/krator/eh_region_ground.gd`, `godot/krator/xa_region_ground.gd`, `godot/krator/kcavern.gd`, and `godot/krator/kcavern.gdshader` sit behind zero-impact defaults for every other region (`skylight_holes` empty, `lv <= 1` only, `suppress_fog = 0.0`).
- **Submodule note:** Local `godot/assets/third-party/licensed` checked out read-only via `--reference C:/Users/travi/Documents/krator-stage8/godot/assets/third-party/licensed` (clean, not staged). `core/materials/library/rock.basalt.vesicular/**` smudged via `git lfs pull --include=...`.

## 1. Baked Network (`godot/tools/build_twins_tubes.py`, `COVER_M = 8.6`)

35 files under `godot/data/xanadu-sphere/tubes/` (`twins-tubes.json` + 17 `.json`/`.bin` pairs). `build_twins_tubes.py --check`: **`ALL CHECKS PASSED!`**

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
| `xanadu_twins_tubes_test` (final tree, `task-980`) | **`22 passed, 0 failed`** (`exit=0`) | `17/17` mounted, `concave=0`, `392` cover samples `0 bad`, `16/16` portals `<= 0.3 m`, `legacy_mesh_left=0`, `floating=0`, ladder `682.1..712.3 m`, `22/22` grass keep-out, `torch_flame.gdshader` `hall_hits=0`, `tally_fires=5`, skylight ray `683.0 vs 711.0`, walk `3589/3648 clear`, neg `3628/3648 outside` |
| `xanadu_twins_test` (final tree, `task-958`) | **`18 passed, 0 failed`** (`exit=0`) | `21/21` stations, `102/102` elements seated, `102/102` lift negatives caught, `5/5` under ground |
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
- Post-`KRayFire` `twins_hall` re-check (`task-1025`, `exit=0`): **`2 of 2 stops-and-hours at >= 50 fps`**
  - `twins_hall` `12.00 h`: **`67.1 fps`** (p50 `14.91 ms`, 1% worst `15.86 ms`, gpu `12.1 ms`, rcpu `3.0 ms`, 1390 draws, 2.86M prims)
  - `twins_hall` `22.00 h`: **`70.1 fps`** (p50 `14.26 ms`, 1% worst `15.49 ms`, gpu `11.9 ms`, rcpu `3.5 ms`, 1481 draws, 3.16M prims)

## 5. Inspected Shot Directories

- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\twins_stations_shots\` (17 settled RTX shots: all 12 Twins stations + `01b-a1w-vale-portal`, `02b-route-a-first-breath-ladder`, `03b-route-a-tally-hall-22`, `03c-tube-wall-torch-22`, `04b-a4-east-arch`)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\rework_shots\` (8 views incl. live-grass skylight clearing `01-skylight-grass-above-12.png`, Decoy L1 magma sump `10-decoy-l1-sump-12.png`)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots\` (12 full-pass RTX views)
- `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots_baseline\` (3 `--no-twins-tubes` baseline comparison views)

## 6. Owner Proposals, Defaults & Remaining Polish Items

- **Tally Hall location (A1 vs A3):** Placed station sits in A1 (`979.16, 1467.46`); `PLAN.md` places it in A3 (`1014, 1464`). Default executed encloses A1 (preserving `xanadu_twins_test.gd`) AND carves A3's empty cistern hall ready for relocation if desired.
- **`route-a-north-arch` pin (`1056.2, 1462.0` vs `1038, 1452`):** Currently sits freestanding in a meadow 2.22 km east-southeast of A4's east mouth (`04-route-a-north-arch.png` vs `04b-a4-east-arch.png`).
- **Remaining open-world visual polish (outside this lane's scope):**
  - `TorchBrackets`/`TorchFlames` sit along the tube polyline centerline rather than bracketed to a rock wall (`03c-tube-wall-torch-22.png`).
  - `04b-a4-east-arch.png`: black interior liner walls (`PortalHood_a4_e_p1`) peek slightly inside the sculpted `Canyon_Arch` pillars against the bright background.
  - `erebus-rime-twin` and `trap-shroud-vale` sit on olive/green open-world ground rather than glacier snow/ice (`twins_relief` / open-world biome ground), and `erebus-rime-twin` still has one driver figure inside `spawn_halted_caravan(..., "two_horns_guide")`.
  - Un-smudged LFS assets outside `godot/**` leave white tree skeletons in `XaFlora` around Mud Kettle / Brazier in this worktree.
