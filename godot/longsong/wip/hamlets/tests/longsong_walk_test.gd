extends "res://tests/sanctum_walk_test.gd"
## LONGSONG, WALKED: the Sanctum's own test (tests/sanctum_walk_test.gd, which says what every part asks) on the monks' house. The floors are flooded from where each
## zone says that one begins, so a house of which only some is built can be asked about what is there.
##   python3 tools/harness.py lock --desc "<who>: longsong walk <zones>" --lane auto --stall 15 -- godot --headless --fixed-fps 60 --audio-driver Dummy --path godot
##     --script res://tests/longsong_walk_test.gd -- --zones=<a,b> --part=names|things|reach|look|lamps|unseen|eyes [--in=a,b] [--rays=0.3] [--verbose]
## (`godot/longsong/tools/walk.sh <zones> <part>` says it for you.) A hamlet is asked in the same way: `--zones=h_jang`. Its room is the meadow for two hundred metres round it, so
## what is walked there is what its builder calls its own (`static func walked() -> PackedVector2Array`, x and z; without one, ninety metres round its middle).
const House := preload("res://longsong/ls_plan.gd")
const Wares := preload("res://longsong/ls_wares.gd")
const Mended := preload("res://krator/walk_audit.gd")

var some: PackedStringArray = []
var all_rooms: Array = []
var open_ground := RID()


func _init() -> void:
	its_name = "longsong_walk"
	its_scene = "res://longsong.tscn"
	its_plan = House
	its_views = "res://longsong/views.json"
	its_goods = Wares
	its_across = true
	its_patience = 160
	its_reach = {"front": [900.0, 900.0, 900.0], "hall": [3.0, 4.0, 2.0], "glass": [12.0, 3.0, 2.0], "assembly": [6.0, 14.0, 3.0]}
	its_out = ["front"]
	its_skin = []
	its_loose = []
	its_step = 0.25
	its_say = 11                         # ("Still warm.")
	its_longest = 1.6                    # (a broom)
	its_laid = "bowl"
	its_not_said = "player|click|quest|inventory|npc|spawn|level up|save game|the screen"
	least = {"gaze": 200, "words": 5000, "shapes": 200, "pieces": -1, "chests": 0, "lies": 15, "parts": 10}


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--zones="):
			some = q.get_slice("=", 1).split(",", false)
	if not some.is_empty():
		least = {"gaze": 1, "words": 50, "shapes": 1, "pieces": -1, "chests": 0, "lies": 0, "parts": 0}
	if FileAccess.file_exists("res://longsong/ls_sim_plan.gd"):
		its_sim_plan = load("res://longsong/ls_sim_plan.gd")
	super._initialize()
	its_notes = {}
	for id: String in (host.get("its_builders") as Dictionary):
		var t: Dictionary = (load((host.get("its_builders") as Dictionary)[id]) as Script).get_script_constant_map()
		if (some.is_empty() or some.has(id)) and t.has("NOTES"):
			its_notes[id] = (t["NOTES"] as Array).map(_read_out)
	its_lies = its_notes.keys()


## (what is read by pages, or out of a book, is asked about as one text)
func _read_out(q: Dictionary) -> Dictionary:
	var l: Array = q.get("pages", [])
	if q.has("book"):
		l = ((load("res://longsong/ls_words.gd") as GDScript).call("book", q["book"]) as Dictionary).get("pages", [])
	if l.is_empty():
		return q
	var o := q.duplicate()
	o["text"] = str(q.get("text", "")) + "\n" + "\n".join(PackedStringArray(l))
	return o


func its_zones() -> Array:
	return some if not some.is_empty() else (host.get("its_order") as Array).filter(func(id: String) -> bool: return (host.get("its_builders") as Dictionary).has(id))


## what moves, and is a floor or a wall as long as nobody has touched it
func _stands(n: Node) -> bool:
	return str(n.name).begins_with("Trap") or str(n.name).contains("_Trap")


