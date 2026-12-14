extends RefCounted
## Krator Hykkousoi 3D Smooth-Boolean SDF & Elastic Surface-Nets Mesher (Godot 4.7.2)
## Evaluates analytic smooth unions (smin) and smooth pore/arch subtractions (smax) between Ancient host concrete
## structures and grown Hykkousoi calcareous pods, lipped sponge apertures, trabecular Voronoi exoskeletons, and
## bone-rib tendrils, extracting watertight clockwise-wound ArrayMeshes with 4x4x4 brick culling, Laplacian + SDF
## Newton surface projection, analytic host-to-coral fusion weights (UV.x), and 3D SDF cavity AO (UV.y).

enum PrimKind {
	SPHERE = 0,
	BOX = 1,
	ROUND_BOX = 2,
	CAPSULE = 3,
	ELLIPSOID = 4,
	TORUS_Z = 5,     # Torus centered at pos, oriented along normal dir (for raised calcareous aperture lips)
	CYLINDER_Y = 6,
}

enum PrimOp {
	UNION_HOST = 0,     # Ancient concrete substrate (coral_blend -> 0.0)
	UNION_CORAL = 1,    # Grown calcareous coral/shell smooth-unioned (coral_blend -> 1.0)
	SUBTRACT_SMOOTH = 2 # Smoothly hollowed chamber, arch, or porous window opening
}

var prims: Array = []
var noise_amp := 0.06
var noise_freq := 0.55
var noise_seed := 17.0


func clear() -> void:
	prims.clear()


func add_host_box(center: Vector3, half_ext: Vector3, round_r := 0.12, smooth_k := 0.25) -> void:
	var bound_r := half_ext.length() + round_r
	prims.append({
		"kind": PrimKind.ROUND_BOX, "op": PrimOp.UNION_HOST,
		"p": center, "he": half_ext, "r": round_r, "k": smooth_k,
		"bound_c": center, "bound_r": bound_r, "tint": Color(1, 1, 1, 1)
	})


func add_host_cylinder(center: Vector3, radius: float, half_h: float, smooth_k := 0.25) -> void:
	var bound_r := sqrt(radius * radius + half_h * half_h) + 0.15
	prims.append({
		"kind": PrimKind.CYLINDER_Y, "op": PrimOp.UNION_HOST,
		"p": center, "r": radius, "hh": half_h, "k": smooth_k,
		"bound_c": center, "bound_r": bound_r, "tint": Color(1, 1, 1, 1)
	})


func add_coral_ellipsoid(center: Vector3, radii: Vector3, smooth_k := 0.85, tint := Color(1, 1, 1, 1)) -> void:
	var max_r := maxf(radii.x, maxf(radii.y, radii.z))
	prims.append({
		"kind": PrimKind.ELLIPSOID, "op": PrimOp.UNION_CORAL,
		"p": center, "rad": radii, "k": smooth_k,
		"bound_c": center, "bound_r": max_r, "tint": tint
	})


func add_coral_sphere(center: Vector3, radius: float, smooth_k := 0.75, tint := Color(1, 1, 1, 1)) -> void:
	prims.append({
		"kind": PrimKind.SPHERE, "op": PrimOp.UNION_CORAL,
		"p": center, "r": radius, "k": smooth_k,
		"bound_c": center, "bound_r": radius, "tint": tint
	})


func add_coral_capsule(a: Vector3, b: Vector3, radius: float, smooth_k := 0.65, tint := Color(1, 1, 1, 1)) -> void:
	var mid := (a + b) * 0.5
	var bound_r := a.distance_to(b) * 0.5 + radius
	prims.append({
		"kind": PrimKind.CAPSULE, "op": PrimOp.UNION_CORAL,
		"a": a, "b": b, "r": radius, "k": smooth_k,
		"bound_c": mid, "bound_r": bound_r, "tint": tint
	})


