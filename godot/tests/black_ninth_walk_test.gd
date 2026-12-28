extends "res://tests/sanctum_walk_test.gd"
## THE HOUSE OF THE NINTH, WALKED: the Sanctum's own test (tests/sanctum_walk_test.gd, which says what every part asks) on another house. Its floors are flooded
## from the road to the roof, by the visitor's doors and by the house's own; then a body goes the visitor's way with the host's keys.
##   godot --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tests/black_ninth_walk_test.gd -- --part=names|things|reach|look|lamps|unseen|walk|doors
## `--zones=a,b`: only these are built (a half-built house may be asked about its finished half). `--part=doors`: a body goes through every secret door, and
## is not stopped by its leaf. The other options as there: `--in=`, `--rays=`, `--verbose`, `--sweep=`, `--prompts=`, `--from=`, `--to=`.
const Nine := preload("res://black_ninth/bn_plan.gd")
const Wares := preload("res://black_ninth/bn_wares.gd")
const Words := preload("res://black_ninth/bn_words.gd")

var some: PackedStringArray = []
var all_rooms: Array = []      # (`_reach` asks only after the rooms of zones that are there; an edge may lie beside one that is not)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


func _init() -> void:
	its_name = "black_ninth_walk"
	its_scene = "res://black_ninth.tscn"
	its_plan = Nine
	its_views = "res://black_ninth/views.json"
	its_goods = Wares
	its_reach = {"gorge": [60.0, 6.0, 30.0], "court": [6.0, 3.0, 8.0], "shell": [900.0, 900.0, 900.0], "mouth": [6.0, 4.0, 4.0], "deep": [6.0, 14.0, 6.0], "course": [6.0, 12.0, 8.0], "s9": [4.0, 3.0, 9.0], "s4": [4.0, 3.0, 4.0], "s5": [4.0, 3.0, 4.0]}
	its_out = ["gorge", "court", "shell"]
	its_skin = []
	its_loose = ["shell"]
	its_step = 0.25
	its_not_said = "player|click|quest|inventory|npc|spawn|level up|save game|the screen"      # (the Keeper of the Left-hand Book writes to whoever reads him, and says you)
	least = {"gaze": 200, "words": 5000, "shapes": 200, "pieces": 3, "chests": 0, "lies": 15, "parts": 10}


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--zones="):
			some = q.get_slice("=", 1).split(",", false)
	if not some.is_empty():      # (as many as there must be to have found anything: of the whole house, or of a room or two)
		least = {"gaze": 5, "words": 300, "shapes": 5, "pieces": 0, "chests": 0, "lies": 0, "parts": 0}
	if FileAccess.file_exists("res://black_ninth/bn_sim_plan.gd"):
		its_sim_plan = load("res://black_ninth/bn_sim_plan.gd")
	super._initialize()      # (the host reads `--zones=` for itself)
	its_notes = {}
	for id: String in (host.get("its_builders") as Dictionary):
		var t: Dictionary = (load((host.get("its_builders") as Dictionary)[id]) as Script).get_script_constant_map()
		if (some.is_empty() or some.has(id)) and t.has("NOTES"):
			its_notes[id] = t["NOTES"]
	its_lies = its_notes.keys()


func its_zones() -> Array:
	return some if not some.is_empty() else (host.get("its_order") as Array).filter(func(id: String) -> bool: return (host.get("its_builders") as Dictionary).has(id))


## what moves, and is a floor or a wall as long as nobody has touched it
const STANDS := ["Trap", "Worn", "PanA", "PanB", "PanBar", "Turn", "East", "ct_pan"]
func _stands(n: Node) -> bool:
	var nm := str(n.name)
	return STANDS.any(func(t: String) -> bool: return nm.begins_with(t) or nm.contains("_" + t))


