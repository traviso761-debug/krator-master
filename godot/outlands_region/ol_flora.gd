extends RefCounted
## OUTLANDS & OUTLAND GATE 40-SPECIES 5-STAGE COLONIAL FUNGOID & ECOTONE FLORA BUILDER
## (`godot/outlands_region/ol_flora.gd`)
##
## Implements `biomes/outlands/PLAN.md` §§2, 4, `50-outl-species.js`, `60-outl-colonies.js`,
## and `biomes/outlandgate/PLAN.md`:
##   - 32 colonial fungoid forms across all 9 Power-Voronoi colony types (`veil`, `mast`, `copper`,
##     `nursery`, `steppe`, `wadi`, `salt`, `river`, `rim`) x 5 growth stages (`seedling`..`veteran`)
##   - 3 non-colonial solitary saprophytes (`logcrust`, `bonebloom`, `glowtubes`) carrying `colony = ""`
##   - 3 ancestral Earth-like crops (`palm`, `willow`, `fieldweed`) restricted strictly to
##     `outlands/river` (Valley terraces) and `outland-gate` (`0` in all wild Outlands stations!)
##   - 2 Outland Gate ecotone trees (`gate_larch`, `gate_silk`) restricted strictly to `outland-gate`
##   - Strict `3x3` 9-cell UV slicing on every 9-cell botanical atlas (`card.fogcomber`, `card.palm`,
##     `card.willow.woolly`, `card.larch`, `card.outlands.wadi`) — `0` collage leaf cards!
##   - Strict Night Bioluminescence Rule: ONLY `lantern` (gold), `glowbell` (cyan), and `glowtubes`
##     (ember-orange) emit at night (`night_k`-coupled); all other 37 species have `emission_enabled = false`!

const KRand := preload("res://tests/rand/krand.gd")
const OlColonyVoronoi := preload("res://outlands_region/ol_colony_voronoi.gd")

const STAGE_SCALES: Array[float] = [0.28, 0.50, 0.76, 1.04, 1.28]
const STAGE_NAMES: Array[String] = ["seedling", "sapling", "juvenile", "mature", "veteran"]


static func grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_k: float = 0.22) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, clampf(align_k, 0.0, 1.0)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := fwd.cross(up)
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = up.cross(right).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func _cell_uv_3x3(cell_idx: int, u01: float, v01: float) -> Vector2:
	var c := clampi(cell_idx, 0, 8)
	var col_i := c % 3
	var row_i := c / 3
	var pad := 0.022
	var u := (float(col_i) + pad + clampf(u01, 0.0, 1.0) * (1.0 - 2.0 * pad)) / 3.0
	var v := (float(row_i) + pad + clampf(v01, 0.0, 1.0) * (1.0 - 2.0 * pad)) / 3.0
	return Vector2(u, v)


