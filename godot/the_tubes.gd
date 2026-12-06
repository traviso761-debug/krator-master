extends "res://xanadu/xa_scene_base.gd"
## The Tubes — 6,500-Population Subterranean Lava-Tube City (`res://the_tubes.tscn`, `sa8xk6pimb`, px 608, 1547).
## Implements the expanded 6-7k owner ruling & `01-LIZARDMAN-SETTLEMENTS-GODOT.md` §2.1 / §3.2:
##   - Mounts baked `KCavern` Surface-Nets flood-basalt geometry (`res://data/lizardmen/tubes_cavern.json` + `.bin`,
##     167 chunks, 0 trimesh colliders) spanning 3 linked subterranean vaults at `-117.4 m` beneath the `-77.4 m` ridge:
##       1. Central Great Bottle-Hall (`230 x 164 m`, `h = 38 m`) under a `38 m` diameter open collapse skylight
##          directly above `lk-nest` / `lk-greathall` & geothermal `gl-tank`,
##       2. Eastern Caste-Gallery Vault (`148 x 108 m`) + NE rock-cut portal bore housing Makers/Tenders/Drovers,
##       3. Western Station #8 Garrison Vault (`140 x 104 m`) + SW portal bore holding ruined Ancient `at_subway_station`,
##          derelict `Rift line` train car, Bulwark barracks, and Narrows SW `liz_eleven_rib_reed_barge` ferry slip,
##       4. Twelve `lz-fungus` dark-crop side tubes (`fungus_0..11`) feeding all 6,500 subterranean citizens.

const KCavernScript := preload("res://krator/kcavern.gd")
const KBuild := preload("res://krator/kbuild.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")
const KitLighting := preload("res://krator/kit_lighting.gd")
const LzSimLayer := preload("res://lizardmen/lz_sim_layer.gd")
const LzCargoFerry := preload("res://krator/lz_cargo_ferry.gd")
const LzCargoRun := preload("res://krator/lz_cargo_run.gd")

const CAVERN_JSON := "res://data/lizardmen/tubes_cavern.json"
const SURF_Y := -77.4
const HALL_Y := -117.4
const SEA_SW_Y := -124.0

var cavern: KCavern = null
var watercraft_spline: KratorWatercraftSpline = null
var cargo_run: Node = null
var light_rig: Dictionary = {}
var sim_layer: Node = null
var _elapsed := 0.0


func _surface_h(x: float, z: float) -> float:
	# Western Narrows cove beyond SW portal (`x < -305, z > 135`) drops gently to Narrows SW ferry slip (`-124 m`)
	if x < -285.0 and z > 110.0:
		var t_sea := clampf((-285.0 - x) / 95.0, 0.0, 1.0)
		return lerpf(SURF_Y - 12.0, SEA_SW_Y - 4.5, smoothstep(0.0, 1.0, t_sea))
	var ridge := 4.5 * cos(x * 0.010) * cos(z * 0.012)
	var d_ne := Vector2(x - 275.0, z + 132.0).length()
	var d_sw := Vector2(x + 265.0, z - 122.0).length()
	var p_cut := -13.0 * exp(-(d_ne * d_ne) / 1200.0) - 13.0 * exp(-(d_sw * d_sw) / 1200.0)
	return SURF_Y + ridge + p_cut


