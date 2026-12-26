extends RefCounted
## CLIMAX ALIEN-YELLOWSTONE HEARTH & HYDROTHERMAL FLORA FOR GODOT (`godot/godshearth/gh_hearth_flora.gd`).
## Synthesises God's Hearth's thermosynthetic Climax Hearth forest & geothermal guild (`biomes/godshearth/PLAN.md` §3–§7,
## `biomes/hearths/PLAN.md` §3–§6) directly onto the 1K PBR material library (`organic.pleat.skin`, `organic.chalicecap`,
## `organic.tube.waxy`, `stone.geyserite`, `surface.cushion`, `card.rosette.hearthring`, `card.ember`,
## `card.reed.brimstone`, `card.flower.bloom.highland`, `card.edelweiss`):
##   1. `caldera_hearth`    (Caldera Dress Hearth — buttressed `organic.chalicecap` limpet foot, fluted silver-jade
##                           `organic.pleat.skin` heat-pipe stalk, golden `organic.tube.waxy` tallow beads, and double-sided
##                           3D cupped quicksilver-jade / copper-veined obsidian lotus-parasol radiator tiers)
##   2. `cathedral_siphon`  (Multi-Pipe Cathedral Organ-Hearth — super-emergent 3–5 pipe braided climax giant up to 20 m
##                           where 25–60 °C thermal discs coalesce into continuous forest)
##   3. `bobbysock_ghost`   (Opalized Bobby-Sock Ghost-Hearth — bleached dead heat-pipe stalks encased at the base in
##                           cauliflower-nodular white & iron-ochre `stone.geyserite` sinter collars)
##   4. `boil_cup`          (Thermosynthetic Boil-Cup Reef Chalice — `40–80 °C` hot-spring & rimstone-terrace lip
##                           vascular convection bowls ringed by flared radiator lip-fans)
##   5. `gh_shadecap`, `gh_brimstone_lily`, `gh_caldera_cushion` (3 multi-phase geothermal & caldera floor cluster species)
##
## Every architectural species (`TREE_SPECIES`) is built across all 5 growth stages (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) with true stage-dependent pipe count, radiator tiering, tallow chandeliers, and sinter encrustation.