## over an edge into the hands of a trap, or into the water that has them (bn_zone.gd, snare); or, where only some of the house is built, into a room that is not
func _caught(q: Dictionary) -> bool:
	var p: Vector3 = q["p"]
	var fall := minf(float(q["fall"]), 14.0)
	var zones: Dictionary = host.get("zones")
	var here: String = host.call("zone_of", p)
	var c: Vector3 = ((host.get("frames") as Dictionary)["course"] as Transform3D).affine_inverse() * p
	if (absf(c.x) < 8.0 and c.z < 0.0 and c.z > -69.0) or here == "deep" or (here == "dojo" and p.y > 0.5):      # (over the pits and off the beam one is meant to fall, and is set down again: those zones' own ticks)
		return true
	if here == "gorge" and float(q["fall"]) < 1.9:      # (from a giant's seat down to the stair beside it, or to the next man's: one lets oneself down, and walks on)
		return true
	for id: String in zones:
		var x := (zones[id] as Node3D).transform.affine_inverse()
		for s: Dictionary in (zones[id].get("snares") as Array):
			for d: Vector2 in [Vector2.ZERO, Vector2(0.45, 0), Vector2(-0.45, 0), Vector2(0, 0.45), Vector2(0, -0.45)]:
				var y := p.y
				while y > p.y - fall - 0.2:
					var lp := x * Vector3(p.x + d.x, y, p.z + d.y) - (s["at"] as Vector3)
					var h: Vector3 = s["r"] if s["r"] is Vector3 else Vector3(float(s["r"]), 1.2, float(s["r"]))
					if absf(lp.x) < h.x and absf(lp.y) < h.y and absf(lp.z) < h.z:
						return true
					y -= 0.2
	if not some.is_empty():
		for r: Dictionary in all_rooms:
			if not zones.has(r["zone"]) and p.y > float(r["y0"]) - 1.5 and p.y < float(r["y1"]) + 0.5:
				for g: PackedVector2Array in Geometry2D.offset_polygon(r["wp"], 2.2):
					if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), g):
						return true
	return false


# ------------------------------------------------------------------ what can be walked to
## where one is carried: [what it is called, zone, from, zone, to] (each in its zone's own axes)
func _carried() -> Array:
	var out: Array = [
		["up onto the ninth's plinth", "gorge", W(-3.3, 0.02, 7.0), "gorge", W(-4.6, 1.15, 7.0)],
		["down by the cushion", "temple", W(0.0, 0.1, 9.6), "under", W(4.6, 0.02, 10.4)],
		["out by the Abbot's leave", "under", W(-3.0, 0.02, 21.2), "gorge", W(-12.4, 0.1, 2.45)],
		["up behind the eyes", "mouth", W(1.1, 0.6, -20.2), "mouth", W(0.0, 4.44, -17.3)],
		["up a rope to the beam", "dojo", W(4.0, 0.02, -26.8), "dojo", W(4.5, 6.24, -26.6)],
		["up in the pan", "s3", W(3.42, 0.03, 2.2), "s4", W(5.75, 0.05, 0.0)],
		["round with a glass that is none", "s5", W(5.75, 0.05, -1.57), "s5", W(7.6, 0.05, -1.57)],
		["up the sleepers' ladder", "s6", W(5.6, 0.02, 7.62), "s7", W(5.6, 0.05, 4.85)],
		["down the sleepers' ladder", "s7", W(5.6, 0.02, 4.95), "s6", W(5.6, 0.05, 7.62)],
		["out by the gilt door, into the net", "s7", W(9.0, 0.02, 1.4), "s6", W(4.6, 0.08, 1.4)],
		["down with the floor, after bowing", "s8", W(0.0, 0.02, 1.4), "s7", W(0.0, 0.08, 2.5)],
		["up to the morning", "s9", W(2.92, 0.02, -3.4), "s9", W(1.75, 6.54, -1.75)],
	]
	var Course: Dictionary = (load("res://black_ninth/bn_z_course.gd") as Script).get_script_constant_map()
	var back: Array = Course["BACK"]
	for i in range(1, back.size()):      # (jumped: its own fork drove a body from the start to the bell)
		out.append(["to the %d. of the course's stands" % (i + 1), "course", back[i - 1], "course", back[i]])
	for q: Array in [["deep", "Climb the ladder", "Climb down"]]:
		if not (host.get("zones") as Dictionary).has(q[0]):
			continue
		var a0 := _find(q[0], q[1])
		var b0 := _find(q[0], q[2])
		if not a0.is_empty() and not b0.is_empty():
			var p: Vector3 = a0["p"]
			var t: Vector3 = b0["p"]
			var d := (t - p) * W(1, 0, 1)
			out.append(["up the ladder in the %s" % q[0], q[0], p - W(0, 1.3, 0) - d.normalized() * 0.4, q[0], t - W(0, 0.68, 0) + d.normalized() * 0.37])
	return out


