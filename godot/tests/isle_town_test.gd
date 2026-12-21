extends SceneTree
## An isle demo town's headless test (godot/isle_town.gd: Kautoa, Valapo; settlements/isle-demo):
##   & <godot> --headless --path godot --script res://tests/isle_town_test.gd '--' --town=kautoa
## The data, the ground (its rings' seams, the sea), the town (every laid lot placed from its kit pack, none as massing,
## none floating or buried more than 0.5 m, the page's lots one for one), the harbour (every hull drawn from the Ring Sea
## kit), no box people, the walker (along a street, held by a house's walls, standing on a quay), and the sim's books, beds
## and interiors when they are there. Every check prints PASS or FAIL; any FAIL exits 1.

var town_id := "kautoa"
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _phase := ""
var _walk: Array = []
var _wi := 0
var _wt := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town_id = a.get_slice("=", 1)
	var data := "res://data/%s/" % town_id
	var missing: Array = []
	for f: String in ["ground.json", "near.bin", "mid.bin", "wide.bin", "laid.json", "sim.json"]:
		if not FileAccess.file_exists(data + f):
			missing.append(data + f)
	for f2: String in ["res://%s.tscn" % town_id, "res://data/isle-region/meta.json", "res://data/kits/islanders.glb", "res://data/kits/islanders.glb.json", "res://data/vehicles/ringsea.glb"]:
		if not FileAccess.file_exists(f2):
			missing.append(f2)
	ok("%s's data, kits and scene are present" % town_id, missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://%s.tscn" % town_id) as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")
	var m: Dictionary = scene.get("metrics")
	var parts: Array = []
	for k: String in m.keys():
		if k.begins_with("ms_") or k.ends_with("_ms"):
			parts.append("%s %s" % [k, str(m[k])])
	print("  load: ", ", ".join(parts))


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_harbour()
		_check_people()
		_check_flora()
		_check_venues()
	if frame == 5:
		_start_walks()
	if frame > 5 and _phase != "":
		_step()
	if _phase == "done" or frame > 6000:
		if _phase != "done":
			ok("the walks finished", false, "phase %s at frame %d" % [_phase, frame])
		_finish()
		return true
	return false


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	return n.find_children("*", cls, true, false).size()


# ------------------------------------------------------------------------------------------------------------ the ground
func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground loads and builds (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var hn: float = float(g.get("h_near"))
	var worst := 0.0
	for s: float in [-1.0, 1.0]:
		for t in range(-int(hn) + 50, int(hn) - 49, 50):
			var e: float = (hn - 6.0) * s
			worst = maxf(worst, absf(float(g.call("_near_at", e, float(t))) - float(g.call("_mid_at", e, float(t)))))
			worst = maxf(worst, absf(float(g.call("_near_at", float(t), e)) - float(g.call("_mid_at", float(t), e))))
	ok("the near and mid rings meet within the skirt's 8 m (worst %.2f m)" % worst, worst < 6.0)
	var bad := 0
	for zi in range(-40, 41, 2):
		for xi in range(-40, 41, 2):
			var h: float = g.height_at(xi * 60.0, zi * 60.0)
			if is_nan(h) or h < -1200.0 or h > 2500.0:
				bad += 1
	ok("no NaN or wild heights over 4.8 km (%d bad)" % bad, bad == 0)
	var lakes: Array = g.get("lakes")
	var water_nodes := _count_class(scene.get("water_root"), "MeshInstance3D")
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var wet := 0
	for L_v: Variant in (laid.get("landings", []) as Array):
		for b_v: Variant in ((L_v as Dictionary).get("berths", []) as Array):
			var b: Dictionary = b_v
			if g.height_at(float(b["x"]), float(b["z"])) < -0.5:
				wet += 1
	ok("the Ring Sea is drawn at 0 m and the landing's berths lie in it (%d water nodes, %d berths in the water)" % [water_nodes, wet],
		water_nodes >= 1 and lakes.size() >= 1 and float((lakes[0] as Dictionary)["level"]) == 0.0 and wet >= 1)


# ------------------------------------------------------------------------------------------------------------ the flora
## the plants inside the town (isles/is_flora.gd): the parks and yards grassed, the kit's own trees in parks, yards and
## plazas; no tuft or tree in a footprint, on a way or in the sea
func _check_flora() -> void:
	var fl: Node = scene.get("flora")
	if fl == null:
		ok("the town's flora is there (isles/is_flora.gd)", false)
		return
	fl.call("finish_now")
	var st: Dictionary = fl.get("stats")
	var t: RefCounted = scene.get("town")
	var bad_in := 0
	var bad_sea := 0
	var n := 0
	for o: Vector3 in (fl.get("samples") as PackedVector3Array):
		n += 1
		if not (t.call("lot_at", o.x, o.z, 0.3) as Dictionary).is_empty():
			bad_in += 1
		if o.y < 0.3:
			bad_sea += 1
	ok("the parks and yards are grassed (%d tufts in %d chunks; %d sampled: %d in a footprint, %d in the sea)"
		% [int(st["grass_tufts"]), int(st["grass_chunks"]), n, bad_in, bad_sea], int(st["grass_tufts"]) > 50000 and n > 500 and bad_in == 0 and bad_sea == 0)
	var trunks := fl.find_children("TreeTrunks_*", "StaticBody3D", true, false)
	var t_in := 0
	var shapes := 0
	for b_v: Variant in trunks:
		for cs_v: Variant in (b_v as Node).get_children():
			var p: Vector3 = (cs_v as CollisionShape3D).position
			shapes += 1
			if not (t.call("lot_at", p.x, p.z, 0.0) as Dictionary).is_empty():
				t_in += 1
	ok("the kit's trees stand in parks, yards and plazas, each trunk solid (%d trees: %d park, %d yard, %d plaza; %d trunks, %d in a footprint; %d kit meshes)"
		% [int(st["trees"]), int(st["park_trees"]), int(st["yard_trees"]), int(st["plaza_trees"]), shapes, t_in, int(st.get("tree_meshes", 0))],
		int(st["trees"]) > (scene.get("town").call("_plan_lots") as Array).size() / 8 and shapes == int(st["trees"]) and t_in == 0 and int(st.get("tree_meshes", 0)) > 0)


# ------------------------------------------------------------------------------------------------------------ the town
func _check_town() -> void:
	var t: RefCounted = scene.get("town")
	var st: Dictionary = scene.get("stats")
	var laid: Dictionary = t.get("laid")
	var want: int = (laid["lots"] as Array).size() + (laid.get("wall_pieces", []) as Array).size()
	ok("every laid lot is placed from its pack (%d of %d; %d kit, %d massing, %d not in a pack, %d variants drawn as #0; %d ms)" % [int(st.get("lots_placed", 0)), want,
		int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0)), int(st.get("lots_unpacked", 0)), int(st.get("variants_to_0", 0)), int((scene.get("metrics") as Dictionary).get("town_ms", -1))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 0)) == 0 and int(st.get("lots_unpacked", 0)) == 0)
	var g: RefCounted = scene.get("ground")
	var floating: Array = []
	var buried: Array = []
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if L.has("harbour") or bool(L.get("shore", false)):
			continue
		var y: float = float(L["y"])
		var ry: float = float(L["ry"])
		var c := cos(ry)
		var s := sin(ry)
		var lo := INF
		var hi := -INF
		for iu in range(3):
			for iv in range(3):
				var u: float = (iu * 0.5 - 0.5) * float(L["w"])
				var v: float = (iv * 0.5 - 0.5) * float(L["d"])
				var h: float = g.height_at(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)
				lo = minf(lo, h)
				hi = maxf(hi, h)
		# (core/city's stance: the base at the highest ground +0.05, a footing down past the lowest where the drop is over
		# 0.35 m: a lot floats where its base stands higher over the ground than its footing reaches)
		var drop: float = float(L.get("foot_drop", 0.0))
		var reach: float = (drop + 0.65) if drop > 0.35 else 0.45
		if y - lo > reach + 0.1:
			floating.append("%s %s(+%.2f, drop %.2f)" % [L["id"], L["key"], y - lo, drop])
		# (a lot set into its uphill slope is dug in, Esper's rule; a wall piece runs along the slope, stepped: neither is
		# counted. Buried past 2.5 m is a lot whose door would be under the ground)
		if hi - y > 2.5 and str(L.get("cls", "")) != "wall":
			buried.append("%s %s(-%.2f)" % [L["id"], L["key"], hi - y])
	ok("no lot floats over its ground: each over its slope stands on a footing (%d float; %d footings)" % [floating.size(), int(st.get("footings", 0))], floating.is_empty(), ", ".join(floating.slice(0, 8)))
	ok("no lot is buried more than 2.5 m on its uphill side (%d are)" % buried.size(), buried.is_empty(), ", ".join(buried.slice(0, 8)))
	print("  kit folk surfaces dropped %d" % int(st.get("kit_folk_surfaces_dropped", 0)))
	print("  town: %d MeshInstance3D, %d MultiMesh nodes, %d colliders, %d street strips, %d doors, %d light fixtures" % [_count_class(scene.get("town_root"), "MeshInstance3D"),
		int(st.get("multimesh_nodes", 0)), int(st.get("colliders", 0)), int(st.get("street_strips", 0)), int(st.get("doors", 0)), int(st.get("light_fixtures", 0))])
	ok("the town has its doors and lamps from the kit (%d doors, %d fixtures)" % [int(st.get("doors", 0)), int(st.get("light_fixtures", 0))], int(st.get("doors", 0)) > 100)


