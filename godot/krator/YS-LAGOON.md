# Ys Redesigned (v2) — The Grown Reef Capital in an Open Krabi Karst Lagoon (Godot 4.7.2)

Sited at canonical Scale Model `5.1` pin `siauw28o8v` (`px 788, 741`, local Ring Sea datum `y = 0.0 m` = `-1500.2 m` planetary elevation, `1.89 atm`, `+33 °C`, `1,694 mm/yr` rain), at the coastal triple-junction of **`nwbay`**, **`ringisles`**, and **`k-guilin`**.

## Architecture & Modules

| Module | File | Role |
|---|---|---|
| Region & Open Lagoon Ground Bakers | `settlements/ys/tools/export_ys_region.py`, `settlements/ys/tools/bake_ys_ground.py` | Cuts Scale Model `5.1` (`290 × 230 km` far-ring) + `near (4 m) / mid (32 m) / wide (160 m)` Krabi lagoon bathymetry with a wide-open `~1,850 × 1,450 m` inner turquoise basin (`inner_clutter == 0`), 2 coral-sand tombolos, sunken `12°` Ancient grid shelf, 50 perimeter karst stack records, 2 enclosed *hongs*, 10 Semuc-Champey travertine pools & 3 submerged `KKARST` gill-road sumps (`godot/data/ys/`) |
| Ruined Skyscrapers & Extra Hykkousoi GLB Exporter | `settlements/ys/tools/export_ys_ruins_glb.py` | Exports `42` genuine `d = 1` (`YS_CUT` storey-cut, `skyScarHole` collapse-scarred, `hykTideline`-ringed) Ancient skyscraper & half-sunk civic ruin prototypes (incl. `skyH_pharos` with seated `hyk_pharos_crown` at `cutY = 228 m`) to `godot/data/kits/ys-ruins.glb`, plus `--extra-hyk` exporting the `7` `KRAND`-dependent Hykkousoi pieces skipped by `kit_pack.py` to `godot/data/kits/ys-hyk-extra.glb` |
| Deterministic City Baker | `settlements/ys/tools/bake_ys_city.py` | Writes `godot/data/ys/ys-laid.json` (`44` ruined Ancient skyscraper hosts: `38` drowned incl. `4` full-height ruined towers + `6` landward, `0` pristine white; `12` half-sunk un-podded Ancient civic ruins; `11` authentic original Hykkousoi landmarks; `164` Hykkousoi & Foreign Quarter lots incl. `13` drowned coral moles -> `74.5%` drowned host share; `32` multi-datum bone-rib spans & single Amphitriton drawbridge; `12` Ring Sea vessels) |
| 3D Overhanging Karst, Hongs & Travertine | `godot/ys/ys_karst.gd` | True 3D fluted `nwbay-karst` towers with concave `y = 0` bio-erosion notches, `KHykSdf` sea-cave arches & collapsed-cenote *hongs* on flared submerged reef footings, stepped sinter rimstone dams, and bathymetric `hyk_water_lagoon.gdshader` sea |
| Shared Tri-Biome 3D Flora & Reef | `godot/krator/hyk_lagoon_flora.gd` | Reusable `nwbay` + `ringisles` + `k-guilin` 3D multi-order woody skeletons (`bark.gdshader`), cupped sprays / V-ribbed fronds (`foliage.gdshader`), subsea reef corals (`hyk_shell.gdshader`), and all 6 plant growth stages (`seedling..snag`, `26,842` instances) |
| Ruined Skyscraper Forest, SDF Pods, Vernacular & Spans | `godot/ys/ys_town.gd` | `anc_ruin_wall` (`vcol_max_luma = 0.38`, `38 m` climbing barnacle crust), `host_reef_skirt` collars, `809` 3D `barnacle_colony_clump` clusters, `257` organically rooted `KHykSdf` coral/nacre pods seated at true upper `shaft_hw`, `hykkousoi.glb` + `ys-hyk-extra.glb` + `KHykSdf` vernacular lots, Foreign Quarter (`iziz-vernacular`, `highlands-republican`, `voth`, `port`), and `32` walkable bone-rib bridges |
| Original Hykkousoi Landmarks & Fleet | `godot/ys/ys_landmarks.gd` | Instantiates `ys-landmarks.glb`, `hykkousoi.glb`, `ys-hyk-extra.glb` & `skyH_pharos`: Amphitriton (`hyk_amphitriton`), Temple of the Tides (`hyk_temple_tides`), Library of Ys (`hyk_library` + Longsong `books.*`), Grown Lily-Pad Market (`hyk_market_nbhd_1` + `table_coral_canopy`), Temple of the Winds (`hyk_temple_winds` fused onto `stack_winds`), Archon's Citadel & Treasury (`hyk_citadel` + `hyk_treasury`), Pharos + rotating night beam, Great Marine Arena (`hyk_arena`), Main Market (`hyk_market_main`), Pearlmongers' & Navigators' Guilds, bridge-less Wet Cells (`hyk_wet_cells`), and 12 `ringsea.glb` vessels + Naval Wet-Pen boom |
| Tri-Modal Nav, Sim & Scene Host | `godot/ys/ys_sim_layer.gd`, `godot/ys/ys_host.gd`, `godot/ys.gd`, `godot/ys.tscn` | 6-layer `FOOT / BOAT / GILL-SUMP` navigation (`breathers_only` karst sumps), `729` citizens, `0` box NPCs, `0` off-bed sleepers, `0.000000` double-entry ledger, and bathymetric lagoon minimap; wired into `KratorGalleryNav` (`native:ys`) and `home.json` |

## Verification & Showcase Commands

```bash
# 0. Export git-ignored Godot kit GLBs (landmarks, hykkousoi vernacular, extra KRAND hykkousoi pieces, and d=1 YS_CUT ruined skyscrapers)
python3 tools/kit_pack.py --export-glb ys-landmarks hykkousoi --out godot/data/kits
python3 settlements/ys/tools/export_ys_ruins_glb.py --extra-hyk
python3 settlements/ys/tools/export_ys_ruins_glb.py

# 1. Verify deterministic Scale Model 5.1 region, Krabi lagoon bathymetry & city layout
python3 settlements/ys/tools/export_ys_region.py --check
python3 settlements/ys/tools/bake_ys_ground.py --check
python3 settlements/ys/tools/bake_ys_city.py --check

# 2. Headless Godot 4.7.2 physics, geomorphology, ruined-host, original-landmarks, tri-biome flora, tri-modal nav, ledger & drawbridge walk suite (37 checks)
KRATOR_VRAM=none KRATOR_COOK=0 godot --headless --audio-driver Dummy --path godot --script res://tests/ys_lagoon_test.gd

# 3. Render 12 Vulkan Forward+ views & compose the 2 showcase contact sheets
python3 godot/krator/look/compose_ys_showcase.py /tmp/ys_showcase --write-batch
DISPLAY=:99 KRATOR_VRAM=none KRATOR_COOK=0 python3 tools/harness.py lock --lane rtx -- godot --audio-driver Dummy --resolution 960x570 --path godot res://ys.tscn -- --shot-batch=/tmp/ys_showcase/ys_shot_batch.json --no-crowd --hide-ui
python3 godot/krator/look/compose_ys_showcase.py /tmp/ys_showcase
```
