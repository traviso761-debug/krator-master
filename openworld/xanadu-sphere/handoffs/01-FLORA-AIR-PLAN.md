# Xanadu sphere 01: flora, air, wind and weather, and the Godot polish (plan)

The owner, 2026-12-07: "work on getting flora into the terrain, implementing volumetric weather and wind effects, and full,
carefully planned godot polish, with the goal of a slightly dream-like landscape. write a plan before initiating. Oidong and
Mav's refuge are the gold standards in this regard."

This is 01-TERRAIN-WORLD.md step 8 (flora and grass, not done) plus the sky and air no hand-off names. Weather across the
sphere is 08-ECOLOGY-WEATHER.md's (X7): this plan wires the shared weather host into `xanadu_open` and tunes Lake Erehwon's
look under it; 08's cells plug into the same host and replace the local defaults, so nothing is built twice.

## Where it starts

`godot/xanadu_open.gd` draws the drawn ground, the lakes and streams, the trails, and the shot batch, and nothing else:
no flora, no grass, no KratorAir, no weather. Its sky is esper.gd's default (cover 0.06, 9.5 h), and its fog density is on
the `air` key, which no one reads, so it runs at 0.00011. It has no volumetric fog, no volumetric clouds and no aerial
perspective. The perf gate (`tests/xanadu_open_perf.gd`) is 50 fps at frame-time p50 on the RTX lane.

## What "slightly dream-like" means here (to confirm with the owner's eye at P0)

These are the looks the two standards get right, taken as targets:
- **Air you can see.** Distance falls into a soft blue-gold haze (aerial perspective). The far rim of the caldera reads as
  layered silhouettes, not detail. Morning mist lies on the lake and in the valley mouths and burns off by mid-morning.
- **Light with body.** Low sun throws shafts through the haze and the canopy (Mav's volumetric fog, its energy rising at
  low sun). Highlights bloom softly, never clip (AgX, glow capped at 5.5).
- **Everything breathes.** One wind field moves grass in travelling waves, crowns in slower sway, cat's paws across the
  lake, cloud shadows drifting over the rim, mist drifting. Pollen and seed motes hang in the light.
- **A gentle palette.** Pastel greens and ochres, warm highlights and cool shadows, blacks lifted a little. Saturated
  only where life is (orchards in flower, the terraces' green).
- **Not:** fog that hides the land (Oidong's first looks were judged at a fog too thick), heavy DOF in play, or anything that
  costs the 50 fps gate.

## Phases (each ends with RTX shots inspected, every new check with a negative, then a commit)

**P0. Reference and baseline.**
- Shoot Oidong and Mav's Refuge (Mav's is on `main`: `git show main:godot/mavs_refuge.gd`) at three hours (7.5, 13,
  18.5) from comparable eye heights, next to the drawn11 Xanadu views at the same hours. That gives a side-by-side reference
  sheet in the notes folder.
- Measure the perf gate now, for the budget.
- Write down the target look in numbers (haze distance, fog density per hour, grade) before tuning anything.

**P1. The air (cheap, and it sets the stage for flora).**
- Fix the fog key: top-level `fogDensity`, as Oidong does.
- KratorLook "high" tier (the low tier stays on the Arc lane). Aerial perspective on. Volumetric fog to Mav's settings,
  with its length kept under the shadow distance and its energy and albedo following the sun.
- Volumetric clouds ("volumes") at a cloud base over the caldera, with cloud shadows.
- KratorAir's valley mist on Lake Erehwon and the valley mouths at dawn, fading by about 10 h, and FogVolumes over the water.
- Check: the haze at 5 km is between two bounds (negative: no fog; and fog thick enough to hide the far rim).

**P2. Flora.**
- `godot/xanadu/xa_flora.gd` on `erehwon_vale/ev_flora.gd` (the Xanadu library, its 38 species and zones), not a new
  placer.
- The bake writes a flora class per 16 m cell on the drawn tiles (`flora.png` beside the tiles, plain data). It comes from
  height, slope, distance to water and the wet field, the terraces' farm rings, the towns' footprints, and the trails and
  rivers:
  - lakeshore reeds and willows;
  - parkland on the gentle shore;
  - dense broadleaf forest on the valley walls;
  - orchards and mulberry, tea and saffron near the towns whose trade they are (the town table's `make`);
  - pine on the high rim;
  - grass, scrub and scattered trees on Abora's flanks;
  - a bare crater rim, and reeds round the crater lake.
- Keep-outs: water, trails, footprints, terrace risers, slopes over the species' limit and cliffs (feedback: no trees on
  cliffs).
- Trees within about 1.5 km, as hash lattices round the camera (KRand by cell), so placement never depends on draw order.
  Ground clusters to 200 m.
- Grass: `KratorWorldGrass` rings, masked off roads, water, footprints and paddies.
- On a rebase, `flora_root` moves with the floating origin.
- Checks:
  - no tree on water, trail, footprint or cliff (negative: the mask off);
  - every tree's foot on the drawn ground mesh within 0.3 m (negative: lifted 2 m);
  - each zone's density in its band;
  - the perf gate.

**P3. Wind and weather.**
- One wind field: the Atmos `atm_wind`/`atm_time` globals drive grass waves, crown sway, the lake's ripples (cat's paws as
  travelling gust bands), cloud drift, mist drift and motes.
