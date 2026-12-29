extends SceneTree
## The hill under the town: as solid as it is drawn, and every gardeners' stair on it can be climbed by a body as broad as the player's.
##   godot --headless --path godot -s res://tests/citadel_hill_test.gd -- --no-gi --no-people --zones=land,walls,shells      (about a minute)
const A := preload("res://citadel/cd_andenes.gd")
const Place := preload("res://citadel/cd_place.gd")
const Walk := preload("res://tests/citadel_walk_test.gd")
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


# ------------------------------------------------------------------ up all the stairs at once
## what there is to be looked at out here: can somebody stand so that they reach it? (The steps themselves are the walk test's.)
func _near() -> void:
	var land: Node3D = (root.get_child(root.get_child_count() - 1).get("zones") as Dictionary)["land"]
	var met := {}
	for u: Dictionary in land.get("uses"):
		if Walk.BEYOND.has(u.get("id", "")):
			met[u["id"]] = _stands_by(land.transform * (u["p"] as Vector3), float(u.get("reach", 3.2)))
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
