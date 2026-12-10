extends SceneTree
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
	hm.map_data = hd
	var gbody := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	gcs.shape = hm
	gcs.scale = Vector3(GR.step, 1.0, GR.step)
	gcs.position = Vector3(GR.x0 + (GR.nx - 1) * GR.step * 0.5, 0.0, GR.z0 + (GR.nz - 1) * GR.step * 0.5)
	gbody.add_child(gcs)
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
	ok("every building has a volumetric collider; the streets are drawn", int(S.get("colliders", 0)) >= lots.size() and int(S["street_strips"]) == (T.laid["ways"] as Array).size(),
		"%d colliders, %d strips" % [S.get("colliders", 0), S["street_strips"]])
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
	# into a building: from 4 m in front of a lot's box, walking at its centre
	var nb := 0
	for L_v: Variant in T._plan_lots():
		if nb >= 10:
			break
		var L: Dictionary = L_v
		if str(L["key"]).begins_with("qb_chorten") or float(L["w"]) < 6.0:
			continue
		var ry := float(L["ry"])
		var fwd := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var kd: Dictionary = T._kit_dims(str(L["kit"]), str(L["key"]))
		var dd := float(kd.get("d", L["d"]))
		cases.append([c + fwd * (dd * 0.5 + 4.0), -fwd, "wall", c, dd * 0.46, str(L["key"])])
		nb += 1
	var bodies: Array = []
	for c_v: Variant in cases:
		var s: Vector2 = c_v[0]
		bodies.append(walker(root, Vector3(s.x, float(G.call("height_at", s.x, s.y)) + 0.4, s.y)))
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
			# the collider is the kit's footprint at 92%: a walker's centre stops a capsule radius (0.3) outside it
			if p.distance_to(c[3]) > float(c[4]) + 0.1:
				stopped[0] += 1
			elif notes.size() < 6:
				notes.append("%s: %.1f m from its centre, its wall at %.1f" % [c[5], p.distance_to(c[3]), c[4]])
	ok("walkers on the avenues stand on the ground and walk on (4 s at 1.6 m/s)", on[1] >= 6 and on[0] == on[1], "%d of %d; %s" % [on[0], on[1], "; ".join(notes)])
	ok("  negative: walked into a building, a walker stops at its wall", stopped[1] >= 6 and stopped[0] == stopped[1], "%d of %d; %s" % [stopped[0], stopped[1], "; ".join(notes)])
	print("xa_theodiga_town_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
