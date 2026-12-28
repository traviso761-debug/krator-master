extends SceneTree
## Frames of the people who sit on the ground, in the places where they do it, for the eye: a headless check
## (tests/ground_places_test.gd) says how high they sit, not whether a group looks like a group.
##   python tools/harness.py lock --priority --lane rtx --desc "ground places shots" -- godot --path godot --resolution 1280x720
##       --script res://tests/ground_places_shots.gd -- --out=<dir> [--only=supper,camp] [--tag=before]
##       supper    Skyroost's hearth deck at 18:24 (skyroost.tscn as it is played): along the ring, from above, and from the other end
##       company   the council deck after supper: every other one sits
##       farm      the farmers' supper on their threshing floor
##       packed    a weaver's packed lunch, on the boards of their platform behind the hut
##       camp      a Dasri band's summer camp at half past twelve: the households in their tents' shade (krator/catch_bowl_bands.gd on a bare ground)
## A frame is <tag>_<name>.png. The clock stands still and every figure has had SETTLE seconds to sit down, so two checkouts draw the same moment.
const Bands := preload("res://krator/catch_bowl_bands.gd")
const SETTLE := 4.0                 # game seconds
const SUPPER_H := 18.4
const COMPANY_H := 19.1
const LUNCH_H := 12.3
const CAMP_DAY := 30.0
const CAMP_H := 12.5

var out := "user://"
var tag := "now"
var only := PackedStringArray(["supper", "company", "farm", "packed", "camp"])
var cam: Camera3D


# a bare ground and a clock, for a band to camp on: what its host is to krator/catch_bowl_bands.gd
class Ground extends Node3D:
	var minute := 0.0
	var sky_node: Node = null
	var grass: Node3D = null

	func height_at(x: float, z: float) -> float:
		return 200.0 + 8.0 * sin(x * 0.0011) + 6.0 * cos(z * 0.0009)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",")
		elif a.begins_with("--tag="):
			tag = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _run() -> void:
	if only.has("supper") or only.has("company") or only.has("farm") or only.has("packed"):
		await _skyroost()
	if only.has("camp"):
		await _camp()
	quit(0)


func _look(at: Vector3, from: Vector3, fov := 50.0) -> void:
	cam.fov = fov
	cam.global_transform = Transform3D(Basis.looking_at(at - from, Vector3.UP), from)
	cam.current = true