func _in_surface_opening(x: float, z: float) -> bool:
	if Vector2(x, z).length() < 20.5:
		return true
	if Vector2(x - 275.0, z + 132.0).length() < 16.5:
		return true
	if Vector2(x + 265.0, z - 122.0).length() < 16.5:
		return true
	return false


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(608.0, 1547.0), 1.62, 11.4, 420.0)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF

	_build_perforated_ridge_surface()
	_build_cavern_and_city()

	var pois := [
		{"label": "Bottle-Hall Nest Floor under Skylight (walk)", "walk": true, "walk_pos": Vector3(0.0, 26.0, HALL_Y + 0.45), "yaw_deg": 0.0},
		{"label": "East Caste-Gallery Vault (walk)", "walk": true, "walk_pos": Vector3(148.0, -70.0, HALL_Y + 1.45), "yaw_deg": -65.0},
		{"label": "West Station #8 Subway & Garrison (walk)", "walk": true, "walk_pos": Vector3(-135.0, 62.0, HALL_Y + 1.45), "yaw_deg": 115.0},
		{"label": "NE Surface Ridge Portal (walk)", "walk": true, "walk_pos": Vector3(286.0, -138.0, SURF_Y - 11.5), "yaw_deg": 115.0},
		{"label": "Narrows SW Barge Slip (walk)", "walk": true, "walk_pos": Vector3(-345.0, 165.0, SEA_SW_Y + 0.5), "yaw_deg": 90.0, "board_barge": true},
		{"label": "38 m Skylight Sunbeam & Bottle-Hall", "eye": Vector3(42.0, HALL_Y + 18.0, 54.0), "target": Vector3(0.0, HALL_Y + 6.0, 0.0)},
		{"label": "Ruined Station #8 Subway & Wrecked Train", "eye": Vector3(-112.0, HALL_Y + 11.0, 38.0), "target": Vector3(-156.0, HALL_Y + 4.0, 74.0)},
		{"label": "Surface Basalt Ridge & Collapse Rim", "eye": Vector3(38.0, SURF_Y + 34.0, 52.0), "target": Vector3(0.0, HALL_Y + 8.0, 0.0)},
	]
	_setup_standard_hud(pois)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("board_barge", false)):
			_board_sw_barge()
	)

	_apply_cli_view_or_batch(Vector2(0.0, 26.0), 0.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, 26.0, HALL_Y + 0.45)


func _build_perforated_ridge_surface() -> void:
	# Builds `rift-floor` 6-layer PBR surface basalt ridge with clean geometric & collision openings at the `38 m`
	# central skylight `(0,0)` and NE/SW portals (`0` trimesh colliders, upward skylight raycast 100% open to sky!)
	grid_n = 129
	grid_cell = 8.0
	grid_half = float(grid_n - 1) * grid_cell * 0.5
	_h_water = SEA_SW_Y
	_h_grid.resize(grid_n * grid_n)

	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	V.resize(grid_n * grid_n)
	N.resize(grid_n * grid_n)
	C.resize(grid_n * grid_n)

	for j: int in range(grid_n):
		var z := -grid_half + float(j) * grid_cell
		for i: int in range(grid_n):
			var idx := j * grid_n + i
			var x := -grid_half + float(i) * grid_cell
			var y := _surface_h(x, z)
			_h_grid[idx] = y
			V[idx] = Vector3(x, y, z)
			var hl := _surface_h(x - grid_cell, z)
			var hr := _surface_h(x + grid_cell, z)
			var hd := _surface_h(x, z - grid_cell)
			var hu := _surface_h(x, z + grid_cell)
			N[idx] = Vector3(hl - hr, 2.0 * grid_cell, hd - hu).normalized()
			var wet := clampf(1.0 - absf(y - SEA_SW_Y) / 6.0, 0.0, 1.0)
			C[idx] = Color(wet, 0.0, 0.0, 1.0)

	for j2: int in range(grid_n - 1):
		for i2: int in range(grid_n - 1):
			var a := j2 * grid_n + i2
			var cx := -grid_half + (float(i2) + 0.5) * grid_cell
			var cz := -grid_half + (float(j2) + 0.5) * grid_cell
			if _in_surface_opening(cx, cz):
				continue
			I.append_array([a, a + 1, a + grid_n, a + 1, a + grid_n + 1, a + grid_n])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	var mat := ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("verdure", 0.18)
	mat.set_shader_parameter("desert_variety", 0.42)
	mat.set_shader_parameter("slope_soft", 3.2)
	mat.set_shader_parameter("ground_tint", Vector3(0.56, 0.52, 0.48))
	var slots: Dictionary = load_ground_slot_textures("rift-floor")
	for slot: String in ["tex_base", "tex_sand", "tex_rock", "tex_scree"]:
		if slots.has(slot):
			var ld: Dictionary = slots[slot]
			if ld.get("albedo") != null:
				mat.set_shader_parameter(slot + "_albedo", ld.get("albedo"))
			if ld.get("nr") != null:
				mat.set_shader_parameter(slot + "_nr", ld.get("nr"))
			mat.set_shader_parameter(slot + "_tile", float(ld.get("tile_m", 2.0)))

	var mi := MeshInstance3D.new()
	mi.name = "PerforatedRidgeMesh"
	mi.mesh = mesh
	mi.material_override = mat
	terrain_root.add_child(mi)

	# Volumetric surface ridge colliders around the central skylight (`r > 24 m`), leaving `(0,0)` completely open to sky!
	add_box_collider(Vector3(0.0, SURF_Y - 1.0, -140.0), Vector3(480.0, 2.0, 230.0))
	add_box_collider(Vector3(0.0, SURF_Y - 1.0, 140.0), Vector3(480.0, 2.0, 230.0))
	add_box_collider(Vector3(-150.0, SURF_Y - 1.0, 0.0), Vector3(250.0, 2.0, 52.0))
	add_box_collider(Vector3(150.0, SURF_Y - 1.0, 0.0), Vector3(250.0, 2.0, 52.0))


