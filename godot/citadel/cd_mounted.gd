extends "res://citadel.gd"
## THE CITADEL IN A LARGER WORLD (2026-12-26): the same scene, zone for zone, as a part of the open one (cd_mount.gd hangs it there). What it does not bring: a sky, a lake, a
## land, a camera, a walker. Those are the world's, and so are the hour and the day; the citadel goes by them. What it does itself: which of its rooms are drawn, their
## lamps, their people, what a hand can do in them; and within its rooms the eye is its own (cd_lent.gd).
##
## It comes in three steps, so that the world never stands still for it: `draw` (on a worker, nothing in the scene yet: every zone drawn and made), `arrive` (it hangs in the
## scene, empty) and then `step`, a zone a frame, and at the end the people. Shifted, never turned: `here` and `there` are one addition.

const Lent := preload("res://citadel/cd_lent.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const ROAD := "res://citadel/cd_z_road.gd"
const AWAY := 320.0              # m from the walls: beyond this nobody is drawn and nobody steps
const NIGH := 40.0               # and so near them the walker has the citadel's feet, and the night's great light throws shadows

var world: Node = null           # the open world's scene: `sky`, `cam`, `walker`, `walk_mode`, `first_person`, `yaw`, `pitch`
var lent: Node = null
var stands := false              # every zone is in the scene, and the people
var nigh := false
var aborted := false             # set by cd_mount when the viewer leaves Erehwon or quits before worker draw finishes
var _drawn: Array = []           # [id, zone, its body, ms drawn, ms made] still to come in
var _first: Node = null          # the people's book, read but not yet begun
var _stood := Vector3.INF
var _feet: Array = []            # [the walker's own shapes, ours]
var _site := AABB(Vector3(-212, -40, -96), Vector3(424, 90, 343))
var _town_hid := false
var _was_far := false


func _ready() -> void:
	pass


func _stopped() -> bool:
	return aborted or KWorkers.cancelled()


## on a worker, with nothing of it in the scene; `back`: one has been here before, and its people are waiting
func draw(day: float, hour: float, back: bool) -> void:
	sim_day = floorf(day)
	sim_hour = hour
	_options()
	(_opt["try"] as Dictionary).get_or_add("land", ROAD)
	town_root = _root("TownRoot")
	interiors_root = _root("Interiors")
	_reckon()
	_blank()
	Goods.materials(mats)
	for q: String in Wares.keys():
		_keys[q] = true
	var by := {}
	var all_keys := {}
	var fetch_ms := 0
	var order_built: Array = []
	for id: String in ORDER:
		if _stopped():
			_blank()
			return
		_draw_zone(id)
		if not _made.has(id) or by.has(id):
			continue
		var rec: Array = _made[id]
		var z: Node3D = rec[0]
		by[id] = z
		for k: String in _keys:
			all_keys[k] = true
		var tf := Time.get_ticks_msec()
		mats.call("load_all", _keys.keys())
		fetch_ms += Time.get_ticks_msec() - tf
		_keys.clear()
		if _stopped():
			_blank()
			return
		var t := Time.get_ticks_msec()
		Touch.dress(z)
		z.call("finish", town_root)
		_place_figures(z)
		order_built.append([id, z, rec[1], Time.get_ticks_msec() - t])
	if _stopped():
		_blank()
		return
	var tf_p := Time.get_ticks_msec()
	dress.call("fetch", _asked.keys())
	if _stopped():
		_blank()
		return
	for item: Array in order_built:
		for q: Dictionary in ((item[1] as Node3D).get("props") as Array):
			for g: String in ([] if Wares.SWAP.has(q["key"]) else dress.call("wears", q["key"], q["pal"])):
				_keys[g] = true
				all_keys[g] = true
	if not _keys.is_empty():
		mats.call("load_all", _keys.keys())
		_keys.clear()
	fetch_ms += Time.get_ticks_msec() - tf_p
	for item: Array in order_built:
		if _stopped():
			_blank()
			return
		var t2 := Time.get_ticks_msec()
		var z: Node3D = item[1]
		_place_props(z)
		if KFxSwitch.on("cd_contact"):
			z.set_meta("contact", Contact.lay(z))
		interiors_root.remove_child(z)
		var body: Node = z.get("body")
		if body != null and body.get_parent() != null:
			body.get_parent().remove_child(body)
		_drawn.append([item[0], z, body, item[2], int(item[3]) + (Time.get_ticks_msec() - t2)])
	if _stopped():
		_blank()
		return
	if KFxSwitch.on("cd_doors"):
		doors = Doors.new()
		interiors_root.add_child(doors)
		var dkeys: Array = doors.call("plan", self, by)
		for k: String in dkeys:
			all_keys[k] = true
		var tf2 := Time.get_ticks_msec()
		mats.call("load_all", dkeys)
		fetch_ms += Time.get_ticks_msec() - tf2
		if _stopped():
			_blank()
			return
		doors.call("hang", mats)
	_blank()
	print("CITADEL %d stuffs read in %d ms; missing %s; furniture missing %s" % [all_keys.size(), fetch_ms, str(mats.get("missing")), str(dress.get("missing"))])
	if _stopped():
		return
	if not back and bool(_opt["people"]) and KFxSwitch.on("cd_people"):
		SimLayer.Lanes.Town.doors.clear()      # (whoever has been in the citadel by itself before has had a town of ours: here the world's own stands)
		_first = SimLayer.new()
		_first.call("read")
		People.read()


## (its ways have been read)
func _new_sim() -> Node:
	var s := _first if _first != null else super._new_sim()
	_first = null
	return s


func _root(nm: String) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	return n


## it hangs in the scene: the world's sky and camera and walker are taken note of, the hand is made
func arrive(w: Node, kept: Dictionary) -> void:
	world = w
	process_priority = 10
	sky = world.get("sky")
	cam = world.get("cam")
	walker = world.get("walker")
	env = (sky.env as Environment).duplicate()
	_setup_environment()
	env.volumetric_fog_emission = Color.BLACK
	env.adjustment_brightness = 1.0
	env.adjustment_color_correction = null
	env.glow_strength = 1.0
	env.fog_density = 0.00002      # (no haze of the valley's in a room)
	env.fog_height_density = 0.0
	env.fog_sun_scatter = 0.0
	env.fog_aerial_perspective = 0.0
	lent = Lent.new()
	lent.set("of", sky.env)
	lent.set("mine", env)
	add_child(lent)
	sim = kept.get("sim")
	flags = kept.get("flags", {})
	_seen = kept.get("seen", {})
	if world.get("_batch_jobs") is Array:
		_batch_jobs = world.get("_batch_jobs")      # (in pictures nothing is written across the view)
	_mirror()


## up to 3.5 ms of finished zones per frame; the last step brings the people. True when there is nothing left to do
func step() -> bool:
	if not _drawn.is_empty():
		var t0 := Time.get_ticks_usec()
		while not _drawn.is_empty():
			var q: Array = _drawn.pop_front()
			if q[2] != null:
				town_root.add_child(q[2])
			interiors_root.add_child(q[1])
			_count_zone(q[0], q[1], q[3], q[4], _light_zone(q[0], q[1]))
			if Time.get_ticks_usec() - t0 >= 3500:
				break
		return false
	if stands:
		return true
	_by_the_sky()
	_setup_hands()
	_build_sim()
	_setup_sound()
	walker.collision_mask &= ~People.SOLID      # (`_near_it` has it so where it is wanted)
	stands = true
	active = "walls" if zones.has("walls") else str(zones.keys()[0])
	_set_air(_spec(active), 1.0)
	_show_neighbours(eye_at())
	if DisplayServer.get_name() != "headless" and _batch_jobs.is_empty():
		mats.call("cook_rest")
	return true


## what is kept for the next visit: the people with their stores and purses, what one has seen and done, and (with the people) one's bag
func leave() -> Dictionary:
	_hide_town(false)
	_near_it(false)
	_mend(false)
	if lent != null:
		lent.call("give_back")
	var out := {"flags": flags, "seen": _seen}
	if sim != null:
		if sim.get_parent() != null:
			sim.get_parent().remove_child(sim)
		out["sim"] = sim
		sim = null
	stands = false
	return out


# ------------------------------------------------------------------ frame by frame
func _mirror() -> void:
	walk_mode = bool(world.get("walk_mode"))
	first_person = bool(world.get("first_person"))
	yaw = float(world.get("yaw"))
	pitch = float(world.get("pitch"))


## metres from the walls; within them 0
func off(eye: Vector3) -> float:
	return (((eye - _site.get_center()).abs() - _site.size * 0.5).max(Vector3.ZERO)).length()


func _process(dt: float) -> void:
	if not stands or not is_visible_in_tree():
		return
	_mirror()
	if global_position != _stood:
		_moved()
	var d := off(eye_at())
	_near_it(d < NIGH)
	if audio != null:
		audio.call("hush", d > AWAY)
	if d > AWAY:
		_was_far = true
		_hide_town(false)
		_far(dt)
		return
	if _was_far:
		_was_far = false
		if sim != null and sky != null:
			var want_min := floorf(float(sky.day)) * 1440.0 + float(sky.hour) * 60.0
			if absf(float(sim.get("clock_min")) - want_min) > 6.0:
				sim.call("jump_to", floorf(float(sky.day)), float(sky.hour))
				if folk != null and folk.has_method("still"):
					folk.call("still")
	_hide_town(nigh and active in Perf.NO_SHELLS)
	if folk != null and not folk.visible:
		folk.visible = true
	var y := yaw
	var p := pitch
	_live(dt)
	if yaw != y or pitch != p:      # (one is being seated: the look goes with it)
		world.set("yaw", yaw)
		world.set("pitch", pitch)
		cam.rotation = Vector3(pitch, yaw, 0.0)
	_tick_fog()
	_sort_lamps()
	if nigh:
		super._two_shadows(sky.sun.light_energy)
	lent.call("lay", 1.0 - float(_env.get("sky", 1.0)))


## seen from the road or from a ship: its lamps go on and off with the day, and that is all
func _far(dt: float) -> void:
	if active != "walls":
		active = "walls"
		_set_air(_spec("walls"), 1.0)
	if folk != null and folk.visible:
		folk.visible = false
	if Engine.get_frames_drawn() % 30 == 0:
		if doors != null:
			doors.call("step", dt)
		_show_neighbours(eye_at())
	_tick_day(dt)


## (a place has its name shown when one comes into it, not when one sees it from the street)
func _enter(id: String, now := false) -> void:
	var from_without := off(eye_at()) > 6.0 and not _seen.has(id)
	if from_without:
		_seen[id] = true
	super._enter(id, now)
	if from_without:
		_seen.erase(id)


func _tick_day(dt: float, now := false) -> void:
	sim_day = floorf(float(sky.day))
	sim_hour = float(sky.hour)
	_day_t -= dt
	var h := sim_day * 24.0 + sim_hour
	if not now and (_day_t > 0.0 or absf(h - _day_h) < 0.008):
		return
	_day_t = 0.2
	_day_h = h
	_by_the_sky()


## (the sun and the giant are the world's lamps: only for whoever is in or by the citadel, and frame by frame, since the world sets them so: `_process`)
func _two_shadows(_sun: float) -> void:
	pass


func _physics_process(dt: float) -> void:
	if not stands or not nigh:
		return
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			for c: Callable in ((zones[id] as Node3D).get("pticks") as Array):
				c.call(dt)


func _unhandled_input(ev: InputEvent) -> void:
	if stands and nigh and touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()


## the world has shifted its origin (it does so when the eye is four kilometres from it), or it is the first time
func _moved() -> void:
	_stood = global_position
	for key: String in ["cau.jar", "cau.pool", "cau.sun"]:      # (cd_caustic.gdshader has its pattern in the plan's metres)
		var m: Material = mats.call("mat", key)
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("stands", _stood)
	var hl: Node = touch.get("hl")
	if hl != null:      # (lines round things lie in the world's metres)
		for id: String in (hl.get("_made") as Dictionary).keys():
			hl.call("forget", id)
	_fog_eye = Vector3.INF


## by the citadel, or not: the walker has the feet that do not stick at a door jamb, and people are in the way; away from it all is as the world had it
func _near_it(on: bool) -> void:
	if on == nigh or walker == null:
		return
	nigh = on
	if _feet.is_empty():
		var own: Array = walker.get_children().filter(func(n: Node) -> bool: return n is CollisionShape3D and not (n as CollisionShape3D).disabled)
		var b := CharacterBody3D.new()
		SnWalker.round_foot(b)
		var ours: Array = b.get_children()
		for n: Node in ours:
			b.remove_child(n)
			walker.add_child(n)
		b.free()
		_feet = [own, ours]
	for j in 2:
		for c: CollisionShape3D in _feet[j]:
			if is_instance_valid(c):
				c.disabled = (j == 1) != on
	if folk != null:
		walker.collision_mask = (walker.collision_mask | People.SOLID) if on else (walker.collision_mask & ~People.SOLID)
	if not on:
		sky.shine.shadow_enabled = false


## put down somewhere (tests, pictures)
func stand(zone: String, lp: Vector3, lyaw := 0.0) -> void:
	var g: Vector3 = (frames.get(zone, Transform3D.IDENTITY) as Transform3D) * lp
	walker.global_position = there(g)
	walker.velocity = Vector3.ZERO
	world.set("_vel_y", 0.0)
	yaw = (frames.get(zone, Transform3D.IDENTITY) as Transform3D).basis.get_euler().y + deg_to_rad(lyaw)
	pitch = 0.0
	world.set("yaw", yaw)
	world.set("pitch", pitch)
	cam.global_position = there(g + Vector3(0, 1.62, 0))
	_enter(_zone_at(g + Vector3(0, 1.0, 0)), true)


static func _clear_zone_callables(z: Node) -> void:
	if z == null or not is_instance_valid(z):
		return
	for prop_nm: String in ["uses", "things", "ticks", "pticks"]:
		var arr_v: Variant = z.get(prop_nm)
		if arr_v is Array:
			(arr_v as Array).clear()


func _release_citadel_statics() -> void:
	if interiors_root != null and is_instance_valid(interiors_root):
		for ch: Node in interiors_root.get_children():
			_clear_zone_callables(ch)
	for z_v: Variant in zones.values():
		if z_v is Node:
			_clear_zone_callables(z_v as Node)
	for rec_v: Variant in _made.values():
		if rec_v is Array and (rec_v as Array).size() > 0 and (rec_v as Array)[0] is Node:
			_clear_zone_callables((rec_v as Array)[0] as Node)
	for q: Array in _drawn:
		if q.size() > 1 and q[1] is Node:
			_clear_zone_callables(q[1] as Node)
	Touch.forget_statics()
	People.forget()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_release_citadel_statics()
		for q: Array in _drawn:      # (dropped before it was all there)
			for n: Variant in [q[1], q[2]]:
				if n is Node and is_instance_valid(n) and (n as Node).get_parent() == null:
					(n as Node).free()
		_drawn.clear()
		if _first != null and is_instance_valid(_first):
			_first.free()
			_first = null


func _hide_town(hide: bool) -> void:
	if hide == _town_hid or world == null:
		return
	var em: Variant = world.get("erehwon_mount")
	var tn: Variant = em.get("node") if em is Object else null
	if tn is Node3D and is_instance_valid(tn):
		(tn as Node3D).visible = not hide
		_town_hid = hide


func _exit_tree() -> void:
	_hide_town(false)
	if walker != null and is_instance_valid(walker):
		_near_it(false)
		for c: Node in (_feet[1] if not _feet.is_empty() else []):
			if is_instance_valid(c):
				c.queue_free()
		_feet = []
	if mats != null:
		mats.call("stop_cooking")
	_release_citadel_statics()