func _flood() -> void:
	a = Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state, {"step": its_step})
	a.call("skip_moving", root, _stands)
	var rooms: Array = host.get("rooms")
	all_rooms = rooms
	for q: Dictionary in rooms:
		q["_wp"] = q["wp"]
		q["more"] = Plan.behind(q).map(func(e: Array) -> PackedVector2Array: return e[0])
	a.set("inside", Audit.in_plan(rooms, Nine.LINKS, 0.5, 4.2))
	var zones: Dictionary = host.get("zones")
	var t := Time.get_ticks_msec()
	# from the road; or, in a house of which only some of it is there, from wherever each zone says that one begins
	var first: Array = []
	if some.is_empty():
		first = [w("gorge", (zones["gorge"] as Node).get_meta("start")[0])]
	else:
		for id: String in some:
			if zones.has(id) and (zones[id] as Node).has_meta("start"):
				first.append(w(id, (zones[id] as Node).get_meta("start")[0]))
	a.call("flood", first)
	rides = _carried().filter(func(q: Array) -> bool: return zones.has(q[1]) and zones.has(q[3])).map(func(q: Array) -> Array: return [q[0], w(q[1], q[2]), w(q[3], q[4])])
	var open := rides.duplicate()
	var again := true
	while again:
		again = false
		for q: Array in open.duplicate():
			if int(a.call("near", q[1], 1.6, 1.0)) >= 0:
				open.erase(q)
				a.call("flood", [q[2]])
				again = true
	for q: Array in open:
		ok("%s can be got to" % q[0], false, l(q[1]))
	for q: Array in rides:
		if int(a.call("near", q[2], 0.9, 0.5)) < 0:
			ok("%s one arrives on a floor" % q[0], false, l(q[2]))
	var n := (a.get("pos") as PackedVector3Array).size()
	print("  %d cells of floor (%d m2) in %.1f s, %d questions" % [n, n / 16, (Time.get_ticks_msec() - t) / 1000.0, a.get("asked")])


## out through what is open to the sky: over the road, a court, the course, an outside stair, a bridge, the roof
func _to_the_sky(_zn: String, p: Vector3, d: Vector3, open: Dictionary) -> bool:
	for s in range(0, 120):
		var q := p + d * (0.5 * s)
		for id: String in open:
			if q.y > float(open[id]["y0"]) - 0.5 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.z), open[id]["wp"]):
				return true
	return false


func _people() -> void:
	if its_sim_plan == SimPlan or not (its_sim_plan as GDScript).can_instantiate():
		print("       (nobody lives here yet)")
		return
	super._people()


func _asked(p: Vector3) -> bool:
	return some.is_empty() or str(host.call("zone_of", p)) != ""


## what only this house has: the bowl, the threads that are paid, the balance's sixth, the prism in its ninth socket
func _own_things() -> void:
	var zones: Dictionary = host.get("zones")
	var bad: Array = []
	# --- every storey's hook takes its thread, and then its trap is a floor, a stair, a cup of tea
	for h: String in Nine.EIGHT:
		var hook := {}
		for id: String in zones:
			for u: Dictionary in (zones[id].get("uses") as Array):
				if str(u.get("id", "")).contains("hook") and str(u.get("name", "") + str(u.get("sub", "")) + str(u.get("prompt", ""))).to_lower().contains(h):
					hook = u
		if hook.is_empty() and some.is_empty():
			bad.append("%s: no hook" % h)
	ok("there is a hook for each of the eight threads", bad.is_empty(), _list(bad))


## (rooms of zones that are not there are not asked after)
func _reach() -> void:
	if not some.is_empty():
		host.set("rooms", (host.get("rooms") as Array).filter(func(q: Dictionary) -> bool: return some.has(q["zone"])))
	super._reach()


# ------------------------------------------------------------------ every secret door, with a body
func _physics_process(dt: float) -> bool:
	if part == "doors" and frame == 3:
		frame += 1
		part = "doors!"
		_flood()
		_doors()
		return false
	return super._physics_process(dt)


## (its steps are played by the same player as the visitor's way)
func _doors() -> void:
	steps = []
	at = 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		for d: Dictionary in (zones[id].get("doors") as Array):
			if not d.has("pivot"):
				continue
			steps.append(["name", "%s %s" % [id, d.get("name", "")]])
	print("  doors: %d" % steps.size())


# ------------------------------------------------------------------ the visitor's way
func _route() -> void:
	steps = []
	at = 0
