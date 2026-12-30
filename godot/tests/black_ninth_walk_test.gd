extends "res://tests/sanctum_walk_test.gd"
## THE HOUSE OF THE NINTH, WALKED: the Sanctum's own test (tests/sanctum_walk_test.gd, which says what every part asks) on another house. Its floors are flooded
## from the road to the roof, by the visitor's doors and by the house's own; then a body goes the visitor's way with the host's keys.
##   godot --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tests/black_ninth_walk_test.gd -- --part=names|things|reach|look|lamps|unseen|walk|doors|house|week|folk|bounce
## `--zones=a,b`: only these are built (a half-built house may be asked about its finished half). `--part=doors`: a body goes through every secret door, and
## is not stopped by its leaf. The other options as there: `--in=`, `--rays=`, `--verbose`, `--sweep=`, `--prompts=`, `--from=`, `--to=`.
const Way := preload("res://black_ninth/bn_wallway.gd")
const Nine := preload("res://black_ninth/bn_plan.gd")
const Wares := preload("res://black_ninth/bn_wares.gd")
const Words := preload("res://black_ninth/bn_words.gd")
const Week := preload("res://black_ninth/bn_court_week.gd")
var Touch: GDScript = load("res://sanctum/sn_touch.gd")

var some: PackedStringArray = []
var stretches: Array = []      # (the ways of the walk: [name, the zones it needs, its steps, where it begins])
var faults := -1               # (how many there were when this stretch began)
var all_rooms: Array = []      # (`_reach` asks only after the rooms of zones that are there; an edge may lie beside one that is not)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


func _init() -> void:
	its_name = "black_ninth_walk"
	its_scene = "res://black_ninth.tscn"
	its_plan = Nine
	its_views = "res://black_ninth/views.json"
	its_goods = Wares
	its_across = true
	its_casts = 1 << 17      # (Kit.STANDS)
	its_patience = 160
	its_reach = {"gorge": [60.0, 6.0, 30.0], "court": [6.0, 3.0, 8.0], "shell": [900.0, 900.0, 900.0], "mouth": [6.0, 4.0, 4.0], "deep": [6.0, 14.0, 6.0], "course": [6.0, 12.0, 8.0], "under": [5.2, 2.0, 1.2], "s9": [4.0, 3.0, 9.0], "s4": [4.0, 3.0, 4.0], "s5": [4.0, 3.0, 4.0]}
	its_out = ["gorge", "court", "shell"]
	its_skin = []
	its_loose = ["shell"]
	its_step = 0.25
	its_not_said = "player|click|quest|inventory|npc|spawn|level up|save game|the screen"      # (the Keeper of the Left-hand Book writes to whoever reads him, and says you)
	least = {"gaze": 200, "words": 5000, "shapes": 200, "pieces": -1, "chests": 0, "lies": 15, "parts": 10}


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--zones="):
			some = q.get_slice("=", 1).split(",", false)
	if not some.is_empty():      # (as many as there must be to have found anything: of the whole house, or of a room or two)
		least = {"gaze": 5, "words": 300, "shapes": 5, "pieces": -1, "chests": 0, "lies": 0, "parts": 0}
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
## as black_ninth.gd `_show_neighbours` has it: a pair with a joint sees one another near its places only, every other pair by `sees`
func _together(zn: String, eyes: PackedVector3Array) -> Array:
	var zones: Dictionary = host.get("zones")
	var own: Node = zones[zn]
	var near: Array = []
	for o: String in zones:
		var j: Array = Nine.joint(zn, o)
		if o != zn and not j.is_empty():
			near.append([o, j])
	# (a zone may ask where one stands before it says what it sees: so whoever looks is stood there first)
	var asks := own.has_meta("shut")
	var body: Node3D = host.get("walker")
	var was := body.global_position
	var by := {}
	for e: Vector3 in eyes:
		var ids: Array = [zn]
		if asks:
			body.global_position = e
		if not asks or not bool((own.get_meta("shut") as Callable).call()):
			for o: String in ((own.get("spec") as Dictionary).get("sees", []) as Array):
				if zones.has(o) and o not in ids and Nine.joint(zn, o).is_empty():
					ids.append(o)
		for q: Array in near:
			for p: Vector3 in q[1][3]:
				if e.distance_to(p) < float(q[1][2]) and q[0] not in ids:
					ids.append(q[0])
		ids.sort()
		if not by.has(ids):
			by[ids] = PackedVector3Array()
		var some: PackedVector3Array = by[ids]
		some.append(e)
		by[ids] = some
	if asks:
		body.global_position = was
		(own.get_meta("shut") as Callable).call()
	return by.keys().map(func(ids: Array) -> Array: return [ids, by[ids]])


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
	for b: Node in root.find_children("Person*", "StaticBody3D", true, false):      # (the residents: they are not what the house is built of)
		(a.get("skip") as Array).append((b as StaticBody3D).get_rid())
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


## a builder here asks whether a name is taken before he gives it (BnMats.again): two that mean two things by one name are never caught by the shared table
func _names() -> void:
	super._names()
	var got: Array = (load("res://black_ninth/tools/name_clash.gd") as Script).call("hidden", its_zones())
	var l: Array = (got[0] as Array).map(func(q: Array) -> String: return "%s: %s" % [q[0], " / ".join((q[1] as Dictionary).values().map(func(z: Array) -> String: return ", ".join(z)))])
	ok("nor does one that a zone finds given already (%d names, zone by zone)" % int(got[1]), l.is_empty(), _list(l))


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
	host.call("give", "cord", 1 - mini(1, int(host.call("carries", "cord"))))
	var n := 0
	for h: String in Nine.EIGHT:
		var hooks: Array = []
		for id: String in zones:
			hooks.append_array((zones[id].get("uses") as Array).filter(func(u: Dictionary) -> bool: return str(u.get("hook", "")) == h))
		if hooks.size() != 1 and (some.is_empty() or hooks.size() > 1):
			bad.append("%s: %d hooks" % [h, hooks.size()])
		for u: Dictionary in hooks:
			n += 1
			var had := bool(host.call("paid", h))
			(u["act"] as Callable).call({})
			if had or not bool(host.call("paid", h)) or not (Touch.call("_gone", u) as bool):
				bad.append("%s: %s" % [h, "paid before" if had else "not paid, or still asked for"])
	ok("there is a hook for each of the eight threads (%d), it takes its thread, and asks no more" % n, bad.is_empty(), _list(bad))


## (rooms of zones that are not there are not asked after)
func _reach() -> void:
	if not some.is_empty():
		host.set("rooms", (host.get("rooms") as Array).filter(func(q: Dictionary) -> bool: return some.has(q["zone"])))
	super._reach()
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--cells="):
			_cells(q.substr(8))
	_flown()


## every place where one can stand, written down room by room: {room or "zone, between": [zone, [x, y, z, x, y, z ...]]}, for sanctum/tools/trespass.py, which asks whose
## things stand there
func _cells(file: String) -> void:
	var out := {}
	var by := _by_room()
	for at: String in by:
		var flat: Array = []
		for p: Vector3 in (by[at][1] as PackedVector3Array):
			flat.append_array([snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)])
		out[at] = [by[at][0], flat]
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()


