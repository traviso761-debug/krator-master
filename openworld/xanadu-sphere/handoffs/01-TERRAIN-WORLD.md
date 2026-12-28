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

- **The world is drawn at 1:20** (the owner, 2026-12-08, on the 1:30 and 1:20 shots side by side from Erehwon, Qiblai,
  Theodiga and Abora, `xs01-shots/scale/pairs`: "let's do things in 1:20"). `world_map.K` is 20 and every bake takes it.
  The hand-placed points in the scene frame (Lake Theodiga, the fill and meander boxes, the dam's axis) were carried
  from 1:30 through the real ground, and so were `bake_drawn_ground --check`'s (Lake Qiblai's flood seed, its bite, the
  Ālph's axis, Qiblai's lookout: 2026-12-09; the flood seed is a bake input, and at its 1:30 point Lake Qiblai's bite
  stayed dry). The sim's `travel.compress` is 20 on the travel-pace branch (claude/travel-pace-1to20-a9cfab: a 60-minute
  day; the Erehwon ferry's round is 118 real minutes at 1x). The 1:30 bake is kept beside it (`--k=30 --out=xanadu-drawn-k30`).
- **Lake Erehwon's south rim** (the owner, 2026-12-08: "taller perpendicular ridges rising toward a parallel one
  forming the south caldera rim"): `bake_drawn_ground.py` `_south_rim` raises spurs every 850 m of shoreline, each running
  straight out from the water, rising to a crest about 2.6 km back, and fades them out round Erehwon's seat, rivers and
  trails over wide eases. A first pass took the spurs from the rim valleys' cut; those cuts are bowls, and on the
  shaded map the spurs came out as round pockmarks, with grooves where the fades were narrow. The rim's ponds: one whose
  banks rise evenly is raised whole; one the rim tilts (banks over `RIM_POND_TILT` apart) is drained and rises with the
  ground (453 of 480: raised whole they stood as perched pools up to 78 m over a bank).
- **The rivers at 1:20** (`krator/xa_region_ground.gd`, `tests/xanadu_rivers_test.gd` 10/10): after the carve each river is
  walked again on the carved ground (its bed under the lowest ground upstream and 1 m under its banks), an outlet that
  doubles back along its river joins it, a cascade's banks rise at 1.5 times its fall, and the gullies are not cut again
  under a channel. The bake cuts its channels once more after its last pass.
- **The Great Cataract at the Oidong scarp** (the owner, 2026-12-09: "we may have lost the steep waterfall+cascade", then
  "let's see how 260m looks"): the drawn bake left the table's edge a smooth slope at Keb Riwā (xd.river.17), so
  `godot/xanadu/xa_oidong_sites.gd` reshapes it at load, before the rivers' beds: the lip where the river's ground first falls
  250 m in 600 m (scene 18445, 8075 at -97 m: the table's real edge, 590 m above the model's lip on the drawn slope); the
  scarp (`xa_region_ground add_scarp`: the ground under the lip's height that the plain reaches drops 260 m, the slope below
  eased to the plain, fading 1.0-1.7 km out); the cauldron (`add_step` with near-sheer walls, `flank_k` and `rough`); the
  face laid as flow-banded basalt in front of the heightfield's cliff (a 260 m drop over one cell shades in streaks); the
  pool a laguna at -357 m; the water `oidong/ov_cataract.gd`'s. Open: the face reads as a dam wall up close (its relief and
  beds are faint), its ends stop short, the pool reads as a slab, the curtain is mostly mist; **Strongbow** (`sfgtxw10kr`,
  scene 18389, 7440 on a spur 575 m south of the axis) is not drawn yet: its records disagree on its height (SITES.json a
  3,100 m lift, `godot/strongbow.gd` a 640 m face) and it belongs in this cliff. An outlet's line from its lake to a river's
  source no longer crosses ground over the lake (`_outlet_clear`): the scarp set Jeḍ Ḍrāi's source level with the pool 440 m
  off, and its bed cut a 350 m trench whose banks lowered Strongbow's point 35 m.
