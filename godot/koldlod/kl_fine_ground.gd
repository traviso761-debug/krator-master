extends RefCounted
## Kōlḍ-Lōḍ's fine ground (godot/koldlod.gd): the heightfield is 8 m cells (koldlod/kl_layout.gd, CELL), too coarse for the
## stream's channel (a bed 3 m wide in banks 1.6 m deep) and for the cuts behind the adits and the stamp mill. Here the
## cells along the stream (within PATCH_REACH of its line) and round each cut and raise (kl_layout.fine_rects) are drawn
## again PATCH_SUB x PATCH_SUB finer from the layout's own height function, with their own HeightMapShape3D; the coarse
## mesh loses those cells (no two surfaces fighting), and its collider is let down under them. Only these cells: the rest of
## the valley stays on its 8 m grid.
##
## The seam: a fine vertex on an edge the patch shares with a coarse cell takes the coarse cell's straight edge (the two
## grid heights' interpolation), so the fine mesh meets the coarse mesh with no crack; the patch reaches one cell past
## the features it draws, so those edges lie on plain ground. height(x, z) gives the drawn fine ground (NAN off the patch).

const L := preload("res://koldlod/kl_layout.gd")

var host: Node3D = null
var lay: Object = null
var gn := 0
var cell := 8.0
var half := 0.0
var sub := 6
var f := 8.0 / 6.0
var mask := PackedByteArray()     # per coarse cell: 0 off the patch, else its zone's index + 1
var zones: Array = []             # {i0, j0, i1, j1 (coarse cells, inclusive), x0, z0, nw, nd, data (fine heights, m)}
var stats := {"cells": 0, "zones": 0, "tris": 0, "crag_quads": 0}
var _hg := PackedFloat32Array()


func _init(p_host: Node3D, p_lay: Object) -> void:
	host = p_host
	lay = p_lay
	gn = int(host.get("grid_n"))
	cell = float(host.get("grid_cell"))
	half = float(host.get("grid_half"))
	sub = L.PATCH_SUB
	f = cell / float(sub)
	_hg = host.get("_h_grid")


func in_patch(i: int, j: int) -> bool:
	if i < 0 or j < 0 or i >= gn - 1 or j >= gn - 1:
		return false
	return mask[j * (gn - 1) + i] != 0


## the coarse ground (the heightfield's bilinear surface) at (x, z)
func _coarse(x: float, z: float) -> float:
	var fx := (x + half) / cell
	var fz := (z + half) / cell
	var i := clampi(int(floor(fx)), 0, gn - 2)
	var j := clampi(int(floor(fz)), 0, gn - 2)
	var tx := clampf(fx - float(i), 0.0, 1.0)
	var tz := clampf(fz - float(j), 0.0, 1.0)
	var a := _hg[j * gn + i]
	var b := _hg[j * gn + i + 1]
	var c := _hg[(j + 1) * gn + i]
	var d := _hg[(j + 1) * gn + i + 1]
	return (a + (b - a) * tx) * (1.0 - tz) + (c + (d - c) * tx) * tz


## a fine vertex's height, at global fine indices (gi, gj): the layout's exact ground where every cell it touches is on
## the patch, else the coarse surface (on the patch's outer edges and off it)
func _fine_value(gi: int, gj: int) -> float:
	var x := -half + float(gi) * f
	var z := -half + float(gj) * f
	var ci := gi / sub
	var cj := gj / sub
	var on_x := gi % sub == 0
	var on_z := gj % sub == 0
	var all_in := true
	for di: int in ([-1, 0] if on_x else [0]):
		for dj: int in ([-1, 0] if on_z else [0]):
			if not in_patch(ci + di, cj + dj):
				all_in = false
	if all_in and not (on_x and on_z):
		return float(lay.call("height", x, z))
	return _coarse(x, z)