- Gusts come as slow fronts crossing the caldera, so the whole landscape moves together.
- Weather host (`atmos_wx_host.gd`): clear, haze, mist, rain and storm.
  - WeatherFx rain box and lightning.
  - Wet ground, and rain rings on the water.
  - The fog's density per weather follows Mav's table.
  - `--weather=`, with clear plus a morning mist as the default.
- 08's sphere-wide cells take over the host later.
- Checks: the wind's phase moves the grass and the water together (negative: wind zero); the rain stops at roofs.

**P4. The dream-like polish.**
- Grade: AgX, contrast about 1.15, lifted blacks, a warm-highlight and cool-shadow split.
- Soft glow on water specular and sun-lit haze. SSAO and SSIL to Mav's values, and SSR on the lake.
- Pollen and seed motes in the light near the camera, petal drift downwind of the orchards in flower.
- Shafts over the lake at the low sun.
- Night: a moonlit haze, stars, the towns' lamps glowing through mist.
- Six keyed hours: dawn mist, morning, noon, golden hour, dusk, night. Each is tuned against the reference sheet,
  one shot per meaningful change.

**P5. Perf and tiers.**
- The 50 fps gate at the four route stops and three hours on the RTX lane, with flora and weather on.
- LOD and visibility ranges tuned.
- The Arc low tier keeps flora and drops volumetrics.
- Test: `xanadu_flora_test.gd` (the P2 checks, headless where possible).

**P6. Hand-off.**
- 01-TERRAIN-WORLD.md step 8 marked done, with the numbers.
- The pitfalls learnt go to the godot-worldbuilding skill.
- The reference sheet goes to the notes folder.

## Rules this keeps

- GPU work only under `harness.py lock --lane rtx` with `KRATOR_GL=gpu`, one job at a time; looks only from inspected
  RTX shots.
- Bakes only with 16 GB of commit memory free.
- No `tools/scale-model` edits, no push, merge or publish.
- Commits with `tools/commit.py -F` on this branch, staging only these files.

## The owner's answers (2026-12-07)

"go ahead with the plan, painterly, clear with morning mist; whole xanadu sphere, we may tune it for subregions".
- **Painterly.** A softer, more pastel grade and stronger bloom than Oidong's realism.
- **Default weather:** clear, with morning mist.
- **Scope:** the whole sphere. Sky, air and grade are one sphere-wide look (`godot/xanadu/xa_look.gd`), with per-subregion
  overrides (a table keyed by region) left open for later tuning.

## The questions as asked

1. How dreamy: realistic light with generous haze (Oidong), or a step further toward painterly (a softer, more pastel
   grade, stronger bloom)?
2. Default weather: clear with morning mist on the lake, as proposed?
3. Should this session also own the sky and grade for the whole sphere, or only the Lake Erehwon scene (`xanadu_open`)?
