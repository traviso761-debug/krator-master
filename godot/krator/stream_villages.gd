# Deterministic streamed village & overland waystation builder for krator-world-stream regions (`villages.json`).
# Spawns all hamlets, work camps, teahouses, and caravanserais that lie outside exported 1:1 `places` boxes onto their
# streamed 16 km terrain chunks using `KratorMultikitCity` prototypes (`res://data/kits/xanadu.glb`), seated on exact
# chunk triangle heights over stone masonry terrace footings, with ground-hugging `road.gdshader` village lanes,
# `StaticBody3D` collision, Inspector record metadata, flora/grass keep-clear volumes, and dusk/night lantern fixtures.
extends RefCounted

const ROAD_SHADER := preload("res://shaders/road.gdshader")


static func _tri_height(mi: MeshInstance3D, lx: float, lz: float) -> float:
	if mi == null:
		return NAN
	if mi.has_meta("field"):
		return (mi.get_meta("field") as KField).h(lx, lz)
	if not mi.has_meta("grid"):
		return NAN
	var g: Dictionary = mi.get_meta("grid")
	var h: PackedFloat32Array = mi.get_meta("stitched_h") if mi.has_meta("stitched_h") else g["h"]
	var nx: int = int(g["nx"])
	var nz: int = int(g["nz"])
	var step_m := float(g["step"])
	var fx := clampf((lx - float(g["x0"])) / step_m, 0.0, float(nx - 1) - 1e-5)
	var fz := clampf((lz - float(g["z0"])) / step_m, 0.0, float(nz - 1) - 1e-5)
	var i := mini(int(floor(fx)), nx - 2)
	var j := mini(int(floor(fz)), nz - 2)
	var u := fx - float(i)
	var v := fz - float(j)
	var h00: float = h[j * nx + i]
	var h10: float = h[j * nx + i + 1]
	var h01: float = h[(j + 1) * nx + i]
	var h11: float = h[(j + 1) * nx + i + 1]
	if u + v <= 1.0:
		return h00 + u * (h10 - h00) + v * (h01 - h00)
	return h11 + (1.0 - u) * (h01 - h11) + (1.0 - v) * (h10 - h11)

static var _shared_city: KratorMultikitCity = null
static var _proto_mesh_cache := {}
static var _footing_mesh: BoxMesh = null
static var _footing_mat: Material = null
static var _adit_stone_mat: Material = null
static var _adit_wood_mat: Material = null
static var _adit_dark_mat: StandardMaterial3D = null

var all_entries: Array = []          # All villages & waystations (including in_place, for POIs & minimap)
var villages_only: Array = []        # Only kind == "village" (all 23 hamlets, sorted)
var by_chunk := {}                   # chunk_id -> Array[Dictionary] (only in_place == false)
var keep_clear_vols: Array = []      # Array of [x, z, r2] for _built_vols / _built_hash & chunk flora filtering
var _clear_hash := {}                # 64 m spatial hash ck -> PackedFloat32Array([x, z, r2, ...])


static func open_for_stream(dir: String, index: Dictionary, chunk_boxes: Dictionary) -> RefCounted:
	var vrel := str(index.get("villages", "villages.json"))
	var vpath := dir + "/" + vrel
	if not FileAccess.file_exists(vpath):
		return null
	var doc = KData.read_json(vpath)
	if not (doc is Dictionary) or not (doc.get("villages") is Array):
		return null
	var sv = new()
	sv._index_doc(doc["villages"] as Array, chunk_boxes)
	return sv


static func ensure_kit_ready(kit_id := "xanadu") -> void:
	KratorHamletRooms.prepare()      # the houses' rooms (krator/hamlet_rooms.gd): the catalog's pieces loaded here, not on a worker
	if _shared_city == null:
		_shared_city = KratorMultikitCity.new("res://data/kits", kit_id)
		_shared_city.enable_lighting = false
	if not _shared_city.loaded_kits.has(kit_id):
		_shared_city.ensure_kit(kit_id)
	for pk_c in _shared_city.protos:
		if not str(pk_c).begins_with(kit_id + ":"):
			continue
		var surfs_c: Array = (_shared_city.protos[pk_c] as Dictionary).get("surfaces", [])
		for si_c in surfs_c.size():
			var mkey := "%s|%d" % [str(pk_c), si_c]
			if not _proto_mesh_cache.has(mkey):
				var sc_d: Dictionary = surfs_c[si_c]
				var am := ArrayMesh.new()
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sc_d["arrays"])
				if sc_d.get("material") != null:
					am.surface_set_material(0, sc_d["material"])
				_proto_mesh_cache[mkey] = am
	if _footing_mesh == null:
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE
		_footing_mesh = bm
	if _footing_mat == null:
		_footing_mat = _pick_kit_family_mat(kit_id, ["stone", "rock", "adobe", "plaster"], true, Color(0.54, 0.50, 0.44))
	if _adit_stone_mat == null:
		_adit_stone_mat = _footing_mat
	if _adit_wood_mat == null:
		_adit_wood_mat = _pick_kit_family_mat(kit_id, ["wood", "timber", "plank"], true, Color(0.36, 0.24, 0.14))
	if _adit_dark_mat == null:
		_adit_dark_mat = KDoor.glass_material("smoked")