## build the patch: `stream_line` the stream's [x, z, level] points; the meshes go under `parent` (the ground in
## `ground_mat`, the steep cells in `crag_mat`), the colliders on a body of their own
func build(parent: Node3D, terrain_mi: MeshInstance3D, ground_mat: Material, crag_mat: Material) -> Dictionary:
	var nc := gn - 1
	mask.resize(nc * nc)
	mask.fill(0)
	var core := PackedByteArray()
	core.resize(nc * nc)
	core.fill(0)
	var rects: Array = lay.call("fine_rects")
	var reach := L.PATCH_REACH + cell * 0.75
	for j in range(nc):
		var cz := -half + (float(j) + 0.5) * cell
		for i in range(nc):
			var cx := -half + (float(i) + 0.5) * cell
			var on := cz <= 704.0 and absf(cx - L.stream_x(cz)) < reach
			if not on:
				for r_v: Variant in rects:
					var r: Array = r_v
					if cx + cell * 0.5 > float(r[0]) and cx - cell * 0.5 < float(r[2]) and cz + cell * 0.5 > float(r[1]) and cz - cell * 0.5 < float(r[3]):
						on = true
						break
			if on:
				core[j * nc + i] = 1
	# one cell past the features: the patch's outer edges on plain ground
	var bboxes: Array = []
	for j in range(nc):
		for i in range(nc):
			var hit := false
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var ii := i + di
					var jj := j + dj
					if ii >= 0 and jj >= 0 and ii < nc and jj < nc and core[jj * nc + ii] != 0:
						hit = true
			if hit:
				mask[j * nc + i] = 255
				stats["cells"] = int(stats["cells"]) + 1
	# zones: the patch's connected groups' bounding boxes (merged where they overlap), one fine grid and one collider each
	var seen := PackedByteArray()
	seen.resize(nc * nc)
	seen.fill(0)
	for j in range(nc):
		for i in range(nc):
			if mask[j * nc + i] == 0 or seen[j * nc + i] != 0:
				continue
			var bb := [i, j, i, j]
			var stack: Array = [Vector2i(i, j)]
			seen[j * nc + i] = 1
			while not stack.is_empty():
				var c: Vector2i = stack.pop_back()
				bb = [mini(bb[0], c.x), mini(bb[1], c.y), maxi(bb[2], c.x), maxi(bb[3], c.y)]
				for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q := c + o
					if q.x >= 0 and q.y >= 0 and q.x < nc and q.y < nc and mask[q.y * nc + q.x] != 0 and seen[q.y * nc + q.x] == 0:
						seen[q.y * nc + q.x] = 1
						stack.append(q)
			bboxes.append(bb)
	var merged := true
	while merged:
		merged = false
		for a in range(bboxes.size()):
			for b in range(a + 1, bboxes.size()):
				var A: Array = bboxes[a]
				var B: Array = bboxes[b]
				if A[0] <= B[2] and B[0] <= A[2] and A[1] <= B[3] and B[1] <= A[3]:
					bboxes[a] = [mini(A[0], B[0]), mini(A[1], B[1]), maxi(A[2], B[2]), maxi(A[3], B[3])]
					bboxes.remove_at(b)
					merged = true
					break
			if merged:
				break
	for zi in range(bboxes.size()):
		var bb: Array = bboxes[zi]
		for j in range(int(bb[1]), int(bb[3]) + 1):
			for i in range(int(bb[0]), int(bb[2]) + 1):
				if mask[j * nc + i] != 0:
					mask[j * nc + i] = zi + 1
	# each zone's fine heights over its whole box (the coarse surface where it is off the patch)
	var body := StaticBody3D.new()
	body.name = "FineGroundBody"
	parent.add_child(body)
	for zi in range(bboxes.size()):
		var bb: Array = bboxes[zi]
		var gi0 := int(bb[0]) * sub
		var gj0 := int(bb[1]) * sub
		var nw := (int(bb[2]) - int(bb[0]) + 1) * sub + 1
		var nd := (int(bb[3]) - int(bb[1]) + 1) * sub + 1
		var data := PackedFloat32Array()
		data.resize(nw * nd)
		for v in range(nd):
			for u in range(nw):
				data[v * nw + u] = _fine_value(gi0 + u, gj0 + v)
		var z := {"i0": int(bb[0]), "j0": int(bb[1]), "i1": int(bb[2]), "j1": int(bb[3]), "x0": -half + float(gi0) * f,
			"z0": -half + float(gj0) * f, "nw": nw, "nd": nd, "data": data}
		zones.append(z)
		_zone_mesh(parent, z, ground_mat, crag_mat)
		# its collider: the fine surface (the coarse one, where it is off the patch: the same surface twice)
		var cs := CollisionShape3D.new()
		cs.name = "FineGround%d" % zi
		var hm := HeightMapShape3D.new()
		hm.map_width = nw
		hm.map_depth = nd
		var sc := PackedFloat32Array()
		sc.resize(data.size())
		for k in range(data.size()):
			sc[k] = data[k] / f
		hm.map_data = sc
		cs.shape = hm
		cs.scale = Vector3(f, f, f)
		cs.position = Vector3(float(z["x0"]) + float(nw - 1) * f * 0.5, 0.0, float(z["z0"]) + float(nd - 1) * f * 0.5)
		body.add_child(cs)
	stats["zones"] = zones.size()
	_cut_coarse(terrain_mi)
	return stats


