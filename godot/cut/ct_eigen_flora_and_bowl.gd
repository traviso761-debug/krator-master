extends RefCounted
## Godot-Native 5-Stage Eigenweapon-Warped & Neighbor-Read-In Flora (`18` Species),
## `CUT.field(x, z)` Orthogonal Radial/Tangential Combing (`25° * s`), Strict `{0.7, 1.0, 1.4}`
## Discrete Eigenvalue Size Quantisation, Clean Mathematical Spherical Void Bites out of
## `hyperbamboo` Culms (Exposing Hollow Chambers & Horizontal Node Septa!) and Boulders,
## Crepuscular Ice-Blue `hecho` Dusk/Dawn Ghost Echo Culms (`floor` ONLY, `sunAlt ∈ [-8°, +6°]`),
## 3-Size `measuremelon` Terraces (`14%` Permanently `stuck`), Nested Non-Touching `circlelichen`
## Rings on the Unweathered `28°` Polished Cut Face, Hydrated `dilihan.glb` / `dilihan-landmarks.glb`
## + Godot-Native 1K-PBR Republican Astro-Watch Observatory (`0` `313 MB` `highlands-republican.glb`!),
## 5 Trade Goods & `KScript` Plaques (`godot/cut/ct_eigen_flora_and_bowl.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"hyperbamboo",
	"hyperbamboo_bitten",
	"ringreed",
	"rankgrass",
	"measuremelon",
	"circlelichen",
	"glowwillow",
	"greattrumpet",
	"paperbark",
	"ghostgum",
	"tree_aloe_ranked",
	"parasol_pine",
	"spire_cedar",
	"crag_pine",
	"rowan_stuck",
	"mist_palm",
	"stepfern",
	"plumbvine",
]

const TREE_SPECIES: Array[String] = [
	"hyperbamboo",
	"hyperbamboo_bitten",
	"glowwillow",
	"greattrumpet",
	"paperbark",
	"ghostgum",
	"parasol_pine",
	"spire_cedar",
	"crag_pine",
	"rowan_stuck",
	"mist_palm",
]

const EIGEN_SIZES: Array[float] = [0.7, 1.0, 1.4]
const STAGE_SCALES: Array[float] = [0.26, 0.52, 0.82, 1.05, 0.90]
const BOWL_FOCUS := Vector2(0.0, -420.0)


static func warp_strength(station_id: String) -> float:
	match station_id:
		"floor":
			return 0.80
		"wall":
			return 0.25
		_:
			return 0.0


static func cut_field_dir(x: float, z: float) -> Vector2:
	## Residual Eigenweapon vector field `CUT.field(x, z)`: concentric alternating radial &
	## tangential bands around the Eigenweapon sphere focus `BOWL_FOCUS` every `36.0 m`!
	var dv := Vector2(x, z) - BOWL_FOCUS
	var r := maxf(dv.length(), 0.001)
	var rad_v := dv / r
	var tan_v := Vector2(-rad_v.y, rad_v.x)
	var band := int(floor(r / 36.0)) % 2
	return rad_v if band == 0 else tan_v


static func quantize_eigen_scale(u01: float) -> float:
	if u01 < 0.3333:
		return 0.7
	elif u01 < 0.6667:
		return 1.0
	return 1.4


static func _combed_xform(
	px: float,
	py: float,
	pz: float,
	nrm: Vector3,
	yaw: float,
	sc: float,
	tilt_k: float,
	comb_dir2: Vector2,
	comb_rad: float
) -> Transform3D:
	var up_v := Vector3.UP.lerp(nrm, tilt_k).normalized()
	if comb_rad > 0.001 and comb_dir2.length_squared() > 1e-5:
		var c3 := Vector3(comb_dir2.x, 0.0, comb_dir2.y).normalized()
		up_v = (up_v * cos(comb_rad) + c3 * sin(comb_rad)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right_v := up_v.cross(fwd)
	if right_v.length_squared() < 1e-5:
		right_v = up_v.cross(Vector3.RIGHT)
	right_v = right_v.normalized()
	var fwd_v := right_v.cross(up_v).normalized()
	return Transform3D(Basis(right_v * sc, up_v * sc, fwd_v * sc), Vector3(px, py, pz))


static func _add_tube(
	st: SurfaceTool,
	pts: Array,
	rads: Array,
	cols: Array,
	segs: int = 8
) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		var t_dir: Vector3
		if i == 0:
			t_dir = ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized()
		elif i == n - 1:
			t_dir = ((pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)).normalized()
		else:
			t_dir = ((pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)).normalized()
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
			rp.append((pts[i] as Vector3) + nrm * float(rads[i]))
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2] as Color
		var c1 := cols[i2 + 1] as Color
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
	segs: int = 4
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
		rows_l.append(cp - side * (w * 0.5))
		rows_c.append(cp + Vector3(0.0, w * 0.12, 0.0))
		rows_r.append(cp + side * (w * 0.5))
		rows_n.append((Vector3.UP - dir_xz * (0.20 - 0.45 * u)).normalized())
		rows_col.append(col_base.lerp(col_tip, u))
	for i2: int in range(segs):
		var c0 := rows_col[i2]
		var c1 := rows_col[i2 + 1]
		var n0 := rows_n[i2]
		var n1 := rows_n[i2 + 1]
		for tri: Array in [
			[rows_l[i2], rows_c[i2], rows_l[i2 + 1], n0, n0, n1, c0, c0, c1],
			[rows_l[i2 + 1], rows_c[i2], rows_c[i2 + 1], n1, n0, n1, c1, c0, c1],
			[rows_c[i2], rows_r[i2], rows_c[i2 + 1], n0, n0, n1, c0, c0, c1],
			[rows_c[i2 + 1], rows_r[i2], rows_r[i2 + 1], n1, n0, n1, c1, c0, c1],
		]:
			for k: int in range(3):
				st.set_color(tri[6 + k] as Color)
				st.set_normal(tri[3 + k] as Vector3)
				st.add_vertex(tri[k] as Vector3)


