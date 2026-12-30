extends "res://strongbow_inside.gd"
## STRONGBOW INTERIOR MOUNTED IN THE OPEN WORLD (2026-12-30).
## Extends strongbow_inside.gd as a turned, origin-shift-safe child of `xa_strongbow_mount.gd`
## (attached at local Vector3(0, FOOT_Y, 0), inheriting Strongbow's live rotation to Oidong's scarp face
## and floating-origin rebases cleanly via full `global_transform` / `affine_inverse()`!).
##
## Unlike Citadel's cd_mounted.gd (which assumed zero rotation and used vector addition for here/there),
## Strongbow faces compass ~259 deg on Oidong's scarp — every point and direction passes through
## `here(p)` / `there(p)` using the full affine transform so turned alignment and origin shifts have 0.000 m drift.

const Lent := preload("res://strongbow/inside/sbi_lent.gd")

var world: Node = null
var lent: Node = null
var mount_k := SbiPlan.K_DEFAULT
var mount_lip_over_foot := 900.0 * SbiPlan.K_DEFAULT
var mount_dz := SbiPlan.FACE_OUT - 31.876 * SbiPlan.K_DEFAULT
var stands := false
var env_mine: Environment = null
var _world_sky_env: Environment = null
var _stood_xf := Transform3D.IDENTITY


func _ready() -> void:
	pass


## Configure live shell scale/lip/z from xa_strongbow_mount.gd before building zones.
func configure(k: float, lip_over_foot: float, dz: float, zone_list := "t3,burned,lobby,terminus") -> void:
	mount_k = k
	mount_lip_over_foot = lip_over_foot
	mount_dz = dz
	_opt["zones"] = zone_list
	_opt["gi"] = DisplayServer.get_name() != "headless"


## Build all zones into this node's local mount frame (can run synchronously or from mount build).
func build_mounted(p_world: Node, kept := {}) -> void:
	world = p_world
	process_priority = 10
	town_root = Node3D.new()
	town_root.name = "TownRoot"
	add_child(town_root)
	interiors_root = Node3D.new()
	interiors_root.name = "Interiors"
	add_child(interiors_root)

	frames = SbiPlan.frames(mount_k, mount_lip_over_foot, mount_dz)
	rooms = SbiPlan.rooms()
	for r: Dictionary in rooms:
		var f: Transform3D = frames[r["zone"]]
		r["wp"] = SbiPlan.world_poly(r, frames)
		r["y0"] = f.origin.y + float(r["y"])
		r["y1"] = f.origin.y + float(r["y"]) + float(r["h"])

	mats = Mats.new()
	SbiMats.materials(mats)
	delve.call("setup", self)
	_build_zones()

	flags = (kept.get("flags", {}) as Dictionary).duplicate(true)
	if kept.has("delve") and delve != null:
		delve.call("from_dict", kept["delve"] as Dictionary)
	if has(QUEST_GIHON_MESSENGER):
		set_gihon_messenger(true)

	if world != null:
		sky = world.get("sky")
		cam = world.get("cam")
		walker = world.get("walker")
		if sky != null and sky.get("env") is Environment:
			_world_sky_env = sky.get("env") as Environment
			env_mine = _world_sky_env.duplicate() as Environment
			env_mine.fog_density = 0.00004
			env_mine.fog_height_density = 0.0
			env_mine.fog_sun_scatter = 0.0
			env_mine.fog_aerial_perspective = 0.0
			lent = Lent.new()
			lent.set("of", _world_sky_env)
			lent.set("mine", env_mine)
			add_child(lent)
		touch = _hand if _hand != null else its_touch.new()
		if touch != null and touch.get_parent() == null:
			add_child(touch)
			touch.call("setup", self)
		if world.has_node("CanvasLayer") or world.get("hud") != null:
			hud = world.get("hud")
	_setup_hand_lamp()
	stands = true
	active = ""
	for id: String in zones:
		(zones[id] as Node3D).visible = true
	_stood_xf = global_transform if is_inside_tree() else Transform3D.IDENTITY


## Full rigid-transform conversion between world space and Strongbow mount-local space (turned + origin-shift invariant!).
func here(world_p: Vector3) -> Vector3:
	return global_transform.affine_inverse() * world_p if is_inside_tree() else world_p


func there(local_p: Vector3) -> Vector3:
	return global_transform * local_p if is_inside_tree() else local_p


func here_dir(world_d: Vector3) -> Vector3:
	return (global_transform.basis.inverse() * world_d).normalized() if is_inside_tree() else world_d


## Determine which Strongbow room/zone a world point is inside ("" if outside Strongbow's interior!).
func zone_at_world(world_p: Vector3) -> String:
	var lp := here(world_p)
	var p2 := Vector2(lp.x, lp.z)
	for r: Dictionary in rooms:
		var zid := str(r["zone"])
		if not zones.has(zid):
			continue
		if lp.y < float(r["y0"]) - 0.5 or lp.y > float(r["y1"]) + 0.5:
			continue
		if Geometry2D.is_point_in_polygon(p2, r["wp"] as PackedVector2Array):
			return zid
	return ""


## Save persistent state across mount drop/remount (delve broken crusts, unlatched doors, quest flags).
func unmount_state() -> Dictionary:
	if lent != null:
		lent.call("give_back")
	return {
		"flags": flags.duplicate(true),
		"delve": delve.call("to_dict") if delve != null else {},
	}


func _process(dt: float) -> void:
	if not stands or not is_inside_tree():
		return
	if world != null:
		cam = world.get("cam")
		walker = world.get("walker")
		if sky != null and sky.get("hour") != null:
			sim_hour = float(sky.get("hour"))
		if sky != null and sky.get("day") != null:
			sim_day = float(sky.get("day"))
	if cam == null:
		return

	# Origin-shift detection: update frost shader & any world-bound highlights cleanly!
	if not global_transform.is_equal_approx(_stood_xf):
		_stood_xf = global_transform

	_tick_clock(dt)
	var z_now := zone_at_world(cam.global_position)
	active = z_now
	# Inside Strongbow: lend interior air & show relevant zones; outside: give world air 100% back!
	if lent != null:
		if z_now == "burned":
			env_mine.ambient_light_energy = 0.03
			env_mine.tonemap_exposure = 1.15
			lent.call("lay", 1.0)
		elif z_now == "t3" or z_now == "lobby" or z_now == "terminus":
			env_mine.ambient_light_energy = 0.09
			env_mine.tonemap_exposure = 1.02
			lent.call("lay", 0.65)
		else:
			lent.call("give_back")

	# Visibility distance gating (keep open-world perf >= 50 FPS when flying outside!)
	var dist_local := here(cam.global_position).length()
	for id: String in zones:
		var zn: Node3D = zones[id]
		if z_now == id:
			zn.visible = true
		elif id == "burned":
			# Burned Run is completely underground — only draw when near T3 cellar or inside Burned Run!
			zn.visible = (z_now == "burned") or (here(cam.global_position).distance_to((frames["t3"] as Transform3D).origin) < 75.0)
		else:
			zn.visible = dist_local < 420.0
	_tick_hand_lamp()


func _physics_process(dt: float) -> void:
	if not stands or not is_inside_tree() or walker == null:
		return
	if not haul_now.is_empty():
		_tick_haul(dt)
		return
	if delve != null and active != "":
		delve.call("step", dt, active, walker.global_position)


func _exit_tree() -> void:
	if lent != null:
		lent.call("give_back")
	if mats != null:
		mats.call("stop_cooking")
