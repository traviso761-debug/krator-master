# Prop, furniture and hero station audit, 2026-12-22

The audit itself changed no asset, builder or game script; fix 3 was made afterwards (next section). The audit's tools are in `godot/tools/prop_audit/`.

**Pictures.** "rigs-07 r1 c5" is sheet `rigs-07.jpg`, row 1, cell 5. The sheets, this report and `findings.csv` (every finding at every severity)
are in the notes folder, `side-session-notes/local_1d4ea2d9-9d8c-4e73-a1b0-412415f957e4/prop-audit/`. They are not committed.

**Severity.** 3: a player sees it at once. 2: seen on a second look, or whenever the machine runs. 1: small, or only a tool finds it.
**Measured** faults come from the geometry and the poses the game's own code gives it. **Judged** faults come from looking at the pictures.

## Fixed since the audit

The numbers and tables further down are as the audit found them, before these fixes.

**Fix 1, upside-down pictures** (`c729089e6`). 869 exported parts turned the right way up: 801 catalogue pieces, 46 Ring Sea vessels, 20 mechs, 2 port ships.

- The exporter (`tools/vehicles_pack.py`) now turns the picture itself. The eight committed packs were corrected in place by `tools/fix_gen_tex_v.py`,
  which marks each material (`genTexV: "down"`), so a second run changes nothing.
- 43 pieces were looked at afterwards (signs, mosaics, hangings, banners, sails, mechs, a carrier): all upright. The rest are corrected by the same rule, not looked at.

**Fix 2, sparkling textures** (`7e6478c35`). Props loaded at run time now get mipmaps.

| Group | Pieces | Textured surfaces without mipmaps, before | After |
|---|---|---|---|
| stations | 273 | 3,411 of 3,411 | 0 |
| setpieces | 290 | 1,731 of 1,731 | 0 |
| ruins | 69 | 508 of 508 | 0 |
| vehicles | 170 | 461 of 461 | 0 |
| trade goods | 198 | 387 of 387 | 0 |
| boats | 35 | 357 of 357 | 0 |
| trailers | 12 | 123 of 123 | 0 |
| furniture | 10 | 117 of 117 | 0 |

- One helper, `godot/krator/glb_mips.gd`, is asked for on the line before a load. It is in 40 loads across 33 files; `godot/tests/glb_mips_test.gd` checks the main loaders.
- Four pieces drawn at 9 to 30 m while the camera drifts: their pixels change 26% to 45% less from step to step. What is left includes the pieces' own edges.
- Cost: 12 stations load in 2.4 s instead of 2.0 s (about 34 ms a station), and these textures take a third more memory. They are not compressed.
- Not covered: fauna, characters and building kits have loaders of their own, which this fix left alone.

**The Red Cistern gate and the yak whim** (`7a826c13c`, `e6bdd4410`, `35b7a54ce`).

- `twins_red_cistern_portcullis_rig`: the counterweight hangs in an open shaft of its own and no longer cuts the frame. The lintel stops at the shaft.
- `xau_horse_whim_hoist`: the yak walks full circles and the kibble goes 9.55 m down the shaft and back, about 62 s a trip. The drum's rope reaches its sheave.
- Left: chains sit 2.7 cm into their sheaves on the gate and its trigger lever cuts 3.2 cm; the gate still lifts only 16 cm; the whim's rope leaves the
  drum at its near face, not at a tangent.

**Fix 3, station and boat motion** (`3d13c3899`).

| Machines and boats with | Before | After |
|---|---|---|
| a drum turning one way, or a counterweight going with its load | 27 | 1 |
| a part that jumps when work starts or stops | 215 | 0 |

- Drums, sheaves, cranks and counterweights follow their load through `MOTION_LINKS` in `hero_station_rig.gd`: 32 links on 24 stations. The one left is
  `kor_silkhead_gorge_winch_rig`, whose motion is a clip baked in its GLB. The gas-bell drill turns one way rightly; the rag pump's chain now climbs with its wheel.
- Travel eases in over a second on stations and 1.4 seconds on boats. The sweep still lists four ferries: their gangway and oarsmen run on eased clocks of their own, which it resets.
- `godot/tests/hero_station_motion_test.gd` checks all of this, and fails on a new drum that has no row.
- Not touched: parts held by nothing (fix 4), parts that turn about the wrong line, clips that do not close, gates that lift only 16 cm. Those are in the models, or need the owner's word.

**Missing baths** (`acc334824`). 23 bath pieces (islander, kimr, lizardmen, yuni, nomad, xanadu) were in `vehicles-manifest.json` but in no pack:
the manifest was rebuilt on 2026-12-13, the packs on 2026-12-10.

- They are in a shard of their own, `catalog-props-5.glb`, made with the new `tools/vehicles_pack.py --add <keys>`; the older shards are untouched.
- `vehicles_test` and `legacy_furniture_godot_test` pass. The first also expected 11 gallery cards; the settlement builder's, added on 2026-12-17, makes 12.
- All 23 were looked at: textured, on the floor, in scale. The mirror of `yuni_court_brass_washstand` is a frame with nothing in it.

**All furniture packs exported again** (`ad63a9d63`, 2026-12-23). The shared catalogue packs held the catalogue as it was on 2026-12-10.

- 317 of the 4,158 pieces changed and 3,841 are the same to the vertex; 12 newer Xanadu pieces (eight shop signs, two stall canopies, a lantern
  post, a goods cover) joined; none was lost. The 23 baths moved into the usual shards and `catalog-props-5.glb` is gone.
- One piece of each kind of change was pictured before and after (54 pairs, and the 12 new pieces): `packs-before-after-1.jpg` to `-5.jpg`, `packs-new-pieces.jpg`.
  Most are more detail (turned legs, hinges, chest feet, better statues). Faults that went away: a second carpet standing upright through the
  glazier carpet, painted panels standing on edge on four tables and desks, the Vrivolci torc hearth's twisted base, the talovolci stele's buried
  spirals, open-topped hats.
- The four towns with a small pack of their own (`godot/data/` `halls/props`, `qiblai/chapels/props`, `theodiga/props`, `xanadu/props`) were exported
  again too, same pieces. **Fix 1 had missed them:** 129 of their picture materials were still upside down. No tracked GLB has one now.
- `godot/data/modhouse/furniture.json` follows: three generic pieces (poor chest, larder, locker) grew 1 to 3 cm and cost slightly more to build.

- Tests: vehicles, legacy furniture, modhouse furniture and drawing, girder, battered port, esper, qiblai, guild halls, grand chapels, oidong and
  theodiga pass. Five more fail, on the same lines with the old packs as with the new: see below.

**Found while testing, not fixed:**

- `core/hamlet/rooms/rooms.json` (the furnished village houses) had been behind the catalogue since 2026-12-08. **Done 2026-12-24:** all 37 house
  kinds baked again (`45924fa3b`); a plain re-bake gave five kinds of home an incense stand, a smokehouse rack or a bakery oven for a hearth, so homes are
  no longer offered those. `test-rooms.js` and `oidong_village_rooms_test` pass; old and new rooms side by side in the notes folder, `rooms-1..5.jpg`.
- Each Oidong dairy had a yak standing in its kitchen. **Done 2026-12-24** (`6e5ee6c95`): both yaks stand behind the dairy (`dairy_yard` in
  `godot/oidong/ov_village.gd`), checked by `oidong_test` and `xanadu_fauna_test`; the six dairies in `dairy-yaks.jpg` in the notes folder.
- `oidong_test` still fails two checks (111 pass): with the local Xanadu and Qiblai packs fewer stand-in plants are found than the test expects.
- `oidong.tscn` ran out of video memory on the 8 GB RTX 5060 and crashed. **Done 2026-12-24** (`657473395`): placing one roadside set piece loaded
  all 39 kits (`krator/trailside_setpieces.gd`), about 6 GB of textures; fix 2's mipmaps (a third more) took it over the edge, and with
  `KRATOR_GLB_MIPS=0` it still loaded. A kit now loads when a piece of it is placed: over 8.2 GB before, 2.7 GB after, everything on.
  The integration branch had fixed the same fault on its own (`7495355d09`); this branch now carries that version plus the mipmap line.
- The Oidong yard yaks were crude figures of plain ellipsoids. **Done 2026-12-24** (`7bf3562c0`): the villages take the caravans' skinned, grazing yak
  (`XaFauna.use_rigs`); `village-yaks.jpg` in the notes folder. The other scenes that call `xa_fauna.gd` for a yak still get the built figure.
- 35 of the 37 village house kinds get one and the same room from all three seeds, so two houses of a kind are furnished alike. The three web pages that
  inline the rooms (Longsong, oidong-highrift, xanadu-oidong-highrift) were not rebuilt.
- Failing with the old furniture and the new alike: `xa_theodiga_town_test` and `erewhon_test` (buildings drawn as plain massing; for Theodiga, the
  local Xanadu kit pack lacks the newer `xa_atl_*` houses), `xa_furnish_test` (Caves of Ice has 12 pieces of 18), `qiblai/lamps_test` (one lamp-pool
  check), `waves_abc_integration_test` (two station-placement checks).
- `xanadu_gold_stations_test` still fails on three older Strongwall collider overlaps.

## In short

- **Most hero stations are not joined up.** Of 273, 93 have a fault a player sees at once and only 38 have nothing above severity 1. The usual
  fault is a wheel, load, bell or arm that touches nothing: on 73 stations a moving part hangs 5 cm or more clear of everything, on 51 it is 15 cm or more.
- **Their motion comes from one script that knows only the part's name.** It gives drums a one-way spin while their load bobs, and jumps the part
  when work starts or stops: 113 machines and boats jump by 10 cm or more.
- **Drawn pictures are upside down** (since fixed). Signs, banners, tapestries and timetables on 581 catalogue pieces, and Ring Sea sails. One mistake in the exporter.
- **No runtime-loaded prop texture has mipmaps** (since fixed), so stations, setpieces, trade goods and boats sparkle at a distance. One helper fixes all.
- **The worst furniture is about 18 templates repeated in every culture**, so a few functions in one file account for 129 of the catalogue's 219 worst pieces.
- **Ancient cars hide their wheels** inside the bodywork, the trebuchet has no arm, and about 30 setpieces have parts hanging in the air.

## The ten fixes most worth doing first

| # | Fix | Where | What it repairs |
|---|---|---|---|
| 1 (done) | Flip V when a drawn picture is copied to a GLB (`v = 1 - v`), then export again | `tools/vehicles_pack.py:2577`; the same unflipped copy feeds Ring Sea vessels (about line 1180), port ships (:1497) and mech banners | upside-down pictures on 581 catalogue pieces and on the sails of 36 Ring Sea vessels. 13 mechs and 2 port ships take the same path and need a look after the fix |
| 2 (done) | Make mipmaps for textures of GLBs loaded at run time | `hero_station_rig.gd:4388`, `trailside_setpieces.gd:1783`, `ruin_props.gd:51`, `ride_cars.gd:1025,1115`, `caravan_spawner.gd:1456,1646`: one shared loader | the sparkle on every station, setpiece, ruin, boat, trailer and trade good |
| 3 (done) | Drive a drum from its load: turn = travel / radius, both ways; move the counterweight against the load; ramp the amplitude over about a second | `hero_station_rig.gd:4865-4930` (`hoist_y`, `spin_*`, `activity_amp`); the same jump for boats at `ride_cars.gd:1446` | 25 drums that turn for ever while the load bobs, 4 counterweights that rise with it, the jump on 216 machines and boats |
| 4 | Join up the 29 stations that both the tool and the eye put at severity 3 (first rows of the table below) | their GLBs' builders | cranes, winches and presses hanging in the air |
| 5 | Pumpjack: the crank rods fly round and go 43 cm below the ground, the polished rod cuts 18 cm into the frame | `locus/locus_pumpjack_walking_beam_rig.glb` | the most visibly broken machine |
| 6 | Portcullis: stop the lift below the lintel, or give the gate a slot | `fellgangs/fg_barricade_rail_portcullis_rig.glb` | the gate goes 54 cm through the lintel |
| 7 | Replace the automatic struts: they hide a gap instead of closing it, stand clear of round pieces, and are inside-out | `tools/godot_legacy_furniture.js:887-1192` | 877 pieces have them (2,364 struts); 132 have posts standing free on the floor, 316 still have a loose part |
| 8 | Redraw the shared furniture templates: forge hood, brazier, folding screen, armour stand, statue, hayrack, lathe, kiln mouth | `core/catalog/krator-furniture-kit.js`: `B.forge` 1443, `B.fire` 718, `B.screen` 903, `B.hayrack` 1501, `B.lathe` 1650, `B.kiln` 1678, `B.statue` 1389 | up to 25 cultures each |
| 9 | Turn the inside-out faces round | `jj_royal_state_howdah_cart` (9.7 m2), `cut_marble_coal_sledge_dray` (7.8), `fg_tyre_runner_ice_sledge` (2.5), `jj_kulam_lotus_punt` (1.0) | baskets, tyre and hulls you can see through |
| 10 | Connect the machines that are built but never run (list under "Still, but should move") | `bp_sim_layer.gd:1000` `hoist_cradles()` has no caller; `er_works.gd:47-52` and `qb_city.gd:154` load rigs as plain meshes | cliff hoists, prayer wheels, coin press, windmills |

