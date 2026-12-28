# The hero slice

One place and one person at the quality Krator is aiming for: a cliff-top path on the Oidong high rift's rim, late in the afternoon, and
a man in wool walking along it. Everything is Godot 4.7 Forward+. Nothing here changes a world that does not ask for it.
`PLAN.md` beside this file is what it would take to bring the rest of Krator up to it.

```
godot --path godot res://hero_walk.tscn       # play: W A S D, Shift runs, the mouse turns the camera, the wheel brings it nearer
                                              # T he walks the path himself, 1 the grade, 2 the clothes' own swing, 3 a gust of wind,
                                              # Q and E, held, turn the hour back and on
godot --path godot res://hero_studio.tscn     # him alone
godot --path godot res://hero_rim.tscn        # the land alone, with a flying camera
godot --path godot res://walk.tscn -- --third-person --hero-pc      # him in any Krator world, in place of the walker's figure
godot --path godot res://walk.tscn -- --third-person --hero-gait    # the preset's own figure, in its own clothes, moving as he does
```

A checkout needs `git lfs pull --include="godot/data/hero/**"`. Every scene takes `--shot-batch=<json>`; the scripts' heads say what goes in it.

## The hero

| File | What it does |
|---|---|
| `hero_char.gd` | Builds him from `data/hero/char/hero.bin` and drives him: `build()`, `stand(height, normal)`, `drive(dt, velocity, yaw)`, `wind` |
| `hero_motion.gd` | His motion: which captures and how much of each, springs, breath, gaze, blinks, and feet that stay where they came down |
| `hero_weave.gd`, `shaders/hero/cloth_pose.gdshaderinc` | The clothes' points, worked out once a frame by a compute pass; depth, shadow and colour all read the result |
| `hero_fit.gd` | Him and his clothes on another build: the creator's sliders, the woman's body, the giant's; see below |
| `hero_walker.gd` | Him under a player's hand, and the camera behind him |
| `hero_stand_in.gd` | Him in the place of the walker's figure in Krator's worlds (`--hero-pc`); rays from the walker's own colliders put his feet down |
| `hero_gait.gd` | His strides and his feet on any of Krator's human figures (`--hero-gait`), whatever its height and build; see below |
| `hero_dust.gd` | Dust where a boot lands or pushes off on loose earth |
| `shaders/hero/char_light.gdshaderinc` | How cloth, skin, hair and leather take light; the shade and the air are the land's own (`ground_light.gdshaderinc`) |
| `shaders/hero/hero_{cloth,skin,hair,eye,leather,dust}.gdshader` | One for each thing he is made of |
| `tools/hero_cloth/`, `tools/hero_motion/` | The bake: tailoring, cloth simulation, hair, leather, gaits. Each has its own readme |

**The clothes** are cut from flat patterns, sewn, and simulated through every gait and through gusts, offline. What the cloth does of
itself is kept as an average and 32 to 72 shapes a garment, with an amount of each for every point of the stride. At run time the amounts
are mixed as the gaits are mixed; a damped swing answers wind and changes of pace; the scarf's loose end ripples. No cloth is simulated in
the game.

**The motion** is five gaits and an idle, captured from people, on one stride clock. Speed picks the two nearest. On top of them: the hips
lead a turn and the shoulders follow, he leans into a change of pace, his head stays steadier than his chest and looks where he is going,
his fingers close as he runs. A planted foot is held where it came down, by the heel and then by the ball; it lies along the ground,
flat from side to side where the captures stand on its outer edge, rises before a kerb, and lets the hips sink on a slope.

**The skin** has pores and fine lines at their true size, light that bleeds a few millimetres past the edge of a shadow and comes red
through the ears. **The hair** is strands, 25,000 of crop and 8,200 of beard, each a ribbon turned to the eye and never thinner than the
picture can hold. **The cloth** has a weave, fibres that stand off it and catch a low sun, wrinkles where the simulation says it is squeezed.

**On other builds** (`hero_fit.gd`) he and everything he wears follow the character creator's record: man, woman or giant, with their age,
weight, muscle, height, proportions, face and ancestry. `build({"body": record})` on `hero_char.gd`; `--hero-pc` passes the preset the
player has chosen, and refits him when it changes; in the studio `--body=woman --build=height:-0.6,weight:1`, and
`--beside="man|height:1;giant|"` for a row of them. Each point he wears goes the way of the skin under it, so the clothes are let out,
taken in, lengthened and shortened with no simulation and no new file per body (`tools/hero_cloth/README.md`, "Other bodies"). His strides
go by the length of the legs and his arms hang clear of the hips he has; a woman has no beard and no stubble. The folds stay the ones the
cloth fell in on the first man.