static func add_tube(
	st: SurfaceTool,
	pts: Array[Vector3],
	rads: Array[float],
	cols: Array[Color],
	segs: int = 8,
	ribs: int = 0,
	rib_amp: float = 0.0,
	cap_top: bool = true
) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var cum_v: Array[float] = [0.0]
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		if i > 0:
			cum_v.append(cum_v[i - 1] + pts[i].distance_to(pts[i - 1]) * 0.55)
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
			var rk := 1.0 + (rib_amp * cos(a * float(ribs)) if ribs > 0 else 0.0)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			rp.append(pts[i] + nrm * (rads[i] * rk))
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)

	for i: int in range(n - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		var n0: Array = nrms[i]
		var n1: Array = nrms[i + 1]
		var c0 := cols[i]
		var c1 := cols[i + 1]
		for j: int in range(segs):
			var jn := (j + 1) % segs
			var u0 := float(j) / float(segs)
			var u1 := float(j + 1) / float(segs)
			for tri: Array in [
				[r0[j], r1[j], r0[jn], n0[j], n1[j], n0[jn], c0, c1, c0, Vector2(u0, cum_v[i]), Vector2(u0, cum_v[i + 1]), Vector2(u1, cum_v[i])],
				[r0[jn], r1[j], r1[jn], n0[jn], n1[j], n1[jn], c0, c1, c1, Vector2(u1, cum_v[i]), Vector2(u0, cum_v[i + 1]), Vector2(u1, cum_v[i + 1])],
			]:
				for k: int in range(3):
					st.set_color(tri[6 + k] as Color)
					st.set_normal(tri[3 + k] as Vector3)
					st.set_uv(tri[9 + k] as Vector2)
					st.add_vertex(tri[k] as Vector3)

	if cap_top and rads[n - 1] > 0.008:
		var top_r: Array = rings[n - 1]
		var top_c := cols[n - 1]
		var top_p := pts[n - 1] + Vector3(0.0, rads[n - 1] * 0.22, 0.0)
		for j2: int in range(segs):
			var jn2 := (j2 + 1) % segs
			for vp: Array in [[top_p, Vector2(0.5, 0.5)], [top_r[jn2], Vector2(1.0, 0.5)], [top_r[j2], Vector2(0.0, 0.5)]]:
				st.set_color(top_c)
				st.set_normal(Vector3.UP)
				st.set_uv(vp[1] as Vector2)
				st.add_vertex(vp[0] as Vector3)


static func add_fungoid_cap(
	st: SurfaceTool,
	center: Vector3,
	rad: float,
	cap_h: float,
	form: String,
	top_col: Color,
	under_col: Color,
	segs: int = 16,
	wav_n: int = 6,
	wav_amp: float = 0.06
) -> void:
	## Sculpted 3D closed fungoid disc / dome / funnel cap with upper skin & shaded underside gills/pores.
	var prof: Array = []
	if form == "funnel":
		prof = [
			[0.08, -cap_h * 0.35, Vector2(0.0, 1.0), top_col.darkened(0.18)],
			[0.48, cap_h * 0.12, Vector2(-0.35, 0.92), top_col],
			[0.88, cap_h * 0.62, Vector2(-0.20, 0.96), top_col.lightened(0.06)],
			[1.00, cap_h * 0.72, Vector2(0.75, 0.55), top_col],
			[0.90, cap_h * 0.38, Vector2(0.55, -0.78), under_col],
			[0.14, -cap_h * 0.52, Vector2(0.25, -0.95), under_col.darkened(0.16)],
		]
	elif form == "disc":
		prof = [
			[0.00, cap_h * 1.00, Vector2(0.0, 1.0), top_col.lightened(0.06)],
			[0.46, cap_h * 0.86, Vector2(0.22, 0.96), top_col],
			[0.88, cap_h * 0.42, Vector2(0.48, 0.85), top_col],
			[1.00, cap_h * 0.06, Vector2(0.88, 0.35), top_col.darkened(0.08)],
			[0.86, -cap_h * 0.14, Vector2(0.32, -0.92), under_col],
			[0.12, -cap_h * 0.08, Vector2(0.0, -1.0), under_col.darkened(0.14)],
		]
	else: # "dome"
		prof = [
			[0.00, cap_h * 1.00, Vector2(0.0, 1.0), top_col.lightened(0.08)],
			[0.44, cap_h * 0.88, Vector2(0.36, 0.92), top_col],
			[0.82, cap_h * 0.48, Vector2(0.74, 0.66), top_col],
			[1.00, 0.00, Vector2(0.95, 0.15), top_col.darkened(0.10)],
			[0.82, -cap_h * 0.16, Vector2(0.25, -0.95), under_col],
			[0.10, -cap_h * 0.10, Vector2(0.0, -1.0), under_col.darkened(0.16)],
		]

	for iseg: int in range(segs):
		var a0 := float(iseg) * TAU / float(segs)
		var a1 := float(iseg + 1) * TAU / float(segs)
		var w0 := 1.0 + wav_amp * sin(a0 * float(wav_n))
		var w1 := 1.0 + wav_amp * sin(a1 * float(wav_n))
		var dy0 := wav_amp * 0.35 * rad * cos(a0 * float(wav_n))
		var dy1 := wav_amp * 0.35 * rad * cos(a1 * float(wav_n))
		for ip: int in range(prof.size() - 1):
			var pr0: Array = prof[ip]
			var pr1: Array = prof[ip + 1]
			var f0 := float(pr0[0])
			var f1 := float(pr1[0])
			var r00 := rad * f0 * lerpf(1.0, w0, f0)
			var r10 := rad * f0 * lerpf(1.0, w1, f0)
			var r01 := rad * f1 * lerpf(1.0, w0, f1)
			var r11 := rad * f1 * lerpf(1.0, w1, f1)
			var y00 := float(pr0[1]) + dy0 * f0
			var y10 := float(pr0[1]) + dy1 * f0
			var y01 := float(pr1[1]) + dy0 * f1
			var y11 := float(pr1[1]) + dy1 * f1
			var q00 := center + Vector3(cos(a0) * r00, y00, sin(a0) * r00)
			var q10 := center + Vector3(cos(a1) * r10, y10, sin(a1) * r10)
			var q01 := center + Vector3(cos(a0) * r01, y01, sin(a0) * r01)
			var q11 := center + Vector3(cos(a1) * r11, y11, sin(a1) * r11)
			var nr0: Vector2 = pr0[2]
			var nr1: Vector2 = pr1[2]
			var n00 := Vector3(cos(a0) * nr0.x, nr0.y, sin(a0) * nr0.x).normalized()
			var n10 := Vector3(cos(a1) * nr0.x, nr0.y, sin(a1) * nr0.x).normalized()
			var n01 := Vector3(cos(a0) * nr1.x, nr1.y, sin(a0) * nr1.x).normalized()
			var n11 := Vector3(cos(a1) * nr1.x, nr1.y, sin(a1) * nr1.x).normalized()
			var c_p0: Color = pr0[3]
			var c_p1: Color = pr1[3]
			for tri: Array in [
				[q00, q01, q10, n00, n01, n10, c_p0, c_p1, c_p0, Vector2(0.5 + 0.48 * f0 * cos(a0), 0.5 + 0.48 * f0 * sin(a0)), Vector2(0.5 + 0.48 * f1 * cos(a0), 0.5 + 0.48 * f1 * sin(a0)), Vector2(0.5 + 0.48 * f0 * cos(a1), 0.5 + 0.48 * f0 * sin(a1))],
				[q10, q01, q11, n10, n01, n11, c_p0, c_p1, c_p1, Vector2(0.5 + 0.48 * f0 * cos(a1), 0.5 + 0.48 * f0 * sin(a1)), Vector2(0.5 + 0.48 * f1 * cos(a0), 0.5 + 0.48 * f1 * sin(a0)), Vector2(0.5 + 0.48 * f1 * cos(a1), 0.5 + 0.48 * f1 * sin(a1))],
			]:
				for k: int in range(3):
					st.set_color(tri[6 + k] as Color)
					st.set_normal(tri[3 + k] as Vector3)
					st.set_uv(tri[9 + k] as Vector2)
					st.add_vertex(tri[k] as Vector3)


static func add_crust_plaque(
	st: SurfaceTool,
	center: Vector3,
	rad: float,
	dome_h: float,
	skirt_depth: float,
	col_inner: Color,
	col_rim: Color,
	lobes: int = 6,
	lobe_amp: float = 0.24,
	segs: int = 18
) -> void:
	## 3D lobed ground-hugging biocrust / rosette / pad plaque with `-skirt_depth` buried rim (`0` floating edges!).
	var prof: Array = [
		[0.00, dome_h, Vector2(0.0, 1.0), col_inner],
		[0.52, dome_h * 0.78, Vector2(0.24, 0.96), col_inner.lerp(col_rim, 0.45)],
		[0.92, dome_h * 0.20, Vector2(0.58, 0.80), col_rim],
		[1.04, -skirt_depth, Vector2(0.92, 0.35), col_rim.darkened(0.22)],
	]
	for iseg: int in range(segs):
		var a0 := float(iseg) * TAU / float(segs)
		var a1 := float(iseg + 1) * TAU / float(segs)
		var w0 := 1.0 + lobe_amp * sin(a0 * float(lobes))
		var w1 := 1.0 + lobe_amp * sin(a1 * float(lobes))
		for ip: int in range(prof.size() - 1):
			var pr0: Array = prof[ip]
			var pr1: Array = prof[ip + 1]
			var r00 := rad * float(pr0[0]) * w0
			var r10 := rad * float(pr0[0]) * w1
			var r01 := rad * float(pr1[0]) * w0
			var r11 := rad * float(pr1[0]) * w1
			var q00 := center + Vector3(cos(a0) * r00, float(pr0[1]), sin(a0) * r00)
			var q10 := center + Vector3(cos(a1) * r10, float(pr0[1]), sin(a1) * r10)
			var q01 := center + Vector3(cos(a0) * r01, float(pr1[1]), sin(a0) * r01)
			var q11 := center + Vector3(cos(a1) * r11, float(pr1[1]), sin(a1) * r11)
			var nr0: Vector2 = pr0[2]
			var nr1: Vector2 = pr1[2]
			var n00 := Vector3(cos(a0) * nr0.x, nr0.y, sin(a0) * nr0.x).normalized()
			var n10 := Vector3(cos(a1) * nr0.x, nr0.y, sin(a1) * nr0.x).normalized()
			var n01 := Vector3(cos(a0) * nr1.x, nr1.y, sin(a0) * nr1.x).normalized()
			var n11 := Vector3(cos(a1) * nr1.x, nr1.y, sin(a1) * nr1.x).normalized()
			for tri: Array in [
				[q00, q01, q10, n00, n01, n10, pr0[3], pr1[3], pr0[3]],
				[q10, q01, q11, n10, n01, n11, pr0[3], pr1[3], pr1[3]],
			]:
				for k: int in range(3):
					st.set_color(tri[6 + k] as Color)
					st.set_normal(tri[3 + k] as Vector3)
					st.set_uv(Vector2((tri[k] as Vector3).x * 0.45 + 0.5, (tri[k] as Vector3).z * 0.45 + 0.5))
					st.add_vertex(tri[k] as Vector3)


static func add_bracket_fan(
	st: SurfaceTool,
	origin: Vector3,
	yaw: float,
	rad: float,
	thick: float,
	tilt_up: float,
	top_col: Color,
	under_col: Color,
	arc_rad: float = 3.2
) -> void:
	## Thick 3D bracket shelf / green fan / turquoise shelf / salt fan with distinct top & pore-underside colors.
	var segs := 8
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var up := Vector3.UP
	for i: int in range(segs):
		var u0 := float(i) / float(segs) - 0.5
		var u1 := float(i + 1) / float(segs) - 0.5
		var a0 := u0 * arc_rad
		var a1 := u1 * arc_rad
		var wav0 := 1.0 + 0.09 * sin(u0 * 14.0)
		var wav1 := 1.0 + 0.09 * sin(u1 * 14.0)
		var d0 := (fwd * cos(a0) + right * sin(a0)).normalized()
		var d1 := (fwd * cos(a1) + right * sin(a1)).normalized()
		var base_t := origin + up * (thick * 0.5)
		var base_b := origin - up * (thick * 0.5 + 0.12)
		var rim0_t := origin + d0 * (rad * wav0) + up * (rad * tilt_up + thick * 0.16)
		var rim1_t := origin + d1 * (rad * wav1) + up * (rad * tilt_up + thick * 0.16)
		var rim0_b := rim0_t - up * (thick * 0.34)
		var rim1_b := rim1_t - up * (thick * 0.34)
		# Top fan surface
		for vp: Array in [[base_t, top_col.darkened(0.12), Vector2(0.5, 0.0)], [rim1_t, top_col, Vector2(u1 + 0.5, 1.0)], [rim0_t, top_col, Vector2(u0 + 0.5, 1.0)]]:
			st.set_color(vp[1] as Color)
			st.set_normal(up)
			st.set_uv(vp[2] as Vector2)
			st.add_vertex(vp[0] as Vector3)
		# Underside rust/pore surface
		for vp2: Array in [[base_b, under_col.darkened(0.15), Vector2(0.5, 0.0)], [rim0_b, under_col, Vector2(u0 + 0.5, 1.0)], [rim1_b, under_col, Vector2(u1 + 0.5, 1.0)]]:
			st.set_color(vp2[1] as Color)
			st.set_normal(-up)
			st.set_uv(vp2[2] as Vector2)
			st.add_vertex(vp2[0] as Vector3)
		# Outer bevelled lip
		var n_lip := ((d0 + d1) * 0.5).normalized()
		for tri_l: Array in [[rim0_t, rim1_t, rim0_b], [rim1_t, rim1_b, rim0_b]]:
			for p_l: Vector3 in tri_l:
				st.set_color(top_col.lerp(under_col, 0.5))
				st.set_normal(n_lip)
				st.set_uv(Vector2(0.5, 0.9))
				st.add_vertex(p_l)


static func add_cupped_card_3x3(
	st: SurfaceTool,
	anchor: Vector3,
	dir_out: Vector3,
	width_m: float,
	len_m: float,
	droop_m: float,
	cell_idx: int,
	col: Color
) -> void:
	## 3D curved botanical card mapped strictly to ONE single cell of a `3x3` 9-cell foliage/thread sheet!
	var fwd := dir_out.normalized() if dir_out.length_squared() > 1e-6 else Vector3.FORWARD
	var side := fwd.cross(Vector3.UP)
	if side.length_squared() < 1e-5:
		side = Vector3.RIGHT
	else:
		side = side.normalized()
	var up_n := side.cross(fwd).normalized()
	var p_mid := anchor + fwd * (len_m * 0.52) - Vector3(0.0, droop_m * 0.32, 0.0)
	var p_tip := anchor + fwd * len_m - Vector3(0.0, droop_m, 0.0)

	var a0 := anchor - side * (width_m * 0.42)
	var a1 := anchor + side * (width_m * 0.42)
	var m0 := p_mid - side * (width_m * 0.50) + up_n * (width_m * 0.08)
	var m1 := p_mid + side * (width_m * 0.50) + up_n * (width_m * 0.08)
	var t0 := p_tip - side * (width_m * 0.34)
	var t1 := p_tip + side * (width_m * 0.34)

	var uv_a0 := _cell_uv_3x3(cell_idx, 0.08, 0.96)
	var uv_a1 := _cell_uv_3x3(cell_idx, 0.92, 0.96)
	var uv_m0 := _cell_uv_3x3(cell_idx, 0.02, 0.50)
	var uv_m1 := _cell_uv_3x3(cell_idx, 0.98, 0.50)
	var uv_t0 := _cell_uv_3x3(cell_idx, 0.14, 0.04)
	var uv_t1 := _cell_uv_3x3(cell_idx, 0.86, 0.04)

	for quad: Array in [
		[a0, m0, a1, uv_a0, uv_m0, uv_a1],
		[a1, m0, m1, uv_a1, uv_m0, uv_m1],
		[m0, t0, m1, uv_m0, uv_t0, uv_m1],
		[m1, t0, t1, uv_m1, uv_t0, uv_t1],
	]:
		for k: int in range(3):
			st.set_color(col)
			st.set_normal(up_n)
			st.set_uv(quad[3 + k] as Vector2)
			st.add_vertex(quad[k] as Vector3)


static func add_hanging_fringe_3x3(
	st: SurfaceTool,
	center_y: float,
	ring_r: float,
	drop_h: float,
	panels: int,
	cell_base: int,
	col: Color
) -> void:
	## Hanging curtain of beaded fog-comber threads (`card.fogcomber` cells `0..5`) around a Veil Cap rim or seep!
	for i: int in range(panels):
		var a0 := float(i) * TAU / float(panels)
		var a1 := float(i + 1) * TAU / float(panels)
		var p0_t := Vector3(cos(a0) * ring_r, center_y, sin(a0) * ring_r)
		var p1_t := Vector3(cos(a1) * ring_r, center_y, sin(a1) * ring_r)
		var p0_b := p0_t - Vector3(cos(a0) * 0.08, drop_h, sin(a0) * 0.08)
		var p1_b := p1_t - Vector3(cos(a1) * 0.08, drop_h, sin(a1) * 0.08)
		var cell_i := (cell_base + i) % 6
		var uv00 := _cell_uv_3x3(cell_i, 0.05, 0.04)
		var uv10 := _cell_uv_3x3(cell_i, 0.95, 0.04)
		var uv01 := _cell_uv_3x3(cell_i, 0.05, 0.96)
		var uv11 := _cell_uv_3x3(cell_i, 0.95, 0.96)
		var nrm := Vector3(cos((a0 + a1) * 0.5), 0.08, sin((a0 + a1) * 0.5)).normalized()
		for tri: Array in [
			[p0_t, p0_b, p1_t, uv00, uv01, uv10],
			[p1_t, p0_b, p1_b, uv10, uv01, uv11],
		]:
			for k: int in range(3):
				st.set_color(col)
				st.set_normal(nrm)
				st.set_uv(tri[3 + k] as Vector2)
				st.add_vertex(tri[k] as Vector3)


static func _commit_mesh(surfaces: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for s_pair: Array in surfaces:
		var st := s_pair[0] as SurfaceTool
		var mat := s_pair[1] as Material
		var tmp := st.commit()
		if tmp != null and tmp.get_surface_count() > 0:
			var arrays := tmp.surface_get_arrays(0)
			var s_idx := mesh.get_surface_count()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			if mat != null:
				mesh.surface_set_material(s_idx, mat)
	return mesh


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	## Returns `{species_key: Array[ArrayMesh]}` (5 stages `0..4` per species across all 40 species!).
	var out: Dictionary = {}
	for sp_k_v: Variant in OlColonyVoronoi.SPECIES_META.keys():
		var sp_k := str(sp_k_v)
		var stages: Array[ArrayMesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage(sp_k, stg, mats))
		out[sp_k] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "ol")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "ol", 7)
	return out


