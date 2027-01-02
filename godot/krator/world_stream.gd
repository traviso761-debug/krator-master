# A krator-world-stream (openworld/<region>/tools/godot_case.py; GODOT-PLAN.md section 8, M7 "one world"): a region's
# ground in chunks and its places, each a krator-world case (core/export) in the region's frame, opened by KratorWorld.
#   KratorWorldStream.open(index_path) -> the node (its meta "index": the index JSON)
#   update(at, load_r, keep_r)   loads every chunk whose box lies within load_r of `at` (x, z: the camera on the ground's
#                                plane) and frees every loaded chunk farther than keep_r (keep_r > load_r: no chunk
#                                flickers in and out at the edge); returns {loaded: [ids], unloaded: [ids]}
#   height_at(x, z)              the ground under (x, z) from a loaded place/chunk, NAN where no loaded chunk covers it
#   open_place(id)               a place's case (a site at 1:1) as its own KratorWorld node, added under "Places"; a place
#                                with an `arcology` (Strongbow's page) or `monastery` (Longsong's page) gets it seated & turned
#   refresh_flora_at(cam_reg)    populates dual-LOD 3D StreamFlora MultiMeshes (lv=2 hero <=240 m, lv=1 mid <=2600 m)
#   chunk_box(id), place(id), road(id)   the index's entries
class_name KratorWorldStream
extends Node3D

const ROAD_SHADER := preload("res://shaders/road.gdshader")
const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const StreamVillages := preload("res://krator/stream_villages.gd")

var index: Dictionary = {}
var dir := ""
var chunks := {}          # id -> Node3D, the loaded ones
var _box := {}            # id -> [x0, z0, x1, z1]
var log: Array = []
var step := 0
var origin := [0.0, 0.0, 0.0]   # the stream's floating origin, the region's metres (doubles)
var rebases := 0
const REBASE := 4000.0
var collide := false
var auto_places := false
# A place's items cut into cells when it opens (krator/cells.gd; GODOT-LOOK-PLAN.md C1): on unless KRATOR_CELLS=0 (an A/B).
# cells_px is the size in pixels an item with no range of its own is culled at (the light rig's tier sets it);
# cells_max_nodes the new nodes each of a place's item lists may make (heaviest items first)
var cells := OS.get_environment("KRATOR_CELLS") != "0"
var cells_px := 4.0
var cells_max_nodes := KratorCells.MAX_NODES
var cell_stats := {}      # place id -> {place | monastery | arcology: KratorCells.split_items' report}, while it is open
# The ground's occluders (krator/occluders.gd; GODOT-LOOK-PLAN.md C6): a conservative one under each chunk's and place's
# terrain, made when it is built, for a viewport with occlusion culling on. Off unless the look has occlusion culling
# on (krator/look.gd apply_stream: the low and high tiers) or KRATOR_OCCLUDERS=1; KRATOR_OCCLUDERS=0 leaves them out
# whatever the look says
var occluders := OS.get_environment("KRATOR_OCCLUDERS") == "1"
# L4: indoor surfaces take the room's light as their own ambient (krator/kinteriors_light.gd set_room_ambient), by the look
var room_ambient := false
var occluder_stats := {"nodes": 0, "tris": 0}
var places_open := {}     # id -> Node3D
signal rebased(delta: Vector3)

# Streamed 3D flora prototype library & per-chunk / outer-place placement tables
var flora_enabled := true
var _flora_lib_ready := false
var _flora_protos := {}       # pkey ("0|2|1|2") -> {"H": float, "crown_r": float, "parts": Array}
var _chunk_flora := {}        # id -> {"origin": Array, "keys": Array, "data": PackedFloat32Array, "box": Array}
var _place_flora := {}        # pid -> {"origin": Array, "keys": Array, "data": PackedFloat32Array, "box": Array}
var _stream_flora_root: Node3D = null
var _stream_flora_pools := {} # pkey -> Array[MultiMeshInstance3D]
var _last_flora_cam := Vector3(INF, INF, INF)
var trees_near := 0           # trees of 4 m and over within 30 m of the camera at the last flora refresh (krator/kair.gd: leaves fall there)
# The wild forest's pools by distance (GODOT-LOOK-PLAN.md C7, C8). A pool is one node a prototype's part, and its trees
# stand all round the camera, so the engine's own choice of a level of detail (by the distance to the node's box) is
# always the full mesh: 26 to 30 M triangles at the outlying villages. With flora_lod_px over 0 a prototype's trees are
# split by distance into bands, and each band's pool draws the mesh's far twin (KratorCook.far_mesh): the coarsest level
# of detail whose error is under flora_lod_px pixels at the band's near edge. The levels are the cook's (krator/cook.gd);
# without them a far twin is the mesh itself. KratorLook.apply_stream sets it from the tier's lod_px.
var flora_lod_px := 0.0
var flora_impostors := false
var flora_band_stats := {"pools": 0, "nodes": 0, "bands": {}}
const FLORA_BANDS := [60.0, 140.0]      # metres: where a hero tree's pool changes band
const FLORA_PX_M := 0.00107             # metres a pixel covers per metre of distance: 2 tan(30 deg) / 1080
var _road_hash_ready := false
var _road_hash := {}          # cell_key -> PackedFloat32Array of [ax, az, vx, vz, inv_l2, r2, ...]
var _built_hash_key := ""
var _built_vols := []         # Array of [x, z, r2] for village footprints & arcology
var _built_hash := {}         # cell_key -> PackedFloat32Array of [bx, bz, r2, ...]
var _place_by_id := {}        # id -> place Dictionary
var _place_box := {}          # id -> PackedFloat64Array([bx0, bz0, bx1, bz1])
var _mon_specs := []          # Array of Monastery Dictionaries
var _last_gnrm := Vector3.UP
var _grass: KratorWorldGrass = null
var stream_villages = null
var villages_enabled := true
static var _srgb_lut := PackedFloat32Array()

# Off-thread dynamic grass & flora builders (reaped in poll() with zero main-thread stalls)
var _grass_task := -1
var _grass_snap := {}
var _grass_cam := Vector3.ZERO
var _grass_want_plume := false
var _grass_want_dress := false
var _grass_res := {}
var _grass_queued_cam := Vector3.ZERO
var _grass_has_queued := false

var _flora_task := -1
var _flora_snap := {}
var _flora_cam := Vector3.ZERO
var _flora_hero_r := 420.0
var _flora_mid_r := 3400.0

static func default_flora_mid_r() -> float:
	return 2800.0 if OS.get_cmdline_user_args().has("--old-tree-lod") else 3400.0
var _flora_res := {}
var _flora_queued_cam := Vector3.ZERO
var _flora_has_queued := false
var _flora_upload_queue: Array = []
var _flora_upload_origin := [0.0, 0.0, 0.0]
var _flora_upload_used := {}


static func open(path: String) -> KratorWorldStream:
	var s := KratorWorldStream.new()
	s.name = "WorldStream"
	s.dir = path.get_base_dir()
	var d = KData.read_json(path)
	if d is Dictionary and d.get("format") == "krator-world-stream":
		s.index = d
		for c in d["chunk"]["list"]:
			s._box[c["id"]] = c["box"]
		for p_entry in d.get("places", []):
			if p_entry is Dictionary and p_entry.has("id"):
				var pid_s := str(p_entry["id"])
				s._place_by_id[pid_s] = p_entry
				if p_entry.get("box") is Array and (p_entry["box"] as Array).size() >= 4:
					var pb: Array = p_entry["box"]
					s._place_box[pid_s] = PackedFloat64Array([float(pb[0]), float(pb[1]), float(pb[2]), float(pb[3])])
	s.set_meta("index", s.index)
	s.set_meta("log", s.log)
	KratorGroundLayers.ensure_s4()
	KratorGroundLayers.bind_horizon(s.dir, s.index)
	KratorWeather.set_origin(s.origin)
	s.stream_villages = StreamVillages.open_for_stream(s.dir, s.index, s._box)
	var p := Node3D.new()
	p.name = "Places"
	s.add_child(p)
	var sf := Node3D.new()
	sf.name = "StreamFlora"
	s.add_child(sf)
	s._stream_flora_root = sf
	s._grass = KratorWorldGrass.new()
	s.add_child(s._grass)
	return s


func chunk_box(id: String) -> Array:
	return _box.get(id, [])


static func box_dist(b: Array, x: float, z: float) -> float:
	var dx := maxf(maxf(float(b[0]) - x, 0.0), x - float(b[2]))
	var dz := maxf(maxf(float(b[1]) - z, 0.0), z - float(b[3]))
	return sqrt(dx * dx + dz * dz)


func local(x: float, y: float, z: float) -> Vector3:
	return Vector3(x - origin[0], y - origin[1], z - origin[2])


func region(v: Vector3) -> Array:
	return [float(v.x) + origin[0], float(v.y) + origin[1], float(v.z) + origin[2]]


func _seat(w: Node3D) -> void:
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	w.position = Vector3(float(o[0]) - origin[0], float(o[1]) - origin[1], float(o[2]) - origin[2])


func rebase(x: float, z: float) -> void:
	var was: Array = origin.duplicate()
	origin = [roundf(x), 0.0, roundf(z)]
	KratorWeather.set_origin(origin)   # world-space noise stays on the world (shaders/lib/weather.gdshaderinc)
	if is_inside_tree():
		KSeaFFT.set_origin_all(get_tree(), origin)   # the FFT sea's waves too (krator/water_fx/ksea_fft.gd)
	var delta := Vector3(float(was[0]) - origin[0], float(was[1]) - origin[1], float(was[2]) - origin[2])
	for id in chunks:
		_seat(chunks[id])
	for p in get_node("Places").get_children():
		_seat(p)
	for pkey in _stream_flora_pools:
		var mms: Array = _stream_flora_pools[pkey]
		if mms.is_empty():
			continue
		var mm0: MultiMesh = (mms[0] as MultiMeshInstance3D).multimesh
		if mm0 == null or mm0.instance_count <= 0:
			continue
		var stride := 12 + (4 if mm0.use_colors else 0) + (4 if mm0.use_custom_data else 0)
		var buf := mm0.buffer
		for i in mm0.instance_count:
			buf[i * stride + 3] += delta.x
			buf[i * stride + 7] += delta.y
			buf[i * stride + 11] += delta.z
		for mi in mms:
			(mi as MultiMeshInstance3D).multimesh.buffer = buf
	if _grass != null:
		for gmmi_v in _grass.rings():
			var gmmi := gmmi_v as MultiMeshInstance3D
			if gmmi != null and gmmi.multimesh != null and gmmi.multimesh.instance_count > 0:
				var gmm := gmmi.multimesh
				var gbuf := gmm.buffer
				for gi in gmm.instance_count:
					var go := gi * 16
					gbuf[go + 3] += delta.x
					gbuf[go + 7] += delta.y
					gbuf[go + 11] += delta.z
				gmm.buffer = gbuf
		_grass.sync_origin(origin)
	rebases += 1
	rebased.emit(delta)


func update(at: Vector2, load_r: float, keep_r: float) -> Dictionary:
	if absf(at.x - origin[0]) > REBASE or absf(at.y - origin[2]) > REBASE:
		rebase(at.x, at.y)
	var loaded := []
	var unloaded := []
	var chunk_cands: Array = []
	for id in _box:
		var d := box_dist(_box[id], at.x, at.y)
		if d <= load_r and not chunks.has(id) and not pending.has(id):
			chunk_cands.append([d, id])
		elif d > keep_r:
			if chunks.has(id):
				var n: Node3D = chunks[id]
				chunks.erase(id)
				_chunk_flora.erase(id)
				remove_child(n)
				n.free()
				unloaded.append(id)
			_dequeue(id)
	chunk_cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for cc: Array in chunk_cands:
		var id_c := str(cc[1])
		if villages_enabled and stream_villages != null and stream_villages.has_chunk_villages(id_c):
			StreamVillages.ensure_kit_ready("xanadu")
		if threaded:
			_enqueue("chunk", id_c)
		else:
			_attach("chunk", id_c, _build_chunk(id_c))
			loaded.append(id_c)
	if auto_places:
		var csz := float(index["chunk"]["size"])
		var place_cands: Array = []
		for p in index.get("places", []):
			var pid: String = p["id"]
			var d := box_dist(p["box"], at.x, at.y)
			if d <= load_r + csz and not places_open.has(pid) and not pending.has(pid):
				place_cands.append([d, pid])
			elif d > keep_r + csz:
				if places_open.has(pid):
					var n: Node3D = places_open[pid]
					places_open.erase(pid)
					_place_flora.erase(pid)
					cell_stats.erase(pid)
					n.get_parent().remove_child(n)
					n.free()
					unloaded.append(pid)
				_dequeue(pid)
		place_cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		for pc: Array in place_cands:
			var pid_c := str(pc[1])
			if threaded:
				_enqueue("place", pid_c)
			else:
				_attach("place", pid_c, _build_place(pid_c))
				loaded.append(pid_c)
	poll()
	if (not loaded.is_empty() or not unloaded.is_empty()) and is_finite(_last_flora_cam.x):
		if threaded:
			request_flora_async(_last_flora_cam)
		else:
			refresh_flora_at(_last_flora_cam)
	elif not loaded.is_empty() and not is_finite(_last_flora_cam.x):
		var gh := height_at(at.x, at.y)
		if is_finite(gh):
			refresh_flora_at(Vector3(at.x, gh + 2.0, at.y))
	log.append({"step": step, "at": [at.x, at.y], "loaded": loaded, "unloaded": unloaded, "held": chunks.keys(), "origin": origin.duplicate()})
	step += 1
	return {"loaded": loaded, "unloaded": unloaded}


func _exit_tree() -> void:
	preload("res://krator/kworkers.gd").request_cancel()
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
		if _built != null:
			_built.free()
			_built = null
	if _grass_task >= 0:
		preload("res://krator/kworkers.gd").join(_grass_task)
		_grass_task = -1
	if _flora_task >= 0:
		preload("res://krator/kworkers.gd").join(_flora_task)
		_flora_task = -1


# ---------------------------------------------------------------- loading off the main thread (M8)
var threaded := false
var pending := {}        # id -> true: queued or building
var events: Array = []   # [{id, kind, build_ms, attach_ms}]
var _queue: Array = []   # [[kind, id]]
var _task := -1
var _job: Array = []
var _built: Node3D = null
var _build_ms := 0.0


func _enqueue(kind: String, id: String) -> void:
	pending[id] = true
	_queue.append([kind, id])


func _dequeue(id: String) -> void:
	for i in range(_queue.size() - 1, -1, -1):
		if _queue[i][1] == id:
			_queue.remove_at(i)
			pending.erase(id)


func poll() -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		var t0 := Time.get_ticks_usec()
		_attach(_job[0], _job[1], _built)
		events.append({"id": _job[1], "kind": _job[0], "build_ms": _build_ms, "attach_ms": (Time.get_ticks_usec() - t0) / 1000.0})
		_built = null
		if is_finite(_last_flora_cam.x):
			if threaded:
				request_flora_async(_last_flora_cam)
			else:
				refresh_flora_at(_last_flora_cam)
	if _task < 0 and not _queue.is_empty():
		_job = _queue.pop_front()
		KratorWorld.hold_parts()
		_task = WorkerThreadPool.add_task(_run_job, false, "krator stream: " + str(_job[1]))

	if _grass_task >= 0 and WorkerThreadPool.is_task_completed(_grass_task):
		WorkerThreadPool.wait_for_task_completion(_grass_task)
		_grass_task = -1
		if _grass != null and flora_enabled and _grass.enabled and not _grass_res.is_empty():
			var rm_now := monastery_room_at(_grass_cam, 0.35)
			if rm_now.is_empty():
				_grass.apply_built_result(_grass_res, origin)
			else:
				_grass.clear_all()
		_grass_res = {}
		if _grass_has_queued:
			var qcam := _grass_queued_cam
			_grass_has_queued = false
			request_grass_async(qcam)

	if _flora_task >= 0 and WorkerThreadPool.is_task_completed(_flora_task):
		WorkerThreadPool.wait_for_task_completion(_flora_task)
		_flora_task = -1
		if flora_enabled and _stream_flora_root != null and not _flora_res.is_empty():
			trees_near = int(_flora_res.get("trees_near", 0))
			_flora_upload_origin = _flora_res.get("origin", origin.duplicate())
			_flora_upload_used = _flora_res.get("used", {})
			_flora_upload_queue = (_flora_res.get("uploads", []) as Array).duplicate()
			_flora_upload_queue.append(["__prune__", _flora_res.get("active_pools", 0), _flora_res.get("band_n", {})])
		_flora_res = {}
		if _flora_has_queued and _flora_upload_queue.is_empty():
			var fq := _flora_queued_cam
			_flora_has_queued = false
			request_flora_async(fq)

	if not _flora_upload_queue.is_empty():
		_drain_flora_uploads(14)
		if _flora_upload_queue.is_empty() and _flora_has_queued and _flora_task < 0:
			var fq2 := _flora_queued_cam
			_flora_has_queued = false
			request_flora_async(fq2)


func busy() -> bool:
	return _task >= 0 or not _queue.is_empty()


func _run_job() -> void:
	var t0 := Time.get_ticks_usec()
	_built = _build_chunk(_job[1]) if _job[0] == "chunk" else _build_place(_job[1])
	_build_ms = (Time.get_ticks_usec() - t0) / 1000.0


func _load_flora_table(f_path: String, fallback_box: Array, ground_mi: MeshInstance3D = null, case_origin: Array = [0.0, 0.0, 0.0]) -> Dictionary:
	if not FileAccess.file_exists(f_path):
		return {}
	var fd = KData.read_json(f_path)
	if not (fd is Dictionary) or fd.get("format") != "krator-chunk-flora" or not (fd.get("data") is Dictionary):
		return {}
	var fbox: Array = fd.get("box", fallback_box)
	var fo: Array = fd.get("origin", [0.0, 0.0, 0.0])
	var fox := float(fo[0])
	var foz := float(fo[2])
	var bx0 := float(fbox[0])
	var bz0 := float(fbox[1])
	var span_x := maxf(1.0, float(fbox[2]) - bx0)
	var span_z := maxf(1.0, float(fbox[3]) - bz0)
	var cox := float(case_origin[0])
	var coy := float(case_origin[1])
	var coz := float(case_origin[2])
	var data_dict: Dictionary = fd["data"]
	var dtype := str(data_dict.get("type", "Float32Array"))
	var D := PackedFloat32Array()
	var cnt := int(fd.get("count", 0))
	if dtype == "Uint16Array":
		var raw := KData.raw(data_dict)
		if cnt <= 0:
			cnt = raw.size() / 8
		D.resize(cnt * 6)
		for i in cnt:
			var b8 := i * 8
			var rx := bx0 + (float(raw.decode_u16(b8)) / 65535.0) * span_x
			var rz := bz0 + (float(raw.decode_u16(b8 + 2)) / 65535.0) * span_z
			var rot := (float(raw.decode_u16(b8 + 4)) / 65535.0) * TAU
			var u3 := raw.decode_u16(b8 + 6)
			var ht := float((u3 >> 8) & 0xFF) / 2.5
			var ki := float(u3 & 0xFF)
			var ry := 0.0
			if ground_mi != null:
				var th := terrain_tri_height(ground_mi, rx - cox, rz - coz)
				ry = (th + coy - 0.25) if is_finite(th) else 0.0
			var o6 := i * 6
			D[o6] = rx - fox
			D[o6 + 1] = ry
			D[o6 + 2] = rz - foz
			D[o6 + 3] = rot
			D[o6 + 4] = ht
			var clear_shrine := Vector2(rx - (-153994.8), rz - (-26319.5)).length_squared() < 23.04
			D[o6 + 5] = -1.0 if (clear_shrine or (stream_villages != null and not stream_villages.is_clear(rx, rz, 1.5))) else ki
	else:
		D = KData.floats(data_dict)
		cnt = D.size() / 6
		if ground_mi != null:
			for i in cnt:
				var o6 := i * 6
				var rx := fox + D[o6]
				var rz := foz + D[o6 + 2]
				var th := terrain_tri_height(ground_mi, rx - cox, rz - coz)
				if is_finite(th):
					D[o6 + 1] = th + coy - 0.25
				if Vector2(rx - (-153994.8), rz - (-26319.5)).length_squared() < 23.04 or (stream_villages != null and not stream_villages.is_clear(rx, rz, 1.5)):
					D[o6 + 5] = -1.0
	var sub_n := int(fd.get("subN", 0))
	var offs := PackedInt32Array()
	if sub_n > 0 and fd.get("cellOffsets") is Array:
		var raw_offs: Array = fd["cellOffsets"]
		offs.resize(raw_offs.size())
		for k in raw_offs.size():
			offs[k] = int(raw_offs[k])
	return {
		"origin": fo,
		"keys": fd.get("keys", []),
		"data": D,
		"count": cnt,
		"box": fbox,
		"sub_n": sub_n,
		"offs": offs,
		"covered": str(fd.get("covered", ""))
	}


func _build_chunk(id: String) -> Node3D:
	var cpath := _case(id)
	var path := dir + "/" + cpath + "/world.json"
	var w := KratorWorld.build(path)
	w.name = "Chunk_" + id
	w.set_meta("case_path", path)
	var cbox: Array = _box[id]
	_hole(w, cbox)
	_upgrade_place_bridges(w)
	_build_roads(w, cbox, false)
	if villages_enabled and stream_villages != null and stream_villages.has_chunk_villages(id):
		var vnode: Node3D = stream_villages.build_chunk_node(id, w, collide)
		if vnode != null:
			w.add_child(vnode)
	var cg := (w.get_meta("ground", null) if w.has_meta("ground") else null) as MeshInstance3D
	var co: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var ft := _load_flora_table(dir + "/" + cpath + "/flora.json", cbox, cg, co)
	if not ft.is_empty():
		w.set_meta("chunk_flora", ft)
	if collide:
		collide_case(w)
	_occlude(w)
	return w


func _build_place(id: String) -> Node3D:
	var p := place(id)
	if p.is_empty():
		return null
	var pcase := str(p["case"])
	var w := KratorWorld.build(dir + "/" + pcase + "/world.json")
	w.name = "Place_" + id
	stitches += _stitch(w)
	var mon_node: Node3D = null
	if p.get("monastery") is Dictionary:
		var M: Dictionary = p["monastery"]
		if FileAccess.file_exists(dir + "/" + str(M.get("case", "")) + "/world.json"):
			mon_node = monastery(p, w)
			_hole_place_under_monastery(w, M)
	if stream_villages != null and not stream_villages.in_place_villages_in_box(p["box"]).is_empty():
		_hide_legacy_village_lane_buckets(w)
	_upgrade_place_bridges(w)
	_upgrade_oidong_lattice_trees(w, false)
	if id == "sq80bzd7ep":
		_build_oidong_wayside_shrine(w)
	_build_roads(w, p["box"], true)
	if p.get("arcology") is Dictionary:
		if FileAccess.file_exists(dir + "/" + str(p["arcology"].get("case", "")) + "/world.json"):
			w.add_child(arcology(p, w))
	if mon_node != null:
		w.add_child(mon_node)
	if cells:
		w.set_meta("krator_cells", _cut_cells(w))   # _attach files it under cell_stats on the main thread
	for wn in ["", "Monastery", "Arcology"]:   # after the grounds were stitched, blended and holed
		_occlude(w if wn == "" else w.get_node_or_null(wn))
	var pg := (w.get_meta("ground", null) if w.has_meta("ground") else null) as MeshInstance3D
	var po: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var ft := _load_flora_table(dir + "/" + pcase + "/flora.json", p["box"], pg, po)
	if not ft.is_empty():
		w.set_meta("place_flora", ft)
	if collide:
		collide_case(w)
		if w.get_node_or_null("Arcology"):
			collide_case(w.get_node("Arcology"))
		if w.get_node_or_null("Monastery"):
			collide_case(w.get_node("Monastery"))
	return w


# a world's ground gets its occluder (krator/occluders.gd)
func _occlude(w: Node) -> void:
	if not occluders or w == null:
		return
	var r := KratorOccluders.terrain(KratorOccluders.ground_of(w))
	if r["node"] != null:
		occluder_stats["nodes"] += 1
		occluder_stats["tris"] += int(r["tris"])


# A place's items, and its monastery's and arcology's, cut into cells (krator/cells.gd): each then culls by the frustum,
# by its own range and by each of the sun's shadow splits. The monastery's cells are slabs a storey high, and those on
# the indoor layer join the interior state's node list, so the sun mask still finds them. Returns a report a world.
func _cut_cells(w: Node3D) -> Dictionary:
	var out := {}
	for wn in ["", "Monastery", "Arcology"]:
		var sub: Node = w if wn == "" else w.get_node_or_null(wn)
		if sub == null:
			continue
		var items := sub.get_node_or_null("Items")
		if items == null:
			continue
		var opts := {"px": cells_px, "max_nodes": cells_max_nodes}
		if wn == "Monastery":
			opts["y_cell"] = 12.0
			for ic in items.get_children():
				var immi := ic as MultiMeshInstance3D
				if immi != null and immi.multimesh != null:
					if immi.has_meta("furn_pts"):
						immi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						# Clear premature whole-Monastery range before cell splitting; uncut MultiMeshes span 300+ m!
						immi.visibility_range_end = 0.0
					else:
						var irad := KratorCells.item_radius(immi.multimesh)
						if (immi.visibility_range_end > 0.0 and immi.visibility_range_end < 165.0) or irad < 1.5:
							immi.visibility_range_end = maxf(immi.visibility_range_end, 185.0)
		var rep := KratorCells.split_items(items, opts)
		if wn == "Monastery":
			for ic2 in items.get_children():
				var immi2 := ic2 as MultiMeshInstance3D
				if immi2 != null:
					if immi2.has_meta("furn_pts"):
						immi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						if immi2.has_meta("krator_cell"):
							if immi2.visibility_range_end <= 0.0 or immi2.visibility_range_end > 115.0:
								immi2.visibility_range_end = 115.0
						else:
							immi2.visibility_range_end = 0.0
					elif not immi2.has_meta("krator_cell") and immi2.visibility_range_end > 0.0 and immi2.visibility_range_end < 320.0:
						immi2.visibility_range_end = 320.0
		if wn == "Monastery" and sub.has_meta("stage7_interiors"):
			var st: Dictionary = sub.get_meta("stage7_interiors")
			var known: Array = st.get("nodes", [])
			for nd in rep["new_nodes"]:
				if (nd as VisualInstance3D).layers == KInteriorsLight.INDOOR_LAYER:
					known.append(nd)
			st["nodes"] = known
		rep.erase("new_nodes")
		out["place" if wn == "" else wn.to_lower()] = rep
	return out


# Exact triangle height on a KData._grid Terrain MeshInstance3D (matching cell diagonal (0,0)-(1,0)-(0,1) vs (1,0)-(1,1)-(0,1))
static func terrain_tri_height(mi: MeshInstance3D, lx: float, lz: float) -> float:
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


func tri_height_at(x: float, z: float) -> float:
	var pid := place_covering(x, z)
	if pid != "":
		var pw: Node3D = places_open[pid]
		var mon := pw.get_node_or_null("Monastery")
		if mon != null and mon.has_meta("monastery"):
			var mh := _monastery_height_at(mon, x, z)
			if is_finite(mh):
				return mh
		var pg := (pw.get_meta("ground", null) if pw.has_meta("ground") else null) as MeshInstance3D
		if pg != null:
			var po: Array = pw.get_meta("origin", [0.0, 0.0, 0.0])
			var ph := terrain_tri_height(pg, x - float(po[0]), z - float(po[2])) + float(po[1])
			if is_finite(ph):
				return ph
	var id := covering(x, z)
	if id == "":
		return NAN
	var w: Node3D = chunks[id]
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var cg := (w.get_meta("ground", null) if w.has_meta("ground") else null) as MeshInstance3D
	return terrain_tri_height(cg, x - float(o[0]), z - float(o[2])) + float(o[1])


var stitches := 0
func _stitch(w: Node3D) -> int:
	var mi := (w.get_meta("ground") if w.has_meta("ground") else null) as MeshInstance3D
	if mi == null or not mi.has_meta("grid"):
		return 0
	var g: Dictionary = mi.get_meta("grid")
	var nx: int = int(g["nx"])
	var nz: int = int(g["nz"])
	var step_m := float(g["step"])
	var x0 := float(g["x0"])
	var z0 := float(g["z0"])
	var lat := float(index["chunk"]["step"])
	var r := int(roundf(lat / step_m))
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var gx0: float = x0 + float(o[0])
	var gz0: float = z0 + float(o[2])
	var x_off := absf(fposmod(gx0, lat)) > 0.01 and absf(fposmod(gx0, lat) - lat) > 0.01
	var z_off := absf(fposmod(gz0, lat)) > 0.01 and absf(fposmod(gz0, lat) - lat) > 0.01
	if r < 2 or (nx - 1) % r != 0 or (nz - 1) % r != 0 or x_off or z_off:
		return 0
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var h_arr: PackedFloat32Array = (g["h"] as PackedFloat32Array).duplicate()
	var v_at := PackedInt32Array()
	v_at.resize(nx * nz)
	v_at.fill(-1)
	for vi in V.size():
		var gi := int(roundf((V[vi].x - x0) / step_m))
		var gj := int(roundf((V[vi].z - z0) / step_m))
		if gi >= 0 and gi < nx and gj >= 0 and gj < nz:
			v_at[gj * nx + gi] = vi
	var moved := 0
	var top := []
	var bot := []
	for i in nx:
		top.append([v_at[i], i, 0])
		bot.append([v_at[(nz - 1) * nx + i], i, nz - 1])
	var lef := []
	var rig := []
	for j in nz:
		lef.append([v_at[j * nx], 0, j])
		rig.append([v_at[j * nx + nx - 1], nx - 1, j])
	for edge in [top, bot, lef, rig]:
		for k in edge.size():
			if k % r == 0:
				continue
			var entry: Array = edge[k]
			var vk: int = int(entry[0])
			var va: int = int(edge[k - k % r][0])
			var vb: int = int(edge[k - k % r + r][0])
			if vk < 0 or va < 0 or vb < 0:
				continue
			var v: Vector3 = V[vk]
			v.y = lerpf(V[va].y, V[vb].y, float(k % r) / float(r))
			V[vk] = v
			h_arr[int(entry[2]) * nx + int(entry[1])] = v.y
			moved += 1
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_TANGENT] = null
	var mat := mi.mesh.surface_get_material(0)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	mi.mesh = m
	mi.set_meta("stitched_h", h_arr)
	mi.set_meta("stitched", moved)
	return moved


func _attach(kind: String, id: String, w: Node3D) -> void:
	pending.erase(id)
	if w == null:
		return
	_seat(w)
	if kind == "chunk":
		if chunks.has(id):
			w.free()
			return
		add_child(w)
		chunks[id] = w
		if w.has_meta("chunk_flora"):
			_chunk_flora[id] = w.get_meta("chunk_flora")
	else:
		if places_open.has(id):
			w.free()
			return
		get_node("Places").add_child(w)
		places_open[id] = w
		KratorCook.flush()
		if w.has_meta("place_flora"):
			_place_flora[id] = w.get_meta("place_flora")
		if w.has_meta("krator_cells"):
			cell_stats[id] = w.get_meta("krator_cells")