static func _build_bitten_hyperbamboo_culm(
	st: SurfaceTool,
	h_culm: float,
	r_base: float,
	with_spherical_bite: bool,
	dead_k: float
) -> void:
	## Builds a giant jade `hyperbamboo` culm (`1.92 atm` dense-air giant bamboo) with surveyor-level
	## horizontal node rings every `2.0 m` AND (when `with_spherical_bite == true`) a razor-sharp
	## mathematical spherical void bite excised out of the mid-culm wall, exposing the hollow golden
	## interior lumen and horizontal node septum diaphragm (`0` glow)!
	var jade_out := Color(0.16, 0.46, 0.22).lerp(Color(0.54, 0.48, 0.30), dead_k)
	var ring_col := Color(0.36, 0.60, 0.30).lerp(Color(0.62, 0.56, 0.36), dead_k)
	var lumen_in := Color(0.64, 0.56, 0.32)
	var septum_c := Color(0.56, 0.48, 0.26)

	# Offset the spherical Eigenweapon bite `(1.38 * r_base, 0.55 * r_base)` (`|xz| = 1.486 * r_base`)
	# with `bite_rad = 1.40 * r_base` so it excises a clean crescent window out of the front `~190 deg`
	# of the culm (exposing the hollow golden lumen & horizontal node septa!) while keeping a continuous
	# solid jade back-wall spine (`0` severed floating upper culms!)
	var bite_ctr := Vector3(r_base * 1.38, h_culm * 0.40, r_base * 0.55)
	var bite_rad := r_base * 1.40
	var ny := 28
	var na := 16
	var wall_t := 0.76 # inner radius = 0.76 * outer radius

	for iy: int in range(ny):
		var v0 := float(iy) / float(ny)
		var v1 := float(iy + 1) / float(ny)
		var y0 := lerpf(-0.25, h_culm, v0)
		var y1 := lerpf(-0.25, h_culm, v1)
		var ym := 0.5 * (y0 + y1)
		var ro0 := r_base * lerpf(1.0, 0.42, v0)
		var ro1 := r_base * lerpf(1.0, 0.42, v1)
		# Crisp raised horizontal surveyor-level bamboo node ring every `2.0 m`!
		var node_d := absf(fposmod(ym, 2.0) - 1.0)
		var is_ring := node_d > 0.88
		if is_ring:
			ro0 *= 1.12
			ro1 *= 1.12
		var ri0 := ro0 * wall_t
		var ri1 := ro1 * wall_t
		var col_e := ring_col if is_ring else jade_out

		for ia: int in range(na):
			var a0 := float(ia) * TAU / float(na)
			var a1 := float(ia + 1) * TAU / float(na)
			var am := 0.5 * (a0 + a1)
			var pm := Vector3(cos(am) * ro0, ym, sin(am) * ro0)
			if with_spherical_bite and pm.distance_to(bite_ctr) < bite_rad:
				continue

			var p00 := Vector3(cos(a0) * ro0, y0, sin(a0) * ro0)
			var p10 := Vector3(cos(a1) * ro0, y0, sin(a1) * ro0)
			var p01 := Vector3(cos(a0) * ro1, y1, sin(a0) * ro1)
			var p11 := Vector3(cos(a1) * ro1, y1, sin(a1) * ro1)
			var no0 := Vector3(cos(a0), 0.0, sin(a0))
			var no1 := Vector3(cos(a1), 0.0, sin(a1))
			for ov: Array in [[p00, no0], [p01, no0], [p10, no1], [p10, no1], [p01, no0], [p11, no1]]:
				st.set_color(col_e)
				st.set_normal(ov[1] as Vector3)
				st.add_vertex(ov[0] as Vector3)

			if with_spherical_bite:
				# Inner hollow bamboo chamber wall visible through the excised spherical bite!
				var q00 := Vector3(cos(a0) * ri0, y0, sin(a0) * ri0)
				var q10 := Vector3(cos(a1) * ri0, y0, sin(a1) * ri0)
				var q01 := Vector3(cos(a0) * ri1, y1, sin(a0) * ri1)
				var q11 := Vector3(cos(a1) * ri1, y1, sin(a1) * ri1)
				for iv_p: Array in [[q00, -no0], [q10, -no1], [q01, -no0], [q10, -no1], [q11, -no1], [q01, -no0]]:
					st.set_color(lumen_in)
					st.set_normal(iv_p[1] as Vector3)
					st.add_vertex(iv_p[0] as Vector3)

		# Horizontal internal bamboo node septum diaphragm at every `2.0 m` ring!
		if with_spherical_bite and is_ring and absf(ym - bite_ctr.y) < bite_rad * 1.45:
			for ia2: int in range(na):
				var sa0 := float(ia2) * TAU / float(na)
				var sa1 := float(ia2 + 1) * TAU / float(na)
				var c_sep := Vector3(0.0, ym, 0.0)
				var s0 := Vector3(cos(sa0) * ri0, ym, sin(sa0) * ri0)
				var s1 := Vector3(cos(sa1) * ri0, ym, sin(sa1) * ri0)
				for sv: Vector3 in [c_sep, s1, s0]:
					st.set_color(septum_c)
					st.set_normal(Vector3.UP)
					st.add_vertex(sv)
				for sv2: Vector3 in [c_sep, s0, s1]:
					st.set_color(septum_c.darkened(0.15))
					st.set_normal(Vector3.DOWN)
					st.add_vertex(sv2)

	# Upper feathery jade bamboo foliage sprays at top 3 nodes!
	if dead_k < 0.5:
		var leaf_c0 := Color(0.18, 0.50, 0.22)
		var leaf_c1 := Color(0.32, 0.64, 0.28)
		for ni: int in range(4):
			var ny_p := h_culm * (0.68 + 0.10 * float(ni))
			var nr_p := r_base * lerpf(1.0, 0.42, ny_p / h_culm)
			for bi: int in range(5):
				var ba := float(bi) * TAU / 5.0 + float(ni) * 0.7
				var bp := Vector3(cos(ba) * nr_p, ny_p, sin(ba) * nr_p)
				var tip := bp + Vector3(cos(ba) * 1.65, 0.55, sin(ba) * 1.65)
				_add_tube(st, [bp, tip], [0.035, 0.012], [jade_out, leaf_c0], 5)
				for li: int in range(5):
					var la := ba + (float(li) - 2.0) * 0.36
					var lp := bp.lerp(tip, 0.35 + 0.60 * float(li) / 4.0)
					_add_curved_frond(st, lp, la, 0.14, 0.42, 0.92, 0.15, leaf_c0, leaf_c1, 4)


static func build_flora_prototypes(
	vcol_mat: Material,
	glowwillow_mat: Material,
	trumpet_pod_mat: Material,
	allow_lplant: bool = true
) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage(sp, stg, vcol_mat, glowwillow_mat, trumpet_pod_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "ct")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "ct", 7, {
				"glowwillow": {"surface": 1, "min_stage": 1},
			})
	return protos


