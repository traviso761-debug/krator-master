extends SceneTree
## THE HILLSIDE KEPT BEHIND THEODIGA'S TERRACE WALLS (krator/kground_fine.gd; the owner, 2026-12-23), on the open world's own chunks:
##   python tools/harness.py lock --lane auto --stall 60 -- <godot> --headless --path . --script res://tests/xa_theodiga_fine_ground_test.gd -- --drawn --no-grass --no-flora
##   - the drawn ground stands through no wall's face at either near level (negative: with the fine ground off it does);
##   - it has no crack: on every split cell's edge, the chunks' borders too, the two sides agree (negative: a split cell moved up);
##   - a chunk it does not reach is the same to the byte; every index is in range.

const XaTown := preload("res://xanadu/xa_theodiga_town.gd")

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## a chunk's triangles seen from above, by its coarse cells
func bins(arr: Array, cell: float) -> Dictionary:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var out := {}
	for t in range(0, I.size(), 3):
		var a := V[I[t]]
		var b := V[I[t + 1]]
		var c := V[I[t + 2]]
		if absf((b.x - a.x) * (c.z - a.z) - (b.z - a.z) * (c.x - a.x)) < 1e-4:
			continue                  # (a skirt's)
		var m := (a + b + c) / 3.0
		var k := Vector2i(floori(m.x / cell), floori(m.z / cell))
		if not out.has(k):
			out[k] = []
		(out[k] as Array).append([a, b, c])
	return out


func surf(B: Dictionary, cell: float, x: float, z: float) -> float:
	for t: Array in (B.get(Vector2i(floori(x / cell), floori(z / cell)), []) as Array):
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var d := (b.x - a.x) * (c.z - a.z) - (b.z - a.z) * (c.x - a.x)
		var u := ((x - a.x) * (c.z - a.z) - (z - a.z) * (c.x - a.x)) / d
		var v := ((b.x - a.x) * (z - a.z) - (b.z - a.z) * (x - a.x)) / d
		if u >= -1e-4 and v >= -1e-4 and u + v <= 1.0002:
			return a.y + (b.y - a.y) * u + (c.y - a.y) * v
	return NAN


