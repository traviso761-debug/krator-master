extends SceneTree
## GODOT-NATIVE AS-BUILT AUDIT FOR EREHWON CITY (`godot/tests/erehwon_asbuilt_probe.gd`)
## Audits 100% of Erehwon City's enterable Royal Xanadu buildings (`XaErehwonCityTown`, ~1,400 houses/shops/workshops/taverns,
## multi-storey mansions/tower-houses, and monumental `is_great` sacred/bath/civic/trade/military halls) plus
## `TwoHornsHQ` (8 zones) and `PleasureDomeOfTheBay` (5 zones), following `tools/asbuilt/README.md` & `xa_asbuilt_probe.gd`:
##   O  overlap:     no two rooms in a building overlap by > 0.30 m vertically and > 0.30 m2 in plan
##   H  height:      every room's drawn floor within 0.35 m of y0, drawn ceiling within 0.50 m of y1, and y1 <= exterior roof + 0.08 m
##   D  door:        every walk-in exterior & internal doorway raycasts clear across both interior and exterior shells,
##                   landing in the adjoining room (for internal doors) or outside (for street doors)
##   R  reach:       100% of rooms across all storeys & wings are reachable via BFS from open exterior doors + verified open stairwells
##   U  unclaimed:   at every storey (`y0 + 1.5 m`), lower-street level when eligible, and `3.4 m` steps above the top storey up to
##                   the exterior roof (`h_vis + 2.0 m`), zero unclaimed enclosed habitable floor/room volumes >= threshold
##   P  piece:       every floor furniture piece placed by `RxFurnish.plan_lot` lies inside its room over a drawn floor
##   F  unfurnished: zero rooms >= 6.0 m2 hold 0 furniture pieces
##   S  sparse:      zero large halls >= 60.0 m2 exceed 18.0 m2 of floor per furniture piece
##
## Run under GPU harness lane lock:
##   py -3 tools\harness.py lock --desc "gemini main: Erehwon as-built probe" --lane arc --stall 3 '--' godot\.godot\KratorHost.exe --headless --path godot --script res://tests/erehwon_asbuilt_probe.gd '--' --out=<artifact_dir>

const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const RxBuildings := preload("res://royal_xanadu/rx_buildings.gd")
const RxFurnish := preload("res://royal_xanadu/rx_furnish.gd")
const TwoHornsOpen := preload("res://two_horns/th_open_mount.gd")
const BayDomeOpen := preload("res://bay_dome/bd_open_mount.gd")

const BATCH_SIZE := 120
const SPACING := 320.0

var space: PhysicsDirectSpaceState3D
var counts := {"O": 0, "H": 0, "D": 0, "R": 0, "U": 0, "P": 0, "F": 0, "S": 0}
var findings: Array = []
var total_buildings := 0
var total_great := 0
var total_multistorey := 0
var total_multiwing := 0
var total_rooms := 0
var total_pieces := 0
var max_storeys_seen := 0
var landmark_summaries: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _arg(name: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + name + "="):
			return a.substr(name.length() + 3)
	return d


func _add(unit_id: String, code: String, room_id: String, what: String, p: Vector3) -> void:
	counts[code] = int(counts.get(code, 0)) + 1
	if findings.size() < 250:
		findings.append({
			"unit": unit_id,
			"code": code,
			"room": room_id,
			"what": what,
			"at": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)],
		})


func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.hit_back_faces = true
	q.hit_from_inside = true
	return space.intersect_ray(q)


func _crossings(p: Vector3, s: float) -> int:
	var n := 0
	var a := p
	for _i in 64:
		var h := _ray(a, p + Vector3(0.0, 140.0 * s, 0.0))
		if h.is_empty():
			break
		n += 1
		a = (h["position"] as Vector3) + Vector3(0.0, 0.004 * s, 0.0)
	return n


func _in_solid(p: Vector3) -> bool:
	return (_crossings(p, 1.0) % 2 == 1) and (_crossings(p, -1.0) % 2 == 1)