static func _pick_kit_family_mat(kit_id: String, want_fams: Array, use_world_uv: bool, fallback_col: Color) -> Material:
	if _shared_city != null:
		for wf in want_fams:
			for pk in _shared_city.protos:
				if not str(pk).begins_with(kit_id + ":"):
					continue
				var surfs: Array = (_shared_city.protos[pk] as Dictionary).get("surfaces", [])
				for s in surfs:
					var sd: Dictionary = s
					if str(sd.get("fam", "")) == str(wf) and sd.get("material") is ShaderMaterial:
						var sm := (sd["material"] as ShaderMaterial).duplicate() as ShaderMaterial
						if use_world_uv:
							sm.set_shader_parameter("world_uv", true)
						sm.set_shader_parameter("tint", false)
						sm.set_shader_parameter("colour", Vector3(0.88, 0.85, 0.80))
						return sm
	var st := StandardMaterial3D.new()
	st.albedo_color = fallback_col
	st.roughness = 0.88
	return st


func _index_doc(vlist: Array, chunk_boxes: Dictionary) -> void:
	all_entries = vlist
	var tmp_hash := {}
	var cell_s := 64.0
	for v_raw in vlist:
		if not (v_raw is Dictionary):
			continue
		var V: Dictionary = v_raw
		if str(V.get("kind", "")) == "village":
			villages_only.append(V)
		if bool(V.get("in_place", false)):
			continue
		var vx := float(V.get("x", 0.0))
		var vz := float(V.get("z", 0.0))
		var target_cid := ""
		for cid in chunk_boxes:
			var cb: Array = chunk_boxes[cid]
			if vx >= float(cb[0]) and vx <= float(cb[2]) and vz >= float(cb[1]) and vz <= float(cb[3]):
				target_cid = str(cid)
				break
		if target_cid == "":
			continue
		if not by_chunk.has(target_cid):
			by_chunk[target_cid] = []
		(by_chunk[target_cid] as Array).append(V)

		if str(V.get("kind", "")) == "village":
			_add_clear_vol(vx, vz, 28.0 * 28.0, tmp_hash, cell_s)
		for r_raw in V.get("records", []):
			if not (r_raw is Dictionary):
				continue
			var r: Dictionary = r_raw
			var rx := float(r.get("x", vx))
			var rz := float(r.get("z", vz))
			var rw := float(r.get("w", 14.0))
			var rd := float(r.get("d", 14.0))
			var rad := 0.5 * sqrt(rw * rw + rd * rd) + 5.5
			_add_clear_vol(rx, rz, rad * rad, tmp_hash, cell_s)
		for ln_raw in expand_village_lanes(V):
			if not (ln_raw is Dictionary):
				continue
			var ln: Dictionary = ln_raw
			var pts: Array = ln.get("pts", [])
			var lrad := 0.5 * float(ln.get("w", 6.0)) + 2.2
			var lr2 := lrad * lrad
			for k in range(pts.size() - 1):
				var ax := float(pts[k][0]); var az := float(pts[k][1])
				var bx := float(pts[k + 1][0]); var bz := float(pts[k + 1][1])
				var slen := Vector2(bx - ax, bz - az).length()
				var nst := maxi(1, int(ceil(slen / 6.0)))
				for si in range(nst + 1):
					var t := float(si) / float(nst)
					_add_clear_vol(lerpf(ax, bx, t), lerpf(az, bz, t), lr2, tmp_hash, cell_s)

	for ck in tmp_hash:
		_clear_hash[ck] = PackedFloat32Array(tmp_hash[ck] as Array)


func _add_clear_vol(x: float, z: float, r2: float, tmp_hash: Dictionary, cell_s: float) -> void:
	keep_clear_vols.append([x, z, r2])
	var r := sqrt(r2)
	var gx0 := int(floor((x - r) / cell_s))
	var gx1 := int(floor((x + r) / cell_s))
	var gz0 := int(floor((z - r) / cell_s))
	var gz1 := int(floor((z + r) / cell_s))
	for gz in range(gz0, gz1 + 1):
		for gx in range(gx0, gx1 + 1):
			var ck := gx * 100003 + gz
			if not tmp_hash.has(ck):
				tmp_hash[ck] = []
			var arr: Array = tmp_hash[ck]
			arr.append(x); arr.append(z); arr.append(r2)


func has_chunk_villages(cid: String) -> bool:
	return by_chunk.has(cid) and not (by_chunk[cid] as Array).is_empty()


func is_clear(x: float, z: float, extra_pad := 0.0) -> bool:
	var ck := int(floor(x / 64.0)) * 100003 + int(floor(z / 64.0))
	if not _clear_hash.has(ck):
		return true
	var arr: PackedFloat32Array = _clear_hash[ck]
	var n := arr.size()
	var i := 0
	if extra_pad <= 0.001:
		while i < n:
			var dx := x - arr[i]
			var dz := z - arr[i + 1]
			if dx * dx + dz * dz < arr[i + 2]:
				return false
			i += 3
	else:
		while i < n:
			var dx := x - arr[i]
			var dz := z - arr[i + 1]
			var r := sqrt(arr[i + 2]) + extra_pad
			if dx * dx + dz * dz < r * r:
				return false
			i += 3
	return true


func find_village(query: String) -> Dictionary:
	var q := query.strip_edges().to_lower()
	if q == "":
		return {}
	for V in villages_only:
		var vd: Dictionary = V
		if str(vd.get("id", "")).to_lower() == q or str(vd.get("short_id", "")).to_lower() == q:
			return vd
	for V in villages_only:
		var vd2: Dictionary = V
		if str(vd2.get("name", "")).to_lower().find(q) >= 0:
			return vd2
	return {}


