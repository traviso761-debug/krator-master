extends SceneTree
## Theodiga's inhabited levels at the world's scale (godot/xanadu/xa_theodiga.gd, from settlements/theodiga/world/bake_arc.py),
## built alone at the origin in the dam's frame (light: no sphere, no ground), each check with a negative:
##   - the plan is the one plan at the world's scale: its frame 0.7, every unit there, the storeys FULL SIZE (the owner,
##     2026-12-08: clear >= 3.3 m; the crest's blocks and the gallery 3 storeys, the fin heads 7), the Dome's rooms one storey;
##   - the walls are drawn: the shell's boxes, the partitions, the floors, in the dam's own concrete (no fallback material);
##   - every furniture piece is drawn from the pack (none missing) and stands in its own room, on its storey;
##   - every core has a flight up to the storey above (the plates keep no stairs: bake_arc.js draws scissor stairs), the floor
##     above opened over it; a walker walked up a flight reaches the storey above, one walked beside it stays on its floor;
##   - walkers (CharacterBody3D, capsule 0.3 m) dropped in rooms land on the floor; walked through a room's door they pass it,
##     walked into a wall with no door they stop; walked out of a way out (a door to the street) they pass the shell.
##   & godot_console --headless --path godot --script res://tests/xa_theodiga_test.gd

const XaTheodiga := preload("res://xanadu/xa_theodiga.gd")
const STEPS := 150                    # physics frames a walk runs (2.5 s at 60 Hz, 1.6 m/s: 4 m)
const SPEED := 1.6

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


static func in_poly(P: Array, x: float, z: float) -> bool:
	var c := false
	var j := P.size() - 1
	for i in range(P.size()):
		var a: Array = P[i]
		var b: Array = P[j]
		if (float(a[1]) > z) != (float(b[1]) > z) and x < (float(b[0]) - float(a[0])) * (z - float(a[1])) / (float(b[1]) - float(a[1])) + float(a[0]):
			c = not c
		j = i
	return c


static func edge_d(P: Array, x: float, z: float) -> float:
	var d := INF
	var p := Vector2(x, z)
	for i in range(P.size()):
		var a := Vector2(float(P[i][0]), float(P[i][1]))
		var b := Vector2(float(P[(i + 1) % P.size()][0]), float(P[(i + 1) % P.size()][1]))
		d = minf(d, Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p))
	return d


static func centroid(P: Array) -> Vector2:
	var c := Vector2.ZERO
	for q: Variant in P:
		c += Vector2(float(q[0]), float(q[1]))
	return c / float(P.size())


## the inward direction of the room's edge nearest `at`, and that edge
static func door_in(P: Array, at: Vector2) -> Vector2:
	var best := INF
	var dir := Vector2.ZERO
	var c := centroid(P)
	for i in range(P.size()):
		var a := Vector2(float(P[i][0]), float(P[i][1]))
		var b := Vector2(float(P[(i + 1) % P.size()][0]), float(P[(i + 1) % P.size()][1]))
		var d := Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at)
		if d < best:
			best = d
			var e := (b - a).normalized()
			dir = Vector2(-e.y, e.x)
			if dir.dot(c - at) < 0.0:
				dir = -dir
	return dir


func walker(root: Node3D, p: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0.0, 0.85, 0.0)
	w.add_child(cs)
	w.floor_snap_length = 0.3
	root.add_child(w)
	w.global_position = p
	return w