static func _build_species_stage(sp: String, stg: int, mats: Dictionary) -> ArrayMesh:
	var sf := STAGE_SCALES[stg]
	var m_flesh := mats["flesh"] as Material
	var m_cap_v := mats["cap_violet"] as Material
	var m_cap_o := mats["cap_orange"] as Material
	var m_pleat := mats["pleat_skin"] as Material
	var m_pod := mats["pod_honeycomb"] as Material
	var m_lace := mats["lace_copper"] as Material
	var m_brack := mats["fungus_bracket"] as Material
	var m_plate := mats["lichen_plates"] as Material
	var m_ice := mats["lichen_crust"] as Material
	var m_wool := mats["mossball"] as Material
	var m_salt := mats["efflorescence"] as Material
	var m_thread := mats["card_fogcomber"] as Material
	var m_glow_gold := mats["glow_gold"] as Material
	var m_glow_cyan := mats["glow_cyan"] as Material
	var m_glow_orange := mats["glow_orange"] as Material

	var st0 := SurfaceTool.new()
	st0.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st1 := SurfaceTool.new()
	st1.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)

	match sp:
		"veilcap":
			# 10-16 m pale ribbed pillar + flat 4-7 m violet-teal disc cap + hanging beaded fog-thread fringe!
			var h := (9.5 + 1.4 * float(stg)) * sf
			var cr := (1.95 + 0.32 * float(stg)) * sf
			var cf := Color(0.89, 0.86, 0.81)
			add_tube(st0, [Vector3(0, -0.45, 0), Vector3(0.06 * sf, h * 0.45, 0), Vector3(-0.04 * sf, h, 0)], [0.44 * sf, 0.31 * sf, 0.25 * sf], [cf.darkened(0.18), cf, cf], 10, 6, 0.08)
			add_fungoid_cap(st1, Vector3(-0.04 * sf, h, 0), cr, cr * 0.20, "disc", Color(0.56, 0.44, 0.74), Color(0.88, 0.82, 0.74), 18, 7, 0.05)
			if stg >= 1:
				add_hanging_fringe_3x3(st2, h - cr * 0.06, cr * 0.88, cr * (0.72 + 0.08 * float(stg)), 8 + stg * 2, 0, Color(0.90, 0.93, 0.97))
			return _commit_mesh([[st0, m_flesh], [st1, m_cap_v], [st2, m_thread]])

		"fogpelt":
			var r_p := (1.25 + 0.25 * float(stg)) * sf
			add_crust_plaque(st0, Vector3.ZERO, r_p, 0.16 * sf, 0.26, Color(0.46, 0.38, 0.62), Color(0.30, 0.50, 0.56), 6, 0.28, 16)
			return _commit_mesh([[st0, m_cap_v]])

		"lantern":
			# Pale stalk topped by golden night-glowing spore pods (`glow_gold` ONLY on the pods!)
			var hl := (3.6 + 0.55 * float(stg)) * sf
			var cfl := Color(0.88, 0.85, 0.80)
			add_tube(st0, [Vector3(0, -0.35, 0), Vector3(0.05 * sf, hl * 0.55, 0), Vector3(0, hl, 0)], [0.22 * sf, 0.15 * sf, 0.11 * sf], [cfl.darkened(0.15), cfl, cfl], 8, 5, 0.06)
			var n_pods := 2 + stg
			for pi: int in range(n_pods):
				var pa := float(pi) * TAU / float(n_pods) + 0.3
				var pr := (0.20 + 0.06 * float(pi % 2)) * sf
				var py := hl * (0.82 + 0.04 * float(pi))
				var p_base := Vector3(cos(pa) * pr, py, sin(pa) * pr)
				add_tube(st1, [p_base, p_base + Vector3(cos(pa) * 0.12 * sf, 0.34 * sf, sin(pa) * 0.12 * sf), p_base + Vector3(cos(pa) * 0.16 * sf, 0.72 * sf, sin(pa) * 0.16 * sf)], [0.10 * sf, 0.22 * sf, 0.05 * sf], [Color(0.95, 0.70, 0.25), Color(1.0, 0.82, 0.38), Color(0.98, 0.76, 0.30)], 8)
			return _commit_mesh([[st0, m_flesh], [st1, m_glow_gold]])

		"pleatcol":
			# 3-8 m 11-ribbed sealed water-cistern bladder column on dry ledges (`level == 1` runner!)
			var hp := (4.4 + 0.75 * float(stg)) * sf
			var rp := (0.48 + 0.08 * float(stg)) * sf
			var cp0 := Color(0.46, 0.58, 0.64)
			var cp1 := Color(0.56, 0.68, 0.72)
			add_tube(
				st0,
				[Vector3(0, -0.40, 0), Vector3(0, hp * 0.22, 0), Vector3(0, hp * 0.56, 0), Vector3(0, hp * 0.86, 0), Vector3(0, hp, 0)],
				[rp * 0.78, rp * 1.12, rp * 1.24, rp * 0.84, rp * 0.36],
				[cp0.darkened(0.18), cp0, cp1, cp1, cp0],
				18, 11, 0.12
			)
			return _commit_mesh([[st0, m_pleat]])

		"deckcap":
			# 6-10 m stalk with 3-5 stacked green-teal canopy cap decks!
			var hd := (6.8 + 0.8 * float(stg)) * sf
			var cs := Color(0.68, 0.68, 0.64)
			add_tube(st0, [Vector3(0, -0.40, 0), Vector3(0.08 * sf, hd * 0.5, 0.04 * sf), Vector3(0, hd, 0)], [0.34 * sf, 0.24 * sf, 0.14 * sf], [cs.darkened(0.18), cs, cs], 9)
			var decks := 2 + mini(stg, 3)
			for di: int in range(decks):
				var t_d := lerpf(0.46, 0.98, float(di) / maxf(1.0, float(decks - 1)))
				var dr := (1.45 - 0.22 * float(di)) * sf
				add_fungoid_cap(st1, Vector3(0.04 * sin(float(di) * 2.1) * sf, hd * t_d, 0), dr, dr * 0.30, "dome", Color(0.32, 0.62, 0.52), Color(0.76, 0.78, 0.70), 14, 5, 0.06)
			return _commit_mesh([[st0, m_flesh], [st1, m_brack]])

		"curtain":
			# Trailing dark-teal seep curtain threads + basal wet cushion
			add_crust_plaque(st0, Vector3.ZERO, 0.75 * sf, 0.22 * sf, 0.25, Color(0.24, 0.42, 0.36), Color(0.20, 0.34, 0.34), 5, 0.20, 12)
			add_hanging_fringe_3x3(st1, 0.95 * sf, 0.58 * sf, 1.15 * sf, 7, 1, Color(0.34, 0.54, 0.48))
			return _commit_mesh([[st0, m_brack], [st1, m_thread]])

		"capshrub":
			# Clump of 3-7 ochre-and-gold dome caps on short fleshy stalks (`0.5-1.2 m`)
			var n_cs := 3 + stg
			for ci: int in range(n_cs):
				var ca := float(ci) * TAU / float(n_cs) + 0.5
				var cr_off := (0.14 + 0.12 * float(ci % 2)) * sf
				var ch := (0.58 + 0.14 * float(ci % 3)) * sf
				var p_top := Vector3(cos(ca) * cr_off * 1.4, ch, sin(ca) * cr_off * 1.4)
				add_tube(st0, [Vector3(cos(ca) * cr_off * 0.5, -0.22, sin(ca) * cr_off * 0.5), p_top], [0.09 * sf, 0.06 * sf], [Color(0.82, 0.78, 0.70), Color(0.88, 0.84, 0.76)], 6)
				add_fungoid_cap(st1, p_top, (0.28 + 0.05 * float(ci % 2)) * sf, 0.14 * sf, "dome", Color(0.86, 0.66, 0.24), Color(0.76, 0.56, 0.22), 12, 5, 0.05)
			return _commit_mesh([[st0, m_flesh], [st1, m_cap_o]])

		"combmast":
			# 8-14 m unbranched red-brown tapering seam-warden mast + paired teal windward comb-plates + amber gum beads!
			var hm := (9.2 + 1.1 * float(stg)) * sf
			var cm0 := Color(0.52, 0.32, 0.22)
			add_tube(st0, [Vector3(0, -0.45, 0), Vector3(0, hm * 0.5, 0), Vector3(0, hm, 0)], [0.42 * sf, 0.28 * sf, 0.10 * sf], [cm0.darkened(0.18), cm0, cm0.lightened(0.08)], 10, 6, 0.07)
			var n_combs := 4 + stg * 2
			for ki: int in range(n_combs):
				var ky := lerpf(hm * 0.24, hm * 0.92, float(ki) / maxf(1.0, float(n_combs - 1)))
				var kw := lerpf(1.05, 0.45, float(ki) / float(n_combs)) * sf
				for sgn_k: float in [-1.0, 1.0]:
					add_bracket_fan(st1, Vector3(0, ky, 0), sgn_k * 0.48, kw, 0.14 * sf, 0.22, Color(0.28, 0.62, 0.58), Color(0.82, 0.62, 0.26), 1.35)
			return _commit_mesh([[st0, m_flesh], [st1, m_brack]])

		"greenfan":
			var n_gf := 3 + stg
			for gi: int in range(n_gf):
				var ga := float(gi) * TAU / float(n_gf) + 0.2
				add_bracket_fan(st0, Vector3(cos(ga) * 0.12 * sf, 0.08 * float(gi) * sf, sin(ga) * 0.12 * sf), ga, (0.58 + 0.10 * float(gi % 2)) * sf, 0.12 * sf, 0.58, Color(0.32, 0.68, 0.46), Color(0.24, 0.50, 0.36), 2.1)
			add_crust_plaque(st0, Vector3.ZERO, 0.42 * sf, 0.10 * sf, 0.24, Color(0.28, 0.54, 0.38), Color(0.22, 0.42, 0.30), 5, 0.18, 12)
			return _commit_mesh([[st0, m_brack]])

		"drums":
			# Fat 7-pleated sage-green water-reservoir drums budding off a root mat (`0.5-1.5 m`)
			add_crust_plaque(st0, Vector3.ZERO, 0.85 * sf, 0.12 * sf, 0.26, Color(0.46, 0.52, 0.44), Color(0.38, 0.42, 0.36), 6, 0.22, 14)
			var n_dr := 2 + mini(stg, 3)
			for dri: int in range(n_dr):
				var da := float(dri) * TAU / float(n_dr) + 0.4
				var d_off := (0.26 if dri > 0 else 0.0) * sf
				var dh := (0.85 - 0.14 * float(dri % 2)) * sf
				var dr_w := (0.36 - 0.05 * float(dri % 2)) * sf
				var b0 := Vector3(cos(da) * d_off, -0.18, sin(da) * d_off)
				add_tube(st0, [b0, b0 + Vector3(0, dh * 0.48, 0), b0 + Vector3(0, dh * 0.85, 0), b0 + Vector3(0, dh, 0)], [dr_w * 0.75, dr_w * 1.18, dr_w * 0.92, dr_w * 0.38], [Color(0.44, 0.50, 0.42), Color(0.54, 0.62, 0.50), Color(0.60, 0.42, 0.30), Color(0.50, 0.56, 0.48)], 12, 7, 0.08)
			return _commit_mesh([[st0, m_flesh]])

		"tqshelf":
			# Turquoise brackets with rust undersides (`ore tell indicator`)
			var n_tq := 3 + stg
			for ti: int in range(n_tq):
				var ta := float(ti) * 1.45
				add_bracket_fan(st0, Vector3(0, (0.06 + 0.11 * float(ti)) * sf, 0), ta, (0.64 - 0.05 * float(ti % 3)) * sf, 0.13 * sf, 0.18, Color(0.32, 0.72, 0.68), Color(0.62, 0.34, 0.22), 2.5)
			add_crust_plaque(st0, Vector3.ZERO, 0.46 * sf, 0.12 * sf, 0.24, Color(0.30, 0.66, 0.62), Color(0.52, 0.30, 0.20), 5, 0.18, 12)
			return _commit_mesh([[st0, m_brack]])

		"lacecrust":
			# Blue-green copper root-lace miner sheet (`is_ore_bed == true` ONLY!)
			add_crust_plaque(st0, Vector3.ZERO, (1.15 + 0.22 * float(stg)) * sf, 0.15 * sf, 0.26, Color(0.32, 0.74, 0.68), Color(0.24, 0.60, 0.54), 7, 0.30, 18)
			return _commit_mesh([[st0, m_lace]])

		"ribbon":
			add_crust_plaque(st0, Vector3.ZERO, (1.10 + 0.20 * float(stg)) * sf, 0.11 * sf, 0.22, Color(0.40, 0.68, 0.26), Color(0.30, 0.54, 0.22), 5, 0.36, 16)
			return _commit_mesh([[st0, m_brack]])

		"bellpool":
			add_crust_plaque(st0, Vector3.ZERO, 0.58 * sf, 0.14 * sf, 0.24, Color(0.36, 0.60, 0.58), Color(0.28, 0.48, 0.46), 5, 0.20, 12)
			var n_bl := 3 + stg
			for bi: int in range(n_bl):
				var ba := float(bi) * TAU / float(n_bl)
				var p_arch := Vector3(cos(ba) * 0.42 * sf, 0.56 * sf, sin(ba) * 0.42 * sf)
				add_tube(st0, [Vector3(0, -0.15, 0), p_arch, p_arch + Vector3(cos(ba) * 0.14 * sf, -0.28 * sf, sin(ba) * 0.14 * sf)], [0.07 * sf, 0.05 * sf, 0.16 * sf], [Color(0.42, 0.64, 0.60), Color(0.48, 0.72, 0.68), Color(0.56, 0.78, 0.74)], 8)
			return _commit_mesh([[st0, m_flesh]])

		"stilt":
			# Mound elevated on 5-7 bone-white rock-gripping stilts (`wadi` `level == 1` runner!)
			var hs := (1.15 + 0.18 * float(stg)) * sf
			var rs := (0.62 + 0.08 * float(stg)) * sf
			add_fungoid_cap(st0, Vector3(0, hs, 0), rs, rs * 0.58, "dome", Color(0.50, 0.38, 0.28), Color(0.76, 0.70, 0.62), 14, 5, 0.06)
			var n_legs := 5 + mini(stg, 2)
			for li: int in range(n_legs):
				var la := float(li) * TAU / float(n_legs)
				var c_leg := Color(0.88, 0.84, 0.78)
				add_tube(st0, [Vector3(cos(la) * rs * 1.15, -0.42, sin(la) * rs * 1.15), Vector3(cos(la) * rs * 0.85, hs * 0.55, sin(la) * rs * 0.85), Vector3(cos(la) * rs * 0.42, hs * 0.95, sin(la) * rs * 0.42)], [0.08 * sf, 0.10 * sf, 0.12 * sf], [c_leg.darkened(0.20), c_leg, c_leg], 6)
			return _commit_mesh([[st0, m_flesh]])

		"rosette":
			add_crust_plaque(st0, Vector3.ZERO, (0.68 + 0.12 * float(stg)) * sf, 0.12 * sf, 0.22, Color(0.46, 0.60, 0.58), Color(0.38, 0.50, 0.48), 8, 0.22, 18)
			return _commit_mesh([[st0, m_plate]])

		"gallstack":
			# Stacked bone-and-violet bladder galls over hexapod nests (`1-2.5 m`)
			var hg := (1.45 + 0.25 * float(stg)) * sf
			var n_g := 2 + mini(stg, 3)
			var pts_g: Array[Vector3] = [Vector3(0, -0.30, 0)]
			var rads_g: Array[float] = [0.26 * sf]
			var cols_g: Array[Color] = [Color(0.74, 0.68, 0.78)]
			for gi2: int in range(n_g):
				var y_b := hg * (float(gi2) + 0.45) / float(n_g)
				var y_n := hg * float(gi2 + 1) / float(n_g)
				var rg := lerpf(0.42, 0.22, float(gi2) / float(n_g)) * sf
				pts_g.append(Vector3(0.04 * sin(float(gi2) * 2.2) * sf, y_b, 0))
				rads_g.append(rg)
				cols_g.append(Color(0.84, 0.78, 0.86))
				pts_g.append(Vector3(0, y_n, 0))
				rads_g.append(rg * 0.52)
				cols_g.append(Color(0.68, 0.58, 0.76))
			add_tube(st0, pts_g, rads_g, cols_g, 12, 6, 0.06)
			return _commit_mesh([[st0, m_flesh]])

		"podtower":
			# 3-6 m spongy tapering ochre-orange honeycomb tower riddled with dark brood chambers!
			var ht := (3.8 + 0.55 * float(stg)) * sf
			var rt := (0.58 + 0.08 * float(stg)) * sf
			var ct := Color(0.86, 0.54, 0.22)
			add_tube(st0, [Vector3(0, -0.40, 0), Vector3(0, ht * 0.35, 0), Vector3(0, ht * 0.75, 0), Vector3(0, ht, 0)], [rt, rt * 0.92, rt * 0.64, rt * 0.26], [ct.darkened(0.20), ct, ct.lightened(0.06), ct], 14, 9, 0.08)
			var n_ch := 4 + stg * 2
			for chi: int in range(n_ch):
				var cha := float(chi) * 2.39996
				var chy := lerpf(ht * 0.22, ht * 0.84, float(chi) / float(n_ch))
				var chr := lerpf(rt * 0.88, rt * 0.54, chy / ht)
				var p_in := Vector3(cos(cha) * chr * 0.7, chy, sin(cha) * chr * 0.7)
				var p_out := Vector3(cos(cha) * (chr + 0.16 * sf), chy + 0.08 * sf, sin(cha) * (chr + 0.16 * sf))
				add_tube(st1, [p_in, p_out], [0.13 * sf, 0.16 * sf], [Color(0.32, 0.18, 0.12), Color(0.42, 0.25, 0.16)], 7, 0, 0.0, false)
			return _commit_mesh([[st0, m_pod], [st1, m_flesh]])

		"broodpad":
			# 1-3 m broad flat orange nurse pad studded with pearl-white hexapod egg clusters!
			var rb := (1.10 + 0.22 * float(stg)) * sf
			add_crust_plaque(st0, Vector3.ZERO, rb, 0.20 * sf, 0.25, Color(0.90, 0.48, 0.18), Color(0.76, 0.38, 0.14), 6, 0.16, 16)
			var n_eg := 5 + stg * 2
			for ei: int in range(n_eg):
				var ea := float(ei) * 2.39996
				var er := rb * (0.20 + 0.46 * fmod(float(ei) * 0.37, 1.0))
				var eb := Vector3(cos(ea) * er, 0.14 * sf, sin(ea) * er)
				add_tube(st1, [eb, eb + Vector3(0, 0.22 * sf, 0)], [0.09 * sf, 0.04 * sf], [Color(0.95, 0.93, 0.88), Color(0.98, 0.96, 0.93)], 7)
			return _commit_mesh([[st0, m_cap_o], [st1, m_flesh]])

		"needlefur":
			var n_nf := 7 + stg * 2
			for ni: int in range(n_nf):
				var na := float(ni) * 2.39996
				var nr := (0.10 + 0.26 * fmod(float(ni) * 0.31, 1.0)) * sf
				var nh := (0.36 + 0.14 * float(ni % 3)) * sf
				var nb := Vector3(cos(na) * nr, -0.16, sin(na) * nr)
				add_tube(st0, [nb, nb + Vector3(cos(na) * 0.10 * sf, nh, sin(na) * 0.10 * sf)], [0.045 * sf, 0.022 * sf], [Color(0.58, 0.32, 0.18), Color(0.76, 0.48, 0.26)], 5)
			return _commit_mesh([[st0, m_flesh]])

		"greycush":
			var rgc := (0.56 + 0.10 * float(stg)) * sf
			add_fungoid_cap(st0, Vector3(0, rgc * 0.32, 0), rgc, rgc * 0.52, "dome", Color(0.64, 0.62, 0.60), Color(0.58, 0.34, 0.24), 14, 8, 0.07)
			add_crust_plaque(st0, Vector3.ZERO, rgc * 0.95, rgc * 0.22, 0.24, Color(0.60, 0.58, 0.56), Color(0.52, 0.32, 0.22), 8, 0.08, 14)
			return _commit_mesh([[st0, m_flesh]])

		"sacbrush":
			var n_sb := 5 + stg
			for sbi: int in range(n_sb):
				var sba := float(sbi) * TAU / float(n_sb) + 0.3
				var sbh := (0.72 + 0.16 * float(sbi % 2)) * sf
				var p_tip := Vector3(cos(sba) * 0.32 * sf, sbh, sin(sba) * 0.32 * sf)
				add_tube(st0, [Vector3(cos(sba) * 0.08 * sf, -0.18, sin(sba) * 0.08 * sf), p_tip], [0.045 * sf, 0.030 * sf], [Color(0.38, 0.44, 0.42), Color(0.44, 0.50, 0.48)], 5)
				add_tube(st1, [p_tip - Vector3(0, 0.06 * sf, 0), p_tip + Vector3(cos(sba) * 0.06 * sf, 0.24 * sf, sin(sba) * 0.06 * sf)], [0.09 * sf, 0.03 * sf], [Color(0.34, 0.58, 0.56), Color(0.42, 0.66, 0.62)], 7)
			return _commit_mesh([[st0, m_flesh], [st1, m_brack]])

		"ember":
			# Vivid MATTE SCARLET (`#d83c28`, `0` emission!) seam-warden shrub standing in red hedges along Steppe seams!
			var n_em := 7 + stg * 2
			for emi: int in range(n_em):
				var ema := float(emi) * 2.39996
				var emr := (0.08 + 0.28 * fmod(float(emi) * 0.37, 1.0)) * sf
				var emh := (0.85 + 0.22 * float(emi % 3)) * sf
				var emb := Vector3(cos(ema) * emr * 0.6, -0.22, sin(ema) * emr * 0.6)
				add_tube(st0, [emb, emb + Vector3(cos(ema) * 0.24 * sf, emh, sin(ema) * 0.24 * sf)], [0.075 * sf, 0.105 * sf], [Color(0.68, 0.16, 0.12), Color(0.88, 0.24, 0.16)], 6, 0, 0.0, false)
			add_crust_plaque(st0, Vector3.ZERO, 0.44 * sf, 0.10 * sf, 0.22, Color(0.72, 0.18, 0.13), Color(0.54, 0.14, 0.10), 6, 0.16, 12)
			return _commit_mesh([[st0, m_cap_o]])

		"brinefilm":
			add_crust_plaque(st0, Vector3.ZERO, (1.25 + 0.24 * float(stg)) * sf, 0.07 * sf, 0.20, Color(0.90, 0.58, 0.66), Color(0.84, 0.50, 0.58), 7, 0.26, 16)
			return _commit_mesh([[st0, m_salt]])

		"glasstube":
			var n_gt := 5 + stg
			for gti: int in range(n_gt):
				var gta := float(gti) * TAU / float(n_gt) + 0.2
				var gth := (0.95 + 0.24 * float(gti % 3)) * sf
				var gtb := Vector3(cos(gta) * 0.16 * sf, -0.22, sin(gta) * 0.16 * sf)
				add_tube(st0, [gtb, gtb + Vector3(cos(gta) * 0.12 * sf, gth, sin(gta) * 0.12 * sf)], [0.095 * sf, 0.125 * sf], [Color(0.86, 0.90, 0.93), Color(0.95, 0.97, 0.99)], 7, 6, 0.06, false)
			return _commit_mesh([[st0, m_salt]])

		"saltfan":
			var n_sf := 3 + stg
			for sfi: int in range(n_sf):
				var sfa := float(sfi) * TAU / float(n_sf) + 0.35
				add_bracket_fan(st0, Vector3(0, 0.07 * float(sfi) * sf, 0), sfa, (0.62 + 0.10 * float(sfi % 2)) * sf, 0.11 * sf, 0.42, Color(0.96, 0.90, 0.92), Color(0.90, 0.72, 0.76), 2.2)
			add_crust_plaque(st0, Vector3.ZERO, 0.44 * sf, 0.10 * sf, 0.22, Color(0.94, 0.86, 0.88), Color(0.88, 0.68, 0.74), 5, 0.18, 12)
			return _commit_mesh([[st0, m_salt]])

		"mirepad":
			add_crust_plaque(st0, Vector3.ZERO, (0.95 + 0.18 * float(stg)) * sf, 0.06 * sf, 0.12, Color(0.54, 0.62, 0.38), Color(0.70, 0.40, 0.25), 5, 0.14, 16)
			return _commit_mesh([[st0, m_cap_o]])

		"pipereed":
			# 2-4 m hollow burnt-orange intake tubes with soot-black rims along shallow water margins!
			var n_pr := 5 + stg
			for pri: int in range(n_pr):
				var pra := float(pri) * TAU / float(n_pr) + 0.15
				var prh := (2.25 + 0.42 * float(pri % 3)) * sf
				var prb := Vector3(cos(pra) * 0.20 * sf, -0.35, sin(pra) * 0.20 * sf)
				add_tube(
					st0,
					[prb, prb + Vector3(cos(pra) * 0.08 * sf, prh * 0.86, sin(pra) * 0.08 * sf), prb + Vector3(cos(pra) * 0.11 * sf, prh, sin(pra) * 0.11 * sf)],
					[0.10 * sf, 0.085 * sf, 0.075 * sf],
					[Color(0.72, 0.34, 0.12), Color(0.88, 0.44, 0.16), Color(0.14, 0.12, 0.12)],
					7, 0, 0.0, false
				)
			return _commit_mesh([[st0, m_cap_o]])

		"glowbell":
			# Bell-mouthed tubes glowing blue-green (`glow_cyan`) at dusk/night over warm shallows!
			var n_gb := 4 + stg
			for gbi: int in range(n_gb):
				var gba := float(gbi) * TAU / float(n_gb) + 0.4
				var gbh := (0.82 + 0.18 * float(gbi % 3)) * sf
				var gbb := Vector3(cos(gba) * 0.15 * sf, -0.25, sin(gba) * 0.15 * sf)
				add_tube(st0, [gbb, gbb + Vector3(cos(gba) * 0.10 * sf, gbh * 0.72, sin(gba) * 0.10 * sf)], [0.08 * sf, 0.07 * sf], [Color(0.24, 0.48, 0.46), Color(0.28, 0.58, 0.56)], 7)
				add_tube(st1, [gbb + Vector3(cos(gba) * 0.10 * sf, gbh * 0.70, sin(gba) * 0.10 * sf), gbb + Vector3(cos(gba) * 0.18 * sf, gbh, sin(gba) * 0.18 * sf)], [0.07 * sf, 0.16 * sf], [Color(0.28, 0.76, 0.72), Color(0.38, 0.88, 0.84)], 8, 0, 0.0, false)
			return _commit_mesh([[st0, m_flesh], [st1, m_glow_cyan]])

		"icecrust":
			add_crust_plaque(st0, Vector3.ZERO, (0.85 + 0.16 * float(stg)) * sf, 0.09 * sf, 0.22, Color(0.22, 0.30, 0.25), Color(0.18, 0.24, 0.20), 6, 0.24, 14)
			return _commit_mesh([[st0, m_ice]])

		"frostpuff":
			var n_fp := 2 + mini(stg, 3)
			for fpi: int in range(n_fp):
				var fpa := float(fpi) * TAU / float(n_fp) + 0.5
				var fpr := (0.24 - 0.03 * float(fpi % 2)) * sf
				var fpb := Vector3(cos(fpa) * (0.20 if fpi > 0 else 0.0) * sf, -0.14, sin(fpa) * (0.20 if fpi > 0 else 0.0) * sf)
				add_tube(st0, [fpb, fpb + Vector3(0, fpr * 0.9, 0), fpb + Vector3(0, fpr * 1.85, 0)], [fpr * 0.75, fpr * 1.12, fpr * 0.42], [Color(0.88, 0.90, 0.92), Color(0.96, 0.97, 0.99), Color(0.94, 0.96, 0.98)], 10, 10, 0.04)
			return _commit_mesh([[st0, m_wool]])

		"pebblemat":
			var n_pm := 4 + stg
			for pmi: int in range(n_pm):
				var pma := float(pmi) * 2.39996
				var pmr := (0.14 + 0.28 * fmod(float(pmi) * 0.41, 1.0)) * sf
				add_crust_plaque(st0, Vector3(cos(pma) * pmr, 0, sin(pma) * pmr), (0.24 + 0.04 * float(pmi % 2)) * sf, 0.13 * sf, 0.18, Color(0.56, 0.53, 0.60), Color(0.48, 0.46, 0.52), 5, 0.10, 10)
			return _commit_mesh([[st0, m_plate]])

		"logcrust":
			# Solitary golden-ochre saprophyte smothering a fallen grey fog-comber stalk (`type = ""`!)
			var cl := Color(0.46, 0.42, 0.38)
			add_tube(st0, [Vector3(-0.95 * sf, 0.06 * sf, -0.12 * sf), Vector3(0.0, 0.10 * sf, 0.04 * sf), Vector3(0.95 * sf, 0.04 * sf, -0.06 * sf)], [0.22 * sf, 0.20 * sf, 0.16 * sf], [cl, cl, cl.darkened(0.15)], 7)
			var n_lc := 4 + stg
			for lci: int in range(n_lc):
				var lx := lerpf(-0.65, 0.65, float(lci) / maxf(1.0, float(n_lc - 1))) * sf
				add_bracket_fan(st1, Vector3(lx, 0.18 * sf, 0), float(lci) * 1.3, 0.38 * sf, 0.09 * sf, 0.25, Color(0.90, 0.72, 0.28), Color(0.76, 0.54, 0.18), 2.4)
			return _commit_mesh([[st0, m_flesh], [st1, m_plate]])

		"bonebloom":
			# Solitary pale ivory funnel-caps with radial under-gills (`type = ""`!)
			var n_bb := 3 + stg
			for bbi: int in range(n_bb):
				var bba := float(bbi) * TAU / float(n_bb) + 0.25
				var bbh := (0.48 + 0.14 * float(bbi % 2)) * sf
				var p_top_b := Vector3(cos(bba) * 0.22 * sf, bbh, sin(bba) * 0.22 * sf)
				add_tube(st0, [Vector3(cos(bba) * 0.10 * sf, -0.18, sin(bba) * 0.10 * sf), p_top_b], [0.07 * sf, 0.05 * sf], [Color(0.88, 0.85, 0.79), Color(0.94, 0.91, 0.86)], 6)
				add_fungoid_cap(st0, p_top_b, (0.28 + 0.05 * float(bbi % 2)) * sf, 0.18 * sf, "funnel", Color(0.95, 0.93, 0.88), Color(0.82, 0.78, 0.70), 12, 6, 0.05)
			return _commit_mesh([[st0, m_flesh]])

		"glowtubes":
			# Solitary ash-grey saprophytic tubes lit ember-orange at their rims (`glow_orange`, `type = ""`!)
			var n_gt2 := 5 + stg
			for gi3: int in range(n_gt2):
				var ga3 := float(gi3) * TAU / float(n_gt2) + 0.3
				var gh3 := (0.58 + 0.14 * float(gi3 % 3)) * sf
				var gb3 := Vector3(cos(ga3) * 0.14 * sf, -0.20, sin(ga3) * 0.14 * sf)
				add_tube(st0, [gb3, gb3 + Vector3(cos(ga3) * 0.08 * sf, gh3 * 0.78, sin(ga3) * 0.08 * sf)], [0.065 * sf, 0.060 * sf], [Color(0.44, 0.42, 0.40), Color(0.52, 0.50, 0.48)], 7)
				add_tube(st1, [gb3 + Vector3(cos(ga3) * 0.08 * sf, gh3 * 0.76, sin(ga3) * 0.08 * sf), gb3 + Vector3(cos(ga3) * 0.14 * sf, gh3, sin(ga3) * 0.14 * sf)], [0.060 * sf, 0.125 * sf], [Color(0.92, 0.40, 0.12), Color(1.0, 0.56, 0.18)], 8, 0, 0.0, false)
			return _commit_mesh([[st0, m_flesh], [st1, m_glow_orange]])

		"palm":
			# Ancestral Spring date palm (`river` & `outland-gate` ONLY!) using `3x3`-sliced `card.palm`!
			var h_pm := (6.4 + 0.9 * float(stg)) * sf
			var cp_b := Color(0.58, 0.48, 0.38)
			add_tube(st0, [Vector3(0, -0.45, 0), Vector3(0.18 * sf, h_pm * 0.52, 0.06 * sf), Vector3(0.26 * sf, h_pm, 0.10 * sf)], [0.34 * sf, 0.24 * sf, 0.19 * sf], [cp_b.darkened(0.16), cp_b, cp_b.lightened(0.06)], 8, 0, 0.0)
			var crown := Vector3(0.26 * sf, h_pm - 0.08 * sf, 0.10 * sf)
			var n_fr := 7 + stg * 2
			for fi: int in range(n_fr):
				var fa := float(fi) * TAU / float(n_fr)
				var tier_k := float(fi % 3)
				var dir_f := Vector3(cos(fa), 0.55 - 0.22 * tier_k, sin(fa)).normalized()
				add_cupped_card_3x3(st1, crown, dir_f, 1.15 * sf, (2.45 + 0.25 * tier_k) * sf, (0.75 + 0.35 * tier_k) * sf, fi % 6, Color(0.84, 0.90, 0.78))
			return _commit_mesh([[st0, mats["bark_palm"] as Material], [st1, mats["card_palm"] as Material]])

		"willow":
			# Ancestral Withy willow (`river` & `outland-gate` ONLY!) using `3x3`-sliced `card.willow.woolly`!
			var h_w := (4.8 + 0.75 * float(stg)) * sf
			var cw_b := Color(0.54, 0.50, 0.44)
			add_tube(st0, [Vector3(0, -0.40, 0), Vector3(0.08 * sf, h_w * 0.42, 0), Vector3(0, h_w * 0.78, 0)], [0.32 * sf, 0.22 * sf, 0.10 * sf], [cw_b.darkened(0.16), cw_b, cw_b], 8)
			var n_br := 4 + stg
			for bri: int in range(n_br):
				var bra := float(bri) * TAU / float(n_br) + 0.3
				var b_start := Vector3(0, h_w * (0.44 + 0.08 * float(bri % 3)), 0)
				var b_end := b_start + Vector3(cos(bra) * 1.45 * sf, 0.95 * sf, sin(bra) * 1.45 * sf)
				add_tube(st0, [b_start, b_end], [0.11 * sf, 0.04 * sf], [cw_b, cw_b], 6)
				for lfi: int in range(3):
					var la2 := bra + (float(lfi) - 1.0) * 0.55
					add_cupped_card_3x3(st1, b_end * 0.85 + b_start * 0.15, Vector3(cos(la2), 0.24, sin(la2)), 1.35 * sf, 1.65 * sf, 0.65 * sf, (bri + lfi) % 9, Color(0.86, 0.90, 0.84))
			return _commit_mesh([[st0, mats["bark_willow"] as Material], [st1, mats["card_willow"] as Material]])

		"fieldweed":
			# Irrigated terrace grain & pulse tufts (`river` & `outland-gate` ONLY!) using `3x3` `card.outlands.wadi`!
			var n_fw := 4 + stg
			for fwi: int in range(n_fw):
				var fwa := float(fwi) * TAU / float(n_fw) + 0.2
				add_cupped_card_3x3(st0, Vector3(0, -0.08, 0), Vector3(cos(fwa), 0.95, sin(fwa)), 0.56 * sf, 0.78 * sf, 0.14 * sf, fwi % 3, Color(0.84, 0.88, 0.62))
			return _commit_mesh([[st0, mats["card_wadi"] as Material]])

		"gate_larch":
			# Wind-flagged Banner Larch (`outland-gate` ONLY!) using `3x3`-sliced `card.larch`!
			var h_gl := (8.5 + 1.2 * float(stg)) * sf
			var cl_b := Color(0.52, 0.44, 0.38)
			add_tube(st0, [Vector3(0, -0.45, 0), Vector3(0.22 * sf, h_gl * 0.5, 0.10 * sf), Vector3(0.45 * sf, h_gl, 0.18 * sf)], [0.38 * sf, 0.24 * sf, 0.08 * sf], [cl_b.darkened(0.15), cl_b, cl_b], 8)
			var tiers := 4 + stg
			for tli: int in range(tiers):
				var ty := lerpf(h_gl * 0.28, h_gl * 0.94, float(tli) / maxf(1.0, float(tiers - 1)))
				var t_len := lerpf(2.1, 0.85, float(tli) / float(tiers)) * sf
				for s_arm: int in range(3):
					var aa := float(tli) * 1.7 + float(s_arm) * 2.09 - 0.3
					var b_anc := Vector3(0.45 * sf * (ty / h_gl), ty, 0.18 * sf * (ty / h_gl))
					var b_tip := b_anc + Vector3(cos(aa) * t_len * 0.65 + 0.25 * sf, 0.15 * sf, sin(aa) * t_len * 0.65)
					add_tube(st0, [b_anc, b_tip], [0.09 * sf, 0.03 * sf], [cl_b, cl_b], 5)
					add_cupped_card_3x3(st1, b_anc.lerp(b_tip, 0.45), (b_tip - b_anc).normalized(), 1.35 * sf, t_len * 0.95, 0.35 * sf, (tli + s_arm) % 9, Color(0.86, 0.90, 0.78))
			return _commit_mesh([[st0, mats["bark_larch"] as Material], [st1, mats["card_larch"] as Material]])

		"gate_silk":
			# Lush Cfa Silkhead gallery broadleaf (`outland-gate/threshold` & `narrows` ONLY!)
			var h_gs := (7.4 + 1.0 * float(stg)) * sf
			var cs_b := Color(0.50, 0.46, 0.40)
			add_tube(st0, [Vector3(0, -0.45, 0), Vector3(0, h_gs * 0.46, 0), Vector3(0.08 * sf, h_gs * 0.76, 0)], [0.42 * sf, 0.28 * sf, 0.12 * sf], [cs_b.darkened(0.16), cs_b, cs_b], 8)
			var n_limbs := 4 + stg
			for sli: int in range(n_limbs):
				var sla := float(sli) * TAU / float(n_limbs) + 0.4
				var l_anc := Vector3(0, h_gs * (0.45 + 0.08 * float(sli % 3)), 0)
				var l_end := l_anc + Vector3(cos(sla) * 2.1 * sf, 1.45 * sf, sin(sla) * 2.1 * sf)
				add_tube(st0, [l_anc, l_end], [0.14 * sf, 0.05 * sf], [cs_b, cs_b], 6)
				for cpi: int in range(3):
					var cpa := sla + (float(cpi) - 1.0) * 0.62
					add_cupped_card_3x3(st1, l_anc.lerp(l_end, 0.65), Vector3(cos(cpa), 0.38, sin(cpa)), 1.65 * sf, 1.95 * sf, 0.38 * sf, (sli + cpi) % 9, Color(0.76, 0.92, 0.74))
			return _commit_mesh([[st0, mats["bark_willow"] as Material], [st1, mats["card_willow"] as Material]])

	# Fallback cushion
	add_crust_plaque(st0, Vector3.ZERO, 0.65 * sf, 0.16 * sf, 0.22, Color(0.52, 0.56, 0.48), Color(0.42, 0.46, 0.40), 6, 0.20, 12)
	return _commit_mesh([[st0, m_flesh]])


