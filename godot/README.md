# godot/: Krator in Godot

The Godot 4.7.2 project, and since 2026-12-15 Krator's only target (`CLAUDE.md` at the top; `GODOT-PLAN.md` is the plan).
New work goes here. `godot --path godot` opens the Gallery of everything ported so far. The rules for changes here are in
`godot/CLAUDE.md`, and every Godot run takes a lane (the top `CLAUDE.md`).

It began in October 2026 as the port spike (`GODOT-PLAN.md`, Phase 7), a test bench that opened Krator's exports to find out
what an importer lacks. The importers still print every guess they make as a **gap**; the first pass is in `GODOT-PLAN.md`
("The spike: first findings"), and the older sections below date from then.

Run on Windows with **Godot 4.7.2-stable** too (2026-10-08: the dhelv case and its tests; Verge's replay passes there). A fresh checkout needs
`godot --headless --path godot --import` once before a `--script` test, so the class names register. Written and first run on 2026-10-05 in a cloud container with **Godot 4.5-stable**: headless for the imports and the
`core/rand` test, and the Compatibility renderer (OpenGL on Mesa llvmpipe, under Xvfb) for the screenshots in
`godot/shots/` (gitignored). Forward+ on a real GPU has **not** been run yet: that, and the look, is tomorrow's job (`CHECKLIST.md`).

## The Catch and the Bowl, and its weather (2026-11-25)

The one scene here that is not a spike case. `catch_bowl.tscn` opens the **catch-bowl region** at the scale model's own
2 km a sample -- a 1,284 x 1,058 km box, heights -2,595 to 15,527 m, the sixteen sites as markers -- and gives it a
panel of the region's own weather: the Catch's black storm, the God-Bore, the rime whiteout, the dust season, the dead
heat and Mantis's monsoon, with the visibility, wind and sun of each, and whether it hides a Stalker.

```
python3 openworld/catch-bowl/tools/export_godot.py        # writes godot/data/catch-bowl from the model's rasters
godot --path godot catch_bowl.tscn                        # fly it: WASD/QE, drag to look, 1-7 switch weather
godot --path godot catch_bowl.tscn -- --at=jabal --weather=dust --up=60000 --back=95000
godot --headless --path godot --script res://tests/catchbowl/catch_bowl_test.gd   # 8 checks, exits 0
```

**It is the region's true shape, not the region.** catch-bowl is not cut yet -- it waits on three map edits and on the
owner's new scale model (`openworld/catch-bowl/PLAN.md` section 13) -- so there is no flora, no settlement drawn, no
road, and the ground is a 2 km grid rather than the metre-scale heightfield `krator/world_stream.gd` streams. When the
region is cut, the usual path replaces this and `krator/catch_bowl.gd` goes.

**The weather, optics and desert surface stack (`krator/atmos_fx.gd`, `krator/grit_fx.gd`, `krator/shimmer_fx.gd`)**:
`catch_bowl.gd` now runs on `KratorSky` (`krator/sky.gd`, 1.23 atm high-desert sky with the gas giant, rings, six moons
and AgX; `[` and `]` step the hour), with `89y-host-storm.js` horizon-first storm browning and Mie dust sun-aureole
(`shaders/sky.gdshader`), a ray-integrated height-bounded karaburan dust slab (`shaders/dust_slab.gdshader`), thermal
boil and grazing-angle inferior mirage (`shaders/shimmer.gdshader`, `H` toggles), Mie forward-scattered sand saltation
ribbons plus wandering helical dust devils (`shaders/saltation.gdshader`), brink-split stoss/slipface dunes with salt
pressure-ridge polygons and mineral quartz/halite glints (`shaders/catch_bowl_ground.gdshader`, `shaders/water_pan.gdshader`),
stratigraphic rock/landform shaders with per-instance sand/talus ground skirts (`shaders/desert_rock.gdshader`), and an
arid weathering mode (`k_weather.z = aridity`, `--aridity=<0..1>`, `A` in `look_lab.tscn`) in `shaders/lib/weather.gdshaderinc`.
Test: `godot --headless --path godot --script res://tests/desert/desert_graphics_test.gd`.

## The Gallery and the Host's minimap (2026-11-25)

**`godot --path godot` opens the Gallery** (`gallery.tscn`, `gallery.gd`; the list is `krator/gallery_nav.gd`): every
ported build, by section, as a card. A card whose data is here opens in Godot ("Open in Godot"). A card whose data is
not here (an LFS pointer, or the character pieces) shows the command that fetches it ("Copy fetch command"), and "Try
anyway" opens the host, which reports the gap instead of crashing. Search box, section toggles, "Ready only"; Enter
opens the first ready match, Esc clears the search. The world cases come from `spike.gd`'s `all_cases()`: `CASES`,
then any `data/` folder holding a `world.json`, `biome.json` or `region.glb`, then the oidong places.

**Every host has a way back**: the `<< Gallery` button in its overlay, or F2 (spike, `walk.tscn`, `catch_bowl.tscn`,
`look_lab.tscn`, `character_lab.tscn`). **M, or the Map button, opens the minimap** (`krator/minimap.gd`,
`KratorMinimap`): relief, roads and sites, your dot and view wedge, the pin, moving carts (walk) or trains (catch-bowl),
hover names, wheel zoom, drag pan, Follow, Large/Small. A click flies the camera there (Shift-click in walk mode walks
there). The spike's other keys: H/F1 hides the chrome, C is the pin tool (or double-click), G flies to the pin, F4
prints the gap report (that key was F2 before the Gallery).

`--spike` keeps the old start (hyperjungle) and skips the Gallery. `--check`, `--case=... --shot=...`, `--nohud` and
the `driven` mode `perf_capture.gd` uses do not mount the UI and run as before. The Character Lab needs the character
pieces, which are built locally and not in Git (`python3 core/charactermodels/tools/make_mpfb.py && python3
godot/tools/sync_core.py`); without them its card says so. Test: `godot --headless --path godot --script
res://tests/gallery/gallery_minimap_test.gd` (22 checks, each with a negative).

**A new Gallery register or card** (sweep 2026-12-17): a `SECTIONS` entry and a discovery block in
`krator/gallery_nav.gd`; a settle time for its id prefix in `godot/tools/gallery_thumbs.py` (`WAIT_BY_PREFIX`); its
cards' pictures drawn by `gallery_thumbs.py --ids ...` on a GPU lane (`data/home/thumbs/<prefix>_<id>.jpg`). A viewer
with a side panel re-places its camera when the panel is hidden by another hand (the thumbnailer hides every
CanvasLayer): watch `ui.visible` in `_process`. Examples: the Third-party Packs register (`third_party_viewer.tscn
-- --set=set:<id>|rocks:<id>`) and, in Krator Objects, `vehicle:settlement-builder`, which opens
`modhouse_builder.tscn -- --demo` (a camp of two houses, a fenced yard, a pier and a market corner, left open in pieces
mode; F2 returns).

## Run it

Godot 4.3 or later (4.5 tested). From the repo root:

```
godot --path godot                                # the Gallery (pick a build); -- --spike for the old 1-9 case window
godot --path godot -- --case=rift                 # start on one case
godot --headless --path godot -- --check          # import every case, print the gap lists, write spike-report.json
godot --headless --path godot --script res://tests/rand/krand_test.gd   # core/rand's golden vectors (exits 0 on pass)
godot --headless --path godot --script res://tests/tags/ktags_test.gd   # core/tags' uid vectors (exits 0 on pass)
godot --headless --path godot --script res://tests/tags/records_test.gd   # the hyperjungle case's ids: every MultiMesh instance's uid, recomputed
godot --headless --path godot --script res://tests/export/world_test.gd   # M4: the world-sedesert case (core/export): uids, materials, terrain
godot --headless --path godot --script res://tests/export/iziz_test.gd    # M5: the world-iziz case: a city's records, fixtures, owners, materials and hooks
godot --headless --path godot --script res://tests/export/yuni_test.gd    # the world-yuni case: Yuni's buildings and fixtures as records, against its own route
godot --headless --path godot --script res://tests/export/yuni_interiors_test.gd   # the same case's interiors section: rooms, -col walls, links, and a path from room to room through the doors
godot --headless --path godot --script res://tests/export/longsong_test.gd   # the world-longsong case: a city on the biome core (flora items, ARCH buckets by centroid, the sampled ground, stage, atmos, still water)
godot --headless --path godot --script res://tests/export/oidong_world_test.gd   # M7: the world-oidong-highrift case streamed along its road (krator/world_stream.gd), its places at 1:1, its roads joined, the valley's books after a week
godot --headless --path godot --script res://tests/export/oidong_walk_test.gd    # M8: a walker driven along the road on the stream's collision, onto Strongbow's plateau (each check with a negative)
godot --headless --path godot --script res://tests/export/oidong_traffic_test.gd # M9: the valley's road traffic replayed from its week on the region's roads (each check with a negative)
godot --headless --path godot --script res://tests/oidong_test.gd                 # the Godot-native Oidong Valley (oidong.tscn): each station's ground, walls, water, plants and shrines, the Cataract, the High Rift's steppe (each plant check with a negative)
godot --path godot res://oidong.tscn                                              # the Oidong Valley, Godot-native: -- --at=longsong|cataract|mirror, --snow=, --weather=live, --shot-pois=<dir>
godot --path godot res://citadel.tscn                                             # the Citadel of Erehwon, Godot-native: -- --zones=decree,feast, --hour=21.2, --day=5, --no-people (citadel/README.md)
godot --headless --path godot --script res://tests/export/conversion_audit_test.gd # 7-category 3D Web->Godot scene audit across standalone & streamed cases (each category with a negative)
python3 tools/check_godot_exports.py                                               # static export & LFS hygiene gate across all godot/data/world-* cases
godot --path godot res://walk.tscn                                                # M8: walk the one world (WASD, Shift, Q/E, R rides the road); -- --at=strongbow
godot --headless --path godot --script res://tests/shaders/library_test.gd   # the shader library: the hook table; world-sedesert's ground layers and pond
godot --headless --path godot --script res://tests/water/water_test.gd     # KWater (core/water's twin) against WATER's own heights, frames, foam, bed
xvfb-run -a godot --path godot --rendering-method gl_compatibility --rendering-driver opengl3 --script res://tests/shaders/library_gpu_check.gd   # the includes on a GPU
godot --headless --path godot --script res://tests/mask/kmask_test.gd   # core/mask's golden grid (exits 0 on pass)
godot --headless --path godot --script res://tests/terrain/kfield_test.gd        # core/terrain's field: KField against the page's golden samples
godot --headless --path godot --script res://tests/terrain/field_import_test.gd  # a krator-field to a mesh and HeightMapShape3D collision (rays)
godot --headless --path godot --script res://tests/atmos/atmos_test.gd  # the Atmos autoload against core/atmos (night, hours, weather, waves)
godot --headless --path godot --script res://tests/qiblai/lamps_test.gd   # Qiblai's street lamps and room bulbs (krator-lamps): the importer, the run-time pool (krator/lamp_pool.gd), the Atmos clock's hours
godot --headless --path godot --script res://tests/verge/verge_sim_test.gd   # Verge's sim replayed against its golden trace
godot --headless --path godot --script res://tests/dhelv/dhelv_sim_test.gd   # Dhelv's ramblers: KSim.pose (core/simulation's twin) against the page's trace
godot --headless --path godot --script res://tests/dhelv/dhelv_nav_test.gd   # Dhelv's walk floors baked to a navmesh: gate to temple, through the braid
godot --headless --path godot --script res://tests/isle/isle_books_test.gd   # the isle demo's books after a week (KratorIsleSim) against the page's answers
godot --headless --path godot --script res://tests/export/isle_test.gd   # Kautoa's ceremonial centre: buildings, records, doors, stage, the sim joined, citizens replayed, canoes
godot --headless --path godot --script res://tests/export/isle_test.gd -- --case=world-isle-valapo --town=valapo   # Valapo's village centre, the same checks
xvfb-run -a godot --path godot --rendering-method gl_compatibility --rendering-driver opengl3 --script res://tests/atmos/waves_gpu_check.gd   # the wave include on a GPU
godot --headless --path godot --script res://tests/character/sip_contact_test.gd   # a sip or a bite: the held prop's own contact (props.json point) at the lips of the man, the woman and the giant, and each point on its model; the drink or the food in the hand the clip lifts, in every row of activities.json
godot --headless --path godot --script res://tests/character/crowd_acts_test.gd    # a town crowd's stops to eat or drink (krator/sim_crowd.gd): the food or the drink in the hand the clip lifts, for every people; nobody idling in a fighter's guard, a stand after a clip that plays once; Skywatch's trader at the tavern
godot --headless --path godot --script res://tests/character/kchar_test.gd   # core/charactermodels: records and morphs against the JS golden, a MakeHuman figure from the pieces
godot --headless --path godot --script res://tests/character/crowd_table_test.gd   # every activity of activities.json given to somebody of the crowd on open ground: one of its clips, its props in hand, nobody on a chair that is not there
godot --headless --path godot --script res://tests/character/crowd_children_test.gd   # whose children the crowd can draw and in what: every people's children keep their own clothes, a kilt alone counts as dressed, a missing piece or shape does not, and a grown figure stands in and is counted
godot --headless --path godot --script res://tests/character/crowd_child_test.gd   # a child spawned through the crowd against the same child by hand: height, legs, skin, clothes, every distance tier
godot --headless --path godot --script res://tests/character/crowd_hang_test.gd   # a standing or walking crowd figure's coat, skirt and trousers, grown or a child: hung from the hips, over what is under them, no hem springing
godot --headless --path godot --script res://tests/character/crowd_lap_test.gd   # a seated crowd figure's skirt, kilt or coat, grown or a child: on the lap and falling from the knee, near, middle and far
godot --headless --path godot --script res://tests/character/clip_end_test.gd   # the step a clip that plays once ends in: no head, hand, hem or cape jumps and no fist opens for a frame, going back to the idle or staying down where a fall ends, and one who stays down comes to rest, the same near the camera as far from it
godot --headless --path godot --script res://tests/character/clip_held_test.gd   # one who stays where a clip ended (a fall) beside one whose player goes on being advanced there: the same pose to the last bit, at the end of every clip, with the fade into it still on, up again, and whatever a host does with the player, near the camera and in the crowd's light step; the player is left alone meanwhile, and the step costs about what a moving one does (`-- mpfb_female` at its end runs one body)
godot --headless --path godot --script res://tests/character/clip_fall_test.gd   # a fighter going down among others of the body who walk by, by each of the falls (killed, knocked out and come to, dead in a walker's seat and taken off it) while others join, and in a whole fight: none of the others' players throws its tracks away, their next step costs no more than one before it, and who fell stays down; every clip loops or plays once as its record says, a clip pack's too (`-- mpfb_male` at its end runs one body)
godot --headless --path godot --script res://tests/character/hands_steady_test.gd   # hands on a two-handed weapon from one frame to the next: a mace or a warhammer swung, the idle with a long haft, a sword parry the left hand leads in as it begins and after it ends, an axe's chop as it begins, as one stroke goes over into the next, and as it ends and both hands come up again, a pistol's quick draw as the left hand leaves it and comes back to it; none jumps, the forearms stay apart, a fist closes and opens little by little, near the camera and in the crowd's light step; a still (the clip put at a moment, a step of no time) has that moment's hold, and one laid down at once has its hold at once; one who gets up, from a fall or thrown loose, leans on the left hand and then takes hold with it, without a jump, with an arm folded on itself as well; and in falls, swings, walks and work neither that hand, its forearm nor an elbow spins round itself in a step, nor does an elbow go off without its hand in a wood chop or a hold turn the weapon; and the left wrist is bent no more than the haft asks, with the Ancients' tube on the shoulder as well, where that arm does not flick either; and standing, walking and running with a mace the left arm is in front of the trunk, not in it, and both thumbs go round the haft
godot --headless --path godot --script res://tests/character/clip_fade_test.gd   # one clip cut into another: no bone of an arm turns over in a step and no hand jumps, in the bare blend, near the camera and in the crowd's light step; clips begun before the fade into the last one is over, or changed about every few steps; the fade's end (`-- mpfb_male` at its end runs one body)
godot --headless --path godot --script res://tests/character/crowd_fade_test.gd   # the same where the crowd changes the clips (a town's pool, the crowd on its schedule, Skywatch's caravaneers), near and further off: no hand goes further in a frame than the fade has it go, people who change together are out of step, and a figure just built, out of sight till now or given to someone else stands in its clip's pose in its first frame
godot --headless --path godot --script res://tests/character/lying_test.gd   # one who stays down where a fall ends, or is thrown loose: the skin of every part on the ground, level or sloping, at rest there, and up again from there without a jump
godot --headless --path godot --script res://tests/party_fallen_test.gd   # those a fight puts down, on a slope: they lie on the ground, and get up from where they lie; Esper's dead lie on the ground and on their litters, where the town stands elsewhere in the world too
godot --headless --path godot --script res://tests/captive_out_cold_test.gd   # one out cold at the pole, in a cage or a cell, on every build: the head on the chest, the eyes shut, its own joints; it comes to without a jump; untied, or carried off and put down, it lies where it was left
godot --headless --path godot --script res://tests/character/ground_sit_test.gd   # one of a crowd who sits on the ground is on it, grown or a child, resting or talking, at every range and along a slope; goes down, gets up and walks off without a jump; the coat or skirt over the legs and round them, not in the ground
godot --headless --path godot --script res://tests/skywatch_stairs_test.gd   # Skywatch's stairs: no step over 19 cm, none under 25 deep; its people on them, from end to end and at every range: a foot on the drawn treads all the way, as still as on the level; one who stops there to talk, or goes across; two with a crate; the ways up the tower and over to a minaret by the stairs that are there; no way on the mesa through steps or a wall, or over a hole
godot --headless --path godot --script res://tests/skywatch_indoor_walks_test.gd   # Skywatch's people indoors (skywatch/sw_inside.gd): a night and a morning with nobody walking through the air, to bed from beside it and up from there, no two in one bed; nothing in the ways to the beds and a floor under them; a foot on the treads of every stair indoors (the caravanserai's and the tavern's only where data/kits/jimjam.glb has been made)
godot --headless --path godot --script res://tests/skywatch_doors_test.gd   # Skywatch's people and its doors (krator/kit_door_people.gd): open when one comes, shut behind them, the player's and locked ones left alone; and the ladders to the upper bunks (skywatch/sw_ladder.gd): feet on the rungs, hands on the posts
godot --headless --path godot --script res://tests/skywatch_groups_test.gd   # Skywatch's people who stand about and talk: an evening and a morning, 0.6 s at a time, with nobody (nor a caravan's visitor) further on than it could have walked when a pair meets, parts or comes back; two who talk stand face to face
godot --headless --path godot --script res://tests/skywatch_carts_test.gd    # Skywatch's carts and caravans, a morning and an afternoon at 1.2 s a look, with caravans coming in and going out: nothing on wheels is further on than it could have driven, none turns on the spot (it turns only by driving an arc, `skywatch/sw_tracks.gd`), none is in another, none goes through a wall, a hillside or water (every caravan's whole way in and out is looked at too), they drive far more than they wait, the freight apron has no more carts than bays; and a porter or astronomer given another spot in the place it is in walks there
godot --headless --path godot --script res://tests/skywatch_hauls_test.gd    # what Skywatch's carts are sent for, a day and a night of it: only for goods that are there when they come, nothing carted to and fro between two depots, and at most four at the mesa's dock; every cart stands on dry, level ground, in nobody else's place; no cart drives through the river, and nobody walks over it but by the bridge
godot --headless --path godot --script res://tests/captive_seat_test.gd   # one shut in a cage sits on its planks, one in a cell on its bench with the feet on the floor, on every build and at any slope; the hands on the thighs or on the coat that lies round it; nothing through the bars (`-- cage` or `-- cell`: one of them)
godot --headless --path godot --script res://tests/character/crowd_activity_test.gd   # the crowd (krator/sim_crowd.gd): the activity a waypoint, or the sim that drives them, names is played, its props in hand
godot --headless --path godot --script res://tests/character/town_doings_test.gd -- esper   # what a town's own sim has its people do where they stand, what they hold and which way they look, over a day (or battered_port, loj_twenny, erewhon, kautoa, valapo)
godot --headless --path godot --script res://tests/character/town_footing_test.gd -- battered_port   # whether everybody who stands out of doors over a day stands on what is drawn there; whoever is off by a hand's width is named (or erewhon)
godot --headless --path godot --script res://tests/landing_walk_test.gd -- battered_port   # whether the player walks on a town's quays, docks, stages and ghats as they are drawn: from the shore up on to each, over it and back, out of flight and in company, feet against the drawn deck; and a body let down all over it (or erewhon)
godot --headless --path godot --script res://tests/character/clip_upright_test.gd   # the made clips the right way up on the drawn figure (the date palm's climber, the banqueter, the swimmer; then every made clip)
godot --headless --path godot --script res://tests/battered_port_ways_test.gd   # whether every street of Battered Port, every way to a door or a standing place, every ride on a hoist and every carter's way can be walked: no water, no wall, no tree, no ledge over 0.6 m; and whether their carts clear the walls and the basins as they are led, laid down and turned about; rerun tools/bake_battered_port_legs.gd after a change to the town
godot --headless --path godot --script res://tests/kits/kkit_test.gd         # core/kits: KratorKits unlocks, ward zoning & construct_order against JS golden
godot --headless --path godot --script res://tests/kits/multikit_glb_test.gd # KratorMultikitCity: per-kit .glb MultiMeshInstance3D + progressive construction
godot --path godot --script res://tests/perf/perf_capture.gd -- --cases=world-sedesert,world-iziz   # the perf table (PERF.md, perf-<case>.json): run it on the real GPU, below
godot --headless --path godot --script res://tests/look/look_test.gd            # the light rig by tier (krator/look.gd): tables, switches, what apply writes, shadow texels
godot --headless --path godot --script res://tests/cells/cells_test.gd          # instanced items cut into cells (krator/cells.gd): every instance once, ranges, the node budget, the rowless twin
godot --headless --path godot --script res://tests/occluders/occluders_test.gd  # the ground's occluders (krator/occluders.gd): never above the ground, none over a hole
godot --headless --path godot --script res://tests/shaders/library_faces_test.gd   # the library surface's three shaders and who takes which (krator/kmat.gd)
godot --headless --path godot --script res://tests/materials/kweather_test.gd   # the weathering stack's classes, noise and wiring (krator/kweather.gd)
godot --headless --path godot --script res://tests/materials/kdetail_test.gd    # detail normals and the tangent switch (krator/kdetail.gd)
xvfb-run -a godot --path godot --rendering-method forward_plus --rendering-driver vulkan --script res://tests/shaders/look_gpu_check.gd   # all of the above drawn and read back from pixels (also: gl_compatibility, opengl3)
godot --headless --path godot --script res://tests/cook/cook_test.gd            # the cooks (krator/cook.gd): the map and mesh caches, levels of detail, shadow meshes, far twins
godot --headless --path godot --script res://tests/air/air_test.gd              # the air (krator/kair.gd): the keys by the hour and the weather, the floor, the sources, what update sets
godot --headless --path godot --script res://tests/export/eternian_form_test.gd  # the export form through to Godot: the Eternian tile exported with ?form=1 (chamfer, the height field)
godot --headless --path godot --script res://tests/export/sedesert_wind_test.gd  # the wind fields through to Godot: a desert tile exported with ?form=1 (bark sways by stiffness and phase)
godot --headless --path godot --script res://tests/dress/dress_test.gd          # the dressing: the roads' decals, what lies underfoot, the sward's switch
xvfb-run -a godot --path godot --rendering-method forward_plus --rendering-driver vulkan --script res://tests/shaders/cook_air_gpu_check.gd   # the shadow mesh in use, levels of detail, the mist, the wet ground, read back from a renderer
godot --headless --path godot --script res://tools/cook.gd -- res://data/world-oidong-highrift   # cook a case ahead of time (KRATOR_COOK_DIR; -- --stat, -- --clear)
godot --path godot res://look_lab.tscn -- --look=high                           # the look lab: swatches of a case's heaviest surfaces under the rig (look_lab.gd's header has the keys)
godot --path godot --script res://tests/perf/route_harness.gd -- --look=high --out=res://PERF-route.json --md=res://PERF-route.md   # the route: GPU and CPU time, primitives against the tier's cap
```

Or open `godot/project.godot` in the editor (Import, then F5). The editor skips `data/` (`data/.gdignore`): the
spike loads its exports at runtime, and the editor's glTF import of a 20 MB region with LOD generation took over
twenty minutes. To try the editor's import route, copy a `.glb` out of `data/` (`CHECKLIST.md` item 3).

In the window: left or right mouse drag to look, middle drag to orbit the point ahead, arrow keys to turn and tilt,
WASD to move, Q/E down and up, Shift for x5, wheel to zoom (dolly), Ctrl+wheel for speed, `+` `-` to narrow or widen the lens
(Backspace resets it). `[` `]` step the
hour, `T` runs a time-lapse, `P` pauses the clock, `F3` cycles the weather (or start with `-- --weather=storm`), `F1` hides the help, `F2` prints the case's report.

## Dev notes (F1, the open Xanadu)

In a windowed dev run of `res://xanadu_open.tscn` (the editor, `godot --path godot`, the gallery's Greater Xanadu), **F1**
takes a screenshot, then opens a note box; typing in it moves neither the walker nor the camera. Enter (or Send) saves,
Escape cancels. A note lands in `notes/new/` under the checkout the project runs from (the exe's folder,
`C:\Users\travi\Documents\krator-godot-exe`, under `Krator.exe`), git-ignored, as three files with one stamp:
`<stamp>.png` (the frame when F1 was pressed), `<stamp>.md` (the text; the camera's eye in the local, scene and sphere
frames, its look direction, the ground at the view's centre, the walker; the hour, day, weather, walk or fly, FPS, the
towns mounted or busy, the commit, the run's args, the log's last 40 lines; the command lines below) and
`<stamp>.shot.json` (a one-job `--shot-batch` with the camera in the scene frame). Under `Krator.exe` it is off unless
started with `--notes` (`Krator.exe --xanadu --notes`) or `KRATOR_NOTES=1`; `--no-notes` or `KRATOR_NOTES=0` turns it off
anywhere; a headless run never makes it. Code: `krator/dev_notes.gd`; test: `tests/dev_notes_shots.gd` (windowed, in the
rtx lane).

**The loop for a Claude session.** Run `python tools/notes_watch.py` in the background (it polls `notes/new/` every 3 s
with no model tokens; `--root C:/Users/travi/Documents/krator-godot-exe` for the exe's notes; it exits printing
`NOTE <path>`), and when it wakes you:

1. read the note and its `.png`;
2. reproduce the view with the note's shot command (it writes `<stamp>.repro.png` beside the note; compare the two) or
   open it live with the `--start= --eye= --at= --hour= --day= --weather=` line (`--eye`/`--at` are in the local frame
   that `--start` gives; a shot job's `eye`/`at` are in the scene frame);
3. fix it, and check the fix with the same shot;
4. move the note's files to `notes/done/` and start the watcher again.

## The cases

| Key | Case | Route | What it tests |
|---|---|---|---|
| 1 | `hyperjungle` | `krator-biome` JSON (`BIO.export`) | a 300 m tile round a hero hypertree: DataTexture leaf atlases, the foliage hook (wind, aN normals, prism-gum iridescence), fauna on shader paths; since 2026-10-12 every instance's core/tags uid (`krator_records`) and `tags.json` |
| 2 | `rift` | `krator-biome` JSON | a 300 m tile where every mesh is LOD-chunked; kit hooks with no core kind (iridescent bark, far impostors); 48k instances |
| 3 | `girder` | glTF from three's `GLTFExporter` | a 60 m region of Girder's centre: the material library's textures, extras, what glTF drops (hooks, instancing, custom attributes) |
| 4 | `iziz` | `krator-atmos` JSON + glTF | the whole city's atmosphere (lamps, halos, smoke, searchlights, fog banks, 26 prop sets) on the Atmos autoload, over a glTF region of the centre |
| 5 | `yuni` | `KRATOR_EXPORT` records | every building, door, window and light as tagged records with stable ids, and one compound's interior (rooms, walls with `-col`, furniture, nav links). No meshes at all |
| 6 | `verge` | `krator-sim` + `krator-verge-place` | the twin cities' buildings as stand-ins; the caravans, porters, nomads and patrols on the exported timetable |
| 7 | `dhelv` | `krator-dhelv-place`, `krator-walk`, `krator-sim` (its `motion` block), `krator-lights` | the cave city (kits/zeijani): its sites as boxes, its walk floors drawn and baked (Recast) to a NavigationMesh between the outpost's gate and the temple, a NavigationAgent3D walking that way, the 651 ramblers posed each frame by `KSim.pose`, the 48 lamps nearest the temple. Gaps: the cavern's rock (its marching cubes are not ported; the floors stand in), furniture, materials |
| 8 | `sedesert` | `krator-biome` JSON with a `krator-field` ground | a 300 m tile round the rain-shadow pond: the first export whose ground is the page's baked core/terrain field, imported as a terrain mesh and HeightMapShape3D collision (`--check` casts rays onto it) |
| 9 | `world-sedesert` | `krator-world` (core/export): `world.json` + `world.glb` + `tex/` | the same tile through the one container (M4, 2026-10-13): the meshes as glb with `EXT_mesh_gpu_instancing`, the records, materials (library maps by reference to the pack in `tex/`), the field, the stage; written by `tools/harness.py export`, read by `krator/world_import.gd`. Since stage 2e the ground's crack and detail layers (a `world-uv` record) and the pond (the `water` section) on the shader library |
| (by name) | `world-iziz` | `krator-world` (core/export) | M5 (2026-10-13): a 240 m district of Iziz inside the south gate (`tools/shot.sh world-iziz`; keys reach only nine cases): the kit's and the biome's instances, the plain meshes by material, three.js material records drawn on `library.gdshader` with their hooks, Iziz's library pack in `tex/`, the sampled ground with the stage's look, and a `Records` node of `Building_<id>` with its doors, windows and lamps (`core/export/README.md`, "Iziz") |
| (by name) | `world-yuni` | `krator-world` (core/export) | 2026-10-18: the Foundry's box of Yuni (`140,-80,340,90`) through the one container, records only: `Records/Building_<id>` with its doors, windows and lights, and under each planned building its `interiors` section built by the spike's own builder (rooms as floor polygons with their record, walls as `-col` StaticBody3D boxes, a Marker3D per link, a navmesh per storey and yard with a NavigationLink3D per door: `core/export/README.md`, "Interiors"). Written by `tools/harness.py export settlements/yuni/yuni.html --out godot/data/world-yuni --box 140,-80,340,90 --profile registry,fixtures,interiors` |
| (by name) | `world-nhighlands`, `world-nhighlands-wide` | `krator-world` (core/export) | 2026-10-26, the final biome rebuild's spike (`biomes/nhighlands/PERF.md`): a 400 m tile at the stream (committed) and a 2.4 km tile about it (1.28 M instances; not committed, regenerated by the command in PERF.md); `perf_capture.gd`'s `CASE_POSES` give the wide tile the page's own views |
| (by name) | `world-oidong-highrift` | `krator-world-stream` (`index.json`) over `krator-world` cases, and `krator-sim` | M7 "one world" (2026-11-16): the region `openworld/oidong-highrift` streamed. `chunks/<id>/`: the 46 cells of 16 km on the road from Longsong to Strongbow, each its ground every 64 m and the records standing in it; `places/<site>/`: each site at 1:1 in a 1.6 km square (Longsong in full, the Order's three houses in massing, Strongbow's site); `index.json`: the chunks, the places, the roads' points, the route; `sim.json` and `golden.json`: the valley's week. Written by `python3 tools/harness.py lock -- python3 openworld/oidong-highrift/tools/godot_case.py` and `node openworld/oidong-highrift/tools/export-sim.js`; the places' glb and maps are in LFS |

Each case also loads `terrain.json`: the page's ground height sampled on a grid. No exporter carries the ground yet;
this stands in for the `core/terrain` bake (Phase 2) so the plants have something to stand on.

## Scoring the pairs

`tools/compare_shots.py` shoots the page and the spike from one camera (`shots/compare/<case>-web.png`, `<case>-godot.png`,
the composite `<case>.png`) and scores each pair (ROADMAP.md stage 4, "a perceptual metric"; section 11 item 4). Both shots
are the same case, view and size: 1600 x 900 on both sides (the page at device pixel ratio 1, the spike's window), and where
they still differ (a window clipped to a small screen) both are downscaled to the smaller before scoring and the table says
so. Each pair gets, on grey copies:

- **SSIM**, structural similarity (Wang 2004) on a 400-px-wide copy with 8 x 8 mean windows, numpy only. At that scale a
  tree, a wall or a water sheet is one feature and a leaf's exact placement is not. 1 is identical, 0 unrelated.
- **MAD**, the mean absolute difference at the common size, as a fraction of full range.
- **diff**, the fraction of pixels differing by more than `--diff` (default 0.10 of full range).
- `<case>-diff.png`, the grey difference amplified x3 (brighter is further apart), next to the shots and gitignored like them.

`--threshold=<ssim>` (default **0.40**) and `--assert` make a pair under it, or a pair with a shot missing, exit 1; `--report`
prints the same table and exits 0; `--score` scores the shots already present without taking new ones; `scores.json` keeps
the last table. The worst SSIM prints first. `tools/test_all.py --nightly` runs it on the must-pass cases (`COMPARE_CASES`:
`world-sedesert`, `world-iziz`) as a report; set `COMPARE_ASSERT = True` there to make it a gate once the first numbers below
have been read. CI takes the shots under Xvfb on the Compatibility renderer (`tools/shot.sh`); a desktop runs the binary
directly on the same renderer, so the two tables differ in the GPU, not the renderer. Needs numpy and Pillow (the nightly
workflow installs both).

**Why 0.40.** The first pairs (below) scored 0.54 and 0.71. The failures the gate exists to catch, measured on the same
shots, all scored under 0.32: a black render 0.00, the wrong case 0.24 to 0.26 (sedesert's page against Iziz's spike and the
reverse), a mirrored camera 0.29 to 0.31. 0.40 sits 0.09 over the worst failure and 0.14 under the worst good pair. It is a
gate against an empty render, a wrong camera or a missing world, not against a shade: a pair whose sky matches and whose
ground is flat grey still scores about 0.65, so a dropped layer shows in the `diff` column and the difference image, not in
SSIM. Raise the threshold only after the pairs above it have been looked at, and record the new numbers here.

**First baseline** (2026-10-18, the owner's machine: Godot 4.7.2 Compatibility on the GPU, the page in headless Chromium on
SwiftShader; both 1600 x 900):

| case | SSIM | MAD | diff > 0.10 | what the eye sees |
|---|---|---|---|---|
| `world-sedesert` | 0.542 | 0.128 | 54.8% | the pond, its shore plants and the mesa agree; the page's sky has the ringed planet and clouds, the spike's a plain haze; the spike draws far terrain the page fogs out and misses the page's far cliff: the diff is mostly sky and horizon |
| `world-iziz` | 0.707 | 0.134 | 25.4% | the gate, towers, wall, tavern, stalls and street shadows agree; the page draws its in-canvas building labels, the spike a billboard the page does not; the far trees differ in colour (Compatibility's colour space, below) |

## Layout

| Path | What |
|---|---|
| `project.godot`, `main.tscn`, `spike.gd` | the project, its one scene, and the case loader, HUD, `--check` and `--shot` |
| `krator/kdata.gd` | decoding shared by the importers: typed arrays, matrices, colours, data-URL textures, three geometry to `ArrayMesh` (winding reversed), the heightfield |
| `krator/biome_import.gd` | `krator-biome` to MultiMesh and ArrayMesh, per `biomes/GODOT.md` |
| `krator/world_import.gd` | `krator-world` (core/export, `core/export/README.md`) to a tile: the glb through `gltf_instancing.gd`, materials by `KratorBiome._material`, library maps from `tex/`, the terrain by `KratorField`, the atmosphere by `KratorAtmos.build_from`; node metadata as the biome importer's |
| `krator/world_stream.gd` | `KratorWorldStream`: a `krator-world-stream` (`openworld/<region>/tools/godot_case.py`) as a region's ground in chunks and its places, each a `krator-world` case opened by `KratorWorld`: `update(at, load_r, keep_r)` loads the chunks near the camera and frees those far behind, `height_at`, `open_place`, the log the M7 test reads (2026-11-16). A floating origin: each case's node stands at its origin (`world_import.gd`'s meta `origin`) less the stream's, which `rebase` moves with the camera (every 4 km), so what Godot holds in float32 stays near zero; `local` and `region` convert in doubles. A place with an `arcology` (Strongbow's page, its own case) gets it as a child, seated on the pin and turned (`ry`). `threaded` (2026-11-17): `update` queues the cases it wants and a worker thread (WorkerThreadPool) builds them one at a time, detached from the tree (the glTF, materials, ground and its holes, collision); `poll`, each frame, attaches a finished one on the main thread; `events` times each build and attach. A case with no items and no buckets (a chunk) skips its empty glb in `world_import.gd` |
| `krator/world_walk.gd` | `KratorWorldWalk` (M8, 2026-11-17): a walker (CharacterBody3D) and a third-person camera on a `KratorWorldStream` with `collide` (every case's ground and buckets as trimesh bodies) and `auto_places` (places open within the load radius plus a chunk); the stream updates round the walker every half second and its `rebased` signal carries the walker and camera across each floating-origin move; `drive(points, speed)` is the autopilot; `updates` times every load. `walk.tscn` / `walk.gd` is the playable scene. A chunk's ground drops the cells inside a place's square, where the place's finer ground stands |
| `krator/valley_traffic.gd` | `KratorValleyTraffic` (M9 step 1, 2026-11-17): the valley's carriers replayed from its week (`sim.json`'s log: each `trade out` paired with its `trade in`) on the index's roads: the road network split where a village road joins its trunk, each settlement a hub with streets to the road ends within 2.5 km, each sim route the shortest path between its settlements' hubs (an off-map end, the Xanadu market, at its nearest road end); `carriers_at(minute)`, `draw` (carts on the stream's ground round the walker). `walk.tscn` runs it on a clock (`,` `.`) |
| `krator/field_import.gd` | a `krator-field` (core/terrain's baked heightmap, carried as a biome export's `ground.field`) to a terrain mesh on its own grid and a StaticBody3D with one HeightMapShape3D per grid (insets are holes in the base); `check_collision` casts rays onto it against `KField.h` (`--check` prints it) |
| `krator/clouddeck.gd` | a krator-atmos `clouddeck` record drawn: the page's grid, following the camera, thinned where the scene's heightfield rises through it (`core/atmos/GODOT.md`, "The cloud deck") |
| `krator/atmos.gd` | the `Atmos` autoload: clock, `night()`, a light's and a halo's hours, the veering wind, the weather state machine and lightning, the wave field's CPU twin (`wave_height`, `wave_slope`, for buoyancy), the global shader parameters (`core/atmos/GODOT.md`) |
| `krator/atmos_import.gd`, `atmos_lights.gd` | `krator-atmos` to lights, halos, props, smoke, fog volumes; the lights' hours, flicker and sweeps |
| `krator/gltf_region.gd` | a `.glb` loaded at runtime, glTF extras copied to node metadata |
| `krator/gltf_instancing.gd`, `addons/krator_gltf/` | `EXT_mesh_gpu_instancing` (Godot 4.5 has no importer for it): instanced meshes come in as MultiMeshes, at runtime and in the editor's importer (the plugin is enabled in `project.godot`) |
| `krator/weather_fx.gd` | the weather drawn: rain particles that ride the camera, the lightning bolt on `Atmos.strike` |
| `krator/stage.gd` | the export's `stage` (or `data/<case>/stage.json`): tonemapping, exposure, sky panorama, sun and fill lights, ambient, fog, matched to the page (`biomes/GODOT.md`, "The stage") |
| `krator/kmat.gd` | library materials rebuilt on a glTF region from the build's pack (`data/<case>/tex/`), by the `lib` and `fam` the glTF extras keep; and which of the library surface's three shaders a record takes (`variant`, `fit`, `is_lib`) |
| `krator/look.gd`, `cells.gd`, `occluders.gd`, `kweather.gd`, `kdetail.gd`; `look_lab.tscn` | **the look** (below, "The look"): the light rig by tier, a place's items cut into cells, the ground's occluders, the weathering stack and the detail normals, and the lab where they are judged |
| `krator/cook.gd`, `kair.gd`, `kdecals.gd`; `tools/cook.gd` | the look's cooks (a cache of compressed maps and parsed meshes with levels of detail and shadow meshes), the air (mist, fog, volumes, wetness) and the decals |
| `krator/khooks.gd` | `KHooks`: the shader library's hook table (below), `resolve(hook)` (aliases, `+` lists; an unknown name reported) and `survey(materials)` for an importer's report |
| `krator/water.gd` | `KWater`: core/water's open surface in GDScript, rebuilt from core/export's `water` section (the twins: `tro_d`, `tro_nj`, `rest`, `surface_at`, `height_at`, `normal_at`, `foam_at`, the bed's depth), and `uniforms()` for `lib/water.gdshaderinc` |
| `krator/water_import.gd` | `KratorWater`: the `water` section's open surfaces drawn (a grid in world space on `shaders/water.gdshader`), and `check_probes` (the page's own heights against KWater) |
| `krator/lamps_import.gd` | a page's lamps (`lamps.json`, krator-lamps; Girder's `_api.lamps`): halos on `halo.gdshader` and the nearest 32 as OmniLight3D, run by `atmos_lights.gd` |
| `krator/records_import.gd` | Yuni's records to stand-in nodes, each node's `krator` metadata its core/tags record (`tags.json`; a MultiMesh keeps its instances' records in a `records` side table) |
| `krator/character/` | `kchar.gd` (the twin of core/charactermodels' `KCHAR` for the MakeHuman bodies: morph weights and joints, strangers by people, parts, hidden skin) and `kchar_figure.gd` (a character on one Skeleton3D: morphs as shared blend shapes from `<piece>.gshapes.bin`, skin as one surface of cover regions dropped by `kchar_skin.gdshader`, garments through `kchar_push.gdshader` (their look, the push out of the limbs, which has the legs leave a sleeve alone, the waistband tuck), cloth chains, moved joints and binds, tint, `kchar_eye.gdshader`), `kchar_fade.gd` (one clip into the next, for `KCharFigure.play()`: the AnimationPlayer's own cross-fade turns a bone over where a clip takes it past half a turn from its rest); data in `data/characters/` (`tools/sync_core.py`: the JSON and golden are tracked, the pieces are copied in and gitignored); body mods (`KChar.mods`, `arms`, `fits`: a second pair of arms or rib gills, drawn as pieces on the lower-arm joints every skeleton has; the lower arms driven from the upper by `_arms2` when the body has four) and a giant (`kit.scale`, the man's clips at its own pace); `kchar_stride.gd` (the walk or the run by the speed a figure goes at, played at that speed over the clip's own on its own legs, so its feet hold the ground: the player's figure, the party and whoever fights take it, a town's people take it by the ground each has really been moved over (`KratorSimCrowd.move_person` and `step_person`), and anything else on two legs should; `tests/character/walker_feet_test.gd`, and `carrier_feet_test.gd` for townspeople and for whoever carries, hauls or pulls); `kchar_laden.gd` (`walk_laden`, made as the clips are loaded: the legs of `walk`, its steps shorter and lower, under the back and the arms of `walk_carry`, which is a shuffle at a third of a metre a second; ask for `walk_carry`, and the party and the crowd take the one that suits the speed, `KCharStride.gait`; and `walk_armful`, the whole of `walk` under the trunk and the arms of somebody who stands with goods in his arms, `stand_walk_armful`; `walk_pack`, the same with a load on his back; `low_armful` and `low_pack`, what he is in when he is down at either); `kchar_load.gd` (the goods that somebody of a town's crowd has, drawn on him: the town opts in with `crowd.loads_from = item_catalog`, and says of each of its people in every frame `load`, the good or "", `load_kg` and `load_culture`; it is as many units of the catalogue at their full size as the kilograms fill, `krator/CARGO.md`, and he goes and stands with it as it asks: a sack over his shoulder, what is longer than 0.9 m on it, what weighs more than 25 kg or is more than his arms take on a frame on his back, a band over his head (`kchar_pack.gd`), everything else in both arms; a town that says where a load can stand, `crowd.loads_down`, has him bend down and set it there while he stands, and take it up again before he goes on, a second or so behind the town's place for him; it hangs on the node that the town moves, not on a bone, and is put where his hands are each time he is stepped, on the skeleton that far people share too; `tests/character/carried_load_test.gd`, for Girder and Mav's Refuge `tests/porter_loads_test.gd`, and for Skywatch `tests/skywatch_loads_test.gd`); `kchar_stand.gd` (`stand_<clip>`, made as the clips are loaded for every work that is a walk, `ual_carry`, `ual_push`, `walk_carry`, `walk_lead` and the rest: whoever stays where he is at it has the load in his arms as in the walk, or shoves at what he pushes, on two feet that stay where they are; a town goes on naming the clip it did, and says `moving` of whoever it moves on his own legs: `KratorSimCrowd.gait_of` takes the standing form for everybody else, and for who is `moving` but has been left where he is for 0.3 s, as when the clock is held; a new walk gets its form by itself, one that pushes goes into `PUSHES`, one with nothing in the hands into `PLAIN`; `tests/character/standing_work_test.gd`); `kchar_turn.gd` (whoever a town faces another way from one frame to the next, about at the end of a round, round a corner, to work or off from it, goes round step by step, and so does whoever it sends off from where he stands, kneels or sits, or stops in the middle of a stride: `KratorSimCrowd.turn_person`, told the clip the town has him in as well, has the body come round at some 200 degrees a second, get going and come to stand as fast as people do, while the feet are set down one after the other where they will be wanted (as he stops, where the clip he is to stand in has them) and stay there; for as long he is drawn off the place the town has for him, a metre and a half at most and a few seconds, so whatever he pushes, leads or carries is to be drawn from his own node and not from the town's record, as `loj_twenny/lt_sim_layer.gd` `cart_drawn` draws a trolley; a town goes on handing over `yaw` as it is; whoever sits, fights, has a load that others carry too in his hands (`hands_on`), goes beside a cart or under a litter that is drawn from the town's record (the entry's `goes_with`), or is put farther off than 0.7 m is there at once; `KratorSimCrowd.change_clip` has him go from one posture into another over a quarter of a second, or as long as his hips take to come up or down, and only who was not seen before is in it from the first frame on; a long coat goes down on the knees and up again with him, each side of it by the thigh it hangs before, and is not laid on a bench as one who sits has it (`KCharFigure._rigid`, `_cloth_step`); who does a thing once at his place (`take`) stands there after it; `tests/character/turning_feet_test.gd`, `setting_off_test.gd`; and who takes a seat, `krator/kseats.gd`, comes to stand before it, his back to it, and sits down from there, `KratorSimCrowd.seat_person`, `sits_down_test.gd`); `kchar_posture.gd` (how everybody holds himself over what his clip has him do, by the owner's angles in `posture.json`: back, neck, head and shoulders, for who is stepped in full, for a crowd at every distance and for the skeletons that far people share, so that nobody straightens up as one comes near; a clip with no entry of its own that is made of the walk or the run holds itself as that one does (`of_clip`), and `poise_on` gives it to another skeleton of the body; `tests/character/upright_test.gd`); `kchar_tread.gd` (the tilt the retarget left in the feet of every clip, taken out as the clips are loaded, once for every figure and several clips at a time: a step lands on the heel, lies flat and leaves by the toes, whoever stands, talks, works, fights or kneels has the soles on the floor, each time a foot is set down if it stands several ways through a clip, whoever is down on a knee has that knee on the floor and the hands at work there as high over it as they were, and a seat finds the hips where they were, but for a clip made for a lower chair than the worlds have (the woman's were): that one is lifted onto theirs (`KSeats.HIPS`), and what lay on a leg stays on it; a new walk goes into its `WALKS`, clips from a new source rig get a row in `RIGS`; the captures of real people, `cmu_*`, are out by another angle at each step, sideways too, and are laid flat key by key, a foot or a leg that was recorded back to front turned round first; the same test measures it, and `walker_feet_shots.gd` films the feet from the side and from ahead); `kchar_planted.gd` (puts down the feet of a clip that is made here of a few poses, as `character_lab.gd` makes the fighters' spear moves, sweep and fall: say through which seconds each foot stands) and `kchar_own_clips.gd` (does it for a model with bones and clips of its own, Phil); while one clip gives way to the next `KCharFigure._on_soles` keeps the soles out of the floor and level (after a `seek` to look at a clip frame by frame, call `settle()`); `tests/character/feet_elsewhere_test.gd` measures those three; on a chair the hips of a grown figure are as high over the seat as the clip has them, short or tall, and the legs are bent to have the soles on the floor (`KCharFigure._feet_sat`; a clip counts as sat on a chair by the chair, stool or bench in its `scene` in clips.json, or by its name in `KCharTread.SEATS`; sitting on the floor, saddles and lying clips are not in it); that seat is 48 cm high, as the clips were made for, or as high as the host says (`KCharFigure.seat_h`, from `KSeats.frame`; `seat_h` in a crowd's entry): the figure's origin stays on the floor, and where its legs do not reach down the balls of the feet do, or the feet hang; `tests/character/sitter_feet_test.gd` and `seat_heights_test.gd` measure it; `kchar_ground.gd` (sitting on the ground: the clips that do are laid on it as they are loaded, the thighs on the ground and the shins crossed, whoever's body it is; and of the chair's clips it makes `sit_floor_talk`, `_drink`, `_read`, `_write`, `_weave` and `_doze`, for whoever sits where there is no seat: a chair's clip has them half a metre up in the air there; `tests/character/ground_sitters_test.gd`, and in the places themselves (a camp, Skyroost's meals, Skywatch's porters, the activities) `tests/ground_places_test.gd`); `tests/character/kchar_test.gd` checks it against the JS golden, `kchar_shot.gd` draws five strangers (`--giant`: three giants) |
| `krator/kdoor.gd` | `KDoor`: core/door's records (`KDOOR.export()`, `krator-doors`: kinds, pairs, styles, `p0`) rebuilt as leaves (`leaves`, the twin of `KDOOR.leaves`; `build`, a node per door and a leaf per leaf; `pose`), and the glass kinds (`KGLASS.SPEC`) as `StandardMaterial3D`: `world_import.gd` takes a `kglass:<kind>` material by name |
| `tests/door/`, `tools/door_golden.js` | `door_test.gd`: every kind's leaves at five open fractions against the page's (`node godot/tools/door_golden.js` writes `golden.json`; rerun after changing core/door), the importer's nodes, the glass; each with a negative |
| `krator/fly_camera.gd` | the camera |
| `krator/dhelv_import.gd`, `dhelv_sim_node.gd`, `dhelv_nav.gd` | the dhelv case: stand-ins, the frame (ramblers and the agent), and the walk floors as Recast source (`KratorDhelvNav`: both windings for floors, the blocks' sides; cell 0.25 m, walker 0.25 m by 1.7 m, step 0.6) with DHN's own route for comparison |
| `shaders/lib/` | **the shader library** (below): one `.gdshaderinc` per hook id, `world-uv`, `breakup`, `foliage`, `bark`, `cloth-sway`, `flag`, `triplanar`, `glass`, `coursing`, `water` |
| `shaders/` | `water` (an open surface from the `water` section, on `lib/water`), `atmos.gdshaderinc` (the shared globals and functions), `atmos_waves.gdshaderinc` (the open-water wave field, generated by `tools/atmos_waves.js`; `lib/water` includes it), `atmos_clouddeck.gdshaderinc` (the cloud deck, generated by `tools/atmos_clouddeck.js`) and `clouddeck` (the deck drawn with it), `foliage` (on `lib/foliage`), `bark` (also plain, and the kits' `irid` and `gloss` kinds; on `lib/bark`), `library` (the material library: specular; break-up and world-unit tiling on `lib/breakup` and `lib/world-uv`), `halo`, `terrain`, `ground` (the stage's ground material on the heightfield, and a ground record's layers on `lib/world-uv`) |
| `tests/rand/` | copies of `core/rand/krand.gd`, `krand_test.gd`, `golden.json` (`res://` cannot reach outside `godot/`); `tools/sync_core.py --check` reports drift |
| `tests/mask/` | copies of `core/mask/kmask.gd` (the mask rasteriser), `kmask_test.gd`, `golden.json`, kept by `tools/sync_core.py` |
| `tests/terrain/` | copies of `core/terrain/kfield.gd` (`class_name KField`, the field's sampler: the importer uses it from here), `kfield_test.gd`, `golden-field.json`, kept by `tools/sync_core.py`; `field_import_test.gd` (the importer, here only) |
| `tests/tags/` | copies of `core/tags/ktags.gd` (the uid), `ktags_test.gd`, `golden.json`, kept by `tools/sync_core.py` the same way; `records_test.gd` (here only): the hyperjungle case imported, every MultiMesh instance carries a uid, each recomputed in GDScript from its exported matrix, every id resolving in `tags.json`, with negatives |
| `tests/export/` | `world_test.gd` (here only): the M4 proof on the `world-sedesert` case; `oidong_world_test.gd`: the M7 proof on `world-oidong-highrift` (the stream along the road, the places, the roads, the books); `iziz_test.gd`: the M5 proof on `world-iziz` (kit uids from TRANSLATION, owners, bucket records, building and fixture nodes at their records and under their buildings, materials, maps and hooks, world-UV tiling, the sampled ground; each with a negative); `yuni_test.gd`: `world-yuni`'s buildings and fixtures as records, against the spike's own `yuni` route; `yuni_interiors_test.gd` (2026-10-18): the same case's `interiors` section built under each building (rooms with their record, `-col` walls as StaticBody3D, a Marker3D per link, every room's door resolving in the fixtures section or the building's links), and the nav check GODOT-PLAN.md finding 19 asked for: a path from one room of `bld_00005` to another through its door links and the yard; the negative removes the links. `world_test.gd`'s checks: every instance's uid recomputed from `world.glb`'s TRANSLATION, every instance drawn at its record, bucket records, every material and map resolved, `KField.h` against the page's probes, collision rays; each with a negative |
| `tests/sim/` | a copy of `core/simulation/ksim.gd` (`KSim`: SIM.at and SIM.pose, the wander's 32-bit hash), kept by `tools/sync_core.py`; its test reads a world's export (`tests/dhelv/`) |
| `tests/isle/` | `isle_books_test.gd`: the isle demo's `krator-sim` export after a week (Valapo watched, Kautoa abstract; `data/isle`), read by `krator/isle_sim.gd` (`KratorIsleSim`): every place of its own settlement, warehouse stock equal to the place records, every load landed or at sea, each town's books balanced over the week, every answer the page's; five negatives (P8, settlements/isle-demo/PLAN.md) |
| `tests/dhelv/` | `dhelv_sim_test.gd` (3906 rows of the page's trace, 0 differ; a negative: legs 10% faster) and `dhelv_nav_test.gd` (the path reaches the temple through the stone door on a braid strand, within 0.8 to 1.15 of DHN's length; a negative: the stone door's floors left out) |
| `tests/atmos/` | `atmos_test.gd` and its `golden.json`, written from core/atmos's JavaScript by `tools/atmos_golden.js` (rerun it after changing core/atmos); `waves_gpu_check.gd`, the wave include drawn on a GPU against the CPU twin (needs a renderer: Xvfb + Compatibility) |
| `tests/shaders/` | `library_test.gd` (headless): every hook has its include, hooks resolve (an unknown one is reported), and on `world-sedesert` the ground's layers sit on the terrain's `ground.gdshader` (maps, scales, gains, the crack weight to a byte of the page's) and the pond on `water.gdshader` (its uniforms; KWater's heights equal the page's probes), each with a negative. `library_gpu_check.gd` (needs a renderer: Xvfb + Compatibility): `lib/water`'s `wtr_height` and `wtr_damp` on three surfaces read back against KWater (and a 5% taller wave that must miss), and the other eight includes compiled together, twenty values against GDScript twins |
| `tests/water/` | `water_test.gd` and its `golden.json` (written by `tools/water_golden.js` from core/water through core/export's water adapter): KWater against WATER at fixed (x, z, t), with negatives |
| `tools/water_golden.js` | writes `tests/water/golden.json` (rerun it after changing core/water, core/atmos's waves or the water adapter) |
| `tests/perf/` | `perf_capture.gd`: the perf capture (below), which writes `PERF.md` and `perf-<case>.json` beside `spike-report.json`; `road_perf.gd` (M8): the road's walk rendered, frame time, hitches and every stream load timed, written as `PERF-road.md` (run on the RTX lane) |
| `PERF.md`, `perf-<case>.json` | the perf table and the captures it is built from (kept, like `spike-report.json`; the header says which machine and renderer wrote them) |
| `tools/atmos_waves.js` | writes `shaders/atmos_waves.gdshaderinc` from `ATMOS.waveGLSL()` (rerun it, then `atmos_golden.js`, after changing `presets.waves`) |
| `tools/atmos_clouddeck.js` | writes `shaders/atmos_clouddeck.gdshaderinc` from `ATMOS.deckGLSL()` (rerun it, then `atmos_golden.js`, after changing `presets.clouddeck`). With no node on the machine: `python3 tools/node_in_chromium.py godot/tools/atmos_clouddeck.js --write` |
| `data/<case>/` | the exports (below); `meta.json` says where each came from |
| `tools/export_spike.py` | writes `data/` from the built pages (headless Chromium; `pip install playwright`) |
| `tools/spike_export.js`, `tools/vendor/GLTFExporter.r128.js` | the glTF region exporter injected into a page, and three r128's own exporter (MIT, from the three@0.128.0 npm package) |
| `tools/stage_hook.js` | an init script for a page: finds its cameras and what it renders each frame, so `KSTAGE` can read the scenes |
| `tools/compare_shots.py` | the web page and the spike side by side from the same camera (`shots/compare/`), each pair scored by SSIM, mean absolute difference and the differing fraction, with a difference image ("Scoring the pairs", below); `--assert` gates on `--threshold`; the nightly runs it on the must-pass cases |
| `tools/shot.sh` | a screenshot on a machine with no display (Xvfb + Compatibility) |
| `shots/` | screenshots from `tools/shot.sh` (gitignored, like every `shots/` in the repo) |

## The shader library

GODOT-PLAN.md Phase 3's library (ROADMAP.md stage 2e, its shader half, 2026-10-13): one `.gdshaderinc` per hook id in
`shaders/lib/` (here, not `core/godot/shaders/`: `res://` cannot reach outside `godot/`, and the spike's shaders already
live here, so nothing moved). Each include is pure functions of its arguments (and, for water, its uniforms and the
atmosphere's globals), guarded, so any shader, spatial or canvas_item, can include it; each is the twin of one three.js
hook, named in its header. A material record's `hook` (KMAT's, core/export's `materials`; several joined by `+`) selects
them through `krator/khooks.gd`; an importer reports a hook nothing answers (`world_import.gd`'s report `hooks` and gap
`hooks`). The rules are the plan's: a cut-out is `ALPHA_SCISSOR_THRESHOLD`, never blending (`transparent` is for glass,
water and smoke); options are uniforms, not `#define`s; per-instance values ride `COLOR` and `INSTANCE_CUSTOM`. Three
defines stand against the options rule, each for something a uniform cannot be (2026-11-23, "The look" below): a render
mode and whether `ALPHA` is written at all (`K_LIB_CUTOUT`), whether instance uniforms are declared (`K_LOD_OFF`), and
`ambient_light_disabled` (`K_ROOM_AMBIENT`). A detail normal was to be `StandardMaterial3D`'s `detail_*` fields fed from
a record's `detail`; no record carries one (KMAT's fields lack it, `core/materials/PLAN.md` "From spiderbench"), and the
library surface is a shader, so since 2026-11-23 the library has its own, by surface class (`lib/detail`).

| Hook | Include | The three.js hook it answers | Record fields it reads | Drawn by |
|---|---|---|---|---|
| `world-uv` | `lib/world-uv` | `core/materials/opt/69a-world-uv.js` `vWorldUV` (`wuv_box`); Girder's `applyWorldUV` (`wuv_box_offset`); the biome hosts' ground layers (`wuv_planar`, `wuv_layer`; `core/export`'s `EXPORT.groundLayers`); `wuv_triplanar` for a mesh with no UVs | `scale`, `layers`, `weights` | `library`, `ground` |
| `breakup` | `lib/breakup` | `core/materials/record/25-matlib-host.js` `KMAT.breakupHook` | `breakup` {mix, macro, cell} | `library` |
| `foliage` (`leaf`) | `lib/foliage` | `core/biome/30-core-foliage.js` `BIO.foliageHook` | `sway`, `options`, `alphaTest` | `foliage` |
| `bark` (`irid`, `gloss`, `far`, `hang`) | `lib/bark` | the biome kits' bark kinds (`BIO.iridBarkMat`, `barkMat2`, `RIFT.farMat`, `SWLOW.farMat`, the nhighlands bulbs), named by `core/biome/42-core-export.js` | `kind`, `options` | `bark` |
| `cloth-sway` (`cloth-flutter`) | `lib/cloth-sway` | Girder's `applyClothSway` (`settlements/girder/src/45-kit.js`; Voth's the same); no `core/` copy | none yet | none yet |
| `flag` | `lib/flag` | the Ring Sea kit's flag flutter (`kits/ringsea/src/40-rs-core.js`, `RS_AUX_GLSL`); no `core/` copy | none yet | none yet |
| `triplanar` | `lib/triplanar` | the Iziz court finishes (`settlements/iziz/src/95i-iziz-interiors.js` `courtFinish`, `COURT_TRI`): a court set on the catalog furniture, which has no UVs, projected from three sides (the page in world space, a piece here in its own frame) | `triplanar` {tile, detail, gain} | `library` |
| `glass` | `lib/glass` | `core/materials/22-materials.js` `MAT.glass` (GLASS FRESNEL): the rim as `EMISSION` | none | none yet |
| `coursing` | `lib/coursing` | none yet: the TEX kind `coursing` (`core/materials/PLAN.md`, "From spiderbench") waits for its pilot, Voth's canton walls (the Voth branch's) | `coursing` {courseH, blockW, slide, joint, tone, seed} | none yet |
| `water` | `lib/water` | `core/water/50-core-water-draw.js` `WATER.glsl` and `WATER.draw` | core/export's `water` section | `water` |
| `anim` | `lib/anim` | `core/biome/35-core-anim.js` `BIO.animHook`: fauna on a path (orbit, flit), walkers' legs, flapping wings, billboard motes | `options`; per instance `aP0.w` (COLOR.a) and `aP1` (INSTANCE_CUSTOM) | `anim`, `anim_add` |
| `atmos-cloudshade` | `lib/atmos-cloudshade` (the generated `atmos_cloudshade`) | the KHOOK layer `atmos-cloudshade-<porosity>`: `ATMOS.cloudShade` (`core/atmos/host/89-atmos-h-skyhost.js`), on the biome core's lit materials since V8 | `hookLayers` (the porosity) | `terrain`, `grass_sward`; owed: foliage, bark, library, the rain's darkening |
| `atmos-heightfog` | `lib/atmos-heightfog` (empty by design) | the KHOOK layer `atmos-heightfog`: `ATMOS.heightFog` (`core/atmos/host/89-atmos-j-heightfog.js`) | none | the Environment's fog and `KAir`'s mist, no per-material code; owed: the page's settings by number |
| `khorizon` | `lib/khorizon` | the KHOOK layer `khorizon`: `KHORIZON.shade` (`core/terrain/host/45-core-horizon-shade.js`) | none | `terrain`, `grass_sward`; owed: foliage, bark, library |
| `lodfade` | `lib/lodfade` (empty by design: `lib/lod`'s `klod` draws it) | the KHOOK layer `lodfade`: `BIO.lodFade` (`core/biome/20-core-kit.js`) | the item's `lod` | `foliage`, `bark`, `visibility_range_fade_mode`; owed: the library surface |
| `ground-ao` | `lib/ground-ao` (the term, unused) | `BIO._groundHook` (`core/biome/30-core-foliage.js`, M4), named by its mark `userData.grHook` | per instance `aGrY` (not exported yet) | none yet (a documented no-op) |

Since 2026-11-24 `core/biome/42-core-export.js` names a material's KHOOK layers (`core/shader/06-core-khook.js`) instead of
calling every hooked material `unnamed`: the record's `hook` is its biome kind, then the biome core's own page-slot hooks
by their marks (`ground-ao`, `bio-fade`), then each layer less its parameter, `+`-joined; `hookLayers` keeps the layers'
whole names. Only a hook in the page's own slot that nothing names is still `unnamed` (and `bio-fade` has no entry
here: no page sets `BIO.FADE`, so an export carrying it is reported unknown until one does). An alpha-to-coverage leaf card
(B4) carries `alphaToCoverage` and its cut-off `alphaCut` beside the page's 0.02 `alphaTest`; `KratorBiome.leaf_cut`
gives `foliage.gdshader` the cut-off as its scissor (with `ALPHA_ANTIALIASING_EDGE`, Godot's alpha-to-coverage).

What it proves: `tests/shaders/library_test.gd` (the table, the resolution, the sedesert case's ground and pond),
`tests/water/water_test.gd` (KWater equals WATER to 1e-14 m), `tests/shaders/library_gpu_check.gd` (every include
compiles, and computes what its GDScript twin does: water within 0.5 mm, the rest within 2e-4), `tests/motion/motion_test.gd` (the baked motion of CPU-moved fauna against the page's ticks: `tools/motion_golden.py`; `krator/kmotion.gd`), `tests/anim/anim_test.gd`
(`krator/kanim.gd`, the anim twin, against `BIO.animHook`'s own GLSL run on a GPU: `tools/anim_golden.py`; the importer's packing). Not yet: a record field
that selects `cloth-sway`, `flag`, `glass` or `coursing` on an exported mesh (no export carries those materials yet: Girder
and Iziz still go through the glTF route), fauna a kit moves on the CPU (`BIO.dynamic`; swbay's and nwbay's flocks), a texture array for bark variants,
and pre-compiling the library at load.

## The look: the light rig, the cost, the surfaces

`GODOT-LOOK-PLAN.md` is the plan; its steps 1 to 3 are in (2026-11-23), and 4, 6, 7 and 9 as its section 14.4 says (2026-11-24). Everything here is Godot-side: no page and no
export changed. One switchboard, `krator/look.gd` (`KratorLook`): a tier is a Dictionary, `from_args` reads
`--look=low|high|photo|legacy` and a switch a feature, `apply` writes it to the Environment, the sun, the Viewport and
the globals below, `apply_stream` and `apply_sky` to the stream and the sky. `walk.gd`, the route harness and the look lab
all go through it. `low` is the integrated Arc 140T, `high` the RTX 5060, `photo` is for stills, `legacy` is the rig as
it was (four splits over 2,400 m, every item whole), kept so a before and after come from one pose; with no `--look` the
adapter picks (`auto_tier`). **No frame was timed on a GPU here** (a cloud container, a software renderer): the tiers'
values are starting points, and `tests/perf/route_harness.gd` is how the lanes time them.

| What | Where | The short of it |
|---|---|---|
| The sun's shadow | `look.gd` | 250 m (low) or 400 m (high) in four splits from 0.05, on a 4096 or 8192 atlas: a first-split texel of 1.8 or 1.2 cm, where the old rig's was 29 cm. Every layer casts; `--casters=outdoor` leaves the indoor layer out, which changes the picture where an open gallery's indoor shells shade the ground outside |
| Ambient, tone, AA | `look.gd` | SSAO, SSIL (high), SDFGI behind `--gi`, glow (high), AgX, debanding, MSAA 2x (low) or 4x, FSR 1 at 0.77 (low), 8 or 16 taps |
| Items in cells | `krator/cells.gd` (`KratorCells`), `world_stream.gd` `_cut_cells` | a place's instanced items came as one MultiMesh an item over the whole place, so the view and every shadow split drew all of them. Each is cut by position into nodes small enough to cull, heaviest first, inside a budget of nodes; a cell must hold about 800 triangles to be worth one. A cell draws on its material's rowless twin where the shader takes the per-row LOD (`K_LOD_OFF` in `lib/lod.gdshaderinc`): a node on a shader with instance uniforms takes 16 slots of the buffer for them, 4,096 nodes in all |
| Occluders | `krator/occluders.gd` (`KratorOccluders`) | a coarse grid under each chunk's and place's ground, never above it, none over a hole, made when the look has occlusion culling on (`Viewport.use_occlusion_culling`: low and high). It starts culling a few frames after a place opens; at Longsong's avenue it then takes 37.0 M primitives to 30.4 M and 5,605 draws to 3,319, the frame equal to the bit. Buildings are not occluders yet (a wall is one only minus its doors and windows) |
| The library surface's shaders | `shaders/library_body.gdshaderinc`, `library.gdshader`, `library_twosided.gdshader`, `library_cutout.gdshader`; `krator/kmat.gd` `variant`, `fit`, `is_lib` | one body, three render setups: opaque with its back faces culled, opaque on both faces, and the cut-out, the only one that writes `ALPHA` (a shader that writes it at all is drawn in the transparent pass). A record's `doubleSided` and `alphaTest` pick; `fit` moves a culled node to the two-sided twin when its instances are mirrored or its triangles wind against their normals (the export bakes a mirrored mesh's matrix and keeps its index order) |
| The sky | `shaders/sky_half.gdshader`, `krator/sky.gd` `half_res_clouds` | the cloud layers in the half-resolution pass (low tier; Forward+ and Mobile only), one composite (`atmSkyC`, generated by `tools/atmos_sky.js` beside `atmSky`) |
| Weathering | `shaders/lib/weather.gdshaderinc`, `krator/kweather.gd` (`KratorWeather`) | drift, run-off, under, top, moss, gloss and wet on every library surface, from where the point is and which way it faces, by the surface's class (read from the record's library family). One shared noise texture made at start; the pattern stays on the world across a rebase (`k_world_origin`) |
| Textured moss and lichen | `shaders/lib/weather.gdshaderinc` (`kw_moss`), `krator/kmoss.gd` (`KratorMoss`) | **opt-in, off by default** (`k_moss` is 0; `KratorMoss.apply(moss, lichen)`, `--moss=1,1` and `M` in `look_lab.tscn`): moss from `ground.moss003` (ambientCG, CC0) on up-facing points, placed by the normal *after* the surface's normal map so it settles on the tops of its own bumps and joint ledges (the idea of Kalamster's triplanar normal mix shader, godotshaders.com, CC0; the code is Krator's), muted to olive and torn at its edge by the stack's grain; lichen from `ground.lichen.crust` (its colonies kept by an alpha made at load) on tops and walls, never undersides. World space at 2 m a tile, top projection for moss, top plus the facing side for lichen: 2 to 6 fetches where either grows, none where neither does or while it is off. Scaled by the class's moss amount and thinned by aridity; the stack's flat moss tint steps back where it is on. Library surfaces only so far (`library_body`) |
| Detail and tangents | `shaders/lib/detail.gdshaderinc`, `krator/kdetail.gd` (`KratorDetail`) | a shared array of detail normals, a layer a class, under six metres; and a normal map on the mesh's own tangents where the mesh has them (`mesh_tangents`, set per mesh by the importers), the derivative frame elsewhere |
| Interiors | `krator/kinteriors_light.gd` `ambient_shader`, `set_room_ambient` | the room's light as the surface's own `IRRADIANCE` in place of emission, so SSAO reaches indoors; Gate 5's probes pass with it in both renderers |
| The look lab | `look_lab.tscn`, `look_lab.gd` | swatches (a wall, a ledge, a pitched slab, a ball) of a case's heaviest library surfaces under the rig, with every switch; `--shot=` for stills |
| The route | `tests/perf/route_harness.gd` | `--look=`, the viewport's measured GPU and CPU time, primitives against the tier's cap (`KratorLook.CAPS`), what was cut into cells |
| The cooks (step 4) | `krator/cook.gd` (`KratorCook`), `tools/cook.gd` | a cache, not a build step: under `user://krator-cook` (or `KRATOR_COOK_DIR`), on wherever a window is drawn and off headless unless `KRATOR_COOK=1`. A map is decoded, mipmapped and compressed once (BC7 was three quarters of a place's load); a `world.glb` is parsed once and kept as one binary resource with every mesh's **levels of detail** (`ImporterMesh.generate_lods`; the tier's `lod_px`, `--lod-px=`, 0 for none) and a **shadow mesh** (positions welded: 27 to 35 % of the vertices). An entry is found by what it was made from (the file's MD5 through a stat index, the settings, the engine's version), so a changed export is cooked again and a lost folder costs one slow load. A cooked surface keeps its own bytes: at `--lod-px=0` a cooked place draws the parsed place's frame to the bit. `godot --headless --path godot --script res://tools/cook.gd -- res://data/<case>` cooks a case ahead of time; `-- --stat`, `-- --clear` |
| The wild forest by distance | `world_stream.gd` `flora_lod_px`, `_flora_band_error`; `KratorCook.far_mesh` | the stream's flora pools stand all round the camera, so the engine's own choice of a level (by the distance to a node's box) is always the full mesh. A hero prototype's trees are split into three bands (to 60 m, to 140 m, beyond) and the trees past the hero radius are a fourth, each band's pool on the far twin of its mesh: the coarsest level whose error is under `lod_px` pixels at the band's near edge |
| The air (step 6) | `krator/kair.gd` (`KratorAir`), `shaders/air_mist.gdshader` | layers, their amounts by the sun's height and the weather (`KratorAir.keys`): aerial perspective; a **valley mist** integrated along the view ray over the floor of the country round the camera (the engine's own height fog is a function of height alone: with the camera 2 m up, the ground 3 m away and the ground at the horizon take the same fog); volumetric fog (high tier), thin by day with a bright sun in it; `FogVolume`s and emitters on the still water, streams, falls and vents a place already records; leaves where trees stand within 30 m; and one **wetness** for the weathering stack and the ground (`atm_wet`: `shaders/terrain.gdshader` darkens, glosses and stands water on the level). A host makes one and calls `update()` after the sky's own each frame |
| The dressing (step 7) | `krator/kdecals.gd` (`KratorDecals`); `krator/world_grass.gd` `dress`, `shaders/underfoot.gdshader` | decals from a pool on the marks nearest the camera, gone by 40 m: ruts, puddles (a wet world only) and worn patches along the roads, which mark where by the road's id and the mark's index (`core/rand`); soot and leaks have maps and `add()` and wait for an export that says where a chimney and a sill are. Underfoot within 11.5 m: stones, twigs, leaf litter and flowers, one a cell by the ground there and a hash of the cell. The sward clumps and leaves bare patches. All behind the look's `dress` and `decals` |
| Godot 4.8 (step 9) | `look.gd` `newer` | screen-space contact shadows and multi-bounce AO are found by name on the environment and the sun, so the script runs on 4.7.2 (where nothing is found) and on 4.8; off in every tier until the route has been shot on 4.8 (`--contact-shadows`, `--ao-multibounce`) |

The globals (`project.godot`, `[shader_globals]`), all zero by default, so a scene that never set a look draws as it did:
`k_weather` (x strength, y wet), `k_weather_noise`, `k_world_origin`, `k_surface` (x detail strength, y mesh tangents),
`k_detail_arr`.

What a second check reads from a renderer, `tests/shaders/cook_air_gpu_check.gd`: that the opaque library shader's
shadow pass draws the shadow mesh (and the two-sided twin does not), that a cooked mesh draws fewer triangles far off,
the mist near, far, from above and against the sky, and the wet ground with and without a slope.

What a test reads from pixels: `tests/shaders/look_gpu_check.gd` (the three shaders' culling and cut-out, the weathering
on and off and across a rebase, the rowless twins, the half-resolution sky, detail and the tangent frame against the
derivative frame), in Forward+ and in Compatibility.

## Driving the editor (Godot MCP)

`addons/godot_mcp` (vendored from tomyud1/godot-mcp v0.6.0, MIT; `VENDOR.md`) is the editor half of an MCP server,
`godot-mcp-server`, which the repo's `.mcp.json` registers for Claude Code (pre-approved in `.claude/settings.json`).
With the editor open, Claude can read and edit scenes, scripts and project settings, list errors and validate scripts.

- **On a desktop:** open `godot/` in Godot 4.5 (the plugin is enabled in `project.godot`), start Claude Code in the
  repo, and the plugin shows "MCP Connected".
- **In a cloud session:** the start hook (`.claude/hooks/session-start.sh`) installs Godot 4.5 as `godot`; then
  `godot/tools/editor.sh` starts the editor under Xvfb (`stop` ends it). The first start imports the project
  (minutes). Checked 2026-10-05: the editor tools answer (project settings, scripts, errors). `run_scene` and
  `take_screenshot` timed out there: the main scene loads a whole biome tile under software rendering. Use
  `tools/shot.sh` for screenshots in the cloud.
- The plugin talks only to `127.0.0.1:6505`. The server's optional visualizer (`map_project`) serves on port 6510.

## The perf capture

The tests above prove parity, not speed. `tests/perf/perf_capture.gd` measures each must-pass case on the machine it runs on
(ROADMAP.md section 11, item 4) and writes the table:

```
godot --path godot --script res://tests/perf/perf_capture.gd -- --cases=world-sedesert,world-iziz
godot --path godot --script res://tests/perf/perf_capture.gd -- --cases=world-iziz --compare    # the deltas against the last perf-world-iziz.json
godot --headless --path godot --script res://tests/perf/perf_capture.gd -- --cases=world-sedesert --frames=10 --out=res://shots/perf   # the nightly's smoke
```

For each case it imports the world through the spike's own loader (`spike.gd` `_load_case`, so nothing is forked), records the
import wall time and the time to the first drawn frame, then puts the camera at four fixed poses (`POSES` in the script: the
whole tile from two high oblique corners, an eye-level view from the tile's edge, a walker's eye at the centre) and samples
`--frames` frames (120) at each after `--warmup` (10): the frame delta (mean, 95th percentile, fps), `Performance.TIME_PROCESS`
(the worst process step of the last second, as the max seen), the RenderingServer's draw calls, primitives and objects in frame,
video, texture and buffer memory, static memory; plus the scene's node count and its MultiMesh instance total. It writes
`perf-<case>.json` and rebuilds `PERF.md` from every `perf-*.json` in `--out` (default `res://`, next to `spike-report.json`),
with the Godot version, renderer, GPU (`RenderingServer.get_video_adapter_name()`), window, date and git commit at the top of
each case's table. The window is set to 1600x900 (`--size=WxH`) and vsync is turned off (`--vsync` keeps it), so frame time
is the GPU's and the table says what it measured at.

**Only a run in Forward+ on a real GPU counts** (`CHECKLIST.md`, item 7): `--headless` never draws (draw calls and memory read
0, frame time is the script's own), and CI's llvmpipe is not the owner's machine. The headless run is what
`tools/test_all.py --nightly` smokes, into `shots/perf/` so it never overwrites a real table; it fails only if the script
crashes or cannot write, never on a number. `--compare` prints, before overwriting, each figure that moved against the
previous capture of the case (`--compare=<dir>` reads them from elsewhere).

## The result of a check: pass, fail, couldn't check

A test that finds its kit pack missing and exits 0 has told everyone it passed. New Godot tests end in the shared result,
`tests/kresult.gd`, which has three outcomes and an exit code for each:

| Outcome | Exit | When |
|---|---|---|
| pass | 0 | every check held, and at least one ran: a pass on zero checks is refused |
| fail | 1 | a check did not hold (a fail outranks a "couldn't check"), or the run broke |
| couldn't check | 77 | an input is missing, empty or still a Git LFS pointer, or a scene never came up; the reason is printed |

```gdscript
const KResult := preload("res://tests/kresult.gd")
var R := KResult.new("my_test")
if R.need_file("res://data/kits/dasri.glb"):      # missing, empty or a pointer: couldn't check, with the reason
	R.ok("the hall has a door", doors > 0, "%d doors" % doors)
R.finish(self)                                     # prints the summary, KRESULT {json}, KTEST-END code=N, and quits
```

`tools/kresult.py` is the Python side (`Result`, the twin, for Python checks). `tools/test_all.py` reads every step through it:
"couldn't check" is its own line and is listed again at the end, never counted as a pass; `--strict` makes the whole run exit 77
when something could not be checked and nothing failed. `python tools/kresult.py survey` lists the tests not converted yet, first
those whose own skip still ends in exit 0. Converted so far: `sim/town_audit.gd`, `character/cape_test.gd`,
`docks/kdocks_test.gd`, `kit_cpu_arrays_test.gd`, `street_audit_test.gd`, `terrain/kfield_test.gd`. Tests: `tests/kresult_test.gd`
and `tools/tests/test_kresult.py` (`--godot=<binary>`, on a lane, proves the real exit codes case by case).

## Random views: does a world look right from places nobody chose

Hand-picked views hide faults: the SE basins looked fine from above and bare at walking height. `godot/tools/random_views.py`
draws views by a seed among the places a player can stand and has them scored by someone who did not build the scene.

```powershell
python godot/tools/random_views.py run --scene esper --out <dir>
python godot/tools/random_views.py pack --out <dir> --pack <dir>/pack
python godot/tools/random_views.py score --pack <dir>/pack
python godot/tools/random_views.py replay --records <dir>/records.json --ids fresh-c0-water --out <dir2>
python godot/tools/random_views.py probe --scene esper --out <dir3>
```

- **Scenes**: `xanadu_open` (the open world, `--drawn`), `esper`, or `res://<town>.tscn` for another scene built on `esper.gd`.
  A new kind of scene needs an adapter in `tests/qa/views/` (its ground, water, streets, and what is still loading); no scene
  is edited. `run` takes the front of the rtx lane; set `KRATOR_HARNESS` to use another copy of the harness, `GODOT` to the binary.
- **Where a view may be** (`tests/qa/views/view_run.gd`): the scene's own walker is put there and left to the scene's physics. A
  spot is refused past the edge, underwater, on a slope the walker cannot hold, inside something solid, under the ground, in the
  air, or where it cannot walk 10 m off; a bearing that faces something nearer than 1.6 m is drawn again. Every refusal is recorded.
- **`probe`** checks those rules in the real scene, headless: it puts the player in the middle of houses, in the middle of each
  water and past the edge, and fails for every such spot that is accepted. Run it for a new scene before trusting its pictures.
- **Groups**: street, near a settlement, open country, by water, high ground, each at dawn, day, dusk or night. `--clusters` is how
  many places the views are gathered round, five views each.
- **Nothing is shot before it has loaded**: the ground's rings, its collision, the plants, the sward and the towns. A place that
  has not loaded in `--settle` seconds is "couldn't check", with no picture. A run whose scene reports a missing file (a texture
  still an LFS pointer, a station with no data) is "couldn't check" as a whole, and `pack` refuses its pictures.
- **Two sets, reported apart**: *fixed* is `tests/qa/views/<scene>.fixed.json`, the same poses every run (`pin` writes it from a
  run); *fresh* is a new draw every run. Do not tune a scene to a fresh view and then quote that view's score.
- **`records.json`** is the replay record of each view: commit, scene, seed, group, hour, pose, refused spots. The
  commit is read when Godot starts, not when the job was queued, and `edited` lists the scripts and scenes that differed from it.
- **Flags** (bare ground, speckle, black, blank) point at pictures. They never score.
- **Scoring**: give a fresh subagent the pack folder and nothing else; its `RUBRIC.md` says what to do. The known good and bad
  pictures are `tests/qa/views/anchors/`; a scorer who does not put every good one above every bad one is refused. `score`
  reports the median, the minimum and the worst five of each set. No picture goes to an outside service.

Tests: `tests/qa/random_views_test.gd` (the sampler on a toy world, with a pond, a cliff, a rock and a sealed court) and
`tools/tests/test_random_views.py`. The idea is from the documentation of LeanEntropy/playdreams-harness (Apache-2.0); no code
of theirs is used.

## Re-exporting the data

```
python3 godot/tools/export_spike.py            # every case (about ten minutes under software GL)
python3 godot/tools/export_spike.py rift       # one
python3 godot/tools/export_spike.py --list
```

The pages must be built first (`cd biomes/rift && python3 build.py`, and so on). Tiles and regions are set in
`CASES` at the top of the script.

The `krator-world` cases (core/export, `core/export/README.md`) go through the shared verify harness instead:

```
python3 tools/harness.py export biomes/sedesert/dist/sedesert.html --out godot/data/world-sedesert --box 80,490,380,790
python3 tools/harness.py export settlements/iziz/dist/iziz.html --out godot/data/world-iziz --box=-120,292,120,532
```

`shaders/library.gdshader` also draws a city's three.js material records (`krator/world_import.gd` `_standard`): uniforms
`colour` (linear, multiplies the map), `has_albedo`, `flip_v` (the texture's flipY), `emission`, `unlit` (a MeshBasicMaterial)
and `world_uv_offset` (false: vWorldUV has no per-instance start; Girder's applyWorldUV has one). Their defaults leave the
Girder pack's surfaces as they were.

The crater drylands' fire (`krator/fire/BURN-CYCLE.md`): a 480 m tile round the page's preset wildfire, with the fire
record (its front and the burn history's ages and burnability over the tile) added by an inject; `res://crater_fire.tscn`
runs it (KFireFX on KFIRE's twin, the bloom after it, a camp of tents that burns down), `tests/fire/crater_fire_test.gd`
checks it headless:

```
python3 tools/harness.py export biomes/crater-drylands/dist/crater-drylands.html --out godot/data/world-crater-drylands --box=-20,1280,460,1760 --inject godot/tools/craterdry_fire_export.js
```

Verge and Dhelv write their own data through their verify (their pages expose `_api.exportParts()`):

```
cd settlements/verge && python3 verify.py dist/verge.html --export ../../godot/data/verge
cd settlements/dhelv && python3 verify.py dist/dhelv.html --export ../../godot/data/dhelv   # 92-dhelv-export.js: nine parts, about 10 MB
python3 tools/harness.py export settlements/isle-demo/dist/isle-city.html --query "?town=Kautoa&simAt=362" --out godot/data/world-isle-kautoa --box=320,780,820,1220
node settlements/isle-demo/tools/export-sim.js   # godot/data/isle: sim.json (the week's end, about 3 MB) and golden.json (the start's books, the page's answers)
```

## Rules

- This folder holds no Krator logic of its own that a build needs: the builds never read it.
- `tests/rand/` follows `core/rand/`, never the other way: fix upstream, then `python3 godot/tools/sync_core.py`. So does every copy it keeps.
  One that was edited in place all the same is not written over: the run names it and exits 1 until its text is in core (`--take godot <path>`)
  or dropped (`--take core <path>`).
- An importer that has to guess records the guess as a gap in its report, so the list stays honest.

## Colour space in the Compatibility renderer

Measured on 2026-10-05 (Godot 4.5, a lit grey plane): Forward+ decodes a `source_color` texture when it is sampled
and takes `ALBEDO` as linear; **Compatibility reads the texture raw and decodes `ALBEDO` itself** (sRGB to linear)
before lighting. A shader that only passes a texture to `ALBEDO` is right in both. One that multiplies a texture by
linear data (vertex and instance colours, the stage's linear colour uniforms) is wrong in Compatibility by a gamma:
Girder's floor and roof came out at a third of their brightness. `shaders/kcolour.gdshaderinc` has the fix: `k_tex()`
decodes a sample, `k_albedo()` writes the result, both no-ops in Forward+. Every shader here that mixes a texture with
a colour uses them. `halo` writes the atmosphere's sRGB colours and stays as it is.

Also measured: Godot's ACES is three's curve with other scaling (`stage.gd`: white 16, exposure / 1.08), the sky
`PanoramaSkyMaterial` samples a low mip under Compatibility (`shaders/panorama.gdshader` reads level 0), and three's
exporter writes no tangents, so `library.gdshader` builds the normal map's frame from screen derivatives as three's
`perturbNormal2Arb` does.
