extends RefCounted
## Dam Basins Procedural 1K-PBR Rusted Steel Pre-Breach Vessel Hulks (`DBW` — Never Loads LFS
## `port-ships.glb`!), Exposed-Piling Dry Harbor Quays & Lattice Gantry Cranes (`port` — `0`
## Water!), Sheared Rebar-Bristling Concrete Gravity-Dam Abutments & 13-Ship Breach Jam
## (`graveyard` — `0` Water!), Hypertree-Swallowed Rust-Garden Hulks (`east`), 16 5-Stage
## Flora (`0` Glow) & 5 Salvage Trade Goods (`godot/dambasins/db_wrecks_and_flora.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const RUSTED_HULK_SHADER := preload("res://shaders/rusted_hulk_pbr.gdshader")

const ALL_SPECIES: Array[String] = [
	"hulkvine", "rustfern", "calcitebush", "siltsedge", "mudcrack_goosefoot",
	"rebar_moss", "bilge_rush", "strand_tamarisk", "alkali_atriplex", "rivet_lichen",
	"slag_mustard", "breach_thistle", "hypertree_buttress", "moat_epiphyte", "saxaul", "poplar",
]

const TREE_SPECIES: Array[String] = ["hypertree_buttress", "strand_tamarisk", "saxaul", "poplar"]

const STAGE_SCALES: Array[float] = [0.28, 0.52, 0.78, 1.00, 0.90]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_k: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, clampf(align_k, 0.0, 1.0)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := fwd.cross(up)
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = up.cross(right).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func _add_tube(st: SurfaceTool, pts: Array[Vector3], rads: Array[float], cols: Array[Color], segs: int = 8) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		var t_dir: Vector3
		if i == 0:
			t_dir = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			t_dir = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			t_dir = (pts[i + 1] - pts[i - 1]).normalized()
		if t_dir.length_squared() < 1e-6:
			t_dir = Vector3.UP
		var side := t_dir.cross(prev_up)
		if side.length_squared() < 1e-5:
			side = t_dir.cross(Vector3.FORWARD if absf(t_dir.y) > 0.9 else Vector3.UP)
		side = side.normalized()
		var up_v := side.cross(t_dir).normalized()
		prev_up = up_v
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for j: int in range(segs):
			var a := float(j) * TAU / float(segs)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			rp.append(pts[i] + nrm * rads[i])
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2]
		var c1 := cols[i2 + 1]
		var r0: Array = rings[i2]
		var r1: Array = rings[i2 + 1]
		var n0: Array = nrms[i2]
		var n1: Array = nrms[i2 + 1]
		for j2: int in range(segs):
			var jn := (j2 + 1) % segs
			var tp: Array[Vector3] = [r0[j2], r1[j2], r0[jn], r0[jn], r1[j2], r1[jn]]
			var tn: Array[Vector3] = [n0[j2], n1[j2], n0[jn], n0[jn], n1[j2], n1[jn]]
			var tc: Array[Color] = [c0, c1, c0, c0, c1, c1]
			for k: int in range(6):
				st.set_color(tc[k])
				st.set_normal(tn[k])
				st.add_vertex(tp[k])


static func _add_curved_frond(
	st: SurfaceTool,
	root_p: Vector3,
	yaw: float,
	pitch_rad: float,
	droop: float,
	length_m: float,
	width_m: float,
	col_base: Color,
	col_tip: Color,
	segs: int = 5
) -> void:
	var dir_xz := Vector3(sin(yaw), 0.0, cos(yaw))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var rows_l: Array[Vector3] = []
	var rows_c: Array[Vector3] = []
	var rows_r: Array[Vector3] = []
	var rows_n: Array[Vector3] = []
	var rows_col: Array[Color] = []
	for i: int in range(segs + 1):
		var u := float(i) / float(segs)
		var reach := length_m * u * cos(pitch_rad * (1.0 - 0.35 * u))
		var lift := length_m * (u * sin(pitch_rad) - droop * u * u)
		var cp := root_p + dir_xz * reach + Vector3(0.0, lift, 0.0)
		var w := width_m * sin(clampf(u * PI * 0.92 + 0.10, 0.08, PI - 0.06))
		var arch := w * 0.22
		rows_l.append(cp - side * w - Vector3(0.0, arch, 0.0))
		rows_c.append(cp + Vector3(0.0, arch * 0.45, 0.0))
		rows_r.append(cp + side * w - Vector3(0.0, arch, 0.0))
		rows_n.append((Vector3.UP + dir_xz * (droop * 0.5 * u)).normalized())
		rows_col.append(col_base.lerp(col_tip, u))
	for i2: int in range(segs):
		for quad: Array in [
			[rows_l[i2], rows_c[i2], rows_l[i2 + 1], rows_c[i2 + 1]],
			[rows_c[i2], rows_r[i2], rows_c[i2 + 1], rows_r[i2 + 1]],
		]:
			var p00: Vector3 = quad[0]
			var p10: Vector3 = quad[1]
			var p01: Vector3 = quad[2]
			var p11: Vector3 = quad[3]
			for tri: Array in [[p00, p01, p10, rows_col[i2], rows_col[i2 + 1], rows_col[i2]], [p10, p01, p11, rows_col[i2], rows_col[i2 + 1], rows_col[i2 + 1]]]:
				for k: int in range(3):
					st.set_color(tri[3 + k] as Color)
					st.set_normal(rows_n[i2])
					st.add_vertex(tri[k] as Vector3)


static var _rust_patina_cache: Dictionary = {}


static func hull_beam_k(u: float) -> float:
	var bk := sin(pow(clampf(u, 0.02, 0.99), 0.72) * PI)
	if u < 0.25:
		bk = maxf(bk, 0.62 * (u / 0.25 + 0.35))
	return bk


static func hull_sheer_y(u: float, depth: float) -> float:
	return depth * (
		1.0
		+ 0.38 * pow(maxf(0.0, u - 0.55) / 0.45, 1.6)
		+ 0.16 * pow(maxf(0.0, 0.30 - u) / 0.30, 1.4)
	)


static func hull_half_x_at(u: float, py: float, beam: float, depth: float) -> float:
	var sh := hull_sheer_y(u, depth)
	var ty := clampf((py + 0.45) / maxf(0.01, sh + 0.45), 0.0, 1.0)
	return pow(ty, 0.68 / 1.45) * beam * 0.5 * hull_beam_k(u)


static func _uniform_ship_rust_mat(base_rust_mat: Material, patina_idx: int) -> Material:
	if base_rust_mat == null:
		return null
	var pid := posmod(patina_idx, 5)
	var ckey := "%d:splotchy:%d" % [base_rust_mat.get_instance_id(), pid]
	if _rust_patina_cache.has(ckey) and is_instance_valid(_rust_patina_cache[ckey]):
		return _rust_patina_cache[ckey] as Material
	var sm_out := ShaderMaterial.new()
	sm_out.shader = RUSTED_HULK_SHADER
	sm_out.set_shader_parameter("patina_shift", float(pid) * 19.7 + 3.4)
	sm_out.set_shader_parameter("tri_scale", 0.46)
	sm_out.set_shader_parameter("splotch_contrast", 1.05)
	if base_rust_mat is StandardMaterial3D:
		var bsm := base_rust_mat as StandardMaterial3D
		if bsm.albedo_texture != null:
			sm_out.set_shader_parameter("rust_alb", bsm.albedo_texture)
		if bsm.normal_enabled and bsm.normal_texture != null:
			sm_out.set_shader_parameter("rust_nrm", bsm.normal_texture)
			sm_out.set_shader_parameter("has_nrm", true)
		else:
			sm_out.set_shader_parameter("has_nrm", false)
		if bsm.roughness_texture != null:
			sm_out.set_shader_parameter("rust_rgh", bsm.roughness_texture)
			sm_out.set_shader_parameter("has_rgh", true)
		else:
			sm_out.set_shader_parameter("has_rgh", false)
	_rust_patina_cache[ckey] = sm_out
	return sm_out


static func _emit_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward_hint: Vector3, uv_scale: float = 0.24) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-10:
		return
	n = n.normalized()
	var qa := a
	var qb := b
	var qc := c
	var qd := d
	if outward_hint.length_squared() > 1e-8 and n.dot(outward_hint) < 0.0:
		qb = d
		qd = b
		n = -n
	var t1 := (qb - qa)
	if t1.length_squared() < 1e-10:
		t1 = (qc - qa)
	t1 = t1.normalized()
	var t2 := n.cross(t1).normalized()
	for v: Vector3 in [qa, qb, qc, qa, qc, qd]:
		st.set_normal(n)
		st.set_uv(Vector2(v.dot(t1), v.dot(t2)) * uv_scale)
		st.add_vertex(v)


static func _emit_box(st: SurfaceTool, c_p: Vector3, sz_b: Vector3, uv_scale: float = 0.26) -> void:
	var hx := sz_b.x * 0.5
	var hy := sz_b.y * 0.5
	var hz := sz_b.z * 0.5
	var p000 := c_p + Vector3(-hx, -hy, -hz)
	var p100 := c_p + Vector3(hx, -hy, -hz)
	var p101 := c_p + Vector3(hx, -hy, hz)
	var p001 := c_p + Vector3(-hx, -hy, hz)
	var p010 := c_p + Vector3(-hx, hy, -hz)
	var p110 := c_p + Vector3(hx, hy, -hz)
	var p111 := c_p + Vector3(hx, hy, hz)
	var p011 := c_p + Vector3(-hx, hy, hz)
	_emit_quad(st, p010, p110, p111, p011, Vector3.UP, uv_scale)
	_emit_quad(st, p001, p101, p100, p000, Vector3.DOWN, uv_scale)
	_emit_quad(st, p011, p111, p101, p001, Vector3.BACK, uv_scale)
	_emit_quad(st, p110, p010, p000, p100, Vector3.FORWARD, uv_scale)
	_emit_quad(st, p111, p110, p100, p101, Vector3.RIGHT, uv_scale)
	_emit_quad(st, p010, p011, p001, p000, Vector3.LEFT, uv_scale)


