extends RefCounted
## COLORFUL, PSYCHEDELIC, ORIENTALIST FLORA FOR XANADU (godot/xanadu/xa_oriental_flora.gd).
## Synthesises the owner's orientalist & psychedelic botanical references (Allen Song's painted-silk parasol groves & pagoda
## bell-stalks, porcelain cobalt-and-amber filigree peacock-fan trees, braided jade flame-chrysanthemum candelabras, royal
## amethyst & saffron-horn plantains, rainbow peacock ferns, glowing jewel-bell mushroom/club drifts, and turquoise-cinnabar
## fluted organ chalices) with Xanadu's petrified-agate wood & two-tone iridescent flower language (biomes/xanadu/NOTES.md).
##
## Built in two phases so worker-thread loading stays fast and deadlock-free:
##   1. build_prototypes(protos, by_species) — runs on xa_flora's background worker, generating smooth 3D procedural meshes
##      with cooked LODs for both hero (|2) and lightweight mid/shadow (|1) tiers plus ug| floor clusters.
##   2. dress_materials(protos, repo, tex_cache, dream_on) — runs on the main thread in xa_flora._dress_lib(), binding shared
##      1K PBR bark/gill textures and 1K botanical cutouts from core/materials/library/ and biomes/xanadu/tex/.

const KRand := preload("res://tests/rand/krand.gd")

const TREE_SPECIES := ["silkparasol", "peacockfan", "chrysanthemum", "pagodabell", "royalmusa"]
const UG_SPECIES := ["xa_rainbowfern", "xa_jewelbells", "xa_chalicebloom"]

# Verified disjoint single-item UV rects on 1K library sheets
const LACEFAN_CELLS := [
	Rect2(0.010, 0.032, 0.326, 0.263), Rect2(0.329, 0.031, 0.316, 0.276), Rect2(0.666, 0.023, 0.324, 0.284),
	Rect2(0.014, 0.358, 0.322, 0.281), Rect2(0.329, 0.342, 0.340, 0.305), Rect2(0.662, 0.360, 0.325, 0.276),
	Rect2(0.008, 0.680, 0.328, 0.285), Rect2(0.329, 0.679, 0.340, 0.286), Rect2(0.662, 0.673, 0.328, 0.296),
]
const SPIDERLILY_CELLS := [
	Rect2(0.020, 0.015, 0.316, 0.317), Rect2(0.329, 0.016, 0.340, 0.320), Rect2(0.662, 0.016, 0.319, 0.320),
	Rect2(0.030, 0.336, 0.306, 0.333), Rect2(0.329, 0.329, 0.340, 0.339), Rect2(0.662, 0.329, 0.313, 0.340),
	Rect2(0.016, 0.662, 0.320, 0.305), Rect2(0.329, 0.669, 0.340, 0.304), Rect2(0.662, 0.662, 0.321, 0.322),
]
const FERN_CELLS := [
	Rect2(0.051, 0.022, 0.277, 0.307), Rect2(0.390, 0.011, 0.221, 0.318), Rect2(0.685, 0.049, 0.300, 0.277),
	Rect2(0.035, 0.362, 0.297, 0.293), Rect2(0.404, 0.341, 0.205, 0.328), Rect2(0.682, 0.367, 0.306, 0.287),
	Rect2(0.046, 0.679, 0.267, 0.295), Rect2(0.390, 0.662, 0.215, 0.312), Rect2(0.683, 0.710, 0.305, 0.265),
]
const BANANA_CELL := Rect2(0.338, 0.324, 0.328, 0.326)
const IRIDLILY_CELL := Rect2(0.019, 0.025, 0.961, 0.947)
const SWORD_CELL := Rect2(0.332, 0.666, 0.332, 0.307)


static func _new_buf() -> Dictionary:
	return {
		"v": PackedVector3Array(),
		"n": PackedVector3Array(),
		"uv": PackedVector2Array(),
		"uv2": PackedVector2Array(),
		"c": PackedColorArray(),
		"idx": PackedInt32Array(),
	}


static func _tri(B: Dictionary, i0: int, i1: int, i2: int, n_out: Vector3) -> void:
	var V: PackedVector3Array = B["v"]
	var idx: PackedInt32Array = B["idx"]
	# Godot 4 Vulkan front faces wind CW seen from +n_out: (v2 - v0).cross(v1 - v0).dot(n_out) >= 0
	if (V[i2] - V[i0]).cross(V[i1] - V[i0]).dot(n_out) >= 0.0:
		idx.append(i0); idx.append(i1); idx.append(i2)
	else:
		idx.append(i0); idx.append(i2); idx.append(i1)


