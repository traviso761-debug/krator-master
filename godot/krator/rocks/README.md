# krator/rocks: the owner's rock packs in the open world

The rock placement research (2026-12-15, phases A-E) made real. The meshes are the third-party rock sets
(`godot/assets/third-party/licensed/rocks`, the private submodule; INTAKE.md section 5) on `rock_triplanar.gdshader`.
Without the submodule (a public checkout) the streamer has only the repo's own stones to lay ("Field stones" below), and
only where a scene gives it the biomes' rules; without those it stays idle. The packs' own tests print SKIP.

| File | What |
|---|---|
| `krock_catalog.gd` | `rocks.json` (hand data plus the measured `meta`), the draw variants (mirror twins with their winding kept, no vertex colours, tangents or a baked CUSTOM0 occlusion and curvature, generated LODs, a convex hull), the scatter's materials (`use_instance` on) |
| `krock_formation.gd` | tor, outcrop and rubble: `layout()` is pure data (the planner seats a formation like a rock), `bake()` merges the parts into one mesh with a hull a part, in memory only |
| `krock_scatter.gd` | the planner: `plan_cell(G, tier, ix, iz, ctx)` gives a cell's records from the ground's own queries, the same in any order. Classes talus, meadow, riverbed, field (near, 64 m cells), erratic and outcrop (far, 256 m). Never on a face (`up < 0.80 - slope_shift`, the ground shader's own line), in a keep-out, on a trail or under water. Seated with every low support point at or under the ground, then buried by class and slope |
| `krock_crag.gd` | the class `crag` ("Crags" below): `plan_cell(G, tier, ix, iz, ctx)`, records as the planner's |
| `krock_asks.gd` | a station's plain boulders read out of its builder's meshes, as places for the scans ("A station's boulders" below) |
| `krock_stream.gd` | the streamer under `SceneAnchor`: 128 m near blocks to 420 m, 512 m far blocks to 2.2 km, planned on a worker; one MultiMesh per piece, mirror and look a block, ranges from on-screen size, shadows from 0.5 m (near) and 2 m (far), convex bodies within 96 m of the walker; `krator_records` on each node |

The landform pass of a station (`krator/biome_testbed_landforms.gd`) draws its boulders on these meshes when
`KRATOR_KTP_ROCKS=1` (or `ktp_rocks` set before it enters the tree): the same placement and counts, the meshes seated by
their own low points. `xanadu_open.gd` runs the streamer on the drawn world (`--no-rocks` turns it off), keeping out of
every station's box (rule 8: the boxes the stations register with `xanadu/xa_site_gate.gd`, since the drawn region
has no sites: God's Hearth, Oidong and the High Rift, the Twins and the Catch), the towns' own ground (from 140 m off their lots, ways
and fields, by the weight of their cut: `near_keep_outs`, `--held-squares` for the whole of its square) and their footprints. The land's loose
stones (`LOOSE`: field, lone) do lie in a station's square, off its floors, its blocks and its pools as `data/xanadu-sphere/solids.json` has them:
without them a square of 480 to 1,160 m was swept bare in the middle of stony country. Its standing rock is its builder's ("A station's boulders" below); a shot job may frame a rock with `"rocks_frame": "<class>"`.
`ehighlands_open.gd` runs it on the Eastern Highlands' region ground (`_setup_rocks`, `--no-rocks`): kept out of every settlement's
seat box, the cairns and the megaliths, and off the region's trails through `EhTrails.trail_near` (the scatter's ctx
`trail_near` Callable, for a ground without its own). Test: `tests/third_party/ehighlands_rocks_test.gd`.

**The instance signal** (`rock_triplanar.gdshader`, `use_instance`): `COLOR.rgb` the bake's rock colour (linear, mixed in
at `tint_mix`), `COLOR.a` the ground's height for the skirt, `INSTANCE_CUSTOM.rgb` the soil colour, `INSTANCE_CUSTOM.a`
packed jitter, cover bias and wet line (`krock_scatter.pack_signal`). The soil colour is an approximation from the climate:
the region has no ground-colour query.

**Field stones** (2026-12-24, the class `field`): single stones and clusters of up to five more, 0.6 to 3 m across, wherever
the soil is stony, out to 420 m. What a walker sees of a plain past 60 m is only what stands up on it. The stones are the
repo's own: the seven scanned shapes of the hero slice (`data/hero/ground/rocks.bin`, measured at start-up by
`krock_catalog.own()` with `tools/rock_meta.gd`), so no licensed pack is needed; with the packs they lie among those.
How many lie at a place is how stony its soils are there (`krator/biome_lie.gd`: `near.stones` of
`data/xanadu-sphere/terrain_rules.json`, less under grass), in drifts 50 m wide; each takes the colour of its biome's
scree or of one of its rock's beds and the dust of the soil it lies in (`shaders/near/field_stone.gdshader`, which shares
`shaders/lib/loose_stone.gdshaderinc` with the stones at a walker's feet). Every 128 m draws from three of the shapes, so
it is three nodes. Only with the biomes' rules (`--soils`); `--no-field-stones` turns them off.
Test: `tests/xanadu_field_stones_test.gd` (headless, on the drawn world, no licensed pack needed).

