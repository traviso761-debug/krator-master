extends RefCounted
## PHOTONIC, IRIDESCENT & EXTREME-CLIMATE OPAL VALLEY FLORA FOR GODOT (`godot/opalvalley/ov_opal_flora.gd`).
## Synthesises Opal Valley's silica-armoured Xanadu-kin & extreme-niche flora (`biomes/opalvalley/PLAN.md` §2–§3, §11)
## directly onto the delivered 1K PBR opaline material library sets (`rock.opal.matrix`, `ground.sinter.opaline`,
## `card.leaf.photonic`, `bark.prismgum`, `card.prismgum`, `shell.nacre`, `stone.ammolite.opalshell`, `card.irisfern`,
## `card.lily.iridescent`, `card.rosette.crownsilver`, `card.juniper`):
##   1. `opalbark_hero`    (Photonic Opal-Bark Canopy Tree — fluted boulder-opal & peeling prism-gum bole supporting
##                          3D dome-cambered zero-bleed single-rosette `card.leaf.photonic` crowns shifting jade -> cyan -> violet)
##   2. `nacrepagoda`      (Cataract Nacre-Fan & Fire-Opal Canopy Tree — waterfall-spray gorge & lakeshore multi-tier
##                          `shell.nacre` mother-of-pearl parasol domes draped in `card.prismgum` silica curtains & fire-opal bells)
##   3. `sintercandelabra` (Boiling-Sinter Harlequin Organ-Tree — hydrothermal 25..68 °C thin-crust sinter & geyserite dam extreme:
##                          fluted `stone.ammolite.opalshell` & `ground.sinter.opaline` candelabra columns holding tiered opal chalices)
##   4. `cryospire`        (Prism-Ice Hyalite Pagoda — `glacier` -2 °C ET/EF periglacial moraine & `upperbed` cold tarn extreme:
##                          multi-tier translucent glacier-cyan/amethyst/nacre glasshouse bract obelisk over frosted silver-opal rosette)
##   5. `prismkrummholz`   (Moraine & Fault-Scarp Opal Bonsai — wind-sheared S-curved `rock.opal.matrix` cliff/moraine bonsai with
##                          silver deadwood `jin` spires on veterans and 3D dome-cambered frost-cyan & violet needle cloud-pads)
##   6. `ov_prismfern`, `ov_nacrelily`, `ov_hyalitecushion` (3 multi-phase opaline ground-cluster species)
##
## Every arborescent species is built across all 5 architectural stages of growth (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) with true age-dependent branching order, crown aspect, and reproductive structures.

const KRand := preload("res://tests/rand/krand.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const TREE_SPECIES := ["opalbark_hero", "nacrepagoda", "sintercandelabra", "cryospire", "prismkrummholz"]
const EXTREME_SPECIES := ["sintercandelabra", "cryospire", "prismkrummholz"]
const UG_SPECIES := ["ov_prismfern", "ov_nacrelily", "ov_hyalitecushion"]

# Verified zero-overlap single-rosette trapezoid UV quads [bl, br, tr, tl] on 1K `card.leaf.photonic/albedo.png`
const PHOTONIC_QUADS := [
	[Vector2(0.310, 0.520), Vector2(0.635, 0.520), Vector2(0.805, 0.030), Vector2(0.185, 0.030)],
	[Vector2(0.015, 0.968), Vector2(0.488, 0.968), Vector2(0.488, 0.565), Vector2(0.015, 0.415)],
	[Vector2(0.496, 0.950), Vector2(0.982, 0.950), Vector2(0.982, 0.415), Vector2(0.496, 0.565)],
]
const PRISMGUM_CELL := Rect2(0.038, 0.010, 0.923, 0.942)
const IRIDLILY_CELL := Rect2(0.028, 0.020, 0.944, 0.940)
const IRISFERN_CELLS := [
	Rect2(0.033, 0.021, 0.295, 0.311), Rect2(0.341, 0.025, 0.324, 0.307), Rect2(0.666, 0.029, 0.304, 0.294),
	Rect2(0.020, 0.333, 0.312, 0.332), Rect2(0.333, 0.333, 0.332, 0.332), Rect2(0.666, 0.333, 0.313, 0.332),
	Rect2(0.026, 0.666, 0.306, 0.309), Rect2(0.333, 0.666, 0.332, 0.312), Rect2(0.666, 0.666, 0.312, 0.311),
]
const JUNIPER_CELLS := [
	Rect2(0.331, 0.017, 0.336, 0.312),
	Rect2(0.664, 0.331, 0.315, 0.336),
	Rect2(0.331, 0.664, 0.321, 0.317),
]
const SILVER_ROSETTE_CELLS := [
	Rect2(0.148, 0.022, 0.085, 0.303),
	Rect2(0.456, 0.349, 0.086, 0.297),
	Rect2(0.447, 0.682, 0.101, 0.288),
]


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


static func _pack_parts(pairs: Array) -> Array:
	var out: Array = []
	for p_v: Variant in pairs:
		var p: Array = p_v
		var m := p[0] as ArrayMesh
		if m != null:
			out.append({"mesh": m, "opal_mat": str(p[1]), "use_colors": false})
	return out


static func _ortho_frame(dir: Vector3) -> Array:
	var d := dir.normalized()
	var ref := Vector3.RIGHT if absf(d.x) < 0.82 else Vector3.BACK
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	return [e1, e2, d]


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
			e1 = (_ortho_frame(tan_v)[0] as Vector3) if e1.length_squared() < 1e-6 else e1.normalized()
			e2 = tan_v.cross(e1).normalized()
		var t := float(r) / float(maxi(1, n_rings - 1))
		var rad := float(rads[r])
		var col: Color = cols[r]
		var stiff := lerpf(stiff0, stiff1, t * t)
		for s in (segs + 1):
			var u := float(s) / float(segs)
			var a := u * TAU
			var ca := cos(a)
			var sa := sin(a)
			var fl := 1.0 + (flute_amp * cos(a * float(flute_n)) if flute_n > 0 else 0.0)
			var dir := (e1 * ca + e2 * sa).normalized()
			V.append(p + dir * (rad * fl))
			N.append(dir)
			UV0.append(Vector2(u * uv_u_rep, arc * uv_v_per_m))
			UV2.append(Vector2(stiff, phase))
			C.append(col)
	var stride := segs + 1
	for r in (n_rings - 1):
		var r0 := base + r * stride
		var r1 := base + (r + 1) * stride
		for s in segs:
			var i00 := r0 + s
			var i10 := r0 + s + 1
			var i01 := r1 + s
			var i11 := r1 + s + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			_tri(B, i00, i10, i11, n_avg)
			_tri(B, i00, i11, i01, n_avg)
	if cap_tip and float(rads[n_rings - 1]) > 0.008:
		var tip_p: Vector3 = pts[n_rings - 1]
		var tip_dir := (tip_p - (pts[n_rings - 2] as Vector3)).normalized()
		var c_idx := V.size()
		V.append(tip_p + tip_dir * (float(rads[n_rings - 1]) * 0.45))
		N.append(tip_dir)
		UV0.append(Vector2(0.5, arc * uv_v_per_m))
		UV2.append(Vector2(stiff1, phase))
		C.append(cols[n_rings - 1])
		var rl := base + (n_rings - 1) * stride
		for s in segs:
			_tri(B, c_idx, rl + s, rl + s + 1, tip_dir)


static func _add_lathe_shell(B: Dictionary, center: Vector3, up_dir: Vector3, prof: Array,
		segs: int, pleat_n: int, pleat_amp: float, stiff: float, phase: float, uv_scale := 1.4) -> void:
	var n_rings := prof.size()
	if n_rings < 2:
		return
	var fr := _ortho_frame(up_dir)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var e3: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for r in n_rings:
		var pr: Array = prof[r]
		var rad := float(pr[0])
		var yy := float(pr[1])
		var col: Color = pr[2]
		var t_r := float(r) / float(n_rings - 1)
		var dr_dy := 0.0
		if r < n_rings - 1:
			dr_dy = float((prof[r + 1] as Array)[0]) - rad
		var dy_step := float((prof[mini(r + 1, n_rings - 1)] as Array)[1]) - float((prof[maxi(r - 1, 0)] as Array)[1])
		for s in (segs + 1):
			var u := float(s) / float(segs)
			var a := u * TAU
			var ca := cos(a)
			var sa := sin(a)
			var pl := (pleat_amp * sin(a * float(pleat_n)) * t_r) if pleat_n > 0 else 0.0
			var r_eff := maxf(0.001, rad * (1.0 + pl * 0.38))
			var y_eff := yy + pl * rad * 0.14
			var r_vec := e1 * ca + e2 * sa
			var p := center + r_vec * r_eff + e3 * y_eff
			var n_out := (e3 * absf(dr_dy) + r_vec * maxf(0.25, absf(dy_step) + 0.18)).normalized()
			if dy_step < -0.05 and rad < float((prof[maxi(r - 1, 0)] as Array)[0]):
				n_out = (-e3 * 0.55 + r_vec * 0.84).normalized()
			V.append(p)
			N.append(n_out)
			UV0.append(Vector2(0.5 + ca * t_r * 0.5 * uv_scale, 0.5 + sa * t_r * 0.5 * uv_scale))
			UV2.append(Vector2(stiff * (0.55 + 0.45 * t_r), phase))
			C.append(col)
	var stride := segs + 1
	for r in (n_rings - 1):
		var r0 := base + r * stride
		var r1 := base + (r + 1) * stride
		for s in segs:
			var i00 := r0 + s
			var i10 := r0 + s + 1
			var i01 := r1 + s
			var i11 := r1 + s + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			_tri(B, i00, i10, i11, n_avg)
			_tri(B, i00, i11, i01, n_avg)


## 5-vertex 3D dome-cambered leaf spray supporting arbitrary zero-bleed 4-corner trapezoid UV quads [bl, br, tr, tl].
static func _add_cambered_quad_uv4(B: Dictionary, stem_p: Vector3, out_dir: Vector3, up_hint: Vector3,
		w: float, len_l: float, camber: float, uv4: Array, col_base: Color, col_tip: Color) -> void:
	var fwd := out_dir.normalized()
	var side := up_hint.cross(fwd)
	side = (_ortho_frame(fwd)[0] as Vector3) if side.length_squared() < 1e-6 else side.normalized()
	var n_up := fwd.cross(side).normalized()
	if n_up.y < 0.0:
		n_up = -n_up
		side = -side
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var hw := w * 0.5
	var p_ctr := stem_p + fwd * (len_l * 0.52) + n_up * camber
	var p0 := stem_p - side * hw
	var p1 := stem_p + side * hw
	var p2 := stem_p + fwd * len_l + side * hw - n_up * (camber * 0.35)
	var p3 := stem_p + fwd * len_l - side * hw - n_up * (camber * 0.35)
	var uv_bl: Vector2 = uv4[0]
	var uv_br: Vector2 = uv4[1]
	var uv_tr: Vector2 = uv4[2]
	var uv_tl: Vector2 = uv4[3]
	var uv_mid := (uv_bl + uv_br + uv_tr + uv_tl) * 0.25
	V.append_array([p_ctr, p0, p1, p2, p3])
	N.append_array([
		n_up,
		(n_up * 0.78 - side * 0.34 - fwd * 0.24).normalized(),
		(n_up * 0.78 + side * 0.34 - fwd * 0.24).normalized(),
		(n_up * 0.74 + side * 0.34 + fwd * 0.34).normalized(),
		(n_up * 0.74 - side * 0.34 + fwd * 0.34).normalized(),
	])
	UV0.append_array([uv_mid, uv_bl, uv_br, uv_tr, uv_tl])
	var col_mid := col_base.lerp(col_tip, 0.52)
	C.append_array([col_mid, col_base, col_base, col_tip, col_tip])
	_tri(B, base, base + 1, base + 2, n_up)
	_tri(B, base, base + 2, base + 3, n_up)
	_tri(B, base, base + 3, base + 4, n_up)
	_tri(B, base, base + 4, base + 1, n_up)


static func _add_cambered_spray(B: Dictionary, stem_p: Vector3, out_dir: Vector3, up_hint: Vector3,
		w: float, len_l: float, camber: float, rc: Rect2, col_base: Color, col_tip: Color, stem_at_top := false) -> void:
	var x0 := rc.position.x
	var y0 := rc.position.y
	var x1 := rc.position.x + rc.size.x
	var y1 := rc.position.y + rc.size.y
	var uv4 := [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)] if stem_at_top else [
		Vector2(x0, y1), Vector2(x1, y1), Vector2(x1, y0), Vector2(x0, y0)
	]
	_add_cambered_quad_uv4(B, stem_p, out_dir, up_hint, w, len_l, camber, uv4, col_base, col_tip)


