extends SceneTree
## Pictures of the Rift war's cargo (batch T6) and of the sim's raid drawn under the west watch fort
## (godot/krator/raid_party.gd in res://xanadu_march_post.tscn, post march-west):
##   godot --path godot --rendering-driver opengl3 -s res://tests/raid_party_shots.gd -- --out=<dir> [--cargo-only]
## (--cargo-only: the cargo and the laden beasts on flat ground, without loading the post)
const CARGO := [
	["plunder_iron_tools_bundle", 50.0], ["xw_powder_keg", 60.0], ["xw_round_shot_stack", 40.0], ["xw_arrow_sheaf", 7.5],
]
var _out := "user://shots"
var _cam: Camera3D
var _phase := 0
var _frames := 0
var _scene: Node = null
var _shots: Array = []
var _holder: Node3D
var _cargo_only := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a == "--cargo-only":
			_cargo_only = true
	DirAccess.make_dir_recursive_absolute(_out)
	_holder = Node3D.new()
	root.add_child(_holder)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	_holder.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.7, 0.0)
	sun.shadow_enabled = true
	_holder.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.40, 0.36)
	ground.material_override = gm
	_holder.add_child(ground)
	var cat := KratorItemCatalog.shared()
	for i in CARGO.size():
		var c := cat.instantiate_cargo(str(CARGO[i][0]), float(CARGO[i][1]), "none", {"bed": Vector2(1.0, 0.9), "height": 0.6})
		c.position = Vector3(-2.4 + 1.6 * float(i), 0.0, 0.0)
		_holder.add_child(c)
		print("cargo %s: %.1f kg in %d units, %.1f kg over" % [CARGO[i][0], float(CARGO[i][1]), int(c.get_meta("cargo_units", 0)), float(c.get_meta("cargo_overflow_kg", 0.0))])
	# the head of the sim's column on flat ground: the laden pack beasts, how their loads sit on their backs
	var party := KratorRaidParty.new()
	_holder.add_child(party)
	var pts := PackedVector3Array([Vector3(-12, 0, -8), Vector3(12, 0, -8)])
	var st := party.build(KratorRaidParty.load_demo(), pts, PackedVector3Array(), {"max_beasts": 6, "max_riders": 0, "no_figures": true, "start": 4.0, "speed": 0.4})
	print("flat party: ", st)
	pm.size = Vector2(60, 60)
	_cam = Camera3D.new()
	_cam.fov = 45.0
	_holder.add_child(_cam)
	_aim(Vector3(0.4, 2.0, 3.6), Vector3(0.0, 0.2, 0.0))
	_cam.make_current()


func _process(_dt: float) -> bool:
	_frames += 1
	if _phase == 0 and _frames == 20:
		_save("war_cargo")
		_aim(Vector3(-1.6, 1.0, 1.4), Vector3(-2.0, 0.15, 0.0))
	elif _phase == 0 and _frames == 30:
		_save("war_cargo_close")
		_aim(Vector3(5.0, 3.2, -1.0), Vector3(-1.0, 1.2, -8.0))
	elif _phase == 0 and _frames == 40:
		_save("raid_backs")
		if _cargo_only:
			quit(0)
			return true
		_holder.queue_free()
		var ps: PackedScene = load("res://xanadu_march_post.tscn")
		_scene = ps.instantiate()
		root.add_child(_scene)
		_phase = 1
		_frames = 0
	elif _phase == 1 and _frames == 40:
		var party: KratorRaidParty = _scene.get("raid_party")
		if party == null:
			print("no raid party in the scene")
			quit(1)
			return true
		print("raid drawn: ", party.stats)
		_cam = Camera3D.new()
		_cam.fov = 50.0
		party.add_child(_cam)
		var beasts: Array = []
		var riders: Array = []
		for e: Dictionary in party.column:
			if str(e["kind"]) == "beast":
				beasts.append(e["root"])
			elif str(e["kind"]) == "rider":
				riders.append(e["root"])
		var c := Vector3.ZERO
		for b: Node3D in beasts:
			c += b.position
		c /= maxf(1.0, float(beasts.size()))
		var laden: Node3D = null
		for b: Node3D in beasts:
			if b.get_node_or_null("Load") != null:
				laden = b
				break
		var rc := (riders[0] as Node3D).position if not riders.is_empty() else c
		_shots = [
			["raid_wide", c + Vector3(16.0, 9.0, 22.0), c],
			["raid_laden", laden.position + Vector3(3.2, 2.4, 4.2), laden.position + Vector3(0.0, 1.2, 0.0)],
			["raid_chase", rc + Vector3(-6.0, 4.0, 10.0), rc + Vector3(0.0, 1.0, 0.0)],
		]
		_phase = 2
		_frames = 0
	elif _phase == 2 and _frames % 12 == 1:
		var i := int(_frames / 12)
		if i > 0:
			_save(str(_shots[i - 1][0]))
		if i >= _shots.size():
			quit(0)
			return true
		_aim(_shots[i][1], _shots[i][2])
		_cam.make_current()
	return false


## Sets the camera's local transform (look_at needs the node inside the tree, which it is not in _initialize).
func _aim(pos: Vector3, at: Vector3) -> void:
	_cam.transform = Transform3D(Basis.looking_at(at - pos, Vector3.UP), pos)


func _save(nm: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	var p := _out + "/" + nm + ".png"
	img.save_png(p)
	print("wrote " + p)
