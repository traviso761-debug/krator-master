extends "res://xanadu/xa_scene_base.gd"
## A STAND-IN FOR THE OPEN WORLD (2026-12-26), for the test of the citadel's seam (tests/citadel_mount_test.gd) and for pictures of it where the drawn world's ground
## (data/xanadu-drawn/, baked on the owner's machine) is not to be had. Everything the citadel meets is the open world's own: the town's mount and its builder
## (xanadu/xa_erehwon_city_mount.gd), the arithmetic of the cuts (xsphere/xs_lake_mount.gd), an anchor that is shifted when the eye goes far, a ground with a corner every
## four metres. Stood in for: the land beyond the town (a plain at one height), and the ground's streaming.
##   godot --path godot res://citadel/tools/stand_in_world.tscn -- --citadel [--no-town] [--zones=...] [--no-gi] --shot-batch=<abs>.json     (eye and at in the citadel's plan)
const Plan := preload("res://citadel/cd_plan.gd")
const Place := preload("res://citadel/cd_place.gd")
const CdGround := preload("res://citadel/cd_ground.gd")
const Mount := preload("res://citadel/cd_mount.gd")
const Land := preload("res://citadel/cd_z_land.gd")
const TownMount := preload("res://xanadu/xa_erehwon_city_mount.gd")
const LakeMount := preload("res://xsphere/xs_lake_mount.gd")


class Region extends RefCounted:
	const SNAP := 64.0
	const REBASE := 4000.0
	var origin := Vector2.ZERO
	var anchor: Node3D = null
	var town_cuts: Array = []
	var nought := Vector2(-1216.0, 2368.0)      # where the town's nought lies in this scene's frame (on the ground's lattice, as it does in the open world)

	func sphere_to_scene(x: float, z: float) -> Vector2:
		return Vector2(x + 238000.0, z + 64200.0) + nought

	func height_at(x: float, z: float) -> float:
		var h := -470.0
		for r: Dictionary in town_cuts:
			if (r["box"] as Rect2).has_point(Vector2(x, z)):
				h = LakeMount.cut_h(r, x, z, h)
		return h

	func local_h(x: float, z: float) -> float:
		return height_at(x + origin.x, z + origin.y)

	func set_town_cuts(l: Array) -> void:
		town_cuts = l

	func scene_to_local(p: Vector3) -> Vector3:
		return p - Vector3(origin.x, 0.0, origin.y)

	func rebase_to(x: float, z: float) -> Vector3:
		var was := origin
		origin = Vector2(roundf(x / SNAP) * SNAP, roundf(z / SNAP) * SNAP)
		anchor.position = Vector3(-origin.x, 0.0, -origin.y)
		return Vector3(was.x - origin.x, 0.0, was.y - origin.y)

	func maybe_rebase(e: Vector3) -> Vector3:
		return rebase_to(e.x + origin.x, e.z + origin.y) if absf(e.x) > REBASE or absf(e.z) > REBASE else Vector3.ZERO


var region: Region = null
var anchor: Node3D = null
var town_mount: RefCounted = null
var citadel_mount: RefCounted = null
var rescues := 0                 # how often the world had to put the walker back on its ground
var hold := false                # (a test: nothing comes or goes by itself)


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Plan.SITE_PX, 1.0, _cli_hour if _cli_hour >= 0.0 else 14.5, 160.0)
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	add_child(anchor)
	region = Region.new()
	region.anchor = anchor
	town_mount = TownMount.new()
	town_mount.set("auto", false)
	var there_is: bool = town_mount.call("setup", region, anchor, [])
	citadel_mount = Mount.new()
	citadel_mount.set("auto", false)
	var stands: bool = citadel_mount.call("setup", region, anchor, self, town_mount)
	region.set_town_cuts([town_mount.get("cut_record"), citadel_mount.get("cut_record")])
	print("STAND-IN town %s, citadel %s at %s" % [there_is, stands, (citadel_mount.get("xf") as Transform3D).origin])
	var c := region.sphere_to_scene(-238000.0, -64200.0) + Vector2(0.0, Place.TOWN_Z)
	region.rebase_to(c.x, c.y - 100.0)
	_ground()
	_setup_player_and_camera()
	stats["rescues"] = 0
	if DisplayServer.get_name() != "headless":
		_setup_standard_hud([])
	_place_walker(at_plan(Vector3(0, 0, -110)).x, at_plan(Vector3(0, 0, -110)).z)
	yaw = PI
	_apply_cli_view_or_batch(Vector2(walker.global_position.x, walker.global_position.z), 180.0)


