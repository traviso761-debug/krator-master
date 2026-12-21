extends SceneTree
## What the teahouse kit piece itself stands on its floor (its daises, mats and columns), measured from the drawn mesh:
## every 0.25 m cell of its interior box where a triangle of the piece lies between the floor + 0.12 m and 2.0 m over it.
## Prints the cells merged into rectangles and checks them against XaFurnish.KIT_TAKEN["xa_teahouse"] (every measured
## cell inside a recorded rectangle). Heavy (it reads Erewhon's 185 MB kit pack): not part of xa_furnish_test.
##   python tools/harness.py lock --lane auto --stall 60 -- <godot> --headless --path godot --script res://tests/xa_teahouse_kit_probe.gd

const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const KIT := "res://data/erewhon/kits/xanadu.glb"
const KEY := "xa_teahouse"
const CELL := 0.25


func _initialize() -> void:
	_run.call_deferred()


func _collect(n: Node, xf: Transform3D, out: Array) -> void:
	var x := xf * (n as Node3D).transform if n is Node3D else xf
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m: Mesh = (n as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var arr := m.surface_get_arrays(si)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			var nt := I.size() / 3 if I.size() > 0 else V.size() / 3
			for t in nt:
				out.append([x * V[I[t * 3]] if I.size() > 0 else x * V[t * 3], x * V[I[t * 3 + 1]] if I.size() > 0 else x * V[t * 3 + 1],
					x * V[I[t * 3 + 2]] if I.size() > 0 else x * V[t * 3 + 2]])
	for c in n.get_children():
		_collect(c, x, out)


func _find(n: Node, nm: String) -> Node:
	if str(n.name) == nm:
		return n
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _run() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(KIT, st) != OK:
		print("FAIL  could not read ", KIT)
		quit(1)
		return
	var scene: Node = doc.generate_scene(st)
	var node := _find(scene, KEY + "__v0")
	if node == null:
		print("FAIL  no node ", KEY, "__v0")
		quit(1)
		return
	var tris: Array = []
	for c in node.get_children():
		_collect(c, Transform3D.IDENTITY, tris)
	var lt := XaFurnish.kit_lighting("xanadu", KEY)
	var ib: Array = lt["interiorBox"]
	var y0 := float(ib[1]) + 0.12
	var y1 := float(ib[1]) + 2.0
	var nx := int(ceil((float(ib[3]) - float(ib[0])) / CELL))
	var nz := int(ceil((float(ib[5]) - float(ib[2])) / CELL))
	var grid := PackedByteArray()
	grid.resize(nx * nz)
	for t_v: Variant in tris:
		var t: Array = t_v
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		if maxf(a.y, maxf(b.y, c.y)) < y0 or minf(a.y, minf(b.y, c.y)) > y1:
			continue
		var i0 := clampi(int(floor((minf(a.x, minf(b.x, c.x)) - float(ib[0])) / CELL)), 0, nx - 1)
		var i1 := clampi(int(floor((maxf(a.x, maxf(b.x, c.x)) - float(ib[0])) / CELL)), 0, nx - 1)
		var k0 := clampi(int(floor((minf(a.z, minf(b.z, c.z)) - float(ib[2])) / CELL)), 0, nz - 1)
		var k1 := clampi(int(floor((maxf(a.z, maxf(b.z, c.z)) - float(ib[2])) / CELL)), 0, nz - 1)
		if maxf(a.x, maxf(b.x, c.x)) < float(ib[0]) or minf(a.x, minf(b.x, c.x)) > float(ib[3]):
			continue
		if maxf(a.z, maxf(b.z, c.z)) < float(ib[2]) or minf(a.z, minf(b.z, c.z)) > float(ib[5]):
			continue
		for k in range(k0, k1 + 1):
			for i in range(i0, i1 + 1):
				grid[k * nx + i] = 1
	# the top height (over the floor, cm) of the kit's geometry under 1.6 m over the floor, round the back left dais
	var tops := {}
	for t_v: Variant in tris:
		var t: Array = t_v
		for p_v: Variant in t:
			var p: Vector3 = p_v
			if p.y < y0 - 0.1 or p.y > float(ib[1]) + 1.6 or p.x > -1.8 or p.z < -4.6 or p.z > -1.8:
				continue
			var ck := Vector2i(int(floor((p.x - float(ib[0])) / CELL)), int(floor((p.z - float(ib[2])) / CELL)))
			tops[ck] = maxf(float(tops.get(ck, -1.0)), p.y - float(ib[1]))
	print("top heights over the floor (cm), u from %.2f, v from -4.6 down the rows:" % float(ib[0]))
	for k in range(int(floor((-4.6 - float(ib[2])) / CELL)), int(floor((-1.8 - float(ib[2])) / CELL)) + 1):
		var row := ""
		for i in range(0, int(floor((-1.8 - float(ib[0])) / CELL)) + 1):
			var h: float = float(tops.get(Vector2i(i, k), -1.0))
			row += ("  . " if h < 0.0 else "%4d" % int(round(h * 100.0)))
		print(row)
	# the map, then greedy rectangles
	for k in nz:
		var row := ""
		for i in nx:
			row += "#" if grid[k * nx + i] == 1 else "."
		print(row)
	var used := grid.duplicate()
	var rects: Array = []
	for k in nz:
		for i in nx:
			if used[k * nx + i] != 1:
				continue
			var w := 1
			while i + w < nx and used[k * nx + i + w] == 1:
				w += 1
			var h := 1
			var grow := true
			while grow and k + h < nz:
				for ii in range(i, i + w):
					if used[(k + h) * nx + ii] != 1:
						grow = false
						break
				if grow:
					h += 1
			for kk in range(k, k + h):
				for ii in range(i, i + w):
					used[kk * nx + ii] = 2
			var u0 := float(ib[0]) + i * CELL
			var v0 := float(ib[2]) + k * CELL
			rects.append([snappedf(u0, 0.01), snappedf(v0, 0.01), snappedf(u0 + w * CELL, 0.01), snappedf(v0 + h * CELL, 0.01)])
	print("rects (u0, v0, u1, v1) in the piece's frame: ", rects)
	var rec: Array = XaFurnish.KIT_TAKEN.get(KEY, [])
	var outside := 0
	for k in nz:
		for i in nx:
			if grid[k * nx + i] != 1:
				continue
			var cu := float(ib[0]) + (i + 0.5) * CELL
			var cv := float(ib[2]) + (k + 0.5) * CELL
			var inside := false
			for r_v: Variant in rec:
				var r: Array = r_v
				if cu >= float(r[0]) and cu <= float(r[2]) and cv >= float(r[1]) and cv <= float(r[3]):
					inside = true
					break
			if not inside:
				outside += 1
	print(("PASS  " if outside == 0 else "FAIL  "), "every measured kit cell inside XaFurnish.KIT_TAKEN (outside=%d)" % outside)
	scene.free()
	quit(0 if outside == 0 else 1)
