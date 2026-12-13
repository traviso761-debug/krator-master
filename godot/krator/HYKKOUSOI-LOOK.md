# Hykkousoi Organic Coral & Barnacle Look Sheet (Godot 4.7.2)

The prototype generator is [khykkousoi.gd](khykkousoi.gd) paired with the 3D smooth-boolean Elastic Surface-Nets SDF mesher [khyk_sdf.gd](khyk_sdf.gd), the world-metre triplanar calcareous/nacre spatial shader [hyk_shell.gdshader](hyk_shell.gdshader), and the bathymetric turquoise lagoon shader [hyk_water_lagoon.gdshader](hyk_water_lagoon.gdshader).

Contact sheets are rendered by [look/hykkousoi_look.gd](look/hykkousoi_look.gd), composed by [look/compose_hykkousoi.py](look/compose_hykkousoi.py) into [look/sheets](look/sheets), and verified headlessly (determinism, zero untextured surfaces, 100% clockwise Vulkan triangle winding, and kinematic `CharacterBody3D` walk-in tests) by [../tests/hykkousoi_look_test.gd](../tests/hykkousoi_look_test.gd).

## Commands

```bash
# Headless determinism, winding, texture-wiring & CharacterBody3D doorway traversal audit (42 checks)
godot --headless --path godot --script res://tests/hykkousoi_look_test.gd

# Render 24 Vulkan Forward+ cells and compose the 3 contact sheets
python3 tools/harness.py lock --lane rtx -- godot --rendering-driver vulkan --path godot --script res://krator/look/hykkousoi_look.gd -- /tmp/hyk_look
python3 godot/krator/look/compose_hykkousoi.py /tmp/hyk_look
```

## Parameters (`KHykkousoi.build(rec, mats, parent)`)

| Field | Values | Role |
|---|---|---|
| `kind` | `accreted_pod_cluster`, `trabecular_bridge_arch`, `conch_spire_house`, `bivalve_rib_pavilion`, `table_coral_canopy`, `travertine_rimstone_pools` | Architectural / reef archetype |
| `seed` | integer (`KRand` deterministic stream) | Rolls pod proportions, spiral heights, rib spans, terrace lobes, and colony scatter |
| `porosity` | `0.35 .. 1.65` (default `1.0`) | Scales lipped sponge/urchin aperture radii and Voronoi trabecular fenestration |
| `encrust` | `0.0 .. 2.0` (default `1.0`) | Scales hierarchical mother+daughter barnacle colonies, subsea table/brain corals, and ledge palm/fern rosettes |
| `sea_y` | metres (default `0.0`) | Datum for intertidal barnacle crust, splash-zone wet clearcoat sheen, and subsea caustics |

## How Each Organic Visual Layer Works

1. **Zero-Seam Host-to-Coral Fusion ([khyk_sdf.gd](khyk_sdf.gd) + `UV.x` biological transition)**:
   - Evaluates polynomial smooth unions (`_smin`) between Ancient concrete hosts (`UNION_HOST`) and hollow calcareous pods, raised torus aperture lips (`TORUS_Z`), and trabecular arch webs (`UNION_CORAL`), plus smooth pore/arcade subtractions (`_smax`).
   - Extracts quad-dominant meshes via 4×4×4 brick-culled **Elastic Surface Nets** with 1 pass of Laplacian relaxation and 2 analytic SDF Newton surface projections, baking host-to-coral blend weights into `UV.x` (`0 = concreteR` -> `0.5 = hkCrust barnacle root collar` -> `1 = hkShell calcareous coral`) and 3-tap 3D SDF ambient occlusion into `UV.y`.
2. **Calcareous Shell, Worley Plates, Iridescent Nacre & Waterline Ecology ([hyk_shell.gdshader](hyk_shell.gdshader))**:
   - World-metre triplanar PBR on Ys's library maps (`hkShell`, `hkBarn`, `hkBone`, `hkNacre`, `hkMosaic`, `hkCrust`, `concreteR`, `trav`), domain-warped accretion growth rings, 3D Worley `F2 - F1` barnacle plate seams and pore micro-pits, `BACKLIGHT` translucent sun-bleed, `CLEARCOAT` + view-angle thin-film mother-of-pearl iridescence, splash-zone wet darkening, and dual-layer Voronoi underwater caustics below `sea_level_y`.
   - All optional Godot 4.7 Forward+ ubershader outputs (`BACKLIGHT`, `CLEARCOAT`, `CLEARCOAT_ROUGHNESS`, `EMISSION`) are written unconditionally to prevent uninitialized SPIR-V NaN bloom fireflies when `coral_w == 0`.
3. **Hierarchical Colony `MultiMesh` Accretion (`_scatter_accretion`)**:
   - Samples generated `ArrayMesh` faces via `MeshDataTool` (masked off walkable floors, stairs, and doorway thresholds) to batch mother + 3–6 daughter fluted volcano-barnacle cones along the splash zone and fusion collars, horizontal bracket table-corals and brain corals below `y = 0`, and 3D coastal palm/fern rosettes with thin trailing tendrils on upward ledges.

## Contact Sheets

| Sheet | Cells | Contents |
|---|---|---|
| [hyk-1-archetypes.jpg](look/sheets/hyk-1-archetypes.jpg) | `01–12` | All 6 grown archetypes: Hero 3/4 lagoon views paired with eye-level dock, boat, colonnade, stem, and cascade views |
| [hyk-2-fusion-and-reef.jpg](look/sheets/hyk-2-fusion-and-reef.jpg) | `13–20` | Aquarium above/below-water split cuts (`cut_z_enable`), close-up SDF concrete-to-coral fusion seam & nacre lip, and `encrust` (`0.0 / 1.0 / 1.85`) + `porosity` (`1.45×`) sweeps |
| [hyk-3-dusk-glow.jpg](look/sheets/hyk-3-dusk-glow.jpg) | `21–24` | Golden dusk/night renders with Godot 4.7 `AreaLight3D` + bracketed `OmniLight3D` pearl lamps glowing out through porous calcareous pods and vaults |