func in_place_villages_in_box(box: Array) -> Array:
	var out: Array = []
	if box.size() < 4:
		return out
	var bx0 := float(box[0]); var bz0 := float(box[1])
	var bx1 := float(box[2]); var bz1 := float(box[3])
	for v_raw in all_entries:
		if not (v_raw is Dictionary):
			continue
		var V: Dictionary = v_raw
		if not bool(V.get("in_place", false)):
			continue
		var vx := float(V.get("x", 0.0))
		var vz := float(V.get("z", 0.0))
		if vx >= bx0 and vx <= bx1 and vz >= bz0 and vz <= bz1:
			out.append(V)
	return out


# Joins radial hamlet lanes across the open central village green (core/hamlet's 46 m x 34 m green around (x, z))
# into continuous through-streets plus curved 4-way crossroads turn aprons so no village lacks its central intersection.
static func expand_village_lanes(V: Dictionary) -> Array:
	var raw_lanes: Array = V.get("lanes", [])
	if str(V.get("kind", "")) != "village" or raw_lanes.is_empty():
		return raw_lanes
	var cx := float(V.get("x", 0.0))
	var cz := float(V.get("z", 0.0))
	var center := Vector2(cx, cz)
	var radials: Array = []
	var extras: Array = []
	for ln_raw in raw_lanes:
		if not (ln_raw is Dictionary):
			continue
		var ln: Dictionary = ln_raw
		var pts: Array = ln.get("pts", [])
		if pts.size() < 2:
			continue
		var p0 := Vector2(float(pts[0][0]), float(pts[0][1]))
		var p1 := Vector2(float(pts[pts.size() - 1][0]), float(pts[pts.size() - 1][1]))
		var d0 := p0.distance_to(center)
		var d1 := p1.distance_to(center)
		if d0 <= 36.0 and d1 > d0 + 1.0:
			var dir := (p1 - center).normalized()
			radials.append({"ln": ln, "pts": pts, "dir": dir, "w": float(ln.get("w", 6.0)), "main": bool(ln.get("main", false)), "used": false})
		else:
			extras.append(ln)
	if radials.is_empty():
		return raw_lanes

	var out: Array = []
	var axes: Array[Vector2] = []
	for i in radials.size():
		var a: Dictionary = radials[i]
		if bool(a["used"]):
			continue
		var dir_a: Vector2 = a["dir"]
		var best_j := -1
		var best_dot := -0.75
		for j in range(i + 1, radials.size()):
			var b: Dictionary = radials[j]
			if bool(b["used"]):
				continue
			var dp := dir_a.dot(b["dir"] as Vector2)
			if dp < best_dot:
				best_dot = dp
				best_j = j
		var is_main := bool(a["main"])
		if best_j >= 0:
			var b_match: Dictionary = radials[best_j]
			b_match["used"] = true
			is_main = is_main or bool(b_match["main"])
			var b_pts: Array = b_match["pts"]
			var a_pts: Array = a["pts"]
			var joined: Array = []
			for k in range(b_pts.size() - 1, -1, -1):
				joined.append(b_pts[k])
			joined.append([cx, cz])
			for k2 in a_pts.size():
				joined.append(a_pts[k2])
			out.append({
				"id": str((a["ln"] as Dictionary).get("id", str(V.get("id", "vil")) + ":street:" + str(i))),
				"w": maxf(float(a["w"]), float(b_match["w"])),
				"main": is_main,
				"y_lift": 0.096 if is_main else 0.089,
				"pts": joined,
			})
		else:
			var single_pts: Array = [[cx, cz]]
			for pt in (a["pts"] as Array):
				single_pts.append(pt)
			out.append({
				"id": str((a["ln"] as Dictionary).get("id", str(V.get("id", "vil")) + ":street:" + str(i))),
				"w": float(a["w"]),
				"main": is_main,
				"y_lift": 0.096 if is_main else 0.089,
				"pts": single_pts,
			})
		a["used"] = true
		axes.append(dir_a)

	# Curved 4-way crossroads turn aprons inside the open central green so perpendicular streets flare cleanly at the hub
	if axes.size() >= 2 and absf(axes[0].dot(axes[1])) < 0.38:
		var u_ax: Vector2 = axes[0]
		var v_ax: Vector2 = axes[1]
		var turn_r := 8.5
		var ctrl_r := 2.4
		var corner_idx := 0
		for su: float in [-1.0, 1.0]:
			for sv: float in [-1.0, 1.0]:
				var p_start: Vector2 = center + u_ax * (su * turn_r)
				var p_ctrl: Vector2 = center + u_ax * (su * ctrl_r) + v_ax * (sv * ctrl_r)
				var p_end: Vector2 = center + v_ax * (sv * turn_r)
				var fillet_pts: Array = []
				for step_i: int in 5:
					var t := float(step_i) / 4.0
					var omt := 1.0 - t
					var qp: Vector2 = p_start * (omt * omt) + p_ctrl * (2.0 * omt * t) + p_end * (t * t)
					fillet_pts.append([qp.x, qp.y])
				out.append({
					"id": "%s:xroad:%d" % [str(V.get("id", "vil")), corner_idx],
					"w": 4.4,
					"main": false,
					"y_lift": 0.083,
					"pts": fillet_pts,
				})
				corner_idx += 1

	for ex_ln in extras:
		out.append(ex_ln)
	return out