const KRand := preload("res://tests/rand/krand.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const TREE_SPECIES := ["caldera_hearth", "cathedral_siphon", "bobbysock_ghost", "boil_cup"]
const UG_SPECIES := ["gh_shadecap", "gh_brimstone_lily", "gh_caldera_cushion"]

const HEARTHRING_CELL := Rect2(0.34, 0.34, 0.32, 0.32)
const EMBER_CELL := Rect2(0.02, 0.02, 0.96, 0.96)
const BRIMREED_CELL := Rect2(0.34, 0.34, 0.32, 0.328)
const EDEL_CELL := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const HIGHLAND_CELLS := [
	Rect2(0.01, 0.01, 0.31, 0.31), # gentian
	Rect2(0.68, 0.34, 0.31, 0.32), # buttercup
	Rect2(0.68, 0.68, 0.31, 0.31), # primrose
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
			out.append({"mesh": m, "gh_mat": str(p[1]), "use_colors": false})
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
		V.append(tip_p + tip_dir * (float(rads[n_rings - 1]) * 0.35))
		N.append(tip_dir)
		UV0.append(Vector2(0.5, arc * uv_v_per_m))
		UV2.append(Vector2(stiff1, phase))
		C.append(cols[n_rings - 1])
		var rl := base + (n_rings - 1) * stride
		for s in segs:
			_tri(B, c_idx, rl + s, rl + s + 1, tip_dir)


static func _add_lathe_shell(B: Dictionary, center: Vector3, up_dir: Vector3, prof: Array,
		segs: int, lobe_n: int, lobe_amp: float, stiff: float, phase: float, uv_scale := 1.4) -> void:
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
			var pl := (lobe_amp * cos(a * float(lobe_n)) * sin(t_r * PI)) if lobe_n > 0 else 0.0
			var r_eff := maxf(0.002, rad * (1.0 + pl))
			var y_eff := yy + pl * rad * 0.14
			var r_vec := e1 * ca + e2 * sa
			var p := center + r_vec * r_eff + e3 * y_eff
			var n_out := (e3 * absf(dr_dy) + r_vec * maxf(0.25, absf(dy_step) + 0.18)).normalized()
			if dy_step < -0.04 and rad < float((prof[maxi(r - 1, 0)] as Array)[0]):
				n_out = (-e3 * 0.55 + r_vec * 0.84).normalized()
			V.append(p)
			N.append(n_out)
			UV0.append(Vector2(0.5 + ca * t_r * 0.5 * uv_scale, 0.5 + sa * t_r * 0.5 * uv_scale))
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


## Double-sided 3D cupped & keeled Climax Hearth radiator fan sail (driven live by `hearth_fan_fold.gdshader`):
## - Outer dorsal face (`side == 0`) carries silvered mirror pleats (`0xcfd4dc`) with green photosynthetic partner troughs (`0x253828`)
## - Inner skyward hollow (`side == 1`) carries matte radiator-black (`~0.045` linear) heat-shedding skin (`0` iridescence, `0` glow!)
static func _add_radiator_fan_blade(B: Dictionary, hinge_p: Vector3, az: float, _tilt_from_up: float,
		len_f: float, wid_f: float, cup_k: float, ribs: int, _stiff_base: float, _phase: float, tint_k: float) -> void:
	var rest_tilt := 0.75
	var az_wrapped := fposmod(az, TAU)
	var az_enc := clampf(az_wrapped / TAU, 0.0, 0.9999)
	var radial := Vector3(cos(az_wrapped), 0.0, sin(az_wrapped))
	var lat := Vector3(-sin(az_wrapped), 0.0, cos(az_wrapped))
	var axis := (Vector3.UP * cos(rest_tilt) + radial * sin(rest_tilt)).normalized()
	var dorsal_n := (radial * cos(rest_tilt) - Vector3.UP * sin(rest_tilt)).normalized()

	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]

	var nl := 7
	var nw := ribs * 2
	for side in 2:
		var base := V.size()
		var sgn := 1.0 if side == 0 else -1.0
		for j in (nl + 1):
			var v := float(j) / float(nl)
			var s_m := v * len_f
			var w_env := sin(PI * minf(1.0, v * 0.94 + 0.06)) * (1.0 - 0.18 * v)
			var shell_half_t := len_f * (0.012 + 0.014 * sin(PI * clampf(v * 0.90 + 0.05, 0.0, 1.0)))
			for i in (nw + 1):
				var u := float(i) / float(nw) - 0.5
				var is_rib := 1.0 if (i % 2 == 0) else 0.0
				var mid := 1.0 - minf(1.0, absf(u) * 3.6)
				var z_lat := u * wid_f * w_env
				var cup := -cup_k * (u * u * 4.0) * wid_f * 0.24 * (0.30 + 0.70 * v)
				var rib_ridge := 0.016 * len_f * is_rib * (1.0 - 0.55 * v) * (1.0 if side == 0 else 0.35)
				var p := hinge_p + axis * s_m + lat * z_lat + dorsal_n * (cup + sgn * (shell_half_t + rib_ridge))
				var slope_lat := -2.0 * cup_k * u * 1.25 * (0.30 + 0.70 * v)
				var nrm := (dorsal_n * sgn - lat * (slope_lat * sgn)).normalized()
				V.append(p)
				N.append(nrm)
				UV0.append(Vector2((u + 0.5) * 1.4, v * 2.2))
				UV2.append(Vector2(hinge_p.y, s_m))
				if side == 0:
					# Canonical silvered outer spindle (`0xcfd4dc`) + green photosynthetic partner (`0x253828`) in pleated troughs!
					if is_rib > 0.5:
						var sv := lerpf(0.76, 0.88, tint_k) * (0.86 + 0.14 * v)
						C.append(Color(sv * 0.96, sv * 0.98, sv * 1.02, az_enc))
					else:
						C.append(Color(0.14, 0.26, 0.16, az_enc))
				else:
					# Canonical matte radiator-black inner crown (`~0.045` linear charcoal + dark structural veins, `0` glow!)
					var vein := maxf(mid * 0.65, is_rib * 0.40) * (1.0 - 0.35 * v)
					var bk := 0.042 + vein * 0.048
					C.append(Color(bk, bk, bk * 1.04, az_enc))
		var stride := nw + 1
		for j in nl:
			var r0 := base + j * stride
			var r1 := base + (j + 1) * stride
			for i in nw:
				var a0 := r0 + i
				var b0 := r1 + i
				var n_avg := (N[a0] + N[a0 + 1] + N[b0 + 1] + N[b0]).normalized()
				_tri(B, a0, a0 + 1, b0 + 1, n_avg)
				_tri(B, a0, b0 + 1, b0, n_avg)


static func _add_cup_rosette(B: Dictionary, ctr: Vector3, up_dir: Vector3, rad: float, lift: float,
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
		UV0.append(rc.position + rc.size * Vector2(0.5 + 0.48 * ca, 0.5 + 0.48 * sa))
		C.append(col_rim)
	for k in n_sides:
		_tri(B, base, base + 1 + k, base + 1 + ((k + 1) % n_sides), e3)


static func _add_vertical_cross_card(B: Dictionary, base_p: Vector3, w: float, h: float, yaw: float,
		rc: Rect2, col_bot: Color, col_top: Color) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var x0 := rc.position.x
	var y0 := rc.position.y
	var x1 := rc.position.x + rc.size.x
	var y1 := rc.position.y + rc.size.y
	for plane_i in 2:
		var ang := yaw + float(plane_i) * PI * 0.5
		var right := Vector3(cos(ang), 0.0, sin(ang)) * (w * 0.5)
		var nrm := Vector3(-sin(ang), 0.0, cos(ang))
		var b := V.size()
		V.append_array([
			base_p - right,
			base_p + right,
			base_p + right + Vector3(0.0, h, 0.0),
			base_p - right + Vector3(0.0, h, 0.0),
		])
		var up_n := (nrm * 0.65 + Vector3.UP * 0.76).normalized()
		N.append_array([up_n, up_n, up_n, up_n])
		UV0.append_array([Vector2(x0, y1), Vector2(x1, y1), Vector2(x1, y0), Vector2(x0, y0)])
		C.append_array([col_bot, col_bot, col_top, col_top])
		_tri(B, b, b + 1, b + 2, nrm)
		_tri(B, b, b + 2, b + 3, nrm)


static func _add_hearth_pipe_and_crown(stalk_b: Dictionary, fan_b: Dictionary, wax_b: Dictionary,
		base_p: Vector3, lean_vec: Vector2, H: float, r_pipe: float, n_tiers: int, n_fans0: int,
		fan_len: float, is_hero: bool, add_wax: bool, h_seed: int, pipe_idx: int) -> void:
	var segs := 10 if is_hero else 7
	var c_col := Color(0.56, 0.68, 0.64, 1.0)
	var c_mid := Color(0.74, 0.84, 0.80, 1.0)
	var c_top := Color(0.86, 0.92, 0.88, 1.0)
	var p0 := base_p + Vector3(0.0, -0.14, 0.0)
	var p1 := base_p + Vector3(lean_vec.x * 0.22, H * 0.34, lean_vec.y * 0.22)
	var p2 := base_p + Vector3(lean_vec.x * 0.62, H * 0.70, lean_vec.y * 0.62)
	var p3 := base_p + Vector3(lean_vec.x, H, lean_vec.y)
	_add_tube(stalk_b, [p0, p1, p2, p3],
		[r_pipe * 1.48, r_pipe * 1.04, r_pipe * 0.84, r_pipe * 0.70],
		[c_col, c_mid, c_mid, c_top], segs, 2.0, 0.42, 0.96, 0.36, float(pipe_idx) * 0.7, 8, 0.10, true)

	# Non-overlapping lotus-parasol radiator crown at apex (`0` rim overlap or multi-tier coplanar Z-fighting!)
	var ribs := 5 if is_hero else 3
	var eff_tiers := mini(n_tiers, 2)
	for ti in eff_tiers:
		var y_lift := float(ti) * (fan_len * 0.34)
		var hinge := base_p + Vector3(lean_vec.x, H + y_lift, lean_vec.y)
		var f_cnt := maxi(6, int(round(float(n_fans0) / (1.0 + 0.42 * float(ti)))))
		var tilt := 0.75
		var fl := fan_len * (1.04 if ti == 0 else 0.64)
		var arc_step := TAU / float(f_cnt)
		var fw := fl * clampf(arc_step * 0.76, 0.18, 0.40)
		for fi in f_cnt:
			var u_j := KRand.unit(KRand.mix32(h_seed + pipe_idx * 97 + ti * 31 + fi))
			var az := (float(fi) + 0.5 * float(ti)) * arc_step + (u_j - 0.5) * (arc_step * 0.10)
			_add_radiator_fan_blade(fan_b, hinge, az, tilt, fl, fw, 0.42, ribs, 0.48, float(pipe_idx) + float(fi) * 0.3, u_j)

	# Golden hearth-wax tallow beads & stalactites clinging snugly to the warm heat-pipe
	if add_wax:
		var n_wax := 4 if is_hero else 2
		var cw_top := Color(1.0, 0.76, 0.24, 1.0)
		var cw_bot := Color(0.92, 0.50, 0.10, 1.0)
		for wi in n_wax:
			var hw := KRand.mix32(h_seed + 500 + pipe_idx * 41 + wi * 13)
			var vf := lerpf(0.26, 0.80, KRand.unit(hw))
			var waz := KRand.unit(KRand.mix32(hw + 7)) * TAU
			var wr := lerpf(0.048, 0.088, KRand.unit(KRand.mix32(hw + 19))) * clampf(r_pipe / 0.24, 0.75, 1.35)
			var r_here := r_pipe * lerpf(1.25, 0.78, vf)
			var wp_c := base_p + Vector3(lean_vec.x * vf + cos(waz) * r_here * 0.82, H * vf, lean_vec.y * vf + sin(waz) * r_here * 0.82)
			_add_lathe_shell(wax_b, wp_c, Vector3.UP, [
				[0.008, -wr * 1.65, cw_bot],
				[wr * 0.55, -wr * 1.15, cw_bot],
				[wr * 0.96, -wr * 0.52, cw_bot],
				[wr * 0.88, wr * 0.08, cw_top],
				[wr * 0.52, wr * 0.55, cw_top],
				[0.012, wr * 0.92, cw_top],
			], 12, 6, 0.04, 0.65, float(wi))


# ==============================================================================
# 1. ARCHITECTURAL HEARTH & GEOTHERMAL SPECIES (ALL 5 GROWTH STAGES: 0..4)
# ==============================================================================

## Species 1: Caldera Dress Hearth (`caldera_hearth`, stages 0..4, 0.9 m -> 16.8 m).
static func _build_caldera_hearth(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027101 + variant * 109 + stage_idx * 41
	var foot_b := _new_buf()
	var stalk_b := _new_buf()
	var fan_b := _new_buf()
	var wax_b := _new_buf()
	var ring_b := _new_buf()

	var c_foot_in := Color(0.56, 0.42, 0.34, 1.0)
	var c_foot_out := Color(0.36, 0.28, 0.24, 1.0)

	if stage_idx == 0:
		var fr0 := 0.42
		_add_lathe_shell(foot_b, Vector3.ZERO, Vector3.UP, [
			[0.05, 0.24, c_foot_in],
			[fr0 * 0.65, 0.16, c_foot_in],
			[fr0, -0.06, c_foot_out],
			[fr0 * 1.08, -0.22, c_foot_out],
		], 12, 7, 0.14, 1.0, 0.0)
		_add_cup_rosette(ring_b, Vector3(0.0, 0.05, 0.0), Vector3.UP, fr0 * 1.35, 0.16, 10, 0.2,
			HEARTHRING_CELL, Color(1.0, 0.92, 0.78), Color(0.92, 0.84, 0.72))
		for fi in 4:
			var az0 := float(fi) * TAU / 4.0 + 0.35
			_add_radiator_fan_blade(fan_b, Vector3(0.0, 0.18, 0.0), az0, 0.68, 0.68, 0.40, 0.45, 3, 0.72, float(fi), 0.5)
		return {
			"H": 0.95, "crown_r": 0.72, "stage": "seedling",
			"parts": _pack_parts([
				[_commit_mesh(foot_b, true), "chalice_foot"],
				[_commit_mesh(fan_b, true), "pleat_radiator"],
				[_commit_mesh(ring_b, false), "card_hearthring"],
			]),
		}

	var H := 3.4 if stage_idx == 1 else (6.9 if stage_idx == 2 else (12.2 if stage_idx == 3 else 16.6))
	var fr := 0.68 if stage_idx == 1 else (1.18 if stage_idx == 2 else (1.92 if stage_idx == 3 else 2.75))
	var r_pipe := 0.12 if stage_idx == 1 else (0.19 if stage_idx == 2 else (0.28 if stage_idx == 3 else 0.38))
	var fan_l := 1.05 if stage_idx == 1 else (1.72 if stage_idx == 2 else (2.65 if stage_idx == 3 else 3.35))
	var n_tiers := 1 if stage_idx == 1 else (2 if stage_idx <= 3 else 3)
	var n_fans := 6 if stage_idx == 1 else (9 if stage_idx == 2 else (13 if stage_idx == 3 else 15))

	_add_lathe_shell(foot_b, Vector3.ZERO, Vector3.UP, [
		[r_pipe * 0.9, fr * 0.42, c_foot_in],
		[fr * 0.58, fr * 0.28, c_foot_in],
		[fr * 0.96, 0.02, c_foot_out],
		[fr * 1.10, -0.32, c_foot_out],
	], 16 if is_hero else 10, 9, 0.16, 1.0, 0.0)

	if stage_idx >= 2:
		_add_cup_rosette(ring_b, Vector3(0.0, fr * 0.16, 0.0), Vector3.UP, fr * 1.08, fr * 0.24, 12, 0.15,
			HEARTHRING_CELL, Color(1.0, 0.94, 0.82), Color(0.90, 0.82, 0.70))

	var lean_a := KRand.unit(KRand.mix32(h_seed + 17)) * TAU
	var lean_mag := H * lerpf(0.06, 0.13, KRand.unit(KRand.mix32(h_seed + 29)))
	var lean_v := Vector2(cos(lean_a) * lean_mag, sin(lean_a) * lean_mag)
	_add_hearth_pipe_and_crown(stalk_b, fan_b, wax_b, Vector3(0.0, fr * 0.18, 0.0), lean_v,
		H, r_pipe, n_tiers, n_fans, fan_l, is_hero, stage_idx >= 2, h_seed, 0)

	return {
		"H": H + fan_l * 0.5,
		"crown_r": fan_l * 1.05,
		"stage": STAGES[stage_idx],
		"parts": _pack_parts([
			[_commit_mesh(stalk_b, true), "pleat_stalk"],
			[_commit_mesh(foot_b, true), "chalice_foot"],
			[_commit_mesh(fan_b, true), "pleat_radiator"],
			[_commit_mesh(wax_b, true), "waxy_tallow"],
			[_commit_mesh(ring_b, false), "card_hearthring"],
		]),
	}


## Species 2: Multi-Pipe Cathedral Organ-Hearth (`cathedral_siphon`, stages 0..4, 1.1 m -> 20.4 m).
## Super-emergent braided 3–5 heat-pipe climax giant where merged 25–60 °C discs feed a single massive carapace.
static func _build_cathedral_siphon(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027303 + variant * 127 + stage_idx * 47
	var foot_b := _new_buf()
	var stalk_b := _new_buf()
	var fan_b := _new_buf()
	var wax_b := _new_buf()
	var ring_b := _new_buf()

	var c_foot_in := Color(0.60, 0.44, 0.34, 1.0)
	var c_foot_out := Color(0.34, 0.26, 0.22, 1.0)

	if stage_idx == 0:
		var fr0 := 0.56
		_add_lathe_shell(foot_b, Vector3.ZERO, Vector3.UP, [
			[0.08, 0.28, c_foot_in], [fr0 * 0.70, 0.18, c_foot_in], [fr0, -0.06, c_foot_out], [fr0 * 1.12, -0.24, c_foot_out]
		], 12, 8, 0.16, 1.0, 0.0)
		for bi in 3:
			var ba := float(bi) * TAU / 3.0 + 0.2
			var bp := Vector3(cos(ba) * 0.22, 0.18, sin(ba) * 0.22)
			for fi in 4:
				_add_radiator_fan_blade(fan_b, bp, ba + float(fi) * TAU / 4.0, 0.72, 0.58, 0.34, 0.45, 3, 0.72, float(bi + fi), 0.6)
		return {
			"H": 1.05, "crown_r": 0.92, "stage": "seedling",
			"parts": _pack_parts([[_commit_mesh(foot_b, true), "chalice_foot"], [_commit_mesh(fan_b, true), "pleat_radiator"]]),
		}

	var n_pipes := 2 if stage_idx == 1 else (3 if stage_idx == 2 else (4 if stage_idx == 3 else 5))
	var H := 4.1 if stage_idx == 1 else (8.2 if stage_idx == 2 else (14.6 if stage_idx == 3 else 19.8))
	var fr := 0.95 if stage_idx == 1 else (1.65 if stage_idx == 2 else (2.65 if stage_idx == 3 else 3.65))
	var r_main := 0.13 if stage_idx == 1 else (0.21 if stage_idx == 2 else (0.31 if stage_idx == 3 else 0.42))
	var fan_main := 1.15 if stage_idx == 1 else (1.85 if stage_idx == 2 else (2.85 if stage_idx == 3 else 3.55))

	_add_lathe_shell(foot_b, Vector3.ZERO, Vector3.UP, [
		[fr * 0.24, fr * 0.44, c_foot_in],
		[fr * 0.68, fr * 0.28, c_foot_in],
		[fr * 1.00, 0.02, c_foot_out],
		[fr * 1.14, -0.38, c_foot_out],
	], 18 if is_hero else 12, 11, 0.18, 1.0, 0.0)

	if stage_idx >= 2:
		_add_cup_rosette(ring_b, Vector3(0.0, fr * 0.18, 0.0), Vector3.UP, fr * 1.10, fr * 0.26, 14, 0.25,
			HEARTHRING_CELL, Color(1.0, 0.94, 0.80), Color(0.92, 0.80, 0.66))

	for pi in n_pipes:
		var u_p := KRand.unit(KRand.mix32(h_seed + pi * 67 + 11))
		var pa := float(pi) * TAU / float(n_pipes) + 0.34 + (u_p - 0.5) * 0.24
		var pr := (fr * 0.14) if pi == 0 else (fr * lerpf(0.32, 0.50, u_p))
		var pH := H if pi == 0 else (H * lerpf(0.68, 0.91, KRand.unit(KRand.mix32(h_seed + pi * 79))))
		var p_rad := r_main if pi == 0 else (r_main * 0.78)
		var f_len := fan_main if pi == 0 else (fan_main * 0.80)
		var tiers := 1 if stage_idx == 1 else (3 if (stage_idx == 4 and pi == 0) else 2)
		var fans := 6 if stage_idx == 1 else (14 if pi == 0 else 10)
		var spread := pH * (0.06 if pi == 0 else lerpf(0.11, 0.18, u_p))
		var lean_v := Vector2(cos(pa) * spread, sin(pa) * spread)
		var base_p := Vector3(cos(pa) * pr, fr * 0.20, sin(pa) * pr)
		_add_hearth_pipe_and_crown(stalk_b, fan_b, wax_b, base_p, lean_v, pH, p_rad,
			tiers, fans, f_len, is_hero, stage_idx >= 2, h_seed, pi)

	return {
		"H": H + fan_main * 0.55,
		"crown_r": fan_main * 1.45 + fr * 0.4,
		"stage": STAGES[stage_idx],
		"parts": _pack_parts([
			[_commit_mesh(stalk_b, true), "pleat_stalk"],
			[_commit_mesh(foot_b, true), "chalice_foot"],
			[_commit_mesh(fan_b, true), "pleat_radiator"],
			[_commit_mesh(wax_b, true), "waxy_tallow"],
			[_commit_mesh(ring_b, false), "card_hearthring"],
		]),
	}


## Species 3: Opalized Bobby-Sock Ghost-Hearth (`bobbysock_ghost`, stages 0..4).
## Dead walk-ring & silica-drowned Hearth stalks encased at the base in white-ochre cauliflower `stone.geyserite` collars.
static func _build_bobbysock_ghost(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027509 + variant * 89 + stage_idx * 31
	var sock_b := _new_buf()
	var stalk_b := _new_buf()

	var H := 1.15 if stage_idx == 0 else (2.8 if stage_idx == 1 else (5.6 if stage_idx == 2 else (9.4 if stage_idx == 3 else 12.4)))
	var sock_h := 0.42 if stage_idx == 0 else (0.85 if stage_idx == 1 else (1.35 if stage_idx == 2 else (1.85 if stage_idx == 3 else 2.35)))
	var sock_r := 0.34 if stage_idx == 0 else (0.52 if stage_idx == 1 else (0.78 if stage_idx == 2 else (1.05 if stage_idx == 3 else 1.38)))
	var r_st := sock_r * 0.30

	var c_ochre := Color(0.88, 0.78, 0.62, 1.0)
	var c_white := Color(0.98, 0.96, 0.92, 1.0)
	var c_bone := Color(0.84, 0.82, 0.76, 1.0)

	# Cauliflower-nodular geyserite "bobby-sock" basal collar
	_add_lathe_shell(sock_b, Vector3.ZERO, Vector3.UP, [
		[sock_r * 1.14, -0.24, c_ochre],
		[sock_r * 1.02, sock_h * 0.24, c_ochre],
		[sock_r * 0.88, sock_h * 0.62, c_white],
		[sock_r * 0.56, sock_h * 0.92, c_white],
		[r_st * 1.05, sock_h, c_white],
	], 14 if is_hero else 9, 7, 0.18, 1.0, 0.0, 1.8)

	var lean_a := KRand.unit(KRand.mix32(h_seed + 13)) * TAU
	var lean_m := H * lerpf(0.05, 0.15, KRand.unit(KRand.mix32(h_seed + 23)))
	var lv := Vector2(cos(lean_a) * lean_m, sin(lean_a) * lean_m)
	_add_tube(stalk_b, [
		Vector3(0.0, sock_h * 0.5, 0.0),
		Vector3(lv.x * 0.45, H * 0.55, lv.y * 0.45),
		Vector3(lv.x, H, lv.y),
	], [r_st * 1.12, r_st * 0.86, r_st * (0.64 if stage_idx % 2 == 0 else 0.42)],
		[c_white, c_bone, c_bone], 9 if is_hero else 6, 1.6, 0.5, 0.98, 0.65, 0.0, 7, 0.09, true)

	# Veteran cathedral ghost-relic carries a second snapped companion pipe & calcified crown ribs
	if stage_idx >= 3:
		var a2 := lean_a + 2.1
		var h2 := H * 0.58
		_add_tube(stalk_b, [
			Vector3(cos(a2) * sock_r * 0.34, sock_h * 0.45, sin(a2) * sock_r * 0.34),
			Vector3(cos(a2) * (sock_r * 0.34 + h2 * 0.14), h2, sin(a2) * (sock_r * 0.34 + h2 * 0.14)),
		], [r_st * 0.85, r_st * 0.52], [c_white, c_bone], 6, 1.4, 0.5, 0.98, 0.75, 1.0, 6, 0.08, true)

	return {
		"H": H, "crown_r": sock_r * 1.2, "stage": STAGES[stage_idx],
		"parts": _pack_parts([
			[_commit_mesh(sock_b, true), "geyserite_sinter"],
			[_commit_mesh(stalk_b, true), "geyserite_sinter"],
		]),
	}


## Species 4: Thermosynthetic Boil-Cup Reef Chalice (`boil_cup`, stages 0..4, 0.24 m -> 0.86 m colony).
## Rooted in 40–80 °C hot-pool & Mammoth rimstone-terrace lips, bathing a sunken convection cup in scalding water.
static func _build_boil_cup(variant: int, is_hero: bool, stage_idx := 3) -> Dictionary:
	var h_seed := 2027711 + variant * 73 + stage_idx * 29
	var bowl_b := _new_buf()
	var lip_b := _new_buf()

	var sc := 0.22 if stage_idx == 0 else (0.36 if stage_idx == 1 else (0.52 if stage_idx == 2 else (0.68 if stage_idx == 3 else 0.86)))
	var n_cups := 1 if stage_idx <= 2 else (2 if stage_idx == 3 else 3)
	var c_throat := Color(1.0, 0.48, 0.16, 1.0)
	var c_lip := Color(0.98, 0.86, 0.68, 1.0)
	var c_wall := Color(0.92, 0.86, 0.74, 1.0)

	for ci in n_cups:
		var ca := float(ci) * TAU / float(n_cups) + 0.4
		var cd := 0.0 if ci == 0 else (sc * 0.76)
		var csc := sc if ci == 0 else (sc * lerpf(0.54, 0.72, KRand.unit(KRand.mix32(h_seed + ci * 19))))
		var ctr := Vector3(cos(ca) * cd, 0.0 if ci == 0 else -0.04 * sc, sin(ca) * cd)
		_add_lathe_shell(bowl_b, ctr, Vector3.UP, [
			[0.05 * csc, 0.06 * csc, c_throat],
			[0.36 * csc, 0.12 * csc, c_throat],
			[0.58 * csc, 0.32 * csc, c_lip],
			[0.68 * csc, 0.28 * csc, c_lip],
			[0.64 * csc, 0.08 * csc, c_wall],
			[0.74 * csc, -0.22 * csc, c_wall],
		], 16 if is_hero else 10, 7, 0.10, 0.95, float(ci), 1.6)

		var n_fans := 5 if stage_idx == 0 else (7 if ci == 0 else 5)
		for fi in n_fans:
			var faz := float(fi) * TAU / float(n_fans) + float(ci) * 0.5
			var hp := ctr + Vector3(cos(faz) * 0.58 * csc, 0.28 * csc, sin(faz) * 0.58 * csc)
			_add_radiator_fan_blade(lip_b, hp, faz, 1.32, 0.46 * csc, 0.30 * csc, 0.28,
				4 if is_hero else 3, 0.55, float(ci + fi), 0.25)

	return {
		"H": sc * 0.62, "crown_r": sc * 1.25, "stage": STAGES[stage_idx],
		"parts": _pack_parts([
			[_commit_mesh(bowl_b, true), "geyserite_sinter"],
			[_commit_mesh(lip_b, true), "waxy_parasol"],
		]),
	}


# ==============================================================================
# 2. MULTI-PHASE GEOTHERMAL & HIGH-CALDERA GROUND CLUSTERS
# ==============================================================================

## Cluster 1: Symbiotic Shade-Cap Parasols (`gh_shadecap`) — tilted porcelaneous sun-parasols in the 16–40 °C mixed ring.
static func _build_ug_shadecap(variant: int) -> Dictionary:
	var h_seed := 2027903 + variant * 61
	var stem_b := _new_buf()
	var cap_b := _new_buf()
	var n_caps := 3
	var c_st := Color(0.78, 0.84, 0.80, 1.0)
	var c_top := Color(0.96, 0.95, 0.90, 1.0)
	var c_rim := Color(0.78, 0.88, 0.84, 1.0)

	for i in n_caps:
		var u1 := KRand.unit(KRand.mix32(h_seed + i * 29))
		var u2 := KRand.unit(KRand.mix32(h_seed + i * 43 + 7))
		var az := float(i) * TAU / float(n_caps) + u1 * 0.5
		var d := 0.14 + 0.32 * u2
		var ch := lerpf(0.55, 1.18, u1)
		var cr := ch * lerpf(0.54, 0.72, u2)
		var bp := Vector3(cos(az) * d, -0.05, sin(az) * d)
		var tp := bp + Vector3(cos(az) * ch * 0.18, ch, sin(az) * ch * 0.18)
		_add_tube(stem_b, [bp, bp.lerp(tp, 0.5) + Vector3(0.0, 0.04, 0.0), tp],
			[0.065 * ch, 0.048 * ch, 0.036 * ch], [c_st, c_st, c_top], 7, 1.2, 0.8, 0.88, 0.48, float(i))
		var tilt_up := (Vector3.UP + Vector3(cos(az) * 0.34, 0.0, sin(az) * 0.34)).normalized()
		_add_lathe_shell(cap_b, tp, tilt_up, [
			[0.02, cr * 0.28, c_top],
			[cr * 0.42, cr * 0.18, c_top],
			[cr * 0.86, cr * 0.04, c_rim],
			[cr * 1.00, -cr * 0.06, c_rim],
		], 14, 9, 0.06, 0.52, float(i))

	return {
		"H": 1.25, "crown_r": 0.95, "stage": "cluster",
		"parts": _pack_parts([
			[_commit_mesh(stem_b, true), "pleat_stalk"],
			[_commit_mesh(cap_b, true), "waxy_parasol"],
		]),
	}


## Cluster 2: Solfatara Brimstone-Lily & Torch-Reed Cluster (`gh_brimstone_lily`).
static func _build_ug_brimstone_lily(variant: int) -> Dictionary:
	var h_seed := 2028107 + variant * 53
	var lily_b := _new_buf()
	var reed_b := _new_buf()
	for i in 3:
		var u1 := KRand.unit(KRand.mix32(h_seed + i * 31))
		var u2 := KRand.unit(KRand.mix32(h_seed + i * 47 + 3))
		var az := float(i) * TAU / 3.0 + u1 * 0.6
		var d := (0.0 if i == 0 else lerpf(0.28, 0.52, u2))
		var sc := lerpf(0.34, 0.58, u1)
		var cp := Vector3(cos(az) * d, 0.02, sin(az) * d)
		_add_cup_rosette(lily_b, cp, Vector3.UP, sc, sc * 0.32, 10, az, EMBER_CELL,
			Color(1.12, 0.96, 0.42), Color(1.06, 0.48, 0.16))
		_add_cup_rosette(lily_b, cp + Vector3(0.0, 0.04, 0.0), Vector3.UP, sc * 0.68, sc * 0.44, 8, az + 0.4, EMBER_CELL,
			Color(1.16, 1.02, 0.52), Color(1.08, 0.62, 0.18))
	for r_i in 3:
		var ur := KRand.unit(KRand.mix32(h_seed + 200 + r_i * 37))
		var raz := float(r_i) * TAU / 3.0 + 0.55
		var rp := Vector3(cos(raz) * 0.24, -0.03, sin(raz) * 0.24)
		var rh := lerpf(0.62, 1.08, ur)
		_add_vertical_cross_card(reed_b, rp, rh * 0.72, rh, raz, BRIMREED_CELL,
			Color(0.86, 0.78, 0.34), Color(1.10, 0.94, 0.38))

	return {
		"H": 1.08, "crown_r": 0.85, "stage": "cluster",
		"parts": _pack_parts([
			[_commit_mesh(lily_b, false), "card_ember"],
			[_commit_mesh(reed_b, false), "card_brimreed"],
		]),
	}


## Cluster 3: High-Caldera Silica-Cushion & Highland Wildflower Hummock (`gh_caldera_cushion`).
static func _build_ug_caldera_cushion(variant: int) -> Dictionary:
	var h_seed := 2028309 + variant * 67
	var cush_b := _new_buf()
	var bloom_b := _new_buf()
	var edel_b := _new_buf()
	var c_top := Color(0.68, 0.74, 0.44, 1.0)
	var c_edge := Color(0.48, 0.52, 0.32, 1.0)

	for li in 4:
		var u1 := KRand.unit(KRand.mix32(h_seed + li * 23))
		var laz := float(li) * TAU / 4.0 + 0.3
		var ld := 0.0 if li == 0 else lerpf(0.20, 0.34, u1)
		var lr := 0.44 if li == 0 else lerpf(0.26, 0.36, u1)
		var lh := lr * 0.48
		var lp := Vector3(cos(laz) * ld, 0.0, sin(laz) * ld)
		_add_lathe_shell(cush_b, lp, Vector3.UP, [
			[0.02, lh, c_top],
			[lr * 0.58, lh * 0.82, c_top],
			[lr * 0.96, lh * 0.25, c_edge],
			[lr * 1.04, -0.10, c_edge],
		], 12, 6, 0.08, 0.95, float(li))

	var cell_rc: Rect2 = HIGHLAND_CELLS[variant % HIGHLAND_CELLS.size()]
	for bi in 4:
		var ub := KRand.unit(KRand.mix32(h_seed + 100 + bi * 19))
		var baz := float(bi) * TAU / 4.0 + ub * 0.5
		var bd := lerpf(0.08, 0.34, ub)
		var bh := lerpf(0.24, 0.42, ub)
		_add_vertical_cross_card(bloom_b, Vector3(cos(baz) * bd, 0.08, sin(baz) * bd),
			bh * 0.88, bh, baz, cell_rc, Color(0.92, 0.94, 0.92), Color(1.06, 1.06, 1.08))
	if variant % 2 == 0:
		_add_vertical_cross_card(edel_b, Vector3(0.04, 0.12, -0.03), 0.34, 0.36, 0.7, EDEL_CELL,
			Color(0.94, 0.95, 0.92), Color(1.06, 1.06, 1.04))

	return {
		"H": 0.52, "crown_r": 0.76, "stage": "cluster",
		"parts": _pack_parts([
			[_commit_mesh(cush_b, true), "cushion_turf"],
			[_commit_mesh(bloom_b, false), "card_highland_bloom"],
			[_commit_mesh(edel_b, false), "card_edelweiss"],
		]),
	}


# ==============================================================================
# 3. PROTOTYPE REGISTRY & 1K PBR MATERIAL BINDING
# ==============================================================================

static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var builders := {
		"caldera_hearth": _build_caldera_hearth,
		"cathedral_siphon": _build_cathedral_siphon,
		"bobbysock_ghost": _build_bobbysock_ghost,
		"boil_cup": _build_boil_cup,
	}
	var ug_builders := {
		"gh_shadecap": _build_ug_shadecap,
		"gh_brimstone_lily": _build_ug_brimstone_lily,
		"gh_caldera_cushion": _build_ug_caldera_cushion,
	}

	var n_protos := 0
	for sp_name: String in TREE_SPECIES:
		var fn: Callable = builders[sp_name]
		var stg_map := {}
		var hero_all: Array = []
		var mid_all: Array = []
		for si in STAGES.size():
			var sname: String = STAGES[si]
			var h_list: Array = []
			var m_list: Array = []
			var n_var := 2
			for vi in n_var:
				var hk := "0|%s|s%d|v%d|h" % [sp_name, si, vi]
				protos[hk] = fn.call(vi, true, si)
				h_list.append(hk)
				n_protos += 1
				if si >= 2:
					var mk := "0|%s|s%d|v%d|m" % [sp_name, si, vi]
					protos[mk] = fn.call(vi, false, si)
					m_list.append(mk)
					n_protos += 1
			stg_map[sname] = h_list
			if not m_list.is_empty():
				stg_map[sname + "_mid"] = m_list
			if si >= 3:
				hero_all.append_array(h_list)
				mid_all.append_array(m_list)
		by_species[sp_name] = {"stages": stg_map, "hero": hero_all, "mid": mid_all}

	for ug_name: String in UG_SPECIES:
		var ufn: Callable = ug_builders[ug_name]
		var u_list: Array = []
		for vi in 3:
			var uk := "1|%s|v%d" % [ug_name, vi]
			protos[uk] = ufn.call(vi)
			u_list.append(uk)
			n_protos += 1
		by_species[ug_name] = {"ug": u_list}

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
		var ug_l: Array = rec.get("ug", [])
		return str(ug_l[int(unit_r * ug_l.size()) % ug_l.size()]) if not ug_l.is_empty() else ""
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
		cache[key] = null
		return null
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> int:
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(albedo_p: String, norm_p: String, rough_p: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.08, r_lift := 0.08) -> ShaderMaterial:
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
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		var nt := _tex(norm_p, "normal", tex_cache)
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt)
			sm.set_shader_parameter("has_normal", true)
			sm.set_shader_parameter("normal_scale", n_scale)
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
		sm.set_shader_parameter("sway_w", Vector3(0.0, 0.10, 0.0))
		var at := _tex(albedo_p, "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		return sm

	var fold_sh: Shader = load("res://shaders/hearth_fan_fold.gdshader")
	var sm_fold := ShaderMaterial.new()
	sm_fold.shader = fold_sh
	sm_fold.set_shader_parameter("mode", 0)
	sm_fold.set_shader_parameter("rest_tilt", 0.75)
	sm_fold.set_shader_parameter("open_tilt", 1.34)
	sm_fold.set_shader_parameter("shut_tilt", 0.12)
	sm_fold.set_shader_parameter("far_even", 0.0 if OS.get_cmdline_user_args().has("--old-spindles") else 1.0)
	var sk_a := _tex(lib_dir + "organic.pleat.skin/albedo.jpg", "albedo", tex_cache)
	var sk_n := _tex(lib_dir + "organic.pleat.skin/normal.jpg", "normal", tex_cache)
	if sk_a != null:
		sm_fold.set_shader_parameter("skin_tex", sk_a)
		sm_fold.set_shader_parameter("has_skin_tex", true)
	if sk_n != null:
		sm_fold.set_shader_parameter("skin_nrm", sk_n)
		sm_fold.set_shader_parameter("has_skin_nrm", true)

	mats["pleat_stalk"] = make_bark.call(
		lib_dir + "organic.pleat.skin/albedo.jpg", lib_dir + "organic.pleat.skin/normal.jpg", lib_dir + "organic.pleat.skin/roughness.png",
		1.25, 0, Vector3.ONE, Vector3.ONE, 0.08, 0.032, 1.18, 0.22)
	mats["pleat_radiator"] = sm_fold
	mats["chalice_foot"] = make_bark.call(
		lib_dir + "organic.chalicecap/albedo.jpg", lib_dir + "organic.chalicecap/normal.jpg", lib_dir + "organic.chalicecap/roughness.png",
		0.85, 0, Vector3.ONE, Vector3.ONE, 0.10, 0.015, 1.15, 0.18)
	mats["waxy_tallow"] = make_bark.call(
		lib_dir + "organic.tube.waxy/albedo.jpg", lib_dir + "organic.tube.waxy/normal.jpg", lib_dir + "organic.tube.waxy/roughness.png",
		1.15, 0, Vector3.ONE, Vector3.ONE, 0.35, 0.020, 0.95, 0.18)
	mats["waxy_parasol"] = make_bark.call(
		lib_dir + "organic.tube.waxy/albedo.jpg", lib_dir + "organic.tube.waxy/normal.jpg", lib_dir + "organic.tube.waxy/roughness.png",
		1.25, 0, Vector3.ONE, Vector3.ONE, 0.32, 0.038, 0.95, 0.22)
	mats["geyserite_sinter"] = make_bark.call(
		lib_dir + "stone.geyserite/albedo.jpg", lib_dir + "stone.geyserite/normal.jpg", lib_dir + "stone.geyserite/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.06, 0.012, 1.20, 0.22)
	mats["cushion_turf"] = make_bark.call(
		lib_dir + "surface.cushion/albedo.jpg", lib_dir + "surface.cushion/normal.jpg", lib_dir + "surface.cushion/roughness.png",
		1.15, 0, Vector3.ONE, Vector3.ONE, 0.06, 0.008, 1.10, 0.26)

	mats["card_hearthring"] = make_fol.call(lib_dir + "card.rosette.hearthring/albedo.png", 0.0, 0.34, 0.36, Vector4.ZERO, 0.020)
	mats["card_ember"] = make_fol.call(lib_dir + "card.ember/albedo.png", 0.0, 0.34, 0.22, Vector4.ZERO, 0.024)
	mats["card_brimreed"] = make_fol.call(lib_dir + "card.reed.brimstone/albedo.png", 0.0, 0.34, 0.42, Vector4.ZERO, 0.048)
	mats["card_highland_bloom"] = make_fol.call(lib_dir + "card.flower.bloom.highland/albedo.png", 0.0, 0.36, 0.42, Vector4.ZERO, 0.044)
	mats["card_edelweiss"] = make_fol.call(lib_dir + "card.edelweiss/albedo.png", 0.0, 0.36, 0.38, Vector4.ZERO, 0.036)

	var bound := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if not pt.has("gh_mat"):
				continue
			var mname := str(pt["gh_mat"])
			if mats.has(mname):
				pt["material"] = mats[mname]
				pt["gh_dressed"] = true
				bound += 1
	return bound