static func _build_species_stage(
	sp: String,
	stg: int,
	vcol_mat: Material,
	glowwillow_mat: Material,
	trumpet_pod_mat: Material
) -> Mesh:
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.70 if stg == 4 else 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	match sp:
		"hyperbamboo", "hyperbamboo_bitten":
			var h_b := 18.5 * sc
			var r_b := 0.42 * sc
			_build_bitten_hyperbamboo_culm(st, h_b, r_b, sp == "hyperbamboo_bitten" and stg >= 2, dead_k)

		"circlelichen":
			# Nested non-touching concentric geometric crustose lichen rings flat on the `28°` cut face (`0` glow)!
			var lc_a := Color(0.68, 0.74, 0.52).lerp(Color(0.50, 0.48, 0.44), dead_k)
			var lc_b := Color(0.84, 0.68, 0.28).lerp(Color(0.55, 0.50, 0.42), dead_k)
			var n_rings := 2 + mini(stg, 2)
			var seg_r := 24
			for ri: int in range(n_rings):
				var r_in := (0.22 + float(ri) * 0.28) * sc
				var r_out := r_in + 0.11 * sc
				var c_ring := lc_a if (ri % 2 == 0) else lc_b
				for si: int in range(seg_r):
					var a0 := float(si) * TAU / float(seg_r)
					var a1 := float(si + 1) * TAU / float(seg_r)
					var p0 := Vector3(cos(a0) * r_in, 0.025, sin(a0) * r_in)
					var p1 := Vector3(cos(a0) * r_out, 0.025, sin(a0) * r_out)
					var p2 := Vector3(cos(a1) * r_in, 0.025, sin(a1) * r_in)
					var p3 := Vector3(cos(a1) * r_out, 0.025, sin(a1) * r_out)
					for vp: Vector3 in [p0, p1, p2, p2, p1, p3]:
						st.set_color(c_ring)
						st.set_normal(Vector3.UP)
						st.add_vertex(vp)

		"measuremelon":
			# Calibrated Dilihan terrace vine & ribbed spherical melon (`0` glow)!
			var vc := Color(0.20, 0.44, 0.18).lerp(Color(0.46, 0.40, 0.26), dead_k)
			var mc := Color(0.28, 0.56, 0.22) if stg <= 1 else Color(0.76, 0.62, 0.20)
			for vi: int in range(6):
				var va := float(vi) * TAU / 6.0
				_add_curved_frond(st, Vector3(0.0, 0.02, 0.0), va, 0.16, 0.14, 0.72 * sc, 0.22 * sc, vc.darkened(0.15), vc.lightened(0.12), 3)
			_add_tube(
				st,
				[Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.20 * sc, 0.0), Vector3(0.0, 0.40 * sc, 0.0), Vector3(0.0, 0.46 * sc, 0.0)],
				[0.12 * sc, 0.26 * sc, 0.22 * sc, 0.05 * sc],
				[mc.darkened(0.16), mc, mc.lightened(0.10), vc],
				12
			)

		"glowwillow":
			# Neighbor-read-in NW Lowlands shore willow (`floor` lake shore ONLY — violet nocturnal calyxes!)
			var hw := 6.2 * sc
			var wb := Color(0.30, 0.26, 0.22).lerp(Color(0.44, 0.40, 0.36), dead_k)
			var wl := Color(0.20, 0.46, 0.22).lerp(Color(0.44, 0.38, 0.24), dead_k)
			_add_tube(st, [Vector3(0.0, -0.18, 0.0), Vector3(0.06 * sc, hw * 0.45, 0.0), Vector3(0.0, hw * 0.85, 0.0)], [0.24 * sc, 0.16 * sc, 0.07 * sc], [wb, wb, wb], 7)
			var st_gw := SurfaceTool.new()
			st_gw.begin(Mesh.PRIMITIVE_TRIANGLES)
			var has_gw := false
			for bi2: int in range(6):
				var ba2 := float(bi2) * TAU / 6.0 + 0.3
				var ap := Vector3(cos(ba2) * 1.25 * sc, hw * 0.72, sin(ba2) * 1.25 * sc)
				var wp := Vector3(cos(ba2) * 1.75 * sc, hw * 0.42, sin(ba2) * 1.75 * sc)
				_add_tube(st, [Vector3(0.0, hw * 0.62, 0.0), ap, wp], [0.06 * sc, 0.032 * sc, 0.015 * sc], [wb, wb, wl], 5)
				for fi: int in range(4):
					_add_curved_frond(st, ap, ba2 + (float(fi) - 1.5) * 0.38, -0.10, 0.68, 1.20 * sc, 0.16 * sc, wl, wl.lightened(0.15), 4)
				if stg >= 1 and stg <= 3:
					has_gw = true
					_add_tube(st_gw, [wp + Vector3(0.0, 0.08 * sc, 0.0), wp - Vector3(0.0, 0.12 * sc, 0.0)], [0.065 * sc, 0.025 * sc], [Color(0.72, 0.46, 0.98), Color(0.86, 0.68, 1.0)], 7)
			var m_gw := st.commit()
			m_gw.surface_set_material(0, vcol_mat)
			if has_gw:
				st_gw.commit(m_gw)
				m_gw.surface_set_material(m_gw.get_surface_count() - 1, glowwillow_mat)
			return m_gw

		"greattrumpet":
			# Neighbor-read-in N Highlands ravine xeno funnel tree (`wall` ravine ONLY — nocturnal amber-violet bell pods!)
			var ht := 9.2 * sc
			var tb := Color(0.28, 0.24, 0.32).lerp(Color(0.42, 0.40, 0.38), dead_k)
			var tf := Color(0.22, 0.48, 0.42).lerp(Color(0.42, 0.40, 0.34), dead_k)
			_add_tube(
				st,
				[Vector3(0.0, -0.22, 0.0), Vector3(0.14 * sc, ht * 0.46, -0.08 * sc), Vector3(-0.08 * sc, ht * 0.85, 0.06 * sc), Vector3(0.0, ht, 0.0)],
				[0.34 * sc, 0.22 * sc, 0.32 * sc, 0.95 * sc],
				[tb, tb, tf.darkened(0.15), tf],
				12
			)
			var st_tp := SurfaceTool.new()
			st_tp.begin(Mesh.PRIMITIVE_TRIANGLES)
			var has_tp := false
			if stg >= 1 and stg <= 3:
				has_tp = true
				for pi: int in range(5):
					var pa := float(pi) * TAU / 5.0
					var pp := Vector3(cos(pa) * 0.72 * sc, ht * 0.86, sin(pa) * 0.72 * sc)
					_add_tube(st_tp, [pp, pp - Vector3(0.0, 0.32 * sc, 0.0)], [0.04 * sc, 0.11 * sc], [Color(0.92, 0.62, 0.24), Color(0.76, 0.42, 0.88)], 8)
			var m_tp := st.commit()
			m_tp.surface_set_material(0, vcol_mat)
			if has_tp:
				st_tp.commit(m_tp)
				m_tp.surface_set_material(m_tp.get_surface_count() - 1, trumpet_pod_mat)
			return m_tp

		"spire_cedar", "crag_pine", "parasol_pine":
			var hc := (10.5 if sp == "spire_cedar" else 8.4) * sc
			var cb := Color(0.34, 0.24, 0.18).lerp(Color(0.44, 0.40, 0.36), dead_k)
			var cn := (Color(0.14, 0.34, 0.22) if sp != "parasol_pine" else Color(0.20, 0.40, 0.20)).lerp(Color(0.40, 0.36, 0.28), dead_k)
			_add_tube(st, [Vector3(0.0, -0.22, 0.0), Vector3(0.0, hc * 0.5, 0.0), Vector3(0.0, hc, 0.0)], [0.32 * sc, 0.20 * sc, 0.05 * sc], [cb, cb, cb], 8)
			var nt := 4 if sp != "parasol_pine" else 2
			for ti: int in range(nt):
				var ty := hc * (0.42 + 0.50 * float(ti) / float(maxi(1, nt - 1))) if sp != "parasol_pine" else hc * (0.82 + 0.14 * float(ti))
				var tr := (1.85 - 0.85 * float(ti) / float(maxi(1, nt - 1))) * sc if sp != "parasol_pine" else 2.35 * sc
				for wi: int in range(6):
					var wa := float(wi) * TAU / 6.0 + float(ti) * 0.5
					var wp2 := Vector3(cos(wa) * tr, ty, sin(wa) * tr)
					_add_tube(st, [Vector3(0.0, ty - 0.1 * sc, 0.0), wp2], [0.08 * sc, 0.025 * sc], [cb, cn], 5)
					if stg < 4:
						for li2: int in range(4):
							_add_curved_frond(st, wp2 * 0.7 + Vector3(0.0, ty * 0.3, 0.0), wa + (float(li2) - 1.5) * 0.45, 0.18, 0.24, 0.78 * sc, 0.28 * sc, cn.darkened(0.15), cn.lightened(0.12), 3)

		"paperbark", "ghostgum", "rowan_stuck", "mist_palm":
			var hg := (8.6 if sp in ["paperbark", "ghostgum"] else 5.8) * sc
			var gb := Color(0.84, 0.82, 0.78) if sp in ["paperbark", "ghostgum"] else Color(0.36, 0.28, 0.22)
			var gl := Color(0.24, 0.46, 0.28).lerp(Color(0.46, 0.40, 0.28), dead_k)
			_add_tube(st, [Vector3(0.0, -0.20, 0.0), Vector3(0.08 * sc, hg * 0.48, 0.0), Vector3(0.0, hg, 0.0)], [0.26 * sc, 0.17 * sc, 0.06 * sc], [gb.darkened(0.12), gb, gb], 7)
			if stg < 4:
				for bi3: int in range(6):
					var ba3 := float(bi3) * TAU / 6.0
					_add_curved_frond(st, Vector3(0.0, hg * 0.86, 0.0), ba3, 0.28, 0.42, (1.85 if sp == "mist_palm" else 1.25) * sc, 0.32 * sc, gl.darkened(0.14), gl.lightened(0.15), 4)
				if sp == "rowan_stuck" and stg >= 2:
					# 14% stuck green berries alongside crimson rowan clusters!
					for ri2: int in range(5):
						var ra2 := float(ri2) * TAU / 5.0 + 0.4
						var bc_r := Color(0.26, 0.58, 0.18) if ri2 == 0 else Color(0.78, 0.18, 0.14)
						var rp2 := Vector3(cos(ra2) * 0.65 * sc, hg * 0.84, sin(ra2) * 0.65 * sc)
						_add_tube(st, [rp2, rp2 - Vector3(0.0, 0.14 * sc, 0.0)], [0.06 * sc, 0.04 * sc], [bc_r, bc_r], 6)

		"tree_aloe_ranked", "stepfern", "plumbvine":
			var ac := Color(0.26, 0.48, 0.26).lerp(Color(0.46, 0.40, 0.28), dead_k)
			if sp == "tree_aloe_ranked":
				_add_tube(st, [Vector3(0.0, -0.1, 0.0), Vector3(0.0, 1.4 * sc, 0.0)], [0.16 * sc, 0.11 * sc], [Color(0.42, 0.36, 0.28), Color(0.46, 0.40, 0.32)], 7)
			var y_top := 1.38 * sc if sp == "tree_aloe_ranked" else 0.04
			for fi2: int in range(10):
				var fa2 := float(fi2) * TAU / 10.0
				_add_curved_frond(st, Vector3(0.0, y_top, 0.0), fa2, 0.42, 0.36, 0.78 * sc, 0.18 * sc, ac.darkened(0.15), ac.lightened(0.15), 4)

		_:
			# `rankgrass` & `ringreed`: Ruler-straight Eigenweapon-ranked blade tussocks (`0` glow)!
			var rg_c := (Color(0.44, 0.52, 0.26) if sp == "rankgrass" else Color(0.24, 0.48, 0.26)).lerp(Color(0.50, 0.44, 0.30), dead_k)
			for gi: int in range(12):
				var gx := (float(gi % 4) - 1.5) * 0.07 * sc
				var gz := (float(gi / 4) - 1.0) * 0.07 * sc
				_add_curved_frond(st, Vector3(gx, 0.0, gz), float(gi) * 0.52, 0.92, 0.38, (0.76 if sp == "rankgrass" else 1.12) * sc, 0.06 * sc, rg_c.darkened(0.16), rg_c.lightened(0.16), 4)

	var mesh := st.commit()
	mesh.surface_set_material(0, vcol_mat)
	return mesh