func _take(what: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := out.path_join("%s_%s.png" % [tag, what])
	root.get_texture().get_image().save_png(path)
	print("shot %s at %.0f s" % [path, Time.get_ticks_msec() / 1000.0])


# ------------------------------------------------------------------------------------------------------------------

func _skyroost() -> void:
	var scene: Node3D = (load("res://skyroost.tscn") as PackedScene).instantiate()
	scene.set("clock_rate", 0.0)
	scene.set("hour", SUPPER_H)
	scene.set("_clouds", "layers")
	scene.set("_view_given", true)              # (fixed cameras: nobody is the rider)
	root.add_child(scene)
	cam = scene.get("cam")
	var town: Node = scene.get("town")
	var tree: Object = scene.get("tree")
	scene.set_process(false)                    # (its clock and its people are stepped here)
	var b: Vector3 = tree.get("base")
	if only.has("supper"):
		var hearth: Vector3 = town.get("hearth")
		_hour(scene, town, SUPPER_H, hearth + Vector3.UP)
		# where they sit closest together: from in front of the one in the middle of it, along the ring, and from above
		var eaters := (town.get("people") as Array).filter(func(p: Dictionary) -> bool: return String(p["act"]) == "eat" and absf((p["pos"] as Vector3).y - hearth.y) < 1.0)
		var mid := Vector3.ZERO
		var most := 0
		for p: Dictionary in eaters:
			var by := eaters.filter(func(q: Dictionary) -> bool: return (q["pos"] as Vector3).distance_to(p["pos"]) < 4.0)
			if by.size() > most:
				most = by.size()
				mid = Vector3.ZERO
				for q: Dictionary in by:
					mid += (q["pos"] as Vector3) / by.size()
		var out_of := ((mid - b) * Vector3(1.0, 0.0, 1.0)).normalized()
		var along := out_of.cross(Vector3.UP)
		print("supper: %d eat round the hearth, %d of them within 4 m of each other" % [eaters.size(), most])
		_hour(scene, town, SUPPER_H, mid + Vector3.UP)
		_look(mid + Vector3.UP * 0.3, mid - along * 5.5 + out_of * 0.4 + Vector3.UP * 1.5)
		await _take("supper_along")
		_look(mid, mid - along * 3.2 + Vector3.UP * 4.4, 62.0)
		await _take("supper_above")
		_look(mid + Vector3.UP * 0.4, mid + along * 4.5 + out_of * 1.6 + Vector3.UP * 1.3, 45.0)
		await _take("supper_back")
	if only.has("company"):
		var d3: Dictionary = (tree.get("decks") as Array)[2]
		var y3 := float(d3["y"])
		var mid3 := (float(d3["r_in"]) + float(d3["r_out"])) * 0.5 + 0.6
		var on3 := func(deg: float, r: float, up: float) -> Vector3: return Vector3(b.x + cos(deg_to_rad(deg)) * r, y3 + up, b.z + sin(deg_to_rad(deg)) * r)
		_hour(scene, town, COMPANY_H, on3.call(60.0, mid3, 1.0))
		_look(on3.call(85.0, mid3, 0.6), on3.call(45.0, mid3 + 1.6, 1.8))
		await _take("company_along")
	if only.has("farm"):
		var fl: Vector3 = (scene.get("sites") as Object).get("farm_floor")
		_hour(scene, town, SUPPER_H, fl + Vector3.UP)
		_look(fl + Vector3.UP * 0.3, fl + Vector3(-6.0, 2.6, 7.0), 45.0)
		await _take("farm_floor")
	if only.has("packed"):
		var weaver: Dictionary = (town.get("people") as Array).filter(func(p: Dictionary) -> bool: return String(p["role"]) == "weaver")[1]
		town.call("warp", LUNCH_H)
		var by: Vector3 = weaver["pos"]
		var from: Vector3 = (tree.get("platforms") as Array).map(func(p: Dictionary) -> Vector3: return p["ctr"]).reduce(
			func(near: Vector3, c: Vector3) -> Vector3: return c if c.distance_to(by) < near.distance_to(by) else near)
		var away := ((by - from) * Vector3(1.0, 0.0, 1.0)).normalized()
		_hour(scene, town, LUNCH_H, by + Vector3.UP)
		_look(by + Vector3.UP * 0.4, by + away * 3.6 + away.cross(Vector3.UP) * 1.6 + Vector3.UP * 1.5)
		await _take("packed_lunch")
	scene.queue_free()
	await process_frame


# the town at `hour`, everybody in their place, seen from `eye`
func _hour(scene: Node, town: Node, hour: float, eye: Vector3) -> void:
	scene.set("hour", hour)
	var sky: Object = scene.get("sky")
	sky.set("hour", hour)
	sky.call("_update")
	scene.call("_apply_ambient")
	town.call("warp", hour)
	_look(eye + Vector3.FORWARD, eye)
	for i in int(SETTLE / 0.1):
		town.call("step", 0.1, hour, eye)
	town.call("sync_lights", scene.call("sun_alt_rad"))


# ------------------------------------------------------------------------------------------------------------------

func _camp() -> void:
	var host := Ground.new()
	root.add_child(host)
	cam = Camera3D.new()
	cam.far = 900.0
	host.add_child(cam)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-52.0), deg_to_rad(35.0), 0.0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	host.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.66, 0.75, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	env.environment.ambient_light_energy = 0.7
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	host.add_child(env)
	var B: Node3D = Bands.new()
	host.add_child(B)
	B.set_process(false)                        # (once it is ready, for that turns it on)
	B.call("bind", host, cam)
	var t := CAMP_DAY * 1440.0 + CAMP_H * 60.0
	B.set("forced_minute", t)
	var b: Dictionary = (B.get("bands") as Array)[0]
	var s: Dictionary = B.call("op_at", b, t)
	var prog: Dictionary = B.call("tent_progress", b, s)
	var people: Node = B.get("people")
	var list: Array = people.call("actors", b, s, prog)
	# the household with the most of them sat down
	var of := {}
	for a: Dictionary in list:
		if a.has("clip") and String(a["clip"]).begins_with("sit"):
			var tent := String(a["id"]).rsplit(".", true, 1)[0]
			of[tent] = (of.get(tent, []) as Array) + [a]
	var home := ""
	for k: String in of:
		if home == "" or (of[k] as Array).size() > (of[home] as Array).size():
			home = k
	var sat: Array = of[home]
	var mid := Vector2.ZERO
	for a: Dictionary in sat:
		mid += (a["pos"] as Vector2) / sat.size()
	var at := Vector3(mid.x, host.height_at(mid.x, mid.y), mid.y)
	host.add_child(_ground(host, at))
	var facing := Vector3(sin(float(sat[0]["yaw"])), 0.0, cos(float(sat[0]["yaw"])))
	var side := facing.cross(Vector3.UP)
	_look(at, at + Vector3(3.0, 1.6, 3.0))
	B.call("refresh")
	var crowd: Node = people.get("crowd")
	crowd.set_process(false)
	crowd.call("_ensure_peoples")
	crowd.call("_spawn_next_batch", 80)
	print("camp: %d of %d are sat down, %d of them at %s" % [of.values().reduce(func(n: int, l: Array) -> int: return n + l.size(), 0), list.size(), sat.size(), home])
	# (the crowd gives its figures to whoever is near the eye: everybody is let settle for each view of them)
	for v: Array in [["camp_side", side * 4.6 + facing * 1.2 + Vector3.UP * 1.5, 0.45], ["camp_front", facing * 3.6 - side * 1.8 + Vector3.UP * 1.2, 0.4],
			["camp_behind", side * 2.6 - facing * 3.4 + Vector3.UP * 1.6, 0.4], ["camp_wide", side * 10.0 + facing * 7.0 + Vector3.UP * 3.2, 0.6]]:
		_look(at + Vector3.UP * float(v[2]), at + (v[1] as Vector3), 45.0)
		for i in int(SETTLE / 0.1):
			people.call("step", 0.1, cam.global_position, b, s, prog)
		await _take(v[0])
	host.queue_free()
	await process_frame


# the host's ground, drawn round `at`
func _ground(host: Node3D, at: Vector3) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 90
	var each := 3.0
	for i in n + 1:
		for j in n + 1:
			var x := (float(i) - n * 0.5) * each
			var z := (float(j) - n * 0.5) * each
			st.set_uv(Vector2(x, z) * 0.2)
			st.add_vertex(Vector3(x, float(host.call("height_at", at.x + x, at.z + z)) - at.y, z))
	for i in n:
		for j in n:
			var k := i * (n + 1) + j
			for v: int in [k, k + n + 1, k + 1, k + 1, k + n + 1, k + n + 2]:
				st.add_index(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.52, 0.39)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = at
	return mi