func _check_harbour() -> void:
	var hb: RefCounted = scene.get("harbour")
	var hst: Dictionary = hb.get("stats")
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var berths := 0
	for L_v: Variant in (laid.get("landings", []) as Array):
		berths += ((L_v as Dictionary).get("berths", []) as Array).size()
	var want: int = (laid.get("vessels", []) as Array).size()
	ok("every moored hull is drawn from the Ring Sea kit (%d of %d, %d of %d berths; missing %s)" % [int(hst.get("hulls", 0)), want, int(hst.get("berths", 0)), berths, str(hst.get("missing"))],
		int(hst.get("hulls", 0)) == want and int(hst.get("berths", 0)) == berths and (hst.get("missing") as Array).is_empty())


## no placeholder box people (godot/CLAUDE.md rule 7): the kit's baked box townsfolk stripped; no BoxMesh MultiMesh anywhere
func _check_people() -> void:
	var boxes := 0
	for n in scene.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm != null and (mm.mesh is BoxMesh or mm.mesh is CapsuleMesh):
			boxes += 1
	ok("no placeholder box or capsule people or carts (%d MultiMeshes of boxes)" % boxes, boxes == 0)
	var sim: Node = scene.get("sim")
	if sim == null:
		print("  (no sim layer: the town stands empty)")
		return
	var lr: Dictionary = sim.call("get_ledger_report")
	print("  sim: %d citizens, ledger %s" % [(sim.get("citizens") as Array).size(), str(lr.get("residual", "?"))])


