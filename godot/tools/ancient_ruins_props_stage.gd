extends SceneTree
## The test stage for the Ancient ruins' props (`godot/tools/build_ancient_ruins_props.py`, `res://krator/ruin_props.gd`).
## Lays a set's pieces out as the rooms they dress (a command room, a magazine and hangar bay, the last lane on the
## minefield's neck) under Vulkan Forward+, then frames every root alone, and writes a PNG for each shot.
##   xvfb-run -a godot --path godot -s res://tools/ancient_ruins_props_stage.gd -- --set=gun_prow --out-dir=/tmp/shots
## Flags: --only=rooms|pieces, --piece=<root> (one piece's shot), --roots=<root>,<root> (those pieces' shots).

const RuinProps := preload("res://krator/ruin_props.gd")

var out_dir := ""
var set_name := "gun_prow"
var only := ""
var some_roots := PackedStringArray()   # --roots=a,b: only these pieces' shots
var one_piece := ""
var stage: Node3D
var cam: Camera3D
var cur: Node3D
var env: Environment
var sun: DirectionalLight3D
var shots: Array = []
var idx := 0
var wait := 0
var lib_root := ""
var _mats: Dictionary = {}


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw)
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=")
		elif a.begins_with("--set="):
			set_name = a.trim_prefix("--set=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=")
		elif a.begins_with("--piece="):
			one_piece = a.trim_prefix("--piece=")
		elif a.begins_with("--roots="):
			some_roots = PackedStringArray(a.trim_prefix("--roots=").split(","))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://ruin_props_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	lib_root = ProjectSettings.globalize_path("res://").path_join("../core/materials/library")
	var n := RuinProps.load_set(set_name)
	print("[stage] %s: %d roots loaded" % [set_name, n])

	stage = Node3D.new()
	root.add_child(stage)
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.30, 0.42, 0.62)
	psm.sky_horizon_color = Color(0.66, 0.64, 0.60)
	psm.ground_horizon_color = Color(0.40, 0.36, 0.32)
	psm.ground_bottom_color = Color(0.16, 0.14, 0.12)
	sky.sky_material = psm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 0.8
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.35
	we.environment = env
	stage.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 28.0, 0.0)
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	stage.add_child(sun)
	cam = Camera3D.new()
	cam.current = true
	stage.add_child(cam)

	if only != "pieces" and one_piece == "":
		for r in _rooms():
			shots.append(r)
	if only != "rooms":
		var roots: PackedStringArray = RuinProps.set_roots(set_name) if one_piece == "" else PackedStringArray([one_piece])
		if some_roots.size() > 0:
			roots = some_roots
		for rn in roots:
			shots.append({"kind": "piece", "root": rn, "label": "piece_" + rn})