func _case(id: String) -> String:
	for c in index["chunk"]["list"]:
		if c["id"] == id:
			return c["case"]
	return ""


func covering(x: float, z: float) -> String:
	for id in chunks:
		var b: Array = _box[id]
		if x >= float(b[0]) and x <= float(b[2]) and z >= float(b[1]) and z <= float(b[3]):
			return id
	return ""


func place_covering(x: float, z: float) -> String:
	for pid in places_open:
		var ps := str(pid)
		if _place_box.has(ps):
			var pb: PackedFloat64Array = _place_box[ps]
			if x >= pb[0] and x <= pb[2] and z >= pb[1] and z <= pb[3]:
				return ps
		else:
			var p := place(ps)
			if p.get("box") is Array:
				var b: Array = p["box"]
				if x >= float(b[0]) and x <= float(b[2]) and z >= float(b[1]) and z <= float(b[3]):
					return ps
	return ""


static func _monastery_local_static(M: Dictionary, x: float, z: float) -> Vector2:
	var at: Array = M["at"]
	var ry := float(M.get("ry", 0.0))
	var dx := x - float(at[0])
	var dz := z - float(at[2])
	var c := cos(-ry)
	var s := sin(-ry)
	return Vector2(dx * c + dz * s, -dx * s + dz * c)


func _monastery_local(M: Dictionary, x: float, z: float) -> Vector2:
	return _monastery_local_static(M, x, z)


func _monastery_height_at(mon: Node3D, x: float, z: float) -> float:
	var M: Dictionary = mon.get_meta("monastery", {})
	var mbox: Array = M.get("box", [])
	if mbox.size() < 4:
		return NAN
	var lp := _monastery_local(M, x, z)
	var inset := 16.0
	if lp.x < float(mbox[0]) + inset or lp.x > float(mbox[2]) - inset or lp.y < float(mbox[1]) + inset or lp.y > float(mbox[3]) - inset:
		return NAN
	var mg: Node3D = mon.get_meta("ground", null) if mon.has_meta("ground") else null
	if mg == null:
		return NAN
	var mo: Array = mon.get_meta("origin", [0.0, 0.0, 0.0])
	var h := KData.height_at(mg, lp.x - float(mo[0]), lp.y - float(mo[2])) + float(mo[1])
	if not is_finite(h):
		return NAN
	var at: Array = M["at"]
	return h + float(at[1])


func height_at(x: float, z: float) -> float:
	var pid := place_covering(x, z)
	if pid != "":
		var pw: Node3D = places_open[pid]
		var mon := pw.get_node_or_null("Monastery")
		if mon != null and mon.has_meta("monastery"):
			var mh := _monastery_height_at(mon, x, z)
			if is_finite(mh):
				return mh
		var pg = pw.get_meta("ground", null) if pw.has_meta("ground") else null
		if pg != null:
			var po: Array = pw.get_meta("origin", [0.0, 0.0, 0.0])
			var ph := KData.height_at(pg, x - float(po[0]), z - float(po[2])) + float(po[1])
			if is_finite(ph):
				return ph
	var id := covering(x, z)
	if id == "":
		return NAN
	var w: Node3D = chunks[id]
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	return KData.height_at(w.get_meta("ground", null), x - float(o[0]), z - float(o[2])) + float(o[1])


func place(id: String) -> Dictionary:
	if _place_by_id.has(id):
		return _place_by_id[id]
	for p in index.get("places", []):
		if p["id"] == id:
			return p
	return {}


func road(id: String) -> Dictionary:
	for r in index.get("roads", []):
		if r["id"] == id:
			return r
	return {}


func open_place(id: String) -> Node3D:
	var w := _build_place(id)
	if w == null:
		return null
	_seat(w)
	get_node("Places").add_child(w)
	places_open[id] = w
	KratorCook.flush()   # the cook's stat index, if this place put anything new in it
	if w.has_meta("place_flora"):
		_place_flora[id] = w.get_meta("place_flora")
	return w


# Drop chunk triangles whose 3 vertices fall within any place box (with 0.5 m tolerance against float32 step rounding on 64 m lines)
func _hole(w: Node3D, cbox: Array) -> void:
	var boxes := []
	for p in index.get("places", []):
		var b: Array = p["box"]
		if float(b[0]) < float(cbox[2]) and float(b[2]) > float(cbox[0]) and float(b[1]) < float(cbox[3]) and float(b[3]) > float(cbox[1]):
			boxes.append(b)
	var mi := (w.get_meta("ground") if w.has_meta("ground") else null) as MeshInstance3D
	if boxes.is_empty() or mi == null:
		return
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var inside := func(v: Vector3) -> bool:
		var x: float = float(v.x) + float(o[0])
		var z: float = float(v.z) + float(o[2])
		for b in boxes:
			if x >= float(b[0]) - 0.5 and x <= float(b[2]) + 0.5 and z >= float(b[1]) - 0.5 and z <= float(b[3]) + 0.5:
				return true
		return false
	var keep := PackedInt32Array()
	var dropped := 0
	for t in range(0, I.size(), 3):
		if inside.call(V[I[t]]) and inside.call(V[I[t + 1]]) and inside.call(V[I[t + 2]]):
			dropped += 1
			continue
		keep.append(I[t]); keep.append(I[t + 1]); keep.append(I[t + 2])
	if dropped == 0:
		return
	arr[Mesh.ARRAY_INDEX] = keep
	arr[Mesh.ARRAY_TANGENT] = null
	var mat := mi.mesh.surface_get_material(0)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	mi.mesh = m
	mi.set_meta("holes", {"places": boxes.size(), "triangles_dropped": dropped})


static func _hide_legacy_village_lane_buckets(w: Node3D) -> void:
	var bk := w.get_node_or_null("Buckets")
	if bk == null:
		return
	var lane_mats := {}
	var wdict: Dictionary = w.get_meta("world", {}) if w.has_meta("world") else {}
	for m_raw in wdict.get("materials", []):
		if m_raw is Dictionary:
			var md: Dictionary = m_raw
			if str(md.get("family", "")) == "MeshLambertMaterial" and str(md.get("colour", "")).to_lower() == "#9a8a6c" and not bool(md.get("vertexColours", false)):
				lane_mats[str(md.get("id", ""))] = true
	if lane_mats.is_empty():
		return
	for ch in bk.get_children():
		if ch is MeshInstance3D:
			var km: Dictionary = ch.get_meta("krator", {}) if ch.has_meta("krator") else {}
			if str(km.get("label", "")).begins_with("village ") and lane_mats.has(str(km.get("material", ""))):
				(ch as MeshInstance3D).visible = false


static func _seg_clears_records(ax: float, az: float, bx: float, bz: float, recs: Array) -> bool:
	var ex := bx - ax
	var ez := bz - az
	var l2 := ex * ex + ez * ez
	var inv_l2 := (1.0 / l2) if l2 > 1e-4 else 0.0
	for r_raw in recs:
		if not (r_raw is Dictionary):
			continue
		var r: Dictionary = r_raw
		var rx := float(r.get("x", 0.0))
		var rz := float(r.get("z", 0.0))
		var rw := float(r.get("w", 12.0))
		var rd := float(r.get("d", 12.0))
		var t := clampf(((rx - ax) * ex + (rz - az) * ez) * inv_l2, 0.0, 1.0)
		var dx := rx - (ax + ex * t)
		var dz := rz - (az + ez * t)
		var need := 0.5 * sqrt(rw * rw + rd * rd) + 2.0
		if dx * dx + dz * dz < need * need:
			return false
	return true


func _place_village_roads_for_box(box: Array, base_roads: Array, has_special_hub: bool) -> Array:
	var extra: Array = []
	if stream_villages == null or box.size() < 4:
		return extra
	var pvils: Array = stream_villages.in_place_villages_in_box(box)
	if pvils.is_empty():
		return extra
	var tips: Array = []
	var all_recs: Array = []
	for v_raw in pvils:
		var V: Dictionary = v_raw
		var center := Vector2(float(V.get("x", 0.0)), float(V.get("z", 0.0)))
		for r_rec in V.get("records", []):
			all_recs.append(r_rec)
		for raw_ln in V.get("lanes", []):
			if raw_ln is Dictionary:
				var rpts: Array = (raw_ln as Dictionary).get("pts", [])
				if rpts.size() >= 2:
					var p0 := Vector2(float(rpts[0][0]), float(rpts[0][1]))
					var p1 := Vector2(float(rpts[rpts.size() - 1][0]), float(rpts[rpts.size() - 1][1]))
					if p0.distance_to(center) <= 36.0 and p1.distance_to(center) > p0.distance_to(center) + 1.0:
						var dir := (p1 - p0).normalized()
						tips.append({"tp": p1, "ext": p1 + dir * 20.0})
		for ln_raw in StreamVillages.expand_village_lanes(V):
			if not (ln_raw is Dictionary):
				continue
			var ln: Dictionary = ln_raw
			var lpts: Array = ln.get("pts", [])
			if lpts.size() < 2:
				continue
			extra.append({
				"id": str(ln.get("id", str(V.get("id", "vil")) + ":lane")),
				"kind": "lane",
				"hw_ribbon": clampf(float(ln.get("w", 6.0)) * 0.44, 1.6, 3.2),
				"sh_ribbon": 1.15,
				"y_lift": float(ln.get("y_lift", 0.089)),
				"pts": lpts,
			})

	# Connect overland link & village roads terminating inside standalone hamlet place boxes smoothly into the nearest street tip
	if not has_special_hub and not tips.is_empty():
		var bx0 := float(box[0]); var bz0 := float(box[1])
		var bx1 := float(box[2]); var bz1 := float(box[3])
		for rd_raw in base_roads:
			if not (rd_raw is Dictionary):
				continue
			var rd: Dictionary = rd_raw
			var rpts2: Array = rd.get("pts", [])
			if rpts2.size() < 2:
				continue
			var ends := [rpts2[0], rpts2[rpts2.size() - 1]]
			for ei in ends.size():
				var ept: Array = ends[ei]
				var ex := float(ept[0]); var ez := float(ept[1])
				if ex <= bx0 + 20.0 or ex >= bx1 - 20.0 or ez <= bz0 + 20.0 or ez >= bz1 - 20.0:
					continue
				var ep_v := Vector2(ex, ez)
				var best_d := INF
				var best_tp := Vector2.ZERO
				var best_ext := Vector2.ZERO
				for cand in tips:
					var cd: Dictionary = cand
					var tp_v: Vector2 = cd["tp"]
					var ext_v: Vector2 = cd["ext"]
					var dist := ep_v.distance_to(tp_v)
					if dist <= 4.5 or dist >= 750.0 or dist >= best_d:
						continue
					if _seg_clears_records(ex, ez, ext_v.x, ext_v.y, all_recs) and _seg_clears_records(ext_v.x, ext_v.y, tp_v.x, tp_v.y, all_recs):
						best_d = dist
						best_tp = tp_v
						best_ext = ext_v
				if is_finite(best_d):
					var join_pts: Array = []
					var curve_start := ep_v
					if best_d > 180.0:
						join_pts.append([ep_v.x, ep_v.y])
						curve_start = ep_v.lerp(best_ext, (best_d - 120.0) / best_d)
					for ks in 6:
						var t := float(ks) / 5.0
						var omt := 1.0 - t
						var qp := curve_start * (omt * omt) + best_ext * (2.0 * omt * t) + best_tp * (t * t)
						join_pts.append([qp.x, qp.y])
					extra.append({
						"id": "%s:join:%d" % [str(rd.get("id", "rd")), ei],
						"kind": str(rd.get("kind", "village")),
						"y_lift": 0.090,
						"pts": join_pts,
					})
	return extra


# Ground-hugging 3D RoadRibbon per case: follows Terrain triangles across carriageway + feathered shoulders, skipping bridge spans
func _build_roads(w: Node3D, box: Array, is_place: bool) -> void:
	var g_raw: Node3D = (w.get_meta("ground") as Node3D) if w.has_meta("ground") else null
	var mi: MeshInstance3D = g_raw as MeshInstance3D if g_raw is MeshInstance3D else (g_raw.get_node_or_null("Terrain") as MeshInstance3D if g_raw != null else null)
	var kfield: KField = (g_raw.get_meta("field") as KField) if (g_raw != null and g_raw.has_meta("field")) else null
	if (mi == null or not mi.has_meta("grid")) and kfield == null:
		return
	var base_rds: Array = index.get("roads", [])
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var ox := float(o[0])
	var oy := float(o[1])
	var oz := float(o[2])
	var bx0 := float(box[0])
	var bz0 := float(box[1])
	var bx1 := float(box[2])
	var bz1 := float(box[3])
	var gstep := float((mi.get_meta("grid") as Dictionary).get("step", 8.0)) if (mi != null and mi.has_meta("grid")) else (kfield.step if kfield != null else 8.0)
	var sub_step := clampf(gstep * 0.45, 3.0, 12.0)

	var excl_boxes := []
	if not is_place:
		for p in index.get("places", []):
			var pb: Array = p["box"]
			if float(pb[0]) < bx1 and float(pb[2]) > bx0 and float(pb[1]) < bz1 and float(pb[3]) > bz0:
				excl_boxes.append(pb)
	var mon_spec: Dictionary = {}
	var has_special_hub := false
	if is_place:
		var pid_cur := w.name.trim_prefix("Place_")
		var pl_cur := place(pid_cur)
		if pl_cur.get("arcology") is Dictionary:
			has_special_hub = true
		if pl_cur.get("monastery") is Dictionary and FileAccess.file_exists(dir + "/" + str(pl_cur["monastery"].get("case", "")) + "/world.json"):
			mon_spec = pl_cur["monastery"]
			has_special_hub = true

	var rds: Array = base_rds.duplicate()
	if is_place:
		for vrd in _place_village_roads_for_box(box, base_rds, has_special_hub):
			rds.append(vrd)
	if rds.is_empty():
		return

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var road_ids := []
	var total_rows := 0
	var run_count := 0
	var spans_skipped := 0

	for rd in rds:
		var pts: Array = rd.get("pts", [])
		if pts.size() < 2:
			continue
		var rx0 := INF; var rz0 := INF; var rx1 := -INF; var rz1 := -INF
		for pt in pts:
			var px := float(pt[0]); var pz := float(pt[1])
			rx0 = minf(rx0, px); rz0 = minf(rz0, pz); rx1 = maxf(rx1, px); rz1 = maxf(rz1, pz)
		if rx1 < bx0 - 16.0 or rx0 > bx1 + 16.0 or rz1 < bz0 - 16.0 or rz0 > bz1 + 16.0:
			continue
		var is_span := PackedByteArray()
		is_span.resize(pts.size() - 1)
		is_span.fill(0)
		for sp in rd.get("spans", []):
			if sp is Array and (sp as Array).size() >= 2:
				var s0 := maxi(0, int(sp[0]))
				var s1 := mini(pts.size() - 1, int(sp[1]))
				for si in range(s0, s1):
					is_span[si] = 1
					spans_skipped += 1

		var runs := []
		var cur_run := []
		var arc := 0.0
		for seg_i in range(pts.size() - 1):
			var ax := float(pts[seg_i][0]); var az := float(pts[seg_i][1])
			var bx := float(pts[seg_i + 1][0]); var bz := float(pts[seg_i + 1][1])
			var seg_len := Vector2(bx - ax, bz - az).length()
			if seg_len < 0.05:
				continue
			if is_span[seg_i] != 0:
				if cur_run.size() >= 2:
					runs.append(cur_run)
				cur_run = []
				arc += seg_len
				continue
			if maxf(ax, bx) < bx0 - 8.0 or minf(ax, bx) > bx1 + 8.0 or maxf(az, bz) < bz0 - 8.0 or minf(az, bz) > bz1 + 8.0:
				if cur_run.size() >= 2:
					runs.append(cur_run)
				cur_run = []
				arc += seg_len
				continue
			var n_sub := maxi(1, int(ceil(seg_len / sub_step)))
			for k in range(n_sub + 1):
				if k == 0 and not cur_run.is_empty():
					continue
				var t := float(k) / float(n_sub)
				var sx := lerpf(ax, bx, t)
				var sz := lerpf(az, bz, t)
				var sarc := arc + seg_len * t
				var in_box := sx >= bx0 - 0.5 and sx <= bx1 + 0.5 and sz >= bz0 - 0.5 and sz <= bz1 + 0.5
				if in_box and not excl_boxes.is_empty():
					for eb in excl_boxes:
						if sx > float(eb[0]) + 0.5 and sx < float(eb[2]) - 0.5 and sz > float(eb[1]) + 0.5 and sz < float(eb[3]) - 0.5:
							in_box = false
							break
				if in_box and not mon_spec.is_empty():
					var mlp := _monastery_local(mon_spec, sx, sz)
					var mb: Array = mon_spec["box"]
					if mlp.x > float(mb[0]) + 16.0 and mlp.x < float(mb[2]) - 16.0 and mlp.y > float(mb[1]) + 16.0 and mlp.y < float(mb[3]) - 16.0:
						in_box = false
				if in_box:
					cur_run.append(Vector3(sx, sarc, sz))
				else:
					if cur_run.size() >= 2:
						runs.append(cur_run)
					cur_run = []
			arc += seg_len
		if cur_run.size() >= 2:
			runs.append(cur_run)
		if runs.is_empty():
			continue

		road_ids.append(str(rd.get("id", "")))
		var hw := float(rd["hw_ribbon"]) if rd.has("hw_ribbon") else (3.0 if str(rd.get("kind", "")) == "link" else 2.1)
		var sh := float(rd.get("sh_ribbon", 1.25))
		var y_lift := float(rd.get("y_lift", 0.09))
		var lats := [-hw - sh, -hw, 0.0, hw, hw + sh]
		var uvxs := [-1.42, -1.0, 0.0, 1.0, 1.42]

		for run in runs:
			var rpts: Array = run
			var nr := rpts.size()
			var row_nrms := []
			var deck_y := PackedFloat32Array()
			deck_y.resize(nr)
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
				for s_mul: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
					var qx: float = p.x + rn.x * hw * s_mul
					var qz: float = p.z + rn.y * hw * s_mul
					var th: float = kfield.h(qx, qz) if kfield != null else terrain_tri_height(mi, qx - ox, qz - oz)
					if is_finite(th):
						ymax = maxf(ymax, th)
				deck_y[i] = (ymax if is_finite(ymax) else 0.0) + y_lift
			# Lift adjacent row pairs over any intervening terrain diagonal/ridge midpoint so no chord dips under Terrain
			for i in range(nr - 1):
				var pa: Vector3 = rpts[i]
				var pb: Vector3 = rpts[i + 1]
				var rna: Vector2 = row_nrms[i]
				var rnb: Vector2 = row_nrms[i + 1]
				var rnm := (rna + rnb).normalized() if (rna + rnb).length() > 1e-4 else rna
				var mx := 0.5 * (pa.x + pb.x)
				var mz := 0.5 * (pa.z + pb.z)
				var mid_max := -INF
				for s_mul: float in [-1.0, 0.0, 1.0]:
					var qmx: float = mx + rnm.x * hw * s_mul
					var qmz: float = mz + rnm.y * hw * s_mul
					var th: float = kfield.h(qmx, qmz) if kfield != null else terrain_tri_height(mi, qmx - ox, qmz - oz)
					if is_finite(th):
						mid_max = maxf(mid_max, th)
				if is_finite(mid_max):
					var need := mid_max + (y_lift - 0.01) - 0.5 * (deck_y[i] + deck_y[i + 1])
					if need > 0.0:
						deck_y[i] += need
						deck_y[i + 1] += need

			var base_v := verts.size()
			for i in nr:
				var p: Vector3 = rpts[i]
				var rn: Vector2 = row_nrms[i]
				var dy := deck_y[i]
				for c in 5:
					var lat_d := float(lats[c])
					var rx_c := p.x + rn.x * lat_d
					var rz_c := p.z + rn.y * lat_d
					var lx := rx_c - ox
					var lz := rz_c - oz
					var vy := dy
					if c == 1 or c == 3:
						vy = dy - 0.02
					elif c == 0 or c == 4:
						var toe_h := kfield.h(rx_c, rz_c) if kfield != null else terrain_tri_height(mi, lx, lz)
						vy = (toe_h if is_finite(toe_h) else (dy - 0.12)) + 0.015
					verts.append(Vector3(lx, vy - oy, lz))
					norms.append(Vector3.UP)
					uvs.append(Vector2(float(uvxs[c]), p.y))
			for i in range(nr - 1):
				for c in 4:
					var a := base_v + i * 5 + c
					var b := a + 5
					# Clockwise seen from above (+Y), Godot's front face: the row's lateral axis runs to the left of travel.
					# Until 2026-11-23 the order was [a, a+1, b, a+1, b+1, b], which faces down: road.gdshader culls
					# back faces, so no ribbon was drawn from above (KratorWorldAudit.audit_roads now counts face_down)
					indices.append_array([a, b, a + 1, a + 1, b, b + 1])
			total_rows += nr
			run_count += 1

	if indices.is_empty():
		return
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
	var rmi := MeshInstance3D.new()
	rmi.name = "RoadRibbon"
	rmi.mesh = mesh
	rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rmi.position.y = 0.0
	rmi.set_meta("krator_roads", {"roads": road_ids, "runs": run_count, "rows": total_rows, "spans_skipped": spans_skipped})
	w.add_child(rmi)


static func _is_foliage_bucket(b: MeshInstance3D) -> bool:
	var sm := b.material_override as ShaderMaterial
	if sm == null:
		return false
	if sm.shader == KratorBiome.FOLIAGE:
		return true
	if KratorKmat.is_lib(sm.shader):
		var at_p = sm.get_shader_parameter("alpha_test")
		if (at_p is int or at_p is float) and float(at_p) > 0.0:
			var rids: PackedStringArray = b.get_meta("krator_record_ids", PackedStringArray())
			return rids.is_empty()
	return false


static func _is_nonstructural_bucket(b: MeshInstance3D) -> bool:
	if _is_foliage_bucket(b):
		return true
	if b.material_override is StandardMaterial3D and (b.material_override as StandardMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return true
	var km: Dictionary = b.get_meta("krator", {}) if b.has_meta("krator") else {}
	var bnm := str(km.get("name", "")).trim_prefix("interiors:").split("~")[0]
	return bnm in ["rug", "books", "mural", "valance", "twig", "mosaic", "glyph", "glow", "cloth", "v-cloth", "v-mandala", "gilt", "v-gilt", "v-glyphband", "v-field", "still", "pane", "glass", "dark"]


static func collide_case(w: Node3D) -> void:
	var g = w.get_meta("ground") if w.has_meta("ground") else null
	var g_mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D else (g.get_node_or_null("Terrain") as MeshInstance3D if g is Node3D else null)
	if g_mi != null and g_mi.mesh != null and g_mi.get_node_or_null("Collision") == null:
		var gshape := g_mi.mesh.create_trimesh_shape()
		if gshape != null:
			gshape.backface_collision = true
			var gbody := StaticBody3D.new()
			gbody.name = "Collision"
			var gcs := CollisionShape3D.new()
			gcs.shape = gshape
			gbody.add_child(gcs)
			g_mi.add_child(gbody)
	for grp_name in ["Buckets", "IndoorShells"]:
		var bk := w.get_node_or_null(grp_name)
		if bk:
			for b in bk.get_children():
				if b is MeshInstance3D and (b as MeshInstance3D).visible and (b as MeshInstance3D).mesh != null and not _is_nonstructural_bucket(b as MeshInstance3D):
					if (b as MeshInstance3D).get_node_or_null("Collision") != null:
						continue
					var shape: Shape3D = SbSeat.rock_shape(b as MeshInstance3D) if w.has_meta("sb_rock") and b == SbSeat.rock_of(w) else (b as MeshInstance3D).mesh.create_trimesh_shape()
					if shape == null:
						continue
					var body := StaticBody3D.new()
					body.name = "Collision"
					var cs := CollisionShape3D.new()
					cs.shape = shape
					body.add_child(cs)
					(b as MeshInstance3D).add_child(body)


func arcology(p: Dictionary, w: Node3D) -> Node3D:
	var A: Dictionary = p["arcology"]
	var a := KratorWorld.build(dir + "/" + str(A["case"]) + "/world.json")
	a.name = "Arcology"
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var at: Array = A["at"]
	a.transform = Transform3D(Basis(Vector3.UP, float(A["ry"])), Vector3(float(at[0]) - float(o[0]), float(at[1]) - float(o[1]), float(at[2]) - float(o[2])))
	a.set_meta("arcology", A)
	_seat_arcology(a, w)
	return a


# Strongbow's page set on the region's ground (strongbow/sb_seat.gd): the foot town on the apron (it falls 14 m over the town's
# kilometre: the page is drawn on a flat floor), the ends of the cliff and the plateau slab let into the scarp, and the region's
# own scarp opened where the page's bay is quarried (it stood 20 to 40 m behind the lip, in front of the bay's back wall)
const SbSeat := preload("res://strongbow/sb_seat.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const ARC_TINT := Color(0.62, 0.92, 0.88)   # the page's basalt toward the region's grown-over scarp, over the ends' taper

static func _seat_arcology(a: Node3D, w: Node3D) -> void:
	var g: Node3D = w.get_meta("ground") if w.has_meta("ground") else null
	if g == null:
		return
	var X := a.transform
	var ground := func(x: float, z: float) -> float:
		var q := X * Vector3(x, 0.0, z)
		return KData.height_at(g, q.x, q.z) + g.position.y - X.origin.y
	var mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D else g.get_node_or_null("Terrain") as MeshInstance3D
	var rep := {}
	rep["rock"] = SbSeat.fit_rock(a, ground, Vector2(840, 840), Vector2(1095, 1095), ARC_TINT)
	# the town's houses whole, from the page's own kit (the export holds only their far copies: sb_homes.gd), each level on the highest
	# ground under it, or on the page's scree by the cliff
	var whole := SbHomes.has_kit()
	var plots := []
	var under := SbSeat.on_scree(a, func(x: float, z: float) -> float: return lerpf(SbSeat.FLOOR, float(ground.call(x, z)), SbSeat.drape_w(x, z)))
	if whole:
		SbHomes.strip(a)
		plots = SbSeat.SbHuman.all_plots()
		SbSeat.SbHuman.level(plots, under, 0.0, 0.05)
	rep["drape"] = SbSeat.drape(a, ground)
	rep["blocks"] = SbSeat.seat_blocks(a, under, plots)
	rep["notch"] = SbSeat.notch(mi, X.affine_inverse() * (g.transform if mi == g else g.transform * mi.transform)) if mi != null else 0
	if whole:
		var homes: Node3D = SbHomes.new()
		homes.name = "Homes"
		a.add_child(homes)
		homes.call("build", plots, Transform3D.IDENTITY, 1.0, true, under)
		rep["homes"] = homes.get("metrics")
	# last: all of it was set down by the ground as it was, eased to the page's floor round the plaza; now the ground follows
	rep["fill"] = SbSeat.fill(g, mi, X.affine_inverse() * Transform3D(Basis.IDENTITY, g.position), X.affine_inverse() * (g.transform if mi == g else g.transform * mi.transform)) if mi != null else 0
	a.set_meta("seat", rep)


# The arcology's town past that disc, as _built_vols: each house's plot, each leg of its streets and of its line
static func _arcology_vols(A: Dictionary, homes: Node) -> Array:
	var out := []
	var at: Array = A["at"]
	var ry := float(A["ry"])
	var B := Basis(Vector3.UP, ry)
	var add := func(x: float, z: float, r: float, hw: float, hd: float) -> void:
		var q := B * Vector3(x, 0.0, z)
		out.append([float(at[0]) + q.x, float(at[2]) + q.z, cos(ry + r), sin(ry + r), hw, hd])
	if homes != null:
		for L: Dictionary in homes.get("lots"):
			add.call(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]) * 0.5 + 0.3, float(L["d"]) * 0.5 + 0.3)
	var D := SbSeat.SbHuman.data()
	var lines: Array = (D["ways"] as Array).duplicate()
	lines.append(D["line"])
	for r: Array in lines:             # [width, x, z, x, z, ...], the page's plan
		for i in range(1, r.size() - 3, 2):
			var a := Vector2(float(r[i]), float(r[i + 1]))
			var b := Vector2(float(r[i + 2]), float(r[i + 3]))
			var m := (a + b) * 0.5
			var hw := float(r[0]) * 0.5
			add.call(m.x + SbSeat.SbHuman.PAGE.x, m.y + SbSeat.SbHuman.PAGE.z, atan2(b.x - a.x, b.y - a.y), hw, a.distance_to(b) * 0.5 + hw * 0.5)
	return out