## Causes that repeat

### Hero station script (`godot/krator/hero_station_rig.gd`), measured
- 228 of 273 stations are driven by the name of each `Pivot_*` node at a fixed rate, whatever the part's radius; 45 play baked clips.
- `activity_amp` goes from its idle to its working value in one frame, as `amp` does for 28 boats in `ride_cars.gd:1446`. 216 machines and boats jump, 194 of them by more than 5 cm, 113 by more than 10 cm, 59
  by more than 20 cm. The widest: `gihon_qud_coin_press` fly bar 1.37 m, `xanadu_longtail_ferry_sweep` drive 1.30 m, `voth_narrows_ferry` sweep 1.11 m, `ark_barter_lighter` oars 0.89 m, `rs_pirate_prize_xebec` 0.80 m, `voth_chitin_bireme` 0.77 m.
- Portcullis slabs lift 16 cm, so their gates never open.
- Baked clips that do not close: `pm_pukamani` 1.34 m, `kor_silkhead_lodestone_pendulum` 1.21 m, `yuni_grand_vault_geothermal_governor` 0.90 m,
  `kor_silkhead_gorge_winch` 0.78 m, `catch_bitta_alkali_ash_leach_mill` 0.45 m.
- Parts that turn about the wrong line: `ext_ophanim` globe, `xau_arrastra` sweep, `marr_navigators` globe and the yuni governor's flyball stand at 90 degrees to
  their axis; the siphon skimmer turns 0.57 m and the coyote dipper wheel 0.44 m off centre. A tilted globe may be meant.

### Pictures upside down, measured in the code and seen in the pictures
`vehicles_pack.py` saves the canvas as a PNG and copies the texture coordinates as they are. three.js counts V up from the bottom of a canvas; a GLB counts
down from the top. The sheet readers saw it on 34 pieces, those whose picture has a top: `yw_spek_stak_warning_board` (cat2-61 r7 c7-8),
`xanadu_court_kubla_hanging` (cat2-52 r6 c7-8), `tungang_common_rota_board` (cat2-39 r1 c5-6). The rest have patterns where it does not show.
The drawings on disk are the right way up (`evidence-flipped-pictures.jpg` sets drawing beside result); the sails of `hykTrireme` are upside down the same way.

### Automatic struts, measured
The furniture export looks for parts more than 2.5 cm from the rest and bridges them with iron tubes, placed by bounding boxes. On vats and presses the four posts
stand outside the round body; on meat racks the meat is tied to other meat and not to its hook. The tubes are wound inside-out (168 pieces). Most of
the modelling faults behind them are in the templates of fix 8. The loose posts on braziers are not struts: they are in `B.fire` itself.

### Still, but should move
Read in the code; not in the measured counts.
- Built but never run: Battered Port's four cliff hoists; the great prayer wheels, coin press, scale and beacon loaded as plain meshes (Erewhon, Qiblai, Xanadu's lake
  town and sphere).
- Fixed: Battered Port's tsunami gong; three Skywatch windmills (`sw_town_builder.gd:446`); Oidong's village windmill and watermill (`ov_village.gd:52,116`); the watermill
  granaries (`gp_region_look.gd:701`, `gs_flora_and_rilles.gd:395`); Pinnacle's mill; common looms and prayer wheels (`xa_furnish.gd`); the Korona gorge, History Monks and
  Tiguantin winches; Hukoa's hoist; the Deeps bell; Qiblai's derricks; trailside crane, winch and prayer-wheel setpieces (`trailside_setpieces.gd:133,352,445,479`);
  eight Deep Ward stations.
- `WarCamp_CounterweightTrebuchet` has no throwing arm or sling, and its counterweight stands on legs of its own. `Rep_SnouBrukSluiceGaugePost`, the mini procrastinator and other
  machine-like setpieces are fixed too.
- The packs `motor-vehicles`, `mechs`, `carts-sleds`, `ringsea` and `port-ships` have no clips and no pivots: their wheels, legs and oars cannot turn.
- `Qiblai_KoraPrayerWheelChorten`: the wheel is half sunk in its wall and could not turn.

### Machinery built in scripts
Read in the code, not measured, except the rope hoist and cliff lift.
- Skyroost's lift: a fixed full-height rope passes through the cage (`sk_tree.gd:530`); it starts and stops at 2.5 m/s at once.
- Girder, Mav's Refuge and Pinnacle lifts: the sheaves never turn; Pinnacle's counterweight travels 2 m more than the cage (`pr_arch_builder.gd:1057-1258`).
- Warden rope hoist (`wd_rope_hoist.gd`): sheaves cut 18 cm into the crossbeam (measured) and turn about the axis the rope runs along.
- Cliff lift (`cliff_lift.gd:206-233`): no cable; the gate slides out into the air and cuts 7 cm into its post (measured); the car leaves before the gate shuts.
- Teleports: Battered Port's chain boom moves 4 m in one step; line train doors (`line_train_spline.gd:511`); hulls flip at the end of a route (`watercraft_spline.gd`).
- Doors (`kdoor.gd`): iris and roll doors are a slab squashed to nothing. An open iris leaves a small block hanging in the doorway (rigs-58 r1 c5-6).
- Built twice under one name: `TwinsGodshearth_SplitHornAndSulfurSet` and `et_canal_barge` are each two different pieces. Double Delta's
  "SlipwayCapstanAndByssusWheelWorkyard" builds a chime rack (`dd_fauna_and_works.gd`, about line 450).


## Counts

Pieces with at least one finding. "2+" means severity 2 or 3.

| Group | Pieces | Measured 3 | Measured 2+ | Judged 3 | Judged 2+ |
|---|---|---|---|---|---|
| Hero stations | 273 | 66 | 200 | 56 | 149 |
| Boats with moving parts | 35 | 4 | 28 | 5 | 19 |
| Trailers and sledges | 12 | 0 | 0 | 3 | 7 |
| Lifts | 2 | 1 | 2 | 0 | 2 |
| Door kinds | 12 | 0 | 0 | 1 | 1 |
| Furniture GLBs | 10 | 0 | 0 | 0 | 4 |
| Trade goods | 198 | 0 | 5 | 6 | 55 |
| Trailside setpieces | 290 | 9 | 61 | 41 | 139 |
| Ruin props | 69 | 2 | 14 | 2 | 13 |
| Vehicles, mechs, carts, ships (at rest) | 229 | 30 | 168 | 15 | 44 |
| Catalogue furniture | 4135 | 11 | 141 | 210 | 914 |

What the measured checks found (pieces with each):

| Check | Severity 3 | 2 | 1 |
|---|---|---|---|
| loose or unattached part | 102 | 361 | 1144 |
| a part passes through another | 14 | 24 | 55 |
| a joint sinks deeper than at rest | 2 | 13 | 19 |
| a part leaves what holds it | 4 | 18 | 8 |
| turns about a point it is not held at | 0 | 15 | 30 |
| turns about the wrong line | 0 | 9 | 0 |
| clip does not close | 5 | 0 | 0 |
| jumps when work starts or stops | 0 | 82 | 134 |
| drum and load do not agree | 0 | 27 | 0 |
| touching parts at different speeds | 0 | 0 | 6 |
| worker stands inside the machine | 0 | 6 | 32 |
| goes below the ground | 1 | 0 | 1 |
| inside-out faces | 4 | 40 | 0 |
| lit from the wrong side | 0 | 0 | 179 |
| no colour map | 0 | 111 | 0 |
| two faces in one plane | 0 | 21 | 495 |
| base off the ground or wall | 0 | 0 | 325 |
| unusual size | 0 | 0 | 80 |

## How things move

| Group | Pieces | Moves by |
|---|---|---|
| Hero stations | 273 | 45 baked clips, 228 by `hero_station_rig.gd` from the names of their `Pivot_*` nodes |
| Boats with moving parts | 35 | `ride_cars.gd`, by the names of their pivots; a few by clips |
| Trailers and sledges | 12 | `caravan_spawner.gd` wheels |
| Lifts | 2 | scripts (`wd_rope_hoist.gd`, `cliff_lift.gd`) |
| Doors | 12 kinds | `kdoor.gd`: swing, slide, lift, roll, tilt, fold, iris, hatch and pairs |
| Furniture GLBs | 10 | lids and drawers; the Yuni daybed and Republican dresser have no `Pivot_*` nodes |
| Trade goods, setpieces, ruins | 198, 290, 69 | not at all |
| Vehicles, mechs, carts and ships in packs | 229 | not at all |
| Catalogue furniture | 4,135 | not at all |

No drawbridge, scripted lock gate or working funicular was found; the one trebuchet and the wrecked funicular car are fixed setpieces.

## What the judging said, by kind

- **Silhouette.** Best: `theodiga_great_prayer_wheel`, `ard_tolbooth_muster_bell`, `dil_aidol_quiet_copy_lathe`, `longsong_woodblock_press`, `dlv_historian_shaft_winch`,
  `rs_pirate_prize_xebec`, `xau_stamp_battery_rig`, `xg_drawloom_rig`, `iziz_court_imperial_throne`, `kimr_court_hawrog_skull_throne`, `mantis_trade_lake_boat`,
  `nomad_hookah_grand`, `dasri_mafraj_diwan`, `xanadu_works_herb_still`, `war_bronze_field_culverin`.
- **Too little detail for its place.** Court statues are stacked boxes with a ball head in about 20 cultures. Armour stands are a box and a ball. Barrels and
  grindstones are eight-sided. `talia_common_tub_armchair` is a solid drum; `iziz_court_painting` is blank.
- **Materials that read wrong.** Hay and straw as stone or gravel; wicker as warped zebra stripes; anvils and stills as wood; a net as corrugated sheet (`job_net_frame`);
  every Ancients piece the same concrete grey; Republic stone as camouflage.
- **Mechanisms that could not work.** Winches with no rope to their load; wheels with no axle; balances whose pans hang from the fixed frame; saws, rakes and mallets that never
  reach the work; `vrv_gatestep_boulder_deadfall` never releases; lathes with no belt from flywheel to headstock; stiff sails not tied to their yards.
- **Ancient cars.** On `anc_pod`, `anc_saloon`, `anc_police`, `anc_utility` and the rear of `anc_van` the wheels are in the file but cannot be seen: on `anc_pod` the tyres' outer face is
  0.78 m from the middle, the body skin 1.13 m, and the skin closes the arches.
- **Setpieces.** Many rocks and buildings are plain boxes or eggs (`Twins_GuidesNeedleRimeSlot`, `Catch_WhiteDragonYardangShelterSlot`); flat signs are cut by round stones;
  straps stand clear of the bales they tie; two chest lids hover with no hinge (`pirate_prize_plunder_sea_chest`, `kautoa_shell_money_pearl_chest`).
- **Not what the name says.** `tal_east_gate_caravan_weighbridge` has no bridge, `dlv_ancient_cell_door_socket` no door, `merc_bourse_contract_board` no board.

## Not covered, and why

