extends RefCounted
## A TOWN'S FINE GROUND IN THE REGION'S CHUNKS (the owner, 2026-12-23: Theodiga's hillside "poking through the terrace walls").
## A region's nearest chunks are 4 m and 8 m cells (krator/eh_region_ground.gd): a cell spanning a retaining wall's foot and its
## top is a slope standing out over the street through the wall's face. A town that knows its ground at 1 m hands the region a
## record of it (set_fine_grounds), and each chunk of the first two levels splits the cells there STEP ways (1 m and 2 m), so the
## ground it draws is stepped where the wall is. Only a cell whose own two triangles miss the fine ground by over MISS is split.
##
## No crack and no second surface: a split cell replaces the coarse one; along an edge shared with a cell left whole its vertices
## lie on that edge. The cells one past the chunk's border are judged too (the chunk's heights carry them), so two chunks of a
## level agree on the edge between them; between levels the split cells hang their own skirt.
##
## The grid is the ground wherever it is not NAN, whatever the region cut there since (the town's ways, laid into the region on
## 4 m cells, stand metres off it at a wall): give NAN where the town's own ground body does not carry the walker.
##
## A record: {key, box: Rect2 (the region's frame), inv: Transform3D (the region's frame to the grid's), grid: PackedFloat32Array
## (n x n, z rows of x, NAN where the town's ground is not the region's), n, cell, x0, z0, dy: the grid's zero in the region's
## frame}. Read on the chunk workers: nothing in it changes once set.
const STEP := 4
const MISS := 0.12


## the grid's height at (x, z) of the region's frame; NAN off it
static func height(r: Dictionary, x: float, z: float) -> float:
	var q: Vector3 = (r["inv"] as Transform3D) * Vector3(x, 0.0, z)
	var n: int = r["n"]
	var fx: float = (q.x - float(r["x0"])) / float(r["cell"])
	var fz: float = (q.z - float(r["z0"])) / float(r["cell"])
	var i := floori(fx)
	var j := floori(fz)
	if i < 0 or j < 0 or i >= n - 1 or j >= n - 1:
		return NAN
	var g: PackedFloat32Array = r["grid"]
	var k := j * n + i
	return lerpf(lerpf(g[k], g[k + 1], fx - i), lerpf(g[k + n], g[k + n + 1], fx - i), fz - j) + float(r["dy"])


## the smaller of a height's two one-sided steps: the ground at a wall's foot and top keeps its own light
static func _least(a: float, b: float) -> float:
	if is_nan(a):
		return 0.0 if is_nan(b) else b
	return a if is_nan(b) or absf(a) <= absf(b) else b