# Longsong Monastery (settlements/longsong -> places/sq80bzd7ep-monastery): seated at pin, turned by ry (-LS.SITE.rot),
# its skirt blended smoothly into Place_sq80bzd7ep's valley apron and overlapping wild valley flora/ground cut away
func monastery(p: Dictionary, w: Node3D) -> Node3D:
	var M: Dictionary = p["monastery"]
	var m := KratorWorld.build(dir + "/" + str(M["case"]) + "/world.json")
	m.name = "Monastery"
	var atm_n := m.get_node_or_null("Atmos")
	if atm_n != null:
		m.remove_child(atm_n)
		atm_n.free()
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var at: Array = M["at"]
	var ry := float(M["ry"])
	m.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(float(at[0]) - float(o[0]), float(at[1]) - float(o[1]), float(at[2]) - float(o[2])))
	m.set_meta("monastery", M)
	var ipath := str(M.get("interiors", M["case"] + "/interiors.json"))
	if FileAccess.file_exists(dir + "/" + ipath):
		var imeta = KData.read_json(dir + "/" + ipath)
		if imeta is Dictionary:
			m.set_meta("interiors_meta", imeta)
	var m_items := m.get_node_or_null("Items")
	var wheel_list: Array = []
	var m_orig_arr: Array = m.get_meta("origin", [0.0, 0.0, 0.0])
	var m_orig_v := Vector3(float(m_orig_arr[0]), float(m_orig_arr[1]), float(m_orig_arr[2]))
	if m_items != null:
		for ch in m_items.get_children():
			if ch is MultiMeshInstance3D:
				var km: Dictionary = (ch as Node).get_meta("krator", {}) if (ch as Node).has_meta("krator") else {}
				var kit_nm := str(km.get("kit", ""))
				if kit_nm == "waterwheel":
					var wmmi := ch as MultiMeshInstance3D
					var ex_raw: Variant = km.get("wheel", km.get("extras", {}))
					var ex: Dictionary = ex_raw as Dictionary if ex_raw is Dictionary else {}
					var w_ax := Vector3(float(ex.get("nx", 0.0)), 0.0, float(ex.get("nz", 1.0)))
					if w_ax.length_squared() < 1e-6:
						w_ax = Vector3(0.0, 0.0, 1.0)
					else:
						w_ax = w_ax.normalized()
					var w_pos := wmmi.multimesh.get_instance_transform(0).origin if (wmmi.multimesh != null and wmmi.multimesh.instance_count > 0) else (Vector3(float(ex.get("x", 0.0)), float(ex.get("y", 0.0)), float(ex.get("z", 0.0))) - m_orig_v)
					var w_spd := float(ex.get("speed", 0.35))
					wheel_list.append({"mmi": wmmi, "pos": w_pos, "axis": w_ax, "speed": w_spd})
				elif kit_nm == "furniture":
					var fmmi := ch as MultiMeshInstance3D
					fmmi.visibility_range_end = 0.0
					fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					var fmm := fmmi.multimesh
					if fmm != null and fmm.instance_count > 0:
						var fstride := 12 + (4 if fmm.use_colors else 0) + (4 if fmm.use_custom_data else 0)
						var fbuf := fmm.buffer
						var pts := PackedVector3Array()
						pts.resize(fmm.instance_count)
						var pmin := Vector3(INF, INF, INF)
						var pmax := Vector3(-INF, -INF, -INF)
						for fi in fmm.instance_count:
							var fo := fi * fstride
							var pv := Vector3(fbuf[fo + 3], fbuf[fo + 7], fbuf[fo + 11])
							pts[fi] = pv
							pmin = pmin.min(pv)
							pmax = pmax.max(pv)
						fmmi.set_meta("furn_pts", pts)
						fmmi.set_meta("furn_aabb", AABB(pmin, pmax - pmin))
	m.set_meta("waterwheels", wheel_list)
	_upgrade_oidong_lattice_trees(m, true)
	if m.has_meta("interiors_meta"):
		KInteriorsLight.setup_monastery(m, m.get_meta("interiors_meta") as Dictionary)
		KInteriorsLight.set_room_ambient(m, room_ambient)
	if m.has_meta("report"):
		var m_rep: Dictionary = m.get_meta("report")
		var m_gaps: Dictionary = m_rep.get("gaps", {})
		if str(m_gaps.get("hooks", "")) == "no library shader answers hook(s) unnamed (krator/khooks.gd)":
			m_gaps.erase("hooks")

	# Blend the outer 28 m skirt of Monastery's ground mesh smoothly into Place_sq80bzd7ep's 8 m terrain, and open Deep Stair shaft
	var pg := (w.get_meta("ground") if w.has_meta("ground") else null) as MeshInstance3D
	var mg_node: Node3D = m.get_meta("ground") if m.has_meta("ground") else null
	var mg_mi: MeshInstance3D = mg_node as MeshInstance3D if mg_node is MeshInstance3D else (mg_node.get_node_or_null("Terrain") as MeshInstance3D if mg_node != null else null)
	var mbox: Array = M.get("box", [])
	var dstair: Array = M.get("deep_stair", [40.0, 96.0, 48.0, 150.0])
	if pg != null and mg_mi != null and mg_mi.mesh != null and mbox.size() == 4:
		var mo: Array = m.get_meta("origin", [0.0, 0.0, 0.0])
		var rot_b := Basis(Vector3.UP, ry)
		var arr := mg_mi.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var changed := false
		for i in V.size():
			var lv := V[i]
			var lx := float(lv.x) + float(mo[0])
			var lz := float(lv.z) + float(mo[2])
			var d_edge := minf(minf(lx - float(mbox[0]), float(mbox[2]) - lx), minf(lz - float(mbox[1]), float(mbox[3]) - lz))
			if d_edge < 58.0:
				var rw := rot_b * Vector3(lx, 0.0, lz)
				var wx := float(at[0]) + rw.x
				var wz := float(at[2]) + rw.z
				var ph := terrain_tri_height(pg, wx - float(o[0]), wz - float(o[2])) + float(o[1])
				if is_finite(ph):
					var target_ly := (ph - float(at[1])) - float(mo[1])
					if d_edge < 18.0:
						# Outside the 18 m Place hole: tuck Monastery skirt cleanly below Place_sq80bzd7ep (zero overlap!)
						lv.y = target_ly - 0.25 * (1.0 - clampf(d_edge / 18.0, 0.0, 1.0))
					elif d_edge <= 31.0:
						# Across the jagged 8 m Place hole rim (18..31 m): lock 100% to Place height (zero step!)
						lv.y = target_ly
					else:
						var t := clampf((d_edge - 31.0) / 27.0, 0.0, 1.0)
						t = t * t * (3.0 - 2.0 * t)
						lv.y = lerpf(target_ly, lv.y, t)
					V[i] = lv
					changed = true
		var I_arr: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		if not I_arr.is_empty():
			var has_ds := dstair.size() == 4
			var ds_x0 := float(dstair[0]) + 0.1 if has_ds else 0.0
			var ds_z0 := float(dstair[1]) + 0.1 if has_ds else 0.0
			var ds_x1 := float(dstair[2]) - 0.1 if has_ds else 0.0
			var ds_z1 := float(dstair[3]) - 0.1 if has_ds else 0.0
			var keep_i := PackedInt32Array()
			var dropped_ds := 0
			for ti in range(0, I_arr.size(), 3):
				var va := V[I_arr[ti]]; var vb := V[I_arr[ti + 1]]; var vc := V[I_arr[ti + 2]]
				var cx := (va.x + vb.x + vc.x) / 3.0 + float(mo[0])
				var cz := (va.z + vb.z + vc.z) / 3.0 + float(mo[2])
				# Open the Deep Stair shaft AND the White Palace subterranean base (Hall of Pillars `base.k-1` & `base.k-2`)
				if (has_ds and cx >= ds_x0 and cx <= ds_x1 and cz >= ds_z0 and cz <= ds_z1) or (cx >= -90.5 and cx <= 90.5 and cz >= 8.8 and cz <= 20.6):
					dropped_ds += 1
					continue
				keep_i.append(I_arr[ti]); keep_i.append(I_arr[ti + 1]); keep_i.append(I_arr[ti + 2])
			if dropped_ds > 0:
				arr[Mesh.ARRAY_INDEX] = keep_i
				changed = true
		if changed:
			arr[Mesh.ARRAY_VERTEX] = V
			arr[Mesh.ARRAY_TANGENT] = null
			var smat := mg_mi.mesh.surface_get_material(0)
			var nmesh := ArrayMesh.new()
			nmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			nmesh.surface_set_material(0, smat)
			mg_mi.mesh = nmesh
		# Upgrade Monastery/Terrain surface textures, blending outer 31..62 m skirt seamlessly into Place_sq80bzd7ep's ar/nc!
		if mg_mi.has_meta("grid"):
			var pg_d: Dictionary = pg.get_meta("grid") if pg.has_meta("grid") else {}
			var p_ar: PackedByteArray = pg_d.get("ar", PackedByteArray())
			var p_nc: PackedByteArray = pg_d.get("nc", PackedByteArray())
			var p_nx := int(pg_d.get("nx", 0))
			var p_nz := int(pg_d.get("nz", 0))
			var p_x0 := float(pg_d.get("x0", 0.0))
			var p_z0 := float(pg_d.get("z0", 0.0))
			var p_step := maxf(0.01, float(pg_d.get("step", 8.0)))
			var has_p_ar := p_ar.size() == p_nx * p_nz * 4 and p_nx >= 2 and p_nz >= 2
			var has_p_nc := p_nc.size() == p_nx * p_nz * 4 and p_nx >= 2 and p_nz >= 2
			var mg_d: Dictionary = mg_mi.get_meta("grid")
			var mnx := int(mg_d["nx"])
			var mnz := int(mg_d["nz"])
			var mstep := float(mg_d["step"])
			var mx0 := float(mg_d["x0"])
			var mz0 := float(mg_d["z0"])
			var mh: PackedFloat32Array = mg_d["h"]
			if V.size() == mnx * mnz:
				for vi in V.size():
					mh[vi] = V[vi].y
				mg_d["h"] = mh
			var mar: PackedByteArray = mg_d.get("ar", PackedByteArray())
			var mnc: PackedByteArray = mg_d.get("nc", PackedByteArray())
			var mpz := PackedByteArray()
			if mar.size() == mnx * mnz * 4 and mnc.size() == mnx * mnz * 4:
				mpz.resize(mnx * mnz * 4)
				for mj in mnz:
					var lz := mz0 + float(mj) * mstep + float(mo[2])
					for mi_i in mnx:
						var lx := mx0 + float(mi_i) * mstep + float(mo[0])
						var ms := mj * mnx + mi_i
						var mo4 := ms * 4
						var ly := mh[ms] + float(mo[1])
						var d_edge := minf(minf(lx - float(mbox[0]), float(mbox[2]) - lx), minf(lz - float(mbox[1]), float(mbox[3]) - lz))
						var fnx := (float(mnc[mo4]) / 255.0) * 2.0 - 1.0
						var fnz := (float(mnc[mo4 + 1]) / 255.0) * 2.0 - 1.0
						var fny := sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz))
						var slp := 1.0 - clampf(fny, 0.0, 1.0)
						var rk := smoothstep(0.22, 0.50, slp)
						var pv := 0.0
						var gv := 0.0
						# Restrict paved/gravel weights strictly to real paved avenue, courts, drill ground, raked court & kora path!
						if absf(lx) <= 13.5 and lz >= -208.0 and lz <= 22.0:
							pv = 1.0; rk = 0.0
						elif absf(lx) <= 100.0 and lz >= 8.0 and lz <= 160.0 and ly >= 38.0:
							pv = 1.0; rk = 0.0
						elif Vector2(lx, lz - (-168.0)).length() <= 27.5 and slp < 0.18:
							pv = 0.95; rk = 0.0
						elif lx >= -60.5 and lx <= -23.5 and lz >= -150.5 and lz <= -119.5 and slp < 0.18:
							gv = 0.95; rk = 0.0
						elif absf(lx - (-50.0)) <= 22.5 and absf(lz - (-30.0)) <= 15.5 and slp < 0.18:
							gv = 0.92; rk = 0.0
						else:
							var kora_d := absf(Vector2(lx / 230.0, (lz - 10.0) / 235.0).length() - 1.0) * 230.0
							if kora_d < 3.0 and slp < 0.25:
								gv = 1.0 - smoothstep(1.4, 3.0, kora_d)
						var wet_m := float(mnc[mo4 + 3]) / 255.0
						if ly < -7.2 and lz < -205.0:
							wet_m = maxf(wet_m, smoothstep(-7.2, -9.8, ly))
						var c_mead := Vector3(0.17, 0.25, 0.10).lerp(Vector3(0.12, 0.18, 0.08), wet_m * 0.55)
						var c_gran := Vector3(0.29, 0.28, 0.26)
						var c_grav := Vector3(0.35, 0.31, 0.24)
						var c_pave := Vector3(0.38, 0.36, 0.33)
						var c_fin := c_mead.lerp(c_gran, rk * 0.88).lerp(c_grav, gv * 0.85).lerp(c_pave, pv * 0.92)
						var sr_m := Color(c_fin.x, c_fin.y, c_fin.z, 1.0).linear_to_srgb()
						var sr_r := sr_m.r
						var sr_g := sr_m.g
						var sr_b := sr_m.b
						if has_p_ar and d_edge < 68.0:
							var rw := rot_b * Vector3(lx, 0.0, lz)
							var pfx := clampf(((float(at[0]) + rw.x - float(o[0])) - p_x0) / p_step, 0.0, float(p_nx - 1) - 1e-4)
							var pfz := clampf(((float(at[2]) + rw.z - float(o[2])) - p_z0) / p_step, 0.0, float(p_nz - 1) - 1e-4)
							var pix := mini(int(floor(pfx)), p_nx - 2)
							var piz := mini(int(floor(pfz)), p_nz - 2)
							var pu := pfx - float(pix)
							var pv_t := pfz - float(piz)
							var i00 := (piz * p_nx + pix) * 4
							var i10 := i00 + 4
							var i01 := i00 + p_nx * 4
							var i11 := i01 + 4
							var w00 := (1.0 - pu) * (1.0 - pv_t)
							var w10 := pu * (1.0 - pv_t)
							var w01 := (1.0 - pu) * pv_t
							var w11 := pu * pv_t
							var pr := (float(p_ar[i00]) * w00 + float(p_ar[i10]) * w10 + float(p_ar[i01]) * w01 + float(p_ar[i11]) * w11) / 255.0
							var pg_c := (float(p_ar[i00 + 1]) * w00 + float(p_ar[i10 + 1]) * w10 + float(p_ar[i01 + 1]) * w01 + float(p_ar[i11 + 1]) * w11) / 255.0
							var pb_c := (float(p_ar[i00 + 2]) * w00 + float(p_ar[i10 + 2]) * w10 + float(p_ar[i01 + 2]) * w01 + float(p_ar[i11 + 2]) * w11) / 255.0
							var prk := (float(p_ar[i00 + 3]) * w00 + float(p_ar[i10 + 3]) * w10 + float(p_ar[i01 + 3]) * w01 + float(p_ar[i11 + 3]) * w11) / 255.0
							var p_blend := clampf((d_edge - 31.0) / 35.0, 0.0, 1.0)
							p_blend = p_blend * p_blend * (3.0 - 2.0 * p_blend)
							# Keep explicit paved/gravel features crisp while blending natural meadow/skirt seamlessly into Place!
							var feat_w := clampf(maxf(pv, gv), 0.0, 1.0)
							var w_mon := maxf(p_blend, feat_w)
							sr_r = lerpf(pr, sr_r, w_mon)
							sr_g = lerpf(pg_c, sr_g, w_mon)
							sr_b = lerpf(pb_c, sr_b, w_mon)
							rk = lerpf(prk, rk, w_mon)
							if has_p_nc and d_edge <= 34.0:
								var pnx := (float(p_nc[i00]) * w00 + float(p_nc[i10]) * w10 + float(p_nc[i01]) * w01 + float(p_nc[i11]) * w11)
								var pnz := (float(p_nc[i00 + 1]) * w00 + float(p_nc[i10 + 1]) * w10 + float(p_nc[i01 + 1]) * w01 + float(p_nc[i11 + 1]) * w11)
								var p_n_blend := clampf((d_edge - 26.0) / 8.0, 0.0, 1.0)
								mnc[mo4] = clampi(int(roundf(lerpf(pnx, float(mnc[mo4]), p_n_blend))), 0, 255)
								mnc[mo4 + 1] = clampi(int(roundf(lerpf(pnz, float(mnc[mo4 + 1]), p_n_blend))), 0, 255)
						mar[mo4] = clampi(int(roundf(sr_r * 255.0)), 0, 255)
						mar[mo4 + 1] = clampi(int(roundf(sr_g * 255.0)), 0, 255)
						mar[mo4 + 2] = clampi(int(roundf(sr_b * 255.0)), 0, 255)
						mar[mo4 + 3] = clampi(int(roundf(rk * 255.0)), 0, 255)
						mnc[mo4 + 3] = clampi(int(roundf(wet_m * 255.0)), 0, 255)
						mpz[mo4] = clampi(int(roundf(pv * 255.0)), 0, 255)
						mpz[mo4 + 1] = clampi(int(roundf(gv * 255.0)), 0, 255)
						mpz[mo4 + 2] = 0
						mpz[mo4 + 3] = 255
				mg_d["ar"] = mar
				mg_d["nc"] = mnc
				mg_d["pz"] = mpz
				mg_mi.set_meta("grid", mg_d)
				var m_smat := mg_mi.mesh.surface_get_material(0) as ShaderMaterial
				if m_smat != null:
					var m_world_org := Vector3(float(at[0]), float(at[1]), float(at[2])) + rot_b * Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
					m_smat.set_shader_parameter("case_ry", ry)
					m_smat.set_shader_parameter("case_origin", m_world_org)
					m_smat.set_shader_parameter("macro_origin", Vector2(fposmod(m_world_org.x, 32000.0), fposmod(m_world_org.z, 32000.0)))
					m_smat.set_shader_parameter("detail_origin", Vector2(fposmod(m_world_org.x, 4000.0), fposmod(m_world_org.z, 4000.0)))
					m_smat.set_shader_parameter("ar_dims", Vector2(float(mnx), float(mnz)))
					m_smat.set_shader_parameter("nc_dims", Vector2(float(mnx), float(mnz)))
					m_smat.set_shader_parameter("albedo_rock_tex", ImageTexture.create_from_image(Image.create_from_data(mnx, mnz, false, Image.FORMAT_RGBA8, mar)))
					m_smat.set_shader_parameter("normal_cav_tex", ImageTexture.create_from_image(Image.create_from_data(mnx, mnz, false, Image.FORMAT_RGBA8, mnc)))
					m_smat.set_shader_parameter("pave_zone_tex", ImageTexture.create_from_image(Image.create_from_data(mnx, mnz, false, Image.FORMAT_RGBA8, mpz)))
					m_smat.set_shader_parameter("has_pave_zone", true)
	return m


# Spin Longsong's undershot waterwheels around their horizontal drive axles in sync with the flowing canal water
func update_monastery_anim(t_sec: float) -> void:
	for pid in places_open:
		var pw: Node3D = places_open[pid]
		if pw.has_meta("wayside_shrine"):
			var ws: Dictionary = pw.get_meta("wayside_shrine")
			var last_t := float(ws.get("last_anim_t", t_sec))
			var dt_s := clampf(t_sec - last_t, 0.0, 0.1)
			ws["last_anim_t"] = t_sec
			var wheels: Array = ws.get("wheels", [])
			var boost := maxf(0.0, float(ws.get("spin_boost", 0.0)) - dt_s * 1.15)
			ws["spin_boost"] = boost
			if boost > 0.0:
				ws["spin_phase"] = float(ws.get("spin_phase", 0.0)) + boost * 8.6 * dt_s
			var base_ang := t_sec * 1.15 + float(ws.get("spin_phase", 0.0))
			for wi in wheels.size():
				var wn := wheels[wi] as Node3D
				if wn != null and is_instance_valid(wn):
					wn.rotation.y = base_ang + float(wi) * 1.05
			var fx_t := float(ws.get("fx_time", -1.0))
			if fx_t >= 0.0:
				fx_t += maxf(dt_s, 0.016)
				var dur := 1.65
				if fx_t >= dur:
					ws["fx_time"] = -1.0
					var r1_end := ws.get("ring1") as MeshInstance3D
					if r1_end != null and is_instance_valid(r1_end):
						r1_end.visible = false
					var r2_end := ws.get("ring2") as MeshInstance3D
					if r2_end != null and is_instance_valid(r2_end):
						r2_end.visible = false
					var hl_end := ws.get("halo") as MeshInstance3D
					if hl_end != null and is_instance_valid(hl_end):
						hl_end.visible = false
					var llt_end := ws.get("lamp") as OmniLight3D
					if llt_end != null and is_instance_valid(llt_end):
						llt_end.light_energy = 0.95
						llt_end.omni_range = 6.2
					var flm_end := ws.get("flame") as Node3D
					if flm_end != null and is_instance_valid(flm_end):
						flm_end.scale = Vector3.ONE
				else:
					ws["fx_time"] = fx_t
					var u := clampf(fx_t / dur, 0.0, 1.0)
					var env_k := sin(minf(1.0, u * 4.5) * PI * 0.5) * pow(1.0 - u, 1.35)
					var r1 := ws.get("ring1") as MeshInstance3D
					var rm1 := ws.get("ring1_mat") as StandardMaterial3D
					if r1 != null and rm1 != null and is_instance_valid(r1):
						r1.visible = true
						var sc1 := lerpf(0.65, 3.65, 1.0 - pow(1.0 - u, 2.2))
						r1.scale = Vector3(sc1, 1.0, sc1)
						r1.position.y = lerpf(0.76, 1.48, u)
						rm1.albedo_color = Color(1.0, 0.86, 0.38, clampf(env_k * 0.88, 0.0, 1.0))
					var u2 := clampf((fx_t - 0.16) / (dur - 0.16), 0.0, 1.0)
					var r2 := ws.get("ring2") as MeshInstance3D
					var rm2 := ws.get("ring2_mat") as StandardMaterial3D
					if r2 != null and rm2 != null and is_instance_valid(r2):
						r2.visible = fx_t >= 0.16
						if r2.visible:
							var env2 := sin(minf(1.0, u2 * 4.5) * PI * 0.5) * pow(1.0 - u2, 1.45)
							var sc2 := lerpf(0.50, 2.75, 1.0 - pow(1.0 - u2, 2.1))
							r2.scale = Vector3(sc2, 1.0, sc2)
							r2.position.y = lerpf(1.06, 2.08, u2)
							rm2.albedo_color = Color(1.0, 0.74, 0.28, clampf(env2 * 0.72, 0.0, 1.0))
					var hl := ws.get("halo") as MeshInstance3D
					var hlm := ws.get("halo_mat") as StandardMaterial3D
					if hl != null and hlm != null and is_instance_valid(hl):
						hl.visible = true
						hl.rotation.y = t_sec * 2.4
						hlm.albedo_color = Color(1.0, 0.82, 0.36, clampf(env_k * 0.36, 0.0, 1.0))
					var llt := ws.get("lamp") as OmniLight3D
					if llt != null and is_instance_valid(llt):
						llt.light_energy = 0.95 + 3.45 * env_k
						llt.omni_range = 6.2 + 4.8 * env_k
					var flm := ws.get("flame") as Node3D
					if flm != null and is_instance_valid(flm):
						flm.scale = Vector3.ONE * (1.0 + 0.85 * env_k)
		var mon := pw.get_node_or_null("Monastery") as Node3D
		if mon == null or not mon.has_meta("waterwheels"):
			continue
		var wlist: Array = mon.get_meta("waterwheels")
		for w_raw in wlist:
			if not (w_raw is Dictionary):
				continue
			var wd := w_raw as Dictionary
			var wmmi := wd.get("mmi") as MultiMeshInstance3D
			if wmmi == null or wmmi.multimesh == null or wmmi.multimesh.instance_count < 1:
				continue
			var wpos: Vector3 = wd["pos"]
			var wax: Vector3 = wd["axis"]
			var wspd: float = float(wd["speed"])
			wmmi.multimesh.set_instance_transform(0, Transform3D(Basis(wax, t_sec * wspd), wpos))


# Returns {id, vault: bool, floor_reg_y: float} when reg_pos stands inside a Longsong Monastery room or subterranean Vault chamber
func monastery_room_at(reg_pos: Vector3, slack := 0.55) -> Dictionary:
	for pid in places_open:
		var pw: Node3D = places_open[pid]
		var mon := pw.get_node_or_null("Monastery") as Node3D
		if mon == null or not mon.has_meta("interiors_meta") or not mon.has_meta("monastery"):
			continue
		var M: Dictionary = mon.get_meta("monastery")
		var imeta: Dictionary = mon.get_meta("interiors_meta")
		var mat: Array = M.get("at", [0.0, 0.0, 0.0])
		var m_orig := Vector3(float(mat[0]), float(mat[1]), float(mat[2]))
		var lp := Basis(Vector3.UP, -float(M.get("ry", 0.0))) * (reg_pos - m_orig)
		if absf(lp.x) > 400.0 or absf(lp.z) > 400.0:
			continue
		for r in imeta.get("rooms", []):
			if not (r is Dictionary) or not (r.get("box") is Array):
				continue
			var b: Array = r["box"]
			if lp.y < float(b[1]) - slack or lp.y > float(b[4]) + slack:
				continue
			if lp.x < float(b[0]) - slack or lp.x > float(b[3]) + slack or lp.z < float(b[2]) - slack or lp.z > float(b[5]) + slack:
				continue
			if r.get("circle") is Array:
				var c: Array = r["circle"]
				var rad := float(c[2]) + slack
				if Vector2(lp.x - float(c[0]), lp.z - float(c[1])).length_squared() > rad * rad:
					continue
			return {
				"id": str(r.get("id", "")),
				"vault": bool(r.get("vault", false)),
				"floor_reg_y": m_orig.y + float(b[1]),
				"ceil_reg_y": m_orig.y + float(b[4])
			}
	return {}


func _hole_place_under_monastery(w: Node3D, M: Dictionary) -> void:
	var mbox: Array = M.get("box", [])
	if mbox.size() < 4:
		return
	var o: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var inset := 18.0
	var mi := (w.get_meta("ground") if w.has_meta("ground") else null) as MeshInstance3D
	if mi != null and mi.mesh != null:
		var arr := mi.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		var dropped := 0
		for t in range(0, I.size(), 3):
			var in_all := true
			for k in 3:
				var v := V[I[t + k]]
				var lp := _monastery_local(M, float(v.x) + float(o[0]), float(v.z) + float(o[2]))
				if lp.x < float(mbox[0]) + inset or lp.x > float(mbox[2]) - inset or lp.y < float(mbox[1]) + inset or lp.y > float(mbox[3]) - inset:
					in_all = false
					break
			if in_all:
				dropped += 1
				continue
			keep.append(I[t]); keep.append(I[t + 1]); keep.append(I[t + 2])
		if dropped > 0:
			arr[Mesh.ARRAY_INDEX] = keep
			arr[Mesh.ARRAY_TANGENT] = null
			var mat := mi.mesh.surface_get_material(0)
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			m.surface_set_material(0, mat)
			mi.mesh = m
			mi.set_meta("monastery_hole", dropped)

	# Hide wild valley flora instances inside the monastery's walled grounds (preserving krator_records UIDs on kept instances)
	var items := w.get_node_or_null("Items")
	if items != null:
		for child in items.get_children():
			if not (child is MultiMeshInstance3D):
				continue
			var mmi := child as MultiMeshInstance3D
			if str((mmi.get_meta("krator", {}) as Dictionary).get("kit", "")) != "flora":
				continue
			var mm := mmi.multimesh
			if mm == null or mm.instance_count == 0:
				continue
			var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
			var buf := mm.buffer
			var tf := Transform3D.IDENTITY
			var pnode: Node = mmi
			while pnode != null and pnode != w:
				if pnode is Node3D:
					tf = (pnode as Node3D).transform * tf
				pnode = pnode.get_parent()
			var has_uids := mmi.has_meta("krator_records")
			var old_uids: PackedStringArray = mmi.get_meta("krator_records", PackedStringArray())
			var old_idx: PackedInt32Array = mmi.get_meta("krator_index", PackedInt32Array())
			var new_buf := PackedFloat32Array()
			var new_uids := PackedStringArray()
			var new_idx := PackedInt32Array()
			var kept := 0
			for i in mm.instance_count:
				var b0 := i * stride
				var lpos := tf * Vector3(buf[b0 + 3], buf[b0 + 7], buf[b0 + 11])
				var lp := _monastery_local(M, float(lpos.x) + float(o[0]), float(lpos.z) + float(o[2]))
				if lp.x >= float(mbox[0]) - 4.0 and lp.x <= float(mbox[2]) + 4.0 and lp.y >= float(mbox[1]) - 4.0 and lp.y <= float(mbox[3]) + 4.0:
					continue
				for q in stride:
					new_buf.append(buf[b0 + q])
				if has_uids and i < old_uids.size():
					new_uids.append(old_uids[i])
				if i < old_idx.size():
					new_idx.append(old_idx[i])
				kept += 1
			if kept < mm.instance_count:
				mm.instance_count = kept
				if kept > 0:
					mm.buffer = new_buf
				else:
					mmi.visible = false
				if has_uids:
					mmi.set_meta("krator_records", new_uids)
				if not old_idx.is_empty():
					mmi.set_meta("krator_index", new_idx)
				var km: Dictionary = (mmi.get_meta("krator", {}) as Dictionary).duplicate()
				km["count"] = kept
				mmi.set_meta("krator", km)


# ---------------------------------------------------------------- Dual-LOD 3D StreamFlora (Hero lv=2 <= 240 m, Mid lv=1 <= 2600 m)
func _ensure_flora_lib() -> void:
	if _flora_lib_ready:
		return
	_flora_lib_ready = true
	var pjson := dir + "/flora/protos.json"
	var wjson := dir + "/flora/world.json"
	if not FileAccess.file_exists(pjson) or not FileAccess.file_exists(wjson):
		return
	var pd = KData.read_json(pjson)
	if not (pd is Dictionary) or not (pd.get("protos") is Array):
		return
	var meta_by_key := {}
	for pr in pd["protos"]:
		if pr is Dictionary and pr.has("key"):
			meta_by_key[str(pr["key"])] = pr
	var lib_w := KratorWorld.build(wjson)
	_upgrade_oidong_lattice_trees(lib_w, false)
	var items := lib_w.get_node_or_null("Items")
	if items != null:
		for child in items.get_children():
			if not (child is MultiMeshInstance3D):
				continue
			var mmi := child as MultiMeshInstance3D
			var km: Dictionary = mmi.get_meta("krator", {})
			var nm := str(km.get("name", ""))
			if not nm.begins_with("flora/"):
				continue
			var parts_s := nm.split("/")
			if parts_s.size() < 2:
				continue
			var pkey := str(parts_s[1])
			var pm: Dictionary = meta_by_key.get(pkey, {})
			if not _flora_protos.has(pkey):
				_flora_protos[pkey] = {
					"H": float(pm.get("H", 10.0)),
					"crown_r": float(pm.get("crownR", 4.0)),
					"parts": []
				}
			var mm := mmi.multimesh
			if mm != null and mm.mesh != null:
				var mat_use: Material = mmi.material_override
				if not pkey.begins_with("ug|") and float(_flora_protos[pkey]["H"]) >= 1.8 and KratorFlora.is_foliage_crown_material(mat_use):
					var sm_src := mat_use as ShaderMaterial
					var cur_cc = sm_src.get_shader_parameter("crown_c")
					if cur_cc == null or (cur_cc is Vector4 and (cur_cc as Vector4).w <= 0.001):
						var sm_dup := sm_src.duplicate() as ShaderMaterial
						KratorFlora.apply_crown_dome_uniforms(mm.mesh, sm_dup)
						mat_use = sm_dup
				(_flora_protos[pkey]["parts"] as Array).append({
					"mesh": mm.mesh,
					"material": mat_use,
					"use_colors": mm.use_colors,
					"krator": km.duplicate()
				})
	lib_w.free()