static func _emit_strut(st: SurfaceTool, p0: Vector3, p1: Vector3, half_w: float, half_h: float) -> void:
	var dir := p1 - p0
	var len_d := dir.length()
	if len_d < 1e-4:
		return
	dir /= len_d
	var ref_up := Vector3.FORWARD if absf(dir.y) > 0.92 else Vector3.UP
	var rx := dir.cross(ref_up).normalized() * half_w
	var ry := rx.cross(dir).normalized() * half_h
	var a0 := p0 - rx - ry
	var b0 := p0 + rx - ry
	var c0 := p0 + rx + ry
	var d0 := p0 - rx + ry
	var a1 := p1 - rx - ry
	var b1 := p1 + rx - ry
	var c1 := p1 + rx + ry
	var d1 := p1 - rx + ry
	_emit_quad(st, d0, c0, c1, d1, ry)
	_emit_quad(st, a1, b1, b0, a0, -ry)
	_emit_quad(st, b0, b1, c1, c0, rx)
	_emit_quad(st, d0, d1, a1, a0, -rx)
	_emit_quad(st, a0, b0, c0, d0, -dir)
	_emit_quad(st, d1, c1, b1, a1, dir)


static func _emit_transverse_rib(
	st: SurfaceTool,
	u: float,
	hull_len: float,
	beam: float,
	depth: float,
	iv_min: int,
	iv_max: int,
	nv: int,
	rib_depth: float,
	rib_hz: float
) -> void:
	var pz := lerpf(-hull_len * 0.48, hull_len * 0.52, u)
	var du := (rib_hz + 0.04) / maxf(10.0, hull_len)
	var sh := hull_sheer_y(u, depth)
	var pts_out: Array[Vector3] = []
	var pts_in: Array[Vector3] = []
	for iv: int in range(iv_min, iv_max + 1):
		var w := (float(iv) / float(nv) - 0.5) * 2.0
		var aw := absf(w)
		var py := maxf(-0.37, lerpf(-0.45, sh, pow(aw, 1.45)))
		var hx_safe := minf(
			hull_half_x_at(clampf(u - du, 0.0, 1.0), py, beam, depth),
			hull_half_x_at(clampf(u + du, 0.0, 1.0), py, beam, depth)
		)
		var px_o := signf(w) * hx_safe * 0.91
		var p_out := Vector3(px_o, py, pz)
		var in_dir := Vector3(-signf(w) * (0.45 + 0.55 * aw), 0.72 * (1.0 - 0.78 * aw), 0.0)
		if in_dir.length_squared() < 1e-6:
			in_dir = Vector3.UP
		else:
			in_dir = in_dir.normalized()
		var p_in := p_out + in_dir * rib_depth
		p_in.y = clampf(p_in.y, -0.34, sh - 0.03)
		var hx_in := minf(
			hull_half_x_at(clampf(u - du, 0.0, 1.0), p_in.y, beam, depth),
			hull_half_x_at(clampf(u + du, 0.0, 1.0), p_in.y, beam, depth)
		)
		if absf(p_in.x) > hx_in * 0.86:
			p_in.x = signf(p_in.x) * hx_in * 0.86
		pts_out.append(p_out)
		pts_in.append(p_in)

	var dz := Vector3(0.0, 0.0, rib_hz)
	for k: int in range(pts_out.size() - 1):
		var o0 := pts_out[k]
		var o1 := pts_out[k + 1]
		var i0 := pts_in[k]
		var i1 := pts_in[k + 1]
		var in_hint := ((i0 - o0) + (i1 - o1))
		if in_hint.length_squared() < 1e-6:
			in_hint = Vector3.UP
		_emit_quad(st, i0 - dz, i0 + dz, i1 + dz, i1 - dz, in_hint)
		_emit_quad(st, o0 - dz, o1 - dz, o1 + dz, o0 + dz, -in_hint)
		_emit_quad(st, o0 + dz, o1 + dz, i1 + dz, i0 + dz, Vector3.BACK)
		_emit_quad(st, o0 - dz, i0 - dz, i1 - dz, o1 - dz, Vector3.FORWARD)


static func _infer_wreck_state(tag: String, cx: float, cz: float, wreck_state: int) -> int:
	if wreck_state >= 0:
		return posmod(wreck_state, 5)
	var us := tag.rfind("_")
	if us >= 0 and us + 1 < tag.length():
		var tail := tag.substr(us + 1)
		if tail.is_valid_int():
			var idx := tail.to_int()
			var cycle := [0, 1, 2, 3, 4, 1, 0, 2, 3]
			return int(cycle[posmod(idx, cycle.size())])
	return posmod(tag.hash() + int(round(cx * 3.0 + cz * 7.0)), 5)


