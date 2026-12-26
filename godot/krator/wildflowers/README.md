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
- **Pastel** (`palette: "pastel"`, style 1 — **Oidong Valley**): pale high-value low-saturation mixes (`blush`, `powder_blue`,
  `lavender`, `primrose`, `peach`, `pearl`), softer throat-to-tip shading and gentle daisy/poppy eyes.
- **Opalescent** (`palette: "opalescent"`, style 2 — **Opal Valley**): pearlescent `milk_aqua`, `nacre_rose`, `opal_violet`,
  `harlequin_blue`, `fire_opal`, and `pearl_opal` with view-angle thin-film play-of-colour cycle (`EMISSION = 0`, strictly
  surface `ALBEDO`, zero night/dusk self-glow). Far patches encode negative `INSTANCE_CUSTOM.a` so `wildflower_far.gdshader`
  applies matching gentle nacre sheen at range.
- **Spatial mixing & floating origin (2026-12-20):** optional `palette_fn(x, z) -> String` selects palette per flower (empty
  skips) and `active_fn(at, reach) -> bool` short-circuits rings outside active biome masks; `_sync_origin()` keeps
  `stream_origin = -global_position` across floating-origin rebases, and `settle_at(p_centre)` rebuilds synchronously after
  camera jumps.
- **Default biome wiring (`!= "0"`):**
  - `KRATOR_OIDONG_WILDFLOWERS`: pale `"pastel"` clusters in `oidong.tscn` (`longsong`, `cataract`; skipped on `highrift`
    `mirror`, clear of Longsong Monastery, rivers, lakes, terraces, cliffs, and snowline), `biome_testbed.tscn --biome=oidong`
    (guarded by `world_root.get_node_or_null("Terrain") != null` so `xa_oh_sites.gd` never duplicates), and `xanadu_open.tscn`
    (via `XaOH.oidong_weight`, excluding High Rift's dry axial steppe).
  - `KRATOR_OPAL_WILDFLOWERS`: `"opalescent"` clusters in `biome_testbed.tscn --biome=opalvalley` (clear of glacier ice
    tongue, water, and steep cliffs) and `xanadu_open.tscn` (via `XaOpal.weight`, thinned on the glacier end).
- **In Xanadu** (`xanadu/xa_flora.gd`): general Xanadu stays off unless `KRATOR_XA_WILDFLOWERS=scatter|clusters|psychedelic`
  (or `clusters,iridescent`) is set; Oidong Valley's pastel and Opal Valley's opalescent carpets run automatically on their
  own masks via `active_fn` + `palette_fn`, laid on a worker (`follow`) once the eye moves 18 m.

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

**Out of rows (2026-12-25, the owner: "fix grid look everywhere").** From above, a slope of flowers showed the cells it is laid on: round discs of one
size in ruled rows. Two faults in one:
- every patch stood at its cell's middle, all alike. Each now stands anywhere in its cell, in its own size (1.4 to 2.9 cells, small ones the most),
  longer than wide, turned its own way, and `wildflower_far.gdshader` gives it an outline of its own (`ragged`);
- **the dice in the shader ran out of digits a few kilometres from the map's middle** (`fract(p * 123.34)` of a large number is 0): every blotch and
  every dot's place came out the same, so the patches were plain discs and the dots stripes. The cells are wrapped (mod 2048) and thrown with small
  numbers now (`rnd3`). The dots also grew evenly with the distance, which made the whole pattern swim as one walked; they double their size at
  set distances instead.
The far field shows as much colour as before (measured from above, from the side and near). `--flower-rows` draws it as it was.
Look at it where it lies in the world, not at the origin: a bench at (0, 0) hides the second fault.

**As plants (2026-12-25, the owner: "wanting to get every place up to the quality of the hero slice").** On foot the carpets were ruled beds: crossed cards
at even distances with nothing at the foot, up to a drawn line. Now, unless the run says `--old-flowers`:
- a flower is a plant (`flower_plants.gd`): up to six stems from one root, each with its own height, bend and head, a bud, leaves at the foot; the
  four forms and all the palettes are the same. In the round for the first ten steps (222 to 393 triangles), a square a head after that (26 to 30);
- a carpet thins out toward its edge, where the last ones stand small and by themselves, and the leaves run a little further than the flowers;
- they take the sun and the sky as the grass does (`shaders/lib/wildflower_plant.gdshaderinc`), so a carpet has a lit and a shaded side.
Tests: `tests/lplant/flower_plants_test.gd` (headless); `tests/lplant/flower_studio.gd` shoots a carpet by itself, from the foot to the far side.