# the nodes of a pool: one a part of the prototype. A band's pool is keyed "<prototype>@<band>" (0, 1, 2 a hero tree's by
# FLORA_BANDS; m the trees past the hero radius) and draws the part's far twin for that band
func _ensure_flora_pool(ckey: String) -> Array:
	if _stream_flora_pools.has(ckey):
		return _stream_flora_pools[ckey]
	var pkey := ckey.get_slice("@", 0)
	var band_err := _flora_band_error(ckey.get_slice("@", 1)) if ckey.contains("@") else 0.0
	var proto: Dictionary = _flora_protos.get(pkey, {})
	var parts: Array = proto.get("parts", [])
	var nodes := []
	var is_ug := pkey.begins_with("ug|")
	var lv := 2 if (is_ug or pkey.ends_with("|2") or pkey.ends_with("|s")) else 1
	var cast_sh := (not is_ug and lv == 2) or pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones")
	if flora_impostors and ckey.ends_with("@m") and not is_ug and float(proto.get("H", 0.0)) >= 3.5 and not parts.is_empty():
		var imp := KratorImpostor.for_flora_proto(pkey, parts)
		if imp.has("quad_mesh") and imp.has("material"):
			var imp_mmi := MultiMeshInstance3D.new()
			imp_mmi.name = ("FloraImp_%s" % ckey.replace("|", "_")).validate_node_name()
			var imp_mm := MultiMesh.new()
			imp_mm.transform_format = MultiMesh.TRANSFORM_3D
			imp_mm.use_colors = false
			imp_mm.use_custom_data = false
			imp_mm.mesh = imp["quad_mesh"]
			imp_mm.instance_count = 0
			imp_mmi.multimesh = imp_mm
			imp_mmi.material_override = imp["material"]
			imp_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			imp_mmi.visible = false
			imp_mmi.set_meta("flora_key", pkey)
			imp_mmi.set_meta("flora_lv", lv)
			imp_mmi.set_meta("flora_impostor", true)
			imp_mmi.set_meta("krator", (parts[0] as Dictionary).get("krator", {}))
			_stream_flora_root.add_child(imp_mmi)
			nodes.append(imp_mmi)
			_stream_flora_pools[ckey] = nodes
			return nodes
	for pi in parts.size():
		var pt: Dictionary = parts[pi]
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("Flora_%s_%d" % [ckey.replace("|", "_"), pi]).validate_node_name()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = bool(pt.get("use_colors", false))
		mm.use_custom_data = false
		mm.mesh = KratorCook.far_mesh(pt["mesh"], band_err) if band_err > 0.0 and pt["mesh"] is ArrayMesh else pt["mesh"]
		mm.instance_count = 0
		mmi.multimesh = mm
		mmi.material_override = pt["material"]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visible = false
		mmi.set_meta("flora_key", pkey)
		mmi.set_meta("flora_lv", lv)
		mmi.set_meta("krator", pt.get("krator", {}))
		_stream_flora_root.add_child(mmi)
		nodes.append(mmi)
	_stream_flora_pools[ckey] = nodes
	return nodes


# the error, in metres, a tree in a band may be drawn with: flora_lod_px pixels at the band's near edge
func _flora_band_error(band: String) -> float:
	if band == "m":
		return flora_lod_px * 420.0 * FLORA_PX_M
	var bi := int(band)
	return 0.0 if bi <= 0 else flora_lod_px * float(FLORA_BANDS[mini(bi, FLORA_BANDS.size()) - 1]) * FLORA_PX_M


func _fill_flora_pool(ckey: String, raw12: PackedFloat32Array, n_inst: int) -> bool:
	var nodes := _ensure_flora_pool(ckey)
	if nodes.is_empty():
		return false
	var cbuf := PackedFloat32Array()
	for mi in nodes:
		var mmi := mi as MultiMeshInstance3D
		var mm := mmi.multimesh
		mm.instance_count = n_inst
		if mm.use_colors:
			if cbuf.is_empty():
				cbuf.resize(n_inst * 16)
				for j in n_inst:
					var s0 := j * 12
					var d0 := j * 16
					for q in 12:
						cbuf[d0 + q] = raw12[s0 + q]
					cbuf[d0 + 12] = 1.0; cbuf[d0 + 13] = 1.0; cbuf[d0 + 14] = 1.0; cbuf[d0 + 15] = 1.0
			mm.buffer = cbuf
		else:
			mm.buffer = raw12
		mmi.visible = n_inst > 0 and flora_enabled
	return n_inst > 0


func set_flora_visible(on: bool) -> void:
	flora_enabled = on
	if _stream_flora_root != null:
		_stream_flora_root.visible = on
	if _grass != null:
		_grass.enabled = on
		if not on:
			_grass.clear_all()


func update_grass_near(cam_reg: Vector3, force := false) -> Dictionary:
	if _grass == null:
		return {}
	return _grass.update_at(self, cam_reg, force)


func request_grass_async(cam_reg: Vector3, force := false) -> void:
	if _grass == null:
		return
	_grass.sync_origin(origin)
	if not flora_enabled or not _grass.enabled:
		_grass.clear_all()
		return
	if not force and cam_reg.distance_squared_to(_grass._last_cam) < KratorWorldGrass.REBUILD_STEP_SQ:
		return
	var cam_gh := height_at(cam_reg.x, cam_reg.z)
	if is_finite(cam_gh) and (cam_reg.y - cam_gh > 88.0 or cam_reg.y - cam_gh < -2.2):
		_grass._last_cam = cam_reg
		_grass.clear_all()
		return
	if not monastery_room_at(cam_reg, 0.35).is_empty():
		_grass._last_cam = cam_reg
		_grass.clear_all()
		return
	if _grass_task >= 0:
		_grass_queued_cam = cam_reg
		_grass_has_queued = true
		return
	_grass._last_cam = cam_reg
	_grass_cam = cam_reg
	_grass_want_plume = KratorGroundLayers.plume_tex != null
	_grass_want_dress = KratorWorldGrass.dress
	_grass_snap = capture_flora_snapshot(Vector2(cam_reg.x, cam_reg.z), KratorWorldGrass.MID_R1 + 8.0, false)
	_grass_task = WorkerThreadPool.add_task(_run_grass_job, false, "krator grass")


func _run_grass_job() -> void:
	var so: Array = _grass_snap["origin"]
	_grass_res = KratorWorldGrass.build_buffers_from_snapshot(
		_grass_snap, _grass_cam, float(so[0]), float(so[1]), float(so[2]), _grass_want_plume, _grass_want_dress
	)


static func _ug_mul32(a: int, b: int) -> int:
	return (a * (b & 0xFFFF) + (((a * (b >> 16)) & 0xFFFF) << 16)) & 0xFFFFFFFF


static func _ug_hash(x: int, z: int, s: int) -> int:
	var h := _ug_mul32(x & 0xFFFFFFFF, 1597334677) ^ _ug_mul32(z & 0xFFFFFFFF, 3812015801) ^ _ug_mul32(s & 0xFFFFFFFF, 2654435769)
	h ^= h >> 16
	h = _ug_mul32(h, 2146121005)
	h ^= h >> 15
	h = _ug_mul32(h, 2221713035)
	return (h ^ (h >> 16)) & 0x7FFFFFFF


static func _ug_u01(h: int) -> float:
	return float(h & 0xFFFFFF) / 16777216.0


static func _ensure_srgb_lut() -> PackedFloat32Array:
	if _srgb_lut.size() == 256:
		return _srgb_lut
	var lut := PackedFloat32Array()
	lut.resize(256)
	for i in 256:
		lut[i] = Color(float(i) / 255.0, 0.0, 0.0, 1.0).srgb_to_linear().r
	_srgb_lut = lut
	return _srgb_lut


func _ensure_road_and_built_caches() -> void:
	var cell_s := 64.0
	if not _road_hash_ready:
		_road_hash_ready = true
		_road_hash.clear()
		_mon_specs.clear()
		for p in index.get("places", []):
			if p is Dictionary and p.get("monastery") is Dictionary:
				_mon_specs.append(p["monastery"])
		var all_hash_roads: Array = (index.get("roads", []) as Array).duplicate()
		if stream_villages != null:
			for p_rd in index.get("places", []):
				if p_rd is Dictionary and (p_rd as Dictionary).get("box") is Array:
					var pd: Dictionary = p_rd
					var has_sp := (pd.get("monastery") is Dictionary) or (pd.get("arcology") is Dictionary)
					for vrd2 in _place_village_roads_for_box(pd["box"], index.get("roads", []), has_sp):
						all_hash_roads.append(vrd2)
		var tmp_road := {}   # ck -> Array of floats
		for rd in all_hash_roads:
			var pts: Array = rd.get("pts", [])
			var clear_r := (float(rd["hw_ribbon"]) + float(rd.get("sh_ribbon", 1.15)) * 0.55) if rd.has("hw_ribbon") else (3.75 if str(rd.get("kind", "")) == "link" else 2.85)
			var bin_r := clear_r + 5.5
			for k in range(pts.size() - 1):
				var ax := float(pts[k][0]); var az := float(pts[k][1])
				var bx := float(pts[k + 1][0]); var bz := float(pts[k + 1][1])
				var vx := bx - ax; var vz := bz - az
				var l2 := vx * vx + vz * vz
				var inv_l2 := (1.0 / l2) if l2 > 1e-4 else 0.0
				var gx0 := int(floor((minf(ax, bx) - bin_r) / cell_s))
				var gx1 := int(floor((maxf(ax, bx) + bin_r) / cell_s))
				var gz0 := int(floor((minf(az, bz) - bin_r) / cell_s))
				var gz1 := int(floor((maxf(az, bz) + bin_r) / cell_s))
				for gz in range(gz0, gz1 + 1):
					for gx in range(gx0, gx1 + 1):
						var ck := gx * 100003 + gz
						var arr_r: Array
						if tmp_road.has(ck):
							arr_r = tmp_road[ck]
						else:
							arr_r = []
							tmp_road[ck] = arr_r
						arr_r.append(ax); arr_r.append(az); arr_r.append(vx); arr_r.append(vz); arr_r.append(inv_l2); arr_r.append(clear_r)
		for ck0 in tmp_road:
			_road_hash[ck0] = PackedFloat32Array(tmp_road[ck0] as Array)
	var bkeys := PackedStringArray()
	for pk_open in places_open:
		bkeys.append(str(pk_open))
	bkeys.sort()
	var cur_bkey := "|".join(bkeys) + "#" + str(stream_villages.keep_clear_vols.size() if stream_villages != null else 0)
	if _built_hash_key != cur_bkey:
		_built_hash_key = cur_bkey
		_built_vols.clear()
		_built_hash.clear()
		# Each entry in _built_vols is 6 floats: [bx, bz, cos_ry, sin_ry, hw, hd]
		#   - hd > 0.0: oriented rectangle (OBB) with half-extents hw x hd (prevents grass clipping into square podium corners!)
		#   - hd <= 0.0: radial disc with radius hw (r^2 = hw * hw)
		if stream_villages != null:
			for vv in stream_villages.keep_clear_vols:
				var vr := sqrt(maxf(0.0, float(vv[2])))
				_built_vols.append([float(vv[0]), float(vv[1]), 1.0, 0.0, vr, -1.0])
			for pid_v in places_open:
				var p_v := place(str(pid_v))
				if p_v.get("box") is Array:
					for iv_raw in stream_villages.in_place_villages_in_box(p_v["box"]):
						var iv: Dictionary = iv_raw
						if str(iv.get("kind", "")) == "village":
							_built_vols.append([float(iv.get("x", 0.0)), float(iv.get("z", 0.0)), 1.0, 0.0, 12.0, -1.0])
						for irec in iv.get("records", []):
							if irec is Dictionary:
								var iry := float(irec.get("ry", 0.0))
								var ihw := 0.5 * float(irec.get("w", 12.0)) + 2.35
								var ihd := 0.5 * float(irec.get("d", 12.0)) + 2.35
								_built_vols.append([float(irec.get("x", 0.0)), float(irec.get("z", 0.0)), cos(iry), sin(iry), ihw, ihd])
		for pid in places_open:
			if str(pid) == "sq80bzd7ep":
				_built_vols.append([-153994.8, -26319.5, 1.0, 0.0, 3.6, -1.0])
			var p := place(str(pid))
			if p.get("arcology") is Dictionary and p["arcology"].get("at") is Array:
				var aat: Array = p["arcology"]["at"]
				_built_vols.append([float(aat[0]), float(aat[2]), 1.0, 0.0, 520.0, -1.0])
				_built_vols.append_array(_arcology_vols(p["arcology"], (places_open[pid] as Node3D).get_node_or_null("Arcology/Homes")))
			var pw: Node3D = places_open[pid]
			var tags: Dictionary = pw.get_meta("tags", {}) if pw.has_meta("tags") else {}
			for rk in tags:
				var rec = tags[rk]
				if rec is Dictionary and str(rec.get("class", "")) == "building" and rec.get("at") is Array and rec.get("size") is Array:
					var rat: Array = rec["at"]
					var rsz: Array = rec["size"]
					var rry := float(rec.get("ry", 0.0))
					# Include +2.35 m podium/footing flare margin so 3D grass never clips into sloped stone podiums or corners!
					var bhw := 0.5 * float(rsz[0]) + 2.35
					var bhd := 0.5 * float(rsz[1]) + 2.35
					if bhw <= 45.0 and bhd <= 45.0:
						_built_vols.append([float(rat[0]), float(rat[2]), cos(rry), sin(rry), bhw, bhd])
			var mon_n := pw.get_node_or_null("Monastery") as Node3D
			if mon_n != null and mon_n.has_meta("monastery") and mon_n.has_meta("tags"):
				var M: Dictionary = mon_n.get_meta("monastery")
				var mat_at: Array = M.get("at", [0.0, 0.0, 0.0])
				var m_orig := Vector3(float(mat_at[0]), float(mat_at[1]), float(mat_at[2]))
				var m_ry := float(M.get("ry", 0.0))
				var m_rot := Basis(Vector3.UP, m_ry)
				var mtags: Dictionary = mon_n.get_meta("tags")
				for mrk in mtags:
					var mrec = mtags[mrk]
					if not (mrec is Dictionary) or not (mrec.get("at") is Array):
						continue
					var mcls := str(mrec.get("class", ""))
					var mkind := str(mrec.get("kind", ""))
					var mkey := str(mrec.get("key", ""))
					if mcls != "building" or mkind == "wall" or mkey.find("mani_wall") >= 0:
						continue
					var m_at: Array = mrec["at"]
					var wpt := m_orig + m_rot * Vector3(float(m_at[0]), 0.0, float(m_at[2]))
					if mrec.get("size") is Array:
						var msz: Array = mrec["size"]
						var mhw := 0.5 * float(msz[0]) + 0.55
						var mhd := 0.5 * float(msz[1]) + 0.55
						if maxf(mhw, mhd) < 2.0 or maxf(mhw, mhd) > 40.0:
							continue
						var tot_ry := m_ry + float(mrec.get("ry", 0.0))
						_built_vols.append([wpt.x, wpt.z, cos(tot_ry), sin(tot_ry), mhw, mhd])
					else:
						var mrad := float(mrec.get("r", 0.0))
						if mrad < 2.0 or mrad > 38.0:
							continue
						_built_vols.append([wpt.x, wpt.z, 1.0, 0.0, mrad + 0.55, -1.0])
		var tmp_built := {}   # ck -> Array of 6-float tuples
		for bv in _built_vols:
			var bvx := float(bv[0]); var bvz := float(bv[1])
			var bcos := float(bv[2]); var bsin := float(bv[3])
			var bhw := float(bv[4]); var bhd := float(bv[5])
			var bvr := sqrt(bhw * bhw + bhd * bhd) if bhd > 0.0 else bhw
			var bgx0 := int(floor((bvx - bvr) / cell_s))
			var bgx1 := int(floor((bvx + bvr) / cell_s))
			var bgz0 := int(floor((bvz - bvr) / cell_s))
			var bgz1 := int(floor((bvz + bvr) / cell_s))
			for bgz in range(bgz0, bgz1 + 1):
				for bgx in range(bgx0, bgx1 + 1):
					var bck := bgx * 100003 + bgz
					var arr_b: Array
					if tmp_built.has(bck):
						arr_b = tmp_built[bck]
					else:
						arr_b = []
						tmp_built[bck] = arr_b
					arr_b.append(bvx); arr_b.append(bvz); arr_b.append(bcos); arr_b.append(bsin); arr_b.append(bhw); arr_b.append(bhd)
		for bck0 in tmp_built:
			_built_hash[bck0] = PackedFloat32Array(tmp_built[bck0] as Array)


static func is_clear_in_caches(x: float, z: float, extra_pad: float, mon_specs: Array, built_hash: Dictionary, road_hash: Dictionary) -> bool:
	for M in mon_specs:
		var mbox: Array = M.get("box", [])
		if mbox.size() >= 4:
			var lp := _monastery_local_static(M, x, z)
			if extra_pad >= 0.9:
				if lp.x >= float(mbox[0]) - 6.0 and lp.x <= float(mbox[2]) + 6.0 and lp.y >= float(mbox[1]) - 6.0 and lp.y <= float(mbox[3]) + 6.0:
					return false
			else:
				if absf(lp.x) <= 104.0 and lp.y >= 6.0 and lp.y <= 164.0:
					return false
				if absf(lp.x) <= 14.2 and lp.y >= -210.0 and lp.y <= 22.0:
					return false
				if Vector2(lp.x, lp.y - (-168.0)).length() <= 27.8:
					return false
				if lp.x >= -61.0 and lp.x <= -23.0 and lp.y >= -151.0 and lp.y <= -119.0:
					return false
				if absf(lp.x - (-50.0)) <= 23.0 and absf(lp.y - (-30.0)) <= 16.0:
					return false
	var ck := int(floor(x / 64.0)) * 100003 + int(floor(z / 64.0))
	if built_hash.has(ck):
		var bh: PackedFloat32Array = built_hash[ck]
		for bi in range(0, bh.size(), 6):
			var dx := x - bh[bi]
			var dz := z - bh[bi + 1]
			var bhw := bh[bi + 4] + extra_pad
			var bhd := bh[bi + 5]
			if bhd > 0.0:
				var bcos := bh[bi + 2]
				var bsin := bh[bi + 3]
				var lx_b := dx * bcos - dz * bsin
				var lz_b := dx * bsin + dz * bcos
				if absf(lx_b) <= bhw and absf(lz_b) <= bhd + extra_pad:
					return false
			else:
				if dx * dx + dz * dz <= bhw * bhw:
					return false
	if road_hash.has(ck):
		var rh: PackedFloat32Array = road_hash[ck]
		for ri in range(0, rh.size(), 6):
			var ax := rh[ri]; var az := rh[ri + 1]
			var vx := rh[ri + 2]; var vz := rh[ri + 3]
			var inv_l2 := rh[ri + 4]
			var t := clampf(((x - ax) * vx + (z - az) * vz) * inv_l2, 0.0, 1.0) if inv_l2 > 0.0 else 0.0
			var px := ax + vx * t - x
			var pz := az + vz * t - z
			var thr := rh[ri + 5] + extra_pad
			if px * px + pz * pz <= thr * thr:
				return false
	return true


# Upgrade untextured unit-box MultiMesh bridges (`bridge deck~*`, `bridge para~*`, `bridge pier~*`, `bridge arch~*`)
# into clean mitered world-space PBR stone MeshInstance3D nodes under `Buckets` (eliminates non-uniform MultiMesh
# shadow-bias blocks AND adds full StaticBody3D trimesh collision via collide_case!).
func _upgrade_place_bridges(w: Node3D) -> void:
	var items := w.get_node_or_null("Items")
	if items == null:
		return
	var bridge_mmis: Array = []
	for ch in items.get_children():
		if ch is MultiMeshInstance3D:
			var km: Dictionary = ch.get_meta("krator", {}) if ch.has_meta("krator") else {}
			var knm := str(km.get("name", ch.name)).to_lower()
			if knm.begins_with("bridge "):
				bridge_mmis.append([ch, knm])
	if bridge_mmis.is_empty():
		return
	var buckets := w.get_node_or_null("Buckets") as Node3D
	if buckets == null:
		buckets = Node3D.new()
		buckets.name = "Buckets"
		w.add_child(buckets)

	var deck_xfs: Array = []
	var para_xfs: Array = []
	var masonry_xfs: Array = []
	for pair_raw in bridge_mmis:
		var pair: Array = pair_raw
		var mmi := pair[0] as MultiMeshInstance3D
		var nm := str(pair[1])
		var mm := mmi.multimesh
		if mm == null or mm.instance_count <= 0:
			continue
		for i in mm.instance_count:
			var xf := mmi.transform * mm.get_instance_transform(i)
			if nm.begins_with("bridge deck"):
				deck_xfs.append(xf)
			elif nm.begins_with("bridge para"):
				para_xfs.append(xf)
			else:
				masonry_xfs.append(xf)

	# Build PBR stone materials from Longsong's library pack if present, else clean stone shader material
	var tex_dir := dir + "/places/sq80bzd7ep-monastery/tex"
	var mat_deck := _make_bridge_stone_mat(tex_dir, "paving", Color(0.66, 0.63, 0.58), 3.0)
	var mat_mason := _make_bridge_stone_mat(tex_dir, "ashlar", Color(0.70, 0.67, 0.62), 2.0)

	# Cluster deck_xfs into separate bridge spans (a Place can hold multiple river/stream bridges!)
	var deck_clusters: Array = []
	var used := PackedByteArray()
	used.resize(deck_xfs.size())
	used.fill(0)
	for i in deck_xfs.size():
		if used[i] != 0:
			continue
		var comp: Array = []
		var q: Array = [i]
		used[i] = 1
		while not q.is_empty():
			var cur: int = int(q.pop_back())
			var cxf := deck_xfs[cur] as Transform3D
			comp.append(cxf)
			for j in deck_xfs.size():
				if used[j] == 0 and cxf.origin.distance_to((deck_xfs[j] as Transform3D).origin) < 28.0:
					used[j] = 1
					q.append(j)
		deck_clusters.append(comp)

	var st_deck := SurfaceTool.new()
	st_deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	for comp_d in deck_clusters:
		_emit_stitched_bridge_chain(st_deck, comp_d as Array, 3.0)

	var st_mason := SurfaceTool.new()
	st_mason.begin(Mesh.PRIMITIVE_TRIANGLES)
	if not para_xfs.is_empty() and not deck_clusters.is_empty():
		var para_by_comp: Array = []
		for _ci in deck_clusters.size():
			para_by_comp.append([])
		for pxf_raw in para_xfs:
			var pxf := pxf_raw as Transform3D
			var best_ci := 0
			var best_d2 := INF
			for ci in deck_clusters.size():
				for dxf_raw in (deck_clusters[ci] as Array):
					var d2 := pxf.origin.distance_squared_to((dxf_raw as Transform3D).origin)
					if d2 < best_d2:
						best_d2 = d2
						best_ci = ci
			(para_by_comp[best_ci] as Array).append(pxf)
		for ci in deck_clusters.size():
			var d_comp: Array = deck_clusters[ci]
			var p_comp: Array = para_by_comp[ci]
			if p_comp.is_empty() or d_comp.is_empty():
				continue
			# Find principal axis across ALL deck segments in this bridge
			var c_min: Vector3 = (d_comp[0] as Transform3D).origin
			var c_max: Vector3 = c_min
			var max_span2 := -1.0
			for a_raw in d_comp:
				for b_raw in d_comp:
					var sp2 := (a_raw as Transform3D).origin.distance_squared_to((b_raw as Transform3D).origin)
					if sp2 > max_span2:
						max_span2 = sp2
						c_min = (a_raw as Transform3D).origin
						c_max = (b_raw as Transform3D).origin
			var b_dir := Vector2(c_max.x - c_min.x, c_max.z - c_min.z)
			if b_dir.length_squared() < 1e-4:
				var bz := (d_comp[0] as Transform3D).basis.z
				b_dir = Vector2(bz.x, bz.z)
			b_dir = b_dir.normalized()
			var b_nrm := Vector2(-b_dir.y, b_dir.x)
			var para_l: Array = []
			var para_r: Array = []
			for pxf_c in p_comp:
				var pxf2 := pxf_c as Transform3D
				var side := (pxf2.origin.x - c_min.x) * b_nrm.x + (pxf2.origin.z - c_min.z) * b_nrm.y
				if side < 0.0:
					para_l.append(pxf2)
				else:
					para_r.append(pxf2)
			_emit_stitched_bridge_chain(st_mason, para_l, 2.0)
			_emit_stitched_bridge_chain(st_mason, para_r, 2.0)
	else:
		for pxf_raw in para_xfs:
			_emit_world_box(st_mason, pxf_raw as Transform3D, 2.0)
	for mxf_raw in masonry_xfs:
		var mxf := mxf_raw as Transform3D
		# Inset arch/pier crowns 8 cm below carriageway top so arches never poke or shadow-bias through BridgeDeck!
		mxf.origin.y -= 0.08
		_emit_world_box(st_mason, mxf, 2.0)

	var deck_mesh := st_deck.commit()
	if deck_mesh != null and deck_mesh.get_surface_count() > 0:
		var d_mi := MeshInstance3D.new()
		d_mi.name = "BridgeDeck"
		d_mi.mesh = deck_mesh
		d_mi.material_override = mat_deck
		d_mi.set_meta("krator", {"kit": "world", "label": "Stone bridge carriageway"})
		buckets.add_child(d_mi)

	var mason_mesh := st_mason.commit()
	if mason_mesh != null and mason_mesh.get_surface_count() > 0:
		var m_mi := MeshInstance3D.new()
		m_mi.name = "BridgeMasonry"
		m_mi.mesh = mason_mesh
		m_mi.material_override = mat_mason
		m_mi.set_meta("krator", {"kit": "world", "label": "Stone bridge piers, arches & parapets"})
		buckets.add_child(m_mi)

	for pair_f in bridge_mmis:
		var mmi := (pair_f as Array)[0] as Node
		items.remove_child(mmi)
		mmi.free()