## what moves stays in the house. Each zone's clock is run through its first two minutes, and every drawn thing asked where it is: for the first hundred seconds two of the
## dojo's eight limbs were thirty kilometres below it, and no part, picture or flood had said so (a clock that began at -99, squared)
func _flown() -> void:
	var zones: Dictionary = host.get("zones")
	var was: String = str(host.get("active"))
	var bad := {}
	var n := 0
	for id: String in zones:
		var z := zones[id] as Node3D
		if id in ["gorge", "shell"] or z == null:      # (the land, the sky's birds)
			continue
		var box := AABB()
		for r: Dictionary in all_rooms:
			if str(r["zone"]) == id:
				for q: Vector2 in (r["wp"] as PackedVector2Array):
					for y: float in [float(r["y0"]) - float(r.get("low", 0.0)), float(r["y1"])]:
						box = AABB(Vector3(q.x, y, q.y), Vector3.ZERO) if box.size == Vector3.ZERO and box.position == Vector3.ZERO else box.expand(Vector3(q.x, y, q.y))
		box = box.grow(40.0)
		host.set("active", id)
		var all: Array = z.find_children("*", "GeometryInstance3D", true, false)
		n += all.size()
		for sec in 12:
			for t: Callable in (z.get("ticks") as Array):
				for j in 4:
					t.call(0.1 if j < 3 else 9.7)
			for g: Node3D in all:
				if is_instance_valid(g):
					var c := g.global_transform * (g as GeometryInstance3D).get_aabb().get_center()
					if not (c.is_finite() and box.has_point(c)):
						bad["%s: %s at %s" % [id, z.get_path_to(g), c.snappedf(0.1)]] = true
	host.set("active", was)
	ok("nothing that moves has flown away (%d drawn things, through two minutes of each zone's clock)" % n, bad.is_empty() and n > 20, _list(bad.keys()))


## (a case of drawers has a line round the whole of it as well as one round each drawer: as many as the zones that are there say they have)
func _things(ends := true) -> void:
	var n := 0
	for id: String in (host.get("zones") as Dictionary):
		for q: Dictionary in ((load((host.get("its_builders") as Dictionary)[id]) as Script).get_script_constant_map().get("HOLDS", []) as Array):
			n += int(str(q["is"]) == "case")
	least["chests"] = n
	await super._things(ends)


# ------------------------------------------------------------------ loose things that do not lie on anything: where they would
## `--part=settle` prints for each of them the nearest place where it lies flat and has nothing in it: SETTLE zone thing x y z -> x y z (tools/settle.py writes it down)
func _settle() -> void:
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var L := Look.new()
		L.add(id, zones[id], func(g: Node) -> bool: return not str((zones[id] as Node).get_path_to(g)).contains("Lies_"))
		var tm: TriangleMesh = (L.get("_g") as Dictionary)[id]["tm"]
		var X: Transform3D = zones[id].global_transform
		for u: Dictionary in (zones[id].get("uses") as Array):
			if not u.has("on") or str(u["kind"]) != "take":
				continue
			var m: Node3D = u["shapes"][0]
			var b := KItemThumbs.bounds(m)
			var on: Vector3 = u["on"]
			var turned := m.global_transform.basis
			var best: Array = []
			for ring in range(0, 24):
				for a0 in (1 if ring == 0 else 6 + ring * 2):
					var an := TAU * a0 / float(6 + ring * 2)
					var c := on + Vector3(cos(an), 0, sin(an)) * (0.015 * ring)
					var ys: Array = []
					var foot: Array = []
					for q: Vector2 in [Vector2(0, 0), Vector2(-0.42, -0.42), Vector2(0.42, -0.42), Vector2(0.42, 0.42), Vector2(-0.42, 0.42)]:
						var p := X * c + turned * (b.get_center() * Vector3(1, 0, 1) + Vector3(q.x * b.size.x, 0.0, q.y * b.size.z))
						foot.append(p)
						var h := tm.intersect_segment(p + Vector3(0, 0.10, 0), p - Vector3(0, 0.35, 0))
						if h.is_empty():
							break
						ys.append((h["position"] as Vector3).y)
					if ys.size() < 5 or float(ys.max()) - float(ys.min()) > 0.004:
						continue
					var y := (float(ys.max()) + float(ys.min())) * 0.5
					var free := true
					for p: Vector3 in foot:
						free = free and tm.intersect_segment(Vector3(p.x, y + 0.006, p.z), Vector3(p.x, y + maxf(b.size.y, 0.03), p.z)).is_empty()
					if free:
						best = [c.x, y - X.origin.y - b.position.y, c.z]
						break
				if not best.is_empty():
					break
			if best.is_empty():
				print("SETTLE %s %s %.3f %.3f %.3f -> nowhere near" % [id, u["name"], on.x, on.y, on.z])
				print("       (it is %.2f x %.2f; the heights round it, 5 cm a step, x to the right from %.2f, z downward from %.2f)" % [b.size.x, b.size.z, on.x - 0.35, on.z - 0.35])
				for r in 15:
					var line := "      "
					for c in 15:
						var p := X * (on + Vector3(0.05 * (c - 7), 0, 0.05 * (r - 7)))
						var h := tm.intersect_segment(p + Vector3(0, 0.35, 0), p - Vector3(0, 0.60, 0))
						line += "    .  " if h.is_empty() else " %6.3f" % ((h["position"] as Vector3).y - X.origin.y)
					print(line)
			elif on.distance_to(Vector3(best[0], best[1], best[2])) > 0.0035:
				print("SETTLE %s %s %.3f %.3f %.3f -> %.3f %.3f %.3f" % [id, u["name"], on.x, on.y, on.z, best[0], best[1], best[2]])
	_end()


# ------------------------------------------------------------------ every secret door, with a body
func _physics_process(dt: float) -> bool:
	if part == "list" and frame == 3:      # (what there is to press, look at, open and take, by zone: for whoever writes a way through it, or views of it)
		frame += 1
		for id: String in (host.get("zones") as Dictionary):
			for u: Dictionary in ((host.get("zones") as Dictionary)[id].get("uses") as Array):
				print("LIST %s | %s | %s | %s | %.1f | %s" % [id, Touch.get("Things").call("kind_of", u), u["prompt"], (u["p"] as Vector3).snappedf(0.01), float(u["reach"]), str(u.get("name", ""))])
		_end()
		return false
	if part == "settle" and frame == 3:
		frame += 1
		part = "settle!"
		_settle()
		return false
	if part == "house" and frame == 3:
		frame += 1
		part = "house!"
		_flood()
		_house()
		_end()
		return false
	if part == "bounce" and frame == 3:
		frame += 1
		part = "bounce!"
		_bounce()          # (the Sanctum's own question, asked in `reach` too: no more than 32 lamps to a box)
		_lit_rooms()
		_end()
		return false
	if part == "week" and frame == 3:
		frame += 1
		part = "week!"
		_flood()
		_week()
		return false
	if part == "folk" and frame == 3:
		frame += 1
		part = "week!"
		_flood()
		_folk()
		return false
	if part == "week!" and not done:      # (it waits for frames of its own, and ends the run)
		return false
	if part == "doors" and frame == 3:
		frame += 1
		part = "doors!"
		_flood()
		_every_door()
		return false
	return super._physics_process(dt)