## over an edge into the hands of a snare; or on to the open ground, which is no deeper there than a step; or, where only some of the house is built, into a room that is not there
func _caught(q: Dictionary) -> bool:
	var p: Vector3 = q["p"]
	if open_ground.is_valid():
		var ray := PhysicsRayQueryParameters3D.new()
		for d: Vector2 in [Vector2(0.75, 0), Vector2(-0.75, 0), Vector2(0, 0.75), Vector2(0, -0.75)]:
			ray.from = p + Vector3(d.x, 0.6, d.y)
			ray.to = p + Vector3(d.x, -0.9, d.y)
			var hit := root.get_world_3d().direct_space_state.intersect_ray(ray)
			if not hit.is_empty() and hit["rid"] == open_ground:
				return true
	var fall := minf(float(q["fall"]), 14.0)
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var x := (zones[id] as Node3D).transform.affine_inverse()
		for s: Dictionary in (zones[id].get("snares") as Array):
			var y := p.y
			while y > p.y - fall - 0.2:
				var lp := x * Vector3(p.x, y, p.z) - (s["at"] as Vector3)
				var h: Vector3 = s["r"] if s["r"] is Vector3 else Vector3(float(s["r"]), 1.2, float(s["r"]))
				if absf(lp.x) < h.x + 0.4 and absf(lp.y) < h.y and absf(lp.z) < h.z + 0.4:
					return true
				y -= 0.2
	if zones.size() < (host.get("its_order") as Array).size():
		for r: Dictionary in all_rooms:
			if not zones.has(r["zone"]) and p.y > float(r["y0"]) - 1.5 and p.y < float(r["y1"]) + 0.5:
				for g: PackedVector2Array in Geometry2D.offset_polygon(r["wp"], 2.4):
					if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), g):
						return true
		for k: Dictionary in House.LINKS:      # (at a way into a zone that is not built)
			var at: Array = k["at"]
			if absf(p.y - float(at[1])) < 1.0 and Vector2(p.x - float(at[0]), p.z - float(at[2])).length() < float(k["w"]) * 0.5 + 2.2:
				for r: Dictionary in all_rooms:
					if (r["id"] == k["a"] or r["id"] == k["b"]) and not zones.has(r["zone"]):
						return true
	return false


## who is drawn with whom, from where: the host shows a zone's `sees` and, near the places of a joint, the zone across it
func _together(zn: String, eyes: PackedVector3Array) -> Array:
	var zones: Dictionary = host.get("zones")
	var own: Node = zones[zn]
	var near: Array = []
	for o: String in zones:
		var j: Array = House.joint(zn, o)
		if o != zn and not j.is_empty():
			near.append([o, j])
	var by := {}
	for e: Vector3 in eyes:
		var ids: Array = [zn]
		for o: String in ((own.get("spec") as Dictionary).get("sees", []) as Array):
			if zones.has(o) and o not in ids and House.joint(zn, o).is_empty():
				ids.append(o)
		for q: Array in near:
			for p: Vector3 in q[1][3]:
				if e.distance_to(p) < float(q[1][2]) and q[0] not in ids:
					ids.append(q[0])
		ids.sort()
		if not by.has(ids):
			by[ids] = PackedVector3Array()
		var l: PackedVector3Array = by[ids]
		l.append(e)
		by[ids] = l
	return by.keys().map(func(ids: Array) -> Array: return [ids, by[ids]])


## where one is carried: [what it is called, zone, from, zone, to] (each in its zone's own axes). A builder may have a table of its own: const RIDES
func _carried() -> Array:
	var out: Array = []
	for id: String in (host.get("zones") as Dictionary):
		for q: Array in ((load((host.get("its_builders") as Dictionary)[id]) as Script).get_script_constant_map().get("RIDES", []) as Array):
			out.append([q[0], id, q[1], q[3] if q.size() > 3 else id, q[2]])
	return out


