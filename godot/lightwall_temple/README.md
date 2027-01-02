# Lightwall Half-Underground Glaziers' Temple & Meeting Hall

A walkable, rock-cut and Potala-terraced Godot 4.7.2 landmark implementing the **Glaziers' Guild Temple, Shadow-Vote Assembly Hall, Oidong Monks' Register of the Veins, Moonglass Glassworks, and Potch Vein Adit** embedded into the cliff face of Lightwall (`docs/xanadu-landmark-plans/plan_lightwall_glazier_temple.md`).

- **Entry Scene:** `godot/lightwall_glazier_temple.tscn` (`godot/lightwall_glazier_temple.gd`)
- **Footprint:** `X[-36, +34]` (`70 m`), `Z[-48, +32]` (`80 m`), `Y[-10.2, +20.4]` (4 vertical tiers from Stair-Foot Plaza to Cliff Brow)
- **Scale:** 8 zones, 27 rooms, 36 spatial links, `3,459 m²` flood-verified walkable area (`13,835` cells), 66 scheduled citizens (38 Glaziers at `0.94×` scale, 28 Oidong Monks & Xanadui visitors at `1.00×`), 19 interactive physical-verb gadgets, 3 cross-zone mechanical/optical links, `26 / 32` total lamps, zero English text in 3D (English appears only inside `[E]` Book / inscription modals).

---

## Zones & Architecture

| # | Zone ID | File | Highlights |
|---|---|---|---|
| I | `stair_foot_treaty` | `lw_z_stair_foot_treaty.gd` | Stepped Potala switchback stair cascade (`Y = -10.2 → 0.0 m`), Fifth Assay Balance, obsidian-hooded Treaty Stele, bazaar stalls, inlaid plaza medallion |
| II | `wheel_walk_terrace` | `lw_z_wheel_walk_terrace.gd` | Band 1 Click-Wheel Walk (`3` triple-drum prayer-wheel shrines), Band 2 Heliograph Lookout pavilion (`Y = +10.2 m`) with coffered floral-carved canopy & twin mirrors, alpine peaks & ringed planet sky |
| III | `glaziers_tea_hall` | `lw_z_glaziers_tea_hall.gd` | Guild hearth & copper-hooded samovar, slurry drain grate, Steward sash display, low tea tables, archival sightline into Register Hall |
| IV | `count_wall_temple` | `lw_z_count_wall_temple.gd` | `4.15×` compress-release double-height vault (`10.8 m`), pilaster-aligned primary nave girders (`x = ±4.5 m`), gilded Tibetan roof-lantern skylight, indigo-ruled `count_wall_screen`, 9 bronze-hooded wax count-lamps for the Shadow Vote, Timetable Shrine & Book Lectern, Upper Visitor Balcony |
| V | `register_monks` | `lw_z_register_monks.gd` | Oidong History Monks' Register of the Veins (`+0.40 m` floor step), wall-to-wall Order-Blue KScript enamel plaques, loaded archival bookcases, flawed fire-opal moonglass specimen stand, Edge-Runner Opal-Spoil Pigment Mill vault with overhead crown gear & coffered timber beams |
| VI | `moonglass_glassworks` | `lw_z_moonglass_glassworks.gd` | Heavy brick-pier glassworks hall, incandescent glory-hole furnace, wet slurry gang-saw, lapidary bench & opal goggles pegboard, Silvering Hall with overhead light-tube collimator & 45° tilting mirror beaming straight into the West adit |
| VII | `potch_vein_gallery` | `lw_z_potch_vein_gallery.gd` | Rock-cut emerald/amber basalt-lintel mine gallery, steel ore rails & opal-laden ore cart, Five-Lamp Code rack (switching gallery signal lighting), iridescent potch vein seams |
| VIII | `dark_adit_face` | `lw_z_dark_adit_face.gd` | Deepest mine heading (`10.4 m` cliff overburden), hooded tripod white-beam lantern revealing three recessed volcanic fire-opal vug pockets in dark basalt rockfall, rail buffer-stop, mechanical semaphore & survey box |

### Core Modules
- `lw_plan.gd` — Pure-data `KPlan` (8 zones, 27 rooms, 36 links, 29 prompt markers, seat definitions).
- `lw_mats.gd` — 94 procedural triplanar/PBR materials (`lw.*`), custom wet-puddle & volumetric beam shaders.
- `lw_kit.gd`, `lw_parts.gd`, `lw_zone.gd` — Masonry/timber kit, bespoke mechanical rigs, and `KScript` non-English enamel plaques.
- `lw_sim_plan.gd`, `lw_sim_layer.gd`, `lw_sim_bodies.gd`, `lw_folk.gd` — 66-citizen weekly schedule (Firaide timetable liturgy, Saarde Shadow-Vote assembly with 38 voters + 6 balcony watchers, Sande samovar tea, Tyusde Fifth assay, Vensde Register audit), `KMover`, `KTownWalk`, `KMoney` double-entry books, `KQuestFlags` role/origin gating, MPFB2 `KratorSimCrowd` bindings with sculpted Glazier/Xanadu fallback when `godot/data/characters/pieces/` is absent.
- `lw_touch.gd`, `lw_words.gd`, `lw_wares.gd`, `lw_audio.gd`, `things.json` — Interactive highlights (`Alt`), `[E]` readable books/plaques, trade wares, procedural acoustic cues, and canonical catalog manifest.

---

## Verification & Tests

Run all 5 headless verification gates from the repository root:

```bash
# 1. Plan clearances, rock overburden, stair ergonomics, lamp cap (<=26/32), zero English in 3D
python3 godot/lightwall_temple/tools/audit_plan.py

# 2. Spatial plan topology (8 zones, 27 rooms, 36 links, 0 faults)
godot --headless --path godot --script res://tests/lightwall_temple_plan_test.gd

# 3. Simulation, MPFB2 outfits/clips, 0.94x Glaziers, KMover, KMoney, KQuestFlags
godot --headless --path godot --script res://tests/lightwall_temple_sim_test.gd

# 4. Walkability flood (0 leaks, 27/27 rooms, 29/29 prompts), LookAudit (holes/backs/insides=0), gadgets
godot --headless --path godot --script res://tests/lightwall_temple_walk_test.gd

# 5. Coplanar / Z-fighting triangle audit across all 8 zones (0 pairs >= 0.50 m²)
godot --headless --path godot --script res://lightwall_temple/tools/dump_tris.gd -- --out=/tmp/lw_tris
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/lw_tris
```

### Interactive Launch & Controls
```bash
godot --path godot res://lightwall_glazier_temple.tscn
```
- **WASD / Mouse:** Walk & look (`Shift` sprint, `F` fly toggle)
- **E:** Interact with stations, gadgets, switches, and `[E]` Books / plaques
- **Alt (hold):** Interactive silhouette highlight pass (use / read / speak / container / take)
- **CLI Flags:** `--no-gi`, `--shot-batch=<json>` (supports custom time-of-day, Shadow-Vote / beam / hooded-white states, Alt highlight, and N–S / E–W architectural section cuts)