- **Script-built machinery** (Skyroost, Girder, Mav's, Pinnacle lifts, waterwheels, Skywatch's instruments and others) was read in the code, not measured or photographed:
  it exists only inside its town's scene. Not read closely: Pinnacle's step, mech bodies, the vehicles inspector and most `*_region_look.gd` files.
- **Placement in the towns** was not checked: every piece was looked at alone, on flat ground.
- **59 vehicles have no picture**: `__v1` variants and duplicates of boats already shown as rigs. They were measured. `xa_launch__v1` did not load for its picture.
- **`cliff_lift` and `rope_hoist`** run out of the top of the picture, so their upper gear is only partly judged.
- **Stretched textures** are left out of the findings. The check flagged about 3,400 pieces, and the close-ups showed most to be false. `Longsong_QuietVaultStele` is
  a real case, seen by eye.
- **Sound, collision and level of detail** were not in the brief.

## How it was measured, and how far to trust it

- `sweep.gd` poses every mover with the game's own code at 33 to 128 points of its travel; `measure.py` measures depth, gaps, axes, loops and jumps in metres.
  `static_audit.py` checks every piece at rest. `shots.gd` takes the pictures beside a 1.75 m figure. `rank.py` writes `findings.csv` and the tables.
- **Fault tests.** `measure.py --selftest` 14 of 14, `static_audit.py --selftest` 9 of 9; the faults put into five real stations were all caught.
- **Tolerances.** Clipping counts from 1 cm (3 cm deeper than at rest where parts already touch). Gaps under 3 cm do not show in the pictures and are severity 1. Coplanar faces count within 0.3 mm.
- **The judging** was done from sheets by reader agents using one written rubric, with samples checked again by me. I enlarged about 90 of their claims, mostly the worst ones; the faults were there, and I reworded one group (the Ancient cars' wheels exist but are hidden).
- **Weak findings.** Coplanar faces (z-fighting) did not show in still pictures; most are under 0.05 m2. "Base off the wall" is mostly 4 to
  9 cm. The scale check mistakes workbenches for seats. Floating magic (`abyss_salt_crystal_altar`, the Seers' pieces) may be meant.
- **False alarms removed on the way.** Sliding and lifting doors entered my plain test frame, which has no pocket for them. Door depths came out in stretched units. Eight
  machines named after fire, mist or steam were first taken for effects. Ferry gangways and oarsmen ease in the game, so their jumps are not reported.
- **Departures from the brief.** `class_cache.py` wrote Godot's class list instead of a full `--import`. The first pictures of setpieces, ruins, vehicles and trade goods were framed
  wrongly and were taken again.

## Every piece at severity 3

Machine-written by `rank.py`. "Touches nothing: 24 cm to base" means the nearest fixed part is 24 cm away.

### Moving parts and stations: 107 pieces at severity 3

| Piece | File | Measured | Judged from the pictures | Picture |
|---|---|---|---|---|
| `dv_chasm_wind_pipe_organ_rig` (stations) | `stations/andaru_dzagh_kulanewa/dv_chasm_wind_pipe_organ_rig.glb` | a loose part 42 cm from the rest (mat_dv_cypress_red, mat_an_hemp_cord, about 1.39 m across) (and 4 more); WheelShaft touches nothing: 22 cm to base; WindlassCrank touches nothing: 17 cm to base | pulley floats past the crane tip, basket hangs from nothing, wind cups float above the pipes | rigs-13 r5 c3 |
| `fg_kradz_vent_shaft_tripod_rig` (stations) | `fellgangs/fg_kradz_vent_shaft_tripod_rig.glb` | DraftDoors_L goes 29 cm into base (4 cm at rest); DraftDoors_R goes 30 cm into base (4 cm at rest); DraftDoors_L goes 26 cm into base | lowered rope leaves the pulley: its cut upper end stands in mid-air halfway down the tripod | rigs-07 r4 c5 |
| `pm_pukamani_bullroarer_wind_rig` (stations) | `painted_men/pm_pukamani_bullroarer_wind_rig.glb` | AcousticRing jumps 1.34 m when the loop restarts; a loose part 32 cm from the rest (mat_pm_ochre_red, mat_pm_pipeclay_white, about 1.88 m across) (and 8 more); WindCrown touches nothing: 26 cm to base | top post with the bullroarer arms floats clear above the carved pole | rigs-12 r3 c3 |
| `boiling_bay_false_beacon_brazier_rig` (stations) | `stations/ringsea_throne/boiling_bay_false_beacon_brazier_rig.glb` | a loose part 31 cm from the rest (mat_rust_iron, mat_brass_harbour, about 83 cm across) (and 2 more); AzimuthJib touches nothing: 18 cm to base; DraftShutter touches nothing: 31 cm to base | boom floats above the tripod head and the sign plate floats below the brazier | rigs-21 r1 c3 |
| `drum_sky_gate_cable_hoist_rig` (stations) | `stations/voth_arcologies/drum_sky_gate_cable_hoist_rig.glb` | a loose part 38 cm from the rest (mat_drum_forged_iron, mat_voth_bronze, about 1.14 m across) (and 2 more); SheavePulley touches nothing: 24 cm to base; BosunChair touches nothing: 38 cm to base | big sheave floats between the frames with no axle, no cable, and the platform hangs from nothing | rigs-15 r3 c3 |
| `fb_trench_chain_capstan_mooring_rig` (stations) | `stations/fleet_born/fb_trench_chain_capstan_mooring_rig.glb` | a loose part 35 cm from the rest (mat_fb_nephrite, mat_fb_paktong, about 1.29 m across) (and 4 more); WheelShaft touches nothing: 18 cm to base; CounterweightBlock touches nothing: 35 cm to WheelShaft | green block with its hook hangs in the air, chain ending at nothing | rigs-18 r3 c2 |
| `kl_karum_kiyomizu_wharf_crane_rig` (stations) | `stations/andaru_dzagh_kulanewa/kl_karum_kiyomizu_wharf_crane_rig.glb` | a loose part 56 cm from the rest (mat_kl_ampala_dial, mat_an_hemp_cord, about 1.24 m across) (and 5 more); MainDrum touches nothing: 17 cm to base; BucketRope touches nothing: over 40 cm to the nearest part | crane head floats above the tower, its counterweight detached, and the load hangs from a rope to nothing | rigs-14 r3 c3 |
| `kor_silkhead_lodestone_pendulum_rig` (stations) | `korona/kor_silkhead_lodestone_pendulum_rig.glb` | VernierRing jumps 86 cm when the loop restarts; VernierRing jumps 1.21 m when the loop restarts; LodestonePendulum touches nothing: 30 cm to GimbalRing | pendulum rod starts in mid-air below the frame; the ring above it floats as well | rigs-13 r1 c3 |
| `pirate_gibbet_prize_steelyard_rig` (stations) | `stations/ringsea_throne/pirate_gibbet_prize_steelyard_rig.glb` | a loose part 52 cm from the rest (mat_ship_teak, mat_iron_forged, about 1.46 m across) (and 2 more); PanPivot_Chest touches nothing: over 40 cm to the nearest part; PanPivot_Shot touches nothing: over 40 cm to the nearest part | crate and shot pan hang on short rods that stop far below the steelyard beam | rigs-21 r2 c4 |
| `pm_ochre_celadonite_muller_rig` (stations) | `painted_men/pm_ochre_celadonite_muller_rig.glb` | a loose part 32 cm from the rest (mat_pm_celadonite_teal, mat_pm_coolamon_burl, about 77 cm across) (and 4 more); CounterpoisePole touches nothing: 21 cm to base; DryingBoard touches nothing: 32 cm to base | muller wheel, its block and the long ball-headed pole all float above the bench | rigs-12 r2 c4 |
| `br_pinnacle_cliff_roost_hoist_rig` (stations) | `beast_riders/br_pinnacle_cliff_roost_hoist_rig.glb` | RoostJib touches nothing: 15 cm to base; PreyCradle touches nothing: 37 cm to base | basket rope ends in mid-air well below the boom, and no rope reaches the winch drum | rigs-12 r1 c3 |
| `eternian_canal_miter_lock_winch_rig` (stations) | `stations/eternian_state/eternian_canal_miter_lock_winch_rig.glb` | WindlassCrank touches nothing: 32 cm to CounterweightBlock; CounterweightBlock touches nothing: 26 cm to base | big handwheel and toothed rack float in front of the frame, attached to nothing | rigs-16 r4 c3 |
| `fb_moonpool_nephrite_dive_winch_rig` (stations) | `stations/fleet_born/fb_moonpool_nephrite_dive_winch_rig.glb` | PlatenBlock touches nothing: 34 cm to SheavePulley; SheavePulley touches nothing: 25 cm to base | dive platform rope ends in mid-air below the sheave; no winch drum anywhere | rigs-17 r6 c3 |
| `fb_paktong_bellows_smelt_hearth_rig` (stations) | `stations/fleet_born/fb_paktong_bellows_smelt_hearth_rig.glb` | ElevationTrunnion touches nothing: 16 cm to base; BleedValve touches nothing: 22 cm to base | filled crucible hangs in the air before the furnace; the bellows beam floats above the bellows | rigs-18 r1 c3 |
| `hookfleet_salvage_tug_careen_winch_rig` (stations) | `stations/ringsea_throne/hookfleet_salvage_tug_careen_winch_rig.glb` | a loose part 34 cm from the rest (mat_steel_ancient, mat_brass_harbour, about 2.06 m across) (and 1 more); CounterweightBlock touches nothing: 34 cm to base | hull plate hangs from a short rod in the air; no rope from winch or beam | rigs-20 r3 c3 |
| `kor_hum_resonance_pipe_stone_rig` (stations) | `korona/kor_hum_resonance_pipe_stone_rig.glb` | ToneBaffleSliders touches nothing: 16 cm to base; WindVaneRotor touches nothing: 24 cm to base | whirling-cup vane on its post floats beside the pipes, ending in mid-air; key row floats too | rigs-12 r6 c3 |
| `kor_silkhead_gorge_winch_rig` (stations) | `korona/kor_silkhead_gorge_winch_rig.glb` | CliffSheave jumps 78 cm when the loop restarts; SilkGorgeBasket touches nothing: 58 cm to base | basket rope stops short of the sheave, and the sheave disc hangs below the beam unattached | rigs-12 r5 c4 |
| `locus_pumpjack_walking_beam_rig` (stations) | `locus/locus_pumpjack_walking_beam_rig.glb` | PolishedRod goes 18 cm into base; PitmanCranks goes 43 cm below the ground | both crank rods come loose from the beam and counterweights, standing in the air, then lying out behind at 90% | rigs-09 r1 c5 |
| `tabisti_zsolnay_windtower_shadirvan_rig` (stations) | `tabisti/tabisti_zsolnay_windtower_shadirvan_rig.glb` | CascadeBell touches nothing: 18 cm to base; BronzeYazCock touches nothing: 18 cm to base | fountain bowl floats above its stem and the wind vane floats above the dome | rigs-11 r1 c3 |
| `torus_forest_ring_waterwheel_lift_rig` (stations) | `stations/voth_arcologies/torus_forest_ring_waterwheel_lift_rig.glb` | BucketRope touches nothing: 23 cm to base; WheelShaft touches nothing: 20 cm to base | spoked top wheel floats above the tower and the load hangs from a rope that never reaches the arm | rigs-15 r5 c3 |
| `valapo_twin_bellows_iron_hearth_rig` (stations) | `stations/ringsea_throne/valapo_twin_bellows_iron_hearth_rig.glb` | CounterweightBlock touches nothing: 22 cm to base; BucketRope touches nothing: 22 cm to base | both bellows plungers rise clear out of their tubes and hang in the air | rigs-19 r5 c6 |
| `andaru_obsidian_knapping_trip_rig` (stations) | `stations/andaru_dzagh_kulanewa/andaru_obsidian_knapping_trip_rig.glb` | Spindle touches nothing: 20 cm to base | grinding disc floats tilted above the table and the drill floats below its arm | rigs-13 r4 c3 |
| `battered_port_tsunami_cliff_hoist_rig` (stations) | `stations/eternian_state/battered_port_tsunami_cliff_hoist_rig.glb` | ChimeStriker touches nothing: 18 cm to base | sheave floats in front of the frame; the tiny platform hangs on two short rods from nothing | rigs-17 r3 c3 |
| `coyote_gate_protome_toll_scale_rig` (stations) | `coyote/coyote_gate_protome_toll_scale_rig.glb` | CustomsDropBar touches nothing: 25 cm to base | toll boom and its counterweight hang above the post, not touching it | rigs-11 r2 c4 |
| `liz_reliquary_coil_armillary_rig` (stations) | `lizardmen/liz_reliquary_coil_armillary_rig.glb` | a loose part 48 cm from the rest (mat_lizardmen_atlas, about 26 cm across) (and 17 more) | obelisk hangs off the plinth edge, its foot in mid-air | rigs-06 r2 c3 |
| `seer_future_flux_receiver_array_rig` (stations) | `stations/seers_amber/seer_future_flux_receiver_array_rig.glb` | ElevationTrunnion touches nothing: 26 cm to TurretYaw | dish floats forward of its yoke with a clear gap | rigs-21 r4 c3 |
| `seer_nonferrous_alloy_flux_hearth_rig` (stations) | `stations/seers_amber/seer_nonferrous_alloy_flux_hearth_rig.glb` | BucketRope touches nothing: 23 cm to BellowsBeam | crucible and ingots float in the air above the hearth | rigs-21 r3 c3 |
| `sk_golden_byssus_carding_wheel_rig` (stations) | `stations/fleet_born/sk_golden_byssus_carding_wheel_rig.glb` | MainDrum touches nothing: 15 cm to base | carding wheel floats in front of the trough with no stand or axle | rigs-18 r6 c3 |
| `xau_arrastra` (stations) | `stations/xanadu_gold/xau_arrastra.glb` | a loose part 58 cm from the rest (mat_oak, mat_rope, about 1.02 m across) (and 4 more) | A short pole end floats alone in the air at the edge of the track, metres from the sweep it belongs to | rigs-41 r6 c5 |
| `abyss_salt_crystal_altar_rig` (stations) | `tabisti/abyss_salt_crystal_altar_rig.glb` | a loose part 31 cm from the rest (mat_cast_bronze, mat_tin_mirror, about 2.38 m across) (and 6 more); HaliteCrystalCrown touches nothing: 42 cm to InnerMirrorVanes; InnerMirrorVanes touches nothing: 31 cm to OuterMirrorVanes | - | rigs-10 r6 c1-6 |
| `coyote_hum_contour_resonator_rig` (stations) | `coyote/coyote_hum_contour_resonator_rig.glb` | OstrichWindSpinner touches nothing: 16 cm to base; LithoStrikerLow touches nothing: 21 cm to base; LithoStrikerHigh touches nothing: 21 cm to base | - | rigs-11 r4 c1-6 |
| `fb_seven_bar_nephrite_lithophone_rig` (stations) | `stations/fleet_born/fb_seven_bar_nephrite_lithophone_rig.glb` | ChimeStriker_0 touches nothing: 25 cm to base; ChimeStriker_1 touches nothing: 25 cm to base; Vernier touches nothing: 30 cm to base | - | rigs-18 r2 c1-6 |
| `hikau_stick_chart_outrigger_loft_rig` (stations) | `stations/ringsea_throne/hikau_stick_chart_outrigger_loft_rig.glb` | a loose part 40 cm from the rest (mat_bamboo_gold, mat_nacre_pearl, about 1.54 m across) (and 3 more); BellYoke touches nothing: 40 cm to base; CapstanBar touches nothing: 27 cm to base | - | rigs-19 r6 c1-6 |
| `pm_alcove_counterweight_ladder_rig` (stations) | `painted_men/pm_alcove_counterweight_ladder_rig.glb` | NotchedLadder touches nothing: 30 cm to RawhideWinch; RawhideWinch touches nothing: 23 cm to base; StoneCounterweight touches nothing: 23 cm to base | - | rigs-12 r4 c1-6 |
| `ark_barter_lighter` (boats) | `vehicles/fleetborn_deep_ward_vessels.glb` | Oar_2 goes 40 cm into base; Oar_3 goes 40 cm into base | - | rigs-53 r2 c1-6 |
| `voth_chitin_bireme` (boats) | `vehicles/voth_fleet_and_barges.glb` | - | Chitin shell covers only one side; from the other side the hull is bare and open; Chitin plates cover one side only; from the other side the deck is bare and the plates' edge stands open | rigs-51 r1 c2 |
| `voth_narrows_ferry` (boats) | `vehicles/voth_fleet_and_barges.glb` | - | Lanterns float in the air outside the hull at the bow and side, with no brackets; Lamp or fender drums hang in the air outside the gunwale by the bow | rigs-51 r4 c5 |
| `kdoor_iris` (doors) | `godot/krator/kdoor.gd` | - | Iris door is one plain rectangular slab that shrinks to nothing in mid-air; no blades, no iris; At fully open a small brown block is left floating in the middle of the doorway | rigs-58 r1 c5 |
| `rope_hoist` (lifts) | `godot/warden/wd_rope_hoist.gd` | SheaveWheel_A goes 18 cm into base; SheaveWheel_B goes 18 cm into base | - | rigs-56 r2 c1-6 |
| `br_silk_loft_giant_reel_rig` (stations) | `beast_riders/br_silk_loft_giant_reel_rig.glb` | GiantSilkReel touches nothing: 24 cm to base; TraverseGuide touches nothing: 16 cm to base | - | rigs-11 r6 c1-6 |
| `catch_bitta_alkali_ash_leach_mill` (stations) | `catch_bowl/catch_bitta_alkali_ash_leach_mill.glb` | AshMillstoneWheel jumps 45 cm when the loop restarts | - | rigs-10 r5 c1-6 |
| `drum_cauldron_arena_portcullis_rig` (stations) | `stations/voth_arcologies/drum_cauldron_arena_portcullis_rig.glb` | BasaltSlab touches nothing: 16 cm to base; WindlassCrank touches nothing: 20 cm to base | - | rigs-15 r4 c1-6 |
| `fb_monsoon_rain_still_cistern_rig` (stations) | `stations/fleet_born/fb_monsoon_rain_still_cistern_rig.glb` | BalanceBeam touches nothing: 40 cm to base; LyneValve touches nothing: 18 cm to base | - | rigs-18 r4 c1-6 |
| `fb_trench_hydrophone_tsunami_gong_rig` (stations) | `stations/fleet_born/fb_trench_hydrophone_tsunami_gong_rig.glb` | ChimeStriker_0 touches nothing: 19 cm to base; ChimeStriker_1 touches nothing: 19 cm to base | - | rigs-17 r5 c1-6 |
| `fg_barricade_rail_portcullis_rig` (stations) | `fellgangs/fg_barricade_rail_portcullis_rig.glb` | PortcullisGrate goes 54 cm into base (9 cm at rest); PortcullisGrate goes 54 cm into base | - | rigs-07 r1 c1-6 |
| `qiblai_water_great_wheel_rig` (stations) | `qiblai/qiblai_water_great_wheel_rig.glb` | CataractPaddleWheel goes 17 cm into base; SoundGridGreatDrum touches nothing: 18 cm to base | - | rigs-10 r1 c1-6 |
| `seer_harbour_flux_calibration_pillar_rig` (stations) | `stations/seers_amber/seer_harbour_flux_calibration_pillar_rig.glb` | CrownGear touches nothing: 21 cm to base; GlobeRing touches nothing: 20 cm to base | - | rigs-21 r6 c1-6 |
| `tal_east_gate_caravan_weighbridge_rig` (stations) | `stations/iziz_vassals/tal_east_gate_caravan_weighbridge_rig.glb` | - | Pans hang from brackets fixed to the lintel, not from the tilting beam ends, so the beam weighs nothing; Caravan weighbridge has no bridge or deck to weigh on, only two dinner-plate pans under an arch | rigs-30 r6 c4 |
| `throne_fumarole_ranj_steam_kiln_rig` (stations) | `stations/ringsea_throne/throne_fumarole_ranj_steam_kiln_rig.glb` | WheelShaft touches nothing: 17 cm to base; DraftShutter touches nothing: 15 cm to base | - | rigs-20 r5 c1-6 |
| `tlv_spirladunon_ship_timber_pit_saw_rig` (stations) | `stations/giants/tlv_spirladunon_ship_timber_pit_saw_rig.glb` | - | Saw runs in an open gap between two short log stubs, so it cuts nothing; Log halves float: each rests on one trestle and is cantilevered with its inner end unsupported | rigs-34 r2 c2 |
| `verge_naphtha_cableway_hoist_rig` (stations) | `yuni/verge_naphtha_cableway_hoist_rig.glb` | NaphthaBarrelSling leaves what holds it by 26 cm; BullGearDrum touches nothing: 16 cm to base | - | rigs-09 r4 c1-6 |
| `viridian_tea_brick_screw_press` (stations) | `stations/xanadu_guilds/viridian_tea_brick_screw_press.glb` | - | Press plate drops away from the screw; a gap opens between screw end and plate at 55%; Copper steamer floats in the air well above its round furnace, with nothing holding it | rigs-40 r4 c5 |
| `voth_tzintzun_artificer_conduit_rig` (stations) | `stations/voth_arcologies/voth_tzintzun_artificer_conduit_rig.glb` | WheelShaft touches nothing: 19 cm to base; PressureBell touches nothing: 18 cm to base | - | rigs-15 r6 c1-6 |
| `ard_wheeled_bronze_mountain_gun` (trailers) | `vehicles/frontier_barges_wagons_artillery.glb` | - | Big ammunition chest hangs in the air behind the gun, touching neither the trail nor the small block below; Ammunition chest hangs in the air behind the gun, with no limber, wheels or support | rigs-54 r2 c3 |
| `fc_koppardal_timber_raft` (boats) | `vehicles/frontier_barges_wagons_artillery.glb` | SweepOar_R goes 16 cm into base | - | rigs-49 r5 c1-6 |
| `kimr_tusker_hide_bull_boat` (boats) | `vehicles/rift_and_labyrinth_watercraft.glb` | - | Paddle passes straight through the hide side of the boat instead of over the rim | rigs-50 r3 c3 |
| `kl_suudme_treaty_barge` (boats) | `vehicles/kulanewa_watercraft.glb` | SteeringSweep touches nothing: 29 cm to base | - | rigs-50 r5 c1-6 |
| `voth_bay_dhow` (boats) | `vehicles/voth_fleet_and_barges.glb` | - | Dhow sail is a stiff trapezoid; the slanted yard crosses behind it and carries none of its edges | rigs-51 r3 c3 |
| `voth_flagship` (boats) | `vehicles/voth_fleet_and_barges.glb` | - | Stern has no hull side: the castle block shows below the rail and the sternpost stands alone behind it | rigs-50 r6 c2 |
| `xanadu_cargo_ferry` (boats) | `godot/krator/ride_cars.gd` | LateenYard goes 41 cm into base | - | rigs-48 r5 c1-6 |
| `andaru_rheolith_fume_condenser_rig` (stations) | `stations/andaru_dzagh_kulanewa/andaru_rheolith_fume_condenser_rig.glb` | PullBar touches nothing: 16 cm to base | - | rigs-13 r3 c1-6 |
| `as_amber_seal_tally_vault_rig` (stations) | `stations/seers_amber/as_amber_seal_tally_vault_rig.glb` | FireboxDoor goes 29 cm into base | - | rigs-22 r2 c1-6 |
| `catch_bab_al_hawa_shaft_winch` (stations) | `catch_bowl/catch_bab_al_hawa_shaft_winch.glb` | SheavePulley goes 16 cm into base | - | rigs-04 r4 c1-6 |
| `coyote_peak_emerald_sluice_rig` (stations) | `coyote/coyote_peak_emerald_sluice_rig.glb` | EmeraldRiffleCradle touches nothing: 21 cm to base | - | rigs-11 r3 c1-6 |
| `dalab_god_cabinet_terminal_shrine_rig` (stations) | `dalab/dalab_god_cabinet_terminal_shrine_rig.glb` | GreatEyeIris goes 21 cm into base | - | rigs-06 r3 c1-6 |
| `dalab_ledge_cable_lift_winch_rig` (stations) | `dalab/dalab_ledge_cable_lift_winch_rig.glb` | CounterweightDrum goes 16 cm into base | - | rigs-06 r5 c1-6 |
| `dil_salpan_potash_calciner_rake_rig` (stations) | `stations/iziz_vassals/dil_salpan_potash_calciner_rake_rig.glb` | - | Rake hangs high above the pan and never touches the salt at any travel point | rigs-31 r1 c4 |
| `dv_golden_fleece_sluice_hammer_rig` (stations) | `stations/andaru_dzagh_kulanewa/dv_golden_fleece_sluice_hammer_rig.glb` | Camshaft touches nothing: 27 cm to Stamp_0 | - | rigs-14 r1 c1-6 |
| `dw_sacrificial_nickel_ash_retort_rig` (stations) | `stations/fleet_born/dw_sacrificial_nickel_ash_retort_rig.glb` | WindlassCrank touches nothing: 18 cm to base | - | rigs-18 r5 c1-6 |
| `eternian_anker_clock_parade_rig` (stations) | `stations/eternian_state/eternian_anker_clock_parade_rig.glb` | WheelShaft touches nothing: 16 cm to base | - | rigs-16 r1 c1-6 |
| `eternian_pneumatic_tube_dispatch_rig` (stations) | `stations/eternian_state/eternian_pneumatic_tube_dispatch_rig.glb` | PressureBell touches nothing: 18 cm to base | - | rigs-16 r2 c1-6 |
| `fg_chimes_gorge_stair_gin_hoist_rig` (stations) | `fellgangs/fg_chimes_gorge_stair_gin_hoist_rig.glb` | SuspendedSledgeHook leaves what holds it by 25 cm | - | rigs-07 r3 c1-6 |
| `gihon_opal_barge_wharf_crane` (stations) | `stations/xanadu_frontier/gihon_opal_barge_wharf_crane.glb` | - | Hoist rope ends at the jib tip; no rope runs back to the treadwheel, so the wheel lifts nothing | rigs-37 r4 c3 |
| `hayrant_cyber_totem_resonator_rig` (stations) | `stations/eternian_state/hayrant_cyber_totem_resonator_rig.glb` | WheelShaft touches nothing: 21 cm to base | - | rigs-17 r1 c1-6 |
| `hayrant_sheritu_larch_flume_gate_rig` (stations) | `stations/eternian_state/hayrant_sheritu_larch_flume_gate_rig.glb` | - | waterwheel floats beside the flume with no axle or bearing | rigs-17 r2 c3 |
| `hyk_nephtos_trireme_ram_slipway_capstan_rig` (stations) | `stations/hykkousoi_scyvoi/hyk_nephtos_trireme_ram_slipway_capstan_rig.glb` | - | Capstan has no rope to the ram and there is no slipway or cradle to haul on | rigs-32 r5 c1 |
| `hyk_trigon_karst_orchid_cliff_winch_rig` (stations) | `stations/hykkousoi_scyvoi/hyk_trigon_karst_orchid_cliff_winch_rig.glb` | - | Basket rope hangs from a small bracket on the frame; the top sheave wheel carries no rope | rigs-32 r3 c3 |
| `islander_ceremonial_kava_pounder_rig` (stations) | `stations/ringsea_throne/islander_ceremonial_kava_pounder_rig.glb` | BalanceBeam touches nothing: 18 cm to base | - | rigs-20 r1 c1-6 |
| `kautoa_royal_shell_mint_drill_rig` (stations) | `stations/ringsea_throne/kautoa_royal_shell_mint_drill_rig.glb` | Spindle touches nothing: 17 cm to base | - | rigs-19 r4 c1-6 |
| `kl_ikki_sampo_valgevask_forge_rig` (stations) | `stations/andaru_dzagh_kulanewa/kl_ikki_sampo_valgevask_forge_rig.glb` | PullBar touches nothing: 23 cm to base | - | rigs-14 r2 c1-6 |
| `kl_suudme_kellakoda_clearing_bell_rig` (stations) | `stations/andaru_dzagh_kulanewa/kl_suudme_kellakoda_clearing_bell_rig.glb` | EscapementWheel touches nothing: 17 cm to base | - | rigs-14 r4 c1-6 |
| `krg_notch_gate_tusk_portcullis_winch_rig` (stations) | `stations/south_rim/krg_notch_gate_tusk_portcullis_winch_rig.glb` | - | Winch on the pillar has no chain or rope to the gate; the portcullis hangs on one short rod | rigs-39 r1 c4 |
| `lily_opium_cake_press` (stations) | `stations/xanadu_guilds/lily_opium_cake_press.glb` | - | Press plate drops away from the screw; the screw stays put and a gap opens at 55% | rigs-40 r6 c5 |
| `liz_nest_fermat_incubation_cradle_rig` (stations) | `lizardmen/liz_nest_fermat_incubation_cradle_rig.glb` | - | dome lifts off its ring and floats clear above the posts at 25% and 55% | rigs-05 r6 c5 |
| `liz_panemone_reed_windmill_rig` (stations) | `lizardmen/liz_panemone_reed_windmill_rig.glb` | VerticalShaft goes 23 cm into base | - | rigs-06 r1 c1-6 |
| `lux_celadon_dragon_kiln_damper_rig` (stations) | `stations/eternian_state/lux_celadon_dragon_kiln_damper_rig.glb` | - | damper lever, plate and weight float above the chimney with no pivot | rigs-16 r5 c4 |
| `lw_cullet_glassblowing_gloryhole_rig` (stations) | `stations/glaziers/lw_cullet_glassblowing_gloryhole_rig.glb` | - | Blue sign plate covers the glory hole opening, blocking the mouth of the furnace | rigs-35 r3 c1 |
| `lw_potch_moonglass_wet_gangsaw_rig` (stations) | `stations/glaziers/lw_potch_moonglass_wet_gangsaw_rig.glb` | - | Gangsaw blades run in the air well above the stone block and never cut it | rigs-35 r4 c4 |
| `lw_stair_foot_fifth_assay_balance_rig` (stations) | `stations/glaziers/lw_stair_foot_fifth_assay_balance_rig.glb` | - | Balance pans hang from the fixed top bar, not from the tilting beam ends | rigs-36 r1 c4 |
| `noahs_regret_lantaka_proofing_battery_rig` (stations) | `stations/ringsea_throne/noahs_regret_lantaka_proofing_battery_rig.glb` | - | cannon floats clear above its carriage; the carriage is two separate slabs | rigs-20 r6 c3 |
| `qiblai_oilfield_pump_and_still` (stations) | `stations/xanadu_frontier/qiblai_oilfield_pump_and_still.glb` | - | Pump rod swings diagonally with the beam and stays in the air, well above and beside the wellhead stub | rigs-30 r2 c5 |
| `scr_captive_pen_shaduf_cage_rig` (stations) | `stations/bandits_screamers_mercs/scr_captive_pen_shaduf_cage_rig.glb` | - | sweep splits in two: the inner half stays put while the outer half tilts away | rigs-22 r3 c4 |
| `shim_blitrit_screw_vat_rig` (stations) | `stations/voth_arcologies/shim_blitrit_screw_vat_rig.glb` | - | screw stub floats above the beam and the turning handle floats between beam and press plate | rigs-14 r6 c4 |
| `voth_solstice_sun_brazier_altar_rig` (stations) | `stations/voth_arcologies/voth_solstice_sun_brazier_altar_rig.glb` | WheelShaft touches nothing: 31 cm to base | - | rigs-14 r5 c1-6 |
| `vrv_cloudstep_madder_weld_fulling_trough_rig` (stations) | `stations/giants/vrv_cloudstep_madder_weld_fulling_trough_rig.glb` | - | Fulling mallets swing high above the trough and never reach the cloth | rigs-35 r2 c4 |
| `vrv_gatestep_boulder_deadfall_release_rig` (stations) | `stations/giants/vrv_gatestep_boulder_deadfall_release_rig.glb` | - | Deadfall never releases: the boulders stay in the same place on the rack in all travel cells | rigs-35 r1 c4 |
| `wdn_cliff_counterweight_basket_derrick_rig` (stations) | `stations/south_rim/wdn_cliff_counterweight_basket_derrick_rig.glb` | - | Basket and counterweight ropes stop at the beam and do not pass over the pulley, which hangs empty between them | rigs-36 r3 c4 |
| `xau_horse_whim_hoist` (stations) | `stations/xanadu_gold/xau_horse_whim_hoist.glb` | WhimDrum leaves what holds it by 30 cm | - | rigs-41 r3 c1-6 |
| `xau_mint_rolling_mill` (stations) | `stations/xanadu_gold/xau_mint_rolling_mill.glb` | - | Legs of both feed tables end in mid-air beside the wooden block, well above the floor | rigs-43 r1 c3 |
| `xau_rag_and_chain_pump` (stations) | `stations/xanadu_gold/xau_rag_and_chain_pump.glb` | - | Both crank handles fly off: the wooden grips float in the air clear of the crank arms at every travel point | rigs-41 r5 c4 |
| `xau_sultans_assay_balance_case` (stations) | `stations/xanadu_gold/xau_sultans_assay_balance_case.glb` | - | Tray with weights hovers in the air in front of the table edge, touching nothing | rigs-42 r6 c3 |
| `xg_dye_vat_rig` (stations) | `stations/xanadu_guilds/xg_dye_vat_rig.glb` | BucketRope goes 37 cm into base | - | rigs-38 r3 c1-6 |
| `yuni_grand_vault_geothermal_governor` (stations) | `yuni/yuni_grand_vault_geothermal_governor.glb` | ArcSwitchRing jumps 90 cm when the loop restarts | - | rigs-09 r5 c1-6 |
| `zeijani_alecap_copper_retort_still_rig` (stations) | `stations/ringsea_throne/zeijani_alecap_copper_retort_still_rig.glb` | - | valve wheel floats above the still, and the pipe ends in the air short of the barrel | rigs-19 r3 c4 |
| `zeijani_rolling_tuff_gate_counterweight_rig` (stations) | `stations/ringsea_throne/zeijani_rolling_tuff_gate_counterweight_rig.glb` | - | counterweight rope ends well below the pulley wheel | rigs-19 r1 c3 |
| `jj_royal_state_howdah_cart` (trailers) | `vehicles/frontier_barges_wagons_artillery.glb` | - | Gold dome is a hollow shell hovering over the roof; its shadow ring shows the gap | props-33 r6 c6 |
| `yuni_high_wheel_caravan_wagon` (trailers) | `vehicles/frontier_barges_wagons_artillery.glb` | - | Wicker canopy floats above the wagon box, a clear gap along both sides and no hoops or posts | rigs-54 r4 c3 |

### Setpieces, ruins, trade goods and vehicles: 99 pieces at severity 3

| Piece | File | Measured | Judged from the pictures | Picture |
|---|---|---|---|---|
| `Korona_SafePathHumCairn` (setpieces) | `korona/cluster3_trailside_kit.glb` | a loose part 47 cm from the rest (mat_kor_hum_carved, mat_kor_tepui_quartzite, about 2.17 m across) | Turquoise ball floats about a metre above the slab with no post or tether | props-08 r6 c1 |
| `Locus_PipelineExpansionLoopAndGauge` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | a loose part 32 cm from the rest (mat_copper_coil, mat_brass_machined, about 1.04 m across) (and 1 more) | Pipe segments do not meet: open wedge gaps at the bends of the loop | props-20 r4 c1 |
| `Stair_TheodigaBoreDiversWinchCamp` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | a loose part 50 cm from the rest (mat_riveted_iron, about 1.83 m across) (and 1 more) | Winch drum floats between tripod legs: no bearings, crank or rope down the bore | props-05 r6 c1 |
| `Twins_SkylightBreakdownLadder` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | a loose part 1.16 m from the rest (mat_titanium_basalt, mat_cave_lichen_ochre, about 11.36 m across) | Stone skylight ring hangs in the air, held only by the ladder touching it | props-06 r3 c5 |
| `slSub` (vehicles) | `vehicles/port-ships.glb` | a loose part 48 cm from the rest (dark, about 2.89 m across) (and 8 more) | Tail fins hang in the water well behind the hull, with a visible gap [med confidence] | props-37 r3 c6 |
| `voth_city_caravan_cart` (vehicles) | `vehicles/carts-sleds.glb` | a loose part 38 cm from the rest (wood, about 1.61 m across) (and 2 more) | Cart, ox and drivers are a few raw blocks; solid discs sunk in the box sides, the ox has a cube for a head | props-32 r2 c3 |
| `Catch_StalkerAmbushWreckAndHarpoonLine` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | - | Wreck is a plain tilted wooden box with two rings on top; reads as a giant handbag; Wheel rings have no spokes or axle and stick out of the box top, joined to nothing sensible | props-05 r6 c3 |
| `Compass_BronzePlugFeatherSplitTor` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | - | Wedges float in the air between the two stones; no split for them to sit in [med confidence]; Split tor is two smooth eggs with masonry joints on them, resting on their tips | props-20 r6 c3 |
| `Verge_RustedFunicularCarWreck` (setpieces) | `tabisti/east_abyss_trailside_kit.glb` | - | Rusted car is covered in a camouflage brick pattern on every face; no rust or metal; Funicular car is a closed box with no windows, doors or bogies | props-19 r4 c5 |
| `WarCamp_CounterweightTrebuchet` (setpieces) | `props/world/war_camps_fortification_kit.glb` | - | Trebuchet has no long throwing arm or sling; the arm is a short stub over the frame; Counterweight box stands on its own legs beside the frame, so it cannot fall or drive the arm [med confidence] | props-19 r1 c3 |
| `anr_hand_winch` (ruins) | `props/ruins/longminute.glb` | - | The support legs stop in mid-air inside the timber frame; they do not reach the sills or the floor | props-02 r1 c5 |
| `anr_rocket_rack` (ruins) | `props/ruins/tether.glb` | a loose part 38 cm from the rest (mat_olive_paint, mat_st_rocket, about 1.01 m across) (and 4 more) | - | props-04 r4 c5-6 |
| `anr_rocket_rack__v1` (ruins) | `props/ruins/tether.glb` | a loose part 32 cm from the rest (mat_olive_paint, mat_st_rocket, about 1.01 m across) (and 3 more) | - | props-04 r5 c1-2 |
| `dv_brazier` (ruins) | `props/ruins/ruins_common.glb` | - | Stand's leg tops stop short of the bowl; a gap shows between at least the front leg and the bowl | props-04 r2 c6 |
| `Almua_DipLagoonSaltPanWindlass` (setpieces) | `props/voth_sw_trailside_kit.glb` | - | Windlass has no crank or handspikes, and the roller lies on the leg tops without bearings | props-14 r6 c3 |
| `BatteredIsle_ChiselledLintelAndDrawdownGongWell` (setpieces) | `props/eternia_nw_valley_trailside_kit.glb` | - | Gong hangs in the air below its bracket with no cord; bracket ends above it | props-10 r6 c1 |
| `BdtFg_FeatherTallyCairn` (setpieces) | `props/outlaws/bdt_fg_trailside_kit.glb` | - | Dark horn or feather floats in the air beside the cairn, touching nothing | props-12 r2 c2 |
| `BdtXb_CaltropRopeDrop` (setpieces) | `props/outlaws/bdt_xb_trailside_kit.glb` | - | Caltrops and rope barely show; it reads as two huge faceted balls | props-14 r2 c5 |
| `BdtXb_InvertedBlackWheel` (setpieces) | `props/outlaws/bdt_xb_trailside_kit.glb` | - | Black plates float on a slanting thread through the wheel, one well clear of it | props-14 r3 c4 |
| `Catch_BittaAshBoilingHearth` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | a loose part 31 cm from the rest (mat_weathered_larch, about 1.01 m across) (and 2 more) | - | props-07 r4 c3-4 |
| `Catch_LassoFreightTransferYard` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | a loose part 37 cm from the rest (mat_riveted_iron, mat_cast_bronze, about 6.69 m across) | - | props-05 r4 c1-2 |
| `Catch_WhiteDragonYardangShelterSlot` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | - | Shelter slot is two rows of white egg shapes; reads as eggs or marshmallows, not rock | props-06 r1 c1 |
| `Catch_YardangStormShelterAndWreck` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | - | Yardang is a row of overlapping egg shapes; reads as a giant grub, not wind-cut rock | props-05 r5 c5 |
| `Compass_NoIronThirdStoneStele` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | - | Pillar corner stabs through the round bronze disc, leaving a white spike across it | props-20 r6 c1 |
| `Coyote_OutlandGateSeedBurnPit` (setpieces) | `coyote/coyote_outlands_trailside_kit.glb` | a loose part 34 cm from the rest (mat_coyote_hum_face, about 1.39 m across) (and 4 more) | - | props-07 r1 c3-4 |
| `DW_CyclopeanNephriteMooringRing` (setpieces) | `props/fleetborn_drownlands_trailside_kit.glb` | - | Green block with a hoop on top reads as a giant padlock, not a mooring ring | props-10 r6 c3 |
| `Drum_WreckPalisadeAndTyreWatchpost` (setpieces) | `props/voth_sw_trailside_kit.glb` | - | Tower and palisade wear a red-green-cream camouflage patchwork; wrecked steel does not read | props-14 r5 c3 |
| `Dzagh_KoshkiRopewayPost` (setpieces) | `props/andaru_dzagh_kulanewa_trailside_kit.glb` | - | Ropeway post has no line in or out; pulley holds one basket on a short rope | props-10 r1 c1 |
| `FreeClans_NineClanBoundaryPillar` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | - | Small studs around the bronze disc float clear of the stone | props-07 r4 c1 |
| `Godsgate_FourTongueRimeShrine` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | - | Horizontal ice shards hang beside and behind the shrine; many touch nothing | props-07 r4 c6 |
| `Korona_BearTrapJaw` (setpieces) | `korona/korona_carnivore_traps.glb` | - | Rows of black teeth float in the air above the jaw lobes, attached to nothing | props-09 r2 c4 |
| `Korona_ManEaterPitcher` (setpieces) | `korona/korona_carnivore_traps.glb` | - | Pitcher's lid floats above the rim with no stalk or hinge | props-09 r1 c5 |
| `Matok_GroundedShipHullTollCistern` (setpieces) | `props/eternia_nw_valley_trailside_kit.glb` | - | Ship hull is a round tapered tub on blocks; no bow, keel or planking | props-10 r4 c1 |
| `Nazar_OrdinatorAntiHistorianWarningPylon` (setpieces) | `props/voth_sw_trailside_kit.glb` | - | Dark drum floats below its arm with no cord joining them | props-14 r6 c1 |
| `Outlaws_BrokenCountAndSaltThirsters` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | - | Barrel platform and the arched stone under it hover off the floor; their shadow falls clear below [med confidence] | props-08 r1 c4 |
| `Outlaws_GlassEatersAndTinSkulls` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | - | Tin skulls are plain blotched balls on poles; no face or eye holes | props-08 r1 c5 |
| `PM_OchreQuarryMortarAndCakes` (setpieces) | `korona/cluster3_trailside_kit.glb` | - | Work plank juts out level from the rock, its outer end over air with no support | props-08 r5 c1 |
| `Parabola_AncientHighwayWaterBoard` (setpieces) | `catch_bowl/catch_oases_and_stops_compounds.glb` | - | Script on the rear face of the board is mirrored | props-05 r6 c6 |
| `Qiblai_KoraPrayerWheelChorten` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | - | Prayer wheel is sunk half into a solid wall with no recess, axle or handle; it could not turn | props-20 r5 c3 |
| `ReedLake_PumaProwMooringAndMudHearth` (setpieces) | `tabisti/east_abyss_trailside_kit.glb` | - | Reed prow roll slants through the air between the mooring posts, tied to nothing [med confidence] | props-19 r5 c3 |
| `SEWall_CopperVeinFrozenStalker` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | - | Stalker is a lumpy ovoid on a few sticks with one antenna; does not read as a machine | props-08 r1 c1 |
| `Sunstep_MelinbruOrchardAndDroverTrough` (setpieces) | `props/world/south_rim_extraplanar_trailside_kit.glb` | - | Drover trough is a solid stone block with no basin or water [med confidence] | props-18 r3 c3 |
| `Throne_DeadAirCanaryWarningCairn` (setpieces) | `props/world/ringsea_throne_trailside_kit.glb` | - | Hanging canary cage is half inside the pink cap stone; second cage is half buried in the boulder | props-17 r3 c1 |
| `Twins_ChokeGaugeAndValePortal` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | - | Portal is three huge featureless dark blocks; only a small sign and a post give detail | props-06 r3 c3 |
| `Twins_CliffCutPassingBay` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | - | Cliff is a single flat box wall; no rock form or cut marks | props-06 r5 c5 |
| `Twins_GuidesNeedleRimeSlot` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | - | Slot is two enormous plain cubes with a gap; no rock form at all | props-06 r5 c1 |
| `Twins_HallOfTallyMarksCistern` (setpieces) | `frontier/frontier_trailside_setpieces.glb` | a loose part 31 cm from the rest (mat_rime_aufeis, about 2.47 m across) (and 20 more) | - | props-07 r5 c3-4 |
| `Twins_HallOfTallyMarksVault` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | a loose part 41 cm from the rest (mat_four_tongue_board, about 3.15 m across) (and 21 more) | - | props-06 r1 c3-4 |
| `Twins_RedCisternAmbushCourt` (setpieces) | `catch_bowl/twins_passes_compounds.glb` | - | Thick brick slab juts from one wall at head height with no support under its free end | props-06 r4 c5 |
| `Yuni_GateStencilMilestoneAndArcPost` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | - | Stone corner stabs through the middle of the stencil plaque and hides the letters; its sides stand off in the air | props-20 r3 c3 |
| `Yuni_QanatMotherWellAndWindcatcher` (setpieces) | `yuni/yuni_qiblai_geomancer_trailside_kit.glb` | - | Tile panel is a flat box cut into jagged pieces by the round tower | props-20 r3 c5 |
| `Zeijani_LavaTubePoisonSallyMouth` (setpieces) | `props/world/ringsea_throne_trailside_kit.glb` | - | Boulder fills the whole doorway and cuts through the right jamb and lintel; no tube mouth to enter | props-16 r6 c1 |
| `container_corded_bale` (trade) | `props/trade/container_corded_bale.glb` | - | Bale reads as an inflatable boat: a hollow padded frame sitting on a round bundle | props-22 r5 c1 |
| `frostoat_sheaf` (trade) | `props/trade/frostoat_sheaf.glb` | - | Sheaves are smooth hourglass solids with stripes; no stalks or ears | props-24 r6 c1 |
| `kautoa_shell_money_pearl_chest` (trade) | `props/trade/kautoa_shell_money_pearl_chest.glb` | - | Chest lid hovers above the box with no hinge or contact | props-26 r1 c5 |
| `pirate_prize_plunder_sea_chest` (trade) | `props/trade/pirate_prize_plunder_sea_chest.glb` | - | Chest lid hovers tilted over the box with no hinge or contact | props-28 r1 c1 |
| `precision_gearbox` (trade) | `props/trade/precision_gearbox.glb` | - | Precision gearbox is loose gears on a wooden box under an empty frame; no shafts or casing | props-28 r3 c3 |
| `stone_honey_jar_crate` (trade) | `props/trade/stone_honey_jar_crate.glb` | - | Jar necks have holes: only two thin strips hold each stopper, with the background seen between | props-29 r6 c6 |
| `anc_pod` (vehicles) | `vehicles/motor-vehicles.glb` | - | Wheels cannot be seen: they sit inside the body, whose skin closes the arches in front of them | props-36 r1 c5 |
| `anc_police` (vehicles) | `vehicles/motor-vehicles.glb` | - | Wheels cannot be seen: they sit inside the body, whose skin closes the arches in front of them | props-36 r2 c3 |
| `anc_saloon` (vehicles) | `vehicles/motor-vehicles.glb` | - | Wheels cannot be seen: they sit inside the body, whose skin closes the arches in front of them | props-36 r2 c1 |
| `anc_tram` (vehicles) | `vehicles/motor-vehicles.glb` | a loose part 31 cm from the rest (bronze, about 82 cm across) (and 22 more) | - | props-36 r3 c5-6 |
| `anc_utility` (vehicles) | `vehicles/motor-vehicles.glb` | - | Wheels cannot be seen: they sit inside the body, whose skin closes the arches in front of them | props-36 r3 c2 |
| `anc_van` (vehicles) | `vehicles/motor-vehicles.glb` | - | Wheels cannot be seen: they sit inside the body, whose skin closes the arches in front of them | props-36 r2 c5 |
| `at_rail_loco` (vehicles) | `vehicles/carts-sleds.glb` | - | Plain box with a slab on top; no cab, windows or grilles that read as a locomotive | props-31 r6 c5 |
| `beastRookery` (vehicles) | `vehicles/ringsea.glb` | a loose part 31 cm from the rest (wood, about 4.21 m across) (and 24 more) | - | props-38 r6 c1-2 |
| `beastWaa` (vehicles) | `vehicles/ringsea.glb` | a loose part 39 cm from the rest (paint, about 1.81 m across) (and 6 more) | - | props-38 r2 c3-4 |
| `cut_marble_coal_sledge_dray` (vehicles) | `vehicles/frontier_barges_wagons_artillery.glb` | inside-out faces, 7.8 m2 | - | rigs-54 r5 c1-6 |
| `dalabGrainBarge` (vehicles) | `vehicles/ringsea.glb` | a loose part 30 cm from the rest (thatch, about 12.45 m across) (and 2 more) | - | props-40 r3 c1-2 |
| `eternian_wrack_cart` (vehicles) | `vehicles/carts-sleds.glb` | - | Weed heap pokes out through the underside of the cart bed | props-33 r1 c4 |
| `fg_tyre_runner_ice_sledge` (vehicles) | `vehicles/fellgang_sledges_and_vardos.glb` | inside-out faces, 2.5 m2 | - | rigs-55 r1 c1-6 |
| `hykGalleon` (vehicles) | `vehicles/ringsea.glb` | a loose part 38 cm from the rest (metal, about 13.60 m across) (and 38 more) | - | props-39 r2 c3-4 |
| `hykHexareme` (vehicles) | `vehicles/ringsea.glb` | a loose part 36 cm from the rest (metal, paint, about 1.28 m across) (and 22 more) | - | props-38 r5 c1-2 |
| `hykPearl` (vehicles) | `vehicles/ringsea.glb` | a loose part 85 cm from the rest (metal, about 1.01 m across) (and 18 more) | - | props-38 r5 c3-4 |
| `islanderKorakora` (vehicles) | `vehicles/ringsea.glb` | a loose part 44 cm from the rest (cloth, paint, about 6.92 m across) (and 39 more) | - | props-39 r4 c5-6 |
| `iz_scorpio` (vehicles) | `vehicles/mechs.glb` | - | All the claw feet are cut off from the legs: a clear gap of air at each ankle | props-35 r5 c4 |
| `izizLighter` (vehicles) | `vehicles/ringsea.glb` | a loose part 72 cm from the rest (rope, about 6.17 m across) (and 5 more) | - | props-39 r1 c5-6 |
| `izizTurtle` (vehicles) | `vehicles/ringsea.glb` | - | Smoke from the dragon head is a solid white lumpy balloon larger than the bow | props-38 r1 c3 |
| `jj_kulam_lotus_punt` (vehicles) | `vehicles/frontier_barges_wagons_artillery.glb` | inside-out faces, 1.0 m2 | - | rigs-49 r4 c1-6 |
| `jj_royal_state_howdah_cart` (vehicles) | `vehicles/frontier_barges_wagons_artillery.glb` | inside-out faces, 9.7 m2 | - | rigs-54 r1 c1-6 |
| `pa_hand_cart` (vehicles) | `vehicles/carts-sleds.glb` | - | Wheels are bare tyre rings with no hub, spokes or axle, so nothing joins them to the cart | props-32 r4 c1 |
| `riaEastPalaceBarge` (vehicles) | `vehicles/ringsea.glb` | a loose part 37 cm from the rest (metal, about 2.79 m across) (and 20 more) | - | props-40 r1 c5-6 |
| `riaWestPalaceBarge` (vehicles) | `vehicles/ringsea.glb` | a loose part 36 cm from the rest (glaze, about 7.55 m across) (and 39 more) | - | props-40 r1 c3-4 |
| `scyvoi_cart_supply` (vehicles) | `vehicles/carts-sleds.glb` | - | Prop post stands alone in front of the cart, touching neither shaft; shafts hang in the air | props-32 r6 c1 |
| `scyvoi_wagon_chief` (vehicles) | `vehicles/carts-sleds.glb` | a loose part 33 cm from the rest (brass, about 29 cm across) (and 20 more) | - | props-32 r5 c3-4 |
| `scyvoi_wagon_chief__v1` (vehicles) | `vehicles/carts-sleds.glb` | a loose part 33 cm from the rest (brass, about 29 cm across) (and 20 more) | - |  |
| `slCarrier` (vehicles) | `vehicles/port-ships.glb` | a loose part 1.08 m from the rest (white, white, about 9.02 m across) (and 18 more) | - | props-37 r3 c3-4 |
| `slCarrier__v1` (vehicles) | `vehicles/port-ships.glb` | a loose part 1.08 m from the rest (white, white, about 9.02 m across) (and 18 more) | - |  |
| `slSub__v1` (vehicles) | `vehicles/port-ships.glb` | a loose part 48 cm from the rest (dark, about 2.89 m across) (and 8 more) | - |  |
| `tg_trolley` (vehicles) | `vehicles/motor-vehicles.glb` | - | No wheels, axles or running gear visible; the rail trolley is a platform hanging over the ground [med confidence] | props-37 r2 c4 |
| `vothBarge` (vehicles) | `vehicles/ringsea.glb` | a loose part 38 cm from the rest (paint, about 1.81 m across) (and 1 more) | - | props-39 r3 c3-4 |
| `vothChitin` (vehicles) | `vehicles/ringsea.glb` | a loose part 46 cm from the rest (paint, about 1.81 m across) | - | props-38 r4 c5-6 |
| `vothFlagship` (vehicles) | `vehicles/ringsea.glb` | a loose part 38 cm from the rest (sail:voth-green, wood, about 2.57 m across) (and 5 more) | - | props-38 r2 c1-2 |
| `vothJunk` (vehicles) | `vehicles/ringsea.glb` | a loose part 32 cm from the rest (tile, about 16.78 m across) (and 4 more) | - | props-39 r2 c1-2 |
| `vothPleasure` (vehicles) | `vehicles/ringsea.glb` | a loose part 45 cm from the rest (metal, about 1.37 m across) (and 4 more) | - | props-39 r3 c5-6 |
| `voth_flagship` (vehicles) | `vehicles/voth_fleet_and_barges.glb` | a loose part 77 cm from the rest (mat_voth_tzun_gilt, about 66 cm across) (and 15 more) | - | rigs-50 r6 c1-6 |
| `voth_narrows_ferry` (vehicles) | `vehicles/voth_fleet_and_barges.glb` | a loose part 42 cm from the rest (mat_voth_naval_bronze, mat_voth_tzun_gilt, about 77 cm across) (and 4 more) | - | rigs-51 r4 c1-6 |
| `xa_dugout` (vehicles) | `vehicles/ringsea.glb` | - | A solid plank-topped beam with a wedge at each end; not hollow, no place to sit, not a dugout | props-40 r4 c5 |
| `xanaduCarrack` (vehicles) | `vehicles/ringsea.glb` | a loose part 48 cm from the rest (metal, about 1.01 m across) (and 39 more) | - | props-39 r1 c3-4 |

### Furniture templates repeated over the cultures: 18 templates, 129 pieces at severity 3

| Template | Pieces | Fault | Example |
|---|---|---|---|
| `<culture>_court_statue` | 15 | Statue is stacked plain boxes on a pole; no figure readable | `ashnomad_court_statue`, cat1-06 r1 c3-4 |
| `<culture>_trade_armour_stand` | 14 | Armour is a stack of plain boxes with a ball for a head | `ashnomad_trade_armour_stand`, cat1-07 r2 c5-6 |
| `<culture>_common_screen` | 11 | Three separate leaves stand apart at angles with a clear gap; no hinges or feet join them | `ashnomad_common_screen`, cat1-05 r2 c1-2 |
| `<culture>_court_screen` | 11 | Three separate leaves stand apart at angles with a clear gap; no hinges or feet join them | `ashnomad_court_screen`, cat1-05 r8 c7-8 |
| `<culture>_common_fire` | 9 | Four posts stand loose round the fire bowl, touching neither the bowl nor its foot | `ashnomad_common_fire`, cat1-04 r7 c3-4 |
| `<culture>_court_fire` | 9 | Four posts stand loose round the fire bowl, touching neither the bowl nor its foot | `ashnomad_court_fire`, cat1-05 r6 c7-8 |
| `<culture>_trade_hayrack` | 9 | Hay is one pale egg-shaped ball stuck on the rack bars, leaf-patterned | `ashnomad_trade_hayrack`, cat1-07 r4 c3-4 |
| `<culture>_trade_forge` | 9 | Stepped hood hangs above the hearth with nothing holding it but thin rods at one side | `painted_trade_forge`, cat2-06 r8 c1-2 |
| `<culture>_trade_vat` | 8 | Four black uprights stand clear of the vat, touching neither its bands nor its body | `painted_trade_vat`, cat2-07 r2 c7-8 |
| `<culture>_works_meat_rack` | 7 | Meat hangs in mid-air well below the hooks, joined to nothing | `ashnomad_works_meat_rack`, cat1-08 r1 c1-2 |
| `<culture>_works_bread_oven` | 7 | flue hangs in the air behind the oven, joined only by a thin slanting rod | `dalab_works_bread_oven`, cat1-16 r2 c1-2 |
| `<culture>_common_rack` | 4 | folded cloths stand in the air below the hooks, stiff as planks, nothing holding them | `islander_common_rack`, cat1-42 r2 c1-2 |
| `<culture>_trade_anvil` | 4 | Anvil has the same reddish brown wood look as its stump | `timpar_trade_anvil`, cat2-36 r6 c5-6 |
| `<culture>_trade_kiln` | 3 | kiln is a bright mossy-green bottle, looks like a gourd or melon, not fired clay | `islander_trade_kiln`, cat1-43 r8 c1-2 |
| `<culture>_trade_stall` | 3 | Straw bedding looks like grey gravel | `voth_trade_stall`, cat2-44 r8 c3-4 |
| `<culture>_common_stool` | 2 | Stool legs stand clear of the round seat, which hangs in the air between them | `dzagh-vardzi_common_stool`, cat1-19 r5 c5-6 |
| `<culture>_common_store` | 2 | Store is three plain wooden boxes of different heights | `post-apoc_common_store`, cat2-08 r5 c5-6 |
| `<culture>_works_scribe_desk` | 2 | Writing top is loose parallel planks at stepped heights with gaps, floating above the frame | `vrivolci_works_scribe_desk`, cat2-46 r5 c5-6 |

### Single catalogue pieces: 90 at severity 3

| Piece | Measured | Judged from the pictures | Picture |
|---|---|---|---|
| `abyss_clay_oven` | - | Oven mouth is a flat, ragged black patch sticking out of the dome, not a recessed opening | cat1-01 r3 c1-2 |
| `abyss_granary_basket` | a loose part 33 cm from the rest (wicker, about 5.96 m across) | Big basket hangs above its corner posts without touching them; only a thin centre stub below | cat1-01 r4 c7-8 |
| `abyss_planter` | - | Soil shows as black wedges through a pink cone surface; no plant, looks like a broken drum lid | cat1-01 r6 c5-6 |
| `br_court_throne` | - | Skull crest is a white egg on a cube with two loose sticks beside it; crude on a throne | cat1-10 r4 c3-4 |
| `br_h_nest` | - | Nest is a solid straw cone pointing up; no hollow, reads as a haystack or roof | cat1-11 r3 c1-2 |
| `br_h_post_brazier` | - | Fire is a glowing square block sitting on the bowl | cat1-11 r4 c5-6 |
| `br_h_rope_wheel` | - | Eight-sided board cuts into a solid wood box; it could not turn and carries no rope | cat1-11 r6 c3-4 |
| `br_h_signal_brazier` | - | Fire is a glowing square block sitting on the bowl | cat1-11 r8 c1-2 |
| `br_h_smithy_forge` | a loose part 47 cm from the rest (metal, about 99 cm across) (and 4 more) | Heavy hood hangs in the air above the fire; short posts end well outside and below it | cat1-11 r8 c5-6 |
| `br_h_stall_goods` | - | Four spiky orange lumps hover above the ground; not recognisable as any goods | cat1-12 r1 c3-4 |
| `dv_rack_buckler_sword` | - | Bucklers lie flat in the air like plates, with sword blades running through them | cat1-18 r4 c7-8 |
| `fellgang_common_rope_wall` | - | Rope coils lie flat in the air below the pegs, touching neither peg nor wall | cat1-26 r5 c5-6 |
| `fellgang_common_wall_peg_rack` | - | Rope coils lie flat in the air below the pegs, touching neither peg nor wall | cat1-26 r7 c7-8 |
| `generic_fish` | - | Fish are heaps of grey pebbles on a board with loose square tail blocks beside them | cat1-28 r2 c1-2 |
| `generic_fruit_wild_pear` | - | Pears are straight cylinders standing on small balls, with stick stems; reads as candles or taps | cat1-30 r3 c5-6 |
| `geo_compass_ceramic_gimbal_table` | - | Four black posts stand loose round the finished table, attached to nothing | cat1-32 r8 c7-8 |
| `glazier_common_carpet` | - | A second carpet stands upright on edge, cutting straight through the floor carpet | cat1-33 r4 c5-6 |
| `hl_rep_horse_stall` | a loose part 46 cm from the rest (wood, thatch, about 2.03 m across) | - | cat1-35 r5 c7-8 |
| `hl_rep_plough` | - | two sticks, a beam and a black box; not readable as a plough, no share or mouldboard | cat1-35 r8 c1-2 |
| `hl_rep_workbench` | - | workbench is one long solid block of stone-like material, no legs, vice or tools | cat1-36 r7 c3-4 |
| `hl_rus_forge` | a loose part 31 cm from the rest (metal, stone, about 3.25 m across) | - | cat1-36 r8 c3-4 |
| `hl_tri_forge` | a loose part 40 cm from the rest (metal, rust, about 2.72 m across) | - | cat1-37 r6 c7-8 |
| `hookfleet_gill_safe_navigator_chair` | - | two blue back panels float above and behind the seat with no post joining them | cat1-38 r4 c7-8 |
| `iziz_ancient_core` | a loose part 36 cm from the rest (plastic, about 2.21 m across) (and 8 more) | - | cat1-44 r6 c5-6 |
| `iziz_court_painting` | - | painting is a blank cream striped panel in a gold frame | cat1-47 r4 c7-8 |
| `jimjam_court_new_fire_bowl` | - | black posts stand loose round the fire bowl, holding nothing | cat1-50 r6 c5-6 |
| `job_net_frame` | - | the net is a solid opaque corrugated sheet; no mesh | cat1-51 r4 c5-6 |
| `khaayken_poor_lamp` | - | lamp's flame is a flat glowing plank laid across the dish, with wood grain | cat1-52 r3 c5-6 |
| `lizardmen_common_medicine_hut_slab` | a loose part 30 cm from the rest (hide, chaosStone, about 2.22 m across) | - | cat1-57 r8 c1-2 |
| `of_lens_grinding_wheel` | - | Grinding wheel is embedded in a block on the table: no axle, crank or treadle, so it cannot turn | cat2-01 r3 c5-6 |
| `pa_bunk_stall` | a loose part 50 cm from the rest (plank, about 4.00 m across) | - | cat2-02 r4 c7-8 |
| `pa_chief_throne` | - | Chief's throne is two plain red boxes with bare sticks behind; no arms, no detail | cat2-02 r5 c5-6 |
| `pa_net_pile` | - | No net visible: smooth brown lumps and four red cylinders in a row | cat2-03 r3 c1-2 |
| `pa_pallet_load` | - | Bare solid plank slab: no load on it and no pallet gaps | cat2-03 r3 c5-6 |
| `pa_radio_sets` | - | Radio sets are three plain black boxes with one small dial each and nothing else | cat2-03 r5 c5-6 |
| `pa_sacks` | - | Sacks are three smooth ellipsoids like eggs or pebbles, with no neck or tie | cat2-03 r6 c1-2 |
| `pa_vice_bench` | - | Vice is a plain black box with no jaws, screw or handle | cat2-04 r1 c1-2 |
| `painted_burl_coolamon_set` | - | Coolamons read as two logs lying on a board: no hollow visible | cat2-04 r3 c1-2 |
| `ria_hongsa_lectern` | - | No bird readable: a grey ball on a column with a cone sticking up through the board edge | cat2-15 r8 c3-4 |
| `rustic_trade_still` | - | Still pot is covered in shaggy grey fleece or bone streaks, not copper | cat2-18 r6 c1-2 |
| `scrap_poor_car_seat` | - | Car seat is stacked plain grey boxes; no upholstery, headrest or recline | cat2-19 r4 c3-4 |
| `scrap_poor_store` | - | Store is three plain rusty boxes of different heights | cat2-19 r7 c1-2 |
| `scyvoi_brazier` | - | Three black legs stand upright round the bowl but do not touch it; the bowl rests on its own stem | cat2-23 r6 c3-4 |
| `scyvoi_common_art` | - | Trophy has no head: two bent tubes stick out of a bare board's corners | cat2-23 r7 c3-4 |
| `scyvoi_court_art` | - | Trophy has no head: two bent tubes stick out of a bare board's corners | cat2-24 r7 c3-4 |
| `sk_paktong_tally_scale` | - | Scale pans float below the beam on a dark bar of their own; no chains hang from the beam ends | cat2-29 r2 c1-2 |
| `sk_sharkskin_bellows` | - | Metal nozzle floats upright beside the bellows, joined to nothing | cat2-29 r3 c3-4 |
| `spider-lake_drawloom` | - | Loom has no warp threads, heddles or beams: a frame, a cloth sheet and a hanging board | cat2-30 r1 c3-4 |
| `talia_common_hearth` | - | Hearth is three stacked solid blocks with no opening or fire | cat2-31 r3 c5-6 |
| `talia_common_tub_armchair` | - | Armchair is a plain solid drum: no seat hollow, back or arms | cat2-31 r6 c7-8 |
| `talia_common_wall_niche` | - | Niche is a blank white solid slab with no recess or shelf | cat2-31 r7 c1-2 |
| `talovolci_hero_ogham_stele` | - | No ogham strokes visible: a bare stone post | cat2-32 r6 c5-6 |
| `timpar_bear_feast_trough` | - | Bear heads are plain black boxes at the ends; trough top is a solid lumpy bar, not hollow | cat2-34 r5 c3-4 |
| `timpar_slat_cuirass_stand` | - | Armour is a plain box with a red and black square; no slats or cuirass shape | cat2-36 r5 c5-6 |
| `timpar_totem_house_post` | - | Totem is a plain cylinder with small flat boxes stuck on one side; no carving, back bare | cat2-36 r6 c1-2 |
| `timpar_visor_war_helm` | - | War helm is a drum with boxes stuck on; cartoon face, not a helmet | cat2-37 r3 c7-8 |
| `tr_footbridge` | a loose part 1.22 m from the rest (metal, about 37 cm across) (and 7 more) | - | cat2-37 r5 c5-6 |
| `tr_planter` | - | Plant is a smooth green half-dome; looks like a watermelon in a box | cat2-37 r7 c3-4 |
| `tr_rubble_glass` | - | Broken glass is a thick brown slab, nothing like glass | cat2-37 r7 c7-8 |
| `tungang_common_enamel_sign` | - | Sign numerals are garbled and flipped; blotchy pixelated, board otherwise empty | cat2-38 r4 c5-6 |
| `tungang_common_ore_tub` | - | Wheels are flat discs lying on their sides on the rails; tub hovers clear above them | cat2-38 r8 c1-2 |
| `tungang_common_rota_board` | - | Numerals and coloured header are upside down (flipped top to bottom) | cat2-39 r1 c5-6 |
| `tungang_common_timetable` | - | Print is flipped top to bottom: digits inverted, red heading band at the foot | cat2-39 r2 c7-8 |
| `tungang_common_wash_trough` | - | Trough is a solid closed box with a flat top; taps run onto a lid | cat2-39 r3 c5-6 |
| `tungang_court_crew_mosaic` | - | Mosaic is upside down: gold figures hang heads-down from the red band, sunburst inverted | cat2-39 r5 c7-8 |
| `tungang_court_door_winch` | - | Rusty gear lies flat off the edge of the base, its shaft meshing with nothing; not linked to the wheel | cat2-39 r6 c1-2 |
| `voth_canoe` | - | Canoe hull is stepped straight blocks with gaps, decked flat; reads as a barge or raft | cat2-40 r5 c7-8 |
| `voth_court_painted_hanging` | - | Painted hanging is blank: a plain cream sheet with no picture | cat2-42 r7 c5-6 |
| `voth_craft_brewer` | a loose part 31 cm from the rest (wood, pewter, about 1.28 m across) | - | cat2-43 r3 c3-4 |
| `voth_shrine_urn` | - | Tall iron poles stand round the shrine, taller than the dome eaves, joined to nothing | cat2-44 r1 c5-6 |
| `voth_street_brazier` | - | A small glowing ring floats on the tip of the flame cone | cat2-44 r2 c3-4 |
| `voth_wayside_shrine` | a loose part 38 cm from the rest (metal, about 57 cm across) (and 2 more) | - | cat2-45 r2 c1-2 |
| `war_counterweight_onager_trebuchet` | - | Counterweight box sits on a slab with a row of straight rods hanging under it, joined to nothing below | cat2-46 r8 c5-6 |
| `xanadu_common_darchor` | - | Prayer flags are small squares hanging in the air; no visible lines between them | cat2-49 r2 c7-8 |
| `xanadu_common_paper_vat` | - | Vat is a solid stone block; no hollow, pulp or water | cat2-50 r1 c5-6 |
| `xanadu_court_floor_cushions` | - | Yellow bolster floats above the cushions; its shadow is well clear of it | cat2-52 r2 c3-4 |
| `xanadu_court_kubla_hanging` | - | Picture is upside down: the white dome hangs with its finial down, river coils above it | cat2-52 r6 c7-8 |
| `xanadu_court_kubla_tapestry` | - | Picture is upside down: dome hangs with its finial down, river coils above it | cat2-52 r7 c1-2 |
| `xanadu_court_relic_lamp` | - | Relic lamp is two overlapping plain cubes on a cone | cat2-53 r4 c7-8 |
| `xanadu_court_sultan_portrait` | - | Portrait shows no person, only a blue dot in a ring on blank cream | cat2-53 r7 c3-4 |
| `yonni_common_dual_spear_rack` | - | Shield lies flat like a tray, spears passing through its rim | cat2-57 r4 c3-4 |
| `yuni_court_mosaic_divan` | - | Three round cushions float well above the seat, shadows below them | cat2-59 r7 c5-6 |
| `yuni_order_globe_stand` | - | Four tall black rods stand round the globe touching nothing | cat2-60 r3 c1-2 |
| `yw_dosimeter_tally_stand` | - | Header text is upside down (flipped top to bottom) | cat2-61 r6 c1-2 |
| `yw_faraday_shrine_rack` | - | Foot sign text is upside down (flipped top to bottom) | cat2-61 r6 c3-4 |
| `yw_neural_busbar_console` | - | Front plate text is upside down (flipped top to bottom) | cat2-61 r6 c5-6 |
| `yw_radiation_lead_baffle` | - | Warning sign text is upside down (flipped top to bottom) | cat2-61 r7 c3-4 |
| `yw_siho_sealed_veil_cage` | - | Red sign text is upside down (flipped top to bottom) | cat2-61 r7 c5-6 |
| `yw_spek_stak_warning_board` | - | Warning text is upside down (flipped top to bottom) | cat2-61 r7 c7-8 |
| `zeijani_spirit_mask` | - | Mask, headdress slabs and side rods hang in the air as separate unconnected pieces | cat2-64 r7 c7-8 |