static func _build_vessel_section(
	section_parent: Node3D,
	hull_len: float,
	beam: float,
	depth: float,
	ship_mat: Material,
	vine_mat: Material,
	with_rust_garden: bool,
	st_id: int,
	iu_start: int,
	iu_end: int,
	include_aft_cabin: bool,
	include_fwd_rig: bool,
	high_port_side: bool,
	name_suffix: String
) -> void:
	var nu := 24
	var nv := 16
	var grid_p: Array = []
	var grid_n: Array = []
	for iu: int in range(nu + 1):
		var u := float(iu) / float(nu)
		var pz := lerpf(-hull_len * 0.48, hull_len * 0.52, u)
		var bk := hull_beam_k(u)
		var sh := hull_sheer_y(u, depth)
		var row_p: Array[Vector3] = []
		var row_n: Array[Vector3] = []
		for iv: int in range(nv + 1):
			var w := (float(iv) / float(nv) - 0.5) * 2.0
			var aw := absf(w)
			var px := signf(w) * pow(aw, 0.68) * beam * 0.5 * bk
			var py := lerpf(-0.45, sh, pow(aw, 1.45))
			row_p.append(Vector3(px, py, pz))
			row_n.append(Vector3(signf(w) * (0.42 + 0.58 * aw), -0.68 + 0.78 * aw, (u - 0.5) * 0.28).normalized())
		grid_p.append(row_p)
		grid_n.append(row_n)

	var hold_floor_y := depth * 0.44
	var hold_i0 := maxi(6, iu_start)
	var hold_i1 := mini(16, iu_end)
	var is_skeleton := (st_id == 3)

	# 1. Outer Hull Skin, Closed Transom, Flush Weather Decks, Side-Deck Stringers & Enclosed Sunken Cargo Hold
	var st_hull := SurfaceTool.new()
	st_hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iu2: int in range(iu_start, iu_end):
		for iv2: int in range(nv):
			var skip_plate := false
			if is_skeleton:
				# Scavenged plate-cutter skeleton: upper side strakes removed amidships, leaving curved lower bilge cradle & stem/stern hoods
				var keep_end := (iu2 <= 3 or iu2 >= 20)
				var keep_bilge := (iv2 >= 4 and iv2 <= 11)
				var ragged_tab := ((iu2 * 5 + iv2 * 3) % 7 == 0) and (iv2 >= 3 and iv2 <= 12)
				skip_plate = not (keep_bilge or keep_end or ragged_tab)
			elif st_id == 1:
				# Gutted/holed hulk: 2 corroded hull-side plate breaches exposing curved internal iron U-ribs
				var hole_port := (iu2 >= 12 and iu2 <= 15 and iv2 >= 1 and iv2 <= 4)
				var hole_stbd := (iu2 >= 7 and iu2 <= 10 and iv2 >= 11 and iv2 <= 14)
				skip_plate = hole_port or hole_stbd
			elif st_id == 2:
				# Broken-backed split wreck: jagged torn strake teeth at the amidships fracture edge
				if iu_end < nu and iu2 == iu_end - 1 and ((iv2 * 3 + 1) % 3 == 0):
					skip_plate = true
				elif iu_start > 0 and iu2 == iu_start and ((iv2 * 5 + 2) % 3 == 0):
					skip_plate = true
			elif st_id == 4:
				# Rolled heavy-list hulk: stove-in upper bilge breach on the exposed high side
				if iu2 >= 8 and iu2 <= 15:
					skip_plate = (iv2 >= 1 and iv2 <= 5) if high_port_side else (iv2 >= 10 and iv2 <= 14)

			if not skip_plate:
				for qp: Array in [[iu2, iv2], [iu2 + 1, iv2], [iu2, iv2 + 1], [iu2, iv2 + 1], [iu2 + 1, iv2], [iu2 + 1, iv2 + 1]]:
					var uu := int(qp[0])
					var vv := int(qp[1])
					var vp: Vector3 = grid_p[uu][vv]
					st_hull.set_normal(grid_n[uu][vv])
					st_hull.set_uv(Vector2(vp.z * 0.22, (vp.y + absf(vp.x)) * 0.22))
					st_hull.add_vertex(vp)

		if not is_skeleton:
			var u0 := float(iu2) / float(nu)
			var u1 := float(iu2 + 1) / float(nu)
			var p_port0: Vector3 = grid_p[iu2][0]
			var p_stbd0: Vector3 = grid_p[iu2][nv]
			var p_port1: Vector3 = grid_p[iu2 + 1][0]
			var p_stbd1: Vector3 = grid_p[iu2 + 1][nv]
			var in_hold := (iu2 >= 6 and iu2 < 16)
			if not in_hold:
				_emit_quad(st_hull, p_port0, p_stbd0, p_stbd1, p_port1, Vector3.UP, 0.22)
			else:
				# Narrowed inner cargo-hold well strictly <= 0.56 * hull_half_x_at(u, hold_floor_y) + flush side-deck stringers!
				var wh0 := 0.56 * hull_half_x_at(u0, hold_floor_y, beam, depth)
				var wh1 := 0.56 * hull_half_x_at(u1, hold_floor_y, beam, depth)
				var hp_top0 := Vector3(-wh0, p_port0.y, p_port0.z)
				var hs_top0 := Vector3(wh0, p_stbd0.y, p_stbd0.z)
				var hp_top1 := Vector3(-wh1, p_port1.y, p_port1.z)
				var hs_top1 := Vector3(wh1, p_stbd1.y, p_stbd1.z)
				var hp_bot0 := Vector3(-wh0, hold_floor_y, p_port0.z)
				var hs_bot0 := Vector3(wh0, hold_floor_y, p_stbd0.z)
				var hp_bot1 := Vector3(-wh1, hold_floor_y, p_port1.z)
				var hs_bot1 := Vector3(wh1, hold_floor_y, p_stbd1.z)
				# Port & starboard side-deck walkways
				_emit_quad(st_hull, p_port0, hp_top0, hp_top1, p_port1, Vector3.UP, 0.22)
				_emit_quad(st_hull, hs_top0, p_stbd0, p_stbd1, hs_top1, Vector3.UP, 0.22)
				# Recessed cargo hold floor & inner longitudinal hold bulkheads
				_emit_quad(st_hull, hp_bot0, hs_bot0, hs_bot1, hp_bot1, Vector3.UP, 0.22)
				_emit_quad(st_hull, hp_top0, hp_bot0, hp_bot1, hp_top1, Vector3.RIGHT, 0.22)
				_emit_quad(st_hull, hs_bot0, hs_top0, hs_top1, hs_bot1, Vector3.LEFT, 0.22)

	# Closed stern transom plate at iu == 0
	if iu_start == 0:
		var half_nv := int(nv / 2)
		for iv_t: int in range(half_nv):
			if is_skeleton and iv_t < 3:
				continue
			var lp0: Vector3 = grid_p[0][iv_t]
			var lp1: Vector3 = grid_p[0][iv_t + 1]
			var rp1: Vector3 = grid_p[0][nv - (iv_t + 1)]
			var rp0: Vector3 = grid_p[0][nv - iv_t]
			_emit_quad(st_hull, lp0, rp0, rp1, lp1, Vector3.FORWARD, 0.24)

	# Cargo-hold transverse end bulkheads
	if not is_skeleton and hold_i0 < hold_i1:
		for end_iu: int in [hold_i0, hold_i1]:
			if (end_iu == iu_end and st_id == 2 and iu_end < nu) or (end_iu == iu_start and st_id == 2 and iu_start > 0):
				continue # Leave amidships fracture open to expose broken ribs!
			var ue := float(end_iu) / float(nu)
			var whe := 0.56 * hull_half_x_at(ue, hold_floor_y, beam, depth)
			var she := hull_sheer_y(ue, depth)
			var ze := lerpf(-hull_len * 0.48, hull_len * 0.52, ue)
			var n_end := Vector3.BACK if end_iu == hold_i0 else Vector3.FORWARD
			_emit_quad(
				st_hull,
				Vector3(-whe, she, ze),
				Vector3(whe, she, ze),
				Vector3(whe, hold_floor_y, ze),
				Vector3(-whe, hold_floor_y, ze),
				n_end,
				0.24
			)

	st_hull.generate_tangents()
	var hmi := MeshInstance3D.new()
	hmi.name = "RustedSteelHull" + name_suffix
	hmi.mesh = st_hull.commit()
	hmi.material_override = ship_mat
	section_parent.add_child(hmi)

	# 2. Internal Curved Transverse Iron U-Ribs, Keel Box-Girder Spine & Torn Fracture Stringers
	var st_ribs := SurfaceTool.new()
	st_ribs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rib_step := 2
	for iu_r: int in range(maxi(2, iu_start + (0 if iu_start > 0 else 2)), mini(22, iu_end) + 1, rib_step):
		var ur := float(iu_r) / float(nu)
		var iv_lo := 0 if (is_skeleton or st_id in [1, 2, 4]) else 2
		var iv_hi := nv if (is_skeleton or st_id in [1, 2, 4]) else (nv - 2)
		_emit_transverse_rib(st_ribs, ur, hull_len, beam, depth, iv_lo, iv_hi, nv, 0.16 + 0.003 * hull_len, 0.085)

	# Heavy keel spine & bilge stringers (prominent in skeleton, split-wreck fracture, and breached hulls)
	var u_k0 := clampf(float(iu_start) / float(nu) + (0.0 if iu_start > 0 else 0.12), 0.10, 0.84)
	var u_k1 := clampf(float(iu_end) / float(nu) - (0.0 if iu_end < nu else 0.14), u_k0 + 0.04, 0.86)
	var z_k0 := lerpf(-hull_len * 0.48, hull_len * 0.52, u_k0)
	var z_k1 := lerpf(-hull_len * 0.48, hull_len * 0.52, u_k1)
	var keel_hw := minf(0.16, 0.35 * minf(hull_half_x_at(u_k0, -0.28, beam, depth), hull_half_x_at(u_k1, -0.28, beam, depth)))
	_emit_box(st_ribs, Vector3(0.0, -0.18, 0.5 * (z_k0 + z_k1)), Vector3(maxf(0.04, keel_hw * 2.0), 0.18, z_k1 - z_k0))

	if st_id == 2:
		# Jagged torn deck & bilge girders jutting out into the broken-backed amidships fracture gap!
		var u_brk := float(iu_end) / float(nu) if iu_end < nu else float(iu_start) / float(nu)
		var z_brk := lerpf(-hull_len * 0.48, hull_len * 0.52, u_brk)
		var dir_j := 1.0 if iu_end < nu else -1.0
		var sh_b := hull_sheer_y(u_brk, depth)
		var hx_b := 0.48 * hull_half_x_at(u_brk, hold_floor_y, beam, depth)
		for sgn_j: float in [-1.0, 1.0]:
			_emit_strut(
				st_ribs,
				Vector3(sgn_j * hx_b, hold_floor_y + 0.14, z_brk - dir_j * 0.6),
				Vector3(sgn_j * hx_b * 0.88, hold_floor_y + 0.04 + 0.14 * sgn_j, z_brk + dir_j * 1.15),
				0.09, 0.08
			)
			_emit_strut(
				st_ribs,
				Vector3(sgn_j * hx_b * 1.05, sh_b - 0.14, z_brk - dir_j * 0.5),
				Vector3(sgn_j * hx_b * 0.92, sh_b - 0.36, z_brk + dir_j * 0.95),
				0.10, 0.07
			)
	elif is_skeleton:
		# Low corroded transverse engine-room bulkhead stubs, 2 surviving deck-arch tie beams & curved longitudinal gunwale/bilge stringers!
		for u_bh: float in [0.22, 0.36]:
			var z_bh := lerpf(-hull_len * 0.48, hull_len * 0.52, u_bh)
			var y_bh_top := depth * 0.54
			var w_bh := 0.62 * hull_half_x_at(u_bh, 0.05, beam, depth)
			_emit_box(st_ribs, Vector3(0.0, 0.5 * (-0.20 + y_bh_top), z_bh), Vector3(w_bh * 2.0, y_bh_top + 0.20, 0.16))
		for u_tb: float in [0.25, 0.67]:
			var z_tb := lerpf(-hull_len * 0.48, hull_len * 0.52, u_tb)
			var y_tb := hull_sheer_y(u_tb, depth) - 0.16
			var du_tb := 0.14 / maxf(10.0, hull_len)
			var w_tb := 0.80 * minf(hull_half_x_at(u_tb - du_tb, y_tb - 0.10, beam, depth), hull_half_x_at(u_tb + du_tb, y_tb - 0.10, beam, depth))
			_emit_box(st_ribs, Vector3(0.0, y_tb, z_tb), Vector3(maxf(0.20, w_tb * 2.0), 0.16, 0.18))
		for iv_s: int in [1, 4, 12, 15]:
			var w_s := (float(iv_s) / float(nv) - 0.5) * 2.0
			var aw_s := absf(w_s)
			var is_gunwale_rail := (iv_s == 1 or iv_s == 15)
			for iu_s: int in range(2, 22):
				# Leave 1 torch-cut salvager breach gap along each upper gunwale stringer
				if is_gunwale_rail and ((iv_s == 1 and iu_s in [10, 11]) or (iv_s == 15 and iu_s in [13, 14])):
					continue
				var us0 := float(iu_s) / float(nu)
				var us1 := float(iu_s + 1) / float(nu)
				var zs0 := lerpf(-hull_len * 0.48, hull_len * 0.52, us0)
				var zs1 := lerpf(-hull_len * 0.48, hull_len * 0.52, us1)
				var pys0 := lerpf(-0.45, hull_sheer_y(us0, depth), pow(aw_s, 1.45)) - 0.08
				var pys1 := lerpf(-0.45, hull_sheer_y(us1, depth), pow(aw_s, 1.45)) - 0.08
				var hxs0 := hull_half_x_at(us0, pys0 - 0.08, beam, depth)
				var hxs1 := hull_half_x_at(us1, pys1 - 0.08, beam, depth)
				var p0_s := Vector3(signf(w_s) * hxs0 * 0.80, pys0, zs0)
				var p1_s := Vector3(signf(w_s) * hxs1 * 0.80, pys1, zs1)
				_emit_strut(st_ribs, p0_s, p1_s, 0.055, 0.065)

	st_ribs.generate_tangents()
	var rmi := MeshInstance3D.new()
	rmi.name = "InternalHullRibs" + name_suffix
	rmi.mesh = st_ribs.commit()
	rmi.material_override = ship_mat
	section_parent.add_child(rmi)

	if is_skeleton:
		_attach_section_vines(section_parent, hull_len, beam, depth, vine_mat, with_rust_garden, st_id, iu_start, iu_end, high_port_side, name_suffix)
		return

	# 3. Hull-Conforming Tapered Aft Poop Deckhouse, Hollow-Framed Open-Window Wheelhouse, Coamings & Forecastle
	var st_sup := SurfaceTool.new()
	st_sup.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_sup_geom := false

	if include_aft_cabin and iu_start <= 3 and iu_end >= 8:
		has_sup_geom = true
		var poop_y_top := depth * (1.36 if st_id == 4 else 1.48)
		var p_stations: Array = []
		for iu_p: int in range(3, 9):
			var up := float(iu_p) / float(nu)
			var zp := lerpf(-hull_len * 0.48, hull_len * 0.52, up)
			var shp := hull_sheer_y(up, depth)
			var y_bot := shp - 0.10 * depth
			# Strictly <= 0.68 * outer hull half-width at y_bot so zero corners can EVER poke out through the flared aft hull!
			var wp := 0.68 * hull_half_x_at(up, y_bot, beam, depth)
			p_stations.append({"z": zp, "yb": y_bot, "w": wp})

		for pi: int in range(p_stations.size() - 1):
			var s0: Dictionary = p_stations[pi]
			var s1: Dictionary = p_stations[pi + 1]
			var w0 := float(s0["w"])
			var w1 := float(s1["w"])
			var yb0 := float(s0["yb"])
			var yb1 := float(s1["yb"])
			var z0 := float(s0["z"])
			var z1 := float(s1["z"])
			# Port & starboard tapered poop side walls + poop roof deck
			_emit_quad(st_sup, Vector3(-w0, poop_y_top, z0), Vector3(-w1, poop_y_top, z1), Vector3(-w1, yb1, z1), Vector3(-w0, yb0, z0), Vector3.LEFT)
			_emit_quad(st_sup, Vector3(w1, poop_y_top, z1), Vector3(w0, poop_y_top, z0), Vector3(w0, yb0, z0), Vector3(w1, yb1, z1), Vector3.RIGHT)
			_emit_quad(st_sup, Vector3(-w0, poop_y_top, z0), Vector3(w0, poop_y_top, z0), Vector3(w1, poop_y_top, z1), Vector3(-w1, poop_y_top, z1), Vector3.UP)

		var sa: Dictionary = p_stations[0]
		var sf: Dictionary = p_stations[p_stations.size() - 1]
		var wa := float(sa["w"])
		var yba := float(sa["yb"])
		var za := float(sa["z"])
		var wf := float(sf["w"])
		var ybf := float(sf["yb"])
		var zf := float(sf["z"])
		_emit_quad(st_sup, Vector3(wa, poop_y_top, za), Vector3(-wa, poop_y_top, za), Vector3(-wa, yba, za), Vector3(wa, yba, za), Vector3.FORWARD)
		_emit_quad(st_sup, Vector3(-wf, poop_y_top, zf), Vector3(wf, poop_y_top, zf), Vector3(wf, ybf, zf), Vector3(-wf, ybf, zf), Vector3.BACK)

		# Upper Navigation Wheelhouse with true open rusted steel window frames (0 solid black box!)
		if st_id in [0, 1, 2]:
			var u_br0 := 0.185
			var u_br1 := 0.295
			var z_br0 := lerpf(-hull_len * 0.48, hull_len * 0.52, u_br0)
			var z_br1 := lerpf(-hull_len * 0.48, hull_len * 0.52, u_br1)
			var z_brc := 0.5 * (z_br0 + z_br1)
			var zl_br := z_br1 - z_br0
			var hw_br := 0.76 * float((p_stations[1] as Dictionary)["w"])
			var wt := 0.13
			var y_w0 := poop_y_top - 0.03
			var y_waist := poop_y_top + depth * 0.23
			var y_brow := poop_y_top + depth * 0.46
			var y_roof := poop_y_top + depth * 0.54
			var intact_roof := (st_id == 0)

			# Lower wheelhouse waist walls + interior rusted helm binnacle pedestal visible through the open windows
			_emit_box(st_sup, Vector3(0.0, 0.5 * (y_w0 + y_waist), z_br1 - wt * 0.5), Vector3(hw_br * 2.0, y_waist - y_w0, wt))
			_emit_box(st_sup, Vector3(-hw_br + wt * 0.5, 0.5 * (y_w0 + y_waist), z_brc), Vector3(wt, y_waist - y_w0, zl_br))
			_emit_box(st_sup, Vector3(hw_br - wt * 0.5, 0.5 * (y_w0 + y_waist), z_brc), Vector3(wt, y_waist - y_w0, zl_br))
			var aft_top := y_brow if intact_roof else (y_waist + depth * 0.11)
			_emit_box(st_sup, Vector3(0.0, 0.5 * (y_w0 + aft_top), z_br0 + wt * 0.5), Vector3(hw_br * 2.0, aft_top - y_w0, wt))
			_emit_box(st_sup, Vector3(0.0, poop_y_top + depth * 0.16, z_brc + zl_br * 0.12), Vector3(0.24, depth * 0.34, 0.24))

			# Hollow window corner posts & mullions (bent/truncated when gutted in States 1 & 2)
			var post_idx := 0
			for px_m: float in [-hw_br + wt * 0.5, -hw_br * 0.33, hw_br * 0.33, hw_br - wt * 0.5]:
				post_idx += 1
				if not intact_roof and post_idx == 3:
					continue
				var top_m := y_brow if intact_roof else (y_waist + depth * (0.14 + 0.05 * float(post_idx % 2)))
				_emit_strut(st_sup, Vector3(px_m, y_waist - 0.02, z_br1 - wt * 0.5), Vector3(px_m + (0.0 if intact_roof else 0.06), top_m, z_br1 - wt * 0.5), wt * 0.5, wt * 0.5)
			for sgn_s: float in [-1.0, 1.0]:
				var sx_m := sgn_s * (hw_br - wt * 0.5)
				var top_c := y_brow if intact_roof else (y_waist + depth * 0.16)
				_emit_strut(st_sup, Vector3(sx_m, y_waist - 0.02, z_br0 + wt * 0.5), Vector3(sx_m, top_c, z_br0 + wt * 0.5), wt * 0.5, wt * 0.5)
				if intact_roof:
					_emit_strut(st_sup, Vector3(sx_m, y_waist - 0.02, z_brc), Vector3(sx_m, y_brow, z_brc), wt * 0.45, wt * 0.45)

			if intact_roof:
				# Upper brow band, overhanging sun-visor roof slab & port/starboard open bridge-wing dodgers
				_emit_box(st_sup, Vector3(0.0, 0.5 * (y_brow + y_roof), z_brc + 0.09), Vector3(hw_br * 2.16, y_roof - y_brow, zl_br + 0.34))
				var wing_hw := minf(hw_br * 1.42, float((p_stations[2] as Dictionary)["w"]) * 1.08)
				_emit_box(st_sup, Vector3(0.0, poop_y_top + 0.04, z_brc), Vector3(wing_hw * 2.0, 0.08, zl_br * 0.76))
				for sgn_w: float in [-1.0, 1.0]:
					_emit_box(st_sup, Vector3(sgn_w * (wing_hw - 0.07), poop_y_top + depth * 0.13, z_brc), Vector3(0.14, depth * 0.24, zl_br * 0.76))

	# Raised midships cargo-hold hatch coaming walls & transverse hatch web beams
	if hold_i0 < hold_i1:
		has_sup_geom = true
		var coam_t := 0.18
		for iu_c: int in range(hold_i0, hold_i1):
			var uc0 := float(iu_c) / float(nu)
			var uc1 := float(iu_c + 1) / float(nu)
			var zc0 := lerpf(-hull_len * 0.48, hull_len * 0.52, uc0)
			var zc1 := lerpf(-hull_len * 0.48, hull_len * 0.52, uc1)
			var shc0 := hull_sheer_y(uc0, depth)
			var shc1 := hull_sheer_y(uc1, depth)
			var whc0 := 0.56 * hull_half_x_at(uc0, hold_floor_y, beam, depth)
			var whc1 := 0.56 * hull_half_x_at(uc1, hold_floor_y, beam, depth)
			var ch0 := depth * (0.16 if (st_id == 4 and iu_c >= 10) else 0.26)
			var ch1 := depth * (0.16 if (st_id == 4 and iu_c + 1 >= 10) else 0.26)
			for sgn_c: float in [-1.0, 1.0]:
				var xi0 := sgn_c * whc0
				var xo0 := sgn_c * (whc0 + coam_t)
				var xi1 := sgn_c * whc1
				var xo1 := sgn_c * (whc1 + coam_t)
				var yb_c0 := shc0 - 0.05 * depth
				var yb_c1 := shc1 - 0.05 * depth
				var yt_c0 := shc0 + ch0
				var yt_c1 := shc1 + ch1
				_emit_quad(st_sup, Vector3(xo0, yt_c0, zc0), Vector3(xo1, yt_c1, zc1), Vector3(xo1, yb_c1, zc1), Vector3(xo0, yb_c0, zc0), Vector3(sgn_c, 0.0, 0.0))
				_emit_quad(st_sup, Vector3(xi0, yt_c0, zc0), Vector3(xi1, yt_c1, zc1), Vector3(xi1, yb_c1, zc1), Vector3(xi0, yb_c0, zc0), Vector3(-sgn_c, 0.0, 0.0))
				_emit_quad(st_sup, Vector3(xi0, yt_c0, zc0), Vector3(xo0, yt_c0, zc0), Vector3(xo1, yt_c1, zc1), Vector3(xi1, yt_c1, zc1), Vector3.UP)

		for end_ic: int in [hold_i0, hold_i1]:
			if (end_ic == iu_end and st_id == 2 and iu_end < nu) or (end_ic == iu_start and st_id == 2 and iu_start > 0):
				continue
			var uec := float(end_ic) / float(nu)
			var zec := lerpf(-hull_len * 0.48, hull_len * 0.52, uec)
			var shec := hull_sheer_y(uec, depth)
			var whec := 0.56 * hull_half_x_at(uec, hold_floor_y, beam, depth) + coam_t
			_emit_box(st_sup, Vector3(0.0, shec + depth * 0.10, zec), Vector3(whec * 2.0, depth * 0.30, coam_t))

		if st_id in [0, 1]:
			for hbi: int in [8, 11, 14]:
				if hbi <= hold_i0 or hbi >= hold_i1:
					continue
				var ub := float(hbi) / float(nu)
				var zb := lerpf(-hull_len * 0.48, hull_len * 0.52, ub)
				var shb := hull_sheer_y(ub, depth)
				var whb := 0.55 * hull_half_x_at(ub, hold_floor_y, beam, depth)
				if st_id == 1 and hbi == 11:
					# Collapsed hatch web girder fallen diagonally down into the cargo hold!
					_emit_strut(st_sup, Vector3(-whb * 0.92, shb + depth * 0.16, zb), Vector3(whb * 0.80, hold_floor_y + 0.18, zb + 0.45), 0.12, 0.10)
				else:
					_emit_box(st_sup, Vector3(0.0, shb + depth * 0.18, zb), Vector3(whb * 2.0, 0.20, 0.24))

	# Forecastle winch plinth & twin bow mooring bollards seated strictly above bow sheer deck (`0` bow-flare clipping!)
	if include_fwd_rig and iu_end == nu:
		has_sup_geom = true
		var u_w0 := 0.77
		var u_w1 := 0.82
		var y_wd := minf(hull_sheer_y(u_w0, depth), hull_sheer_y(u_w1, depth)) - 0.03 * depth
		var hw_winch := 0.46 * hull_half_x_at(u_w1, y_wd, beam, depth)
		var z_wc := lerpf(-hull_len * 0.48, hull_len * 0.52, 0.5 * (u_w0 + u_w1))
		_emit_box(st_sup, Vector3(0.0, y_wd + depth * 0.14, z_wc), Vector3(maxf(0.32, hw_winch * 2.0), depth * 0.30, hull_len * 0.05))
		var u_bol := 0.86
		var y_bd := hull_sheer_y(u_bol, depth) - 0.02 * depth
		var x_bol := maxf(0.18, 0.40 * hull_half_x_at(u_bol, y_bd, beam, depth))
		var z_bol := lerpf(-hull_len * 0.48, hull_len * 0.52, u_bol)
		for sgn_b: float in [-1.0, 1.0]:
			_emit_box(st_sup, Vector3(sgn_b * x_bol, y_bd + 0.22, z_bol), Vector3(0.20, 0.46, 0.20))

	if has_sup_geom:
		st_sup.generate_tangents()
		var cab := MeshInstance3D.new()
		cab.name = "AftWheelhouseAndCoamings" + name_suffix
		cab.mesh = st_sup.commit()
		cab.material_override = ship_mat
		section_parent.add_child(cab)

	# 4. Uniform-Rust Exhaust Funnel & Forward Cargo Derrick Mast + Boom (varied by intactness state!)
	if include_aft_cabin and st_id in [0, 1]:
		var fun := CylinderMesh.new()
		var intact_fun := (st_id == 0)
		fun.top_radius = beam * (0.075 if intact_fun else 0.088)
		fun.bottom_radius = beam * 0.095
		fun.height = depth * (1.12 if intact_fun else 0.34)
		fun.radial_segments = 16
		var fmi := MeshInstance3D.new()
		fmi.name = "ExhaustFunnel" + name_suffix
		fmi.mesh = fun
		fmi.material_override = ship_mat
		var z_fun := lerpf(-hull_len * 0.48, hull_len * 0.52, 0.155)
		fmi.position = Vector3(0.0, depth * 1.46 + fun.height * 0.46, z_fun)
		fmi.rotation = Vector3(-0.15 if intact_fun else -0.26, 0.0, 0.0 if intact_fun else 0.18)
		section_parent.add_child(fmi)

	if include_fwd_rig and st_id in [0, 1, 2]:
		var u_mast := 0.72
		var z_mast := lerpf(-hull_len * 0.48, hull_len * 0.52, u_mast)
		var y_mdeck := hull_sheer_y(u_mast, depth) - 0.04 * depth
		var mast_h := hull_len * (0.25 if st_id == 0 else (0.12 if st_id == 1 else 0.09))
		var mast := CylinderMesh.new()
		mast.top_radius = 0.10 if st_id == 0 else 0.13
		mast.bottom_radius = 0.18
		mast.height = mast_h
		mast.radial_segments = 12
		var mmi := MeshInstance3D.new()
		mmi.name = "CargoDerrickMast" + name_suffix
		mmi.mesh = mast
		mmi.material_override = ship_mat
		mmi.position = Vector3(0.0, y_mdeck + mast_h * 0.48, z_mast)
		if st_id == 1:
			mmi.rotation = Vector3(0.10, 0.0, 0.14)
		elif st_id == 2:
			mmi.rotation = Vector3(0.22, 0.0, -0.26)
		section_parent.add_child(mmi)

		if st_id in [0, 1]:
			var boom := CylinderMesh.new()
			boom.top_radius = 0.07
			boom.bottom_radius = 0.12
			boom.height = hull_len * 0.23
			boom.radial_segments = 10
			var bmi := MeshInstance3D.new()
			bmi.name = "CargoDerrickBoom" + name_suffix
			bmi.mesh = boom
			bmi.material_override = ship_mat
			if st_id == 0:
				bmi.position = Vector3(0.0, y_mdeck + depth * 0.30 + boom.height * 0.30, z_mast - boom.height * 0.36)
				bmi.rotation.x = -0.88
			else:
				# Fallen derrick boom resting diagonally from mast heel across the starboard hatch coaming!
				var u_rest := 0.48
				var z_rest := lerpf(-hull_len * 0.48, hull_len * 0.52, u_rest)
				var x_rest := 0.56 * hull_half_x_at(u_rest, hold_floor_y, beam, depth)
				var y_rest := hull_sheer_y(u_rest, depth) + depth * 0.28
				var p_heel := Vector3(0.0, y_mdeck + 0.30, z_mast - 0.15)
				var p_tip := Vector3(x_rest, y_rest, z_rest)
				var mid_b := 0.5 * (p_heel + p_tip)
				var b_dir := (p_tip - p_heel).normalized()
				var b_x := Vector3.UP.cross(b_dir)
				if b_x.length_squared() < 1e-5:
					b_x = Vector3.RIGHT
				else:
					b_x = b_x.normalized()
				var b_z := b_x.cross(b_dir).normalized()
				bmi.transform = Transform3D(Basis(b_x, b_dir, b_z), mid_b)
			section_parent.add_child(bmi)

	_attach_section_vines(section_parent, hull_len, beam, depth, vine_mat, with_rust_garden, st_id, iu_start, iu_end, high_port_side, name_suffix)