## WHAT THE DAY OF THE WEEK PUTS INTO THE LOWER COURT (bn_court_week.gd: stalls, bales, lines of wet cloth, fires for those who saddle) stands in nobody's way on
## that day. The residents walk by a graph that knows nothing of it: so those hours are let go by, two minutes at a time, and everybody in the yard is asked what he stands in
const LAID := [["the mules' night", 182, 19.1, 23.9], ["the morning after the great raid", 183, 4.6, 11.9], ["the dyeing day", 184, 8.1, 20.4], ["an ordinary day", 185, 6.0, 18.0], ["the market", 186, 8.1, 17.9], ["the muster", 188, 20.1, 21.9]]


func _week() -> void:
	var z: Node3D = (host.get("zones") as Dictionary).get("court")
	var sim: Object = host.get("sim")
	ok("there is a yard for the week to happen in", z != null and z.has_meta("week") and sim != null)
	if z == null or sim == null:
		_end()
		return
	for q: Array in LAID:
		var bad: Array = []
		var n := 0
		host.set("sim_hour", float(q[2]))      # (the house keeps the clock: set by itself, the sim is put back in the next frame)
		host.call("do_day", float(q[1]))
		for i in 4:
			(z.get_meta("week") as Callable).call(posmod(int(q[1]), 7), float(q[2]))
			await physics_frame
		var end := float(q[1]) * 1440.0 + float(q[3]) * 60.0
		while float(sim.get("clock_min")) < end:
			sim.call("step_minutes", 2.0)
			var stood: Array = (sim.get("beasts") as Array).filter(func(b: Dictionary) -> bool: return str(b["state"]) == "stands" and str(b["zone"]) == "court")
			for c: Dictionary in sim.get("citizens"):
				var cp: Dictionary = c["cp"]
				var p: Vector3 = cp["pos3"]
				if not bool(cp["drawn"]) or absf(p.y + 12.0) > 0.5 or str(host.call("zone_of", p + Vector3(0, 0.8, 0))) != "court":
					continue
				n += 1
				var what := ""
				var s: Dictionary = a.call("stands", p, 0.16, 0.45, 1.6)
				if not s.is_empty():
					what = _thing(s["what"])
				var lp := w("court", Vector3.ZERO) * -1.0 + p
				if int(q[1]) % 7 == 2 and what == "":      # (a wet cloth has no body: a visitor may push it aside)
					for r: Array in Week.LINES:
						if absf(lp.z - float(r[0])) < 0.22 and (lp.x < float(r[1]) and lp.x > float(r[2]) or lp.x < float(r[3]) and lp.x > float(r[4])):
							what = "a wet cloth"
				for b: Dictionary in stood:
					if what != "" or (b["at"] as Vector3).distance_squared_to(p) > 4.0:
						continue
					var bp := Transform3D(Basis(Vector3.UP, float(b["yaw"])), b["at"]).affine_inverse() * p
					if absf(bp.x) < 0.30 and absf(bp.z) < 0.95:
						what = "%s, a %s" % [str(b["id"]), str(b["kind"])]
				if what != "":
					bad.append({"p": p, "t": "%s %s%s at %s, %05.2f h: in %s" % [str(c["id"]), str(c["act"]), "*" if bool(cp["moving"]) else "", l(p), fposmod(float(sim.get("clock_min")) / 60.0, 24.0), what]})
		var heaps: Array = (a.get_script() as Script).call("gathered", bad, 0.7)
		ok("%s: nobody stands in what lies about or walks through it (%d places asked)" % [q[0], n], bad.is_empty(), _list(heaps.map(func(e: Dictionary) -> String: return "%d x %s" % [int(e.get("n", 1)), e["t"]]), 24))
	_end()


## AND EVERYWHERE ELSE: who walks keeps to one side of his way, gives way to whoever comes, cuts a corner; so the ways being free down their middle (`reach`) is
## not enough. One week goes by, two minutes at a time, and everybody who is on his feet and under way is asked what he is in
## what is walked through and may be: the Purse's veil (he alone goes behind it), the border on the road (nobody sees it, and it stops only the visitor), and the great
## chair and the bench at the grindstone, by whoever gets up from them
const THROUGH := [["s3", Vector3(5.8, 2.35, 0.14)], ["gorge", Vector3(7.18, 4.20, 8.07)], ["s9", Vector3(0.92, 1.5, 0.92)], ["dojo", Vector3(1.31, 0.72, 0.44)]]


func _seat(sim: Object, st: Array) -> Vector3:
	var p: Dictionary = (sim.get("places") as Dictionary)[st[0]]
	return ((p["whats"] as Array)[st[1]] as Dictionary).get("at", (p["spots"] as Array)[st[1]])


func _folk() -> void:
	var sim: Object = host.get("sim")
	var here: Dictionary = host.get("zones")
	var bad: Array = []
	var n := 0
	host.set("sim_hour", 0.0)
	host.call("do_day", 182.0)
	for i in 4:
		await physics_frame
	var end := 189.0 * 1440.0
	while float(sim.get("clock_min")) < end:
		sim.call("step_minutes", 2.0)
		var now := float(sim.get("clock_min"))
		for z: Node3D in here.values():      # (what only this day of the week, or this hour, has standing there)
			if z.has_meta("week"):
				(z.get_meta("week") as Callable).call(posmod(int(now / 1440.0), 7), fposmod(now / 60.0, 24.0))
		for c: Dictionary in sim.get("citizens"):
			var cp: Dictionary = c["cp"]
			if not bool(cp["drawn"]) or not bool(cp["moving"]):
				continue
			var p: Vector3 = cp["pos3"]
			if not here.has(str(host.call("zone_of", p + Vector3(0, 0.8, 0)))):
				continue
			if p.distance_to(c["bed"]) < 2.5 or c.has("stand") and _seat(sim, c["stand"]).distance_to(p) < 1.1:      # (he climbs into his bed, or sits down)
				continue
			n += 1
			var s: Dictionary = a.call("stands", p, 0.15, 0.50, 1.55)
			if not s.is_empty() and not THROUGH.any(func(q: Array) -> bool: return (s["what"]["size"] as Vector3).distance_to(q[1]) < 0.02 and str(s["what"]["body"]).contains(q[0])):
				var t: float = sim.get("clock_min")
				bad.append({"p": p, "t": "%s %s at %s, day %d %05.2f h: in %s" % [str(c["id"]), str(c["act"]), l(p), int(t / 1440.0), fposmod(t / 60.0, 24.0), _thing(s["what"])]})
	var heaps: Array = (a.get_script() as Script).call("gathered", bad, 0.8)
	heaps.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.get("n", 1)) > int(y.get("n", 1)))
	ok("nobody walks through anything, all week (%d places asked, %d of them bad, in %d spots)" % [n, bad.size(), heaps.size()], bad.is_empty(), _list(heaps.map(func(e: Dictionary) -> String: return "%d x %s" % [int(e.get("n", 1)), e["t"]]), 80))
	_end()


