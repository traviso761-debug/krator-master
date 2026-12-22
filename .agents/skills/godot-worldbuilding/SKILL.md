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

This skill distills the hybrid workflow and failure catalog from porting all 75 Krator building kits, universal `core/water` fountains, the 10 vehicle/object collections, the 42-biome / 235-station Godot Biome Testbed, and the Godot-native **Skywatch** settlement (`godot/skywatch/`).

Read [references/pitfalls.md](./references/pitfalls.md) before writing or debugging geometry, roof helpers, UVs, colliders, or sky shaders — every recurring trap and its exact formula is documented there. When sealing JS kits to `.glb`, debugging missing walls/doors/PBR maps, or wiring modular showcases, also read [references/modular-kits-and-sealing.md](./references/modular-kits-and-sealing.md). For Godot Biome Testbed and natural-world passes (`godot/biome_testbed.gd`, `godot/<biome>/`, 5-stage flora, geology/glacier landforms, sky-coupled day/night haze, and terrain seating), read [references/biomes-flora-and-atmosphere.md](./references/biomes-flora-and-atmosphere.md); when deploying biomes onto continuous floating-origin sphere maps (`xanadu_open.gd`), also activate `open-world-deployment`.

## 1. Choosing the Right Architecture

- **Hybrid Settlement Pattern (Recommended for Focused Settlement Work)**:
  - **Godot-native procedural GDScript** (`godot/<settlement>/`): Use for terrain/mesa integration, multi-tier hero landmarks, walkable domes/rotundas, smooth-boolean Elastic Surface-Nets (`KHykSdf` in `godot/krator/khyk_sdf.gd`) coral/shell/Hong landforms, custom `.gdshader` materials (`hyk_shell.gdshader`, `hyk_water_lagoon.gdshader`), and closed-loop mechanical/celestial rigs (`CharacterBody3D` walk-up stations ↔ animated pivots ↔ sky shader uniforms). Edit → headless test → GPU screenshot takes **~10 s**.
  - **Packed Kit `.glb` Instances + Ruined Host Libraries + Longsong PBR Library**: Instantiate `res://data/kits/<culture>.glb` (plus site-specific ruined/adapted `.glb` packs like `ys-ruins.glb` and `ys-landmarks.glb`) + `KratorKitDoors` + `KratorKitLighting` for dense vernacular streets, drowned skyscraper forests, caravanserais, shops, and market stalls, and bind Longsong's PBR texture sets (`books`, `rug`, `wood`, `brick`, `ashlar`, `marble`, `gilt`, `mandala`) for rich interiors. Never hand-build vernacular towns or library shelves out of plain untextured `BoxMesh` blocks.
- **Deploying a Biome into an Open-World Region (the owner, 2026-12-08)**: run each station's **own builder** in the open world wherever possible (call the station's GDScript builder on the region's ground: Opal Valley's cave, strata and sinter in `godot/xanadu/xa_opal_sites.gd`, or shared multi-biome 3D flora/reef modules like `godot/krator/hyk_lagoon_flora.gd`), rather than writing a lighter imitation of it; a stand-in only where the builder cannot run there, with the reason written down. Then audit every station element in the open world (placed, seated on the drawn ground, seen in an inspected GPU shot) and check the border with the neighbouring biome.
- **JS Building-Kit Porting (`tools/kit_pack.py` → `godot/data/kits/`)**:
  - When fixing a kit defect shared by web and Godot (e.g. rotated `vnShedRoof`/`vnGableRoof`, untethered banners, unattached dormers, missing canopy stairs, doorway skirt steps, apse normals), fix the upstream JS source in `kits/<kit>/src/` or `settlements/<name>/src/` and re-export all affected `.glb` libraries.

## 2. Standard Verification Loop

1. **Reproduce Exact Camera First**:
   - Copy the camera coordinates and heading/pitch from the user's inspector telemetry (`Cam: x, y, z`, `heading`, `pitch`) into a `--shot-batch` JSON (`"cam": "<x>,<y>,<z>,<heading>,<pitch>"`, or `"eye": [x,y,z], "at": [x,y,z]` on `esper.gd` subclasses — note `esper.gd` parses `--shot-batch=<path>`, NOT `--batch=`) before and after your fix.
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
   - Copy a test's invocation, flags included, from its header: strongbow's test went 0/1 without `-- --drawn --no-grass` and passed 15/0 with them, so a runner missing a flag looks like a regression. (sweep 2026-12-16, rebuild-triage)