static func _choose_stage(rng: KRand.Stream, col_age: float) -> int:
	var u := float(rng.next())
	var bias := clampf(col_age, 0.15, 0.95)
	var s := clampf(u * 0.72 + bias * 0.28, 0.0, 0.999)
	if s < 0.14:
		return 0
	elif s < 0.32:
		return 1
	elif s < 0.56:
		return 2
	elif s < 0.82:
		return 3
	return 4


static func _hits_avoid(px: float, pz: float, avoid_2d: Array, scale_r: float = 0.82) -> bool:
	for av_v: Variant in avoid_2d:
		if av_v is Vector3:
			var av := av_v as Vector3
			if Vector2(px - av.x, pz - av.y).length() < av.z * scale_r:
				return true
	return false


static func populate_station_flora(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	vor: RefCounted,
	protos: Dictionary,
	avoid_2d: Array,
	far_mat: Material
) -> Dictionary:
	var rng := KRand.Stream.new(0x4F55544C + (biome_id + "/" + station_id).hash())
	var bucket_xforms: Dictionary = {} # "sp#stg" -> Array[Transform3D]
	var species_counts: Dictionary = {}
	var stage_hist: Array[int] = [0, 0, 0, 0, 0]
	var placed_records: Array[Dictionary] = []

	if biome_id == "outlands" and vor != null:
		_scatter_outlands_colonial_flora(station_id, sampler, vor, rng, avoid_2d, bucket_xforms, species_counts, stage_hist, placed_records)
	else:
		_scatter_outland_gate_flora(station_id, sampler, rng, avoid_2d, bucket_xforms, species_counts, stage_hist, placed_records)

	var grp := Node3D.new()
	grp.name = "OlFiveStageFlora"
	parent.add_child(grp)

	var total_instances := 0
	for bkey_v: Variant in bucket_xforms.keys():
		var bkey := str(bkey_v)
		var xfs: Array = bucket_xforms[bkey]
		if xfs.is_empty():
			continue
		var parts := bkey.split("#")
		var sp_k := parts[0]
		var stg_i := int(parts[1])
		if not protos.has(sp_k):
			continue
		var mesh_arr: Array = protos[sp_k]
		var mesh_use := mesh_arr[stg_i] as Mesh
		if mesh_use == null or mesh_use.get_surface_count() == 0:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_use
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "OlFlora_%s_S%d" % [sp_k, stg_i]
		mmi.multimesh = mm
		mmi.set_meta("species", sp_k)
		mmi.set_meta("stage", stg_i)
		grp.add_child(mmi)
		total_instances += xfs.size()

	var far_count := _scatter_far_continuation(parent, biome_id, station_id, sampler, protos, rng, far_mat)
	var stages_present := 0
	for sc_n: int in stage_hist:
		if sc_n > 0:
			stages_present += 1

	return {
		"total_instances": total_instances,
		"species_count": species_counts.size(),
		"species_counts": species_counts,
		"stages_present": stages_present,
		"stage_histogram": stage_hist,
		"far_canopy_count": far_count,
		"placed_records": placed_records,
	}