static func _attach_section_vines(
	section_parent: Node3D,
	hull_len: float,
	beam: float,
	depth: float,
	vine_mat: Material,
	with_rust_garden: bool,
	st_id: int,
	iu_start: int,
	iu_end: int,
	high_port_side: bool,
	name_suffix: String
) -> void:
	if not with_rust_garden or vine_mat == null:
		return
	var u_min := float(iu_start) / 24.0 + 0.03
	var u_max := float(iu_end) / 24.0 - 0.03
	if u_max <= u_min + 0.04:
		return
	var st_v := SurfaceTool.new()
	st_v.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_stem := Color(0.28, 0.22, 0.15)
	var c_leaf0 := Color(0.15, 0.36, 0.13)
	var c_leaf1 := Color(0.46, 0.32, 0.14)
	var emitted := 0
	for vi: int in range(16):
		var u_v := lerpf(0.14, 0.84, float(vi) / 15.0)
		if u_v < u_min or u_v > u_max:
			continue
		var sgn := -1.0 if (vi % 2 == 0) else 1.0
		# Skip corroded hull breach patches so vines never float in open air
		if st_id == 1:
			if sgn < 0.0 and u_v >= 0.48 and u_v <= 0.66:
				continue
			if sgn > 0.0 and u_v >= 0.27 and u_v <= 0.45:
				continue
		elif st_id == 4 and u_v >= 0.32 and u_v <= 0.66:
			if (sgn < 0.0 and high_port_side) or (sgn > 0.0 and not high_port_side):
				continue
		var vz := lerpf(-hull_len * 0.48, hull_len * 0.52, u_v)
		var bk_v := hull_beam_k(u_v)
		var sh_v := hull_sheer_y(u_v, depth)
		var aw_top := 0.50 if st_id == 3 else 0.98
		var stem_pts: Array[Vector3] = []
		var stem_r: Array[float] = []
		var stem_c: Array[Color] = []
		for si_v: int in range(6):
			var tv := float(si_v) / 5.0
			var aw_v := lerpf(0.28, aw_top, tv)
			var px_v := sgn * (pow(aw_v, 0.68) * beam * 0.5 * bk_v + 0.035)
			var py_v := lerpf(-0.32, sh_v + 0.06, pow(aw_v, 1.45))
			var wz_v := vz + sin(tv * 4.2 + float(vi) * 1.7) * 0.36
			var pt_v := Vector3(px_v, py_v, wz_v)
			stem_pts.append(pt_v)
			stem_r.append(lerpf(0.045, 0.018, tv))
			stem_c.append(c_stem)
			if si_v >= 1:
				for l_side: float in [-1.0, 1.0]:
					var lyaw := (PI * 0.5 if sgn > 0.0 else -PI * 0.5) + l_side * 0.85 + sin(float(vi + si_v)) * 0.25
					_add_curved_frond(st_v, pt_v, lyaw, 0.18, 0.28, 0.28 + 0.08 * float(si_v % 2), 0.16, c_leaf0, c_leaf1, 3)
		_add_tube(st_v, stem_pts, stem_r, stem_c, 5)
		emitted += 1
	if emitted > 0:
		var vmi := MeshInstance3D.new()
		vmi.name = "HulkvineRustGarden" + name_suffix
		vmi.mesh = st_v.commit()
		vmi.material_override = vine_mat
		section_parent.add_child(vmi)