4. **Render Non-Headless Vulkan Forward+ Screenshots & Visually Inspect**:
   ```powershell
   Set-Location <repo-root>
   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --path godot res://kits_inspector.tscn '--' '--shot-batch=<abs_path>.json'
   ```
   - **Mandatory**: Quote `'--'` in PowerShell 5.1 (unquoted `--` is eaten by PowerShell stop-parsing!). On Linux VMs under `tools/harness.py lock --lane rtx`, pass `DISPLAY=:99 KRATOR_VRAM=none KRATOR_COOK=0` directly rather than `xvfb-run -a` (whose child `Xvfb` can inherit open `flock` fds if timed out), split large `llvmpipe` batches into `<= 6`-shot runs, and inspect every output `.png` with `view_file`/`read_file` to verify UV scale, roof alignment, upward sightlines, corner Z-fighting, lighting warmth, rigged NPCs/beasts, and script plaques.
   - Shoot each round as one `--shot-batch` JSON (`{kit, piece, hide_ui, frames, out}` for `kits_inspector`) on the rtx lane and open every PNG; shoot before and after of exactly the pieces you touched, at night for lighting (`native_buildings_shots.gd --night`), with contact sheets. They caught a light leak's second cause (the probe box) and a runtime brazier drawn on builder fires that the headless tests passed. (sweep 2026-12-16, kit-ports, rebuild-triage)
   - Put every fix behind a user-arg off switch (`--no-water-bake`, `--no-rapids`, `--no-clear-water`, `--no-rock-collision`, `--no-indoor-split`...), so the "before" shot comes from the same build as the "after". (sweep 2026-12-16, water-rollout, rebuild-triage)
   - **A look bug gets three runs from one spot, one build**: before, before with `--no-<layer>` (it pins which layer is at fault), and after. Take the owner's spot from the HUD's `Scene` row (the shot job's `eye` frame), not `Cam` (local, after the floating-origin rebase) nor `sphere`; the `Cam` values put the dusk-mist shot in the wrong valley. Read the region's own multipliers (`xa_look.gd`) before trusting numbers from a layer's `keys()`. (sweep 2026-12-17, dusk-mist)
   - **A change with several parts gets an A/B flag for each part that moves the image**, shot at the same commit (`--mist-lake-floor` showed the floor alone made the dawn change: a mean diff of 0.12 against 6.9). Probe a sampled value headlessly (a `--script` that loads the scene, waits 60 frames and prints the samples) before reshooting. (sweep 2026-12-17, dusk-mist-open)
   - **Ratcheted lints to run beside the kit checks** (no lane): `check_streets.py` (laid towns), `check_sightlines.py` (stands, from `kits/sightlines.json`), `check_coplanar.py`, `check_pivots.py`, `check_piece_budgets.py`, `glb_readback.py`. A scene that places its own seats checks them with `S.seats_see(tris, clear, seats, stage, stage_r)` before calling the stands done. (sweep 2026-12-17, street-check, build-quality job A)

5. **In a cloud container (no Windows, no GPU)**: download `Godot_v4.7.2-stable_linux.x86_64.zip` from the `godotengine/godot-builds` GitHub releases to `/tmp`, run `godot --headless --path godot --import` once (several minutes), then the same `--headless -s res://tests/...` gates. Shots: `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a /tmp/godot --rendering-driver vulkan --path godot ...` (Forward+ on lavapipe, 5-10 min a region station) or `--rendering-driver opengl3`. `git lfs pull --include` the library sets first or materials fall back; the region host's flag is `--shot_batch` (underscore). Say the shots are software-rendered; GPU checks stay on the owner's machine (`HANDOFF-PROJECT-LESSONS-2026-12-15.md` section 1).

## 3. Reference Checklist Before Calling Work Done

- [ ] **Roofs**: `vnShedRoof`/`vnGableRoof` pass `(eave_len, slope_span)` *before* `ry` (never pre-swapped `(D, L)` with `±PI/2`), and slope high-back/low-front matches wall/post heights ([pitfalls.md §1](./references/pitfalls.md)).
- [ ] **Curved, Battered & Stepped Seams**: Circular decks and stair landings share snapped `N`-gon vertices; conical/battered walls tilt windows by exact batter angle; side walls trimmed by `d - 2*wt`; upper collars use hollow `_add_annulus_ring` ([pitfalls.md §2–4, §13](./references/pitfalls.md)).
- [ ] **Interiors & Signage**: `1:1` world-metre triplanar masonry (`~1.92 m` brick), Longsong `books.*` & articulated furniture, object-UV swinging doors, and canonical `lore/tongues-of-krator.html` plaques (`0` English `Label3D`s) ([pitfalls.md §5–7](./references/pitfalls.md)).
- [ ] **Tectonics, Sightlines, Organic SDF & Sky**: Broad natural bedrock mesas & flared seabed SDF footings (no overhanging "cake-stand" slabs or pinched-bottom SDF "floating eggs"), pods seated at true upper `shaft_hw` (not podium `cap_hw`), `use_cavity_uv = 0.0` & `vcol_max_luma` on `.glb` ruin shaders, gravity-fed springs + `core/water` fountains, tall dome tambours, and windup-free 32-bit quintic sky shaders ([pitfalls.md §8–12, §37](./references/pitfalls.md)).
- [ ] **Gallery Wiring, Tests, Perf & Sims**: New native `.tscn` scenes registered in `gallery_nav.gd` (`CURATED` + `SKIP_DIRS`), `gallery.gd`, and `data/home/home.json` + `thumbs/`; binary `.bin`/`.f32` grids in `.gitattributes` LFS; Run `--headless --path godot --import` once in fresh checkouts; quit `SceneTree` tests from `_process` under a process timeout; query nav paths only at `map_get_iteration_id >= 2` and place `NavigationLink3D` interior ends on raised room `floor_y` (within `1 m` of room navmesh, never exterior plinth base); verify gitignored `godot/data/kits/*.glb` + `.glb.json` and `characters/pieces/` are present/linked (`"the .exe"` = Godot `Krator.exe` with UI-reachable controls); headless GUI tests set `content_scale_size` and `push_input`; per-part script ms, not fps, judge a perf change; restore `spike-report.json` & `south_integration_sim.json` before commit; figures are posed once per frame; sim clocks, cart timers and vehicle spacing follow ([pitfalls.md §22–29, §35–37](./references/pitfalls.md)).
- [ ] **Town Lamps & Streets**: street lamps light the town through one lamp map in every shader it is drawn with (`KLampGlow`, `lampglow.gdshaderinc`), lanterns dark by day, the night from the sky's hour (never `global_shader_parameter_get` at run time), and the town's dead ends and buildings on roads ratcheted by `tools/check_streets.py` (`KStreetAudit`) ([pitfalls.md §50](./references/pitfalls.md)).
- [ ] **Biomes, 5-Stage Flora, Water/Lava & Zero-Glow Night Sky**: `volumetric_fog_emission_energy == 0.0` at all hours with navigable Giant full-moon night floor (and enclosed cavern vaults on `y < -20 m` stations); matte `roughness >= 0.78` (`clearcoat_enabled = false`) on ground/flora/fauna hides (`0` plastic sheen); `OrganicLoft` continuous spline bodies, chamfer-bevelled rocks & soft radial particle puffs (`0` disconnected lobes/cilia or blocky particle quads); all 5 growth stages built from curved single-cell (`uv_span < 0.40`) cards with `edge_fade_k = 0.0` on horizontal palm/bough crowns, grafted sub-twigs, `UV2.x`-pinned wind sway, and `excl_bins` spatial keep-out (`0` shrubs inside cypress skirts); analytic envelope clamping (`hull_clip_verts == 0`), 5-state decay variety & world-space splotchy weathering on wrecks/ruins; hydrated cultural `.glb` kits (`KitPbrHydrator`), 3-state crepuscular/seasonal A/B tests, and 4-layer water/dry-basin audits; `0` floating pods/cones, `0` umbrella sticks poking past leaf tiers, tapered `card.reed` blades, seabed-grounded mangrove roots, atomic cross-biome HTML flora suppression; cliff-brink rivers clipped; C2-quintic noise normals + `mod(p, 4096.0)`; `billboard_keep_scale = true` shaded steam; `KratorCook` LFS pointer guard; paired A/B sky/eclipse/geyser shader verification; active Planckian lava vs strict `0`-bioluminescence lore ([biomes-flora-and-atmosphere.md](./references/biomes-flora-and-atmosphere.md)).
- [ ] **Sim Parity**: a town's sim passes its own copy of the Skywatch-rules audit (`tests/esper_sim_audit_test.gd`): goods in drawn containers with recorded holdings, a carrier for every move, KMoney accounts, the governor, spoilage and a trade screen (the `sim-integration` skill).
- An effect wired behind KFxSwitch is shot with it on and with `--fx-off=<name>`, and the two shots differ
  (references/pitfalls.md §48).
