extends SceneTree
## The hill under the town: as solid as it is drawn, and every gardeners' stair on it can be climbed by a body as broad as the player's.
##   godot --headless --path godot -s res://tests/citadel_hill_test.gd -- --no-gi --no-people --zones=land,walls,shells      (about a minute)
const A := preload("res://citadel/cd_andenes.gd")
const Place := preload("res://citadel/cd_place.gd")
const Walk := preload("res://tests/citadel_walk_test.gd")
const Town := preload("res://citadel/cd_town.gd")
const Lanes := preload("res://citadel/cd_lanes.gd")
const Talk := preload("res://citadel/cd_talk.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const BAR := 1 << 24      # only the one who is not to get through runs into this

var passed := 0
var failed := 0
var n := 0
var t := 0
var who: Array = []


func ok(name: String, cond: bool, why := "") -> void:
	passed += int(cond)
	failed += int(not cond)
	print(("  ok   " if cond else "  FAIL ") + name + ("" if cond else "  " + why))


func _initialize() -> void:
	root.add_child((load("res://citadel.tscn") as PackedScene).instantiate())


func _physics_process(_d: float) -> bool:
	n += 1
	if n < 6:
		return false
	if n == 6:
		_rain()
		_near()
		_folk()
		_garden()
		_start()
	return _climb()


# ------------------------------------------------------------------ is there ground where one sees ground?
## how far the solid lies under what is drawn (0: nowhere); by: as if it were drawn so much higher
func _low(x: float, z: float, by := 0.0) -> float:
	var y: float = A.top(x, z) + by
	var h := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y + 9.0, z), Vector3(x, y - 12.0, z)))
	return INF if h.is_empty() else maxf(0.0, y - float(h["position"].y) - 0.45)


func _rain() -> void:
	var many := 0
	var holes := PackedStringArray()
	var x := -230.0
	while x <= 222.0:
		var z := -239.0
		while z <= -17.0:
			if not Place.on_steps(x, z) and not (absf(x) < 34.5 and z > -46.0) and absf(x - A.FALL_X) > 1.3:      # (the bed of the city's water is lower than its banks)
				many += 1
				if _low(x, z) > 0.0:
					var low := 0      # (just before a wall's head a ray goes down past it; a hole is where it is low all round)
					for e: Vector2 in [Vector2(0.3, 0), Vector2(-0.3, 0), Vector2(0, 0.3), Vector2(0, -0.3)]:
						low += int(_low(x + e.x, z + e.y) > 0.0)
					if low >= 3:
						holes.append("(%.0f, %.1f, %.0f)" % [x, A.top(x, z), z])
			z += 2.0
		x += 2.0
	ok("the hill is solid wherever it is drawn (%d places)" % many, holes.is_empty(), ", ".join(holes.slice(0, 12)))
	var mid := (A.head(A.bank.find(3), 60.0) + A.head(A.bank.find(3) + 1, 60.0)) * 0.5
	ok("and a terrace drawn a metre too high is noticed", _low(60.0, mid) == 0.0 and _low(60.0, mid, 1.0) > 0.0)


# ------------------------------------------------------------------ who is about in the streets
## in what does somebody stand who is here? ("" if in nothing)
func _amiss(p: Vector3, seat := 0.0) -> String:
	for q: Array in Town.stand:
		var o := (Vector2(p.x, p.z) - (q[0] as Vector2)).rotated(float(q[2]))
		if absf(o.x) < (q[1] as Vector2).x - 0.15 and absf(o.y) < (q[1] as Vector2).y - 0.15:
			return "in a house"
	if Quarters.amiss(p.x, p.z) != "":
		return Quarters.amiss(p.x, p.z)
	var h := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.0, 0), p - Vector3(0, 2.0, 0)))
	if h.is_empty():
		return "over nothing"
	var by := p.y - seat - float(h["position"].y)
	return "" if by > -0.45 - seat and by < 0.42 else "%.2f m off the ground" % by