static func _vhash(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h = (h ^ s.unicode_at(i)) & 0xFFFFFFFF
		h = ((h * 0x1193) + (((h * 0x0100) & 0xFFFF) << 16)) & 0xFFFFFFFF
	return h & 0x7FFFFFFF


# Builds a detached `Villages` Node3D for `Chunk_<cid>` (safe on worker threads once `ensure_kit_ready()` has run on main thread).
func build_chunk_node(cid: String, chunk_w: Node3D, with_collision: bool) -> Node3D:
	if not has_chunk_villages(cid) or _shared_city == null or chunk_w == null:
		return null
	var vlist: Array = by_chunk[cid]
	var ground_mi := (chunk_w.get_meta("ground", null) if chunk_w.has_meta("ground") else null) as MeshInstance3D
	var co: Array = chunk_w.get_meta("origin", [0.0, 0.0, 0.0])
	var cox := float(co[0])
	var coy := float(co[1])
	var coz := float(co[2])

	var root := Node3D.new()
	root.name = "Villages"
	var v_door_rig := KratorKitDoors.create_rig(root, "VillageDoors")

	var col_boxes: Array = []      # Array[{xf: Transform3D, size: Vector3, info: Dictionary}]
	var lamp_data := PackedFloat32Array()   # [wx, wy, wz, amp, range] in region metres
	var all_lanes: Array = []
	var total_bldgs := 0
	var total_footings := 0
	var total_rooms := 0
	var total_room_pieces := 0
	var all_room_lots: Array = []

	# Group each village under its own centered Node3D so Godot's visibility_range & frustum culling measure from the village itself (never the 16 km chunk center!)
	var groups: Array = []
	var way_idx := 0
	for v_raw in vlist:
		var vd: Dictionary = v_raw
		if str(vd.get("kind", "")) == "village":
			groups.append({"name": "Village_" + str(vd.get("short_id", "vil")).validate_node_name(), "cx": float(vd.get("x", cox)), "cz": float(vd.get("z", coz)), "entries": [vd], "vis_end": 3600.0})
		else:
			way_idx += 1
			groups.append({"name": ("Way_" + str(vd.get("short_id", str(way_idx)))).validate_node_name(), "cx": float(vd.get("x", cox)), "cz": float(vd.get("z", coz)), "entries": [vd], "vis_end": 2800.0})

	for grp_raw in groups:
		var grp: Dictionary = grp_raw
		var g_cx := float(grp["cx"])
		var g_cz := float(grp["cz"])
		var g_th := _tri_height(ground_mi, g_cx - cox, g_cz - coz) if ground_mi != null else 0.0
		var g_cy := (g_th + coy) if is_finite(g_th) else coy
		var g_vis_end := float(grp["vis_end"])
		var gnode := Node3D.new()
		gnode.name = str(grp["name"])
		gnode.position = Vector3(g_cx - cox, g_cy - coy, g_cz - coz)
		root.add_child(gnode)

		var batches := {}              # proto_id -> Array[Dictionary {xf: Transform3D, info: Dictionary}]
		var room_lots: Array = []      # the houses with a room (krator/hamlet_rooms.gd), in region metres
		var footing_xfs: Array = []    # Array[Transform3D]
		var adit_stone_xfs: Array = [] # Array[Transform3D]
		var adit_wood_xfs: Array = []  # Array[Transform3D]
		var adit_dark_xfs: Array = []  # Array[Transform3D]

		for v_raw in grp["entries"]:
			var V: Dictionary = v_raw
			var kit_id := str(V.get("kit", "xanadu"))
			var vname := str(V.get("name", V.get("id", "Village")))
			var vkind := str(V.get("kind", "village"))
			var vcult := str(V.get("culture", "xanadu"))
			var vpop := int(V.get("pop", 0))
			for ln in expand_village_lanes(V):
				if ln is Dictionary:
					all_lanes.append(ln)

			for r_raw in V.get("records", []):
				if not (r_raw is Dictionary):
					continue
				var r: Dictionary = r_raw
				var key := str(r.get("key", ""))
				var rid := str(r.get("id", key))
				var rx := float(r.get("x", 0.0))
				var rz := float(r.get("z", 0.0))
				var ry := float(r.get("ry", 0.0))
				var rw := maxf(2.0, float(r.get("w", 12.0)))
				var rd := maxf(2.0, float(r.get("d", 12.0)))
				var rh := maxf(1.2, float(r.get("h", 7.0)))
				var is_pending := bool(r.get("pending", false))
				var rot_b := Basis(Vector3.UP, ry)

				var pid := "%s:%s#0" % [kit_id, key]
				var has_proto := (not is_pending) and _shared_city.protos.has(pid)
				var bx0 := -rw * 0.5; var by0 := 0.0; var bz0 := -rd * 0.5
				var bx1 := rw * 0.5;  var by1 := rh;  var bz1 := rd * 0.5
				var lmeta: Dictionary = {}
				if has_proto:
					var pmeta: Dictionary = (_shared_city.protos[pid] as Dictionary).get("meta", {})
					lmeta = pmeta.get("lighting", {})
					var b_arr: Array = lmeta.get("bounds", [])
					if b_arr.size() >= 6:
						bx0 = float(b_arr[0]); by0 = float(b_arr[1]); bz0 = float(b_arr[2])
						bx1 = float(b_arr[3]); by1 = float(b_arr[4]); bz1 = float(b_arr[5])

				# Sample exact drawn triangle height across corners, edge midpoints, and center of the footprint
				var bmx := 0.5 * (bx0 + bx1)
				var bmz := 0.5 * (bz0 + bz1)
				var sample_pts := [
					Vector3(bx0, 0.0, bz0), Vector3(bx1, 0.0, bz0),
					Vector3(bx1, 0.0, bz1), Vector3(bx0, 0.0, bz1),
					Vector3(bmx, 0.0, bz0), Vector3(bmx, 0.0, bz1),
					Vector3(bx0, 0.0, bmz), Vector3(bx1, 0.0, bmz),
					Vector3(0.0, 0.0, 0.0)
				]
				var y_top := -INF
				var y_low := INF
				for sp in sample_pts:
					var wp := Vector3(rx, 0.0, rz) + rot_b * (sp as Vector3)
					var th := _tri_height(ground_mi, wp.x - cox, wp.z - coz) if ground_mi != null else 0.0
					if is_finite(th):
						var wy := th + coy
						y_top = maxf(y_top, wy)
						y_low = minf(y_low, wy)
				if not is_finite(y_top):
					continue
				# A HOUSE WITH A ROOM: its floor over the highest drawn ground under the room and its door (seat), its walls a
				# walker meets the room's own (KratorHamletRooms.colliders: the door's gap and passage open), furnished
				var room_lot := {}
				if has_proto and KratorHamletRooms.has_room(key) and str(KratorHamletRooms.room_of(key).get("kit", "")) == kit_id:
					var hfn := func(x: float, z: float) -> float:
						var t := _tri_height(ground_mi, x - cox, z - coz) if ground_mi != null else 0.0
						return (t + coy) if is_finite(t) else y_low
					room_lot = {"id": rid, "key": key, "x": rx, "y": y_top, "z": rz, "ry": ry}
					var S := KratorHamletRooms.seat(room_lot, hfn)
					y_top = float(S["y"])
					room_lot["y"] = y_top
					room_lot["door_ground"] = float(S["door_ground"])
					room_lot["foot"] = y_low
					room_lots.append(room_lot)

				var b_pos_grp := Vector3(rx - g_cx, y_top - g_cy, rz - g_cz)
				var b_xf := Transform3D(rot_b, b_pos_grp)
				var rec_info := {
					"id": rid,
					"key": key,
					"role": str(r.get("role", "house")),
					"village": vname,
					"village_kind": vkind,
					"culture": vcult,
					"pop": vpop,
					"pos": Vector3(rx, y_top, rz),
					"size": Vector3(bx1 - bx0, maxf(1.2, by1), bz1 - bz0),
				}

				if has_proto:
					if not batches.has(pid):
						batches[pid] = []
					(batches[pid] as Array).append({"xf": b_xf, "info": rec_info})
					if not lmeta.is_empty():
						var b_xf_chunk := Transform3D(rot_b, Vector3(rx - cox, y_top - coy, rz - coz))
						KratorKitDoors.add_building_doors(v_door_rig, {
							"id": rid,
							"kit_id": kit_id,
							"culture": vcult,
							"piece_key": key,
							"building_name": "%s (%s)" % [key, vname],
							"transform": b_xf_chunk,
							"lighting": lmeta,
						}, with_collision)
				else:
					var aw := maxf(3.6, rw * 0.72)
					var ad := maxf(3.6, rd * 0.78)
					var ah := maxf(3.0, rh * 0.85)
					adit_stone_xfs.append(b_xf * Transform3D(Basis.IDENTITY.scaled(Vector3(aw, ah, ad * 0.65)), Vector3(0.0, ah * 0.42, -ad * 0.16)))
					adit_wood_xfs.append(b_xf * Transform3D(Basis.IDENTITY.scaled(Vector3(0.32, ah * 0.74, 0.32)), Vector3(-1.05, ah * 0.37, ad * 0.18)))
					adit_wood_xfs.append(b_xf * Transform3D(Basis.IDENTITY.scaled(Vector3(0.32, ah * 0.74, 0.32)), Vector3(1.05, ah * 0.37, ad * 0.18)))
					adit_wood_xfs.append(b_xf * Transform3D(Basis.IDENTITY.scaled(Vector3(2.55, 0.34, 0.38)), Vector3(0.0, ah * 0.76, ad * 0.18)))
					adit_dark_xfs.append(b_xf * Transform3D(Basis.IDENTITY.scaled(Vector3(1.78, ah * 0.70, 0.25)), Vector3(0.0, ah * 0.35, ad * 0.14)))

				# Stone masonry terrace plinth under sloped footprints so zero corners float above valley slopes
				var is_open_yard := key in ["xa_corral", "xa_pens"]
				var base_reach := y_top + minf(0.0, by0)
				var slope_gap := base_reach - y_low
				if (not is_open_yard and slope_gap > -0.15) or slope_gap > 0.22:
					var f_top := base_reach + 0.03
					var f_bot := y_low - 0.85
					var fh := maxf(0.30, f_top - f_bot)
					var fw := maxf(1.6, (bx1 - bx0) - 0.32)
					var fd := maxf(1.6, (bz1 - bz0) - 0.32)
					var f_mid_y := 0.5 * (f_top + f_bot) - g_cy
					var f_center_w := Vector3(rx, 0.0, rz) + rot_b * Vector3(bmx, 0.0, bmz)
					var f_xf := Transform3D(rot_b.scaled_local(Vector3(fw, fh, fd)), Vector3(f_center_w.x - g_cx, f_mid_y, f_center_w.z - g_cz))
					footing_xfs.append(f_xf)
					total_footings += 1

				# Physics collision in chunk-local frame: a house with a room has its room's (below, KratorHamletRooms.build);
				# the rest a solid plinth + passable hollow walls when enclosed with doors
				if with_collision and room_lot.is_empty():
					var c_top := y_top + maxf(1.35, by1)
					var c_bot := y_low - 0.85
					var cw := maxf(1.6, bx1 - bx0)
					var cd := maxf(1.6, bz1 - bz0)
					var c_center_w := Vector3(rx, 0.0, rz) + rot_b * Vector3(bmx, 0.0, bmz)
					var has_door_p := false
					var d_loc := Vector3.ZERO
					if has_proto and bool(lmeta.get("enclosed", false)):
						for prt_c: Variant in (lmeta.get("portals", []) as Array):
							var pd_c := prt_c as Dictionary
							if str(pd_c.get("kind", "")) == "door" and pd_c.get("pos") is Array and (pd_c["pos"] as Array).size() >= 3:
								var pa_c: Array = pd_c["pos"]
								d_loc = Vector3(float(pa_c[0]), float(pa_c[1]), float(pa_c[2]))
								has_door_p = true
								break
					if has_door_p and cw >= 3.2 and cd >= 3.2:
						var hab_y := y_top + maxf(0.05, float(lmeta.get("habY0", 0.0)))
						var pl_h := maxf(0.35, hab_y - c_bot)
						var pl_xf := Transform3D(rot_b, Vector3(c_center_w.x - cox, 0.5 * (hab_y + c_bot) - coy, c_center_w.z - coz))
						col_boxes.append({"xf": pl_xf, "size": Vector3(cw, pl_h, cd), "info": rec_info})
						var wh := maxf(2.0, c_top - hab_y)
						var wy_mid := 0.5 * (c_top + hab_y) - coy
						var wt := 0.28
						# Identify which of the 4 walls carries the primary door so we leave a doorway gap on that wall
						var d_side := 0 # 0:+z, 1:-z, 2:+x, 3:-x
						var best_sd := absf(d_loc.z - bz1)
						if absf(d_loc.z - bz0) < best_sd:
							best_sd = absf(d_loc.z - bz0); d_side = 1
						if absf(d_loc.x - bx1) < best_sd:
							best_sd = absf(d_loc.x - bx1); d_side = 2
						if absf(d_loc.x - bx0) < best_sd:
							d_side = 3
						for side_i: int in 4:
							if side_i == d_side:
								continue
							var l_off := Vector3.ZERO
							var w_sz := Vector3.ONE
							if side_i == 0:
								l_off = Vector3(bmx, 0.0, bz1 - wt * 0.5); w_sz = Vector3(cw, wh, wt)
							elif side_i == 1:
								l_off = Vector3(bmx, 0.0, bz0 + wt * 0.5); w_sz = Vector3(cw, wh, wt)
							elif side_i == 2:
								l_off = Vector3(bx1 - wt * 0.5, 0.0, bmz); w_sz = Vector3(wt, wh, cd)
							else:
								l_off = Vector3(bx0 + wt * 0.5, 0.0, bmz); w_sz = Vector3(wt, wh, cd)
							var sw_p := Vector3(rx, 0.0, rz) + rot_b * l_off
							col_boxes.append({"xf": Transform3D(rot_b, Vector3(sw_p.x - cox, wy_mid, sw_p.z - coz)), "size": w_sz, "info": rec_info})
					else:
						var ch := maxf(1.5, c_top - c_bot)
						var c_xf := Transform3D(rot_b, Vector3(c_center_w.x - cox, 0.5 * (c_top + c_bot) - coy, c_center_w.z - coz))
						col_boxes.append({"xf": c_xf, "size": Vector3(cw, ch, cd), "info": rec_info})

				# Collect warm lantern / doorway light points in region metres
				if not is_open_yard:
					var fixtures: Array = lmeta.get("fixtures", [])
					var portals: Array = lmeta.get("portals", [])
					var added_l := 0
					for prt in portals:
						var prd: Dictionary = prt
						if str(prd.get("kind", "")) == "door" and prd.get("pos") is Array and (prd["pos"] as Array).size() >= 3:
							var dp: Array = prd["pos"]
							var out_v := Vector3(float(dp[0]), 0.0, float(dp[2]))
							out_v = out_v.normalized() if out_v.length() > 0.2 else Vector3(0.0, 0.0, 1.0)
							var lw := Vector3(rx, y_top, rz) + rot_b * (Vector3(float(dp[0]), maxf(1.8, float(dp[1]) + 1.5), float(dp[2])) + out_v * 1.15)
							lamp_data.append(lw.x); lamp_data.append(lw.y); lamp_data.append(lw.z)
							lamp_data.append(0.95); lamp_data.append(16.0)
							added_l += 1
							break
					for fx_i in mini(1, fixtures.size()):
						var fxd: Dictionary = fixtures[fx_i]
						var fp: Array = fxd.get("pos", [])
						if fp.size() >= 3:
							var fw_pt := Vector3(rx, y_top, rz) + rot_b * Vector3(float(fp[0]), float(fp[1]), float(fp[2]))
							lamp_data.append(fw_pt.x); lamp_data.append(fw_pt.y); lamp_data.append(fw_pt.z)
							lamp_data.append(clampf(float(fxd.get("amp", 0.85)), 0.4, 1.35))
							lamp_data.append(clampf(float(fxd.get("range", 14.0)), 10.0, 22.0))
							added_l += 1
					if added_l == 0:
						var def_pt := Vector3(rx, y_top, rz) + rot_b * Vector3(0.0, 2.4, bz1 + 1.1)
						lamp_data.append(def_pt.x); lamp_data.append(def_pt.y); lamp_data.append(def_pt.z)
						lamp_data.append(0.85); lamp_data.append(14.5)

				total_bldgs += 1

		for pid in batches:
			var insts: Array = batches[pid]
			var n_inst := insts.size()
			var P: Dictionary = _shared_city.protos[pid]
			var surfs: Array = P.get("surfaces", [])
			var rec_infos: Array = []
			rec_infos.resize(n_inst)
			for i in n_inst:
				rec_infos[i] = (insts[i] as Dictionary)["info"]
			for si in surfs.size():
				var surf: Dictionary = surfs[si]
				var mkey_s := "%s|%d" % [str(pid), si]
				var smesh: ArrayMesh = _proto_mesh_cache.get(mkey_s, null) as ArrayMesh
				if smesh == null:
					smesh = ArrayMesh.new()
					smesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surf["arrays"])
					if surf["material"] != null:
						smesh.surface_set_material(0, surf["material"])
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = smesh
				mm.instance_count = n_inst
				for i in n_inst:
					mm.set_instance_transform(i, (insts[i] as Dictionary)["xf"])
				var mmi := MultiMeshInstance3D.new()
				mmi.name = ("%s_s%d" % [str(pid).replace(":", "_").replace("#", "_v"), si]).validate_node_name()
				mmi.multimesh = mm
				if surf["material"] != null:
					mmi.material_override = surf["material"]
				var non_struct := bool(surf.get("non_structural", false))
				var sname := str(surf.get("name", ""))
				var is_indoor_furn := sname.begins_with("ind_")
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (non_struct or is_indoor_furn) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				var surf_vis := 90.0 if is_indoor_furn else (220.0 if non_struct else g_vis_end)
				if surf_vis > 0.0:
					mmi.visibility_range_end = surf_vis
					mmi.visibility_range_end_margin = minf(260.0, surf_vis * 0.12)
					mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if surf_vis >= 600.0 else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
				mmi.set_meta("krator", {"kit": "village_kit", "proto": pid, "count": n_inst, "label": pid})
				mmi.set_meta("krator_village_records", rec_infos)
				gnode.add_child(mmi)

		if not room_lots.is_empty():
			var rooms := KratorHamletRooms.build(gnode, room_lots, {"origin": Vector3(g_cx, g_cy, g_cz), "collision": with_collision, "footings": false})
			total_rooms += int(rooms.get_meta("rooms", 0))
			total_room_pieces += int(rooms.get_meta("pieces", 0))
			all_room_lots.append_array(room_lots)
		_add_box_multimesh(gnode, "TerraceFootings", _footing_mesh, _footing_mat, footing_xfs, true, g_vis_end)
		_add_box_multimesh(gnode, "AditStone", _footing_mesh, _adit_stone_mat, adit_stone_xfs, true, g_vis_end)
		_add_box_multimesh(gnode, "AditTimbers", _footing_mesh, _adit_wood_mat, adit_wood_xfs, true, g_vis_end)
		_add_box_multimesh(gnode, "AditMouths", _footing_mesh, _adit_dark_mat, adit_dark_xfs, false, g_vis_end)

	# 3. Ground-hugging Village Lanes (`road.gdshader`)
	if not all_lanes.is_empty() and ground_mi != null:
		var lane_mi := _build_lanes_mesh(all_lanes, ground_mi, cox, coy, coz)
		if lane_mi != null:
			root.add_child(lane_mi)

	# 4. Solid Structural Colliders (`StaticBody3D`)
	if with_collision and not col_boxes.is_empty():
		var sb := StaticBody3D.new()
		sb.name = "VillageBodies"
		var shape_infos: Array = []
		shape_infos.resize(col_boxes.size())
		for ci in col_boxes.size():
			var cb_d: Dictionary = col_boxes[ci]
			var cs := CollisionShape3D.new()
			var bsh := BoxShape3D.new()
			bsh.size = cb_d["size"]
			cs.shape = bsh
			cs.transform = cb_d["xf"]
			sb.add_child(cs)
			shape_infos[ci] = cb_d["info"]
		sb.set_meta("krator_village_shapes", shape_infos)
		root.add_child(sb)

	if not lamp_data.is_empty():
		chunk_w.set_meta("village_lamps", lamp_data)
	root.set_meta("door_rig", v_door_rig)
	var opened := KratorHamletRooms.open_doors(v_door_rig, all_room_lots)
	root.set_meta("room_lots", all_room_lots)
	root.set_meta("village_stats", {"settlements": vlist.size(), "buildings": total_bldgs, "footings": total_footings, "doors": (v_door_rig.get("doors", []) as Array).size(),
		"rooms": total_rooms, "room_pieces": total_room_pieces, "doors_open": opened})
	return root


