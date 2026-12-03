extends SceneTree
## The crowd's far mesh beside the full figure (krator/character/kchar_far.gd), for the eye. Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/perf/far_compare_shots.gd
## Four Dasri three times: of each three the left is the full figure, the middle the same person on the middle meshes
## (kchar_mid.gd), the right as a far mesh. Close views of one person (front, and one from behind), then all four from
## 10 m (where the middle mesh would come in), 16 m and 22 m (where the far mesh does). FAR_SHOT: the path stem.

var full: Node3D = null
var far: Node3D = null
var mid: Node3D = null
const KCharMid := preload("res://krator/character/kchar_mid.gd")
var cam: Camera3D = null
var f := 0
var shot := 0
## each view: the camera's distance, and which person (-1: all four)
const VIEWS := [[3.4, 0], [3.4, 1], [3.4, 3], [-3.4, 1], [10.0, -1], [16.0, -1], [22.0, -1]]


func _crowd(far_d: float) -> Node3D:
	var c: Node3D = KratorSimCrowd.new()
	c.set("external_sim_driven", true)
	c.set("cloth_hero_dist", 0.0)
	c.set("far_mesh_dist", far_d)
	var specs: Array[Dictionary] = []
	for i in range(4):
		var tier: String = ["peasant", "town", "peasant", "aquifer_warden"][i % 4]
		specs.append({"id": "F_%02d" % i, "people": "dasri", "tier": tier, "body": "mpfb_female" if i % 2 == 1 else "mpfb_male", "seed": 4100 + 37 * i,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	c.set("spawn_specs", specs)
	root.add_child(c)
	return c


func _initialize() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 150.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400.0, 400.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.36, 0.27)
	gm.roughness = 0.95
	ground.material_override = gm
	root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 70.0
	root.add_child(cam)
	cam.make_current()
	full = _crowd(0.0)
	mid = _crowd(0.0)
	far = _crowd(0.01)


func _step(c: Node3D, col: int, who: int) -> void:
	var slots := {}
	var npcs: Array = c.get("npcs")
	for i in range(npcs.size()):
		var en: Dictionary = npcs[i]
		var x := (float(col) - 1.0) * 1.15 if who >= 0 else (float(i) - 1.5) * 3.6 + (float(col) - 1.0) * 1.05
		en["world_pos"] = Vector3(x, 0.0, 0.0 if who < 0 or i == who else -300.0)
		en["yaw"] = 0.0
		en["moving"] = false
		en["idle_clip"] = "idle"
		en["exact_y"] = true
		slots[i] = "f%d" % i
	c.call("step_external_pool", 0.033, cam.global_position, slots)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f == 4:
		for c: Node3D in [full, mid, far]:
			c.call("flush_spawns")
		var t_full := 0
		var t_mid := 0
		for e_v: Variant in (mid.get("npcs") as Array):
			t_mid += KCharMid.swap((e_v as Dictionary)["fig"], true)
		for e_v: Variant in (full.get("npcs") as Array):
			t_full += KCharMid.swap((e_v as Dictionary)["fig"], false)
		print("triangles, four figures: full %d, middle %d (%.0f %%); %s" % [t_full, t_mid, 100.0 * float(t_mid) / float(maxi(1, t_full)), str(KCharMid.stats)])
	if shot >= VIEWS.size():
		return true
	var d: float = VIEWS[shot][0]
	var who: int = VIEWS[shot][1]
	cam.position = Vector3(0.0, 1.25 if absf(d) < 5.0 else 1.5, d)
	cam.rotation = Vector3(-0.06, 0.0 if d > 0.0 else PI, 0.0)
	cam.fov = 40.0 if absf(d) < 5.0 else 70.0
	_step(full, 0, who)
	_step(mid, 1, who)
	_step(far, 2, who)
	if f == 6:
		far.call("build_far_meshes")
	if f > 8 and (f - 8) % 40 == 0:
		var stem := OS.get_environment("FAR_SHOT")
		var name := "%s-%s%dm%s.png" % [stem if stem != "" else "user://far_compare", "back-" if d < 0.0 else "", int(absf(d)), ("-p%d" % who) if who >= 0 else ""]
		root.get_texture().get_image().save_png(name)
		print("shot ", name)
		shot += 1
		if shot >= VIEWS.size():
			quit(0)
	return false