static func _record_instance(
	sp: String,
	stg: int,
	px: float,
	py: float,
	pz: float,
	nrm: Vector3,
	yaw: float,
	sc_jit: float,
	col_id: String,
	col_type: String,
	bucket_xforms: Dictionary,
	species_counts: Dictionary,
	stage_hist: Array[int],
	placed_records: Array[Dictionary]
) -> void:
	var meta: Dictionary = OlColonyVoronoi.SPECIES_META.get(sp, {})
	var role := str(meta.get("role", ""))
	var align_k := 0.14 if bool(meta.get("is_tree", false)) else 0.72
	if sp == "mirepad":
		align_k = 0.04
	var bkey := "%s#%d" % [sp, stg]
	if not bucket_xforms.has(bkey):
		bucket_xforms[bkey] = []
	(bucket_xforms[bkey] as Array).append(grounded_xform(px, py, pz, nrm, yaw, sc_jit, align_k))
	species_counts[sp] = int(species_counts.get(sp, 0)) + 1
	stage_hist[stg] += 1
	placed_records.append({
		"key": sp,
		"role": role,
		"type": col_type,
		"colony": col_id,
		"stage": stg,
		"x": px,
		"y": py,
		"z": pz,
	})


static func _scatter_outlands_colonial_flora(
	station_id: String,
	sampler: RefCounted,
	vor: RefCounted,
	rng: KRand.Stream,
	avoid_2d: Array,
	bucket_xforms: Dictionary,
	species_counts: Dictionary,
	stage_hist: Array[int],
	placed_records: Array[Dictionary]
) -> void:
	# 1. Main Power-Voronoi colonial pass (`2,150` instances across `[-248, 248]^2` for rich alien ground cover!)
	for _i: int in range(4200):
		if placed_records.size() >= 2150:
			break
		var px := (float(rng.next()) * 2.0 - 1.0) * 246.0
		var pz := (float(rng.next()) * 2.0 - 1.0) * 246.0
		if _hits_avoid(px, pz, avoid_2d, 0.85):
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
		if nrm.y < 0.42:
			continue

		var q: Dictionary = vor.call("at", px, pz, sampler)
		if not bool(q["has_c"]):
			continue
		var cid := str(q["id"])
		var ctype := str(q["type"])
		var lv := int(q["level"])
		var on_seam := bool(q["seam"])
		var age := float(q["age"])

		var sp := ""
		var place_y := py
		if on_seam:
			# STRICT SEAM RULE (`PLAN.md` §4): ONLY `warden`s (`combmast` on Mast, `ember` on Steppe) on their own side (`lv == 2`)!
			if wy > py - 0.05 or lv != 2:
				continue
			if ctype == "mast":
				sp = "combmast"
			elif ctype == "steppe":
				sp = "ember"
			else:
				continue
		elif lv == 1:
			# STRICT RUNNER REACH RULE: ONLY `runner`s (`pleatcol`, `stilt`, `pebblemat`) on `level == 1` cord reach!
			if wy > py - 0.05:
				continue
			if ctype == "veil":
				sp = "pleatcol"
			elif ctype == "wadi":
				sp = "stilt"
			elif ctype == "rim":
				sp = "pebblemat"
			else:
				continue
		else:
			# Core territory (`lv == 2`, `seam == false`)
			if ctype == "river":
				if wy > py + 0.04 and wy < py + 1.15:
					sp = "mirepad"
					place_y = wy + 0.02
				elif wy <= py + 0.12 and wy >= py - 1.8:
					sp = "pipereed" if float(rng.next()) < 0.62 else "glowbell"
				else:
					sp = "pipereed" if float(rng.next()) < 0.55 else "glowbell"
			else:
				if wy > py - 0.05:
					continue
				match ctype:
					"veil":
						var rv := float(rng.next())
						sp = "fogpelt" if rv < 0.40 else ("veilcap" if rv < 0.74 else "lantern")
					"mast":
						var rm := float(rng.next())
						sp = "deckcap" if rm < 0.42 else ("capshrub" if rm < 0.76 else "curtain")
					"copper":
						if bool(vor.call("is_ore_bed", px, pz, sampler)) and float(rng.next()) < 0.34:
							sp = "lacecrust"
						else:
							var rc := float(rng.next())
							sp = "greenfan" if rc < 0.38 else ("drums" if rc < 0.70 else "tqshelf")
					"nursery":
						var rn := float(rng.next())
						sp = "rosette" if rn < 0.34 else ("gallstack" if rn < 0.60 else ("podtower" if rn < 0.84 else "broodpad"))
					"steppe":
						var rs := float(rng.next())
						sp = "needlefur" if rs < 0.44 else ("greycush" if rs < 0.74 else "sacbrush")
					"wadi":
						sp = "ribbon" if float(rng.next()) < 0.58 else "bellpool"
					"salt":
						var rsl := float(rng.next())
						sp = "brinefilm" if rsl < 0.42 else ("glasstube" if rsl < 0.72 else "saltfan")
					"rim":
						sp = "icecrust" if float(rng.next()) < 0.52 else "frostpuff"
		if sp == "":
			continue
		var stg := _choose_stage(rng, age)
		var sc_jit := 0.86 + 0.28 * float(rng.next())
		_record_instance(sp, stg, px, place_y, pz, nrm, float(rng.next()) * TAU, sc_jit, cid, ctype, bucket_xforms, species_counts, stage_hist, placed_records)

	# 2. Dedicated Seam-Warden Hedge Pass (`combmast` on Mast seams, scarlet `ember` on Steppe seams!)
	var seam_added := 0
	for _si: int in range(1800):
		if seam_added >= 95:
			break
		var sx := (float(rng.next()) * 2.0 - 1.0) * 238.0
		var sz := (float(rng.next()) * 2.0 - 1.0) * 238.0
		if _hits_avoid(sx, sz, avoid_2d, 0.75):
			continue
		var sy := float(sampler.call("terrain_h", sx, sz))
		if float(sampler.call("water_h", sx, sz)) > sy - 0.08:
			continue
		var qs: Dictionary = vor.call("at", sx, sz, sampler)
		if not bool(qs["has_c"]) or not bool(qs["seam"]) or int(qs["level"]) != 2:
			continue
		var w_sp := "combmast" if str(qs["type"]) == "mast" else ("ember" if str(qs["type"]) == "steppe" else "")
		if w_sp == "":
			continue
		var snrm: Vector3 = sampler.call("terrain_normal", sx, sz)
		_record_instance(w_sp, _choose_stage(rng, float(qs["age"])), sx, sy, sz, snrm, float(rng.next()) * TAU, 0.90 + 0.24 * float(rng.next()), str(qs["id"]), str(qs["type"]), bucket_xforms, species_counts, stage_hist, placed_records)
		seam_added += 1

	# 3. Dedicated Cord-Reach Runner Pass (`pleatcol`, `stilt`, `pebblemat` strictly where `level == 1` & `seam == false`!)
	var run_added := 0
	for _ri: int in range(1400):
		if run_added >= 55:
			break
		var rx := (float(rng.next()) * 2.0 - 1.0) * 242.0
		var rz := (float(rng.next()) * 2.0 - 1.0) * 242.0
		if _hits_avoid(rx, rz, avoid_2d, 0.75):
			continue
		var ry := float(sampler.call("terrain_h", rx, rz))
		if float(sampler.call("water_h", rx, rz)) > ry - 0.08:
			continue
		var qr: Dictionary = vor.call("at", rx, rz, sampler)
		if not bool(qr["has_c"]) or bool(qr["seam"]) or int(qr["level"]) != 1:
			continue
		var r_sp := "pleatcol" if str(qr["type"]) == "veil" else ("stilt" if str(qr["type"]) == "wadi" else ("pebblemat" if str(qr["type"]) == "rim" else ""))
		if r_sp == "":
			continue
		var rnrm: Vector3 = sampler.call("terrain_normal", rx, rz)
		_record_instance(r_sp, _choose_stage(rng, float(qr["age"])), rx, ry, rz, rnrm, float(rng.next()) * TAU, 0.88 + 0.24 * float(rng.next()), str(qr["id"]), str(qr["type"]), bucket_xforms, species_counts, stage_hist, placed_records)
		run_added += 1

	# 4. Solitary Non-Colonial Decomposers (`logcrust`, `bonebloom`, `glowtubes` carrying `colony = ""`, `type = ""`, NEVER on seams!)
	var dec_pool: Array[String] = ["logcrust", "glowtubes", "bonebloom"]
	if station_id in ["gems", "plains", "nursery"]:
		dec_pool = ["bonebloom", "bonebloom", "glowtubes"]
	var dec_added := 0
	for _di: int in range(420):
		if dec_added >= 48:
			break
		var dx := (float(rng.next()) * 2.0 - 1.0) * 224.0
		var dz := (float(rng.next()) * 2.0 - 1.0) * 224.0
		if _hits_avoid(dx, dz, avoid_2d, 0.75):
			continue
		var dy := float(sampler.call("terrain_h", dx, dz))
		if float(sampler.call("water_h", dx, dz)) > dy - 0.12:
			continue
		var qd: Dictionary = vor.call("at", dx, dz, sampler)
		if bool(qd["seam"]):
			continue
		var dsp := dec_pool[int(floor(float(rng.next()) * float(dec_pool.size()))) % dec_pool.size()]
		var dnrm: Vector3 = sampler.call("terrain_normal", dx, dz)
		_record_instance(dsp, int(floor(float(rng.next()) * 5.0)) % 5, dx, dy, dz, dnrm, float(rng.next()) * TAU, 0.85 + 0.30 * float(rng.next()), "", "", bucket_xforms, species_counts, stage_hist, placed_records)
		dec_added += 1

	# 5. Ancestral Earth-like Crops (`palm`, `willow`, `fieldweed`) — STRICTLY on `outlands/river` Coyote Valley terraces (`0` on all 6 wild Outlands stations!)
	if station_id == "river":
		var crops_added := 0
		for _ci: int in range(520):
			if crops_added >= 135:
				break
			var cx := lerpf(-132.0, -14.0, float(rng.next()))
			var cz := lerpf(-95.0, 62.0, float(rng.next()))
			if _hits_avoid(cx, cz, avoid_2d, 0.80):
				continue
			var cy := float(sampler.call("terrain_h", cx, cz))
			if float(sampler.call("water_h", cx, cz)) > cy - 0.12:
				continue
			var cnrm: Vector3 = sampler.call("terrain_normal", cx, cz)
			if cnrm.y < 0.72:
				continue
			var uc := float(rng.next())
			var csp := "fieldweed" if uc < 0.54 else ("palm" if uc < 0.80 else "willow")
			_record_instance(csp, int(floor(float(rng.next()) * 5.0)) % 5, cx, cy, cz, cnrm, float(rng.next()) * TAU, 0.88 + 0.24 * float(rng.next()), "", "", bucket_xforms, species_counts, stage_hist, placed_records)
			crops_added += 1