func _flood() -> void:
	a = Mended.new()
	a.call("setup", root.get_world_3d().direct_space_state, {"step": its_step})
	for b: Node in root.find_children("Person*", "StaticBody3D", true, false):
		(a.get("skip") as Array).append((b as StaticBody3D).get_rid())
	for b: Node in root.find_children("OpenGround", "StaticBody3D", true, false):      # (the meadow is walked on, and is not the plan's)
		open_ground = (b as StaticBody3D).get_rid()
		(a.get("skip") as Array).append(open_ground)
	a.call("skip_moving", root, _stands)
	var rooms: Array = host.get("rooms")
	all_rooms = rooms.duplicate()
	for q: Dictionary in rooms:
		q["_wp"] = q["wp"]
		q["more"] = []
	var zones: Dictionary = host.get("zones")
	for q: Dictionary in rooms:
		if str(q["zone"]).begins_with("h_") and zones.has(q["zone"]):
			_about(q, zones[q["zone"]])
	a.set("inside", Mended.in_plan(rooms, House.LINKS, 0.6, 4.2))
	var t := Time.get_ticks_msec()
	var first: Array = []
	for id: String in zones:
		if (zones[id] as Node).has_meta("start"):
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


func _about(q: Dictionary, z: Node3D) -> void:
	var b: Script = load((host.get("its_builders") as Dictionary)[q["zone"]])
	var l: PackedVector2Array = b.call("walked") if b.has_method("walked") else House.ngon(48, 90.0)
	var o := z.global_position
	q["_wp"] = PackedVector2Array(Array(l).map(func(p: Vector2) -> Vector2: return p + Vector2(o.x, o.z)))
	q["wp"] = q["_wp"]
	its_out = its_out + [q["zone"]]


## out through what is open to the sky: a court, a garden, a terrace, the roofs; and out at a way into a zone that is not built
func _to_the_sky(zn: String, p: Vector3, d: Vector3, open: Dictionary) -> bool:
	for s in range(0, 160):
		var q := p + d * (0.4 * s)
		for id: String in open:
			if q.y > float(open[id]["y0"]) - 0.5 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.z), open[id]["wp"]):
				return true
	var zones: Dictionary = host.get("zones")
	if zones.size() < (host.get("its_order") as Array).size():
		for k: Dictionary in House.LINKS:
			var ra := ""
			var rb := ""
			for r: Dictionary in all_rooms:
				ra = str(r["zone"]) if r["id"] == k["a"] else ra
				rb = str(r["zone"]) if r["id"] == k["b"] else rb
			if (ra == zn) == (rb == zn) or (zones.has(ra) and zones.has(rb)):
				continue
			var c := Vector3(k["at"][0], float(k["at"][1]) + float(k["h"]) * 0.5, k["at"][2])
			var u := maxf((c - p).dot(d), 0.0)
			var m := p + d * u - c
			if Vector2(m.x, m.z).length() < float(k["w"]) * 0.5 + 1.0 and absf(m.y) < float(k["h"]) * 0.5 + 0.8:
				return true
	return false


## where the house's people stand, sit and lie is asked by tools/sim_export.gd, which puts every place of every zone on the web of ways and names what nobody gets to. A hamlet's go
## along the lines their builder has written down (ls_hamlet_life.gd): there has to be a floor under all of these, room for a body, and somebody has to come to everything they do
func _people() -> void:
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var b: Script = load((host.get("its_builders") as Dictionary)[id])
		if not id.begins_with("h_") or not b.has_method("ways"):
			continue
		var on: Callable = (((zones[id] as Node3D).get_meta("ground")) as Object).at
		var no: Array = []
		var n := 0
		for w_: Array in b.call("ways"):
			for q in w_.size() - 1:
				var p := Vector2(w_[q][0], w_[q][1])
				var e := Vector2(w_[q + 1][0], w_[q + 1][1])
				var m := maxi(1, ceili(p.distance_to(e) / 1.0))
				for j in m + 1:
					var c := p.lerp(e, float(j) / m)
					if c.length() > 84.0:
						continue
					n += 1
					if int(a.call("near", w(id, Vector3(c.x, on.call(c.x, c.y), c.y)), 0.45, 0.8)) < 0:
						no.append("%.1f %.1f" % [c.x, c.y])
		ok("%s: there is a way where its people go (%d points)" % [id, n], no.is_empty(), _list(no))
		no = []
		n = 0
		for r: Dictionary in b.call("places"):
			for at: Array in r["at"]:
				n += 1
				var lp := Vector3(at[0], on.call(at[0], at[2]) if bool(r.get("ground", false)) else float(at[1]), at[2])
				if int(a.call("near", w(id, lp), 0.55 if str(r.get("pose", "stand")) == "stand" else 1.1, 0.8)) < 0:
					no.append("%s %.1f %.1f" % [r["id"], at[0], at[2]])
		ok("%s: somebody can get to every one of its places (%d)" % [id, n], no.is_empty(), _list(no))
		no = []
		for h: Array in b.call("homes") if b.has_method("homes") else []:
			if int(a.call("near", w(id, Vector3(h[0], on.call(h[0], h[1]), h[1])), 0.55, 1.2)) < 0:
				no.append("%.1f %.1f" % [h[0], h[1]])
		ok("%s: ... and to every door" % id, no.is_empty(), _list(no))


