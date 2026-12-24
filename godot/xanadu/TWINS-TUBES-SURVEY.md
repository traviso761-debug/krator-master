# Twins Lava Tubes — Open-World Ground Survey (`xanadu_open.tscn --drawn`)

Date: 2026-12-20  
Branch: `gemini/twins-tubes` (branched from `claude/merge-1205`)  
Survey script: `godot/tools/twins_tubes_survey.gd` (8 m samples along finished `region.height_at`, after `twins_relief`, `twins_sites.lay_grounds`, and `carve_rivers`; exact 5.1 px → drawn sphere conversion via `openworld/xanadu-sphere/tools/bake_corridor.py` `BC.world(BC.WM.K)` — verified against `twins.json` to `0.059 m` worst error and `the_catch.json` to `0.064 m`).  
Region `off`: `[-238000.0, -64200.0]` (`scene = sphere - off`).

## 1. Drawn Lengths, Ground Elevations & Feasibility Matrix

Because the drawn sphere compresses horizontal distances by `K = 20` and broad relief heights by `sqrt(K) = 4.47`, **every real 2–6° lava-flow grade becomes ~9–24° in drawn coordinates**. Requiring `COVER = 8.0 m` above a `H = 13.0 m` tube (`floor <= ground - 21.0 m`) gives:

| Leg | 5.1 px waypoints | Drawn length | Ground `[min, max]` | `g_start → g_end` | Net grade | Deepest trough / peak | Min grade to keep notch `<= 25 m` | `10°` full-ug end notches `(start / end)` | `10°` cover range |
|---|---|---:|---:|---:|---:|---|---|---:|---:|
| **A1** | `938,1496 → 952,1489 → 966,1479 → 978,1468` | `5,165.0 m` | `[425.4, 790.5]` | `746.3 → 713.6` | `-0.4°` | Trough `425.4 m` @ `s=1,736 m`; ravine `554.7 m` @ `s=4,392 m` | `~14°` | `90.7 m / 46.4 m` | `[8.0, 162.6] m` |
| **Sprint 1** | `978,1468 → 982,1466` | `452.3 m` | `[696.0, 791.2]` | `713.6 → 791.2` | `+9.7°` | Steep ledge `+58°` @ `s=294 m` | — (surface) | — | — |
| **A2** | `982,1466 → 994,1467 → 1002,1469` | `2,071.3 m` | `[770.4, 988.0]` | `791.2 → 956.4` | `+4.6°` | Trough `770.4 m` @ `s=639 m` (`off=-202 m`); ridge `988.0 m` @ `s=1,659 m` | `~14°` | `21.0 m / 27.9 m` | `[8.0, 92.9] m` |
| **Sprint 2** | `1002,1469 → 1006,1468` | `412.6 m` | `[870.5, 976.9]` | `956.4 → 870.6` | `-11.7°` | Steep walls `±41°` near both ends | — (surface) | — | — |
| **A3** | `1006,1468 → 1014,1464 → 1020,1461` | `1,582.7 m` | `[492.4, 891.4]` | `870.6 → 617.2` | `-9.1°` | Trough `492.4 m` @ `s=1,048 m` (near `1014,1464`, `off=0 m`) | `~22°` | `216.7 m / 55.4 m` | `[8.0, 234.3] m` |
| **Sprint 3** | `1020,1461 → 1024,1459` | `451.4 m` | `[526.3, 634.1]` | `617.2 → 526.3` | `-11.4°` | Steep descent `-33°` @ `s=246 m` | — (surface) | — | — |
| **A4** | `1024,1459 → 1038,1452` | `1,577.9 m` | `[285.2, 526.5]` | `526.3 → 285.2` | `-8.7°` | Mid valley `377.8 m` @ `s=574 m`; ridge `426.1 m` @ `s=956 m` | `~18°` | `71.4 m / 21.0 m` | `[8.0, 78.6] m` |
| **SE10 Feeder** | `1010,1517 → 1028,1506` | `2,216.3 m` | `[349.3, 628.7]` | `349.3 → 628.7` | `+7.2°` | Steady uphill climb onto SE Twin flank | `~22°` | `21.0 m / 65.5 m` | `[8.0, 97.1] m` |
| **SE10 Saddle Link** | `1028,1506.5 → 1024,1485 → 1014,1464` | `5,100.3 m` | `[515.7, 942.5]` | `591.3 → 517.7` | `-0.8°` | High saddle peak `942.5 m` | `~6°` | `21.0 m / 21.0 m` | `[8.0, 265.1] m` |
| **NW09 Master** | `tubes.json` | `7,032.5 m` | `[509.5, 929.6]` | `913.8 → 746.3` | `-1.4°` | Sealed master conduit | — | — | — |
| **SE10 Master** | `tubes.json` | `3,887.0 m` | `[349.3, 883.2]` | `757.3 → 349.3` | `-6.0°` | Sealed master conduit | — | — | — |