static func _scatter_outland_gate_flora(
	station_id: String,
	sampler: RefCounted,
	rng: KRand.Stream,
	avoid_2d: Array,
	bucket_xforms: Dictionary,
	species_counts: Dictionary,
	stage_hist: Array[int],
	placed_records: Array[Dictionary]
) -> void:
	## Outland Gate 4-Station Ecotone & One-Way Biological Filter (`biomes/outlandgate/PLAN.md`):
	##   - `narrows`: Wind-flagged `gate_larch`, riparian `willow`, `gate_silk` below gate, `0` wild Outlands colonies past Seed-Law gate!
	##   - `west-bench`: Subalpine `gate_larch`, `willow`, `greycush` & seep `curtain` around mineral springs
	##   - `tarn`: One-way northward fungoid stragglers (`rosette`, `gallstack`, `greycush`, `pebblemat`, `curtain`) washed down from the Nursery scarp + stunted `gate_larch` & `willow`!
	##   - `threshold`: Lush Cfa Spider Lake gallery forest (`gate_silk`, `willow`, `palm`, `fieldweed`) — `0` Outlands xeno fungoids!
	for _i: int in range(2200):
		if placed_records.size() >= 860:
			break
		var px := (float(rng.next()) * 2.0 - 1.0) * 238.0
		var pz := (float(rng.next()) * 2.0 - 1.0) * 238.0
		if _hits_avoid(px, pz, avoid_2d, 0.85):
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py - 0.12:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
		if nrm.y < 0.50:
			continue

		var sp := ""
		var u := float(rng.next())
		match station_id:
			"narrows":
				var rx := absf(px - 11.0 * sin(pz * 0.015))
				if rx < 20.0:
					continue # braided gravel channel kept open
				elif rx < 44.0:
					sp = "willow" if u < 0.62 else "fieldweed"
				else:
					sp = "gate_larch" if u < 0.64 else ("gate_silk" if (pz < -24.0 and u < 0.86) else "willow")
			"west-bench":
				var near_seep := (px > -52.0 and px < 28.0 and pz > -36.0 and pz < 44.0)
				if near_seep:
					sp = "curtain" if u < 0.45 else ("willow" if u < 0.78 else "fieldweed")
				else:
					sp = "gate_larch" if u < 0.56 else ("greycush" if u < 0.82 else "willow")
			"tarn":
				# Jökulhlaup cobble floor & Nursery scarp foot: one-way northward fungoid stragglers + stunted larch/willow!
				if pz > 35.0 or px > 28.0:
					sp = "rosette" if u < 0.28 else ("gallstack" if u < 0.48 else ("pebblemat" if u < 0.68 else ("greycush" if u < 0.86 else "gate_larch")))
				else:
					sp = "willow" if u < 0.36 else ("gate_larch" if u < 0.66 else ("curtain" if u < 0.84 else "greycush"))
			"threshold":
				sp = "gate_silk" if u < 0.42 else ("willow" if u < 0.68 else ("palm" if u < 0.84 else "fieldweed"))

		if sp == "":
			continue
		var stg := int(floor(float(rng.next()) * 5.0)) % 5
		_record_instance(sp, stg, px, py, pz, nrm, float(rng.next()) * TAU, 0.86 + 0.28 * float(rng.next()), "", "", bucket_xforms, species_counts, stage_hist, placed_records)


