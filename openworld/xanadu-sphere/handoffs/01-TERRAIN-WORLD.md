# Xanadu sphere 01: terrain and the streamed world

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Hand back to the master, never straight to integration.
Milestone **X1**.

## Goal

The sphere streams at **settlement grade** from Erehwon's lake to the Opal valley, at the level of the Eastern
Highlands open world and the Oidong valley: ring-streamed ground with collision, the lakes and rivers, trails, and a
**town table** that 02 mounts towns from. It replaces today's 2 km/px ArrayMesh in `godot/xanadu_sphere.gd` near the
player (keep the coarse mesh as the far land).

## Read first

- `godot/HANDOFF-EHIGHLANDS-OPEN-2026-12-03.md`, `godot/ehighlands_open.gd`, `godot/krator/eh_region_ground.gd`,
  `eh_sampler.gd`, `ehighlands_trails.gd`; `biomes/ehighlands/tools/bake_region_ground.py`, `bake_region_trails.py`.
- `openworld/oidong-highrift/README.md` ("The Godot-native valley"), `tools/valley_land.py`, `bake_valley.py`,
  `valley_passes.py`, `valley_places.py`; `godot/oidong.gd`, `godot/esper/es_ground.gd`.
- `godot/krator/world_stream.gd` (the floating origin), `GODOT-PLAN.md` M7-M9, `godot/PERF-road.md`.
- `openworld/xanadu-sphere/tools/export_godot.py`, `godot/xanadu_sphere.gd`, `krator/xanadu_sphere_populator.gd`.
- `settlements/xanadu/STACK-PLAN.md` sections 3, 6-8 (regions, S4 ground layers, the `xanadu` route and its stops).
- `.claude/skills/godot-worldbuilding/references/pitfalls.md` sections 9, 10, 14, 17, 19.

## Owns

`biomes/xanadu/tools/bake_region_*` or `openworld/xanadu-sphere/tools/bake_*` (pick one and say so), the
`godot/data/xanadu-ground/` bake (git-ignored: name where it lives, rule 10.1), `godot/xanadu_open.gd` (or extend
`xanadu_sphere.gd`: the master decides), `krator/xa_region_ground.gd` if the EH streamer needs a sphere variant, the
town table, `tests/xanadu_open_test.gd` and its perf probe.

## Steps

1. **The extent and the box.** From D1: which subregions get settlement-grade ground now (Xanadu, the lake, the
   provinces, Opal, Godshearth, the Twins) and which stay coarse (the Catch, High Rift). Oidong already has its own
   native valley: join to it, don't rebuild it.
2. **The ground bake.** Reuse Guari's `bake_ground.py` as the EH bake does: 16 km tiles at 16 m, priority flood,
   resumable, `--box`, at most 5 workers. Blend each town's own bake in so seats match exactly (EH: Guari's seat to the
   centimetre). Xanadu's lake sits at -520 m and the Lower Lake near -1,685 m: check the flood treats the caldera and
   the Rift drop correctly, with a negative.
3. **Water.** The lakes (Erehwon's, the Lower Lake, Opal's at +1,231 m), the Ālph, the Qol Siṭrīm, Bīruk al-Ghaym,
   Nahr ash-Shalālāt and its fall at Cataract-Foot (864,1594); on core/water and KCOAST as the sphere already does.
4. **Trails and roads.** The five routes of `export_godot.py` and the roads of `PROPOSAL-XANADU.md` §6 (Erehwon-Qiblai
   with its 56 km tunnel, Erehwon-Theodiga, Qiblai-Strongbow, Strongbow-Longsong, the barges Kirstabal-Qiblai and
   Erehwon-Thalaba). Least-cost trails in a corridor as `bake_region_trails.py`; cairns and shrines on the crests and
   passes (shrines are 04's pilgrim stops: leave a hook).
5. **The floating origin.** The sphere is 1,160 × 886 km; EH's native lineage has none (towns 150-300 km out step
   1.5-3 cm). Add `world_stream.gd`'s rebase (every 4 km) to the ring streamer, with a test that a walker 400 km out
   doesn't jitter.
6. **The town table.** One record per place: id, pin (from the scale model: D8), seat height, mount radius, which
   scene or kit builds it, and its sim id. 02 reads it; 03 and 04 key their records on its ids.
7. **Streaming and perf.** Chunks on worker threads with per-chunk locals (EH's lesson: shared packed arrays cost 10×);
   collision, lakes and ribbons a few per frame; the coarse sphere as the far land; load time under EH's 34 s.
8. **Flora and grass.** `ov_flora` belts and the testbed sward; the masks of STACK-PLAN §7 (paddies, terrace risers,
   roads, footprints). Stream the Xanadu ranges, descent and gills stations the populator leaves out today.

## Done when

- `tests/xanadu_open_test.gd`: no step at ring seams; water falls all the way down every river; collision under every
  town in the table; the floating origin holds at 400 km; at most N chunks held; each check with a negative.
- The perf probe on the RTX lane (`KRATOR_GL=gpu`) holds ≥ 50 fps at the `xanadu` route's four stops; shots at the
  three hours, inspected.
- A ground or pin change the scale model needs is sent to the map-edit session as a proposal (coordinates, reason),
  never edited here (rasters don't merge).

## Open follow-ups

- **The wide layer's 9,000 m cap** (coordinator, 2026-12-04; not yet done). `bake_xanadu_ground.py` clamps the X1 wide
  layer at `XG.H_HI = 9000`, but the scale model's north-west massif reaches 17,715 m real. The strip's far land
  (`bake_strip.py` `far_land`) works around this by taking the model's own heights wherever the wide layer sits at the
  cap. The sphere's own ground still draws a flat-topped massif there. Lift the cap, or carry the real heights through
  the wide layer, then re-run `bake_strip.py --check`: check 7's negative must still catch a capped massif.
- **Coarse triangles and the slope blend.** On any ground drawn at 250 m or coarser, the shared ground's scree and rock
  threshold (`slope_soft` 2) draws a white sawtooth stripe where its contour crosses the triangles. The strip's far skirt
  uses its own material copy with `slope_soft` 6 (`xanadu_strip_shots.gd` `FAR_SLOPE_SOFT`). The sphere's coarse far
  land will need the same when it takes this material.

## Hands to

02 and 03: the town table. The master: the bake's location, the perf numbers, the knowledge sweep (EH and Oidong
pitfalls met again go into `godot-worldbuilding`).