static func _add_cup_whorl(B: Dictionary, ctr: Vector3, up_dir: Vector3, rad: float, lift: float,
		n_sides: int, phase: float, rc: Rect2, col_heart: Color, col_rim: Color) -> void:
	var fr := _ortho_frame(up_dir)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var e3: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	V.append(ctr)
	N.append(e3)
	UV0.append(rc.position + rc.size * 0.5)
	C.append(col_heart)
	for k in n_sides:
		var a := phase + float(k) * TAU / float(n_sides)
		var ca := cos(a)
		var sa := sin(a)
		var dir := e1 * ca + e2 * sa
		var wave := 0.88 + 0.24 * float(k & 1)
		V.append(ctr + dir * rad + e3 * (lift * wave))
		N.append((e3 * 0.80 + dir * 0.36).normalized())
		UV0.append(rc.position + rc.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
		C.append(col_rim)
	for k in n_sides:
		_tri(B, base, base + 1 + k, base + 1 + ((k + 1) % n_sides), e3)


# ==============================================================================
# 1. ARBORESCENT & ARCHITECTURAL OPAL VALLEY SPECIES (ALL 5 GROWTH STAGES: 0..4)
# ==============================================================================

## Species 1: Photonic Opal-Bark Canopy Tree (`opalbark_hero`, stages 0..4).
## Fluted boulder-opal & peeling prism-gum bole supporting 3D dome-cambered `card.leaf.photonic` rosettes.
static func _build_opalbark_hero(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2026901 + variant * 103 + stage_idx * 37
	var bark_b := _new_buf()
	var leaf_b := _new_buf()
	var bloom_b := _new_buf()
	var segs_t := 10 if is_hero else 6
	var c_foot := Color(0.24, 0.25, 0.34, 1.0)
	var c_mid := Color(0.58, 0.64, 0.78, 1.0)
	var c_top := Color(0.76, 0.72, 0.86, 1.0)
	var c_lf_in := Color(0.76, 0.98, 0.94, 1.0)
	var c_lf_out := Color(1.06, 0.92, 1.12, 1.0)

	if stage_idx == 0:
		var h0 := 0.82
		_add_tube(bark_b, [Vector3(0, -0.05, 0), Vector3(0.02, h0 * 0.5, 0.01), Vector3(0.04, h0, 0.02)],
			[0.05, 0.036, 0.022], [c_foot, c_mid, c_top], 6, 1.0, 0.9, 0.0, 0.25, 0.2)
		for k in 4:
			var a := float(k) * TAU / 4.0 + 0.3
			var dir := Vector3(cos(a) * 0.84, 0.44, sin(a) * 0.84).normalized()
			_add_cambered_quad_uv4(leaf_b, Vector3(0.03, h0 * (0.62 + 0.10 * float(k)), 0.01), dir, Vector3.UP,
				0.52, 0.58, 0.09, PHOTONIC_QUADS[k % 3], c_lf_in, c_lf_out)
		return {"H": 1.15, "crown_r": 0.65, "stage": "seedling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_opal_matrix"], [_commit_mesh(leaf_b, false), "card_photonic_leaf"]])}

	if stage_idx == 1:
		var h1 := 2.75
		_add_tube(bark_b, [Vector3(0, -0.10, 0), Vector3(0.05, h1 * 0.52, -0.02), Vector3(0.10, h1 * 0.86, 0.03)],
			[0.13, 0.095, 0.062], [c_foot, c_mid, c_top], 8, 1.2, 0.65, 0.0, 0.35, 0.4, 5, 0.08)
		for b in 3:
			var ab := float(b) * TAU / 3.0 + 0.4
			var base_p := Vector3(0.08, h1 * (0.66 + 0.08 * float(b)), 0.02)
			var tip_p := base_p + Vector3(cos(ab) * 0.85, 0.72, sin(ab) * 0.85)
			_add_tube(bark_b, [base_p, 0.5 * (base_p + tip_p) + Vector3(0, 0.14, 0), tip_p],
				[0.055, 0.038, 0.022], [c_mid, c_top, c_top], 6, 1.0, 0.8, 0.25, 0.65, 0.4 + float(b))
			for s in 3:
				var as2 := ab + (float(s) - 1.0) * 0.78
				var dir2 := Vector3(cos(as2) * 0.86, 0.34, sin(as2) * 0.86).normalized()
				_add_cambered_quad_uv4(leaf_b, tip_p - dir2 * 0.12, dir2, Vector3.UP,
					0.88, 0.96, 0.15, PHOTONIC_QUADS[(b + s) % 3], c_lf_in, c_lf_out)
		return {"H": 3.6, "crown_r": 1.65, "stage": "sapling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_opal_matrix"], [_commit_mesh(leaf_b, false), "card_photonic_leaf"]])}

	var H := 5.9 if stage_idx == 2 else (9.6 if stage_idx == 3 else 12.6)
	var spread_k := 0.66 if stage_idx == 2 else (1.0 if stage_idx == 3 else 1.28)
	var r_bole := 0.23 if stage_idx == 2 else (0.42 if stage_idx == 3 else 0.68)
	var n_boughs := 4 if stage_idx == 2 else (6 if stage_idx == 3 else 8)
	var fork_y := H * (0.56 if stage_idx == 2 else (0.46 if stage_idx == 3 else 0.38))

	_add_tube(bark_b, [
		Vector3(0, -0.22, 0),
		Vector3(0.08, fork_y * 0.35, -0.05),
		Vector3(-0.06, fork_y * 0.72, 0.08),
		Vector3(0.04, fork_y, 0.02),
	], [r_bole * 1.42, r_bole * 1.04, r_bole * 0.86, r_bole * 0.74],
		[c_foot, c_mid, c_mid, c_top], segs_t, 1.8, 0.36, 0.0, 0.22, 0.5, 7, 0.12 if stage_idx >= 3 else 0.07)

	# Fluted opal-veined root buttresses on mature & veteran trees
	var n_roots := 0 if stage_idx == 2 else (4 if stage_idx == 3 else 6)
	for ri in n_roots:
		var ar := float(ri) * TAU / float(n_roots) + 0.32
		var rr := r_bole * (2.2 if stage_idx == 3 else 2.8)
		_add_tube(bark_b, [
			Vector3(cos(ar) * rr, -0.28, sin(ar) * rr),
			Vector3(cos(ar) * rr * 0.52, 0.42, sin(ar) * rr * 0.52),
			Vector3(cos(ar) * r_bole * 0.62, 1.35 if stage_idx == 3 else 1.95, sin(ar) * r_bole * 0.62),
		], [r_bole * 0.34, r_bole * 0.40, r_bole * 0.22], [c_foot, c_mid, c_mid], 6, 1.0, 0.6, 0.0, 0.05, float(ri))

	for bi in n_boughs:
		var hb := KRand.mix32(h_seed + bi * 53)
		var az := float(bi) * TAU / float(n_boughs) + (KRand.unit(hb) - 0.5) * 0.42
		var tier_t := float(bi % 3) / 2.0
		var reach := (1.9 + 1.5 * tier_t) * spread_k * (H / 9.6)
		var top_y := fork_y + (H - fork_y) * lerpf(0.54, 1.0, 1.0 - tier_t * 0.45)
		var p0 := Vector3(0.04, fork_y * lerpf(0.84, 1.0, float(bi) / float(n_boughs)), 0.02)
		var p2 := Vector3(cos(az) * reach, top_y, sin(az) * reach)
		var p1 := p0.lerp(p2, 0.52) + Vector3(-sin(az) * 0.35, 0.65, cos(az) * 0.35)
		_add_tube(bark_b, [p0, p1, p2], [r_bole * 0.46, r_bole * 0.30, r_bole * 0.14],
			[c_mid, c_top, c_top], maxi(5, segs_t - 2), 1.2, 0.48, 0.22, 0.78, float(bi) * 0.8)

		var n_sprays := (5 if is_hero else 3) if stage_idx >= 3 else (4 if is_hero else 3)
		for si in n_sprays:
			var as_i := az + float(si) * TAU / float(n_sprays) + 0.25
			var tilt := lerpf(0.18, 0.46, float(si % 2))
			var dir_s := Vector3(cos(as_i) * cos(tilt), sin(tilt), sin(as_i) * cos(tilt)).normalized()
			var sp_w := (1.55 if stage_idx < 4 else 1.82) * (1.12 if not is_hero else 1.0)
			_add_cambered_quad_uv4(leaf_b, p2 - dir_s * 0.28 + Vector3(0, 0.12 * float(si % 2), 0), dir_s, Vector3.UP,
				sp_w, sp_w * 1.08, 0.24, PHOTONIC_QUADS[(bi + si) % 3], c_lf_in, c_lf_out)
		if stage_idx >= 3 and (is_hero or bi % 2 == 0):
			_add_cup_whorl(bloom_b, p2 + Vector3(0, 0.22, 0), Vector3.UP, 0.42, 0.18, 6, az, IRIDLILY_CELL,
				Color(1.16, 0.92, 0.54, 1.0), Color(0.84, 1.08, 1.18, 1.0))

	var sname := "juvenile" if stage_idx == 2 else ("mature" if stage_idx == 3 else "veteran")
	return {
		"H": H + 0.9,
		"crown_r": 3.8 * spread_k * (H / 9.6) + 0.9,
		"stage": sname,
		"parts": _pack_parts([
			[_commit_mesh(bark_b, true), "bark_opal_matrix" if variant == 0 else "bark_prism_peel"],
			[_commit_mesh(leaf_b, false), "card_photonic_leaf"],
			[_commit_mesh(bloom_b, false), "card_irid_lily"],
		]),
	}