**On Krator's own figures** (`hero_gait.gd`) the same strides run at the scale of the figure's legs, from the way its own idle clip
stands, and are written into its skeleton where its clip would be. Everything after that is the figure's: posture, cloth, hands, gaze,
blinks. Thighs that would run into each other are parted as before, and the feet put back where they stand. It moves a figure on foot;
in a saddle and in a fight its clips have it. It needs no garments of its own, so it is the first piece that can go to every player
character. Tried on the man at three builds, about 1.45 m, 1.65 m and 2 m tall, and on the woman.

### Numbers

| | |
|---|---|
| Triangles | 460,000 at four metres, 613,000 in a close-up |
| Draws | 15, and as many again for each shadow split he is in |
| Files | `hero.bin` 52 MB, 3.8 MB of textures; `fit.bin` 9.3 MB, every build there is |
| Built in | 0.9 to 1.4 s, with the world; 0.02 to 0.2 s more on another build |
| Script time | 1.0 to 1.5 ms a frame on the owner's laptop (2026-12-23); his motion on a preset's figure adds well under 1 ms there |
| Graphics time | 3 ms or less of the card's there (RTX 5060 held at 40 W, 1920x1080, high tier). The whole slice, and what became of it: `PLAN.md`, step 0 |

### Tests

`godot --headless --path godot --script res://tests/hero/hero_char_test.gd` : feet that hold, on the flat, on slopes and on rough ground;
joints that never jump; starts, stops and turns. `.../hero_stand_in_test.gd` : the same in a physics world, with a ramp, a kerb, a moved
origin and a saddle. `.../hero_fit_test.gd` : other builds, against points the tool worked out itself, and five of them walking, running and
stopping. `.../hero_gait_test.gd` : Krator's own figures moving so, a man at three builds and a woman. `.../hero_walk_test.gd` : the scene as it is
played, by its keys. `.../hero_pace_test.gd` : the look that is given up for a slow card, and, drawn (without `--headless`), that a settled
frame makes the engine build nothing again. `tests/hero/hero_perf.gd`, run with a window on a real card, times the whole and what each part of
it saves (`--ask=savings`: what each cheaper look saves).

### What he is not yet

- **One outfit, one crop of hair, one skin.** A second outfit is a cutting table and a bake. The creator's tones, hair and clothes do not
  reach him yet; its body and face do.
- **Other builds wear the first man's folds**, let out or taken in: a heavy man's skirt does not fall in more of them, as it would if it were cut for
  him. What it would take to settle or simulate the cloth on each body is in `PLAN.md`, step 3.
- He walks, runs, turns, stands and stops. He does not jump, climb, sit, swim, ride, fight or hold anything.
- His face does not move beyond the eyes, the lids and the breath.
- The skin's fine relief is drawn by a script: the library has no human skin close up (`core/materials/PROMPTS-NEEDED.md`, section 110).
- The idle comes from the 100STYLE captures (CC BY 4.0). Its credit line must ship with the game: `tools/hero_motion/SOURCES.md`.

## The rim's land and light (`krator/hero/ground`, `hero_light.gd`, `hero_grade.gd`, `tools/hero_ground`)

A cliff-top path on Krator's own map (the Oidong high rift's rim, map x -609984, z -53200), late in the afternoon, 850 m above
the rift floor. `res://hero_rim.tscn` shows it alone; `res://hero_walk.tscn` puts the hero on it. One unit is a metre, x is
east, z is south, and the local origin stands at 1,500 m.

### In the engine