## the rings (longsong.gd, `may`): what lets one in, how far, and that it lets one in no longer when it is gone
func _own_things() -> void:
	var flags: Dictionary = (host.get("flags") as Dictionary).duplicate()
	var hour := float(host.get("sim_hour"))
	var walked := bool(host.get("walk_mode"))
	host.set("walk_mode", true)
	host.set("sim_hour", 14.0)
	while bool(host.call("carries", "broom")):
		host.call("hand_over", "broom")
	host.set("flags", {})
	ok("a stranger is let into the ward and the first ring and no farther", _rings() == [true, true, false, false, false, false], str(_rings()))
	ok("a broom can be taken up", bool(host.call("give", "broom")) and bool(host.call("carries", "broom")))
	ok("nobody hinders whoever is sweeping, but at the innermost", _rings() == [true, true, true, true, true, false], str(_rings()))
	host.call("hand_over", "broom")
	ok("the broom put away, one is a stranger again", _rings() == [true, true, false, false, false, false], str(_rings()))
	for q: Array in [["ate", 2], ["answered", 2], ["swept", 2], ["novice", 3], ["carried", 3], ["found", 3], ["wrong", 4], ["letter", 4], ["vouched", 5]]:
		host.set("flags", {q[0]: true})
		ok("the deed %s opens as far as ring %d" % q, _rings().count(true) == int(q[1]) + 1, str(_rings()))
	host.set("sim_hour", 23.2)
	host.call("_tick_wink", 0.0)
	host.set("flags", {"pan": true})
	ok("whoever carries the day is let through everywhere", _rings().count(true) == 6, str(_rings()))
	host.set("sim_hour", 1.5)
	host.call("_tick_wink", 0.0)
	ok("all night", _rings().count(true) == 6, str(_rings()))
	host.set("sim_hour", 5.02)
	host.call("_tick_wink", 0.0)
	ok("and at the first bell it is taken off one", _rings().count(true) == 2 and not bool(host.call("has", "pan")), str(_rings()))
	host.set("flags", flags)
	host.set("sim_hour", hour)
	host.set("walk_mode", walked)


func _rings() -> Array:
	return range(6).map(func(r: int) -> bool: return bool(host.call("may", r)))


## (rooms of zones that are not there are not asked after)
func _reach() -> void:
	var zones: Dictionary = host.get("zones")
	host.set("rooms", (host.get("rooms") as Array).filter(func(q: Dictionary) -> bool: return zones.has(q["zone"]) and str(q.get("state", "")) != "sealed"))      # (... and nobody is meant to get into what is sealed)
	super._reach()


func _things(ends := true) -> void:
	var n := 0
	for id: String in (host.get("zones") as Dictionary):
		for q: Dictionary in ((load((host.get("its_builders") as Dictionary)[id]) as Script).get_script_constant_map().get("HOLDS", []) as Array):
			n += int(str(q["is"]) == "case")
	least["chests"] = n
	await super._things(ends)


func _route() -> void:
	done = true
	_end()