## THE HOUSE'S OWN WAY: up the hollow pillar and through the walls, from the cistern to the black room, without one step on the visitors' stairs. (The flood says
## that every one of its floors is reached; it does not say that they are one way: a landing cut off from the next flight is reached from the room beside it)
func _house() -> void:
	var zones: Dictionary = host.get("zones")
	var stops: Array = []      # [what, where]: from the top down
	if zones.has("s9"):
		stops.append(["the black room's panel", w("s9", W(6.0, 0, -1.06))])
	for n in range(8, 1, -1):
		if not zones.has("s%d" % n):
			stops.append([])
			continue
		var m: Array = Way.marks(n)
		for j in range(m.size() - 1, -1, -1):
			if j == 1 and n != 8:      # (the door's own place is on the way between two others)
				continue
			stops.append(["storey %d's lane, %s" % [n, "its foot" if j == 0 else "its head" if j == m.size() - 1 else "a landing"], w("s%d" % n, m[j])])
	if zones.has("kora"):
		var c := Nine.HOLLOW as Vector2
		for q: Array in [["the pillar's head", 15.0, 0.55], ["the pillar, at the temple's floor", 0.0, 0.55], ["the pillar's foot", -12.0, 0.55]]:
			var got := Vector3.INF
			for t in 24:
				var p := Vector3(c.x + 1.25 * cos(t * PI / 12.0), float(q[1]), c.y + 1.25 * sin(t * PI / 12.0))
				if int(a.call("near", p, 0.35, 0.35)) >= 0:
					got = p
					break
			ok("%s has a floor" % q[0], got != Vector3.INF, l(Vector3(c.x, q[1], c.y)))
			if got != Vector3.INF:
				stops.append([q[0], got])
	if zones.has("under"):
		stops.append(["behind the course of stone", Vector3(-9.0, -11.95, -6.85)])
	var last: Array = []
	for q: Array in stops:
		if q.is_empty():
			last = []
			continue
		if last.is_empty():
			last = q
			continue
		var way: PackedVector3Array = a.call("path", last[1], q[1])
		var why := ""
		if way.is_empty():
			var i: int = a.call("near", last[1], 2.0, 1.2)
			var j: int = a.call("near", q[1], 2.0, 1.2)
			why = "from %s to %s; %s" % [l(last[1]), l(q[1]), "nobody can stand at the first" if i < 0 else "nobody can stand at the second" if j < 0 else _cut(i, j)]
		var long := 0.0
		for m in way.size() - 1:
			long += way[m].distance_to(way[m + 1])
		var straight := (last[1] as Vector3).distance_to(q[1])
		var short := long <= straight * 2.6 + 4.0      # (two pieces of the wall's stair that are cut in the middle are still joined: by the guests' rooms)
		if not way.is_empty() and not short:
			why = "by a way about, %.0f m where it is %.0f: %s" % [long, straight, "; ".join(Array(way).filter(func(p: Vector3) -> bool: return way.find(p) % maxi(1, way.size() / 9) == 0).map(func(p: Vector3) -> String: return l(p)))]
		ok("the house's own way: %s to %s" % [last[0], q[0]], not way.is_empty() and short, why)
		last = q


## `--part=bounce`: THE LIGHT A ROOM THROWS BACK IS LIT WHERE ONE STANDS IN IT (bn_bounce.gd). From the middle of every room that has a box of its own, and from half way to each of its
## corners, four ways round: the box one stands in is lit, and none lies on one's head that was baked round the next room. A room that has none has an air of its own that says how
## dark it is. (Which meshes touch more than two boxes is printed; it is no fault as long as the two that count are the right ones)
func _lit_rooms() -> void:
	var zones: Dictionary = host.get("zones")
	var b: RefCounted = (load("res://black_ninth/bn_bounce.gd") as GDScript).new(zones, host.get("rooms"))
	for t: String in b.call("say"):
		print("  " + t)
	var boxes: Array = b.get("boxes")
	var dark: PackedStringArray = []
	var strange: PackedStringArray = []
	var bare: PackedStringArray = []
	var asked := 0
	var with := 0
	for r: Dictionary in host.get("rooms"):
		if not zones.has(r["zone"]):
			continue
		var z: Node3D = zones[r["zone"]]
		var p: PackedVector2Array = r["wp"]
		var mid := Vector2.ZERO
		for q: Vector2 in p:
			mid += q / p.size()
		var up := minf(1.62, (float(r["y1"]) - float(r["y0"])) * 0.7)
		if not boxes.any(func(q: Dictionary) -> bool: return (q["home"] as Array).has(r["id"])):
			var at := z.global_transform.affine_inverse() * Vector3(mid.x, float(r["y0"]) + up, mid.y)
			var airs: Array = (z.get_meta("lane", []) as Array) + (z.get_meta("airs", []) as Array)
			var own := bool((z.get("spec") as Dictionary).get("sky", false))
			for q: Dictionary in airs:
				if (q["box"] as AABB).has_point(at):
					own = own or (bool(q.get("sky", false)) and not q.get("pane", false)) or float(q.get("amb", 0.0)) >= 0.1
					break
			if not own:
				bare.append("%s at %s" % [r["id"], l(z.global_transform * at)])
			continue
		with += 1
		var from: Array = [mid]
		for q: Vector2 in p:
			from.append(mid.lerp(q, 0.55))
		for q: Vector2 in from:
			if not Geometry2D.is_point_in_polygon(q, p):
				continue
			var eye := Vector3(q.x, float(r["y0"]) + up, q.y)
			(host.get("cam") as Camera3D).global_position = eye
			host.set("active", r["zone"])
			host.call("_show_neighbours", eye.y)
			for w in 4:
				asked += 1
				var lit: Array = (b.call("order", eye, Vector3(sin(w * PI * 0.5), 0.0, cos(w * PI * 0.5)), r["zone"]) as Array).filter(func(t: Array) -> bool: return t[2] and ((t[1] as Dictionary)["is"] as AABB).has_point(eye))
				if not lit.any(func(t: Array) -> bool: return t[1]["zone"] == r["zone"]):
					dark.append("%s at %s" % [r["id"], l(eye)])
				for t: Array in lit:
					if t[1]["zone"] != r["zone"]:
						strange.append("%s lies in %s at %s" % [t[1]["id"], r["id"], l(eye)])
	ok("a room's own light is lit wherever one stands in it (%d rooms, asked %d times)" % [with, asked], dark.is_empty() and with > 0, "; ".join(dark.slice(0, 6)))
	ok("and no other's", strange.is_empty(), "; ".join(strange.slice(0, 6)))
	ok("a room that throws nothing back has an air of its own", bare.is_empty(), "; ".join(bare))


## where two pieces of floor that ought to be one come nearest to each other
func _cut(i: int, j: int) -> String:
	var pos: PackedVector3Array = a.get("pos")
	var star: AStar3D = a.get("star")
	var one: Array = []
	var two: Array = []
	for k in pos.size():
		if pos[k].distance_to(pos[i]) < 26.0 or pos[k].distance_to(pos[j]) < 26.0:
			if not star.get_id_path(i, k).is_empty():
				one.append(k)
			elif not star.get_id_path(j, k).is_empty():
				two.append(k)
	var best := [INF, 0, 0]
	for k: int in one:
		for m: int in two:
			var d := pos[k].distance_squared_to(pos[m])
			if d < float(best[0]):
				best = [d, k, m]
	return "nothing near" if is_inf(best[0]) else "%d cells and %d cells, nearest %.2f m apart at %s and %s" % [one.size(), two.size(), sqrt(best[0]), l(pos[best[1]]), l(pos[best[2]])]


