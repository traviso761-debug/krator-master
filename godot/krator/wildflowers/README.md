# Stylised wildflowers (`wildflowers.gd`, `shaders/wildflower.gdshader`)

The owner's reference (2026-12-16): a stylised meadow where flat, saturated flower heads stand on thin stems above the
grass in drifts: yellow and white daisies, red poppies, magenta spikes. This layer draws that with no texture: two
meshes (a stemmed head, a spike of crossed cards), one MultiMesh each, and every head drawn in the fragment shader.

- **Forms** (`INSTANCE_CUSTOM.a`'s integer part): 0 a daisy (13 to 17 narrow petals, a gold eye), 1 a poppy (four or
  five broad cupped petals, a dark eye), 2 a star (five rounded petals, a deeper eye of its own colour), 3 a spike
  (florets stacked up a tapering card, paler to the tip). The colour is `INSTANCE_CUSTOM.rgb` (linear).
- **Faces the eye:** a head's disc is rebuilt in the vertex shader on a plane between the sky and the camera
  (`face_eye` 0.7), a little forward of the stem's tip, so a painted flower shows its face, never its edge.
- **Light:** every part takes the sky's normal, so a bloom is lit as one painted shape (no card-by-card shading).
- **Wind:** the sward's travelling wave (`atm_wind`, `atm_gust_amp`, `atm_time`), by the square of the height share
  (`COLOR.g`), so the root stays put and the head nods.
- **Drifts:** a cellular field gives each patch (10 to 20 m) one of five mixes (`MIXES`), a slow field opens and closes
  the patches, a fine one clumps the flowers; about 2.5% of points are magenta spikes anywhere. Seeded by KRand from
  (seed, grid cell, salt). Heights 0.5 to 0.95 m (spikes to 1.35 m), above Xanadu's sward.
- **Use:** `setup(seed, centre, radius, height_fn, water_fn)`, `rebuild()`; `stats` gives the counts. Placed under the
  open world's anchor like `krator/lplant/lplant_field.gd`. A 45 m disc holds about 16k heads and 2.3k spikes, built in ~2.4 s.

Shot: `tests/lplant/lplant_shots.gd --mode=flowers` (with `--drawn`), on the RTX lane. Not wired into the biome yet:
the next step is a ring that follows the walker (like the sward's), behind a switch.
