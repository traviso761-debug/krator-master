# The ground shader's near-ring cost (2026-12-15)

The Terrain3D spike (`TERRAIN3D-SPIKE.md`) found our ground's fragment shading (`godot/esper/es_ground.gdshader`) about
2.4 ms of GPU dearer than Terrain3D's stock shader over the same disc at Theodiga's dam. This pass finds where that time
goes and cuts it without changing the look.

**Result:** the ground alone is 1.4 to 1.9 ms of GPU cheaper at the spike's two cameras (dam 13.1 to 11.2 ms, town 11.6 to
10.1 ms; RTX 5060 Laptop, 1600x900), and the whole scene 2.4 to 2.9 ms. The shots match: outside the drifting clouds and
floating motes, which move between any two frames, no ground pixel differs by more than one level in 255.

## How it was measured

`godot/tests/ground_shader_perf.gd` loads the drawn Xanadu open world (`xanadu_open.tscn --drawn`), holds the origin at the
spike's disc centre and its two cameras (dam: below the dam looking up the gorge; town: over the terrace across Lake
Theodiga), hour 10. Each state swaps the ground material's shader (a file, or a code edit) or one uniform, and records the
median GPU time of 150 to 200 frames after 60 warm-up frames; states are interleaved over rounds, because the laptop
GPU's clocks move about 1 ms between minutes. `bare` hides everything but the ground (as the spike's `_bare`), `full` is
the whole scene.

```powershell
python tools/harness.py lock --priority --lane rtx -- <godot console exe> --path <abs godot> --resolution 1600x900 --script res://tests/ground_shader_perf.gd '--' --drawn --full --rounds=3 --variant=new=<abs .gdshader> --out=<dir>
python tools/harness.py lock --priority --lane rtx -- <godot console exe> --path <abs godot> --resolution 1600x900 --script res://tests/ground_shader_perf.gd '--' --drawn --ablate --rounds=2 --out=<dir>
```

## Where the time goes (the dam, ground alone, before; two rounds, ms of GPU)

| state | GPU ms | against base |
|---|---|---|
| base | 12.69 / 11.72 | |
| the ground's shader failing to compile (Godot's fallback: the raster floor) | 4.72 | -7.5 |
| `climate_on = 0` (the cover, puna, meadow, forest, relief, snow: the whole climate block) | 7.66 / 7.93 | -4.4 |
| `forest_far = 0` (the far forest, canopy cells, relief, gullies, sward body) | 9.28 / 9.17 | -3.0 |
| every `vn()` value noise replaced by one `fract` | 9.40 | -2.8 |
| every `texture(tex_*)` tap replaced by a constant | 10.29 | -1.9 |
| `meadow_var = 0` | 11.94 / 11.23 | -0.6 |
| `perf_off = 31` (sward body, canopy cells, relief, gullies, opal together) | 11.72 | -0.5 |
| each of those alone, `strata_k = 0`, `rock_triplanar = 0` | 12.5 to 13.6 | within the noise |

So the cost is ALU in the value noise (about 45 `vn()` calls a pixel, each four integer hashes) spread over the climate
block's fields, and the ten anisotropic texture taps. The features that each switch has a name for are each cheap
alone; it is the fields every pixel works out whatever its weight (the forest's ragged line and woods mask near the eye,
where the woods' share is zero; the puna's six fields on bare rock; the snow's four far under the snow line) that cost.

## What changed (`es_ground.gdshader`)

Every change but the last is exact: the skipped work had a weight of exactly zero in the mix it fed.

1. **The texture taps by weight.** The base, sand, scree and rock sets (albedo and normal-roughness) and the two far
   anti-tiling taps are read only where their weight in the mix is above zero (rock where `rocky > 0`, scree where
   `steep * (1 - rocky) > 0`, sand where `sand > 0`, base where the flats show at all). The taps take explicit gradients
   (`textureGrad` with `dFdx(p)`, `dFdy(p)` from outside the branches), so a tap inside a branch filters as it did outside.
   The desert variety's three fields are skipped when `desert_variety` is 0.
2. **The triplanar rock grain** only on a face (its weight is `max(rocky, steep)`), its top projection reusing the rock tap,
   its gradients taken outside the branch. **The strata** only where their face weight is above zero.
3. **`vn()` cheaper, to the bit.** The four corners' lattice products come from one product each way
   (`int(i + 1) * k == int(i) * k + k` in wrapping arithmetic), so each call does two integer multiplies and two
   conversions in place of eight and eight; the finish (`hsh_fin`) is `hsh`'s.
4. **Fields skipped where their weight is zero:** the puna's six fields where `grass` is 0; the meadow's three where
   neither the green nor the grass shows; the far forest's fields (the tree line's jag, the woods mask, crowns, stands,
   blooms) inside `forest_fade.x` (900 m), where the woods' share is 0; the crowns' two fields where a crown is under a
   pixel (`aa` 0, the mean 0.5); a relief octave under a pixel; the snow's four fields 2.4 `snow_soft` under the snow
   line (its patch noise reaches 1.35 `snow_soft`); the bog's three where `wet` is under its 0.15 threshold; the lithology
   field where the vertex carries the climate.