**Crags** (2026-12-25, the class `crag`, `krock_crag.gd`): the rock that stands out of a slope, 2 to 10 m high, as beside the hero
slice's path. They stand on the knolls of the land's own shape (`krator/land_shape.gd`): one to three slabs of cliff in a bow on the
steep side of a large one with their fallen blocks at the foot, a single face on a small one; on ground that is held still, a free
outcrop here and there. The pieces are the hero slice's six scans (`data/hero/ground/crags.bin`: a cliff, two faces, three blocks),
scaled, turned and half of them mirrored, seated by the scan's real underside, so no corner hangs in the air, and by the lower edge
and the lower corners of its front (`RIM`), so none stands open at its foot; one of which too little would show is left out. How many is the biome's
(`"crags"` in `terrain_rules.json`, 0 to 1), the colour its rock's (`shaders/near/crag.gdshader`: the scan's own light and bumps, the
biome's beds, lichen, moss and dust, soil at the foot). The scans were taken from in front: `tools/hero_ground/bake_crags.py` closes a cliff
or a face to a whole rock, split by joints, and what it adds wears the wall of scans the land's own cliffs wear (`crag_walls`; `--no-wide-ground`
leaves it plain); the scan's picture goes over into it along the edge. (`--old-crag-backs`: the hero slice's own pieces, open behind, their edges a torn crown.) Close by they
have a finer grain than the scans hold, the soils' granite (`GRAIN`): a picture that is made to repeat, which a stone's own is not. The three
single stones wear its joints twice as large and to 75 m (smooth, a block of a metre was a sawn log). Single stones lie about in the turf too,
half sunk, a few near each other and then none (the class `lone`). What is near the walker is solid. Kept out of what every class is kept out of,
and off the trails. Only with `--soils`; `--no-crags` turns them off. Test: `tests/xanadu_crags_test.gd` (headless, on the drawn world).

**A station's boulders** (2026-12-28, the class `asked`, `krock_asks.gd`): the stations' builders lay their plain rock as squashed balls a dozen
facets round, with one picture stretched about the whole, up to 9 m across. In the open world such a lump is only asked for: `take(look, anchor)` reads
where it lies, how long, deep and high it is and which way it lies out of the mesh (or the MultiMesh), hides the node, and `KRockStream.ask` lays a scan of
that size there (`krock_crag.gd` `_asked`): a stone, a standing face, or a bedded cliff with its back for the low and the largest, and a stone or two broken off it, in the colour of its biome's
rock, from 4 m of length with the far ring. It stands where the builder set it: only the trails keep it off. Taken: the Rift's horst crags and kopjes, the
north and west rims' tors, the Chimes' banks, the Labyrinth's chaos blocks, the block fields of the Bowl, the Stalker Range and the outer wall. What is no plain
rock stays the builder's own: ribs of ore, fault mirrors and the black tors under their iris lichen, rubbing stones, basalt columns. A new builder's plain
boulders join by their node's name (`LUMPS`). `xanadu_open.gd` `_ask_station_rock` calls it for each station once it is built. Only where the crags stand;
`--old-station-stone` leaves the lumps. Test: `tests/xanadu_station_rock_test.gd` (headless, on the drawn world).

**Ledges** (2026-12-26, the class `ledge`, `_ledges` in `krock_crag.gd`): the rock that breaks out of a hillside of 19 to 63 degrees. Where the biome's
rock lies in beds, a line of one to seven slabs, 2.4 to 17 m high, along the contour at the height at which a hard bed comes to the day
(one every 46 m or so, the same height all round the hill: `bed_height`), with gaps in it; where it does not, half the lines are ribs that run down
the slope. Below them a few of their blocks, of one kind to a square of 512 m, so that a far block of the streamer keeps to three nodes. As
many as the biome has crags, in the same rock, seat and keep-outs; all of them in the far ring, to 2.2 km. `--no-ledges` turns them off; the same
test. The scans are drawn at a third of their size to twice it, which the engine does not count when it picks a mesh's coarser stage: the streamer tells it (`lod_bias`).

**Tests**: `tests/third_party/rock_scatter_test.gd` (headless; each rule with its negative), `rock_scatter_shots.gd` (windowed
on a GPU lane). `tools/rock_meta.gd` rewrites `rocks.json`'s `meta` after a rock set changes.

**Not done yet**: walls and heaps of field stones round hamlets (no hamlet records reach the region), hero rocks by site record, far
impostors (the LODs and ranges carry the far tier), one material per set through texture arrays (it is one per set and
look now), and the per-land-style palettes the research names (the region has no style query: geology comes from the
rock colour, cover from the climate).