func _process(_d: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	run()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func run() -> void:
	var region: RefCounted = scene.get("region")
	var fines: Array = region.get("fine_grounds") if region != null else []
	ok("the town hands the region its fine ground", fines.size() == 1, "%d" % fines.size())
	if fines.is_empty():
		return
	var R: Dictionary = fines[0]
	var fwd: Transform3D = (R["inv"] as Transform3D).affine_inverse()
	var L: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/town-laid.json"))
	# points a hand's breadth out of the faces, in the region's frame
	var pts: Array = []
	for b_v: Variant in (L["benches"] as Array):
		var P: Array = b_v["pts"]
		for q_v: Variant in P:
			var q: Array = q_v
			for c_v: Variant in XaTown._courses(q, float(b_v["w"]) * 0.5, float(b_v.get("apron", 0.0))):
				var lo := float(c_v[1])
				var hi := float(c_v[2])
				if hi - lo < 1.0:
					continue
				for u: float in [0.15, 0.5, 0.85]:
					var d := float(c_v[0]) + (hi - lo) * u * float(b_v["batter"]) - 0.05
					pts.append(fwd * Vector3(float(q[0]) - float(q[3]) * d, lo + (hi - lo) * u, float(q[1]) - float(q[4]) * d))
	var LC: Array = region.get("LEVEL_CELLS")
	for lv in 2:
		var cell := float(LC[lv])
		var cm := cell * 64.0
		var keys := {}
		for p: Vector3 in pts:
			keys[Vector2i(floori(p.x / cm), floori(p.z / cm))] = true
		var got := []
		var ms := [0, 0]
		var tris := [0, 0]
		var bad_i := 0
		for on in 2:
			region.set("fine_grounds", fines if on == 1 else [])
			var D := {}
			for k: Vector2i in keys:
				var t0 := Time.get_ticks_msec()
				var arr: Array = region.call("_chunk_arrays", lv, k.x, k.y)
				ms[on] = maxi(ms[on], Time.get_ticks_msec() - t0)
				var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				var nv := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
				tris[on] += I.size() / 3
				for i in I:
					if i < 0 or i >= nv:
						bad_i += 1
				if (arr[Mesh.ARRAY_CUSTOM0] as PackedByteArray).size() != nv * 4 or (arr[Mesh.ARRAY_CUSTOM1] as PackedFloat32Array).size() != nv * 4 or (arr[Mesh.ARRAY_CUSTOM3] as PackedFloat32Array).size() != nv * 4 \
						or (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() != nv or (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() != nv or (arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() != nv:
					bad_i += 1
				D[k] = bins(arr, cell)
			var out := 0
			var worst := 0.0
			for p: Vector3 in pts:
				var k := Vector2i(floori(p.x / cm), floori(p.z / cm))
				var h := surf(D[k], cell, p.x - k.x * cm, p.z - k.y * cm)
				if is_nan(h) or h > p.y + 0.1:
					out += 1
					worst = maxf(worst, h - p.y)
					if on == 1 and lv == 0:
						var tp: Vector3 = (R["inv"] as Transform3D) * p
						print("      through a face at (%.1f, %.1f, %.1f), %.1f m" % [tp.x, tp.y, tp.z, h - p.y])
			got.append([out, worst, D])
		print("      %d m cells: slowest chunk %d ms (%d ms before), %d triangles in %d chunks (%d before)" % [int(cell), ms[1], ms[0], tris[1], keys.size(), tris[0]])
		ok("the %d m level's ground stands through no wall's face" % int(cell), int(got[1][0]) * (500 if lv == 0 else 50) <= pts.size(), "%d of %d points, worst %.1f m" % [got[1][0], pts.size(), got[1][1]])
		ok("  negative: without the fine ground it does", int(got[0][0]) * 20 > pts.size(), "%d of %d, worst %.1f m" % [got[0][0], pts.size(), got[0][1]])
		ok("  its arrays are whole", bad_i == 0, "%d bad" % bad_i)
		# cracks: the two sides of every cell edge
		var D1: Dictionary = got[1][2]
		var seen := 0
		var gaps := 0
		var gw := 0.0
		var neg := 0
		var e := 0.0005
		for k: Vector2i in keys:
			for cj in 64:
				for ci in 64:
					for f: float in [0.13, 0.37, 0.62, 0.88]:
						for side in 2:
							var x := (ci + (0.0 if side == 0 else f)) * cell
							var z := (cj + (f if side == 0 else 0.0)) * cell
							var o := Vector2(e, 0.0) if side == 0 else Vector2(0.0, e)
							var k2 := k
							var x2 := x - o.x
							var z2 := z - o.y
							if x2 < 0.0:
								k2.x -= 1
								x2 += cm
							if z2 < 0.0:
								k2.y -= 1
								z2 += cm
							if not D1.has(k2):
								continue
							# (an edge between two whole cells is the coarse ground's own: the dam's cliff stands 60 m to the metre)
							if ((D1[k] as Dictionary)[Vector2i(ci, cj)] as Array).size() <= 2 and ((D1[k2] as Dictionary)[Vector2i(floori(x2 / cell), floori(z2 / cell))] as Array).size() <= 2:
								continue
							var h1 := surf(D1[k], cell, x + o.x, z + o.y)
							var h2 := surf(D1[k2], cell, x2, z2)
							seen += 1
							var g := absf(h1 - h2)
							if is_nan(g) or g > 0.06:
								gaps += 1
								gw = maxf(gw, g)
							if ((D1[k] as Dictionary)[Vector2i(ci, cj)] as Array).size() > 2 and absf(h1 + 0.2 - h2) > 0.06:
								neg += 1
		ok("  no crack along the cells' edges", seen > 10000 and gaps == 0, "%d of %d, worst %.2f m" % [gaps, seen, gw])
		ok("  negative: a split cell 0.2 m up would show", neg > 1000, "%d" % neg)
	# a chunk past it
	var bx: Rect2 = R["box"]
	var far := Vector2i(floori((bx.end.x + 600.0) / 256.0), floori(bx.position.y / 256.0))
	var a1: Array = region.call("_chunk_arrays", 0, far.x, far.y)
	region.set("fine_grounds", [])
	var a0: Array = region.call("_chunk_arrays", 0, far.x, far.y)
	region.set("fine_grounds", fines)
	ok("a chunk out of its reach is unchanged", var_to_bytes(a1) == var_to_bytes(a0))
