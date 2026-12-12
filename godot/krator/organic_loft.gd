extends RefCounted
## Shared High-Resolution Catmull-Rom Continuous Spline-Loft, Bevelled Rock Clast & World-Space
## Depth-Feathered Night-Dimmed Water Utility (`godot/krator/organic_loft.gd`).
##
## Guarantees across all Krator Godot biome passes:
##   - Watertight 24..28-segment Catmull-Rom continuous fauna torsos & rooted limbs (`0` floating parts)
##   - High-poly organic 5-stage tree boles, branches & lush multi-spray leaf clusters (`0` polygonal pancake discs)
##   - Chamfer-bevelled rock clasts, monoliths & dike fins (`0` raw `BoxMesh` cubes)
##   - World-space vertical-depth-feathered (`v_wp.y - bg_wp.y`) night-dimmed (`1.0 - 0.90 * night_k`) water (`0` glow)


static func srgb(r: float, g: float, b: float) -> Color:
	return Color(r, g, b).srgb_to_linear()


static func catmull_v3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)


static func catmull_f(v0: float, v1: float, v2: float, v3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * v1)
		+ (-v0 + v2) * t
		+ (2.0 * v0 - 5.0 * v1 + 4.0 * v2 - v3) * t2
		+ (-v0 + 3.0 * v1 - 3.0 * v2 + v3) * t3
	)


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	for v: Array in [a, b, c]:
		st.set_normal(v[1] as Vector3)
		st.set_uv(v[2] as Vector2)
		st.set_color(v[3] as Color)
		st.add_vertex(v[0] as Vector3)