## [E] in front of it, from either side, and then straight through: the leaf (0.16 m thick, hung on its edge) has to be out of the way of a body 0.72 m wide.
## Its steps are played by the same player as the visitor's way
func _every_door() -> void:      # (`_doors` is the Sanctum's: its doors that want something)
	steps = []
	at = 0
	var zones: Dictionary = host.get("zones")
	var n := 0
	for id: String in zones:
		for d: Dictionary in ((zones[id] as Node).get_meta("pivots", []) as Array):
			n += 1
			var nm := "%s, %s" % [id, d["name"]]
			var xf: Transform3D = (zones[id] as Node3D).transform * (d["xf"] as Transform3D)
			var side := [_beside(xf, -1.0, float(d["w"])), _beside(xf, 1.0, float(d["w"]))]      # (as its two uses: the wall's side, the room's)
			if side[0] == Vector3.INF or side[1] == Vector3.INF:
				ok("%s: there is a floor on both sides of it" % nm, false, "none on the %s" % ("room's" if side[0] != Vector3.INF else "wall's"))
				continue
			steps.append(["name", nm])
			for j: int in [1, 0]:
				var u: Dictionary = (d["uses"] as Array)[j]
				var to_: Vector3 = side[1 - j]
				var s := 2.0 * j - 1.0
				steps.append(["do", func() -> void:
					_put(id, side[j], xf.origin)])
				steps.append(["until", "%s has shut itself" % nm, func() -> bool: return float(d["open"]) == 0.0, 12.0])
				steps.append(["press", id, str(u["prompt"]), _nth(id, u)])
				steps.append(["do", func() -> void:
					if float(d["held"]) < 1.0:      # (it is locked, and has said so: held open here for the sake of its leaf)
						if verbose:
							print("       (%s is locked)" % nm)
						d["dir"] = s
						d["held"] = 6.0])
				var l := (zones[id] as Node3D).transform.affine_inverse()
				for q: Vector3 in [xf * Vector3(0, 0, 0.75 * s), xf * Vector3(0, 0, -0.75 * s), to_]:
					steps.append(["line", id, l * q])
				steps.append(["ok", "%s: through it from the %s" % [nm, "room" if j == 1 else "wall"], func() -> bool: return (xf.affine_inverse() * (host.get("walker") as Node3D).global_position).z * s < -0.35])
	print("  secret doors: %d" % n)
	ok("there are secret doors", n > 0)


## where one stands on that side of a door (s 1: where its +z is): the walked cell nearest to its middle from which it can fall shut and is still within reach
func _beside(xf: Transform3D, s: float, w := 0.95) -> Vector3:
	var best := Vector3.INF
	var bd := 9.0
	for i: int in (a.call("around", xf * Vector3(0, 0, 0.7 * s), 2.0, 0.9) as PackedInt32Array):
		var p: Vector3 = (a.get("pos") as PackedVector3Array)[i]
		var q := xf.affine_inverse() * p
		var far := Vector2(q.x, q.z).length()
		if q.z * s < 0.40 or far > 2.0 or (absf(q.x) < w * 0.5 + 0.60 and absf(q.z) < 1.40):      # (whoever stands in it or just before it keeps it open: P.pivot)
			continue
		var e := absf(q.x) + 0.5 * absf(far - 1.45)
		if e < bd:
			bd = e
			best = p
	return best


func _put(id: String, p: Vector3, look: Vector3) -> void:
	host.call("stand", id, ((host.get("zones") as Dictionary)[id] as Node3D).transform.affine_inverse() * p, 0.0)
	_face(look)


## the how-manieth of its zone's uses with these words it is
func _nth(id: String, u: Dictionary) -> int:
	var n := 0
	for v: Dictionary in (((host.get("zones") as Dictionary)[id]).get("uses") as Array):
		if is_same(v, u):
			return n
		n += int(str(v["prompt"]) == str(u["prompt"]))
	return -1


# ------------------------------------------------------------------ the visitor's way
## three steps that the Sanctum's visitor does not know, who is never taken hold of:
##   ["press", zone, prompt, n]                       the key from where one stands
##   ["into", what it is, zone, where to, secs]       one walks that way, and before one is there something has hold of one
##   ["landed", what it is, zone, where, flag, secs, how near (1.0)]      it has let go, one stands where it meant to set one down, and the house knows of it
## (one fault makes no others: after the second in a stretch one goes on with the next, and begins there as if one had come so far)
func _walk(dt: float) -> bool:
	if part == "walk" and at < steps.size() and str(steps[at][0]) == "name" and not run.has("t"):
		if faults >= 0 and failed > faults:
			_as_if(str(steps[at][1]))
		faults = failed
	elif part == "walk" and faults >= 0 and failed > faults + 1 and at < steps.size():      # (after the last stretch there is no next: the run ends)
		while at < steps.size() and str(steps[at][0]) != "name":
			at += 1
		_key(KEY_W, false)
		_key(KEY_SHIFT, false)
		run = {}
		print("       (the rest of this stretch is left out)")
		return false
	if at >= steps.size() or not str(steps[at][0]) in ["press", "into", "landed"]:
		return super._walk(dt)
	var s: Array = steps[at]
	var b := host.get("walker") as CharacterBody3D
	var held := not (host.get("haul_now") as Dictionary).is_empty()
	if not run.has("t"):
		run = {"t": 0.0, "way": PackedVector3Array(), "i": 0, "best": INF, "still": 0.0, "said": false, "calm": 0.0}
	run["t"] = float(run["t"]) + dt
	match str(s[0]):
		"press":
			run["there"] = true
			_press(s, dt)
		"into":
			if held:
				ok(s[1], true)
				_next()
			elif float(run["t"]) > float(s[4]):
				ok(s[1], false, "nothing has happened in %.0f s; at %s" % [float(s[4]), l(b.global_position)])
				_next()
			elif not run.has("there"):
				if (run["way"] as PackedVector3Array).is_empty():
					var way: PackedVector3Array = a.call("path", b.global_position, w(s[2], s[3]))      # (as far as there is a floor, and one step more)
					way.append(w(s[2], s[3]))
					run["way"] = way
				if _toward(run["way"], dt, "to %s" % l(w(s[2], s[3]))):
					run["there"] = true
					_key(KEY_W, false)
					_key(KEY_SHIFT, false)
		"landed":
			var p := w(s[2], s[3])
			var d := Vector2(p.x - b.global_position.x, p.z - b.global_position.z).length()
			var well: bool = not held and d < float(s[6] if s.size() > 6 else 1.0) and absf(p.y - b.global_position.y) < 0.75 and (str(s[4]) == "" or bool(host.call("has", s[4]))) and (host.get("_sleep") as Dictionary).is_empty()
			run["calm"] = float(run["calm"]) + dt if well else 0.0
			if float(run["calm"]) > 0.4:
				ok(s[1], true)
				_next()
			elif float(run["t"]) > float(s[5]):
				ok(s[1], false, "after %.0f s: %s, at %s, %.2f m from %s%s" % [float(s[5]), "still held" if held else "let go", l(b.global_position), d, l(p),
					"" if str(s[4]) == "" or bool(host.call("has", s[4])) else ", and \"%s\" is not known" % s[4]])
				_next()
	return false