func _build_cavern_and_city() -> void:
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mats := KmMaterials.build_all(repo_root)

	# 1. `KCavern` Surface-Nets flood-basalt cavern (`167` chunks, `0` trimesh colliders!)
	var basalt_tex: Texture2D = null
	var slots: Dictionary = load_ground_slot_textures("rift-floor")
	if slots.has("tex_rock") and (slots["tex_rock"] as Dictionary).get("albedo") != null:
		basalt_tex = (slots["tex_rock"] as Dictionary)["albedo"] as Texture2D

	cavern = KCavernScript.new()
	cavern.name = "TubeRift08Cavern"
	town_root.add_child(cavern)
	cavern.build_from_files(CAVERN_JSON, -2598.0, basalt_tex)

	# 2. Walkable NE & SW arterial portal ramps, link floors, skylight rim collar, & wrecked Station #8 train (`0` trimesh!)
	var B := KBuild.new()
	# Skylight basalt collar (`16` radial chords outside `r = 20.5 m` so center is 100% open to sky!)
	for si: int in range(16):
		var a0 := float(si) * TAU / 16.0
		var a1 := float(si + 1) * TAU / 16.0
		var am := (a0 + a1) * 0.5
		var rr := 21.5
		B.push(Transform3D(Basis(Vector3.UP, -am), Vector3(cos(am) * rr, SURF_Y + 0.4, sin(am) * rr)))
		B.box("basalt_rock", Vector3.ZERO, Vector3(2.2, 1.4, 9.2), 0.0, true)
		B.pop()

	# Continuous walkable arterial ramps from surface portals into East & West vaults + flat link floors into Bottle-Hall
	B.box("stone_course", Vector3(276.0, SURF_Y - 12.3, -132.5), Vector3(11.0, 1.8, 11.0), 0.0, true)
	B.ramp_solid("stone_course", Vector3(275.0, SURF_Y - 11.4, -132.0), Vector3(192.0, HALL_Y + 1.15, -91.5), 10.5, HALL_Y - 4.0, 0.45, "basalt_rock", true)
	B.ramp_solid("stone_course", Vector3(128.0, HALL_Y + 1.0, -61.0), Vector3(72.0, HALL_Y + 0.05, -34.0), 12.0, HALL_Y - 3.0, 0.35, "basalt_rock", true)
	B.box("stone_course", Vector3(-266.0, SURF_Y - 12.3, 122.5), Vector3(11.0, 1.8, 11.0), 0.0, true)
	B.ramp_solid("stone_course", Vector3(-265.0, SURF_Y - 11.4, 122.0), Vector3(-186.0, HALL_Y + 1.15, 85.0), 10.5, HALL_Y - 4.0, 0.45, "basalt_rock", true)
	B.ramp_solid("stone_course", Vector3(-122.0, HALL_Y + 1.0, 56.0), Vector3(-72.0, HALL_Y + 0.05, 32.0), 12.0, HALL_Y - 3.0, 0.35, "basalt_rock", true)
	# SW portal down-ramp to Narrows SW ferry slip (`-345, -124, 165`)
	B.ramp_solid("stone_course", Vector3(-265.0, SURF_Y - 11.4, 122.0), Vector3(-342.0, SEA_SW_Y + 0.35, 162.0), 8.5, SEA_SW_Y - 4.0, 0.45, "basalt_rock", true)
	B.box("stone_course", Vector3(-348.0, SEA_SW_Y - 0.6, 166.0), Vector3(16.0, 1.8, 14.0), 0.0, true)

	# Wrecked Ancient Station #8 `Rift line` subway cars tilted on buckled rail plinth in West Vault (`-162, HALL_Y+1.0, 74`)
	B.push(Transform3D(Basis(Vector3.UP, 0.42) * Basis(Vector3.FORWARD, 0.09), Vector3(-164.0, HALL_Y + 2.4, 76.0)))
	B.box("kaolin", Vector3.ZERO, Vector3(3.4, 3.2, 16.5), 0.0, true)
	B.box("basalt_rock", Vector3(0.0, -1.5, 0.0), Vector3(3.6, 0.6, 16.8), 0.0, false)
	B.pop()
	B.push(Transform3D(Basis(Vector3.UP, 0.28) * Basis(Vector3.FORWARD, -0.07), Vector3(-148.0, HALL_Y + 2.3, 84.0)))
	B.box("kaolin", Vector3.ZERO, Vector3(3.4, 3.2, 15.0), 0.0, true)
	B.pop()

	var works_node := B.commit(town_root, mats, "TubesSubterraneanWorks", true)
	works_node.name = "TubesSubterraneanWorks"

	# 3. Subterranean geothermal `gl-tank` water & Narrows SW sea cove (`STILL_SHADER`)
	add_water_plane("GeothermalBathWater", Vector3(0.0, HALL_Y + 2.15, -42.0), Vector2(11.6, 6.6), Vector3(0.05, 0.24, 0.22), 0.04)
	add_water_plane("NarrowsSWCove", Vector3(-410.0, SEA_SW_Y, 215.0), Vector2(360.0, 280.0), Vector3(0.03, 0.12, 0.14), 0.05)

	# 4. Place 6,500-pop subterranean buildings across all 3 vaults + 12 `lz-fungus` side tubes (`lizardmen` + `ancient-transit` + `ancients`)
	var lots := _compose_tubes_city_lots()
	_place_tubes_lots(lots)

	# 5. Warm bronze oil-lamp pools (`layers = 3`) across all 3 subterranean vaults (`KCAVELIGHT` equivalent)
	var lamp_coords := [
		Vector3(0.0, HALL_Y + 8.5, 0.0),
		Vector3(46.0, HALL_Y + 6.5, 18.0),
		Vector3(-46.0, HALL_Y + 6.5, -18.0),
		Vector3(0.0, HALL_Y + 6.5, -42.0),
		Vector3(145.0, HALL_Y + 7.5, -68.0),
		Vector3(172.0, HALL_Y + 7.5, -82.0),
		Vector3(-142.0, HALL_Y + 7.5, 64.0),
		Vector3(-168.0, HALL_Y + 7.5, 78.0),
	]
	for li: int in range(lamp_coords.size()):
		var ol := OmniLight3D.new()
		ol.name = "CavernBronzeLamp_%d" % li
		ol.light_cull_mask = 3
		ol.light_color = Color(1.0, 0.68, 0.30)
		ol.light_energy = 2.6
		ol.omni_range = 42.0
		ol.position = lamp_coords[li]
		town_root.add_child(ol)

	# 6. Narrows SW Lizardman Lake/Sea Fleet (`lizardman_cargo_ferry` + `LzCargoRun`, `lizardman_fishing_boat`, `lizardman_canoe`)
	watercraft_spline = KratorWatercraftSpline.new()
	watercraft_spline.name = "NarrowsSWFerrySpline"
	water_root.add_child(watercraft_spline)
	watercraft_spline.setup({
		"waypoints": PackedVector3Array([
			Vector3(-356.0, SEA_SW_Y, 174.0),
			Vector3(-425.0, SEA_SW_Y, 210.0),
			Vector3(-465.0, SEA_SW_Y, 258.0),
			Vector3(-395.0, SEA_SW_Y, 268.0),
			Vector3(-348.0, SEA_SW_Y, 215.0),
		]),
		"closed": true,
		"water_y": SEA_SW_Y,
		"vessels": [
			{
				"id": "narrows_sw_barge",
				"hull_id": "lizardman_cargo_ferry",
				"speed_mps": 2.6,
				"start_t": 0.0,
				"quay_stops": [
					{"t": 0.0, "dwell_s": 5.5, "name": "Narrows SW Slip"},
					{"t": 0.52, "dwell_s": 5.5, "name": "Sea-Weir Reach"},
				],
			},
			{
				"id": "narrows_sw_fisher",
				"hull_id": "lizardman_fishing_boat",
				"speed_mps": 3.1,
				"start_t": 0.35,
			},
			{
				"id": "narrows_sw_canoe",
				"hull_id": "lizardman_canoe",
				"speed_mps": 3.6,
				"start_t": 0.70,
			},
		],
	})
	for vr: Dictionary in watercraft_spline.vessels:
		var vhid := str(vr.get("hull_id", ""))
		var vhkind := "barge" if vhid == "lizardman_cargo_ferry" else ("skiff" if vhid == "lizardman_fishing_boat" else "canoe")
		var vncrew := 7 if vhid == "lizardman_cargo_ferry" else (5 if vhid == "lizardman_fishing_boat" else 3)
		LzSimLayer.apply_vessel_tags(vr.get("body") as Node, str(vr.get("id", "narrows_sw_barge")), vhkind, vncrew)

	var sw_fv: Dictionary = watercraft_spline.vessel("narrows_sw_barge")
	var sw_hull := sw_fv.get("hull") as Node3D
	if sw_hull != null:
		var sw_h := LzCargoFerry.hold_of(sw_hull)
		var sw_init := {"grain": 24.0, "copper": 12.0, "tin": 10.0, "bronze": 10.0, "relics": 4.0, "water": 8.0}
		for g: String in sw_init.keys():
			sw_h.load_now(sw_init, g, int(sw_init[g]))
		LzCargoFerry.sync_cargo(sw_hull)

		cargo_run = LzCargoRun.new()
		cargo_run.name = "NarrowsCargoRun"
		watercraft_spline.add_child(cargo_run)
		var q_sw := {"grain": 140.0, "copper": 50.0, "tin": 40.0, "bronze": 45.0, "salt": 40.0, "lakecake": 35.0}
		var q_weir := {"salt": 90.0, "lakecake": 70.0, "fish": 55.0, "grain": 60.0, "copper": 20.0}
		cargo_run.call("serve", "narrows_sw_barge", {
			"Narrows SW Slip": {"stock": q_sw, "unload": {"salt": 6, "lakecake": 4}, "load": {"grain": 6, "copper": 3}},
			"Sea-Weir Reach": {"stock": q_weir, "unload": {"grain": 6, "copper": 3}, "load": {"salt": 6, "lakecake": 4}},
		})
	stats["watercraft_count"] = watercraft_spline.vessels.size()

	# 7. Embodied subterranean Lizardman caste crowd (`6,500` pop represented by rigged active wardens/makers/tenders)
	sim_layer = LzSimLayer.new()
	sim_layer.name = "TubesSimLayer"
	people_root.add_child(sim_layer)
	sim_layer.allotment_tons = {"grain": 680.0, "salt_evaporites": 440.0, "bronze_bells": 42.0, "bone_crests": 38.0}
	sim_layer.initial_allot_sum = 1200.0
	sim_layer.town_key = "tubes"
	sim_layer.population = 6500
	if enable_crowd and KratorSimCrowdScript.has_character_pieces():
		var c := KratorSimCrowdScript.new()
		c.name = "TubesCavernCrowd"
		c.mode = "esper"
		c.ground_fn = func(_x: float, _z: float) -> float: return HALL_Y + 0.1
		c.set("cloth_hero_dist", 0.0)
		var lz_tiers := [
			"calamine_crucible_founder", "skink_forager", "tuatara_crest_priest",
			"ge_halberd_phalanx", "komodo_juggernaut", "basilisk_stalker",
		]
		var specs: Array[Dictionary] = []
		for ni: int in range(28):
			var ward := ni % 3
			var hp: Vector3
			var wp: Vector3
			if ward == 0:
				var a := float(ni) * TAU / 10.0
				hp = Vector3(cos(a) * 44.0, HALL_Y + 0.2, sin(a) * 32.0)
				wp = Vector3(cos(a + 1.2) * 18.0, HALL_Y + 0.2, sin(a + 1.2) * 16.0)
			elif ward == 1:
				hp = Vector3(138.0 + float(ni % 5) * 7.0, HALL_Y + 1.2, -62.0 - float(ni % 3) * 7.0)
				wp = Vector3(68.0, HALL_Y + 0.3, -30.0)
			else:
				hp = Vector3(-135.0 - float(ni % 5) * 6.5, HALL_Y + 1.2, 58.0 + float(ni % 3) * 6.5)
				wp = Vector3(-68.0, HALL_Y + 0.3, 28.0)
			specs.append({
				"id": "TUBES_LZ_%02d" % ni,
				"people": "lizardmen",
				"tier": lz_tiers[ni % lz_tiers.size()],
				"body": "mpfb_male",
				"seed": 8601 + ni * 43,
				"schedules": {"day": [KratorSimCrowdScript._wp(hp, 3.0), KratorSimCrowdScript._wp(wp, 3.5)]},
			})
		c.set("spawn_specs", specs)
		c.set("spawn_batch_per_frame", 4)
		people_root.add_child(c)
		crowd = c