# Small Order of Historians wayside chorten & prayer-wheel shrine on the left shoulder of the Oidong spawn road
# (`x = -153994.8, z = -26319.5`, ~18.5 m ahead and ~5.2 m left of the default walker at `-154000.2, -26337.9`).
func _build_oidong_wayside_shrine(w: Node3D) -> void:
	var pg := (w.get_meta("ground", null) if w.has_meta("ground") else null) as MeshInstance3D
	var po: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	var sx_reg := -153994.8
	var sz_reg := -26319.5
	var lx := sx_reg - float(po[0])
	var lz := sz_reg - float(po[2])
	var gy := 2074.3 - float(po[1])
	if pg != null:
		var th := terrain_tri_height(pg, lx, lz)
		if is_finite(th):
			gy = th
	var sy_reg := gy + float(po[1])

	var tex_dir := dir + "/places/sq80bzd7ep-monastery/tex"
	var mat_pave := _make_bridge_stone_mat(tex_dir, "paving", Color(0.66, 0.63, 0.58), 1.8)
	var mat_ash := _make_bridge_stone_mat(tex_dir, "ashlar", Color(0.72, 0.69, 0.64), 1.6)
	var mat_white := _make_bridge_stone_mat(tex_dir, "wall", Color(0.93, 0.90, 0.85), 1.8)
	var mat_red := _make_bridge_stone_mat(tex_dir, "redwash", Color(0.58, 0.18, 0.14), 1.6)
	var mat_terra := _make_bridge_stone_mat(tex_dir, "terra", Color(0.68, 0.30, 0.20), 1.2)
	var mat_wood := _make_bridge_stone_mat(tex_dir, "wood", Color(0.32, 0.21, 0.14), 1.2)
	var mat_mani := _make_bridge_stone_mat(tex_dir, "mani", Color(0.64, 0.62, 0.58), 0.9)

	var mat_gilt := StandardMaterial3D.new()
	mat_gilt.albedo_color = Color(0.90, 0.72, 0.30)
	mat_gilt.metallic = 0.82
	mat_gilt.roughness = 0.26
	var gilt_alb := _load_webp_tex(tex_dir + "/gilt.albedo.webp")
	if gilt_alb != null:
		mat_gilt.albedo_texture = gilt_alb

	var mat_wheel := StandardMaterial3D.new()
	mat_wheel.albedo_color = Color(0.92, 0.76, 0.36)
	mat_wheel.metallic = 0.72
	mat_wheel.roughness = 0.32
	var wh_alb := _load_webp_tex(tex_dir + "/wheel.albedo.webp")
	if wh_alb != null:
		mat_wheel.albedo_texture = wh_alb
		mat_wheel.uv1_scale = Vector3(2.0, 1.0, 1.0)
	var wh_nrm := _load_webp_tex(tex_dir + "/wheel.normal.webp")
	if wh_nrm != null:
		mat_wheel.normal_enabled = true
		mat_wheel.normal_texture = wh_nrm

	var mat_white_std := StandardMaterial3D.new()
	mat_white_std.albedo_color = Color(0.94, 0.91, 0.86)
	mat_white_std.roughness = 0.86
	var wl_alb := _load_webp_tex(tex_dir + "/wall.albedo.webp")
	if wl_alb != null:
		mat_white_std.albedo_texture = wl_alb
		mat_white_std.uv1_scale = Vector3(2.0, 1.5, 1.0)

	# Face `-X / -Z` obliquely (`yaw = -1.82 rad`) toward travelers approaching from the Oidong spawn!
	var shrine := Node3D.new()
	shrine.name = "OidongWaysideShrine"
	shrine.position = Vector3(lx, gy, lz)
	shrine.rotation.y = -1.82
	w.add_child(shrine)

	var add_uv_part := func(nm: String, mat: Material, boxes: Array, with_col: bool) -> MeshInstance3D:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for b_raw in boxes:
			var b: Array = b_raw
			var bpos: Vector3 = b[0]
			var bsz: Vector3 = b[1]
			var brot: Vector3 = b[2] if b.size() >= 3 else Vector3.ZERO
			var bsc: float = float(b[3]) if b.size() >= 4 else 1.6
			var bxf := Transform3D(Basis.from_euler(brot).scaled(bsz), bpos)
			_emit_world_box(st, bxf, bsc)
		var msh := st.commit()
		var mi := MeshInstance3D.new()
		mi.name = nm
		mi.mesh = msh
		mi.material_override = mat
		mi.set_meta("krator", {"kit": "historians", "label": "Oidong Wayside Chorten & Prayer-Wheel Shrine"})
		if with_col and msh != null and msh.get_surface_count() > 0:
			var shp := msh.create_trimesh_shape()
			if shp != null:
				var sb := StaticBody3D.new()
				sb.name = "Collision"
				sb.set_meta("krator_wayside_shrine", true)
				var cs := CollisionShape3D.new()
				cs.shape = shp
				sb.add_child(cs)
				mi.add_child(sb)
		shrine.add_child(mi)
		return mi

	# 1. Stepped stone apron + road-facing steps (embedded -0.55 m into road verge so zero floating!)
	add_uv_part.call("ShrinePaving", mat_pave, [
		[Vector3(0.0, -0.16, 0.0), Vector3(3.40, 0.68, 2.55), Vector3.ZERO, 1.8],
		[Vector3(0.0, -0.24, 1.48), Vector3(2.35, 0.34, 0.44), Vector3.ZERO, 1.8],
	], true)

	# 2. Ashlar curbs, lion-throne chorten base, prayer-rack sill & traveler stone bench
	add_uv_part.call("ShrineAshlar", mat_ash, [
		[Vector3(-0.78, 0.50, -0.18), Vector3(1.42, 0.64, 1.42), Vector3.ZERO, 1.5],
		[Vector3(-0.78, 0.91, -0.18), Vector3(1.18, 0.20, 1.18), Vector3.ZERO, 1.5],
		[Vector3(-0.78, 1.08, -0.18), Vector3(1.02, 0.16, 1.02), Vector3.ZERO, 1.5],
		[Vector3(0.84, 0.42, -0.12), Vector3(1.42, 0.48, 0.54), Vector3.ZERO, 1.5],
		[Vector3(1.22, 0.36, 0.86), Vector3(0.78, 0.36, 0.42), Vector3(0.0, -0.25, 0.0), 1.5],
	], true)

	# 3. Whitewashed battered chorten relic body + redwash frieze & harmika
	add_uv_part.call("ShrineWhite", mat_white, [
		[Vector3(-0.78, 1.52, -0.18), Vector3(0.90, 0.74, 0.90), Vector3.ZERO, 1.6],
	], true)
	var bumpa := MeshInstance3D.new()
	var bcyl := CylinderMesh.new()
	bcyl.top_radius = 0.46
	bcyl.bottom_radius = 0.52
	bcyl.height = 0.72
	bcyl.radial_segments = 16
	bumpa.mesh = bcyl
	bumpa.position = Vector3(-0.78, 1.98, -0.18)
	bumpa.material_override = mat_white_std
	shrine.add_child(bumpa)

	var bcap := MeshInstance3D.new()
	var bsph := SphereMesh.new()
	bsph.radius = 0.47
	bsph.height = 0.46
	bsph.is_hemisphere = true
	bcap.mesh = bsph
	bcap.position = Vector3(-0.78, 2.30, -0.18)
	bcap.material_override = mat_white_std
	shrine.add_child(bcap)

	add_uv_part.call("ShrineRedwash", mat_red, [
		[Vector3(-0.78, 2.60, -0.18), Vector3(0.56, 0.30, 0.56), Vector3.ZERO, 1.2],
		[Vector3(-0.78, 1.88, 0.30), Vector3(0.42, 0.52, 0.10), Vector3.ZERO, 1.0],
		[Vector3(0.84, 2.02, -0.12), Vector3(1.66, 0.14, 0.88), Vector3.ZERO, 1.2],
	], false)

	# Butter-lamp shrine niche + glowing flame + OmniLight3D
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.08, 0.06, 0.05)
	dark_mat.roughness = 0.95
	var niche := MeshInstance3D.new()
	var nbox := BoxMesh.new()
	nbox.size = Vector3(0.28, 0.38, 0.08)
	niche.mesh = nbox
	niche.position = Vector3(-0.78, 1.88, 0.33)
	niche.material_override = dark_mat
	shrine.add_child(niche)

	var flame_mat := StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(1.0, 0.80, 0.36)
	var flame := MeshInstance3D.new()
	var fsph := SphereMesh.new()
	fsph.radius = 0.045
	fsph.height = 0.11
	flame.mesh = fsph
	flame.position = Vector3(-0.78, 1.80, 0.36)
	flame.material_override = flame_mat
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shrine.add_child(flame)

	var lamp_lt := OmniLight3D.new()
	lamp_lt.position = Vector3(-0.78, 1.84, 0.52)
	lamp_lt.light_color = Color(1.0, 0.74, 0.36)
	lamp_lt.light_energy = 0.95
	lamp_lt.omni_range = 6.2
	lamp_lt.omni_attenuation = 1.4
	shrine.add_child(lamp_lt)

	# 4. 13-ring gilt bronze spire + sun/moon finial
	var spire := MeshInstance3D.new()
	var scyl := CylinderMesh.new()
	scyl.top_radius = 0.07
	scyl.bottom_radius = 0.23
	scyl.height = 0.98
	scyl.radial_segments = 16
	spire.mesh = scyl
	spire.position = Vector3(-0.78, 3.24, -0.18)
	spire.material_override = mat_gilt
	shrine.add_child(spire)

	var parasol := MeshInstance3D.new()
	var pcyl := CylinderMesh.new()
	pcyl.top_radius = 0.24
	pcyl.bottom_radius = 0.18
	pcyl.height = 0.06
	parasol.mesh = pcyl
	parasol.position = Vector3(-0.78, 3.76, -0.18)
	parasol.material_override = mat_gilt
	shrine.add_child(parasol)

	var sun_fin := MeshInstance3D.new()
	var sfs := SphereMesh.new()
	sfs.radius = 0.09
	sfs.height = 0.18
	sun_fin.mesh = sfs
	sun_fin.position = Vector3(-0.78, 3.92, -0.18)
	sun_fin.material_override = mat_gilt
	shrine.add_child(sun_fin)

	# 5. Timber prayer-wheel rack + terracotta roof + leaned mani stones + 3 animated brass prayer wheels!
	add_uv_part.call("ShrineTimber", mat_wood, [
		[Vector3(0.22, 1.32, -0.12), Vector3(0.11, 1.38, 0.11), Vector3.ZERO, 1.0],
		[Vector3(1.46, 1.32, -0.12), Vector3(0.11, 1.38, 0.11), Vector3.ZERO, 1.0],
		[Vector3(0.84, 1.92, -0.12), Vector3(1.52, 0.10, 0.14), Vector3.ZERO, 1.0],
		[Vector3(0.84, 0.72, -0.12), Vector3(1.40, 0.08, 0.14), Vector3.ZERO, 1.0],
		# Tall prayer-flag pole on back-left corner
		[Vector3(-1.42, 2.35, -0.82), Vector3(0.09, 4.40, 0.09), Vector3.ZERO, 1.0],
	], true)

	add_uv_part.call("ShrineRoof", mat_terra, [
		[Vector3(0.84, 2.18, -0.32), Vector3(1.78, 0.09, 0.56), Vector3(-0.34, 0.0, 0.0), 1.1],
		[Vector3(0.84, 2.18, 0.08), Vector3(1.78, 0.09, 0.56), Vector3(0.34, 0.0, 0.0), 1.1],
	], false)

	add_uv_part.call("ShrineManiStones", mat_mani, [
		[Vector3(-0.08, 0.42, 0.62), Vector3(0.46, 0.44, 0.08), Vector3(-0.18, 0.12, 0.0), 0.8],
		[Vector3(0.42, 0.36, 0.22), Vector3(0.40, 0.36, 0.08), Vector3(-0.16, -0.05, 0.0), 0.8],
		[Vector3(0.95, 0.38, 0.22), Vector3(0.44, 0.40, 0.08), Vector3(-0.16, 0.08, 0.0), 0.8],
	], false)

	var mat_axle := StandardMaterial3D.new()
	mat_axle.albedo_color = Color(0.18, 0.15, 0.12)
	mat_axle.metallic = 0.82
	mat_axle.roughness = 0.38

	# Snug StaticBody3D around the prayer-wheel bay so double-clicking directly on the brass wheels triggers the shrine
	var wheel_hit_sb := StaticBody3D.new()
	wheel_hit_sb.name = "PrayerWheelHitbox"
	wheel_hit_sb.set_meta("krator_wayside_shrine", true)
	var wheel_hit_cs := CollisionShape3D.new()
	var wheel_hit_box := BoxShape3D.new()
	wheel_hit_box.size = Vector3(1.32, 1.18, 0.36)
	wheel_hit_cs.shape = wheel_hit_box
	wheel_hit_cs.position = Vector3(0.84, 1.32, -0.12)
	wheel_hit_sb.add_child(wheel_hit_cs)
	shrine.add_child(wheel_hit_sb)

	var wheel_nodes: Array = []
	for wi in 3:
		var wx := 0.42 + float(wi) * 0.42

		# Continuous forged-iron vertical axle spindle connecting lower sill rail (y=0.72) through wheel to upper crossbeam (y=1.92)
		var axle_mi := MeshInstance3D.new()
		var axle_cyl := CylinderMesh.new()
		axle_cyl.top_radius = 0.022
		axle_cyl.bottom_radius = 0.022
		axle_cyl.height = 1.28
		axle_cyl.radial_segments = 12
		axle_mi.mesh = axle_cyl
		axle_mi.position = Vector3(wx, 1.32, -0.12)
		axle_mi.material_override = mat_axle
		shrine.add_child(axle_mi)

		# Lower & upper brass bearing collars seated flush against the timber rails
		for b_spec in [[0.785, 0.042, 0.056], [1.845, 0.056, 0.042]]:
			var b_mi := MeshInstance3D.new()
			var b_cyl := CylinderMesh.new()
			b_cyl.top_radius = float(b_spec[1])
			b_cyl.bottom_radius = float(b_spec[2])
			b_cyl.height = 0.055
			b_cyl.radial_segments = 14
			b_mi.mesh = b_cyl
			b_mi.position = Vector3(wx, float(b_spec[0]), -0.12)
			b_mi.material_override = mat_gilt
			shrine.add_child(b_mi)

		var wpiv := Node3D.new()
		wpiv.name = "PrayerWheel_%d" % wi
		wpiv.position = Vector3(wx, 1.32, -0.12)
		shrine.add_child(wpiv)

		var wmi := MeshInstance3D.new()
		var wcyl := CylinderMesh.new()
		wcyl.top_radius = 0.135
		wcyl.bottom_radius = 0.135
		wcyl.height = 0.48
		wcyl.radial_segments = 18
		wmi.mesh = wcyl
		wmi.material_override = mat_wheel
		wpiv.add_child(wmi)

		# Raised gilt mantra ribs + governor bead weight so spinning motion reads crisply
		for ri in 4:
			var ra := float(ri) * PI * 0.5
			var rib_mi := MeshInstance3D.new()
			var rib_bx := BoxMesh.new()
			rib_bx.size = Vector3(0.016, 0.44, 0.022)
			rib_mi.mesh = rib_bx
			rib_mi.position = Vector3(sin(ra) * 0.136, 0.0, cos(ra) * 0.136)
			rib_mi.rotation.y = ra
			rib_mi.material_override = mat_gilt
			wpiv.add_child(rib_mi)

		var gov_arm := MeshInstance3D.new()
		var gov_cyl := CylinderMesh.new()
		gov_cyl.top_radius = 0.006
		gov_cyl.bottom_radius = 0.006
		gov_cyl.height = 0.09
		gov_arm.mesh = gov_cyl
		gov_arm.position = Vector3(0.155, -0.02, 0.0)
		gov_arm.rotation.z = 0.38
		gov_arm.material_override = mat_axle
		wpiv.add_child(gov_arm)

		var gov_wt := MeshInstance3D.new()
		var gov_sph := SphereMesh.new()
		gov_sph.radius = 0.024
		gov_sph.height = 0.048
		gov_wt.mesh = gov_sph
		gov_wt.position = Vector3(0.172, -0.065, 0.0)
		gov_wt.material_override = mat_gilt
		wpiv.add_child(gov_wt)

		for cy_off in [-0.24, 0.24]:
			var cap_mi := MeshInstance3D.new()
			var ccyl := CylinderMesh.new()
			ccyl.top_radius = 0.15
			ccyl.bottom_radius = 0.15
			ccyl.height = 0.04
			cap_mi.mesh = ccyl
			cap_mi.position = Vector3(0.0, cy_off, 0.0)
			cap_mi.material_override = mat_gilt
			wpiv.add_child(cap_mi)

			var hub_mi := MeshInstance3D.new()
			var hcyl := CylinderMesh.new()
			hcyl.top_radius = 0.028 if cy_off > 0.0 else 0.056
			hcyl.bottom_radius = 0.056 if cy_off > 0.0 else 0.028
			hcyl.height = 0.048
			hcyl.radial_segments = 14
			hub_mi.mesh = hcyl
			hub_mi.position = Vector3(0.0, cy_off + (0.042 if cy_off > 0.0 else -0.042), 0.0)
			hub_mi.material_override = mat_gilt
			wpiv.add_child(hub_mi)
		wheel_nodes.append(wpiv)

	# 6. Colorful Lungta prayer flags strung from flag-mast crown (-1.42, 4.42, -0.82) to prayer-rack eave (1.46, 2.15, -0.12)
	var p0 := Vector3(-1.42, 4.42, -0.82)
	var p1 := Vector3(1.46, 2.15, -0.12)
	var cord_mat := StandardMaterial3D.new()
	cord_mat.albedo_color = Color(0.28, 0.22, 0.16)
	cord_mat.roughness = 0.9
	var cord_mi := MeshInstance3D.new()
	var cord_cyl := CylinderMesh.new()
	cord_cyl.top_radius = 0.012
	cord_cyl.bottom_radius = 0.012
	cord_cyl.height = p0.distance_to(p1)
	cord_mi.mesh = cord_cyl
	cord_mi.position = (p0 + p1) * 0.5
	cord_mi.transform.basis = Basis(Quaternion(Vector3.UP, (p1 - p0).normalized()))
	cord_mi.material_override = cord_mat
	cord_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shrine.add_child(cord_mi)

	var flag_cols: Array[Color] = [
		Color(0.20, 0.42, 0.76),
		Color(0.94, 0.92, 0.86),
		Color(0.76, 0.22, 0.18),
		Color(0.22, 0.58, 0.34),
		Color(0.88, 0.72, 0.22),
	]
	for fi in 7:
		var t := float(fi + 1) / 8.0
		var fp := p0.lerp(p1, t)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = flag_cols[fi % flag_cols.size()]
		fmat.roughness = 0.85
		fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var fmi := MeshInstance3D.new()
		var fq := BoxMesh.new()
		fq.size = Vector3(0.22, 0.28, 0.008)
		fmi.mesh = fq
		fmi.position = fp + Vector3(0.0, -0.15, 0.0)
		fmi.rotation.y = atan2(p1.x - p0.x, p1.z - p0.z) + PI * 0.5
		fmi.material_override = fmat
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shrine.add_child(fmi)

	# 7. Sacred 3D Blessing Interaction FX (Golden Mantra Sparks + Twin Expanding Dharma Rings + Warm Aura Halo)
	var spark_grad := Gradient.new()
	spark_grad.colors = PackedColorArray([Color(1.0, 0.96, 0.72, 1.0), Color(1.0, 0.78, 0.30, 0.72), Color(1.0, 0.52, 0.12, 0.0)])
	spark_grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	var spark_tex := GradientTexture2D.new()
	spark_tex.gradient = spark_grad
	spark_tex.fill = GradientTexture2D.FILL_RADIAL
	spark_tex.fill_from = Vector2(0.5, 0.5)
	spark_tex.fill_to = Vector2(0.5, 0.0)
	spark_tex.width = 32
	spark_tex.height = 32

	var spark_draw_mat := StandardMaterial3D.new()
	spark_draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_draw_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spark_draw_mat.vertex_color_use_as_albedo = true
	spark_draw_mat.albedo_texture = spark_tex
	spark_draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	spark_draw_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var spark_quad := QuadMesh.new()
	spark_quad.size = Vector2(0.11, 0.11)
	spark_quad.material = spark_draw_mat

	var life_grad := Gradient.new()
	life_grad.colors = PackedColorArray([Color(1.0, 0.94, 0.58, 0.0), Color(1.0, 0.90, 0.44, 1.0), Color(1.0, 0.66, 0.20, 0.85), Color(1.0, 0.48, 0.12, 0.0)])
	life_grad.offsets = PackedFloat32Array([0.0, 0.14, 0.68, 1.0])
	var life_ramp := GradientTexture1D.new()
	life_ramp.gradient = life_grad

	var ppm := ParticleProcessMaterial.new()
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = Vector3(1.08, 0.32, 0.34)
	ppm.direction = Vector3(0.0, 1.0, 0.10)
	ppm.spread = 38.0
	ppm.initial_velocity_min = 1.15
	ppm.initial_velocity_max = 2.45
	ppm.gravity = Vector3(0.0, 0.55, 0.0)
	ppm.tangential_accel_min = 1.8
	ppm.tangential_accel_max = 3.4
	ppm.damping_min = 0.55
	ppm.damping_max = 1.15
	ppm.scale_min = 0.65
	ppm.scale_max = 1.45
	ppm.color_ramp = life_ramp

	var sparks := GPUParticles3D.new()
	sparks.name = "BlessingSparks"
	sparks.position = Vector3(0.28, 1.32, 0.04)
	sparks.amount = 54
	sparks.lifetime = 1.65
	sparks.one_shot = true
	sparks.explosiveness = 0.58
	sparks.emitting = false
	sparks.process_material = ppm
	sparks.draw_pass_1 = spark_quad
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shrine.add_child(sparks)

	var make_ring := func(nm: String, py: float) -> Array:
		var rm := StandardMaterial3D.new()
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		rm.albedo_color = Color(1.0, 0.86, 0.38, 0.0)
		rm.cull_mode = BaseMaterial3D.CULL_DISABLED
		var rmi := MeshInstance3D.new()
		rmi.name = nm
		var tor := TorusMesh.new()
		tor.inner_radius = 0.90
		tor.outer_radius = 1.00
		tor.rings = 36
		tor.ring_segments = 10
		rmi.mesh = tor
		rmi.position = Vector3(0.22, py, 0.02)
		rmi.material_override = rm
		rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rmi.visible = false
		shrine.add_child(rmi)
		return [rmi, rm]

	var rp1: Array = make_ring.call("BlessingRingOuter", 0.76)
	var rp2: Array = make_ring.call("BlessingRingInner", 1.06)

	var halo_mat := StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_mat.albedo_color = Color(1.0, 0.82, 0.36, 0.0)
	halo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var halo_mi := MeshInstance3D.new()
	halo_mi.name = "BlessingHalo"
	var h_cyl := CylinderMesh.new()
	h_cyl.top_radius = 0.74
	h_cyl.bottom_radius = 0.56
	h_cyl.height = 1.50
	h_cyl.radial_segments = 24
	h_cyl.cap_top = false
	h_cyl.cap_bottom = false
	halo_mi.mesh = h_cyl
	halo_mi.position = Vector3(0.84, 1.34, -0.12)
	halo_mi.material_override = halo_mat
	halo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo_mi.visible = false
	shrine.add_child(halo_mi)

	w.set_meta("wayside_shrine", {
		"node": shrine,
		"wheels": wheel_nodes,
		"lamp": lamp_lt,
		"flame": flame,
		"particles": sparks,
		"ring1": rp1[0],
		"ring1_mat": rp1[1],
		"ring2": rp2[0],
		"ring2_mat": rp2[1],
		"halo": halo_mi,
		"halo_mat": halo_mat,
		"fx_time": -1.0,
		"spin_boost": 0.0,
		"spin_phase": 0.0,
		"pos_reg": Vector3(sx_reg, sy_reg + 1.2, sz_reg),
		"title": "Stone of the First Step · Oidong Wayside Shrine",
		"inscription": "Three wheels of the Order of Historians mark the High-Rift approach to Longsong: turn for those who walked before, those who keep the hours, and those yet to cross the bridge.",
	})


func find_wayside_shrine_near(reg_pos: Vector3, max_dist := 4.8) -> Dictionary:
	for pid in places_open:
		var pw: Node3D = places_open[pid]
		if pw != null and pw.has_meta("wayside_shrine"):
			var ws: Dictionary = pw.get_meta("wayside_shrine")
			var sp: Vector3 = ws.get("pos_reg", Vector3.ZERO)
			if Vector2(reg_pos.x - sp.x, reg_pos.z - sp.z).length() <= max_dist and absf(reg_pos.y - sp.y) <= 4.0:
				return ws
	return {}


func spin_wayside_shrine(ws: Dictionary) -> void:
	if ws.is_empty():
		return
	ws["spin_boost"] = 2.45
	ws["fx_time"] = 0.0
	var sp := ws.get("particles") as GPUParticles3D
	if sp != null and is_instance_valid(sp):
		sp.restart()
		sp.emitting = true


static func _make_bridge_stone_mat(tex_dir: String, fam: String, tint_srgb: Color, scale_m: float) -> Material:
	var pack_p := tex_dir + "/longsong.pack.json"
	if FileAccess.file_exists(pack_p):
		var pk = KData.read_json(pack_p)
		if pk is Dictionary and (pk as Dictionary).get("families") is Dictionary:
			var fams: Dictionary = (pk as Dictionary)["families"]
			if fams.has(fam):
				var fe: Dictionary = fams[fam]
				var files: Dictionary = fe.get("files", {})
				var alb_f := str(files.get("map", ""))
				var nrm_f := str(files.get("normalMap", ""))
				var rgh_f := str(files.get("roughnessMap", ""))
				var alb_t := _load_webp_tex(tex_dir + "/" + alb_f) if alb_f != "" else null
				if alb_t != null:
					var sm := ShaderMaterial.new()
					sm.shader = KratorKmat.variant(false, 0.0, true)
					var lc := tint_srgb.srgb_to_linear()
					sm.set_shader_parameter("colour", Vector3(lc.r, lc.g, lc.b))
					sm.set_shader_parameter("has_albedo", true)
					sm.set_shader_parameter("albedo_tex", alb_t)
					sm.set_shader_parameter("tint", false)
					sm.set_shader_parameter("roughness_k", 0.86)
					sm.set_shader_parameter("metal", 0.0)
					sm.set_shader_parameter("specular_k", 0.45)
					sm.set_shader_parameter("weather_k", Vector4(0.65, 0.45, 0.22, 0.35))
					var nt := _load_webp_tex(tex_dir + "/" + nrm_f) if nrm_f != "" else null
					if nt != null:
						sm.set_shader_parameter("has_normal", true)
						sm.set_shader_parameter("normal_tex", nt)
						sm.set_shader_parameter("normal_scale", 0.85)
					var rt := _load_webp_tex(tex_dir + "/" + rgh_f) if rgh_f != "" else null
					if rt != null:
						sm.set_shader_parameter("has_rough", true)
						sm.set_shader_parameter("rough_tex", rt)
					return sm
	var st := StandardMaterial3D.new()
	st.albedo_color = tint_srgb
	st.roughness = 0.88
	return st


static var _bridge_tex_cache := {}
static func _load_webp_tex(path: String) -> Texture2D:
	if _bridge_tex_cache.has(path):
		return _bridge_tex_cache[path]
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_bridge_tex_cache[path] = tex
	return tex


static func _emit_quad_uv(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, scale_m: float) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-8:
		return
	n = n.normalized()
	for tri in [[a, b, c], [a, c, d]]:
		for p: Vector3 in tri:
			st.set_normal(n)
			var uv := Vector2(p.x / scale_m, p.z / scale_m) if absf(n.y) > 0.68 else Vector2((p.x * -n.z + p.z * n.x) / scale_m, p.y / scale_m)
			st.set_uv(uv)
			st.add_vertex(p)


static func _emit_world_box(st: SurfaceTool, xf: Transform3D, scale_m: float) -> void:
	# Unit box [-0.5 .. +0.5]^3 corners in world space
	var b0 := xf * Vector3(-0.5, -0.5, -0.5)
	var b1 := xf * Vector3(0.5, -0.5, -0.5)
	var b2 := xf * Vector3(0.5, -0.5, 0.5)
	var b3 := xf * Vector3(-0.5, -0.5, 0.5)
	var t0 := xf * Vector3(-0.5, 0.5, -0.5)
	var t1 := xf * Vector3(0.5, 0.5, -0.5)
	var t2 := xf * Vector3(0.5, 0.5, 0.5)
	var t3 := xf * Vector3(-0.5, 0.5, 0.5)
	_emit_quad_uv(st, t0, t1, t2, t3, scale_m)   # top (+Y)
	_emit_quad_uv(st, b3, b2, b1, b0, scale_m)   # bottom (-Y)
	_emit_quad_uv(st, b3, t3, t2, b2, scale_m)   # +Z
	_emit_quad_uv(st, b1, t1, t0, b0, scale_m)   # -Z
	_emit_quad_uv(st, b2, t2, t1, b1, scale_m)   # +X
	_emit_quad_uv(st, b0, t0, t3, b3, scale_m)   # -X


static func _emit_stitched_bridge_chain(st: SurfaceTool, xfs: Array, scale_m: float) -> void:
	if xfs.is_empty():
		return
	if xfs.size() == 1:
		_emit_world_box(st, xfs[0] as Transform3D, scale_m)
		return
	# Sort segments along the bridge span axis
	var p_a: Vector3 = (xfs[0] as Transform3D).origin
	var p_b: Vector3 = (xfs[xfs.size() - 1] as Transform3D).origin
	var axis := p_b - p_a
	if axis.length_squared() < 1e-3:
		axis = (xfs[0] as Transform3D).basis.z
	axis = axis.normalized()
	var ordered := xfs.duplicate()
	ordered.sort_custom(func(u, v): return ((u as Transform3D).origin - p_a).dot(axis) < ((v as Transform3D).origin - p_a).dot(axis))

	# Extract [back_ring(4), front_ring(4)] per segment, ensuring +localZ points along +axis
	var rings_b: Array = []
	var rings_f: Array = []
	for xf_raw in ordered:
		var xf := xf_raw as Transform3D
		var z_dir := xf.basis.z.dot(axis)
		var sgn := 1.0 if z_dir >= 0.0 else -1.0
		# Ring order looking along +axis: 0=top-left, 1=top-right, 2=bot-right, 3=bot-left
		var rb := [
			xf * Vector3(-0.5 * sgn, 0.5, -0.5 * sgn),
			xf * Vector3(0.5 * sgn, 0.5, -0.5 * sgn),
			xf * Vector3(0.5 * sgn, -0.5, -0.5 * sgn),
			xf * Vector3(-0.5 * sgn, -0.5, -0.5 * sgn),
		]
		var rf := [
			xf * Vector3(-0.5 * sgn, 0.5, 0.5 * sgn),
			xf * Vector3(0.5 * sgn, 0.5, 0.5 * sgn),
			xf * Vector3(0.5 * sgn, -0.5, 0.5 * sgn),
			xf * Vector3(-0.5 * sgn, -0.5, 0.5 * sgn),
		]
		rings_b.append(rb)
		rings_f.append(rf)

	# Weld consecutive abutting segment joints (eliminating overlapping L+0.05 seams & shadow blocks!)
	var connected := PackedByteArray()
	connected.resize(ordered.size() - 1)
	connected.fill(0)
	for i in range(ordered.size() - 1):
		var rf_i: Array = rings_f[i]
		var rb_n: Array = rings_b[i + 1]
		var mid_f: Vector3 = (rf_i[0] + rf_i[2]) * 0.5
		var mid_b: Vector3 = (rb_n[0] + rb_n[2]) * 0.5
		if mid_f.distance_to(mid_b) < 1.6:
			connected[i] = 1
			for c in 4:
				var mpt: Vector3 = ((rf_i[c] as Vector3) + (rb_n[c] as Vector3)) * 0.5
				rf_i[c] = mpt
				rb_n[c] = mpt

	for i in ordered.size():
		var rb: Array = rings_b[i]
		var rf: Array = rings_f[i]
		# Top (+Y): rb[0], rb[1], rf[1], rf[0]
		_emit_quad_uv(st, rb[0], rb[1], rf[1], rf[0], scale_m)
		# Bottom (-Y): rb[3], rf[3], rf[2], rb[2]
		_emit_quad_uv(st, rb[3], rf[3], rf[2], rb[2], scale_m)
		# Right (+side): rb[2], rf[2], rf[1], rb[1]
		_emit_quad_uv(st, rb[2], rf[2], rf[1], rb[1], scale_m)
		# Left (-side): rb[0], rf[0], rf[3], rb[3]
		_emit_quad_uv(st, rb[0], rf[0], rf[3], rb[3], scale_m)
		if i == 0 or connected[i - 1] == 0:
			_emit_quad_uv(st, rb[1], rb[0], rb[3], rb[2], scale_m)
		if i == ordered.size() - 1 or connected[i] == 0:
			_emit_quad_uv(st, rf[0], rf[1], rf[2], rf[3], scale_m)


# Returns the highest active water surface elevation in region metres at (rx, rz), or NAN if dry.
# When `probe_y` is finite, elevated flumes/aqueducts ("The leat" over Longsong Gate) and perched upper-floor basins
# only count when `probe_y` lies within the physical trough/basin depth (never triggering underwater FX on dry roads or vaults below!).
func water_height_at(rx: float, rz: float, probe_y := NAN) -> float:
	var best := NAN
	var check_y := is_finite(probe_y)
	for pid in places_open:
		var pw: Node3D = places_open[pid]
		var wn := pw.get_node_or_null("Water")
		if wn != null and wn.has_meta("surfaces"):
			var surfs: Dictionary = wn.get_meta("surfaces")
			for sid in surfs:
				var kw = surfs[sid]
				if kw is KWater:
					var k := kw as KWater
					if k.kind == "fall":
						continue
					if k.kind == "flow":
						var nr := k.nearest(rx, rz)
						if not nr.is_empty():
							var a: Dictionary = k.pts[nr["i"]]
							var b: Dictionary = k.pts[nr["i"] + 1]
							var hw := (float(a["w"]) + (float(b["w"]) - float(a["w"])) * float(nr["u"])) * 0.5 + 1.1
							if float(nr["d"]) <= hw:
								var fy := float(a["y"]) + (float(b["y"]) - float(a["y"])) * float(nr["u"])
								if check_y and probe_y < fy - 8.5:
									continue
								if not is_finite(best) or fy > best:
									best = fy
					elif k.contains(rx, rz):
						var ly := k.level_at(0.0)
						# open water the FFT sea draws (krator/water_fx/ksea_fft.gd): its waves, for the underwater view
						if k.kind == "open" and k.has_meta("k_sea_fft"):
							var hf = k.height(rx, rz, 0.0)
							ly = float(hf) if hf != null else ly
						if check_y and k.kind == "still" and probe_y < ly - 6.0:
							continue
						if not is_finite(best) or ly > best:
							best = ly
		var mon_n := pw.get_node_or_null("Monastery") as Node3D
		if mon_n != null and mon_n.has_meta("monastery"):
			var mw := mon_n.get_node_or_null("Water")
			if mw != null and mw.has_meta("surfaces"):
				var M: Dictionary = mon_n.get_meta("monastery")
				var lp := _monastery_local(M, rx, rz)
				var my0 := float(M["at"][1])
				var msurfs: Dictionary = mw.get_meta("surfaces")
				for msid in msurfs:
					var mkw = msurfs[msid]
					if mkw is KWater:
						var mk := mkw as KWater
						if mk.kind == "fall":
							continue
						if mk.contains(lp.x, lp.y):
							var mwy := my0 + (mk.flow_height(lp.x, lp.y) if mk.kind == "flow" else mk.level_at(0.0))
							if check_y:
								var max_basin_depth := 1.35 if mk.kind == "flow" else 2.85
								if probe_y < mwy - max_basin_depth:
									continue
							if not is_finite(best) or mwy > best:
								best = mwy
	return best


func _is_clear_for_undergrowth(x: float, z: float, extra_pad := 0.0) -> bool:
	_ensure_road_and_built_caches()
	return is_clear_in_caches(x, z, extra_pad, _mon_specs, _built_hash, _road_hash)


static func _pack_grid_record(mi: MeshInstance3D, kind: int, ox: float, oy: float, oz: float, extra: Dictionary) -> Dictionary:
	if mi == null or not mi.has_meta("grid"):
		return {}
	var g: Dictionary = mi.get_meta("grid")
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var step_m := float(g["step"])
	var h_arr: PackedFloat32Array = mi.get_meta("stitched_h") if mi.has_meta("stitched_h") else g["h"]
	var ar_arr: PackedByteArray = g["ar"] if g.has("ar") else PackedByteArray()
	var nc_arr: PackedByteArray = g["nc"] if g.has("nc") else PackedByteArray()
	var pz_arr: PackedByteArray = g["pz"] if g.has("pz") else PackedByteArray()
	var rec := {
		"kind": kind,
		"ox": ox,
		"oy": oy,
		"oz": oz,
		"x0": float(g["x0"]),
		"z0": float(g["z0"]),
		"step": step_m,
		"inv_step": 1.0 / step_m,
		"nx": nx,
		"nz": nz,
		"h": h_arr,
		"ar": ar_arr,
		"nc": nc_arr,
		"pz": pz_arr,
		"has_ar": ar_arr.size() >= nx * nz * 4,
		"has_nc": nc_arr.size() >= nx * nz * 4,
		"has_pz": pz_arr.size() >= nx * nz * 2,
	}
	for ek in extra:
		rec[ek] = extra[ek]
	return rec


