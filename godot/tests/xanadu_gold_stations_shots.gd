extends SceneTree
## Contact shots of the gold set's stations (settlements/xanadu/GOLD-PROPS-SCOPE.md; godot/tools/build_xanadu_gold_stations.py),
## one three-quarter view each under sun and sky, the pivots stepped part-way through their cycle; the stamp battery also
## close on its cams and stamps.
##   godot --path godot -s res://tests/xanadu_gold_stations_shots.gd -- --out=<dir> [--only=<sid>[,<sid>...]]

const ITEMS := [
	["xau_stamp_battery_rig", Vector3(6.2, 4.2, 7.4), Vector3(1.2, 2.2, -0.4)],
	["xau_stamp_battery_rig", Vector3(1.6, 3.2, -2.6), Vector3(0.0, 2.6, -0.2), "cams"],
	["xau_stamp_battery_rig", Vector3(1.1, 1.9, 2.1), Vector3(0.0, 1.1, 0.0), "mortar"],
	["xau_horse_whim_hoist", Vector3(10.0, 6.0, 11.0), Vector3(0.0, 2.0, -2.5)],
	["xau_adit_ventilation_bellows", Vector3(3.6, 2.4, 4.2), Vector3(0.0, 1.0, -0.6)],
	["xau_rag_and_chain_pump", Vector3(2.6, 2.2, 3.0), Vector3(0.0, 1.0, 0.0)],
	["xau_arrastra", Vector3(6.0, 4.4, 6.8), Vector3(0.0, 0.5, 0.0)],
	["xau_rocker_cradle", Vector3(2.0, 1.8, 2.4), Vector3(0.0, 0.6, 0.0)],
	["xau_long_tom", Vector3(4.2, 2.6, 4.6), Vector3(0.0, 0.6, 0.0)],
	["xau_crucible_tilting_furnace", Vector3(3.0, 2.3, 3.6), Vector3(0.0, 0.9, 0.0)],
	["xau_parting_still", Vector3(2.8, 2.4, 3.4), Vector3(0.0, 1.1, 0.0)],
	["xau_cementation_kiln", Vector3(3.2, 2.4, 3.8), Vector3(0.0, 0.9, 0.0)],
	["xau_sultans_assay_balance_case", Vector3(1.6, 1.8, 2.0), Vector3(0.0, 1.2, 0.0)],
	["xau_mint_rolling_mill", Vector3(2.4, 2.0, 2.8), Vector3(0.0, 0.9, 0.0)],
	["xau_mint_blank_cutter", Vector3(2.0, 2.0, 2.4), Vector3(0.0, 1.1, 0.0)],
	["xau_mint_annealing_furnace", Vector3(2.8, 2.2, 3.4), Vector3(0.0, 1.0, 0.0)],
	["xau_mint_blanching_vats", Vector3(3.2, 2.6, 3.8), Vector3(0.0, 0.9, 0.0)],
	["xau_goldbeaters_block", Vector3(2.0, 1.8, 2.4), Vector3(0.0, 0.6, 0.0)],
	["xau_wire_draw_bench", Vector3(2.6, 2.0, 3.2), Vector3(0.0, 0.8, 0.0)],
	["xau_gilders_roof_scaffold", Vector3(9.5, 7.5, 12.0), Vector3(0.0, 4.6, 0.0)],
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
	while _i < ITEMS.size() and not FileAccess.file_exists(str(KratorHeroStationRig.STATION_SPECS.get(str(ITEMS[_i][0]), {}).get("glb_path", ""))) \
			or (_only != "" and _i < ITEMS.size() and not (str(ITEMS[_i][0]) in _only.split(","))):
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
		var it: Array = ITEMS[_i]
		img.save_png("%s/%s%s.png" % [_out, str(it[0]), ("_" + str(it[3])) if it.size() > 3 else ""])
		print("shot ", ITEMS[_i][0])
		_i += 1
		_skip()
		if _i >= ITEMS.size():
			return true
		_show()
	return false