- **The trails arrive at Theodiga's Gate Square** (the owner, 2026-12-09): `bake_corridor.theodiga_arrival` reads the square
  from `godot/data/theodiga/town-laid.json` by landmark id (`th.town.square`, the outer kora's nearest point; the Silt Road's
  head the fallback, never the Salvage Road's) and sets it down through the dam's frame, its constants read from
  `xa_dam.gd` and `xa_region_ground.gd`. The Erehwon leg is routed into it round the town's lots (`arrive`), its end pinned
  to the kora's height (`bench(pin=)`); the Qiblai leg starts on its last 500 m. Near a lot the bench is not cut
  (`carve_bench(skip=)`): the town stays on the ground it was laid on. `leave_steep` routes again on a 64 m grid any stretch
  whose bench cuts or fills over 6 m or crowds its own switchback (within 40 m, over 3 m apart in height), and the benches
  are carved again after the last ground pass. The walks: Erehwon-Theodiga 18.9 km (52 min at 6 m/s), Theodiga-Qiblai
  22.4 km (62 min, winding 3.3: the crowding re-route wound 5.8 km of it). `--check`: all pass.
  **Since 2026-12-27 the trails' lines are kept** in `trails.json` and arrive at the Silt Road's head: the town was laid again on
  2026-12-17 and Gate Square lies 300 m under the plateau's rim. All of the above holds for a bake at another scale, which has
  no lines (`../PLAN-TERRAIN-ROLLOUT.md`, T6).
- **God's Hearth in the open world** (the owner, 2026-12-09: "gods hearth once we have xanadu rebaked"; on Opal Valley's
  pattern, `godot/BIOME_OPENWORLD_HANDOFF.md`): its mask baked by `bake_biome_mask.py` (`godshearth.{json,png}`, 1:20).
  - `godot/xanadu/xa_godshearth.gd`: the mask, a 400 m dithered border, and the soil's heat (the floor's fissures plus each
    hot pool the stations place), which sets the trees: none over 62 C, the climax hearths from 26 C, the ghost fringe from
    10 C, Xanadu's own on the cool rim. Its prototypes are the station's own (`gh_hearth_flora.gd`), hooked into
    `xa_flora.gd` as Opal's are.
  - `godot/xanadu/xa_godshearth_sites.gd`: each of the five stations built by its own builder, `gh_station_look.gd
    apply_station`, in place on the drawn ground through a sampler on the region (rule 8). Its pools are not dug: the
    station seats its discs and aprons on the ground it reads. `--no-gh` leaves it out.
  - `godot/tests/xanadu_godshearth_test.gd` 18/18, each check with a negative. RTX shots in the coordinator's notes,
    `xs01-shots/k20/gh-*.png`.
  - Five stations' hearth trees, each its own node with the bark and foliage shaders' instance uniform, overflowed the
    global shader variables' buffer: `project.godot` now holds 262144 slots (4x the default).
- **The runtime's cuts against the baked trails and places** (found when the 1:20 corridor first laid trails): the
  Theodiga fill keeps 150 to 400 m off every recorded place; a corridor trail rides up where the run time raised the
  ground over it (`xanadu_open.gd _build_trails`); a river's carved bed wins under a trail's bench (it fords).