**Route A total drawn length:** `11,713.3 m` (`A1` 5,165.0 + `S1` 452.3 + `A2` 2,071.3 + `S2` 412.6 + `A3` 1,582.7 + `S3` 451.4 + `A4` 1,577.9 m).

## 2. Where the Drawn Ground & `PLAN.md` Disagree

1. **A1 valley trough (`s=406..4,934 m`) and pre-Hall ravine (`s=4,392 m`):**
   - A straight chord between A1's Vale portal (`746.3 m`) and east end (`713.6 m`) breaches the ground by up to `-322.9 m` because the drawn terrain drops to `425.4 m` at `s=1,736 m`.
   - Even with a `10°` continuous floor envelope, the tube must dive to `404.4 m` under the `425.4 m` valley (`162.6 m` deep under the west shoulder), leaving a **90.7 m** trench at the Vale portal (`s=0`).
   - Crucially, right before the placed Tally Hall (`s=5,013.7 m`, floor `694.18 m`), the terrain dips into a ravine at `s=4,392.4 m` (`g = 554.7 m`, max roof-covered floor `533.7 m`). Climbing from `533.7 m` at `s=4,392 m` up to Tally Hall's `694.18 m` at `s=5,014 m` requires **`14.48°`**, exceeding a strict `10°` cap.
2. **A2 mid-leg trough (`s=447..1,476 m`):**
   - `twins_relief` carves `-202.1 m` at `s=639 m` (`g=770.4 m`). A `10°` tube stays cleanly underground with modest end notches (`21.0 m / 27.9 m`) and max cover `92.9 m`, **except** `g` drops to `770.4 m` right near the `route-a-choke-portal` entrance (`754.6 m`).