## Species 2: Cataract Nacre-Fan & Fire-Opal Canopy Tree (`nacrepagoda`, stages 0..4).
## Multi-tier translucent `shell.nacre` mother-of-pearl parasol domes draped in `card.prismgum` silica curtains & fire-opal bells.
static func _build_nacrepagoda(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027101 + variant * 89 + stage_idx * 41
	var bark_b := _new_buf()
	var nacre_b := _new_buf()
	var curtain_b := _new_buf()
	var segs_c := 22 if is_hero else 14
	var c_stem0 := Color(0.46, 0.42, 0.52, 1.0)
	var c_stem1 := Color(0.76, 0.72, 0.82, 1.0)
	var c_cap_apex := Color(1.12, 0.92, 0.78, 1.0)
	var c_cap_mid := Color(0.94, 0.96, 1.12, 1.0)
	var c_cap_rim := Color(0.72, 1.08, 1.10, 1.0)
	var c_curt0 := Color(0.68, 1.06, 1.00, 1.0)
	var c_curt1 := Color(1.04, 0.78, 1.14, 1.0)

	if stage_idx == 0:
		var h0 := 0.78
		_add_tube(bark_b, [Vector3(0, -0.05, 0), Vector3(0.02, h0 * 0.5, 0), Vector3(0.03, h0, 0.01)],
			[0.048, 0.034, 0.024], [c_stem0, c_stem1, c_stem1], 6, 1.0, 0.9, 0.0, 0.3, 0.3)
		_add_lathe_shell(nacre_b, Vector3(0.03, h0, 0.01), Vector3.UP, [
			[0.01, 0.16, c_cap_apex], [0.22, 0.10, c_cap_mid], [0.46, -0.04, c_cap_rim],
		], 14, 10, 0.08, 0.35, 0.3)
		return {"H": 1.0, "crown_r": 0.52, "stage": "seedling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_prism_peel"], [_commit_mesh(nacre_b, true), "silk_nacre"]])}

	if stage_idx == 1:
		var h1 := 2.45
		_add_tube(bark_b, [Vector3(0, -0.08, 0), Vector3(0.06, h1 * 0.52, -0.03), Vector3(0.10, h1, 0.02)],
			[0.10, 0.072, 0.044], [c_stem0, c_stem1, c_stem1], 8, 1.2, 0.7, 0.0, 0.45, 0.5)
		for ti in 2:
			var ty := h1 * (0.64 + 0.36 * float(ti))
			var tr := 1.02 - 0.24 * float(ti)
			var tp := Vector3(0.06 + 0.04 * float(ti), ty, 0.02 * float(ti))
			_add_lathe_shell(nacre_b, tp, Vector3.UP, [
				[0.01, 0.22, c_cap_apex], [tr * 0.46, 0.15, c_cap_mid], [tr * 0.86, 0.02, c_cap_mid], [tr, -0.08, c_cap_rim],
			], 16, 12, 0.08, 0.48, 0.5 + float(ti))
			for ci in 3:
				var ac := float(ci) * TAU / 3.0 + float(ti) * 0.9
				var r_in := Vector3(cos(ac), 0.0, sin(ac))
				_add_cambered_spray(curtain_b, tp + r_in * (tr * 0.74), (Vector3.DOWN * 0.88 + r_in * 0.32).normalized(), r_in,
					0.62, 0.86, 0.08, PRISMGUM_CELL, c_curt0, c_curt1, true)
		return {"H": 2.9, "crown_r": 1.2, "stage": "sapling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_prism_peel"], [_commit_mesh(nacre_b, true), "silk_nacre"], [_commit_mesh(curtain_b, false), "card_prismgum_curtain"]])}

	var H := 5.2 if stage_idx == 2 else (8.4 if stage_idx == 3 else 11.2)
	var n_stems := 1 if stage_idx == 2 else (2 if stage_idx == 3 else 3)
	var decks_per_stem := 3 if stage_idx == 2 else (3 if stage_idx == 3 else 4)
	var r_cap_scale := 0.72 if stage_idx == 2 else (1.0 if stage_idx == 3 else 1.24)

	for st_i in n_stems:
		var hs := KRand.mix32(h_seed + st_i * 67)
		var az_s := float(st_i) * TAU / float(maxi(1, n_stems)) + 0.4
		var lean := 0.0 if n_stems == 1 else (0.55 + 0.38 * float(st_i))
		var h_st := H * (1.0 if st_i == 0 else lerpf(0.68, 0.86, KRand.unit(hs)))
		var p_top := Vector3(cos(az_s) * lean, h_st, sin(az_s) * lean)
		var p_mid := Vector3(cos(az_s) * lean * 0.44 - sin(az_s) * 0.22, h_st * 0.52, sin(az_s) * lean * 0.44 + cos(az_s) * 0.22)
		var rb := (0.16 if stage_idx == 2 else (0.24 if stage_idx == 3 else 0.34)) * (1.0 if st_i == 0 else 0.76)
		_add_tube(bark_b, [Vector3(cos(az_s) * 0.14, -0.18, sin(az_s) * 0.14), p_mid, p_top],
			[rb * 1.25, rb * 0.76, rb * 0.42], [c_stem0, c_stem1, c_stem1], 8 if is_hero else 6, 1.4, 0.45, 0.0, 0.65, float(st_i) * 1.1, 6, 0.08)

		for di in decks_per_stem:
			var fd := float(di + 1) / float(decks_per_stem)
			var dp := Vector3(0, -0.1, 0).lerp(p_top, 0.44 + 0.56 * fd)
			var dr := lerpf(2.25, 1.35, fd) * r_cap_scale
			var tilt_u := (Vector3.UP + Vector3(cos(az_s + float(di)), 0.0, sin(az_s + float(di))) * 0.10).normalized()
			_add_lathe_shell(nacre_b, dp, tilt_u, [
				[0.02, dr * 0.22, c_cap_apex],
				[dr * 0.38, dr * 0.17, c_cap_mid],
				[dr * 0.78, dr * 0.04, c_cap_mid],
				[dr, -dr * 0.08, c_cap_rim],
			], segs_c, 16, 0.08, 0.62, float(st_i * 3 + di))
			# Hanging fiber-optic silica curtains & fire-opal bell drops around parasol rim
			var n_curt := (5 if is_hero else 3) if stage_idx >= 3 else 3
			for ci in n_curt:
				var ac2 := float(ci) * TAU / float(n_curt) + float(di) * 0.72
				var r_dir := Vector3(cos(ac2), 0.0, sin(ac2))
				var rim_p := dp + r_dir * (dr * 0.80) - Vector3(0, dr * 0.04, 0)
				_add_cambered_spray(curtain_b, rim_p, (Vector3.DOWN * 0.90 + r_dir * 0.26).normalized(), r_dir,
					dr * 0.52, dr * 0.82, 0.10, PRISMGUM_CELL, c_curt0, c_curt1, true)
				if is_hero and (ci % 2 == 0):
					_add_lathe_shell(nacre_b, rim_p - Vector3(0, 0.12, 0), Vector3.DOWN, [
						[0.01, 0.0, Color(1.20, 0.72, 0.32, 1.0)],
						[0.14, 0.16, Color(1.16, 0.48, 0.62, 1.0)],
						[0.20, 0.34, Color(0.76, 1.08, 1.16, 1.0)],
					], 8, 6, 0.08, 0.82, float(ci))

	var sname2 := "juvenile" if stage_idx == 2 else ("mature" if stage_idx == 3 else "veteran")
	return {
		"H": H + 0.6,
		"crown_r": 2.6 * r_cap_scale + 0.8,
		"stage": sname2,
		"parts": _pack_parts([
			[_commit_mesh(bark_b, true), "bark_prism_peel"],
			[_commit_mesh(nacre_b, true), "silk_nacre"],
			[_commit_mesh(curtain_b, false), "card_prismgum_curtain"],
		]),
	}