## a chunk's arrays with its cells split over `recs`. arr: _chunk_arrays' (cn cells a side of `cell` m from (x0, z0), its index
## the cells' quads in order, then the skirt's); F: its heights as drawn on the grid one cell wider each way; drop: the node's
## height, drop_p its parent's; to_parent: the parent level draws the fine ground too (the geomorph then moves a split vertex by
## the drops alone). Returns the cells split
static func refine(arr: Array, recs: Array, F: PackedFloat32Array, cn: int, cell: float, x0: float, z0: float, drop: float, drop_p: float, to_parent: bool, skirt: float) -> int:
	var cm := cn * cell
	var use: Array = []
	for r_v: Variant in recs:
		if ((r_v as Dictionary)["box"] as Rect2).intersects(Rect2(x0 - cell, z0 - cell, cm + 2.0 * cell, cm + 2.0 * cell)):
			use.append(r_v)
	if use.is_empty():
		return 0
	var nc := cn + 2                    # the cells judged: one past the border each way
	var nb := cn + 3                    # F's side
	var nl := nc * STEP + 1             # the fine lattice's side
	var sub := cell / STEP
	var Q := PackedFloat32Array()       # the fine ground on the lattice (NAN: none)
	Q.resize(nl * nl)
	Q.fill(NAN)
	var any := false
	for r_v: Variant in use:
		var r: Dictionary = r_v
		var n: int = r["n"]
		var g: PackedFloat32Array = r["grid"]
		var k1 := 1.0 / float(r["cell"])
		var inv: Transform3D = r["inv"]
		var o := inv * Vector3(x0 - cell, 0.0, z0 - cell)
		var fx0 := (o.x - float(r["x0"])) * k1
		var fz0 := (o.z - float(r["z0"])) * k1
		var ux := inv.basis.x.x * sub * k1
		var uz := inv.basis.x.z * sub * k1
		var vx := inv.basis.z.x * sub * k1
		var vz := inv.basis.z.z * sub * k1
		var dy: float = r["dy"]
		for b in range(nl):
			var ro := b * nl
			for a in range(nl):
				var fx := fx0 + ux * a + vx * b
				var fz := fz0 + uz * a + vz * b
				var i := floori(fx)
				var j := floori(fz)
				if i < 0 or j < 0 or i >= n - 1 or j >= n - 1:
					continue
				var k := j * n + i
				var tx := fx - i
				var ha := g[k] + (g[k + 1] - g[k]) * tx
				var h := ha + (g[k + n] + (g[k + n + 1] - g[k + n]) * tx - ha) * (fz - j) + dy
				if not is_nan(h):
					Q[ro + a] = h
					any = true
	if not any:
		return 0
	# which cells are split
	var S := PackedByteArray()
	S.resize(nc * nc)
	var n_split := 0
	for cj in range(nc):
		for ci in range(nc):
			var fk := cj * nb + ci
			var h0 := F[fk] - drop
			var h1 := F[fk + 1] - drop
			var h2 := F[fk + nb] - drop
			var h3 := F[fk + nb + 1] - drop
			var q0 := (cj * nl + ci) * STEP
			if is_nan(Q[q0]) or is_nan(Q[q0 + STEP]) or is_nan(Q[q0 + STEP * nl]) or is_nan(Q[q0 + STEP * nl + STEP]):
				continue
			var bc := absf(h1 - h2) > absf(h0 - h3)     # the coarse quad's diagonal, as _chunk_arrays splits it
			var worst := 0.0
			var whole := true
			for b in range(STEP + 1):
				var v := float(b) / STEP
				for a in range(STEP + 1):
					var h := Q[q0 + b * nl + a]
					if is_nan(h):
						whole = false
						break
					var u := float(a) / STEP
					var c: float
					if bc:
						c = h0 + (h1 - h0) * u + (h3 - h1) * v if u >= v else h0 + (h3 - h2) * u + (h2 - h0) * v
					else:
						c = h0 + (h1 - h0) * u + (h2 - h0) * v if u + v <= 1.0 else h3 + (h2 - h3) * (1.0 - u) + (h1 - h3) * (1.0 - v)
					worst = maxf(worst, absf(h - c))
				if not whole:
					break
			if whole and worst > MISS:
				S[cj * nc + ci] = 1
				if ci > 0 and cj > 0 and ci <= cn and cj <= cn:
					n_split += 1
	if n_split == 0:
		return 0
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var UV: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var UV2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var LC: PackedByteArray = arr[Mesh.ARRAY_CUSTOM0]
	var BD: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1]
	var has_t: bool = arr[Mesh.ARRAY_CUSTOM2] != null
	var has_m: bool = arr[Mesh.ARRAY_CUSTOM3] != null
	var TR: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM2] if has_t else PackedFloat32Array()
	var MO: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM3] if has_m else PackedFloat32Array()
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for a_i: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_INDEX]:
		arr[a_i] = null                 # (this function the arrays' one holder: no copy on the first write)
	var nx := cn + 1
	var J := PackedInt32Array()         # the index anew: the whole cells, the split ones, the skirts
	var cut_e := PackedByteArray()      # the coarse skirt's edges a split cell takes over
	cut_e.resize(cn * 4)
	var nq := cn * cn * 6
	var ns := STEP + 1
	for jj in range(cn):
		for ii in range(cn):
			var sk := (jj + 1) * nc + ii + 1
			if S[sk] == 0:
				J.append_array(I.slice((jj * cn + ii) * 6, (jj * cn + ii) * 6 + 6))
				continue
			var kv := PackedInt32Array([jj * nx + ii, jj * nx + ii + 1, (jj + 1) * nx + ii, (jj + 1) * nx + ii + 1])
			var w := S[sk - 1] == 1
			var e := S[sk + 1] == 1
			var no := S[sk - nc] == 1
			var so := S[sk + nc] == 1
			var free := [w and no and S[sk - nc - 1] == 1, e and no and S[sk - nc + 1] == 1, w and so and S[sk + nc - 1] == 1, e and so and S[sk + nc + 1] == 1]
			var q0 := ((jj + 1) * nl + ii + 1) * STEP
			var qc := [q0, q0 + STEP, q0 + STEP * nl, q0 + STEP * nl + STEP]
			var hc := PackedFloat32Array()     # the corners' heights as this cell draws them
			var pc := PackedFloat32Array()     # the parent's surface there (the geomorph's target)
			for q in range(4):
				hc.append(Q[qc[q]] if free[q] else V[kv[q]].y)
				pc.append(V[kv[q]].y + (MO[kv[q] * 4] if has_m else 0.0))
			var base := V.size()
			for b in range(ns):
				var v := float(b) / STEP
				for a in range(ns):
					var u := float(a) / STEP
					var ql := q0 + b * nl + a
					var ea := a == 0 or a == STEP
					var eb := b == 0 or b == STEP
					var own := true         # on the fine ground; else on a whole neighbour's edge
					if ea and eb:
						own = free[(1 if a > 0 else 0) + (2 if b > 0 else 0)]
					elif ea:
						own = w if a == 0 else e
					elif eb:
						own = no if b == 0 else so
					var h: float = Q[ql] if own else lerpf(lerpf(hc[0], hc[1], u), lerpf(hc[2], hc[3], u), v)
					var nr: Vector3
					if own:
						var hl := Q[ql]
						nr = Vector3(-_least(Q[ql + 1] - hl, hl - Q[ql - 1]), sub, -_least(Q[ql + nl] - hl, hl - Q[ql - nl])).normalized()
					else:
						nr = N[kv[0]].lerp(N[kv[1]], u).lerp(N[kv[2]].lerp(N[kv[3]], u), v).normalized()
					V.append(Vector3((ii + u) * cell, h, (jj + v) * cell))
					N.append(nr)
					var col := C[kv[0]].lerp(C[kv[1]], u).lerp(C[kv[2]].lerp(C[kv[3]], u), v)
					col.g = clampf((nr.y - 0.95) / 0.045, 0.0, 1.0)       # (the sand's: _chunk_arrays)
					C.append(col)
					UV.append(UV[kv[0]].lerp(UV[kv[1]], u).lerp(UV[kv[2]].lerp(UV[kv[3]], u), v))
					UV2.append(UV2[kv[(1 if u > 0.5 else 0) + (2 if v > 0.5 else 0)]])
					for q in range(4):
						LC.append(int(lerpf(lerpf(LC[kv[0] * 4 + q], LC[kv[1] * 4 + q], u), lerpf(LC[kv[2] * 4 + q], LC[kv[3] * 4 + q], u), v)))
						BD.append(lerpf(lerpf(BD[kv[0] * 4 + q], BD[kv[1] * 4 + q], u), lerpf(BD[kv[2] * 4 + q], BD[kv[3] * 4 + q], u), v))
						if has_t:
							TR.append(lerpf(lerpf(TR[kv[0] * 4 + q], TR[kv[1] * 4 + q], u), lerpf(TR[kv[2] * 4 + q], TR[kv[3] * 4 + q], u), v))
					if has_m:
						var par := lerpf(lerpf(pc[0], pc[1], u), lerpf(pc[2], pc[3], u), v)
						MO.append_array([drop_p - drop if own and to_parent else par - h, cell, 0.0, 0.0])
			for b in range(STEP):
				for a in range(STEP):
					var a0 := base + b * ns + a
					var c0 := a0 + ns
					if absf(V[a0 + 1].y - V[c0].y) > absf(V[a0].y - V[c0 + 1].y):
						J.append_array([a0, a0 + 1, c0 + 1, a0, c0 + 1, c0])
					else:
						J.append_array([a0, a0 + 1, c0, a0 + 1, c0 + 1, c0])
			# on the chunk's border: the cell's own skirt for the coarse one's (edge order: _chunk_arrays')
			for s_v: Array in [[jj == 0, ii, 0, 1], [ii == cn - 1, cn + jj, STEP, ns], [jj == cn - 1, 2 * cn + cn - 1 - ii, STEP * ns, 1], [ii == 0, 3 * cn + cn - 1 - jj, 0, ns]]:
				if not bool(s_v[0]):
					continue
				cut_e[int(s_v[1])] = 1
				var sb := V.size()
				for q in range(ns):
					var src := base + int(s_v[2]) + q * int(s_v[3])
					V.append(V[src] - Vector3(0.0, skirt, 0.0))
					N.append(N[src])
					C.append(C[src])
					UV.append(UV[src])
					UV2.append(UV2[src])
					for t in range(4):
						LC.append(LC[src * 4 + t])
						BD.append(BD[src * 4 + t])
						if has_t:
							TR.append(TR[src * 4 + t])
						if has_m:
							MO.append(MO[src * 4 + t])
				for q in range(STEP):
					var t0 := base + int(s_v[2]) + q * int(s_v[3])
					var t1 := t0 + int(s_v[3])
					J.append_array([t0, sb + q, t1, t1, sb + q, sb + q + 1, t0, t1, sb + q, t1, sb + q + 1, sb + q])
	for ek in range(cn * 4):
		if cut_e[ek] == 0:
			J.append_array(I.slice(nq + ek * 12, nq + ek * 12 + 12))
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	arr[Mesh.ARRAY_CUSTOM0] = LC
	arr[Mesh.ARRAY_CUSTOM1] = BD
	if has_t:
		arr[Mesh.ARRAY_CUSTOM2] = TR
	if has_m:
		arr[Mesh.ARRAY_CUSTOM3] = MO
	arr[Mesh.ARRAY_INDEX] = J
	return n_split