## Raised calcareous torus lip oriented to face `normal` around an aperture
func add_coral_lip(center: Vector3, normal: Vector3, major_r: float, minor_r: float, ky := 1.0, smooth_k := 0.34, tint := Color(1.0, 0.94, 0.88, 1.0)) -> void:
	var n := normal.normalized()
	if n.length_squared() < 0.1:
		n = Vector3(0, 0, 1)
	var up := Vector3.UP if absf(n.y) < 0.92 else Vector3.RIGHT
	var bx := up.cross(n).normalized()
	var by := n.cross(bx).normalized()
	var basis := Basis(bx, by, n)
	prims.append({
		"kind": PrimKind.TORUS_Z, "op": PrimOp.UNION_CORAL,
		"p": center, "inv_b": basis.transposed(), "R": major_r, "r": minor_r, "ky": ky, "k": smooth_k,
		"bound_c": center, "bound_r": major_r * maxf(1.0, ky) + minor_r + 0.2, "tint": tint
	})


func subtract_ellipsoid(center: Vector3, radii: Vector3, smooth_k := 0.22) -> void:
	var max_r := maxf(radii.x, maxf(radii.y, radii.z))
	prims.append({
		"kind": PrimKind.ELLIPSOID, "op": PrimOp.SUBTRACT_SMOOTH,
		"p": center, "rad": radii, "k": smooth_k,
		"bound_c": center, "bound_r": max_r, "tint": Color.WHITE
	})


func subtract_capsule(a: Vector3, b: Vector3, radius: float, smooth_k := 0.22) -> void:
	var mid := (a + b) * 0.5
	var bound_r := a.distance_to(b) * 0.5 + radius
	prims.append({
		"kind": PrimKind.CAPSULE, "op": PrimOp.SUBTRACT_SMOOTH,
		"a": a, "b": b, "r": radius, "k": smooth_k,
		"bound_c": mid, "bound_r": bound_r, "tint": Color.WHITE
	})


func subtract_box(center: Vector3, half_ext: Vector3, round_r := 0.10, smooth_k := 0.18) -> void:
	prims.append({
		"kind": PrimKind.ROUND_BOX, "op": PrimOp.SUBTRACT_SMOOTH,
		"p": center, "he": half_ext, "r": round_r, "k": smooth_k,
		"bound_c": center, "bound_r": half_ext.length() + round_r, "tint": Color.WHITE
	})


## Complete porous hollow pod helper: outer coral ellipsoid + inner chamber hollow + lipped circular/oval apertures
func add_porous_pod(center: Vector3, radii: Vector3, wall_t: float, openings: Array, smooth_k := 0.95, tint := Color(1, 1, 1, 1)) -> void:
	add_coral_ellipsoid(center, radii, smooth_k, tint)
	var inner_r := Vector3(maxf(0.6, radii.x - wall_t), maxf(0.6, radii.y - wall_t), maxf(0.6, radii.z - wall_t))
	subtract_ellipsoid(center, inner_r, 0.24)
	for op: Dictionary in openings:
		var dir: Vector3 = (op.get("dir", Vector3(0, 0, 1)) as Vector3).normalized()
		var surf_p := center + Vector3(dir.x * radii.x, dir.y * radii.y, dir.z * radii.z)
		var nrm := Vector3(dir.x / maxf(radii.x, 0.1), dir.y / maxf(radii.y, 0.1), dir.z / maxf(radii.z, 0.1)).normalized()
		var orad := float(op.get("r", 0.95))
		var oky := float(op.get("ky", 1.0))
		var cut_a := surf_p - nrm * (wall_t + 0.75)
		var cut_b := surf_p + nrm * 0.85
		if absf(oky - 1.0) < 0.08:
			subtract_capsule(cut_a, cut_b, orad, 0.20)
		else:
			subtract_ellipsoid(surf_p - nrm * (wall_t * 0.35), Vector3(orad, orad * oky, orad + wall_t + 0.55), 0.20)
		if bool(op.get("lip", true)):
			var lip_t := float(op.get("lip_r", clampf(orad * 0.22, 0.14, 0.34)))
			add_coral_lip(surf_p + nrm * (lip_t * 0.22), nrm, orad + lip_t * 0.42, lip_t, oky, 0.32, op.get("lip_tint", tint))