## Species 3: Boiling-Sinter Harlequin Organ-Tree (`sintercandelabra`, stages 0..4).
## Hydrothermal 25..68 °C thin-crust sinter & geyserite dam extreme: fluted mineral candelabra columns & harlequin water-catching chalices.
static func _build_sintercandelabra(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027303 + variant * 73 + stage_idx * 29
	var col_b := _new_buf()
	var cup_b := _new_buf()
	var bloom_b := _new_buf()
	var c_base := Color(0.82, 0.80, 0.76, 1.0)
	var c_col := Color(0.94, 0.88, 0.84, 1.0)
	var c_cup_in := Color(0.46, 1.12, 1.08, 1.0)
	var c_cup_mid := Color(1.06, 0.72, 1.14, 1.0)
	var c_cup_rim := Color(1.16, 0.86, 0.56, 1.0)

	if stage_idx == 0:
		var h0 := 0.66
		_add_tube(col_b, [Vector3(0, -0.05, 0), Vector3(0, h0 * 0.5, 0), Vector3(0.01, h0, 0)],
			[0.11, 0.085, 0.065], [c_base, c_col, c_col], 8, 1.0, 0.9, 0.0, 0.15, 0.1, 6, 0.12)
		_add_lathe_shell(cup_b, Vector3(0.01, h0, 0), Vector3.UP, [
			[0.04, -0.04, c_cup_in], [0.20, 0.02, c_cup_mid], [0.34, 0.14, c_cup_rim],
		], 14, 8, 0.07, 0.22, 0.2)
		return {"H": 0.85, "crown_r": 0.42, "stage": "seedling", "parts": _pack_parts([[_commit_mesh(col_b, true), "bark_opaline_sinter"], [_commit_mesh(cup_b, true), "bark_ammolite"]])}

	if stage_idx == 1:
		var h1 := 1.85
		_add_tube(col_b, [Vector3(0, -0.08, 0), Vector3(0, h1 * 0.45, 0)],
			[0.19, 0.14], [c_base, c_col], 8, 1.2, 0.7, 0.0, 0.15, 0.2, 6, 0.12)
		for ai in 2:
			var aa := float(ai) * PI + 0.35
			var tp := Vector3(cos(aa) * 0.46, h1 * (0.86 + 0.14 * float(ai)), sin(aa) * 0.46)
			_add_tube(col_b, [Vector3(0, h1 * 0.42, 0), Vector3(cos(aa) * 0.28, h1 * 0.66, sin(aa) * 0.28), tp],
				[0.11, 0.088, 0.072], [c_col, c_col, c_col], 8, 1.0, 0.8, 0.15, 0.38, float(ai), 6, 0.10)
			_add_lathe_shell(cup_b, tp, Vector3.UP, [
				[0.05, -0.05, c_cup_in], [0.28, 0.03, c_cup_mid], [0.52, 0.18, c_cup_rim],
			], 16, 10, 0.07, 0.42, float(ai))
		return {"H": 2.2, "crown_r": 1.05, "stage": "sapling", "parts": _pack_parts([[_commit_mesh(col_b, true), "bark_opaline_sinter"], [_commit_mesh(cup_b, true), "bark_ammolite"]])}

	var H := 3.6 if stage_idx == 2 else (5.8 if stage_idx == 3 else 8.0)
	var n_arms := 3 if stage_idx == 2 else (5 if stage_idx == 3 else 7)
	var r_plinth := 0.26 if stage_idx == 2 else (0.44 if stage_idx == 3 else 0.66)
	var segs_cup := 20 if is_hero else 12

	# Swollen fluted opaline-sinter basal caudex plinth
	_add_tube(col_b, [
		Vector3(0, -0.18, 0),
		Vector3(0, H * 0.16, 0),
		Vector3(0, H * 0.34, 0),
	], [r_plinth * 1.32, r_plinth * 1.12, r_plinth * 0.82], [c_base, c_col, c_col], 10 if is_hero else 8, 1.6, 0.5, 0.0, 0.12, 0.4, 8, 0.14)

	for i in n_arms:
		var hi := KRand.mix32(h_seed + i * 47)
		var az := float(i) * TAU / float(n_arms) + (KRand.unit(hi) - 0.5) * 0.28
		var ring_k := 0.56 if (stage_idx == 4 and i < 2) else 1.0
		var reach := H * (0.18 if stage_idx == 2 else (0.28 if stage_idx == 3 else 0.36)) * ring_k
		var arm_y := H * lerpf(0.74, 1.0, float((i * 2) % n_arms) / float(n_arms))
		var p0 := Vector3(cos(az) * r_plinth * 0.35, H * 0.30, sin(az) * r_plinth * 0.35)
		var p1 := Vector3(cos(az) * reach * 0.88, H * 0.54, sin(az) * reach * 0.88)
		var p2 := Vector3(cos(az) * reach, arm_y, sin(az) * reach)
		var ra := r_plinth * 0.38
		_add_tube(col_b, [p0, p1, p2], [ra * 1.15, ra * 0.88, ra * 0.72], [c_col, c_col, c_col],
			8 if is_hero else 6, 1.1, 0.55, 0.12, 0.45, float(i) * 0.7, 6, 0.11)
		var cr := H * (0.19 if stage_idx == 2 else 0.23) * lerpf(0.86, 1.15, KRand.unit(KRand.mix32(hi + 3)))
		_add_lathe_shell(cup_b, p2, Vector3.UP, [
			[0.05, -0.06, c_cup_in],
			[cr * 0.46, -0.01, c_cup_in.lerp(c_cup_mid, 0.5)],
			[cr * 0.84, cr * 0.14, c_cup_mid],
			[cr, cr * 0.26, c_cup_rim],
		], segs_cup, 12, 0.07, 0.48, float(i))
		if is_hero or (i % 2 == 0):
			_add_cup_whorl(bloom_b, p2 + Vector3(0, cr * 0.16, 0), Vector3.UP, cr * 0.56, cr * 0.24, 6, az, IRIDLILY_CELL,
				Color(1.22, 0.90, 0.46, 1.0), Color(0.62, 1.14, 1.16, 1.0))

	var sname3 := "juvenile" if stage_idx == 2 else ("mature" if stage_idx == 3 else "veteran")
	return {
		"H": H + 0.5,
		"crown_r": H * 0.42 + 0.7,
		"stage": sname3,
		"parts": _pack_parts([
			[_commit_mesh(col_b, true), "bark_opaline_sinter"],
			[_commit_mesh(cup_b, true), "bark_ammolite"],
			[_commit_mesh(bloom_b, false), "card_irid_lily"],
		]),
	}


## Species 4: Prism-Ice Hyalite Pagoda (`cryospire`, stages 0..4).
## Cold `glacier` (-2 °C ET/EF) moraine & `upperbed` (+8 °C Dfc) subalpine extreme: translucent glasshouse bract pagoda over frosted rosette.
static func _build_cryospire(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027507 + variant * 61 + stage_idx * 31
	var bract_b := _new_buf()
	var cush_b := _new_buf()
	var ros_b := _new_buf()
	var segs_b := 18 if is_hero else 12
	var c_ice_top := Color(0.36, 0.78, 0.94, 1.0)
	var c_ice_mid := Color(0.58, 0.48, 0.88, 1.0)
	var c_ice_glow := Color(0.88, 0.62, 0.46, 1.0)
	var c_cush := Color(0.58, 0.76, 0.84, 1.0)

	# Helper to add one spire column (central pagoda + daughter spires on veterans)
	var add_spire := func(ctr: Vector3, h_sp: float, r_sp: float, n_tiers: int, ph_s: float) -> void:
		# Basal frosted silica cushion hummock + radial silver rosettes
		_add_lathe_shell(cush_b, ctr, Vector3.UP, [
			[0.02, r_sp * 0.34, c_cush],
			[r_sp * 0.62, r_sp * 0.26, c_cush],
			[r_sp * 1.06, r_sp * 0.06, c_cush * 0.85],
			[r_sp * 1.16, -0.08, c_cush * 0.72],
		], 14, 9, 0.08, 0.08, ph_s)
		var n_ros := 7 if is_hero else 5
		for ri in n_ros:
			var ar := float(ri) * TAU / float(n_ros) + ph_s
			var dir_r := Vector3(cos(ar) * 0.92, 0.24, sin(ar) * 0.92).normalized()
			_add_cambered_spray(ros_b, ctr + Vector3(cos(ar) * r_sp * 0.32, r_sp * 0.16, sin(ar) * r_sp * 0.32),
				dir_r, Vector3.UP, r_sp * 0.56, r_sp * 0.88, 0.08, SILVER_ROSETTE_CELLS[ri % 3],
				Color(0.84, 0.98, 1.06, 1.0), Color(1.06, 0.92, 1.16, 1.0))
		# Warm internal thermal core column
		_add_tube(cush_b, [ctr + Vector3(0, 0.05, 0), ctr + Vector3(0, h_sp * 0.90, 0)],
			[r_sp * 0.22, r_sp * 0.07], [c_ice_glow, c_ice_mid], 8, 1.0, 0.8, 0.04, 0.42, ph_s)
		# Overlapping translucent glasshouse hyalite bract bells
		for ti in n_tiers:
			var ft := 0.0 if n_tiers <= 1 else float(ti) / float(n_tiers - 1)
			var ty := h_sp * lerpf(0.18, 0.86, ft)
			var tr := r_sp * lerpf(0.95, 0.34, ft)
			var th := h_sp * (0.42 / float(maxi(1, n_tiers)) + 0.12)
			var c_top_t := c_ice_glow.lerp(c_ice_top, ft * 0.7)
			var c_rim_t := c_ice_top.lerp(c_ice_mid, 0.45 + 0.45 * sin(ft * PI))
			_add_lathe_shell(bract_b, ctr + Vector3(0, ty, 0), Vector3.UP, [
				[0.02, th * 0.24, c_top_t],
				[tr * 0.48, th * 0.14, c_ice_mid],
				[tr * 0.86, th * 0.20, c_rim_t],
				[tr, th * 0.34, c_ice_top],
			], segs_b, 12, 0.14, 0.28 + 0.32 * ft, ph_s + float(ti) * 0.6)

	if stage_idx == 0:
		add_spire.call(Vector3.ZERO, 0.56, 0.42, 1, 0.2)
		return {"H": 0.68, "crown_r": 0.50, "stage": "seedling", "parts": _pack_parts([[_commit_mesh(cush_b, true), "bark_opaline_sinter"], [_commit_mesh(bract_b, true), "silk_hyalite"], [_commit_mesh(ros_b, false), "card_frost_rosette"]])}
	if stage_idx == 1:
		add_spire.call(Vector3.ZERO, 1.48, 0.62, 3, 0.4)
		return {"H": 1.65, "crown_r": 0.74, "stage": "sapling", "parts": _pack_parts([[_commit_mesh(cush_b, true), "bark_opaline_sinter"], [_commit_mesh(bract_b, true), "silk_hyalite"], [_commit_mesh(ros_b, false), "card_frost_rosette"]])}

	var H := 2.65 if stage_idx == 2 else (4.10 if stage_idx == 3 else 5.25)
	var R := 0.76 if stage_idx == 2 else (1.12 if stage_idx == 3 else 1.36)
	var tiers := 4 if stage_idx == 2 else (6 if stage_idx == 3 else 7)
	add_spire.call(Vector3.ZERO, H, R, tiers, 0.6)
	if stage_idx == 4:
		for di in 3:
			var hd := KRand.mix32(h_seed + di * 43)
			var ad := float(di) * TAU / 3.0 + 0.55
			var off := Vector3(cos(ad) * R * 1.05, 0.0, sin(ad) * R * 1.05)
			add_spire.call(off, H * lerpf(0.42, 0.62, KRand.unit(hd)), R * 0.58, 4, float(di) + 1.2)

	var sname4 := "juvenile" if stage_idx == 2 else ("mature" if stage_idx == 3 else "veteran")
	return {
		"H": H + 0.35,
		"crown_r": R * (2.1 if stage_idx == 4 else 1.25),
		"stage": sname4,
		"parts": _pack_parts([
			[_commit_mesh(cush_b, true), "bark_opaline_sinter"],
			[_commit_mesh(bract_b, true), "silk_hyalite"],
			[_commit_mesh(ros_b, false), "card_frost_rosette"],
		]),
	}


## Species 5: Moraine & Fault-Scarp Opal Bonsai (`prismkrummholz`, stages 0..4).
## Wind-sculpted `rock.opal.matrix` cliff/moraine bonsai with silver deadwood `jin` spires & silica-waxed cyan-violet cloud-pads.
static func _build_prismkrummholz(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var bark_b := _new_buf()
	var pad_b := _new_buf()
	var c_b0 := Color(0.28, 0.28, 0.38, 1.0)
	var c_b1 := Color(0.66, 0.64, 0.78, 1.0)
	var c_jin := Color(0.94, 0.96, 1.04, 1.0)
	var c_pad_in := Color(0.58, 0.94, 0.98, 1.0)
	var c_pad_tip := Color(0.96, 0.84, 1.16, 1.0)

	var add_cloud_pad := func(ctr: Vector3, rad_p: float, seed_p: int) -> void:
		var n_cards := 6 if is_hero else 4
		for k in n_cards:
			var a := float(k) * TAU / float(n_cards) + float(seed_p % 7) * 0.31
			var dir := Vector3(cos(a) * 0.94, 0.16 + 0.10 * float(k & 1), sin(a) * 0.94).normalized()
			_add_cambered_spray(pad_b, ctr - dir * (rad_p * 0.18) + Vector3(0, 0.05 * float(k % 2), 0),
				dir, Vector3.UP, rad_p * 0.95, rad_p * 1.05, rad_p * 0.22, JUNIPER_CELLS[(k + seed_p) % 3], c_pad_in, c_pad_tip)

	if stage_idx == 0:
		_add_tube(bark_b, [Vector3(0, -0.05, 0), Vector3(0.08, 0.22, 0.02), Vector3(0.20, 0.42, 0.05)],
			[0.048, 0.034, 0.020], [c_b0, c_b1, c_b1], 6, 1.0, 0.9, 0.0, 0.2, 0.2)
		add_cloud_pad.call(Vector3(0.20, 0.44, 0.05), 0.38, 1)
		return {"H": 0.58, "crown_r": 0.55, "stage": "seedling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_opal_matrix"], [_commit_mesh(pad_b, false), "card_wind_juniper"]])}

	if stage_idx == 1:
		_add_tube(bark_b, [Vector3(0, -0.08, 0), Vector3(0.24, 0.56, -0.08), Vector3(0.62, 1.12, 0.10)],
			[0.10, 0.074, 0.042], [c_b0, c_b1, c_b1], 7, 1.2, 0.7, 0.0, 0.32, 0.3)
		add_cloud_pad.call(Vector3(0.32, 0.72, -0.06), 0.58, 2)
		add_cloud_pad.call(Vector3(0.64, 1.16, 0.10), 0.68, 5)
		return {"H": 1.38, "crown_r": 1.25, "stage": "sapling", "parts": _pack_parts([[_commit_mesh(bark_b, true), "bark_opal_matrix"], [_commit_mesh(pad_b, false), "card_wind_juniper"]])}

	var H := 2.35 if stage_idx == 2 else (3.65 if stage_idx == 3 else 4.55)
	var drift := 0.85 if stage_idx == 2 else (1.55 if stage_idx == 3 else 2.25)
	var rb := 0.16 if stage_idx == 2 else (0.28 if stage_idx == 3 else 0.44)

	# Contorted wind-swept S-curved trunk
	var p0 := Vector3(0, -0.18, 0)
	var p1 := Vector3(drift * 0.38, H * 0.34, -0.32)
	var p2 := Vector3(-drift * 0.14, H * 0.66, 0.36)
	var p3 := Vector3(drift * 0.78, H * 0.92, 0.12)
	_add_tube(bark_b, [p0, p1, p2, p3], [rb * 1.35, rb * 0.96, rb * 0.68, rb * 0.38],
		[c_b0, c_b1, c_b1, c_b1], 9 if is_hero else 6, 1.5, 0.5, 0.0, 0.36, 0.5, 5, 0.11)

	# Exposed rock-gripping roots
	var n_roots := 2 if stage_idx == 2 else (3 if stage_idx == 3 else 5)
	for ri in n_roots:
		var ar := float(ri) * TAU / float(n_roots) + 0.5
		_add_tube(bark_b, [
			Vector3(cos(ar) * rb * 2.8, -0.26, sin(ar) * rb * 2.8),
			Vector3(cos(ar) * rb * 1.4, 0.18, sin(ar) * rb * 1.4),
			Vector3(cos(ar) * rb * 0.5, 0.62, sin(ar) * rb * 0.5),
		], [rb * 0.26, rb * 0.34, rb * 0.22], [c_b0, c_b1, c_b1], 6, 1.0, 0.7, 0.0, 0.04, float(ri))

	var n_pads := 3 if stage_idx == 2 else (5 if stage_idx == 3 else 7)
	for pi in n_pads:
		var ft := float(pi + 1) / float(n_pads)
		var anchor := p1.lerp(p3, ft)
		var ap := float(pi) * 2.15 + 0.3
		var arm_tip := anchor + Vector3(cos(ap) * (0.65 + 0.55 * ft) + drift * 0.22, 0.25 + 0.18 * float(pi % 2), sin(ap) * (0.65 + 0.45 * ft))
		_add_tube(bark_b, [anchor, 0.5 * (anchor + arm_tip) + Vector3(0, 0.12, 0), arm_tip],
			[rb * 0.38, rb * 0.24, rb * 0.12], [c_b1, c_b1, c_b1], 6, 1.0, 0.7, 0.22, 0.52, float(pi))
		add_cloud_pad.call(arm_tip, lerpf(0.78, 1.18, float(stage_idx - 1) / 3.0) * (0.85 + 0.25 * float(pi % 2)), pi + variant * 3)

	# Veteran bleached silver-opal `jin` deadwood spire
	if stage_idx == 4:
		_add_tube(bark_b, [p2, p2 + Vector3(-0.28, 0.72, 0.22), p2 + Vector3(-0.14, 1.42, 0.38)],
			[rb * 0.34, rb * 0.18, 0.015], [c_b1, c_jin, c_jin], 6, 1.0, 0.8, 0.2, 0.45, 2.1)

	var sname5 := "juvenile" if stage_idx == 2 else ("mature" if stage_idx == 3 else "veteran")
	return {
		"H": H + 0.5,
		"crown_r": drift + 1.8,
		"stage": sname5,
		"parts": _pack_parts([
			[_commit_mesh(bark_b, true), "bark_opal_matrix"],
			[_commit_mesh(pad_b, false), "card_wind_juniper"],
		]),
	}


