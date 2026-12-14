## A kit building one can walk into: its own mesh made volumetric boxes (godot/CLAUDE.md rule 3: never a one-sided
## trimesh). A piece's structural surfaces are voxelized (VOX m cells, a triangle sampled finer than half a cell) and the
## filled cells merged greedily into boxes, in the piece's own frame: its floors, porches and steps stand as slabs a
## capsule walks on, its walls as thin boxes, and its doorways stay open (the kit's door leaves are KDoor's, with their
## own colliders: krator/kit_doors.gd). A town swaps a lot's one solid footprint box for these near the walker
## (isles/is_walk_in.gd); the boxes of a piece are worked out once, off the main thread, and kept on disk.
##
##   var wb := KratorKitWalkBoxes.new()
##   wb.request(pid, proto)          # starts the piece's boxes in a worker (a no-op once known)
##   wb.boxes(pid) -> Array[AABB]    # [] until ready
class_name KratorKitWalkBoxes
extends RefCounted

const VOX := 0.25                   # the cell across (m): walls of a kit piece are 0.15-0.3 m
const VOX_Y := 0.1                  # and up: a floor or tread stands within 0.1 m of the kit's (a 0.25 m cell left a porch's
                                    # lip 0.56 m over the stair's head, past the walker's step)
const MAX_CELLS := 4_000_000        # a piece larger than this is voxelized coarser
const CACHE_DIR := "user://kit_walk_boxes/"
const VERSION := 4
const NO_COLLIDE_FAMS := ["roofTile", "shingle", "leaf", "foliage"]

var _boxes := {}                    # pid -> Array[AABB]
var _pending := {}                  # pid -> task id
var _mutex := Mutex.new()
var _done := {}                     # pid -> Array[AABB] from a worker, picked up on the main thread


func boxes(pid: String) -> Array:
	_collect()
	return _boxes.get(pid, [])


func ready(pid: String) -> bool:
	_collect()
	return _boxes.has(pid)


## start working out a piece's boxes (proto: KratorMultikitCity.protos[pid]); reads the disk cache first
func request(pid: String, proto: Dictionary) -> void:
	if _boxes.has(pid) or _pending.has(pid):
		return
	var tris := 0
	var soups: Array = []
	for s_v: Variant in (proto.get("surfaces", []) as Array):
		var s: Dictionary = s_v
		if bool(s.get("non_structural", false)) or bool(s.get("glass", false)) or s.get("arrays") == null:
			continue
		# a roof's thatch and the medallions on it are not stood on nor walked into: left out, an eave hung over a
		# stair's head (the Kautoan house's skirt, 1.5 m over its top treads) no longer stops the walker
		var fam := str(s.get("fam", ""))
		if fam.begins_with("thatch") or fam.begins_with("med") or fam in NO_COLLIDE_FAMS:
			continue
		var arr: Array = s["arrays"]
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		soups.append([v, ix])
		tris += (ix.size() if ix.size() > 0 else v.size()) / 3
	var portals: Array = []
	var meta: Dictionary = proto.get("meta", {}) if proto.get("meta") is Dictionary else {}
	if meta.get("lighting") is Dictionary:
		portals = ((meta["lighting"] as Dictionary).get("portals", []) as Array).duplicate(true)
	var path := CACHE_DIR + "%s_%d_v%d.json" % [pid.replace(":", "_").replace("#", "_"), tris, VERSION]
	if FileAccess.file_exists(path):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if doc is Array:
			var out: Array = []
			for b_v: Variant in doc:
				var b: Array = b_v
				out.append(AABB(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5])))
			_boxes[pid] = out
			return
	_pending[pid] = WorkerThreadPool.add_task(_work.bind(pid, soups, portals, path))


func _collect() -> void:
	_mutex.lock()
	var got := _done.duplicate()
	_done.clear()
	_mutex.unlock()
	for pid: String in got.keys():
		_boxes[pid] = got[pid]
		if _pending.has(pid):
			WorkerThreadPool.wait_for_task_completion(int(_pending[pid]))
			_pending.erase(pid)


func _work(pid: String, soups: Array, portals: Array, path: String) -> void:
	var out := voxel_boxes(soups, portals)
	var rows: Array = []
	for b: AABB in out:
		rows.append([snappedf(b.position.x, 0.001), snappedf(b.position.y, 0.001), snappedf(b.position.z, 0.001),
			snappedf(b.size.x, 0.001), snappedf(b.size.y, 0.001), snappedf(b.size.z, 0.001)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE_DIR))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(rows))
	_mutex.lock()
	_done[pid] = out
	_mutex.unlock()