static func build_rusted_vessel_hulk(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	hull_len: float,
	heel_rad: float,
	pitch_rad: float,
	rust_mat: Material,
	_steel_mat: Material,
	vine_mat: Material,
	with_rust_garden: bool,
	tag: String,
	wreck_state: int = -1
) -> Node3D:
	## Procedural 1K-PBR Pre-Breach Uniform-Rust Steel Working Vessel Hulk (`DBW` — 100% LFS-free!):
	## Hull-conforming tapered poop deckhouse (`0` hull-flare clipping!), open-framed wheelhouse windows,
	## enclosed cargo hold well + side-deck stringers, internal curved transverse U-ribs, and 5 distinct
	## structural intactness states (`0`: mostly intact coaster, `1`: gutted cabin + holed hull + fallen boom,
	## `2`: broken-backed split-in-two amidships wreck, `3`: scavenged 11-rib skeleton hulk, `4`: heavy-list rolled hulk).
	var st_id := _infer_wreck_state(tag, cx, cz, wreck_state)
	var patina_idx := posmod(tag.hash() + st_id, 5)
	var ship_mat := _uniform_ship_rust_mat(rust_mat, patina_idx)

	var gy := float(sampler.call("terrain_h", cx, cz))
	var sink_m := 0.52
	var eff_heel := heel_rad
	var eff_pitch := pitch_rad
	if st_id == 1:
		sink_m = 0.62
	elif st_id == 2:
		sink_m = 0.58
		eff_heel *= 0.65
	elif st_id == 3:
		sink_m = 0.24
		eff_heel *= 0.55
	elif st_id == 4:
		sink_m = 1.05
		var roll_sgn := 1.0 if heel_rad >= 0.0 else -1.0
		eff_heel = roll_sgn * (0.82 + 0.16 * absf(sin(cx * 0.13 + cz * 0.07)))

	var root := Node3D.new()
	root.name = tag
	root.position = Vector3(cx, gy - sink_m, cz)
	root.rotation = Vector3(eff_pitch, yaw, eff_heel)
	root.set_meta("dbw_wreck", true)
	root.set_meta("dbw_wreck_state", st_id)
	root.set_meta("dbw_hull_len", hull_len)
	parent.add_child(root)

	var beam := hull_len * 0.23
	var depth := hull_len * 0.14
	var high_port := (eff_heel > 0.0) # Positive Z-roll lifts port (-X) side upward

	if st_id == 2:
		# Broken-backed wreck split cleanly in two halves amidships with exposed curved U-ribs & torn girders!
		var stern_half := Node3D.new()
		stern_half.name = "BrokenSternHalf"
		stern_half.position = Vector3(-0.32, -0.20, -1.05)
		stern_half.rotation = Vector3(-0.10, -0.05, -0.11)
		stern_half.set_meta("dbw_hull_section", true)
		root.add_child(stern_half)
		_build_vessel_section(stern_half, hull_len, beam, depth, ship_mat, vine_mat, with_rust_garden, st_id, 0, 10, true, false, high_port, "_Stern")

		var bow_half := Node3D.new()
		bow_half.name = "BrokenBowHalf"
		bow_half.position = Vector3(0.82, -0.26, 1.25)
		bow_half.rotation = Vector3(0.13, 0.16, 0.14)
		bow_half.set_meta("dbw_hull_section", true)
		root.add_child(bow_half)
		_build_vessel_section(bow_half, hull_len, beam, depth, ship_mat, vine_mat, with_rust_garden, st_id, 12, 24, false, true, high_port, "_Bow")
	else:
		root.set_meta("dbw_hull_section", true)
		_build_vessel_section(root, hull_len, beam, depth, ship_mat, vine_mat, with_rust_garden, st_id, 0, 24, true, true, high_port, "")

	return root


