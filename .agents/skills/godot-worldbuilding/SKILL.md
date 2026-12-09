---
name: godot-worldbuilding
description: >-
  Workflow, architecture patterns, and bug-prevention runbook for building Godot-native
  Krator settlements, Biome Testbed & natural-world biome punch-ups (godot/biome_testbed.*,
  godot/<biome>/), porting and fixing Three.js building kits/vehicles to Godot 4.7.2,
  authoring Longsong-grade PBR interiors, canonical Krator script signage, real-time
  fountains, sky-coupled zero-night-glow atmosphere, and telescopic sky/planet shaders.
  Activate whenever working on godot/ scenes, godot/biome_testbed.*, godot/skywatch/,
  godot/kits_inspector.*, tools/kit_pack.py, or fixing roof rotations, Z-fighting, gaps,
  walker collisions, floating flora/boulders, day/night fog haze, interiors, or sky shaders in Godot.
---

# Godot 4.7.2 Worldbuilding & Kit Porting

This skill distills the hybrid workflow and failure catalog from porting all 75 Krator building kits, universal `core/water` fountains, the 10 vehicle/object collections, the 25-biome Godot Biome Testbed, and the Godot-native **Skywatch** settlement (`godot/skywatch/`).

Read [references/pitfalls.md](./references/pitfalls.md) before writing or debugging geometry, roof helpers, UVs, colliders, or sky shaders — every recurring trap and its exact formula is documented there. When sealing JS kits to `.glb`, debugging missing walls/doors/PBR maps, or wiring modular showcases, also read [references/modular-kits-and-sealing.md](./references/modular-kits-and-sealing.md). For Godot Biome Testbed and natural-world passes (`godot/biome_testbed.gd`, `godot/<biome>/`, 5-stage flora, geology/glacier landforms, sky-coupled day/night haze, and terrain seating), read [references/biomes-flora-and-atmosphere.md](./references/biomes-flora-and-atmosphere.md); when deploying biomes onto continuous floating-origin sphere maps (`xanadu_open.gd`), also activate `open-world-deployment`.

## 1. Choosing the Right Architecture

- **Hybrid Settlement Pattern (Recommended for Focused Settlement Work)**:
  - **Godot-native procedural GDScript** (`godot/<settlement>/`): Use for terrain/mesa integration, multi-tier hero landmarks, walkable domes/rotundas, custom `.gdshader` materials, and closed-loop mechanical/celestial rigs (`CharacterBody3D` walk-up stations ↔ animated pivots ↔ sky shader uniforms). Edit → headless test → GPU screenshot takes **~10 s**.
  - **Packed Kit `.glb` Instances + Longsong PBR Library**: Instantiate `res://data/kits/<culture>.glb` + `KratorKitDoors` + `KratorKitLighting` for dense vernacular streets, caravanserais, shops, and market stalls, and bind Longsong's PBR texture sets (`books`, `rug`, `wood`, `brick`, `ashlar`, `marble`, `gilt`, `mandala`) for rich interiors. Never hand-build vernacular towns or library shelves out of plain untextured `BoxMesh` blocks.
- **JS Building-Kit Porting (`tools/kit_pack.py` → `godot/data/kits/`)**:
  - When fixing a kit defect shared by web and Godot (e.g. rotated `vnShedRoof`/`vnGableRoof`, untethered banners, unattached dormers, missing canopy stairs, doorway skirt steps, apse normals), fix the upstream JS source in `kits/<kit>/src/` or `settlements/<name>/src/` and re-export all affected `.glb` libraries.

## 2. Standard Verification Loop

1. **Reproduce Exact Camera First**:
   - Copy the camera coordinates and heading/pitch from the user's inspector telemetry (`Cam: x, y, z`, `heading`, `pitch`) into a `--shot-batch` JSON (`"cam": "<x>,<y>,<z>,<heading>,<pitch>"`) before and after your fix.
