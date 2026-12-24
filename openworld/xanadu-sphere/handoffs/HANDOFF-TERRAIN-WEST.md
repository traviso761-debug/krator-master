# Hand-off: how the west expansion's terrain is made (2026-12-23)

For a session working on terrain. Branch `claude/gx-west-bbdc7f`. This explains the approach to the ground: what it is made
from, why it looks as it does, where it is weak, and where to change it. The full record (pins, stations, tests) is
`../PLAN-WEST-EXPANSION.md`; the bake it is built on is `../PLAN-SE-EXPANSION.md`; the world's own ground is `01-TERRAIN-WORLD.md`.

**Look at these first** (`terrain-west/`): `relief.jpg` is a hillshade of the baked heights (west tiles outlined yellow,
Greater Xanadu's blue); `rift.jpg`, `riftrim.jpg`, `labyrinth.jpg`, `copperglacier.jpg`, `firebliss.jpg` are game shots of 2026-12-22.

**What you do not have**: the baked ground is git-ignored, so a clone holds the code and no tiles. Section 6.

## 1. The idea in short

The ground is **data baked offline in Python and streamed by Godot**, not noise made at run time. One land function gives the real
height anywhere; one map draws the real world at 1:20; the bake averages the first through the second into 16 km tiles; a shader paints
rock, ice and forest from climate bytes and masks. Each new region is another list of tiles in the same frame, merged into the same index.

## 2. From the map to a tile

| Step | What | Where |
|---|---|---|
| 1. Base | the scale model's elevation (2,000 m a pixel), bicubic, with finer regional rasters over it where they are cut | `bake_xanadu_ground.py` `Land.base` |
| 2. Relief | what 2 km pixels cannot hold: volcanic wrinkle, and ridged noise at 3.2 km, 1.1 km and 380 m whose strength follows the base's slope; zero-mean, so the map's heights hold | `Land.relief`, summed in `Land.raw` |
| 3. Real grid | `Land.raw` sampled once at 160 m over the regions, cached | `bake_se_expansion.py` `real_grid` |
| 4. Drawing | horizontal 1:20. Heights by "version c": `(z + 520) / sqrt(20) - 520`, about Lake Erehwon's level | `world_map`, `bake_strip.py` |
| 5. Averaging | each 16 m drawn cell stands on about 320 m of real ground, so it takes the mean under it, not a sample (samples aliased into needles); one-cell crests are rounded | `drawn_real_h`, `round_crests` |
| 6. Water | lakes from the model's water pixels, one level a lake (its lowest), edges rounded and wavered; river beds at most 8 m under the drawn ground and never rising downstream; banks and shores graded | `SEWorld`, `BD.World.bake` |
| 7. Tile | 16 km, 1001 x 1001 heights at 16 m as u16 over -3,000 to 9,000 m; 32 m climate (ten bytes) and wet mask | `bake_tile` |

**The consequence to know**: horizontal shrinks 20 times and vertical only 4.47, so **every slope is about 4.5 times steeper than the map's**.
That is why the Rift is a trench with walls and the Labyrinth reads as canyons. In the 16 baked tiles the median slope is 11 degrees, a
tenth of the ground is over 40, and 14 % is over 34.

Each tile is baked alone with a 1,536 m margin that is dropped. Everything random is hashed from the real position, so neighbours agree.

## 3. The seams

- **New to new**: both sides move to their mean over 768 m, then one-cell notches along the edge are relaxed.
- **New to an existing region**: the existing tile never moves; the new one bends to it, over at least 1,536 m, and further where the step is
  large (a 4 % grade, at most 8 km). Other sessions build on the existing tiles, so they are fixed on purpose.
- All seams measure 0.00 m. That says the edges meet, **not that the land agrees**: see the ramp in section 5.

## 4. What the west adds

`bake_west_expansion.py` imports the SE bake and replaces only its regions, output, ids and rock classes. New here:

- **Tiles by polygon**: the 16 tiles the region outlines touch, not their bounding box.
- **Rock classes by region** (`WestLand.litho`): five shared palette classes chosen by slope and noise. The Labyrinth: red walls, pale floors, dark
  varnish on sheer faces. Firebliss: dark lava, red scoria. The Copper Glacier: pale till, dark faces.
- **Masks in the index** that the shader reads: region (256 m), surface as rock, ice and copper (128 m), lava round one vent (8 m). Ice follows climate: where
  the warmest month at the drawn height stays under freezing.
- **The look** in `godot/esper/es_ground.gdshader`, all behind `west_on`: rock shows on gentler slopes, firn and blue ice, the lava's bed, the Rift's far woods.
- **At run time** (`godot/krator/xa_region_ground.gd`, on `eh_region_ground.gd`): streamed rings of chunks that morph between levels of detail, a floating origin that moves every
  4 km, river beds carved again on load, lakes drawn as fine sheets that follow the shore.

## 5. Where it is weak (the useful part)

1. **The map's south edge is smeared** (the west edge was too; fixed 2026-12-24). Past the scale model's canvas `Land.base` clamps, so the last row or column
   repeats as streaks. West of drawn x -325 km this bake now makes land up (`EdgeLand`: the map's rasters lengthened, relief on top, the model unchanged). South of
   about z -38 to -45 km nothing does: the far layer, and some 6 km of Greater Xanadu's tiles (-16,-3) to (-13,-3), are streaks. `EdgeLand`'s method would serve
   there, in `bake_drawn_ground.py`; those tiles are shared, so ask the owner first.
2. **A 473 m ramp at the Rift's east wall**: tile (-17,-5) against (-16,-5), feathered over 8 km. The two bakes disagree about where the wall stands. The honest
   fix re-bakes Greater Xanadu's two west edge tiles, which other sessions build on: ask the owner first.
3. **A straight 5 km wall** near (-21,-7)'s south edge came from the scale model. Fixed there by edit 56 (`d5e897cc9b`, `claude/map-keeper`, not on this branch).
4. **Large cliffs are smooth.** A 16 m cell cannot hold a cliff's ledges, and averaging 320 m of real ground removes them. The walls read as soft green or
   rounded humps from the air (`rift.jpg`, `riftrim.jpg`). The relief noise is isotropic, so it makes lumps, not gullies running downhill or beds
   running level. I think this is the biggest gain available: detail that follows the fall line and the strata, added after step 5, in the bake or as a second layer near the eye.
5. **No erosion.** Rivers are carved into the ground; nothing forms fans, scree cones or valley floors from them.
6. **The Labyrinth's canyons have even width and rounded ends** (`relief.jpg`): they are the map's pixels smoothed.
7. **From above about 900 m, square patches** of another green lie under the camera: `_near_step` chooses the near material by flat distance and ignores height. Every region.
8. **Ten-byte climate, five rock classes for the whole world**: a sixth rock needs the palette, the index and the shader changed together.

## 6. Running it

Python 3 with numpy, scipy, Pillow and matplotlib, from the repo root. The west needs the ground it is stitched to, so on a fresh clone in this order:

    python openworld/xanadu-sphere/tools/bake_xanadu_ground.py       # the real ground round Erehwon: the longest; --workers=5 at most on 16 GB
    python openworld/xanadu-sphere/tools/bake_drawn_ground.py        # Greater Xanadu drawn: about 20 minutes
    python openworld/xanadu-sphere/tools/bake_se_expansion.py        # about 15 minutes
    python openworld/xanadu-sphere/tools/bake_west_expansion.py      # about 17 minutes
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --check

Times are from the owner's Windows machine. **I have not run this chain from a fresh clone or on Linux**; the first two bakes were already on disk here, so an
input may be missing. To study the land without baking, `import bake_xanadu_ground as XG; XG.land().raw(X, Z)` takes real metres from
scale-model pixel (960, 1540) at 2,000 m a pixel. The model's data files are in plain git, not LFS.

**Traps**: the caches (`_work/real_h.npy`, `real_clim.npy`) are not keyed by the scale model's version, and a tile on disk is kept: delete both after a map edit
(PLAN-WEST-EXPANSION section 7). `--merge` only merges, `--index-only` rewrites pins and lakes, `--clim-only` the rock classes (raise `LITHO_V` first). Write baked files through a temporary name;
they may be hard links shared by other checkouts.

## 7. Before changing anything

- Existing tiles, station sites and 75 pins stand on these heights. A change to height moves them: run `west_pin_probe.py` and `xanadu_west_test.gd` after.
- `Land.raw`, `bake_drawn_ground.py` and the shader are shared by every region. Keep additions off by default (`west_on` is the pattern) and compare another region before and after.
- Judge by a hillshade first (seconds), then a game shot. The checks test seams, water, pins and, since 2026-12-24, repeated columns and rows; not whether the land looks like land.
- State on this branch: bake checks 97 pass and west test 54 of 54 (2026-12-24; the bake does not have scale-model edit 56). The branch is not merged. It starts from the Bowl and SE outer wall
  session's work, so that session's first two commits are in its history. The integration session (`claude/merge-1205`, not on the remote under that name) has been asked to merge it.