# --- materials from the library (the room's floor and walls) ---------------------------------------------------
func _lib_mat(lib_id: String, tile: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var k := "%s|%f" % [lib_id, tile]
	if _mats.has(k):
		return _mats[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var dir := lib_root.path_join(lib_id)
	for pair in [["albedo", "albedo_texture"], ["normal", "normal_texture"], ["roughness", "roughness_texture"]]:
		for ext in [".jpg", ".png"]:
			var p: String = dir.path_join(String(pair[0]) + ext)
			if FileAccess.file_exists(p):
				var img := Image.load_from_file(p)
				if img != null and img.get_width() > 16:
					img.generate_mipmaps()
					m.set(String(pair[1]), ImageTexture.create_from_image(img))
				break
	if m.normal_texture != null:
		m.normal_enabled = true
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / tile
	_mats[k] = m
	return m


func _slab(size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	cur.add_child(mi)


func _put(root_name: String, pos: Vector3, yaw_deg: float = 0.0) -> Node3D:
	var n := RuinProps.instantiate(root_name)
	if n == null:
		push_warning("[stage] missing root " + root_name)
		return null
	n.position = pos
	n.rotation.y = deg_to_rad(yaw_deg)
	cur.add_child(n)
	return n


func _wall_z(root_name: String, wall_z: float) -> float:
	var dims: Array = RuinProps.record(root_name).get("dims", [1, 1, 1])
	return wall_z + float(dims[1]) * 0.5


func _rooms() -> Array:
	if set_name == "gun_prow":
		return [
			{"kind": "room", "room": "command", "label": "room_01_command",
			 "eye": Vector3(3.4, 2.5, 4.6), "at": Vector3(-0.2, 0.9, -1.4), "fov": 50.0},
			{"kind": "room", "room": "command", "label": "room_02_command_desk",
			 "eye": Vector3(-0.9, 1.75, -0.6), "at": Vector3(-0.6, 1.0, -2.9), "fov": 52.0},
			{"kind": "room", "room": "magazine", "label": "room_03_magazine_hangar",
			 "eye": Vector3(0.6, 2.8, 6.4), "at": Vector3(0.2, 1.1, -1.6), "fov": 58.0},
			{"kind": "room", "room": "magazine", "label": "room_04_racks_hoist",
			 "eye": Vector3(-1.6, 1.7, 1.6), "at": Vector3(-2.6, 1.0, -2.6), "fov": 55.0},
			{"kind": "room", "room": "lane", "label": "room_05_last_lane",
			 "eye": Vector3(-2.6, 1.6, 3.6), "at": Vector3(0.6, 0.3, -0.4), "fov": 50.0},
			{"kind": "room", "room": "lane", "label": "room_06_remains_close",
			 "eye": Vector3(1.6, 1.1, 1.4), "at": Vector3(0.6, 0.1, -0.2), "fov": 50.0},
		]
	if set_name == "stack":
		return [
			{"kind": "room", "room": "sump", "label": "room_01_sump", "eye": Vector3(3.8, 2.6, 4.4), "at": Vector3(-0.4, 1.0, -1.4), "fov": 55.0},
			{"kind": "room", "room": "sump", "label": "room_02_delvers_camp", "eye": Vector3(1.0, 1.5, 2.8), "at": Vector3(3.2, 0.3, 0.6), "fov": 52.0},
		]
	if set_name == "kennels":
		return [
			{"kind": "room", "room": "raid", "label": "room_01_raided_caravan", "eye": Vector3(-3.6, 2.2, 4.6), "at": Vector3(0.4, 0.5, 0.0), "fov": 50.0},
			{"kind": "room", "room": "raid", "label": "room_02_beast", "eye": Vector3(2.8, 1.4, 2.6), "at": Vector3(1.4, 0.2, -0.4), "fov": 48.0},
			{"kind": "room", "room": "depot", "label": "room_03_charging_depot", "eye": Vector3(3.2, 2.5, 4.4), "at": Vector3(-0.6, 1.0, -1.6), "fov": 56.0},
		]
	if set_name == "bowl":
		return [
			{"kind": "room", "room": "track", "label": "room_01_tracking_room", "eye": Vector3(2.8, 2.3, 3.6), "at": Vector3(-0.2, 1.0, -1.4), "fov": 54.0},
			{"kind": "room", "room": "cordon", "label": "room_02_cordon", "eye": Vector3(-1.2, 1.8, 5.6), "at": Vector3(0.6, 0.8, 0.0), "fov": 52.0},
			{"kind": "room", "room": "cordon", "label": "room_03_cordon_watch", "eye": Vector3(4.6, 1.6, 2.6), "at": Vector3(2.8, 0.8, -1.6), "fov": 50.0},
		]
	if set_name == "nowt":
		return [
			{"kind": "room", "room": "clean", "label": "room_01_clean_room", "eye": Vector3(3.6, 2.4, 4.2), "at": Vector3(-0.6, 1.1, -1.4), "fov": 56.0},
			{"kind": "room", "room": "clean", "label": "room_02_grow_tanks", "eye": Vector3(-1.0, 1.6, 1.8), "at": Vector3(1.6, 1.1, -1.6), "fov": 52.0},
			{"kind": "room", "room": "beam", "label": "room_03_beam_hall", "eye": Vector3(1.6, 1.7, 5.2), "at": Vector3(-0.2, 0.8, -1.0), "fov": 50.0},
		]
	if set_name == "tether":
		return [
			{"kind": "room", "room": "vault", "label": "room_01_capacitor_vault", "eye": Vector3(3.4, 2.6, 4.8), "at": Vector3(-0.6, 1.2, -1.6), "fov": 56.0},
			{"kind": "room", "room": "vault", "label": "room_02_rocket_racks", "eye": Vector3(-1.0, 1.7, 1.4), "at": Vector3(-3.4, 1.0, -2.6), "fov": 54.0},
		]
	if set_name == "longminute":
		return [
			{"kind": "room", "room": "clock", "label": "room_01_clock_room", "eye": Vector3(2.6, 2.2, 3.6), "at": Vector3(-0.4, 1.0, -1.6), "fov": 54.0},
			{"kind": "room", "room": "leat", "label": "room_02_wheel_winch", "eye": Vector3(-3.0, 2.0, 4.0), "at": Vector3(0.4, 0.6, -0.2), "fov": 50.0},
		]
	return []


func _build_room(room: String) -> void:
	var floor_mat := _lib_mat("concrete.ancient", 2.4, Color(0.78, 0.78, 0.76))
	var wall_mat := _lib_mat("metal.ancient.white", 2.0, Color(0.80, 0.80, 0.78))
	if room == "command":
		sun.light_energy = 0.0
		env.ambient_light_energy = 0.22
		_slab(Vector3(9.0, 0.1, 8.0), Vector3(0, -0.05, 0), floor_mat)
		_slab(Vector3(9.0, 3.6, 0.2), Vector3(0, 1.8, -3.1), wall_mat)
		_slab(Vector3(0.2, 3.6, 8.0), Vector3(-4.5, 1.8, 0), wall_mat)
		_slab(Vector3(9.0, 0.2, 8.0), Vector3(0, 3.7, 0), wall_mat)
		_put("anr_console_bank__v1", Vector3(-1.25, 0, _wall_z("anr_console_bank__v1", -3.0)))
		_put("anr_console_bank__v2", Vector3(1.25, 0, _wall_z("anr_console_bank__v2", -3.0)))
		_put("anr_console_bank__v0", Vector3(-4.4 + 0.45, 0, -0.6), 90.0)
		_put("anr_operator_seat__v0", Vector3(-1.5, 0, -1.75), 170.0)
		_put("anr_operator_seat__v0", Vector3(-0.6, 0, -1.9), 200.0)
		_put("anr_operator_seat__v1", Vector3(2.4, 0, -1.4), 30.0)
		_put("anr_plot_table__v0", Vector3(0.6, 0, 0.6), 0.0)
		_put("anr_hazard_placard__v0", Vector3(3.4, 1.4, _wall_z("anr_hazard_placard__v0", -3.0)))
		_put("anr_hazard_placard__v1", Vector3(-4.4 + 0.02, 1.4, 2.0), 90.0)
		for p in [Vector3(-2.5, 3.4, -1.0), Vector3(1.5, 3.4, -1.0), Vector3(0.6, 3.4, 1.8)]:
			var o := OmniLight3D.new()
			o.position = p
			o.light_color = Color(0.86, 0.92, 1.0)
			o.light_energy = 1.4
			o.omni_range = 6.0
			o.shadow_enabled = true
			cur.add_child(o)
	elif room == "magazine":
		sun.light_energy = 0.0
		env.ambient_light_energy = 0.22
		_slab(Vector3(12.0, 0.1, 9.0), Vector3(0, -0.05, 0), floor_mat)
		_slab(Vector3(12.0, 4.0, 0.2), Vector3(0, 2.0, -3.1), wall_mat)
		_slab(Vector3(0.2, 4.0, 9.0), Vector3(-6.0, 2.0, 0), wall_mat)
		_slab(Vector3(0.2, 4.0, 9.0), Vector3(6.0, 2.0, 0), wall_mat)
		_slab(Vector3(12.0, 0.2, 9.0), Vector3(0, 4.1, 0), wall_mat)
		_put("anr_shell_rack__v0", Vector3(-4.6, 0, _wall_z("anr_shell_rack__v0", -3.0)))
		_put("anr_shell_rack__v1", Vector3(-2.5, 0, _wall_z("anr_shell_rack__v1", -3.0)))
		_put("anr_ammo_hoist__v0", Vector3(-0.85, 0, _wall_z("anr_ammo_hoist__v0", -3.0)))
		_put("anr_hazard_placard__v0", Vector3(-0.85, 3.2, _wall_z("anr_hazard_placard__v0", -3.0)))
		_put("anr_wasp_cradle__v0", Vector3(0.75, 0, _wall_z("anr_wasp_cradle__v0", -3.0)))
		_put("anr_wasp_cradle__v1", Vector3(2.25, 0, _wall_z("anr_wasp_cradle__v1", -3.0)))
		_put("anr_mender_dock__v0", Vector3(3.95, 0, _wall_z("anr_mender_dock__v0", -3.0)))
		_put("anr_tool_bench__v0", Vector3(5.9 - 0.425, 0, 0.2), -90.0)
		_put("anr_cable_tray__v0", Vector3(-5.9 + 0.2, 0, 0.0), 90.0)
		_put("anr_parts_bin__v0", Vector3(3.6, 0, 1.4), -20.0)
		_put("anr_parts_bin__v1", Vector3(2.0, 0, 2.2), 10.0)
		_put("anr_cable_drum__v0", Vector3(-3.4, 0, 1.6), 30.0)
		_put("anr_mender_dock__v1", Vector3(-1.0, 0, 2.6), 160.0)
		for p in [Vector3(-3.5, 3.8, -1.0), Vector3(0.0, 3.8, -1.0), Vector3(3.5, 3.8, -1.0), Vector3(0.0, 3.8, 2.5)]:
			var o := OmniLight3D.new()
			o.position = p
			o.light_color = Color(1.0, 0.92, 0.80)
			o.light_energy = 1.3
			o.omni_range = 6.5
			o.shadow_enabled = true
			cur.add_child(o)
	elif room == "lane":
		sun.light_energy = 1.7
		env.ambient_light_energy = 0.65
		_slab(Vector3(30.0, 0.1, 30.0), Vector3(0, -0.05, 0), _lib_mat("ground.dirt", 2.0, Color(0.85, 0.80, 0.74)))
		_put("anr_warning_post__v0", Vector3(-2.2, 0, -1.6), 10.0)
		_put("anr_warning_post__v2", Vector3(-2.4, 0, 1.6), -20.0)
		var stakes := [[-0.8, -0.3, 0], [0.2, -0.1, 0], [1.2, 0.2, 0], [2.1, 0.35, 0], [2.9, 0.55, 1]]
		for s in stakes:
			_put("dv_mine_marker__v%d" % int(s[2]), Vector3(float(s[0]), 0, float(s[1])), float(s[0]) * 40.0)
		_put("dv_remains__v0", Vector3(1.0, 0, 1.2), 160.0)
		_put("dv_pack__v1", Vector3(2.4, 0, 1.7), -20.0)
		_put("anr_shell_casings__v0", Vector3(-1.6, 0, 3.2), 0.0)
		_put("anr_sentry_hopper__v0", Vector3(4.2, 0, -1.4), -50.0)
		_put("dv_pack__v0", Vector3(5.0, 0, 1.0), 40.0)

	elif room == "sump":
		_shut(9.0, 9.0, 3.6, floor_mat, _lib_mat("concrete.ancient", 2.4, Color(0.62, 0.62, 0.6)))
		_put("anr_fan_panel__v0", Vector3(-3.0, 0, _wall_z("anr_fan_panel__v0", -3.0)))
		_put("anr_valve_manifold__v0", Vector3(-0.6, 0, _wall_z("anr_valve_manifold__v0", -3.0)))
		_put("anr_hazard_placard__v4", Vector3(1.0, 1.5, _wall_z("anr_hazard_placard__v4", -3.0)))
		_put("anr_console_bank__v2", Vector3(2.8, 0, _wall_z("anr_console_bank__v2", -3.0)))
		_put("anr_pump_set__v0", Vector3(-0.8, 0, -1.6))
		_put("anr_cable_tray__v0", Vector3(-4.3 + 0.2, 0, 0.4), 90.0)
		_put("anr_parts_bin__v1", Vector3(-2.6, 0, 1.2), 20.0)
		_put("dv_brazier__v1", Vector3(3.2, 0, 0.8))
		_put("dv_bedroll__v0", Vector3(3.6, 0, 1.9), 80.0)
		_put("dv_pack__v0", Vector3(2.2, 0, 1.6), -30.0)
		_put("dv_remains__v0", Vector3(3.0, 0, -0.9), 200.0)
		_lamps([Vector3(-2.5, 3.3, -1.2), Vector3(1.5, 3.3, -1.0), Vector3(2.8, 3.3, 1.8)], Color(1.0, 0.88, 0.72), 1.2, 6.0)
	elif room == "raid" or room == "lane_open" or room == "cordon" or room == "leat":
		sun.light_energy = 1.7
		env.ambient_light_energy = 0.65
		_slab(Vector3(30.0, 0.1, 30.0), Vector3(0, -0.05, 0), _lib_mat("ground.dirt", 2.0, Color(0.85, 0.80, 0.74)))
		if room == "raid":
			_put("dv_wreck_cart__v0", Vector3(0.0, 0, -0.2), 20.0)
			_put("dv_beast_bones__v0", Vector3(1.6, 0, -0.6), -70.0)
			_put("dv_remains__v0", Vector3(-1.6, 0, 1.4), 40.0)
			_put("dv_remains__v1", Vector3(-2.8, 0, -1.2), -10.0)
			_put("dv_pack__v1", Vector3(1.2, 0, 1.6), 30.0)
			_put("anr_warning_post__v1", Vector3(-4.6, 0, -2.4), 20.0)
		elif room == "cordon":
			for i in 3:
				var x := -2.04 + 4.08 * i - 2.04
				_put("dv_cordon_seal__v0", Vector3(x, 0, 0.0))
				if i < 2:
					_put("dv_cordon_rope__v0", Vector3(x + 2.04, 0, 0.0))
			_put("dv_lectern__v0", Vector3(1.6, 0, 1.0), 200.0)
			_put("dv_watch_shelter__v0", Vector3(3.0, 0, -2.2), 0.0)
			_put("dv_brazier__v0", Vector3(0.9, 0, -1.4))
			_put("dv_bedroll__v0", Vector3(3.4, 0, -2.4), 0.0)
			_put("dv_pack__v0", Vector3(4.1, 0, -1.4), -50.0)
		elif room == "leat":
			_put("anr_hand_winch__v0", Vector3(0.2, 0, -0.4), 15.0)
			_put("dv_cordon_seal__v0", Vector3(-1.6, 0, 0.8))
			_put("dv_lectern__v0", Vector3(-2.4, 0, 0.4), 110.0)
			_put("dv_brazier__v0", Vector3(2.0, 0, 1.0))
			_put("dv_bedroll__v0", Vector3(2.4, 0, 2.0), 10.0)
			_put("dv_remains__v0", Vector3(-2.6, 0, -1.2), 60.0)
	elif room == "depot":
		_shut(10.0, 9.0, 3.8, floor_mat, wall_mat)
		for i in 3:
			_put("anr_mender_dock__v%d" % (i % 2), Vector3(-3.0 + i * 1.9, 0, _wall_z("anr_mender_dock__v0", -3.0)))
		_put("anr_hazard_placard__v1", Vector3(2.8, 1.6, _wall_z("anr_hazard_placard__v1", -3.0)))
		_put("anr_cable_tray__v0", Vector3(-4.8 + 0.2, 0, 0.0), 90.0)
		_put("anr_cable_drum__v0", Vector3(1.4, 0, 0.8), 30.0)
		_put("anr_parts_bin__v0", Vector3(-1.8, 0, 1.0), -15.0)
		_put("anr_parts_bin__v1", Vector3(3.2, 0, 1.6), 20.0)
		_put("dv_remains__v1", Vector3(0.0, 0, 2.2), 120.0)
		_lamps([Vector3(-2.5, 3.5, -1.0), Vector3(1.5, 3.5, -1.0), Vector3(0.0, 3.5, 2.0)], Color(0.86, 0.92, 1.0), 1.3, 6.0)
	elif room == "track":
		_shut(9.0, 8.0, 3.6, floor_mat, wall_mat)
		_put("anr_tracking_desk__v0", Vector3(-0.4, 0, -1.0))
		_put("anr_operator_seat__v0", Vector3(-0.4, 0, -0.1), 180.0)
		_put("anr_console_bank__v0", Vector3(2.6, 0, _wall_z("anr_console_bank__v0", -3.0)))
		_put("anr_console_bank__v2", Vector3(-4.5 + 0.45, 0, -0.4), 90.0)
		_put("anr_ceiling_fall__v0", Vector3(2.4, 0, 0.8), 30.0)
		_put("anr_hazard_placard__v2", Vector3(0.6, 1.6, _wall_z("anr_hazard_placard__v2", -3.0)))
		_put("anr_operator_seat__v1", Vector3(1.2, 0, 1.6), 60.0)
		_lamps([Vector3(-2.0, 3.3, -0.6), Vector3(1.6, 3.3, 1.4)], Color(0.86, 0.92, 1.0), 1.0, 6.0)
	elif room == "clean":
		_shut(10.0, 8.0, 3.4, floor_mat, wall_mat)
		_put("anr_air_shower__v0", Vector3(-3.6, 0, 1.0), 90.0)
		_put("anr_gowning_bench__v0", Vector3(-2.2, 0, _wall_z("anr_gowning_bench__v0", -3.0)))
		_put("anr_cutting_bench__v0", Vector3(0.4, 0, _wall_z("anr_cutting_bench__v0", -3.0)))
		_put("anr_cutting_bench__v1", Vector3(2.4, 0, _wall_z("anr_cutting_bench__v1", -3.0)))
		_put("anr_grow_tank__v0", Vector3(1.0, 0, -0.6))
		_put("anr_grow_tank__v0", Vector3(2.4, 0, -0.4))
		_put("anr_grow_tank__v1", Vector3(3.6, 0, 0.4), -40.0)
		_put("anr_parts_bin__v0", Vector3(-0.8, 0, 1.4), 15.0)
		_lamps([Vector3(-2.0, 3.1, -0.8), Vector3(1.8, 3.1, -0.8), Vector3(0.0, 3.1, 2.0)], Color(0.92, 0.96, 1.0), 1.2, 6.0)
	elif room == "beam":
		_shut(8.0, 10.0, 3.4, floor_mat, wall_mat)
		sun.light_energy = 0.0
		for z in [-2.4, -0.2, 2.0]:
			_put("anr_prism_stand__v0", Vector3(-1.4 if z < 0 else 1.2, 0, z), 0.0 if z < 0 else 180.0)
		_put("anr_hazard_placard__v3", Vector3(-1.2, 1.5, _wall_z("anr_hazard_placard__v3", -3.0)))
		_put("dv_remains__v2", Vector3(0.2, 0, 0.8), 70.0)
		_put("dv_pack__v1", Vector3(1.4, 0, -0.6), 120.0)
		_put("anr_tool_bench__v0", Vector3(2.6, 0, _wall_z("anr_tool_bench__v0", -3.0)))
		_lamps([Vector3(-1.5, 3.1, -1.0), Vector3(1.5, 3.1, 1.6)], Color(0.92, 0.96, 1.0), 0.9, 6.0)
	elif room == "vault":
		_shut(11.0, 9.0, 3.8, floor_mat, _lib_mat("concrete.ancient", 2.4, Color(0.62, 0.62, 0.6)))
		_put("anr_rocket_rack__v0", Vector3(-4.0, 0, _wall_z("anr_rocket_rack__v0", -3.0)))
		_put("anr_rocket_rack__v1", Vector3(-1.9, 0, _wall_z("anr_rocket_rack__v1", -3.0)))
		_put("anr_capacitor_bank__v0", Vector3(0.2, 0, _wall_z("anr_capacitor_bank__v0", -3.0)))
		_put("anr_capacitor_bank__v0", Vector3(2.0, 0, _wall_z("anr_capacitor_bank__v0", -3.0)))
		_put("anr_capacitor_bank__v1", Vector3(3.8, 0, _wall_z("anr_capacitor_bank__v1", -3.0)))
		_put("anr_hazard_placard__v1", Vector3(1.1, 2.9, _wall_z("anr_hazard_placard__v1", -3.0)))
		_put("anr_console_bank__v1", Vector3(5.4 - 0.45, 0, 0.6), -90.0)
		_put("anr_cable_drum__v0", Vector3(-2.6, 0, 1.2), 20.0)
		_put("dv_remains__v2", Vector3(1.6, 0, 0.6), 30.0)
		_put("dv_pack__v1", Vector3(0.0, 0, 1.6), 0.0)
		_lamps([Vector3(-3.0, 3.5, -1.0), Vector3(1.5, 3.5, -1.0), Vector3(0.5, 3.5, 2.2)], Color(0.86, 0.92, 1.0), 1.2, 6.0)
	elif room == "clock":
		_shut(9.0, 8.0, 3.4, floor_mat, wall_mat)
		_put("anr_clock_rack__v0", Vector3(-2.6, 0, _wall_z("anr_clock_rack__v0", -3.0)))
		_put("anr_clock_rack__v0", Vector3(-1.2, 0, _wall_z("anr_clock_rack__v0", -3.0)))
		_put("anr_clock_rack__v1", Vector3(0.2, 0, _wall_z("anr_clock_rack__v1", -3.0)))
		_put("anr_console_bank__v1", Vector3(2.4, 0, _wall_z("anr_console_bank__v1", -3.0)))
		_put("anr_operator_seat__v0", Vector3(2.2, 0, -1.6), 190.0)
		_put("dv_cordon_seal__v0", Vector3(-0.6, 0, 1.2))
		_put("dv_lectern__v0", Vector3(0.4, 0, 1.6), 200.0)
		_lamps([Vector3(-1.8, 3.1, -0.8), Vector3(1.8, 3.1, 0.6)], Color(1.0, 0.9, 0.78), 1.1, 6.0)

func _shut(w: float, d: float, h: float, floor_mat: Material, wall_mat: Material) -> void:
	# a shut room: floor, back wall at z = -3.0, left wall, ceiling; lit by its lamps only
	sun.light_energy = 0.0
	env.ambient_light_energy = 0.22
	_slab(Vector3(w, 0.1, d), Vector3(0, -0.05, 0), floor_mat)
	_slab(Vector3(w, h, 0.2), Vector3(0, h * 0.5, -3.1), wall_mat)
	_slab(Vector3(0.2, h, d), Vector3(-w * 0.5, h * 0.5, 0), wall_mat)
	_slab(Vector3(0.2, h, d), Vector3(w * 0.5, h * 0.5, 0), wall_mat)
	_slab(Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0), wall_mat)


func _lamps(points: Array, col: Color, energy: float, rng: float) -> void:
	for p in points:
		var o := OmniLight3D.new()
		o.position = p
		o.light_color = col
		o.light_energy = energy
		o.omni_range = rng
		o.shadow_enabled = true
		cur.add_child(o)


func _frame(n: Node3D, yaw_deg: float = 34.0, pitch_deg: float = 20.0) -> void:
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := -bmin
	var meshes: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		meshes.append(n)
	for c in meshes:
		var mi := c as MeshInstance3D
		var ab := mi.get_aabb()
		var xf := mi.global_transform
		for ix in 2:
			for iy in 2:
				for iz in 2:
					var p := xf * (ab.position + Vector3(ab.size.x * ix, ab.size.y * iy, ab.size.z * iz))
					bmin = bmin.min(p)
					bmax = bmax.max(p)
	var ctr := (bmin + bmax) * 0.5
	var rad := (bmax - bmin).length() * 0.5
	cam.fov = 34.0
	var dist := rad / sin(deg_to_rad(cam.fov * 0.5)) * 1.02
	var yaw := deg_to_rad(yaw_deg)
	var pit := deg_to_rad(pitch_deg)
	var dir := Vector3(sin(yaw) * cos(pit), sin(pit), cos(yaw) * cos(pit))
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _setup(s: Dictionary) -> void:
	if cur != null:
		stage.remove_child(cur)
		cur.queue_free()
	cur = Node3D.new()
	stage.add_child(cur)
	if String(s["kind"]) == "room":
		DisplayServer.window_set_size(Vector2i(1600, 1000))
		root.content_scale_size = Vector2i(1600, 1000)
		_build_room(String(s["room"]))
		cam.fov = float(s.get("fov", 50.0))
		cam.look_at_from_position(s["eye"], s["at"], Vector3.UP)
	else:
		DisplayServer.window_set_size(Vector2i(900, 700))
		root.content_scale_size = Vector2i(900, 700)
		sun.light_energy = 1.5
		env.ambient_light_energy = 0.6
		_slab(Vector3(12.0, 0.1, 12.0), Vector3(0, -0.05, 0), _lib_mat("concrete.ancient", 2.4, Color(0.6, 0.6, 0.58)))
		var n := _put(String(s["root"]), Vector3.ZERO)
		if n != null:
			var rec := RuinProps.record(String(s["root"]))
			if String(rec.get("anchor", "")) == "wall":
				var dims: Array = rec.get("dims", [1, 1, 1])
				_slab(Vector3(float(dims[0]) + 1.2, float(dims[2]) + 0.6, 0.1), Vector3(0, (float(dims[2]) + 0.6) * 0.5, -float(dims[1]) * 0.5 - 0.05),
					_lib_mat("metal.ancient.white", 2.0, Color(0.7, 0.7, 0.68)))
			_frame(n)


func _process(_dt: float) -> bool:
	if idx >= shots.size():
		print("[stage] done: %d shots in %s" % [shots.size(), out_dir])
		return true
	var s: Dictionary = shots[idx]
	if wait == 0:
		_setup(s)
	wait += 1
	if wait < 8:
		return false
	var img := root.get_texture().get_image()
	var p := out_dir.path_join(String(s["label"]) + ".png")
	img.save_png(p)
	print("[stage] wrote ", p)
	idx += 1
	wait = 0
	return false
