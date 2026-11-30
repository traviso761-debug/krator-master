# Prop, Furniture & Station Pitfalls and Waves A–D Wiring Runbook

## 1. Catalog Furniture (`kits/catalog/`) & Godot Export Pitfalls
- **Coaxial Cylinder & Coplanar Face Z-Fighting (`test-segments` / `test-form`)**: Two cylinders sharing an axis with overlapping radii/heights or trim bands sitting at `0.0 mm` offset fail catalog audits and shimmer in Vulkan. Inset or step overlapping rings by `>= 2–4 mm` and trim orthogonal rails inside corner posts.
- **`F.decal` Resolution & Hover Offset**: Seat `F.decal` planes `1.5–2.5 mm` proud of the host wood/stone panel at `~128 px/m` canvas density using only canonical scripts from `lore/tongues-of-krator.html`.
- **sRGB vs. Linear & Detail-Pack Roughness (`catalog-props.glb`)**: Catalog colors are sRGB-authored (`srgbToLin()` on export); rasterized 2D canvas decals/banners emit to `godot/data/vehicles/gen_tex/*.png` (`LIB_CUTOUT`, `tint: false`). Preserve `cull_disabled` in `kinteriors_light.gd` when converting double-sided foliage/screen/tent surfaces.
- **`kits/interiors` Pick-Pool Starvation (`pick_pool_test.gd`)**: Adding `FURN` keys to `kits/catalog/` does **nothing** in procedural rooms until those keys are mapped into room-program slots in `kits/interiors/src/30-programs.js` AND enabled in `kits/interiors/sets/<culture>.js` (plus `kits/tents/src/41-tn-dress.js` for tent cultures). Remember to rebuild `kits/interiors` *before* `kits/ancients-interiors`.

## 2. Procedural Python `.glb` Builder Pitfalls (`build_modular_trade_cargo_props.py`, Station Builders)
- **Origin Mismatch (`min_y != 0.000 m`)**: Centering mesh vertices on bbox midpoint puts half the sack/crate underground (`y < 0`) on cart beds and bazaar tables. Always shift `V[:, 1] -= V[:, 1].min()` on resting container geometry *before* placing `Socket_*` nodes, and assert `abs(min_y) <= 1e-4` in builder self-checks.
- **Socket Normal Orientation**: Orient `Socket_Emblem`, `Socket_Seal`, and `Socket_Flourish` local `+Z` outward along the host surface normal (and `+Y` upright) with `-1.5 mm` inward seating so attached cultural seals/wax/plaques never float off curved sack bellies or barrel staves.
- **PIL & NumPy Heightfield Traps**: Broadcast 1D coordinate arrays explicitly (`np.broadcast_to(..., (S, S))`) before 2D heightfield math, and use `PIL.ImageDraw.line(..., width=w)` (PIL `ImageDraw` has no `.polyline()` method!).

## 3. Practical Runtime Integration Checklist (Waves A–D)
Whenever a new regional or cultural asset batch lands, verify all four runtime layers:
- **Wave A — Citizen Activities & Hand/Carrier Props**:
  - Register held tools/edibles (`Sip_*` / `Bite_*`) in `core/charactermodels/data/props.json` & `activities.json`, sync via `godot/tools/sync_core.py`, and verify `KCharFigure` grip/eat/drink spans.
- **Wave B — Animated Hero Stations (`godot/krator/hero_station_rig.gd` & `godot/walk.gd`)**:
  - Register station `.glb`, animation clip names, sound/toast copy, and operator outfit/activity in `KratorHeroStationRig`, add world coordinates to `WORLD_STATION_PLACEMENTS`, and confirm streaming, floating-origin rebasing, `step_station(dt)`, and `[E]` `trigger_interaction()` in `walk.gd`.
- **Wave C — Trade Convoys, Watercraft, Rigged Fauna & Trailside Kits**:
  - Register cargo keys + cultural socket mappings in `godot/krator/item_catalog.gd` (and `godot/skywatch/sw_item_catalog.gd`), convoy vehicle/beast/cargo loadouts in `godot/krator/caravan_spawner.gd`, rigged mount `Slot_Tack_*` variants in `fauna_rigged.glb` / `rift_labyrinth_fauna_rigged.glb`, and exact root `Node3D` names in `godot/krator/trailside_setpieces.gd`.
- **Wave D — Interior Room-Program Pick-Pools & Prototype Libraries**:
  - Audit `FURN` indoor/both keys -> `100%` wired in `30-programs.js` + `kits/interiors/sets/<culture>.js`, rebuild `kits/{catalog,tents,interiors}/build.py`, re-export `godot/data/vehicles/catalog-props.glb` and affected `godot/data/kits/<kit>.glb` (`python tools/kit_pack.py --export-glb ...`), and run `waves_abc_integration_test.gd` + `pick_pool_test.gd`.