## the fine mesh of one zone: the patch's cells only; a quad steep enough (and not a low bank by a pad or the stream's own
## banks) in the crag's rock, as kl_props.crag_overlay draws the coarse cells
func _zone_mesh(parent: Node3D, z: Dictionary, ground_mat: Material, crag_mat: Material) -> void:
	var nw := int(z["nw"])
	var nd := int(z["nd"])
	var data: PackedFloat32Array = z["data"]
	var x0 := float(z["x0"])
	var z0 := float(z["z0"])
	var vid := PackedInt32Array()
	vid.resize(nw * nd)
	vid.fill(-1)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var IG := PackedInt32Array()
	var IR := PackedInt32Array()
	var pads: Array = lay.get("pads")
	var raises: Array = lay.get("raises")
	var hv := func(u: int, v: int) -> float:
		return data[clampi(v, 0, nd - 1) * nw + clampi(u, 0, nw - 1)]
	for v in range(nd - 1):
		for u in range(nw - 1):
			var ci := int(z["i0"]) + u / sub
			var cj := int(z["j0"]) + v / sub
			if not in_patch(ci, cj):
				continue
			var ids := PackedInt32Array()
			for q: Vector2i in [Vector2i(u, v), Vector2i(u + 1, v), Vector2i(u, v + 1), Vector2i(u + 1, v + 1)]:
				var k := q.y * nw + q.x
				if vid[k] < 0:
					var y := data[k]
					V.append(Vector3(x0 + float(q.x) * f, y, z0 + float(q.y) * f))
					N.append(Vector3(float(hv.call(q.x - 1, q.y)) - float(hv.call(q.x + 1, q.y)), 2.0 * f,
						float(hv.call(q.x, q.y - 1)) - float(hv.call(q.x, q.y + 1))).normalized())
					C.append(Color(0.0, 0.0, 0.0, 1.0))
					vid[k] = V.size() - 1
				ids.append(vid[k])
			var a := data[v * nw + u]
			var b := data[v * nw + u + 1]
			var c := data[(v + 1) * nw + u]
			var d := data[(v + 1) * nw + u + 1]
			var sl := maxf(absf(b - a), absf(d - c)) / f + maxf(absf(c - a), absf(d - b)) / f
			var rock := false
			if sl >= 0.62:
				var cx := x0 + (float(u) + 0.5) * f
				var cz := z0 + (float(v) + 0.5) * f
				rock = cz > 700.0 or absf(cx - L.stream_x(cz)) > L.CH_BANK + 0.5
				if rock and sl < 1.3:
					for p_v: Variant in pads:
						if L.pad_weight(p_v as Dictionary, cx, cz) > 0.0:
							rock = false
							break
					for r_v: Variant in raises:
						if L.raise_weight(r_v as Dictionary, cx, cz) > 0.0:
							rock = false
							break
			# the coarse mesh's diagonal (a+1 to a+gn): outward faces clockwise
			var tri := [ids[0], ids[1], ids[2], ids[1], ids[3], ids[2]]
			if rock:
				IR.append_array(tri)
				stats["crag_quads"] = int(stats["crag_quads"]) + 1
			else:
				IG.append_array(tri)
	for pair: Array in [[IG, ground_mat, "FineGround"], [IR, crag_mat, "FineCrag"]]:
		var I: PackedInt32Array = pair[0]
		if I.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_COLOR] = C
		arr[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.name = "%s_%d_%d" % [str(pair[2]), int(z["i0"]), int(z["j0"])]
		mi.mesh = m
		mi.material_override = pair[1]
		parent.add_child(mi)
		stats["tris"] = int(stats["tris"]) + I.size() / 3


## the coarse terrain without the patch's cells (its mesh's triangles dropped), and its collider let down 8 m at every
## grid point all of whose cells are on the patch (there the fine collider is the ground)
func _cut_coarse(terrain_mi: MeshInstance3D) -> void:
	var nc := gn - 1
	var am := terrain_mi.mesh as ArrayMesh
	var arrs: Array = am.surface_get_arrays(0)
	var I: PackedInt32Array = arrs[Mesh.ARRAY_INDEX]
	var keep := PackedInt32Array()
	for j in range(nc):
		for i in range(nc):
			if mask[j * nc + i] != 0:
				continue
			var k := (j * nc + i) * 6
			for t in range(6):
				keep.append(I[k + t])
	arrs[Mesh.ARRAY_INDEX] = keep
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs)
	terrain_mi.mesh = m
	var tb := terrain_mi.get_parent().get_node_or_null("TerrainBody")
	if tb == null:
		return
	var cs := tb.get_child(0) as CollisionShape3D
	var hm := cs.shape as HeightMapShape3D
	var md := hm.map_data
	for j in range(1, gn - 1):
		for i in range(1, gn - 1):
			if in_patch(i - 1, j - 1) and in_patch(i, j - 1) and in_patch(i - 1, j) and in_patch(i, j):
				md[j * gn + i] -= 8.0 / cell
	hm.map_data = md


## the drawn fine ground at (x, z), or NAN off the patch
func height(x: float, z: float) -> float:
	var fx := (x + half) / cell
	var fz := (z + half) / cell
	var i := int(floor(fx))
	var j := int(floor(fz))
	if i < 0 or j < 0 or i >= gn - 1 or j >= gn - 1:
		return NAN
	var m := int(mask[j * (gn - 1) + i])
	if m == 0:
		return NAN
	var zr: Dictionary = zones[m - 1]
	var nw := int(zr["nw"])
	var nd := int(zr["nd"])
	var data: PackedFloat32Array = zr["data"]
	var gx := (x - float(zr["x0"])) / f
	var gz := (z - float(zr["z0"])) / f
	var u := clampi(int(floor(gx)), 0, nw - 2)
	var v := clampi(int(floor(gz)), 0, nd - 2)
	var tx := clampf(gx - float(u), 0.0, 1.0)
	var tz := clampf(gz - float(v), 0.0, 1.0)
	var a := data[v * nw + u]
	var b := data[v * nw + u + 1]
	var c := data[(v + 1) * nw + u]
	var d := data[(v + 1) * nw + u + 1]
	return (a + (b - a) * tx) * (1.0 - tz) + (c + (d - c) * tx) * tz