## from the road to the roof, and down again by the way of those who live there. Every trap is met by whoever knows nothing yet, and then its storey is paid,
## and the same place is a floor, a stair, a door. A stretch is walked when all its zones are there; `--from=` begins at one of them
func _route() -> void:
	steps = []
	at = 0
	var zones: Dictionary = host.get("zones")
	var has := func(f: String) -> Callable: return func() -> bool: return bool(host.call("has", f))
	var paid := func(h: String) -> Callable: return func() -> bool: return bool(host.call("paid", h))
	var S2: Dictionary = (load("res://black_ninth/bn_z_s2.gd") as Script).get_script_constant_map()
	var bal := func(k: String) -> Variant: return (zones["s3"] as Node).get_meta("balance")[k]
	var ways: Array = []      # [name, the zones it needs, its steps, where it begins: [zone, place, yaw] or [zone]]
	# ---- up the gorge, past the eight, to the ninth's place
	var road: Array = [["use", "gorge", "Put a stone on it", 0], ["ok", "one's stone lies on the others", has.call("stone.put")]]
	for j in 8:
		road.append(["use", "gorge", "Touch the hem", j])
	road += [["ok", "one has touched all eight", func() -> bool: return (Nine.EIGHT as Array).all(func(h: String) -> bool: return bool(host.call("has", "hem." + h)))],
		["use", "gorge", "Climb up on it", 0], ["landed", "one stands where the ninth stood, and the lamps go out", "gorge", W(-4.6, 1.15, 7.0), "stood.all", 9.0],
		["line", "gorge", W(-3.1, 0.0, 7.0)], ["use", "gorge", "Try the small door", 0]]
	ways.append(["road", ["gorge"], road, ["gorge"]])
	# ---- the gate: a wheel, turned as one turns a wheel (T1), and the other way
	ways.append(["gate", ["gorge", "court"], [["go", "court", W(0, 0.05, 43.6)], ["use", "court", "Pull the bell", 0],
		["use", "court", "Turn the wheel", 0], ["ok", "T1: the soot is on him", has.call("fell.soot")],
		["use", "court", "Turn the wheel the other way", 0], ["ok", "the house knows that he knows", has.call("wheel.left")],
		["until", "an eye opens behind the small window", func() -> bool: return ((zones["court"] as Node).find_child("ct_peep*", true, false) as Node3D).position.x > -4.5, 6.0]], ["gorge", W(0, 0.05, 6.0), 0.0]])
	# ---- the lower court, the ronin's row, the mules, and up the stair
	ways.append(["yard", ["court"], [["go", "court", W(0, 0.05, 31.0)], ["use", "court", "Blow the horn", 0],
		["use", "court", "Light the ninth", 0], ["ok", "it takes", has.call("ninth.lit")], ["use", "court", "Put juniper on", 0],
		["use", "court", "Step on the scale", 0], ["wait", 5.0], ["ok", "one is weighed", has.call("weighed")],
		["use", "court", "Lean on the mule", 0], ["use", "court", "Wash your hands", 0], ["ok", "one's hands are clean", func() -> bool: return not bool(host.call("has", "hands.soot"))],
		["use", "court", "Scratch a stroke", 0], ["use", "court", "Sit down at the head", 0], ["wait", 1.5],
		["use", "court", "Draw the bolt", 0], ["wait", 0.6], ["go", "court", W(-49.25, 0.05, 30.0)], ["go", "court", W(-49.25, 0.05, 27.4)],
		["use", "court", "Lie down among them", 0], ["until", "five hours are gone", func() -> bool: return bool(host.call("has", "shelf.slept")) and (host.get("_sleep") as Dictionary).is_empty(), 6.0],
		["use", "court", "Sweep a little", 0]], ["court"]])
	# ---- the hall, and the cushion (T2)
	var temple: Array = [["use", "temple", "Take off your shoes", 0], ["use", "temple", "Beat the drum", 0], ["use", "temple", "Light the one that is out", 0],
		["use", "temple", "Lay a coin in the hand", 0], ["use", "temple", "Kneel on the cushion", 0]]
	if zones.has("under"):
		temple.append(["landed", "T2: the floor lets go, and one lies in the Charity's water", "under", W(4.6, 0.02, 10.4), "fell.cushion", 12.0])
	ways.append(["temple", ["temple"], temple, ["temple"]])
	# ---- out of the water: the cells, the store, and up into the yard again
	ways.append(["charity", ["under", "court"], [["use", "under", "Open the cell", 0], ["wait", 1.2], ["go", "court", W(17.0, 0.05, 3.0)]], ["under"]])
	# ---- where they wash, sing and eat: three rooms that hang together, each with two doors
	ways.append(["wash", ["quarters"], [["go", "quarters", W(-12.6, 0.35, -17.0)], ["go", "quarters", W(-2.0, 0.35, -16.9)], ["go", "quarters", W(-14.4, 0.35, -3.4)],
		["use", "quarters", "Lift the bar", 0], ["go", "quarters", W(-2.2, 0.35, -7.2)]], ["quarters", W(-2.0, 0.35, -14.6), 0.0]])
	# ---- round the wheel's back with the left hand to the wall: eight faces, a bowl (T3), a small face that is a door
	var kora: Array = []
	for j in 8:
		kora.append(["use", "kora", "Turn the wheels", j])
	kora += [["use", "kora", "Put something in the bowl", 0], ["until", "T3: the bars are down behind him", func() -> bool: return float((zones["kora"] as Node).get_meta("grille")["d"]) > 0.99, 4.0],
		["use", "kora", "Push the small face", 0], ["use", "kora", "Take a coin out of the bowl", 0], ["ok", "he has taken from the poor", has.call("alms.taken")],
		["use", "kora", "Push the small face", 0], ["line", "kora", W(-11.25, 0.05, -9.9)], ["ok", "one is inside the wall", func() -> bool: return (host.get("walker") as Node3D).global_position.x > -12.5],
		["wait", 8.0], ["use", "kora", "Push the panel", 0], ["line", "kora", W(-13.8, 0.05, -9.9)],
		["until", "somebody with a broom lets the bars up", func() -> bool: return float((zones["kora"] as Node).get_meta("grille")["d"]) < 0.01, 60.0],
		["go", "kora", W(-16.8, 0.05, -9.9)], ["use", "kora", "Try it on", 0]]
	ways.append(["kora", ["kora"], kora, ["kora"]])
	# ---- the Mouth: where others have trodden (T4), a thread, the tongue, behind the eyes, the gullet, the bridge
	ways.append(["mouth", ["mouth"], [["go", "mouth", W(0.0, 0.05, -0.9)], ["into", "T4: a worn stone sinks", "mouth", W(0.0, 0.0, -4.7), 9.0],
		["landed", "a boat-hook, and one stands on the edge", "mouth", W(1.4, 0.05, -0.7), "fell.stones", 9.0],
		["use", "mouth", "Pay the storey its thread", 0], ["ok", "crimson is paid", paid.call("crimson")],
		["use", "mouth", "Climb up behind the eyes", 0], ["landed", "one is behind the eyes", "mouth", W(0.0, 4.44, -17.3), "", 9.0],
		["use", "mouth", "Look out through the eye", 0], ["use", "mouth", "Say good evening", 0], ["use", "mouth", "Look out through the other eye", 0],
		["use", "mouth", "Climb down", 0], ["landed", "and down again", "mouth", W(0.9, 0.6, -20.1), "", 9.0],
		["go", "mouth", W(-10.4, 15.05, 2.4)]], ["mouth"]])
	# ---- S2: the paper stair (T5)
	ways.append(["s2", ["s2"], [["use", "s2", "Turn the book-wheel", 0], ["use", "s2", "Press the seal", 0],
		["into", "T5: the stair lets go of him", "s2", W(9.15, 6.05, -5.6), 30.0], ["landed", "six boots, and he lies at its foot", "s2", W(float(S2["SX"]) - 0.3, 0.05, float(S2["SZ"]) + 1.0), "fell.stair", 6.0],
		["use", "s2", "Pay the storey its thread", 0], ["ok", "saffron is paid", paid.call("saffron")],
		["go", "s2", W(9.15, 6.05, -5.9)], ["ok", "a stair is a stair", func() -> bool: return (host.get("walker") as Node3D).global_position.y > 20.5]], ["s2"]])
	# ---- S3: the balance knows what is stolen (T6)
	ways.append(["s3", ["s3"], [["do", func() -> void: host.call("give", "bell", 2)], ["use", "s3", "Let a coin go", 0],
		["use", "s3", "Step into the pan", 0], ["landed", "T6: up a little, and tipped out, and a sixth the lighter", "s3", W(3.42, 0.03, 2.05), "fell.balance", 9.0],
		["ok", "one has a tally for it", func() -> bool: return int(host.call("carries", "tally")) > 0],
		["until", "the pan is down again, and level", func() -> bool: return float(bal.call("h")) == 0.0 and absf(float(bal.call("tip"))) < 0.02 and not bool(bal.call("ride")), 9.0],
		["use", "s3", "Pay the storey its thread", 0], ["ok", "gold is paid", paid.call("gold")]], ["s3"]])
	ways.append(["balance", ["s3", "s4"], [["use", "s3", "Step into the pan", 0], ["landed", "up, for what one weighs", "s4", W(5.75, 0.05, 0.0), "rode.balance", 14.0]], ["s3", W(4.6, 0.05, 3.0), 30.0]])
	# ---- S4: tea (T7), and the stair out of doors
	var s4: Array = [["use", "s4", "Take the cup", 0], ["use", "s4", "Drink it", 0], ["until", "T7: it was polite", func() -> bool: return bool(host.call("has", "fell.tea")) and (host.get("_sleep") as Dictionary).is_empty(), 6.0]]
	if zones.has("under"):
		s4 += [["ok", "one wakes in a cell", func() -> bool: return str(host.get("active")) == "under"], ["use", "under", "Push the door", 0], ["wait", 1.2], ["use", "under", "Open the cell", 1], ["wait", 1.2], ["use", "under", "Take your bag", 0],
			["go", "under", W(16.0, 0.05, 59.0)]]
	s4 += [["do", func() -> void: _begin(["s4"])], ["until", "there is another cup", func() -> bool: return not (Touch.call("_gone", _find("s4", "Take the cup")) as bool), 60.0],
		["use", "s4", "Take the cup", 0], ["use", "s4", "Pour it into the pot", 0], ["ok", "well brought up", has.call("tea.poured")],
		["use", "s4", "Pay the storey its thread", 0], ["ok", "green is paid", paid.call("green")], ["use", "s4", "Open the tap", 0], ["use", "s4", "Touch the leaves", 0],
		["use", "s4", "Let one go", 0], ["ok", "one flag has gone", has.call("let.go")]]
	ways.append(["s4", ["s4"], s4, ["s4"]])
	# ---- S5: a hat that is not straight (T8)
	ways.append(["s5", ["s5"], ([["go", "s5", W(5.3, 0.05, 8.45)]] if zones.has("s4") else []) + [["use", "s5", "Let the last row down", 0],
		["use", "s5", "Straighten your hat", 3], ["landed", "T8: the glass goes round, and one with it", "s5", W(7.4, 0.05, -1.57), "fell.mirror", 5.0],
		["use", "s5", "Put him on", 0], ["ok", "one is somebody else", has.call("as.other")],
		["use", "s5", "Push the glass", 1], ["landed", "somebody comes out of the glass", "s5", W(5.5, 0.05, -1.57), "", 5.0],
		["use", "s5", "Pay the storey its thread", 0], ["ok", "turquoise is paid", paid.call("turquoise")],
		["use", "s5", "Straighten your hat", 4], ["wait", 2.0], ["ok", "a glass is a glass", func() -> bool: return (host.get("walker") as Node3D).global_position.x < 6.4],
		["use", "s5", "Push the first glass", 0], ["wait", 0.5], ["go", "s5", W(7.6, 0.05, 2.4)], ["ok", "one is behind the glasses, by the first of them", func() -> bool: return (host.get("walker") as Node3D).global_position.x > 6.9]], ["s5"]])
	# ---- S6: the floor sings (T9)
	ways.append(["s6", ["s6", "s7"], ([["go", "s6", W(7.75, 0.05, -7.45)]] if zones.has("s5") else []) + [["into", "T9: six notes, and there is not a sound", "s6", W(-6.0, 0.05, 3.0), 40.0],
		["landed", "one is at the head of the stair again", "s6", W(7.70, 0.05, -7.30), "fell.song", 14.0],
		["use", "s6", "Put on the felt soles", 0], ["ok", "on felt", has.call("felt.on")], ["use", "s6", "Pay the storey its thread", 0], ["ok", "blue is paid", paid.call("blue")],
		["use", "s6", "Take hold of the thread", 0], ["ok", "somebody has pulled back", has.call("touched.thread")],
		["use", "s6", "Let go of the cord", 0], ["ok", "the ladder is down", has.call("ladder.down")], ["wait", 3.0],
		["use", "s6", "Climb the ladder", 0], ["landed", "up through the hatch", "s7", W(5.6, 0.05, 4.85), "", 14.0]], ["s6"]])
	# ---- S7: the door of honour (T10)
	ways.append(["s7", ["s6", "s7"], [["use", "s7", "Kneel and ask", 0], ["use", "s7", "Hold a hand before the lamp", 0], ["go", "s7", W(8.9, 0.05, 1.4)],
		["into", "T10: the door of honour opens on the air", "s7", W(12.3, 0.0, 1.4), 9.0], ["landed", "a net, with eleven hats in it", "s6", W(4.6, 0.08, 1.4), "fell.honour", 9.0],
		["use", "s6", "Climb the ladder", 0], ["landed", "up the ladder once more", "s7", W(5.6, 0.05, 4.85), "", 14.0],
		["use", "s7", "Pay the storey its thread", 0], ["ok", "violet is paid", paid.call("violet")], ["wait", 3.2],
		["line", "s7", W(7.4, 0.05, 1.4)], ["line", "s7", W(12.3, 0.0, 1.4)], ["ok", "there is a board, and one stands on it", func() -> bool: return absf((host.get("walker") as Node3D).global_position.y - 45.5) < 0.15],
		["line", "s7", W(7.4, 0.05, 1.4)]], ["s7"]])
	# ---- S8: nine of him (T11)
	ways.append(["s8", ["s7", "s8"], [["go", "s8", W(0.0, 0.05, -2.1)], ["go", "s8", W(0.0, 0.05, 3.1)], ["press", "s8", "Bow to him", 4],
		["landed", "T11: he bows, and the floor turns over", "s7", W(0.0, 0.08, 2.5), "fell.floor", 8.0], ["wait", 7.0], ["line", "s7", W(1.7, 0.05, 2.5)],
		["go", "s8", W(0.0, 0.05, -2.1)], ["use", "s8", "Pay the storey its thread", 0], ["ok", "white is paid", paid.call("white")],
		["use", "s8", "Wash your hands", 0], ["ok", "one's hands are black", has.call("hands.black")],
		["go", "s8", W(0.0, 0.05, 3.1)], ["press", "s8", "Bow to him", 4], ["wait", 3.0], ["ok", "the floor is a floor", func() -> bool: return absf((host.get("walker") as Node3D).global_position.y - 53.0) < 0.15],
		["use", "s8", "Slide a hand along the paper", 0], ["go", "s8", W(-8.9, 0.05, -4.2)],
		["go", "s8", W(-8.9, 2.72, 0.45)], ["use", "s8", "Pull the handle", 0], ["use", "s8", "Put your eyes to the holes", 0]], ["s7", W(-4.0, 0.05, -5.0), 0.0]])
	# ---- S9: through the cupboard. The table, the great bed (T12), the small one, the mask, the morning
	ways.append(["s9", ["s9"], ([["go", "s9", W(-8.35, 0.05, 7.2)]] if zones.has("s8") else []) + [["use", "s9", "Open the cupboard", 0], ["go", "s9", W(-5.4, 0.05, 6.0)],
		["use", "s9", "Take out a pin", 0], ["use", "s9", "Open the shutters", 0], ["use", "s9", "Lift the lid", 0],
		["until", "T12: it stops a hand above one's nose, and thinks better of it", has.call("fell.lid"), 45.0],
		["until", "the ceiling is a ceiling again", func() -> bool: return int((zones["s9"] as Node).get_meta("lid")["go"]) == 0 and (host.get("haul_now") as Dictionary).is_empty(), 20.0],
		["use", "s9", "Lift the lid", 0], ["use", "s9", "Sit down on the bed", 0], ["landed", "one has sat down on one's host's bed", "s9", W(-1.35, 0.02, -3.35), "sat.bed", 12.0],
		["go", "s9", W(3.4, 0.05, -4.2)], ["use", "s9", "Put on the mask", 0], ["ok", "one wears it", has.call("mask")],
		["use", "s9", "Climb the ladder", 0], ["landed", "one is on the roof", "s9", W(1.75, 6.54, -1.75), "", 9.0],
		["go", "s9", W(0.0, 6.55, 10.2)], ["ok", "one stands beyond the ninth eave", func() -> bool: return (host.get("walker") as Node3D).global_position.z > 9.9 and (host.get("walker") as Node3D).global_position.y > 64.5],
		["use", "s9", "Turn the prism", 0], ["use", "s9", "Take down the prism", 0], ["ok", "one has the prism", func() -> bool: return int(host.call("carries", "prism")) > 0],
		["use", "s9", "Go down again", 0], ["landed", "in the cell once more", "s9", W(3.17, 0.03, -3.67), "", 9.0], ["use", "s9", "Hang up the mask", 0]], ["s8", W(-8.9, 0.05, -4.2), 180.0] if zones.has("s8") else ["s9"]])
	# ---- down as those go who live here: in the wall, in the pillar, to the cistern
	ways.append(["down", ["s9", "s8", "s7", "s6", "s5", "s4", "s3", "s2", "kora", "under"], [["use", "s9", "Push the wall", 0], ["go", "under", W(-7.6, 0.05, -6.85)],
		["ok", "nobody who lives here uses the stairs", func() -> bool: return (host.get("walker") as Node3D).global_position.y < -11.5],
		["use", "under", "Push the panel", 0], ["go", "under", W(-5.6, 0.05, -6.85)]], ["s9", W(5.4, 0.05, -1.0), -90.0]])
	# ---- the ninth vat, the Quiet, the Guest; and the prism where it belongs
	ways.append(["deep", ["under", "deep"], [["use", "deep", "Climb the ladder", 0], ["until", "one stands by the ring", func() -> bool: return (host.get("haul_now") as Dictionary).is_empty() and (host.get("walker") as Node3D).global_position.y > -39.0, 8.0],
		["until", "the empty socket comes round", func() -> bool: return _empty_at_low(), 90.0], ["press", "deep", "Set the prism in the ninth", 0],
		["until", "somebody has left a door open", has.call("guest.gone"), 5.0], ["wait", 6.0], ["use", "deep", "Climb down", 0],
		["until", "one stands on the rock again", func() -> bool: return (host.get("haul_now") as Dictionary).is_empty() and (host.get("walker") as Node3D).global_position.y < -40.5, 8.0]], ["under", W(4.7, 0.02, 11.2), 90.0]])
	# ---- and out by the Abbot's leave
	ways.append(["leave", ["under", "gorge"], [["use", "under", "Crawl out", 0], ["landed", "behind the ninth, where one stood on the first evening", "gorge", W(-12.4, 0.1, 2.45), "crawl.out", 8.0]], ["under", W(0.0, 0.05, 20.6), 90.0]])
	var names: Array = []
	var last := -1
	for i in ways.size():
		var q: Array = ways[i]
		if (q[1] as Array).all(func(id: String) -> bool: return zones.has(id)):
			names.append(q[0])
			steps.append(["name", q[0]])
			if last >= 0 and last < i - 1:      # (what lies between the two is not built: one stands where this one begins)
				steps.append(["do", _as_if.bind(str(q[0]))])
			last = i
			steps.append_array(q[2])
	print("  the way: %d steps in %d stretches (%s)" % [steps.size(), names.size(), ", ".join(PackedStringArray(names))])
	var begin := from if from != "" else str(names[0] if not names.is_empty() else "")
	for i in steps.size():
		if steps[i][0] == "name" and steps[i][1] == begin:
			at = i
	if begin == "" or not names.has(begin):
		ok("there is a stretch called \"%s\"" % begin, false)
		return
	stretches = ways
	_as_if(begin)