func _folk() -> void:
	var all: Array = Lanes.people()
	var kinds := {}
	for q: Dictionary in all:
		kinds[q["line"]] = int(kinds.get(q["line"], 0)) + 1
	ok("in the streets there is somebody of every kind (%d people: %s)" % [all.size(), str(kinds)], Lanes.WHO.keys().all(func(l: String) -> bool: return kinds.has(l)))
	var nobody := PackedStringArray()
	for key: String in Talk.SAY:
		for l: String in key.split(" "):
			if l.begins_with("town.") and int(l.get_slice(":", 1) if l.contains(":") else "0") >= int(kinds.get(l.get_slice(":", 0), 0)):
				nobody.append(l)
	ok("and whoever has a line of their own is there to say it", nobody.is_empty(), ", ".join(nobody))
	var wrong := {}
	var fast := 0.0
	var who := ""
	var out := 0
	var many := 0
	var hours := {}
	for n_ in all.size():
		var c := {"i": 400 + n_, "strolls": all[n_]}
		var last := Vector3.INF
		var m := 2.0 * 1440.0 + 5.9 * 60.0
		while m < 2.0 * 1440.0 + 20.0 * 60.0:
			var w := Lanes.now(c, m)
			many += 1
			if w.is_empty():
				last = Vector3.INF
			else:
				out += 1
				hours[int(fposmod(m, 1440.0) / 60.0)] = int(hours.get(int(fposmod(m, 1440.0) / 60.0), 0)) + 1
				var p: Vector3 = w["at"]
				var why := _amiss(p, float(w.get("h", 0.0)) if str(w.get("kind", "at")) == "seat" else 0.0)
				if why != "":
					var key := "%s %s" % [str(all[n_]["line"]), why]
					if not wrong.has(key):
						wrong[key] = [0, p, n_, fposmod(m, 1440.0) / 60.0]
					wrong[key][0] += 1
				if last.is_finite() and str(w.get("kind", "at")) != "seat":
					var v := Vector2(p.x - last.x, p.z - last.z).length() / 2.0
					if v > fast:
						fast = v
						who = "%s no. %d at %s, %.2f h" % [all[n_]["line"], n_, str(p), fposmod(m, 1440.0) / 60.0]
				last = p if str(w.get("kind", "at")) != "seat" else Vector3.INF
			m += 2.0
	var told := PackedStringArray()
	for key: String in wrong:
		told.append("%s (%d times, first no. %d at %s, %.2f h)" % [key, wrong[key][0], wrong[key][2], str(wrong[key][1]), wrong[key][3]])
	ok("and nobody is ever in a house, in a garden's wall or off the ground (%d looks, somebody was out in %d)" % [many, out], told.is_empty(), "; ".join(told.slice(0, 14)))
	ok("nor goes faster than people go (%.1f m a minute)" % fast, fast < 6.0 and fast > 2.0, who)
	print("       out of doors, by the hour: ", hours)
	ok("and somebody who stands in a house, or a metre up in the air, is noticed", _amiss(Vector3((Town.stand[0][0] as Vector2).x, 0, (Town.stand[0][0] as Vector2).y)) == "in a house" and _amiss(Vector3(3.0, Place.WAY_FOOT.y + 0.6, -140.0)) != "")


# ------------------------------------------------------------------ the gardens by the lake
## water runs down through them, and what is planted stands in the beds and not in the walks
func _garden() -> void:
	var up := PackedStringArray()
	var wild := 0
	var many := 0
	for q: Array in Quarters.GARDENS:
		for i in 400:
			var u := (fposmod(i * 0.61803, 1.0) * 2.0 - 1.0) * (float(q[2]) - 0.2)
			var v := (fposmod(i * 0.38197 + 0.1, 1.0) * 2.0 - 1.0) * (float(q[3]) - 0.2)
			many += 1
			var l: Array = Quarters.lot(q, u, v)
			var o := Quarters.outline(q, l[0], l[1])
			var inside := Geometry2D.is_point_in_polygon(Vector2(absf(u), absf(v)), o)
			wild += int(inside != (float(l[2]) > 0.0) and absf(float(l[2])) > 0.05)
		if Quarters.spans(q)[2] < 4.0 or Quarters.spans(q)[3] < 4.0:
			up.append("a lot of the garden at %s is no lot" % str(Vector2(q[0], q[1])))
	ok("the gardens' beds are where their walks are not (%d points)" % many, wild == 0 and up.is_empty(), "%d astray; %s" % [wild, "; ".join(up)])


# ------------------------------------------------------------------ up all the stairs at once
## what there is to be looked at out here: can somebody stand so that they reach it? (The steps themselves are the walk test's.)
func _near() -> void:
	var land: Node3D = (root.get_child(root.get_child_count() - 1).get("zones") as Dictionary)["land"]
	var met := {}
	for u: Dictionary in land.get("uses"):
		var id := String(u.get("id", ""))
		if id.get_slice(".", id.get_slice_count(".") - 1).is_valid_int():      # (of what there are two, each has its number)
			id = id.substr(0, id.rfind("."))
		if Walk.BEYOND.has(id):
			met[id] = met.get(id, true) and _stands_by(land.transform * (u["p"] as Vector3), float(u.get("reach", 3.2)))
	var not_: Array = Walk.BEYOND.filter(func(id: String) -> bool: return not met.get(id, false))
	ok("whatever can be looked at on the hill (%d) has a place to stand before it" % Walk.BEYOND.size(), not_.is_empty(), ", ".join(not_))
	ok("and what hangs ten metres up in the air has none", not _stands_by(Vector3(0.0, Place.WAY_FOOT.y + 12.0, -140.0), 3.2))


