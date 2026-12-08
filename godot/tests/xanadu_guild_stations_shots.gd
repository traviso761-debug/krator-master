extends SceneTree
## Contact shots of the Xanadu guild and Order stations (one three-quarter view each, sun and sky), the pivots stepped
## part-way through their cycle.
##   godot --path godot -s res://tests/xanadu_guild_stations_shots.gd -- --out=<dir> [--only=<sid>]

const ITEMS := [
	["xg_goldsmith_bench_rig", Vector3(2.4, 2.0, 3.2), Vector3(-0.4, 0.7, 0.0)],
	["xg_spice_quern_rig", Vector3(2.2, 1.9, 2.8), Vector3(0.0, 0.55, 0.0)],
	["xg_drawloom_rig", Vector3(4.2, 2.6, 3.4), Vector3(-0.2, 1.1, 0.1)],
	["xg_dye_vat_rig", Vector3(3.6, 2.8, 4.4), Vector3(0.0, 1.1, 0.0)],
	["xg_prayer_wheel_lathe_rig", Vector3(2.0, 1.7, 2.6), Vector3(-0.1, 0.7, 0.0)],
	["xg_cacao_press_rig", Vector3(2.8, 2.2, 3.4), Vector3(0.0, 1.0, 0.0)],
	["xg_strongwall_assay_furnace_rig", Vector3(3.0, 2.3, 3.8), Vector3(0.0, 1.1, 0.0)],
	["viridian_tea_brick_screw_press", Vector3(2.6, 2.0, 3.2), Vector3(0.0, 0.9, 0.0)],
	["tempest_archery_butts_and_target_wheel", Vector3(4.6, 2.6, 6.4), Vector3(0.4, 1.1, -0.4)],
	["lily_opium_cake_press", Vector3(1.6, 1.6, 2.0), Vector3(0.0, 0.9, 0.0)],
]
var _out := "user://shots"
var _only := ""
var _i := 0
var _frames := 0
var _holder: Node3D
var _cam: Camera3D


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(_out)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.7, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.40, 0.36)
	ground.material_override = gm
	root.add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 50.0
	root.add_child(_cam)
	_skip()
	_show()


func _skip() -> void:
	while _only != "" and _i < ITEMS.size() and str(ITEMS[_i][0]) != _only:
		_i += 1


func _show() -> void:
	if _holder != null:
		_holder.queue_free()
	if _i >= ITEMS.size():
		return
	var it: Array = ITEMS[_i]
	_holder = KratorHeroStationRig.make(str(it[0]))
	root.add_child(_holder)
	_holder.call("trigger_interaction")
	_cam.look_at_from_position(it[1] as Vector3, it[2] as Vector3)
	_frames = 0


func _process(_dt: float) -> bool:
	if _i >= ITEMS.size():
		return true
	_frames += 1
	if _frames == 24:
		var img := root.get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [_out, str(ITEMS[_i][0])])
		print("shot ", ITEMS[_i][0])
		_i += 1
		if _only != "":
			_i = ITEMS.size()
		if _i >= ITEMS.size():
			return true
		_show()
	return false
