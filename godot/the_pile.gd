extends "res://xanadu/xa_scene_base.gd"
## The Pile — Ruined West Rift Arcology & Loj Nahn Crown Island (`res://the_pile.tscn`, `720, 1567`).
## Mounts the canonical `kits/ancients/targets/arcpile/` megastructure (`res://data/west-rift-arcologies/arcpile.glb`
## + `arcpile_site.json`, decay=1 `AP_SITE[1]`: 940 m square, 434.6 m tall, 10 crosswise slab tiers, terraced glass
## ziggurat capstone, SE corner collapsed across `x + z > 275 m`, 2 hinged crash-throughs, 832 farmed crown plots &
## 6 rope bridges) with:
##   - Volumetric `BoxShape3D` / `CylinderShape3D` colliders from `AP_SITE[1]` blocks, cores & capstone (`0` trimesh!),
##   - Rift scrub/tree overgrowth seeded directly onto `AP_SITE[1].roofs` marked `overgrow == true` (base tiers 1-6),
##   - Cut-off Crown Island (`Loj Nahn`, `y >= BASE_Y + 219.4 m`, `1,000` Tungangs): `tungang.glb` civic halls on the
##     Crown Gate & tier-7 roofs (`BASE_Y + 256.0 m`), guarded `KratorCliffLift` hoist at the severed West Stair gate,
##     and SW aerial trade cableway toward Warden `Spire-Ledge` (`708, 1598`),
##   - Collapsed SE Corner (`x + z > 275 m`) & flooded salvage basin: Iguana Lizardman night-gleaners (`lizardmen.glb`,
##     `liz_eleven_rib_reed_barge` `class == "vessel"`) and `mg_pile_crag` (`LEY-4` / `LEY-5` telluric nexus).

const KBuild := preload("res://krator/kbuild.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const CliffLiftScript := preload("res://krator/cliff_lift.gd")
const LzSimLayer := preload("res://lizardmen/lz_sim_layer.gd")

const ARCPILE_GLB := "res://data/west-rift-arcologies/arcpile.glb"
const ARCPILE_JSON := "res://data/west-rift-arcologies/arcpile_site.json"

const BASE_Y := -224.0
const NECK_REL_Y := 219.43
const CROWN_ROOF_REL_Y := 256.0
const LOJ_Y := BASE_Y + CROWN_ROOF_REL_Y   # -224.0 + 256.0 = +32.0 m ASL (Tier-6 Crown Gate Roof!)

var arcpile_meta: Dictionary = {}
var arcpile_holder: Node3D = null
var freight_lift: Node3D = null
var loj_crowd: Node3D = null
var gleaner_crowd: Node3D = null
var _elapsed := 0.0


func _pile_h(x: float, z: float) -> float:
	# Flat seating under the 940 m Pile footprint; flooded salvage basin in the collapsed SE corner (`x > 320, z > 320`)
	if absf(x) < 515.0 and absf(z) < 515.0:
		if x > 350.0 and z > 350.0:
			var d_se := Vector2(x - 430.0, z - 430.0).length()
			if d_se < 110.0:
				return lerpf(BASE_Y - 5.5, BASE_Y, smoothstep(45.0, 110.0, d_se))
		return BASE_Y
	var r := maxf(absf(x), absf(z)) - 515.0
	var und := 6.5 * sin(x * 0.0035) * cos(z * 0.0038) * smoothstep(0.0, 180.0, r)
	return BASE_Y + und


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(ARCPILE_JSON)
	if doc is Dictionary:
		arcpile_meta = doc as Dictionary

	_setup_sky_and_roots(Vector2(720.0, 1567.0), 1.66, 10.6, 1450.0)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 18000.0

	build_heightfield_terrain(193, 18.0, Callable(self, "_pile_h"), "rift-floor", BASE_Y - 2.6, {
		"verdure": 0.42,
		"desert_variety": 0.28,
		"ground_tint": Vector3(0.62, 0.64, 0.52),
	})

	_mount_arcpile_and_loj_nahn()
	_spawn_seam_crowds()

	var pois := [
		{"label": "The Ruined Pile — SE Fallen Corner Hero View", "eye": Vector3(920.0, BASE_Y + 420.0, 960.0), "target": Vector3(40.0, BASE_Y + 175.0, 40.0)},
		{"label": "Loj Nahn Crown Island & 832 Roof Farms", "eye": Vector3(-350.0, BASE_Y + 385.0, 390.0), "target": Vector3(-20.0, BASE_Y + 255.0, 20.0)},
		{"label": "Ziggurat Capstone & Atria (+435 m)", "eye": Vector3(-260.0, BASE_Y + 455.0, -300.0), "target": Vector3(0.0, BASE_Y + 385.0, 0.0)},
		{"label": "Broken West Grand Stair & Guarded Hoist", "eye": Vector3(-620.0, BASE_Y + 145.0, -210.0), "target": Vector3(-340.0, BASE_Y + 185.0, 0.0)},
		{"label": "SE Fallen Corner Salvage & mg_pile_crag", "eye": Vector3(540.0, BASE_Y + 52.0, 560.0), "target": Vector3(385.0, BASE_Y + 12.0, 395.0)},
		{"label": "Walk Loj Nahn Crown Gate Deck (Tungangs)", "walk": true, "walk_pos": Vector3(-180.0, 0.0, LOJ_Y + 0.45), "yaw_deg": 90.0},
		{"label": "Walk SE Fallen Corner Gleaner Camp (Lizardmen)", "walk": true, "walk_pos": Vector3(415.0, 435.0, BASE_Y + 0.45), "yaw_deg": -135.0},
		{"label": "Ride Guarded Crown Gate Hoist LN1 (walk)", "walk": true, "walk_pos": Vector3(-288.0, 0.0, BASE_Y + 148.0), "yaw_deg": 90.0, "board_lift": true},
	]
	_setup_standard_hud(pois)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("board_lift", false)) and freight_lift != null:
			freight_lift.call("snap_walker_to_deck", walker)
	)

	_apply_cli_view_or_batch(Vector2(-180.0, 0.0), 1.57)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(-180.0, 0.0, LOJ_Y + 0.45)