func _initialize() -> void:
	var root := Node3D.new()
	root.name = "TheodigaTest"
	get_root().add_child(root)
	var A := XaTheodiga.new()
	A.data = XaTheodiga.load_data()
	var D: Dictionary = A.data
	ok("the bake is there (settlements/theodiga/world/bake_arc.py)", not D.is_empty(), XaTheodiga.PATH)
	if D.is_empty():
		quit(1)
		return
	# ---------------------------------------------------------------- the plan at the world's scale, full-size storeys
	var F: Dictionary = D.get("frame", {})
	ok("the plan's frame is the world's (scale 0.7: bow 98, half-span 224, crest 280 m over the foot)",
		absf(float(F.get("s", 0)) - 0.7) < 1e-6 and absf(float(F.get("bow", 0)) - 98.0) < 1e-3 and absf(float(F.get("half", 0)) - 224.0) < 1e-3, str(F))
	var B: Array = D["buildings"]
	var by_area := {}
	var low := 0
	var low_neg := 0
	for b_v: Variant in B:
		var b: Dictionary = b_v
		var ar := str(b["area"])
		if not by_area.has(ar):
			by_area[ar] = {"units": 0, "storeys": {}}
		by_area[ar]["units"] += 1
		var n: int = (b["storeys"] as Array).size()
		by_area[ar]["storeys"][n] = int(by_area[ar]["storeys"].get(n, 0)) + 1
		for s_v: Variant in (b["storeys"] as Array):
			var clear := float(s_v["h"])   # a storey's h is its clear height (the plates' clear = pitch - slab)
			if clear < 3.3 - 1e-6:
				low += 1
			if clear * 0.7 < 3.3 - 1e-6 and ar != "dome":
				low_neg += 1
	ok("every unit of the one plan is drawn (70: the Dome's 13, the crest's 40, the gallery's 11, the fin heads' 6)",
		B.size() == 70 and by_area.get("dome", {}).get("units", 0) == 13 and by_area.get("crest", {}).get("units", 0) == 40
		and by_area.get("gallery", {}).get("units", 0) == 11 and by_area.get("fin", {}).get("units", 0) == 6, str(by_area))
	ok("the storeys are full size: every room's clear height at least 3.3 m", low == 0, "%d low" % low)
	ok("  negative: the same storeys scaled 0.7 again (the plan scaled whole, storeys and all) would be too low", low_neg > 0, "%d low" % low_neg)
	ok("fewer storeys in the scaled bands: the crest's blocks and the gallery 3 each, the fin heads 7, the Dome's rooms 1",
		(by_area["crest"]["storeys"] as Dictionary).keys() == [3] and (by_area["gallery"]["storeys"] as Dictionary).keys() == [3]
		and (by_area["fin"]["storeys"] as Dictionary).keys() == [7] and (by_area["dome"]["storeys"] as Dictionary).keys() == [1], str(by_area))
	# ---------------------------------------------------------------- drawn
	var t0 := Time.get_ticks_msec()
	A.build(root)
	var S: Dictionary = A.stats
	print("built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S)])
	ok("the shell, the partitions and the floors are drawn", int(S["shell_boxes"]) > 5000 and int(S["partition_boxes"]) > 3000
		and int(S["floor_tris"]) > 1000 and int(S["roofs"]) > 40, "shell %d, partitions %d, floor tris %d, roofs %d" % [S["shell_boxes"], S["partition_boxes"], S["floor_tris"], S["roofs"]])
	ok("in the dam's own concrete (its page pack, world-metre triplanar), not the fallback", not bool(S.get("fallback_material", true)))
	# the open world allows no trimesh collider (xanadu_open_test "no trimesh colliders"): the floors are convex prisms
	var shapes := {"concave": 0, "convex": 0}
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CollisionShape3D:
			if (n as CollisionShape3D).shape is ConcavePolygonShape3D:
				shapes["concave"] += 1
			elif (n as CollisionShape3D).shape is ConvexPolygonShape3D:
				shapes["convex"] += 1
		stack.append_array(n.get_children())
	ok("no trimesh colliders: the floors are convex prisms", shapes["concave"] == 0 and shapes["convex"] >= int(S.get("floor_prisms", 1)) and int(S.get("floor_prisms", 0)) > 500, str(shapes))
	ok("  negative: the count sees a trimesh", (func() -> bool:
		var cs := CollisionShape3D.new()
		cs.shape = ConcavePolygonShape3D.new()
		var c := 1 if cs.shape is ConcavePolygonShape3D else 0
		cs.free()
		return c == 1).call())
	ok("every furniture piece is drawn from the pack", int(S["pieces"]) == (D["furniture"] as Array).size() and (S["missing"] as Array).is_empty()
		and str(S.get("furniture_error", "")) == "", "%d of %d, missing %s %s" % [S["pieces"], (D["furniture"] as Array).size(), str(S["missing"]), str(S.get("furniture_error", ""))])
	# every piece in its own room, on its storey
	var rooms := {}
	for R_v: Variant in A.rooms():
		rooms[str(R_v["id"])] = R_v
	var out := 0
	var first := ""
	for f_v: Variant in (D["furniture"] as Array):
		var f: Dictionary = f_v
		var R: Dictionary = rooms.get(str(f["room"]), {})
		var x := float(f["x"])
		var z := float(f["z"])
		var y := float(f["y"])
		if R.is_empty() or (not in_poly(R["poly"], x, z) and edge_d(R["poly"], x, z) > 0.3) or y < float(R["y"]) - 0.05 or y > float(R["y"]) + float(R["h"]):
			out += 1
			if first == "":
				first = "%s %s at %.1f,%.1f,%.1f" % [f["key"], f["room"], x, y, z]
	ok("every piece stands in its own room on its storey", out == 0, "%d out%s" % [out, ("; " + first) if first != "" else ""])
	var neg_out := 0
	for f_v: Variant in (D["furniture"] as Array).slice(0, 200):
		var R: Dictionary = rooms.get(str(f_v["room"]), {})
		if R.is_empty() or (not in_poly(R["poly"], float(f_v["x"]) + 12.0, float(f_v["z"])) and edge_d(R["poly"], float(f_v["x"]) + 12.0, float(f_v["z"])) > 0.3):
			neg_out += 1
	ok("  negative: the first 200 pieces moved 12 m east mostly leave their rooms", neg_out > 100, "%d of 200" % neg_out)
	# ---------------------------------------------------------------- walkers
	await physics_frame
	await physics_frame
	var cases: Array = []          # [kind, start, dir, floor y, plane point, room id]
	var k_in := 0
	var k_street := 0
	var k_wall := 0
	var ids: Array = rooms.keys()
	ids.sort()
	for i in range(0, ids.size(), 7):
		var R: Dictionary = rooms[ids[i]]
		var P: Array = R["poly"]
		var y := float(R["y"])
		for d_v: Variant in (R["doors"] as Array):
			var at := Vector2(float(d_v["at"][0]), float(d_v["at"][1]))
			var inw := door_in(P, at)
			var street := str(d_v.get("to", "")) == "street"
			if street and k_street < 12:
				cases.append(["street", at + inw * 0.9, -inw, y, at, R["id"]])
				k_street += 1
			elif not street and k_in < 24 and str(R["kind"]) != "corridor":
				cases.append(["door", at + inw * 0.9, -inw, y, at, R["id"]])
				k_in += 1
			break
		# a wall: the middle of the room's longest edge with no door within 2 m
		if k_wall < 16 and str(R["kind"]) != "corridor":
			var best := 0.0
			var wm := Vector2.ZERO
			for e in range(P.size()):
				var a := Vector2(float(P[e][0]), float(P[e][1]))
				var b := Vector2(float(P[(e + 1) % P.size()][0]), float(P[(e + 1) % P.size()][1]))
				var m := (a + b) * 0.5
				var clear := true
				for d_v: Variant in (R["doors"] as Array):
					if Vector2(float(d_v["at"][0]), float(d_v["at"][1])).distance_to(m) < 2.0:
						clear = false
				if clear and a.distance_to(b) > best:
					best = a.distance_to(b)
					wm = m
			if best > 2.5:
				var inw2 := door_in(P, wm)
				cases.append(["wall", wm + inw2 * 0.9, -inw2, y, wm, R["id"]])
				k_wall += 1
	var bodies: Array = []
	for c_v: Variant in cases:
		var c: Array = c_v
		var s2: Vector2 = c[1]
		bodies.append(walker(root, Vector3(s2.x, float(c[3]) + 0.25, s2.y)))
	for _i in range(STEPS):
		for j in range(bodies.size()):
			var w: CharacterBody3D = bodies[j]
			var d2: Vector2 = cases[j][2]
			var v := Vector3(d2.x * SPEED, w.velocity.y - 9.8 / 60.0, d2.y * SPEED)
			if w.is_on_floor():
				v.y = 0.0
			w.velocity = v
			w.move_and_slide()
		await physics_frame
	var passed := {"door": [0, 0], "street": [0, 0], "wall": [0, 0]}
	var fell := 0
	var notes: Array = []
	for j in range(bodies.size()):
		var c: Array = cases[j]
		var w: CharacterBody3D = bodies[j]
		var p := Vector2(w.global_position.x, w.global_position.z)
		var past := (p - (c[4] as Vector2)).dot(c[2] as Vector2)
		passed[c[0]][1] += 1
		if past > 0.5:
			passed[c[0]][0] += 1
		elif c[0] != "wall" and notes.size() < 6:
			notes.append("%s %s stopped %.2f m short" % [c[0], c[5], -past])
		if c[0] == "wall" and past > 0.0 and notes.size() < 6:
			notes.append("wall %s crossed by %.2f m" % [c[5], past])
		# a way out leaves onto the page's exterior (the crest's walk, the Dome's deck), not drawn here: only the rooms' walkers
		if c[0] != "street" and w.global_position.y < float(c[3]) - 0.5:
			fell += 1
			if notes.size() < 8:
				notes.append("%s %s fell to %.1f (floor %.1f)" % [c[0], c[5], w.global_position.y, float(c[3])])
	ok("walkers in the rooms land on the floors and stay on them (none falls through)", fell == 0, "%d of %d fell; %s" % [fell, bodies.size(), "; ".join(notes)])
	ok("walked through a room's door, a walker passes it", passed["door"][1] >= 10 and passed["door"][0] == passed["door"][1],
		"%d of %d; %s" % [passed["door"][0], passed["door"][1], "; ".join(notes)])
	ok("walked out of a way out, a walker passes the shell", passed["street"][1] >= 4 and passed["street"][0] == passed["street"][1],
		"%d of %d" % [passed["street"][0], passed["street"][1]])
	ok("  negative: walked into a wall with no door, a walker stops", passed["wall"][1] >= 8 and passed["wall"][0] == 0,
		"%d of %d crossed" % [passed["wall"][0], passed["wall"][1]])
	# ---------------------------------------------------------------- the stairs
	var n_core := 0
	var n_flight := 0
	for b_v: Variant in B:
		var S2: Array = b_v["storeys"]
		for i in range(S2.size() - 1):
			for R_v: Variant in (S2[i]["rooms"] as Array):
				if str(R_v["kind"]) == "core":
					n_core += 1
		n_flight += (b_v.get("stairs", []) as Array).size()
	ok("every core below a top storey has its flight up", n_flight == n_core and n_core > 100 and (D.get("stair_skips", []) as Array).is_empty(),
		"%d flights, %d cores, skips %s" % [n_flight, n_core, str(D.get("stair_skips", []))])
	var climbs: Array = []
	var fi := 0
	for b_v: Variant in B:
		for f_v: Variant in (b_v.get("stairs", []) as Array):
			fi += 1
			if fi % 9 != 0 or climbs.size() >= 16:
				continue
			var f: Dictionary = f_v
			var a := Vector2(float(f["from"][0]), float(f["from"][1]))
			var b2 := Vector2(float(f["top"][0]), float(f["top"][1]))
			var u := (b2 - a).normalized()
			var vv := Vector2(float(f["frame"]["v"][0]), float(f["frame"]["v"][1]))
			# the beside case: on the landing strip, level with the flight (the floor whole there)
			var side := Vector2(float(f["frame"]["o"][0]), float(f["frame"]["o"][1])) + u * (float(f["frame"]["s0"]) - 0.7) + vv * 0.45
			climbs.append([a - u * 0.7, u, float(f["y0"]), float(f["y1"]), str(f["id"]), side])
	var cb: Array = []
	var sb: Array = []
	for c_v: Variant in climbs:
		var s2: Vector2 = c_v[0]
		cb.append(walker(root, Vector3(s2.x, float(c_v[2]) + 0.1, s2.y)))
		var s3: Vector2 = c_v[5]
		sb.append(walker(root, Vector3(s3.x, float(c_v[2]) + 0.1, s3.y)))
	for _i in range(600):
		for j in range(climbs.size()):
			var d2: Vector2 = climbs[j][1]
			for w: CharacterBody3D in [cb[j], sb[j]]:
				var v := Vector3(d2.x * SPEED, w.velocity.y - 9.8 / 60.0, d2.y * SPEED)
				if w.is_on_floor():
					v.y = minf(v.y, 0.0)
				w.velocity = v
				w.move_and_slide()
		await physics_frame
	var up := 0
	var stay := 0
	var cnotes: Array = []
	for j in range(climbs.size()):
		var c: Array = climbs[j]
		var yc := (cb[j] as CharacterBody3D).global_position.y
		var ys := (sb[j] as CharacterBody3D).global_position.y
		if absf(yc - float(c[3])) < 0.35:
			up += 1
		elif cnotes.size() < 5:
			cnotes.append("%s at %.2f (from %.2f to %.2f)" % [c[4], yc, float(c[2]), float(c[3])])
		if absf(ys - float(c[2])) < 0.35:
			stay += 1
	ok("walked up a flight, a walker reaches the storey above", climbs.size() >= 10 and up == climbs.size(),
		"%d of %d; %s" % [up, climbs.size(), "; ".join(cnotes)])
	ok("  negative: walked the same way beside the flight, a walker stays on its floor", stay == climbs.size(), "%d of %d" % [stay, climbs.size()])
	print("xa_theodiga_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
