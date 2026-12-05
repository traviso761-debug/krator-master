---
name: krator-props-and-furniture
description: >-
  Design standards, coordinate contracts, modular cultural-socket architecture, and Waves A-D
  runtime-integration runbook for Krator catalog furniture (kits/catalog/), interior pick-pools
  (kits/interiors/), pan-cultural trade cargo & bulk containers (godot/data/props/trade/),
  animated multi-node hero stations (godot/krator/hero_station_rig.gd), rigged fauna tack, and
  trailside setpieces. Activate whenever scoping, modeling, upgrading, or wiring furniture,
  trade goods, containers, workshop stations, or world props in JS or Godot.
---

# Krator Props, Masterwork Furniture & Runtime Integration

This skill captures the quality bar, coordinate laws, modular packaging pattern, and end-to-end runtime wiring workflow established across the Skywatch, Xanadu/Oidong, Frontier/Ardent/Jimjam, and Rift/Dalab/Fellgangs/Kimr prop & furniture expansions.

Read [references/pitfalls-and-wiring.md](./references/pitfalls-and-wiring.md) before authoring catalog `FURN` pieces, `.glb` cargo/stations, or interior sets.

## 1. Masterwork Catalog Furniture Bar (`kits/catalog/krator-master-furniture-<culture>.js`)
- **No `F.box` Slab Soup**: Every common and court `FURN({...})` piece must match the Wave 1/3 sculpted silhouette bar:
  - **Turned & Curved Primitives**: Use `F.lathe` for spindle legs, vessels, alembics, fluted drums, and lotus pedestals; use `F.tube` for cabriole legs, curved dugout ribs, bentwood frames, and double-reflexed bows.
  - **Architectural Joinery & In-World Script Policy**: Include mortised stretchers, stepped moldings, *dougong*/*jali*/carved brackets, hardware bosses, and `128 px/m` `F.decal` panels using canonical scripts from `lore/tongues-of-krator.html` (`0` English on everyday items; pre-Cataclysm English allowed *only* on salvaged Ancient chassis/radio/Procrastinator/Vault plates paired with local calibration labels).
  - **Strict `SPEC.md` Frame**: Origin `(0,0,0)` at footprint center on the anchor plane (`+Z` front, `-Z` back); `wall` pieces sit flush to `z = -d/2` with zero geometry behind; `ceiling` pieces reach `y = h`; `surface` pieces rest at `y = 0`.
  - **Cultural Material Laws**: Enforce culture-wide material taboos everywhere (e.g. **Kimr** = `0.00` metalness — bone, mammoth ivory, *Doedicurus* carapace, obsidian, hide only; **Lizardmen & Zeijani** = zero ferrous iron/steel, zero woven plant cloth on Lizardmen).

## 2. Pan-Cultural Modular Trade Cargo & Socketed Emblems (`godot/data/props/trade/`)
Never build bespoke duplicate sacks, barrels, or crates per settlement. Separate **generic physical containers** from **swappable cultural identity**:
1. **Clean Pan-Cultural Base Props & Bulk Containers**:
   - Scale `1.0 = 1.00 m`, `+Y` up, `+Z` front clasp/label face, **origin `(0, 0, 0)` centered in XZ on the exact bottom resting plane (`min_y = 0.00000 m`)** — never palm-centered like character hand props (`pieces/props/`).
   - **Cart-Bed 2-Column Grid Footprint**: Keep cargo units within `0.32–0.62 m (L/W) × 0.22–0.52 m (H)` (`250–900` tris) so 2–6 units pack onto `0.46 × 0.52 m` cart/wagon/barge slots and barter cairns without rail clipping.
   - Author clean neutral burlap, cedar, coopered staves, raw fleece, or stoneware with empty child `Node3D`s: `Socket_Emblem` (`+Z` front face), `Socket_Seal` (top lid/neck tie), and `Socket_Flourish` (corner/handle).
   - **Real storage, real amounts** (owner, 2026-12-04; `godot/krator/CARGO.md`): every good is kilograms with a packed density (`kg_m3`, and `unit_kg` if counted in units, in `CANONICAL_TRADE_GOOD_MAP`), and every prop that holds it says what it holds (`holds_m3`/`holds_kg` in `cargo_amounts.json`, a stack's `piece_kg`, or a container spec): a prop that says nothing holds 0 kg and `instantiate_cargo` errors. No box of infinite holding: a store, bay, cart or hold carries only what its drawn containers and bed take (`cargo_bed_kg`); more is an overflow the sim must not make. Draw an amount through `KratorItemCatalog.instantiate_cargo(good, kg, culture, {bed, height, count})` / `sync_cargo`, never `instantiate_item_prop(id, <1.0)`: a prop is never scaled to mean less. Give each new prop a mode: **parcels** (default; whole kegs, sacks, crates, each with its measured inside), **stack** (pieces by mass: ingots, sheets, planks, bricks; author a `Stack` with base, piece, slots in fill order, the solid's density, extras on the full prop only) or **storage** (loose bulk: a `Storage` bin + heap with its room and strength). Build stacks and stores at natural size (no envelope stretch) and at the good's real size (a 0.6 m plank is a miniature); the builder writes the parts and merges `cargo_amounts.json` (`godot/tools/build_trade_goods_wave.py`).