func _compose_tubes_city_lots() -> Array:
	var lots: Array = [
		# Central Great Bottle-Hall (`lk-nest` directly beneath the `38 m` skylight + `lk-greathall` + geothermal `gl-tank`)
		{"kit": "lizardmen", "key": "lk-nest", "v": 0, "x": 0.0, "y": HALL_Y, "z": 0.0, "ry": 0.0, "w": 26.0, "d": 26.0, "h": 12.0, "open_nest": true},
		{"kit": "lizardmen", "key": "lk-greathall", "v": 0, "x": 0.0, "y": HALL_Y, "z": 46.0, "ry": PI, "w": 22.0, "d": 30.0, "h": 15.0},
		{"kit": "lizardmen", "key": "gl-tank", "v": 0, "x": 0.0, "y": HALL_Y, "z": -42.0, "ry": 0.0, "w": 22.0, "d": 17.0, "h": 6.2},
		{"kit": "lizardmen", "key": "lz-bells", "v": 0, "x": 24.0, "y": HALL_Y, "z": 16.0, "ry": -1.2, "w": 8.0, "d": 8.0, "h": 7.0},
		{"kit": "lizardmen", "key": "lz-hall-bronze", "v": 0, "x": -52.0, "y": HALL_Y, "z": -22.0, "ry": 1.15, "w": 18.0, "d": 16.0, "h": 9.5},
		{"kit": "lizardmen", "key": "lz-hall-bone", "v": 0, "x": 52.0, "y": HALL_Y, "z": 22.0, "ry": -1.95, "w": 18.0, "d": 16.0, "h": 9.5},
	]

	# Concentric stone/mudbrick caste ring in Central Bottle-Hall (`16` dense multi-storey `lk-warren` / `lk-rowhouse` / `lz-warren` blocks)
	var ring_keys := ["lk-warren", "lk-rowhouse", "lz-warren", "lz-makers", "lk-lodge", "lz-longhouse"]
	for ri: int in range(14):
		var a := float(ri) * TAU / 14.0
		if absf(a - (-0.44)) < 0.28 or absf(a - 2.70) < 0.28 or absf(a - 1.57) < 0.25 or absf(a + 1.57) < 0.25:
			continue
		var lx := cos(a) * 76.0
		var lz := sin(a) * 54.0
		lots.append({
			"kit": "lizardmen", "key": ring_keys[ri % ring_keys.size()], "v": 0,
			"x": lx, "y": HALL_Y, "z": lz, "ry": atan2(-lx, -lz),
			"w": 16.0, "d": 14.0, "h": 9.0,
		})

	# Eastern Caste-Gallery Vault (`148 x 108 m`, `c = [155, HALL_Y+1, -74]`): dense Makers/Tenders/Granary/Bakehouse blocks
	var east_keys := ["lk-warren", "lk-makers", "lz-makers", "lz-bakehouse", "lz-granary", "lk-insula", "gl-well", "lz-longhouse"]
	for ei: int in range(12):
		var ea := float(ei) * TAU / 12.0
		if absf(cos(ea) * (-0.89) + sin(ea) * 0.44) > 0.86:
			continue
		var ex := 155.0 + cos(ea) * 44.0
		var ez := -74.0 + sin(ea) * 32.0
		lots.append({
			"kit": "lizardmen", "key": east_keys[ei % east_keys.size()], "v": 0,
			"x": ex, "y": HALL_Y + 1.0, "z": ez, "ry": atan2(155.0 - ex, -74.0 - ez),
			"w": 15.0, "d": 14.0, "h": 9.5,
		})

	# Western Station #8 Subway & Bulwark Garrison Vault (`c = [-148, HALL_Y+1, 68]`)
	lots.append({"kit": "ancient-transit", "key": "at_subway_station", "v": 0, "x": -162.0, "y": HALL_Y + 1.0, "z": 84.0, "ry": 0.42, "w": 28.0, "d": 16.0, "h": 10.0})
	lots.append({"kit": "ancients", "key": "gantry", "v": 0, "x": -136.0, "y": HALL_Y + 1.0, "z": 92.0, "ry": -0.45, "w": 16.0, "d": 14.0, "h": 11.0})
	lots.append({"kit": "lizardmen", "key": "lz-barracks", "v": 0, "x": -128.0, "y": HALL_Y + 1.0, "z": 46.0, "ry": 2.4, "w": 18.0, "d": 16.0, "h": 8.5})
	lots.append({"kit": "lizardmen", "key": "lz-barracks", "v": 0, "x": -156.0, "y": HALL_Y + 1.0, "z": 40.0, "ry": 2.8, "w": 18.0, "d": 16.0, "h": 8.5})
	lots.append({"kit": "lizardmen", "key": "lz-seer", "v": 0, "x": -120.0, "y": HALL_Y + 1.0, "z": 66.0, "ry": -1.5, "w": 14.0, "d": 14.0, "h": 9.0})
	lots.append({"kit": "lizardmen", "key": "lz-reliquary", "v": 0, "x": -182.0, "y": HALL_Y + 1.0, "z": 62.0, "ry": 1.2, "w": 12.0, "d": 12.0, "h": 8.5})

	# Twelve `lz-fungus` dark-crop side alcoves from baked `tubes_cavern.json`
	if cavern != null and cavern.doc.get("works") is Dictionary:
		var falc: Array = (cavern.doc["works"] as Dictionary).get("fungus_alcoves", [])
		for fa_v: Variant in falc:
			var fa: Dictionary = fa_v
			lots.append({
				"kit": "lizardmen", "key": "lz-fungus", "v": 0,
				"x": float(fa["x"]), "y": float(fa["y"]), "z": float(fa["z"]), "ry": float(fa["ry"]),
				"w": 11.0, "d": 11.0, "h": 5.5,
			})
	return lots