# Captures a thread-safe snapshot of terrain surfaces, road/built spatial hashes, and optional flora tables near `cam_xz`.
func capture_flora_snapshot(cam_xz: Vector2, reach_r: float, with_tables := true) -> Dictionary:
	_ensure_road_and_built_caches()
	var lut := _ensure_srgb_lut()
	var surfs: Array = []
	var open_pboxes: Array = []
	for pid in places_open:
		var ps := str(pid)
		var p := place(ps)
		var pb: Array = p.get("box", [])
		if pb.size() < 4:
			continue
		open_pboxes.append(PackedFloat64Array([float(pb[0]), float(pb[1]), float(pb[2]), float(pb[3])]))
		if box_dist(pb, cam_xz.x, cam_xz.y) > reach_r + 32.0:
			continue
		var pw: Node3D = places_open[pid]
		var mon_n := pw.get_node_or_null("Monastery") as Node3D
		if mon_n != null and mon_n.has_meta("monastery") and mon_n.has_meta("ground"):
			var M: Dictionary = mon_n.get_meta("monastery")
			var mbox: Array = M.get("box", [])
			if mbox.size() >= 4:
				var mg_node = mon_n.get_meta("ground")
				var mg_mi: MeshInstance3D = mg_node as MeshInstance3D if mg_node is MeshInstance3D else (mg_node.get_node_or_null("Terrain") as MeshInstance3D if mg_node is Node3D else null)
				if mg_mi != null and mg_mi.has_meta("grid"):
					var mo: Array = mon_n.get_meta("origin", [0.0, 0.0, 0.0])
					var mat_at: Array = M["at"]
					var mry := float(M.get("ry", 0.0))
					var mrec := _pack_grid_record(mg_mi, 2, float(mo[0]), float(mo[1]) + float(mat_at[1]), float(mo[2]), {
						"pid": ps,
						"bx0": float(pb[0]), "bz0": float(pb[1]), "bx1": float(pb[2]), "bz1": float(pb[3]),
						"at_x": float(mat_at[0]), "at_z": float(mat_at[2]),
						"ry": mry, "cos_nry": cos(-mry), "sin_nry": sin(-mry), "cos_ry": cos(mry), "sin_ry": sin(mry),
						"mx0": float(mbox[0]) + 18.0, "mz0": float(mbox[1]) + 18.0,
						"mx1": float(mbox[2]) - 18.0, "mz1": float(mbox[3]) - 18.0,
					})
					if not mrec.is_empty():
						surfs.append(mrec)
		var pg := (pw.get_meta("ground", null) if pw.has_meta("ground") else null) as MeshInstance3D
		if pg != null and pg.has_meta("grid"):
			var po: Array = pw.get_meta("origin", [0.0, 0.0, 0.0])
			var prec := _pack_grid_record(pg, 1, float(po[0]), float(po[1]), float(po[2]), {
				"pid": ps,
				"bx0": float(pb[0]), "bz0": float(pb[1]), "bx1": float(pb[2]), "bz1": float(pb[3]),
			})
			if not prec.is_empty():
				surfs.append(prec)

	for cid in chunks:
		var cb: Array = _box[cid]
		if box_dist(cb, cam_xz.x, cam_xz.y) > reach_r + 32.0:
			continue
		var cw: Node3D = chunks[cid]
		var cg := (cw.get_meta("ground", null) if cw.has_meta("ground") else null) as MeshInstance3D
		if cg != null and cg.has_meta("grid"):
			var co: Array = cw.get_meta("origin", [0.0, 0.0, 0.0])
			var crec := _pack_grid_record(cg, 0, float(co[0]), float(co[1]), float(co[2]), {
				"cid": str(cid),
				"bx0": float(cb[0]), "bz0": float(cb[1]), "bx1": float(cb[2]), "bz1": float(cb[3]),
			})
			if not crec.is_empty():
				surfs.append(crec)

	var snap := {
		"origin": origin.duplicate(),
		"surfaces": surfs,
		"open_pboxes": open_pboxes,
		"mon_specs": _mon_specs.duplicate(),
		"built_hash": _built_hash.duplicate(),
		"road_hash": _road_hash.duplicate(),
		"srgb_lut": lut,
	}
	if with_tables:
		var proto_h := {}
		for pk in _flora_protos:
			proto_h[pk] = float((_flora_protos[pk] as Dictionary).get("H", 10.0))
		var c_sources: Array = []
		var c_flora_by_id := {}
		for cid2 in _chunk_flora:
			var ft: Dictionary = _chunk_flora[cid2]
			c_flora_by_id[str(cid2)] = ft
			if box_dist(ft["box"], cam_xz.x, cam_xz.y) <= reach_r + 64.0:
				c_sources.append(ft)
		for pid2 in _place_flora:
			if places_open.has(pid2):
				var pft: Dictionary = _place_flora[pid2]
				if box_dist(pft["box"], cam_xz.x, cam_xz.y) <= reach_r + 64.0:
					c_sources.append(pft)
		var cboxes := {}
		for cid3 in chunks:
			var cb3: Array = _box[cid3]
			cboxes[str(cid3)] = PackedFloat64Array([float(cb3[0]), float(cb3[1]), float(cb3[2]), float(cb3[3])])
		snap["proto_h"] = proto_h
		snap["sources"] = c_sources
		snap["chunk_flora_by_id"] = c_flora_by_id
		snap["chunk_boxes"] = cboxes
		snap["vents"] = (index.get("vents", []) as Array).duplicate()
		snap["flora_lod_px"] = flora_lod_px
	return snap


static func _eval_grid_tri_y(S: Dictionary, lx: float, lz: float) -> float:
	var nx: int = S["nx"]
	var nz: int = S["nz"]
	var inv_step: float = S["inv_step"]
	var fx := clampf((lx - float(S["x0"])) * inv_step, 0.0, float(nx - 1) - 1e-5)
	var fz := clampf((lz - float(S["z0"])) * inv_step, 0.0, float(nz - 1) - 1e-5)
	var i := mini(int(fx), nx - 2)
	var j := mini(int(fz), nz - 2)
	var u := fx - float(i)
	var v := fz - float(j)
	var h: PackedFloat32Array = S["h"]
	var row0 := j * nx + i
	var h00 := h[row0]
	var h10 := h[row0 + 1]
	var h01 := h[row0 + nx]
	var h11 := h[row0 + nx + 1]
	var gy := (h00 + u * (h10 - h00) + v * (h01 - h00)) if (u + v <= 1.0) else (h11 + (1.0 - u) * (h01 - h11) + (1.0 - v) * (h10 - h11))
	return gy + float(S["oy"])


# Writes [gy, nrm.x, nrm.y, nrm.z, col.x, col.y, col.z, rock_w, wet_w, slope, pave_w] into `out11` with zero allocations.
static func sample_grass_in_snap(surfs: Array, srgb_lut: PackedFloat32Array, x: float, z: float, out11: PackedFloat32Array) -> bool:
	var chosen: Dictionary = {}
	var lx := 0.0
	var lz := 0.0
	var mon_ry := 0.0
	var in_place := false
	for s_v in surfs:
		var S: Dictionary = s_v
		var k: int = S["kind"]
		if k == 2:
			if x < float(S["bx0"]) or x > float(S["bx1"]) or z < float(S["bz0"]) or z > float(S["bz1"]):
				continue
			var dx := x - float(S["at_x"])
			var dz := z - float(S["at_z"])
			var cn: float = S["cos_nry"]
			var sn: float = S["sin_nry"]
			var mlx := dx * cn + dz * sn
			var mlz := -dx * sn + dz * cn
			if mlx >= float(S["mx0"]) and mlx <= float(S["mx1"]) and mlz >= float(S["mz0"]) and mlz <= float(S["mz1"]):
				chosen = S
				lx = mlx - float(S["ox"])
				lz = mlz - float(S["oz"])
				mon_ry = float(S["ry"])
				break
		elif k == 1:
			if x >= float(S["bx0"]) and x <= float(S["bx1"]) and z >= float(S["bz0"]) and z <= float(S["bz1"]):
				chosen = S
				lx = x - float(S["ox"])
				lz = z - float(S["oz"])
				in_place = true
				break
		else:
			if not in_place and x >= float(S["bx0"]) and x <= float(S["bx1"]) and z >= float(S["bz0"]) and z <= float(S["bz1"]):
				chosen = S
				lx = x - float(S["ox"])
				lz = z - float(S["oz"])
				break
	if chosen.is_empty():
		return false
	var gy := _eval_grid_tri_y(chosen, lx, lz)
	if not is_finite(gy):
		return false
	var nx: int = chosen["nx"]
	var nz: int = chosen["nz"]
	var inv_step: float = chosen["inv_step"]
	var gi := clampi(int(roundf((lx - float(chosen["x0"])) * inv_step)), 0, nx - 1)
	var gj := clampi(int(roundf((lz - float(chosen["z0"])) * inv_step)), 0, nz - 1)
	var o4 := (gj * nx + gi) * 4
	var col_x := 0.14; var col_y := 0.21; var col_z := 0.09
	var rock_w := 0.0
	if bool(chosen["has_ar"]):
		var ar: PackedByteArray = chosen["ar"]
		col_x = srgb_lut[ar[o4]]
		col_y = srgb_lut[ar[o4 + 1]]
		col_z = srgb_lut[ar[o4 + 2]]
		rock_w = float(ar[o4 + 3]) * (1.0 / 255.0)
	var wet_w := 0.0
	var nrm_x := 0.0; var nrm_y := 1.0; var nrm_z := 0.0
	if bool(chosen["has_nc"]):
		var nc: PackedByteArray = chosen["nc"]
		var fnx := float(nc[o4]) * (2.0 / 255.0) - 1.0
		var fnz := float(nc[o4 + 1]) * (2.0 / 255.0) - 1.0
		var fny := sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz))
		var il := 1.0 / sqrt(fnx * fnx + fny * fny + fnz * fnz)
		nrm_x = fnx * il; nrm_y = fny * il; nrm_z = fnz * il
		if absf(mon_ry) > 1e-5:
			var cr_m: float = chosen["cos_ry"]
			var sr_m: float = chosen["sin_ry"]
			var rx_n := nrm_x * cr_m + nrm_z * sr_m
			var rz_n := -nrm_x * sr_m + nrm_z * cr_m
			nrm_x = rx_n; nrm_z = rz_n
		var wb := nc[o4 + 3]
		wet_w = 1.0 if wb >= 250 else float(wb) * (1.0 / 255.0)
	var pave_w := 0.0
	if bool(chosen["has_pz"]):
		var pz_arr: PackedByteArray = chosen["pz"]
		pave_w = maxf(float(pz_arr[o4]) * (1.0 / 255.0), float(pz_arr[o4 + 1]) * (0.85 / 255.0))
	out11[0] = gy
	out11[1] = nrm_x; out11[2] = nrm_y; out11[3] = nrm_z
	out11[4] = col_x; out11[5] = col_y; out11[6] = col_z
	out11[7] = rock_w
	out11[8] = wet_w
	out11[9] = 1.0 - clampf(nrm_y, 0.0, 1.0)
	out11[10] = pave_w
	return true


# Writes [gy, rock_w, wet_w, slope, nrm.x, nrm.y, nrm.z, in_place(0|1)] into `out8` with zero allocations.
static func sample_surface_in_snap(surfs: Array, x: float, z: float, out8: PackedFloat32Array) -> bool:
	var chosen: Dictionary = {}
	var in_place := 0.0
	for s_v in surfs:
		var S: Dictionary = s_v
		var k: int = S["kind"]
		if k == 2:
			continue
		if x >= float(S["bx0"]) and x <= float(S["bx1"]) and z >= float(S["bz0"]) and z <= float(S["bz1"]):
			chosen = S
			in_place = 1.0 if k == 1 else 0.0
			break
	if chosen.is_empty():
		return false
	var lx := x - float(chosen["ox"])
	var lz := z - float(chosen["oz"])
	var gy := _eval_grid_tri_y(chosen, lx, lz)
	if not is_finite(gy):
		return false
	var nx: int = chosen["nx"]
	var nz: int = chosen["nz"]
	var inv_step: float = chosen["inv_step"]
	var gi := clampi(int(roundf((lx - float(chosen["x0"])) * inv_step)), 0, nx - 1)
	var gj := clampi(int(roundf((lz - float(chosen["z0"])) * inv_step)), 0, nz - 1)
	var o4 := (gj * nx + gi) * 4
	var rock_w := 0.0
	if bool(chosen["has_ar"]):
		var ar: PackedByteArray = chosen["ar"]
		rock_w = float(ar[o4 + 3]) * (1.0 / 255.0)
	var wet_w := 0.0
	var nrm_x := 0.0; var nrm_y := 1.0; var nrm_z := 0.0
	if bool(chosen["has_nc"]):
		var nc: PackedByteArray = chosen["nc"]
		var fnx := float(nc[o4]) * (2.0 / 255.0) - 1.0
		var fnz := float(nc[o4 + 1]) * (2.0 / 255.0) - 1.0
		var fny := sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz))
		var il := 1.0 / sqrt(fnx * fnx + fny * fny + fnz * fnz)
		nrm_x = fnx * il; nrm_y = fny * il; nrm_z = fnz * il
		var wb := nc[o4 + 3]
		wet_w = 1.0 if wb >= 250 else float(wb) * (1.0 / 255.0)
	out8[0] = gy
	out8[1] = rock_w
	out8[2] = wet_w
	out8[3] = 1.0 - clampf(nrm_y, 0.0, 1.0)
	out8[4] = nrm_x; out8[5] = nrm_y; out8[6] = nrm_z
	out8[7] = in_place
	return true


# Samples exact drawn triangle height + linear root color + rock/wet/slope/pave weights across Monastery, Place, and Chunk ground
func sample_grass_ground(x: float, z: float) -> Dictionary:
	var lut := _ensure_srgb_lut()
	var mi: MeshInstance3D = null
	var lx := 0.0
	var lz := 0.0
	var oy := 0.0
	var mon_ry := 0.0
	var pid := place_covering(x, z)
	if pid != "":
		var pw: Node3D = places_open[pid]
		var mon_n := pw.get_node_or_null("Monastery") as Node3D
		if mon_n != null and mon_n.has_meta("monastery") and mon_n.has_meta("ground"):
			var M: Dictionary = mon_n.get_meta("monastery")
			var mbox: Array = M.get("box", [])
			if mbox.size() >= 4:
				var mlp := _monastery_local(M, x, z)
				if mlp.x >= float(mbox[0]) + 18.0 and mlp.x <= float(mbox[2]) - 18.0 and mlp.y >= float(mbox[1]) + 18.0 and mlp.y <= float(mbox[3]) - 18.0:
					var mg_node = mon_n.get_meta("ground")
					var mg_mi: MeshInstance3D = mg_node as MeshInstance3D if mg_node is MeshInstance3D else (mg_node.get_node_or_null("Terrain") as MeshInstance3D if mg_node is Node3D else null)
					if mg_mi != null and mg_mi.has_meta("grid"):
						var mo: Array = mon_n.get_meta("origin", [0.0, 0.0, 0.0])
						var mat_at: Array = M["at"]
						mi = mg_mi
						lx = mlp.x - float(mo[0])
						lz = mlp.y - float(mo[2])
						oy = float(mo[1]) + float(mat_at[1])
						mon_ry = float(M.get("ry", 0.0))
		if mi == null:
			mi = (pw.get_meta("ground", null) if pw.has_meta("ground") else null) as MeshInstance3D
			var po: Array = pw.get_meta("origin", [0.0, 0.0, 0.0])
			lx = x - float(po[0])
			lz = z - float(po[2])
			oy = float(po[1])
	else:
		var cid := covering(x, z)
		if cid != "":
			var cw: Node3D = chunks[cid]
			mi = (cw.get_meta("ground", null) if cw.has_meta("ground") else null) as MeshInstance3D
			var co: Array = cw.get_meta("origin", [0.0, 0.0, 0.0])
			lx = x - float(co[0])
			lz = z - float(co[2])
			oy = float(co[1])
	if mi == null or not mi.has_meta("grid"):
		return {}
	var gy := terrain_tri_height(mi, lx, lz)
	if not is_finite(gy):
		return {}
	gy += oy
	var g: Dictionary = mi.get_meta("grid")
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var step_m := float(g["step"])
	var gi := clampi(int(roundf((lx - float(g["x0"])) / step_m)), 0, nx - 1)
	var gj := clampi(int(roundf((lz - float(g["z0"])) / step_m)), 0, nz - 1)
	var o4 := (gj * nx + gi) * 4
	var col_lin := Vector3(0.14, 0.21, 0.09)
	var rock_w := 0.0
	if g.has("ar"):
		var ar: PackedByteArray = g["ar"]
		if o4 + 3 < ar.size():
			col_lin = Vector3(lut[ar[o4]], lut[ar[o4 + 1]], lut[ar[o4 + 2]])
			rock_w = float(ar[o4 + 3]) / 255.0
	var wet_w := 0.0
	var nrm := Vector3.UP
	if g.has("nc"):
		var nc: PackedByteArray = g["nc"]
		if o4 + 3 < nc.size():
			var fnx := (float(nc[o4]) / 255.0) * 2.0 - 1.0
			var fnz := (float(nc[o4 + 1]) / 255.0) * 2.0 - 1.0
			var fny := sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz))
			nrm = Vector3(fnx, fny, fnz).normalized()
			if absf(mon_ry) > 1e-5:
				nrm = (Basis(Vector3.UP, mon_ry) * nrm).normalized()
			wet_w = 1.0 if nc[o4 + 3] >= 250 else float(nc[o4 + 3]) / 255.0
	var pave_w := 0.0
	if g.has("pz"):
		var pz_arr: PackedByteArray = g["pz"]
		if o4 + 1 < pz_arr.size():
			pave_w = maxf(float(pz_arr[o4]) / 255.0, (float(pz_arr[o4 + 1]) / 255.0) * 0.85)
	return {
		"y": gy,
		"nrm": nrm,
		"col": col_lin,
		"rock": rock_w,
		"wet": wet_w,
		"slope": 1.0 - clampf(nrm.y, 0.0, 1.0),
		"pave": pave_w,
	}


# Returns Vector4(ground_y, rock_w, wet_or_submerged, slope) and updates _last_gnrm; ground_y is NAN if unloaded
func _sample_surface_at(x: float, z: float) -> Vector4:
	var mi: MeshInstance3D = null
	var ox := 0.0; var oy := 0.0; var oz := 0.0
	var pid := place_covering(x, z)
	if pid != "":
		var pw: Node3D = places_open[pid]
		mi = (pw.get_meta("ground", null) if pw.has_meta("ground") else null) as MeshInstance3D
		var po: Array = pw.get_meta("origin", [0.0, 0.0, 0.0])
		ox = float(po[0]); oy = float(po[1]); oz = float(po[2])
	else:
		var cid := covering(x, z)
		if cid != "":
			var cw: Node3D = chunks[cid]
			mi = (cw.get_meta("ground", null) if cw.has_meta("ground") else null) as MeshInstance3D
			var co: Array = cw.get_meta("origin", [0.0, 0.0, 0.0])
			ox = float(co[0]); oy = float(co[1]); oz = float(co[2])
	if mi == null or not mi.has_meta("grid"):
		_last_gnrm = Vector3.UP
		return Vector4(NAN, 0.0, 0.0, 0.0)
	var lx := x - ox
	var lz := z - oz
	var gy := terrain_tri_height(mi, lx, lz)
	if not is_finite(gy):
		_last_gnrm = Vector3.UP
		return Vector4(NAN, 0.0, 0.0, 0.0)
	gy += oy
	var g: Dictionary = mi.get_meta("grid")
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var step_m := float(g["step"])
	var gi := clampi(int(roundf((lx - float(g["x0"])) / step_m)), 0, nx - 1)
	var gj := clampi(int(roundf((lz - float(g["z0"])) / step_m)), 0, nz - 1)
	var o4 := (gj * nx + gi) * 4
	var rock_w := 0.0
	if g.has("ar"):
		var ar: PackedByteArray = g["ar"]
		if o4 + 3 < ar.size():
			rock_w = float(ar[o4 + 3]) / 255.0
	var wet_w := 0.0
	var nrm := Vector3.UP
	if g.has("nc"):
		var nc: PackedByteArray = g["nc"]
		if o4 + 3 < nc.size():
			var fnx := (float(nc[o4]) / 255.0) * 2.0 - 1.0
			var fnz := (float(nc[o4 + 1]) / 255.0) * 2.0 - 1.0
			var fny := sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz))
			nrm = Vector3(fnx, fny, fnz).normalized()
			wet_w = 1.0 if nc[o4 + 3] >= 250 else float(nc[o4 + 3]) / 255.0
	_last_gnrm = nrm
	var slope := 1.0 - clampf(nrm.y, 0.0, 1.0)
	return Vector4(gy, rock_w, wet_w, slope)


static func _append_basis_row_s(bufs: Dictionary, cnts: Dictionary, pkey: String, pos: Vector3, yaw: float, sc: float, nrm: Vector3, tilt_k: float) -> void:
	var up := Vector3.UP.lerp(nrm, tilt_k).normalized()
	var fwd0 := Vector3(sin(yaw), 0.0, cos(yaw))
	var rgt := up.cross(fwd0)
	if rgt.length_squared() < 1e-5:
		rgt = Vector3.RIGHT
	else:
		rgt = rgt.normalized()
	var fwd := rgt.cross(up).normalized()
	rgt *= sc; up *= sc; fwd *= sc
	var list_b: Array
	if bufs.has(pkey):
		list_b = bufs[pkey]
	else:
		list_b = []
		bufs[pkey] = list_b
		cnts[pkey] = 0
	list_b.append(rgt.x); list_b.append(up.x); list_b.append(fwd.x); list_b.append(pos.x)
	list_b.append(rgt.y); list_b.append(up.y); list_b.append(fwd.y); list_b.append(pos.y)
	list_b.append(rgt.z); list_b.append(up.z); list_b.append(fwd.z); list_b.append(pos.z)
	cnts[pkey] = int(cnts[pkey]) + 1


static func _append_undergrowth_snap(snap: Dictionary, cam_reg: Vector3, ox_s: float, oy_s: float, oz_s: float, bufs: Dictionary, cnts: Dictionary) -> int:
	var proto_h: Dictionary = snap["proto_h"]
	if not proto_h.has("ug|oid_fern|a") and not proto_h.has("ug|hr_tussock|a"):
		return 0
	var surfs: Array = snap["surfaces"]
	var mon_specs: Array = snap["mon_specs"]
	var built_hash: Dictionary = snap["built_hash"]
	var road_hash: Dictionary = snap["road_hash"]
	var vents: Array = snap["vents"]
	var sf := PackedFloat32Array()
	sf.resize(8)
	var added := 0

	var cell_u := 6.4
	var rad_u := 188.0
	var rad_u2 := rad_u * rad_u
	var ix0 := int(floor((cam_reg.x - rad_u) / cell_u))
	var ix1 := int(floor((cam_reg.x + rad_u) / cell_u))
	var iz0 := int(floor((cam_reg.z - rad_u) / cell_u))
	var iz1 := int(floor((cam_reg.z + rad_u) / cell_u))
	for iz in range(iz0, iz1 + 1):
		for ix in range(ix0, ix1 + 1):
			var h0 := _ug_hash(ix, iz, 9103)
			var rx := (float(ix) + 0.12 + 0.76 * _ug_u01(h0)) * cell_u
			var rz := (float(iz) + 0.12 + 0.76 * _ug_u01(_ug_hash(ix, iz, 9109))) * cell_u
			var dx := rx - cam_reg.x
			var dz := rz - cam_reg.z
			if dx * dx + dz * dz > rad_u2:
				continue
			if not sample_surface_in_snap(surfs, rx, rz, sf):
				continue
			var gy := sf[0]; var rock_w := sf[1]; var wet_w := sf[2]; var slope := sf[3]
			if wet_w >= 0.98 or slope > 0.42 or rock_w > 0.78:
				continue
			if dx * dx + (gy - cam_reg.y) * (gy - cam_reg.y) + dz * dz > rad_u2:
				continue
			var in_place := sf[7] > 0.5
			var dens := (0.64 if in_place else 0.88) * (1.0 - smoothstep(0.45, 0.78, rock_w)) * (1.0 - smoothstep(0.24, 0.42, slope))
			if gy > 4350.0:
				continue
			if gy > 3650.0:
				dens *= 1.0 - smoothstep(3650.0, 4350.0, gy)
			if _ug_u01(_ug_hash(ix, iz, 9127)) > dens:
				continue
			if not is_clear_in_caches(rx, rz, 1.5, mon_specs, built_hash, road_hash):
				continue
			var nrm := Vector3(sf[4], sf[5], sf[6])
			var u_kind := _ug_u01(_ug_hash(ix, iz, 9137))
			var v_tag := "a" if (_ug_hash(ix, iz, 9151) & 1) == 0 else "b"
			var hr_w := smoothstep(-75000.0, -22000.0, rx)
			var pkey := ""
			if _ug_u01(_ug_hash(ix, iz, 9161)) < hr_w and proto_h.has("ug|hr_tussock|a"):
				var vd_ratio := 999.0
				for v in vents:
					var vr := maxf(250.0, float(v[2]))
					var dd := Vector2(rx - float(v[0]), rz - float(v[1])).length() / vr
					if dd < vd_ratio:
						vd_ratio = dd
				if vd_ratio < 1.35:
					pkey = "ug|hr_warm|" + v_tag
				elif vd_ratio < 5.2 or wet_w > 0.36:
					pkey = "ug|hr_heath|" + v_tag
				else:
					pkey = "ug|hr_tussock|" + v_tag
			elif gy > 3080.0 and _ug_u01(_ug_hash(ix, iz, 9173)) < smoothstep(3080.0, 3360.0, gy):
				pkey = "ug|oid_alp|" + v_tag
			else:
				if wet_w > 0.40:
					pkey = ("ug|oid_bamboo|" if u_kind < 0.46 else "ug|oid_fern|") + v_tag
				elif rock_w > 0.28 or wet_w < 0.08:
					pkey = ("ug|oid_flats|" if u_kind < 0.55 else "ug|oid_shrub|") + v_tag
				else:
					if u_kind < 0.36:
						pkey = "ug|oid_fern|" + v_tag
					elif u_kind < 0.70:
						pkey = "ug|oid_meadow|" + v_tag
					elif u_kind < 0.88:
						pkey = "ug|oid_shrub|" + v_tag
					else:
						pkey = "ug|oid_bamboo|" + v_tag
			if not proto_h.has(pkey):
				continue
			var yaw := _ug_u01(_ug_hash(ix, iz, 9181)) * TAU
			var sc := 0.78 + 0.52 * _ug_u01(_ug_hash(ix, iz, 9187))
			_append_basis_row_s(bufs, cnts, pkey, Vector3(rx - ox_s, gy - 0.04 - oy_s, rz - oz_s), yaw, sc, nrm, 0.38)
			added += 1

	if proto_h.has("ug|oid_boulder|a"):
		var cell_b := 23.0
		var rad_b := 760.0
		var rad_b2 := rad_b * rad_b
		var bx0 := int(floor((cam_reg.x - rad_b) / cell_b))
		var bx1 := int(floor((cam_reg.x + rad_b) / cell_b))
		var bz0 := int(floor((cam_reg.z - rad_b) / cell_b))
		var bz1 := int(floor((cam_reg.z + rad_b) / cell_b))
		for bz in range(bz0, bz1 + 1):
			for bx in range(bx0, bx1 + 1):
				var hb0 := _ug_hash(bx, bz, 9311)
				var rx := (float(bx) + 0.14 + 0.72 * _ug_u01(hb0)) * cell_b
				var rz := (float(bz) + 0.14 + 0.72 * _ug_u01(_ug_hash(bx, bz, 9319))) * cell_b
				var dx := rx - cam_reg.x
				var dz := rz - cam_reg.z
				if dx * dx + dz * dz > rad_b2:
					continue
				if not sample_surface_in_snap(surfs, rx, rz, sf):
					continue
				var gy := sf[0]; var rock_w := sf[1]; var wet_w := sf[2]; var slope := sf[3]
				if wet_w >= 0.98 or slope > 0.55:
					continue
				if dx * dx + (gy - cam_reg.y) * (gy - cam_reg.y) + dz * dz > rad_b2:
					continue
				var b_prob := 0.09 + 0.42 * smoothstep(0.14, 0.58, rock_w) + 0.18 * smoothstep(0.08, 0.32, slope)
				if _ug_u01(_ug_hash(bx, bz, 9323)) > b_prob:
					continue
				if not is_clear_in_caches(rx, rz, 4.0, mon_specs, built_hash, road_hash):
					continue
				var nrm := Vector3(sf[4], sf[5], sf[6])
				var pkey_b := ""
				if rx < -35000.0 and gy < 3100.0 and slope < 0.09 and _ug_u01(_ug_hash(bx, bz, 9337)) < 0.035 and proto_h.has("ug|oid_stones|a"):
					pkey_b = "ug|oid_stones|a"
				else:
					pkey_b = "ug|oid_boulder|" + ("a" if (_ug_hash(bx, bz, 9341) & 1) == 0 else "b")
				var yaw := _ug_u01(_ug_hash(bx, bz, 9343)) * TAU
				var sc := (0.68 + 0.95 * _ug_u01(_ug_hash(bx, bz, 9349))) * (1.18 if rock_w > 0.35 else 0.92)
				_append_basis_row_s(bufs, cnts, pkey_b, Vector3(rx - ox_s, gy - 0.12 * sc - oy_s, rz - oz_s), yaw, sc, nrm, 0.55)
				added += 1
	return added


static func _patch_noise(x: float, z: float, scale_m: float, salt: int) -> float:
	var fx := x / scale_m
	var fz := z / scale_m
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	var u := fx - float(ix)
	var v := fz - float(iz)
	u = u * u * (3.0 - 2.0 * u)
	v = v * v * (3.0 - 2.0 * v)
	var a := _ug_u01(_ug_hash(ix, iz, salt))
	var b := _ug_u01(_ug_hash(ix + 1, iz, salt))
	var c := _ug_u01(_ug_hash(ix, iz + 1, salt))
	var d := _ug_u01(_ug_hash(ix + 1, iz + 1, salt))
	return lerpf(lerpf(a, b, u), lerpf(c, d, u), v)