static func _add_box_multimesh(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, xfs: Array, cast_sh: bool, vis_end: float) -> void:
	if xfs.is_empty() or mesh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i] as Transform3D)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	if mat != null:
		mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0:
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_end_margin = 300.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)


static func _build_lanes_mesh(lanes: Array, ground_mi: MeshInstance3D, cox: float, coy: float, coz: float) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var uvxs := [-1.42, -1.0, 0.0, 1.0, 1.42]
	var sub_step := 4.0

	for ln_raw in lanes:
		var ln: Dictionary = ln_raw
		var pts: Array = ln.get("pts", [])
		if pts.size() < 2:
			continue
		var hw := clampf(float(ln.get("w", 6.0)) * 0.44, 1.6, 3.2)
		var sh := 1.15
		var lats := [-hw - sh, -hw, 0.0, hw, hw + sh]
		var rpts: Array = []
		var arc := 0.0
		for si in range(pts.size() - 1):
			var ax := float(pts[si][0]); var az := float(pts[si][1])
			var bx := float(pts[si + 1][0]); var bz := float(pts[si + 1][1])
			var slen := Vector2(bx - ax, bz - az).length()
			if slen < 0.1:
				continue
			var nsub := maxi(1, int(ceil(slen / sub_step)))
			for k in range(nsub + 1):
				if k == 0 and not rpts.is_empty():
					continue
				var t := float(k) / float(nsub)
				rpts.append(Vector3(lerpf(ax, bx, t), arc + slen * t, lerpf(az, bz, t)))
			arc += slen
		var nr := rpts.size()
		if nr < 2:
			continue
		var row_nrms: Array = []
		var deck_y := PackedFloat32Array()
		deck_y.resize(nr)
		var y_lift := float(ln.get("y_lift", 0.088))
		for i in nr:
			var p_prev: Vector3 = rpts[maxi(0, i - 1)]
			var p_next: Vector3 = rpts[mini(nr - 1, i + 1)]
			var tx := p_next.x - p_prev.x
			var tz := p_next.z - p_prev.z
			var tl := sqrt(tx * tx + tz * tz)
			var rn := Vector2(-tz / tl, tx / tl) if tl > 1e-4 else Vector2(1.0, 0.0)
			row_nrms.append(rn)
			var p: Vector3 = rpts[i]
			var ymax := -INF
			for sample_lat in [-hw, -hw * 0.5, 0.0, hw * 0.5, hw]:
				var slat := float(sample_lat)
				var th := _tri_height(ground_mi, p.x + rn.x * slat - cox, p.z + rn.y * slat - coz)
				if is_finite(th):
					ymax = maxf(ymax, th)
			deck_y[i] = (ymax if is_finite(ymax) else 0.0) + y_lift
		for i in range(nr - 1):
			var pa: Vector3 = rpts[i]
			var pb: Vector3 = rpts[i + 1]
			var rna: Vector2 = row_nrms[i]
			var rnb: Vector2 = row_nrms[i + 1]
			var rnm := (rna + rnb).normalized() if (rna + rnb).length() > 1e-4 else rna
			var mx := 0.5 * (pa.x + pb.x)
			var mz := 0.5 * (pa.z + pb.z)
			var mid_max := -INF
			for s_mul in [-1.0, 0.0, 1.0]:
				var thm := _tri_height(ground_mi, mx + rnm.x * hw * float(s_mul) - cox, mz + rnm.y * hw * float(s_mul) - coz)
				if is_finite(thm):
					mid_max = maxf(mid_max, thm)
			if is_finite(mid_max):
				var need := mid_max + (y_lift - 0.01) - 0.5 * (deck_y[i] + deck_y[i + 1])
				if need > 0.0:
					deck_y[i] += need
					deck_y[i + 1] += need

		var base_v := verts.size()
		for i in nr:
			var p2: Vector3 = rpts[i]
			var rn2: Vector2 = row_nrms[i]
			var dy := deck_y[i]
			var v_coord := p2.y / 6.0
			for c in 5:
				var lat := float(lats[c])
				var wx := p2.x + rn2.x * lat - cox
				var wz := p2.z + rn2.y * lat - coz
				var wy := dy
				if c == 1 or c == 3:
					wy = dy - 0.02
				elif c == 0 or c == 4:
					var sh_h := _tri_height(ground_mi, wx, wz)
					wy = (sh_h + 0.02) if is_finite(sh_h) else (dy - 0.08)
				verts.append(Vector3(wx, wy, wz))
				norms.append(Vector3.UP)
				uvs.append(Vector2(float(uvxs[c]), v_coord))
		for i in range(nr - 1):
			var r0 := base_v + i * 5
			var r1 := r0 + 5
			for c in 4:
				# Clockwise seen from above (+Y): matches road.gdshader's cull_back front-face convention
				indices.append_array([r0 + c, r1 + c, r0 + c + 1, r0 + c + 1, r1 + c, r1 + c + 1])

	if verts.is_empty() or indices.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var rmat := ShaderMaterial.new()
	rmat.shader = ROAD_SHADER
	mesh.surface_set_material(0, rmat)
	var mi := MeshInstance3D.new()
	mi.name = "VillageLanes"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