5. **The normal-roughness taps past 150 m** (not exact). Past 140 m the detail normal is already off, so those taps give
   only roughness. From 150 to 220 m each moves to its set's mean (`textureLod` at the last mip, one texel) in place of an
   anisotropic tap: about 0.45 ms more. It moves a ground pixel's value by at most one level in 255 (3.4% of the ground's
   pixels at one level, against 1.4% for the exact changes alone, which come from `textureGrad`'s rounding).

## Numbers (run 4: three interleaved rounds, medians of each round's median; ms of GPU)

| camera | state | before | exact changes (1-4) | all (1-5) |
|---|---|---|---|---|
| dam | ground alone | 13.11 / 13.08 / 13.30 | 11.20 / 11.71 / 11.82 | 10.66 / 11.34 / 11.17 |
| dam | whole scene | 25.27 | 23.27 | 22.86 |
| town | ground alone | 11.25 / 11.59 / 11.92 | 10.71 / 10.15 / 10.53 | 10.12 / 10.40 / 10.12 |
| town | whole scene | 18.56 | 17.21 | 15.68 |

The whole-scene states are one sample each (their plants and water move); read the ground-alone rows.

**The perf gate** (`tests/xanadu_open_perf.gd --drawn --only=door_transition`, RTX lane, 50 fps p50 at each hour), with the
new shader: passes 3 of 3.

| hour | fps p50 | 1% worst | GPU | render CPU |
|---|---|---|---|---|
| 12:00 | 90.6 | 12.38 ms | 10.6 ms | 2.6 ms |
| 16:20 | 86.3 | 15.56 ms | 10.3 ms | 2.9 ms |
| 22:00 | 104.1 | 13.83 ms | 9.5 ms | 2.1 ms |

## Shots (`ground-shader-perf/`, 1200 px JPEG of the 1600x900 PNGs)

| | before | after |
|---|---|---|
| dam, ground alone | ![](ground-shader-perf/dam_bare_before.jpg) | ![](ground-shader-perf/dam_bare_after.jpg) |
| dam, whole scene | ![](ground-shader-perf/dam_full_before.jpg) | ![](ground-shader-perf/dam_full_after.jpg) |
| town, ground alone | ![](ground-shader-perf/town_bare_before.jpg) | ![](ground-shader-perf/town_bare_after.jpg) |
| town, whole scene | ![](ground-shader-perf/town_full_before.jpg) | ![](ground-shader-perf/town_full_after.jpg) |

The pixel check (the PNGs, before against after, ground alone): with the pixels near a difference over 12 left out
(drifting clouds and the floating motes, which differ between any two frames), the largest difference is 12 at a cloud's
edge, 99.9% of the ground's pixels differ by one level or none.

## What is left

- The value noise is still the largest share. The fields that remain are ones the look needs at those distances; the
  next step would be a cheaper hash for new fields (not these: their values are matched by the GDScript twins and the
  gullies' test) or baking the slow fields (the 900 m to 2 km ones) into the ring vertices as the climate is.
- The ten anisotropic taps near the eye stay: they are the ground's grain.
- `ground_shader_perf.gd --ablate` names a feature's cost in one run; any later pass on this shader can start there.