func _mount_arcpile_and_loj_nahn() -> void:
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mats := KmMaterials.build_all(repo_root)
	KMegalith.build_materials(repo_root, mats)
	var xa_pal := XaPbrMaterials.get_palette()
	mats["anc_bronze"] = xa_pal["bronze_trim"]

	# 1. Instantiate canonical `arcpile.glb` (`940 x 940 x 435 m` ruined Pile, `29` meshes + `16` MultiMeshes, `0` trimesh!)
	arcpile_holder = Node3D.new()
	arcpile_holder.name = "ArcpileMegastructure"
	arcpile_holder.position = Vector3(0.0, BASE_Y, 0.0)
	var built := KratorGltf.build(ARCPILE_GLB, 0.095)
	built.name = "Model"
	arcpile_holder.add_child(built)
	town_root.add_child(arcpile_holder)

	# 2. Build volumetric `BoxShape3D` / `CylinderShape3D` colliders from `arcpile_site.json` (`0` trimesh!)
	for blk_v: Variant in (arcpile_meta.get("blocks", []) as Array):
		var blk: Dictionary = blk_v
		var r: Array = blk["rect"]
		var x0 := float(r[0])
		var x1 := float(r[1])
		var z0 := float(r[2])
		var z1 := float(r[3])
		var by0 := BASE_Y + float(blk["y0"])
		var by1 := BASE_Y + float(blk["y1"])
		add_box_collider(Vector3((x0 + x1) * 0.5, (by0 + by1) * 0.5, (z0 + z1) * 0.5), Vector3(maxf(1.0, x1 - x0), maxf(1.0, by1 - by0), maxf(1.0, z1 - z0)))

	for cr_v: Variant in (arcpile_meta.get("cores", []) as Array):
		var cr: Dictionary = cr_v
		var cy1 := float(cr.get("y1", 73.0))
		if cy1 > 1.0:
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = float(cr.get("r", 7.0))
			cyl.height = cy1
			cs.shape = cyl
			cs.position = Vector3(float(cr["x"]), BASE_Y + cy1 * 0.5, float(cr["z"]))
			static_body.add_child(cs)
			stats["box_colliders"] += 1

	if arcpile_meta.get("cap") is Dictionary:
		var cap_d: Dictionary = arcpile_meta["cap"]
		var cy0 := BASE_Y + float(cap_d.get("y0", 365.7))
		var ctop := BASE_Y + float(cap_d.get("top", 434.6))
		var ch0 := float(cap_d.get("h0", 120.0)) * 2.0
		add_box_collider(Vector3(0.0, (cy0 + ctop) * 0.5, 0.0), Vector3(ch0, maxf(2.0, ctop - cy0), ch0))

	# 3. Seed overgrown Rift flora onto base roofs marked `overgrow == true` in `AP_SITE[1].roofs` (`BLUEPRINT.md` §Ruin)
	var overgrow_trees: Array = []
	var roofs_arr: Array = arcpile_meta.get("roofs", []) as Array
	for ri: int in range(roofs_arr.size()):
		var rf: Dictionary = roofs_arr[ri]
		if not bool(rf.get("overgrow", false)):
			continue
		var rr: Array = rf["rect"]
		var rx0 := float(rr[0]) + 5.0
		var rx1 := float(rr[1]) - 5.0
		var rz0 := float(rr[2]) + 5.0
		var rz1 := float(rr[3]) - 5.0
		if rx1 <= rx0 or rz1 <= rz0:
			continue
		var ry := BASE_Y + float(rf["y"])
		for ti: int in range(2):
			var u := fmod(float(ri * 37 + ti * 19) * 0.173, 1.0)
			var v := fmod(float(ri * 53 + ti * 29) * 0.291, 1.0)
			overgrow_trees.append({
				"pos": Vector3(lerpf(rx0, rx1, u), ry, lerpf(rz0, rz1, v)),
				"scale": 0.95 + float((ri + ti) % 3) * 0.22,
				"ry": float(ri + ti) * 1.3,
			})
	build_simple_trees(overgrow_trees)

	# 4. `mg_pile_crag` (`LEY-4` / `LEY-5` telluric nexus) at the collapsed SE corner + SW `Spire-Ledge` trade cable
	var B := KBuild.new()
	# SW Crown trade cable head (`pile.b.6.3.1` roof at `(-280, LOJ_Y, 107.5)`) aimed SW toward Warden `Spire-Ledge`
	B.box("anc_bronze", Vector3(-280.0, LOJ_Y + 4.5, 107.5), Vector3(1.4, 9.0, 6.5), 0.0, true)
	B.box("timber", Vector3(-365.0, LOJ_Y + 14.0, 175.0), Vector3(220.0, 0.22, 0.22), -0.67, false)

	KMegalith.draw_into({
		"id": "mg_pile_crag",
		"formation": "twins",
		"sil": "circuit_spire",
		"design_seed": 7201567,
		"state": "standing",
		"glow": "cyan",
		"revered": true,
		"scale": 1.35,
		"x": 388.0,
		"z": 398.0,
		"yaw": deg_to_rad(50.6),
	}, mats, town_root, Callable(self, "height_at"), B, Vector3.ZERO)

	var seam_works := B.commit(town_root, mats, "PileSeamWorks", true, 0.085)
	seam_works.name = "PileSeamWorks"

	# Flooded salvage basin in the collapsed SE corner (`x ~ 430, z ~ 430`)
	add_water_plane("FallenCornerSalvagePool", Vector3(435.0, BASE_Y - 2.6, 435.0), Vector2(180.0, 180.0), Vector3(0.03, 0.14, 0.15), 0.05)

	# 5. Guarded `KratorCliffLift` (`LN1`) at the severed West Grand Stair / Crown Gate (`x = -287.5, z = 0.0`)
	freight_lift = CliffLiftScript.new()
	freight_lift.name = "LojNahnShaftLift"
	freight_lift.position = Vector3(-287.5, 0.0, 0.0)
	town_root.add_child(freight_lift)
	freight_lift.setup({
		"id": "LN1",
		"deck_size": Vector3(5.6, 0.36, 5.2),
		"speed_mps": 18.0,
		"dwell_s": 3.0,
		"gate_side": 1,
		"stops": [
			{"y": BASE_Y + 0.3, "label": "West Plain Salvage Foot"},
			{"y": BASE_Y + 148.0, "label": "Broken West Grand Stair Landing"},
			{"y": LOJ_Y + 0.2, "label": "Sealed Loj Nahn Crown Gate"},
		],
	}, xa_pal)

	# 6. Multi-kit placements:
	#    - Upper `Loj Nahn` Crown Island (`1,000` Tungangs) on standing Crown Gate roof `pile.b.6.2.0` (`[-284..284, -14..14]`)
	#      and `pile.b.6.3.1` (`[-284..167, 93.5..121.5]`) at `LOJ_Y = BASE_Y + 256.0 m`!
	#    - Lower collapsed SE corner (`x + z > 275 m`): Iguana Lizardman night-gleaners (`lizardmen.glb`)
	var lots := [
		# Upper sealed `Loj Nahn` (`TU3x`, `1,000` Tungangs on Crown roofs)
		{"kit": "tungang", "key": "tg-loj-hall", "v": 0, "x": -165.0, "y": LOJ_Y, "z": 0.0, "ry": 0.0, "w": 24.0, "d": 20.0, "h": 11.0},
		{"kit": "tungang", "key": "tg-dark-beds", "v": 0, "x": -215.0, "y": LOJ_Y, "z": 0.0, "ry": 0.0, "w": 18.0, "d": 14.0, "h": 8.0},
		{"kit": "tungang", "key": "tg-dark-beds", "v": 0, "x": -120.0, "y": LOJ_Y, "z": 0.0, "ry": 0.0, "w": 18.0, "d": 14.0, "h": 8.0},
		{"kit": "tungang", "key": "tg-cistern", "v": 0, "x": -248.0, "y": LOJ_Y, "z": 0.0, "ry": 0.0, "w": 14.0, "d": 14.0, "h": 7.0},
		{"kit": "tungang", "key": "tg-signal-box", "v": 0, "x": -272.0, "y": LOJ_Y, "z": 0.0, "ry": -1.57, "w": 9.0, "d": 9.0, "h": 7.5},
		{"kit": "tungang", "key": "tg-fan-house", "v": 0, "x": -210.0, "y": LOJ_Y, "z": 107.5, "ry": 0.0, "w": 14.0, "d": 12.0, "h": 8.5},
		{"kit": "tungang", "key": "fg-smithy", "v": 0, "x": -175.0, "y": LOJ_Y, "z": 107.5, "ry": 0.0, "w": 12.0, "d": 10.0, "h": 7.0},
		{"kit": "tungang", "key": "fg-ropehouse", "v": 0, "x": -245.0, "y": LOJ_Y, "z": 107.5, "ry": 0.0, "w": 14.0, "d": 10.0, "h": 7.0},
		# Lower SE Fallen Corner Iguana Lizardman gleaner camp (`x ~ 370..450, z ~ 370..450`)
		{"kit": "lizardmen", "key": "lz-reliquary", "v": 0, "x": 368.0, "y": BASE_Y, "z": 418.0, "ry": 2.35, "w": 12.0, "d": 12.0, "h": 8.5},
		{"kit": "lizardmen", "key": "lz-lodge", "v": 0, "x": 405.0, "y": BASE_Y, "z": 365.0, "ry": 2.35, "w": 14.0, "d": 14.0, "h": 7.5},
		{"kit": "lizardmen", "key": "lz-barracks", "v": 0, "x": 452.0, "y": BASE_Y, "z": 362.0, "ry": -2.35, "w": 18.0, "d": 16.0, "h": 8.5},
		{"kit": "lizardmen", "key": "lc-hide", "v": 0, "x": 392.0, "y": BASE_Y, "z": 458.0, "ry": 0.8, "w": 7.0, "d": 7.0, "h": 4.2},
		{"kit": "lizardmen", "key": "lc-shield", "v": 0, "x": 468.0, "y": BASE_Y, "z": 392.0, "ry": -0.8, "w": 7.0, "d": 7.0, "h": 4.2},
		{"kit": "lizardmen", "key": "lz-barge", "v": 0, "x": 428.0, "y": BASE_Y - 2.5, "z": 438.0, "ry": 0.78, "w": 4.0, "d": 9.0, "h": 2.2},
	]
	place_multidir_kit_lots({
		"lizardmen": "res://data/kits",
		"tungang": "res://data/kits",
	}, lots, "PileSeamLots")

	var b_tag := Node3D.new()
	b_tag.name = "GleanerBargeTag"
	b_tag.position = Vector3(428.0, BASE_Y - 2.5, 438.0)
	town_root.add_child(b_tag)
	LzSimLayer.apply_vessel_tags(b_tag, "pile.gleaner.barge")


