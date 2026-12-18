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

- **Layouts** (`configure({...})`): `scatter`, the default (the drifts above), or `clusters`: big carpets over a share of
  the land (`coverage`, 0.1 by default: the field's threshold is its quantile, so 10% means 10% of the open land), each
  about `cluster_m` (50 m) across with a soft rim, and a thin scatter (`scatter_k`, 0.15 of the meadow's) between them.
  A meadow carpet takes its cell's mix with the leading flower doubled, so it reads as one colour (painted highlands).
- **Palettes:** `meadow` (the reference's flowers) or `psychedelic` (Xanadu's subtle touch): each carpet one saturated
  hue (magenta, turquoise, violet, tangerine, gold, rose, cobalt; never a green, which vanishes into the sward), turning
  through the wheel in rings toward its heart, and the shader's `hue_drift` slowly breathes the hues across the ground
  in time (never a flicker). Between the carpets the meadow's flowers. 110 m at 10%: about 50k heads, 6k spikes, 8 s.

- **Iridescent** (`palette: "iridescent"`, with either layout): jewel tones from each drift's cell, and the shader's `irid`
  turns each petal toward a second colour (its own hue turned a third to a half of the wheel, whichever way lands further
  from green, its green capped) with the eye's angle to the sun, in thin-film bands that slide as the walker moves, with
  a soft specular sheen, after the prism gum's leaves.
- **In Xanadu** (`xanadu/xa_flora.gd`, off unless set): `KRATOR_XA_WILDFLOWERS=scatter|clusters|psychedelic`, or a layout
  and a palette (`clusters,iridescent`): a 60 m ring round the walker, laid again on a worker (`follow`) once the eye has
  gone 18 m, the same flowers wherever it is centred (the world grid's hashes). A ring costs about 1.6 to 2.4 s on the worker.

Shot: `tests/lplant/lplant_shots.gd --mode=flowers` (`--layout=clusters [--coverage=0.1] [--palette=psychedelic]`) (with --drawn), on the RTX lane. 

## The far field (2026-12-17)

`far_r` (0: none; Xanadu 400 m) lays the same fields on a coarser grid (`far_step`, 2.4 m) from the near ring's edge outward.
Each cell where flowers would stand is a flat patch on the ground, in the drift's colour: its mix averaged, a psychedelic
carpet's hue, or an iridescent cell's hue. `wildflower_far.gdshader` draws it as a stipple of round dots the drift's
density fills. The dots grow with distance so a far flower stays a pixel or two wide, and the edges are broken into
blotches. It fades in as the near ring fades out. On Xanadu the far field is 8.2k patches, laid on the same worker as the
ring.

**Legible at range (2026-12-18, the owner: "legible flower patches at this distance").** A stipple thinned three times over
(density, blotch, screen-door) read past 150 m as a tan haze, and the 400 m field never reached the next hillside. Now:
- two tiers: `far_step` (2.4 m) out to `far_mid` (200 m), then `far_step2` (6 m cells, 9 m patches) out to `far_r`
  (Xanadu 1 km): 10k patches in all;
- in a dense drift (`v_den` 0.45 to 0.8) past 90 to 220 m the dots swell to fill their cells, the blotches and the
  screen-door let go and the colour's saturation is spread 45% about its grey, so the drift is a sheet of its colour with
  a ragged edge; the thin scatter between drifts stays a stipple;
- a carpet's leading flower weighs four times in its far colour (twice read beige).
`KRATOR_WF_FAR_DEBUG=1` draws every far patch solid magenta, to see where the field lies.