static func _smin(a: float, b: float, k: float) -> float:
	if k <= 0.0001:
		return minf(a, b)
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
	return lerpf(b, a, h) - k * h * (1.0 - h)


static func _smax(a: float, b: float, k: float) -> float:
	return -_smin(-a, -b, k)


static func _hash3(p: Vector3) -> float:
	var q := Vector3(fposmod(p.x * 0.1031, 1.0), fposmod(p.y * 0.1030, 1.0), fposmod(p.z * 0.0973, 1.0))
	var d := q.dot(Vector3(q.y, q.z, q.x) + Vector3(33.33, 33.33, 33.33))
	q += Vector3(d, d, d)
	return fposmod((q.x + q.y) * q.z, 1.0)


static func _noise3(p: Vector3) -> float:
	var i := p.floor()
	var f := p - i
	var u := f * f * (Vector3(3.0, 3.0, 3.0) - 2.0 * f)
	var n000 := _hash3(i)
	var n100 := _hash3(i + Vector3(1, 0, 0))
	var n010 := _hash3(i + Vector3(0, 1, 0))
	var n110 := _hash3(i + Vector3(1, 1, 0))
	var n001 := _hash3(i + Vector3(0, 0, 1))
	var n101 := _hash3(i + Vector3(1, 0, 1))
	var n011 := _hash3(i + Vector3(0, 1, 1))
	var n111 := _hash3(i + Vector3(1, 1, 1))
	var nx00 := lerpf(n000, n100, u.x)
	var nx10 := lerpf(n010, n110, u.x)
	var nx01 := lerpf(n001, n101, u.x)
	var nx11 := lerpf(n011, n111, u.x)
	return lerpf(lerpf(nx00, nx10, u.y), lerpf(nx01, nx11, u.y), u.z)


static func _eval_prim(pr: Dictionary, p: Vector3) -> float:
	var kind := int(pr["kind"])
	if kind == PrimKind.SPHERE:
		return p.distance_to(pr["p"]) - float(pr["r"])
	elif kind == PrimKind.ROUND_BOX:
		var q: Vector3 = (p - (pr["p"] as Vector3)).abs() - (pr["he"] as Vector3)
		var out_v := Vector3(maxf(q.x, 0.0), maxf(q.y, 0.0), maxf(q.z, 0.0)).length()
		return out_v + minf(maxf(q.x, maxf(q.y, q.z)), 0.0) - float(pr["r"])
	elif kind == PrimKind.CYLINDER_Y:
		var rel: Vector3 = p - (pr["p"] as Vector3)
		var d2 := Vector2(Vector2(rel.x, rel.z).length() - float(pr["r"]), absf(rel.y) - float(pr["hh"]))
		return minf(maxf(d2.x, d2.y), 0.0) + Vector2(maxf(d2.x, 0.0), maxf(d2.y, 0.0)).length()
	elif kind == PrimKind.CAPSULE:
		var a: Vector3 = pr["a"]
		var b: Vector3 = pr["b"]
		var pa := p - a
		var ba := b - a
		var h := clampf(pa.dot(ba) / maxf(ba.length_squared(), 1e-6), 0.0, 1.0)
		return (pa - ba * h).length() - float(pr["r"])
	elif kind == PrimKind.ELLIPSOID:
		var rad: Vector3 = pr["rad"]
		var q := (p - (pr["p"] as Vector3)) / rad
		var k0 := q.length()
		if k0 < 1e-5:
			return -minf(rad.x, minf(rad.y, rad.z))
		var k1 := (q / rad).length()
		return k0 * (k0 - 1.0) / maxf(k1, 1e-5)
	elif kind == PrimKind.TORUS_Z:
		var inv_b: Basis = pr["inv_b"]
		var lp: Vector3 = inv_b * (p - (pr["p"] as Vector3))
		var ky := float(pr["ky"])
		lp.y /= maxf(ky, 0.2)
		var q2 := Vector2(Vector2(lp.x, lp.y).length() - float(pr["R"]), lp.z)
		return q2.length() - float(pr["r"])
	return 999.0