func _spawn_seam_crowds() -> void:
	if not enable_crowd or not KratorSimCrowdScript.has_character_pieces():
		return

	# Upper `Loj Nahn` Tungang citizens on the Crown Gate roof (`people: "tungang"`, `1,000` pop)
	var tc := KratorSimCrowdScript.new()
	tc.name = "LojNahnTungangCrowd"
	tc.mode = "esper"
	tc.ground_fn = func(_x: float, _z: float) -> float: return LOJ_Y + 0.1
	tc.set("cloth_hero_dist", 0.0)
	var tg_tiers := ["crew", "fixer", "third_rail_lineman", "lamp_code_signalman", "steward", "bookman"]
	var t_specs: Array[Dictionary] = []
	for i: int in range(16):
		var hx := -255.0 + float(i) * 9.5
		var hz := -5.0 + float(i % 3) * 5.0
		t_specs.append({
			"id": "LOJ_TG_%02d" % i,
			"people": "tungang",
			"tier": tg_tiers[i % tg_tiers.size()],
			"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": 6100 + i * 37,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(Vector3(hx, LOJ_Y + 0.2, hz), 3.5),
					KratorSimCrowdScript._wp(Vector3(-195.0 + float(i % 4) * 8.0, LOJ_Y + 0.2, 4.0), 4.0),
				],
			},
		})
	tc.set("spawn_specs", t_specs)
	tc.set("spawn_batch_per_frame", 4)
	people_root.add_child(tc)
	loj_crowd = tc

	# Lower SE Fallen Corner Iguana Lizardman night-gleaners (`people: "lizardmen"`, `0` iron outside salvage)
	var gc := KratorSimCrowdScript.new()
	gc.name = "PileLizardmanGleaners"
	gc.mode = "esper"
	gc.ground_fn = func(_x: float, _z: float) -> float: return BASE_Y + 0.1
	gc.set("cloth_hero_dist", 0.0)
	var lz_tiers := ["skink_forager", "basilisk_stalker", "ge_halberd_phalanx", "tuatara_crest_priest"]
	var g_specs: Array[Dictionary] = []
	for gi: int in range(10):
		var gx := 378.0 + float(gi % 5) * 14.0
		var gz := 372.0 + float(int(gi / 5)) * 18.0
		g_specs.append({
			"id": "PILE_GLEAN_%02d" % gi,
			"people": "lizardmen",
			"tier": lz_tiers[gi % lz_tiers.size()],
			"body": "mpfb_male",
			"seed": 6800 + gi * 41,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(Vector3(gx, BASE_Y + 0.2, gz), 3.0),
					KratorSimCrowdScript._wp(Vector3(392.0, BASE_Y + 0.2, 405.0), 3.5),
				],
			},
		})
	gc.set("spawn_specs", g_specs)
	gc.set("spawn_batch_per_frame", 4)
	people_root.add_child(gc)
	gleaner_crowd = gc