- **The Opal glacier cave's colliders**: the station's builder makes trimesh ones; `xa_opal_sites.gd` replaces them
  with convex decompositions (walking into the cave on them is not checked yet).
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
  `world_map.py` `HELD` is empty. The adopted world was 1:30 everywhere (1:20 since 2026-12-08: see above; the numbers
  below are the 1:30 world's), with Abora's lens, anchored on Erehwon's point.
  The all-held world stays as the negative and the test of the machinery. `world_map.py --check` passes, each check with
  its negative.
  - Along every bearing from Abora past its lens band (37 km), the map is exactly 1:30. Across the bearings, the lens's
    2.75 km push stretches the land: 1:9.8 at 40 km, 1:14.3 at 75 km, 1:19.4 at 150 km, 1:23.5 at 300 km.
  - **At 1:30 the lake towns crowd together.** The nearest pairs, drawn: Mingal-Mējar and Chāph-Phlēl 195 m apart, Wēning-Mūn and
    Milk-Pāradāis 245 m, Māiti-Phāuntan and Plēzhar-Dōm 399 m, Phlōting-Hēr and Wēning-Mūn 493 m. Towns there must be built small, or merged, or moved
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
  - On a cascade (a river falling tens of metres in a few cells, as the Barāiṭ into its lake) each line cell takes the
    lowest bed within two cells along it: the ground interpolated between cells stood on the bed upstream (2 of 8,325
    river points over bed + 1 m, 2026-12-06).
  - **The banks reworked (2026-12-06, from the RTX shots):** three faults, one under the other.
    - The 600 m reach cap stood as a cliff hundreds of metres tall wherever the cut ran past it (the grey wall with a
      toothed top at Theodiga and over the Theodiga-Qiblai valley).
    - Each cell's bank was graded from its nearest line cell's bed: fans of creases and a toothed rim wherever the
      nearest cell changed along a falling river.
    - Under both, the beds lay hundreds of metres under the drawn ground: a cell's 480 m of real ground averaged fills a
      real gorge, while the bed is the gorge's own.
    - Now (`World._seat_beds`, `World.bank_envelope`): each bed is held to at most 8 m under the drawn ground along its
      line and kept falling (a running minimum). The bank is the lower envelope of every line cell's cone (a min-plus
      propagation over 16 neighbours) run until it meets the ground. Its grade is 0.45 within 64 m of the water and 1.5
      past it, near the world's own steep ground; at one grade the cones planed a deep valley's sides back to 24 degrees
      over hundreds of metres, quarry faces in the hillshade.
    - The new check: no cliff at a valley's rim (river cross-sections out to 400 m, the steepest 16 m step p99 no steeper
      than 1.25x the world's own p99 slope: 1.81 against 2.52; the negative, a 60 m step 200 m out, 4.58).
  - **The trails (X1-C step 5, 2026-12-06):** the corridor's two routes (`corridor.json`, the same k and frame) benched on
    this ground (`bake_corridor.bench`, the bench widened to 12 m: a 6 m one falls between 16 m samples) and carved
    (`carve_bench`); where a bench's fill crossed a river the channel and its banks are cut again within two cells of the
    bed (the trail bridges it; the fill past it is the abutment). Index "trails": `{id, from, to, w, pts [[s, t, h]], walk}`.
    Erehwon-Theodiga 9.1 km, 25.2 min at 6 m/s, max grade 0.143; Theodiga-Qiblai 6.4 km, 17.9 min, 0.143; six bridges.
    `xanadu_open --drawn` draws a 2.8 m tread on the bench and, where the ground falls a metre under the profile, a plank
    deck on posts down to the ground.
  - **The terraces:** `bake_corridor.terrace_weight` (off the water, the shore and the benches) written per tile as
    `t_I_J_t.z` (u8, the climate grid's 32 m samples), index tile `"terraces": true`. `eh_region_ground.gd` reads it only
    when that flag is set and puts it in the chunks' `CUSTOM2.x`, which `es_ground.gdshader` draws as terraces; the Eastern
    Highlands' bakes carry no flag, so their chunks are unchanged.
  - **Checked on the last bake (2026-12-06):** `bake_drawn_ground --check` all pass; `xanadu_open_test -- --drawn` 25/0
    (with the trails and the terraces reaching the chunks: 11,637 vertices over 0.5 round the start), 18/0 on X1; the perf
    probe on the RTX lane 12 of 12 stops and hours at 115 to 205 fps (`xs01-shots/drawn4/perf2`). Shots (RTX, inspected) in
    the notes folder's `xs01-shots/drawn4`: Abora, Theodiga, Qiblai, the trails, a bridge, the terraces.
    - Still to look at: the Theodiga-Qiblai trail runs inside the Ālph's channel for about 300 m (the corridor routed it
      along the river line), drawn there as a deck on posts, a boardwalk; a slight scallop along a bank where the 0.45
      grade meets the 1.5; the terraces' risers shimmer where they bunch on steep ground seen from afar.
  - **The ring of sharp peaks round Abora (looked into, 2026-12-06): not the lens's hand-over.** The lens's height band
    ends 2.8 km out (drawn), while the steep ring stands 3.3 to 4.2 km out, on real ground 17 to 40 km from the caldera.
    There the map squeezes 1:13 to 1:30 radially but only 1:5 to 1:9 round, the price of drawing the core at 1:4: real
    ridges are drawn at the world's slopes (version c, x5.5 at 1:30) but packed radially. Tying the lens's heights to the
    map's local scale (the Jacobian's smaller singular value) made the ring taller, not smoother (max -3 m against -149 m,
    p99 slope 2.4 against 1.6), and was taken out. A softer ring is a choice for the owner: a gentler height version in
    the squeezed band, or a wider lens band.
  - The open scene's drawn mode takes the corridor's material (`slope_shift` 0.15, `slope_soft` 3, moss-dark rock), set in
    `_setup_world`: the first shots drew Abora's upper slopes and the valley sides pale.
  - Shots (RTX lane, inspected; `xs01-shots/drawn/` in the notes folder) were taken before the banks and the material: Abora
    from Erehwon reads as the adopted cone, the lakes' shores are a lake's. They showed a ring of small sharp peaks round the
    caldera (below) and the rivers' slots and trench (fixed by the banks).
  - The places: each one's drawn point and ground in `index.json` "towns"; no town's own bake is blended (none is held).
  - `xanadu_open.tscn -- --drawn` streams it; `tests/xanadu_open_test.gd -- --drawn` runs every check on it, Erehwon's
    station check replaced by every place's (its drawn point on its recorded ground). The X1 run is unchanged.
  - **Not yet:** the grass and flora (step 8), and the towns (02 mounts them at the drawn points).
  - A 16 m cell is coarser than the corridor's 10 m: the river carve is a 48 m channel.