## a place in the citadel's plan, in this scene's metres as they now are
func at_plan(p: Vector3) -> Vector3:
	return anchor.global_transform * ((citadel_mount.get("xf") as Transform3D) * p)


func height_at(x: float, z: float) -> float:
	return region.local_h(x, z)


## the ground: what the region's finest ring draws, a corner every four metres, straight between; coarser farther off. Under the anchor, as the region has it
func _ground() -> void:
	var g := Node3D.new()
	g.name = "Ground"
	g.transform = citadel_mount.get("xf")
	anchor.add_child(g)
	var o := g.transform.origin
	var h := func(x: float, z: float) -> Vector3: return Vector3(x, region.height_at(x + o.x, z + o.z) - o.y, z)
	var grey := func(_x: float, _z: float) -> Color: return Color(0, 0, 0)
	var near := Rect2(-400, -420, 800, 940)
	for q: Array in [["Near", CdGround.patch(near.position.x, near.position.y, near.end.x, near.end.y, 4.0, [], h, grey)],
			["Far", CdGround.patch(-1600, -2004, 1600, 1196, 16.0, [near.grow(-24.0)], func(x: float, z: float) -> Vector3: return h.call(x, z) - Vector3(0, 3.5 if near.grow(-1.0).has_point(Vector2(x, z)) else 0.0, 0), grey)]]:
		var mi := MeshInstance3D.new()
		mi.name = q[0]
		mi.mesh = q[1]
		if DisplayServer.get_name() != "headless":
			mi.material_override = Land.stuff()
		g.add_child(mi)
	var nx := int(near.size.x / 4.0) + 1
	var nz := int(near.size.y / 4.0) + 1
	var f := PackedFloat32Array()
	for j in nz:
		for i in nx:
			f.append((h.call(near.position.x + i * 4.0, near.position.y + j * 4.0) as Vector3).y / 4.0)
	var sh := HeightMapShape3D.new()
	sh.map_width = nx
	sh.map_depth = nz
	sh.map_data = f
	var cs := CollisionShape3D.new()
	cs.shape = sh
	cs.transform = Transform3D(Basis.from_scale(Vector3.ONE * 4.0), Vector3(near.get_center().x, 0.0, near.get_center().y))
	var body := StaticBody3D.new()
	body.name = "GroundBody"
	body.add_child(cs)
	g.add_child(body)
	if DisplayServer.get_name() != "headless":
		add_water_plane("Lake", at_plan(Vector3(0, CdGround.LAKE, -3200)), Vector2(16000, 10000), Vector3(0.016, 0.075, 0.095), 0.06)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if walk_mode and walker.global_position.y < height_at(walker.global_position.x, walker.global_position.z) - 2.0:      # (esper.gd: a walker under the ground is put back on it)
		rescues += 1
		_place_walker(walker.global_position.x, walker.global_position.z)


func _process(dt: float) -> void:
	_tick_shots_and_cam(dt, "EREHWON", "a stand-in for the open world")
	var sun_up: bool = sky.sun.light_energy > 0.004      # (esper.gd sets it so in every frame while it shows a town)
	sky.sun.shadow_enabled = sun_up
	sky.shine.shadow_enabled = sun_up
	if hold:
		return
	shift(citadel_mount.call("hold_still", cam.global_position))
	shift(region.maybe_rebase(cam.global_position))
	town_mount.call("update", cam.global_position)
	citadel_mount.call("update", cam.global_position)


## what lives in the scene's own frame goes along when the origin is shifted
func shift(delta: Vector3) -> void:
	if delta == Vector3.ZERO:
		return
	walker.global_position += delta
	cam.global_position += delta


func _on_batch_hook(j: Dictionary) -> void:
	for q: String in ["eye", "at"]:
		if j.has(q):
			var p := at_plan(Vector3(j[q][0], j[q][1], j[q][2]))
			j[q] = [p.x, p.y, p.z]
	if j.has("hour"):
		sky.hour = float(j["hour"])
	if j.has("day"):
		sky.day = float(j["day"])
	sky._update()
	cam.fov = float(j.get("fov", 66.0))
	walk_mode = false
	if ui != null:
		ui.visible = false
	if not OS.get_cmdline_user_args().has("--no-town"):
		town_mount.call("mount_now")
	citadel_mount.call("mount_now")
	var host: Node = citadel_mount.get("node")
	if host != null:
		cam.global_position = Vector3(j["eye"][0], j["eye"][1], j["eye"][2])
		host.set("active", "")
		host.call("_enter", host.call("_zone_at", host.call("eye_at")), true)
		host.call("_tick_day", 0.0, true)
		host.call("_sim_to", float(sky.day), float(sky.hour))