3. **A3 steep drop into the `1014,1464` basin (`s=0..1,048 m`):**
   - `g` plunges from `870.6 m` at Sprint 2 down to `492.4 m` at `s=1,048 m` (near `tally_hall_plan`, `off = 0.0 m`). At `<= 10°`, the floor starts at `653.9 m` (**`216.7 m`** below Sprint 2's ground!) and ends `55.4 m` below Sprint 3. At `~22°`, the start notch shrinks to `37.5 m`.
4. **A4 descent to the Catch fan (`s=0..1,578 m`):**
   - Net drop `-8.7°`, with a mid-leg valley at `s=574 m` (`377.8 m`). At `<= 10°`, start notch is `71.4 m` and end arch sits at `264.2 m` (`21.0 m` notch). At `~18°`, start notch drops to `21.0 m`.
5. **Sprint 1–3 surface steepness:**
   - All three sprints are steep across the drawn relief (`S1`: `+9.7°` net, `+58°` ledge @ `s=294 m`; `S2`: `-11.7°` net; `S3`: `-11.4°` net).
6. **Station placement mismatches (from `twins.json` testbed exports):**
   - **`route-a-tally-hall`** stands at px `(979.16, 1467.456)` (scene `[15831.4, 694.18, -6919.0]`, **`4.9 m` off A1 at `s=5,013.7 m`**, `45.0 m` below ground `739.19 m`). `PLAN.md`, `meta.json` (`twins.hall`), and `PLAN-TWINS-CROSSING.md` line 83 put it in **A3 at `1014,1464`** (`[19540.3, -7377.2]`, `g = 517.70 m`).
   - **`route-a-first-breath`** skylight ladder (`Twins_SkylightBreakdownLadder`) stands at `[15999.4, 683.81, -7067.5]`, **`0.7 m` off Sprint 1 at `s=79.3 m`** (`27.2 m` below ground `710.99 m`). Grade from Tally Hall (`694.18`) to First Breath (`683.81`) is only **`-2.65°`** over `224.2 m`!
   - **`route-a-choke-portal`** (`Twins_ChokeGaugeAndValePortal`) stands at `[16278.6, 754.58, -7227.6]`, **`5.5 m` off Sprint 1 at `s=404.7 m`** (`51.2 m` west of A2 start `982,1466`), flush on the surface (`g = 754.76 m`).
   - **`route-a-north-arch`** (`Twins_NorthBasaltArchMouth`) stands at px `(1056.216, 1462.016)` (scene `[23828.6, 414.5, -7517.5]`, `g = 414.68 m`, `catchlookout` page), **`2.22 km` east-southeast** of A4's planned end at `1038,1452` (`[21921.6, 285.19, -8664.9]`).

## 3. Existing Placed Station Elements & `dy`

| Station | 5.1 px | `dy` (m) | Hero element | Scene XYZ | Ground `g` (m) | Depth below `g` |
|---|---|---:|---|---|---:|---:|
| `route-a-tally-hall` | `979.16, 1467.456` | `-3586.82` | `Twins_HallOfTallyMarksVault` | `[15831.4, 694.18, -6919.0]` | `739.19` | `45.01 m` |
| `route-a-first-breath` | `979.244, 1467.376` | `-3592.98` | `Twins_SkylightBreakdownLadder` | `[15999.4, 683.81, -7067.5]` | `710.99` | `27.18 m` |
| `route-a-choke-portal` | `980.74, 1466.632` | `-3582.02` | `Twins_ChokeGaugeAndValePortal` | `[16278.6, 754.58, -7227.6]` | `754.76` | `0.19 m` |
| `route-a-north-arch` | `1056.216, 1462.016` | `0.00` | `Twins_NorthBasaltArchMouth` | `[23828.6, 414.50, -7517.5]` | `414.68` | `0.18 m` |
| `trap-red-cistern` | `991.992, 1464.992` | `-4195.24` | `Twins_RedCisternAmbushCourt` | `[17306.8, 695.16, -7346.9]` | `695.04` | `-0.12 m` |
| `erebus-rime-twin` | `1042.112, 1497.924` | `0.00` | `Twins_ThreeBreathsWindbreakBothy` | `[22332.7, 764.45, -3470.6]` | `764.78` | `0.32 m` |

## 4. `HeightMapShape3D` NaN-Hole Probe Result

Tested in Godot `4.7.2-stable` on a `17×17` `HeightMapShape3D` (`scale = 4,4,4`) with a `3×3` `NAN` center patch:
- **Does it cut holes?** Yes — downward rays and `CharacterBody3D.move_and_slide()` pass straight through (`final_y = -4.167 m` freefall vs `0.900 m` on solid ground).
- **Verdict:** **DO NOT USE `NAN` in `HeightMapShape3D`.** Godot's physics engine spams `WARNING: Vector3 cannot be normalized, the elements must be finite. Making (0, 0, 0) as a fallback.` on every raycast and capsule step (~82,515 lines in 3 s). Use **rectangular sub-`HeightMapShape3D` splitting** omitting hole cells plus volumetric `BoxShape3D` collar rim segments.

## 5. Questions & Proposals for Owner (via Coordinator)

1. **Tally Hall location (A1 vs A3):** The placed station sits in **A1** (`979.16, 1467.46`, `694.18 m`), while `PLAN.md` / `meta.json` place it in **A3** (`1014, 1464`, `g = 517.70 m`). **Proposal:** Default executed will enclose the placed station in A1 (preserving `xanadu_twins_test.gd`) AND carve A3's cistern hall at `1014,1464` ready if the owner chooses to move the station later.
2. **Drawn-world tube grade cap (`<= 10°` with deep portal notches / valley splits vs `15–22°` drawn-scale grade):** Because the drawn world shrinks horizontally `20×` and vertically `4.47×`, strict `<= 10°` creates a `91 m` trench at A1's Vale portal, a `217 m` trench at A3's west mouth, and cannot reach Tally Hall's `694.18 m` from A1's `s=4,392 m` ravine (`14.48°`). **Options:**
   - **(a) Allow drawn-scale grade up to `16–22°`** (matches a real `4–6°` lava tube under `4.47×` vertical exaggeration) so A1, A2, A3, A4 each stay one continuous tube with compact `20–38 m` portal notches and cleanly enclose Tally Hall at `694.18 m` and First Breath at `683.81 m`.
   - **(b) Strict `<= 10°` with extra mid-leg portals** wherever the drawn ground plunges faster than `10°` (adds 4–6 surface bypass segments and splits A1 west of the Tally Hall ravine).
3. **`route-a-north-arch` (`1056.2, 1462.0`) vs A4 east end (`1038, 1452`):** Currently `2.22 km` apart because the testbed exported `route-a-north-arch` on the `catchlookout` page. **Proposal:** Open A4's east basalt arch at `1038, 1452` as planned, and propose either moving `route-a-north-arch`'s pin to `1038, 1452` or treating `1056, 1462` as the outer Catch-Lookout approach arch.
4. **Erebus Twin steam caves (`_build_subglacial_steam_cave`):** Currently three above-ground glacier grottos in `tw_station_look.gd`. **Proposal:** Leave them untouched for now; consider moving/linking them into `cav_erebus_ice_field` (`1042, 1498`, `g = 757.3 m`) inside `tube_xanadu_se_10` once the ice-field cavern is live.
5. **Verification shots:** Final inspected RTX shots live in:
   - `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\twins_polish_shots\` (11 settled polish-pass views with live grass & flora ON, incl. 5 targeted fix-up re-shoots)
   - `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\twins_stations_shots\` (17 settled views: all 12 Twins stations plus `01b-a1w-vale-portal`, `02b-route-a-first-breath-ladder`, `03b-route-a-tally-hall-22`, `03c-tube-wall-torch-22`, and `04b-a4-east-arch`)
   - `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\rework_shots\` (8 views incl. live-grass skylight clearing `01-skylight-grass-above-12.png`, Vale portal `06`, A4 basalt arch `09`, Decoy L1 lava sump `10`)
   - `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots\` (12 full-pass RTX views)
   - `C:\Users\travi\.gemini\antigravity\brain\170f219c-5a0a-4cc9-9e52-050a2837c2bf\scratch\tubes_shots_baseline\` (3 `--no-twins-tubes` baseline comparison views)

## 6. Settled Tube & Portal Breakdown (`godot/tools/build_twins_tubes.py`, `COVER_M = 8.6`)

Under strict lava-flow grades (`<= 9.5°`, never over `10°`) and `COVER_M = 8.6 m` (compact flush hillside portals; zero giant canyons), `build_twins_tubes.py --check` passed **all 17 baked KCAVERN legs** (`0.50–7.78 MB` each, well under the `10 MB` cap) plus 2 sealed master tube records:

| Leg | Group | Length | Min interior cover | Max grade | `.bin` size | Portals | Skylights |
|---|---|---:|---:|---:|---:|---:|---:|
| `a1_w` | `route_a` | `550.0 m` | `12.7 m` | `9.5°` | `3.19 MB` | 2 | 0 |
| `a1_m1` | `route_a` | `1,246.0 m` | `8.0 m` | `9.5°` | `7.78 MB` | 1 | 0 |
| `a1_m2` | `route_a` | `1,246.0 m` | `8.0 m` | `9.5°` | `7.73 MB` | 1 | 0 |
| `a1_e` | `route_a` | `405.3 m` | `13.5 m` | `8.8°` | `3.29 MB` | 1 | 1 (First Breath, `r=7.5+2.0 m`) |
| `a2_w` | `route_a` | `1,046.0 m` | `8.0 m` | `9.5°` | `5.43 MB` | 1 | 0 |
| `a2_e` | `route_a` | `1,037.2 m` | `8.0 m` | `9.5°` | `5.63 MB` | 1 | 0 |
| `a3_main` | `route_a` (double-deck) | `722.7 m` | `8.0 m` | `9.5°` | `6.45 MB` | 2 | 0 |
| `a4_w` | `route_a` | `360.0 m` | `8.0 m` | `9.5°` | `2.01 MB` | 2 | 0 |
| `a4_e` | `route_a` | `1,007.9 m` | `8.0 m` | `9.5°` | `6.40 MB` | 2 | 0 |
| `decoy_l1` | `decoy_feeder` | `619.7 m` | `8.0 m` | `9.0°` | `1.86 MB` | 1 | 0 |
| `se10_feeder_w` | `decoy_feeder` | `1,110.0 m` | `8.0 m` | `9.5°` | `2.84 MB` | 1 | 0 |
| `se10_feeder_e` | `decoy_feeder` | `1,118.3 m` | `8.0 m` | `9.5°` | `2.88 MB` | 1 | 0 |
| `trap_l2_crucible` | `decoy_feeder` | `110.0 m` | `10.0 m` | `0.0°` | `0.54 MB` | 0 | 1 |
| `cav_alph_headwater` | `region_cavern` | `124.0 m` | `10.0 m` | `0.0°` | `0.65 MB` | 0 | 1 |
| `cav_erebus_ice_field` | `region_cavern` | `116.0 m` | `10.0 m` | `0.0°` | `0.58 MB` | 0 | 1 |
| `cav_bitta_spring` | `region_cavern` | `84.0 m` | `10.0 m` | `0.0°` | `0.50 MB` | 0 | 1 |
| `cav_lasso_spring` | `region_cavern` | `96.0 m` | `10.0 m` | `0.0°` | `0.62 MB` | 0 | 1 |
| `tube_xanadu_nw_09` | `sealed` | `7,032.5 m` | — | — | record only | 0 | 0 |
| `tube_xanadu_se_10` | `sealed` | `3,887.0 m` | — | — | record only | 0 | 0 |

Unplanned open-air bypasses forced by steep drawn terrain (`> 10°`):
- `a1` `s ≈ 550..1,900 m` (Alph-flank chasm dropping to `425.4 m`).
- `a1` `s ≈ 4,380..4,860 m` (pre-Hall ravine climbing `14.5°` up to the placed Tally Hall).
- `a3` `s ≈ 0..860 m` (steep `-20°` scarp dropping `870.6 → 528 m` off Sprint 2).
- `a4` `s ≈ 360..570 m` (steep `-24°` fault scarp).

## 7. Ruined Ancient Tunnels Serving Stair Arcology (`style: "ancient_ruined"`)

Surveyed via `scratch/stair_tunnels_survey.gd` and baked via `godot/tools/build_twins_tubes.py --stair-profile=...` (bringing the total network to **20 accessible legs + 2 sealed records = 22 legs**, `ALL CHECKS PASSED!`):

| Leg | Route / Portal | Length | Min interior cover | Max grade | `.bin` size | Portals | Notes |
|---|---|---:|---:|---:|---:|---:|---|
| `stair_theodiga_e` | `Catch_StairTheodigaBorePortal` `(28977.0, 3.6, -10033.3)`, bearing `45°` | `636.4 m` | `10.1 m` | `9.0°` | `3.58 MB` | 1 (`Ancient_StairBorePortal`) | `-6.5 m` concrete approach drop (`floor_y = -2.94 m`), siding hall at `360 m`, `seal_end = true` |
| `stair_theodiga_w` | `rift.bowl.theodiga-stair` west flank `(12440, -950) → (13750, -1770)` | `677.1 m` | `28.2 m` | `0.0°` | `3.62 MB` | 1 (`Ancient_BorePortal`) | Siding hall at `380 m`, `seal_end = true` |
| `stair_parabola_s` | `rift.bowl.parabola-stair` south Godsgate (`s0 = 100.0, s1 = 860.0`) | `750.3 m` | `14.5 m` | `0.0°` | `4.35 MB` | 1 (`Ancient_BorePortal`) | Staging hall at `440 m`, `seal_end = true`, front apron abutment + flanking cliff retaining piers on ravine slope |

All 3 Stair bores carry defunct Ancient Line twin train tracks (`6.0 m` centers, `1.44 m` rail gauge, concrete guideways, cross-ties, unlit central power slots, ~18% Cataclysm damage, weathered buffer stops ahead of `CataclysmMegabrecciaSeal`), batched in 4 `MultiMeshInstance3D` nodes (`visibility_range_end = 550.0`) meeting exterior apron stubs cleanly at `pts[0]`. Total `skylight_holes` = `29 <= 32` (includes double overlapping circles for A4 East Arch's 0-green throat).

Each ruined Ancient bore is dressed by `xa_twins_tubes_mount.gd::_dress_ancient_bore()` with `scifi-cave` `Sci-Fi_Industrial_Support_Arch` ribs every `20 m` (embedded flush into walls/ceiling/floor with ~30% deterministic Cataclysm tilt), alternating industrial utility junction walls (`The_Pipe_Junction_Wall`, `The_Control_Cable_Junction_Wall`, `The_Heavy_Support_Bracket_Wall`), ceiling vents every `40 m`, collapsed girders/rubble on outer shoulders, a continuous concrete/basalt roadway deck with twin steel conduit curbs, grounded torch cressets, and a `CataclysmMegabrecciaSeal` rockfall bulkhead at the collapsed far end. Every portal uses double overlapping `skylight_holes` cutouts (`28` total `<= 32`), a `18 m`-deep retaining abutment, and compact deep-rooted `godot-rock-pack-1` volcanic cliff flanks.