2. **Re-Export Affected Kits & Run Fast `3 s` Compile Gate**:
   ```powershell
   Set-Location <repo-root>
   python tools/kit_pack.py --export-glb <kit1> <kit2> --out godot/data/kits
   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --check-only -s res://<script>.gd
   ```
   - Ensure sealers match upstream helper arities (`vnStall(x, z, ry, c)`, `vnSign`, guarded `MATLIB` declarations), dump JSON with `allow_nan=False`, and keep `.godot/global_script_class_cache.cfg` strictly alphabetical by `"class"`.
3. **Run Headless Physics, Sim, Sightline & Lighting Gate**:
   ```powershell
   Set-Location <repo-root>
   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/<scene>_test.gd
   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/kits/kits_lighting_test.gd
   ```
   - Every native settlement test should drive a real `CharacterBody3D` (`move_and_slide()`) across thresholds, stairs, circular landings (`90` vertical seam raycasts → `0` misses), interior vaults (upward raycast → open), and into walls/pilasters (proving solid stops), plus verify `box_npcs_vis == 0`, `off_bed_sleepers == 0`, `min_veh_sep >= 4.8 m`, `bldg_clips == 0`, and `ledger_res == 0.00000` when simulated.
4. **Render Non-Headless Vulkan Forward+ Screenshots & Visually Inspect**:
   ```powershell
   Set-Location <repo-root>
   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --path godot res://kits_inspector.tscn '--' '--shot-batch=<abs_path>.json'
   ```
   - **Mandatory**: Quote `'--'` in PowerShell 5.1 (unquoted `--` is eaten by PowerShell stop-parsing!), and inspect every output `.png` with `read_file` to verify UV scale, roof alignment, upward sightlines, corner Z-fighting, lighting warmth, rigged NPCs/beasts, and script plaques.

## 3. Reference Checklist Before Calling Work Done

- [ ] **Roofs**: `vnShedRoof`/`vnGableRoof` pass `(eave_len, slope_span)` *before* `ry` (never pre-swapped `(D, L)` with `±PI/2`), and slope high-back/low-front matches wall/post heights ([pitfalls.md §1](./references/pitfalls.md)).
- [ ] **Curved, Battered & Stepped Seams**: Circular decks and stair landings share snapped `N`-gon vertices; conical/battered walls tilt windows by exact batter angle; side walls trimmed by `d - 2*wt`; upper collars use hollow `_add_annulus_ring` ([pitfalls.md §2–4, §13](./references/pitfalls.md)).
- [ ] **Interiors & Signage**: `1:1` world-metre triplanar masonry (`~1.92 m` brick), Longsong `books.*` & articulated furniture, object-UV swinging doors, and canonical `lore/tongues-of-krator.html` plaques (`0` English `Label3D`s) ([pitfalls.md §5–7](./references/pitfalls.md)).
- [ ] **Tectonics, Sightlines & Sky**: Broad natural bedrock mesas instead of overhanging "cake-stand" slabs, gravity-fed springs + `core/water` fountains, tall dome tambours visible from steep ground angles, and windup-free 32-bit quintic sky shaders ([pitfalls.md §8–12](./references/pitfalls.md)).
- [ ] **Tests, Perf & Sims**: Headless GUI tests set `content_scale_size` and `push_input`; character pieces and kit packs are linked in (or figure tests only skip); per-part script ms, not fps, judge a perf change; figures are posed once per frame; sim clocks, cart timers and vehicle spacing follow [pitfalls.md §22–27](./references/pitfalls.md).
- [ ] **Biomes, 5-Stage Flora & Zero-Glow Night Sky**: `volumetric_fog_emission_energy == 0.0` at all hours; all 5 growth stages (`seedling`..`veteran`) built from curved alpha-scissored leaf-spray cards (`0` spherical bubble crowns, `0` detached streamers); 8-point perimeter slope plinths & dry-shore checks (`terrain_h > water_h + 0.6 m`); 3-tier Near/Mid/Far rock/glacier LOD ([biomes-flora-and-atmosphere.md](./references/biomes-flora-and-atmosphere.md)).