func eval_subset(p: Vector3, subset: Array) -> float:
	var d_host := 999.0
	var d_coral := 999.0
	var has_coral := false
	for pr: Dictionary in subset:
		var op := int(pr["op"])
		if op == PrimOp.UNION_HOST:
			d_host = _smin(d_host, _eval_prim(pr, p), float(pr["k"]))
		elif op == PrimOp.UNION_CORAL:
			has_coral = true
			d_coral = _smin(d_coral, _eval_prim(pr, p), float(pr["k"]))
	if has_coral and noise_amp > 0.0005:
		var n := (_noise3(p * noise_freq + Vector3(noise_seed, noise_seed * 0.7, noise_seed * 1.3)) - 0.5) * 2.0
		d_coral += n * noise_amp
	var d := _smin(d_host, d_coral, 0.85)
	for pr: Dictionary in subset:
		if int(pr["op"]) == PrimOp.SUBTRACT_SMOOTH:
			d = _smax(d, -_eval_prim(pr, p), float(pr["k"]))
	return d


func eval_full(p: Vector3) -> float:
	return eval_subset(p, prims)


## Returns [d_total, coral_blend (0=host..1=coral), cavity_ao, tint_color]
func eval_material_info(p: Vector3, nrm: Vector3, subset: Array) -> Array:
	var d_host := 999.0
	var d_coral := 999.0
	var tint_acc := Vector3.ZERO
	var w_acc := 0.0
	for pr: Dictionary in subset:
		var op := int(pr["op"])
		if op == PrimOp.UNION_HOST:
			d_host = _smin(d_host, _eval_prim(pr, p), float(pr["k"]))
		elif op == PrimOp.UNION_CORAL:
			var dp := _eval_prim(pr, p)
			d_coral = _smin(d_coral, dp, float(pr["k"]))
			var w := 1.0 / maxf(0.08, dp * dp + 0.12)
			var tc: Color = pr["tint"]
			tint_acc += Vector3(tc.r, tc.g, tc.b) * w
			w_acc += w
	var blend := 1.0
	if d_host < 900.0:
		if d_coral >= 900.0:
			blend = 0.0
		else:
			blend = clampf(0.5 + 0.5 * (d_host - d_coral) / 0.95, 0.0, 1.0)
	var col := Color(1, 1, 1, 1)
	if w_acc > 1e-5:
		var tv := tint_acc / w_acc
		tv = Vector3.ONE.lerp(tv, blend)
		col = Color(tv.x, tv.y, tv.z, 1.0)

	# 3-tap SDF ambient occlusion along normal
	var d1 := clampf(eval_subset(p + nrm * 0.35, subset) / 0.35, 0.0, 1.0)
	var d2 := clampf(eval_subset(p + nrm * 0.95, subset) / 0.95, 0.0, 1.0)
	var d3 := clampf(eval_subset(p + nrm * 1.85, subset) / 1.85, 0.0, 1.0)
	var ao := clampf(0.22 + 0.78 * (0.45 * d1 + 0.35 * d2 + 0.20 * d3), 0.20, 1.0)
	return [minf(d_host, d_coral), blend, ao, col]


func grad_subset(p: Vector3, subset: Array, e := 0.04) -> Vector3:
	var k0 := Vector3(1, -1, -1)
	var k1 := Vector3(-1, -1, 1)
	var k2 := Vector3(-1, 1, -1)
	var k3 := Vector3(1, 1, 1)
	var g := k0 * eval_subset(p + k0 * e, subset) + k1 * eval_subset(p + k1 * e, subset) + k2 * eval_subset(p + k2 * e, subset) + k3 * eval_subset(p + k3 * e, subset)
	if g.length_squared() < 1e-12:
		return Vector3.UP
	return g.normalized()