static func _build_dry_harbor_quay_and_crane(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	conc_mat: Material,
	steel_mat: Material,
	rust_mat: Material,
	idx: int
) -> void:
	# High-and-dry concrete pier deck (`32 m x 10.5 m`) perched on 10 exposed `11 m`-tall concrete pilings above the drained mudcrack harbor floor, topped by an industrial lattice portal gantry crane!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "DryHarborQuayPier_%d" % idx
	root.position = Vector3(cx, gy, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	var deck_h := 9.2
	var deck_bm := BoxMesh.new()
	deck_bm.size = Vector3(10.5, 1.35, 32.0)
	var dmi := MeshInstance3D.new()
	dmi.name = "ConcreteQuayDeck"
	dmi.mesh = deck_bm
	dmi.material_override = conc_mat
	dmi.position = Vector3(0.0, deck_h, 0.0)
	root.add_child(dmi)

	var pile := CylinderMesh.new()
	pile.top_radius = 0.52
	pile.bottom_radius = 0.58
	pile.height = deck_h + 3.5
	pile.radial_segments = 16
	for pi: int in range(5):
		var pz := -13.0 + float(pi) * 6.5
		for sgn: float in [-1.0, 1.0]:
			var pmi := MeshInstance3D.new()
			pmi.name = "ExposedHarborPile_%d_%d" % [pi, 0 if sgn < 0.0 else 1]
			pmi.mesh = pile
			pmi.material_override = conc_mat
			pmi.position = Vector3(sgn * 3.8, (deck_h - 3.5) * 0.5, pz)
			root.add_child(pmi)

	# Industrial Rusted-Steel Portal Gantry Crane astride the dry concrete pier deck (`0` rock-blob cab!)
	var cw := Color.WHITE
	for lx: float in [-3.4, 3.4]:
		for lz: float in [-3.4, 3.4]:
			var p_foot := Vector3(lx, deck_h + 0.4, lz)
			var p_mid := Vector3(lx * 0.80, deck_h + 6.0, lz * 0.80)
			var p_top := Vector3(lx * 0.58, deck_h + 11.4, lz * 0.58)
			OrganicLoft.build_continuous_limb(root, [p_foot, p_mid, p_top], [0.24, 0.21, 0.18], [cw, cw, cw], steel_mat, 8, 2)
		# Horizontal portal tie-girder & X-brace along Z
		OrganicLoft.build_continuous_limb(
			root, [Vector3(lx * 0.80, deck_h + 6.0, -2.72), Vector3(lx * 0.80, deck_h + 6.0, 2.72)],
			[0.14, 0.14], [cw, cw], steel_mat, 6, 1
		)
	for lz2: float in [-2.72, 2.72]:
		OrganicLoft.build_continuous_limb(
			root, [Vector3(-2.72, deck_h + 6.0, lz2), Vector3(2.72, deck_h + 6.0, lz2)],
			[0.14, 0.14], [cw, cw], steel_mat, 6, 1
		)

	# Portal turntable deck + slewing ring + angular steel machinery house + cantilevered glazed operator cab
	var plat_bm := BoxMesh.new()
	plat_bm.size = Vector3(4.6, 0.48, 4.8)
	var pl_mi := MeshInstance3D.new()
	pl_mi.name = "CranePortalTable"
	pl_mi.mesh = plat_bm
	pl_mi.material_override = steel_mat
	pl_mi.position = Vector3(0.0, deck_h + 11.55, 0.0)
	root.add_child(pl_mi)

	var slew_cyl := CylinderMesh.new()
	slew_cyl.top_radius = 1.65
	slew_cyl.bottom_radius = 1.75
	slew_cyl.height = 0.52
	slew_cyl.radial_segments = 18
	var sl_mi := MeshInstance3D.new()
	sl_mi.name = "CraneSlewingRing"
	sl_mi.mesh = slew_cyl
	sl_mi.material_override = steel_mat
	sl_mi.position = Vector3(0.0, deck_h + 12.0, 0.0)
	root.add_child(sl_mi)

	var house_bm := BoxMesh.new()
	house_bm.size = Vector3(3.1, 2.35, 4.6)
	var hs_mi := MeshInstance3D.new()
	hs_mi.name = "CraneMachineryHouse"
	hs_mi.mesh = house_bm
	hs_mi.material_override = rust_mat
	hs_mi.position = Vector3(0.0, deck_h + 13.38, -0.45)
	root.add_child(hs_mi)

	var c_wt := BoxMesh.new()
	c_wt.size = Vector3(3.3, 1.65, 1.35)
	var cw_mi := MeshInstance3D.new()
	cw_mi.name = "CraneCounterweight"
	cw_mi.mesh = c_wt
	cw_mi.material_override = conc_mat
	cw_mi.position = Vector3(0.0, deck_h + 13.0, -3.1)
	root.add_child(cw_mi)

	var op_bm := BoxMesh.new()
	op_bm.size = Vector3(1.45, 2.05, 1.75)
	var op_mi := MeshInstance3D.new()
	op_mi.name = "CraneOperatorCab"
	op_mi.mesh = op_bm
	op_mi.material_override = steel_mat
	op_mi.position = Vector3(1.15, deck_h + 13.30, 2.35)
	root.add_child(op_mi)

	# Twin-chord lattice jib boom + A-frame mast + twin backstay tie-rods + hanging hook block!
	var jib_tip := Vector3(0.0, deck_h + 22.8, 17.2)
	var a_apex := Vector3(0.0, deck_h + 18.2, 0.2)
	for jx: float in [-0.75, 0.75]:
		OrganicLoft.build_continuous_limb(
			root, [Vector3(jx, deck_h + 12.8, 1.6), jib_tip + Vector3(jx * 0.28, 0.0, 0.0)],
			[0.18, 0.11], [cw, cw], rust_mat, 7, 2
		)
		OrganicLoft.build_continuous_limb(
			root, [Vector3(jx * 1.15, deck_h + 14.3, -0.6), a_apex + Vector3(jx * 0.35, 0.0, 0.0)],
			[0.14, 0.10], [cw, cw], steel_mat, 6, 1
		)
		OrganicLoft.build_continuous_limb(
			root, [a_apex + Vector3(jx * 0.35, 0.0, 0.0), jib_tip + Vector3(jx * 0.28, 0.0, 0.0)],
			[0.055, 0.055], [cw, cw], steel_mat, 6, 1
		)
		OrganicLoft.build_continuous_limb(
			root, [a_apex + Vector3(jx * 0.35, 0.0, 0.0), Vector3(jx * 1.1, deck_h + 13.8, -2.9)],
			[0.06, 0.06], [cw, cw], steel_mat, 6, 1
		)
	# Vertical hoist cable & hook block suspended from jib tip
	OrganicLoft.build_continuous_limb(
		root, [jib_tip, Vector3(jib_tip.x, deck_h + 12.6, jib_tip.z)],
		[0.045, 0.045], [cw, cw], steel_mat, 6, 1
	)
	var hk_bm := BoxMesh.new()
	hk_bm.size = Vector3(0.55, 0.75, 0.42)
	var hk_mi := MeshInstance3D.new()
	hk_mi.name = "CraneHookBlock"
	hk_mi.mesh = hk_bm
	hk_mi.material_override = rust_mat
	hk_mi.position = Vector3(jib_tip.x, deck_h + 12.4, jib_tip.z)
	root.add_child(hk_mi)


static func _build_breached_concrete_dam_monolith(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	conc_mat: Material,
	rust_mat: Material,
	sgn_breach: float
) -> void:
	# Colossal sheared concrete gravity-dam abutment (`26 m` tall battered monolith) bristling with bent rusted steel rebar rods at the fracture face!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "BreachedGravityDamAbutment_" + ("W" if sgn_breach < 0.0 else "E")
	root.position = Vector3(cx, gy, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := 26.0
	var p_b0 := Vector3(-24.0, -4.0, -11.0)
	var p_b1 := Vector3(24.0, -4.0, -11.0)
	var p_b2 := Vector3(24.0, -4.0, 11.0)
	var p_b3 := Vector3(-24.0, -4.0, 11.0)
	var p_t0 := Vector3(-24.0, h, -5.5)
	var p_t1 := Vector3(18.0, h, -5.5)
	var p_t2 := Vector3(21.0, h, 5.5)
	var p_t3 := Vector3(-24.0, h, 5.5)
	for quad: Array in [
		[p_t0, p_t1, p_t2, p_t3],
		[p_t0, p_b0, p_b1, p_t1],
		[p_t1, p_b1, p_b2, p_t2],
		[p_t2, p_b2, p_b3, p_t3],
		[p_t3, p_b3, p_b0, p_t0],
	]:
		var q0 := quad[0] as Vector3
		var q1 := quad[1] as Vector3
		var q2 := quad[2] as Vector3
		var q3 := quad[3] as Vector3
		var nrm := ((q1 - q0).cross(q2 - q0)).normalized()
		for vp: Vector3 in [q0, q1, q2, q0, q2, q3]:
			st.set_normal(nrm)
			st.set_uv(Vector2(vp.x + vp.z, vp.y) * 0.16)
			st.add_vertex(vp)
	st.generate_tangents()
	var dmi := MeshInstance3D.new()
	dmi.mesh = st.commit()
	dmi.material_override = conc_mat
	root.add_child(dmi)

	# 16 bent rusted steel rebar rods jutting out of the sheared breach face (`+X`)!
	var cw := Color.WHITE
	for ri: int in range(16):
		var ry := 2.5 + float(ri % 8) * 2.8
		var rz := -4.2 + float(ri / 8) * 8.4 + sin(float(ri) * 1.9) * 1.8
		var pts_rb: Array[Vector3] = [
			Vector3(19.0, ry, rz),
			Vector3(23.5, ry - 0.6 + sin(float(ri)) * 0.8, rz + 0.9),
			Vector3(26.8, ry - 2.1, rz + 1.8),
		]
		var rads_rb: Array[float] = [0.11, 0.09, 0.06]
		var cols_rb: Array[Color] = [cw, cw, cw]
		OrganicLoft.build_continuous_limb(root, pts_rb, rads_rb, cols_rb, rust_mat, 7, 2)


static func build_flora_prototypes(flora_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "db")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "db", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.42 if stg == 4 else 0.0
	var c_bark := Color(0.32, 0.24, 0.18).lerp(Color(0.40, 0.38, 0.34), dead_k)

	if sp == "hypertree_buttress":
		var h_ht := 15.5 * sc
		var c_can := Color(0.14, 0.38, 0.16).lerp(Color(0.36, 0.34, 0.28), dead_k)
		for bi: int in range(4):
			var ba := float(bi) * TAU / 4.0 + 0.3
			var bd := Vector3(sin(ba), 0.0, cos(ba))
			_add_tube(st, [bd * (1.8 * sc) + Vector3(0.0, -0.35, 0.0), Vector3(0.0, h_ht * 0.28, 0.0)], [0.24 * sc, 0.18 * sc], [c_bark, c_bark], 7)
		_add_tube(st, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, h_ht * 0.88, 0.0)], [0.46 * sc, 0.12 * sc], [c_bark, c_bark], 8)
		for ci: int in range(7):
			var ca := float(ci) * TAU / 7.0
			_add_curved_frond(st, Vector3(0.0, h_ht * 0.88, 0.0), ca, 0.18, 0.24, 3.2 * sc, 1.15 * sc, c_can * 0.85, c_can * 1.18, 5)

	elif sp in ["strand_tamarisk", "saxaul", "poplar"]:
		var h_st := (7.8 if sp == "poplar" else 3.6) * sc
		var c_tl := (Color(0.68, 0.44, 0.48) if sp == "strand_tamarisk" else Color(0.44, 0.52, 0.26)).lerp(Color(0.40, 0.38, 0.32), dead_k)
		_add_tube(st, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, h_st * 0.45, 0.0)], [0.18 * sc, 0.12 * sc], [c_bark, c_bark], 7)
		for br: int in range(4):
			var ba2 := float(br) * TAU / 4.0 + 0.4
			var tip := Vector3(sin(ba2) * 1.15 * sc, h_st * 0.88, cos(ba2) * 1.15 * sc)
			_add_tube(st, [Vector3(0.0, h_st * 0.45, 0.0), tip], [0.09 * sc, 0.03 * sc], [c_bark, c_bark], 6)
			for fi: int in range(5):
				_add_curved_frond(st, tip, float(fi) * TAU / 5.0, 0.22, 0.30, 0.95 * sc, 0.32 * sc, c_tl * 0.86, c_tl * 1.12, 4)

	elif sp in ["hulkvine", "rustfern", "moat_epiphyte", "slag_mustard", "breach_thistle"]:
		var c_base := Color(0.20, 0.40, 0.16).lerp(Color(0.38, 0.35, 0.28), dead_k)
		var c_tip := Color(0.62, 0.32, 0.16) if sp in ["hulkvine", "rustfern"] else (Color(0.76, 0.64, 0.18) if sp == "slag_mustard" else Color(0.58, 0.28, 0.56))
		c_tip = c_tip.lerp(Color(0.42, 0.38, 0.30), dead_k)
		for li: int in range(9):
			var la := float(li) * TAU / 9.0
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), la, 0.58, 0.40, 0.95 * sc, 0.18 * sc, c_base, c_tip, 5)

	else:
		# Halophytes, mudcrack herbs & concrete/rivet mosses (`calcitebush`, `siltsedge`, `mudcrack_goosefoot`, `rebar_moss`, `bilge_rush`, `alkali_atriplex`, `rivet_lichen`)
		var cb := Color(0.32, 0.42, 0.28).lerp(Color(0.40, 0.38, 0.32), dead_k)
		var ct := (Color(0.70, 0.68, 0.60) if sp in ["calcitebush", "alkali_atriplex"] else Color(0.46, 0.54, 0.30)).lerp(Color(0.44, 0.40, 0.34), dead_k)
		for gi: int in range(10):
			var ga := float(gi) * TAU / 10.0
			_add_curved_frond(st, Vector3(0.0, -0.05, 0.0), ga, 0.78, 0.38, 0.68 * sc, 0.10 * sc, cb, ct, 4)

	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_wrecks_and_salvage(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	postapoc_kit: Dictionary,
	tents_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "DamBasinsWrecksAndQuays"
	parent.add_child(grp)

	var wrecks_built := 0
	var quays_built := 0
	var dam_stubs := 0
	var buildings_placed := 0
	var camp_anchor := Vector2(-32.0, -24.0)

	if station_id == "port":
		# 2 High-and-Dry Exposed-Piling Concrete Harbor Quays + Gantry Cranes (`0` water!)
		_build_dry_harbor_quay_and_crane(grp, sampler, -42.0, -18.0, 0.12, mats["concrete_slab"] as Material, mats["dark_steel"] as Material, mats["hull_rust"] as Material, 0)
		_build_dry_harbor_quay_and_crane(grp, sampler, 46.0, -22.0, -0.10, mats["concrete_slab"] as Material, mats["dark_steel"] as Material, mats["hull_rust"] as Material, 1)
		quays_built = 2
		avoid_2d.append(Vector3(-42.0, -18.0, 20.0))
		avoid_2d.append(Vector3(46.0, -22.0, 20.0))

		# 3 Heeled Pre-Breach Rusted Steel Working Vessel Hulks stranded on the cracked mud harbor bed (`0` LFS `port-ships.glb`!)
		var port_states: Array[int] = [0, 1, 3]
		for w_rec: Array in [
			[-8.0, 8.0, 0.42, 46.0, 0.28, -0.05],
			[24.0, 32.0, -0.65, 34.0, -0.34, 0.06],
			[-56.0, 38.0, 1.15, 29.0, 0.22, 0.04],
		]:
			build_rusted_vessel_hulk(
				grp, sampler, float(w_rec[0]), float(w_rec[1]), float(w_rec[2]), float(w_rec[3]),
				float(w_rec[4]), float(w_rec[5]), mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, true, "PortStrandedVessel_%d" % wrecks_built,
				port_states[wrecks_built % port_states.size()]
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(w_rec[0]), float(w_rec[1]), float(w_rec[3]) * 0.45))

		for b_rec: Array in [
			[postapoc_kit, "watchtower#0", -22.0, -44.0, 0.25],
			[tents_kit, "tn-camp-halt#0", -34.0, -52.0, 0.40],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, b_rec[0] as Dictionary, str(b_rec[1]), "DbPortSalvage_%d" % buildings_placed, float(b_rec[2]), float(b_rec[3]), float(b_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec[2]), float(b_rec[3]), 8.5))
		camp_anchor = Vector2(-26.0, -46.0)

	elif station_id == "graveyard":
		# Twin Sheared Rebar-Bristling Concrete Gravity-Dam Abutments flanking the West Notch Breach Throat (`0` water!)
		_build_breached_concrete_dam_monolith(grp, sampler, -68.0, -34.0, 0.14, mats["concrete_slab"] as Material, mats["hull_rust"] as Material, -1.0)
		_build_breached_concrete_dam_monolith(grp, sampler, 68.0, -34.0, 3.00, mats["concrete_slab"] as Material, mats["hull_rust"] as Material, 1.0)
		dam_stubs = 2
		avoid_2d.append(Vector3(-68.0, -34.0, 26.0))
		avoid_2d.append(Vector3(68.0, -34.0, 26.0))

		# 13 Jammed Rusted Steel Ship Hulks swept into the breach choke-point across all 5 intactness states!
		var rng_w := KRand.Stream.new(0x44424759)
		var graveyard_states: Array[int] = [4, 0, 3, 1, 3, 2, 4, 0, 0, 1, 2, 3, 4]
		for wi: int in range(13):
			var wx := -52.0 + float(wi % 4) * 34.0 + (rng_w.next() - 0.5) * 14.0
			var wz := -18.0 + float(wi / 4) * 32.0 + (rng_w.next() - 0.5) * 12.0
			var wlen := 24.0 + 22.0 * rng_w.next()
			var heel := (rng_w.next() - 0.5) * 0.72
			var pitch := (rng_w.next() - 0.5) * 0.22
			build_rusted_vessel_hulk(
				grp, sampler, wx, wz, rng_w.next() * TAU, wlen, heel, pitch,
				mats["hull_rust"] as Material, mats["dark_steel"] as Material, mats["flora_vcol"] as Material,
				(wi % 2 == 0), "BreachJamHulk_%d" % wi, graveyard_states[wi]
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(wx, wz, wlen * 0.36))

		for bg_rec: Array in [
			[postapoc_kit, "watchtower#0", -44.0, -68.0, 0.30],
			[postapoc_kit, "longhouse#0", -26.0, -74.0, 0.12],
			[postapoc_kit, "barricade#0", -12.0, -62.0, -0.20],
			[tents_kit, "tn-camp-halt#0", -54.0, -78.0, 0.45],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, bg_rec[0] as Dictionary, str(bg_rec[1]), "DbGraveyardSalvage_%d" % buildings_placed, float(bg_rec[2]), float(bg_rec[3]), float(bg_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(bg_rec[2]), float(bg_rec[3]), 8.5))
		camp_anchor = Vector2(-34.0, -68.0)

	else:
		# `east` (+1,050 m Korona moat recession strandlines): 6 Hulks half-swallowed by hypertrees & lush `hulkvine` rust gardens!
		var east_wrecks := [
			[-18.0, 4.0, 0.52, 42.0, 0.26],
			[28.0, -12.0, -0.85, 36.0, -0.32],
			[-48.0, 34.0, 1.30, 31.0, 0.24],
			[46.0, 38.0, -0.35, 38.0, -0.28],
			[4.0, -48.0, 0.95, 28.0, 0.30],
			[-64.0, -26.0, -1.15, 33.0, -0.22],
		]
		var east_states: Array[int] = [1, 3, 0, 2, 4, 1]
		for ew: Array in east_wrecks:
			build_rusted_vessel_hulk(
				grp, sampler, float(ew[0]), float(ew[1]), float(ew[2]), float(ew[3]),
				float(ew[4]), 0.04, mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, true, "EastMoatRustGardenHulk_%d" % wrecks_built,
				east_states[wrecks_built % east_states.size()]
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(ew[0]), float(ew[1]), float(ew[3]) * 0.38))

		for be_rec: Array in [
			[postapoc_kit, "longhouse#0", -32.0, -46.0, 0.35],
			[tents_kit, "tn-camp-halt#0", -46.0, -38.0, 0.20],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, be_rec[0] as Dictionary, str(be_rec[1]), "DbEastSalvage_%d" % buildings_placed, float(be_rec[2]), float(be_rec[3]), float(be_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(be_rec[2]), float(be_rec[3]), 8.5))
		camp_anchor = Vector2(-36.0, -42.0)

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 5.5, camp_anchor.y - 4.5, 6.0))

	return {
		"wrecks_built": wrecks_built,
		"quays_built": quays_built,
		"dam_stubs": dam_stubs,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	var tx0 := anchor.x + 5.5
	var tz0 := anchor.y - 4.5
	var specs := [
		["pre_breach_hull_plate", Vector2(0.0, 0.0), Vector3(1.25, 0.34, 0.72), "dark_steel"],
		["salvaged_bronze_propellers", Vector2(1.55, 0.20), Vector3(0.88, 0.46, 0.88), "bronze_prop"],
		["rebar_iron_bundles", Vector2(2.90, -0.15), Vector3(1.18, 0.38, 0.56), "hull_rust"],
		["calcite_marl_blocks", Vector2(0.55, 1.35), Vector3(0.92, 0.48, 0.68), "calcite_tufa"],
		["hulkvine_tannin_bales", Vector2(2.10, 1.45), Vector3(0.86, 0.56, 0.70), "concrete_slab"],
	]
	var placed := 0
	for si: int in range(specs.size()):
		var sr: Array = specs[si]
		var off: Vector2 = sr[1]
		var sz: Vector3 = sr[2]
		var px := tx0 + off.x
		var pz := tz0 + off.y
		var py := float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "DbTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.09, mats[str(sr[3])] as Material, 5601 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.60
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "DbKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.78, 1.65, 0.34), 0.07, mats["concrete_slab"] as Material, 5699, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "DbKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.54, 0.36)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("dambasin " + station_id)
	pq.position = Vector3(sx, sy + 0.90, sz_p + 0.21)
	parent.add_child(pq)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "DamBasins5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"port":
			weights = {
				"hulkvine": 115, "rustfern": 95, "calcitebush": 130, "siltsedge": 145,
				"mudcrack_goosefoot": 135, "rebar_moss": 95, "strand_tamarisk": 55,
				"alkali_atriplex": 120, "rivet_lichen": 85, "saxaul": 45,
			}
		"graveyard":
			weights = {
				"hulkvine": 135, "rustfern": 110, "rebar_moss": 125, "slag_mustard": 115,
				"breach_thistle": 125, "calcitebush": 95, "siltsedge": 110, "rivet_lichen": 105,
				"strand_tamarisk": 45, "poplar": 35,
			}
		_:
			weights = {
				"hypertree_buttress": 58, "hulkvine": 185, "rustfern": 165, "moat_epiphyte": 145,
				"bilge_rush": 140, "rebar_moss": 130, "siltsedge": 135, "poplar": 45, "strand_tamarisk": 50,
			}

	var rng := KRand.Stream.new(0x4442464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0

	for sp: String in weights.keys():
		var target_n := int(weights[sp])
		var stages: Array = protos[sp]
		var is_tree := TREE_SPECIES.has(sp)
		var bucket_xforms: Array = [[], [], [], [], []]

		for _try_i: int in range(target_n * 7):
			var cur_cnt := 0
			for b_arr: Array in bucket_xforms:
				cur_cnt += b_arr.size()
			if cur_cnt >= target_n:
				break
			var px := (rng.next() * 2.0 - 1.0) * 245.0
			var pz := (rng.next() * 2.0 - 1.0) * 245.0
			var py := float(sampler.call("terrain_h", px, pz))
			if float(sampler.call("water_h", px, pz)) > py - 0.12:
				continue
			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z * 0.72:
					hit_avoid = true
					break
			if hit_avoid:
				continue
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if nrm.y < (0.72 if is_tree else 0.56):
				continue

			var r_st := rng.next()
			var stg := 3
			if r_st < 0.14:
				stg = 0
			elif r_st < 0.34:
				stg = 1
			elif r_st < 0.60:
				stg = 2
			elif r_st < 0.88:
				stg = 3
			else:
				stg = 4
			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.32 * rng.next(), 0.18 if is_tree else 0.58)
			(bucket_xforms[stg] as Array).append(xf)

		var sp_cnt := 0
		for stg_i: int in range(5):
			var arr: Array = bucket_xforms[stg_i]
			if arr.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = stages[stg_i] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "DbFlora_%s_s%d" % [sp, stg_i]
			mmi.multimesh = mm
			mmi.set_meta("species", sp)
			mmi.set_meta("growth_stage", stg_i)
			grp.add_child(mmi)
			stage_totals[stg_i] += arr.size()
			sp_cnt += arr.size()
		if sp_cnt > 0:
			species_present += 1
			total_flora += sp_cnt

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"stage_totals": stage_totals,
	}
