extends SceneTree
## Longsong hero-piece camera angles: the monastery case alone (no valley, no flora), its props, vault, affairs, ops wing and
## Cham stage built as oidong.tscn builds them, then one PNG per shot. Light enough to run beside the gallery.
##   godot --path godot --script res://tools/monastery_hero_shots.gd -- --shots=<json> --out=<dir> [--break-procrastinator] [--cham-festival]
## shots json: [{"name", "eye": [x,y,z], "at": [x,y,z], "fov"?: deg, "hour"?: h}] in the monastery's PAGE frame
## (metres, origin at the rock's north foot; data/oidong-valley/longsong/ground.json "monastery" seats it in the world).
## Prints HERO_SHOT_OK <png> per shot, MONASTERY_KIT_SNAP {...} once, and a HERO_REPORT line of the placed kit pieces.

const ValleyMonastery := preload("res://oidong/ov_monastery.gd")
const MonasteryAffairs := preload("res://oidong/ov_monastery_affairs.gd")
const MonasteryOps := preload("res://oidong/ov_monastery_ops.gd")
const MonasteryCham := preload("res://oidong/ov_monastery_cham.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const GROUND := "res://data/oidong-valley/longsong/ground.json"

var shots: Array = []
var out_dir := ""
var mo: RefCounted = null
var affairs: Node3D = null
var ops: Node3D = null
var cham: Node3D = null
var cam: Camera3D = null
var sun: DirectionalLight3D = null
var town: Node3D = null
var _i := -1
var _wait := 0
var _frames := 0
var _warm := 0


func _initialize() -> void:
	var shots_path := ""
	for raw in OS.get_cmdline_user_args():
		var a := String(raw)
		if a.begins_with("--shots="):
			shots_path = a.trim_prefix("--shots=")
		elif a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	if shots_path == "" or out_dir == "":
		push_error("monastery_hero_shots: --shots=<json> --out=<dir> needed")
		quit(2)
		return
	shots = JSON.parse_string(FileAccess.get_file_as_string(shots_path))
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_size(Vector2i(1280, 720))

	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GROUND))
	var mm: Dictionary = g.get("monastery", {})
	town = Node3D.new()
	town.name = "Town"
	root.add_child(town)
	_lights()
	mo = ValleyMonastery.new()
	if not mo.build(town, mm):
		push_error("monastery_hero_shots: monastery case not in the checkout")
		quit(3)
		return
	var hfn := Callable(self, "_height_at")
	affairs = MonasteryAffairs.new()
	town.add_child(affairs)
	affairs.call("setup", mo, null, 0, 13.0)
	ops = MonasteryOps.new()
	town.add_child(ops)
	ops.call("setup", mo, null, town, hfn, 0, 13.0)
	var vault_obj: RefCounted = mo.get("vault")
	if vault_obj != null:
		vault_obj.set("ops_wing", ops)
		if OS.get_cmdline_user_args().has("--break-procrastinator"):
			vault_obj.call("set_procrastinator_intact", false)
	cham = MonasteryCham.new()
	town.add_child(cham)
	cham.call("setup", mo, null, affairs, OS.get_cmdline_user_args().has("--cham-festival"))
	if OS.get_cmdline_user_args().has("--dojo"):
		_build_dojo()
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.08
	cam.far = 4000.0
	cam.current = true
	root.add_child(cam)
	print("HERO_BUILD props=", mo.get("stats").get("props"), " vault=", vault_obj.get("stats") if vault_obj != null else {})


## --dojo: the dojo (krator/kdojo.gd) as a game session stands it, on a stand-in host with an empty party (no player):
## the floor, its signs, the master and the monks, the gym's stations
class DojoHost extends Node3D:
	var party: Node3D = null
	var party_hud: Node = null
	var yaw := 0.0
	var floor_y := 0.0

	func height_at(_x: float, _z: float) -> float:
		return floor_y


func _build_dojo() -> void:
	var h := DojoHost.new()
	h.floor_y = (mo.call("to_world", Vector3(0.0, 40.0, 0.0)) as Vector3).y
	town.add_child(h)
	h.party = (load("res://krator/party/kparty.gd") as GDScript).new()
	h.party.set("ground_y", Callable(h, "height_at"))
	h.party.set_meta("stepped_by_host", true)
	h.add_child(h.party)
	var dj: CanvasLayer = (load("res://krator/kdojo.gd") as GDScript).new()
	h.add_child(dj)
	print("HERO_DOJO ", dj.call("setup", h, null, mo, "longsong"))