static func _commit_mesh(B: Dictionary, use_uv2: bool) -> ArrayMesh:
	var V: PackedVector3Array = B["v"]
	if V.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	if use_uv2:
		arr[Mesh.ARRAY_TEX_UV2] = B["uv2"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(m)


static func _ortho_frame(dir: Vector3) -> Array:
	var d := dir.normalized()
	var ref := Vector3.RIGHT if absf(d.x) < 0.82 else Vector3.BACK
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	return [e1, e2, d]


## Smooth tapered tube along polyline `pts` (Vector3) with radii `rads` and linear vertex colours `cols`.
static func _add_tube(B: Dictionary, pts: Array, rads: Array, cols: Array, segs: int,
		uv_u_rep: float, uv_v_per_m: float, stiff0: float, stiff1: float, phase: float,
		flute_n := 0, flute_amp := 0.0, cap_tip := true) -> void:
	var n_rings := pts.size()
	if n_rings < 2:
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var e1 := Vector3.RIGHT
	var e2 := Vector3.BACK
	var arc := 0.0
	for r in n_rings:
		var p: Vector3 = pts[r]
		if r > 0:
			arc += p.distance_to(pts[r - 1] as Vector3)
		var tan_v: Vector3
		if r == 0:
			tan_v = ((pts[1] as Vector3) - p).normalized()
		elif r == n_rings - 1:
			tan_v = (p - (pts[r - 1] as Vector3)).normalized()
		else:
			tan_v = ((pts[r + 1] as Vector3) - (pts[r - 1] as Vector3)).normalized()
		if tan_v.length_squared() < 1e-6:
			tan_v = Vector3.UP
		if r == 0:
			var fr := _ortho_frame(tan_v)
			e1 = fr[0]
			e2 = fr[1]
		else:
			e1 = (e1 - tan_v * tan_v.dot(e1))
			if e1.length_squared() < 1e-6:
				e1 = (_ortho_frame(tan_v)[0] as Vector3)
			else:
				e1 = e1.normalized()
			e2 = tan_v.cross(e1).normalized()
		var t := float(r) / float(n_rings - 1)
		var rad := float(rads[r])
		var col: Color = cols[r]
		var stiff := lerpf(stiff0, stiff1, t)
		for s in range(segs + 1):
			var u := float(s) / float(segs)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var r_mod := 1.0 + (flute_amp * cos(float(flute_n) * ang) if flute_n > 0 else 0.0)
			var dir_out := (e1 * ca + e2 * sa).normalized()
			V.append(p + dir_out * (rad * r_mod))
			N.append(dir_out)
			UV0.append(Vector2(u * uv_u_rep, arc * uv_v_per_m))
			UV2.append(Vector2(stiff, phase))
			C.append(col)
	var stride := segs + 1
	for r in range(n_rings - 1):
		for s in segs:
			var a := base + r * stride + s
			var b := a + 1
			var c_i := a + stride
			var d := c_i + 1
			var n_avg := (N[a] + N[b] + N[c_i] + N[d]).normalized()
			_tri(B, a, b, d, n_avg)
			_tri(B, a, d, c_i, n_avg)
	if cap_tip and float(rads[n_rings - 1]) > 0.008:
		var p_top: Vector3 = pts[n_rings - 1]
		var t_top := ((pts[n_rings - 1] as Vector3) - (pts[n_rings - 2] as Vector3)).normalized()
		var c_top: Color = cols[n_rings - 1]
		var tip_idx := V.size()
		V.append(p_top + t_top * (float(rads[n_rings - 1]) * 0.45))
		N.append(t_top)
		UV0.append(Vector2(0.5, arc * uv_v_per_m))
		UV2.append(Vector2(stiff1, phase))
		C.append(c_top)
		var ring_last := base + (n_rings - 1) * stride
		for s in segs:
			_tri(B, ring_last + s, ring_last + s + 1, tip_idx, t_top)


## Painted-silk scalloped pagoda parasol canopy (Allen Song new7.jpg): radial UV mapped onto gill/rib map, shallow conical-
## catenary profile with central finial knob and scalloped 12-lobe eave wave.
static func _add_parasol_disc(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, arch_h: float,
		segs: int, rings: int, col_hub: Color, col_mid: Color, col_rim: Color, phase: float) -> Array:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var hub_i := V.size()
	V.append(ctr + up * (arch_h * 1.32))
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.55, phase))
	C.append(col_hub)
	var ring_starts: Array[int] = []
	var eave_pts: Array[Vector3] = []
	for ri in range(1, rings + 1):
		var tr := float(ri) / float(rings)
		ring_starts.append(V.size())
		var r_cur := rad * tr
		# Pagoda-umbrella profile: central finial boss -> gentle silk dome -> slightly upturned scalloped Oriental eave
		var dome_y := arch_h * (1.0 - pow(tr, 1.35)) + arch_h * 0.14 * smoothstep(0.76, 1.0, tr)
		var col_r := col_hub.lerp(col_mid, clampf(tr * 1.75, 0.0, 1.0)) if tr < 0.55 else col_mid.lerp(col_rim, clampf((tr - 0.52) / 0.48, 0.0, 1.0))
		var stiff := lerpf(0.52, 0.18, tr)
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var scallop := 1.0 + 0.042 * tr * tr * cos(12.0 * ang)
			var wave_y := arch_h * 0.075 * tr * tr * cos(12.0 * ang)
			var pos := ctr + dir * (r_cur * scallop) + up * (dome_y + wave_y)
			var n_pt := (up * 0.88 + dir * (0.34 * tr)).normalized()
			V.append(pos)
			N.append(n_pt)
			UV0.append(Vector2(0.5 + 0.48 * tr * ca, 0.5 + 0.48 * tr * sa))
			UV2.append(Vector2(stiff, phase))
			C.append(col_r)
			if ri == rings and s < segs and (s % maxi(1, int(segs / 5))) == 0:
				eave_pts.append(pos)
	var r0 := ring_starts[0]
	for s in segs:
		var n_f := (up + N[r0 + s] + N[r0 + s + 1]).normalized()
		_tri(B, hub_i, r0 + s, r0 + s + 1, n_f)
	for ri in range(rings - 1):
		var a0 := ring_starts[ri]
		var b0 := ring_starts[ri + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			var n_q := (N[a] + N[b] + N[c_i] + N[d]).normalized()
			_tri(B, a, c_i, d, n_q)
			_tri(B, a, d, b, n_q)
	return eave_pts


## Fluted Oriental pagoda bell-lantern cap (Allen Song new7.jpg left & new4.jpg #5) with glowing inner clapper pearl.
static func _add_bell_cap(B: Dictionary, apex: Vector3, hang_dir: Vector3, height: float, rim_rad: float,
		segs: int, col_crown: Color, col_rim: Color, col_pearl: Color, phase: float) -> void:
	var fr := _ortho_frame(-hang_dir)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var dn := hang_dir.normalized()
	var up := -dn
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var top_i := V.size()
	V.append(apex)
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.28, phase))
	C.append(col_crown)
	var prof := [[0.24, 0.34], [0.58, 0.62], [0.84, 0.82], [1.0, 1.06]]
	var r_starts: Array[int] = []
	for pi in prof.size():
		var ty: float = prof[pi][0]
		var tr: float = prof[pi][1]
		r_starts.append(V.size())
		var col_p := col_crown.lerp(col_rim, ty)
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var flute := 1.0 + 0.065 * ty * cos(8.0 * ang)
			var flare_y := height * ty - height * 0.04 * ty * cos(8.0 * ang)
			var pos := apex + dn * flare_y + dir * (rim_rad * tr * flute)
			var n_out := (dir * 0.86 + up * (0.45 * (1.0 - 0.6 * ty))).normalized()
			V.append(pos)
			N.append(n_out)
			UV0.append(Vector2(0.5 + 0.47 * ty * ca, 0.5 + 0.47 * ty * sa))
			UV2.append(Vector2(lerpf(0.26, 0.12, ty), phase))
			C.append(col_p)
	var r0 := r_starts[0]
	for s in segs:
		_tri(B, top_i, r0 + s, r0 + s + 1, (up + N[r0 + s]).normalized())
	for pi in range(prof.size() - 1):
		var a0 := r_starts[pi]
		var b0 := r_starts[pi + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			_tri(B, a, c_i, d, (N[a] + N[d]).normalized())
			_tri(B, a, d, b, (N[a] + N[b]).normalized())
	# Inner luminous pearl clapper hanging inside the bell mouth
	_add_dome(B, apex + dn * (height * 0.82), dn, rim_rad * 0.24, rim_rad * 0.34, maxi(6, int(segs / 2)), col_pearl, col_pearl * 1.15, phase)


## Smooth 3D hemisphere / ovoid stamen dome or glowing club bulb.
static func _add_dome(B: Dictionary, base_ctr: Vector3, n_up: Vector3, rad: float, height: float,
		segs: int, col_base: Color, col_tip: Color, phase: float) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var rings := 3
	var r_starts: Array[int] = []
	for ri in rings:
		var t := float(ri) / float(rings)
		var phi := t * PI * 0.46
		var r_cur := rad * cos(phi)
		var y_cur := height * sin(phi)
		r_starts.append(V.size())
		var col_r := col_base.lerp(col_tip, sin(phi))
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var n_pt := (dir * cos(phi) + up * maxf(0.18, sin(phi))).normalized()
			V.append(base_ctr + dir * r_cur + up * y_cur)
			N.append(n_pt)
			UV0.append(Vector2(0.5 + 0.45 * cos(phi) * ca, 0.5 + 0.45 * cos(phi) * sa))
			UV2.append(Vector2(0.24, phase))
			C.append(col_r)
	var tip_i := V.size()
	V.append(base_ctr + up * height)
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.20, phase))
	C.append(col_tip)
	for ri in range(rings - 1):
		var a0 := r_starts[ri]
		var b0 := r_starts[ri + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			_tri(B, a, b, d, (N[a] + N[d]).normalized())
			_tri(B, a, d, c_i, (N[a] + N[c_i]).normalized())
	var last0 := r_starts[rings - 1]
	for s in segs:
		_tri(B, last0 + s, last0 + s + 1, tip_i, up)


## 3D shell-curved peacock filigree fan (new3.jpg): 4x3 curved shell grid with multi-stop base->mid->crest vertex gradient.
static func _add_curved_fan(B: Dictionary, base_pos: Vector3, aim_dir: Vector3, face_up: Vector3,
		width: float, length: float, cup_arc: float, rc: Rect2,
		col_throat: Color, col_mid: Color, col_crest: Color, cols_n := 4, rows_n := 3) -> void:
	var fwd := aim_dir.normalized()
	var n_mid := (face_up - fwd * fwd.dot(face_up))
	n_mid = n_mid.normalized() if n_mid.length_squared() > 1e-6 else _ortho_frame(fwd)[0]
	var side := fwd.cross(n_mid).normalized()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var b0 := V.size()
	for r in range(rows_n + 1):
		var tv := float(r) / float(rows_n)      # 0 at stem base -> 1 at outer fan crest
		var arch_drop := -0.18 * length * tv * tv
		var w_row := width * lerpf(0.24, 1.0, smoothstep(0.0, 0.92, tv))
		var col_v := col_throat.lerp(col_mid, clampf(tv * 2.1, 0.0, 1.0)) if tv < 0.48 else col_mid.lerp(col_crest, clampf((tv - 0.45) / 0.55, 0.0, 1.0))
		for c_i in range(cols_n + 1):
			var tu := float(c_i) / float(cols_n)
			var u_sym := (tu - 0.5) * 2.0
			var theta := u_sym * cup_arc * 0.5
			var x_off := sin(theta) * (w_row * 0.5)
			var z_cup := (1.0 - cos(theta)) * (w_row * 0.28)
			var pos := base_pos + fwd * (tv * length) + side * x_off + n_mid * (arch_drop - z_cup)
			var n_pt := (n_mid * cos(theta) + side * (sin(theta) * 0.65) + fwd * (0.22 * tv)).normalized()
			V.append(pos)
			N.append(n_pt)
			# Library fan sheets have stem at bottom (v=1) and crest at top (v=0)
			UV0.append(Vector2(rc.position.x + tu * rc.size.x, rc.position.y + (1.0 - tv) * rc.size.y))
			C.append(col_v)
	var stride := cols_n + 1
	for r in rows_n:
		for c_i in cols_n:
			var a := b0 + r * stride + c_i
			var b := a + 1
			var c_v := a + stride
			var d := c_v + 1
			var n_q := (N[a] + N[b] + N[c_v] + N[d]).normalized()
			_tri(B, a, b, d, n_q)
			_tri(B, a, d, c_v, n_q)


## 3D arched V-folded botanical frond / royal plantain paddle (never a flat plane!).
static func _add_arched_frond(B: Dictionary, stem_pos: Vector3, out_dir: Vector3, pitch_rad: float, droop_rad: float,
		length: float, width: float, v_fold: float, rc: Rect2,
		col_base: Color, col_mid: Color, col_tip: Color, segs_l := 4, flip_stem_uv := true) -> void:
	var h_dir := Vector3(out_dir.x, 0.0, out_dir.z)
	h_dir = h_dir.normalized() if h_dir.length_squared() > 1e-6 else Vector3.RIGHT
	var side := Vector3(-h_dir.z, 0.0, h_dir.x)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var b0 := V.size()
	var cur := stem_pos
	var step_l := length / float(segs_l)
	for r in range(segs_l + 1):
		var t := float(r) / float(segs_l)
		var ang := lerpf(pitch_rad, -droop_rad, pow(t, 1.25))
		var tan_r := (h_dir * cos(ang) + Vector3.UP * sin(ang)).normalized()
		var n_up := side.cross(tan_r).normalized()
		if n_up.y < 0.0:
			n_up = -n_up
		var w_cur := width * sin(clampf(0.15 + 0.82 * t, 0.0, 1.0) * PI * 0.88)
		var col_t := col_base.lerp(col_mid, clampf(t * 2.0, 0.0, 1.0)) if t < 0.5 else col_mid.lerp(col_tip, clampf((t - 0.5) * 2.0, 0.0, 1.0))
		var v_uv := (1.0 - t) if flip_stem_uv else t
		# 3 vertices across width (left wing, raised/folded midrib, right wing) so every frond has 3D dihedral body!
		for wi in 3:
			var u := float(wi) * 0.5
			var s_x := (u - 0.5) * 2.0
			var fold_y := (1.0 - absf(s_x)) * v_fold * w_cur
			var p_w := cur + side * (s_x * w_cur * 0.5) + n_up * fold_y
			var n_w := (n_up + side * (s_x * 0.32)).normalized()
			V.append(p_w)
			N.append(n_w)
			UV0.append(Vector2(rc.position.x + u * rc.size.x, rc.position.y + v_uv * rc.size.y))
			C.append(col_t)
		if r < segs_l:
			cur += tan_r * step_l
	for r in segs_l:
		for wi in 2:
			var a := b0 + r * 3 + wi
			var b := a + 1
			var c_v := a + 3
			var d := c_v + 1
			var n_q := (N[a] + N[b] + N[c_v] + N[d]).normalized()
			_tri(B, a, b, d, n_q)
			_tri(B, a, d, c_v, n_q)


## 3D upward-cupped multi-whorl blossom chalice (for Flame-Chrysanthemum Candelabra & Iridescent Lotus).
static func _add_cup_whorl(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, cup_h: float,
		n_sides: int, spin: float, rc: Rect2, col_ctr: Color, col_rim: Color) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	V.append(ctr)
	N.append(up)
	UV0.append(rc.position + rc.size * 0.5)
	C.append(col_ctr)
	for k in n_sides:
		var a := spin + float(k) * TAU / float(n_sides)
		var ca := cos(a)
		var sa := sin(a)
		var dir := e1 * ca + e2 * sa
		var wave := 0.86 + 0.28 * float(k & 1)
		V.append(ctr + dir * rad + up * (cup_h * wave))
		N.append((up * 0.80 + dir * 0.38).normalized())
		UV0.append(rc.position + rc.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
		C.append(col_rim)
	for k in n_sides:
		var kn := (k + 1) % n_sides
		_tri(B, base, base + 1 + k, base + 1 + kn, up)


# =================================================================================
# 1. SPECIES 38: silkparasol — Painted-Silk Pagoda Parasol Tree (Allen Song new7.jpg)
# =================================================================================
static func _build_silkparasol(variant: int, hero: bool) -> Dictionary:
	var seed0 := 3800 + variant * 97
	var h0 := KRand.mix32(seed0)
	var H := lerpf(11.0, 14.8, KRand.unit(h0))
	var wood := _new_buf()
	var silk := _new_buf()
	# Three Oriental silk palettes: 0 Sunset Saffron-Vermilion-Rose, 1 Peach-Magenta-Indigo, 2 Pearl-Cerulean-Amethyst
	var pals := [
		[Color(1.25, 0.72, 0.14), Color(0.92, 0.20, 0.14), Color(0.46, 0.08, 0.28)],
		[Color(1.18, 0.64, 0.30), Color(0.84, 0.14, 0.46), Color(0.20, 0.10, 0.48)],
		[Color(0.52, 0.96, 0.88), Color(0.16, 0.40, 0.92), Color(0.28, 0.10, 0.56)],
	]
	var pal: Array = pals[variant % pals.size()]
	var c_wood_lo := Color(0.32, 0.20, 0.28)
	var c_wood_hi := Color(0.68, 0.54, 0.58)
	var n_stems := 3 if (variant != 1) else 2
	var seg_w := 8 if hero else 5
	var seg_p := 32 if hero else 14
	var rings_p := 4 if hero else 2
	for si in n_stems:
		var hs := KRand.mix32(seed0 + si * 31 + 7)
		var az := float(si) * TAU / float(n_stems) + KRand.unit(hs) * 0.7
		var lean := lerpf(1.4, 2.8, KRand.unit(KRand.mix32(hs + 1)))
		var top_y := H * lerpf(0.72, 1.0, float(si + 1) / float(n_stems))
		var pts := []
		var rads := []
		var cols := []
		var n_seg := 7 if hero else 4
		for k in range(n_seg + 1):
			var t := float(k) / float(n_seg)
			var sway_s := sin(t * PI * 1.15) * lean * 0.55 + t * t * lean
			var px := cos(az + 0.35 * sin(t * 2.6)) * sway_s
			var pz := sin(az + 0.35 * sin(t * 2.6)) * sway_s
			var py := lerpf(-0.18, top_y, t)
			pts.append(Vector3(px, py, pz))
			rads.append(lerpf(0.34, 0.085, pow(t, 0.72)) * (1.18 if k == 0 else 1.0))
			cols.append(c_wood_lo.lerp(c_wood_hi, t))
		_add_tube(wood, pts, rads, cols, seg_w, 2.0, 0.35, 1.0, 0.35, float(si) * 1.7, 0, 0.0, true)
		var tip: Vector3 = pts[pts.size() - 1]
		var n_tilt := (Vector3.UP + Vector3(cos(az), 0.0, sin(az)) * 0.14).normalized()
		var r_main := lerpf(2.8, 4.3, float(si + 1) / float(n_stems))
		var c_shift := 0.88 + 0.24 * KRand.unit(KRand.mix32(hs + 2))
		var eaves := _add_parasol_disc(silk, tip - Vector3.UP * 0.08, n_tilt, r_main, r_main * 0.22, seg_p, rings_p,
			(pal[0] as Color) * c_shift, (pal[1] as Color) * c_shift, pal[2] as Color, float(si))
		# Secondary cantilevered shelf-parasol mid-way up each trunk
		var mid_i := maxi(1, int(n_seg * 0.58))
		var p_mid: Vector3 = pts[mid_i]
		var az2 := az + (1.15 if (si & 1) == 0 else -1.15)
		var arm_end := p_mid + Vector3(cos(az2) * 1.85, 1.35, sin(az2) * 1.85)
		_add_tube(wood, [p_mid, 0.5 * (p_mid + arm_end) + Vector3(0, -0.15, 0), arm_end],
			[0.14, 0.09, 0.055], [c_wood_lo.lerp(c_wood_hi, 0.5), c_wood_hi, c_wood_hi], maxi(4, seg_w - 2),
			1.0, 0.4, 0.65, 0.25, float(si) + 0.6, 0, 0.0, true)
		var r_sub := r_main * 0.62
		var n_sub_t := (Vector3.UP + Vector3(cos(az2), 0.0, sin(az2)) * 0.17).normalized()
		_add_parasol_disc(silk, arm_end - Vector3.UP * 0.05, n_sub_t, r_sub, r_sub * 0.23,
			maxi(12, int(seg_p * 0.75)), rings_p, pal[0] as Color, pal[1] as Color, pal[2] as Color, float(si) + 0.6)
		# Delicate hanging silk lantern drops under hero parasol eaves
		if hero:
			for ei in mini(3, eaves.size()):
				var ep: Vector3 = eaves[ei]
				var drop_l := 0.75 + 0.45 * float((ei + si) % 3)
				var dp := ep - Vector3.UP * drop_l
				_add_tube(wood, [ep, dp], [0.016, 0.012], [Color(0.75, 0.58, 0.25), Color(0.95, 0.75, 0.30)], 4, 1.0, 1.0, 0.22, 0.08, float(ei))
				_add_bell_cap(silk, dp, Vector3.DOWN, 0.36, 0.16, 8, pal[0] as Color, pal[1] as Color, Color(1.35, 1.05, 0.45), float(ei))
	return {
		"H": H + 1.2,
		"crown_r": 6.2,
		"parts": [
			{"mesh": _commit_mesh(wood, true), "ori_mat": "bark_agate", "use_colors": false},
			{"mesh": _commit_mesh(silk, true), "ori_mat": "silk_parasol", "use_colors": false},
		]
	}


# =================================================================================
# 2. SPECIES 39: peacockfan — Porcelain Filigree Peacock-Fan Tree (new3.jpg)
# =================================================================================
static func _build_peacockfan(variant: int, hero: bool) -> Dictionary:
	var seed0 := 3900 + variant * 113
	var h0 := KRand.mix32(seed0)
	var H := lerpf(8.2, 11.0, KRand.unit(h0))
	var wood := _new_buf()
	var fans := _new_buf()
	# AgX peak-saturation jewel colours: deep ultramarine-sapphire & electric cobalt outer plumes with fiery orange-amber hearts
	var c_sapphire := Color(0.012, 0.055, 0.62)
	var c_cobalt := Color(0.022, 0.22, 0.88)
	var c_amber := Color(1.08, 0.24, 0.015)
	var c_gold := Color(1.22, 0.62, 0.04)
	var seg_w := 8 if hero else 5
	# Sculptural bonsai-curved main bole
	var bole_pts := []
	var bole_r := []
	var bole_c := []
	var lean_a := float(variant) * 2.1
	var trunk_top := H * 0.44
	for k in 6:
		var t := float(k) / 5.0
		var bend := sin(t * PI * 0.9) * 0.85
		bole_pts.append(Vector3(cos(lean_a) * bend, lerpf(-0.18, trunk_top, t), sin(lean_a) * bend))
		bole_r.append(lerpf(0.54, 0.26, pow(t, 0.65)) * (1.22 if k == 0 else 1.0))
		bole_c.append(c_sapphire.lerp(c_cobalt, t * 0.55))
	_add_tube(wood, bole_pts, bole_r, bole_c, seg_w, 2.5, 0.42, 1.0, 0.62, 0.0, 6, 0.06, true)
	var fork_origin: Vector3 = bole_pts[bole_pts.size() - 1]
	var n_boughs := 6 if hero else 5
	for bi in n_boughs:
		var hb := KRand.mix32(seed0 + bi * 43 + 11)
		var az := float(bi) * TAU / float(n_boughs) + (KRand.unit(hb) - 0.5) * 0.42
		var reach := lerpf(2.2, 3.6, KRand.unit(KRand.mix32(hb + 1)))
		var b_top := H * lerpf(0.74, 0.98, KRand.unit(KRand.mix32(hb + 2)))
		var b_pts := []
		var b_r := []
		var b_c := []
		var nb_s := 5 if hero else 3
		for k in range(nb_s + 1):
			var t := float(k) / float(nb_s)
			var r_out := reach * pow(t, 0.78)
			var y_b := lerpf(fork_origin.y - 0.2, b_top, smoothstep(0.0, 1.0, t))
			b_pts.append(Vector3(fork_origin.x + cos(az) * r_out, y_b, fork_origin.z + sin(az) * r_out))
			b_r.append(lerpf(0.21, 0.065, t))
			b_c.append(c_cobalt.lerp(c_amber, smoothstep(0.32, 1.0, t)))
		_add_tube(wood, b_pts, b_r, b_c, maxi(4, seg_w - 2), 1.5, 0.5, 0.62, 0.22, float(bi) * 1.1, 0, 0.0, true)
		var b_end: Vector3 = b_pts[b_pts.size() - 1]
		var b_mid: Vector3 = b_pts[maxi(1, int(nb_s / 2))]
		var out_d := Vector3(cos(az), 0.42, sin(az)).normalized()
		# Lush tiered bouquet of 3D curved filigree peacock fans at both bough crown & mid-bough spur (new3.jpg)
		var n_sub_fans := 4 if hero else 2
		for fi in n_sub_fans:
			var hf := KRand.mix32(hb + fi * 19 + 5)
			var is_lower := (fi == n_sub_fans - 1) and hero
			var yaw_f := az + (float(fi) - 0.5 * float(n_sub_fans - 1)) * 0.62
			var aim := Vector3(cos(yaw_f) * 0.84, lerpf(0.38, 0.76, float(fi) / float(n_sub_fans)), sin(yaw_f) * 0.84).normalized()
			var f_w := lerpf(3.1, 4.1, KRand.unit(hf)) * (0.78 if is_lower else 1.0) * (1.0 if hero else 1.18)
			var f_l := f_w * 0.88
			var rc: Rect2 = LACEFAN_CELLS[(bi * 4 + fi) % LACEFAN_CELLS.size()]
			var anchor := b_mid if is_lower else (b_end - out_d * (0.28 * float(fi)))
			# Facing slightly outward + upward so ground viewers see the full fiery-orange -> cobalt-sapphire fan face!
			var face_n := (Vector3.UP * 0.55 + Vector3(cos(yaw_f), 0.0, sin(yaw_f)) * 0.84).normalized()
			_add_curved_fan(fans, anchor, aim, face_n, f_w, f_l, 1.15, rc,
				c_amber, c_cobalt, c_sapphire, 4 if hero else 2, 3 if hero else 2)
			if hero:
				_add_dome(wood, anchor + aim * (f_l * 0.64), face_n, 0.11, 0.13, 6, c_amber, c_gold, float(bi))
	return {
		"H": H + 1.8,
		"crown_r": 6.0,
		"parts": [
			{"mesh": _commit_mesh(wood, true), "ori_mat": "bark_filigree", "use_colors": false},
			{"mesh": _commit_mesh(fans, false), "ori_mat": "card_peacockfan", "use_colors": false},
		]
	}


# =================================================================================
# 3. SPECIES 40: chrysanthemum — Imperial Flame-Chrysanthemum Candelabra (new2.jpg)
# =================================================================================
static func _build_chrysanthemum(variant: int, hero: bool) -> Dictionary:
	var seed0 := 4000 + variant * 131
	var h0 := KRand.mix32(seed0)
	var H := lerpf(5.6, 7.8, KRand.unit(h0))
	var wood := _new_buf()
	var petals := _new_buf()
	var c_jade_lo := Color(0.045, 0.20, 0.19)
	var c_jade_hi := Color(0.18, 0.38, 0.22)
	# AgX-calibrated saturated cinnabar-scarlet & fiery vermilion petals cradling a glowing golden-saffron stamen dome!
	var c_crimson := Color(0.68, 0.025, 0.012)
	var c_tangerine := Color(0.92, 0.13, 0.015)
	var c_saffron := Color(1.12, 0.62, 0.025)
	var seg_w := 7 if hero else 4
	# 4 braided celadon-jade succulent trunks twisting round the central axis
	var n_braid := 4 if hero else 3
	for bi in n_braid:
		var a0 := float(bi) * TAU / float(n_braid)
		var b_pts := []
		var b_r := []
		var b_c := []
		var ns := 7 if hero else 4
		for k in range(ns + 1):
			var t := float(k) / float(ns)
			var twist := a0 + t * PI * 1.65
			var rad_ring := lerpf(0.34, 0.24, sin(t * PI)) + 0.18 * smoothstep(0.65, 1.0, t)
			b_pts.append(Vector3(cos(twist) * rad_ring, lerpf(-0.16, H * 0.50, t), sin(twist) * rad_ring))
			b_r.append(lerpf(0.28, 0.17, t))
			b_c.append(c_jade_lo.lerp(c_jade_hi, t))
		_add_tube(wood, b_pts, b_r, b_c, seg_w, 1.5, 0.45, 1.0, 0.55, float(bi) * 0.8, 5, 0.08, true)
	# Lush conical pagoda-bouquet of 22 upturned scarlet-vermilion chrysanthemum chalices + golden spherical hearts (new2.jpg)
	var tiers := [[0.50, 8, 1.60], [0.68, 7, 1.25], [0.85, 5, 0.82], [0.99, 2, 0.30]] if hero else [[0.55, 6, 1.45], [0.78, 4, 0.95], [0.98, 1, 0.0]]
	var cup_idx := 0
	for ti in tiers.size():
		var td: Array = tiers[ti]
		var ty := H * float(td[0])
		var cnt := int(td[1])
		var ring_r := float(td[2]) * (H / 6.6)
		for ci in cnt:
			var hc := KRand.mix32(seed0 + cup_idx * 29 + 13)
			cup_idx += 1
			var az := float(ci) * TAU / float(maxi(1, cnt)) + float(ti) * 0.55 + (KRand.unit(hc) - 0.5) * 0.22
			var r_here := ring_r * lerpf(0.90, 1.10, KRand.unit(KRand.mix32(hc + 1)))
			var cup_pos := Vector3(cos(az) * r_here, ty + (KRand.unit(KRand.mix32(hc + 2)) - 0.5) * 0.26, sin(az) * r_here)
			var stem_root := Vector3(cos(az) * (r_here * 0.25), maxf(H * 0.35, cup_pos.y - 1.30), sin(az) * (r_here * 0.25))
			_add_tube(wood, [stem_root, 0.5 * (stem_root + cup_pos) + Vector3(cos(az) * 0.22, -0.1, sin(az) * 0.22), cup_pos],
				[0.15, 0.12, 0.15], [c_jade_lo, c_jade_hi, c_jade_hi], maxi(4, seg_w - 2), 1.0, 0.5, 0.55, 0.24, float(cup_idx) * 0.5)
			var n_aim := (Vector3.UP * 0.82 + Vector3(cos(az), 0.0, sin(az)) * (0.58 if ring_r > 0.4 else 0.18)).normalized()
			var diam := lerpf(1.22, 1.62, KRand.unit(KRand.mix32(hc + 3))) * (1.0 if hero else 1.25)
			var rc: Rect2 = SPIDERLILY_CELLS[cup_idx % SPIDERLILY_CELLS.size()]
			_add_cup_whorl(petals, cup_pos, n_aim, diam * 0.78, diam * 0.32, 8 if hero else 6, KRand.unit(hc) * TAU, rc, c_tangerine, c_crimson)
			if hero:
				_add_cup_whorl(petals, cup_pos + n_aim * (diam * 0.05), n_aim, diam * 0.58, diam * 0.46, 6, KRand.unit(hc) * TAU + 0.45, rc, c_tangerine, c_crimson)
			_add_dome(wood, cup_pos + n_aim * (diam * 0.05), n_aim, diam * 0.32, diam * 0.32, 8 if hero else 5, c_tangerine, c_saffron, float(cup_idx))
	return {
		"H": H + 1.2,
		"crown_r": 2.9,
		"parts": [
			{"mesh": _commit_mesh(wood, true), "ori_mat": "bark_jade_succulent", "use_colors": false},
			{"mesh": _commit_mesh(petals, false), "ori_mat": "card_chrysanthemum", "use_colors": false},
		]
	}


# =================================================================================
# 4. SPECIES 41: pagodabell — Jade & Orchid Pagoda Bell-Chime Stalks (new7.jpg left)
# =================================================================================
static func _build_pagodabell(variant: int, hero: bool) -> Dictionary:
	var seed0 := 4100 + variant * 149
	var h0 := KRand.mix32(seed0)
	var H := lerpf(4.8, 7.0, KRand.unit(h0))
	var stalks := _new_buf()
	var bells := _new_buf()
	# Variant 0: mixed Allen Song chartreuse-lime/gold & opalescent orchid-rose pagoda bells in one harmonious clump
	var c_stalk_lo := Color(0.28, 0.12, 0.32)
	var c_stalk_hi := Color(0.24, 0.56, 0.34)
	var n_stalks := 3 if hero else 2
	var seg_s := 6 if hero else 4
	for si in n_stalks:
		var is_orchid := (si == 1)
		var c_bell_top := Color(0.92, 0.22, 0.72) if is_orchid else Color(0.56, 1.05, 0.10)
		var c_bell_rim := Color(0.46, 0.18, 0.96) if is_orchid else Color(1.08, 0.92, 0.16)
		var c_pearl := Color(1.35, 0.55, 1.05) if is_orchid else Color(1.38, 1.05, 0.32)
		var hs := KRand.mix32(seed0 + si * 37 + 9)
		var az := float(si) * TAU / float(n_stalks) + KRand.unit(hs) * 0.5
		var st_h := H * lerpf(0.74, 1.0, float(si + 1) / float(n_stalks))
		var lean := lerpf(0.55, 1.15, KRand.unit(KRand.mix32(hs + 1)))
		var pts := []
		var rads := []
		var cols := []
		var ns := 8 if hero else 4
		for k in range(ns + 1):
			var t := float(k) / float(ns)
			var s_curve := sin(t * PI * 1.35) * lean * 0.55 + t * t * lean * 0.65
			pts.append(Vector3(cos(az) * s_curve, lerpf(-0.15, st_h, t), sin(az) * s_curve))
			rads.append(lerpf(0.11, 0.028, pow(t, 0.8)) * (1.25 if k == 0 else 1.0))
			cols.append(c_stalk_lo.lerp(c_stalk_hi, t))
		_add_tube(stalks, pts, rads, cols, seg_s, 1.0, 0.7, 1.0, 0.18, float(si) * 1.4)
		# Ascending pagoda tiers of hanging fluted bell-lanterns
		var n_bells := 7 if hero else 4
		for bi in n_bells:
			var tb := lerpf(0.38, 0.98, float(bi) / float(maxi(1, n_bells - 1)))
			var idx_f := tb * float(ns)
			var i0 := mini(ns - 1, int(floor(idx_f)))
			var frac := idx_f - float(i0)
			var p_node := (pts[i0] as Vector3).lerp(pts[i0 + 1] as Vector3, frac)
			var b_az := az + float(bi) * 2.25
			var ped_len := lerpf(0.52, 0.24, tb)
			var ped_tip := p_node + Vector3(cos(b_az) * ped_len, 0.08 - 0.12 * ped_len, sin(b_az) * ped_len)
			if hero:
				_add_tube(stalks, [p_node, 0.5 * (p_node + ped_tip) + Vector3(0, 0.09, 0), ped_tip],
					[0.030, 0.020, 0.014], [c_stalk_hi, c_stalk_hi, c_stalk_hi], 4, 1.0, 1.0, 0.30, 0.14, float(si + bi))
			var b_scale := lerpf(1.05, 0.64, tb) * (1.0 if hero else 1.25)
			_add_bell_cap(bells, ped_tip, Vector3(cos(b_az) * 0.12, -1.0, sin(b_az) * 0.12).normalized(),
				0.62 * b_scale, 0.30 * b_scale, 14 if hero else 8, c_bell_top, c_bell_rim, c_pearl, float(si + bi))
	return {
		"H": H + 0.6,
		"crown_r": 2.2,
		"parts": [
			{"mesh": _commit_mesh(stalks, true), "ori_mat": "bark_jade_bamboo", "use_colors": false},
			{"mesh": _commit_mesh(bells, true), "ori_mat": "silk_bell", "use_colors": false},
		]
	}


# =================================================================================
# 5. SPECIES 42: royalmusa — Imperial Amethyst & Golden-Horn Plantain (new1.jpg)
# =================================================================================
static func _build_royalmusa(variant: int, hero: bool) -> Dictionary:
	var seed0 := 4200 + variant * 163
	var h0 := KRand.mix32(seed0)
	var H := lerpf(4.8, 6.6, KRand.unit(h0))
	var body := _new_buf()
	var horns := _new_buf()
	var paddles := _new_buf()
	var c_plum := Color(0.11, 0.02, 0.18)
	var c_magenta := Color(0.58, 0.022, 0.44)
	var c_orchid := Color(0.76, 0.045, 0.62)
	var c_violet_edge := Color(0.24, 0.018, 0.40)
	var c_horn_gold := Color(1.18, 0.74, 0.025)
	var c_horn_orange := Color(1.05, 0.32, 0.02)
	# Wrapped deep-amethyst pseudostem column
	_add_tube(body,
		[Vector3(0, -0.16, 0), Vector3(0.04, H * 0.32, 0.02), Vector3(-0.02, H * 0.68, 0.03), Vector3(0.0, H * 0.92, 0.0)],
		[0.48, 0.38, 0.28, 0.18], [c_plum, c_plum, c_violet_edge, c_magenta], 8 if hero else 5, 2.0, 0.45, 1.0, 0.35, 0.0, 6, 0.07, true)
	# Dense spiralling cascade of 3D V-folded broad royal-magenta & amethyst paddle leaves (new1.jpg)
	var n_leaves := 22 if hero else 10
	for li in n_leaves:
		var hl := KRand.mix32(seed0 + li * 23 + 3)
		var tl := float(li) / float(n_leaves - 1)
		var az := float(li) * 2.39996 + KRand.unit(hl) * 0.24
		var y_stem := lerpf(H * 0.12, H * 0.92, tl)
		var p_len := lerpf(1.95, 2.55, sin(tl * PI * 0.85 + 0.2))
		var p_wid := p_len * 0.68
		var pitch := lerpf(0.10, 0.92, tl)
		var droop := lerpf(0.86, 0.22, tl)
		_add_arched_frond(paddles, Vector3(cos(az) * 0.20, y_stem, sin(az) * 0.20), Vector3(cos(az), 0.0, sin(az)),
			pitch, droop, p_len, p_wid, 0.14, BANANA_CELL,
			c_violet_edge, c_orchid, c_magenta, 4 if hero else 2, true)
	# Smooth sunny saffron-yellow curved horn bracts/hands emerging at base, mid-column & crowning summit (new1.jpg!)
	var horn_tiers := [[0.14, 5, 0.40, 1.05], [0.48, 4, 0.30, 0.96], [0.90, 7, 0.15, 1.24]] if hero else [[0.18, 3, 0.36, 1.0], [0.90, 5, 0.15, 1.18]]
	for ht in horn_tiers:
		var hy := H * float(ht[0])
		var h_cnt := int(ht[1])
		var h_r0 := float(ht[2])
		var h_len := float(ht[3])
		for ki in h_cnt:
			var az_h := float(ki) * TAU / float(h_cnt) + hy * 0.9
			var dir_h := Vector3(cos(az_h), 0.0, sin(az_h))
			var p0 := Vector3(dir_h.x * h_r0, hy, dir_h.z * h_r0)
			var p1 := p0 + dir_h * (h_len * 0.55) + Vector3.UP * (h_len * 0.26)
			var p2 := p1 + dir_h * (h_len * 0.38) + Vector3.UP * (h_len * 0.52)
			var p3 := p2 + dir_h * (h_len * 0.12) + Vector3.UP * (h_len * 0.30)
			_add_tube(horns, [p0, p1, p2, p3], [0.11, 0.135, 0.09, 0.022],
				[c_horn_orange, c_horn_gold, c_horn_gold, c_plum], 6 if hero else 4, 1.0, 1.0, 0.45, 0.20, az_h)
	_add_dome(horns, Vector3(0.0, H * 0.90, 0.0), Vector3.UP, 0.28, 0.65, 7 if hero else 5, c_magenta, c_horn_orange, 0.5)
	return {
		"H": H + 1.4,
		"crown_r": 2.8,
		"parts": [
			{"mesh": _commit_mesh(body, true), "ori_mat": "bark_royal_plum", "use_colors": false},
			{"mesh": _commit_mesh(horns, true), "ori_mat": "silk_bell", "use_colors": false},
			{"mesh": _commit_mesh(paddles, false), "ori_mat": "card_royal_paddle", "use_colors": false},
		]
	}


# =================================================================================
# 6. FLOOR CLUSTERS: xa_rainbowfern, xa_jewelbells, xa_chalicebloom
# =================================================================================
static func _build_rainbowfern(variant: int) -> Dictionary:
	var seed0 := 6100 + variant * 79
	var fronds := _new_buf()
	# Selaginella rainbow peacock fern (AgX jewel tones): emerald-jade rachis -> electric sapphire-violet -> fiery amber tips!
	var c_jade := Color(0.035, 0.34, 0.08)
	var c_peacock := Color(0.045, 0.16, 0.88)
	var c_amber_tip := Color(0.96, 0.26, 0.02)
	var n_clumps := 2
	for ci in n_clumps:
		var hc := KRand.mix32(seed0 + ci * 53)
		var off := Vector3.ZERO if ci == 0 else Vector3(cos(float(variant) * 2.4) * 0.85, 0.0, sin(float(variant) * 2.4) * 0.85)
		var sc_c := 1.0 if ci == 0 else 0.72
		var nf := 9 if ci == 0 else 6
		for fi in nf:
			var hf := KRand.mix32(hc + fi * 17 + 5)
			var az := float(fi) * TAU / float(nf) + (KRand.unit(hf) - 0.5) * 0.35
			var inner := fi >= int(nf * 0.6)
			var f_len := lerpf(1.05, 1.55, KRand.unit(KRand.mix32(hf + 1))) * sc_c * (0.78 if inner else 1.0)
			var rc: Rect2 = FERN_CELLS[(fi + variant * 3) % FERN_CELLS.size()]
			_add_arched_frond(fronds, off + Vector3(0.0, -0.02, 0.0), Vector3(cos(az), 0.0, sin(az)),
				0.78 if inner else 0.44, 0.12 if inner else 0.28, f_len, f_len * 0.58, 0.10, rc,
				c_jade, c_peacock, c_amber_tip, 3, true)
	return {
		"H": 1.35,
		"crown_r": 1.6,
		"parts": [
			{"mesh": _commit_mesh(fronds, false), "ori_mat": "card_rainbow_fern", "use_colors": false},
		]
	}


static func _build_jewelbells(variant: int) -> Dictionary:
	var seed0 := 6200 + variant * 89
	var solid := _new_buf()
	# Allen Song new7.jpg violet/lime bell cluster + Subnautica-ref new4.jpg #6 jade stalks with glowing amethyst bulbs!
	var c_jade_st := Color(0.10, 0.46, 0.34)
	var c_amethyst := Color(0.68, 0.16, 1.18)
	var c_orchid_glow := Color(1.12, 0.36, 1.25)
	var c_lime_cap := Color(0.58, 1.10, 0.10)
	# 1. Tall pagoda jewel-bell mushrooms (4-5 per drift)
	var n_bells := 5
	for bi in n_bells:
		var hb := KRand.mix32(seed0 + bi * 31 + 3)
		var a := float(bi) * TAU / float(n_bells) + KRand.unit(hb) * 0.6
		var r := lerpf(0.14, 0.88, float(bi) / float(n_bells))
		var h_st := lerpf(0.55, 1.18, KRand.unit(KRand.mix32(hb + 1)))
		var lean := 0.18 * h_st
		var p0 := Vector3(cos(a) * r, -0.05, sin(a) * r)
		var p1 := p0 + Vector3(cos(a) * lean * 0.4, h_st * 0.55, sin(a) * lean * 0.4)
		var p2 := p0 + Vector3(cos(a) * lean, h_st, sin(a) * lean)
		_add_tube(solid, [p0, p1, p2], [0.048, 0.034, 0.024], [c_jade_st, c_jade_st, c_amethyst], 5, 1.0, 1.0, 1.0, 0.25, float(bi))
		var is_lime := ((bi + variant) % 3) == 1
		var c_top := c_lime_cap if is_lime else c_amethyst
		var c_rim := Color(1.05, 0.90, 0.14) if is_lime else Color(0.32, 0.12, 0.92)
		_add_bell_cap(solid, p2 + Vector3(0, 0.04, 0), Vector3(-cos(a) * 0.10, -1.0, -sin(a) * 0.10).normalized(),
			0.30 + 0.14 * (h_st / 1.18), 0.19 + 0.09 * (h_st / 1.18), 10, c_top, c_rim, c_orchid_glow, float(bi))
	# 2. Carpet of jade club-stalks tipped with glowing amethyst-violet bulbs (new4.jpg #6)
	var n_clubs := 9
	for ki in n_clubs:
		var hk := KRand.mix32(seed0 + ki * 41 + 19)
		var ak := float(ki) * 2.39996 + float(variant)
		var rk := lerpf(0.28, 1.25, sqrt(float(ki + 1) / float(n_clubs)))
		var ch := lerpf(0.28, 0.62, KRand.unit(hk))
		var cp0 := Vector3(cos(ak) * rk, -0.05, sin(ak) * rk)
		var dir_k := Vector3(cos(ak) * 0.22, 1.0, sin(ak) * 0.22).normalized()
		var cp1 := cp0 + dir_k * ch
		_add_tube(solid, [cp0, cp1], [0.036, 0.046], [c_jade_st * 0.75, c_jade_st * 1.15], 5, 1.0, 1.0, 1.0, 0.35, float(ki))
		_add_dome(solid, cp1 - dir_k * 0.02, dir_k, 0.078, 0.135, 7, c_amethyst, c_orchid_glow, float(ki))
	return {
		"H": 1.25,
		"crown_r": 1.35,
		"parts": [
			{"mesh": _commit_mesh(solid, true), "ori_mat": "silk_bell", "use_colors": false},
		]
	}


static func _build_chalicebloom(variant: int) -> Dictionary:
	var seed0 := 6300 + variant * 101
	var pipes := _new_buf()
	var blooms := _new_buf()
	var leaves := _new_buf()
	# new5.jpg bottom-right: translucent turquoise-cyan fluted organ-pipe chalices veined with glowing crimson-magenta +
	# iridescent dew-lotus blooms (card.lily.iridescent)!
	var c_teal_base := Color(0.05, 0.36, 0.42)
	var c_cyan_body := Color(0.18, 0.92, 0.96)
	var c_crimson_lip := Color(1.18, 0.14, 0.44)
	var n_pipes := 4 if variant == 0 else 3
	for pi in n_pipes:
		var hp := KRand.mix32(seed0 + pi * 29 + 7)
		var ap := float(pi) * TAU / float(n_pipes) + 0.4
		var rp := 0.16 + 0.16 * float(pi)
		var ph := lerpf(0.75, 1.42, float(n_pipes - pi) / float(n_pipes))
		var lean := 0.20 + 0.10 * float(pi)
		var p_pts := []
		var p_r := []
		var p_c := []
		for k in 5:
			var t := float(k) / 4.0
			p_pts.append(Vector3(cos(ap) * (rp + lean * t * t), lerpf(-0.05, ph, t), sin(ap) * (rp + lean * t * t)))
			var swell := sin(clampf(t * 1.1, 0.0, 1.0) * PI * 0.72)
			p_r.append(lerpf(0.09, 0.21, swell) * (1.18 if k == 4 else 1.0))
			p_c.append(c_teal_base.lerp(c_cyan_body, clampf(t * 1.35, 0.0, 1.0)) if t < 0.82 else c_crimson_lip)
		_add_tube(pipes, p_pts, p_r, p_c, 10, 2.0, 0.8, 1.0, 0.28, float(pi), 6, 0.14, false)
	# Framing dark-teal sword rosettes
	for li in 6:
		var al := float(li) * TAU / 6.0 + 0.25
		_add_arched_frond(leaves, Vector3(cos(al) * 0.14, -0.03, sin(al) * 0.14), Vector3(cos(al), 0.0, sin(al)),
			0.62, 0.15, 0.82, 0.32, 0.08, SWORD_CELL,
			Color(0.04, 0.20, 0.18), Color(0.08, 0.42, 0.34), c_crimson_lip * 0.7, 3, true)
	# 2-3 iridescent cyan-magenta-gold lotus blossoms beside the chalices
	var n_bl := 2 + (variant & 1)
	for bi in n_bl:
		var ab := float(bi) * TAU / float(n_bl) + 1.05
		var b_pos := Vector3(cos(ab) * 0.72, 0.34 + 0.14 * float(bi), sin(ab) * 0.72)
		_add_tube(pipes, [Vector3(b_pos.x * 0.65, -0.05, b_pos.z * 0.65), b_pos], [0.024, 0.018], [c_teal_base, c_cyan_body], 4, 1.0, 1.0, 1.0, 0.3, float(bi))
		var n_b := (Vector3.UP + Vector3(cos(ab), 0.0, sin(ab)) * 0.26).normalized()
		_add_cup_whorl(blooms, b_pos, n_b, 0.36, 0.14, 8, float(bi) * 0.8, IRIDLILY_CELL, Color(1.08, 1.02, 1.08), Color(1.04, 0.96, 1.12))
	return {
		"H": 1.45,
		"crown_r": 1.3,
		"parts": [
			{"mesh": _commit_mesh(pipes, true), "ori_mat": "silk_chalice", "use_colors": false},
			{"mesh": _commit_mesh(leaves, false), "ori_mat": "card_teal_sword", "use_colors": false},
			{"mesh": _commit_mesh(blooms, false), "ori_mat": "card_irid_lily", "use_colors": false},
		]
	}


## Worker-safe prototype registration (creates ArrayMeshes + cooked LODs only; ShaderMaterials bind in dress_materials).
## Compact variant count (15 prototypes across 8 species) keeps quadrant MultiMesh node count low for >50 fps CPU culling.
static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var n_protos := 0
	var builders := [
		[38, "silkparasol", 2, _build_silkparasol],
		[39, "peacockfan", 1, _build_peacockfan],
		[40, "chrysanthemum", 1, _build_chrysanthemum],
		[41, "pagodabell", 1, _build_pagodabell],
		[42, "royalmusa", 1, _build_royalmusa],
	]
	for spec_v: Variant in builders:
		var spec: Array = spec_v
		var idx := int(spec[0])
		var sp_name := str(spec[1])
		var n_var := int(spec[2])
		var fn: Callable = spec[3]
		by_species[sp_name] = {"hero": [], "mid": [], "ug": []}
		for vi in n_var:
			for lv in [2, 1]:
				var pkey := "0|%d|%d|%d" % [idx, vi, lv]
				var pr: Dictionary = fn.call(vi, lv == 2)
				protos[pkey] = pr
				(by_species[sp_name]["hero" if lv == 2 else "mid"] as Array).append(pkey)
				n_protos += 1
	var ug_builders := [
		["xa_rainbowfern", _build_rainbowfern],
		["xa_jewelbells", _build_jewelbells],
		["xa_chalicebloom", _build_chalicebloom],
	]
	for u_v: Variant in ug_builders:
		var u: Array = u_v
		var u_name := str(u[0])
		var u_fn: Callable = u[1]
		by_species[u_name] = {"hero": [], "mid": [], "ug": []}
		var pkey := "ug|%s|a" % u_name
		protos[pkey] = u_fn.call(0)
		(by_species[u_name]["ug"] as Array).append(pkey)
		n_protos += 1
	return {"protos": n_protos, "species": builders.size() + ug_builders.size(), "ms": Time.get_ticks_msec() - t0}


static func _tex(path: String, role: String, cache: Dictionary) -> Texture2D:
	var key := path + "|" + role
	if cache.has(key):
		return cache[key]
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


## Main-thread material binding (shares xa_flora._dress_lib()'s texture cache so zero textures load twice).
static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> int:
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(albedo_p: String, norm_p: String, rough_p: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.0, r_lift := 0.14) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.BARK
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("wind_uv2", true)
		sm.set_shader_parameter("wind_a", wind_a)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("mode", mode_i)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("silk_back_k", silk_back)
		sm.set_shader_parameter("flip_v", false)
		if albedo_p != "":
			var at := _tex(albedo_p, "albedo", tex_cache)
			if at != null:
				sm.set_shader_parameter("albedo_tex", at)
				sm.set_shader_parameter("has_tex", true)
		if norm_p != "":
			var nt := _tex(norm_p, "normal", tex_cache)
			if nt != null:
				sm.set_shader_parameter("normal_tex", nt)
				sm.set_shader_parameter("has_normal", true)
				sm.set_shader_parameter("normal_scale", n_scale)
		if rough_p != "":
			var rt := _tex(rough_p, "data", tex_cache)
			if rt != null:
				sm.set_shader_parameter("rough_tex", rt)
				sm.set_shader_parameter("has_rough", true)
				sm.set_shader_parameter("rough_lift", r_lift)
		return sm

	var make_fol := func(albedo_p: String, desat: float, at_thr: float, back_l: float, p_irid: Vector4, sway: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("alpha_test", at_thr)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("back_light", back_l)
		sm.set_shader_parameter("petal_irid", p_irid)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("sway_a", sway)
		sm.set_shader_parameter("sway_c", 0.0)
		sm.set_shader_parameter("sway_w", Vector3(0.0, 0.11, 0.0))
		var at := _tex(albedo_p, "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		return sm

	mats["bark_agate"] = make_bark.call(xa_tex + "bark1.albedo.webp", lib_dir + "wood.petrified/normal.jpg", lib_dir + "wood.petrified/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.045, 1.0, 0.12)
	mats["silk_parasol"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.35, 1, Vector3(0.94, 0.98, 1.06), Vector3(1.24, 0.88, 1.16), 0.62, 0.055, 0.95, 0.08)
	mats["bark_filigree"] = make_bark.call(lib_dir + "bark.mosaic/albedo.jpg", lib_dir + "bark.mosaic/normal.jpg", lib_dir + "bark.mosaic/roughness.png",
		2.20, 1, Vector3(0.86, 0.98, 1.24), Vector3(1.38, 0.94, 0.62), 0.0, 0.042, 1.15, 0.10)
	mats["bark_jade_succulent"] = make_bark.call(xa_tex + "bark6.albedo.webp", lib_dir + "skin.cactus/normal.jpg", lib_dir + "skin.cactus/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.18, 0.038, 1.0, 0.14)
	mats["bark_jade_bamboo"] = make_bark.call(lib_dir + "bark.bamboo.jade/albedo.jpg", lib_dir + "bark.bamboo.jade/normal.jpg", lib_dir + "bark.bamboo.jade/roughness.png",
		2.25, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.065, 1.0, 0.10)
	mats["silk_bell"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.45, 1, Vector3(0.92, 1.04, 0.98), Vector3(1.26, 0.86, 1.24), 0.72, 0.075, 0.80, 0.06)
	mats["bark_royal_plum"] = make_bark.call(xa_tex + "bark3.albedo.webp", lib_dir + "bark.juniper/normal.png", lib_dir + "bark.juniper/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.22, 0.040, 1.1, 0.14)
	mats["silk_chalice"] = make_bark.call(xa_tex + "bark4_rib.albedo.webp" if FileAccess.file_exists(xa_tex + "bark4_rib.albedo.webp") else (lib_dir + "bark.frill.ribbed/albedo.jpg"),
		lib_dir + "bark.frill.ribbed/normal.jpg", lib_dir + "bark.frill.ribbed/roughness.png",
		2.30, 1, Vector3(0.88, 1.12, 1.16), Vector3(1.34, 0.72, 1.08), 0.68, 0.045, 1.05, 0.05)

	mats["card_peacockfan"] = make_fol.call(lib_dir + "card.lacefan.tree/albedo.png", 1.42, 0.22, 0.52, Vector4(0.04, 0.48, 0.96, 0.34), 0.055)
	mats["card_chrysanthemum"] = make_fol.call(lib_dir + "card.flower.spiderlily/albedo.png", 3.35, 0.30, 0.55, Vector4(0.95, 0.32, 0.04, 0.28), 0.045)
	mats["card_royal_paddle"] = make_fol.call(xa_tex + "banana.albedo.webp", 0.0, 0.40, 0.48, Vector4(0.72, 0.08, 0.86, 0.38), 0.055)
	mats["card_rainbow_fern"] = make_fol.call(lib_dir + "card.fern.porcelain/albedo.png", 2.95, 0.32, 0.50, Vector4(0.24, 0.08, 0.92, 0.45), 0.055)
	mats["card_teal_sword"] = make_fol.call(xa_tex + "reed.albedo.webp", 0.0, 0.36, 0.44, Vector4(0.28, 0.92, 0.88, 0.38), 0.050)
	mats["card_irid_lily"] = make_fol.call(lib_dir + "card.lily.iridescent/albedo.png", 0.0, 0.38, 0.72, Vector4(1.12, 0.86, 1.18, 0.55), 0.045)

	var bound := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if not pt.has("ori_mat"):
				continue
			var mname := str(pt["ori_mat"])
			if mats.has(mname):
				pt["material"] = mats[mname]
				pt["oriental_dressed"] = true
				bound += 1
	return bound