2. **Swappable Cultural Packaging Library (`cultural_packaging_kit.glb`)**:
   - Export lightweight (`40–180` tri) per-culture `Emblem_<culture>`, `Seal_<culture>`, and `Flourish_<culture>` root nodes (wax/clay seals, carved bone tallies, lotus stencils, bronze tags) attached dynamically at spawn time by `KratorItemCatalog.instantiate_good(good_key, culture_id)` based on convoy origin or settlement polity.

## 3. Animated Multi-Node Hero Stations (`godot/data/<region>/*.glb`)
- Measure the target room/courtyard envelope (`1.0 = 1.00 m`, ceiling vaults, doorway clearances, operator walk-up spot) *before* modeling (e.g., `rajas_eye_telescope.glb`, water trip-hammers, qanat windlasses, woodblock presses).
- Author separate articulated child nodes driven by embedded `AnimationPlayer` clips (`idle_loop`, `work_cycle`, `interact_burst`) + operator anchor markers so `KratorHeroStationRig` binds live NPC crews and `[E]` player interactions (`trigger_interaction`).
- **Zero Dynamic Self-Clipping**: Keep vertical platens (`Pivot_PlatenBlock` -> `platen_drop_y`) as decoupled siblings of bounded front-arc levers (`Pivot_CapstanBar` / `Pivot_PullBar` -> `press_bar_y`, never `360°` `spin_y` through side uprights!), match compound pivot tokens (`waterwheel`, `maindrum`, `windlasscrank`, `wheelshaft`) before generic substrings in `_classify_pivot_mode`, and set `layers = 3` on indoor settlement fixtures.

## 3B. Rigged Fauna & Mounts (`godot/data/vehicles/*_fauna_rigged.glb`)
- **Reuse `kits/fauna/models/*.json` First**: Always check `kits/fauna/models/*.json` and `kits/fauna/krator-fauna-*.js` for existing owner-authored Meshy/Tripo arthropod, flyer, bird, and beast meshes before sculpting procedural bodies (`0` paid Meshy calls without owner sign-off).
- **Mandatory 3D Glossy Gaze Eyes**: Every vertebrate and arthropod must carry skull-proud, orthographically outward-projected 3D eye geometry (`add_gaze_eye`: cornea/dome + iris + pupil at `rough = 0.04`, never sunken inside skull tubes or facing `-Z`), plus fine high-frequency hide normal grain on megafauna.

## 4. Mandatory "Zero-Orphan" Runtime Wiring Checklist
Never leave newly built props, furniture, vehicles, or stations sitting unreferenced on disk. Complete all applicable waves ([pitfalls-and-wiring.md §3](./references/pitfalls-and-wiring.md)):
1. **Catalog & Interiors**: Run `kits/catalog/build.py` + `verify.py --assert` (`test-form`, `test-segments`, `test-hangings`), wire **100%** of indoor/both `FURN` keys into `kits/interiors/src/30-programs.js` + `kits/interiors/sets/<culture>.js`, rebuild `kits/interiors/build.py` (`0` audit errors), and re-export `godot/data/vehicles/catalog-props.glb` + `godot/data/kits/kits-manifest.json`.
2. **Sim, Caravans & Stations**: Bind hand props in `data/activities.json` / `props.json`, trade `.glb`s in `KratorItemCatalog` + `KratorCaravanSpawner`, trailside roots in `KratorTrailsideSetpieces`, and landmark coordinates in `KratorHeroStationRig.WORLD_STATION_PLACEMENTS` (`godot/walk.gd`).
3. **Headless + Vulkan Visual Gates**: Run `pick_pool_test.gd`, `stage7_interiors_test.gd`, `waves_abc_integration_test.gd`, and inspect a non-headless Vulkan Forward+ contact sheet via `read_file`.