static func _scatter_far_continuation(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	rng: KRand.Stream,
	_far_mat: Material
) -> int:
	## Scatters authentic mature (`stage 3`) canopy silhouettes onto `FarTerrain` (`310..1,380 m`) — ZERO clay bullet-cones!
	var far_sp := "veilcap"
	if biome_id == "outland-gate":
		far_sp = "gate_silk" if station_id == "threshold" else "gate_larch"
	else:
		match station_id:
			"fog-wall":
				far_sp = "veilcap"
			"river", "mires", "house":
				far_sp = "deckcap"
			"gems":
				far_sp = "drums"
			"plains":
				far_sp = "greycush"
			"nursery":
				far_sp = "podtower"
	if not protos.has(far_sp):
		return 0
	var mesh_use := (protos[far_sp] as Array)[3] as Mesh
	if mesh_use == null:
		return 0
	var xfs: Array[Transform3D] = []
	for _i: int in range(720):
		if xfs.size() >= 260:
			break
		var ang := float(rng.next()) * TAU
		var dist := lerpf(315.0, 1320.0, pow(float(rng.next()), 0.72))
		var fx := cos(ang) * dist
		var fz := sin(ang) * dist
		var fy := float(sampler.call("terrain_h", fx, fz))
		if float(sampler.call("water_h", fx, fz)) > fy - 0.25:
			continue
		var fnrm: Vector3 = sampler.call("terrain_normal", fx, fz)
		if fnrm.y < 0.62:
			continue
		var fsc := 1.05 + 0.35 * float(rng.next())
		xfs.append(grounded_xform(fx, fy - 0.25, fz, fnrm, float(rng.next()) * TAU, fsc, 0.15))
	if xfs.is_empty():
		return 0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh_use
	mm.instance_count = xfs.size()
	for idx: int in range(xfs.size()):
		mm.set_instance_transform(idx, xfs[idx])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "OlFarCanopyContinuation_%s" % far_sp
	mmi.multimesh = mm
	parent.add_child(mmi)
	return xfs.size()
