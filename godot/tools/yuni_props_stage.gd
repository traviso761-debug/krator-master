extends SceneTree
## GPU inspection shots of the Yuni city props (krator/yuni/yuni_props.gd; godot/tools/build_yuni_city_props.py):
##   godot --path godot --script res://tools/yuni_props_stage.gd -- --out=<dir> [--set=street|vehicle_yard|stalkers|extras]
## Lays a set's roots in a row on a ground plane under a sun (lamps lit, at dusk for the street set), then saves a wide
## shot and close shots in groups of four (<set>_wide.png, <set>_close<n>.png). The `extras` set stages a tame Stalker
## (the wild ones' rig with the Yuni collar and cell pack, krator/yuni/ytame_stalker.gd) by its cradle and patrol post,
## and the eight-ball table's balls racked and mid-break (krator/games/kpool_table.gd) on a felt bed. Not headless.

const YuniProps := preload("res://krator/yuni/yuni_props.gd")
const YTame := preload("res://krator/yuni/ytame_stalker.gd")
const KPoolTable := preload("res://krator/games/kpool_table.gd")

var out_dir := ""
var set_name := "street"
var cam: Camera3D
var shots: Array = []
var _i := -1
var _warm := 0
var _wait := 0
var pool: Node3D = null


func _init() -> void:
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--set="):
			set_name = a.trim_prefix("--set=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var dusk := set_name == "street"
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.20, 0.28, 0.45) if dusk else Color(0.32, 0.52, 0.80)
	sm.sky_horizon_color = Color(0.85, 0.55, 0.35) if dusk else Color(0.75, 0.80, 0.85)
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-12.0 if dusk else -48.0), deg_to_rad(-35.0), 0.0)
	sun.light_energy = 0.35 if dusk else 1.5
	sun.light_color = Color(1.0, 0.7, 0.5) if dusk else Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = true
	root.add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 60)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.48, 0.42, 0.34)
	gm.roughness = 0.95
	g.material_override = gm
	g.position = Vector3(60, -0.005, 0)
	root.add_child(g)
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.current = true
	root.add_child(cam)
	if set_name == "extras":
		_stage_extras()
	else:
		_stage_set()


func _stage_set() -> void:
	var roots := YuniProps.set_roots(set_name)
	var x := 0.0
	var placed: Array = []
	for r in roots:
		var rec := YuniProps.record(r)
		var bb: Array = rec.get("bbox", [0, 0, 0, 1, 1, 1])
		var w := float(bb[3]) - float(bb[0])
		var n := YuniProps.instantiate(r, true)
		if n == null:
			continue
		x += w * 0.5 + 0.6
		n.position = Vector3(x - (float(bb[0]) + float(bb[3])) * 0.5, 0.0, 0.0)
		root.add_child(n)
		placed.append({"x": x, "w": w, "h": float(bb[4])})
		x += w * 0.5 + 0.6
	var mid := x * 0.5
	shots.append({"name": set_name + "_wide", "eye": Vector3(mid, x * 0.22 + 3.0, x * 0.42 + 6.0), "at": Vector3(mid, 0.8, 0.0)})
	var k := 0
	while k < placed.size():
		var grp := placed.slice(k, k + 4)
		var x0: float = grp[0]["x"] - grp[0]["w"] * 0.5
		var x1: float = grp[-1]["x"] + grp[-1]["w"] * 0.5
		var h := 0.0
		for p in grp:
			h = maxf(h, float(p["h"]))
		var c := (x0 + x1) * 0.5
		var span := maxf(x1 - x0, h * 1.3)
		shots.append({"name": "%s_close%d" % [set_name, k / 4], "eye": Vector3(c + span * 0.2, h * 0.55 + 0.8, span * 0.95 + 1.5),
					  "at": Vector3(c, h * 0.4, 0.0)})
		k += 4


func _stage_extras() -> void:
	var cr := YuniProps.instantiate("sk_cradle__v0", true)
	cr.position = Vector3(-3.5, 0, -1.0)
	root.add_child(cr)
	var post := YuniProps.instantiate("sk_patrol_post__v0", true)
	post.position = Vector3(3.0, 0, 0.5)
	root.add_child(post)
	var s := YTame.new()
	s.setup({"id": "ts_stage", "rig": "st_blade", "armed": false, "cradle": [0, 0, 0], "route": [[0, 0, 0], [3, 0, 0]]}, true)
	s.rotation.y = deg_to_rad(30.0)
	root.add_child(s)
	var s2 := YTame.new()
	s2.setup({"id": "ts_stage_b", "rig": "st_harpooner", "armed": true, "cradle": [6.5, 0, -1.5], "route": [[6.5, 0, -1.5], [8, 0, 0]]}, true)
	s2.rotation.y = deg_to_rad(-40.0)
	root.add_child(s2)
	shots.append({"name": "extras_stalkers", "eye": Vector3(1.8, 2.6, 7.5), "at": Vector3(1.5, 1.0, 0.0)})
	shots.append({"name": "extras_stalker_close", "eye": Vector3(1.2, 2.0, 3.0), "at": Vector3(0.0, 1.1, 0.0)})
	# the pool table: a felt bed and rails, the balls racked, then after the break
	var base := Node3D.new()
	base.position = Vector3(40, 0, 0)
	root.add_child(base)
	var bed := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.54 + 0.32, 0.8, 1.27 + 0.32)
	bed.mesh = bm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.32, 0.16, 0.08)
	bed.material_override = wm
	bed.position = Vector3(0, 0.4, 0)
	base.add_child(bed)
	var felt := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(2.54, 0.01, 1.27)
	felt.mesh = fm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.05, 0.32, 0.16)
	fmat.roughness = 0.9
	felt.material_override = fmat
	felt.position = Vector3(0, 0.805, 0)
	base.add_child(felt)
	pool = KPoolTable.new()
	pool.setup({"pos": [0.0, 0.81, 0.0], "yaw": 0.0}, 3)
	base.add_child(pool)
	shots.append({"name": "extras_pool_rack", "eye": Vector3(40 - 1.9, 1.9, 1.3), "at": Vector3(40 + 0.3, 0.8, 0.0), "pool": "rack"})
	shots.append({"name": "extras_pool_break", "eye": Vector3(40 - 1.9, 1.9, 1.3), "at": Vector3(40 + 0.3, 0.8, 0.0), "pool": "break"})


func _process(_dt: float) -> bool:
	if _warm < 12:
		_warm += 1
		if _warm == 12:
			_next()
		return false
	_wait -= 1
	if _wait <= 0:
		var j: Dictionary = shots[_i]
		var img := root.get_viewport().get_texture().get_image()
		var p := out_dir.path_join(str(j["name"]) + ".png")
		img.save_png(p)
		print("YUNI_PROPS_SHOT_OK ", p)
		_next()
	return false


func _next() -> void:
	_i += 1
	if _i >= shots.size():
		quit(0)
		return
	var j: Dictionary = shots[_i]
	if j.get("pool", "") == "break" and pool != null:
		var g = pool.game
		var s: Dictionary = g.ai_shot()
		g.shoot(float(s["angle"]), float(s["power"]))
		for k in 50:
			g.step(1.0 / 60.0)
		pool._sync()
	cam.look_at_from_position(j["eye"], j["at"], Vector3.UP)
	_wait = 6