## what one has done by the time a stretch begins; and one stands at its beginning
func _as_if(name: String) -> void:
	var by := {"s2": ["crimson"], "s3": ["saffron"], "balance": ["gold"], "s4": ["gold"], "s5": ["green"], "s6": ["turquoise"], "s7": ["blue"], "s8": ["violet"], "s9": ["white"]}
	for q: Array in stretches:
		for h: String in by.get(q[0], []):
			host.call("set_flag", "paid." + h)
		if q[0] == "yard":
			host.call("set_flag", "hands.soot")
		if q[0] == "s7":
			host.call("set_flag", "ladder.down")
		if q[0] == "deep":
			host.call("give", "prism", 1 - mini(1, int(host.call("carries", "prism"))))
		if q[0] == name:
			_begin(q[3])
			break


## [zone] (where the zone says that one comes in), or [zone, place in its axes, yaw]
func _begin(q: Array) -> void:
	var st: Array = ((host.get("zones") as Dictionary)[q[0]] as Node).get_meta("start") if q.size() < 3 else [q[1], q[2]]
	host.call("stand", q[0], st[0], st[1])


func _empty_at_low() -> bool:
	for n: Node in ((host.get("zones") as Dictionary)["deep"] as Node).find_children("*", "Node3D", true, false):
		if n.has_method("at_low"):
			var q: Array = n.call("at_low")
			return int(q[0]) == 8 and absf(float(q[1])) < 0.12
	return false