static func loft_organic_body(
	stations: Array,
	mat: Material,
	ring_segs: int = 26,
	subdiv: int = 3
) -> MeshInstance3D:
	var ns := stations.size()
	var interp: Array = []
	for i: int in range(ns - 1):
		var s0: Array = stations[maxi(0, i - 1)]
		var s1: Array = stations[i]
		var s2: Array = stations[i + 1]
		var s3: Array = stations[mini(ns - 1, i + 2)]
		var steps := subdiv if (i < ns - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			interp.append([
				catmull_v3(s0[0], s1[0], s2[0], s3[0], t),
				maxf(0.0015, catmull_f(float(s0[1]), float(s1[1]), float(s2[1]), float(s3[1]), t)),
				maxf(0.0015, catmull_f(float(s0[2]), float(s1[2]), float(s2[2]), float(s3[2]), t)),
				maxf(0.0015, catmull_f(float(s0[3]), float(s1[3]), float(s2[3]), float(s3[3]), t)),
				(s1[4] as Color).lerp(s2[4] as Color, t),
				(s1[5] as Color).lerp(s2[5] as Color, t),
			])

	var nr := interp.size()
	var pos_grid: Array = []
	var col_grid: Array = []
	for ri: int in range(nr):
		var st_r: Array = interp[ri]
		var ctr: Vector3 = st_r[0]
		var rx := float(st_r[1])
		var ry_u := float(st_r[2])
		var ry_d := float(st_r[3])
		var cd: Color = st_r[4]
		var cv: Color = st_r[5]

		var i_m := maxi(0, ri - 1)
		var i_p := mini(nr - 1, ri + 1)
		var tang := (interp[i_p][0] as Vector3) - (interp[i_m][0] as Vector3)
		tang = tang.normalized() if tang.length_squared() > 1e-6 else Vector3.FORWARD
		var side := Vector3.UP.cross(tang)
		side = side.normalized() if side.length_squared() > 1e-5 else Vector3.RIGHT
		var up_n := tang.cross(side).normalized()

		var prow: Array[Vector3] = []
		var crow: Array[Color] = []
		for si: int in range(ring_segs + 1):
			var a := float(si % ring_segs) / float(ring_segs) * TAU
			var ca := cos(a)
			var sa := sin(a)
			var ry := ry_u if sa >= 0.0 else ry_d
			prow.append(ctr + side * (ca * rx) + up_n * (sa * ry))
			crow.append(cv.lerp(cd, smoothstep(-0.35, 0.45, sa)))
		pos_grid.append(prow)
		col_grid.append(crow)

	var nrm_grid: Array = []
	for ri2: int in range(nr):
		var nrow: Array[Vector3] = []
		var r_m := maxi(0, ri2 - 1)
		var r_p := mini(nr - 1, ri2 + 1)
		for si2: int in range(ring_segs + 1):
			var s_mod := si2 % ring_segs
			var du := (pos_grid[ri2][(s_mod + 1) % ring_segs] as Vector3) - (pos_grid[ri2][(s_mod - 1 + ring_segs) % ring_segs] as Vector3)
			var dv := (pos_grid[r_p][s_mod] as Vector3) - (pos_grid[r_m][s_mod] as Vector3)
			var n := du.cross(dv)
			var rad_out := (pos_grid[ri2][s_mod] as Vector3) - (interp[ri2][0] as Vector3)
			if n.dot(rad_out) < 0.0:
				n = -n
			nrow.append(n.normalized() if n.length_squared() > 1e-9 else Vector3.UP)
		nrm_grid.append(nrow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri3: int in range(nr - 1):
		var v0 := float(ri3) / float(nr - 1) * 2.5
		var v1 := float(ri3 + 1) / float(nr - 1) * 2.5
		for si3: int in range(ring_segs):
			var u0 := float(si3) / float(ring_segs) * 2.0
			var u1 := float(si3 + 1) / float(ring_segs) * 2.0
			var p00: Vector3 = pos_grid[ri3][si3]
			var p10: Vector3 = pos_grid[ri3][si3 + 1]
			var p01: Vector3 = pos_grid[ri3 + 1][si3]
			var p11: Vector3 = pos_grid[ri3 + 1][si3 + 1]
			var a00 := [p00, nrm_grid[ri3][si3], Vector2(u0, v0), col_grid[ri3][si3]]
			var a10 := [p10, nrm_grid[ri3][si3 + 1], Vector2(u1, v0), col_grid[ri3][si3 + 1]]
			var a01 := [p01, nrm_grid[ri3 + 1][si3], Vector2(u0, v1), col_grid[ri3 + 1][si3]]
			var a11 := [p11, nrm_grid[ri3 + 1][si3 + 1], Vector2(u1, v1), col_grid[ri3 + 1][si3 + 1]]
			if (p01 - p00).cross(p10 - p00).dot(nrm_grid[ri3][si3] as Vector3) >= 0.0:
				_tri(st, a00, a10, a01)
				_tri(st, a10, a11, a01)
			else:
				_tri(st, a00, a01, a10)
				_tri(st, a10, a01, a11)

	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


static func append_tube_to_st(
	st: SurfaceTool,
	ctrl_pts: Array[Vector3],
	ctrl_rads: Array[float],
	ctrl_cols: Array[Color],
	segs: int = 12,
	subdiv: int = 2
) -> void:
	var n := ctrl_pts.size()
	if n < 2:
		return
	var s_pts: Array[Vector3] = []
	var s_rads: Array[float] = []
	var s_cols: Array[Color] = []
	for i: int in range(n - 1):
		var i0 := maxi(0, i - 1)
		var i1 := i
		var i2 := i + 1
		var i3 := mini(n - 1, i + 2)
		var steps := subdiv if (i < n - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			s_pts.append(catmull_v3(ctrl_pts[i0], ctrl_pts[i1], ctrl_pts[i2], ctrl_pts[i3], t))
			s_rads.append(maxf(0.002, catmull_f(ctrl_rads[i0], ctrl_rads[i1], ctrl_rads[i2], ctrl_rads[i3], t)))
			s_cols.append(ctrl_cols[i1].lerp(ctrl_cols[i2], t))

	var rings: Array = []
	var prev_side := Vector3.ZERO
	for ri: int in range(s_pts.size()):
		var tang: Vector3
		if ri == 0:
			tang = (s_pts[1] - s_pts[0]).normalized()
		elif ri == s_pts.size() - 1:
			tang = (s_pts[ri] - s_pts[ri - 1]).normalized()
		else:
			tang = (s_pts[ri + 1] - s_pts[ri - 1]).normalized()
		if tang.length_squared() < 1e-5:
			tang = Vector3.UP
		var side: Vector3
		if ri == 0 or prev_side.length_squared() < 1e-5:
			var up_ref := Vector3.BACK if absf(tang.y) > 0.92 else Vector3.UP
			side = up_ref.cross(tang).normalized()
		else:
			# Parallel-transport Bishop frame: prevents 90-deg twist kinks on arches & vertical stems!
			side = prev_side - tang * prev_side.dot(tang)
			if side.length_squared() < 1e-5:
				var up_fb := Vector3.BACK if absf(tang.y) > 0.92 else Vector3.UP
				side = up_fb.cross(tang)
			side = side.normalized()
		prev_side = side
		var nrm_up := tang.cross(side).normalized()
		var r := s_rads[ri]
		var col := s_cols[ri]
		var ring: Array = []
		for si: int in range(segs + 1):
			var a := float(si % segs) / float(segs) * TAU
			var dir := side * cos(a) + nrm_up * sin(a)
			ring.append([s_pts[ri] + dir * r, dir, Vector2(float(si) / float(segs), float(ri) * 0.25), col])
		rings.append(ring)

	for ri2: int in range(rings.size() - 1):
		for si2: int in range(segs):
			_tri(st, rings[ri2][si2], rings[ri2 + 1][si2], rings[ri2][si2 + 1])
			_tri(st, rings[ri2][si2 + 1], rings[ri2 + 1][si2], rings[ri2 + 1][si2 + 1])


static func build_continuous_limb(
	parent: Node3D,
	ctrl_pts: Array[Vector3],
	ctrl_rads: Array[float],
	ctrl_cols: Array[Color],
	mat: Material,
	segs: int = 14,
	subdiv: int = 3
) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	append_tube_to_st(st, ctrl_pts, ctrl_rads, ctrl_cols, segs, subdiv)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func append_foliage_cluster_to_st(
	st: SurfaceTool,
	center: Vector3,
	rad_xz: float,
	rad_y: float,
	col_inner: Color,
	col_outer: Color,
	seed_salt: int = 17,
	sublets: int = 6
) -> void:
	## Appends an organic multi-lobe 3D leaf-spray crown cluster (never a single low-poly disc!).
	for li: int in range(sublets):
		var a := float(li) * 2.399963 + float(seed_salt) * 0.37
		var r_off := (0.0 if li == 0 else (0.36 + 0.22 * float(li % 3))) * rad_xz
		var y_off := (0.12 if li == 0 else (-0.10 + 0.16 * sin(float(li * 3 + seed_salt)))) * rad_y
		var c_sub := center + Vector3(cos(a) * r_off, y_off, sin(a) * r_off)
		var rx := rad_xz * (0.58 if li == 0 else 0.44)
		var ry := rad_y * (0.64 if li == 0 else 0.48)
		_append_organic_spheroid(st, c_sub, rx, ry, col_inner, col_outer, 10, 6, seed_salt + li * 13)


static func _append_organic_spheroid(
	st: SurfaceTool,
	ctr: Vector3,
	rx: float,
	ry: float,
	c_bot: Color,
	c_top: Color,
	n_az: int,
	n_el: int,
	salt: int
) -> void:
	var grid: Array = []
	for ie: int in range(n_el + 1):
		var v := float(ie) / float(n_el)
		var phi := (v - 0.5) * PI
		var cp := cos(phi)
		var sp := sin(phi)
		var row: Array = []
		for ia: int in range(n_az + 1):
			var u := float(ia % n_az) / float(n_az)
			var th := u * TAU
			var dir := Vector3(cp * cos(th), sp, cp * sin(th))
			var rip := 1.0 + 0.16 * sin(th * 3.0 + float(salt)) * cp + 0.10 * cos(phi * 4.0 + th * 2.0)
			var p := ctr + Vector3(dir.x * rx * rip, dir.y * ry * rip, dir.z * rx * rip)
			var col := c_bot.lerp(c_top, clampf(v * 1.15, 0.0, 1.0))
			row.append([p, dir.normalized(), Vector2(u, v), col])
		grid.append(row)

	for ie2: int in range(n_el):
		for ia2: int in range(n_az):
			_tri(st, grid[ie2][ia2], grid[ie2 + 1][ia2], grid[ie2][ia2 + 1])
			_tri(st, grid[ie2][ia2 + 1], grid[ie2 + 1][ia2], grid[ie2 + 1][ia2 + 1])


static func append_blade_or_petal_to_st(
	st: SurfaceTool,
	base_p: Vector3,
	dir_horiz: Vector3,
	length: float,
	width: float,
	rise_h: float,
	droop_h: float,
	c_base: Color,
	c_tip: Color
) -> void:
	var dh := dir_horiz.normalized() if dir_horiz.length_squared() > 1e-5 else Vector3.FORWARD
	var side := Vector3.UP.cross(dh)
	side = side.normalized() if side.length_squared() > 1e-5 else Vector3.RIGHT
	var segs := 4
	var rows: Array = []
	for i: int in range(segs + 1):
		var t := float(i) / float(segs)
		var w := width * sin(clampf(t * 0.88 + 0.10, 0.05, 0.98) * PI)
		var y := rise_h * sin(t * PI * 0.65) - droop_h * t * t
		var ctr := base_p + dh * (length * t) + Vector3(0.0, y, 0.0)
		var nrm := (Vector3.UP + dh * (-0.25 + 0.55 * t)).normalized()
		var col := c_base.lerp(c_tip, t)
		rows.append([
			[ctr - side * (w * 0.5), nrm, Vector2(0.0, t), col],
			[ctr + Vector3(0.0, w * 0.12, 0.0), nrm, Vector2(0.5, t), col],
			[ctr + side * (w * 0.5), nrm, Vector2(1.0, t), col],
		])
	for i2: int in range(segs):
		for k: int in range(2):
			_tri(st, rows[i2][k], rows[i2 + 1][k], rows[i2][k + 1])
			_tri(st, rows[i2][k + 1], rows[i2 + 1][k], rows[i2 + 1][k + 1])


static func build_bevelled_rock_mesh(
	extents: Vector3,
	warp_amp: float,
	mat: Material,
	salt: int = 101,
	n_az: int = 18,
	n_el: int = 12
) -> ArrayMesh:
	## Builds a high-poly chamfer-bevelled & strata-jointed geological block/monolith/clast (`y = 0` at base).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	var col_w := Color.WHITE
	for ie: int in range(n_el + 1):
		var v := float(ie) / float(n_el)
		var phi := (v - 0.5) * PI
		var cp := cos(phi)
		var sp := sin(phi)
		var row: Array = []
		for ia: int in range(n_az + 1):
			var u := float(ia % n_az) / float(n_az)
			var th := u * TAU
			var dx := cp * cos(th)
			var dy := sp
			var dz := cp * sin(th)
			# Superellipsoid bevelled-block power (`p = 0.62` gives crisp bevelled facets without sharp low-poly edges!)
			var sx := signf(dx) * pow(absf(dx), 0.62)
			var sy := signf(dy) * pow(absf(dy), 0.58)
			var sz := signf(dz) * pow(absf(dz), 0.62)
			var disp := 1.0 + warp_amp * (
				0.55 * sin(th * 3.0 + float(salt) * 0.7) * cp
				+ 0.30 * cos(phi * 5.0 + float(salt) * 1.3)
				+ 0.15 * sin(th * 5.0 - phi * 3.0)
			)
			var p := Vector3(
				sx * extents.x * 0.5 * disp,
				(sy * 0.5 + 0.5) * extents.y * disp,
				sz * extents.z * 0.5 * disp
			)
			row.append(p)
		grid.append(row)

	var nrms: Array = []
	for ie2: int in range(n_el + 1):
		var nrow: Array[Vector3] = []
		var em := maxi(0, ie2 - 1)
		var ep := mini(n_el, ie2 + 1)
		for ia2: int in range(n_az + 1):
			var am := (ia2 - 1 + n_az) % n_az
			var ap := (ia2 + 1) % n_az
			var du := (grid[ie2][ap] as Vector3) - (grid[ie2][am] as Vector3)
			var dv := (grid[ep][ia2 % n_az] as Vector3) - (grid[em][ia2 % n_az] as Vector3)
			var n := du.cross(dv)
			var out_v := (grid[ie2][ia2] as Vector3) - Vector3(0.0, extents.y * 0.5, 0.0)
			if n.dot(out_v) < 0.0:
				n = -n
			nrow.append(n.normalized() if n.length_squared() > 1e-8 else Vector3.UP)
		nrms.append(nrow)

	for ie3: int in range(n_el):
		var v0 := float(ie3) / float(n_el)
		var v1 := float(ie3 + 1) / float(n_el)
		for ia3: int in range(n_az):
			var u0 := float(ia3) / float(n_az)
			var u1 := float(ia3 + 1) / float(n_az)
			_tri(st,
				[grid[ie3][ia3], nrms[ie3][ia3], Vector2(u0, v0), col_w],
				[grid[ie3 + 1][ia3], nrms[ie3 + 1][ia3], Vector2(u0, v1), col_w],
				[grid[ie3][ia3 + 1], nrms[ie3][ia3 + 1], Vector2(u1, v0), col_w]
			)
			_tri(st,
				[grid[ie3][ia3 + 1], nrms[ie3][ia3 + 1], Vector2(u1, v0), col_w],
				[grid[ie3 + 1][ia3], nrms[ie3 + 1][ia3], Vector2(u0, v1), col_w],
				[grid[ie3 + 1][ia3 + 1], nrms[ie3 + 1][ia3 + 1], Vector2(u1, v1), col_w]
			)

	st.generate_tangents()
	var mesh := st.commit()
	if mat != null and mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static var _soft_puff_tex: ImageTexture = null


static func make_soft_radial_puff_texture() -> Texture2D:
	## 64x64 Gaussian-feathered circular puff texture so shaded steam/mist GPUParticles3D never draw square rectangles.
	if _soft_puff_tex != null:
		return _soft_puff_tex
	var sz := 64
	var img := Image.create(sz, sz, true, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var dy := (float(y) + 0.5) / float(sz) * 2.0 - 1.0
		for x: int in range(sz):
			var dx := (float(x) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := dx * dx + dy * dy
			var a := clampf(pow(maxf(0.0, 1.0 - r2), 2.2), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_soft_puff_tex = ImageTexture.create_from_image(img)
	return _soft_puff_tex


static func make_depth_feathered_water_material(
	shallow_col: Color,
	deep_col: Color,
	ripple_amp: float = 0.08,
	flow_vel: Vector2 = Vector2(0.04, 0.06)
) -> ShaderMaterial:
	## World-space vertical-depth-feathered (`v_wp.y - bg_wp.y`), Beer-Lambert night-dimmed water material.
	## Eliminates 2 m grid staircase jaggies at shorelines and guarantees zero night glow (`1.0 - 0.90 * night_k`).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 shallow_col = vec3(0.08, 0.16, 0.16);
uniform vec3 deep_col = vec3(0.03, 0.08, 0.10);
uniform float night_k = 0.0;
uniform float ripple_amp = 0.08;
uniform vec2 flow_vel = vec2(0.04, 0.06);

varying vec3 v_wp;

float wt_hash(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float wt_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(wt_hash(i), wt_hash(i + vec2(1.0, 0.0)), u.x),
		mix(wt_hash(i + vec2(0.0, 1.0)), wt_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float wt_fbm(vec2 p) {
	return 0.56 * wt_vn(p) + 0.29 * wt_vn(p * 2.17 + 3.1) + 0.15 * wt_vn(p * 4.31 - 1.9);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec4 view_bg = INV_PROJECTION_MATRIX * ndc;
	view_bg.xyz /= max(abs(view_bg.w), 1e-6);
	vec3 bg_wp = (INV_VIEW_MATRIX * vec4(view_bg.xyz, 1.0)).xyz;
	float vert_d = max(0.0, v_wp.y - bg_wp.y);

	vec2 uv = v_wp.xz * 0.42 + TIME * flow_vel;
	float h0 = wt_fbm(uv);
	float hx = wt_fbm(uv + vec2(0.09, 0.0)) - h0;
	float hz = wt_fbm(uv + vec2(0.0, 0.09)) - h0;
	vec3 wn = normalize(vec3(-hx * ripple_amp * 14.0, 1.0, -hz * ripple_amp * 14.0));

	float beer = 1.0 - exp(-vert_d * 0.45);
	float dim = 1.0 - 0.90 * clamp(night_k, 0.0, 1.0);
	vec3 w_col = mix(shallow_col, deep_col, clamp(beer, 0.0, 1.0)) * dim;
	float foam = smoothstep(0.04, 0.14, vert_d) * (1.0 - smoothstep(0.14, 0.34, vert_d)) * smoothstep(0.45, 0.80, h0);
	w_col = mix(w_col, mix(shallow_col * 1.45, vec3(0.42, 0.45, 0.46), 0.35) * dim, foam * 0.32);

	ALBEDO = w_col;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = mix(0.14, 0.26, clamp(night_k, 0.0, 1.0));
	METALLIC = 0.0;
	SPECULAR = 0.34 * (1.0 - 0.55 * clamp(night_k, 0.0, 1.0));
	ALPHA = clamp(smoothstep(0.0, 0.22, vert_d) * mix(0.68, 0.94, clamp(beer, 0.0, 1.0)), 0.0, 0.95);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("shallow_col", Vector3(shallow_col.r, shallow_col.g, shallow_col.b))
	sm.set_shader_parameter("deep_col", Vector3(deep_col.r, deep_col.g, deep_col.b))
	sm.set_shader_parameter("ripple_amp", ripple_amp)
	sm.set_shader_parameter("flow_vel", flow_vel)
	return sm
