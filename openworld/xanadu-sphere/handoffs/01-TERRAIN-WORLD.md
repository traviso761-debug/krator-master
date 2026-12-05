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

## Settled

- **The compressed ground and Abora's lens** (the owner, 2026-12-04, relayed by the coordinator: "Abora looks good, we
  can proceed to next step of terrain build", judged on `far-abora-k30L95k4-eye-nozigzag.png`, commit 789996fba).
  - The overland ground is drawn at 1:30 under height version c. Each town's footprint stays 1:1 and rides with its seat
    (`hscale.py`).
  - Mount Abora is drawn through the lens set `k30L95k4`: a 9.5 km lens at 1:4 under version d, with a 1.6 km
    hand-over (`bake_strip.py` `ADOPTED_LENS`).
  - The far land round the patch is cast from the scale model's real heights through the same drawn-to-real map, at
    250 m (`bake_strip.py` `far_land`; check 7 and its negative). It is real terrain, not a painted backdrop.
  - The far skirt draws with `slope_soft` 6.
- **Next step: the compressed world in the open world (X1-C).** The bake, the town table, the rings, the trails, the
  floating origin and the far land all move to drawn metres:
  1. **The map.** A 2D drawn-to-real map for every place in the town table: each footprint 1:1, the gaps at 1:30, and
     Abora's lens. Checks, each with a negative: footprints exact, no fold or overlap, smooth seams.
  2. **The town table.** Each place gets its drawn x and z; the seats are unchanged.
  3. **The ground.** The drawn ground is baked through the map from the real bake, with water and rivers kept
     continuous.
  4. **The open scene.** `xanadu_open` streams the drawn ground; the floating origin and the far land are in drawn
     metres.
  5. **The trails.** The trails (step 4 above) are laid on the drawn ground.
  - **Done when:** `tests/xanadu_open_test.gd` is green on the drawn world (seams, rivers, collision under every town,
    rebase, held chunks). The Erehwon-to-Abora eye view in the open scene matches the strip's adopted shot. Shots at
    the four perf stops pass the ≥ 50 fps gate, taken on the RTX lane and inspected.

- **No town is held 1:1** (the owner, 2026-12-04): towns are continuous with the open world, as in Kenshi. Qiblai,
  Gihon and Erewhon go on the shrunk ground and are rebuilt on it; "the only city that's truly unshrinkable is Voth".
  `world_map.py` `HELD` is empty. The adopted world is 1:30 everywhere, with Abora's lens, anchored on Erehwon's point.
  The all-held world stays as the negative and the test of the machinery. `world_map.py --check` passes, each check with
  its negative.
  - Along every bearing from Abora past its lens band (37 km), the map is exactly 1:30. Across the bearings, the lens's
    2.75 km push stretches the land: 1:9.8 at 40 km, 1:14.3 at 75 km, 1:19.4 at 150 km, 1:23.5 at 300 km.
  - **At 1:30 the lake towns crowd together.** The nearest pairs, drawn: Phish-Mārkiṭ and Siṭāq 195 m apart, Nēṭ and
    Qōqō 245 m, Hoṭ-Bāṭh and Pāṭari 399 m, Malbari and Nēṭ 493 m. Towns there must be built small, or merged, or moved
    (02, the owner).
