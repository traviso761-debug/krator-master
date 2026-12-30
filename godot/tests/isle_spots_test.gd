extends SceneTree
## Where Kautoa's and Valapo's people stand on squares and greens (isles/is_sim_layer.gd, each square place's "spots"), headless:
##   <godot> --headless --path godot --script res://tests/isle_spots_test.gd
## Patterned after skywatch_spots_test.gd: nobody on a square, green, plaza or park is to stand inside a building lot,
## a monument or its stepped/battered base, a solid physics obstacle, or the sea (height < SEA_CLEAR).
## Includes negative checks proving points inside a monument, a house lot, and the sea are caught.

const SEA_CLEAR := 0.7
const PAD_LOT := 0.25

var fails := 0
var passes := 0
var body := PhysicsShapeQueryParameters3D.new()


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var cap := CapsuleShape3D.new()
	cap.radius = 0.2
	cap.height = 1.1
	body.shape = cap
	_run.call_deferred()


func _run() -> void:
	for town_id: String in ["kautoa", "valapo"]:
		await _check_town(town_id)
	print("isle_spots_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _check_town(town_id: String) -> void:
	var sc: Node3D = (load("res://%s.tscn" % town_id) as PackedScene).instantiate() as Node3D
	root.add_child(sc)
	var flora_n: Node = sc.get("flora")
	if flora_n != null and not bool(flora_n.get("done")):
		flora_n.call("finish_now")
	for _k in range(3):
		await process_frame
		await physics_frame
	sc.set_process(false)
	sc.set_physics_process(false)
	var sim: Node = sc.get("sim")
	var town: RefCounted = sc.get("town")
	var ground: RefCounted = sc.get("ground")
	var walk_in: Node = sc.get("walk_in")
	var places: Dictionary = sim.get("places")
	var lots: Array = town.call("_plan_lots")

	# Build spatial hash of all lots (with monument/footing extents) for fast checks
	var lot_cells := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var rad := _lot_outer_r(L) + 1.0
		var x0 := int(floor((float(L["x"]) - rad) / 40.0))
		var x1 := int(floor((float(L["x"]) + rad) / 40.0))
		var z0 := int(floor((float(L["z"]) - rad) / 40.0))
		var z1 := int(floor((float(L["z"]) + rad) / 40.0))
		for cz in range(z0, z1 + 1):
			for cx in range(x0, x1 + 1):
				var ck := Vector2i(cx, cz)
				if not lot_cells.has(ck):
					lot_cells[ck] = []
				(lot_cells[ck] as Array).append(L)

	var n_sq := 0
	var n_spots := 0
	var bad_lot := 0
	var bad_sea := 0
	var bad_phys := 0
	var bad_samples: Array = []
	var few_spots: Array = []
	var neg_monument := Vector2(NAN, NAN)
	var neg_house := Vector2(NAN, NAN)
	var neg_sea := Vector2(NAN, NAN)

	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var key := str(L.get("key", ""))
		if key == "ip-monument" and is_nan(neg_monument.x):
			neg_monument = Vector2(float(L["x"]), float(L["z"]))
		elif key != "ie-square" and key != "iw-square" and key != "ip-monument" and float(L.get("w", 0.0)) >= 6.0 and is_nan(neg_house.x):
			neg_house = Vector2(float(L["x"]), float(L["z"]))

	for pid: String in places:
		var p: Dictionary = places[pid]
		if str(p.get("kind", "")) != "square":
			continue
		n_sq += 1
		var own_L: Dictionary = p.get("lot", {})
		var own_id := str(own_L.get("id", ""))
		var own_key := str(own_L.get("key", ""))
		# If this square is itself a paved landmark lot (ie-square / iw-square), swap in its real walk-in boxes
		if walk_in != null and (own_key == "ie-square" or own_key == "iw-square"):
			var oc := Vector3(float(own_L["x"]), float(own_L["y"]), float(own_L["z"]))
			walk_in.call("update_now", oc)
			await physics_frame
		var spots: Array = p.get("spots", [])
		if spots.size() < 20:
			few_spots.append("%s(%d)" % [pid, spots.size()])
		for si in range(spots.size()):
			n_spots += 1
			var sp: Vector2 = spots[si]
			var why := _spot_fault(sp, own_id, own_L, ground, lot_cells)
			if why != "":
				if why.begins_with("sea"):
					bad_sea += 1
				elif why.begins_with("phys"):
					bad_phys += 1
				else:
					bad_lot += 1
				if bad_samples.size() < 12:
					bad_samples.append("%s#%d %s: %s" % [pid, si, sp.snapped(Vector2.ONE * 0.1), why])

	# Find a sea sample point for the negative control
	for r_step in range(1, 80):
		for a_i in range(16):
			var a := TAU * float(a_i) / 16.0
			var c_arr: Array = town.get("laid").get("centre", [0.0, 0.0])
			var q := Vector2(float(c_arr[0]), float(c_arr[1])) + Vector2(cos(a), sin(a)) * float(r_step * 40.0)
			if float(ground.call("height_at", q.x, q.y)) < 0.0:
				neg_sea = q
				break
		if not is_nan(neg_sea.x):
			break

	var bad_total := bad_lot + bad_sea + bad_phys
	ok("%s: squares have standing spots to check (%d squares, %d spots)" % [town_id, n_sq, n_spots], n_sq > 0 and n_spots > 100 and few_spots.is_empty(),
		"few=%s" % str(few_spots.slice(0, 6)))
	ok("%s: no square spot stands in a lot, monument, base, solid or sea" % town_id, bad_total == 0,
		"%d of %d bad (%.1f%%: lot/monument=%d, sea=%d, phys=%d) %s" % [
			bad_total, n_spots, 100.0 * float(bad_total) / maxf(1.0, float(n_spots)),
			bad_lot, bad_sea, bad_phys, "; ".join(bad_samples.slice(0, 6))])
	if not is_nan(neg_monument.x):
		var nm_why := _spot_fault(neg_monument, "", {}, ground, lot_cells)
		ok("%s NEG: point inside a monument is caught" % town_id, nm_why != "", nm_why)
	if not is_nan(neg_house.x):
		var nh_why := _spot_fault(neg_house, "", {}, ground, lot_cells)
		ok("%s NEG: point inside a house lot is caught" % town_id, nh_why != "", nh_why)
	if not is_nan(neg_sea.x):
		var ns_why := _spot_fault(neg_sea, "", {}, ground, lot_cells)
		ok("%s NEG: point in the sea is caught" % town_id, ns_why != "", ns_why)

	sc.queue_free()
	await process_frame
	await process_frame


static func _lot_outer_r(L: Dictionary) -> float:
	var w := float(L.get("w", 8.0))
	var d := float(L.get("d", 8.0))
	var drop := float(L.get("foot_drop", 0.0))
	var bat := minf(1.6, (drop + 0.6) * 0.45) if drop > 0.35 else 0.0
	return Vector2(maxf(w * 0.5, w * 0.46 + bat), maxf(d * 0.5, d * 0.46 + bat)).length()


func _spot_fault(sp: Vector2, own_id: String, own_L: Dictionary, ground: RefCounted, lot_cells: Dictionary) -> String:
	var y: float = float(ground.call("height_at", sp.x, sp.y))
	if y < SEA_CLEAR:
		return "sea (y=%.2f)" % y
	# Check own paved square's internal central monument/base
	if not own_L.is_empty():
		var own_key := str(own_L.get("key", ""))
		var ry: float = float(own_L.get("ry", 0.0))
		var dx := sp.x - float(own_L["x"])
		var dz := sp.y - float(own_L["z"])
		var u := dx * cos(ry) - dz * sin(ry)
		var v := dx * sin(ry) + dz * cos(ry)
		if own_key == "ie-square":
			if absf(u) <= 6.2 and absf(v) <= 6.2:
				return "monument base in ie-square (u=%.1f,v=%.1f)" % [u, v]
			if absf(u) > 21.8 or absf(v) > 17.8:
				return "gallery/wall of ie-square (u=%.1f,v=%.1f)" % [u, v]
		elif own_key == "iw-square":
			if v < -8.6 or absf(u) > 13.0 or v > 14.0:
				return "platform/wall of iw-square (u=%.1f,v=%.1f)" % [u, v]
			if Vector2(u, v - 3.0).length() < 1.8:
				return "feast fire in iw-square (u=%.1f,v=%.1f)" % [u, v]
	# Check all lots, monuments and battered footings in neighboring spatial cell
	var ck := Vector2i(int(floor(sp.x / 40.0)), int(floor(sp.y / 40.0)))
	for L_v: Variant in (lot_cells.get(ck, []) as Array):
		var L: Dictionary = L_v
		if own_id != "" and str(L["id"]) == own_id:
			continue
		var dx := sp.x - float(L["x"])
		var dz := sp.y - float(L["z"])
		var ry: float = float(L.get("ry", 0.0))
		var u := dx * cos(ry) - dz * sin(ry)
		var v := dx * sin(ry) + dz * cos(ry)
		var w := float(L.get("w", 8.0))
		var d := float(L.get("d", 8.0))
		var drop := float(L.get("foot_drop", 0.0))
		var bat := minf(1.6, (drop + 0.6) * 0.45) if drop > 0.35 else 0.0
		var hw := maxf(w * 0.5 + PAD_LOT, w * 0.46 + bat + PAD_LOT)
		var hd := maxf(d * 0.5 + PAD_LOT, d * 0.46 + bat + PAD_LOT)
		if absf(u) <= hw and absf(v) <= hd:
			return "lot %s (%s)" % [str(L["id"]), str(L.get("key", ""))]
	# Physics capsule check (0.45 m to 1.55 m over floor), matching skywatch_spots_test.gd
	var floor_y := y
	if not own_L.is_empty() and str(own_L.get("key", "")) in ["ie-square", "iw-square"]:
		floor_y = float(own_L.get("y", y)) + 0.12
	body.transform = Transform3D(Basis.IDENTITY, Vector3(sp.x, floor_y + 1.0, sp.y))
	for h: Dictionary in root.get_world_3d().direct_space_state.intersect_shape(body, 6):
		var co := h["collider"] as CollisionObject3D
		if co == null or co.name == "TalkHitbox":
			continue
		var pn := str(co.get_parent().name) if co.get_parent() != null else ""
		if pn == "TerrainRoot" or co.name.begins_with("Ground"):
			continue
		return "phys %s/%s" % [pn, str(co.name)]
	return ""