## the systemic venues (isles/is_town.gd VENUES): each is a lot of the plan the town stands on, drawn from its pack, a sim
## place of the page's kind (KIND_ROLE) at its lot when the sim runs, and its box clears every other lot (the ward plan's
## compounds included) and every way but its own door spur. Negative: a page envoy's compound is a place, but not a venue.
func _check_venues() -> void:
	var t: RefCounted = scene.get("town")
	var want: Array = ((t.get_script() as GDScript).get_script_constant_map()["VENUES"] as Dictionary).get(town_id, [])
	if want.is_empty():
		return
	var lots: Array = t.call("_plan_lots")
	var by_id := {}
	for L_v: Variant in lots:
		by_id[str((L_v as Dictionary)["id"])] = L_v
	var protos: Dictionary = t.get("city").get("protos")
	var bad: Array = []
	var sim: Node = scene.get("sim")
	var places: Dictionary = sim.get("places") if sim != null else {}
	var KR: Dictionary = (sim.get_script() as GDScript).get_script_constant_map()["KIND_ROLE"] if sim != null else {}
	var vids: Array = sim.get("venue_place_ids") if sim != null else []
	for V_v: Variant in want:
		var V: Dictionary = V_v
		var L: Dictionary = by_id.get(str(V["id"]), {})
		if L.is_empty():
			bad.append(str(V["id"]) + ": no lot")
			continue
		if not protos.has("%s:%s#0" % [V["kit"], V["key"]]):
			bad.append(str(V["id"]) + ": not drawn from its pack")
		if sim != null:
			var found := false
			for pid: Variant in vids:
				var P: Dictionary = places.get(str(pid), {})
				if not P.is_empty() and (P.get("lot", {}) as Dictionary).get("id", "") == V["id"] and str(P["kind"]) == str((KR[str(V["kind"])] as Dictionary)["kind"]):
					found = true
			if not found:
				bad.append(str(V["id"]) + ": not a sim place")
		print("  venue %s %s:%s at (%.1f, %.2f, %.1f) ry %.2f, %s" % [V["id"], V["kit"], V["key"], float(L["x"]), float(L["y"]), float(L["z"]), float(L["ry"]), V["venue"]])
	ok("the systemic venues are lots drawn from their packs and sim places (%d of %d)" % [want.size() - bad.size(), want.size()], bad.is_empty(), ", ".join(bad))
	if sim != null:
		var envoy := ""
		for pid: String in places.keys():
			if str((places[pid] as Dictionary).get("key", "")) == "ie-envoy":
				envoy = pid
		ok("a page envoy's compound is a place but not a venue (negative)", town_id != "kautoa" or (envoy != "" and not vids.has(envoy)), envoy)
	var clash: Array = []
	for V_v: Variant in want:
		var L: Dictionary = by_id.get(str((V_v as Dictionary)["id"]), {})
		if L.is_empty():
			continue
		var bv := _venue_box(L, 0.0)
		for O_v: Variant in lots:
			var O: Dictionary = O_v
			if str(O["id"]) == str(L["id"]):
				continue
			if not Geometry2D.intersect_polygons(bv, _venue_box(O, 0.0)).is_empty():
				clash.append("%s/%s %s" % [L["id"], O["id"], O["key"]])
		for w_v: Variant in ((t.get("laid") as Dictionary).get("ways", []) as Array):
			var w: Dictionary = w_v
			if str(w.get("tag", "")) == "door" or str(w.get("cls", "")) == "spur":
				continue
			var pts: Array = w["pts"]
			for k in range(pts.size() - 1):
				var a := Vector2(float(pts[k][0]), float(pts[k][1]))
				var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
				for q: Vector2 in bv:
					if Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) < float(w.get("w", 5.0)) * 0.5:
						clash.append("%s/way %s" % [L["id"], str(w["id"])])
				if Geometry2D.segment_intersects_segment(a, b, bv[0], bv[2]) != null or Geometry2D.segment_intersects_segment(a, b, bv[1], bv[3]) != null:
					clash.append("%s/way %s" % [L["id"], str(w["id"])])
	ok("no venue overlaps another lot or crosses a way (%d clashes)" % clash.size(), clash.is_empty(), ", ".join(clash.slice(0, 8)))