func _on_batch_hook(job: Dictionary) -> void:
	if bool(job.get("board_lift", false)) and freight_lift != null:
		freight_lift.call("step_lift", 2.0)
		freight_lift.call("snap_walker_to_deck", walker)


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		if (ev as InputEventKey).keycode == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif (ev as InputEventKey).keycode == KEY_B and freight_lift != null:
			freight_lift.call("snap_walker_to_deck", walker)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if freight_lift != null:
		freight_lift.call("step_lift", dt)
	var h24 := float(sky.hour) if sky != null else 10.6
	var cpos := cam.global_position if cam != null else Vector3.ZERO
	if loj_crowd != null:
		loj_crowd.call("step_crowd", dt, h24, 0.0, cpos)
	if gleaner_crowd != null:
		gleaner_crowd.call("step_crowd", dt, h24, 0.0, cpos)


func _process(dt: float) -> void:
	_elapsed += dt
	var lst: Dictionary = freight_lift.call("get_state") if freight_lift != null else {"y": BASE_Y}
	var extra := "The Pile (arcpile 940x940x435 m · 82 Standing Slabs · SE Corner Fallen)\nCrown Island: Loj Nahn (1,000 Tungangs, 832 Roof Plots, Hoist y=%.1f m) · SE Gleaners" % float(lst.get("y", BASE_Y))
	_tick_shots_and_cam(dt, "THE PILE & LOJ NAHN · Ruined Arcology Seam", extra)