## the boxes of a triangle soup ([[vertices, indices], ...], one frame): voxelize, then merge filled cells greedily
## (runs along x, rows along z, slabs along y). Each door portal ({pos, yaw, w, h}, the kit's lighting record) is cut
## through the wall above its sill, a little wider than the opening: a 0.25 m cell would otherwise narrow a 0.96 m door
## past a walker's 0.72 m.
static func voxel_boxes(soups: Array, portals: Array = []) -> Array:
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	for sp: Array in soups:
		for p: Vector3 in (sp[0] as PackedVector3Array):
			lo = lo.min(p)
			hi = hi.max(p)
	if lo.x == INF:
		return []
	var vox := VOX
	var voy := VOX_Y
	var cell := Vector3(vox, voy, vox)
	var dims := Vector3i(((hi - lo) / cell).ceil()) + Vector3i.ONE
	while dims.x * dims.y * dims.z > MAX_CELLS:
		vox *= 1.25
		cell = Vector3(vox, voy, vox)
		dims = Vector3i(((hi - lo) / cell).ceil()) + Vector3i.ONE
	var nx := dims.x
	var ny := dims.y
	var nz := dims.z
	var grid := PackedByteArray()
	grid.resize(nx * ny * nz)
	var inv := Vector3.ONE / cell
	var step := voy * 0.9
	for sp: Array in soups:
		var v: PackedVector3Array = sp[0]
		var ix: PackedInt32Array = sp[1]
		var nt := (ix.size() if ix.size() > 0 else v.size()) / 3
		for t in nt:
			var a: Vector3 = v[ix[t * 3]] if ix.size() > 0 else v[t * 3]
			var b: Vector3 = v[ix[t * 3 + 1]] if ix.size() > 0 else v[t * 3 + 1]
			var c: Vector3 = v[ix[t * 3 + 2]] if ix.size() > 0 else v[t * 3 + 2]
			# samples finer than a cell on every axis, counted per axis (a floor needs few, a steep roof more)
			var e := (b - a).abs().max((c - b).abs()).max((a - c).abs())
			var n := maxi(1, int(ceil(maxf(maxf(e.x, e.z) / (vox * 0.9), e.y / step))))
			for i in n + 1:
				for j in n + 1 - i:
					var u := float(i) / float(n)
					var w := float(j) / float(n)
					var p := a + (b - a) * u + (c - a) * w
					var q := ((p - lo) * inv).floor()
					var cx := clampi(int(q.x), 0, nx - 1)
					var cy := clampi(int(q.y), 0, ny - 1)
					var cz := clampi(int(q.z), 0, nz - 1)
					grid[(cy * nz + cz) * nx + cx] = 1
	for pd_v: Variant in portals:
		var pd: Dictionary = pd_v
		if not (pd.get("pos") is Array) or str(pd.get("kind", "door")) != "door":
			continue
		var pa: Array = pd["pos"]
		var pp := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var yaw := float(pd.get("yaw", 0.0)) if pd.get("yaw") != null else 0.0
		var nrm := Vector3(sin(yaw), 0.0, cos(yaw))
		var along := Vector3(cos(yaw), 0.0, -sin(yaw))
		var hw := float(pd.get("w", 1.0)) * 0.5 + vox * 0.5
		var y0 := pp.y + 0.04
		var y1 := pp.y + float(pd.get("h", 2.1))
		var reach := hw + 0.6
		var q0 := (((pp - Vector3(reach, 0.0, reach)) - lo) * inv).floor()
		var q1 := (((pp + Vector3(reach, 0.0, reach)) - lo) * inv).ceil()
		for cy in range(clampi(int(floor((y0 - lo.y) * inv.y)), 0, ny - 1), clampi(int(ceil((y1 - lo.y) * inv.y)), 0, ny - 1) + 1):
			var ccy := lo.y + (float(cy) + 0.5) * voy
			if ccy < y0 or ccy > y1 + voy * 0.5:
				continue
			for cz in range(clampi(int(q0.z), 0, nz - 1), clampi(int(q1.z), 0, nz - 1) + 1):
				for cx in range(clampi(int(q0.x), 0, nx - 1), clampi(int(q1.x), 0, nx - 1) + 1):
					var cc := lo + (Vector3(cx, cy, cz) + Vector3(0.5, 0.5, 0.5)) * cell
					var dv := cc - pp
					if absf(dv.dot(along)) <= hw and absf(dv.dot(nrm)) <= 0.45:
						grid[(cy * nz + cz) * nx + cx] = 0
	# greedy merge: 1 = filled, 2 = taken into a box
	var out: Array = []
	for y in ny:
		for z in nz:
			var row := (y * nz + z) * nx
			var x := 0
			while x < nx:
				if grid[row + x] != 1:
					x += 1
					continue
				var x1 := x
				while x1 + 1 < nx and grid[row + x1 + 1] == 1:
					x1 += 1
				var z1 := z
				while z1 + 1 < nz:
					var ok := true
					var r2 := (y * nz + z1 + 1) * nx
					for xx in range(x, x1 + 1):
						if grid[r2 + xx] != 1:
							ok = false
							break
					if not ok:
						break
					z1 += 1
				var y1 := y
				while y1 + 1 < ny:
					var ok2 := true
					for zz in range(z, z1 + 1):
						var r3 := ((y1 + 1) * nz + zz) * nx
						for xx2 in range(x, x1 + 1):
							if grid[r3 + xx2] != 1:
								ok2 = false
								break
						if not ok2:
							break
					if not ok2:
						break
					y1 += 1
				for yy in range(y, y1 + 1):
					for zz2 in range(z, z1 + 1):
						var r4 := (yy * nz + zz2) * nx
						for xx3 in range(x, x1 + 1):
							grid[r4 + xx3] = 2
				out.append(AABB(lo + Vector3(x, y, z) * cell, Vector3(x1 - x + 1, y1 - y + 1, z1 - z + 1) * cell))
				x = x1 + 1
	return out