- **The first corridor: Erehwon, Theodiga, Qiblai** (X1-C steps 3 and 5 as a slice; `tools/bake_corridor.py`, output
  in `godot/data/xanadu-corridor/`, which is not committed and is rebuilt with `python bake_corridor.py --k=30`).
  - Target times (the owner): 20 min Erehwon to Theodiga, then about 15 min to Qiblai, walking at 6 m/s. Trails take
    grades up to 15%, and should be scenic with good views of the cascades and terraces.
  - The trail is a Dijkstra search on 20 m cells in 32 directions. Its cost rises with grade, is capped at 15%, adds a
    ford penalty, and is cut where the view is good. The trail is smoothed, graded as a bench (cuts and fills reported,
    bridges at river crossings), and carved into the ground.
  - The view score counts lines of sight within 2.5 km to cascades (weighted 4) and terraces.
  - `--check` passes everything except the target times.
  - **The times at k30, the approved world:**

    | Leg | Time | Length | Winding | Max grade | Cascades in view | Terraces in view | Bridges |
    |---|---|---|---|---|---|---|---|
    | Erehwon to Theodiga | 27.3 min | 9.8 km | 1.48 | 0.143 | 25% | 68% | 2 |
    | Theodiga to Qiblai | 17.5 min | 6.3 km | 1.31 | 0.143 | 0% | 94% | 9 |

    On the second leg, cuts reach 4.3 m (p95 2.8 m).
  - **The k tune (20 m cells, before the bench):** k20 31.8 and 23.5 min, k25 28.4 and 19.9, k30 26.4 and 18.1, k35 23.8
    and 16.2, k40 21.6 and 16.0. With the bench, k40 comes to 20.0 and 13.8 min. Meeting the owner's times means k of
    about 40 on this corridor, which would change the approved Abora world. **Settled: k30 stays** (the owner, 2026-12-04: "Keep k30"). The legs
    take 27.3 and 17.5 min, and the target times are not a check. Since the look pass below they take 25.2 and 17.9 min
    (the lakes' shapes moved the trails); `--check` pins those.
  - **Gaps the shots show** (RTX lane, inspected):
    - Few cascades: the model's rivers barely drop at the Theodiga Cascades, so the second leg sees none.
    - Terraces are only a mask (real slope 6 to 40%, near water and towns), not drawn yet.
    - The lakes are drawn as 2 km boxes, with square edges.
    - Steep faces draw pale, like mist.
    - Two viewpoints look up into a hillside.
    - The 4 m trail ribbon is large from eye height.
  - **The look pass (2026-12-05, the coordinator's list; shots on the RTX lane, inspected):**
    - **Lakes.** The index's lake records are the scale model's 2 km pixels as row runs. They are rasterized at 125 m real,
      rounded (a 700 m Gaussian), wavered, and kept where the ground is at least 0.5 m under the level. The land within 3
      cells stands just above the water, and the water is drawn 2 cells under it, so the shore is where the ground meets
      it. Check: under 35% of the shore lies on a pixel's edge; the box lakes' negative lies on them.
    - **Terraces.** Their ground's drawn slope is steep (median 0.67), so a tread is under a cell. The bake writes a terrace
      weight per cell (`corridor-k30-terraces.f32`). `es_ground.gdshader` draws the steps by height on `CUSTOM2.x`: green
      treads and dark dry-stone risers, 2.5 m a step. The weight is off by default, so no other world changes. The steps are
      colour, not geometry: up close a terrace has no relief.
    - **Pale steep faces.** The drawn slopes are about three times the real ones, so grassed hills crossed the scree and rock
      thresholds. A new `slope_shift` uniform (default 0) moves those thresholds; the corridor uses 0.15, with moss-dark
      rock. A real cliff (over about 45 degrees drawn) still draws as rock.
    - **Viewpoints.** Each trail view must see its target from 300 m to 2.5 km away, pitched -30 to +4 degrees. The first
      rule (the nearest target) is the negative.
    - **The trail** draws 2 m wide. The search keeps to 13% so the smoothed line stays under 15%: at a 15% search, the bench
      cut 7 m into Qiblai's last descent.
    - **Still open.**
      - A few small water patches in the middle distance keep straight edges (flat ground at the level).
      - The river carve leaves a serrated bank: its 3-cell channel shows as teeth.
      - The second leg still sees no cascades.

- **The drawn world in the open scene (X1-C steps 3 and 4, 2026-12-05).** `tools/bake_drawn_ground.py` bakes the adopted
  world whole into the region format `eh_region_ground.gd` streams, in `godot/data/xanadu-drawn/` (git-ignored, with the
  corridor's folder; rebuilt with `python bake_drawn_ground.py`, about 40 min on the CPU).
  - At 1:30 the sphere's X1 box (800 x 680 km real) draws as 32 x 28 km: six 16 km tiles at 16 m, and a 128 m wide layer
    60 km round them (the far land, the scale model's real heights through the same map).
  - The ground is the corridor's `Drawn` over the whole box, with the lenses' own heights (`Drawn.lens`, off in the
    corridor, so its bake is unchanged): Abora stands at 1,134 m, the strip's adopted 1,139 m. One level a lake (water is a
    plane; inside the lens a cell's own version varies it).
  - The real ground is the X1 tiles read once at 64 m (`xanadu-ground/real64.npz`), the wide layer where no tile is, the
    scale model past it or over the 9,000 m cap.
  - The water: 487 lake rows (64 m deep, a box a run of wet cells, at the lake's one level) and the 23 rivers at their drawn
    beds, 6 m wide. The X1 lagunas and becks are left out (a metre across at 1:30).
  - The rivers lie in graded banks (`World._banks`: a flat bed a cell either side of the line, then a 0.45 bank by the
    Euclidean distance; it only lowers). The corridor's 3-cell stamp, at 16 m cells, drew a toothed trench beside the river
    ribbon (Qiblai) and, where the averaged ground stands far over a river's real bed, a slot with walls (Theodiga). The
    check: the steepest 8 m step off a river, p95, under 1.5x the bank grade (0.53); the stamp's negative stands at 1.08.
    The flat bed is a cell wide: at 4 m the ground interpolated between cells stood over the bed, and `xanadu_open_test
    -- --drawn` failed its rivers (28 of 8,325 samples over bed + 1 m).
  - **Not yet re-run on the last bake** (the machine out of memory, the coordinator's stop, 2026-12-05): `xanadu_open_test
    -- --drawn` (20/0 on the bake before the banks; 19/1 with the 4 m bed) and the shots. Re-run both first.
  - The open scene's drawn mode takes the corridor's material (`slope_shift` 0.15, `slope_soft` 3, moss-dark rock), set in
    `_setup_world`: the first shots drew Abora's upper slopes and the valley sides pale.
  - Shots (RTX lane, inspected; `xs01-shots/drawn/` in the notes folder) were taken before the banks and the material: Abora
    from Erehwon reads as the adopted cone, the lakes' shores are a lake's. **Still to see:** a ring of small sharp peaks
    round the caldera rim (the lens's hand-over drawing the rim at 1:4 heights), and the rivers after the banks.
  - The places: each one's drawn point and ground in `index.json` "towns"; no town's own bake is blended (none is held).
  - `xanadu_open.tscn -- --drawn` streams it; `tests/xanadu_open_test.gd -- --drawn` runs every check on it, Erehwon's
    station check replaced by every place's (its drawn point on its recorded ground). The X1 run is unchanged.
  - **Not yet:** the terraces' weight (the region's chunks carry no `CUSTOM2`), the trails laid on it (X1-C step 5), the perf
    gate at the four stops, the grass and flora (step 8), and the towns (02 mounts them at the drawn points).
  - A 16 m cell is coarser than the corridor's 10 m: the river carve is a 48 m channel.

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