# ==============================================================================
# 2. OPALINE MULTI-PHASE GROUND-CLUSTER PROTOTYPES (`ug|ov_*`)
# ==============================================================================

static func _build_ov_prismfern(_variant: int) -> Dictionary:
	var fern_b := _new_buf()
	var n_fronds := 11
	for k in n_fronds:
		var a := float(k) * TAU / float(n_fronds) + float(k % 3) * 0.14
		var inner := k >= 7
		var tilt := 0.58 if inner else 0.30
		var dir := Vector3(cos(a) * cos(tilt), sin(tilt), sin(a) * cos(tilt)).normalized()
		var len_f := 0.82 if inner else 1.24
		_add_cambered_spray(fern_b, Vector3(cos(a) * 0.06, 0.02, sin(a) * 0.06), dir, Vector3.UP,
			len_f * 0.76, len_f, 0.22, IRISFERN_CELLS[k % 9],
			Color(0.86, 0.96, 1.08, 1.0), Color(1.12, 0.94, 1.06, 1.0))
	return {"H": 1.15, "crown_r": 1.25, "parts": _pack_parts([[_commit_mesh(fern_b, false), "card_irisfern"]])}


static func _build_ov_nacrelily(_variant: int) -> Dictionary:
	var cup_b := _new_buf()
	var lily_b := _new_buf()
	var spots := [
		[Vector3(0.0, 0.0, 0.0), 1.0, 0.0],
		[Vector3(0.44, 0.0, 0.26), 0.78, 1.4],
		[Vector3(-0.38, 0.0, 0.34), 0.72, 2.9],
		[Vector3(0.12, 0.0, -0.46), 0.64, 4.3],
	]
	for sp_v: Variant in spots:
		var sp: Array = sp_v
		var ctr: Vector3 = sp[0]
		var sc := float(sp[1])
		var ph := float(sp[2])
		var h_c := 0.74 * sc
		_add_lathe_shell(cup_b, ctr, Vector3.UP, [
			[0.10 * sc, -0.05, Color(0.42, 0.78, 0.76, 1.0)],
			[0.14 * sc, h_c * 0.45, Color(0.76, 0.96, 1.04, 1.0)],
			[0.34 * sc, h_c, Color(1.12, 0.84, 0.98, 1.0)],
		], 12, 8, 0.08, 0.35, ph)
		_add_cup_whorl(lily_b, ctr + Vector3(0, h_c * 0.96, 0), Vector3.UP, 0.38 * sc, 0.18 * sc, 6, ph, IRIDLILY_CELL,
			Color(1.22, 0.88, 0.44, 1.0), Color(0.84, 1.06, 1.18, 1.0))
	return {"H": 0.95, "crown_r": 0.92, "parts": _pack_parts([[_commit_mesh(cup_b, true), "silk_nacre"], [_commit_mesh(lily_b, false), "card_irid_lily"]])}