func _faces_of_node(n: Node, xf: Transform3D, out: PackedVector3Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var f := (n as MeshInstance3D).mesh.get_faces()
		for i in range(f.size()):
			out.append(t * f[i])
	for c: Node in n.get_children():
		_faces_of_node(c, t, out)


func _append_mesh_faces(mesh: Mesh, xf: Transform3D, out: PackedVector3Array) -> void:
	if mesh == null:
		return
	var f := mesh.get_faces()
	for i in range(f.size()):
		out.append(xf * f[i])


func _ext_mesh_key_and_xf(P: Dictionary, o_pos: Vector3) -> Array:
	var w := float(P["w"])
	var d := float(P["d"])
	var h_vis := float(P["h_vis"])
	var ry := float(P["ry"])
	var turn := Basis(Vector3.UP, ry)
	var at := Vector3(o_pos.x, float(P["at_y"]) - float(P["y"]), o_pos.z)
	if bool(P["is_great"]):
		var g_kind := str(P["kind"])
		var g_front := 1 if not bool(P["steep_terrace"]) else 0
		var g_nm := "rx_great_%s_%d_%d_%d_%d" % [g_kind, int(round(w)), int(round(d)), int(round(h_vis)), g_front]
		return [[g_nm, Transform3D(turn, at)]]
	var sz_i := int(P["size_idx"])
	var var_i := int(P["variant"])
	var deep := int(P["deep"])
	var front_open := not bool(P["steep_terrace"])
	var shop_mode := bool(P["commercial"]) and front_open
	var back_open := bool(P["steep_terrace"])
	var back_shop := bool(P["commercial"]) and back_open and not bool(P["has_lower_street_room"])
	var has_below := bool(P["has_lower_street_room"])
	var q_sz: Array = RxBuildings.SIZES[sz_i]
	var sc_y := h_vis / float(q_sz[2])
	var dh_q := clampi(roundi((3.20 / maxf(0.35, sc_y)) * 2.0), 5, 14)
	var m_nm := "rx_h_%d_%d_%d_%d_%d_%d_%d_%d" % [sz_i, var_i, deep, 1 if front_open else 0, 1 if shop_mode else 0, 2 if back_shop else (1 if back_open else 0), 1 if has_below else 0, dh_q]
	var sc_basis := Basis.from_scale(Vector3(w / float(q_sz[0]), sc_y, d / float(q_sz[1])))
	var res := [[m_nm, Transform3D(turn * sc_basis, at)]]
	if has_below:
		var down := float(P["y"]) - float(P["y_lower_world"])
		var b_kind := 1 if bool(P["commercial"]) else (0 if w >= 12.0 else 2)
		var b_rel_y := (float(P["y_lower_world"]) - 0.18) - float(P["y"])
		var b_pos := Vector3(o_pos.x, b_rel_y, o_pos.z) + turn * Vector3(0.0, 0.0, d * 0.5 + RxBuildings.LEAN * maxf(0.0, down))
		res.append(["rx_below_%d" % b_kind, Transform3D(turn * Basis(Vector3.RIGHT, -atan(RxBuildings.LEAN)), b_pos)])
	return res


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var out_dir := _arg("out", "")

	# 1. Load Erehwon City & build full Royal Xanadu exterior prototype dictionary
	var town := XaErehwonCityTown.new()
	if not town.load_data():
		push_error("erehwon_asbuilt_probe: failed to load Erehwon City data")
		quit(1)
		return
	var city_holder := Node3D.new()
	city_holder.name = "AsBuiltErehwonBuild"
	var sup_st := town.build_superficial(city_holder, Callable(), true, false)
	print("erehwon_asbuilt_probe: superficial built in %d ms -> houses=%d great=%d" % [
		int(sup_st.get("superficial_ms", 0)),
		int(sup_st.get("houses", 0)),
		int(sup_st.get("great_buildings", 0)),
	])
	city_holder.free()

	var only_id := _arg("only", "")
	var enterable: Array = []
	for p_v: Variant in town.rx_plans:
		var P: Dictionary = p_v
		if str(P.get("special", "")) == "" and not (P.get("rooms", []) as Array).is_empty():
			if only_id == "" or str(P.get("id", "")) == only_id:
				enterable.append(P)

	var ext_face_cache := {}
	for mk: String in RxBuildings._ext_meshes.keys():
		var m_ref: ArrayMesh = RxBuildings._ext_meshes[mk]
		if m_ref != null:
			ext_face_cache[mk] = m_ref.get_faces()

	# 2. Audit 100% of enterable Royal Xanadu buildings in batches of 120 isolated physics spaces
	var n_batches := int(ceil(float(enterable.size()) / float(BATCH_SIZE)))
	for bi in range(n_batches):
		var i0 := bi * BATCH_SIZE
		var i1 := mini(enterable.size(), i0 + BATCH_SIZE)
		var batch_plans_probe: Array = []
		var batch_orig_plans: Array = []
		var cell_map := {}
		var pos_map := {}
		for idx in range(i0, i1):
			var P_orig: Dictionary = enterable[idx]
			var li := idx - i0
			var ox := float(li % 12) * SPACING + 32.0
			var oz := float(li / 12) * SPACING + 32.0
			var P_copy := P_orig.duplicate()
			P_copy["x"] = ox
			P_copy["y"] = 0.0
			P_copy["z"] = oz
			batch_plans_probe.append(P_copy)
			batch_orig_plans.append(P_orig)
			pos_map[li] = Vector3(ox, 0.0, oz)
			cell_map[li] = Vector2i(floori(ox / RxBuildings.INT_CELL), floori(oz / RxBuildings.INT_CELL))

		var shell_holder := Node3D.new()
		RxBuildings.build_interiors_and_colliders(shell_holder, batch_plans_probe)
		var shells_root := shell_holder.get_node_or_null("RxInteriorShells")

		var bodies: Array[StaticBody3D] = []
		var ext_only_roof_y := {}
		for local_i in range(batch_plans_probe.size()):
			var P_orig: Dictionary = batch_orig_plans[local_i]
			var o_pos: Vector3 = pos_map[local_i]
			var faces := PackedVector3Array()

			# Exterior prototype faces (with exact lot scale & rotation, centered around `o_pos` via `sb.position`)
			var max_ext_y := -INF
			for pair: Array in _ext_mesh_key_and_xf(P_orig, Vector3.ZERO):
				var f_arr: PackedVector3Array = ext_face_cache.get(str(pair[0]), PackedVector3Array())
				var m_xf: Transform3D = pair[1]
				for vi in range(f_arr.size()):
					var wp := m_xf * f_arr[vi]
					faces.append(wp)
					if wp.y > max_ext_y:
						max_ext_y = wp.y
			ext_only_roof_y[local_i] = max_ext_y

			# Interior 1K PBR envelope faces (`Int_*` + `Ceil_*`) shifted to local `o_pos`-relative coords for crisp BVH precision
			var ck: Vector2i = cell_map[local_i]
			if shells_root != null:
				var cnode := shells_root.get_node_or_null("RxIntCell_%d_%d" % [ck.x, ck.y])
				if cnode != null:
					_faces_of_node(cnode, Transform3D(Basis.IDENTITY, -o_pos), faces)

			var sb := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var sh := ConcavePolygonShape3D.new()
			sh.backface_collision = true
			sh.set_faces(faces)
			cs.shape = sh
			sb.add_child(cs)
			sb.position = o_pos
			root.add_child(sb)
			bodies.append(sb)

		shell_holder.free()
		await physics_frame
		await physics_frame
		space = root.get_world_3d().direct_space_state

		for local_i in range(batch_orig_plans.size()):
			var P_orig: Dictionary = batch_orig_plans[local_i]
			var o_pos: Vector3 = pos_map[local_i]
			_probe_royal_xanadu_building(P_orig, o_pos, float(ext_only_roof_y[local_i]))

		for sb: StaticBody3D in bodies:
			sb.free()
		await physics_frame

	# 3. Audit Erehwon's Bespoke Multi-Zone Landmarks (`TwoHornsHQ` 8 zones & `PleasureDomeOfTheBay` 5 zones)
	await _audit_bespoke_landmarks()

	var elapsed_ms := Time.get_ticks_msec() - t0
	_write_and_print_report(out_dir, elapsed_ms)

	var total_faults := 0
	for k: String in counts.keys():
		total_faults += int(counts[k])
	if total_faults > 0:
		push_error("erehwon_asbuilt_probe: FAILED with %d as-built faults: %s" % [total_faults, str(counts)])
		quit(1)
		return
	print("PASS: erehwon_asbuilt_probe 100%% clean across %d buildings (%d rooms, %d pieces) + TwoHornsHQ + BayDome in %d ms!" % [
		total_buildings, total_rooms, total_pieces, elapsed_ms
	])
	quit(0)


func _on_any_stair(R: Dictionary, lx: float, lz: float) -> bool:
	for k_st: String in ["stair", "stair_well"]:
		var sd: Dictionary = R.get(k_st, {})
		if not sd.is_empty():
			if lx >= float(sd["x0"]) - 0.22 and lx <= float(sd["x1"]) + 0.22 and lz >= float(sd["z0"]) - 0.22 and lz <= float(sd["z1"]) + 0.22:
				return true
	return false


func _in_pillar(R: Dictionary, lx: float, lz: float) -> bool:
	for pv: Variant in (R.get("pillars", []) as Array):
		var p: Vector2 = pv
		if absf(lx - p.x) < 0.42 and absf(lz - p.y) < 0.42:
			return true
	return false


func _room_contains_local(R: Dictionary, lx: float, lz: float, pad := 0.0) -> bool:
	var bx: Array = R["box"]
	return lx >= float(bx[0]) - pad and lx <= float(bx[3]) + pad and lz >= float(bx[2]) - pad and lz <= float(bx[5]) + pad


func _probe_royal_xanadu_building(P: Dictionary, o_pos: Vector3, max_ext_y: float) -> void:
	var uid := str(P["id"])
	var rooms: Array = P.get("rooms", [])
	var ry := float(P["ry"])
	var turn := Basis(Vector3.UP, ry)
	var is_great := bool(P["is_great"])
	var w := float(P["w"])
	var d := float(P["d"])
	var h_vis := float(P["h_vis"])

	total_buildings += 1
	if is_great:
		total_great += 1
	total_rooms += rooms.size()

	var storey_ys: Array[float] = []
	var has_wing := false
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var rid := str(R["id"])
		if rid.ends_with("_west") or rid.ends_with("_east") or rid.ends_with("_west_front"):
			has_wing = true
		var ry0 := float((R["box"] as Array)[1])
		var seen_y := false
		for sy: float in storey_ys:
			if absf(sy - ry0) < 0.45:
				seen_y = true
				break
		if not seen_y:
			storey_ys.append(ry0)
	if storey_ys.size() > 1:
		total_multistorey += 1
	if has_wing:
		total_multiwing += 1
	if storey_ys.size() > max_storeys_seen:
		max_storeys_seen = storey_ys.size()

	# --- O: Room Overlap Check ---
	for i in range(rooms.size()):
		var ba: Array = (rooms[i] as Dictionary)["box"]
		for j in range(i + 1, rooms.size()):
			var bb: Array = (rooms[j] as Dictionary)["box"]
			var oy := minf(float(ba[4]), float(bb[4])) - maxf(float(ba[1]), float(bb[1]))
			if oy > 0.30:
				var ox_ov := minf(float(ba[3]), float(bb[3])) - maxf(float(ba[0]), float(bb[0]))
				var oz_ov := minf(float(ba[5]), float(bb[5])) - maxf(float(ba[2]), float(bb[2]))
				if ox_ov > 0.0 and oz_ov > 0.0 and (ox_ov * oz_ov) > 0.30:
					_add(uid, "O", str((rooms[i] as Dictionary)["id"]), "overlaps %s by %.2f m2 x %.2f m" % [
						str((rooms[j] as Dictionary)["id"]), ox_ov * oz_ov, oy
					], Vector3(float(ba[0]), float(ba[1]), float(ba[2])))

	# --- H: Drawn Floor & Ceiling Height + Exterior Roof Containment ---
	var by_id := {}
	var top_room_y1 := 0.0
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var rid := str(R["id"])
		by_id[rid] = R
		var bx: Array = R["box"]
		var x0 := float(bx[0])
		var y0 := float(bx[1])
		var z0 := float(bx[2])
		var x1 := float(bx[3])
		var y1 := float(bx[4])
		var z1 := float(bx[5])
		top_room_y1 = maxf(top_room_y1, y1)
		if y1 > max_ext_y + 0.08:
			_add(uid, "H", rid, "room top %.2f pokes above exterior roof %.2f" % [y1, max_ext_y], Vector3(0.0, y1, 0.0))

		var cx := (x0 + x1) * 0.5
		var cz := (z0 + z1) * 0.5
		var rw := x1 - x0
		var rd := z1 - z0
		var sample_pts: Array[Vector2] = [
			Vector2(cx, cz),
			Vector2(cx - rw * 0.22, cz - rd * 0.22),
			Vector2(cx + rw * 0.22, cz - rd * 0.22),
			Vector2(cx - rw * 0.22, cz + rd * 0.22),
			Vector2(cx + rw * 0.22, cz + rd * 0.22),
		]
		var bad_f := 0
		var bad_c := 0
		var got_f_str := ""
		var got_c_str := ""
		for sp_raw: Vector2 in sample_pts:
			var sp := sp_raw
			if _on_any_stair(R, sp.x, sp.y):
				# Shift sample into the clear front-center landing of the room (`tools/asbuilt`: stair footprints left out of flat H band)
				sp = Vector2(cx, lerpf(cz, z1 - 0.45, 0.65))
				if _on_any_stair(R, sp.x, sp.y):
					continue
			if _in_pillar(R, sp.x, sp.y):
				continue
			var wp := o_pos + turn * Vector3(sp.x, y0 + 1.15, sp.y)
			var hd := _ray(wp, wp + Vector3(0.0, -2.5, 0.0))
			var fy := (hd["position"] as Vector3).y if not hd.is_empty() else NAN
			if is_nan(fy) or absf(fy - y0) > 0.35:
				bad_f += 1
				got_f_str += " (%.2f,%.2f)->%.2f" % [sp.x, sp.y, fy]
			var hu := _ray(wp, wp + Vector3(0.0, 40.0, 0.0))
			var cy := (hu["position"] as Vector3).y if not hu.is_empty() else INF
			if absf(cy - y1) > 0.50:
				bad_c += 1
				got_c_str += " (%.2f,%.2f)->%.2f" % [sp.x, sp.y, cy]
		if bad_f > 0:
			_add(uid, "H", rid, "floor missing or off y0=%.2f at %d/5 points:%s" % [y0, bad_f, got_f_str], Vector3(cx, y0, cz))
		if bad_c > 0:
			_add(uid, "H", rid, "ceiling missing or off y1=%.2f at %d/5 points:%s" % [y1, bad_c, got_c_str], Vector3(cx, y1, cz))

	# --- D: Doorways Open Across Both Interior & Exterior Shells ---
	var adj := {}
	var street_entries: Array[String] = []
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var rid := str(R["id"])
		var bx: Array = R["box"]
		var x0 := float(bx[0])
		var y0 := float(bx[1])
		var z0 := float(bx[2])
		var x1 := float(bx[3])
		var z1 := float(bx[5])
		for d_v: Variant in (R.get("doors", []) as Array):
			var dd: Dictionary = d_v
			if bool(dd.get("counter", false)):
				continue  # Left bazaar arch display counter with fruit/spice baskets (not a walk-in door)
			var wname := str(dd.get("wall", "front"))
			var du := float(dd.get("x", 0.0))
			var is_int := bool(dd.get("internal", false))
			var at_l := Vector2.ZERO
			var in_n := Vector2.ZERO
			if wname == "front":
				at_l = Vector2(du, z1)
				in_n = Vector2(0.0, -1.0)
			elif wname == "back":
				at_l = Vector2(du, z0)
				in_n = Vector2(0.0, 1.0)
			elif wname == "left":
				at_l = Vector2(x0, du)
				in_n = Vector2(1.0, 0.0)
			else:
				at_l = Vector2(x1, du)
				in_n = Vector2(-1.0, 0.0)

			var dy_probe := y0 + minf(1.10, float(dd.get("h", 2.2)) * 0.52)
			var out_reach := 0.55 if is_int else 1.25
			var a_w := o_pos + turn * Vector3(at_l.x + in_n.x * 0.55, dy_probe, at_l.y + in_n.y * 0.55)
			var b_w := o_pos + turn * Vector3(at_l.x - in_n.x * out_reach, dy_probe, at_l.y - in_n.y * out_reach)
			var hit := _ray(a_w, b_w)
			if not hit.is_empty():
				var hp_l := turn.inverse() * ((hit["position"] as Vector3) - o_pos)
				_add(uid, "D", rid, "%s door (%s u=%.2f) blocked at dist %.2f m" % [
					"internal" if is_int else "street", wname, du, (hit["position"] as Vector3).distance_to(a_w)
				], hp_l)
				continue

			var land_l := at_l - in_n * (0.65 if is_int else 1.25)
			var land_rid := ""
			for S_v: Variant in rooms:
				var S: Dictionary = S_v
				if S == R:
					continue
				var sbx: Array = S["box"]
				if absf(float(sbx[1]) - y0) < 0.85 and _room_contains_local(S, land_l.x, land_l.y, 0.05):
					land_rid = str(S["id"])
					break
			if is_int:
				if land_rid == "":
					_add(uid, "D", rid, "internal door (%s u=%.2f) opens onto no room" % [wname, du], Vector3(land_l.x, dy_probe, land_l.y))
				else:
					(adj.get_or_add(rid, []) as Array).append(land_rid)
					(adj.get_or_add(land_rid, []) as Array).append(rid)
			else:
				if land_rid != "":
					_add(uid, "D", rid, "street door (%s) opens into room %s" % [wname, land_rid], Vector3(land_l.x, dy_probe, land_l.y))
				else:
					if not street_entries.has(rid):
						street_entries.append(rid)

	# Link rooms connected by staircases AND raycast-verify the stairwell opening is genuinely cut open!
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var st_up: Dictionary = R.get("stair", {})
		if st_up.is_empty():
			continue
		var rid := str(R["id"])
		var rbx: Array = R["box"]
		var ry0 := float(rbx[1])
		var ry1 := float(rbx[4])
		var sx_mid := (float(st_up["x0"]) + float(st_up["x1"])) * 0.5
		var sz_probe := lerpf(float(st_up["z1"]), float(st_up["z0"]), 0.25)
		var tread_y := ry0 + 0.30 * ((ry1 - ry0) + RxBuildings.FLOOR_T)
		for S_v: Variant in rooms:
			var S: Dictionary = S_v
			var sw: Dictionary = S.get("stair_well", {})
			if sw.is_empty():
				continue
			var sbx: Array = S["box"]
			var sy0 := float(sbx[1])
			if absf(sy0 - (ry1 + RxBuildings.FLOOR_T)) < 0.45 and _room_contains_local(S, sx_mid, sz_probe, 0.20):
				var p_from := o_pos + turn * Vector3(sx_mid, tread_y + 0.18, sz_probe)
				var p_to := o_pos + turn * Vector3(sx_mid, sy0 + 1.15, sz_probe)
				var st_hit := _ray(p_from, p_to)
				if not st_hit.is_empty():
					var shp_l := turn.inverse() * ((st_hit["position"] as Vector3) - o_pos)
					_add(uid, "D", rid, "stairwell to %s blocked by slab at y=%.2f" % [str(S["id"]), shp_l.y], shp_l)
				else:
					var srid := str(S["id"])
					(adj.get_or_add(rid, []) as Array).append(srid)
					(adj.get_or_add(srid, []) as Array).append(rid)

	# --- R: Reachability From Street Doors Across All Storeys & Wings ---
	var visited := {}
	var queue: Array[String] = street_entries.duplicate()
	while not queue.is_empty():
		var cur_r: String = queue.pop_back()
		if visited.has(cur_r):
			continue
		visited[cur_r] = true
		for nxt_r: String in (adj.get(cur_r, []) as Array):
			if not visited.has(nxt_r):
				queue.append(nxt_r)
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var rid := str(R["id"])
		if not visited.has(rid):
			var rbx: Array = R["box"]
			_add(uid, "R", rid, "unreachable from street (y0=%.2f)" % float(rbx[1]), Vector3(float(rbx[0]), float(rbx[1]), float(rbx[2])))

	# --- U: Unclaimed Enclosed Volume Check Across Every Storey & Above Top Storey ---
	var probe_ys: Array[float] = []
	for sy_l: float in storey_ys:
		probe_ys.append(sy_l + 1.5)
	var y_scan := top_room_y1 + 1.5
	while y_scan < h_vis + 1.5:
		probe_ys.append(y_scan)
		y_scan += 3.4

	# Decorative unwindowed closed dome cap exclusion above `is_great` flat roofs (e.g. corner cupolas & civic roof cap)
	var roof_cap_y := INF
	var lm_rot_hw := 0.0
	var lm_side_cap_y := INF
	if is_great:
		if str(P["kind"]) == "civic":
			roof_cap_y = h_vis * 0.72 - 0.90
		elif str(P["kind"]) == "sacred":
			roof_cap_y = h_vis * 0.84 - 0.80
		elif str(P["kind"]) == "landmark":
			lm_rot_hw = minf(w, d) * 0.20 * 0.65 + 0.85
			lm_side_cap_y = h_vis * 0.36 - 0.85
			roof_cap_y = (h_vis * 0.36 + minf(w, d) * 0.20 * 0.58) - 0.85

	var has_low_room := bool(P.get("has_lower_street_room", false))
	var low_cut_z := float(P.get("lower_cut_z", 0.0))

	var gx_min := int(floor(-w * 0.5))
	var gx_max := int(ceil(w * 0.5))
	var gz_min := int(floor(-d * 0.5))
	var gz_max := int(ceil(d * 0.5))
	var grid_step := 2 if (w * d > 1200.0) else 1
	var cell_area := float(grid_step * grid_step)
	var min_unclaimed_m2 := 16.0 if is_great else 9.0

	for py: float in probe_ys:
		if py >= roof_cap_y:
			continue
		var hit_cells := {}
		var gz := gz_min
		while gz <= gz_max:
			var gx := gx_min
			while gx <= gx_max:
				var lx := float(gx) + 0.5 * float(grid_step)
				var lz := float(gz) + 0.5 * float(grid_step)
				# Exclude solid hillside rock/plinth foundation below `y_main` (`tools/asbuilt`: "under the ground is rock")
				if py < -0.10 and (not has_low_room or lz < low_cut_z + 0.35):
					gx += grid_step
					continue
				# Exclude small decorative unwindowed corner cupolas above the flat outer roof deck on `landmark` baths
				if py >= lm_side_cap_y and (absf(lx) > lm_rot_hw or absf(lz) > lm_rot_hw):
					gx += grid_step
					continue
				var claimed := false
				for R_v: Variant in rooms:
					var R: Dictionary = R_v
					var rbx: Array = R["box"]
					if py >= float(rbx[1]) - 0.35 and py <= float(rbx[4]) + 0.45 and _room_contains_local(R, lx, lz, 0.55):
						claimed = true
						break
				if not claimed:
					var wp := o_pos + turn * Vector3(lx, py, lz)
					var up_h := _ray(wp, wp + Vector3(0.0, 80.0, 0.0))
					if not up_h.is_empty() and not _in_solid(wp):
						var dn_h := _ray(wp, wp + Vector3(0.0, -80.0, 0.0))
						var dup := (up_h["position"] as Vector3).y - py
						var ddn := py - ((dn_h["position"] as Vector3).y if not dn_h.is_empty() else (py - 1.5))
						if dup + ddn >= 2.35:
							var all_four := true
							var d_pos_x := 0.0
							var d_neg_x := 0.0
							var d_pos_z := 0.0
							var d_neg_z := 0.0
							var dirs := [turn * Vector3(80.0, 0.0, 0.0), turn * Vector3(-80.0, 0.0, 0.0), turn * Vector3(0.0, 0.0, 80.0), turn * Vector3(0.0, 0.0, -80.0)]
							for di in 4:
								var hh := _ray(wp, wp + (dirs[di] as Vector3))
								if hh.is_empty():
									all_four = false
									break
								var dist_d := (hh["position"] as Vector3).distance_to(wp)
								if di == 0:
									d_pos_x = dist_d
								elif di == 1:
									d_neg_x = dist_d
								elif di == 2:
									d_pos_z = dist_d
								else:
									d_neg_z = dist_d
							if all_four and (d_pos_x + d_neg_x >= 2.2) and (d_pos_z + d_neg_z >= 2.2):
								hit_cells[Vector2i(gx / grid_step, gz / grid_step)] = Vector2(lx, lz)
				gx += grid_step
			gz += grid_step

		if not hit_cells.is_empty():
			var seen_c := {}
			for c_k: Vector2i in hit_cells.keys():
				if seen_c.has(c_k):
					continue
				var comp: Array[Vector2i] = [c_k]
				seen_c[c_k] = true
				var qi := 0
				while qi < comp.size():
					var cur_c := comp[qi]
					qi += 1
					for nb: Vector2i in [cur_c + Vector2i(1, 0), cur_c + Vector2i(-1, 0), cur_c + Vector2i(0, 1), cur_c + Vector2i(0, -1)]:
						if hit_cells.has(nb) and not seen_c.has(nb):
							seen_c[nb] = true
							comp.append(nb)
				var area_u := float(comp.size()) * cell_area
				if area_u >= min_unclaimed_m2:
					var p0: Vector2 = hit_cells[comp[0]]
					_add(uid, "U", "", "%.0f m2 unclaimed enclosed volume at py=%.2f (w=%.1f d=%.1f h_vis=%.1f kind=%s)" % [
						area_u, py, w, d, h_vis, str(P["kind"])
					], Vector3(p0.x, py, p0.y))

	# --- P, F, S: Furnishing Placement, Completeness & Large-Hall Density ---
	var L_orig: Dictionary = P.get("lot", {})
	var fp := RxFurnish.plan_lot(L_orig)
	var room_counts := {}
	var b_origin_orig := Vector3(float(P["x"]), float(P["y"]), float(P["z"]))
	for rec_v: Variant in (fp.get("records", []) as Array):
		var rec: Dictionary = rec_v
		var rid_p := str(rec.get("room", ""))
		room_counts[rid_p] = int(room_counts.get(rid_p, 0)) + 1
		total_pieces += 1
		var lyr := str(rec.get("layer", "floor"))
		if lyr != "floor":
			continue  # wall hangings, ceiling flues & tabletop props sit on walls/ceilings/tables
		var R_p: Dictionary = by_id.get(rid_p, {})
		var wp_orig := Vector3(float(rec["x"]), float(rec["y"]), float(rec["z"]))
		var lp := turn.inverse() * (wp_orig - b_origin_orig)
		if R_p.is_empty() or not _room_contains_local(R_p, lp.x, lp.z, 0.25):
			_add(uid, "P", rid_p, "%s placed outside room bounds" % str(rec["key"]), lp)
			continue
		var probe_p := o_pos + turn * Vector3(lp.x, lp.y + 0.55, lp.z)
		var hd_p := _ray(probe_p, probe_p + Vector3(0.0, -2.0, 0.0))
		var r_y0 := float((R_p["box"] as Array)[1])
		if hd_p.is_empty() or (hd_p["position"] as Vector3).y < r_y0 - 0.35 or (hd_p["position"] as Vector3).y > lp.y + 0.75:
			_add(uid, "P", rid_p, "%s over no drawn floor" % str(rec["key"]), lp)

	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var rid := str(R["id"])
		var rbx: Array = R["box"]
		var area := (float(rbx[3]) - float(rbx[0])) * (float(rbx[5]) - float(rbx[2]))
		var n_p := int(room_counts.get(rid, 0))
		if area >= 6.0 and n_p == 0:
			_add(uid, "F", rid, "%s (%.1f m2) holds 0 pieces" % [str(R.get("role", "")), area], Vector3(float(rbx[0]), float(rbx[1]), float(rbx[2])))
		elif area >= 60.0 and (area / float(maxi(1, n_p))) > 18.0:
			_add(uid, "S", rid, "%s hall (%.0f m2) too sparse: %d pieces (%.1f m2/piece > 18.0)" % [
				str(R.get("role", "")), area, n_p, area / float(n_p)
			], Vector3(float(rbx[0]), float(rbx[1]), float(rbx[2])))

	if is_great or uid == "er:h:575":
		var lot_pieces := (fp.get("records", []) as Array).size()
		landmark_summaries.append("| `%s` | `%s` (`%s`) | %.0fx%.0fx%.1f m | %d | %d | %d |" % [
			uid, str(L_orig.get("key", "")), str(P.get("role", "")), w, d, h_vis, storey_ys.size(), rooms.size(), lot_pieces
		])


func _count_collision_shapes(n: Node) -> int:
	var c := 0
	if n is CollisionObject3D:
		var co := n as CollisionObject3D
		for owner_id: int in co.get_shape_owners():
			c += co.shape_owner_get_shape_count(owner_id)
	for ch: Node in n.get_children():
		c += _count_collision_shapes(ch)
	return c


func _audit_bespoke_landmarks() -> void:
	# 1. Brotherhood of the Two Horns HQ (8 zones)
	var th := TwoHornsOpen.new()
	th.position = Vector3(5000.0, 0.0, 0.0)
	root.add_child(th)
	var th_st := th.build_all()
	var th_faces := PackedVector3Array()
	_faces_of_node(th, Transform3D.IDENTITY, th_faces)
	var th_cols := _count_collision_shapes(th)
	var th_zones := int(th_st.get("zones", 0))
	if th_zones < 8 or th_faces.size() < 3000 or th_cols < 20:
		_add("TwoHornsHQ", "U", "zones", "incomplete TwoHornsHQ build (zones=%d tris=%d cols=%d)" % [th_zones, th_faces.size() / 3, th_cols], Vector3.ZERO)
	landmark_summaries.append("| `TwoHornsHQ` | `th_open_mount` (`8 zones`) | 64x88x26 m | 4 | %d zones | %d tris / %d cols |" % [
		th_zones, th_faces.size() / 3, th_cols
	])
	th.free()

	# 2. Pleasure Dome of the Bay (5 zones)
	var bd := BayDomeOpen.new()
	bd.position = Vector3(6000.0, 0.0, 0.0)
	root.add_child(bd)
	var bd_st := bd.build_all()
	var bd_faces := PackedVector3Array()
	_faces_of_node(bd, Transform3D.IDENTITY, bd_faces)
	var bd_cols := _count_collision_shapes(bd)
	var bd_zones := int(bd_st.get("zones", 0))
	if bd_zones < 5 or bd_faces.size() < 3000 or bd_cols < 15:
		_add("PleasureDomeOfTheBay", "U", "zones", "incomplete BayDome build (zones=%d tris=%d cols=%d)" % [bd_zones, bd_faces.size() / 3, bd_cols], Vector3.ZERO)
	landmark_summaries.append("| `PleasureDomeOfTheBay` | `bd_open_mount` (`5 zones`) | 180x160x38 m | 3 | %d zones | %d tris / %d cols |" % [
		bd_zones, bd_faces.size() / 3, bd_cols
	])
	bd.free()
	await physics_frame


func _write_and_print_report(out_dir: String, elapsed_ms: int) -> void:
	var lines: Array[String] = [
		"# Erehwon City As-Built Interior Audit (`godot/tests/erehwon_asbuilt_probe.gd`)",
		"",
		"- **Buildings Audited (100%% of enterable Royal Xanadu lots):** %d (`%d` monumental `is_great`, `%d` multi-storey up to `%d` floors, `%d` multi-wing)" % [
			total_buildings, total_great, total_multistorey, max_storeys_seen, total_multiwing
		],
		"- **Total Connected Rooms:** %d" % total_rooms,
		"- **Total Placed Furniture & Architectural Fixtures:** %d" % total_pieces,
		"- **Bespoke Landmarks Audited:** `TwoHornsHQ` (8 zones) + `PleasureDomeOfTheBay` (5 zones)",
		"- **Audit Time:** %.2f s" % (float(elapsed_ms) / 1000.0),
		"- **Fault Counts (`O/H/D/R/U/P/F/S`):** `%s`" % str(counts),
		"",
		"## Monumental Buildings, Landmarks & Reference Spot (`er:h:575`)",
		"",
		"| ID | Key & Role | Envelope | Storeys | Rooms / Zones | Pieces / Geometry |",
		"|---|---|---|---|---|---|",
	]
	for s: String in landmark_summaries:
		lines.append(s)
	lines.append("")
	if not findings.is_empty():
		lines.append("## Findings (First %d)" % findings.size())
		lines.append("")
		for f_v: Variant in findings:
			var f: Dictionary = f_v
			lines.append("- **%s** `%s` `%s`: %s (at `%s`)" % [f["code"], f["unit"], f["room"], f["what"], str(f["at"])])
	else:
		lines.append("## Findings")
		lines.append("")
		lines.append("Zero faults across all 8 as-built categories (`O=0, H=0, D=0, R=0, U=0, P=0, F=0, S=0`).")
	var md := "\n".join(lines) + "\n"
	print(md)
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
		var fa := FileAccess.open(out_dir.path_join("erehwon_asbuilt_findings.md"), FileAccess.WRITE)
		if fa != null:
			fa.store_string(md)
			fa.close()
		var fj := FileAccess.open(out_dir.path_join("erehwon_asbuilt_findings.json"), FileAccess.WRITE)
		if fj != null:
			fj.store_string(JSON.stringify({
				"buildings": total_buildings,
				"great_buildings": total_great,
				"multistorey_buildings": total_multistorey,
				"multiwing_buildings": total_multiwing,
				"max_storeys": max_storeys_seen,
				"rooms": total_rooms,
				"pieces": total_pieces,
				"counts": counts,
				"findings": findings,
			}, "  "))
			fj.close()
