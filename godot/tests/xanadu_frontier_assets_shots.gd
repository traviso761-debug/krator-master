extends SceneTree
## Contact shots of the ASSETS-NEEDED A+B stations and props (one picture each, three-quarter view, sun and sky).
##   godot --path godot -s res://tests/xanadu_frontier_assets_shots.gd -- --out=<dir>

const ITEMS := [
	["station", "strongbow_nock_balloon_rig", Vector3(11.0, 6.5, 13.0), Vector3(0.0, 5.0, 0.0)],
	["station", "qiblai_oilfield_pump_and_still", Vector3(6.5, 4.0, 7.5), Vector3(0.0, 2.0, 0.0)],
	["station", "lightwall_moonglass_kiln", Vector3(4.6, 3.0, 6.0), Vector3(0.0, 1.4, 0.3)],
	["station", "frontier_barricade_toll_gate", Vector3(9.0, 5.0, 12.0), Vector3(0.0, 2.8, 0.0)],
	["station", "gihon_opal_barge_wharf_crane", Vector3(7.0, 5.0, 8.0), Vector3(0.0, 3.4, 0.4)],
	["station", "lightwall_lapidary_wheel", Vector3(1.6, 1.5, 2.0), Vector3(0.0, 0.6, 0.0)],
	["kit", "Gihon_MintQudCountingTrays", Vector3(1.4, 1.3, 1.8), Vector3(0.0, 0.45, 0.1)],
	["kit", "Marches_MatchlockArmoryRack", Vector3(1.8, 1.4, 2.4), Vector3(0.0, 0.75, 0.0)],
]
var _out := "user://shots"
var _i := 0
var _frames := 0
var _holder: Node3D
var _cam: Camera3D
var _kit: Node3D
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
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
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file("res://data/props/world/xanadu_frontier_props_kit.glb", st)
	_kit = doc.generate_scene(st)
	XaInteriorBuilder.sanitize_runtime_gltf(_kit)
	_show()


func _show() -> void:
	if _holder != null:
		_holder.queue_free()
	var it: Array = ITEMS[_i]
	if str(it[0]) == "station":
		_holder = KratorHeroStationRig.make(str(it[1]))
	else:
		_holder = Node3D.new()
		var n := _kit.find_child(str(it[1]), true, false) as Node3D
		var dup := n.duplicate() as Node3D
		dup.transform = Transform3D.IDENTITY
		_holder.add_child(dup)
	root.add_child(_holder)
	_cam.look_at_from_position(it[2] as Vector3, it[3] as Vector3)
	_frames = 0


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames == 24:
		var img := root.get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [_out, str(ITEMS[_i][1])])
		print("shot ", ITEMS[_i][1])
		_i += 1
		if _i >= ITEMS.size():
			return true
		_show()
	return false