static func _build_ov_hyalitecushion(_variant: int) -> Dictionary:
	var dome_b := _new_buf()
	var bell_b := _new_buf()
	var ros_b := _new_buf()
	var mounds := [
		[Vector3(0.0, 0.0, 0.0), 0.56, 0.28],
		[Vector3(0.46, 0.0, 0.22), 0.40, 0.20],
		[Vector3(-0.38, 0.0, 0.30), 0.36, 0.18],
	]
	var c_m0 := Color(0.74, 0.88, 0.92, 1.0)
	var c_m1 := Color(0.58, 0.76, 0.84, 1.0)
	for mi in mounds.size():
		var m: Array = mounds[mi]
		var ctr: Vector3 = m[0]
		var rx := float(m[1])
		var hy := float(m[2])
		_add_lathe_shell(dome_b, ctr, Vector3.UP, [
			[0.02, hy, c_m0],
			[rx * 0.56, hy * 0.82, c_m0],
			[rx * 0.94, hy * 0.28, c_m1],
			[rx, -0.06, c_m1 * 0.8],
		], 14, 7, 0.06, 0.06, float(mi))
		for ri in 4:
			var ar := float(ri) * TAU / 4.0 + float(mi) * 0.8
			var dir_r := Vector3(cos(ar) * 0.82, 0.52, sin(ar) * 0.82).normalized()
			_add_cambered_spray(ros_b, ctr + Vector3(cos(ar) * rx * 0.42, hy * 0.68, sin(ar) * rx * 0.42),
				dir_r, Vector3.UP, rx * 0.46, rx * 0.58, 0.05, SILVER_ROSETTE_CELLS[(ri + mi) % 3],
				Color(0.86, 1.02, 1.12, 1.0), Color(1.08, 0.90, 1.18, 1.0))
		# Nodding glacial opal-bell rising from each cushion mound
		var stalk_top := ctr + Vector3(0.06, hy + 0.44, 0.02)
		_add_tube(dome_b, [ctr + Vector3(0, hy * 0.7, 0), ctr + Vector3(0.02, hy + 0.26, 0.01), stalk_top],
			[0.022, 0.016, 0.012], [c_m1, c_m0, c_m0], 6, 1.0, 1.0, 0.05, 0.45, float(mi))
		_add_lathe_shell(bell_b, stalk_top, Vector3(0.28, -0.96, 0.08).normalized(), [
			[0.01, 0.0, Color(1.14, 0.92, 0.66, 1.0)],
			[0.09, 0.11, Color(0.84, 0.88, 1.22, 1.0)],
			[0.15, 0.24, Color(0.62, 1.12, 1.24, 1.0)],
		], 10, 6, 0.08, 0.55, float(mi))
	return {
		"H": 0.78,
		"crown_r": 0.95,
		"parts": _pack_parts([
			[_commit_mesh(dome_b, true), "bark_opaline_sinter"],
			[_commit_mesh(bell_b, true), "silk_hyalite"],
			[_commit_mesh(ros_b, false), "card_frost_rosette"],
		]),
	}


