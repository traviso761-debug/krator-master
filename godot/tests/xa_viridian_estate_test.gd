extends SceneTree
## Misṭ-Gārḍan (godot/xanadu/xa_viridian_estate.gd, from settlements/viridian/world/lay_estate.js), built alone in the estate's
## frame (no sphere), each check with a negative:
##   - every place is drawn from its kit (the Qiblai kit, the estate's own pack), none as a massing box;
##   - every building has a volumetric collider, the ways are drawn;
##   - every building is seated on its footprint's lowest ground;
##   - every pad is level on the estate's ground (the bake's ground is not);
##   - the tea: every hedge the bake traced is drawn, on the ground;
##   - walkers set on the way to the Green Gate walk on along it; walked into a building they are stopped short of its core.
##   & godot_console --headless --path godot --script res://tests/xa_viridian_estate_test.gd

const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaEstate := preload("res://xanadu/xa_viridian_estate.gd")
const GX0 := -720.0
const GX1 := 1000.0
const GZ0 := -420.0
const GZ1 := 420.0
const GSTEP := 2.0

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
	var T := XaEstate.new()
	ok("the laid estate and its ground load", T.load_data(), "res://data/viridian/estate-laid.json")
	var G: RefCounted = T.ground
	# the ground the walkers stand on: the estate's (the bake's with the pads), over the head house, the court, the works
	var hm := HeightMapShape3D.new()
	hm.map_width = int((GX1 - GX0) / GSTEP) + 1
	hm.map_depth = int((GZ1 - GZ0) / GSTEP) + 1
	var hd := PackedFloat32Array()
	hd.resize(hm.map_width * hm.map_depth)
	for j in range(hm.map_depth):
		for i in range(hm.map_width):
			hd[j * hm.map_width + i] = float(G.call("height_at", GX0 + i * GSTEP, GZ0 + j * GSTEP))
	hm.map_data = hd
	var gbody := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	gcs.shape = hm
	gcs.scale = Vector3(GSTEP, 1.0, GSTEP)
	gcs.position = Vector3((GX0 + GX1) * 0.5, 0.0, (GZ0 + GZ1) * 0.5)
	gbody.add_child(gcs)
	root.add_child(gbody)
	var lots: Array = T.laid.get("lots", [])
	var t0 := Time.get_ticks_msec()
	T.build(root)
	var S: Dictionary = T.stats
	print("built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S).substr(0, 700)])
	var massing_keys := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not T.city.protos.has(str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			massing_keys[str(L["key"]) + "#" + str(int(L.get("v", 0)))] = true
	ok("every place is drawn from its kit, none as massing", int(S["lots_placed"]) == lots.size() and int(S["massing_lots"]) == 0,
		"%d placed of %d, %d massing %s" % [S["lots_placed"], lots.size(), S["massing_lots"], str(massing_keys.keys())])
	ok("  negative: the places counted are the bake's (the page's 52)", lots.size() >= 50, "%d" % lots.size())
	ok("every building has a volumetric collider; the ways are drawn", int(S.get("colliders", 0)) >= lots.size() and int(S["street_ways"]) == (T.laid["ways"] as Array).size(),
		"%d colliders, %d ways drawn, in %d strips" % [S.get("colliders", 0), S["street_ways"], S["street_strips"]])
	# seated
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
	# the pads level: a 5 x 5 grid inside each within 0.05 m of its level on the estate's ground; on the bake's, most are not
	var tilted := 0
	var tilted_raw := 0
	var pads: Array = T.laid.get("pads", [])
	var pad_notes: Array = []
	for p_v: Variant in pads:
		var p: Dictionary = p_v
		var bad := false
		var bad_raw := false
		var worst := 0.0
		for i in range(5):
			for j in range(5):
				var x := lerpf(float(p["x0"]), float(p["x1"]), i / 4.0)
				var z := lerpf(float(p["z0"]), float(p["z1"]), j / 4.0)
				var dv := absf(float(G.call("height_at", x, z)) - float(p["y"]))
				worst = maxf(worst, dv)
				bad = bad or dv > 0.05
				bad_raw = bad_raw or absf(float(G.call("raw_height_at", x, z)) - float(p["y"])) > 0.05
		tilted += int(bad)
		tilted_raw += int(bad_raw)
		if bad and pad_notes.size() < 4:
			pad_notes.append("%s %.0f..%.0f x %.0f..%.0f off by %.2f m" % [str(p.get("id", "?")), float(p["x0"]), float(p["x1"]), float(p["z0"]), float(p["z1"]), worst])
	ok("every pad is level on the estate's ground", pads.size() > 20 and tilted == 0, "%d of %d tilted %s" % [tilted, pads.size(), "; ".join(pad_notes)])
	ok("  negative: on the bake's ground most pads are not level", tilted_raw * 2 > pads.size(), "%d of %d" % [tilted_raw, pads.size()])
	# the tea
	var nh := 0
	for r_v: Variant in (T.laid.get("hedges", []) as Array):
		nh += (r_v as Array).size()
	var tea: Node = root.find_child("Tea", true, false)
	var drawn := 0
	if tea != null:
		for c in tea.get_children():
			drawn += (c as MultiMeshInstance3D).multimesh.instance_count
	ok("every hedge the bake traced is drawn", tea != null and drawn == nh and nh > 10000, "%d of %d in %d cells" % [drawn, nh, int(S.get("tea_cells", 0))])
	ok("  negative: the hedges counted are the bake's (not a fixed number)", nh == int((T.laid.get("counts", {}) as Dictionary).get("hedges", -1)), "%d" % nh)
	# walkers: along the way to the Green Gate, and into the solid buildings of the head house, the court and the works
	await physics_frame
	await physics_frame
	var cases: Array = []
	for w_v: Variant in (T.laid["ways"] as Array):
		var w: Dictionary = w_v
		if str(w["cls"]) != "way":
			continue
		var P: Array = w["pts"]
		var a := Vector2(float(P[0][0]), float(P[0][1]))
		var b := Vector2(float(P[-1][0]), float(P[-1][1]))
		var d := (b - a).normalized()
		for k in range(6):
			cases.append([a + d * (40.0 + 50.0 * k) + d.orthogonal() * (k % 3 - 1) * 1.2, d, "way"])
	var nb := 0
	for L_v: Variant in T._plan_lots():
		if nb >= 8:
			break
		var L: Dictionary = L_v
		var c := Vector2(float(L["x"]), float(L["z"]))
		if c.x < GX0 + 40.0 or c.x > GX1 - 40.0 or absf(c.y) > GZ1 - 40.0:
			continue
		# a hollow building too (2026-12-16: the works are hollow, kits/interiors/sets/viridian.js): the walker comes at its back
		# wall, which has no door. Not the open pieces: a walker walks in through the physic garden's gate, under the shade
		# house's laths, the log yard's roof and the tasting pavilion
		if str(L["key"]).begins_with("qb_chorten") or float(L["w"]) < 6.0:
			continue
		if str(L["key"]) in ["qb_vt_physic", "qb_vt_shade", "qb_vt_log_yard", "qb_vt_tasting", "qb_vt_terrace_plot"]:
			continue
		var ry := float(L["ry"])
		var fwd := Vector2(sin(ry), cos(ry))
		var kd: Dictionary = T._kit_dims(str(L["kit"]), str(L["key"]))
		var dd := float(kd.get("d", L["d"]))
		cases.append([c - fwd * (dd * 0.5 + 1.5), fwd, "wall", c, dd * 0.46, str(L["key"])])   # 1.5 m out: a back wall set 3 m into its lot (the court house) is in reach of the 6.4 m run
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
		if c[2] == "way":
			on[1] += 1
			if absf(w.global_position.y - gy) < 0.6 and p.distance_to(c[0]) > 4.0:
				on[0] += 1
			elif notes.size() < 4:
				notes.append("way walker at %.1f over the ground, %.1f m on" % [w.global_position.y - gy, p.distance_to(c[0])])
		else:
			stopped[1] += 1
			# stopped: blocked short of its free run (6.4 m in 4 s) and still outside the building's core; a wall set in behind
			# a porch or an open front stops it later than the lot's edge, so the lot's depth is no measure of where
			if p.distance_to(c[0]) < 5.9 and p.distance_to(c[3]) > float(c[4]) * 0.5:
				stopped[0] += 1
			elif notes.size() < 6:
				notes.append("%s: ran %.1f m, %.1f m from its centre" % [c[5], p.distance_to(c[0]), p.distance_to(c[3])])
	ok("walkers on the way to the Green Gate stand on the ground and walk on (4 s at 1.6 m/s)", on[1] >= 6 and on[0] == on[1], "%d of %d; %s" % [on[0], on[1], "; ".join(notes)])
	ok("  negative: walked into a building, a walker stops at its wall", stopped[1] >= 5 and stopped[0] == stopped[1], "%d of %d; %s" % [stopped[0], stopped[1], "; ".join(notes)])
	print("xa_viridian_estate_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