static func _is_subcell_covered_snap(x: float, z: float, open_pboxes: Array, chunk_boxes: Dictionary, chunk_flora_by_id: Dictionary) -> bool:
	for pb_v in open_pboxes:
		var pb: PackedFloat64Array = pb_v
		if x >= pb[0] and x <= pb[2] and z >= pb[1] and z <= pb[3]:
			return true
	var cid := ""
	for cid_k in chunk_boxes:
		var cb: PackedFloat64Array = chunk_boxes[cid_k]
		if x >= cb[0] and x <= cb[2] and z >= cb[1] and z <= cb[3]:
			cid = str(cid_k)
			break
	if cid == "":
		return true
	if not chunk_flora_by_id.has(cid):
		return false
	var ft: Dictionary = chunk_flora_by_id[cid]
	var cov := str(ft.get("covered", ""))
	if cov == "":
		return true
	var sub_n := int(ft.get("sub_n", 16))
	if sub_n <= 0 or cov.length() < sub_n * sub_n:
		return true
	var fbox: Array = ft["box"]
	var sx := clampi(int(floor((x - float(fbox[0])) / maxf(1.0, float(fbox[2]) - float(fbox[0])) * float(sub_n))), 0, sub_n - 1)
	var sz := clampi(int(floor((z - float(fbox[1])) / maxf(1.0, float(fbox[3]) - float(fbox[1])) * float(sub_n))), 0, sub_n - 1)
	return cov.unicode_at(sz * sub_n + sx) == 49


static func _append_wild_forest_snap(snap: Dictionary, cam_reg: Vector3, ox_s: float, oy_s: float, oz_s: float, hero_r: float, mid_r: float, bufs: Dictionary, cnts: Dictionary) -> Vector2i:
	var proto_h: Dictionary = snap["proto_h"]
	if not proto_h.has("0|1|0|2") or cam_reg.x > -15000.0:
		return Vector2i.ZERO
	var surfs: Array = snap["surfaces"]
	var open_pboxes: Array = snap["open_pboxes"]
	var chunk_boxes: Dictionary = snap["chunk_boxes"]
	var chunk_flora_by_id: Dictionary = snap["chunk_flora_by_id"]
	var mon_specs: Array = snap["mon_specs"]
	var built_hash: Dictionary = snap["built_hash"]
	var road_hash: Dictionary = snap["road_hash"]
	var sf := PackedFloat32Array()
	sf.resize(8)
	var add_hero := 0
	var add_mid := 0
	var inner_r := minf(680.0, mid_r)
	var inner_r2 := inner_r * inner_r

	var c1 := 23.0
	var ix0 := int(floor((cam_reg.x - inner_r) / c1))
	var ix1 := int(floor((cam_reg.x + inner_r) / c1))
	var iz0 := int(floor((cam_reg.z - inner_r) / c1))
	var iz1 := int(floor((cam_reg.z + inner_r) / c1))
	for iz in range(iz0, iz1 + 1):
		for ix in range(ix0, ix1 + 1):
			var rx := (float(ix) + 0.14 + 0.72 * _ug_u01(_ug_hash(ix, iz, 9503))) * c1
			var rz := (float(iz) + 0.14 + 0.72 * _ug_u01(_ug_hash(ix, iz, 9509))) * c1
			var dx := rx - cam_reg.x
			var dz := rz - cam_reg.z
			var d2_xz := dx * dx + dz * dz
			if d2_xz > inner_r2 or rx > -22000.0 or _is_subcell_covered_snap(rx, rz, open_pboxes, chunk_boxes, chunk_flora_by_id):
				continue
			if not sample_surface_in_snap(surfs, rx, rz, sf):
				continue
			var gy := sf[0]; var rock_w := sf[1]; var wet_w := sf[2]; var slope := sf[3]
			if wet_w >= 0.98 or gy > 3380.0 or slope > 0.44 or rock_w > 0.72:
				continue
			var patch := _patch_noise(rx, rz, 260.0, 9521)
			var grove := _patch_noise(rx + 410.0, rz - 290.0, 190.0, 9529)
			var tree_line := 1.0 - smoothstep(2920.0, 3380.0, gy)
			var east_fade := 1.0 - smoothstep(-72000.0, -24000.0, rx)
			var dens := 0.74 * tree_line * east_fade * (0.28 + 0.92 * patch) * (1.0 - smoothstep(0.42, 0.72, rock_w)) * (1.0 - smoothstep(0.24, 0.44, slope))
			if _ug_u01(_ug_hash(ix, iz, 9533)) > dens:
				continue
			if not is_clear_in_caches(rx, rz, 3.5, mon_specs, built_hash, road_hash):
				continue
			var u_sp := _ug_u01(_ug_hash(ix, iz, 9539))
			var u_ht := _ug_u01(_ug_hash(ix, iz, 9547))
			var sp := 14
			var ht := 18.0
			if wet_w > 0.36:
				if u_sp < 0.28:
					sp = 8; ht = lerpf(13.0, 22.0, u_ht)
				elif u_sp < 0.50:
					sp = 7; ht = lerpf(12.0, 20.0, u_ht)
				elif u_sp < 0.72:
					sp = 11; ht = lerpf(8.5, 14.5, u_ht)
				elif u_sp < 0.88:
					sp = 2; ht = lerpf(9.5, 16.0, u_ht)
				else:
					sp = 10; ht = lerpf(8.0, 13.5, u_ht)
			elif gy > 2580.0 or rock_w > 0.28:
				if u_sp < 0.38:
					sp = 4; ht = lerpf(13.0, 25.0, u_ht)
				elif u_sp < 0.72:
					sp = 16; ht = lerpf(16.0, 29.0, u_ht)
				elif u_sp < 0.90:
					sp = 14; ht = lerpf(16.0, 28.0, u_ht)
				else:
					sp = 3; ht = lerpf(12.0, 21.0, u_ht)
			elif grove > 0.68 and u_sp < 0.58:
				sp = 11; ht = lerpf(8.5, 15.0, u_ht)
			else:
				if u_sp < 0.13:
					sp = 1; ht = lerpf(22.0, 36.0, u_ht)
				elif u_sp < 0.27:
					sp = 14; ht = lerpf(18.0, 31.0, u_ht)
				elif u_sp < 0.39:
					sp = 15; ht = lerpf(18.0, 29.0, u_ht)
				elif u_sp < 0.52:
					sp = 3; ht = lerpf(13.0, 23.0, u_ht)
				elif u_sp < 0.65:
					sp = 2; ht = lerpf(9.5, 16.5, u_ht)
				elif u_sp < 0.76:
					sp = 6; ht = lerpf(10.5, 18.0, u_ht)
				elif u_sp < 0.85:
					sp = 13; ht = lerpf(7.5, 13.0, u_ht)
				elif u_sp < 0.93:
					sp = 12; ht = lerpf(9.0, 15.5, u_ht)
				elif u_sp < 0.992:
					sp = 5; ht = lerpf(8.5, 14.0, u_ht)
				else:
					sp = 18; ht = lerpf(5.5, 9.0, u_ht)
			# Natural multi-cohort tree growth stages (climax closed canopy has fewer saplings; open woodland/gaps/margins recruit young cohorts)
			var u_age := _ug_u01(_ug_hash(ix, iz, 9557))
			var sap_cut := 0.06 if dens > 0.58 else 0.22
			var juv_cut := 0.18 if dens > 0.58 else 0.52
			if u_age < sap_cut:
				ht *= lerpf(0.18, 0.38, u_age / maxf(0.01, sap_cut))
			elif u_age < juv_cut:
				ht *= lerpf(0.42, 0.78, (u_age - sap_cut) / maxf(0.01, juv_cut - sap_cut))
			else:
				ht *= lerpf(0.86, 1.16, (u_age - juv_cut) / maxf(0.01, 1.0 - juv_cut))
			var v := _ug_hash(ix, iz, 9551) & 3
			var d3 := sqrt(d2_xz + (gy - cam_reg.y) * (gy - cam_reg.y))
			var is_hero := d3 <= hero_r
			var pkey := "0|%d|%d|%s" % [sp, v, "2" if is_hero else "1"]
			if not proto_h.has(pkey):
				pkey = "0|%d|%d|%s" % [sp, v, "1" if is_hero else "2"]
				if not proto_h.has(pkey):
					continue
				is_hero = pkey.ends_with("|2")
			var sc := clampf(ht / maxf(float(proto_h[pkey]), 0.25), 0.15, 6.0)
			var yaw := _ug_u01(_ug_hash(ix, iz, 9563)) * TAU
			_append_basis_row_s(bufs, cnts, pkey, Vector3(rx - ox_s, gy - 0.25 - oy_s, rz - oz_s), yaw, sc, Vector3.UP, 0.0)
			if is_hero:
				add_hero += 1
			else:
				add_mid += 1

	if mid_r > inner_r + 20.0:
		var c2 := 54.0
		var mid_r2 := mid_r * mid_r
		var jx0 := int(floor((cam_reg.x - mid_r) / c2))
		var jx1 := int(floor((cam_reg.x + mid_r) / c2))
		var jz0 := int(floor((cam_reg.z - mid_r) / c2))
		var jz1 := int(floor((cam_reg.z + mid_r) / c2))
		const FAR_SPS := [1, 14, 15, 4, 16, 3, 6, 8]
		const FAR_H0 := [22.0, 18.0, 18.0, 14.0, 17.0, 14.0, 12.0, 14.0]
		const FAR_H1 := [36.0, 32.0, 30.0, 26.0, 30.0, 24.0, 19.0, 23.0]
		for jz in range(jz0, jz1 + 1):
			for jx in range(jx0, jx1 + 1):
				var rx := (float(jx) + 0.14 + 0.72 * _ug_u01(_ug_hash(jx, jz, 9601))) * c2
				var rz := (float(jz) + 0.14 + 0.72 * _ug_u01(_ug_hash(jx, jz, 9613))) * c2
				var dx := rx - cam_reg.x
				var dz := rz - cam_reg.z
				var d2_xz := dx * dx + dz * dz
				if d2_xz <= inner_r2 or d2_xz > mid_r2 or rx > -22000.0 or _is_subcell_covered_snap(rx, rz, open_pboxes, chunk_boxes, chunk_flora_by_id):
					continue
				if not sample_surface_in_snap(surfs, rx, rz, sf):
					continue
				var gy := sf[0]; var rock_w := sf[1]; var wet_w := sf[2]; var slope := sf[3]
				if wet_w >= 0.98 or gy > 3380.0 or slope > 0.44 or rock_w > 0.70:
					continue
				var d2_3d := d2_xz + (gy - cam_reg.y) * (gy - cam_reg.y)
				if d2_3d > mid_r2:
					continue
				var patch := _patch_noise(rx, rz, 260.0, 9521)
				var dens := 0.78 * (1.0 - smoothstep(2920.0, 3380.0, gy)) * (1.0 - smoothstep(-72000.0, -24000.0, rx)) * (0.25 + 0.95 * patch) * (1.0 - smoothstep(0.42, 0.70, rock_w))
				if _ug_u01(_ug_hash(jx, jz, 9619)) > dens:
					continue
				var k_idx := _ug_hash(jx, jz, 9623) & 7
				if gy > 2600.0 and k_idx < 3:
					k_idx = 3 + (k_idx & 1)
				var sp: int = FAR_SPS[k_idx]
				var ht := lerpf(float(FAR_H0[k_idx]), float(FAR_H1[k_idx]), _ug_u01(_ug_hash(jx, jz, 9629)))
				var v := _ug_hash(jx, jz, 9631) & 3
				var pkey := "0|%d|%d|1" % [sp, v]
				if not proto_h.has(pkey):
					pkey = "0|%d|%d|2" % [sp, v]
					if not proto_h.has(pkey):
						continue
				var sc := clampf(ht / maxf(float(proto_h[pkey]), 0.25), 0.15, 6.0)
				var yaw := _ug_u01(_ug_hash(jx, jz, 9643)) * TAU
				_append_basis_row_s(bufs, cnts, pkey, Vector3(rx - ox_s, gy - 0.25 - oy_s, rz - oz_s), yaw, sc, Vector3.UP, 0.0)
				add_mid += 1
	return Vector2i(add_hero, add_mid)


# Pure thread-safe flora + wild-forest + undergrowth buffer builder (zero SceneTree touches).
static func build_flora_buffers_from_snapshot(snap: Dictionary, cam_reg: Vector3, ox_s: float, oy_s: float, oz_s: float, hero_r: float, mid_r: float) -> Dictionary:
	var proto_h: Dictionary = snap["proto_h"]
	var sources: Array = snap["sources"]
	var mon_specs: Array = snap.get("mon_specs", [])
	var lod_px := float(snap.get("flora_lod_px", 0.0))
	var bufs := {}
	var cnts := {}
	var hero_n := 0
	var mid_n := 0
	var near_trees := 0
	var mid_r2 := mid_r * mid_r
	var cx_cam := cam_reg.x
	var cy_cam := cam_reg.y
	var cz_cam := cam_reg.z

	for ft_v in sources:
		var ft: Dictionary = ft_v
		var fo: Array = ft["origin"]
		var fox := float(fo[0])
		var foz := float(fo[2])
		var keys: Array = ft["keys"]
		var nkeys := keys.size()
		var D: PackedFloat32Array = ft["data"]
		var nrows := D.size() / 6
		var sub_n := int(ft.get("sub_n", 0))
		var offs: PackedInt32Array = ft.get("offs", PackedInt32Array())
		var ranges := []
		if sub_n > 0 and offs.size() == sub_n * sub_n + 1:
			var fbox: Array = ft["box"]
			var fbx0 := float(fbox[0]); var fbz0 := float(fbox[1])
			var fsp_x := maxf(1.0, float(fbox[2]) - fbx0)
			var fsp_z := maxf(1.0, float(fbox[3]) - fbz0)
			var sx0 := clampi(int(floor((cx_cam - mid_r - fbx0) / fsp_x * float(sub_n))), 0, sub_n - 1)
			var sx1 := clampi(int(floor((cx_cam + mid_r - fbx0) / fsp_x * float(sub_n))), 0, sub_n - 1)
			var sz0 := clampi(int(floor((cz_cam - mid_r - fbz0) / fsp_z * float(sub_n))), 0, sub_n - 1)
			var sz1 := clampi(int(floor((cz_cam + mid_r - fbz0) / fsp_z * float(sub_n))), 0, sub_n - 1)
			for sz in range(sz0, sz1 + 1):
				for sx in range(sx0, sx1 + 1):
					var ci := sz * sub_n + sx
					if offs[ci + 1] > offs[ci]:
						ranges.append([offs[ci], offs[ci + 1]])
		elif nrows > 0:
			ranges.append([0, nrows])

		for rg in ranges:
			var r_lo := int(rg[0])
			var r_hi := int(rg[1])
			for i in range(r_lo, r_hi):
				var o6 := i * 6
				var rx := fox + D[o6]
				var dx := rx - cx_cam
				if dx > mid_r or dx < -mid_r:
					continue
				var rz := foz + D[o6 + 2]
				var dz := rz - cz_cam
				if dz > mid_r or dz < -mid_r:
					continue
				if not mon_specs.is_empty():
					var in_mon := false
					for ms_v in mon_specs:
						var ms: Dictionary = ms_v
						var mbox: Array = ms.get("box", [])
						if mbox.size() >= 4:
							var lp := _monastery_local_static(ms, rx, rz)
							if lp.x >= float(mbox[0]) + 18.0 and lp.x <= float(mbox[2]) - 18.0 and lp.y >= float(mbox[1]) + 18.0 and lp.y <= float(mbox[3]) - 18.0:
								in_mon = true
								break
					if in_mon:
						continue
				var ry := D[o6 + 1]
				var dy := ry - cy_cam
				var d2 := dx * dx + dy * dy + dz * dz
				if d2 > mid_r2:
					continue
				var ki := int(D[o6 + 5])
				if ki < 0 or ki >= nkeys:
					continue
				var d := sqrt(d2)
				var ht_row := D[o6 + 4]
				if d2 < 900.0 and ht_row >= 4.0:
					near_trees += 1
				if d > 1050.0:
					if ht_row < 13.0:
						continue
					if d > 1650.0 and (i & 1) != 0:
						continue
				var bk := str(keys[ki])
				var pkey := ""
				var is_hero := false
				if bk.ends_with("|s"):
					if d > hero_r * 1.2:
						continue
					pkey = bk
					is_hero = true
				elif d <= hero_r:
					pkey = bk + "|2"
					if not proto_h.has(pkey):
						pkey = bk + "|1"
					is_hero = pkey.ends_with("|2")
				else:
					pkey = bk + "|1"
					if not proto_h.has(pkey):
						pkey = bk + "|2"
					is_hero = pkey.ends_with("|2")
				if not proto_h.has(pkey):
					continue
				var sc := clampf(ht_row / maxf(float(proto_h[pkey]), 0.25), 0.12, 8.0) * (1.14 if d > 1650.0 else 1.0)
				var rot := D[o6 + 3]
				var cr := cos(rot) * sc
				var sr := sin(rot) * sc
				var lx := rx - ox_s
				var ly := ry - oy_s
				var lz := rz - oz_s
				var list_b: Array
				if bufs.has(pkey):
					list_b = bufs[pkey]
				else:
					list_b = []
					bufs[pkey] = list_b
					cnts[pkey] = 0
				list_b.append(cr); list_b.append(0.0); list_b.append(sr); list_b.append(lx)
				list_b.append(0.0); list_b.append(sc); list_b.append(0.0); list_b.append(ly)
				list_b.append(-sr); list_b.append(0.0); list_b.append(cr); list_b.append(lz)
				cnts[pkey] = int(cnts[pkey]) + 1
				if is_hero:
					hero_n += 1
				else:
					mid_n += 1

	var wf := _append_wild_forest_snap(snap, cam_reg, ox_s, oy_s, oz_s, hero_r, mid_r, bufs, cnts)
	hero_n += wf.x
	mid_n += wf.y
	var ug_n := _append_undergrowth_snap(snap, cam_reg, ox_s, oy_s, oz_s, bufs, cnts)

	var uploads: Array = []   # [[ckey, PackedFloat32Array, n_inst], ...]
	var used := {}
	var band_n := {}
	var active_pools := 0
	for pkey in cnts:
		var n_inst: int = int(cnts[pkey])
		var raw12 := PackedFloat32Array(bufs[pkey] as Array)
		var is_tree := lod_px > 0.0 and not str(pkey).begins_with("ug|")
		if not is_tree or n_inst <= 0:
			used[pkey] = true
			uploads.append([str(pkey), raw12, n_inst])
			if n_inst > 0:
				active_pools += 1
			continue
		if not (str(pkey).ends_with("|2") or str(pkey).ends_with("|s")):
			var mk := str(pkey) + "@m"
			used[mk] = true
			uploads.append([mk, raw12, n_inst])
			if n_inst > 0:
				active_pools += 1
				band_n["m"] = int(band_n.get("m", 0)) + n_inst
			continue
		var by_band := [[], [], []]
		for j in n_inst:
			var ddx := raw12[j * 12 + 3] + ox_s - cx_cam
			var ddy := raw12[j * 12 + 7] + oy_s - cy_cam
			var ddz := raw12[j * 12 + 11] + oz_s - cz_cam
			var dd := sqrt(ddx * ddx + ddy * ddy + ddz * ddz)
			(by_band[0 if dd < float(FLORA_BANDS[0]) else (1 if dd < float(FLORA_BANDS[1]) else 2)] as Array).append(j)
		for bi in 3:
			var idx: Array = by_band[bi]
			if idx.is_empty():
				continue
			var sub := PackedFloat32Array()
			sub.resize(idx.size() * 12)
			for k in idx.size():
				var s0 := int(idx[k]) * 12
				for q in 12:
					sub[k * 12 + q] = raw12[s0 + q]
			var bk_key := "%s@%d" % [pkey, bi]
			used[bk_key] = true
			uploads.append([bk_key, sub, idx.size()])
			band_n[str(bi)] = int(band_n.get(str(bi), 0)) + idx.size()
		active_pools += 1

	return {
		"origin": [ox_s, oy_s, oz_s],
		"uploads": uploads,
		"used": used,
		"band_n": band_n,
		"active_pools": active_pools,
		"trees_near": near_trees,
		"hero": hero_n,
		"mid": mid_n,
		"undergrowth": ug_n,
	}


static func _shift_buf12(raw12: PackedFloat32Array, n_inst: int, delta: Vector3) -> PackedFloat32Array:
	if n_inst <= 0 or delta.length_squared() < 1e-5:
		return raw12
	var out := raw12
	for j in n_inst:
		var o := j * 12
		out[o + 3] += delta.x
		out[o + 7] += delta.y
		out[o + 11] += delta.z
	return out


func _drain_flora_uploads(max_per_frame: int) -> void:
	if _flora_upload_queue.is_empty():
		return
	var delta := Vector3(
		float(_flora_upload_origin[0]) - float(origin[0]),
		float(_flora_upload_origin[1]) - float(origin[1]),
		float(_flora_upload_origin[2]) - float(origin[2])
	)
	var done := 0
	while not _flora_upload_queue.is_empty() and done < max_per_frame:
		var item: Array = _flora_upload_queue.pop_front()
		var ckey := str(item[0])
		if ckey == "__prune__":
			var n_nodes := 0
			for pk in _stream_flora_pools:
				if _flora_upload_used.has(pk):
					n_nodes += (_stream_flora_pools[pk] as Array).size()
					continue
				for mi in _stream_flora_pools[pk]:
					(mi as MultiMeshInstance3D).multimesh.instance_count = 0
					(mi as MultiMeshInstance3D).visible = false
			flora_band_stats = {"pools": int(item[1]), "nodes": n_nodes, "bands": item[2]}
			break
		var raw12: PackedFloat32Array = item[1]
		var n_inst := int(item[2])
		_fill_flora_pool(ckey, _shift_buf12(raw12, n_inst, delta), n_inst)
		done += 1


func request_flora_async(cam_reg: Vector3, hero_r := 420.0, mid_r := -1.0) -> void:
	if mid_r < 0.0:
		mid_r = default_flora_mid_r()
	if not flora_enabled or _stream_flora_root == null:
		refresh_flora_at(cam_reg, hero_r, mid_r)
		return
	request_grass_async(cam_reg, false)
	_ensure_flora_lib()
	if _flora_protos.is_empty():
		_last_flora_cam = cam_reg
		return
	if _flora_task >= 0 or not _flora_upload_queue.is_empty():
		_flora_queued_cam = cam_reg
		_flora_has_queued = true
		return
	_last_flora_cam = cam_reg
	_flora_cam = cam_reg
	_flora_hero_r = hero_r
	_flora_mid_r = mid_r
	_flora_snap = capture_flora_snapshot(Vector2(cam_reg.x, cam_reg.z), mid_r + 64.0, true)
	_flora_task = WorkerThreadPool.add_task(_run_flora_job, false, "krator flora")


func _run_flora_job() -> void:
	var so: Array = _flora_snap["origin"]
	_flora_res = build_flora_buffers_from_snapshot(
		_flora_snap, _flora_cam, float(so[0]), float(so[1]), float(so[2]), _flora_hero_r, _flora_mid_r
	)


# how many trees stand within 30 m of the camera (as of the last refresh_flora_at)
func flora_near(_cam_reg: Vector3) -> float:
	return float(trees_near) if flora_enabled else 0.0


## Graded road-quality movement speed multiplier at region coordinates `(rx, rz)`:
## 1.22x on main valley trunk highways (`clear_r >= 3.4`), 1.15x on graded village roads (`>= 2.7`),
## 1.08x on footpaths/trails, 1.00x off-road.
func road_speed_at(rx: float, rz: float) -> float:
	_ensure_road_and_built_caches()
	var gx := int(floor(rx / 64.0))
	var gz := int(floor(rz / 64.0))
	var ck := gx * 100003 + gz
	if not _road_hash.has(ck):
		return 1.0
	var segs: PackedFloat32Array = _road_hash[ck]
	var best_mul := 1.0
	var k := 0
	while k + 5 < segs.size():
		var ax := segs[k]
		var az := segs[k + 1]
		var vx := segs[k + 2]
		var vz := segs[k + 3]
		var inv_l2 := segs[k + 4]
		var cr := segs[k + 5]
		var t := clampf(((rx - ax) * vx + (rz - az) * vz) * inv_l2, 0.0, 1.0)
		var dx := rx - (ax + vx * t)
		var dz := rz - (az + vz * t)
		if dx * dx + dz * dz <= (cr + 1.2) * (cr + 1.2):
			var mul := 1.22 if cr >= 3.4 else (1.15 if cr >= 2.7 else 1.08)
			if mul > best_mul:
				best_mul = mul
		k += 6
	return best_mul


func refresh_flora_at(cam_reg: Vector3, hero_r := 420.0, mid_r := 2800.0) -> Dictionary:
	_last_flora_cam = cam_reg
	_flora_upload_queue.clear()
	if not flora_enabled or _stream_flora_root == null:
		for pkey in _stream_flora_pools:
			for mi in _stream_flora_pools[pkey]:
				(mi as MultiMeshInstance3D).multimesh.instance_count = 0
				(mi as MultiMeshInstance3D).visible = false
		if _grass != null:
			_grass.clear_all()
		return {"hero": 0, "mid": 0, "undergrowth": 0, "pools": 0, "grass_near": 0, "grass_mid": 0, "grass_plume": 0}
	var gr_d := update_grass_near(cam_reg, true)
	_ensure_flora_lib()
	if _flora_protos.is_empty():
		return {"hero": 0, "mid": 0, "undergrowth": 0, "pools": 0,
			"grass_near": int(gr_d.get("near", 0)), "grass_mid": int(gr_d.get("mid", 0)), "grass_plume": int(gr_d.get("plume", 0))}

	var snap := capture_flora_snapshot(Vector2(cam_reg.x, cam_reg.z), mid_r + 64.0, true)
	var ox_s := float(origin[0])
	var oy_s := float(origin[1])
	var oz_s := float(origin[2])
	var res := build_flora_buffers_from_snapshot(snap, cam_reg, ox_s, oy_s, oz_s, hero_r, mid_r)
	trees_near = int(res["trees_near"])
	var uploads: Array = res["uploads"]
	var used: Dictionary = res["used"]
	var active_pools := 0
	for up_v in uploads:
		var up_item: Array = up_v
		if _fill_flora_pool(str(up_item[0]), up_item[1] as PackedFloat32Array, int(up_item[2])):
			if not str(up_item[0]).contains("@") or str(up_item[0]).ends_with("@m"):
				active_pools += 1
	active_pools = int(res["active_pools"])
	var n_nodes := 0
	for ckey in _stream_flora_pools:
		if used.has(ckey):
			n_nodes += (_stream_flora_pools[ckey] as Array).size()
			continue
		for mi in _stream_flora_pools[ckey]:
			(mi as MultiMeshInstance3D).multimesh.instance_count = 0
			(mi as MultiMeshInstance3D).visible = false
	flora_band_stats = {"pools": active_pools, "nodes": n_nodes, "bands": res["band_n"]}
	return {
		"hero": int(res["hero"]),
		"mid": int(res["mid"]),
		"undergrowth": int(res["undergrowth"]),
		"pools": active_pools,
		"grass_near": int(gr_d.get("near", 0)),
		"grass_mid": int(gr_d.get("mid", 0)),
		"grass_plume": int(gr_d.get("plume", 0)),
	}


# ================================================================ Lattice Tree Botanical Quality Pass
static var _lat_pad_tex: ImageTexture = null
static var _lat_sprig_tex: ImageTexture = null
static var _lat_saucer_mesh: ArrayMesh = null
static var _lat_umbrella_mesh: ArrayMesh = null
static var _lat_saucer_mat: ShaderMaterial = null
static var _lat_umbrella_mat: ShaderMaterial = null