static func _build_bitten_boulder_mesh(
	sz: Vector3,
	bite_offset: Vector3,
	bite_r: float,
	mat: Material,
	interior_mat: Material,
	seed_i: int
) -> ArrayMesh:
	## Builds a megabreccia / basalt boulder with a razor-sharp spherical Eigenweapon bite excised
	## cleanly out of one side, exposing a mirror-polished concave spherical cut surface!
	var st_ext := SurfaceTool.new()
	st_ext.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_cut := SurfaceTool.new()
	st_cut.begin(Mesh.PRIMITIVE_TRIANGLES)

	var nu := 22
	var nv := 14
	for iv: int in range(nv):
		var v0 := float(iv) / float(nv)
		var v1 := float(iv + 1) / float(nv)
		var ph0 := lerpf(-0.35, PI * 0.5, v0)
		var ph1 := lerpf(-0.35, PI * 0.5, v1)
		for iu: int in range(nu):
			var th0 := float(iu) * TAU / float(nu)
			var th1 := float(iu + 1) * TAU / float(nu)
			var pts: Array[Vector3] = []
			for pair: Array in [[th0, ph0], [th0, ph1], [th1, ph0], [th1, ph1]]:
				var th := float(pair[0])
				var ph := float(pair[1])
				var wob := 1.0 + 0.10 * sin(th * 3.0 + float(seed_i)) * cos(ph * 2.0)
				var raw_p := Vector3(
					cos(th) * cos(ph) * sz.x * 0.5 * wob,
					sz.y * 0.42 + sin(ph) * sz.y * 0.5 * wob,
					sin(th) * cos(ph) * sz.z * 0.5 * wob
				)
				pts.append(raw_p)
			var pm := (pts[0] + pts[3]) * 0.5
			if pm.distance_to(bite_offset) < bite_r:
				# Project onto the concave spherical Eigenweapon cut boundary!
				var cpts: Array[Vector3] = []
				for cp_in: Vector3 in pts:
					var dv := cp_in - bite_offset
					var dl := maxf(dv.length(), 0.001)
					cpts.append(bite_offset + (dv / dl) * minf(dl, bite_r))
				var cn := ((bite_offset - cpts[0])).normalized()
				for cv: Vector3 in [cpts[0], cpts[1], cpts[2], cpts[2], cpts[1], cpts[3]]:
					st_cut.set_normal(cn)
					st_cut.set_uv(Vector2(cv.x, cv.y) * 0.35)
					st_cut.add_vertex(cv)
			else:
				var en := ((pts[2] - pts[0]).cross(pts[1] - pts[0])).normalized()
				if en.dot(pm - Vector3(0.0, sz.y * 0.4, 0.0)) < 0.0:
					en = -en
				for ev: Vector3 in [pts[0], pts[1], pts[2], pts[2], pts[1], pts[3]]:
					st_ext.set_normal(en)
					st_ext.set_uv(Vector2(ev.x + ev.z, ev.y) * 0.30)
					st_ext.add_vertex(ev)

	st_ext.generate_tangents()
	st_cut.generate_tangents()
	var m := st_ext.commit()
	if m.get_surface_count() > 0:
		m.surface_set_material(0, mat)
	st_cut.commit(m)
	if m.get_surface_count() > 1:
		m.surface_set_material(m.get_surface_count() - 1, interior_mat)
	return m