func _place_tubes_lots(lots: Array) -> void:
	var by_kit := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var k := str(L["kit"])
		if not by_kit.has(k):
			by_kit[k] = []
		(by_kit[k] as Array).append(L)

	light_rig = KitLighting.create_rig(town_root, "TubesKitLights")
	for kid: String in by_kit.keys():
		var sub: Array = by_kit[kid]
		var city := KratorMultikitCity.new("res://data/kits", kid)
		city.enable_lighting = (kid in ["ancient-transit", "ancients"])
		for L2_v: Variant in sub:
			var L2: Dictionary = L2_v
			city.only_protos["%s:%s#0" % [kid, str(L2["key"])]] = true
		city.ensure_kit(kid)
		var root_n := city.build_plan({"lots": sub}, {})
		root_n.name = "TubesKit_" + kid
		for mi_c: Node in root_n.find_children("*", "MeshInstance3D", true, false):
			(mi_c as MeshInstance3D).layers = 3
		for mmi_c: Node in root_n.find_children("*", "MultiMeshInstance3D", true, false):
			(mmi_c as MultiMeshInstance3D).layers = 3
		town_root.add_child(root_n)
		stats["kit_lots"] += sub.size()

		for L3_v: Variant in sub:
			var L3: Dictionary = L3_v
			var px := float(L3["x"])
			var py := float(L3["y"])
			var pz := float(L3["z"])
			var ry := float(L3.get("ry", 0.0))
			if bool(L3.get("open_nest", false)):
				add_box_collider(Vector3(px, py + 3.0, pz), Vector3(7.5, 6.0, 7.5), ry)
			else:
				var lw := maxf(1.2, float(L3.get("w", 12.0)) * 0.78)
				var lh := maxf(1.8, float(L3.get("h", 7.0)))
				var ld := maxf(1.2, float(L3.get("d", 12.0)) * 0.78)
				add_box_collider(Vector3(px, py + lh * 0.5, pz), Vector3(lw, lh, ld), ry)