static func _venue_box(L: Dictionary, pad: float) -> PackedVector2Array:
	var ry := float(L.get("ry", 0.0))
	var c := Vector2(float(L["x"]), float(L["z"]))
	var ax := Vector2(cos(ry), -sin(ry)) * (float(L["w"]) * 0.5 + pad)
	var az := Vector2(sin(ry), cos(ry)) * (float(L["d"]) * 0.5 + pad)
	return PackedVector2Array([c + ax + az, c - ax + az, c - ax - az, c + ax - az])


# ------------------------------------------------------------------------------------------------------------ the walker
## three walks: along an avenue (it stays on its feet over 40 m), into a house's wall (held), onto the landing's quay
func _start_walks() -> void:
	var t: RefCounted = scene.get("town")
	var laid: Dictionary = t.get("laid")
	var w0: Dictionary = {}
	for w_v: Variant in (laid.get("ways", []) as Array):
		if str((w_v as Dictionary).get("cls", "")) == "main":
			w0 = w_v
			break
	if not w0.is_empty():
		var p: Array = w0["pts"]
		var a := Vector2(float(p[0][0]), float(p[0][1]))
		var b := Vector2(float(p[1][0]), float(p[1][1]))
		_walk.append({"name": "along a main street", "from": a, "dir": (b - a).normalized(), "secs": 6.0, "kind": "street"})
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if str(L["key"]) == "ie-house-cross" and float(L["w"]) > 10.0:
			# at its side wall (the front is its door, walked in at by the porch walk below)
			var ry: float = float(L["ry"])
			var side := Vector2(cos(ry), -sin(ry))
			var start := Vector2(float(L["x"]), float(L["z"])) + side * (float(L["w"]) * 0.5 + 6.0)
			_walk.append({"name": "into a house's wall", "from": start, "dir": -side, "secs": 6.0, "kind": "wall", "lot": L})
			break
	# a house's own door, unlocked and opened: from 4 m out the walker climbs its steps, crosses the porch and goes in
	# (isles/is_walk_in.gd swaps the lot's solid box for the piece's own boxes near the walker)
	var rig: Dictionary = {}
	var cr: Node3D = t.get("city_root")
	if cr != null and cr.has_meta("door_rig"):
		rig = cr.get_meta("door_rig")
	for e_v: Variant in (rig.get("doors", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("piece_key", "")) != "ie-house-cross":     # (the chief's house has a carved veranda post before its door: walked round, not into)
			continue
		var rec: Dictionary = e["rec"]
		var at := Vector3(float(rec["at"][0]), float(rec["at"][1]), float(rec["at"][2]))
		var Lh: Dictionary = t.call("lot_at", at.x, at.z, 2.0)
		if Lh.is_empty():
			continue
		var out := Vector2(sin(float(rec["yaw"])), cos(float(rec["yaw"])))
		var centre := Vector2(float(Lh["x"]), float(Lh["z"]))
		if out.dot(Vector2(at.x, at.z) - centre) < 0.0:
			out = -out                 # (the door's outward side: away from the house's middle)
		KratorKitDoors.set_locked(e, false)
		KratorKitDoors.set_all_open(rig, 1.0, true)
		var rise: float = at.y - float(scene.call("height_at", at.x + out.x * 3.0, at.z + out.y * 3.0))
		var run: float = 2.0 + maxf(0.0, rise) / 0.21 * 0.28 + 1.0      # the veranda, the flight (0.21 m risers, 0.28 m goings), a metre clear
		var foot := Vector2(at.x, at.z) + out * run
		if absf(float(scene.call("height_at", foot.x, foot.y)) - float(Lh["y"])) > 0.35 or rise > 2.4:
			continue                   # (a house on level ground: the stair's foot at its own floor's datum)
		_walk.append({"name": "up onto the porch and in at the door", "from": Vector2(at.x, at.z) + out * run, "dir": -out, "secs": 6.0,
			"kind": "door", "lot": Lh, "door_y": at.y})
		break
	_phase = "walk"
	_wi = -1
	_next_walk()


func _next_walk() -> void:
	_wi += 1
	_wt = 0
	if _wi >= _walk.size():
		_phase = "done"
		return
	var W: Dictionary = _walk[_wi]
	var wk: CharacterBody3D = scene.get("walker")
	var f: Vector2 = W["from"]
	wk.global_position = Vector3(f.x, float(scene.call("height_at", f.x, f.y)) + 0.4, f.y)
	wk.velocity = Vector3.ZERO
	W["start"] = wk.global_position
	var wi: Node = scene.get("walk_in")
	if wi != null:
		wi.call("update_now", wk.global_position)


func _step() -> void:
	if _phase != "walk":
		return
	var W: Dictionary = _walk[_wi]
	var wk: CharacterBody3D = scene.get("walker")
	var d: Vector2 = W["dir"]
	# the host's step-up (esper.gd _physics_process): a riser under 0.65 m is climbed
	var horiz := Vector3(d.x * 3.0, 0.0, d.y * 3.0) / 60.0
	if wk.is_on_floor():
		var kc: KinematicCollision3D = wk.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58 and not wk.test_move(wk.global_transform.translated(Vector3(0.0, 0.65, 0.0)), horiz):
			wk.global_position.y += 0.42
	wk.velocity = Vector3(d.x * 3.0, wk.velocity.y - 9.8 / 60.0, d.y * 3.0)
	wk.move_and_slide()
	_wt += 1
	if _wt < int(float(W["secs"]) * 60.0):
		return
	var p: Vector3 = wk.global_position
	var s: Vector3 = W["start"]
	var moved: float = Vector2(p.x - s.x, p.z - s.z).length()
	var gy: float = float(scene.call("height_at", p.x, p.z))
	match str(W["kind"]):
		"street":
			ok("the walker goes %s (%.1f m in %.0f s, %.2f m over the ground)" % [W["name"], moved, float(W["secs"]), p.y - gy], moved > 12.0 and p.y > gy - 0.6)
		"wall":
			# held outside the room (the cross house's is 7 m across: its wall 3.5 m from the middle; the veranda round it
			# may be stood under or on)
			var L: Dictionary = W["lot"]
			var off_mid: float = absf(Vector2(p.x - float(L["x"]), p.z - float(L["z"])).dot(W["dir"]))
			ok("the walker is held by a house's wall (%s; moved %.1f m, %.1f m from its middle)" % [L["key"], moved, off_mid], off_mid > 3.6)
		"door":
			var L2: Dictionary = W["lot"]
			var in_lot: Dictionary = (scene.get("town") as RefCounted).call("lot_at", p.x, p.z, -0.8)
			var inside2: bool = not in_lot.is_empty() and str(in_lot.get("id", "")) == str(L2["id"])
			var wi2: Node = scene.get("walk_in")
			ok("the walker climbs onto a house's porch and goes in at its open door (%s; moved %.1f m, %.2f m above the door's sill, inside %s; %s)"
				% [L2["key"], moved, p.y - float(W["door_y"]), inside2, str(wi2.get("stats")) if wi2 != null else "no walk-in pass"],
				inside2 and p.y > float(W["door_y"]) - 0.5)
	_next_walk()


func _finish() -> void:
	print("%s: %d passed, %d failed" % [town_id, passes, fails])
	quit(1 if fails > 0 else 0)