static func _build_republican_astro_watch_observatory(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	ashlar_mat: Material,
	brass_mat: Material,
	slate_mat: Material
) -> Node3D:
	## Godot-Native 1K-PBR Highlands Republican Stone Astro-Watch & Brass Armillary Observatory
	## perched on the `+4,936 m` broken crest overlooking the razor-sharp `28°` Cut lip
	## (`0` loading of the `313.5 MB` `highlands-republican.glb`!)
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "RepublicanCutLipAstroObservatory"
	root.position = Vector3(cx, gy - 2.1, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	# Deep-seated octagonal battered stone plinth (`5.2 m` tall so `0` downhill gap on mountain crest!) & cylindrical observatory drum
	var plinth := CylinderMesh.new()
	plinth.top_radius = 6.2
	plinth.bottom_radius = 7.4
	plinth.height = 5.2
	plinth.radial_segments = 8
	var pmi := MeshInstance3D.new()
	pmi.name = "ObservatoryStonePlinth"
	pmi.mesh = plinth
	pmi.material_override = ashlar_mat
	pmi.position = Vector3(0.0, 2.6, 0.0)
	root.add_child(pmi)

	var drum := CylinderMesh.new()
	drum.top_radius = 4.6
	drum.bottom_radius = 4.8
	drum.height = 4.4
	drum.radial_segments = 16
	var dmi := MeshInstance3D.new()
	dmi.name = "ObservatoryStoneDrum"
	dmi.mesh = drum
	dmi.material_override = ashlar_mat
	dmi.position = Vector3(0.0, 7.2, 0.0)
	root.add_child(dmi)

	# Split hemispherical slate dome with open meridian transit shutter + brass armillary & transit tube!
	var dome := SphereMesh.new()
	dome.radius = 4.65
	dome.height = 4.65
	dome.is_hemisphere = true
	dome.radial_segments = 20
	dome.rings = 10
	var dm_mi := MeshInstance3D.new()
	dm_mi.name = "ObservatoryTransitDome"
	dm_mi.mesh = dome
	dm_mi.material_override = slate_mat
	dm_mi.position = Vector3(0.0, 9.35, 0.0)
	root.add_child(dm_mi)

	# Exterior brass meridian armillary rings & survey transit sighted down the 28° Cut plane!
	var cw := Color.WHITE
	for ri: int in range(2):
		var ring_pts: Array[Vector3] = []
		var ring_r: Array[float] = []
		var ring_c: Array[Color] = []
		for si: int in range(17):
			var a := float(si) * TAU / 16.0
			var pt := Vector3(cos(a) * 1.45, 6.8 + sin(a) * 1.45, 5.1) if ri == 0 else Vector3(0.0, 6.8 + sin(a) * 1.45, 5.1 + cos(a) * 1.45)
			ring_pts.append(pt)
			ring_r.append(0.065)
			ring_c.append(cw)
		OrganicLoft.build_continuous_limb(root, ring_pts, ring_r, ring_c, brass_mat, 7, 1)

	OrganicLoft.build_continuous_limb(
		root,
		[Vector3(0.0, 5.2, 5.1), Vector3(0.0, 6.8, 5.1)],
		[0.22, 0.14], [cw, cw], ashlar_mat, 8, 1
	)
	OrganicLoft.build_continuous_limb(
		root,
		[Vector3(0.0, 6.6, 4.2), Vector3(0.0, 7.4, 6.4)],
		[0.14, 0.10], [cw, cw], brass_mat, 10, 1
	)
	return root


static func build_bowl_features_architecture_and_echoes(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	echo_mat: Material,
	dilihan_kit: Dictionary,
	dilihan_landmarks_kit: Dictionary,
	avoid_2d: Array,
	out_echo_nodes: Array,
	out_melon_records: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "CutEigenFeaturesAndArchitecture"
	parent.add_child(grp)

	var bitten_boulders := 0
	var hero_bitten_culms := 0
	var melon_terraces := 0
	var stuck_melons := 0
	var skarn_blocks := 0
	var buildings_placed := 0
	var rng := KRand.Stream.new(0x43555442 + station_id.hash())
	var camp_anchor := Vector2(-34.0, 36.0)

	if station_id == "floor":
		var s_warp := warp_strength("floor") # 0.80 -> 20° combed lean!
		var comb_rad := deg_to_rad(25.0 * s_warp)

		# 1. 18 Hero Tall `hyperbamboo_bitten` Culms (`{0.7, 1.0, 1.4}` quantised!) with Open Spherical Bites
		#    AND 24 Crepuscular Ice-Blue `hecho` Ghost Echo Duplicate Culms offset `3.4 m` along `CUT.field(x, z)`!
		var bitten_st := SurfaceTool.new()
		bitten_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_build_bitten_hyperbamboo_culm(bitten_st, 19.5, 0.46, true, 0.0)
		var hero_culm_mesh := bitten_st.commit()
		hero_culm_mesh.surface_set_material(0, mats["flora_vcol"] as Material)

		var echo_st := SurfaceTool.new()
		echo_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_build_bitten_hyperbamboo_culm(echo_st, 19.5, 0.44, false, 0.0)
		var echo_culm_mesh := echo_st.commit()
		echo_culm_mesh.surface_set_material(0, echo_mat)

		for bi: int in range(24):
			var ba := lerpf(-1.15, 1.15, float(bi) / 23.0)
			var br := 24.0 + float(bi % 4) * 18.0
			var bx := sin(ba) * (42.0 + float(bi % 5) * 22.0) + (rng.next() - 0.5) * 8.0
			var bz := 18.0 + float(bi / 6) * 22.0 + (rng.next() - 0.5) * 6.0
			var by := float(sampler.call("terrain_h", bx, bz))
			if float(sampler.call("water_h", bx, bz)) > by - 0.20:
				continue
			var q_sc := quantize_eigen_scale(rng.next())
			var fdir := cut_field_dir(bx, bz)
			var nrm: Vector3 = sampler.call("terrain_normal", bx, bz, 2.0)

			if bi < 18:
				var c_mi := MeshInstance3D.new()
				c_mi.name = "CutHeroBittenHyperbamboo_%d" % bi
				c_mi.mesh = hero_culm_mesh
				c_mi.transform = _combed_xform(bx, by - 0.06, bz, nrm, atan2(fdir.x, fdir.y), q_sc, 0.15, fdir, comb_rad)
				c_mi.set_meta("eigen_scale", q_sc)
				c_mi.set_meta("spherical_bite", true)
				grp.add_child(c_mi)
				hero_bitten_culms += 1

			# Crepuscular ice-blue `hecho` ghost duplicate culm offset `3.4 m` along `CUT.field(x, z)`!
			var ex := bx + fdir.x * 3.4
			var ez := bz + fdir.y * 3.4
			var ey := float(sampler.call("terrain_h", ex, ez))
			var e_mi := MeshInstance3D.new()
			e_mi.name = "CutTwilightEchoCulm_%d" % bi
			e_mi.mesh = echo_culm_mesh
			e_mi.material_override = echo_mat
			e_mi.transform = _combed_xform(ex, ey - 0.04, ez, Vector3.UP, atan2(fdir.x, fdir.y), q_sc, 0.0, fdir, comb_rad)
			e_mi.visible = false
			e_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			e_mi.set_meta("is_twilight_echo", true)
			e_mi.set_meta("eigen_scale", q_sc)
			grp.add_child(e_mi)
			out_echo_nodes.append(e_mi)

		# 2. 8 Megabreccia Boulders with Clean Spherical Eigenweapon Void Bites!
		for sbi: int in range(8):
			var sbx := -78.0 + float(sbi) * 22.0
			var sbz := 28.0 + float(sbi % 3) * 24.0
			var sby := float(sampler.call("terrain_h", sbx, sbz))
			if float(sampler.call("water_h", sbx, sbz)) > sby - 0.25:
				continue
			var q_b := quantize_eigen_scale(float(sbi % 3) / 2.5)
			var bsz := Vector3(3.2, 2.4, 2.8) * q_b
			var b_mi := MeshInstance3D.new()
			b_mi.name = "CutSphericalBittenBoulder_%d" % sbi
			b_mi.mesh = _build_bitten_boulder_mesh(
				bsz, Vector3(bsz.x * 0.36, bsz.y * 0.55, bsz.z * 0.30), bsz.x * 0.46,
				mats["breccia_rock"] as Material, mats["cut_polished"] as Material, 8100 + sbi
			)
			b_mi.position = Vector3(sbx, sby - 0.18, sbz)
			b_mi.rotation.y = float(sbi) * 0.85
			b_mi.set_meta("eigen_scale", q_b)
			grp.add_child(b_mi)
			bitten_boulders += 1
			avoid_2d.append(Vector3(sbx, sbz, 4.2))

		# 3. Dilihan Bamboo-Cutters' & Evaporite Salt-Pan Camp (`dilihan.glb` + `dilihan-landmarks.glb`)
		camp_anchor = Vector2(-46.0, 56.0)
		for b_rec: Array in [
			[dilihan_kit, "dil_house_poor_dogtrot#0", -52.0, 58.0, 0.22],
			[dilihan_kit, "dil_house_poor_yard#0", -34.0, 64.0, -0.18],
			[dilihan_landmarks_kit, "dl_evaporite_pan#0", -68.0, 36.0, 0.05],
			[dilihan_landmarks_kit, "dl_stream_bridge#0", 28.0, 22.0, 0.40],
		]:
			var inst := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec[0] as Dictionary, str(b_rec[1]), "CutFloorDilihan_%d" % buildings_placed,
				float(b_rec[2]), float(b_rec[3]), float(b_rec[4]), 1.0, sampler, mats["contact_marble"] as Material
			)
			if inst != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec[2]), float(b_rec[3]), 9.5))

	elif station_id == "wall":
		# 1. `contact-marble` & Dark Epidote-Garnet Skarn Quarry Blocks along the `11°` Smooth Cut Wall!
		for ski: int in range(10):
			var skx := -76.0 + float(ski % 5) * 14.0
			var skz := -22.0 + float(ski / 5) * 16.0
			var sky := float(sampler.call("terrain_h", skx, skz))
			var use_skarn := (ski % 3 == 1)
			var sk_m: Material = (mats["epidote_skarn"] if use_skarn else mats["contact_marble"]) as Material
			var q_m := quantize_eigen_scale(float(ski % 3) / 2.5)
			var smi := MeshInstance3D.new()
			smi.name = "CutContactMarbleSkarnBlock_%d" % ski
			smi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.2, 1.3, 1.6) * q_m, 0.05, sk_m, 8201 + ski, 10, 6)
			smi.material_override = sk_m
			smi.position = Vector3(skx, sky - 0.16, skz)
			smi.rotation.y = 0.12 * float(ski % 2)
			grp.add_child(smi)
			skarn_blocks += 1
			avoid_2d.append(Vector3(skx, skz, 3.2))

		# 2. 4 Stone-Retained `measuremelon` Terraces (`3` Exact Discrete Sizes `{0.7, 1.0, 1.4}` + `~14%` Permanently `stuck` Green!)
		var sph_ripe := SphereMesh.new()
		sph_ripe.radius = 0.24
		sph_ripe.height = 0.44
		sph_ripe.radial_segments = 14
		sph_ripe.rings = 8
		for ti: int in range(4):
			var tz := 18.0 + float(ti) * 14.0
			for wi: int in range(7):
				var wx := 36.0 + float(wi) * 5.2
				var wy := float(sampler.call("terrain_h", wx, tz))
				var ret := MeshInstance3D.new()
				ret.name = "MeasuremelonTerraceKerb_%d_%d" % [ti, wi]
				ret.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.8, 0.85, 0.65), 0.06, mats["contact_marble"] as Material, 8251 + ti * 7 + wi, 10, 6)
				ret.position = Vector3(wx, wy - 0.22, tz)
				grp.add_child(ret)

				# 2 calibrated `measuremelon` fruits per terrace bay (`56` total: exact `{0.7, 1.0, 1.4}` sizes, `8/56 = 14.3%` `stuck`!)
				for mi_i: int in range(2):
					var idx_m := (ti * 7 + wi) * 2 + mi_i
					var is_stuck := (idx_m % 7 == 0) # 8 / 56 = 14.28% permanently stuck small & green!
					var m_sz := 0.7 if is_stuck else quantize_eigen_scale(float((idx_m * 5) % 3) / 2.5)
					var mx := wx - 1.1 + float(mi_i) * 2.2
					var mz := tz + 1.8
					var my := float(sampler.call("terrain_h", mx, mz))
					var m_inst := MeshInstance3D.new()
					m_inst.name = "CalibratedMeasuremelon_%d" % idx_m
					m_inst.mesh = sph_ripe
					m_inst.material_override = (mats["melon_stuck_green"] if is_stuck else mats["melon_ripe_gold"]) as Material
					m_inst.scale = Vector3.ONE * m_sz
					m_inst.position = Vector3(mx, my + 0.18 * m_sz, mz)
					m_inst.set_meta("melon_size", m_sz)
					m_inst.set_meta("melon_stuck", is_stuck)
					grp.add_child(m_inst)
					out_melon_records.append({"size": m_sz, "stuck": is_stuck})
					if is_stuck:
						stuck_melons += 1
			melon_terraces += 1
		avoid_2d.append(Vector3(52.0, 38.0, 26.0))

		# 3. Dilihan Terrace Villa, Skarn Adit & Ravine Aqueduct (`dilihan.glb` + `dilihan-landmarks.glb`)
		camp_anchor = Vector2(-42.0, 44.0)
		for b_rec2: Array in [
			[dilihan_kit, "dil_villa_impluvium#0", -46.0, 48.0, 0.15],
			[dilihan_kit, "dil_shop_arcade#0", -24.0, 56.0, -0.10],
			[dilihan_landmarks_kit, "dl_skarn_adit#0", -64.0, -28.0, 0.35],
			[dilihan_landmarks_kit, "dl_aqueduct_seg#0", 0.0, -18.0, 0.0],
			[dilihan_landmarks_kit, "dl_customs_post#0", 24.0, -26.0, -0.25],
		]:
			var inst2 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec2[0] as Dictionary, str(b_rec2[1]), "CutWallDilihan_%d" % buildings_placed,
				float(b_rec2[2]), float(b_rec2[3]), float(b_rec2[4]), 1.0, sampler, mats["contact_marble"] as Material
			)
			if inst2 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec2[2]), float(b_rec2[3]), 10.5))

	else:
		# `face`: +4,936 m Razor Lip where the Unweathered `28°` Polished Cut Plane (`z < +14 m`, STRICTLY `0` boulders/stacks!)
		# meets the Broken Mountain Crest (`z > +18 m`)!
		_build_republican_astro_watch_observatory(
			grp, sampler, -18.0, 42.0, PI,
			mats["contact_marble"] as Material, mats["brass_transit"] as Material, mats["epidote_skarn"] as Material
		)
		buildings_placed += 1
		avoid_2d.append(Vector3(-18.0, 42.0, 11.0))

		camp_anchor = Vector2(22.0, 44.0)
		for b_rec3: Array in [
			[dilihan_landmarks_kit, "dl_scarp_parapet#0", 14.0, 24.0, 0.0],
			[dilihan_landmarks_kit, "dl_customs_post#0", 28.0, 46.0, -0.22],
		]:
			var inst3 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec3[0] as Dictionary, str(b_rec3[1]), "CutFaceLipWatch_%d" % buildings_placed,
				float(b_rec3[2]), float(b_rec3[3]), float(b_rec3[4]), 1.0, sampler, mats["breccia_rock"] as Material
			)
			if inst3 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec3[2]), float(b_rec3[3]), 9.0))

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 5.5, camp_anchor.y - 4.2, 5.5))

	return {
		"bitten_boulders": bitten_boulders,
		"hero_bitten_culms": hero_bitten_culms,
		"echo_culms": out_echo_nodes.size(),
		"melon_terraces": melon_terraces,
		"stuck_melons": stuck_melons,
		"skarn_blocks": skarn_blocks,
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
	var tz0 := anchor.y - 4.2
	var specs := [
		["dilihan_evaporite_potash", Vector2(0.0, 0.0), Vector3(0.92, 0.44, 0.68), "contact_marble"],
		["dressed_contact_marble_blocks", Vector2(1.45, 0.15), Vector3(1.14, 0.56, 0.72), "contact_marble"],
		["seasoned_hyperbamboo_culms", Vector2(2.85, -0.10), Vector3(1.42, 0.38, 0.56), "melon_stuck_green"],
		["calibrated_measuremelon_crates", Vector2(0.55, 1.35), Vector3(0.88, 0.52, 0.68), "melon_ripe_gold"],
		["antiseptic_circlelichen_bales", Vector2(2.05, 1.40), Vector3(0.82, 0.48, 0.66), "epidote_skarn"],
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
		mi.name = "CutTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.06, mats[str(sr[3])] as Material, 8401 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.55
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "CutKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.80, 1.70, 0.34), 0.05, mats["cut_polished"] as Material, 8499, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "CutKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.56, 0.38)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("dilihan cut " + station_id)
	pq.position = Vector3(sx, sy + 0.94, sz_p + 0.22)
	parent.add_child(pq)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array,
	out_night_lights: Array,
	out_quantized_scales: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "CutEigen5StageFlora"
	parent.add_child(grp)

	var s_warp := warp_strength(station_id)
	var comb_rad := deg_to_rad(25.0 * s_warp)
	var enforce_eigen_quant := (s_warp > 0.5) # `floor` (`s = 0.80`) strictly quantises to `{0.7, 1.0, 1.4}`!

	var weights: Dictionary = {}
	match station_id:
		"floor":
			weights = {
				"hyperbamboo": 135, "hyperbamboo_bitten": 48, "rankgrass": 280, "ringreed": 150,
				"glowwillow": 36, "paperbark": 34, "ghostgum": 28, "mist_palm": 32,
				"stepfern": 95, "plumbvine": 75,
			}
		"wall":
			weights = {
				"measuremelon": 115, "greattrumpet": 28, "tree_aloe_ranked": 68, "parasol_pine": 42,
				"rankgrass": 165, "stepfern": 110, "plumbvine": 95, "circlelichen": 90,
				"ghostgum": 24,
			}
		_:
			# `face` (+4,936 m): ONLY nested circular `circlelichen` rings on the unweathered `28°` cut plane (`z < +14 m`),
			# plus `spire_cedar`, `crag_pine`, `rowan_stuck`, and `stepfern` on the broken mountain crest (`z > +18 m`)!
			weights = {
				"circlelichen": 240, "spire_cedar": 58, "crag_pine": 64, "rowan_stuck": 52,
				"stepfern": 95, "rankgrass": 110,
			}

	var rng := KRand.Stream.new(0x4354464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0

	for sp: String in weights.keys():
		var target_n := int(weights[sp])
		var stages: Array = protos[sp]
		var is_tree := TREE_SPECIES.has(sp)
		var bucket_xforms: Array = [[], [], [], [], []]

		for _try_i: int in range(target_n * 9):
			var cur_cnt := 0
			for b_arr: Array in bucket_xforms:
				cur_cnt += b_arr.size()
			if cur_cnt >= target_n:
				break

			var px := (rng.next() * 2.0 - 1.0) * 240.0
			var pz := (rng.next() * 2.0 - 1.0) * 240.0

			# Ruler-straight parallel row snapping for `rankgrass` on `floor` (`s > 0.5`)!
			if station_id == "floor" and sp == "rankgrass":
				var dv_r := Vector2(px, pz) - BOWL_FOCUS
				var r_snap: float = roundf(dv_r.length() / 2.5) * 2.5
				var ang_r := atan2(dv_r.y, dv_r.x)
				var snapped2: Vector2 = BOWL_FOCUS + Vector2(cos(ang_r), sin(ang_r)) * r_snap
				px = snapped2.x
				pz = snapped2.y
				if absf(px) > 242.0 or absf(pz) > 242.0:
					continue

			# Station-specific ecological & Eigenweapon cut-plane rules:
			if station_id == "face":
				if sp == "circlelichen":
					# Non-touching nested rings ONLY on the mirror-smooth `28°` cut face (`z < 12 m`, gridded `7.5 m` centers so rings NEVER touch!)
					px = roundf(px / 7.5) * 7.5
					pz = -185.0 + floorf(rng.next() * 25.0) * 7.5
					if pz > 10.0:
						continue
				else:
					# Broken mountain crest species (`spire_cedar`, `crag_pine`, `rowan_stuck`) live ONLY above the razor lip (`z > 20 m`)!
					if pz < 20.0:
						continue

			if station_id == "floor" and sp == "glowwillow":
				# Shore-hugging `glowwillow` along calm Upper Salt Lake margin (`z in [-62..-28]`)
				pz = -56.0 + rng.next() * 26.0
			if station_id == "wall" and sp == "greattrumpet":
				# Moist mountain ravine cutting the `11°` smooth wall (`|x| < 24 m`)
				px = (rng.next() * 2.0 - 1.0) * 22.0

			var py := float(sampler.call("terrain_h", px, pz))
			if float(sampler.call("water_h", px, pz)) > py - (0.04 if sp == "ringreed" else 0.16):
				continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z * 0.76:
					hit_avoid = true
					break
			if hit_avoid:
				continue

			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if sp != "circlelichen" and nrm.y < (0.72 if is_tree else 0.55):
				continue

			var r_st := rng.next()
			var stg := 3
			if r_st < 0.14:
				stg = 0
			elif r_st < 0.34:
				stg = 1
			elif r_st < 0.62:
				stg = 2
			elif r_st < 0.88:
				stg = 3
			else:
				stg = 4

			var inst_sc := quantize_eigen_scale(rng.next()) if enforce_eigen_quant else (0.86 + 0.28 * rng.next())
			if enforce_eigen_quant:
				out_quantized_scales.append(inst_sc)

			var fdir := cut_field_dir(px, pz)
			var use_comb := comb_rad if sp in ["hyperbamboo", "hyperbamboo_bitten", "rankgrass", "ringreed"] else (comb_rad * 0.45)
			var tilt_n := 1.0 if sp == "circlelichen" else (0.12 if is_tree else 0.50)
			var yaw := atan2(fdir.x, fdir.y) if enforce_eigen_quant else (rng.next() * TAU)
			var xf := _combed_xform(px, py - (0.01 if sp == "circlelichen" else 0.04), pz, nrm, yaw, inst_sc, tilt_n, fdir, 0.0 if sp == "circlelichen" else use_comb)
			(bucket_xforms[stg] as Array).append(xf)

			if station_id == "floor" and sp == "glowwillow" and stg >= 2 and stg <= 3 and out_night_lights.size() < 10:
				var gw_l := OmniLight3D.new()
				gw_l.name = "CutFloorGlowwillowLight_%d" % out_night_lights.size()
				gw_l.light_color = Color(0.66, 0.38, 0.96)
				gw_l.light_energy = 0.0
				gw_l.omni_range = 14.0
				gw_l.visible = false
				gw_l.position = Vector3(px, py + 2.8, pz)
				grp.add_child(gw_l)
				out_night_lights.append(gw_l)
			elif station_id == "wall" and sp == "greattrumpet" and stg >= 2 and stg <= 3 and out_night_lights.size() < 10:
				var gt_l := OmniLight3D.new()
				gt_l.name = "CutWallGreatTrumpetLight_%d" % out_night_lights.size()
				gt_l.light_color = Color(0.88, 0.54, 0.36)
				gt_l.light_energy = 0.0
				gt_l.omni_range = 15.0
				gt_l.visible = false
				gt_l.position = Vector3(px, py + 5.2, pz)
				grp.add_child(gt_l)
				out_night_lights.append(gt_l)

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
			mmi.name = "CutFlora_%s_s%d" % [sp, stg_i]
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