func _board_sw_barge() -> void:
	if watercraft_spline != null and not watercraft_spline.vessels.is_empty():
		var body: AnimatableBody3D = (watercraft_spline.vessels[0] as Dictionary).get("body")
		if body != null:
			walk_mode = true
			walker.global_position = body.global_transform * Vector3(0.0, 1.45, -5.8)
			walker.velocity = Vector3.ZERO


func _on_batch_hook(job: Dictionary) -> void:
	if bool(job.get("board_barge", false)):
		_board_sw_barge()


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		if (ev as InputEventKey).keycode == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif (ev as InputEventKey).keycode == KEY_B:
			_board_sw_barge()


func _physics_step_walker(dt: float) -> void:
	# Subterranean override: allows descending freely down into `-117.4 m` cavern halls below surface `height_at(x,z)`!
	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish := fwd * in_vec.y + rgt * in_vec.x
	var run := 1.85 if Input.is_key_pressed(KEY_SHIFT) else 1.0

	if not walk_mode:
		var fly_spd := 48.0 * run
		var up := (1.0 if Input.is_key_pressed(KEY_E) else 0.0) - (1.0 if Input.is_key_pressed(KEY_Q) else 0.0)
		var look := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		cam.global_position += (look * in_vec.y + rgt * in_vec.x + Vector3.UP * up) * fly_spd * dt
		cam.global_position.y = maxf(cam.global_position.y, HALL_Y - 12.0)
		return

	var spd := 6.5 * run
	if walker.is_on_floor():
		_vel_y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.2
	else:
		_vel_y = maxf(_vel_y - 20.0 * dt, -42.0)
	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	if walker.global_position.y < HALL_Y - 25.0:
		_place_walker(0.0, 26.0, HALL_Y + 0.45)
	cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim_layer != null:
		var h24 := float(sky.hour) if sky != null else 11.4
		sim_layer.call("step_sim", dt, h24, cam.global_position if cam != null else Vector3.ZERO)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	_elapsed += dt
	if cavern != null and cam != null:
		cavern.update_lighting(sky, cam, SURF_Y)
	var extra := "The Tubes (px 608,1547 · Pop 6,500 · 3 Vaults + 12 Fungus Tubes)\nKCavern chunks: %d · Lots: %d · Station #8 Subway & Narrows SW Slip" % [
		int(cavern.stats.get("chunks", 0)) if cavern != null else 0,
		int(stats["kit_lots"]),
	]
	_tick_shots_and_cam(dt, "THE TUBES · 6,500-Pop Subterranean City", extra)
