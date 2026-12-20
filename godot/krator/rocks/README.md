# krator/rocks: the owner's rock packs in the open world

The rock placement research (2026-12-15, phases A-E) made real. The meshes are the third-party rock sets
(`godot/assets/third-party/licensed/rocks`, the private submodule; INTAKE.md section 5) on `rock_triplanar.gdshader`.
Without the submodule (a public checkout) the streamer stays idle and the tests print SKIP.

| File | What |
|---|---|
| `krock_catalog.gd` | `rocks.json` (hand data plus the measured `meta`), the draw variants (mirror twins with their winding kept, no vertex colours, tangents or a baked CUSTOM0 occlusion and curvature, generated LODs, a convex hull), the scatter's materials (`use_instance` on) |
| `krock_formation.gd` | tor, outcrop and rubble: `layout()` is pure data (the planner seats a formation like a rock), `bake()` merges the parts into one mesh with a hull a part, in memory only |
| `krock_scatter.gd` | the planner: `plan_cell(G, tier, ix, iz, ctx)` gives a cell's records from the ground's own queries, the same in any order. Classes talus, meadow, riverbed (near, 64 m cells), erratic and outcrop (far, 256 m). Never on a face (`up < 0.80 - slope_shift`, the ground shader's own line), in a keep-out, on a trail or under water. Seated with every low support point at or under the ground, then buried by class and slope |
| `krock_stream.gd` | the streamer under `SceneAnchor`: 128 m near blocks to 420 m, 512 m far blocks to 2.2 km, planned on a worker; one MultiMesh per piece, mirror and look a block, ranges from on-screen size, shadows from 0.5 m (near) and 2 m (far), convex bodies within 96 m of the walker; `krator_records` on each node |

The landform pass of a station (`krator/biome_testbed_landforms.gd`) draws its boulders on these meshes when
`KRATOR_KTP_ROCKS=1` (or `ktp_rocks` set before it enters the tree): the same placement and counts, the meshes seated by
their own low points. `xanadu_open.gd` runs the streamer on the drawn world (`--no-rocks` turns it off), keeping out of
every station's box (rule 8: the boxes the stations register with `xanadu/xa_site_gate.gd`, since the drawn region
has no sites: God's Hearth, Oidong and the High Rift, the Twins and the Catch), the town cuts and footprints; a shot job may frame a rock with `"rocks_frame": "<class>"`.
`ehighlands_open.gd` runs it on the Eastern Highlands' region ground (`_setup_rocks`, `--no-rocks`): kept out of every settlement's
seat box, the cairns and the megaliths, and off the region's trails through `EhTrails.trail_near` (the scatter's ctx
`trail_near` Callable, for a ground without its own). Test: `tests/third_party/ehighlands_rocks_test.gd`.

**The instance signal** (`rock_triplanar.gdshader`, `use_instance`): `COLOR.rgb` the bake's rock colour (linear, mixed in
at `tint_mix`), `COLOR.a` the ground's height for the skirt, `INSTANCE_CUSTOM.rgb` the soil colour, `INSTANCE_CUSTOM.a`
packed jitter, cover bias and wet line (`krock_scatter.pack_signal`). The soil colour is an approximation from the climate:
the region has no ground-colour query.

**Tests**: `tests/third_party/rock_scatter_test.gd` (headless; each rule with its negative), `rock_scatter_shots.gd` (windowed
on a GPU lane). `tools/rock_meta.gd` rewrites `rocks.json`'s `meta` after a rock set changes.

**Not done yet**: field stones round hamlets (no hamlet records reach the region), hero rocks by site record, far
impostors (the LODs and ranges carry the far tier), one material per set through texture arrays (it is one per set and
look now), and the per-land-style palettes the research names (the region has no style query: geology comes from the
rock colour, cover from the climate).
