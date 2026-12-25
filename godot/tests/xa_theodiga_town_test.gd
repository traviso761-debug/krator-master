extends SceneTree
const XaRooms := preload("res://xanadu/xa_rooms.gd")
## Theodiga's town on the east bench (godot/xanadu/xa_theodiga_town.gd, from settlements/theodiga/world/lay_town.js), built alone
## in the dam frame (no sphere), each check with a negative:
##   - every lot is drawn from its kit (the scrap Xanadu set, the Qiblai kit), none as a massing box;
##   - every building has a volumetric collider, the streets are drawn;
##   - every building is seated on its ground (its foot at its footprint's lowest ground, within 0.1 m);
##   - the census is the bake's (the page's quarters, 3,673 people);
##   - walkers (CharacterBody3D) set on the streets stand on the ground; walked along a street they keep to it; walked into a
##     building they stop at its wall.
##   & godot_console --headless --path godot --script res://tests/xa_theodiga_town_test.gd

const XaTown := preload("res://xanadu/xa_theodiga_town.gd")

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func walker(root: Node3D, p: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0.0, 0.85, 0.0)
	w.add_child(cs)
	w.floor_snap_length = 0.5
	root.add_child(w)
	w.global_position = p
	return w


func _initialize() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var T := XaTown.new()
	ok("the laid town and its ground load", T.load_data(), "res://data/theodiga/town-laid.json")
	# the ground the walkers stand on: the bake's (in the world the sphere's ground body is there)
	var GR: RefCounted = T.ground
	var hm := HeightMapShape3D.new()
	hm.map_width = int(GR.nx)
	hm.map_depth = int(GR.nz)
	var hd := PackedFloat32Array()
	hd.resize(hm.map_width * hm.map_depth)
	for i in range(hd.size()):
		hd[i] = float(GR.h[i]) * 0.1
	# the benches cut into it (town-cut.bin, as the region's ground is cut with it): their own body, the bake's nodes inside its
	# square dropped out of the way. On the uncut bake a walker set on a bench started under the ground and fell
	var cut_side: float = (int(GR.cn) - 1) * float(GR.ccell)
	for iz in range(hm.map_depth):
		for ix in range(hm.map_width):
			var bx: float = GR.x0 + ix * GR.step
			var bz: float = GR.z0 + iz * GR.step
			if int(GR.cn) > 0 and bx > GR.cx0 + 0.01 and bz > GR.cz0 + 0.01 and bx < GR.cx0 + cut_side - 0.01 and bz < GR.cz0 + cut_side - 0.01:
				hd[iz * hm.map_width + ix] = -1000.0
	hm.map_data = hd
	var gbody := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	gcs.shape = hm
	gcs.scale = Vector3(GR.step, 1.0, GR.step)
	gcs.position = Vector3(GR.x0 + (GR.nx - 1) * GR.step * 0.5, 0.0, GR.z0 + (GR.nz - 1) * GR.step * 0.5)
	gbody.add_child(gcs)
	if int(GR.cn) > 0:
		var hc := HeightMapShape3D.new()
		hc.map_width = int(GR.cn)
		hc.map_depth = int(GR.cn)
		hc.map_data = GR.cut
		var ccs := CollisionShape3D.new()
		ccs.shape = hc
		ccs.scale = Vector3(GR.ccell, 1.0, GR.ccell)
		ccs.position = Vector3(GR.cx0 + cut_side * 0.5, 0.0, GR.cz0 + cut_side * 0.5)
		gbody.add_child(ccs)
	gbody.collision_layer = 1 | (1 << 19)      # its own bit too: the walkers are set down by a ray that sees only the ground
	root.add_child(gbody)
	var lots: Array = T.laid.get("lots", [])
	var t0 := Time.get_ticks_msec()
	T.build(root)
	var S: Dictionary = T.stats
	print("built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S).substr(0, 600)])
	var massing_keys := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not T.city.protos.has(str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			massing_keys[str(L["key"]) + "#" + str(int(L.get("v", 0)))] = true
	ok("every lot is drawn from its kit, none as massing", int(S["lots_placed"]) == lots.size() and int(S["massing_lots"]) == 0,
		"%d placed of %d, %d massing %s" % [S["lots_placed"], lots.size(), S["massing_lots"], str(massing_keys.keys())])
	ok("  negative: the lots count is what the bake laid (not a fixed number)", lots.size() > 300, "%d" % lots.size())
	# (es_town draws a way cut at its junctions in several strips, one patch filling each junction: street_ways counts the
	# ways drawn, street_strips the strips)
	ok("every building has a volumetric collider; the streets are drawn", int(S.get("colliders", 0)) >= lots.size() and int(S["street_ways"]) == (T.laid["ways"] as Array).size(),
		"%d colliders, %d ways drawn of %d" % [S.get("colliders", 0), S["street_ways"], (T.laid["ways"] as Array).size()])
	ok("  negative: the strips are the pieces between junctions, more than the ways (%d strips of %d ways, %d junction patches)" % [S["street_strips"], S["street_ways"], int(S.get("junction_patches", 0))],
		int(S["street_strips"]) > int(S["street_ways"]) and int(S.get("junction_patches", 0)) > 0)
	# seated: each lot's foot at its footprint's lowest ground
	var off := 0
	var off_neg := 0
	for L_v: Variant in T._plan_lots():
		var L: Dictionary = L_v
		var lo := T._foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		if absf(float(L["y"]) - lo) > 0.1:
			off += 1
		if absf(float(L["y"]) + 2.0 - lo) > 0.1:
			off_neg += 1
	ok("every building is seated on its footprint's lowest ground", off == 0, "%d off" % off)
	ok("  negative: 2 m up, every one would be off", off_neg == lots.size(), "%d" % off_neg)
	# the water (settlements/theodiga/world/leat.js): the leat and its head cistern drawn, core/water's still surface, a body
	var Wd: Dictionary = T.laid.get("water", {}) if T.laid.get("water", null) is Dictionary else {}
	var nrec := (Wd.get("leat", []) as Array).size()
	var wn: Node = root.find_child("TheodigaWater", true, false)
	var wmesh: MeshInstance3D = wn.get_node_or_null("water") as MeshInstance3D if wn != null else null
	var wsh: String = ((wmesh.material_override as ShaderMaterial).shader.resource_path) if wmesh != null and wmesh.material_override is ShaderMaterial else ""
	var wbody: Node = wn.get_node_or_null("Body") if wn != null else null
	ok("the leat and its head cistern are drawn, their water core/water's", wn != null and int(wn.get_meta("leat_segments", 0)) == nrec and int(wn.get_meta("cisterns", 0)) == 1
		and wsh.ends_with("water_still.gdshader") and wbody != null and wbody.get_child_count() >= nrec,
		"%d of %d segments, %d cistern, water %s, %d shapes" % [int(wn.get_meta("leat_segments", 0)) if wn else 0, nrec, int(wn.get_meta("cisterns", 0)) if wn else 0, wsh.get_file(), wbody.get_child_count() if wbody else 0])
	ok("  negative: the segments counted are the bake's (not a fixed number)", nrec > 50, "%d" % nrec)
	# the terrace streets' benches (hill_town.js, lay_town.js town-cut.bin): the town's ground level across each street (its middle
	# and 0.3 m in from either edge within 0.15 m of the deck), its retaining walls and flights drawn with their bodies
	var benches: Array = T.laid.get("benches", [])
	var tilt := 0
	var tilt_raw := 0
	var nq := 0
	for b_v: Variant in benches:
		var Bd: Dictionary = b_v
		var hw := float(Bd["w"]) * 0.5 - 0.3
		var P: Array = Bd["pts"]
		for i in range(1, P.size() - 1, 3):
			var q: Array = P[i]
			var deck := float(q[2])
			nq += 1
			var bad := false
			var bad_raw := false
			for e: float in [-hw, 0.0, hw]:
				var px := float(q[0]) + float(q[3]) * e
				var pz := float(q[1]) + float(q[4]) * e
				if absf(float(GR.call("height_at", px, pz)) - deck) > 0.15:
					bad = true
				if absf(float(GR.call("raw_height_at", px, pz)) - deck) > 0.15:
					bad_raw = true
			tilt += int(bad)
			tilt_raw += int(bad_raw)
	ok("every terrace street is level across on the town's ground", nq > 100 and tilt == 0, "%d of %d points tilted" % [tilt, nq])
	ok("  negative: on the uncut ground most of them tilt", tilt_raw * 2 > nq, "%d of %d" % [tilt_raw, nq])
	var bw: Node = root.find_child("BenchWalls", true, false)
	var bb: Node = root.find_child("BenchWallsBody", true, false)
	ok("the benches' retaining walls and flights are drawn, each with a body", bw != null and int(S.get("bench_walls", 0)) > 200 and int(S.get("bench_flights", 0)) > 5
		and bb != null and bb.get_child_count() == int(S.get("bench_walls", 0)) + int(S.get("bench_flights", 0)) + int(S.get("bench_wall_piers", 0)),
		"%d wall segments (%d m, tallest %.1f m), %d flights, %d shapes" % [int(S.get("bench_walls", 0)), int(S.get("bench_wall_m", 0)), float(S.get("bench_wall_tallest", 0.0)), int(S.get("bench_flights", 0)), bb.get_child_count() if bb else 0])
	# the walls broken up (the owner, 2026-12-20): a wall over hill_town.js STEP_MIN in two courses with a ledge between, no course
	# over 12 m, limewashed counterforts on the faces; the negative: the same walls in one course (the bench's whole height) would be
	var whole := 0.0
	for b_v: Variant in (T.laid.get("benches", []) as Array):
		for q_v: Variant in ((b_v as Dictionary)["pts"] as Array):
			whole = maxf(whole, float((q_v as Array)[5]) - float((q_v as Array)[2]))
	ok("the tall walls are stepped and buttressed (no course over 12 m)", float(S.get("bench_wall_course_max", 99.0)) <= 12.0 and int(S.get("bench_wall_stepped", 0)) > 200
		and int(S.get("bench_wall_piers", 0)) > 100 and root.find_child("BenchWallPiers", true, false) != null,
		"tallest course %.1f m, %d stepped segments, %d counterforts, %d shelves" % [float(S.get("bench_wall_course_max", 0.0)), int(S.get("bench_wall_stepped", 0)), int(S.get("bench_wall_piers", 0)), int(S.get("bench_wall_shelves", 0))])
	ok("  negative: in one course the tallest would be over 12 m", whole > 12.0, "%.1f m" % whole)
	# the walls' planting (the owner, 2026-12-20: "plant the ledges"): shrubs on the ledges, each standing on the town's ground there,
	# and creepers over the copings; the negative: the same shrubs 2 m up would float
	var off_g := 0
	var off_up := 0
	for tf: Transform3D in T.ledge_shrubs:
		var gy := float(GR.call("height_at", tf.origin.x, tf.origin.z))
		off_g += int(absf(tf.origin.y + 0.15 - gy) > 0.5)
		off_up += int(absf(tf.origin.y + 2.15 - gy) > 0.5)
	ok("the ledges are planted, every shrub on the ground, creepers over the copings", T.ledge_shrubs.size() > 300 and off_g * 20 < T.ledge_shrubs.size()
		and int(S.get("wall_creepers", 0)) > 300 and root.find_child("WallCreepers", true, false) != null,
		"%d shrubs (%d off the ground), %d creepers" % [T.ledge_shrubs.size(), off_g, int(S.get("wall_creepers", 0))])
	ok("  negative: 2 m up the shrubs would be off the ground", off_up * 2 > T.ledge_shrubs.size(), "%d of %d" % [off_up, T.ledge_shrubs.size()])
	var C: Dictionary = T.census()
	ok("the census is the bake's (the page's quarters)", int(C.get("people", 0)) == int(((T.laid.get("counts", {}) as Dictionary)).get("people", -1)) and int(C.get("people", 0)) > 3000 and (C.get("byQuarter", {}) as Dictionary).size() == 7, str(C.get("byQuarter", {})))
	# walkers on the avenues
	await physics_frame
	await physics_frame
	var G: RefCounted = T.ground
	var cases: Array = []
	for w_v: Variant in (T.laid["ways"] as Array):
		var w: Dictionary = w_v
		if str(w["cls"]) != "avenue" or cases.size() >= 12:
			continue
		var P: Array = w["pts"]
		# the ways are resampled every 2 m: a run of 9 points (16 m) as the leg walked
		for i in range(0, P.size() - 9, maxi(9, P.size() / 3)):
			var a := Vector2(float(P[i][0]), float(P[i][1]))
			var b := Vector2(float(P[i + 8][0]), float(P[i + 8][1]))
			if a.distance_to(b) < 12.0:
				continue
			var d := (b - a).normalized()
			cases.append([a + d * 2.0, d, "street"])
			if cases.size() >= 12:
				break
	# into a building: from 4 m behind a lot's box, walking at its centre (its back: a hill-town building's door is on its street
	# front, so a walker aimed at the front's middle walks in through the door). Only solid lots: a hollow one (xanadu/xa_rooms.gd
	# walkable, its rooms open, its walls cut by its doors: the court houses, the guild halls) is walked into on purpose
	var nb := 0
	for L_v: Variant in T._plan_lots():
		if nb >= 10:
			break
		var L: Dictionary = L_v
		if str(L["key"]).begins_with("qb_chorten") or float(L["w"]) < 6.0 or XaRooms.walkable(str(L["key"]), int(L.get("v", 0))):
			continue
		var ry := float(L["ry"])
		var fwd := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var kd: Dictionary = T._kit_dims(str(L["kit"]), str(L["key"]))
		var dd := float(kd.get("d", L["d"]))
		cases.append([c - fwd * (dd * 0.5 + 4.0), fwd, "wall", c, maxf(1.2, float(L["d"]) * 0.9) * 0.5, str(L["key"])])
		nb += 1
	var bodies: Array = []
	for c_v: Variant in cases:
		var s: Vector2 = c_v[0]
		# set down on the ground body itself: on a bench's steep face its triangles and the bilinear height differ by more than a step
		var gy0 := float(G.call("height_at", s.x, s.y))
		var rq := PhysicsRayQueryParameters3D.create(Vector3(s.x, gy0 + 40.0, s.y), Vector3(s.x, gy0 - 40.0, s.y), 1 << 19)
		var hit := root.get_world_3d().direct_space_state.intersect_ray(rq)
		if not hit.is_empty():
			gy0 = maxf(gy0, (hit["position"] as Vector3).y)
		bodies.append(walker(root, Vector3(s.x, gy0 + 0.4, s.y)))
	for _i in range(240):
		for j in range(bodies.size()):
			var w: CharacterBody3D = bodies[j]
			var d2: Vector2 = cases[j][1]
			var v := Vector3(d2.x * 1.6, w.velocity.y - 9.8 / 60.0, d2.y * 1.6)
			if w.is_on_floor():
				v.y = minf(v.y, 0.0)
			w.velocity = v
			w.move_and_slide()
		await physics_frame
	var on := [0, 0]
	var stopped := [0, 0]
	var notes: Array = []
	for j in range(bodies.size()):
		var c: Array = cases[j]
		var w: CharacterBody3D = bodies[j]
		var p := Vector2(w.global_position.x, w.global_position.z)
		var gy := float(G.call("height_at", p.x, p.y))
		if c[2] == "street":
			on[1] += 1
			if absf(w.global_position.y - gy) < 0.6 and p.distance_to(c[0]) > 4.0:
				on[0] += 1
			elif notes.size() < 4:
				notes.append("street walker at %.1f over the ground, %.1f m on" % [w.global_position.y - gy, p.distance_to(c[0])])
		else:
			stopped[1] += 1
			# the collider is the lot's footprint at 90% (xa_theodiga_town.gd build_colliders): a walker's centre stops a capsule radius (0.3) outside it
			if w.global_position.y < gy - 1.0:
				notes.append("%s: fell %.1f m through the ground" % [c[5], gy - w.global_position.y])
			elif p.distance_to(c[3]) > float(c[4]) + 0.1:
				stopped[0] += 1
			elif notes.size() < 6:
				notes.append("%s: %.1f m from its centre, its wall at %.1f" % [c[5], p.distance_to(c[3]), c[4]])
	ok("walkers on the avenues stand on the ground and walk on (4 s at 1.6 m/s)", on[1] >= 6 and on[0] == on[1], "%d of %d; %s" % [on[0], on[1], "; ".join(notes)])
	ok("  negative: walked into a building, a walker stops at its wall", stopped[1] >= 6 and stopped[0] == stopped[1], "%d of %d; %s" % [stopped[0], stopped[1], "; ".join(notes)])
	print("xa_theodiga_town_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
