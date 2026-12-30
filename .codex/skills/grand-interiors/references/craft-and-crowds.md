# 3D Architectural Craft, Section Poché, Real Crowds & Clean Verification

Hard-won modeling, staging, and verification rules distilled from bringing multi-zone Godot 4.7.2 landmarks (Qiblai Oil Concession & Yuni Trade Mission, Brotherhood of the Two Horns HQ, Rare Devisers' Quarter) to the Sanctum / Black Monastery architectural bar.

Read this alongside [building-a-zone.md](building-a-zone.md) before authoring zone geometry, section cuts, or real-crowd integration.

---

## 1. 3D Modeling, Geometry Seams & Load Paths

| Defect Seen | Root Cause | Fix / Invariant |
|---|---|---|
| Checkerboard Z-fighting strip across every doorway threshold | `Kit.wall` started below floor level (`y0 < 0`, e.g. `-0.4` exterior skirt) while its doorway opening used `"y": 0.0`, laying a threshold sill directly on the floor plane | Set doorway opening `"y": -0.02` (increasing `h` by `+0.02`) or `"nosill": true` and run one room's floor cleanly through the reveal. Gate on `coplanar.py --min=0.50` = **0 pairs** |
| Diagonal cyan/tile Z-fighting across closed or ajar double doors | Wall opening used `"orders": 2` while door leaves sat inside the second recessed order (`od * 2`) | Use `"orders": 1` on recessed door bays and place door leaves at least `od + 0.06 m` behind the outer reveal face |
| Blocky "LEGO / Minecraft" stair-stepped arch cutouts | Low segment count or default stepped head on arched wall openings | Always author curved arches with `"head": "point", "n": 36` (or `40`), `"even": true`, real stone orders, and multi-pane wood/metal tracery (`>= 4 x 3` panes; **never** a single 2x2 `+` cross) |
| Diagonal white/grey split plane cutting across a glass vivarium or display vitrine | Transparent glass enclosure drawn as one single `k.bx("glass", ...)` triggers Forward+ self-sorting across overlapping alpha faces | Build every glass case from **4 separate thin vertical side panes** framed by opaque wood/metal corner stiles and cap/base rims — never one closed transparent box |
| Heavy hanging gong, chandelier, or wall relief map looks "floating" | Suspension cords/rods too thin or dark (`r <= 0.02 m` dark wood/iron) against ceiling shadow, or rods terminating into blank plaster | Use bold, high-contrast metal suspension rods/chains (`r >= 0.032 m` brass/gilt/iron) with visible mounting shackles/rings at both ends, and bolt hanging wall frames into a continuous horizontal wall picture-rail beam |
| Vault arch ribs, catwalk landings, or balusters float or pierce ceilings | Ribs end in mid-air or on smooth walls; balusters sit above parapet coping; intermediate stair landings lack underside structure; stairwell lamps intersect beams | Seat every vault rib onto battered masonry piers + stepped plinths + impost capitals directly underneath the springing; embed balusters `>= 0.05 m` into solid coped parapets; support every intermediate landing on stone/iron piers; keep pendant lamps clear of stairwell headers |
| Industrial/mechanical hero (flywheel, engine, boiler) clips solid plinth or ceiling | Circular/rotating assembly placed over a solid floor slab or beneath a flat low ceiling | Carve a recessed iron-lined machine pit for large flywheels/gears and bolt frames onto stepped bedplates; never cap vaulted halls, boiler rooms, or strongrooms with flat horizontal brick/cinderblock planes (use vaulted ribs, coffered beams, or riveted iron jack-arch girders) |
| Gaping dark/sky cavity at upper-storey setbacks (exterior & section) | Upper nave wall steps inward above a lower aisle/mezzanine without closing the transition corner | Explicitly enclose every setback corner with solid masonry + a roof cap (`celadon`/stone coping) and dress story transitions with a deliberate masonry/tile stringcourse |
| Open courtyards or balconies look stranded in an empty sky void, or distant peaks look like glossy plastic cones | No surrounding district silhouette beyond the precinct walls; distant mountains built as single smooth `lathe` cones with low-roughness stone/quartz | Frame every open horizon with layered neighborhood silhouettes (brick/plaster walls, pilasters, cornices, `20`-segment domes) and build distant mountains from matte (`roughness >= 0.88`) multi-spurred 5–6-sided crags with flanking shoulder ridges |
| Open-eave cloister or awning leaks a wedge of sky at the corner | Shade awning mounted lower than the colonnade roof slab with no solid architrave fascia bridging the height gap | Span a solid carved architrave/frieze beam down to meet the awning flush, and keep the roof cap `2 cm` above the downward ceiling plane so they seal visually without becoming coplanar |

---

## 2. Solid Section-Cut Poché (`PROJECTION_FRUSTUM`)

Orthographic-style long/cross section cuts (`cam.near = off`, `PROJECTION_FRUSTUM`) slice through walls, terrain, and water. Single-sided boxes that straddle the cut plane lose their front face and render as hollow cavities or stray floating wire lines.

1. **Split every terrain stratum, cliff bluff, and water volume across the cut plane**: lay two separate boxes on each side of the cut (`<= cut - 0.04` and `>= cut + 0.04`) with bottom Y staggered by `>= 0.02 m` between overlapping strata (`0.0 m²` coplanar). The box just behind `cam.near` then renders a solid, opaque cross-section face.
2. **Cap sliced masonry walls with solid section-poché cores**: for tall parapets, pishtaqs, and perimeter walls sliced by the cut plane, place a dark stone core (`~0.40 m` thick) strictly inside the wall cavity behind `cam.near` (leaving doorway/window voids open).
3. **Never float basements or leave water as a 2D wire line**: enclose subterranean vaults/crypts completely inside stratified volcanic/earth bedrock poché extending past both viewport edges, and give lakes/canals a **solid filled water volume** from surface down to the lakebed (split across the cut plane) rather than a lone 2D `k.flat` sheet.

---

## 3. Real MakeHuman MPFB2 Crowds (`KratorSimCrowd`) & Seated Staging

1. **Post-override runtime tier contract (`KCharNativeKits.merge_peoples_map`)**:
   - When a `people` id (`xanadu`, `xanadu_expats`, `catch_twins_caravaneers`, `historians`, etc.) exists in `godot/data/characters/godot_native_peoples.json`, `KCharNativeKits.merge_peoples_map()` **overwrites the entire `peoples.json` entry for that id at runtime**.
   - Every `(people, tier)` role assignment **and** every `ELSE` fallback tier in `*_sim_bodies.gd` MUST exist in the **post-override merged map** for both male and female bodies, and every pose clip name MUST exist in `clips.json`. Assert 100% citizen outfit + pose coverage headlessly in `<site>_sim_test.gd`.
2. **Dual-mode workstation / cloud-VM wiring**:
   - `godot/data/characters/pieces/` is gitignored and absent in cloud containers. Always wire `KratorSimCrowd` cleanly (`bind_crowd()`, `sync_crowd()`, `in_pool()`, `crowd_actor()`) with graceful fallback puppets (`root.visible = on and not pool.has(id)`) so real MPFB2 citizens activate automatically whenever `pieces/` is present on disk.
   - **Inherited members on `xa_scene_base.gd`**: `var crowd` and `var enable_crowd` are ALREADY declared on `xa_scene_base.gd`. **Never redeclare them** in a scene subclass — simply assign `enable_crowd = true` inside `_ready()` before parsing `--no-crowd`.
3. **Eliminating seated backrest & table clipping**:
   - `folk.draw(dt, ...)` lerps `sit_k` smoothly (`dt * 8.0`). Passing `dt = 0.05` after `jump_to(day, hour)` inside `_on_batch_hook` freezes seated NPCs at `sit_k = 0.40` (half-standing straight through chair backs!). Always call `folk.call("draw", 2.0, ...)` after `jump_to()` in batch hooks so seated poses snap immediately to `1.0`.
   - Seat actors `10–14 cm` forward of the chair center toward the table (with seated torso offset `>= 0.10 m`), hide backpacks and bulky hand props while `sit_k >= 0.35`, and carve real under-table knee space rather than solid plinth blocks under seated tables.

---

## 4. Zero-Coplanar Pre-Render Gate, Clean Batch Chrome & Critic Discipline

- **Coplanar gate BEFORE rendering**: Dump triangles into `/tmp/<dir>` (never inside `godot/`) and run `/usr/bin/python3 godot/sanctum/tools/coplanar.py /tmp/<dir> --min=0.50`. Require **0 coplanar pairs across all zones** before spending software-render time.
- **Zero UI chrome on gallery/critic shots**: When `job.get("hide_ui", true)` is set in `_on_batch_hook`, explicitly hide **all three**: `ui.visible = false`, `(ui.get("show_pill") as Control).visible = false` (kills the lingering `UI (H)` corner pill), and any custom clock/toast `CanvasLayer`s.
- **Highlight batch key & CLI flag**: In `--shot-batch=<path>` JSON (note `=` is required by `xa_scene_base.gd`), use `"hold": "all"` for `[Alt]` highlights and `"hold": "loot"` for `[Ctrl]` loot highlights. Passing `"hold": "alt"` throws `Invalid access to key 'alt'` in `khighlight.gd`.
- **Sequential micro-batches & blind-critic gate**: On software Vulkan (`llvmpipe`, `--no-gi`, `960x540`), run one render at a time in micro-batches (`<= 6–9` shots per process) so CPU cores are never starved, inspect every updated PNG yourself first, and require a **fresh blind critic PASS (0 P0 blockers)** before updating galleries or committing. Always disclose software rendering (`--no-gi`), unmeasured dedicated GPU/VoxelGI bake timings, and whether `godot/data/characters/pieces/` was present.