- **The gorge below the dam** (2026-12-15, `456842ad5`): the canyon walls meet the floor in a fillet (`_dam_foot`,
  `DAM_FILLET` 16 m or 5.5 x the wall's lean), the brink in a smooth minimum (`DAM_BRINK` 24 m), and below the dam the
  sheer step past the toe leans back with distance (`DAM_RUN_MIN`, `DAM_RUN_K`). The grid runs oblique to the dam's
  frame, so a hard corner drew as teeth. `xanadu_dam_test` checks the bend across the foot (at most `BEND_MAX` 4.5 m per
  4 m; 4.12 measured, smooth in the RTX shot; before the fix 280 m) with a negative at the dam's face. A stepped shadow
  stays on the wall: it is the dam's own terraced face, not the ground. Shots: `xs01-gorge-shots/` in the notes folder.
- **The towns' cut keeps the rivers' beds** (2026-12-15, patch by xs01, committed on `claude/theodiga-province-6f9ec8`):
  `_carve_h` runs the towns' cut after the rivers; within `RIV_BED_KEEP` (10 m) of a river's line the world's ground is
  kept, and past it the channel is cut through the town's ground (`town_keep_beds`). `xanadu_rivers_test` checks it
  with a negative. Every later stamp must keep the beds the same way.

## Open follow-ups
- **A tighter gorge bend** (2026-12-15): `BEND_MAX` 3 m would need a fillet about 20 m wider each side of the floor.
  Not needed while the shot reads smooth.

**The open issues, fixed and baked (2026-12-06, second round).** `bake_xanadu_ground --wide-only` and `--index-only` (X1),
`bake_drawn_ground` and `--check` all pass, `bake_strip --check` all pass, `xanadu_open_test -- --drawn` 25/0 and X1 18/0,
the perf probe 12 of 12 on the RTX lane at 93 to 176 fps (115 to 205 last round; the machine was shared with the
integration session's Godot tests, cause not pinned), shots (RTX, inspected) in the notes folder's `xs01-shots/drawn5`.
Found on the way: the shores, graded before the trails, dug a hollow 100 m deep across the Erehwon-Theodiga trail's line
(its cut and fill p95 34 m), so the bake grades them after the trails, never under a trail's bench and spur
(`trail_floor`); real_h tests the tiles' cap at the tiles' top (tested at the wide layer's new top alone, a capped
massif went through as a 1,218 m flat with 700 m walls); check 12 takes the drawn lakes, out to 100 m (below).
- **Why check 12's band is 100 m.** It is meant to catch a wall at a shore: the land the shore pass grades, a beach for
  48 m and then 1.5. At 200 m its worst "shores" were ponds of one to five cells whose ring reached natural hillside
  192-197 m out, 76 m under the shore cone, which the pass rightly leaves alone (2.58 there; 0.57 and 0.56 at 100 m).
  On the old ground round Girin and Barait's lake (a small box, before and after the pass): 100 m 2.99 before, 2.30 after;
  200 m 2.63 before, 2.43 after. The narrower band tells a walled shore from a graded one three times more sharply.
  Every lake with 20 cells of shore counts (351): at the 200-cell minimum the ponds fell out of the 100 m band (23
  measured), which was looser, and is fixed. The check took the X1 lagunas for lakes at first (no water drawn).
- **The third round (2026-12-06, the owner): no long steep shore, and Lake Erehwon's rim as Atitlan's.** "It's ok for a
  lakeside hill or mountain to have steep shores but we shouldn't have long stretches of steep shore"; "the coast of the
  lake should read as Atitlan-like: a base volcanic flows in a caldera, eroded by rain into demi-discrete valleys
  descending to the coast; the lake towns will be nestled in these valleys and higher/rougher terrain lies between them".
  - *Measured first:* a shore edge cell is steep where its land 24-300 m out holds a face over 1.0 (p75); stretches are
    8-connected (`steep_shores`). Before: 17% of the shore steep, 71 stretches, the longest 1.6 km, most round Lake Erehwon.
  - *Lake Erehwon's rim* (`World._caldera_valleys`; the lake at -520 m, the largest wet body near it, the island left as it
    is): a valley through each lake town within 1.2 km of the water (22), then more wherever the rim lies over 700 m from a
    mouth (10), besides the rivers' mouths. Each valley's length (1.3-2.4 km), floor width at the mouth (70-140 m half),
    sides (0.55-0.85) and wander come from a hash of its mouth (`_h01`, not draw order); the floor rises from the lake at
    0.04 over a 300 m fan to 0.3 at the head, never over the ground, never falling upstream; the cut only lowers, fades at
    the head over the traced length, off the rivers' banks, round other ponds (a valley cut past a pond left it perched in
    walls), and never under a trail's floor. A valley that meets another joins it; one that comes within 120 m of a trail
    ends there (cut first, the valleys stood across the Erehwon-Theodiga trail, which crossed each on a 50 m fill: so the
    valleys come after the trails, and the road runs above the towns). Towns sit 0.5-9 m over the lake in their valleys'
    mouths (xl.net stood 175 m up the south wall, xl.cocoa 118 m).
  - *Every other lake* (`World._gentle_shores`): a steep stretch longer than SHORE_RUN (400 m) is graded again from its
    water at 0.5, except 320 m round each summit within 300 m of the water (a lakeside hill keeps its face); the cut is
    taken down from the ground and smoothed over 48 m, fading out 300-800 m from the water (the cone put in its place drew
    planes faceted every 22.5 degrees). Then a second round of the rim's valleys (`_caldera_second`) at the middle of each
    rim stretch still over 400 m (the lake's narrow west arm, where one mouth served both sides).
  - *The trails' floor* (`trail_floor`) is now the highest of every bench point's spur (the nearest point's stepped
    between a switchback's two legs: a 4-to-1 wall), falling at 0.15 across the bench, 0.3 for 16 m past it, easing to
    1.5 (a flat bench breaking straight into 1.5 overshot 2-4 m under the scene's bicubic sampling), smoothed over a cell.
  - *Checks:* 12b, the longest steep stretch under 500 m (the shore within 150 m of a trail and 48 m of a river's line left
    out and reported: under the Erehwon-Theodiga trail, 150 m over Lake Erehwon's north-east shore and 90 m back, the shore
    can be no gentler, and a lake's row reaching into its outlet counted the river's banks); its negative, the lakes in
    100 m walls. 12c, the lake towns nestle (within 60 m over the lake, a ridge 15 m over the floor on either side 150 m up;
    4 in 5); its negative, a plain ramp. `xanadu_open_test`'s seam check takes lines 6 and 12 m off each edge as well (a
    valley's crease along an edge bent the ground there as much as at it; a step lives on the edge alone).
  - *Result (bake 14):* 32 rim valleys, 22 through towns; 16 of 18 shore towns nestled; the longest steep stretch 387 m
    (3661 m under trails and down rivers left out); check 12 at 1.55 against 2.48; the trails' bicubic p95 0.83 m;
    `xanadu_open_test` 25/0, X1 18/0; perf on the RTX lane 12 of 12 at 135 fps or more. Shots inspected on the RTX lane.
  - *The trail off the wall (the owner: "re-route the trail"):* the corridor took the Erehwon-Theodiga trail over a
    headland on Lake Erehwon's north-east shore, 170 m up and 70 m from the water for 700 m, and its bench held that shore
    steep. `leave_wall` searches each run on the wall again (`wall_cost`: within WALL_R 300 m of the water, the ground
    over the lake steeper than 0.6 to 1.2 of its distance down to it, a cost factor up to 1 + WALL_PEN) from WALL_PAD 900 m
    before to 900 m after, with `bake_corridor.trail`'s new AVOID factor, and splices it in smoothed, before
    `clear_rivers`. The trail now climbs behind the headland, 300-400 m from the water: the leg 9.9 km
    (was 9.0), 27.5 minutes at 6 m/s (24.9), climb 285 m (248), the bench's cut and fill p95 5.3 m before the shores are
    graded, 0.9 after; the shore left out under the trails and down rivers 2781 m (3661), the longest steep stretch still
    the west's 387 m; checks, strip, corridor and Godot (25/0, 18/0) pass; RTX shots `xs01-shots/drawn8/headland`. The corridor's own
    routes and bake are unchanged (AVOID None).
  - *Open:* the rim near the water is low on the west and south, so the valleys read most where the rim stands high
    (north-east, south).
- **The terraces only where farms are (the owner, 2026-12-07): "we should only see it for terraces holding farms and
  orchards near hamlets and villages".** `World.terraces` replaces the corridor's mask (every gentle slope within 8 km real of
  a lake town, and Theodiga's terrace country) in the drawn world: each village's (`VILLAGE_KINDS`: the lake towns, and any
  hamlet or village the town table gains) farm ring, 200 m + 0.1 m a head within 250-600 m, half as wide again for a
  village living by its crop (`FARM_TRADES`: tea, orchard, saffron, mulberry, garden, cocoa); the fields thin outward on a
  hashed 160 m pattern of field and wild ground, up to 150 m over the village, on slopes under 0.7. Weighed after the
  valleys and shores (the villages sit in their valleys' mouths by then). 3,398 cells over 0.5 (7,890 before); check 11b:
  no terraced sample past a ring, 20 of 20 villages farm some; its negative, every slope the terraces could take. The
  corridor's own mask (`bake_corridor.Drawn.terraces`) is unchanged.
- **The bake in cached stages (2026-12-07; `tools/stage_cache.py`, test `tools/test_stage_cache.py`).** The drawn ground (15
  minutes), the far data (tile climate and wet field, the wide layer: 4) and the trails and shores (1.5) are pickled in
  `openworld/xanadu-sphere/.cache/` (git-ignored, 1 GB). Each stage reruns only when a function it called, a constant those
  read (by name, closed over the constants they read), a file it opened, its key or the stage before it changed: an edit to
  the trails or shores bakes in about 2.5 minutes, a terrace edit in 15 s, and `--terraces` rewrites only the `_t` tiles in
  9 s. A cold staged bake, a warm one and `--terraces` wrote byte-identical files to the bake before the stages.
  `KRATOR_STAGE_CACHE=0` bakes without it. Not seen by it: a file read by C code without Python's `open`, and environment
  variables (no stage reads either today).
- **The towns spread, four onto the island (the owner, 2026-12-07: "spread the towns, but i wonder if they overlap this
  much, have we sized the land too small?"; "we could even put one or two towns on the island, it's gotten huge").** The
  places are built full size (world_map `FOOT_R`, `HELD` empty) on ground drawn at 1:30, and at `W.forward`'s points 25
  pairs of footprints met (14 between lake towns). The land is not too small for the world, but the rim is nearly full:
  its smoothed shore is 28.5 km and its 20 places want 26 km side by side, more round the bends (the 43.9 km first quoted
  counted the ragged cell edge). Lowering the shrink does not help: 1:20 still leaves 11 pairs, 1:10 two, and walks grow
  1.5x to 3x. So `drawn_seats` (shores stage) seats them in the drawn layer only; the real points (`xan-tune.js`, the
  sim's) stay. The shore places keep their order along their shore's contour (contourpy, 64 m smoothing) and are fitted
  apart by a bounded isotonic least-squares (`_relax`, `_pava`: the ring cut at its fixed places) to `r_a + r_b + SEAT_GAP`
  (80 m), widened where the curve brings two closer in a straight line, each as far from the water as it stood; the places
  inland step off any footprint they meet (onto dry ground). `SEAT_FIXED`: Erehwon and the trails' stops. `SEAT_ISLE`:
  Chāph-Phlēl and Sinyuas-Rilz (the west shore's crowd) and Māiti-Phāuntan and Plēzhar-Dōm (the east's) seated on the island's coast facing where
  they stood, with Grēt-Āil; the island's towns get valleys of their own (`_caldera_valleys`: no filler valleys there).
  30 places moved, the most 2.8 km. The index's `towns` are the seats; `seats.moved` records each offset. Check 4b: no
  two footprints meet, the four on the island, none under the lake; its negative, the unseated points (25 pairs). Valleys,
  farm rings (`villages(W, seats)`) and check 11b follow the seats; 23 valleys through towns, 19 of 19 rim towns nestled.
  Map: the notes folder's `xs01-shots/lake-footprints-seated.png`.
- **The spire and the west tip's wall (the owner, 2026-12-07, on drawn9's `shore-east`: "this peak sticks out a bit too
  much and this cliff looks too steep").** The spire was a two-cell pond the valleys and shores cut round: its water held
  at -412.5 m, 55 m over the ground beside it, drew as a pale column (and a row's box grown two cells drew sheets of water
  10-34 m over dry ground beside 50 small ponds). `_drain_breached` drains a pond of `POND_DRAIN` cells or fewer whose level
  stands `POND_SPILL` (2 m) over its lowest bank (103 ponds, 370 cells); `lake_rows` steps each side of a row's box back
  from its two-cell growth while that edge would draw water over dry ground under the level (50 rows to 13, the worst 34 m
  to 9). `_cap_rim_slopes` holds the rim and islets (not the island: Abora stays the adopted lens) within
  `RIM_SLOPE_REACH` (1.2 km) of Lake Erehwon under `RIM_SLOPE` (0.9), lowering only (min-plus over the 8 neighbours, the
  water no source, never under the trails' floor; the crests rounded, the surface the lower of the cap and its blur at
  sigma 2 cells, or its cones met the slopes in creases along the crests, drawn10's `rim-north-boatyard`; a blur alone
  rose back over the cap and stood the shores at 1.07): 63,526 cells, up to 207 m; the rim's slope there now passes
  check 12d (2.02 before). Checks 12d (the rim's slope; negative, the spire put back: 2.07) and 12e (no pond 10 m over its lowest bank on
  the tiles; negative, a bank cut 30 m).
- **Mount Abora an extinct caldera cone (the owner, 2026-12-07: "can we make mt abora into an extinct caldera cone").**
  Under its lens (k30L95k4, adopted 2026-12-04) it stood a spire, 1,134 m on sides of 2 near the top. `_abora_caldera`,
  last in the shores stage: the island's ground within 2.4 km of the summit held under `ABORA_FLANK` (1.0; `slope_lower`,
  the min-plus the rim's cap shares, lowering only, rounded), then a crater round the cone's new top, `ABORA_CRATER_R`
  320 m (the radius wavers on a hash), a bowl `(r/R)^1.8` from the rim's height at each bearing to a floor 170 m under the
  rim's mean (130 m under its lowest notch), the crest rounded; a crater lake 8 m under the lowest notch (measured after
  the rounding). Baked: the rim 493 m (lowest 412), the floor 299 m, the lake at 404 m (682 cells). The index records
  `abora`. Check 7 now holds the crater (a closed rim 100 m over the floor, 900 m over the lake, the crater lake's row;
  negative, the bowl filled to its rim) in place of the lens's summit; check 12b leaves the crater lake's shore out
  (within 1.5 crater radii of its centre, reported with the trails' share: the wall round it is the caldera's). The
  lens and the strip's bake are as they were.
- The lake shores: `World._shores`, the land under cones from every wet cell (level + 0.31 m, 0.45 for 48 m, then 1.5) on
  `World.cone_envelope`, which the banks now share. Check 12 (each lake's own shore, its slope p99, the worst lake under the
  world's 1.25x p99): the old bake fails it at 4.22 against 2.52; the 60 m pit negative 5.49.
- The bank scallop: the cones' grade eases from 0.45 to 1.5 between 64 and 128 m (smoothstep), not at one distance.
- The box's edge: the scale model ends at z 364 km real, under the drawn tiles' last 3 km (j -4); the clamped sample extruded
  its edge row into straight ridges and plateaus. `off_map` blurs the clamped sample as far as the point lies past the edge
  (3 to 48 px). Check 13: roughness 76 km past the edge 1.1 m against the edge's 128 m; the clamp keeps 132 m.
- The trails out of the channels: `clear_rivers` holds each run within 44 m of a river on one bank, one crossing over 48 m
  where it leaves on the other side, the ends' 60 m kept. Offline on the current rivers: the longest stretch within 32 m of
  a river 60 m on both legs (was 170 m and 834 m); check 10b, under 80 m, the corridor's routes the negative.
- The terraces' shimmer: `es_ground.gdshader` filters the riser and its foot by `fwidth` and fades them to their share of a
  terrace where several fall in a pixel.
- The far slope blend: `slope_soft_far` (default 1, off) widens the scree and rock blend between `slope_far` 3 and 12 km;
  the open scene sets 6 on the far levels in both modes.
- The 9,000 m cap: the X1 wide layer gets its own range (`WIDE_H`, -3,000 to 18,000 m) in `wide.json` `h_range`, read by
  `eh_region_ground.gd` (`w_lo`, `w_k`, else the tiles' range), `bake_strip.wide_h` and the drawn bake's cap test.

- **The wide layer's 9,000 m cap** (coordinator, 2026-12-04; not yet done). `bake_xanadu_ground.py` clamps the X1 wide
  layer at `XG.H_HI = 9000`, but the scale model's north-west massif reaches 17,715 m real. The strip's far land
  (`bake_strip.py` `far_land`) works around this by taking the model's own heights wherever the wide layer sits at the
  cap. The sphere's own ground still draws a flat-topped massif there. Lift the cap, or carry the real heights through
  the wide layer, then re-run `bake_strip.py --check`: check 7's negative must still catch a capped massif.
- **Coarse triangles and the slope blend.** On any ground drawn at 250 m or coarser, the shared ground's scree and rock
  threshold (`slope_soft` 2) draws a white sawtooth stripe where its contour crosses the triangles. The strip's far skirt
  uses its own material copy with `slope_soft` 6 (`xanadu_strip_shots.gd` `FAR_SLOPE_SOFT`). The sphere's coarse far
  land will need the same when it takes this material.
- **The drawn world's lake shores are toothed** (found 2026-12-06 in the hillshades, not yet fixed). Where the held shore
  (land within `SHORE_CELLS` of a lake raised to its level + 0.31 m) meets a steep side, a row of spikes stands along the
  water, at Girīn and Barāiṭ's lake (-243.9, -68.1 km). The shore raise wants the same envelope treatment as the banks.
- **The drawn box's edge** (found 2026-12-06): past x -214.9 km the X1 tiles end and the ground comes from the wide layer
  or the scale model; plateaus with straight edges stand there, beside Keb Riwā. The drawn tiles reach it at their
  eastern edge only (i -14), so a walk along the trails never meets it.
- **Abora's ring of steep ground** (2026-12-06): the map's radial squeeze round the lens (see the drawn world, above); a
  softer ring is the owner's choice.

## Hands to

02 and 03: the town table. The master: the bake's location, the perf numbers, the knowledge sweep (EH and Oidong
pitfalls met again go into `godot-worldbuilding`).