## Extract watertight clockwise-wound ArrayMesh inside `bounds` at `step_m` voxel resolution
func build_mesh(bounds: AABB, step_m := 0.38, mat: Material = null) -> Dictionary:
	var nx := maxi(4, ceili(bounds.size.x / step_m))
	var ny := maxi(4, ceili(bounds.size.y / step_m))
	var nz := maxi(4, ceili(bounds.size.z / step_m))
	var sx := nx + 1
	var sy := ny + 1
	var sz := nz + 1
	var origin := bounds.position
	var total_pts := sx * sy * sz

	var phi := PackedFloat32Array()
	phi.resize(total_pts)
	phi.fill(10.0)

	# 4x4x4 coarse brick culling skips empty air & deep interior in O(1) and caches local primitive subsets
	var B := 4
	var bnx := (sx + B - 1) / B
	var bny := (sy + B - 1) / B
	var bnz := (sz + B - 1) / B
	var brick_r := Vector3(B, B, B).length() * step_m * 0.5 + noise_amp + 2.15
	var brick_subs: Array = []
	brick_subs.resize(bnx * bny * bnz)

	for bz in range(bnz):
		var z0 := bz * B
		var z1 := mini(sz, z0 + B)
		for by in range(bny):
			var y0 := by * B
			var y1 := mini(sy, y0 + B)
			for bx in range(bnx):
				var x0 := bx * B
				var x1 := mini(sx, x0 + B)
				var bc := origin + Vector3((x0 + x1 - 1) * 0.5, (y0 + y1 - 1) * 0.5, (z0 + z1 - 1) * 0.5) * step_m
				var sub: Array = []
				var min_union := 999.0
				for pr: Dictionary in prims:
					var dist_c := bc.distance_to(pr["bound_c"]) - float(pr["bound_r"])
					if dist_c <= brick_r + float(pr["k"]):
						sub.append(pr)
					if int(pr["op"]) != PrimOp.SUBTRACT_SMOOTH:
						min_union = minf(min_union, dist_c)
				brick_subs[(bz * bny + by) * bnx + bx] = sub
				if min_union > brick_r:
					continue
				for iz in range(z0, z1):
					var pz := origin.z + float(iz) * step_m
					var z_off := iz * sy * sx
					for iy in range(y0, y1):
						var py := origin.y + float(iy) * step_m
						var yz_off := z_off + iy * sx
						for ix in range(x0, x1):
							var p := Vector3(origin.x + float(ix) * step_m, py, pz)
							phi[yz_off + ix] = eval_subset(p, sub)

	# Pass 1: Dual vertices in every sign-changing cell (zero allocations on empty/interior cells!)
	var cell_total := nx * ny * nz
	var cell_vid := PackedInt32Array()
	cell_vid.resize(cell_total)
	cell_vid.fill(-1)

	var dual_verts := PackedVector3Array()
	var vert_subs: Array = []
	var edges := [
		[0, 1], [2, 3], [4, 5], [6, 7],
		[0, 2], [1, 3], [4, 6], [5, 7],
		[0, 4], [1, 5], [2, 6], [3, 7]
	]
	var c_vals := PackedFloat32Array()
	c_vals.resize(8)
	var c_pts := PackedVector3Array()
	c_pts.resize(8)
	var far_skip := step_m * 2.2

	for iz in range(nz):
		var z0_off := iz * sy * sx
		var z1_off := (iz + 1) * sy * sx
		var bz := iz / B
		for iy in range(ny):
			var y00 := z0_off + iy * sx
			var y01 := z0_off + (iy + 1) * sx
			var y10 := z1_off + iy * sx
			var y11 := z1_off + (iy + 1) * sx
			var by := iy / B
			for ix in range(nx):
				var v000 := phi[y00 + ix]
				if v000 > far_skip or v000 < -far_skip:
					var v111 := phi[y11 + ix + 1]
					if (v000 > far_skip and v111 > far_skip) or (v000 < -far_skip and v111 < -far_skip):
						continue
				c_vals[0] = v000
				c_vals[1] = phi[y00 + ix + 1]
				c_vals[2] = phi[y01 + ix]
				c_vals[3] = phi[y01 + ix + 1]
				c_vals[4] = phi[y10 + ix]
				c_vals[5] = phi[y10 + ix + 1]
				c_vals[6] = phi[y11 + ix]
				c_vals[7] = phi[y11 + ix + 1]
				var s0 := c_vals[0] <= 0.0
				if (c_vals[1] <= 0.0) == s0 and (c_vals[2] <= 0.0) == s0 and (c_vals[3] <= 0.0) == s0 \
						and (c_vals[4] <= 0.0) == s0 and (c_vals[5] <= 0.0) == s0 and (c_vals[6] <= 0.0) == s0 and (c_vals[7] <= 0.0) == s0:
					continue
				var k := 0
				for dz in range(2):
					for dy in range(2):
						for dx in range(2):
							c_pts[k] = origin + Vector3(ix + dx, iy + dy, iz + dz) * step_m
							k += 1
				var acc := Vector3.ZERO
				var cnt := 0
				for e: Array in edges:
					var i0: int = e[0]
					var i1: int = e[1]
					var v0 := c_vals[i0]
					var v1 := c_vals[i1]
					if (v0 <= 0.0) != (v1 <= 0.0):
						var t := clampf(-v0 / (v1 - v0), 0.0, 1.0)
						acc += c_pts[i0].lerp(c_pts[i1], t)
						cnt += 1
				if cnt > 0:
					cell_vid[(iz * ny + iy) * nx + ix] = dual_verts.size()
					dual_verts.append(acc / float(cnt))
					var bsub: Variant = brick_subs[(bz * bny + by) * bnx + (ix / B)]
					vert_subs.append(bsub if bsub is Array and not (bsub as Array).is_empty() else prims)

	if dual_verts.is_empty():
		return {"mesh": ArrayMesh.new(), "tris": 0, "inverted": 0}

	# Pass 2: Build cell adjacency quads along sign-changing interior grid edges
	var quads: Array = []
	# X-edges: (ix, iy, iz) -> (ix+1, iy, iz), requires iy in 1..ny-1, iz in 1..nz-1
	for iz in range(1, nz):
		for iy in range(1, ny):
			for ix in range(nx):
				var v0 := phi[iz * sy * sx + iy * sx + ix]
				var v1 := phi[iz * sy * sx + iy * sx + (ix + 1)]
				if (v0 <= 0.0) != (v1 <= 0.0):
					var c0 := cell_vid[((iz - 1) * ny + (iy - 1)) * nx + ix]
					var c1 := cell_vid[((iz - 1) * ny + iy) * nx + ix]
					var c2 := cell_vid[(iz * ny + iy) * nx + ix]
					var c3 := cell_vid[(iz * ny + (iy - 1)) * nx + ix]
					if c0 >= 0 and c1 >= 0 and c2 >= 0 and c3 >= 0:
						quads.append([c0, c1, c2, c3])

	# Y-edges: (ix, iy, iz) -> (ix, iy+1, iz), requires ix in 1..nx-1, iz in 1..nz-1
	for iz in range(1, nz):
		for iy in range(ny):
			for ix in range(1, nx):
				var v0 := phi[iz * sy * sx + iy * sx + ix]
				var v1 := phi[iz * sy * sx + (iy + 1) * sx + ix]
				if (v0 <= 0.0) != (v1 <= 0.0):
					var c0 := cell_vid[((iz - 1) * ny + iy) * nx + (ix - 1)]
					var c1 := cell_vid[(iz * ny + iy) * nx + (ix - 1)]
					var c2 := cell_vid[(iz * ny + iy) * nx + ix]
					var c3 := cell_vid[((iz - 1) * ny + iy) * nx + ix]
					if c0 >= 0 and c1 >= 0 and c2 >= 0 and c3 >= 0:
						quads.append([c0, c1, c2, c3])

	# Z-edges: (ix, iy, iz) -> (ix, iy, iz+1), requires ix in 1..nx-1, iy in 1..ny-1
	for iz in range(nz):
		for iy in range(1, ny):
			for ix in range(1, nx):
				var v0 := phi[iz * sy * sx + iy * sx + ix]
				var v1 := phi[(iz + 1) * sy * sx + iy * sx + ix]
				if (v0 <= 0.0) != (v1 <= 0.0):
					var c0 := cell_vid[(iz * ny + (iy - 1)) * nx + (ix - 1)]
					var c1 := cell_vid[(iz * ny + iy) * nx + (ix - 1)]
					var c2 := cell_vid[(iz * ny + iy) * nx + ix]
					var c3 := cell_vid[(iz * ny + (iy - 1)) * nx + ix]
					if c0 >= 0 and c1 >= 0 and c2 >= 0 and c3 >= 0:
						quads.append([c0, c1, c2, c3])

	# Pass 3: 1 gentle Laplacian relaxation + 2 analytic SDF Newton projections using local brick primitive subsets
	var nv := dual_verts.size()
	var nbr_sum := PackedVector3Array()
	var nbr_cnt := PackedInt32Array()
	nbr_sum.resize(nv)
	nbr_cnt.resize(nv)
	nbr_cnt.fill(0)
	for q: Array in quads:
		for k in range(4):
			var a: int = q[k]
			var b: int = q[(k + 1) & 3]
			nbr_sum[a] += dual_verts[b]
			nbr_cnt[a] += 1
			nbr_sum[b] += dual_verts[a]
			nbr_cnt[b] += 1

	var max_disp := step_m * 0.55
	for i in range(nv):
		var p := dual_verts[i]
		var vsub: Array = vert_subs[i]
		if nbr_cnt[i] > 0:
			p = p.lerp(nbr_sum[i] / float(nbr_cnt[i]), 0.42)
		for _it in range(2):
			var d := eval_subset(p, vsub)
			var g := grad_subset(p, vsub, step_m * 0.14)
			p -= g * clampf(d, -max_disp, max_disp)
		dual_verts[i] = p

	# Compute analytic normals, host-to-coral fusion UV.x, 3D cavity AO UV.y, and tint COLOR per vertex
	var v_nrms := PackedVector3Array()
	var v_uvs := PackedVector2Array()
	var v_cols := PackedColorArray()
	v_nrms.resize(nv)
	v_uvs.resize(nv)
	v_cols.resize(nv)
	for i in range(nv):
		var p := dual_verts[i]
		var vsub: Array = vert_subs[i]
		var n := grad_subset(p, vsub, step_m * 0.12)
		v_nrms[i] = n
		var info := eval_material_info(p, n, vsub)
		v_uvs[i] = Vector2(float(info[1]), float(info[2]))
		v_cols[i] = info[3] as Color

	# Emit indexed ArrayMesh enforcing strict Godot 4 Vulkan clockwise outward winding: ((B - A) x (C - A)) . N < 0
	var indices := PackedInt32Array()
	var tri_count := 0
	var fixed_flips := 0
	for q: Array in quads:
		var i0: int = q[0]
		var i1: int = q[1]
		var i2: int = q[2]
		var i3: int = q[3]
		for t_idx: Array in [[i0, i1, i2], [i0, i2, i3]]:
			var a: int = t_idx[0]
			var b: int = t_idx[1]
			var c: int = t_idx[2]
			var pa := dual_verts[a]
			var pb := dual_verts[b]
			var pc := dual_verts[c]
			var cr := (pb - pa).cross(pc - pa)
			if cr.length_squared() < 1e-12:
				continue
			var n_avg := (v_nrms[a] + v_nrms[b] + v_nrms[c]).normalized()
			if cr.dot(n_avg) > 0.0:
				indices.append(a)
				indices.append(c)
				indices.append(b)
				fixed_flips += 1
			else:
				indices.append(a)
				indices.append(b)
				indices.append(c)
			tri_count += 1

	var mesh := ArrayMesh.new()
	if indices.size() >= 3:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = dual_verts
		arrays[Mesh.ARRAY_NORMAL] = v_nrms
		arrays[Mesh.ARRAY_TEX_UV] = v_uvs
		arrays[Mesh.ARRAY_COLOR] = v_cols
		arrays[Mesh.ARRAY_INDEX] = indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mat != null:
			mesh.surface_set_material(0, mat)

	return {"mesh": mesh, "tris": tri_count, "fixed_flips": fixed_flips, "verts": nv}