# ==============================================================================
# 3. PROTOTYPE REGISTRY & 1K PBR MATERIAL BINDING
# ==============================================================================

static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var n_protos := 0
	var builders := [
		[60, "opalbark_hero", 2, _build_opalbark_hero],
		[61, "nacrepagoda", 1, _build_nacrepagoda],
		[62, "sintercandelabra", 1, _build_sintercandelabra],
		[63, "cryospire", 1, _build_cryospire],
		[64, "prismkrummholz", 1, _build_prismkrummholz],
	]
	for spec_v: Variant in builders:
		var spec: Array = spec_v
		var idx := int(spec[0])
		var sp_name := str(spec[1])
		var n_var := int(spec[2])
		var fn: Callable = spec[3]
		var stg_map := {
			"seedling": [], "sapling": [], "juvenile": [], "mature": [], "veteran": [],
			"juvenile_mid": [], "mature_mid": [], "veteran_mid": [],
		}
		by_species[sp_name] = {"hero": [], "mid": [], "ug": [], "stages": stg_map}
		for vi in n_var:
			for lv in [2, 1]:
				var pkey := "0|%d|%d|%d" % [idx, vi, lv]
				protos[pkey] = fn.call(vi, lv == 2, 3)
				(by_species[sp_name]["hero" if lv == 2 else "mid"] as Array).append(pkey)
				(stg_map["mature" if lv == 2 else "mature_mid"] as Array).append(pkey)
				n_protos += 1
		for stg_pair: Array in [[0, "seedling", "s0"], [1, "sapling", "s1"]]:
			var skey := "0|%d|%s|1" % [idx, str(stg_pair[2])]
			protos[skey] = fn.call(0, true, int(stg_pair[0]))
			(stg_map[str(stg_pair[1])] as Array).append(skey)
			n_protos += 1
		for stg_pair2: Array in [[2, "juvenile", "s2"], [4, "veteran", "s4"]]:
			for lv2 in [2, 1]:
				var skey2 := "0|%d|%s|%d" % [idx, str(stg_pair2[2]), lv2]
				protos[skey2] = fn.call(0, lv2 == 2, int(stg_pair2[0]))
				(stg_map[str(stg_pair2[1]) if lv2 == 2 else (str(stg_pair2[1]) + "_mid")] as Array).append(skey2)
				n_protos += 1

	var ug_builders := [
		["ov_prismfern", _build_ov_prismfern],
		["ov_nacrelily", _build_ov_nacrelily],
		["ov_hyalitecushion", _build_ov_hyalitecushion],
	]
	for u_v: Variant in ug_builders:
		var u: Array = u_v
		var u_name := str(u[0])
		var u_fn: Callable = u[1]
		by_species[u_name] = {"hero": [], "mid": [], "ug": []}
		var pkey_u := "ug|%s|a" % u_name
		protos[pkey_u] = u_fn.call(0)
		(by_species[u_name]["ug"] as Array).append(pkey_u)
		n_protos += 1

	return {
		"protos": n_protos,
		"species": builders.size() + ug_builders.size(),
		"stages": STAGES.size(),
		"ms": Time.get_ticks_msec() - t0,
	}