| File | What it does |
|---|---|
| `krator/hero/hero_rim.gd` | The scene: a flying camera, `--shot-batch=<json>` for pictures, the switches below |
| `krator/hero/hero_light.gd` | Sun, sky, shade and haze. `setup()`, `refresh()`, `read_sky()`, `bind(material, L)` for any shader that includes `ground_light.gdshaderinc` |
| `krator/hero/hero_grade.gd` (`shaders/hero/grade_*.gdshaderinc`) | Compute passes before the tone curve: exposure read from the frame, held down where the brightest hundredth of it would clip (`guard`, 0 = off; `guard_at`) and where what one looks at stands in the sun (`lit_at`, 0 = off; `lit_most`: dark trees over half a frame made the turf before them pale; 0 here, the open world's day sets both by the hour), a bright part of the land burnt in by itself (`burn`, `burn_at`, `burn_open`; 0 here, the open world's day has them), local tone, white balance by light and shade, contrast, vignette, grain. `reading()` gives what the meter last saw |
| `krator/hero/ground/hero_ground.gd` | Builds and moves the land. `build(opts)`, `height_at(x, z)`, `normal_at(x, z)`, `cover_at(layer, x, z)`, `path_points()`, `set_walker(feet, width)`, `show_part(kind, on)`, `counts` |
| `shaders/hero/ground_light.gdshaderinc` | The light every hero shader shares: `hl_shade`, `hl_haze`, `hl_multi`, noise and hashes |
| `shaders/hero/ground_maps.gdshaderinc` | Height, normal and cover read from the baked maps |
| `shaders/hero/ground_sward.gdshaderinc`, `ground_scatter.gdshaderinc` | What grows and lies where, by cells of the land. The same functions place a tussock or a stone and darken the ground at its foot |
| `shaders/hero/ground_rim.gdshader` | The ground: six soils and the slabs, laid over one another by their own relief, from the side where a bank is steep; past the last drawn blade, tussocks that stand across the look, worked out in the pixel (`gr_stand`: no mesh) |
| `shaders/hero/ground_far.gdshader` | The rift, its river, its trees and scrub (crowns and their long shadows worked out in the pixel: no mesh), the plateau beyond the path's own ground, the far capes and their cliffs |
| `shaders/hero/rock_strata.gdshaderinc`, `rock_wall.gdshader`, `rock_scan.gdshader`, `rock_shade.gdshader`, `rock_pebble.gdshader` | The banded gneiss; the cliff; the scanned boulders; what throws their shadows; the loose stones |
| `shaders/hero/grass_blades.gdshader`, `grass_plant.gdshader`, `grass_wood.gdshader` | Grass; leaves, needles and flowers; bark |
| `shaders/hero/sky_rim.gdshader` | The hero sky's own clouds over Krator's shared sky (the Giant, its ring and the hour stay the shared sky's). `cl_lone` and `cl_lid` keep stray balls of cloud out: heaps with little cloud round them, and billows cut off by the top of the slab |

**How the ground is drawn.** Rings of grid follow the camera, each twice as coarse as the one inside it, and take their height
from the maps. Grass and loose stones are squares of instances that follow it too: an instance is a cell of the land, and the
vertex stage decides from the maps what stands there, so walking costs nothing but moving a few tiles.

**Rocks and near bushes are a node each**, not instances of a MultiMesh: the engine then picks each one's level by its own size
and distance and still draws those alike together (9,762 rocks come to some 40 draws). A MultiMesh takes one level for all it
holds, that of its nearest corner, and ignores its instances' scale: the same rocks cost ten times as many triangles that way.
Beware of the count too: for a MultiMesh whose mesh has coarser levels, `RENDER_TOTAL_PRIMITIVES_IN_FRAME` and
`viewport_get_render_info` leave the number of instances out. A rock's shadow comes from a second node with a coarser level,
drawn in a little so that it does not darken the lit side.

**Whoever walks there.** Call `ground.set_walker(feet)` each step (local metres): the blades part round the feet. Stand him on
`height_at`, which includes the relief of the path's stones as the finest ring draws it.

**Switches** (after `--`): `--no-grade --no-hero-ground --no-grass --no-rocks --no-plants --no-far --no-wall`,
`--hour= --day= --cover= --tier= --aa=smaa|fxaa|none --haze= --clouds=heaps|layers|volumes|off --debug=1|2|3` (colour, normal,
masks), and trial values `--light=name:value,... --look=... --grade=... --set=...` (`--look` changes the tier's own settings, `--set`
is the sky shader's own; with `--no-hero-ground` a sky alone takes some 5 seconds a frame even without a graphics card).
Without `--tier` (or with `--tier=auto`) the scene begins with the whole look and gives things up, a rung at a time, until the card draws
60 frames a second (`hero_pace.gd`; it prints what it settled on). A named tier, and every picture, is drawn as it is asked for.
`hero_light.gd` options worth knowing: `shadow_near` (5: metres the sharpest shadow map covers), `shadow_steps`, `shadow_max`
(400), `sun` (strength), `ambient`, `air_sun`, `air_away`, `sun_size`, `night` and `ring` (the light of the Giant and its ring on the
shade at night and in an eclipse).

**Edges.** SMAA runs over the tier's MSAA. MSAA averages before the tone curve, so hair, straw and a lit fold against a dark one still
step; SMAA mends those and leaves the blades alone.

A shot in a batch is `{"eye": [x, y, z], "at": [x, y, z], "fov": 50, "out": "/abs/path.png"}`; a height written as a text
(`"+1.7"`) is that much over the ground. It may carry `"light"`, `"grade"`, `"sky"` and `"env"` values, which stay for the shots
after it, `"hour"` and `"cover"` likewise (with 26 `"frames"` or more, so that the new sky is read), and `"off": ["grade", "grass",
"rocks", "plants", "wall", "far"]` for that picture alone. Each prints its draws and triangles and what the grade's meter read.

**Texture memory.** The pictures are compressed (BC7) when they are first loaded, and kept in the cook folder (`KRATOR_COOK_DIR`);
that first load took 70 s on two slow cores here, the next one 4 s for the whole scene, from the kept files (163 MB). It takes
468 MB of pictures in video memory instead of 1,012. `KRATOR_VRAM=none` leaves them as they are,
for comparing.

### Baking (`godot/tools/hero_ground`, Python 3 with numpy, scipy, numba, Pillow, meshoptimizer, embreex)

`HERO_CACHE` names a scratch folder, `HERO_SCANS` the folder of downloaded scans, `HERO_THREADS` how many threads. Everything
lands in `godot/data/hero/ground`.

| Step | Writes | Needs |
|---|---|---|
| `bake_tex.py` | `tex/`: soils, rock, bark | the scans, `core/materials/library` |
| `bake_wall.py` | `wall.bin` | the scale model's heights. `bake_wall.py levels [wall|far]` makes only the coarser levels again |
| `bake_rocks.py maps scans place` | `rocks.bin`, `tex/scan_*` | the wall. `place` alone keeps the cut scans |
| `bake_crags.py` | `crags.bin` | the scans. Not the slice's: its cliff and faces closed to whole rocks, for the open world's (`krator/rocks/krock_crag.gd`) |
| `bake_maps.py` | `maps.bin`: height and eleven covers at 0.25 m and 1 m | wall, rocks |
| `bake_plants.py` | `plants.bin`: pines, shrubs, small plants, the plateau's scrub | maps |
| `bake_rift.py`, then `bake_far.py` | `tex/rift_*`, `far.bin` | the scale model's heights. Its scarp runs dead straight for 40 km each way, and its 64 m posts end 5 km to the south: the heads and bays past the wall's own patches (`HEADS` in `bake_far.py`) and the escarpment across the rift to the south are ours |
| `bake_sky.py` | `sky.bin`: the clouds' noise | nothing |

Run them in that order after a change of the land; a change of one kind of thing needs only its own step and the ones that name
it. `land.py` is the land itself (path, rim, relief, noise), `trace.py` the light traced into the meshes, `meshpack.py` and
`pack.py` the file format ("KHG1": a JSON header and deflated arrays, meshes already in Godot's own layout).

`godot --headless --path godot --script res://tests/hero/hero_ground_test.gd` checks the files, that `height_at` is the ground as
drawn, that the rings close, that the path can be walked, that rocks and plants stand on the ground, that no far scrub shows near the
path, and the budgets (triangles at the levels the engine would take, pictures, files).

### Where the pictures come from

Poly Haven (CC0): grass_ground, withered_grass, rocky_trail, rocks_ground_01, grass_path_3, marble_cliff_03, aerial_rocks_02,
namaqualand_cliff_02, rock_face_01, rock_face_02, namaqualand_boulder_03, namaqualand_boulder_05, namaqualand_boulder_06,
rock_moss_set_02, island_tree_01, island_tree_02, island_tree_03, searsia_burchellii.
Krator's material library, generated for the project by its owner: `ground.turf.native`, `rock.gneiss.banded`.
Heights: Krator's own scale model. Everything else (land, strata, grass, needles, clouds, light) is computed.

### What the land is not yet

- **670 m of cliff in close detail**, along one path, tuned at one hour (a quarter past five) and in one weather. One view each has been
  looked at for 7:00, midday, dusk, the daily eclipse, night and a sky full of clouds: they hold together, and none has been tuned. The
  sky has no rain, no snow and no true overcast here.
- **It is not dressed as the region is.** Today this rim is a green meadow under giant trees in blossom
  (`openworld/xanadu-oidong-highrift`). The slice is dry grassland with pines and shrubs, after the game it was measured against. None of
  the region's own plants are in it.
- Seen from a distance it has soft spots: the lip north of the path's end is bare of blocks and looks brushed; the wall's top 20 m shows pale
  vertical smears from 100 to 300 m; the plateau past a kilometre is soft; the beds of the southern escarpment are too even; from above, the
  gaps where blocks have fallen from the wall are too square.
- **Too slow at the only timing there is** (the owner's laptop, 2026-12-23): 25 to 29 frames a second. The larger cause is found and gone, and
  the slice now fits its look to the card; neither has been timed yet (`PLAN.md`, step 0). There is this much to draw: walking, 5.4 million
  triangles in 940 draws and 2.7 million in 630 for the shadows, from 21,557 nodes.
- At 1920 pixels across, not at 1280 or 1600, the engine's own SSAO and SSIL leave the last column too dark, by 11 to 14 of 255 on a real card
  as in software. The grade gives it its neighbour's colour (`grade_apply.gdshaderinc`); with the grade off it is there again.
- Only stills and one short clip have been judged: how levels of detail change under a walker, and the wind, want an eye on a real screen.