func _stands_by(p: Vector3, far: float) -> bool:
	var space := root.get_world_3d().direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.30
	body.height = 1.70
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body
	for i in range(1, ceili(far / 0.4) + 1):
		for j in 24:
			var w := p + Vector3(cos(TAU * j / 24.0), 0, sin(TAU * j / 24.0)) * 0.4 * i
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(w + Vector3(0, 0.6, 0), w - Vector3(0, 4.0, 0)))
			if h.is_empty() or (h["position"] as Vector3 + Vector3(0, 1.62, 0)).distance_to(p) > far:
				continue
			q.transform = Transform3D(Basis.IDENTITY, (h["position"] as Vector3) + Vector3(0, 0.97, 0))
			if space.intersect_shape(q, 1).is_empty():
				return true
	return false


func _start() -> void:
	for b: int in A.stairs:
		for q: Array in A.stairs[b]:
			var pts: Array = []
			for i in range(A.bank.rfind(b), A.bank.find(b) - 1, -1):
				var w: float = A._way(i, q)
				var run := (A.rise(i) - 1) * A.GOING
				var a := float(q[0]) - w * run * 0.5
				var zo := float(q[1]) - float(q[2]) * A.nr[i] - A.LANE
				if pts.is_empty():
					pts.append(["before it", Vector3(a - w * 0.60, A.y0[i], zo - 0.3)])
				for e: Array in [["foot", -0.60, A.y0[i], 0.72], ["half", run * 0.5, (A.y0[i] + A.y1[i]) * 0.5, 0.72], ["head", run + 0.60, A.y1[i], 0.72], ["over", run + 0.60, A.y1[i], A.LANE + 0.70]]:
					pts.append(["%s of flight %d" % [e[0], A.nr[i]], Vector3(a + w * float(e[1]), e[2], zo + float(e[3]))])
			var last: Vector3 = pts[-1][1]
			if b == 0:      # (over the highest wall there is one bed, and then the rock)
				pts.pop_back()
			elif float(q[0]) != A.CLIMB_X:      # (there the next flight begins at once)
				pts.append(["beyond it", last + Vector3(0, 0, 1.0)])
			_send("bank %d, x %.0f" % [b, q[0]], pts, 1)
	# one more, up a stair with a bar across its second flight
	var bar := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(3.0, 3.0, 3.0)
	c.shape = s
	bar.add_child(c)
	bar.collision_layer = BAR
	bar.collision_mask = 0
	root.add_child(bar)
	bar.position = who[0]["pts"][6][1]
	_send("", who[0]["pts"], 1 | BAR)


func _send(nm: String, pts: Array, mask: int) -> void:
	var body := CharacterBody3D.new()
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.36
	s.height = 1.74
	c.shape = s
	c.position.y = 0.87
	body.add_child(c)
	body.collision_layer = 0
	body.collision_mask = mask
	body.floor_max_angle = deg_to_rad(50.0)
	body.floor_snap_length = 0.35
	root.add_child(body)
	body.position = (pts[0][1] as Vector3) + Vector3(0, 0.6, 0)
	who.append({"nm": nm, "pts": pts, "at": 0, "body": body, "stuck": 0, "last": body.position, "end": ""})


func _climb() -> bool:
	var open := 0
	for h: Dictionary in who:
		if h["end"] != "":
			continue
		open += 1
		var body: CharacterBody3D = h["body"]
		for sub in 8:
			var to: Vector3 = h["pts"][h["at"]][1]
			var d := to - body.position
			var flat := Vector2(d.x, d.z)
			if flat.length() < 0.12:
				if not body.is_on_floor() and body.position.y > to.y - 1.5:      # (still coming down)
					body.velocity = Vector3(0, body.velocity.y - 9.8 / 60.0, 0)
					body.move_and_slide()
					continue
				if absf(d.y) > 0.45:
					h["end"] = "fell at the %s: is at %s" % [h["pts"][h["at"]][0], str(body.position)]
					break
				h["at"] = int(h["at"]) + 1
				h["stuck"] = 0
				if int(h["at"]) >= (h["pts"] as Array).size():
					h["end"] = "up"
					break
				continue
			var w := flat.normalized() * minf(1.4, flat.length() * 20.0)
			body.velocity = Vector3(w.x, (0.0 if body.is_on_floor() else body.velocity.y) - 9.8 / 60.0, w.y)
			body.move_and_slide()
			h["stuck"] = int(h["stuck"]) + 1 if body.position.distance_to(h["last"]) < 0.004 else 0
			h["last"] = body.position
			if int(h["stuck"]) > 40:
				h["end"] = "stuck before the %s, at %s" % [h["pts"][h["at"]][0], str(body.position)]
				break
	t += 1
	if open > 0 and t < 4000:
		return false
	var not_up := PackedStringArray()
	for h: Dictionary in who:
		if h["nm"] != "" and h["end"] != "up":
			not_up.append("%s: %s" % [h["nm"], h["end"] if h["end"] != "" else "not done in time, at the " + str(h["pts"][h["at"]][0])])
	ok("every one of the gardeners' stairs (%d) can be climbed" % (who.size() - 1), who.size() > 1 and not_up.is_empty(), "; ".join(not_up))
	ok("and one with a bar across it cannot", str(who[-1]["end"]).begins_with("stuck"), str(who[-1]["end"]))
	print("citadel_hill: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
	return true