static func pick_stage_key(by_species: Dictionary, sp_name: String, stage_name: String, use_hero: bool, unit_r: float) -> String:
	if not by_species.has(sp_name):
		return ""
	var rec: Dictionary = by_species[sp_name]
	var stg_map: Dictionary = rec.get("stages", {})
	if stg_map.is_empty():
		var fb: Array = rec.get("hero" if use_hero else "mid", [])
		if fb.is_empty():
			fb = rec.get("hero", [])
		return str(fb[int(unit_r * fb.size()) % fb.size()]) if not fb.is_empty() else ""
	var list_key := stage_name
	if not use_hero and stage_name in ["juvenile", "mature", "veteran"]:
		list_key = stage_name + "_mid"
	var keys: Array = stg_map.get(list_key, [])
	if keys.is_empty():
		keys = stg_map.get(stage_name, [])
	return str(keys[int(unit_r * keys.size()) % keys.size()]) if not keys.is_empty() else ""


static func _tex(path: String, role: String, cache: Dictionary) -> Texture2D:
	var key := path + "|" + role
	if cache.has(key):
		return cache[key]
	if not FileAccess.file_exists(path):
		# (a library set not in this checkout: Git LFS's `git lfs pull --include="core/materials/library/<set>/*"`); the
		# material goes untextured with its has_ flag false, never unset (xa_flora's slot pass read an unset flag as null)
		push_warning("ov_opal_flora: no texture %s" % path)
		cache[key] = null
		return null
	# a Git LFS pointer (the set not pulled) is a small text file where the image should be: named, like a missing one
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh != null and fh.get_length() < 400 and fh.get_buffer(24).get_string_from_ascii().begins_with("version https://git-lfs"):
		push_warning("ov_opal_flora: LFS pointer, not pulled: %s" % path)
		cache[key] = null
		return null
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> int:
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(albedo_p: String, norm_p: String, rough_p: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.05, r_lift := 0.10) -> ShaderMaterial:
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
		var at := _tex(albedo_p, "albedo", tex_cache)
		sm.set_shader_parameter("has_tex", at != null)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
		var nt := _tex(norm_p, "normal", tex_cache)
		sm.set_shader_parameter("has_normal", nt != null)
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt)
			sm.set_shader_parameter("normal_scale", n_scale)
		var rt := _tex(rough_p, "data", tex_cache)
		sm.set_shader_parameter("has_rough", rt != null)
		if rt != null:
			sm.set_shader_parameter("rough_tex", rt)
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
		sm.set_shader_parameter("has_tex", at != null)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
		return sm

	mats["bark_opal_matrix"] = make_bark.call(lib_dir + "rock.opal.matrix/albedo.jpg", lib_dir + "rock.opal.matrix/normal.jpg", lib_dir + "rock.opal.matrix/roughness.png",
		0.0, 1, Vector3(0.96, 1.02, 1.06), Vector3(0.74, 1.14, 1.34), 0.18, 0.036, 1.15, 0.08)
	mats["bark_prism_peel"] = make_bark.call(lib_dir + "bark.prismgum/albedo.jpg", lib_dir + "bark.prismgum/normal.jpg", lib_dir + "bark.prismgum/roughness.png",
		0.0, 1, Vector3(1.02, 0.98, 0.96), Vector3(0.78, 1.12, 1.28), 0.22, 0.042, 1.05, 0.10)
	mats["bark_opaline_sinter"] = make_bark.call(lib_dir + "ground.sinter.opaline/albedo.jpg", lib_dir + "ground.sinter.opaline/normal.jpg", lib_dir + "ground.sinter.opaline/roughness.png",
		0.0, 1, Vector3(1.02, 1.02, 1.00), Vector3(0.80, 1.10, 1.24), 0.30, 0.025, 1.10, 0.08)
	mats["bark_ammolite"] = make_bark.call(lib_dir + "stone.ammolite.opalshell/albedo.jpg", lib_dir + "stone.ammolite.opalshell/normal.jpg", lib_dir + "stone.ammolite.opalshell/roughness.png",
		0.0, 1, Vector3(1.06, 0.96, 0.92), Vector3(0.72, 1.18, 1.28), 0.56, 0.030, 1.05, 0.06)
	mats["silk_nacre"] = make_bark.call(lib_dir + "shell.nacre/albedo.jpg", lib_dir + "shell.nacre/normal.jpg", lib_dir + "shell.nacre/roughness.png",
		0.0, 1, Vector3(1.04, 0.98, 1.02), Vector3(0.76, 1.12, 1.26), 0.78, 0.048, 0.90, 0.05)
	mats["silk_hyalite"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.50, 1, Vector3(0.88, 1.10, 1.18), Vector3(1.18, 0.88, 1.28), 0.86, 0.032, 0.75, 0.05)

	mats["card_photonic_leaf"] = make_fol.call(lib_dir + "card.leaf.photonic/albedo.png", 0.0, 0.30, 0.56, Vector4(0.42, 0.96, 1.18, 0.48), 0.048)
	mats["card_prismgum_curtain"] = make_fol.call(lib_dir + "card.prismgum/albedo.png", 1.85, 0.30, 0.54, Vector4(0.54, 1.08, 1.16, 0.44), 0.062)
	mats["card_irisfern"] = make_fol.call(lib_dir + "card.irisfern/albedo.png", 0.0, 0.30, 0.52, Vector4(0.66, 0.86, 1.22, 0.42), 0.050)
	mats["card_irid_lily"] = make_fol.call(lib_dir + "card.lily.iridescent/albedo.png", 0.0, 0.36, 0.74, Vector4(0.92, 1.08, 1.22, 0.56), 0.044)
	mats["card_frost_rosette"] = make_fol.call(lib_dir + "card.rosette.crownsilver/albedo.png", 2.15, 0.28, 0.62, Vector4(0.68, 1.08, 1.20, 0.48), 0.030)
	mats["card_wind_juniper"] = make_fol.call(lib_dir + "card.juniper/albedo.png", 2.25, 0.30, 0.46, Vector4(0.52, 1.04, 1.18, 0.38), 0.034)

	var bound := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if not pt.has("opal_mat"):
				continue
			var mname := str(pt["opal_mat"])
			if mats.has(mname):
				pt["material"] = mats[mname]
				pt["opal_dressed"] = true
				bound += 1
	return bound