static func _ensure_lattice_tree_assets() -> bool:
	if _lat_saucer_mesh != null and _lat_umbrella_mesh != null and _lat_saucer_mat != null and _lat_umbrella_mat != null:
		return true
	var pad_path := "res://data/biome-testbed/oidong/valley/tex/padcard.albedo.webp"
	var spr_path := "res://data/biome-testbed/oidong/valley/tex/leaf.small.albedo.webp"
	if not FileAccess.file_exists(pad_path) or not FileAccess.file_exists(spr_path):
		return false
	if _lat_pad_tex == null:
		var pimg := Image.new()
		if pimg.load_webp_from_buffer(FileAccess.get_file_as_bytes(pad_path)) != OK:
			return false
		pimg.convert(Image.FORMAT_RGBA8)
		# Normalize padcard green mean toward neutral white while preserving veined relief, dewdrops & bronze serrated rim
		var pdata := pimg.get_data()
		for o in range(0, pdata.size(), 4):
			var a := int(pdata[o + 3])
			if a >= 32:
				var rf := clampf((float(pdata[o]) / 255.0) * 1.48, 0.0, 1.0)
				var gf := clampf((float(pdata[o + 1]) / 255.0) * 1.18, 0.0, 1.0)
				var bf := clampf((float(pdata[o + 2]) / 255.0) * 1.72, 0.0, 1.0)
				pdata[o] = int(roundf(rf * 255.0))
				pdata[o + 1] = int(roundf(gf * 255.0))
				pdata[o + 2] = int(roundf(bf * 255.0))
		pimg.set_data(pimg.get_width(), pimg.get_height(), false, Image.FORMAT_RGBA8, pdata)
		KData._fill_clear(pimg)
		pimg.generate_mipmaps()
		_lat_pad_tex = ImageTexture.create_from_image(pimg)
	if _lat_sprig_tex == null:
		var simg := Image.new()
		if simg.load_webp_from_buffer(FileAccess.get_file_as_bytes(spr_path)) != OK:
			return false
		simg.convert(Image.FORMAT_RGBA8)
		KData._fill_clear(simg)
		simg.generate_mipmaps()
		_lat_sprig_tex = ImageTexture.create_from_image(simg)

	_lat_saucer_mat = ShaderMaterial.new()
	_lat_saucer_mat.shader = KratorBiome.FOLIAGE
	_lat_saucer_mat.set_shader_parameter("albedo_tex", _lat_pad_tex)
	_lat_saucer_mat.set_shader_parameter("has_tex", true)
	_lat_saucer_mat.set_shader_parameter("flip_v", false)
	_lat_saucer_mat.set_shader_parameter("alpha_test", 0.38)
	_lat_saucer_mat.set_shader_parameter("sway_a", 0.028)
	_lat_saucer_mat.set_shader_parameter("sway_c", 1.0)
	_lat_saucer_mat.set_shader_parameter("sway_w", Vector3.ZERO)
	_lat_saucer_mat.set_shader_parameter("root_anchor", 1.0)
	_lat_saucer_mat.set_shader_parameter("back_light", 0.34)
	_lat_saucer_mat.set_shader_parameter("srgb_vcol", false)

	_lat_umbrella_mat = ShaderMaterial.new()
	_lat_umbrella_mat.shader = KratorBiome.FOLIAGE
	_lat_umbrella_mat.set_shader_parameter("albedo_tex", _lat_sprig_tex)
	_lat_umbrella_mat.set_shader_parameter("has_tex", true)
	_lat_umbrella_mat.set_shader_parameter("flip_v", false)
	_lat_umbrella_mat.set_shader_parameter("alpha_test", 0.36)
	_lat_umbrella_mat.set_shader_parameter("sway_a", 0.055)
	_lat_umbrella_mat.set_shader_parameter("sway_c", 0.0)
	_lat_umbrella_mat.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	_lat_umbrella_mat.set_shader_parameter("root_anchor", 0.45)
	_lat_umbrella_mat.set_shader_parameter("back_light", 0.36)
	_lat_umbrella_mat.set_shader_parameter("srgb_vcol", false)

	# 1. Unit-radius veined botanical saucer mesh + peripheral scalloped foliage skirt
	var sv := PackedVector3Array()
	var sn := PackedVector3Array()
	var suv := PackedVector2Array()
	var scol := PackedColorArray()
	var sidx := PackedInt32Array()
	var segs := 28
	var prof := [
		[0.0, -0.09, 0.0, true],
		[0.36, -0.06, 0.35, true],
		[0.72, 0.01, 0.70, true],
		[0.98, 0.11, 0.94, true],
		[1.06, 0.16, 1.00, true],
		[0.97, 0.15, 0.93, false],
		[0.58, 0.06, 0.56, false],
		[0.0, 0.02, 0.0, false],
	]
	for r_i in prof.size():
		var pr: Array = prof[r_i]
		var rad := float(pr[0])
		var yy := float(pr[1])
		var uv_r := float(pr[2]) * 0.468
		var is_bot := bool(pr[3])
		for s_i in range(segs + 1):
			var ang := float(s_i) / float(segs) * TAU
			var lobe := 1.0 + 0.045 * sin(ang * 5.0) + 0.025 * cos(ang * 9.0)
			var rr := rad * lobe
			var px := cos(ang) * rr
			var pz := sin(ang) * rr
			var py := yy + (0.018 * sin(ang * 5.0) if rad > 0.5 else 0.0)
			sv.append(Vector3(px, py, pz))
			var ny := -0.82 if is_bot else 0.90
			var nr := 0.38 if rad > 0.3 else 0.0
			sn.append(Vector3(cos(ang) * nr, ny, sin(ang) * nr).normalized())
			suv.append(Vector2(0.5 + cos(ang) * uv_r, 0.5 + sin(ang) * uv_r))
			var shade := (0.76 + 0.18 * (rad / 1.06)) if is_bot else (1.06 - 0.10 * (1.0 - rad / 1.06))
			scol.append(Color(shade * 0.96, shade * 1.04, shade * 0.92, 1.0))
	var row_w := segs + 1
	for r_i in range(prof.size() - 1):
		var up_face := r_i >= 4
		for s_i in segs:
			var a := r_i * row_w + s_i
			var b := (r_i + 1) * row_w + s_i
			var c := (r_i + 1) * row_w + s_i + 1
			var d := r_i * row_w + s_i + 1
			var want_n := Vector3.UP if up_face else Vector3.DOWN
			if ((sv[b] - sv[a]).cross(sv[c] - sv[a])).dot(want_n) < 0.0:
				sidx.append_array([a, b, c, a, c, d])
			else:
				sidx.append_array([a, c, b, a, d, c])
	# Add a secondary offset upper leaf-pad layer slightly rotated & smaller so each saucer reads as layered living pads
	var base2 := sv.size()
	for s_i in range(segs + 1):
		var ang := float(s_i) / float(segs) * TAU + 0.55
		var lobe := 0.78 * (1.0 + 0.05 * cos(ang * 4.0))
		sv.append(Vector3(0.0, 0.06, 0.0))
		sn.append(Vector3.UP)
		suv.append(Vector2(0.5, 0.5))
		scol.append(Color(1.08, 1.12, 0.98, 1.0))
		sv.append(Vector3(cos(ang) * lobe, 0.21 + 0.025 * sin(ang * 4.0), sin(ang) * lobe))
		sn.append(Vector3(cos(ang) * 0.25, 0.96, sin(ang) * 0.25).normalized())
		suv.append(Vector2(0.5 + cos(ang) * 0.468, 0.5 + sin(ang) * 0.468))
		scol.append(Color(1.14, 1.18, 1.02, 1.0))
	for s_i in segs:
		var c0 := base2 + s_i * 2
		var r0 := c0 + 1
		var r1 := c0 + 3
		if ((sv[r0] - sv[c0]).cross(sv[r1] - sv[c0])).dot(Vector3.UP) < 0.0:
			sidx.append_array([c0, r0, r1])
		else:
			sidx.append_array([c0, r1, r0])
	var s_arr := []
	s_arr.resize(Mesh.ARRAY_MAX)
	s_arr[Mesh.ARRAY_VERTEX] = sv
	s_arr[Mesh.ARRAY_NORMAL] = sn
	s_arr[Mesh.ARRAY_TEX_UV] = suv
	s_arr[Mesh.ARRAY_COLOR] = scol
	s_arr[Mesh.ARRAY_INDEX] = sidx
	_lat_saucer_mesh = ArrayMesh.new()
	_lat_saucer_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s_arr)

	# 2. Lush arched alpha-cutout botanical sprig cluster for `umbrella` (uses 3x3 atlas cells of leaf.small.albedo.webp)
	var uv_v := PackedVector3Array()
	var uv_n := PackedVector3Array()
	var uv_t := PackedVector2Array()
	var uv_c := PackedColorArray()
	var uv_i := PackedInt32Array()
	# Slender stem (6-sided) with opaque center-texel UV on cell (1,1)
	var st_n := 5
	for k in range(st_n + 1):
		var a := float(k) / float(st_n) * TAU
		var cx_s := cos(a); var cz_s := sin(a)
		uv_v.append(Vector3(cx_s * 0.028, 0.0, cz_s * 0.028))
		uv_n.append(Vector3(cx_s, 0.2, cz_s).normalized())
		uv_t.append(Vector2(0.50, 0.52))
		uv_c.append(Color(0.52, 0.62, 0.44, 1.0))
		uv_v.append(Vector3(cx_s * 0.018, 0.56, cz_s * 0.018))
		uv_n.append(Vector3(cx_s, 0.2, cz_s).normalized())
		uv_t.append(Vector2(0.50, 0.52))
		uv_c.append(Color(0.66, 0.78, 0.56, 1.0))
	for k in st_n:
		var b0 := k * 2
		uv_i.append_array([b0, b0 + 2, b0 + 1, b0 + 1, b0 + 2, b0 + 3])
	# 7 arched radial frond cards + 2 upright crown cards mapped to 3x3 sprig cells
	var n_fronds := 7
	for f_i in n_fronds:
		var ang := float(f_i) / float(n_fronds) * TAU + 0.21
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var cell_x := f_i % 3
		var cell_y := (f_i / 3) % 3
		var u0 := (float(cell_x) + 0.03) / 3.0
		var u1 := (float(cell_x) + 0.97) / 3.0
		var v_top := (float(cell_y) + 0.03) / 3.0
		var v_bot := (float(cell_y) + 0.97) / 3.0
		var w_half := 0.46
		var p_base := dir * 0.04 + Vector3(0.0, 0.40, 0.0)
		var p_mid := dir * 0.48 + Vector3(0.0, 0.92, 0.0)
		var p_tip := dir * 0.94 + Vector3(0.0, 0.74, 0.0)
		var v_mid := (v_top + v_bot) * 0.5
		var vb := uv_v.size()
		var c_base := Color(0.76, 0.86, 0.78, 1.0)
		var c_mid := Color(1.04, 1.10, 1.06, 1.0)
		var c_tip := Color(1.18, 1.16, 1.22, 1.0)
		var n_up := (Vector3.UP * 0.82 + dir * 0.35).normalized()
		uv_v.append(p_base - side * (w_half * 0.55)); uv_n.append(n_up); uv_t.append(Vector2(u0, v_bot)); uv_c.append(c_base)
		uv_v.append(p_base + side * (w_half * 0.55)); uv_n.append(n_up); uv_t.append(Vector2(u1, v_bot)); uv_c.append(c_base)
		uv_v.append(p_mid - side * w_half); uv_n.append(n_up); uv_t.append(Vector2(u0, v_mid)); uv_c.append(c_mid)
		uv_v.append(p_mid + side * w_half); uv_n.append(n_up); uv_t.append(Vector2(u1, v_mid)); uv_c.append(c_mid)
		uv_v.append(p_tip - side * (w_half * 0.85)); uv_n.append(n_up); uv_t.append(Vector2(u0, v_top)); uv_c.append(c_tip)
		uv_v.append(p_tip + side * (w_half * 0.85)); uv_n.append(n_up); uv_t.append(Vector2(u1, v_top)); uv_c.append(c_tip)
		uv_i.append_array([vb, vb + 2, vb + 1, vb + 1, vb + 2, vb + 3, vb + 2, vb + 4, vb + 3, vb + 3, vb + 4, vb + 5])
	for cr_i in 2:
		var ang_c := float(cr_i) * PI * 0.5 + 0.38
		var side_c := Vector3(cos(ang_c), 0.0, sin(ang_c)) * 0.42
		var u0_c := 1.0 / 3.0 + 0.01; var u1_c := 2.0 / 3.0 - 0.01
		var vt_c := 0.01; var vb_c := 1.0 / 3.0 - 0.01
		var vc0 := uv_v.size()
		var n_cr := Vector3(0.0, 1.0, 0.0)
		uv_v.append(Vector3(0.0, 0.44, 0.0) - side_c); uv_n.append(n_cr); uv_t.append(Vector2(u0_c, vb_c)); uv_c.append(Color(0.84, 0.92, 0.86, 1.0))
		uv_v.append(Vector3(0.0, 0.44, 0.0) + side_c); uv_n.append(n_cr); uv_t.append(Vector2(u1_c, vb_c)); uv_c.append(Color(0.84, 0.92, 0.86, 1.0))
		uv_v.append(Vector3(0.0, 1.16, 0.0) - side_c); uv_n.append(n_cr); uv_t.append(Vector2(u0_c, vt_c)); uv_c.append(Color(1.22, 1.16, 1.28, 1.0))
		uv_v.append(Vector3(0.0, 1.16, 0.0) + side_c); uv_n.append(n_cr); uv_t.append(Vector2(u1_c, vt_c)); uv_c.append(Color(1.22, 1.16, 1.28, 1.0))
		uv_i.append_array([vc0, vc0 + 2, vc0 + 1, vc0 + 1, vc0 + 2, vc0 + 3])
	var u_arr := []
	u_arr.resize(Mesh.ARRAY_MAX)
	u_arr[Mesh.ARRAY_VERTEX] = uv_v
	u_arr[Mesh.ARRAY_NORMAL] = uv_n
	u_arr[Mesh.ARRAY_TEX_UV] = uv_t
	u_arr[Mesh.ARRAY_COLOR] = uv_c
	u_arr[Mesh.ARRAY_INDEX] = uv_i
	_lat_umbrella_mesh = ArrayMesh.new()
	_lat_umbrella_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, u_arr)
	return true


# Appends curved S-bend strand-to-fork boughs + a sculpted fluted bark crown union where the helical lower strands meet the upper limbs
static func _append_lattice_junction_graft(src_mesh: Mesh, region_box: AABB) -> ArrayMesh:
	if src_mesh == null or src_mesh.get_surface_count() == 0:
		return null
	var arr := src_mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.size() < 60:
		return null
	var in_pts := PackedVector3Array()
	var in_cols := PackedColorArray()
	var COL: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var has_col := COL.size() == V.size()
	var ymin := INF
	var ymax := -INF
	for i in V.size():
		var p := V[i]
		if region_box.has_point(p):
			in_pts.append(p)
			if has_col:
				in_cols.append(COL[i])
			ymin = minf(ymin, p.y)
			ymax = maxf(ymax, p.y)
	var span_y := ymax - ymin
	if in_pts.size() < 60 or span_y < 5.0:
		return null

	# Locate the mid-height waist centroid (x, z) and exact fork Y where upper limbs start inside the open helical cage
	var mid_lo := ymin + span_y * 0.40
	var mid_hi := ymin + span_y * 0.58
	var mid_sum := Vector2.ZERO
	var mid_cnt := 0
	var ref_col := Color(0.65, 0.60, 0.54, 1.0)
	var col_sum := Vector3.ZERO
	for i in in_pts.size():
		var p := in_pts[i]
		if p.y >= mid_lo and p.y <= mid_hi:
			mid_sum += Vector2(p.x, p.z)
			if has_col and i < in_cols.size():
				col_sum += Vector3(in_cols[i].r, in_cols[i].g, in_cols[i].b)
			mid_cnt += 1
	if mid_cnt < 12:
		return null
	var mid_xz := mid_sum / float(mid_cnt)
	if has_col:
		var mc := col_sum / float(mid_cnt)
		ref_col = Color(mc.x, mc.y, mc.z, 1.0)

	var fork_p := Vector3(mid_xz.x, ymin + span_y * 0.50, mid_xz.y)
	var found_fork := false
	var y_scan := ymin + span_y * 0.38
	while y_scan <= ymin + span_y * 0.58:
		var c_sum := Vector3.ZERO
		var c_cnt := 0
		for p in in_pts:
			if p.y >= y_scan and p.y <= y_scan + 0.40 and Vector2(p.x - mid_xz.x, p.z - mid_xz.y).length() < 0.52:
				c_sum += p
				c_cnt += 1
		if c_cnt >= 5:
			fork_p = c_sum / float(c_cnt)
			found_fork = true
			break
		y_scan += 0.22
	if not found_fork:
		return null

	# Cluster the outer helical strand top vertices around fork_p (r in 0.54..1.90 m, y in fork_p.y - 0.55 .. fork_p.y + 0.20)
	var cand := []
	for p in in_pts:
		if p.y >= fork_p.y - 0.55 and p.y <= fork_p.y + 0.22:
			var r_xz := Vector2(p.x - fork_p.x, p.z - fork_p.z).length()
			if r_xz >= 0.54 and r_xz <= 1.90:
				cand.append([atan2(p.z - fork_p.z, p.x - fork_p.x), p])
	if cand.is_empty():
		return null
	cand.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var clusters := []
	for entry in cand:
		var ang := float(entry[0])
		var pt: Vector3 = entry[1]
		if clusters.is_empty():
			clusters.append([ang, pt, 1])
		else:
			var last: Array = clusters[clusters.size() - 1]
			if absf(ang - float(last[0])) < 0.42:
				var cnt_l := int(last[2])
				last[0] = (float(last[0]) * float(cnt_l) + ang) / float(cnt_l + 1)
				last[1] = ((last[1] as Vector3) * float(cnt_l) + pt) / float(cnt_l + 1)
				last[2] = cnt_l + 1
			else:
				clusters.append([ang, pt, 1])
	if clusters.size() >= 2:
		var first_c: Array = clusters[0]
		var last_c: Array = clusters[clusters.size() - 1]
		if (float(first_c[0]) + TAU) - float(last_c[0]) < 0.42:
			var n0 := int(first_c[2]); var n1 := int(last_c[2])
			first_c[1] = ((first_c[1] as Vector3) * float(n0) + (last_c[1] as Vector3) * float(n1)) / float(n0 + n1)
			first_c[2] = n0 + n1
			clusters.pop_back()

	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var UV2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2] if arr[Mesh.ARRAY_TEX_UV2] is PackedVector2Array else PackedVector2Array()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var has_n := N.size() == V.size()
	var has_uv := UV0.size() == V.size()
	var has_uv2 := UV2.size() == V.size()
	var nv := V.duplicate()
	var nn := N.duplicate() if has_n else PackedVector3Array()
	var nuv := UV0.duplicate() if has_uv else PackedVector2Array()
	var nuv2 := UV2.duplicate() if has_uv2 else PackedVector2Array()
	var ncol := COL.duplicate() if has_col else PackedColorArray()
	var nidx := IDX.duplicate()
	if nidx.is_empty():
		nidx.resize(V.size())
		for i in V.size():
			nidx[i] = i
	var ref_uv2 := Vector2(0.0, -1.0)
	if has_uv2:
		for i in V.size():
			if region_box.has_point(V[i]) and absf(V[i].y - fork_p.y) < 0.6:
				ref_uv2 = UV2[i]
				break

	# 1. Sweep curved continuation boughs from each helical strand tip smoothly into the central fork
	var rings := 7
	var sides := 8
	for cl in clusters:
		var p_tip: Vector3 = cl[1]
		var low_sum := Vector3.ZERO
		var low_cnt := 0
		for p in in_pts:
			if p.y >= p_tip.y - 1.25 and p.y <= p_tip.y - 0.45 and Vector2(p.x - p_tip.x, p.z - p_tip.z).length() < 0.85:
				low_sum += p
				low_cnt += 1
		var t_up := (p_tip - (low_sum / float(low_cnt))).normalized() if low_cnt > 0 else Vector3(0.0, 1.0, 0.0)
		if t_up.y < 0.35:
			t_up = Vector3(t_up.x, 0.65, t_up.z).normalized()
		var p0 := p_tip - t_up * 0.28
		var p1 := p_tip + t_up * 0.44
		var p2 := Vector3(lerpf(p_tip.x, fork_p.x, 0.74), fork_p.y + 0.48, lerpf(p_tip.z, fork_p.z, 0.74))
		var p3 := Vector3(lerpf(p_tip.x, fork_p.x, 0.90), fork_p.y + 0.92, lerpf(p_tip.z, fork_p.z, 0.90))
		var base_vi := nv.size()
		for r_i in range(rings + 1):
			var t := float(r_i) / float(rings)
			var omt := 1.0 - t
			var center := p0 * (omt * omt * omt) + p1 * (3.0 * omt * omt * t) + p2 * (3.0 * omt * t * t) + p3 * (t * t * t)
			var tang := ((p1 - p0) * (3.0 * omt * omt) + (p2 - p1) * (6.0 * omt * t) + (p3 - p2) * (3.0 * t * t)).normalized()
			var ref_ax := Vector3.UP if absf(tang.y) < 0.92 else Vector3.RIGHT
			var bx := tang.cross(ref_ax).normalized()
			var bz := bx.cross(tang).normalized()
			var rad := lerpf(0.18, 0.145, t) * (1.0 + 0.12 * sin(t * PI))
			for s_i in range(sides + 1):
				var ang := float(s_i) / float(sides) * TAU
				var nrm := (bx * cos(ang) + bz * sin(ang)).normalized()
				nv.append(center + nrm * rad)
				if has_n: nn.append(nrm)
				if has_uv: nuv.append(Vector2(float(s_i) / float(sides), t * 1.6))
				if has_uv2: nuv2.append(ref_uv2)
				if has_col: ncol.append(ref_col)
		var stride_s := sides + 1
		for r_i in rings:
			for s_i in sides:
				var a := base_vi + r_i * stride_s + s_i
				var b := a + stride_s
				var c := b + 1
				var d := a + 1
				var out_n := ((nv[a] + nv[c]) * 0.5 - (p0.lerp(p3, (float(r_i) + 0.5) / float(rings)))).normalized()
				if ((nv[b] - nv[a]).cross(nv[c] - nv[a])).dot(out_n) < 0.0:
					nidx.append_array([a, b, c, a, c, d])
				else:
					nidx.append_array([a, c, b, a, d, c])

	# 2. Sculpted fluted wooden crown union collar uniting the converging strands and diverging upper limbs
	var c_rings := 7
	var c_sides := 16
	var n_lobes := maxi(5, clusters.size())
	var col_base := nv.size()
	for r_i in range(c_rings + 1):
		var u := float(r_i) / float(c_rings)
		var yy := lerpf(fork_p.y + 0.02, fork_p.y + 1.02, u)
		var bell := sin(u * PI)
		var r_core := lerpf(0.22, 0.34, u) + 0.24 * bell
		for s_i in range(c_sides + 1):
			var ang := float(s_i) / float(c_sides) * TAU
			var flute := 1.0 + 0.10 * bell * cos(ang * float(n_lobes))
			var rr := r_core * flute
			var nrm := Vector3(cos(ang), (0.35 - 0.70 * u), sin(ang)).normalized()
			nv.append(Vector3(fork_p.x + cos(ang) * rr, yy, fork_p.z + sin(ang) * rr))
			if has_n: nn.append(nrm)
			if has_uv: nuv.append(Vector2(float(s_i) / float(c_sides) * 2.0, u * 1.4))
			if has_uv2: nuv2.append(ref_uv2)
			if has_col: ncol.append(ref_col)
	var c_stride := c_sides + 1
	for r_i in c_rings:
		for s_i in c_sides:
			var a := col_base + r_i * c_stride + s_i
			var b := a + c_stride
			var c := b + 1
			var d := a + 1
			var out_c := Vector3(nv[a].x - fork_p.x, 0.0, nv[a].z - fork_p.z).normalized()
			if ((nv[b] - nv[a]).cross(nv[c] - nv[a])).dot(out_c) < 0.0:
				nidx.append_array([a, b, c, a, c, d])
			else:
				nidx.append_array([a, c, b, a, d, c])
	# Cap bottom & top of crown union so looking straight up from beneath is 100% solid bark
	for cap_end: int in [0, c_rings]:
		var cap_y := fork_p.y + (0.0 if cap_end == 0 else 1.04)
		var cap_n := Vector3.DOWN if cap_end == 0 else Vector3.UP
		var ctr_vi := nv.size()
		nv.append(Vector3(fork_p.x, cap_y, fork_p.z))
		if has_n: nn.append(cap_n)
		if has_uv: nuv.append(Vector2(0.5, 0.5))
		if has_uv2: nuv2.append(ref_uv2)
		if has_col: ncol.append(ref_col)
		var ring0: int = col_base + cap_end * c_stride
		for s_i in c_sides:
			var v0: int = ring0 + s_i
			var v1: int = ring0 + s_i + 1
			if ((nv[v0] - nv[ctr_vi]).cross(nv[v1] - nv[ctr_vi])).dot(cap_n) < 0.0:
				nidx.append_array([ctr_vi, v0, v1])
			else:
				nidx.append_array([ctr_vi, v1, v0])

	var earr := []
	earr.resize(Mesh.ARRAY_MAX)
	earr[Mesh.ARRAY_VERTEX] = nv
	if has_n: earr[Mesh.ARRAY_NORMAL] = nn
	if has_uv: earr[Mesh.ARRAY_TEX_UV] = nuv
	if has_uv2: earr[Mesh.ARRAY_TEX_UV2] = nuv2
	if has_col: earr[Mesh.ARRAY_COLOR] = ncol
	earr[Mesh.ARRAY_INDEX] = nidx
	var out_m := ArrayMesh.new()
	var smat := src_mesh.surface_get_material(0)
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
	if smat != null:
		out_m.surface_set_material(0, smat)
	return out_m


# Synthesizes polar `padcard` UVs onto baked multi-saucer meshes (`flora/0|19|*` in Place & StreamFlora)
static func _upgrade_baked_saucer_mesh(src_mesh: Mesh) -> ArrayMesh:
	if src_mesh == null or src_mesh.get_surface_count() == 0:
		return null
	var arr := src_mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.is_empty():
		return null
	# Each baked G.saucer() dish has 104 vertices (8 profile rings x 13 radial steps) or 80 indexed vertices
	var stride_v := 104 if (V.size() % 104) == 0 else (80 if (V.size() % 80) == 0 else V.size())
	var uvs := PackedVector2Array()
	uvs.resize(V.size())
	var n_dishes := V.size() / stride_v
	for d_i in n_dishes:
		var b0 := d_i * stride_v
		var c_xz := Vector2.ZERO
		for k in stride_v:
			c_xz += Vector2(V[b0 + k].x, V[b0 + k].z)
		c_xz /= float(stride_v)
		var max_r := 0.25
		for k in stride_v:
			max_r = maxf(max_r, Vector2(V[b0 + k].x - c_xz.x, V[b0 + k].z - c_xz.y).length())
		for k in stride_v:
			var dv := Vector2(V[b0 + k].x - c_xz.x, V[b0 + k].z - c_xz.y) / max_r
			uvs[b0 + k] = Vector2(0.5 + dv.x * 0.468, 0.5 + dv.y * 0.468)
	var earr := arr.duplicate()
	earr[Mesh.ARRAY_TEX_UV] = uvs
	earr[Mesh.ARRAY_TANGENT] = null
	var out_m := ArrayMesh.new()
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
	return out_m


# Rebuilds baked multi-umbrella meshes (`flora/0|19|*`) into lush arched `leaf.small` botanical sprig clusters
static func _upgrade_baked_umbrella_mesh(src_mesh: Mesh) -> ArrayMesh:
	if src_mesh == null or src_mesh.get_surface_count() == 0 or _lat_umbrella_mesh == null:
		return null
	var arr := src_mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var COL: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var has_col := COL.size() == V.size()
	if V.size() < 12:
		return null
	# Each baked G.umbrella() has 15 or 19 vertices; detect each clump via greedy 0.45 m clustering or exact divisor
	var u_stride := 0
	for cand_s: int in [15, 19, 16, 18, 21, 22]:
		if (V.size() % cand_s) == 0 and (V.size() / cand_s) >= 8 and (V.size() / cand_s) <= 120:
			u_stride = cand_s
			break
	if u_stride <= 0:
		return null
	var proto_arr := _lat_umbrella_mesh.surface_get_arrays(0)
	var pv: PackedVector3Array = proto_arr[Mesh.ARRAY_VERTEX]
	var pn: PackedVector3Array = proto_arr[Mesh.ARRAY_NORMAL]
	var puv: PackedVector2Array = proto_arr[Mesh.ARRAY_TEX_UV]
	var pcol: PackedColorArray = proto_arr[Mesh.ARRAY_COLOR]
	var pidx: PackedInt32Array = proto_arr[Mesh.ARRAY_INDEX]

	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_uv := PackedVector2Array()
	var out_col := PackedColorArray()
	var out_idx := PackedInt32Array()
	var n_umb := V.size() / u_stride
	for ui in n_umb:
		var b0 := ui * u_stride
		var lo := Vector3(INF, INF, INF)
		var hi := Vector3(-INF, -INF, -INF)
		var c_tint := Color(0.62, 0.76, 0.86, 1.0)
		for k in u_stride:
			lo = lo.min(V[b0 + k])
			hi = hi.max(V[b0 + k])
			if has_col and k == u_stride - 1:
				c_tint = COL[b0 + k]
		var base_p := Vector3((lo.x + hi.x) * 0.5, lo.y, (lo.z + hi.z) * 0.5)
		var h_s := clampf(hi.y - lo.y, 0.35, 1.6)
		var r_s := clampf(maxf(hi.x - lo.x, hi.z - lo.z) * 1.15, 0.45, 1.8)
		var rot_b := Basis(Vector3.UP, float(ui) * 2.39996)
		var v_off := out_v.size()
		for k in pv.size():
			var lp := Vector3(pv[k].x * r_s, pv[k].y * h_s, pv[k].z * r_s)
			out_v.append(base_p + rot_b * lp)
			out_n.append(rot_b * pn[k])
			out_uv.append(puv[k])
			out_col.append(Color(c_tint.r * pcol[k].r, c_tint.g * pcol[k].g, c_tint.b * pcol[k].b, 1.0))
		for ix in pidx:
			out_idx.append(v_off + ix)
	var earr := []
	earr.resize(Mesh.ARRAY_MAX)
	earr[Mesh.ARRAY_VERTEX] = out_v
	earr[Mesh.ARRAY_NORMAL] = out_n
	earr[Mesh.ARRAY_TEX_UV] = out_uv
	earr[Mesh.ARRAY_COLOR] = out_col
	earr[Mesh.ARRAY_INDEX] = out_idx
	var out_m := ArrayMesh.new()
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
	return out_m


static func _upgrade_oidong_lattice_trees(w: Node3D, is_monastery: bool) -> void:
	if w == null or not _ensure_lattice_tree_assets():
		return
	var items := w.get_node_or_null("Items")
	var saucer_centers: Array[Vector3] = []
	if items != null:
		for ch in items.get_children():
			if not (ch is MultiMeshInstance3D):
				continue
			var mmi := ch as MultiMeshInstance3D
			var mm := mmi.multimesh
			if mm == null or mm.mesh == null:
				continue
			var km: Dictionary = mmi.get_meta("krator", {})
			var id_s := str(km.get("id", ""))
			var nm_s := str(km.get("name", ""))
			if id_s == "oidong/saucer":
				mm.mesh = _lat_saucer_mesh
				mmi.material_override = _lat_saucer_mat
				var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
				var buf := mm.buffer
				for i in mm.instance_count:
					var o := i * stride
					saucer_centers.append(Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
			elif id_s == "oidong/umbrella":
				mm.mesh = _lat_umbrella_mesh
				mmi.material_override = _lat_umbrella_mat
			elif nm_s.begins_with("flora/0|19|"):
				var sm := mmi.material_override as ShaderMaterial
				if sm != null and sm.shader == KratorBiome.BARK:
					var grafted := _append_lattice_junction_graft(mm.mesh, AABB(Vector3(-18.0, -1.5, -18.0), Vector3(36.0, 26.0, 36.0)))
					if grafted != null:
						mm.mesh = grafted
				elif sm != null and sm.shader == KratorBiome.FOLIAGE:
					var has_t = sm.get_shader_parameter("has_tex")
					if has_t is bool and not bool(has_t):
						var sw_w = sm.get_shader_parameter("sway_w")
						var is_umb := (sw_w is Vector3) and (sw_w as Vector3).length_squared() > 0.01
						if is_umb:
							var reb_u := _upgrade_baked_umbrella_mesh(mm.mesh)
							if reb_u != null:
								mm.mesh = reb_u
								var umat := _lat_umbrella_mat.duplicate() as ShaderMaterial
								umat.set_shader_parameter("srgb_vcol", bool(sm.get_shader_parameter("srgb_vcol")))
								mmi.material_override = umat
						else:
							var reb_s := _upgrade_baked_saucer_mesh(mm.mesh)
							if reb_s != null:
								mm.mesh = reb_s
								var smat_d := _lat_saucer_mat.duplicate() as ShaderMaterial
								smat_d.set_shader_parameter("srgb_vcol", bool(sm.get_shader_parameter("srgb_vcol")))
								mmi.material_override = smat_d

	if is_monastery and not saucer_centers.is_empty():
		var buckets := w.get_node_or_null("Buckets")
		if buckets != null:
			var tree_boxes: Array[AABB] = []
			for sc in saucer_centers:
				var merged := false
				for bi in tree_boxes.size():
					var bx := tree_boxes[bi]
					var bc := bx.position + bx.size * 0.5
					if Vector2(sc.x - bc.x, sc.z - bc.z).length() < 20.0:
						tree_boxes[bi] = bx.expand(Vector3(sc.x - 10.0, -2.0, sc.z - 10.0)).expand(Vector3(sc.x + 10.0, sc.y + 4.0, sc.z + 10.0))
						merged = true
						break
				if not merged:
					tree_boxes.append(AABB(Vector3(sc.x - 12.0, -2.0, sc.z - 12.0), Vector3(24.0, sc.y + 6.0, 24.0)))
			for bch in buckets.get_children():
				if not (bch is MeshInstance3D):
					continue
				var bmi := bch as MeshInstance3D
				var bkm: Dictionary = bmi.get_meta("krator", {})
				if str(bkm.get("id", "")) == "oidong/bark1" and bmi.mesh != null:
					for tbox in tree_boxes:
						var gm := _append_lattice_junction_graft(bmi.mesh, tbox)
						if gm != null:
							bmi.mesh = gm