func _height_at(x: float, z: float) -> float:
	var h := float(mo.call("terrain_h", x, z))
	return h if not is_nan(h) else 2092.0


func _lights() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.28, 0.46, 0.78)
	psm.sky_horizon_color = Color(0.72, 0.80, 0.88)
	psm.ground_horizon_color = Color(0.55, 0.52, 0.48)
	psm.ground_bottom_color = Color(0.25, 0.23, 0.2)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.35
	we.environment = env
	root.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 220.0
	sun.light_cull_mask = 1
	root.add_child(sun)


func _process(dt: float) -> bool:
	if mo == null:
		return false
	_frames += 1
	var eye := cam.global_position if _i >= 0 else Vector3(INF, INF, INF)
	mo.call("update", 0.85, eye, maxf(dt, 0.016))
	if affairs != null:
		affairs.call("step", dt, 0, 13.0)
	if ops != null:
		ops.call("step", dt, 0, 13.0)
	if cham != null:
		cham.call("step", dt, 0, 13.0)
	if _warm < 8:
		_warm += 1
		if _warm == 8:
			_report()
			_next()
		return false
	_wait -= 1
	if _wait <= 0:
		var j: Dictionary = shots[_i]
		var img := root.get_viewport().get_texture().get_image()
		var p := out_dir.path_join(str(j["name"]) + ".png")
		img.save_png(p)
		print("HERO_SHOT_OK ", p)
		_next()
	return false


func _next() -> void:
	_i += 1
	if _i >= shots.size():
		quit(0)
		return
	var j: Dictionary = shots[_i]
	var e: Array = j["eye"]
	var t: Array = j["at"]
	var ew: Vector3 = mo.call("to_world", Vector3(float(e[0]), float(e[1]), float(e[2])))
	var tw: Vector3 = mo.call("to_world", Vector3(float(t[0]), float(t[1]), float(t[2])))
	if bool(j.get("ground", false)):   # heights over the ground (here the case's, or the fallback past it)
		ew.y = _height_at(ew.x, ew.z) + float(e[1])
		tw.y = _height_at(tw.x, tw.z) + float(t[1])
	cam.fov = float(j.get("fov", 62.0))
	cam.look_at_from_position(ew, tw, Vector3.UP)
	_wait = int(j.get("wait", 10))


func _report() -> void:
	var by_root := {}
	for r_v: Variant in KitPiece.placed:
		var r: Dictionary = r_v
		var n := r["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var k := str(n.get_meta("kit_root", n.name))
		by_root[k] = int(by_root.get(k, 0)) + 1
		var mv := float(r.get("moved", 0.0))
		if is_nan(mv) or absf(mv) > 0.25:
			print("HERO_SNAP ", k, " seat=", r["seat"], " moved=", mv)
	print("HERO_REPORT ", JSON.stringify(by_root))
	for nm in ["RadioAerialMast", "ShingkhaGeomancersLodge"]:
		var nd := town.find_child(nm, true, false) as Node3D
		if nd != null:
			var page_p: Vector3 = mo.call("to_page", nd.global_position)
			var cnt := 0
			for m: Node in nd.find_children("*", "MeshInstance3D", true, false):
				cnt += 1
			print("HERO_NODE ", nm, " page=", page_p, " world=", nd.global_position, " meshes=", cnt, " visible=", nd.is_visible_in_tree())
	var vault_obj: RefCounted = mo.get("vault")
	if vault_obj != null:
		print("HERO_VAULT ", JSON.stringify(vault_obj.get("stats")))
		for ent_v: Variant in (vault_obj.get("entities") as Array):
			var ent: Dictionary = ent_v
			var fig := ent.get("fig") as Node
			var nm := 0
			var vis := 0
			if fig != null:
				for m: Node in fig.find_children("*", "MeshInstance3D", true, false):
					nm += 1
					if (m as MeshInstance3D).is_visible_in_tree():
						vis += 1
			print("HERO_ENTITY ", ent.get("id"), " tier=", ent.get("tier"), " meshes=", nm, " visible=", vis, " pos=", (ent.get("node") as Node3D).position if ent.get("node") != null else Vector3.ZERO)
