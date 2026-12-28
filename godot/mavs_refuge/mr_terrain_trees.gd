class_name MavsRefugeTerrainTrees
extends RefCounted
## Hyperjungle Valley Terrain, `Béesh Baatar` Stepped Cataract Gorge + Rock Ledges + Drift Logs,
## Walkable Fallen Log-Bridge, Moving Rope-Ferry, 35 Procedural 300–480 m Hypertrees (`4` Species +
## Secondary/Tertiary Boughs + Snaking Roots + `76` Saplings + `140` 3D Species-Tinted Far Giants +
## Iridescent Prism Gum Violet/Emerald Crowns + Ghostwood Flower Racemes + Baobab Pods + Long Lianas),
## `1,500+` Sub-Canopy Rainforest Mushroom Dome Trees, `8` Giant Fallen Nurse Logs, Bracket Fungi,
## Palms, Tree-Ferns, Aroids, Reeds, Bioluminescent Glow-Fungi & 3D Grass Sward for Mav's Refuge.

const WATER_STILL_SHADER := preload("res://shaders/water_still.gdshader")
const WATER_FALL_SHADER := preload("res://shaders/water_fall.gdshader")
const WATER_PLUNGE_SHADER := preload("res://shaders/water_plunge.gdshader")
const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")

const NEAR_HALF: float = 1600.0
const NEAR_NX: int = 256
const NEAR_NZ: int = 256
const NEAR_STEP: float = (NEAR_HALF * 2.0) / float(NEAR_NX) # 12.5 m
const CHUNKS_PER_SIDE: int = 4

# Species crown habit parameters (`60-trees.js` `TREE_HAB`)
const SPECIES_HAB := [
	# 0 Ironbark: tiered horizontal dark-emerald pine/needle boughs
	{"top_n": 7, "fill_n": 5, "sec_gap": 15.0, "sec_len0": 0.28, "sec_len1": 0.44, "sec_up": 0.08, "sec_curve": -0.10, "ter_gap": 12.0, "clumps": 3, "sz0": 15.0, "sz1": 25.0, "flat": 0.46, "lift": 0.16},
	# 1 Ghostwood: ascending birch-white limbs, airy chartreuse crown + hanging violet flower racemes
	{"top_n": 8, "fill_n": 6, "sec_gap": 14.0, "sec_len0": 0.30, "sec_len1": 0.48, "sec_up": 0.34, "sec_curve": 0.05,  "ter_gap": 11.0, "clumps": 3, "sz0": 14.0, "sz1": 23.0, "flat": 0.58, "lift": 0.24},
	# 2 Prism gum: sweeping rainbow-bark limbs, billowing iridescent emerald/royal-violet canopy clouds
	{"top_n": 8, "fill_n": 6, "sec_gap": 14.0, "sec_len0": 0.30, "sec_len1": 0.46, "sec_up": 0.22, "sec_curve": -0.06, "ter_gap": 11.5, "clumps": 3, "sz0": 16.0, "sz1": 27.0, "flat": 0.54, "lift": 0.22},
	# 3 Gate baobab: bottle trunk, wide flat savannah-jungle crown + hanging orange pod fruits
	{"top_n": 6, "fill_n": 4, "sec_gap": 16.0, "sec_len0": 0.24, "sec_len1": 0.38, "sec_up": 0.14, "sec_curve": -0.08, "ter_gap": 13.0, "clumps": 3, "sz0": 15.0, "sz1": 24.0, "flat": 0.44, "lift": 0.18},
]

var _near_h: PackedFloat32Array = PackedFloat32Array()
var floor_wood: Array[PackedVector4Array] = []       # the giant trees' roots and the fallen logs as drawn, (x, y, z, radius) along each: they have no collider
var river_mat: ShaderMaterial = null
var ferry_raft_node: AnimatableBody3D = null


func set_rain_intensity(rain_k: float) -> void:
	if river_mat != null:
		river_mat.set_shader_parameter("rain_intensity", clampf(rain_k, 0.0, 1.0))
var _ferry_a: Vector3 = Vector3.ZERO
var _ferry_b: Vector3 = Vector3.ZERO
var _ferry_t: float = 0.0

var stats: Dictionary = {
	"terrain_chunks": 0,
	"water_meshes": 0,
	"waterfalls": 0,
	"bark_batches": 0,
	"canopy_clusters": 0,
	"racemes": 0,
	"baobab_pods": 0,
	"saplings": 0,
	"far_trees": 0,
	"subcanopy_trees": 0,
	"nurse_logs": 0,
	"understory_flora": 0,
	"glow_fungi": 0,
	"grass_clumps": 0,
}


func build_all(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D,
	water_root: Node3D,
	trees_root: Node3D,
	flora_root: Node3D
) -> void:
	_build_terrain_and_far_skirt(layout, mat_lib, terrain_root)
	_build_river_cataracts_and_crossings(layout, mat_lib, water_root, terrain_root)
	_build_hypertrees_and_boughs(layout, mat_lib, trees_root)
	_build_understory_fungi_and_grass(layout, mat_lib, flora_root)


## the near ground as it is drawn: a cell's two triangles meet on its h10-h01 diagonal (_build_terrain_and_far_skirt; tests/drawn_ground_test.gd)
func height_at(layout: MavsRefugeLayout, x: float, z: float) -> float:
	if _near_h.is_empty():
		return layout.terrain_h(x, z)
	var gx: float = (x + NEAR_HALF) / NEAR_STEP
	var gz: float = (z + NEAR_HALF) / NEAR_STEP
	if gx < 0.0 or gz < 0.0 or gx >= float(NEAR_NX) or gz >= float(NEAR_NZ):
		return layout.terrain_h(x, z)
	var ix: int = clampi(int(floorf(gx)), 0, NEAR_NX - 1)
	var iz: int = clampi(int(floorf(gz)), 0, NEAR_NZ - 1)
	var fx: float = gx - float(ix)
	var fz: float = gz - float(iz)
	var row: int = NEAR_NX + 1
	var h00: float = _near_h[iz * row + ix]
	var h10: float = _near_h[iz * row + ix + 1]
	var h01: float = _near_h[(iz + 1) * row + ix]
	var h11: float = _near_h[(iz + 1) * row + ix + 1]
	if fx + fz <= 1.0:          # (the two triangles the cell is drawn as)
		return h00 + fx * (h10 - h00) + fz * (h01 - h00)
	return h11 + (1.0 - fx) * (h01 - h11) + (1.0 - fz) * (h10 - h11)


func step_ferry(dt: float) -> void:
	if ferry_raft_node == null or not is_instance_valid(ferry_raft_node):
		return
	_ferry_t += dt * 0.055
	var cyc: float = sin(_ferry_t)
	var u: float = clampf(0.5 + 0.62 * cyc, 0.0, 1.0)
	u = u * u * (3.0 - 2.0 * u)
	ferry_raft_node.global_position = _ferry_a.lerp(_ferry_b, u)


# ---------------------------------------------------------------------------
# Outward Winding Helper (Godot 4 Vulkan `cull_back`: `(v1-v0).cross(v2-v0).dot(N) < 0`)
# ---------------------------------------------------------------------------
static func _emit_tri_outward(
	st: SurfaceTool,
	p0: Vector3, n0: Vector3, uv0: Vector2,
	p1: Vector3, n1: Vector3, uv1: Vector2,
	p2: Vector3, n2: Vector3, uv2: Vector2,
	out_hint: Vector3,
	c0: Vector2 = Vector2.ZERO,
	c1: Vector2 = Vector2.ZERO,
	c2: Vector2 = Vector2.ZERO
) -> void:
	var cr: Vector3 = (p1 - p0).cross(p2 - p0)
	if cr.dot(out_hint) <= 0.0:
		st.set_normal(n0); st.set_uv(uv0); st.set_uv2(c0); st.add_vertex(p0)
		st.set_normal(n1); st.set_uv(uv1); st.set_uv2(c1); st.add_vertex(p1)
		st.set_normal(n2); st.set_uv(uv2); st.set_uv2(c2); st.add_vertex(p2)
	else:
		st.set_normal(n0); st.set_uv(uv0); st.set_uv2(c0); st.add_vertex(p0)
		st.set_normal(n2); st.set_uv(uv2); st.set_uv2(c2); st.add_vertex(p2)
		st.set_normal(n1); st.set_uv(uv1); st.set_uv2(c1); st.add_vertex(p1)


static func _emit_quad_outward(
	st: SurfaceTool,
	p00: Vector3, n00: Vector3, uv00: Vector2,
	p10: Vector3, n10: Vector3, uv10: Vector2,
	p11: Vector3, n11: Vector3, uv11: Vector2,
	p01: Vector3, n01: Vector3, uv01: Vector2,
	c00: Vector2 = Vector2.ZERO,
	c10: Vector2 = Vector2.ZERO,
	c11: Vector2 = Vector2.ZERO,
	c01: Vector2 = Vector2.ZERO
) -> void:
	var hint: Vector3 = (n00 + n10 + n11 + n01).normalized()
	if hint.length_squared() < 1e-4:
		hint = Vector3.UP
	_emit_tri_outward(st, p00, n00, uv00, p10, n10, uv10, p11, n11, uv11, hint, c00, c10, c11)
	_emit_tri_outward(st, p00, n00, uv00, p11, n11, uv11, p01, n01, uv01, hint, c00, c11, c01)


# ---------------------------------------------------------------------------
# 1. Hyperjungle Terrain (`16` Frustum-Culled Chunks + `±3,400 m` Rim Skirt)
# ---------------------------------------------------------------------------
static func road_and_yard_mask(layout: MavsRefugeLayout, x: float, z: float) -> float:
	var w: float = 0.0
	# Tightly wear only actual trail corridors, lift aprons & building footprints (leaving clearing fringes lush with jungle!)
	for tr_d: Dictionary in layout.ground_trails:
		var pts: Array = tr_d["pts"]
		for i: int in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var d: float = MavsRefugeLayout.seg_dist2(x, z, a.x, a.y, b.x, b.y)
			if d < 7.8:
				w = maxf(w, 1.0 - MavsRefugeLayout.smooth01(2.6, 7.5, d))
	for lf: Dictionary in layout.lifts:
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var la: float = float(lf["a"])
		var ap_c := Vector2(lx + cos(la) * 6.5, lz + sin(la) * 6.5)
		var dl: float = Vector2(x - ap_c.x, z - ap_c.y).length()
		if dl < 10.5:
			w = maxf(w, (1.0 - MavsRefugeLayout.smooth01(5.2, 10.2, dl)) * 0.88)
	for pr: Dictionary in layout.ground_precincts:
		var bp: Vector3 = pr["pos"]
		for bd_v: Variant in pr["buildings"]:
			var bd: Dictionary = bd_v
			var off: Vector3 = bd["offset"]
			var db: float = Vector2(x - (bp.x + off.x), z - (bp.z + off.z)).length()
			if db < 11.5:
				w = maxf(w, (1.0 - MavsRefugeLayout.smooth01(6.0, 11.2, db)) * 0.85)
	for camp: Dictionary in layout.clan_camps:
		var cp: Vector3 = camp["pos"]
		var dc: float = Vector2(x - cp.x, z - cp.z).length()
		if dc < 27.0:
			w = maxf(w, (1.0 - MavsRefugeLayout.smooth01(12.0, 26.5, dc)) * 0.72)
	var ge: Dictionary = layout.geomancer_enclave
	if not ge.is_empty():
		var gp: Vector3 = ge["pos"]
		var he: Vector2 = ge["half_extents"]
		var dx_e: float = absf(x - gp.x)
		var dz_e: float = absf(z - gp.z)
		if dx_e < he.x + 4.0 and dz_e < he.y + 4.0:
			var wx_e: float = 1.0 - MavsRefugeLayout.smooth01(he.x - 4.0, he.x + 3.0, dx_e)
			var wz_e: float = 1.0 - MavsRefugeLayout.smooth01(he.y - 4.0, he.y + 3.0, dz_e)
			w = maxf(w, wx_e * wz_e * 0.92)
	var nc_g: Dictionary = layout.nomad_campground
	if not nc_g.is_empty():
		var ncp: Vector3 = nc_g["pos"]
		var d_nc: float = Vector2(x - ncp.x, z - ncp.z).length()
		var nr_nc: float = float(nc_g.get("radius", 46.0))
		if d_nc < nr_nc + 6.0:
			w = maxf(w, (1.0 - MavsRefugeLayout.smooth01(nr_nc * 0.45, nr_nc + 4.0, d_nc)) * 0.86)
	return clampf(w, 0.0, 1.0)


## whether the line from a to b comes nearer than `least` to the middle of a road
static func _near_road(layout: MavsRefugeLayout, a: Vector2, b: Vector2, least: float) -> bool:
	for tr_d: Dictionary in layout.ground_trails:
		var pts: Array = tr_d["pts"]
		for i: int in range(1, pts.size()):
			var near := Geometry2D.get_closest_points_between_segments(pts[i - 1], pts[i], a, b)
			if near[0].distance_to(near[1]) < least:
				return true
	return false


static func root_shade_mask(layout: MavsRefugeLayout, x: float, z: float) -> float:
	var s: float = 0.22
	for m: Vector4 in layout.terrain_mounds:
		var d: float = Vector2(x - m.x, z - m.y).length()
		if d < m.z * 1.45:
			s = maxf(s, 1.0 - MavsRefugeLayout.smooth01(m.z * 0.35, m.z * 1.45, d))
	return clampf(s, 0.0, 1.0)


func _build_terrain_and_far_skirt(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D
) -> void:
	var row: int = NEAR_NX + 1
	var nv: int = row * (NEAR_NZ + 1)
	_near_h.resize(nv)
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	pos.resize(nv)
	col.resize(nv)

	for iz: int in range(NEAR_NZ + 1):
		var z: float = -NEAR_HALF + float(iz) * NEAR_STEP
		for ix: int in range(NEAR_NX + 1):
			var x: float = -NEAR_HALF + float(ix) * NEAR_STEP
			var vi: int = iz * row + ix
			var y: float = layout.terrain_h(x, z)
			_near_h[vi] = y
			pos[vi] = Vector3(x, y, z)

			var rv: Vector2 = layout.river_near(x, z)
			var half_w: float = layout.river_half_at(rv.y)
			var ck: float = layout.cataract_k(rv.y)
			var d_bank: float = rv.x - half_w
			var wet: float = clampf(1.0 - maxf(0.0, d_bank) / (18.0 + ck * 18.0), 0.0, 1.0)
			var rmask: float = road_and_yard_mask(layout, x, z) * (1.0 - wet * 0.85)
			var shade: float = root_shade_mask(layout, x, z)
			col[vi] = Color(rmask, wet, shade, 1.0)

	var nrm := PackedVector3Array()
	nrm.resize(nv)
	for iz2: int in range(NEAR_NZ + 1):
		var iz_m: int = maxi(0, iz2 - 1)
		var iz_p: int = mini(NEAR_NZ, iz2 + 1)
		for ix2: int in range(NEAR_NX + 1):
			var ix_m: int = maxi(0, ix2 - 1)
			var ix_p: int = mini(NEAR_NX, ix2 + 1)
			var dhx: float = _near_h[iz2 * row + ix_p] - _near_h[iz2 * row + ix_m]
			var dhz: float = _near_h[iz_p * row + ix2] - _near_h[iz_m * row + ix2]
			var sx: float = float(ix_p - ix_m) * NEAR_STEP
			var sz: float = float(iz_p - iz_m) * NEAR_STEP
			nrm[iz2 * row + ix2] = Vector3(-dhx / sx, 1.0, -dhz / sz).normalized()

	var tmat: Material = mat_lib.get_mat("jungle_terrain")
	var step_c: int = int(NEAR_NX / CHUNKS_PER_SIDE)
	for cz: int in range(CHUNKS_PER_SIDE):
		var z0_i: int = cz * step_c
		var z1_i: int = NEAR_NZ if cz == CHUNKS_PER_SIDE - 1 else (cz + 1) * step_c
		for cx: int in range(CHUNKS_PER_SIDE):
			var x0_i: int = cx * step_c
			var x1_i: int = NEAR_NX if cx == CHUNKS_PER_SIDE - 1 else (cx + 1) * step_c
			var scols: int = x1_i - x0_i + 1
			var srows: int = z1_i - z0_i + 1
			var snv: int = scols * srows

			var c_pos := PackedVector3Array()
			var c_nrm := PackedVector3Array()
			var c_col := PackedColorArray()
			var c_uv := PackedVector2Array()
			c_pos.resize(snv)
			c_nrm.resize(snv)
			c_col.resize(snv)
			c_uv.resize(snv)

			for lj: int in range(srows):
				for li: int in range(scols):
					var svi: int = (z0_i + lj) * row + (x0_i + li)
					var dvi: int = lj * scols + li
					c_pos[dvi] = pos[svi]
					c_nrm[dvi] = nrm[svi]
					c_col[dvi] = col[svi]
					c_uv[dvi] = Vector2(pos[svi].x * 0.05, pos[svi].z * 0.05)

			var c_idx := PackedInt32Array()
			c_idx.resize((scols - 1) * (srows - 1) * 6)
			var k: int = 0
			for lj2: int in range(srows - 1):
				for li2: int in range(scols - 1):
					var a: int = lj2 * scols + li2
					var d: int = a + 1
					var b: int = a + scols
					var c: int = b + 1
					c_idx[k] = a; c_idx[k + 1] = d; c_idx[k + 2] = b
					c_idx[k + 3] = b; c_idx[k + 4] = d; c_idx[k + 5] = c
					k += 6

			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = c_pos
			arr[Mesh.ARRAY_NORMAL] = c_nrm
			arr[Mesh.ARRAY_COLOR] = c_col
			arr[Mesh.ARRAY_TEX_UV] = c_uv
			arr[Mesh.ARRAY_INDEX] = c_idx
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

			var mi := MeshInstance3D.new()
			mi.name = "JungleFloor_%d_%d" % [cx, cz]
			mi.mesh = am
			mi.material_override = tmat
			terrain_root.add_child(mi)

			var sb := StaticBody3D.new()
			sb.name = "GroundCol"
			sb.set_meta("krator_ground", true)
			var cs := CollisionShape3D.new()
			var tri_sh := am.create_trimesh_shape()
			tri_sh.backface_collision = true
			cs.shape = tri_sh
			sb.add_child(cs)
			mi.add_child(sb)
			stats["terrain_chunks"] = int(stats["terrain_chunks"]) + 1

	# Far Hyperjungle Basin Skirt (`±3,400 m` mist horizon)
	var fn: int = 72
	var fhalf: float = MavsRefugeLayout.FAR_HALF
	var fstep: float = (fhalf * 2.0) / float(fn)
	var frow: int = fn + 1
	var fpos := PackedVector3Array()
	var fnrm := PackedVector3Array()
	var fcol := PackedColorArray()
	fpos.resize(frow * frow)
	fnrm.resize(frow * frow)
	fcol.resize(frow * frow)
	for fz_i: int in range(frow):
		var fz: float = -fhalf + float(fz_i) * fstep
		for fx_i: int in range(frow):
			var fx: float = -fhalf + float(fx_i) * fstep
			var fvi: int = fz_i * frow + fx_i
			var fy: float = layout.raw_terrain_h(fx, fz, false)
			if absf(fx) < NEAR_HALF - 40.0 and absf(fz) < NEAR_HALF - 40.0:
				fy -= 18.0
			fpos[fvi] = Vector3(fx, fy, fz)
			var dhx_f: float = layout.raw_terrain_h(fx + 80.0, fz, false) - layout.raw_terrain_h(fx - 80.0, fz, false)
			var dhz_f: float = layout.raw_terrain_h(fx, fz + 80.0, false) - layout.raw_terrain_h(fx, fz - 80.0, false)
			fnrm[fvi] = Vector3(-dhx_f / 160.0, 1.0, -dhz_f / 160.0).normalized()
			fcol[fvi] = Color(0.0, 0.0, 0.72, 1.0)

	var fidx := PackedInt32Array()
	for fz2: int in range(fn):
		var cz_m: float = -fhalf + (float(fz2) + 0.5) * fstep
		for fx2: int in range(fn):
			var cx_m: float = -fhalf + (float(fx2) + 0.5) * fstep
			if absf(cx_m) < NEAR_HALF - 90.0 and absf(cz_m) < NEAR_HALF - 90.0:
				continue
			var fa: int = fz2 * frow + fx2
			var fd: int = fa + 1
			var fb: int = fa + frow
			var fc: int = fb + 1
			fidx.append_array([fa, fd, fb, fb, fd, fc])

	var far_arr := []
	far_arr.resize(Mesh.ARRAY_MAX)
	far_arr[Mesh.ARRAY_VERTEX] = fpos
	far_arr[Mesh.ARRAY_NORMAL] = fnrm
	far_arr[Mesh.ARRAY_COLOR] = fcol
	far_arr[Mesh.ARRAY_INDEX] = fidx
	var far_am := ArrayMesh.new()
	far_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, far_arr)
	var far_mi := MeshInstance3D.new()
	far_mi.name = "FarHyperjungleSkirt"
	far_mi.mesh = far_am
	far_mi.material_override = tmat
	far_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terrain_root.add_child(far_mi)


# ---------------------------------------------------------------------------
# 2. `Béesh Baatar` River Reaches, Stepped Cataracts, Rock Ledges, Drift Logs & Crossings
# ---------------------------------------------------------------------------
func _make_flowing_river_shader_mat(mat_lib: MavsRefugeMaterials) -> ShaderMaterial:
	var r_sh := Shader.new()
	r_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rain_intensity = 0.0;

varying vec3 v_wp;
varying vec2 v_flow_uv;

float river_drop_ring(vec2 p, float t, float seed) {
	vec2 cell = floor(p);
	vec2 f = fract(p) - 0.5;
	float h1 = fract(sin(dot(cell + seed, vec2(127.1, 311.7))) * 43758.5453);
	float h2 = fract(sin(dot(cell + seed, vec2(269.5, 183.3))) * 43758.5453);
	float t_cyc = t * (0.62 + 0.48 * h1) + h2 * 13.71;
	float cyc_id = floor(t_cyc);
	// Sparse stochastic duty cycle (~24% of cells active per cycle) so rings never form a regular grid!
	float h_act = fract(sin(dot(cell + vec2(cyc_id * 3.17, seed), vec2(419.2, 371.9))) * 43758.5453);
	if (h_act < 0.76) {
		return 0.0;
	}
	float phase = fract(t_cyc) * 2.15;
	if (phase >= 1.0) {
		return 0.0;
	}
	float h3 = fract(sin(dot(cell + vec2(seed, cyc_id), vec2(173.7, 517.3))) * 43758.5453);
	vec2 jitter = (vec2(fract(h1 + cyc_id * 0.37), fract(h2 + cyc_id * 0.61)) - 0.5) * 0.56;
	float max_r = mix(0.20, 0.44, h3);
	float rad = phase * max_r;
	float d = length(f - jitter);
	float env = (1.0 - phase) * (1.0 - phase);
	float ring1 = exp(-abs(d - rad) * 34.0);
	float ring2 = exp(-abs(d - max(0.0, rad - 0.11)) * 42.0) * 0.45 * step(0.12, phase);
	return (ring1 + ring2) * env;
}

float river_rain_field(vec2 wp_xz, float t) {
	// Curl-warped + 3 incommensurate rotated scales -> 100% organic, zero Cartesian X/Z alignment!
	vec2 warp = vec2(
		sin(wp_xz.y * 0.37 + wp_xz.x * 0.19),
		cos(wp_xz.x * 0.41 - wp_xz.y * 0.23)
	) * 0.42;
	vec2 q = wp_xz + warp;
	mat2 r24 = mat2(vec2(0.9157, -0.4019), vec2(0.4019, 0.9157));
	mat2 r61 = mat2(vec2(0.4787, -0.8780), vec2(0.8780, 0.4787));
	mat2 r109 = mat2(vec2(-0.3289, -0.9444), vec2(0.9444, -0.3289));
	return river_drop_ring((r24 * q) * 1.18, t, 0.0)
	     + river_drop_ring((r61 * q) * 1.71 + vec2(7.3, -4.1), t * 1.13, 19.7)
	     + river_drop_ring((r109 * q) * 0.79 + vec2(-11.9, 5.7), t * 0.89, 43.3);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float ripple = sin(TIME * 1.45 + wp.x * 0.18 + wp.z * 0.22) * 0.042
		+ cos(TIME * 1.95 - wp.x * 0.24 + wp.z * 0.14) * 0.028;
	VERTEX.y += ripple;
	v_wp = wp;
	v_flow_uv = UV;
}

void fragment() {
	vec2 uv_a = v_wp.xz / 9.5 + vec2(-TIME * 0.038, TIME * 0.014);
	vec2 uv_b = v_wp.xz / 4.2 + vec2(-TIME * 0.062, -TIME * 0.024);
	vec2 uv_c = vec2(v_flow_uv.x * 2.2, v_flow_uv.y * 0.35 - TIME * 0.085);
	vec3 na = texture(nrm_tex, uv_a).rgb * 2.0 - 1.0;
	vec3 nb = texture(nrm_tex, uv_b).rgb * 2.0 - 1.0;
	vec3 nc = texture(nrm_tex, uv_c).rgb * 2.0 - 1.0;
	float rain_rings = 0.0;
	vec2 rain_grad = vec2(0.0);
	float cam_d = length(CAMERA_POSITION_WORLD - v_wp);
	float rain_dist_k = 1.0 - smoothstep(28.0, 92.0, cam_d);
	if (rain_intensity > 0.02 && rain_dist_k > 0.005) {
		float rf0 = river_rain_field(v_wp.xz, TIME * 1.35);
		rain_rings = rf0 * rain_intensity * rain_dist_k;
		float r_eps = 0.035;
		rain_grad = vec2(
			river_rain_field(v_wp.xz + vec2(r_eps, 0.0), TIME * 1.35) - rf0,
			river_rain_field(v_wp.xz + vec2(0.0, r_eps), TIME * 1.35) - rf0
		) * (7.2 * rain_intensity * rain_dist_k);
	}
	vec3 n_rip = normalize(vec3((na.xy + nb.xy * 0.68 + nc.xy * 0.45) * (0.42 + 0.14 * rain_intensity) - rain_grad, 1.0));

	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	float bed_z = -upos.z / max(abs(upos.w), 1e-5);
	float surf_z = -VERTEX.z;
	float water_d = max(0.0, bed_z - surf_z);

	vec2 refr_uv = clamp(SCREEN_UV + n_rip.xy * clamp(water_d * 0.012, 0.001, 0.018), vec2(0.002), vec2(0.998));
	vec3 bed_col = texture(screen_tex, refr_uv).rgb;

	// Beer-Lambert jungle sediment & chlorophyll absorption: amber-olive shallows -> deep emerald-jade channel!
	vec3 shallow_tint = vec3(0.11, 0.19, 0.12);
	vec3 deep_col = vec3(0.016, 0.064, 0.052);
	float absorb = 1.0 - exp(-water_d * 0.58);
	vec3 body_col = mix(bed_col * vec3(0.72, 0.88, 0.74) + shallow_tint * 0.18, deep_col, clamp(absorb, 0.0, 0.96));

	// Automatic shoreline & mid-stream boulder contact foam + subtle current streaks!
	float foam_noise = 0.5 + 0.5 * sin(v_wp.x * 1.1 + v_wp.z * 1.3 - TIME * 1.8) * cos(v_wp.x * 0.7 - v_wp.z * 0.9 + TIME * 1.2);
	float current_streak = smoothstep(0.68, 0.96, 0.5 + 0.5 * sin(v_flow_uv.x * 18.0 + sin(v_flow_uv.y * 0.8 - TIME * 1.4) * 1.6)) * 0.16;
	float shore_foam = (1.0 - smoothstep(0.06, 0.75, water_d)) * smoothstep(0.30, 0.80, foam_noise) * 0.72 + current_streak * (1.0 - smoothstep(0.3, 2.2, water_d));

	float fres = pow(clamp(1.0 - dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	vec3 sky_tint = vec3(0.16, 0.24, 0.22) * fres;

	ALBEDO = mix(body_col + sky_tint * 0.48, vec3(0.76, 0.83, 0.80), clamp(shore_foam + rain_rings * 0.24, 0.0, 1.0));
	ROUGHNESS = mix(0.055, 0.65, clamp(shore_foam, 0.0, 1.0));
	SPECULAR = 0.68;
	METALLIC = 0.08 * (1.0 - clamp(shore_foam, 0.0, 1.0));
	NORMAL_MAP = n_rip * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.68;
}
"""
	var r_mat := ShaderMaterial.new()
	r_mat.shader = r_sh
	var mr_dir_w: String = str(mat_lib.mats.get("_mr_dir", ""))
	var mr_fams_w: Dictionary = mat_lib.mats.get("_mr_fams", {}) as Dictionary
	var rock_f: Dictionary = (mr_fams_w.get("rock", {}) as Dictionary).get("files", {}) as Dictionary
	r_mat.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir_w + "/" + str(rock_f.get("normalMap", "rock.normal.webp")), mat_lib.tex_cache))
	return r_mat


func _build_river_cataracts_and_crossings(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	water_root: Node3D,
	terrain_root: Node3D
) -> void:
	# Deep jade-emerald Beer-Lambert refractive/reflective Amazonian hyperjungle river (`Béesh Baatar`) with shoreline contact foam!
	var r_mat: ShaderMaterial = _make_flowing_river_shader_mat(mat_lib)
	river_mat = r_mat

	var river_st := SurfaceTool.new()
	river_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_steps: int = 260
	var s0_total: float = 150.0
	var s1_total: float = layout.river_len - 150.0
	for i: int in range(n_steps):
		var sa: float = lerpf(s0_total, s1_total, float(i) / float(n_steps))
		var sb_s: float = lerpf(s0_total, s1_total, float(i + 1) / float(n_steps))
		var in_chute: bool = false
		for cat: Dictionary in layout.cataracts:
			var cs: float = float(cat["s"])
			var crun: float = float(cat["run"])
			if sb_s > cs - crun * 0.26 and sa < cs + crun * 0.34:
				in_chute = true
				break
		if in_chute:
			continue

		var ra: Dictionary = layout.river_at(sa)
		var rb_d: Dictionary = layout.river_at(sb_s)
		var na := Vector2(-float(ra["tz"]), float(ra["tx"]))
		var nb := Vector2(-float(rb_d["tz"]), float(rb_d["tx"]))
		var hwa: float = layout.river_half_at(sa) + 2.6
		var hwb: float = layout.river_half_at(sb_s) + 2.6
		var wya: float = layout.river_level(sa)
		var wyb: float = layout.river_level(sb_s)

		var p00 := Vector3(float(ra["x"]) - na.x * hwa, wya, float(ra["z"]) - na.y * hwa)
		var p01 := Vector3(float(ra["x"]) + na.x * hwa, wya, float(ra["z"]) + na.y * hwa)
		var p10 := Vector3(float(rb_d["x"]) - nb.x * hwb, wyb, float(rb_d["z"]) - nb.y * hwb)
		var p11 := Vector3(float(rb_d["x"]) + nb.x * hwb, wyb, float(rb_d["z"]) + nb.y * hwb)
		_emit_quad_outward(
			river_st,
			p00, Vector3.UP, Vector2(p00.x * 0.04, p00.z * 0.04),
			p10, Vector3.UP, Vector2(p10.x * 0.04, p10.z * 0.04),
			p11, Vector3.UP, Vector2(p11.x * 0.04, p11.z * 0.04),
			p01, Vector3.UP, Vector2(p01.x * 0.04, p01.z * 0.04)
		)

	var r_mi := MeshInstance3D.new()
	r_mi.name = "BeeshBaatarRiver"
	r_mi.mesh = river_st.commit()
	r_mi.material_override = r_mat
	r_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(r_mi)
	stats["water_meshes"] = int(stats["water_meshes"]) + 1

	# Stepped Cataract Rock Ledges (`FR8` slabs across rapids, `62-jungle.js:450`), Gorge Boulders & Jammed Drift Logs!
	var boulder_xf: Array[Transform3D] = []
	var ledge_st := SurfaceTool.new()
	ledge_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var drift_st := SurfaceTool.new()
	drift_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for ci: int in range(layout.cataracts.size()):
		var cat: Dictionary = layout.cataracts[ci]
		var cs: float = float(cat["s"])
		var crun: float = float(cat["run"])
		var s_lip: float = cs - crun * 0.28
		var s_foot: float = cs + crun * 0.36
		var r_lip: Dictionary = layout.river_at(s_lip)
		var y_lip: float = layout.river_level(s_lip)
		var y_foot: float = layout.river_level(s_foot)
		var drop_h: float = maxf(2.5, y_lip - y_foot)
		var fdir := Vector3(float(r_lip["tx"]), 0.0, float(r_lip["tz"])).normalized()
		var lat := Vector3(-fdir.z, 0.0, fdir.x)
		var hw_cat: float = layout.river_half_at(cs)
		var lip_c := Vector3(float(r_lip["x"]), y_lip + 0.06, float(r_lip["z"]))

		for sub_i: int in range(3):
			var lat_off: float = (float(sub_i) - 1.0) * (hw_cat * 0.62)
			var sub_w: float = hw_cat * 0.58
			_spawn_waterfall_curtain(
				water_root,
				"%s_Ribbon_%d" % [str(cat["name"]).to_snake_case(), sub_i],
				lip_c + lat * lat_off,
				fdir,
				drop_h,
				s_foot - s_lip,
				sub_w,
				true
			)
			stats["waterfalls"] = int(stats["waterfalls"]) + 1

		# Rising whitewater spray mist plume drifting above the stepped cataract (`GPUParticles3D`)!
		var mist_p := GPUParticles3D.new()
		mist_p.name = "%s_SprayMist" % str(cat["name"]).to_snake_case()
		mist_p.position = lip_c + fdir * ((s_foot - s_lip) * 0.55) + Vector3(0.0, -drop_h * 0.45 + 1.8, 0.0)
		mist_p.amount = 64
		mist_p.lifetime = 4.2
		mist_p.preprocess = 3.5
		mist_p.visibility_aabb = AABB(Vector3(-48.0, -12.0, -48.0), Vector3(96.0, 36.0, 96.0))
		mist_p.visibility_range_end = 560.0
		var m_pm := ParticleProcessMaterial.new()
		m_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		m_pm.emission_box_extents = Vector3(hw_cat * 0.72, 1.4, (s_foot - s_lip) * 0.36)
		m_pm.direction = Vector3(fdir.x * 0.35, 1.0, fdir.z * 0.35)
		m_pm.spread = 32.0
		m_pm.initial_velocity_min = 1.4
		m_pm.initial_velocity_max = 3.2
		m_pm.gravity = Vector3(0.0, 0.25, 0.0)
		m_pm.scale_min = 6.5
		m_pm.scale_max = 13.5
		mist_p.process_material = m_pm
		var mist_q := QuadMesh.new()
		mist_q.size = Vector2(1.0, 1.0)
		var mist_sh := Shader.new()
		mist_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0)
	);
}
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float soft = pow(clamp(1.0 - r, 0.0, 1.0), 2.2);
	ALBEDO = vec3(0.84, 0.90, 0.88);
	ALPHA = soft * 0.13;
}
"""
		var mist_sm := ShaderMaterial.new()
		mist_sm.shader = mist_sh
		mist_q.material = mist_sm
		mist_p.draw_pass_1 = mist_q
		water_root.add_child(mist_p)

		# Broken basalt/laterite rock ledges stepping across the cataract chute (`62-jungle.js:450`)
		var ledge_fracs: Array[float] = [-0.34, -0.10, 0.18, 0.44]
		for li_f: int in range(ledge_fracs.size()):
			var sl: float = cs + ledge_fracs[li_f] * crun
			var rl_c: Dictionary = layout.river_at(sl)
			var wl_c: float = layout.river_level(sl)
			var fd_c := Vector3(float(rl_c["tx"]), 0.0, float(rl_c["tz"])).normalized()
			var lt_c := Vector3(-fd_c.z, 0.0, fd_c.x)
			for si_l: int in range(5):
				var u_v: float = -0.92 + float(si_l) * 0.46
				var h_j: float = MavsRefugeLayout.hash2_i(ci * 53 + li_f * 11 + si_l, 313)
				if h_j < 0.18:
					continue
				var lx_p: float = float(rl_c["x"]) + lt_c.x * (hw_cat * u_v)
				var lz_p: float = float(rl_c["z"]) + lt_c.z * (hw_cat * u_v)
				var g_y: float = layout.terrain_h(lx_p, lz_p)
				var top_y: float = wl_c + lerpf(0.35, 1.55, h_j) + (1.4 if absf(u_v) > 0.75 else 0.0)
				var h_slab: float = maxf(2.0, top_y - g_y + 1.6)
				_add_oriented_box_mesh(ledge_st, Vector3(lx_p, top_y - h_slab * 0.5, lz_p), lt_c, fd_c, lerpf(6.5, 13.0, h_j), h_slab, lerpf(4.5, 7.5, 1.0 - h_j * 0.5))

		# Dense wet gorge crags, shoulder boulders & mid-stream rocks (`62-jungle.js:462-468`)
		for bi: int in range(68):
			var h1: float = MavsRefugeLayout.hash2_i(ci * 131 + bi, 411)
			var h2: float = MavsRefugeLayout.hash2_i(ci * 131 + bi, 823)
			var h3: float = MavsRefugeLayout.hash2_i(ci * 131 + bi, 977)
			var sb_a: float = cs + lerpf(-0.85, 0.95, h1) * crun
			var rb_a: Dictionary = layout.river_at(sb_a)
			var fd_b := Vector3(float(rb_a["tx"]), 0.0, float(rb_a["tz"])).normalized()
			var lt_b := Vector3(-fd_b.z, 0.0, fd_b.x)
			var hw_b: float = layout.river_half_at(sb_a)
			var side_m: float
			if bi < 22:
				side_m = lerpf(-0.92, 0.92, h2) * hw_b
			else:
				side_m = (-1.0 if bi % 2 == 0 else 1.0) * (hw_b + lerpf(-1.5, 14.0, h2))
			var bx: float = float(rb_a["x"]) + lt_b.x * side_m
			var bz: float = float(rb_a["z"]) + lt_b.z * side_m
			var by: float = minf(layout.terrain_h(bx, bz), layout.river_level(sb_a) + 0.6) - 0.45
			var rad_b: float = lerpf(2.4, 7.8, h3) if bi >= 22 else lerpf(1.8, 4.8, h3)
			var sc := Vector3(rad_b, rad_b * lerpf(0.55, 0.95, h2), rad_b * lerpf(0.75, 1.25, h1))
			var basis := Basis.from_euler(Vector3((h1 - 0.5) * 0.35, h2 * TAU, (h3 - 0.5) * 0.35)).scaled(sc)
			boulder_xf.append(Transform3D(basis, Vector3(bx, by + sc.y * 0.32, bz)))

		# Drift logs jammed at the head of each cataract (`62-jungle.js:470`)
		for di: int in range(6):
			var hd1: float = MavsRefugeLayout.hash2_i(ci * 41 + di, 557)
			var hd2: float = MavsRefugeLayout.hash2_i(ci * 41 + di, 661)
			var sd_l: float = cs + lerpf(-0.55, -0.06, hd1) * crun
			var rd_l: Dictionary = layout.river_at(sd_l)
			var wl_l: float = layout.river_level(sd_l)
			var hw_l: float = layout.river_half_at(sd_l)
			var lt_l := Vector2(-float(rd_l["tz"]), float(rd_l["tx"]))
			var lx3: float = float(rd_l["x"]) + lt_l.x * lerpf(-0.82, 0.82, hd2) * hw_l
			var lz3: float = float(rd_l["z"]) + lt_l.y * lerpf(-0.82, 0.82, hd2) * hw_l
			var yaw_l: float = atan2(float(rd_l["tx"]), float(rd_l["tz"])) + lerpf(-0.9, 0.9, hd1)
			var len_l: float = lerpf(13.0, 25.0, hd2)
			var dir_l := Vector3(sin(yaw_l), 0.06, cos(yaw_l)).normalized()
			_emit_tapered_tube(drift_st, [
				Vector4(lx3 - dir_l.x * len_l * 0.5, wl_l + 0.45, lz3 - dir_l.z * len_l * 0.5, lerpf(0.65, 1.25, hd1)),
				Vector4(lx3, wl_l + 0.85, lz3, lerpf(0.55, 1.05, hd1)),
				Vector4(lx3 + dir_l.x * len_l * 0.5, wl_l + 1.35, lz3 + dir_l.z * len_l * 0.5, lerpf(0.35, 0.68, hd1)),
			], 6)

	# Quiet-reach bank boulders along `Béesh Baatar` (`±1,450 m`)
	var lb_c: Vector3 = layout.log_bridge["center"] as Vector3
	for ri_b: int in range(180):
		var s_q: float = lerpf(1600.0, layout.river_len - 1600.0, float(ri_b) / 180.0)
		var rq: Dictionary = layout.river_at(s_q)
		var rx_q: float = float(rq["x"])
		var rz_q: float = float(rq["z"])
		if absf(rx_q) > 1480.0 or absf(rz_q) > 1480.0:
			continue
		if Vector2(rx_q - lb_c.x, rz_q - lb_c.z).length() < 26.0:
			continue
		var hq1: float = MavsRefugeLayout.hash2_i(ri_b, 719)
		var hq2: float = MavsRefugeLayout.hash2_i(ri_b, 829)
		if hq1 > 0.58:
			continue
		var sd_q: float = -1.0 if ri_b % 2 == 0 else 1.0
		var lt_q := Vector2(-float(rq["tz"]), float(rq["tx"]))
		var off_q: float = layout.river_half_at(s_q) + lerpf(-2.5, 4.5, hq2)
		var bx_q: float = rx_q + lt_q.x * sd_q * off_q
		var bz_q: float = rz_q + lt_q.y * sd_q * off_q
		var by_q: float = minf(layout.terrain_h(bx_q, bz_q), layout.river_level(s_q) + 0.4) - 0.35
		var rk_q: float = lerpf(1.4, 4.2, hq2)
		if layout.at_quay(bx_q, bz_q, rk_q):
			continue
		boulder_xf.append(Transform3D(Basis.from_euler(Vector3(0.0, hq1 * TAU, 0.0)).scaled(Vector3(rk_q, rk_q * 0.68, rk_q * 0.92)), Vector3(bx_q, by_q + rk_q * 0.25, bz_q)))

	var ledge_m: ArrayMesh = KratorKmat.smooth_and_bevel_rock_mesh(ledge_st.commit(), 0.50)
	if ledge_m.get_surface_count() > 0:
		var l_mi := MeshInstance3D.new()
		l_mi.name = "CataractRockLedges"
		l_mi.mesh = ledge_m
		l_mi.material_override = mat_lib.get_mat("rock_wet")
		terrain_root.add_child(l_mi)

	var drift_m: ArrayMesh = drift_st.commit()
	if drift_m.get_surface_count() > 0:
		var d_mi := MeshInstance3D.new()
		d_mi.name = "CataractDriftLogs"
		d_mi.mesh = drift_m
		d_mi.material_override = mat_lib.get_mat("bark_deadwood")
		terrain_root.add_child(d_mi)

	_spawn_boulder_multimesh(terrain_root, mat_lib.get_mat("rock_wet"), boulder_xf)
	_build_fallen_log_bridge(layout, mat_lib, terrain_root)
	_build_rope_ferry_and_canoes(layout, mat_lib, terrain_root)


func _spawn_waterfall_curtain(
	water_root: Node3D,
	w_name: String,
	lip: Vector3,
	fdir: Vector3,
	drop_h: float,
	out_d: float,
	w0: float,
	with_mist: bool
) -> void:
	var side_v: Vector3 = Vector3.UP.cross(fdir).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: int = 16
	var cols: int = 10
	for r_i: int in range(rows):
		var v0: float = float(r_i) / float(rows)
		var v1: float = float(r_i + 1) / float(rows)
		var w_a: float = w0 * lerpf(1.0, 1.18, v0)
		var w_b: float = w0 * lerpf(1.0, 1.18, v1)
		var c_a: Vector3 = lip + fdir * (out_d * pow(v0, 0.86)) - Vector3(0.0, drop_h * v0 * v0, 0.0)
		var c_b: Vector3 = lip + fdir * (out_d * pow(v1, 0.86)) - Vector3(0.0, drop_h * v1 * v1, 0.0)
		var nm: Vector3 = (fdir + Vector3(0.0, 0.42, 0.0)).normalized()
		for c_i: int in range(cols):
			var u0: float = float(c_i) / float(cols)
			var u1: float = float(c_i + 1) / float(cols)
			var bow_a: float = sin(u0 * PI) * 0.85
			var bow_b: float = sin(u1 * PI) * 0.85
			var p00: Vector3 = c_a + side_v * ((u0 - 0.5) * w_a) + fdir * bow_a
			var p01: Vector3 = c_a + side_v * ((u1 - 0.5) * w_a) + fdir * bow_b
			var p10: Vector3 = c_b + side_v * ((u0 - 0.5) * w_b) + fdir * bow_a
			var p11: Vector3 = c_b + side_v * ((u1 - 0.5) * w_b) + fdir * bow_b
			_emit_quad_outward(st, p00, nm, Vector2(u0, v0), p10, nm, Vector2(u0, v1), p11, nm, Vector2(u1, v1), p01, nm, Vector2(u1, v0))

	var fmat := ShaderMaterial.new()
	fmat.shader = WATER_FALL_SHADER
	fmat.set_shader_parameter("colour", Vector3(0.42, 0.70, 0.66))
	fmat.set_shader_parameter("opacity", 0.95)
	fmat.set_shader_parameter("lip_k", 0.92)
	fmat.set_shader_parameter("foot_k", 0.92)

	var fmi := MeshInstance3D.new()
	fmi.name = w_name
	fmi.mesh = st.commit()
	fmi.material_override = fmat
	fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(fmi)

	var foot_pos: Vector3 = lip + fdir * out_d - Vector3(0.0, drop_h - 0.10, 0.0)
	var pl_r: float = w0 * 0.95
	var pl_disc := CylinderMesh.new()
	pl_disc.top_radius = pl_r
	pl_disc.bottom_radius = pl_r
	pl_disc.height = 0.05
	pl_disc.radial_segments = 20
	var pl_mat := ShaderMaterial.new()
	pl_mat.shader = WATER_PLUNGE_SHADER
	pl_mat.set_shader_parameter("plunge_local", true)
	pl_mat.set_shader_parameter("plunge_fade", Vector3(0.0, 0.0, pl_r))
	var pl_mi := MeshInstance3D.new()
	pl_mi.name = w_name + "_Plunge"
	pl_mi.mesh = pl_disc
	pl_mi.position = foot_pos
	pl_mi.material_override = pl_mat
	pl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(pl_mi)

	if with_mist:
		KratorKitFountains._ensure_particle_assets()
		var mist := GPUParticles3D.new()
		mist.name = w_name + "_Mist"
		mist.position = foot_pos + Vector3(0.0, 1.2, 0.0)
		mist.amount = 36
		mist.lifetime = 3.2
		mist.visibility_range_end = 520.0
		mist.visibility_range_end_margin = 55.0
		mist.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pmat.emission_box_extents = Vector3(w0 * 1.15, 0.9, w0 * 0.7)
		pmat.direction = Vector3(fdir.x * 0.25, 1.0, fdir.z * 0.25).normalized()
		pmat.spread = 48.0
		pmat.initial_velocity_min = 2.0
		pmat.initial_velocity_max = 4.8
		pmat.gravity = Vector3(0.0, -0.5, 0.0)
		pmat.scale_min = 12.0
		pmat.scale_max = 28.0
		pmat.color = Color(0.86, 0.95, 0.92, 0.28)
		mist.process_material = pmat
		mist.draw_pass_1 = KratorKitFountains._particle_quad
		water_root.add_child(mist)


func _spawn_boulder_multimesh(parent: Node3D, mat: Material, xfs: Array[Transform3D], node_name: String = "CataractGorgeBoulders") -> void:
	if xfs.is_empty():
		return
	# Faceted geological river-boulder polyhedron with smooth curvature + UV2-beveled cleavage arrises!
	var bst := SurfaceTool.new()
	bst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings_n: int = 7
	var segs_n: int = 11
	var grid_rows: Array = []
	for ri: int in range(rings_n + 1):
		var v: float = float(ri) / float(rings_n)
		var phi: float = v * PI
		var sin_p: float = sin(phi)
		var cos_p: float = cos(phi)
		var row := PackedVector3Array()
		for si: int in range(segs_n):
			var u: float = float(si) / float(segs_n)
			var th: float = u * TAU
			var dir := Vector3(sin_p * cos(th), cos_p * 0.82, sin_p * sin(th))
			# Deterministic multi-plane cleavage faceting so river rocks have natural block faces + beveled edges
			var c1: float = absf(dir.x * 0.72 + dir.y * 0.58 - dir.z * 0.38)
			var c2: float = absf(-dir.x * 0.44 + dir.y * 0.65 + dir.z * 0.62)
			var r_mod: float = 1.04 - 0.14 * maxf(0.0, c1 - 0.52) - 0.12 * maxf(0.0, c2 - 0.55)
			if ri == 0:
				row.append(Vector3(0.0, 0.82, 0.0))
			elif ri == rings_n:
				row.append(Vector3(0.0, -0.82, 0.0))
			else:
				row.append(dir * r_mod)
		grid_rows.append(row)
	for ri2: int in range(rings_n):
		var r0: PackedVector3Array = grid_rows[ri2]
		var r1: PackedVector3Array = grid_rows[ri2 + 1]
		for si2: int in range(segs_n):
			var s_nxt: int = (si2 + 1) % segs_n
			var p00: Vector3 = r0[si2]
			var p10: Vector3 = r0[s_nxt]
			var p11: Vector3 = r1[s_nxt]
			var p01: Vector3 = r1[si2]
			var mid: Vector3 = (p00 + p10 + p11 + p01) * 0.25
			var nrm: Vector3 = mid.normalized() if mid.length_squared() > 1e-6 else Vector3.UP
			if ri2 == 0:
				_emit_tri_outward(bst, p00, nrm, Vector2(0.5, 0.0), p11, nrm, Vector2(1.0, 1.0), p01, nrm, Vector2(0.0, 1.0), nrm)
			elif ri2 == rings_n - 1:
				_emit_tri_outward(bst, p00, nrm, Vector2(0.0, 0.0), p10, nrm, Vector2(1.0, 0.0), p01, nrm, Vector2(0.5, 1.0), nrm)
			else:
				_emit_quad_outward(bst, p00, nrm, Vector2(0.0, 0.0), p10, nrm, Vector2(1.0, 0.0), p11, nrm, Vector2(1.0, 1.0), p01, nrm, Vector2(0.0, 1.0))
	var boulder_mesh: ArrayMesh = KratorKmat.smooth_and_bevel_rock_mesh(bst.commit(), 0.56)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = boulder_mesh
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)


func _build_fallen_log_bridge(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D
) -> void:
	var lb: Dictionary = layout.log_bridge
	var n2: Vector2 = lb["north"] as Vector2
	var s2: Vector2 = lb["south"] as Vector2
	var deck_y: float = float((lb["center"] as Vector3).y)
	var yn: float = layout.terrain_h(n2.x, n2.y)
	var ys: float = layout.terrain_h(s2.x, s2.y)
	var p_north := Vector3(n2.x, deck_y, n2.y)
	var p_south := Vector3(s2.x, deck_y, s2.y)
	var span_v: Vector3 = p_south - p_north
	var span_len: float = span_v.length()
	var dir_v: Vector3 = span_v / maxf(0.1, span_len)
	var side_v: Vector3 = Vector3.UP.cross(dir_v).normalized()
	var rad: float = float(lb["radius"])
	var deck_w: float = float(lb["deck_w"])

	var grp := Node3D.new()
	grp.name = "FallenHypertreeLogBridge"
	terrain_root.add_child(grp)

	var log_cyl := CylinderMesh.new()
	log_cyl.top_radius = rad * 0.88
	log_cyl.bottom_radius = rad * 1.18
	log_cyl.height = span_len + 8.0
	log_cyl.radial_segments = 16
	var log_mi := MeshInstance3D.new()
	log_mi.name = "FallenTrunkMesh"
	log_mi.mesh = log_cyl
	var mid_p: Vector3 = (p_north + p_south) * 0.5 - Vector3(0.0, rad * 0.72, 0.0)
	var up_b: Vector3 = dir_v
	var x_b: Vector3 = side_v
	var z_b: Vector3 = x_b.cross(up_b).normalized()
	log_mi.global_transform = Transform3D(Basis(x_b, up_b, z_b), mid_p)
	log_mi.material_override = mat_lib.get_mat("bark_ironbark")
	grp.add_child(log_mi)

	var plank_st := SurfaceTool.new()
	plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new()
	rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var sb := StaticBody3D.new()
	sb.name = "LogBridgeWalkBody"
	sb.set_meta("krator_piece_record", {
		"id": "mr_fallen_log_bridge",
		"name": "Fallen Ironbark River Span",
		"tlaai": "Béesh Baatar Istik-Brich",
		"culture": "beast_riders",
		"landmark": true,
	})
	grp.add_child(sb)

	_add_oriented_box_mesh(plank_st, (p_north + p_south) * 0.5 - Vector3(0.0, 0.16, 0.0), dir_v, side_v, span_len, 0.32, deck_w)
	_add_oriented_box_collider(sb, (p_north + p_south) * 0.5 - Vector3(0.0, 0.16, 0.0), dir_v, side_v, span_len, 0.36, deck_w + 0.4)

	var n_foot := Vector3(n2.x, yn - 0.15, n2.y) - dir_v * 11.0
	var s_foot := Vector3(s2.x, ys - 0.15, s2.y) + dir_v * 11.0
	for ramp_pair: Array in [[n_foot, p_north], [p_south, s_foot]]:
		var ra: Vector3 = ramp_pair[0]
		var rb_p: Vector3 = ramp_pair[1]
		var rv: Vector3 = rb_p - ra
		var rlen: float = rv.length()
		var rdir: Vector3 = rv / maxf(0.1, rlen)
		var rmid: Vector3 = (ra + rb_p) * 0.5 - Vector3(0.0, 0.16, 0.0)
		_add_oriented_box_mesh(plank_st, rmid, rdir, side_v, rlen + 0.6, 0.32, deck_w)
		_add_oriented_box_collider(sb, rmid, rdir, side_v, rlen + 0.6, 0.36, deck_w + 0.4)

	var n_posts: int = maxi(6, int(roundf(span_len / 5.5)))
	for sg: float in [-1.0, 1.0]:
		var lat_off: Vector3 = side_v * (sg * (deck_w * 0.5 - 0.12))
		for pi: int in range(n_posts + 1):
			var u: float = float(pi) / float(n_posts)
			var bp: Vector3 = p_north.lerp(p_south, u) + lat_off
			_add_oriented_box_mesh(plank_st, bp + Vector3(0.0, 0.58, 0.0), Vector3.UP, side_v, 1.25, 0.14, 0.14)
		_add_oriented_box_mesh(rope_st, (p_north + p_south) * 0.5 + lat_off + Vector3(0.0, 1.08, 0.0), dir_v, side_v, span_len, 0.08, 0.08)
		_add_oriented_box_mesh(rope_st, (p_north + p_south) * 0.5 + lat_off + Vector3(0.0, 0.62, 0.0), dir_v, side_v, span_len, 0.06, 0.06)

	var deck_mi := MeshInstance3D.new()
	deck_mi.name = "LogBridgeDeck"
	deck_mi.mesh = plank_st.commit()
	deck_mi.material_override = mat_lib.get_mat("plank")
	grp.add_child(deck_mi)

	var rope_mi := MeshInstance3D.new()
	rope_mi.name = "LogBridgeRails"
	rope_mi.mesh = rope_st.commit()
	rope_mi.material_override = mat_lib.get_mat("rope")
	grp.add_child(rope_mi)


func _build_rope_ferry_and_canoes(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D
) -> void:
	var fc: Dictionary = layout.ferry_crossing
	var wy: float = float(fc["water_y"])
	var nq: Vector2 = fc["north_quay"] as Vector2
	var sq: Vector2 = fc["south_quay"] as Vector2
	var dir2: Vector2 = (sq - nq).normalized()
	var side2 := Vector2(-dir2.y, dir2.x)

	var grp := Node3D.new()
	grp.name = "BeeshBaatarRopeFerry"
	terrain_root.add_child(grp)

	var pier_st := SurfaceTool.new()
	pier_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pier_sb := StaticBody3D.new()
	pier_sb.name = "FerryQuayPiersBody"
	grp.add_child(pier_sb)

	for q_info: Array in [[nq, dir2], [sq, -dir2]]:
		var qp: Vector2 = q_info[0]
		var qd: Vector2 = q_info[1]
		var p_start := Vector3(qp.x - qd.x * 10.0, layout.terrain_h(qp.x - qd.x * 10.0, qp.y - qd.y * 10.0), qp.y - qd.y * 10.0)
		var p_end := Vector3(qp.x + qd.x * 6.5, wy + 0.65, qp.y + qd.y * 6.5)
		var pv: Vector3 = p_end - p_start
		var plen: float = pv.length()
		var pdir: Vector3 = pv / maxf(0.1, plen)
		var pside := Vector3(side2.x, 0.0, side2.y)
		var pmid: Vector3 = (p_start + p_end) * 0.5 - Vector3(0.0, 0.15, 0.0)
		_add_oriented_box_mesh(pier_st, pmid, pdir, pside, plen, 0.30, 4.2)
		_add_oriented_box_collider(pier_sb, pmid, pdir, pside, plen, 0.34, 4.2)
		for sg: float in [-1.0, 1.0]:
			var post_p: Vector3 = p_end + pside * (sg * 1.9)
			_add_oriented_box_mesh(pier_st, Vector3(post_p.x, wy + 1.4, post_p.z), Vector3.UP, pside, 4.8, 0.28, 0.28)

	var pier_mi := MeshInstance3D.new()
	pier_mi.name = "QuayTimberPiers"
	pier_mi.mesh = pier_st.commit()
	pier_mi.material_override = mat_lib.get_mat("plank_dark")
	grp.add_child(pier_mi)

	var hawser_a := Vector3(nq.x, wy + 3.6, nq.y)
	var hawser_b := Vector3(sq.x, wy + 3.6, sq.y)
	var hv: Vector3 = hawser_b - hawser_a
	var hlen: float = hv.length()
	var h_st := SurfaceTool.new()
	h_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_oriented_box_mesh(h_st, (hawser_a + hawser_b) * 0.5, hv / maxf(0.1, hlen), Vector3(side2.x, 0.0, side2.y), hlen, 0.10, 0.10)
	var h_mi := MeshInstance3D.new()
	h_mi.name = "FerryHawserCable"
	h_mi.mesh = h_st.commit()
	h_mi.material_override = mat_lib.get_mat("rope")
	grp.add_child(h_mi)

	_ferry_a = Vector3(nq.x + dir2.x * 10.5, wy + 0.42, nq.y + dir2.y * 10.5)
	_ferry_b = Vector3(sq.x - dir2.x * 10.5, wy + 0.42, sq.y - dir2.y * 10.5)
	var raft := AnimatableBody3D.new()
	raft.name = "RopeFerryRaft"
	raft.sync_to_physics = true
	raft.position = _ferry_a
	raft.rotation.y = atan2(dir2.x, dir2.y)
	grp.add_child(raft)
	ferry_raft_node = raft

	var raft_st := SurfaceTool.new()
	raft_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for li: int in range(7):
		var lx: float = (float(li) - 3.0) * 0.78
		_add_oriented_box_mesh(raft_st, Vector3(lx, -0.22, 0.0), Vector3.BACK, Vector3.RIGHT, 7.6, 0.48, 0.56)
	_add_oriented_box_mesh(raft_st, Vector3(0.0, 0.10, 0.0), Vector3.BACK, Vector3.RIGHT, 7.2, 0.18, 5.4)
	_add_oriented_box_mesh(raft_st, Vector3(2.45, 1.65, 0.0), Vector3.UP, Vector3.RIGHT, 3.2, 0.22, 0.22)
	var r_mesh_i := MeshInstance3D.new()
	r_mesh_i.mesh = raft_st.commit()
	r_mesh_i.material_override = mat_lib.get_mat("plank")
	raft.add_child(r_mesh_i)

	var r_cs := CollisionShape3D.new()
	var r_box := BoxShape3D.new()
	r_box.size = Vector3(5.4, 0.44, 7.2)
	r_cs.shape = r_box
	r_cs.position = Vector3(0.0, 0.02, 0.0)
	raft.add_child(r_cs)


static func _add_oriented_box_mesh(
	st: SurfaceTool,
	center: Vector3,
	axis_len: Vector3,
	axis_side: Vector3,
	len_m: float,
	thick_y: float,
	width_s: float
) -> void:
	var f: Vector3 = axis_len.normalized()
	var s: Vector3 = (axis_side - f * axis_side.dot(f)).normalized()
	if s.length_squared() < 1e-4:
		s = f.cross(Vector3.UP).normalized()
	var u: Vector3 = s.cross(f).normalized()
	if u.y < 0.0:
		u = -u
		s = -s
	var hl: float = len_m * 0.5
	var hu: float = thick_y * 0.5
	var hs: float = width_s * 0.5

	var faces: Array = [
		[u,  f * hl, s * hs, center + u * hu, len_m, width_s],
		[-u, f * hl, -s * hs, center - u * hu, len_m, width_s],
		[s,  f * hl, -u * hu, center + s * hs, len_m, thick_y],
		[-s, f * hl, u * hu, center - s * hs, len_m, thick_y],
		[f,  s * hs, u * hu, center + f * hl, width_s, thick_y],
		[-f, -s * hs, u * hu, center - f * hl, width_s, thick_y],
	]
	for fc_v: Variant in faces:
		var fc: Array = fc_v
		var nm: Vector3 = fc[0]
		var va: Vector3 = fc[1]
		var vb: Vector3 = fc[2]
		var cc: Vector3 = fc[3]
		var su: float = float(fc[4]) * 0.4
		var sv: float = float(fc[5]) * 0.4
		_emit_quad_outward(
			st,
			cc - va - vb, nm, Vector2(0.0, 0.0),
			cc + va - vb, nm, Vector2(su, 0.0),
			cc + va + vb, nm, Vector2(su, sv),
			cc - va + vb, nm, Vector2(0.0, sv),
			Vector2(-1.0, -1.0),
			Vector2(1.0, -1.0),
			Vector2(1.0, 1.0),
			Vector2(-1.0, 1.0)
		)


static func _add_oriented_box_collider(
	sb: StaticBody3D,
	center: Vector3,
	axis_len: Vector3,
	axis_side: Vector3,
	len_m: float,
	thick_y: float,
	width_s: float
) -> void:
	var f: Vector3 = axis_len.normalized()
	var s: Vector3 = (axis_side - f * axis_side.dot(f)).normalized()
	if s.length_squared() < 1e-4:
		s = f.cross(Vector3.UP).normalized()
	var u: Vector3 = s.cross(f).normalized()
	if u.y < 0.0:
		u = -u
		s = -s
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width_s, thick_y, len_m)
	cs.shape = box
	cs.global_transform = Transform3D(Basis(s, u, f), center)
	sb.add_child(cs)


static func _emit_tapered_tube(st: SurfaceTool, pts: Array, sides: int = 6) -> void:
	var n_pts: int = pts.size()
	if n_pts < 2:
		return
	var prev_up := Vector3.UP
	var rings_p: Array = []
	var rings_n: Array = []
	var ring_v_uv: Array[float] = []
	var cum_l: float = 0.0
	for pi: int in range(n_pts):
		var p4: Vector4 = pts[pi]
		var cp := Vector3(p4.x, p4.y, p4.z)
		if pi > 0:
			var pp4: Vector4 = pts[pi - 1]
			cum_l += cp.distance_to(Vector3(pp4.x, pp4.y, pp4.z))
		ring_v_uv.append(cum_l * 0.12)
		var tang: Vector3
		if pi == 0:
			var np4: Vector4 = pts[1]
			tang = (Vector3(np4.x, np4.y, np4.z) - cp).normalized()
		elif pi == n_pts - 1:
			var pp4_2: Vector4 = pts[pi - 1]
			tang = (cp - Vector3(pp4_2.x, pp4_2.y, pp4_2.z)).normalized()
		else:
			var np4_2: Vector4 = pts[pi + 1]
			var pp4_3: Vector4 = pts[pi - 1]
			tang = (Vector3(np4_2.x, np4_2.y, np4_2.z) - Vector3(pp4_3.x, pp4_3.y, pp4_3.z)).normalized()
		if tang.length_squared() < 1e-4:
			tang = Vector3.UP
		var side_b: Vector3 = tang.cross(prev_up)
		if side_b.length_squared() < 1e-4:
			side_b = tang.cross(Vector3.RIGHT)
		side_b = side_b.normalized()
		var up_b: Vector3 = side_b.cross(tang).normalized()
		prev_up = up_b
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for si: int in range(sides + 1):
			var th_a: float = float(si) / float(sides) * TAU
			var n_dir: Vector3 = side_b * cos(th_a) + up_b * sin(th_a)
			rp.append(cp + n_dir * p4.w)
			rn.append(n_dir)
		rings_p.append(rp)
		rings_n.append(rn)

	for pi2: int in range(n_pts - 1):
		var r0: Array = rings_p[pi2]
		var r1: Array = rings_p[pi2 + 1]
		var n0: Array = rings_n[pi2]
		var n1: Array = rings_n[pi2 + 1]
		var vv0: float = ring_v_uv[pi2]
		var vv1: float = ring_v_uv[pi2 + 1]
		for si2: int in range(sides):
			var uu0: float = float(si2) / float(sides) * 2.0
			var uu1: float = float(si2 + 1) / float(sides) * 2.0
			_emit_quad_outward(st, r0[si2], n0[si2], Vector2(uu0, vv0), r0[si2 + 1], n0[si2 + 1], Vector2(uu1, vv0), r1[si2 + 1], n1[si2 + 1], Vector2(uu1, vv1), r1[si2], n1[si2], Vector2(uu0, vv1))


static func _grow_bough_pts(origin: Vector3, dir_v: Vector3, len_m: float, r0: float, r1: float, n_seg: int, curve_k: float, wig_k: float, seed_i: int) -> Array[Vector4]:
	var sx: float = -dir_v.z
	var sz: float = dir_v.x
	var sl: float = sqrt(sx * sx + sz * sz)
	if sl > 1e-4:
		sx /= sl
		sz /= sl
	else:
		sx = 1.0
		sz = 0.0
	var w1: float = (MavsRefugeLayout.hash2_i(seed_i, 17) * 2.0 - 1.0) * wig_k
	var w2: float = (MavsRefugeLayout.hash2_i(seed_i, 43) * 2.0 - 1.0) * wig_k
	var out: Array[Vector4] = []
	for k: int in range(n_seg + 1):
		var t: float = float(k) / float(n_seg)
		var w: float = (w1 * sin(t * PI) + w2 * sin(t * TAU)) * len_m
		var px: float = origin.x + dir_v.x * len_m * t + sx * w
		var py: float = origin.y + dir_v.y * len_m * t + curve_k * len_m * t * t
		var pz: float = origin.z + dir_v.z * len_m * t + sz * w
		var pr: float = lerpf(r0, r1, pow(t, 0.8))
		out.append(Vector4(px, py, pz, pr))
	return out


static func _fork_dir(tang: Vector3, side_sign: float, lat_w: float, fwd_w: float, up_w: float) -> Vector3:
	var lat := Vector3(-tang.z, 0.0, tang.x)
	if lat.length_squared() < 1e-4:
		lat = Vector3.RIGHT
	lat = lat.normalized()
	return (tang * fwd_w + lat * (side_sign * lat_w) + Vector3(0.0, up_w, 0.0)).normalized()


# ---------------------------------------------------------------------------
# 3. Procedural 300–480 m Hypertrees (`4` Species), Forked Boughs/Twigs, Saplings & Far Giants
# ---------------------------------------------------------------------------
func _build_hypertrees_and_boughs(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	trees_root: Node3D
) -> void:
	var bark_sts: Array[SurfaceTool] = []
	for sp_i: int in range(4):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		bark_sts.append(st)

	var liana_rope_st := SurfaceTool.new()
	liana_rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The textured jungle vines (krator/vines/kvines.gd, from 3D Tudor's Jungle Vines): drooping lianas with leaves in place
	# of the bare ropes, festoons looping under limbs, and climbers hugging the trunks. A trial, off by default
	# (KRATOR_VINES=tudor); without the licensed submodule the old ropes stay.
	var vines_B: KVines.Batch = KVines.Batch.new(90417) if use_tudor_vines() else null

	var col_sb := StaticBody3D.new()
	col_sb.name = "HypertreeTrunksBody"
	trees_root.add_child(col_sb)

	# Per-species foliage stores: `xfs`, `cols` (AO * tint variation), `cust` (outward crown normal + violet shift)
	var canopy_xfs: Array = [[], [], [], []]
	var canopy_cols: Array = [[], [], [], []]
	var canopy_cust: Array = [[], [], [], []]
	var raceme_xfs: Array[Transform3D] = []
	var raceme_cols: Array[Color] = []
	var pod_xfs: Array[Transform3D] = []
	var pod_cols: Array[Color] = []
	var moss_hang_xfs: Array[Transform3D] = []

	var limbs_by_tree: Dictionary = {}
	for ti: int in range(layout.trees.size()):
		limbs_by_tree[ti] = []
	for br: Dictionary in layout.branches:
		var tid: int = int(br["tree_id"])
		(limbs_by_tree[tid] as Array).append(br)

	# 1. All 35 near hypertree trunks + snaking surface roots + top boughs + forked secondary/tertiary limbs + crowns!
	for ti: int in range(layout.trees.size()):
		var t: Dictionary = layout.trees[ti]
		var sp: int = int(t["sp"])
		var hab: Dictionary = SPECIES_HAB[sp]
		var st: SurfaceTool = bark_sts[sp]
		var tx: float = float(t["x"])
		var tz: float = float(t["z"])
		var y0: float = float(t["y0"])
		var th: float = float(t["H"])
		var is_occ: bool = str(t["role"]) != ""
		var t_seed: int = int(t["seed"])

		var n_seg_r: int = 24 if is_occ else 16
		var n_rings: int = 22 if is_occ else 14
		var n_flutes: int = (6 if sp == 3 else 9) if is_occ else 7

		var rings_pos: Array = []
		var rings_nrm: Array = []
		for j: int in range(n_rings + 1):
			var u: float = float(j) / float(n_rings)
			var u_y: float = pow(u, 1.22)
			var y: float = y0 + th * u_y
			var base_r: float = MavsRefugeLayout.trunk_r(t, y)
			var buttress_k: float = clampf(1.0 - u_y / 0.11, 0.0, 1.0)
			buttress_k = buttress_k * buttress_k
			var flute_amp: float = (0.28 if sp == 3 else 0.48) * buttress_k + 0.025 * (1.0 - u_y)

			var r_pts: Array[Vector3] = []
			var r_nrms: Array[Vector3] = []
			for i: int in range(n_seg_r + 1):
				var a: float = float(i) / float(n_seg_r) * TAU
				var ph: float = float(t_seed % 1000) * 0.017
				var fl: float = maxf(0.0, sin(a * float(n_flutes) + ph + u_y * 1.4))
				var rad: float = base_r * (1.0 + flute_amp * fl * fl)
				r_pts.append(Vector3(tx + cos(a) * rad, y, tz + sin(a) * rad))
				r_nrms.append(Vector3(cos(a), 0.08, sin(a)).normalized())
			rings_pos.append(r_pts)
			rings_nrm.append(r_nrms)

		for j2: int in range(n_rings):
			var rp0: Array = rings_pos[j2]
			var rp1: Array = rings_pos[j2 + 1]
			var rn0: Array = rings_nrm[j2]
			var rn1: Array = rings_nrm[j2 + 1]
			var v0_uv: float = (rp0[0] as Vector3).y * 0.08
			var v1_uv: float = (rp1[0] as Vector3).y * 0.08
			for i2: int in range(n_seg_r):
				var u0_uv: float = float(i2) / float(n_seg_r) * 6.0
				var u1_uv: float = float(i2 + 1) / float(n_seg_r) * 6.0
				_emit_quad_outward(st, rp0[i2], rn0[i2], Vector2(u0_uv, v0_uv), rp0[i2 + 1], rn0[i2 + 1], Vector2(u1_uv, v0_uv), rp1[i2 + 1], rn1[i2 + 1], Vector2(u1_uv, v1_uv), rp1[i2], rn1[i2], Vector2(u0_uv, v1_uv))

		# Snaking surface buttress roots radiating across the forest floor (`60-trees.js:315-345`)
		var n_roots: int = (6 if sp == 3 else 8) if is_occ else 5
		for ri_r: int in range(n_roots):
			var ra: float = float(ri_r) / float(n_roots) * TAU + MavsRefugeLayout.hash2_i(t_seed + ri_r, 11) * 0.45
			# Keep Gate Baobab portals & lift docks clear!
			if str(t["role"]) == "gate":
				var skip_rt: bool = false
				for lf_chk: Dictionary in layout.lifts:
					if int(lf_chk["plat_id"]) == int(t["plat_id"]) and MavsRefugeLayout.ang_dist(ra, float(lf_chk["a"])) < 0.68:
						skip_rt = true
				if skip_rt:
					continue
			var rb0: float = float(t["rb"])
			var r_len: float = rb0 * lerpf(2.2, 3.6, MavsRefugeLayout.hash2_i(t_seed + ri_r, 29))
			var rt_pts: Array[Vector4] = []
			for rk_i: int in range(6):
				var ru: float = float(rk_i) / 5.0
				var wig_r: float = sin(ru * PI * 1.5 + float(ri_r)) * 0.14
				var d_rad: float = rb0 * 0.85 + r_len * ru
				var rx_p: float = tx + cos(ra + wig_r) * d_rad
				var rz_p: float = tz + sin(ra + wig_r) * d_rad
				if layout.river_dist(rx_p, rz_p) < 4.0:
					break
				var gy_r: float = height_at(layout, rx_p, rz_p)
				var ry_p: float = gy_r + lerpf(rb0 * 0.42, -0.45, pow(ru, 0.62))
				var rr_p: float = lerpf(rb0 * 0.28, 0.35, pow(ru, 0.75))
				rt_pts.append(Vector4(rx_p, ry_p, rz_p, rr_p))
			if rt_pts.size() >= 3:
				_emit_tapered_tube(st, rt_pts, 6)
				floor_wood.append(PackedVector4Array(rt_pts))

		# Climbers hugging the trunk's own drawn mesh (KVines.grow_hug on _trunk_surface), from the foot up, stopping short
		# of any platform, bridge or lift; never on the gate baobabs (their portals are cut through the trunk)
		if vines_B != null and str(t["role"]) != "gate" and Vector2(tx, tz).length() < 1180.0:
			var t_surf: Callable = _trunk_surface(t, n_rings, n_seg_r, n_flutes)
			var y_cap: float = y0 + th * 0.62
			var keep_clear := func(p: Vector3) -> bool: return p.y < y_cap and not _foliage_fouls_city(layout, p, 1.5)
			var n_climb: int = 14 if is_occ else 9
			for cl_i: int in range(n_climb):
				var ca: float = float(cl_i) / float(n_climb) * TAU + MavsRefugeLayout.hash2_i(t_seed + cl_i, 613) * 0.9
				var cy: float = y0 + 1.0 + MavsRefugeLayout.hash2_i(t_seed + cl_i, 631) * 3.0
				var c_start := Vector3(tx + cos(ca) * 60.0, cy, tz + sin(ca) * 60.0)
				KVines.grow_hug(vines_B, t_surf, c_start, Vector3.UP, {
					"length": lerpf(45.0, 95.0, MavsRefugeLayout.hash2_i(t_seed + cl_i, 653)), "step": 1.0,
					"r0": 0.34, "r1": 0.06, "offset": 0.16, "wander": 0.22, "climb": 0.55, "sides": 6, "bark": "mossy",
					"leaf_every": 0.5, "leaf_size": 1.1, "leaf_lift": 0.4, "leaf_weights": [0.6, 1.6, 1.0, 0.5],
				}, keep_clear)

		# Volumetric stacked CylinderShape3D colliders on trunks
		var col_bands: int = 8 if is_occ else 3
		var max_col_h: float = th * (0.78 if is_occ else 0.25)
		for cb: int in range(col_bands):
			var cy0: float = y0 + max_col_h * (float(cb) / float(col_bands))
			var cy1: float = y0 + max_col_h * (float(cb + 1) / float(col_bands))
			var cmid: float = (cy0 + cy1) * 0.5
			var cr: float = MavsRefugeLayout.trunk_r(t, cmid) * 0.96
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = maxf(1.0, cr)
			cyl.height = cy1 - cy0
			cs.shape = cyl
			cs.position = Vector3(tx, cmid, tz)
			col_sb.add_child(cs)

		if str(t["role"]) == "gate":
			_build_flush_baobab_gate_portals(layout, mat_lib, trees_root, t)

		# Combine layout's structural limbs with upper-crown `ownBough`s (`60-trees.js:351-364`)!
		var all_limbs: Array = []
		for ex_b: Dictionary in (limbs_by_tree[ti] as Array):
			all_limbs.append({"pts": ex_b["pts"], "kind": str(ex_b["kind"]), "id": int(ex_b["id"]) * 17 + 3})

		var crown_r: float = float(t["crownR"])
		var top_n: int = int(hab["top_n"]) + int(hab["fill_n"])
		var base_ang: float = MavsRefugeLayout.hash2_i(t_seed, 61) * TAU
		for tk_i: int in range(top_n):
			var is_fill: bool = tk_i >= int(hab["top_n"])
			var h_u1: float = MavsRefugeLayout.hash2_i(t_seed + tk_i * 7, 103)
			var h_u2: float = MavsRefugeLayout.hash2_i(t_seed + tk_i * 7, 149)
			var u_h: float = lerpf(0.73, 0.86, h_u1) if is_fill else lerpf(0.86, 0.965, h_u1)
			var ang_b: float = base_ang + float(tk_i) * 2.399963 + (h_u2 - 0.5) * 0.45
			var ys0: float = y0 + th * u_h
			var r_tr: float = MavsRefugeLayout.trunk_r(t, ys0)
			var rb_limb: float = clampf(r_tr * (0.44 if is_fill else 0.62), 0.85, 5.2)
			var el_b: float = (lerpf(0.55, 0.92, h_u2) if sp == 1 else lerpf(0.22, 0.52, h_u2)) if is_fill else (lerpf(0.45, 0.85, h_u2) if sp == 1 else lerpf(0.18, 0.48, h_u2))
			var len_b: float = crown_r * (lerpf(0.52, 0.82, h_u1) if is_fill else lerpf(0.42, 0.72, h_u1))
			var orig_b := Vector3(tx + cos(ang_b) * maxf(0.0, r_tr - 0.8), ys0, tz + sin(ang_b) * maxf(0.0, r_tr - 0.8))
			var dir_b := Vector3(cos(ang_b) * cos(el_b), sin(el_b), sin(ang_b) * cos(el_b))
			var cur_b: float = 0.08 if sp == 1 else -0.11
			var g_pts: Array[Vector4] = _grow_bough_pts(orig_b, dir_b, len_b, rb_limb, 0.45, 7, cur_b, 0.06, t_seed + tk_i * 31)
			var clear_ok: bool = true
			for gi_p: int in range(1, g_pts.size()):
				var gp4: Vector4 = g_pts[gi_p]
				if _foliage_fouls_city(layout, Vector3(gp4.x, gp4.y, gp4.z), gp4.w + 3.0):
					clear_ok = false
					break
			if clear_ok:
				all_limbs.append({"pts": g_pts, "kind": "top", "id": t_seed + tk_i * 59})

		var y_min_fol: float = y0 + th * float(t["crown0"]) - 28.0
		if int(t["plat_id"]) >= 0:
			var mp_t: Dictionary = layout.plats[int(t["plat_id"])]
			y_min_fol = maxf(y_min_fol, float(mp_t["y"]) + 24.0)

		var spots: Array[Dictionary] = []
		var hangs: Array[Vector3] = []

		# Extrude every primary/top limb + forked secondary boughs + tertiary twigs (`60-trees.js:369-408`)!
		for lm_v: Variant in all_limbs:
			var lm: Dictionary = lm_v
			var pts: Array = lm["pts"]
			var n_pts: int = pts.size()
			if n_pts < 2:
				continue
			var r_start: float = (pts[0] as Vector4).w
			_emit_tapered_tube(st, pts, 10 if r_start >= 3.2 else 7)

			var l_kind: String = str(lm["kind"])
			var l_id: int = int(lm["id"])
			var p_first: Vector4 = pts[0]
			var p_last: Vector4 = pts[n_pts - 1]
			var approx_l: float = Vector3(p_first.x, p_first.y, p_first.z).distance_to(Vector3(p_last.x, p_last.y, p_last.z)) * 1.12
			var start_idx: int = (n_pts - 3) if l_kind == "under" else maxi(2, int(floorf(float(n_pts) * 0.28)))
			var side_sg: float = 1.0 if (l_id % 2 == 0) else -1.0

			for pi_s: int in range(start_idx, n_pts - 1):
				var p_at: Vector4 = pts[pi_s]
				var p_nx: Vector4 = pts[pi_s + 1]
				var tang_s: Vector3 = (Vector3(p_nx.x, p_nx.y, p_nx.z) - Vector3(p_at.x, p_at.y, p_at.z)).normalized()
				side_sg = -side_sg
				var h_s1: float = MavsRefugeLayout.hash2_i(l_id + pi_s * 13, 211)
				var h_s2: float = MavsRefugeLayout.hash2_i(l_id + pi_s * 13, 277)
				if h_s1 < 0.22 and l_kind != "top":
					continue
				var t_prog: float = float(pi_s) / float(n_pts - 1)
				var sec_len: float = maxf(13.0, approx_l * lerpf(float(hab["sec_len0"]), float(hab["sec_len1"]), h_s2) * (1.0 - 0.45 * t_prog))
				var d_sec: Vector3 = _fork_dir(tang_s, side_sg, lerpf(0.50, 0.85, h_s1), lerpf(0.68, 1.05, h_s2), float(hab["sec_up"]) + (h_s1 - 0.5) * 0.22)
				var r_sec: float = clampf(minf(p_at.w * 0.58, sec_len * 0.034), 0.38, 2.4)
				var sec_pts: Array[Vector4] = _grow_bough_pts(Vector3(p_at.x, p_at.y, p_at.z), d_sec, sec_len, r_sec, 0.20, 4, float(hab["sec_curve"]), 0.07, l_id + pi_s * 41)
				var sec_ok: bool = true
				for sq_i: int in range(1, sec_pts.size()):
					var sp4: Vector4 = sec_pts[sq_i]
					if _foliage_fouls_city(layout, Vector3(sp4.x, sp4.y, sp4.z), sp4.w + 2.5):
						sec_ok = false
						break
				if not sec_ok:
					continue
				_emit_tapered_tube(st, sec_pts, 5 if r_sec > 1.1 else 4)
				var sprd: float = clampf(sec_len * 0.28, 8.5, 19.0)
				spots.append({"p": Vector3(sec_pts[2].x, sec_pts[2].y, sec_pts[2].z), "s": sprd, "inner": true, "tip": false})
				spots.append({"p": Vector3(sec_pts[3].x, sec_pts[3].y, sec_pts[3].z), "s": sprd, "inner": false, "tip": false})
				spots.append({"p": Vector3(sec_pts[4].x, sec_pts[4].y, sec_pts[4].z), "s": sprd * 0.92, "inner": false, "tip": true})

				if sp == 3 and h_s2 > 0.28:
					hangs.append(Vector3(sec_pts[2].x, sec_pts[2].y - sec_pts[2].w * 0.7, sec_pts[2].z))
				if sp == 1 and h_s1 > 0.35:
					hangs.append(Vector3(sec_pts[3].x, sec_pts[3].y - 0.5, sec_pts[3].z))

				# Tertiary twigs (`2` per secondary bough!)
				for tw_i: int in [2, 3]:
					var pa_t: Vector4 = sec_pts[tw_i]
					var pb_t: Vector4 = sec_pts[tw_i + 1]
					var tang_t: Vector3 = (Vector3(pb_t.x, pb_t.y, pb_t.z) - Vector3(pa_t.x, pa_t.y, pa_t.z)).normalized()
					var tw_sg: float = 1.0 if tw_i == 2 else -1.0
					var tw_len: float = maxf(7.5, sec_len * 0.38)
					var d_tw: Vector3 = _fork_dir(tang_t, tw_sg, 0.72, 0.82, float(hab["sec_up"]) * 0.8)
					var tw_pts: Array[Vector4] = _grow_bough_pts(Vector3(pa_t.x, pa_t.y, pa_t.z), d_tw, tw_len, maxf(0.22, pa_t.w * 0.55), 0.11, 2, float(hab["sec_curve"]), 0.05, l_id + pi_s * 97 + tw_i)
					var tw_end := Vector3(tw_pts[2].x, tw_pts[2].y, tw_pts[2].z)
					if not _foliage_fouls_city(layout, tw_end, 3.0):
						_emit_tapered_tube(st, tw_pts, 3)
						spots.append({"p": tw_end, "s": clampf(tw_len * 0.48, 6.5, 13.5), "inner": false, "tip": true})
						if sp == 1 and MavsRefugeLayout.hash2_i(l_id + pi_s * 31 + tw_i, 331) < 0.52:
							hangs.append(tw_end - Vector3(0.0, 0.4, 0.0))

			if l_kind != "under":
				spots.append({"p": Vector3(p_last.x, p_last.y, p_last.z), "s": 12.0, "inner": false, "tip": true})
				var p_prev: Vector4 = pts[n_pts - 2]
				spots.append({"p": Vector3(p_prev.x, p_prev.y, p_prev.z), "s": 11.0, "inner": false, "tip": false})

			# Long hanging hyperjungle liana ropes & moss curtains dropping from mid-limbs (`62-jungle.js:649-685`)!
			var d_orig: float = Vector2(tx, tz).length()
			if d_orig < 1180.0:
				var n_lian: int = 3 if l_kind == "under" else (2 if p_first.y < 210.0 else 1)
				for li_v: int in range(n_lian):
					var pick_idx: int = clampi(int(roundf(lerpf(3.0, float(n_pts - 2), MavsRefugeLayout.hash2_i(l_id + li_v * 19, 401)))), 1, n_pts - 1)
					var lp4: Vector4 = pts[pick_idx]
					var lx_v: float = lp4.x
					var lz_v: float = lp4.z
					var ly_top: float = lp4.y - lp4.w * 0.7
					var drop_l: float = lerpf(24.0, 88.0, MavsRefugeLayout.hash2_i(l_id + li_v * 19, 443))
					var g_flr: float = height_at(layout, lx_v, lz_v)
					var ly_bot: float = maxf(g_flr + 6.0, ly_top - drop_l)
					if vines_B != null and ly_top - ly_bot > 14.0 and not _liana_blocked(layout, lx_v, lz_v, ly_top, ly_bot):
						# a drooping liana in leaf, its tip clear of the floor (length fixed: the jitter is in drop_l)
						KVines.hang_drop(vines_B, Vector3(lx_v, ly_top, lz_v), ly_top - ly_bot, {
							"length_jitter": 0.0, "step": 1.0, "r0": 0.20, "r1": 0.06, "falloff": 1.0, "sway": 0.03,
							"droop": 0.3, "tip_curl": 0.02, "sides": 6, "bark": "bark",
							# leafy where the light is (under the limb) and at the growing tip, sparser between
							"leaf_every": 0.45, "leaf_size": 1.5, "leaf_size_jitter": 0.3, "leaf_start": 0.0,
							"leaf_end_every": 0.3, "leaf_end_top": 0.25, "leaf_end_tip": 0.2, "leaf_end_count": 3,
							"leaf_end_size": 1.2, "leaf_weights": [0.6, 1.6, 0.5, 1.4],
						})
						# and now and then a festoon looping under the limb to a point further out along it
						if li_v == 0 and pick_idx + 2 < n_pts and MavsRefugeLayout.hash2_i(l_id, 467) < 0.45:
							var fp4: Vector4 = pts[pick_idx + 2]
							var f_b := Vector3(fp4.x, fp4.y - fp4.w * 0.7, fp4.z)
							var f_a := Vector3(lx_v, ly_top, lz_v)
							var f_low := f_a.lerp(f_b, 0.5) + Vector3.DOWN * f_a.distance_to(f_b) * 0.42
							if f_low.y > height_at(layout, f_low.x, f_low.z) + 6.0 and not _foliage_fouls_city(layout, f_low, 2.0) \
									and not _liana_blocked(layout, f_low.x, f_low.z, minf(f_a.y, f_b.y), f_low.y):
								KVines.hang_between(vines_B, f_a, f_b, {
									"step": 1.0, "r0": 0.16, "droop": 0.32, "sides": 6, "bark": "bark",
									"leaf_every": 0.4, "leaf_size": 1.3, "leaf_start": 0.0, "leaf_weights": [0.8, 1.4, 0.7, 1.2],
								})
					elif ly_top - ly_bot > 14.0 and not _liana_blocked(layout, lx_v, lz_v, ly_top, ly_bot):
						var sway_x: float = (MavsRefugeLayout.hash2_i(l_id + li_v, 487) - 0.5) * 3.2
						var sway_z: float = (MavsRefugeLayout.hash2_i(l_id + li_v, 509) - 0.5) * 3.2
						_emit_tapered_tube(liana_rope_st, [
							Vector4(lx_v, ly_top, lz_v, 0.20),
							Vector4(lx_v + sway_x, lerpf(ly_top, ly_bot, 0.55), lz_v + sway_z, 0.14),
							Vector4(lx_v + sway_x * 1.4, ly_bot, lz_v + sway_z * 1.4, 0.08),
						], 4)
					# Hanging moss curtain right beneath the limb
					if MavsRefugeLayout.hash2_i(l_id + li_v * 23, 541) < 0.65:
						var m_pos := Vector3(lp4.x, ly_top - 5.5, lp4.z)
						if not _foliage_fouls_city(layout, m_pos, 9.0):
							var m_len: float = lerpf(9.0, 18.0, MavsRefugeLayout.hash2_i(l_id + li_v * 23, 577))
							moss_hang_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, float(l_id + li_v) * 1.1, 0.0)).scaled(Vector3(4.8, m_len, 4.8)), m_pos))

		# Leader apex tufts
		for ap_k: int in range(3):
			spots.append({"p": Vector3(tx, y0 + th * 0.96 - float(ap_k) * 8.5, tz), "s": 12.0 + float(ap_k) * 3.5, "inner": false, "tip": ap_k == 0})

		# Populate billowing leaf clumps with interior-to-exterior canopy AO & outward crown normals (`60-trees.js:412-429`)!
		var crown_cy: float = y0 + th * lerpf(float(t["crown0"]), 0.96, 0.48)
		var crown_ex: float = maxf(42.0, crown_r * 0.85)
		var crown_ey: float = maxf(32.0, th * (1.0 - float(t["crown0"])) * 0.55)
		var base_clumps: int = int(hab["clumps"])
		var sz0: float = float(hab["sz0"])
		var sz1: float = float(hab["sz1"])
		var flat_k: float = float(hab["flat"])
		var lift_k: float = float(hab["lift"])

		for sp_idx: int in range(spots.size()):
			var s_d: Dictionary = spots[sp_idx]
			var sp_p: Vector3 = s_d["p"]
			var sp_rad: float = float(s_d["s"])
			var is_inner: bool = bool(s_d["inner"])
			var is_tip: bool = bool(s_d["tip"])
			var cnt_c: int = base_clumps + (1 if is_tip else 0) - (1 if is_inner and base_clumps > 2 else 0)
			for ci_f: int in range(cnt_c):
				var seed_c: int = t_seed + sp_idx * 19 + ci_f * 7
				var hc1: float = MavsRefugeLayout.hash2_i(seed_c, 601)
				var hc2: float = MavsRefugeLayout.hash2_i(seed_c, 643)
				var hc3: float = MavsRefugeLayout.hash2_i(seed_c, 683)
				var sz_c: float = lerpf(sz0, sz1, hc1) * (1.12 if is_inner else 1.0)
				var ang_c: float = hc2 * TAU
				var rd_c: float = sp_rad * sqrt(hc3)
				var fx_c: float = sp_p.x + cos(ang_c) * rd_c
				var fz_c: float = sp_p.z + sin(ang_c) * rd_c
				var fy_c: float = sp_p.y + sp_rad * (lift_k + (hc1 - 0.45) * 0.65) * (0.55 if is_inner else 1.0)
				if fy_c < y_min_fol and not (is_tip and fy_c > y_min_fol - 26.0):
					continue
				var fpos_c := Vector3(fx_c, fy_c, fz_c)
				if _foliage_fouls_city(layout, fpos_c, sz_c * 0.52):
					continue

				var dx_n: float = (fx_c - tx) / crown_ex
				var dy_n: float = (fy_c - crown_cy) / crown_ey
				var dz_n: float = (fz_c - tz) / crown_ex
				var q_ao: float = sqrt(dx_n * dx_n + dy_n * dy_n + dz_n * dz_n)
				var ao_v: float = lerpf(0.42, 1.08, MavsRefugeLayout.smooth01(0.28, 0.95, q_ao)) * lerpf(0.76, 1.04, MavsRefugeLayout.smooth01(-0.6, 0.38, dy_n)) * (0.76 if is_inner else 1.0) * lerpf(0.88, 1.14, hc3)
				var c_nrm := Vector3(dx_n * 0.9 + (hc1 - 0.5) * 0.4, dy_n * 0.7 + 0.78, dz_n * 0.9 + (hc2 - 0.5) * 0.4).normalized()

				var basis_c := Basis.from_euler(Vector3((hc1 - 0.5) * 0.52, ang_c * 3.1, (hc3 - 0.5) * 0.52)).scaled(Vector3(sz_c, sz_c * flat_k, sz_c))
				(canopy_xfs[sp] as Array).append(Transform3D(basis_c, fpos_c))
				(canopy_cols[sp] as Array).append(Color(ao_v * lerpf(0.90, 1.10, hc1), ao_v * lerpf(0.92, 1.08, hc2), ao_v * lerpf(0.88, 1.12, hc3), 1.0))
				(canopy_cust[sp] as Array).append(Color(c_nrm.x, c_nrm.y, c_nrm.z, hc2))

		# Emit Ghostwood (`sp=1`) hanging violet flower racemes & Baobab (`sp=3`) hanging orange fruit pods (`60-trees.js:431-437`)!
		for hi: int in range(hangs.size()):
			var hp: Vector3 = hangs[hi]
			if hp.y < y_min_fol - 20.0:
				continue
			var hh1: float = MavsRefugeLayout.hash2_i(t_seed + hi * 11, 727)
			var hh2: float = MavsRefugeLayout.hash2_i(t_seed + hi * 11, 761)
			if sp == 1:
				var lr: float = lerpf(11.0, 19.0, hh1)
				if not _foliage_fouls_city(layout, hp - Vector3(0.0, lr * 0.5, 0.0), 4.0):
					raceme_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hh2 * TAU, 0.0)).scaled(Vector3(lr * 0.46, lr, lr * 0.46)), hp))
					raceme_cols.append(Color(lerpf(0.85, 1.15, hh1), lerpf(0.82, 1.12, hh2), lerpf(0.92, 1.18, hh1), 1.0))
			elif sp == 3:
				var lp_pod: float = lerpf(14.0, 22.0, hh1)
				if not _foliage_fouls_city(layout, hp - Vector3(0.0, lp_pod * 0.5, 0.0), 4.0):
					pod_xfs.append(Transform3D(Basis.from_euler(Vector3((hh1 - 0.5) * 0.14, hh2 * TAU, (hh2 - 0.5) * 0.14)).scaled(Vector3(lp_pod, lp_pod, lp_pod)), hp))
					# `PAL.fruit` (`0xe0862a` / `0xf0a040`) in linear space
					pod_cols.append(Color(lerpf(0.62, 0.82, hh1), lerpf(0.20, 0.34, hh2), lerpf(0.025, 0.055, hh1), 1.0))

	# 2. `76` Immature Hypertree Saplings (`25–88 m` tall) across the valley floor (`60-trees.js:441-490`)!
	var saplings: Array[Dictionary] = []
	var sap_tries: int = 0
	while saplings.size() < 76 and sap_tries < 3600:
		sap_tries += 1
		var hs1: float = MavsRefugeLayout.hash2_i(sap_tries, 809)
		var hs2: float = MavsRefugeLayout.hash2_i(sap_tries, 853)
		var hs3: float = MavsRefugeLayout.hash2_i(sap_tries, 887)
		var sx_p: float = lerpf(-1360.0, 1360.0, hs1)
		var sz_p: float = lerpf(-1360.0, 1360.0, hs2)
		if sap_tries < 1600 and Vector2(sx_p + 100.0, sz_p + 150.0).length() > 920.0:
			continue
		if layout.river_dist(sx_p, sz_p) < 26.0 or _is_flora_keepout(layout, sx_p, sz_p, 9.0):
			continue
		var sh_m: float = 26.0 + 62.0 * pow(hs3, 1.45)
		var near_sp: int = int(hs1 * 4.0) % 4
		var near_d: float = 1e9
		var ok_sap: bool = true
		for tr_chk: Dictionary in layout.trees:
			var dt: float = Vector2(float(tr_chk["x"]) - sx_p, float(tr_chk["z"]) - sz_p).length()
			if dt < near_d:
				near_d = dt
				near_sp = int(tr_chk["sp"])
			if dt < float(tr_chk["rb"]) * 1.6 + 54.0:
				ok_sap = false
				break
		if not ok_sap:
			continue
		var sp_s: int = near_sp if hs2 < 0.68 else (sap_tries % 4)
		var cr_s: float = sh_m * (0.34 if sp_s == 2 else 0.24) + 3.0
		for prev_s: Dictionary in saplings:
			if Vector2(float(prev_s["x"]) - sx_p, float(prev_s["z"]) - sz_p).length() < (float(prev_s["cr"]) + cr_s) * 0.88 + 6.0:
				ok_sap = false
				break
		if not ok_sap:
			continue
		var gy_s: float = height_at(layout, sx_p, sz_p)
		if _foliage_fouls_city(layout, Vector3(sx_p, gy_s + sh_m * 0.8, sz_p), cr_s + 8.0):
			continue
		saplings.append({"x": sx_p, "z": sz_p, "y0": gy_s - 0.8, "H": sh_m, "sp": sp_s, "cr": cr_s, "seed": sap_tries * 29})

	for sap: Dictionary in saplings:
		var sp_s: int = int(sap["sp"])
		var st_s: SurfaceTool = bark_sts[sp_s]
		var sh_s: float = float(sap["H"])
		var rb_s: float = sh_s * (0.075 if sp_s == 3 else 0.032) + 0.28
		var s_seed: int = int(sap["seed"])
		var lean_a: float = MavsRefugeLayout.hash2_i(s_seed, 911) * TAU
		var lean_k: float = MavsRefugeLayout.hash2_i(s_seed, 947) * 0.055 * sh_s
		var s_pts: Array[Vector4] = []
		for sk: int in range(7):
			var su: float = float(sk) / 6.0
			var sr: float = rb_s * lerpf(1.0, 0.14, pow(su, 0.85))
			if sp_s == 3 and su < 0.55:
				sr = rb_s * lerpf(1.0, 1.12, su / 0.55)
			s_pts.append(Vector4(float(sap["x"]) + cos(lean_a) * lean_k * su * su, float(sap["y0"]) + sh_s * su, float(sap["z"]) + sin(lean_a) * lean_k * su * su, maxf(0.16, sr)))
		_emit_tapered_tube(st_s, s_pts, 6)

		var hab_s: Dictionary = SPECIES_HAB[sp_s]
		var cr_s2: float = float(sap["cr"])
		var sz_s0: float = clampf(sh_s * 0.18, 5.5, 13.5)
		for sb_i: int in range(6):
			var ba_s: float = float(sb_i) * 2.399963 + lean_a
			var bu_s: float = lerpf(0.42, 0.92, float(sb_i) / 5.5)
			var bi_idx: int = clampi(int(floorf(bu_s * 5.99)), 0, 5)
			var orig_s := Vector3(s_pts[bi_idx].x, s_pts[bi_idx].y, s_pts[bi_idx].z)
			var el_s: float = 0.72 if sp_s == 1 else 0.34
			var b_pts_s: Array[Vector4] = _grow_bough_pts(orig_s, Vector3(cos(ba_s) * cos(el_s), sin(el_s), sin(ba_s) * cos(el_s)), cr_s2 * 0.85, maxf(0.18, s_pts[bi_idx].w * 0.5), 0.09, 3, float(hab_s["sec_curve"]), 0.07, s_seed + sb_i * 13)
			_emit_tapered_tube(st_s, b_pts_s, 4)
			for p_idx_s: int in [2, 3]:
				var cp_s := Vector3(b_pts_s[p_idx_s].x, b_pts_s[p_idx_s].y + 1.2, b_pts_s[p_idx_s].z)
				var ao_s: float = 0.78 + 0.24 * float(p_idx_s - 2)
				var cn_s: Vector3 = (cp_s - Vector3(float(sap["x"]), float(sap["y0"]) + sh_s * 0.65, float(sap["z"]))).normalized()
				(canopy_xfs[sp_s] as Array).append(Transform3D(Basis.from_euler(Vector3(0.0, ba_s * 1.9, 0.0)).scaled(Vector3(sz_s0, sz_s0 * float(hab_s["flat"]), sz_s0)), cp_s))
				(canopy_cols[sp_s] as Array).append(Color(ao_s, ao_s * 1.04, ao_s * 0.96, 1.0))
				(canopy_cust[sp_s] as Array).append(Color(cn_s.x, maxf(0.35, cn_s.y), cn_s.z, float(sb_i) / 6.0))
		var top_p_s := Vector3(s_pts[6].x, s_pts[6].y + 1.5, s_pts[6].z)
		(canopy_xfs[sp_s] as Array).append(Transform3D(Basis().scaled(Vector3(sz_s0 * 1.15, sz_s0 * 0.65, sz_s0 * 1.15)), top_p_s))
		(canopy_cols[sp_s] as Array).append(Color(1.02, 1.05, 0.98, 1.0))
		(canopy_cust[sp_s] as Array).append(Color(0.0, 1.0, 0.0, 0.5))
	stats["saplings"] = saplings.size()

	# Commit the 4 species bark meshes (`4` draw calls for all 35 hypertrees + top/secondary/tertiary boughs + roots + 76 saplings!)
	for sp_k: int in range(4):
		var spec: Dictionary = MavsRefugeLayout.SPECIES[sp_k]
		var bmi := MeshInstance3D.new()
		bmi.name = "HypertreeBark_" + str(spec["name"]).replace(" ", "")
		bmi.mesh = bark_sts[sp_k].commit()
		bmi.material_override = mat_lib.get_mat(str(spec["bark_mat"]))
		trees_root.add_child(bmi)
		stats["bark_batches"] = int(stats["bark_batches"]) + 1

	var liana_rope_m: ArrayMesh = liana_rope_st.commit()
	if liana_rope_m.get_surface_count() > 0:
		var lr_mi := MeshInstance3D.new()
		lr_mi.name = "HypertreeHangingLianaRopes"
		lr_mi.mesh = liana_rope_m
		lr_mi.material_override = mat_lib.get_mat("bark_deadwood")
		lr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(lr_mi)
	if vines_B != null:
		trees_root.add_child(vines_B.commit("TudorJungleVines", false))
		stats["vines"] = vines_B.stats()
		print("[mavs_refuge] tudor vines: ", JSON.stringify(vines_B.stats()))

	# Commit the 4 species canopy crown MultiMeshes (`treeClumpGeo` tripod of 3 tilted quads, `4` draw calls total!)
	var crown_cluster_mesh: ArrayMesh = _build_tree_clump_tripod_mesh()
	for sp_c: int in range(4):
		var xfs_c: Array = canopy_xfs[sp_c]
		var cols_c: Array = canopy_cols[sp_c]
		var cust_c: Array = canopy_cust[sp_c]
		if xfs_c.is_empty():
			continue
		var spec_c: Dictionary = MavsRefugeLayout.SPECIES[sp_c]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = crown_cluster_mesh
		mm.instance_count = xfs_c.size()
		for i_c: int in range(xfs_c.size()):
			mm.set_instance_transform(i_c, xfs_c[i_c] as Transform3D)
			mm.set_instance_color(i_c, cols_c[i_c] as Color)
			mm.set_instance_custom_data(i_c, cust_c[i_c] as Color)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "CanopyCrown_" + str(spec_c["name"]).replace(" ", "")
		mmi.multimesh = mm
		mmi.material_override = mat_lib.get_mat(str(spec_c["leaf_mat"]))
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(mmi)
		stats["canopy_clusters"] = int(stats["canopy_clusters"]) + xfs_c.size()

	# Ghostwood Hanging Violet Flower Racemes MultiMesh
	if not raceme_xfs.is_empty():
		var rac_mesh: ArrayMesh = _build_hanging_crossed_quad_mesh()
		var rmm := MultiMesh.new()
		rmm.transform_format = MultiMesh.TRANSFORM_3D
		rmm.use_colors = true
		rmm.mesh = rac_mesh
		rmm.instance_count = raceme_xfs.size()
		for ri_m: int in range(raceme_xfs.size()):
			rmm.set_instance_transform(ri_m, raceme_xfs[ri_m])
			rmm.set_instance_color(ri_m, raceme_cols[ri_m])
		var rmmi := MultiMeshInstance3D.new()
		rmmi.name = "GhostwoodVioletRacemes"
		rmmi.multimesh = rmm
		rmmi.material_override = mat_lib.get_mat("foliage_raceme")
		rmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(rmmi)
		stats["racemes"] = raceme_xfs.size()

	# Baobab Hanging Golden-Orange Pod Fruits MultiMesh
	if not pod_xfs.is_empty():
		var pod_mesh: ArrayMesh = _build_baobab_pod_mesh()
		var pmm_f := MultiMesh.new()
		pmm_f.transform_format = MultiMesh.TRANSFORM_3D
		pmm_f.use_colors = true
		pmm_f.mesh = pod_mesh
		pmm_f.instance_count = pod_xfs.size()
		for pi_f: int in range(pod_xfs.size()):
			pmm_f.set_instance_transform(pi_f, pod_xfs[pi_f])
			pmm_f.set_instance_color(pi_f, pod_cols[pi_f])
		var pmmi_f := MultiMeshInstance3D.new()
		pmmi_f.name = "BaobabFruitPods"
		pmmi_f.multimesh = pmm_f
		pmmi_f.material_override = mat_lib.get_mat("baobab_pod")
		pmmi_f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(pmmi_f)
		stats["baobab_pods"] = pod_xfs.size()

	# Hanging Moss Curtains MultiMesh
	if not moss_hang_xfs.is_empty():
		var mh_mesh: ArrayMesh = _build_crossed_card_mesh()
		var lmm := MultiMesh.new()
		lmm.transform_format = MultiMesh.TRANSFORM_3D
		lmm.mesh = mh_mesh
		lmm.instance_count = moss_hang_xfs.size()
		for li_i: int in range(moss_hang_xfs.size()):
			lmm.set_instance_transform(li_i, moss_hang_xfs[li_i])
		var lmmi := MultiMeshInstance3D.new()
		lmmi.name = "HangingMossCurtains"
		lmmi.multimesh = lmm
		lmmi.material_override = mat_lib.get_mat("foliage_liana")
		lmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(lmmi)

	# 3. `140` 3D Species-Tinted Far-Forest Hypertrees (`±1,520..3,280 m`, `60-trees.js:505-545`)!
	if not layout.far_trees.is_empty():
		_build_far_forest_giants(layout, mat_lib, trees_root)
		stats["far_trees"] = layout.far_trees.size()


func _build_far_forest_giants(layout: MavsRefugeLayout, mat_lib: MavsRefugeMaterials, trees_root: Node3D) -> void:
	var f_bark_sts: Array[SurfaceTool] = []
	for sp_b: int in range(4):
		var bst := SurfaceTool.new()
		bst.begin(Mesh.PRIMITIVE_TRIANGLES)
		f_bark_sts.append(bst)

	var blob_st := SurfaceTool.new()
	blob_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Linear species crown top/bottom colors (`05-palette.js` `PAL.leaf`)
	var sp_top_cols: Array[Color] = [
		Color(0.024, 0.088, 0.028, 1.0), # Ironbark deep emerald
		Color(0.28, 0.42, 0.055, 1.0),   # Ghostwood chartreuse
		Color(0.052, 0.30, 0.14, 1.0),   # Prism Gum sunlit emerald
		Color(0.095, 0.19, 0.038, 1.0),  # Gate Baobab olive
	]
	var sp_bot_cols: Array[Color] = [
		Color(0.009, 0.032, 0.011, 1.0), # Ironbark deep pine shadow
		Color(0.11, 0.18, 0.024, 1.0),   # Ghostwood olive shadow
		Color(0.145, 0.048, 0.36, 1.0),  # Prism Gum royal violet underside!
		Color(0.038, 0.082, 0.016, 1.0), # Baobab shadow
	]

	for fi: int in range(layout.far_trees.size()):
		var ft: Dictionary = layout.far_trees[fi]
		var sp: int = int(ft["sp"])
		var fx: float = float(ft["x"])
		var fz: float = float(ft["z"])
		var fy0: float = float(ft["y0"])
		var fh: float = float(ft["H"])
		var fcr: float = float(ft["crownR"])
		var fseed: int = int(ft["seed"])

		# Tapered 7-sided trunk + 3 primary crown boughs
		var t_pts: Array[Vector4] = []
		var u_list: Array[float] = [0.0, 0.04, 0.15, 0.48, 0.78, 0.94]
		for u_f: float in u_list:
			var yf: float = fy0 + fh * u_f
			var rf: float = maxf(1.4, MavsRefugeLayout.trunk_r(ft, yf)) * (1.28 if u_f < 0.02 else 1.0)
			t_pts.append(Vector4(fx, yf, fz, rf))
		_emit_tapered_tube(f_bark_sts[sp], t_pts, 6)

		var c_top: Color = sp_top_cols[sp]
		var c_bot: Color = sp_bot_cols[sp]
		# Central apex canopy cloud + 4 radial bough canopy clouds (`60-trees.js:525-540`)!
		_emit_colored_canopy_blob(blob_st, Vector3(fx, fy0 + fh * 0.88, fz), fcr * 0.56, fh * 0.14, c_top, c_bot, fseed)
		for bi_f: int in range(4):
			var ba_f: float = float(bi_f) / 4.0 * TAU + float(fseed % 97) * 0.06
			var bu_f: float = lerpf(0.62, 0.84, float(bi_f) / 3.2)
			var bd_f: float = fcr * lerpf(0.45, 0.78, MavsRefugeLayout.hash2_i(fseed + bi_f, 37))
			var bc_pos := Vector3(fx + cos(ba_f) * bd_f, fy0 + fh * bu_f, fz + sin(ba_f) * bd_f)
			var brx: float = fcr * lerpf(0.38, 0.54, MavsRefugeLayout.hash2_i(fseed + bi_f, 73))
			var bry: float = brx * (0.42 if sp == 0 or sp == 3 else 0.58)
			_emit_colored_canopy_blob(blob_st, bc_pos, brx, bry, c_top, c_bot, fseed + bi_f * 19)

	for sp_fb: int in range(4):
		var fb_m: ArrayMesh = f_bark_sts[sp_fb].commit()
		if fb_m.get_surface_count() > 0:
			var spec_fb: Dictionary = MavsRefugeLayout.SPECIES[sp_fb]
			var fb_mi := MeshInstance3D.new()
			fb_mi.name = "FarForestBark_" + str(spec_fb["name"]).replace(" ", "")
			fb_mi.mesh = fb_m
			fb_mi.material_override = mat_lib.get_mat(str(spec_fb["bark_mat"]))
			fb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			trees_root.add_child(fb_mi)

	var blob_m: ArrayMesh = blob_st.commit()
	if blob_m.get_surface_count() > 0:
		var fc_mi := MeshInstance3D.new()
		fc_mi.name = "FarForestCanopyBlobs"
		fc_mi.mesh = blob_m
		fc_mi.material_override = mat_lib.get_mat("far_canopy_blob")
		fc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trees_root.add_child(fc_mi)


static func _emit_colored_canopy_blob(st: SurfaceTool, center: Vector3, rx: float, ry: float, col_top: Color, col_bot: Color, seed_i: int) -> void:
	var rings: int = 5
	var segs: int = 8
	var k1: float = float(seed_i % 311) * 0.13
	var k2: float = float(seed_i % 197) * 0.19
	var grid_p: Array = []
	var grid_n: Array = []
	var grid_c: Array = []
	for ri: int in range(rings + 1):
		var v: float = float(ri) / float(rings)
		var phi: float = (v - 0.5) * PI
		var sy: float = sin(phi)
		var cr_p: float = cos(phi)
		var row_p: Array[Vector3] = []
		var row_n: Array[Vector3] = []
		var row_c: Array[Color] = []
		for si: int in range(segs + 1):
			var th: float = float(si) / float(segs) * TAU
			var dx: float = cos(th) * cr_p
			var dz: float = sin(th) * cr_p
			var m: float = 1.0 + 0.18 * sin(dx * 3.7 + k1) * cos(dz * 3.3 + k2) + 0.12 * sin(sy * 5.1 + k2)
			var py_off: float = sy * ry * m - (ry * 0.22 * sy * sy if sy < 0.0 else 0.0)
			var p := center + Vector3(dx * rx * m, py_off, dz * rx * m)
			var n := Vector3(dx, sy * 0.75 + 0.35, dz).normalized()
			var t_c: float = MavsRefugeLayout.smooth01(-0.28, 0.65, sy + 0.22 * sin(dx * 4.0 + k2))
			var sh: float = 0.52 + 0.52 * MavsRefugeLayout.smooth01(-0.75, 0.80, sy)
			var vc: Color = col_bot.lerp(col_top, t_c) * sh
			vc.a = 1.0
			row_p.append(p)
			row_n.append(n)
			row_c.append(vc)
		grid_p.append(row_p)
		grid_n.append(row_n)
		grid_c.append(row_c)

	for ri2: int in range(rings):
		var rp0: Array = grid_p[ri2]
		var rp1: Array = grid_p[ri2 + 1]
		var rn0: Array = grid_n[ri2]
		var rn1: Array = grid_n[ri2 + 1]
		var rc0: Array = grid_c[ri2]
		var rc1: Array = grid_c[ri2 + 1]
		for si2: int in range(segs):
			var p00: Vector3 = rp0[si2]
			var p10: Vector3 = rp0[si2 + 1]
			var p11: Vector3 = rp1[si2 + 1]
			var p01: Vector3 = rp1[si2]
			var n00: Vector3 = rn0[si2]
			var n10: Vector3 = rn0[si2 + 1]
			var n11: Vector3 = rn1[si2 + 1]
			var n01: Vector3 = rn1[si2]
			var c00: Color = rc0[si2]
			var c10: Color = rc0[si2 + 1]
			var c11: Color = rc1[si2 + 1]
			var c01: Color = rc1[si2]
			var hint: Vector3 = (p00 + p10 + p11 + p01) * 0.25 - center
			if hint.length_squared() < 1e-4:
				hint = Vector3.UP
			var cr1: Vector3 = (p10 - p00).cross(p11 - p00)
			if cr1.dot(hint) <= 0.0:
				st.set_color(c00); st.set_normal(n00); st.set_uv(Vector2(0, 0)); st.add_vertex(p00)
				st.set_color(c10); st.set_normal(n10); st.set_uv(Vector2(1, 0)); st.add_vertex(p10)
				st.set_color(c11); st.set_normal(n11); st.set_uv(Vector2(1, 1)); st.add_vertex(p11)
				st.set_color(c00); st.set_normal(n00); st.set_uv(Vector2(0, 0)); st.add_vertex(p00)
				st.set_color(c11); st.set_normal(n11); st.set_uv(Vector2(1, 1)); st.add_vertex(p11)
				st.set_color(c01); st.set_normal(n01); st.set_uv(Vector2(0, 1)); st.add_vertex(p01)
			else:
				st.set_color(c00); st.set_normal(n00); st.set_uv(Vector2(0, 0)); st.add_vertex(p00)
				st.set_color(c11); st.set_normal(n11); st.set_uv(Vector2(1, 1)); st.add_vertex(p11)
				st.set_color(c10); st.set_normal(n10); st.set_uv(Vector2(1, 0)); st.add_vertex(p10)
				st.set_color(c00); st.set_normal(n00); st.set_uv(Vector2(0, 0)); st.add_vertex(p00)
				st.set_color(c01); st.set_normal(n01); st.set_uv(Vector2(0, 1)); st.add_vertex(p01)
				st.set_color(c11); st.set_normal(n11); st.set_uv(Vector2(1, 1)); st.add_vertex(p11)


func _build_flush_baobab_gate_portals(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	trees_root: Node3D,
	tree: Dictionary
) -> void:
	var pid: int = int(tree["plat_id"])
	if pid < 0:
		return
	var gp: Dictionary = layout.plats[pid]
	if not gp.has("gatePassage"):
		return
	var pass_d: Dictionary = gp["gatePassage"]
	var tx: float = float(tree["x"])
	var tz: float = float(tree["z"])

	var portals: Array = [
		{"ang": float(pass_d["ang"]), "y": float(pass_d["y"]), "w": 4.4, "h": 4.6, "tlaai": str(gp["tlaai_name"])},
	]
	if gp.has("spiral_id"):
		var sp: Dictionary = layout.spirals[int(gp["spiral_id"])]
		portals.append({"ang": float(sp["a0"]), "y": float(tree["y0"]) + 1.6, "w": 5.4, "h": 6.2, "tlaai": "Lǫtł'oolar Port'a"})

	var grp := Node3D.new()
	grp.name = "BaobabPortal_" + str(gp["name"]).replace(" ", "")
	trees_root.add_child(grp)

	var frame_st := SurfaceTool.new()
	frame_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var recess_st := SurfaceTool.new()
	recess_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for prt_v: Variant in portals:
		var prt: Dictionary = prt_v
		var a: float = float(prt["ang"])
		var py: float = float(prt["y"])
		var pw: float = float(prt["w"])
		var ph: float = float(prt["h"])
		var tr_mid: float = MavsRefugeLayout.trunk_r(tree, py + ph * 0.5)
		var out_d := Vector3(cos(a), 0.0, sin(a))
		var tan_d := Vector3(-sin(a), 0.0, cos(a))
		var center_p: Vector3 = Vector3(tx, py, tz) + out_d * (tr_mid + 3.2)

		for sg: float in [-1.0, 1.0]:
			_add_oriented_box_mesh(frame_st, center_p + tan_d * (sg * pw * 0.5) + Vector3(0.0, ph * 0.5, 0.0) - out_d * 2.1, Vector3.UP, tan_d, ph, 0.72, 4.80)
		_add_oriented_box_mesh(frame_st, center_p + Vector3(0.0, ph + 0.45, 0.0) - out_d * 2.0, tan_d, out_d, pw + 1.8, 0.95, 4.90)
		# Dark recessed ironwood threshold & inner gate chamber shadow-panel (`width_s = pw - 0.4` along `tan_d`, `thick_y = 0.36` along `out_d`!)
		_add_oriented_box_mesh(recess_st, center_p + Vector3(0.0, ph * 0.5, 0.0) - out_d * 0.25, Vector3.UP, tan_d, ph - 0.1, 0.36, pw - 0.4)

		var plq_m := BoxMesh.new()
		plq_m.size = Vector3(pw * 0.78, 0.62, 0.10)
		var plq_mi := MeshInstance3D.new()
		plq_mi.mesh = plq_m
		plq_mi.global_transform = Transform3D(Basis(tan_d, Vector3.UP, out_d), center_p + Vector3(0.0, ph + 0.42, 0.0) + out_d * 0.44)
		plq_mi.material_override = mat_lib.get_tlaai_plaque_mat(str(prt["tlaai"]), "longcrawler")
		grp.add_child(plq_mi)

	var f_mi := MeshInstance3D.new()
	f_mi.mesh = frame_st.commit()
	f_mi.material_override = mat_lib.get_mat("timber_dark")
	grp.add_child(f_mi)

	var r_mi := MeshInstance3D.new()
	r_mi.mesh = recess_st.commit()
	r_mi.material_override = mat_lib.get_mat("door_carved_uv")
	grp.add_child(r_mi)


## the textured jungle vines (KVines) are on: KRATOR_VINES=tudor, and the pack's maps are here (the licensed submodule)
static func use_tudor_vines() -> bool:
	return OS.get_environment("KRATOR_VINES") == "tudor" and KVines.available()


## the drawn trunk mesh of tree t as a surface to hug: nearest(p) -> [point, outward normal], taken radially at p's
## angle and height on the very quads the ring loop in _build_hypertrees_and_boughs emits (keep the two in step: rings
## at y0 + th * (j/n)^1.22, fluted radius, n_seg_r segments). A vine snapped here lies on the bark that is drawn, with
## no gap where the flutes and the buttress flare bend between rings.
static func _trunk_surface(t: Dictionary, n_rings: int, n_seg_r: int, n_flutes: int) -> Callable:
	var tx: float = float(t["x"])
	var tz: float = float(t["z"])
	var y0: float = float(t["y0"])
	var th: float = float(t["H"])
	var sp: int = int(t["sp"])
	var ph: float = float(int(t["seed"]) % 1000) * 0.017
	var vtx := func(j: int, i: int) -> Vector3:
		var u_y: float = pow(float(j) / float(n_rings), 1.22)
		var y: float = y0 + th * u_y
		var base_r: float = MavsRefugeLayout.trunk_r(t, y)
		var buttress_k: float = clampf(1.0 - u_y / 0.11, 0.0, 1.0)
		buttress_k = buttress_k * buttress_k
		var flute_amp: float = (0.28 if sp == 3 else 0.48) * buttress_k + 0.025 * (1.0 - u_y)
		var a: float = float(i) / float(n_seg_r) * TAU
		var fl: float = maxf(0.0, sin(a * float(n_flutes) + ph + u_y * 1.4))
		var rad: float = base_r * (1.0 + flute_amp * fl * fl)
		return Vector3(tx + cos(a) * rad, y, tz + sin(a) * rad)
	return func(p: Vector3) -> Array:
		var u_y: float = clampf((p.y - y0) / th, 0.0, 1.0)
		var j: int = clampi(int(floorf(pow(u_y, 1.0 / 1.22) * float(n_rings))), 0, n_rings - 1)
		var yj: float = y0 + th * pow(float(j) / float(n_rings), 1.22)
		var yj1: float = y0 + th * pow(float(j + 1) / float(n_rings), 1.22)
		var v: float = clampf((p.y - yj) / maxf(yj1 - yj, 1e-4), 0.0, 1.0)
		var a: float = fposmod(atan2(p.z - tz, p.x - tx), TAU)
		var da: float = TAU / float(n_seg_r)
		var i: int = clampi(int(floorf(a / da)), 0, n_seg_r - 1)
		var s: float = clampf((a - float(i) * da) / da, 0.0, 1.0)
		var p00: Vector3 = vtx.call(j, i)
		var p10: Vector3 = vtx.call(j, i + 1)
		var p01: Vector3 = vtx.call(j + 1, i)
		var p11: Vector3 = vtx.call(j + 1, i + 1)
		var q: Vector3 = p00.lerp(p10, s).lerp(p01.lerp(p11, s), v)
		var d_s: Vector3 = (p10 - p00).lerp(p11 - p01, v)
		var d_v: Vector3 = (p01 - p00).lerp(p11 - p10, s)
		var n: Vector3 = d_s.cross(d_v)
		var radial := Vector3(q.x - tx, 0.0, q.z - tz)
		if n.dot(radial) < 0.0:
			n = -n
		if n.length_squared() < 1e-10:
			n = radial
		return [q, n.normalized()]


static func _liana_blocked(layout: MavsRefugeLayout, x: float, z: float, y_top: float, y_bot: float) -> bool:
	if layout.river_dist(x, z) < 4.0 or road_and_yard_mask(layout, x, z) > 0.25:
		return true
	for pl: Dictionary in layout.plats:
		if Vector2(x - float(pl["x"]), z - float(pl["z"])).length() < float(pl["R"]) + 5.0:
			if y_top > float(pl["yBottom"]) - 4.0 and y_bot < float(pl["y"]) + 16.0:
				return true
	for br: Dictionary in layout.bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		if MavsRefugeLayout.seg_dist2(x, z, float(ha["x"]), float(ha["z"]), float(hb["x"]), float(hb["z"])) < 5.5:
			if y_bot < maxf(float(ha["y"]), float(hb["y"])) + 9.0 and y_top > minf(float(ha["y"]), float(hb["y"])) - 12.0:
				return true
	for tr: Dictionary in layout.trees:
		var clear_r: float = MavsRefugeLayout.trunk_r(tr, y_bot) + (16.0 if str(tr["role"]) == "gate" else 3.5)
		if Vector2(x - float(tr["x"]), z - float(tr["z"])).length() < clear_r:
			return true
	return false


static func _foliage_fouls_city(layout: MavsRefugeLayout, pos: Vector3, radius: float) -> bool:
	for pl: Dictionary in layout.plats:
		var pr: float = float(pl["R"]) * maxf(float(pl["sx"]), float(pl["sz"])) + radius + 3.0
		var top_clear: float = 42.0 if str(pl["kind"]) == "council" else 22.0
		if pos.y > float(pl["yBottom"]) - radius - 4.0 and pos.y < float(pl["y"]) + top_clear + radius:
			if Vector2(pos.x - float(pl["x"]), pos.z - float(pl["z"])).length() < pr:
				return true
	for br: Dictionary in layout.bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		var d2: float = MavsRefugeLayout.seg_dist2(pos.x, pos.z, float(ha["x"]), float(ha["z"]), float(hb["x"]), float(hb["z"]))
		if d2 < radius + 5.0:
			var by_mid: float = (float(ha["y"]) + float(hb["y"])) * 0.5
			if absf(pos.y - by_mid) < radius + 10.0:
				return true
	for lf: Dictionary in layout.lifts:
		if Vector2(pos.x - float(lf["x"]), pos.z - float(lf["z"])).length() < radius + 6.5:
			return true
	return false


static func _build_tree_clump_tripod_mesh() -> ArrayMesh:
	# Canonical `treeClumpGeo()` (`60-trees.js:183-195`): tripod of 3 tilted quads + crown-cap card (`6` tris -> `8` tris, super fast!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k: int in range(3):
		var az: float = float(k) / 3.0 * TAU + 0.3
		var tilt: float = 0.92
		var ca: float = cos(az)
		var sa: float = sin(az)
		var n := Vector3(sin(tilt) * ca, cos(tilt), sin(tilt) * sa)
		var u := Vector3(-sa, 0.0, ca) * 0.5
		var v := Vector3(-cos(tilt) * ca, sin(tilt), -cos(tilt) * sa) * 0.5
		var c := Vector3(n.x * 0.10, n.y * 0.10 - 0.04, n.z * 0.10)
		_emit_quad_outward(st, c - u - v, n, Vector2(0, 1), c + u - v, n, Vector2(1, 1), c + u + v, n, Vector2(1, 0), c - u + v, n, Vector2(0, 0))
	var u_top := Vector3(0.48, 0.0, 0.12)
	var v_top := Vector3(-0.12, 0.18, 0.48)
	_emit_quad_outward(st, Vector3(0, 0.16, 0) - u_top - v_top, Vector3.UP, Vector2(0, 1), Vector3(0, 0.16, 0) + u_top - v_top, Vector3.UP, Vector2(1, 1), Vector3(0, 0.16, 0) + u_top + v_top, Vector3.UP, Vector2(1, 0), Vector3(0, 0.16, 0) - u_top + v_top, Vector3.UP, Vector2(0, 0))
	return st.commit()


static func _build_hanging_crossed_quad_mesh() -> ArrayMesh:
	# `treeRacemeGeo()` (`60-trees.js:197-205`): local `y = 0` (hung top) down to `y = -1.0` (blossom tip)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k: int in range(2):
		var ang: float = float(k) * PI * 0.5 + 0.4
		var u := Vector3(cos(ang) * 0.5, 0.0, sin(ang) * 0.5)
		var nm := Vector3(-sin(ang), 0.0, cos(ang))
		_emit_quad_outward(st, -u, nm, Vector2(0, 0), u, nm, Vector2(1, 0), u + Vector3(0.0, -1.0, 0.0), nm, Vector2(1, 1), -u + Vector3(0.0, -1.0, 0.0), nm, Vector2(0, 1))
	return st.commit()


static func _build_baobab_pod_mesh() -> ArrayMesh:
	# `treePodGeo()` (`60-trees.js:207-219`): slender stalk (`y = 0 .. -0.52`) + ribbed gourd pod (`y = -0.50 .. -1.0`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0.22, 0.16, 0.10, 0.2))
	_add_oriented_box_mesh(st, Vector3(0.0, -0.26, 0.0), Vector3.UP, Vector3.RIGHT, 0.52, 0.026, 0.026)
	var rings: int = 5
	var segs: int = 7
	var c_pod := Vector3(0.0, -0.74, 0.0)
	for ri: int in range(rings):
		var v0: float = float(ri) / float(rings)
		var v1: float = float(ri + 1) / float(rings)
		var ph0: float = (v0 - 0.5) * PI
		var ph1: float = (v1 - 0.5) * PI
		for si: int in range(segs):
			var a0: float = float(si) / float(segs) * TAU
			var a1: float = float(si + 1) / float(segs) * TAU
			var rib0: float = 0.84 + 0.16 * sin(a0 * 5.0)
			var rib1: float = 0.84 + 0.16 * sin(a1 * 5.0)
			var p00 := c_pod + Vector3(cos(a0) * cos(ph0) * 0.15 * rib0, sin(ph0) * 0.26, sin(a0) * cos(ph0) * 0.15 * rib0)
			var p10 := c_pod + Vector3(cos(a1) * cos(ph0) * 0.15 * rib1, sin(ph0) * 0.26, sin(a1) * cos(ph0) * 0.15 * rib1)
			var p11 := c_pod + Vector3(cos(a1) * cos(ph1) * 0.15 * rib1, sin(ph1) * 0.26, sin(a1) * cos(ph1) * 0.15 * rib1)
			var p01 := c_pod + Vector3(cos(a0) * cos(ph1) * 0.15 * rib0, sin(ph1) * 0.26, sin(a0) * cos(ph1) * 0.15 * rib0)
			st.set_color(Color(rib0, rib0, rib0, 1.0))
			_emit_quad_outward(st, p00, (p00 - c_pod).normalized(), Vector2(0, v0), p10, (p10 - c_pod).normalized(), Vector2(1, v0), p11, (p11 - c_pod).normalized(), Vector2(1, v1), p01, (p01 - c_pod).normalized(), Vector2(0, v1))
	return st.commit()


static func _build_crossed_card_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ang: float in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var va := Vector3(cos(ang) * 0.5, 0.0, sin(ang) * 0.5)
		var vb := Vector3(0.0, 0.5, 0.0)
		_emit_quad_outward(st, -va - vb, Vector3.UP, Vector2(0, 1), va - vb, Vector3.UP, Vector2(1, 1), va + vb, Vector3.UP, Vector2(1, 0), -va + vb, Vector3.UP, Vector2(0, 0))
	return st.commit()


static func _build_palm_rosette_mesh() -> ArrayMesh:
	# 11-frond V-folded 3D pinnate rainforest palm / tree-fern crown (`frond.albedo.webp`)!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fi: int in range(11):
		var is_upper: bool = fi >= 7
		var az: float = (float(fi) / 7.0 * TAU + 0.18) if not is_upper else (float(fi - 7) / 4.0 * TAU + 0.62)
		var fwd := Vector3(cos(az), 0.0, sin(az))
		var side := Vector3(-fwd.z, 0.0, fwd.x)
		var reach: float = 0.72 if is_upper else 1.02
		var lift_k: float = 0.68 if is_upper else 0.40
		var droop_k: float = 0.18 if is_upper else 0.44
		for seg: int in range(3):
			var u0: float = float(seg) / 3.0
			var u1: float = float(seg + 1) / 3.0
			var p0: Vector3 = fwd * (u0 * reach) + Vector3(0.0, sin(u0 * PI * 0.72) * lift_k - u0 * u0 * droop_k, 0.0)
			var p1: Vector3 = fwd * (u1 * reach) + Vector3(0.0, sin(u1 * PI * 0.72) * lift_k - u1 * u1 * droop_k, 0.0)
			var w0: float = 0.34 * sin(maxf(0.14, u0) * PI * 0.88)
			var w1: float = 0.34 * sin(minf(0.95, u1) * PI * 0.88)
			# Subtle V-fold droop along the midrib (`-0.06` at leaflet margins) so fronds read 3D from every angle!
			var fold0 := Vector3(0.0, -w0 * 0.22, 0.0)
			var fold1 := Vector3(0.0, -w1 * 0.22, 0.0)
			var nm_l: Vector3 = (Vector3.UP + fwd * 0.22 - side * 0.28).normalized()
			var nm_r: Vector3 = (Vector3.UP + fwd * 0.22 + side * 0.28).normalized()
			st.set_color(Color(0.75 + 0.25 * u0, 0.75 + 0.25 * u0, 0.75 + 0.25 * u0, 1.0))
			_emit_quad_outward(st, p0 - side * w0 + fold0, nm_l, Vector2(0.09, 0.99 - u0 * 0.92), p0, Vector3.UP, Vector2(0.50, 0.99 - u0 * 0.92), p1, Vector3.UP, Vector2(0.50, 0.99 - u1 * 0.92), p1 - side * w1 + fold1, nm_l, Vector2(0.09, 0.99 - u1 * 0.92))
			_emit_quad_outward(st, p0, Vector3.UP, Vector2(0.50, 0.99 - u0 * 0.92), p0 + side * w0 + fold0, nm_r, Vector2(0.91, 0.99 - u0 * 0.92), p1 + side * w1 + fold1, nm_r, Vector2(0.91, 0.99 - u1 * 0.92), p1, Vector3.UP, Vector2(0.50, 0.99 - u1 * 0.92))
	return st.commit()


static func _build_layered_subcanopy_crown_mesh() -> ArrayMesh:
	# Multi-tiered 3D alpha-cutout rainforest bough-spray crown (`34` tris, replaces lumpy plastic mushroom caps!)
	# Vertex colors bake realistic interior self-shadowing (`0.42` core/underside -> `1.14` sunlit outer/top sprays).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Tier 1: 6 wide spreading lower bough pads (`r = 0.56`, `y = -0.10`)
	for i0: int in range(6):
		var a0: float = float(i0) / 6.0 * TAU + 0.21
		var fwd0 := Vector3(cos(a0), 0.0, sin(a0))
		var tan0 := Vector3(-fwd0.z, 0.0, fwd0.x)
		var c0: Vector3 = fwd0 * 0.52 + Vector3(0.0, -0.08 + float(i0 % 2) * 0.07, 0.0)
		var u0: Vector3 = tan0 * 0.58
		var v0: Vector3 = (fwd0 * 0.48 + Vector3(0.0, -0.16, 0.0))
		var n0: Vector3 = (Vector3.UP * 0.78 + fwd0 * 0.42).normalized()
		st.set_color(Color(0.68, 0.72, 0.66, 1.0))
		_emit_quad_outward(st, c0 - u0 - v0, n0, Vector2(0, 1), c0 + u0 - v0, n0, Vector2(1, 1), c0 + u0 + v0, n0, Vector2(1, 0), c0 - u0 + v0, n0, Vector2(0, 0))
	# Tier 2: 5 mid-crown tilted leaf sprays (`r = 0.36`, `y = +0.18`)
	for i1: int in range(5):
		var a1: float = float(i1) / 5.0 * TAU + 0.74
		var fwd1 := Vector3(cos(a1), 0.0, sin(a1))
		var tan1 := Vector3(-fwd1.z, 0.0, fwd1.x)
		var c1: Vector3 = fwd1 * 0.34 + Vector3(0.0, 0.18 + float(i1 % 2) * 0.06, 0.0)
		var u1: Vector3 = tan1 * 0.52
		var v1: Vector3 = (fwd1 * 0.44 + Vector3(0.0, -0.12, 0.0))
		var n1: Vector3 = (Vector3.UP * 0.86 + fwd1 * 0.34).normalized()
		st.set_color(Color(0.92, 0.96, 0.88, 1.0))
		_emit_quad_outward(st, c1 - u1 - v1, n1, Vector2(0, 1), c1 + u1 - v1, n1, Vector2(1, 1), c1 + u1 + v1, n1, Vector2(1, 0), c1 - u1 + v1, n1, Vector2(0, 0))
	# Tier 3: 3 sunlit crown-apex sprays (`y = +0.38`) + 3 steep interior volume cross-cards so side silhouettes are lush & airy!
	for i2: int in range(3):
		var a2: float = float(i2) / 3.0 * TAU + 0.42
		var fwd2 := Vector3(cos(a2), 0.0, sin(a2))
		var tan2 := Vector3(-fwd2.z, 0.0, fwd2.x)
		var c2: Vector3 = fwd2 * 0.14 + Vector3(0.0, 0.38 + float(i2) * 0.03, 0.0)
		var u2: Vector3 = tan2 * 0.48
		var v2: Vector3 = fwd2 * 0.46 + Vector3(0.0, -0.06, 0.0)
		st.set_color(Color(1.12, 1.15, 1.06, 1.0))
		_emit_quad_outward(st, c2 - u2 - v2, Vector3.UP, Vector2(0, 1), c2 + u2 - v2, Vector3.UP, Vector2(1, 1), c2 + u2 + v2, Vector3.UP, Vector2(1, 0), c2 - u2 + v2, Vector3.UP, Vector2(0, 0))
		# Steep cross-volume spray (`55°` pitch)
		var cv: Vector3 = fwd2 * 0.26 + Vector3(0.0, 0.08, 0.0)
		var uv_s: Vector3 = tan2 * 0.56
		var vv_s := Vector3(fwd2.x * 0.24, 0.38, fwd2.z * 0.24)
		var nv_s: Vector3 = (fwd2 * 0.65 + Vector3.UP * 0.55).normalized()
		st.set_color(Color(0.76, 0.82, 0.74, 1.0))
		_emit_quad_outward(st, cv - uv_s - vv_s, nv_s, Vector2(0, 1), cv + uv_s - vv_s, nv_s, Vector2(1, 1), cv + uv_s + vv_s, nv_s, Vector2(1, 0), cv - uv_s + vv_s, nv_s, Vector2(0, 0))
	return st.commit()


static func _build_cecropia_umbrella_crown_mesh() -> ArrayMesh:
	# Candelabra Cecropia / Umbrella Tree (`leaf5` `card.lobed`, UV cell `[0.33..0.67, 0.33..0.67]`):
	# 3 spreading candelabra umbrella rosettes + 1 elevated central rosette of giant palmate leaves!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hubs: Array[Vector3] = [
		Vector3(0.46, 0.14, 0.0),
		Vector3(-0.24, 0.20, 0.40),
		Vector3(-0.24, 0.18, -0.40),
		Vector3(0.0, 0.40, 0.0),
	]
	for hi: int in range(hubs.size()):
		var hub: Vector3 = hubs[hi]
		var r_umb: float = 0.46 if hi < 3 else 0.42
		var shade_f: float = 1.12 if hi == 3 else (0.94 + float(hi) * 0.05)
		st.set_color(Color(shade_f, shade_f, shade_f, 1.0))
		for li: int in range(6):
			var la: float = float(li) / 6.0 * TAU + float(hi) * 0.52
			var fwd := Vector3(cos(la), 0.0, sin(la))
			var side := Vector3(-fwd.z, 0.0, fwd.x)
			var p_in: Vector3 = hub + fwd * 0.04 + Vector3(0.0, 0.05, 0.0)
			var p_out: Vector3 = hub + fwd * r_umb - Vector3(0.0, 0.11, 0.0)
			var hw: float = r_umb * 0.46
			var nm: Vector3 = (Vector3.UP * 0.85 + fwd * 0.35).normalized()
			_emit_quad_outward(
				st,
				p_in - side * (hw * 0.45), nm, Vector2(0.335, 0.665),
				p_in + side * (hw * 0.45), nm, Vector2(0.665, 0.665),
				p_out + side * hw, nm, Vector2(0.665, 0.335),
				p_out - side * hw, nm, Vector2(0.335, 0.335)
			)
	return st.commit()


static func _build_bromeliad_rosette_mesh() -> ArrayMesh:
	# 9-blade 3D rainforest bromeliad & scarlet heliconia rosette (`COLOR.r = 1.0` fiery inner bract, `0.0` emerald outer rosette)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bi: int in range(9):
		var is_core: bool = bi >= 5
		var ang: float = (float(bi) / 5.0 * TAU + 0.25) if not is_core else (float(bi - 5) / 4.0 * TAU + 0.68)
		var fwd := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-fwd.z, 0.0, fwd.x)
		var reach: float = 0.38 if is_core else 0.72
		var rise: float = 0.62 if is_core else 0.32
		var hw: float = 0.16 if is_core else 0.24
		st.set_color(Color(1.0 if is_core else 0.15, 1.0, 1.0, 1.0))
		var p0: Vector3 = fwd * 0.05
		var p1: Vector3 = fwd * reach + Vector3(0.0, rise, 0.0)
		var nm: Vector3 = (Vector3.UP * 0.75 - fwd * 0.35).normalized()
		_emit_quad_outward(st, p0 - side * (hw * 0.5), nm, Vector2(0.15, 0.92), p0 + side * (hw * 0.5), nm, Vector2(0.85, 0.92), p1 + side * hw, nm, Vector2(0.85, 0.12), p1 - side * hw, nm, Vector2(0.15, 0.12))
	return st.commit()


static func _build_fan_banana_mesh() -> ArrayMesh:
	# Traveler's Palm / Wild Jungle Musa (`7` broad arched paddle-leaves fanned in a sunlit tropical plane!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for li: int in range(7):
		var u_f: float = (float(li) / 6.0) * 2.0 - 1.0 # -1 .. +1 across fan
		var yaw_off: float = (float(li % 2) - 0.5) * 0.22
		var tilt_x: float = u_f * 0.92
		var dir_f := Vector3(sin(tilt_x), cos(tilt_x) * 0.95, sin(yaw_off) * 0.32).normalized()
		var side_f := Vector3(0.0, -dir_f.z, dir_f.y).normalized()
		if side_f.length_squared() < 0.1:
			side_f = Vector3.BACK
		else:
			side_f = dir_f.cross(Vector3.RIGHT).normalized()
		var stem_p := Vector3(u_f * 0.08, 0.12, 0.0)
		var mid_p: Vector3 = stem_p + dir_f * 0.55
		var tip_p: Vector3 = stem_p + dir_f * 1.02 - Vector3(0.0, absf(u_f) * 0.18 + 0.08, 0.0)
		var hw: float = 0.22
		var nm: Vector3 = Vector3(0.0, 0.85, 0.52).normalized()
		st.set_color(Color(0.88 + 0.16 * (1.0 - absf(u_f)), 0.92 + 0.12 * (1.0 - absf(u_f)), 0.86, 1.0))
		_emit_quad_outward(st, stem_p - side_f * (hw * 0.35), nm, Vector2(0.18, 0.96), stem_p + side_f * (hw * 0.35), nm, Vector2(0.82, 0.96), mid_p + side_f * hw, nm, Vector2(0.86, 0.50), mid_p - side_f * hw, nm, Vector2(0.14, 0.50))
		_emit_quad_outward(st, mid_p - side_f * hw, nm, Vector2(0.14, 0.50), mid_p + side_f * hw, nm, Vector2(0.86, 0.50), tip_p + side_f * (hw * 0.65), nm, Vector2(0.82, 0.08), tip_p - side_f * (hw * 0.65), nm, Vector2(0.18, 0.08))
	return st.commit()


# ---------------------------------------------------------------------------
# 4. Rainforest Sub-Canopy Mushroom Trees, Fallen Nurse Logs, Palms, Ferns, Fungi & Grass
# ---------------------------------------------------------------------------
static func _is_flora_keepout(layout: MavsRefugeLayout, x: float, z: float, pad_extra: float = 0.0) -> bool:
	if layout.has_method("is_site_flora_keepout") and bool(layout.call("is_site_flora_keepout", x, z, pad_extra)):
		return true
	if layout.river_dist(x, z) < 2.5 + pad_extra or layout.at_quay(x, z, pad_extra):
		return true
	if road_and_yard_mask(layout, x, z) > (0.24 if pad_extra > 2.0 else 0.44):
		return true
	if "PAL_R" in layout and Vector2(x, z).length() < float(layout.get("PAL_R")) + 8.0 + pad_extra:
		return true
	if "hamlets" in layout:
		for hm_v: Variant in layout.get("hamlets"):
			var hmd: Dictionary = hm_v
			var hmp: Vector3 = hmd["pos"]
			var hrx: float = maxf(56.0, float(hmd.get("rx", 54.0)) + 8.0) + pad_extra
			var hrz: float = maxf(44.0, float(hmd.get("rz", 44.0)) + 6.0) + pad_extra
			if absf(x - hmp.x) < hrx and absf(z - hmp.z) < hrz:
				return true
	if "ranches" in layout:
		for rn_v: Variant in layout.get("ranches"):
			var rnd: Dictionary = rn_v
			var rnp: Vector3 = rnd["pos"]
			var rrx: float = float(rnd.get("rx", 54.0)) + 8.0 + pad_extra
			var rrz: float = float(rnd.get("rz", 46.0)) + 8.0 + pad_extra
			if absf(x - rnp.x) < rrx and absf(z - rnp.z) < rrz:
				return true
	for camp: Dictionary in layout.clan_camps:
		var cp_c: Vector3 = camp["pos"]
		if Vector2(x - cp_c.x, z - cp_c.z).length() < 31.0 + pad_extra:
			return true
	for pr: Dictionary in layout.ground_precincts:
		var pr_p: Vector3 = pr["pos"]
		for bd_v: Variant in pr["buildings"]:
			var bd_d: Dictionary = bd_v
			var off_b: Vector3 = bd_d["offset"]
			if Vector2(x - (pr_p.x + off_b.x), z - (pr_p.z + off_b.z)).length() < 13.5 + pad_extra:
				return true
	if "town_civic_lots" in layout:
		for cv_v: Variant in layout.get("town_civic_lots"):
			var cvp: Vector3 = (cv_v as Dictionary)["pos"]
			if Vector2(x - cvp.x, z - cvp.z).length() < float((cv_v as Dictionary).get("keep_r", 14.5)) + pad_extra:
				return true
	if not layout.izani_village.is_empty():
		var ivp: Vector3 = layout.izani_village["pos"]
		if Vector2(x - ivp.x, z - ivp.z).length() < 64.0 + pad_extra:
			return true
		if layout.izani_village.has("orchard_pos"):
			var orp: Vector3 = layout.izani_village["orchard_pos"]
			if absf(x - orp.x) < 56.0 + pad_extra and absf(z - orp.z) < 30.0 + pad_extra:
				return true
	for t: Dictionary in layout.trees:
		var tr_clear: float = float(t["rb"]) * 1.38 + (16.0 if str(t["role"]) == "gate" and pad_extra > 4.0 else 2.5) + pad_extra * 0.5
		if Vector2(x - float(t["x"]), z - float(t["z"])).length() < tr_clear:
			return true
	for lf: Dictionary in layout.lifts:
		var la: float = float(lf.get("a", 0.0))
		var ap_c := Vector2(float(lf["x"]) + cos(la) * 6.5, float(lf["z"]) + sin(la) * 6.5)
		if Vector2(x - ap_c.x, z - ap_c.y).length() < 8.8 + pad_extra:
			return true
	var ge: Dictionary = layout.geomancer_enclave
	if not ge.is_empty():
		var gp: Vector3 = ge["pos"]
		var he: Vector2 = ge["half_extents"]
		if absf(x - gp.x) < he.x + 6.0 + pad_extra and absf(z - gp.z) < he.y + 6.0 + pad_extra:
			return true
	var nc_ex: Dictionary = layout.nomad_campground
	if not nc_ex.is_empty():
		var ncp2: Vector3 = nc_ex["pos"]
		if Vector2(x - ncp2.x, z - ncp2.z).length() < float(nc_ex.get("radius", 46.0)) + 5.0 + pad_extra:
			return true
	return false


func _build_understory_fungi_and_grass(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	flora_root: Node3D
) -> void:
	var sub_bark_st := SurfaceTool.new()
	sub_bark_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var banyan_bark_st := SurfaceTool.new()
	banyan_bark_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cecropia_bark_st := SurfaceTool.new()
	cecropia_bark_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bamboo_culm_st := SurfaceTool.new()
	bamboo_culm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var decay_log_st := SurfaceTool.new()
	decay_log_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var mahogany_crown_xfs: Array[Transform3D] = []
	var banyan_crown_xfs: Array[Transform3D] = []
	var cecropia_crown_xfs: Array[Transform3D] = []
	var bamboo_spray_xfs: Array[Transform3D] = []
	var bromeliad_xfs: Array[Transform3D] = []
	var banana_xfs: Array[Transform3D] = []
	var moss_cush_xfs: Array[Transform3D] = []
	var forest_rock_xfs: Array[Transform3D] = []
	var bracket_xfs: Array[Transform3D] = []
	var palm_xfs: Array[Transform3D] = []
	var fern_xfs: Array[Transform3D] = []
	var aroid_xfs: Array[Transform3D] = []
	var low_plant_xfs: Array[Transform3D] = []
	var fungus_xfs: Array[Transform3D] = []
	var grass_xfs: Array[Transform3D] = []
	var grass_cols: Array[Color] = []

	# 1. `8` Giant Fallen Mossy Hypertree Nurse Logs (`140–245 m` long, `62-jungle.js:384-433`)!
	var nurse_seeds: Array[Vector2] = [
		Vector2(-150.0, -140.0), Vector2(155.0, -175.0), Vector2(-335.0, 125.0), Vector2(380.0, 155.0),
		Vector2(-520.0, -40.0),  Vector2(610.0, -340.0), Vector2(-420.0, -480.0), Vector2(260.0, 560.0),
	]
	var logs_built: int = 0
	for ni: int in range(nurse_seeds.size()):
		var sc_v: Vector2 = nurse_seeds[ni]
		var found_log: bool = false
		for try_l: int in range(32):
			var hl1: float = MavsRefugeLayout.hash2_i(ni * 41 + try_l, 113)
			var hl2: float = MavsRefugeLayout.hash2_i(ni * 41 + try_l, 157)
			var hl3: float = MavsRefugeLayout.hash2_i(ni * 41 + try_l, 199)
			var mx: float = sc_v.x + (hl1 - 0.5) * 140.0
			var mz: float = sc_v.y + (hl2 - 0.5) * 140.0
			var yaw_n: float = hl3 * TAU
			var hx: float = cos(yaw_n)
			var hz: float = sin(yaw_n)
			var len_n: float = lerpf(135.0, 230.0, hl1)
			var r0_n: float = lerpf(6.5, 11.8, hl2)
			var ok_n: bool = true
			for chk_k: int in range(9):
				var fk: float = float(chk_k) / 8.0 - 0.5
				var cx_n: float = mx + hx * len_n * fk
				var cz_n: float = mz + hz * len_n * fk
				if layout.river_dist(cx_n, cz_n) < r0_n + 14.0 or _is_flora_keepout(layout, cx_n, cz_n, r0_n + 6.0):
					ok_n = false
					break
			var half_n := Vector2(hx, hz) * len_n * 0.5
			# (it bends 4.5 m to one side, and a road wants 3.5 m to either side of its middle)
			if not ok_n or _near_road(layout, Vector2(mx, mz) - half_n, Vector2(mx, mz) + half_n, r0_n + 4.5 + 3.5):
				continue
			var n_pts_log: Array[Vector4] = []
			var px_n: float = -hz
			var pz_n: float = hx
			for sk_n: int in range(10):
				var un: float = float(sk_n) / 9.0
				var lx_n: float = (mx - hx * len_n * 0.5) + hx * len_n * un + px_n * sin(un * PI) * 4.5
				var lz_n: float = (mz - hz * len_n * 0.5) + hz * len_n * un + pz_n * sin(un * PI) * 4.5
				var rn_k: float = lerpf(r0_n, r0_n * 0.46, un)
				var gy_n: float = height_at(layout, lx_n, lz_n)
				n_pts_log.append(Vector4(lx_n, gy_n + rn_k * 0.52, lz_n, rn_k))
				# Dress log back with moss cushions, ferns, scarlet bromeliads & bracket fungi!
				if sk_n >= 1 and sk_n <= 8:
					moss_cush_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, un * 9.0, 0.0)).scaled(Vector3(rn_k * 0.72, rn_k * 0.28, rn_k * 0.65)), Vector3(lx_n, gy_n + rn_k * 1.38, lz_n)))
					fern_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, un * 13.0, 0.0)).scaled(Vector3(3.8, 3.2, 3.8)), Vector3(lx_n + px_n * rn_k * 0.25, gy_n + rn_k * 1.42, lz_n + pz_n * rn_k * 0.25)))
					bromeliad_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, un * 17.0, 0.0)).scaled(Vector3(1.45, 1.35, 1.45)), Vector3(lx_n - px_n * rn_k * 0.22, gy_n + rn_k * 1.44, lz_n - pz_n * rn_k * 0.22)))
					var sd_br: float = 1.0 if sk_n % 2 == 0 else -1.0
					bracket_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, yaw_n, 0.0)).scaled(Vector3(2.2, 0.48, 2.2)), Vector3(lx_n + px_n * sd_br * rn_k * 0.92, gy_n + rn_k * 0.75, lz_n + pz_n * sd_br * rn_k * 0.92)))
			_emit_tapered_tube(sub_bark_st, n_pts_log, 8)
			floor_wood.append(PackedVector4Array(n_pts_log))
			logs_built += 1
			found_log = true
			break
		if found_log:
			continue
	stats["nurse_logs"] = logs_built

	# Bracket fungi & mossy cushions on lower hypertree boles (`62-jungle.js:629-646`)!
	for ti_b: int in range(layout.trees.size()):
		var tb: Dictionary = layout.trees[ti_b]
		var tbx: float = float(tb["x"])
		var tbz: float = float(tb["z"])
		var is_gate_b: bool = str(tb["role"]) == "gate"
		for bi_t: int in range(14):
			var hb1: float = MavsRefugeLayout.hash2_i(ti_b * 29 + bi_t, 223)
			var hb2: float = MavsRefugeLayout.hash2_i(ti_b * 29 + bi_t, 269)
			var ang_b2: float = hb1 * TAU
			if is_gate_b:
				var skip_b: bool = false
				for lf_b: Dictionary in layout.lifts:
					if int(lf_b["plat_id"]) == int(tb["plat_id"]) and MavsRefugeLayout.ang_dist(ang_b2, float(lf_b["a"])) < 0.85:
						skip_b = true
				if skip_b:
					continue
			var gy_b: float = height_at(layout, tbx + cos(ang_b2) * float(tb["rb"]), tbz + sin(ang_b2) * float(tb["rb"]))
			var by_f: float = gy_b + lerpf(1.8, 18.0 if is_gate_b else 28.0, hb2)
			var tr_r: float = MavsRefugeLayout.trunk_r(tb, by_f)
			var fr_sz: float = lerpf(1.6, 3.8, hb1)
			bracket_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, ang_b2, 0.0)).scaled(Vector3(fr_sz, fr_sz * 0.26, fr_sz)), Vector3(tbx + cos(ang_b2) * (tr_r - 0.2), by_f, tbz + sin(ang_b2) * (tr_r - 0.2))))

	# 2. Multi-Species Sub-Canopy Rainforest Canopy (`1,500+` Forked Mahogany/Kapok, Strangler Banyans w/ Aerial Prop-Roots, & Candelabra Cecropias)!
	var sub_cell: float = 28.0
	var n_sub: int = int(ceilf(2800.0 / sub_cell))
	var sub_count: int = 0
	for iz_s: int in range(n_sub):
		for ix_s: int in range(n_sub):
			var seed_st: int = iz_s * 131 + ix_s * 17 + 7
			var hu1: float = MavsRefugeLayout.hash2_i(seed_st, 311)
			var hu2: float = MavsRefugeLayout.hash2_i(seed_st, 353)
			var hu3: float = MavsRefugeLayout.hash2_i(seed_st, 397)
			var sx: float = -1400.0 + (float(ix_s) + hu1) * sub_cell
			var sz: float = -1400.0 + (float(iz_s) + hu2) * sub_cell
			var d_orig: float = Vector2(sx, sz).length()
			var fall_k: float = 1.0 if d_orig < 780.0 else lerpf(1.0, 0.35, MavsRefugeLayout.smooth01(780.0, 1420.0, d_orig))
			if hu3 > fall_k * 0.88:
				continue
			if _is_flora_keepout(layout, sx, sz, 7.5):
				continue
			var sy: float = height_at(layout, sx, sz)
			var sp_sub: int = 2 if (hu3 < 0.22) else (1 if (hu3 < 0.48) else 0) # 0=Mahogany/Kapok, 1=Strangler Banyan, 2=Candelabra Cecropia
			var sh: float = lerpf(13.0, 26.0, MavsRefugeLayout.hash2_i(seed_st, 439)) if sp_sub == 2 else (lerpf(16.0, 38.0, MavsRefugeLayout.hash2_i(seed_st, 439)) * (1.0 if hu1 < 0.35 else 0.84))
			if _foliage_fouls_city(layout, Vector3(sx, sy + sh * 0.78, sz), sh * 0.38 + 5.0):
				continue

			var sr: float = (0.26 + sh * 0.015) if sp_sub == 2 else (0.44 + sh * 0.024)
			var lean_a: float = hu2 * TAU
			var lean_d: float = sh * lerpf(0.02, 0.075, hu1)
			var fork_x: float = sx + cos(lean_a) * lean_d * 0.65
			var fork_z: float = sz + sin(lean_a) * lean_d * 0.65
			var fork_y: float = sy + sh * 0.60
			var top_x: float = sx + cos(lean_a) * lean_d
			var top_z: float = sz + sin(lean_a) * lean_d
			var cr_d: float = sh * lerpf(0.30, 0.42, hu3)

			var target_bark: SurfaceTool = cecropia_bark_st if sp_sub == 2 else (banyan_bark_st if sp_sub == 1 else sub_bark_st)
			_emit_tapered_tube(target_bark, [
				Vector4(sx, sy - 0.8, sz, sr * (2.05 if sp_sub == 1 else 1.65)),
				Vector4(sx, sy + sh * 0.11, sz, sr),
				Vector4(fork_x, fork_y, fork_z, sr * 0.72),
				Vector4(top_x, sy + sh * 0.84, top_z, sr * 0.34),
			], 5)

			# Forked upper boughs & Strangler Banyan hanging aerial prop-roots within midground (`d_orig < 840 m`)!
			if d_orig < 840.0:
				var n_arms: int = 3
				for ai_b: int in range(n_arms):
					var ba_s: float = lean_a + float(ai_b) / float(n_arms) * TAU + 0.55
					var br_reach: float = cr_d * (0.46 if sp_sub == 2 else 0.54)
					var end_x: float = fork_x + cos(ba_s) * br_reach
					var end_z: float = fork_z + sin(ba_s) * br_reach
					var end_y: float = sy + sh * (0.86 if sp_sub == 2 else 0.78)
					_emit_tapered_tube(target_bark, [
						Vector4(fork_x, fork_y, fork_z, sr * 0.52),
						Vector4((fork_x + end_x) * 0.5, (fork_y + end_y) * 0.5 + 0.6, (fork_z + end_z) * 0.5, sr * 0.34),
						Vector4(end_x, end_y, end_z, sr * 0.16),
					], 4)
					if sp_sub == 1:
						# Strangler Banyan aerial prop-roots descending from spreading limbs into the rainforest floor!
						var rx_p: float = lerpf(fork_x, end_x, 0.62)
						var rz_p: float = lerpf(fork_z, end_z, 0.62)
						var ry_top: float = lerpf(fork_y, end_y, 0.62)
						var ry_gnd: float = height_at(layout, rx_p, rz_p) - 0.35
						_emit_tapered_tube(banyan_bark_st, [
							Vector4(rx_p, ry_top, rz_p, sr * 0.20),
							Vector4(rx_p + cos(ba_s) * 0.45, (ry_top + ry_gnd) * 0.5, rz_p + sin(ba_s) * 0.45, sr * 0.16),
							Vector4(rx_p + cos(ba_s) * 0.85, ry_gnd, rz_p + sin(ba_s) * 0.85, sr * 0.28),
						], 4)

			var crown_pos := Vector3(top_x, sy + sh * 0.78, top_z)
			if sp_sub == 2:
				cecropia_crown_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, lean_a, 0.0)).scaled(Vector3(cr_d * 1.12, cr_d * 0.78, cr_d * 1.12)), crown_pos))
			elif sp_sub == 1:
				banyan_crown_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, lean_a, 0.0)).scaled(Vector3(cr_d * 1.18, cr_d * 0.72, cr_d * 1.18)), crown_pos))
				if d_orig < 720.0:
					var sa_b2: float = lean_a + 2.15
					banyan_crown_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, sa_b2, 0.0)).scaled(Vector3(cr_d * 0.72, cr_d * 0.52, cr_d * 0.72)), crown_pos + Vector3(cos(sa_b2) * cr_d * 0.58, -cr_d * 0.16, sin(sa_b2) * cr_d * 0.58)))
			else:
				mahogany_crown_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, lean_a, 0.0)).scaled(Vector3(cr_d * 1.05, cr_d * 0.76, cr_d * 1.05)), crown_pos))
				if d_orig < 720.0:
					var sa_m2: float = lean_a - 2.05
					mahogany_crown_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, sa_m2, 0.0)).scaled(Vector3(cr_d * 0.68, cr_d * 0.52, cr_d * 0.68)), crown_pos + Vector3(cos(sa_m2) * cr_d * 0.52, -cr_d * 0.18, sin(sa_m2) * cr_d * 0.52)))
			sub_count += 1
	stats["subcanopy_trees"] = sub_count

	# 2B. Giant Jade Bamboo Stands (`howlculm` segmented arching culms + feathery crowns) along `Béesh Baatar` Riverbanks & Cataracts!
	for bm_i: int in range(118):
		var hb_a: float = MavsRefugeLayout.hash2_i(bm_i, 677)
		var hb_b: float = MavsRefugeLayout.hash2_i(bm_i, 719)
		var hb_c: float = MavsRefugeLayout.hash2_i(bm_i, 761)
		var bx_c: float
		var bz_c: float
		if bm_i < 44:
			# Frame both Cataract Gorges densely with Giant Jade Bamboo & Traveler's Fan-Bananas!
			var cat_bm: Dictionary = layout.cataracts[bm_i % layout.cataracts.size()]
			var ang_cb: float = hb_a * TAU
			var rad_cb: float = lerpf(24.0, 82.0, hb_b)
			bx_c = float(cat_bm["x"]) + cos(ang_cb) * rad_cb
			bz_c = float(cat_bm["z"]) + sin(ang_cb) * rad_cb
		else:
			var s_bm: float = lerpf(1680.0, layout.river_len - 1680.0, hb_a)
			var r_bm: Dictionary = layout.river_at(s_bm)
			var lt_bm := Vector2(-float(r_bm["tz"]), float(r_bm["tx"]))
			var sd_bm: float = -1.0 if (bm_i % 2 == 0) else 1.0
			var off_bm: float = layout.river_half_at(s_bm) + lerpf(3.5, 22.0, hb_b)
			bx_c = float(r_bm["x"]) + lt_bm.x * sd_bm * off_bm
			bz_c = float(r_bm["z"]) + lt_bm.y * sd_bm * off_bm
		if absf(bx_c) > 1360.0 or absf(bz_c) > 1360.0 or _is_flora_keepout(layout, bx_c, bz_c, 2.0):
			continue
		var by_c: float = height_at(layout, bx_c, bz_c)
		for ci_culm: int in range(6):
			var ca_m: float = float(ci_culm) / 6.0 * TAU + hb_c * TAU
			var ch_m: float = lerpf(7.5, 14.5, MavsRefugeLayout.hash2_i(bm_i * 11 + ci_culm, 809))
			var bow_m: float = ch_m * lerpf(0.18, 0.30, hb_b)
			var ox_m: float = bx_c + cos(ca_m) * 0.55
			var oz_m: float = bz_c + sin(ca_m) * 0.55
			_emit_tapered_tube(bamboo_culm_st, [
				Vector4(ox_m, by_c - 0.25, oz_m, 0.13),
				Vector4(ox_m + cos(ca_m) * bow_m * 0.35, by_c + ch_m * 0.48, oz_m + sin(ca_m) * bow_m * 0.35, 0.10),
				Vector4(ox_m + cos(ca_m) * bow_m, by_c + ch_m * 0.94, oz_m + sin(ca_m) * bow_m, 0.055),
			], 5)
			if ci_culm % 2 == 0:
				var tip_b := Vector3(ox_m + cos(ca_m) * bow_m * 0.88, by_c + ch_m * 0.86, oz_m + sin(ca_m) * bow_m * 0.88)
				bamboo_spray_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, ca_m, 0.0)).scaled(Vector3(3.4, 2.6, 3.4)), tip_b))

	for bk_pair: Array in [
		["SubCanopyMahoganyAndNurseBark", sub_bark_st, "bark_mahogany"],
		["SubCanopyBanyanAndPropRoots", banyan_bark_st, "bark_banyan"],
		["SubCanopyCecropiaBark", cecropia_bark_st, "bark_cecropia"],
		["GiantJadeBambooCulms", bamboo_culm_st, "bark_bamboo"],
	]:
		var bm_mesh: ArrayMesh = (bk_pair[1] as SurfaceTool).commit()
		if bm_mesh.get_surface_count() > 0:
			var bmi := MeshInstance3D.new()
			bmi.name = str(bk_pair[0])
			bmi.mesh = bm_mesh
			bmi.material_override = mat_lib.get_mat(str(bk_pair[2]))
			flora_root.add_child(bmi)

	var layered_crown_mesh: ArrayMesh = _build_layered_subcanopy_crown_mesh()
	var cecropia_crown_mesh: ArrayMesh = _build_cecropia_umbrella_crown_mesh()
	_emit_sector_flora_mm(flora_root, "SubCanopyMahoganyCrowns", layered_crown_mesh, mat_lib.get_mat("foliage_mahogany"), mahogany_crown_xfs, 640.0, 2600.0)
	_emit_sector_flora_mm(flora_root, "SubCanopyBanyanCrowns", layered_crown_mesh, mat_lib.get_mat("foliage_banyan"), banyan_crown_xfs, 640.0, 2600.0)
	_emit_sector_flora_mm(flora_root, "SubCanopyCecropiaCrowns", cecropia_crown_mesh, mat_lib.get_mat("foliage_cecropia"), cecropia_crown_xfs, 640.0, 2200.0)

	# 3. Dense Rainforest Floor Palms, Tree-Ferns, Elephant-Ear Aroids & Shrubs (`11.5 m` cell + extra rings around Gate Yards & River!)
	var palm_trunk_st := SurfaceTool.new()
	palm_trunk_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var f_cell: float = 13.5
	var nf_g: int = int(ceilf(2700.0 / f_cell))
	for iz_f: int in range(nf_g):
		for ix_f: int in range(nf_g):
			var fseed: int = iz_f * 257 + ix_f * 31 + 19
			var h1: float = MavsRefugeLayout.hash2_i(fseed, 101)
			var h2: float = MavsRefugeLayout.hash2_i(fseed, 211)
			var h3: float = MavsRefugeLayout.hash2_i(fseed, 307)
			var wx: float = -1350.0 + (float(ix_f) + h1) * f_cell
			var wz: float = -1350.0 + (float(iz_f) + h2) * f_cell
			var d_o: float = Vector2(wx, wz).length()
			if d_o > 950.0 and h3 > 0.45:
				continue
			if _is_flora_keepout(layout, wx, wz, 0.8):
				continue
			var wy: float = height_at(layout, wx, wz)
			var yaw: float = h3 * TAU
			if h3 < 0.22:
				# Tall rainforest palm (`5–13 m` leaning slender trunk + arched 7-frond rosette crown!)
				var ph_m: float = lerpf(4.2, 12.5, h1)
				var la_p: float = h2 * TAU
				var lk_p: float = ph_m * 0.14
				if d_o < 750.0:
					_emit_tapered_tube(palm_trunk_st, [
						Vector4(wx, wy - 0.3, wz, 0.28),
						Vector4(wx + cos(la_p) * lk_p * 0.4, wy + ph_m * 0.5, wz + sin(la_p) * lk_p * 0.4, 0.21),
						Vector4(wx + cos(la_p) * lk_p, wy + ph_m, wz + sin(la_p) * lk_p, 0.15),
					], 5)
					var cr_p: float = lerpf(4.2, 6.8, h2)
					palm_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(cr_p, cr_p * 0.85, cr_p)), Vector3(wx + cos(la_p) * lk_p, wy + ph_m - 0.15, wz + sin(la_p) * lk_p)))
				else:
					palm_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(5.2, 4.4, 5.2)), Vector3(wx, wy + 1.2, wz)))
			elif h3 < 0.62:
				var sc_f2: float = lerpf(3.2, 6.2, h1)
				palm_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(sc_f2, sc_f2 * 0.68, sc_f2)), Vector3(wx, wy + 0.55, wz)))
			else:
				var sc_a: float = lerpf(2.8, 5.8, h2)
				aroid_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(sc_a, sc_a * 0.86, sc_a)), Vector3(wx, wy + sc_a * 0.38, wz)))

	# Extra lush rainforest border rings right around all 3 Baobab Lift Yards, Cataract Banks, Log-Bridge & Precincts (`Image 1` & `Image 2` punch-up!)
	# Close-in framing ferns, broadleaf aroids, low sedge shrubs & mossy boulders flanking every Baobab Gate Lift dock right up to the stone plinth (`lat >= 3.8 m`)!
	var is_girder: bool = "PAL_R" in layout
	if not is_girder:
		for lf_close: Dictionary in layout.lifts:
			var lx_c: float = float(lf_close["x"])
			var lz_c: float = float(lf_close["z"])
			var la_c: float = float(lf_close["a"])
			var fwd_c := Vector2(cos(la_c), sin(la_c))
			var tan_c := Vector2(-fwd_c.y, fwd_c.x)
			var lid_c: int = int(lf_close["id"])
			for ci_u: int in range(68):
				var hc_a: float = MavsRefugeLayout.hash2_i(lid_c * 97 + ci_u, 461)
				var hc_b: float = MavsRefugeLayout.hash2_i(lid_c * 97 + ci_u, 499)
				var hc_c: float = MavsRefugeLayout.hash2_i(lid_c * 97 + ci_u, 541)
				var side_sg: float = 1.0 if (ci_u % 3 != 2) else -1.0
				var lat_min: float = 3.95 if side_sg > 0.0 else 10.8
				var lat_d: float = side_sg * lerpf(lat_min, 22.5, hc_a * hc_a * 0.45 + hc_a * 0.55)
				var fwd_d: float = lerpf(-2.2, 22.5, hc_b)
				var px_u: float = lx_c + fwd_c.x * fwd_d + tan_c.x * lat_d
				var pz_u: float = lz_c + fwd_c.y * fwd_d + tan_c.y * lat_d
				if layout.river_dist(px_u, pz_u) < 3.0 or _is_flora_keepout(layout, px_u, pz_u, 0.2):
					continue
				var py_u: float = height_at(layout, px_u, pz_u)
				if ci_u % 6 == 0:
					var br_s: float = lerpf(0.75, 1.85, hc_c)
					moss_cush_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hc_b * TAU, 0.0)).scaled(Vector3(br_s, br_s * 0.54, br_s * 0.86)), Vector3(px_u, py_u + br_s * 0.13, pz_u)))
				elif ci_u % 3 == 0:
					var pf_s: float = lerpf(1.65, 3.65, hc_c)
					palm_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hc_b * TAU, 0.0)).scaled(Vector3(pf_s, pf_s * 0.72, pf_s)), Vector3(px_u, py_u + 0.36, pz_u)))
				elif ci_u % 3 == 1:
					var fn_s: float = lerpf(1.55, 3.15, hc_c)
					fern_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hc_a * TAU, 0.0)).scaled(Vector3(fn_s, fn_s * 0.78, fn_s)), Vector3(px_u, py_u + fn_s * 0.32, pz_u)))
				else:
					var ar_s: float = lerpf(1.60, 3.35, hc_c)
					aroid_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hc_a * TAU, 0.0)).scaled(Vector3(ar_s, ar_s * 0.82, ar_s)), Vector3(px_u, py_u + ar_s * 0.34, pz_u)))

	var lush_anchors: Array[Vector2] = []
	if is_girder:
		lush_anchors = [
			Vector2(-245.0, 210.0), Vector2(265.0, 240.0), Vector2(-285.0, -195.0),
			Vector2(290.0, -210.0), Vector2(0.0, 310.0),
		]
	else:
		lush_anchors = [
			Vector2(120.0, -45.0), Vector2(295.0, -10.0), Vector2(-210.0, -115.0),
			Vector2(440.0, -135.0), Vector2(-140.0, -430.0), Vector2(65.0, 450.0),
		]
		for lf_a: Dictionary in layout.lifts:
			lush_anchors.append(Vector2(float(lf_a["x"]), float(lf_a["z"])))
	for cat_a: Dictionary in layout.cataracts:
		lush_anchors.append(Vector2(float(cat_a["x"]), float(cat_a["z"])))

	for ai: int in range(lush_anchors.size()):
		var ac: Vector2 = lush_anchors[ai]
		for bi_u: int in range(155):
			var hu_a: float = MavsRefugeLayout.hash2_i(ai * 199 + bi_u, 521)
			var hu_b: float = MavsRefugeLayout.hash2_i(ai * 199 + bi_u, 563)
			var hu_c: float = MavsRefugeLayout.hash2_i(ai * 199 + bi_u, 607)
			var ang_u: float = hu_a * TAU
			var rad_u: float = lerpf(8.5, 68.0, sqrt(hu_b))
			var ux_p: float = ac.x + cos(ang_u) * rad_u
			var uz_p: float = ac.y + sin(ang_u) * rad_u
			if _is_flora_keepout(layout, ux_p, uz_p, 0.2):
				continue
			var uy_p: float = height_at(layout, ux_p, uz_p)
			var m5: int = bi_u % 5
			if m5 == 0:
				var rs_p: float = lerpf(3.0, 5.8, hu_c)
				palm_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_c * TAU, 0.0)).scaled(Vector3(rs_p, rs_p * 0.78, rs_p)), Vector3(ux_p, uy_p + 0.5, uz_p)))
			elif m5 == 1:
				var rs_f: float = lerpf(2.4, 4.8, hu_c)
				fern_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_b * TAU, 0.0)).scaled(Vector3(rs_f, rs_f * 0.80, rs_f)), Vector3(ux_p, uy_p + rs_f * 0.34, uz_p)))
			elif m5 == 2:
				var rs_a: float = lerpf(2.6, 5.2, hu_c)
				aroid_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_a * TAU, 0.0)).scaled(Vector3(rs_a, rs_a * 0.85, rs_a)), Vector3(ux_p, uy_p + rs_a * 0.36, uz_p)))
			elif m5 == 3:
				# Traveler's Fan-Banana / Wild Jungle Musa clump!
				var rs_bn: float = lerpf(2.8, 5.2, hu_c)
				banana_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_b * TAU, 0.0)).scaled(Vector3(rs_bn, rs_bn, rs_bn)), Vector3(ux_p, uy_p, uz_p)))
			else:
				# Scarlet & Magenta Rainforest Bromeliad / Heliconia flower rosette!
				var rs_br: float = lerpf(1.35, 2.55, hu_c)
				bromeliad_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_a * TAU, 0.0)).scaled(Vector3(rs_br, rs_br * 1.12, rs_br)), Vector3(ux_p, uy_p + 0.04, uz_p)))
			if bi_u < 20:
				# Mossy forest boulders with epiphytic scarlet bromeliads tucked around Lift Yards & Cataracts!
				var br_r: float = lerpf(1.1, 2.6, hu_c)
				moss_cush_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_a * TAU, 0.0)).scaled(Vector3(br_r, br_r * 0.58, br_r * 0.88)), Vector3(ux_p, uy_p + br_r * 0.15, uz_p)))
				if bi_u % 2 == 0:
					bromeliad_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hu_c * TAU, 0.0)).scaled(Vector3(1.25, 1.35, 1.25)), Vector3(ux_p, uy_p + br_r * 0.56, uz_p)))

	# Riverbank Reeds along `Béesh Baatar` / Girder River
	for ri_rd: int in range(360):
		var s_rd: float = lerpf(120.0 if is_girder else 1650.0, layout.river_len - (120.0 if is_girder else 1650.0), float(ri_rd) / 360.0)
		if layout.cataract_k(s_rd) > 0.35:
			continue
		var r_rd: Dictionary = layout.river_at(s_rd)
		var rx_d: float = float(r_rd["x"])
		var rz_d: float = float(r_rd["z"])
		if absf(rx_d) > 1420.0 or absf(rz_d) > 1420.0:
			continue
		var hrd: float = MavsRefugeLayout.hash2_i(ri_rd, 653)
		var sd_r: float = -1.0 if ri_rd % 2 == 0 else 1.0
		var lt_r := Vector2(-float(r_rd["tz"]), float(r_rd["tx"]))
		var hw_r: float = layout.river_half_at(s_rd) + lerpf(0.8, 3.2, hrd)
		var qx_r: float = rx_d + lt_r.x * sd_r * hw_r
		var qz_r: float = rz_d + lt_r.y * sd_r * hw_r
		if road_and_yard_mask(layout, qx_r, qz_r) > 0.25 or _is_flora_keepout(layout, qx_r, qz_r, -1.5):
			continue
		var qy_r: float = minf(height_at(layout, qx_r, qz_r), layout.river_level(s_rd) + 0.35)
		var sc_rd: float = lerpf(2.2, 4.2, hrd)
		fern_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hrd * TAU, 0.0)).scaled(Vector3(sc_rd * 0.85, sc_rd * 1.15, sc_rd * 0.85)), Vector3(qx_r, qy_r + sc_rd * 0.42, qz_r)))

	var pt_m: ArrayMesh = palm_trunk_st.commit()
	if pt_m.get_surface_count() > 0:
		var pt_mi := MeshInstance3D.new()
		pt_mi.name = "UnderstoryPalmTrunks"
		pt_mi.mesh = pt_m
		pt_mi.material_override = mat_lib.get_mat("bark_baobab")
		pt_mi.visibility_range_end = 780.0
		pt_mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		flora_root.add_child(pt_mi)

	# 4. Bioluminescent Glow-Mushroom Rings (`LORE.md:413`)
	for fi: int in range(520):
		var h1: float = MavsRefugeLayout.hash2_i(fi, 503)
		var h2: float = MavsRefugeLayout.hash2_i(fi, 619)
		var fx: float
		var fz: float
		if fi < 140 and not is_girder:
			var ang: float = h1 * TAU
			var rad: float = lerpf(14.0, 56.0, h2)
			fx = -210.0 + cos(ang) * rad
			fz = -115.0 + sin(ang) * rad
		elif not layout.trees.is_empty():
			var tr: Dictionary = layout.trees[fi % layout.trees.size()]
			var ang2: float = h1 * TAU
			var rad2: float = float(tr["rb"]) * lerpf(1.35, 2.75, h2)
			fx = float(tr["x"]) + cos(ang2) * rad2
			fz = float(tr["z"]) + sin(ang2) * rad2
		else:
			continue
		if _is_flora_keepout(layout, fx, fz, 0.5):
			continue
		var fy: float = height_at(layout, fx, fz)
		var fsc: float = lerpf(0.35, 1.05, MavsRefugeLayout.hash2_i(fi, 733))
		fungus_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, h1 * TAU, 0.0)).scaled(Vector3(fsc, fsc, fsc)), Vector3(fx, fy, fz)))

	# 5. Dense Wind-Animated 3D Jungle Grass & Sedge Tussocks (`20,000+` 14-blade clumps around Lift Yards, Mount Yard, Cataracts & Clearings!)
	# A. High-density lawn & verge turf right around Mav's Refuge's 3 Baobab Trunk Lift docks (skipped for Girder's compacted central town court!)
	if not is_girder:
		for lf_g: Dictionary in layout.lifts:
			var lx_g: float = float(lf_g["x"])
			var lz_g: float = float(lf_g["z"])
			var la_g: float = float(lf_g["a"])
			var fwd_g := Vector2(cos(la_g), sin(la_g))
			var tan_g := Vector2(-fwd_g.y, fwd_g.x)
			var lid_g: int = int(lf_g["id"])
			for lg_i: int in range(1650):
				var hg1: float = MavsRefugeLayout.hash2_i(lid_g * 2111 + lg_i, 743)
				var hg2: float = MavsRefugeLayout.hash2_i(lid_g * 2111 + lg_i, 827)
				var hg3: float = MavsRefugeLayout.hash2_i(lid_g * 2111 + lg_i, 919)
				var fwd_off: float
				var lat_off: float
				if lg_i < 850:
					fwd_off = lerpf(-2.8, 25.0, hg1)
					lat_off = lerpf(3.55, 24.0, hg2 * 0.65 + hg2 * hg2 * 0.35)
				else:
					fwd_off = lerpf(-5.0, 32.0, hg1)
					lat_off = lerpf(-24.0, 26.0, hg2)
				if fwd_off < -3.0 and absf(lat_off) < 11.5:
					continue
				if fwd_off >= -3.45 and fwd_off <= 11.65 and absf(lat_off) < 3.52:
					continue
				if Vector2(fwd_off - 6.5, lat_off + 6.8).length() < 4.1:
					continue
				var gx_l: float = lx_g + fwd_g.x * fwd_off + tan_g.x * lat_off
				var gz_l: float = lz_g + fwd_g.y * fwd_off + tan_g.y * lat_off
				if _is_flora_keepout(layout, gx_l, gz_l, 0.2):
					continue
				var gy_l: float = height_at(layout, gx_l, gz_l)
				var gsc_l: float = lerpf(0.88, 1.62, hg3)
				grass_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hg1 * TAU * 3.0, 0.0)).scaled(Vector3(gsc_l, lerpf(0.82, 1.48, hg2), gsc_l)), Vector3(gx_l, gy_l - 0.03, gz_l)))
				grass_cols.append(Color(hg1, hg2, hg3, 1.0))
	else:
		# Subtle low verge tufts strictly along the inner toe of Girder's outer palisade (`r = 194..206 m`), leaving the central market court & tower plazas clean laterite!
		var pal_r_f: float = float(layout.get("PAL_R"))
		for vgi: int in range(280):
			var hvg1: float = MavsRefugeLayout.hash2_i(vgi, 743)
			var hvg2: float = MavsRefugeLayout.hash2_i(vgi, 827)
			var hvg3: float = MavsRefugeLayout.hash2_i(vgi, 919)
			var ang_vg: float = hvg1 * TAU
			var rad_vg: float = lerpf(pal_r_f - 15.0, pal_r_f - 3.2, hvg2)
			var vgx: float = cos(ang_vg) * rad_vg
			var vgz: float = sin(ang_vg) * rad_vg
			if absf(vgx) < 16.0 or absf(vgz) < 16.0:
				continue
			if road_and_yard_mask(layout, vgx, vgz) > 0.20:
				continue
			var skip_cv: bool = false
			for cv_v2: Variant in layout.get("town_civic_lots"):
				var cvp2: Vector3 = (cv_v2 as Dictionary)["pos"]
				if Vector2(vgx - cvp2.x, vgz - cvp2.z).length() < 15.0:
					skip_cv = true
					break
			if skip_cv:
				continue
			var vgy: float = height_at(layout, vgx, vgz)
			var vgsc: float = lerpf(0.55, 0.92, hvg3)
			grass_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hvg1 * 11.0, 0.0)).scaled(Vector3(vgsc, lerpf(0.45, 0.72, hvg2), vgsc)), Vector3(vgx, vgy - 0.03, vgz)))
			grass_cols.append(Color(hvg1, hvg2, hvg3, 1.0))

	# B. Broad meadow & clearing sedge tussocks around Cataracts & Forest Glades (strictly respecting `_is_flora_keepout`!)
	var focal_centers: Array[Vector2] = []
	if is_girder:
		focal_centers = [
			Vector2(-245.0, 210.0), Vector2(265.0, 240.0), Vector2(-285.0, -195.0),
			Vector2(290.0, -210.0), Vector2(0.0, 320.0), Vector2(-460.0, -90.0),
		]
	else:
		focal_centers = [
			Vector2(65.0, 442.0), Vector2(65.0, 442.0), # Double-weight Party Mount Yard!
			Vector2(120.0, -45.0), Vector2(295.0, -10.0), Vector2(-210.0, -115.0),
			Vector2(440.0, -135.0), Vector2(-140.0, -430.0),
			Vector2(835.0, -210.0), Vector2(-740.0, -540.0), Vector2(-160.0, 760.0), Vector2(490.0, 160.0),
		]
	for cat_d: Dictionary in layout.cataracts:
		focal_centers.append(Vector2(float(cat_d["x"]) + 28.0, float(cat_d["z"]) + 22.0))
		focal_centers.append(Vector2(float(cat_d["x"]) - 24.0, float(cat_d["z"]) - 22.0))

	var focal_budget: int = 4200 if is_girder else 15500
	for gi: int in range(focal_budget):
		var c_idx: int = gi % focal_centers.size()
		var cc: Vector2 = focal_centers[c_idx]
		var h1: float = MavsRefugeLayout.hash2_i(gi, 811)
		var h2: float = MavsRefugeLayout.hash2_i(gi, 929)
		var h3: float = MavsRefugeLayout.hash2_i(gi, 997)
		var ang_g: float = h1 * TAU
		var rad_g: float = sqrt(h2) * 54.0
		var gx: float = cc.x + cos(ang_g) * rad_g
		var gz: float = cc.y + sin(ang_g) * rad_g
		if _is_flora_keepout(layout, gx, gz, 0.2):
			continue
		var gy: float = height_at(layout, gx, gz)
		var gsc: float = lerpf(0.92, 1.75, h3)
		grass_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, h1 * 13.0, 0.0)).scaled(Vector3(gsc, lerpf(0.85, 1.55, h2), gsc)), Vector3(gx, gy - 0.03, gz)))
		grass_cols.append(Color(h1, h2, h3, 1.0))

	# C. Forest-Wide Understory Pass: Decaying Fallen Logs (`220+`), Scattered Mossy Rocks (`440+`), Low-Lying Groundcover Plants (`5,200+`) & Dappled Forest-Floor Grass (`22,000+`)!
	var decay_logs_built: int = 0
	for dli: int in range(380):
		var hd1: float = MavsRefugeLayout.hash2_i(dli, 1103)
		var hd2: float = MavsRefugeLayout.hash2_i(dli, 1217)
		var hd3: float = MavsRefugeLayout.hash2_i(dli, 1327)
		var lx_d: float = lerpf(-960.0, 960.0, hd1)
		var lz_d: float = lerpf(-960.0, 960.0, hd2)
		if _is_flora_keepout(layout, lx_d, lz_d, 4.5):
			continue
		var l_yaw: float = hd3 * TAU
		var l_hx: float = cos(l_yaw)
		var l_hz: float = sin(l_yaw)
		var l_len: float = lerpf(5.2, 16.5, MavsRefugeLayout.hash2_i(dli, 1439))
		var l_r0: float = lerpf(0.32, 0.88, hd3)
		if _is_flora_keepout(layout, lx_d + l_hx * l_len * 0.5, lz_d + l_hz * l_len * 0.5, 2.5) or _is_flora_keepout(layout, lx_d - l_hx * l_len * 0.5, lz_d - l_hz * l_len * 0.5, 2.5):
			continue
		var log_pts: Array[Vector4] = []
		var l_px: float = -l_hz
		var l_pz: float = l_hx
		for sk_d: int in range(5):
			var ud: float = float(sk_d) / 4.0 - 0.5
			var px_d: float = lx_d + l_hx * l_len * ud
			var pz_d: float = lz_d + l_hz * l_len * ud
			var py_d: float = height_at(layout, px_d, pz_d)
			var pr_d: float = lerpf(l_r0, l_r0 * 0.56, ud + 0.5)
			log_pts.append(Vector4(px_d, py_d + pr_d * 0.56, pz_d, pr_d))
			if sk_d >= 1 and sk_d <= 3:
				moss_cush_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, l_yaw + float(sk_d), 0.0)).scaled(Vector3(pr_d * 0.88, pr_d * 0.34, pr_d * 0.82)), Vector3(px_d, py_d + pr_d * 1.36, pz_d)))
				bracket_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, l_yaw, 0.0)).scaled(Vector3(pr_d * 1.15, 0.18, pr_d * 1.15)), Vector3(px_d + l_px * pr_d * 0.92, py_d + pr_d * 0.72, pz_d + l_pz * pr_d * 0.92)))
				if sk_d == 2:
					var fs_l: float = lerpf(1.15, 2.15, hd2)
					low_plant_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hd1 * TAU, 0.0)).scaled(Vector3(fs_l, fs_l * 0.65, fs_l)), Vector3(px_d - l_px * (pr_d + 0.45), py_d + 0.22, pz_d - l_pz * (pr_d + 0.45))))
		_emit_tapered_tube(decay_log_st, log_pts, 6)
		decay_logs_built += 1
	stats["decaying_logs"] = decay_logs_built
	var dl_mesh: ArrayMesh = decay_log_st.commit()
	if dl_mesh.get_surface_count() > 0:
		var dl_mi := MeshInstance3D.new()
		dl_mi.name = "UnderstoryDecayingLogs"
		dl_mi.mesh = dl_mesh
		dl_mi.material_override = mat_lib.get_mat("bark_deadwood")
		dl_mi.visibility_range_end = 680.0
		dl_mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		flora_root.add_child(dl_mi)

	# Scattered Mossy Forest-Floor Rocks & Outcrop Boulders (`460+` across humus floor, root shoulders & trail edges)!
	for rki: int in range(680):
		var hr1: float = MavsRefugeLayout.hash2_i(rki, 1511)
		var hr2: float = MavsRefugeLayout.hash2_i(rki, 1609)
		var hr3: float = MavsRefugeLayout.hash2_i(rki, 1721)
		var rx_f: float
		var rz_f: float
		if rki < 180 and not layout.trees.is_empty():
			# Cluster boulders organically around hypertree buttress-root shoulders!
			var tr_r: Dictionary = layout.trees[rki % layout.trees.size()]
			var ang_rk: float = hr1 * TAU
			var rad_rk: float = float(tr_r["rb"]) * lerpf(1.45, 2.95, hr2)
			rx_f = float(tr_r["x"]) + cos(ang_rk) * rad_rk
			rz_f = float(tr_r["z"]) + sin(ang_rk) * rad_rk
		else:
			rx_f = lerpf(-980.0, 980.0, hr1)
			rz_f = lerpf(-980.0, 980.0, hr2)
		if _is_flora_keepout(layout, rx_f, rz_f, 1.8):
			continue
		var ry_f: float = height_at(layout, rx_f, rz_f)
		var rk_sc: float = lerpf(0.65, 2.85, hr3 * hr3 * 0.65 + hr3 * 0.35)
		var rk_basis := Basis.from_euler(Vector3((hr1 - 0.5) * 0.32, hr2 * TAU, (hr3 - 0.5) * 0.32)).scaled(Vector3(rk_sc, rk_sc * lerpf(0.48, 0.78, hr2), rk_sc * lerpf(0.75, 1.22, hr1)))
		forest_rock_xfs.append(Transform3D(rk_basis, Vector3(rx_f, ry_f + rk_sc * 0.16, rz_f)))
		if rki % 3 == 0:
			var lp_sc: float = lerpf(0.95, 1.85, hr2)
			low_plant_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hr3 * TAU, 0.0)).scaled(Vector3(lp_sc, lp_sc * 0.58, lp_sc)), Vector3(rx_f + rk_sc * 0.72, ry_f + 0.18, rz_f)))
	stats["forest_rocks"] = forest_rock_xfs.size()

	# Dense Low-Lying Understory Plants (`0.55 – 1.85 m` creeping philodendrons, heart-leaf taro, wild ginger & low fern rosettes)!
	var lp_cell: float = 11.5
	var n_lp: int = int(ceilf(1920.0 / lp_cell))
	for iz_lp: int in range(n_lp):
		for ix_lp: int in range(n_lp):
			var lp_seed: int = iz_lp * 313 + ix_lp * 43 + 29
			var hl1: float = MavsRefugeLayout.hash2_i(lp_seed, 1811)
			var hl2: float = MavsRefugeLayout.hash2_i(lp_seed, 1907)
			var hl3: float = MavsRefugeLayout.hash2_i(lp_seed, 1999)
			if hl3 > 0.58:
				continue
			var lpx: float = -960.0 + (float(ix_lp) + hl1) * lp_cell
			var lpz: float = -960.0 + (float(iz_lp) + hl2) * lp_cell
			if _is_flora_keepout(layout, lpx, lpz, 0.5):
				continue
			var lpy: float = height_at(layout, lpx, lpz)
			var lps: float = lerpf(0.85, 2.15, hl3 / 0.58)
			if (ix_lp + iz_lp) % 3 == 0:
				bromeliad_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hl1 * TAU, 0.0)).scaled(Vector3(lps * 0.78, lps * 0.72, lps * 0.78)), Vector3(lpx, lpy + 0.03, lpz)))
			else:
				low_plant_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hl2 * TAU, 0.0)).scaled(Vector3(lps, lps * 0.52, lps)), Vector3(lpx, lpy + lps * 0.14, lpz)))
	stats["low_plants"] = low_plant_xfs.size()

	# Broad Forest-Floor Dappled Grass & Sedge Sward (`22,000+` clumps across the entire `±920 m` jungle floor)!
	var gr_cell: float = 8.4
	var n_gr_f: int = int(ceilf(1840.0 / gr_cell))
	for iz_gr: int in range(n_gr_f):
		for ix_gr: int in range(n_gr_f):
			var gr_seed: int = iz_gr * 389 + ix_gr * 59 + 41
			var hg_a: float = MavsRefugeLayout.hash2_i(gr_seed, 2081)
			var hg_b: float = MavsRefugeLayout.hash2_i(gr_seed, 2153)
			var hg_c: float = MavsRefugeLayout.hash2_i(gr_seed, 2237)
			var gx_f: float = -920.0 + (float(ix_gr) + hg_a) * gr_cell
			var gz_f: float = -920.0 + (float(iz_gr) + hg_b) * gr_cell
			# Organic sunfleck patchiness so grass forms lush glades & root-edge carpets rather than uniform grid!
			var patch_v: float = 0.5 + 0.5 * sin(gx_f * 0.032 + cos(gz_f * 0.027) * 1.8) * cos(gz_f * 0.035 - sin(gx_f * 0.024) * 1.6)
			if hg_c > 0.32 + patch_v * 0.48:
				continue
			if layout.river_dist(gx_f, gz_f) < 2.2 or _is_flora_keepout(layout, gx_f, gz_f, 0.2):
				continue
			var gy_f: float = height_at(layout, gx_f, gz_f)
			var gsc_f: float = lerpf(0.86, 1.68, hg_c)
			grass_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, hg_a * 17.0, 0.0)).scaled(Vector3(gsc_f, lerpf(0.78, 1.45, hg_b), gsc_f)), Vector3(gx_f, gy_f - 0.03, gz_f)))
			grass_cols.append(Color(hg_a, hg_b, hg_c, 1.0))
	stats["grass_clumps"] = grass_xfs.size()

	# Commit Understory MultiMeshes in `520 m` Spatial Sectors so Outer Precincts (`BaobabLiftYard` at `r = 720 m`!) are NEVER AABB-culled!
	var rosette_mesh: ArrayMesh = _build_palm_rosette_mesh()
	var card_mesh: ArrayMesh = _build_crossed_card_mesh()
	var bromeliad_mesh: ArrayMesh = _build_bromeliad_rosette_mesh()
	var banana_mesh: ArrayMesh = _build_fan_banana_mesh()

	_emit_sector_flora_mm(flora_root, "UnderstoryPalmsAndTreeFerns", rosette_mesh, mat_lib.get_mat("foliage_palm"), palm_xfs, 560.0, 920.0)
	_emit_sector_flora_mm(flora_root, "GiantJadeBambooSprays", rosette_mesh, mat_lib.get_mat("foliage_palm"), bamboo_spray_xfs, 560.0, 880.0)
	_emit_sector_flora_mm(flora_root, "UnderstoryFernsAndReeds", card_mesh, mat_lib.get_mat("foliage_understory"), fern_xfs, 520.0, 780.0)
	_emit_sector_flora_mm(flora_root, "UnderstoryAroidsAndShrubs", card_mesh, mat_lib.get_mat("foliage_aroid"), aroid_xfs, 520.0, 780.0)
	_emit_sector_flora_mm(flora_root, "UnderstoryLowGroundcoverPlants", rosette_mesh, mat_lib.get_mat("foliage_understory"), low_plant_xfs, 480.0, 520.0)
	_emit_sector_flora_mm(flora_root, "TravelersFanBananas", banana_mesh, mat_lib.get_mat("foliage_banana"), banana_xfs, 520.0, 780.0)
	_emit_sector_flora_mm(flora_root, "ScarletJungleBromeliads", bromeliad_mesh, mat_lib.get_mat("foliage_bromeliad"), bromeliad_xfs, 520.0, 680.0)
	if not forest_rock_xfs.is_empty():
		_spawn_boulder_multimesh(flora_root, mat_lib.get_mat("rock_wet"), forest_rock_xfs, "UnderstoryForestRocks")

	if not moss_cush_xfs.is_empty():
		var mc_sph := SphereMesh.new()
		mc_sph.radius = 1.0
		mc_sph.height = 1.6
		mc_sph.radial_segments = 8
		mc_sph.rings = 5
		_emit_sector_flora_mm(flora_root, "MossCushionsAndBoulders", mc_sph, mat_lib.get_mat("moss_cushion"), moss_cush_xfs, 520.0, 720.0)

	if not bracket_xfs.is_empty():
		var br_cyl := CylinderMesh.new()
		br_cyl.top_radius = 0.85
		br_cyl.bottom_radius = 1.0
		br_cyl.height = 1.0
		br_cyl.radial_segments = 8
		_emit_sector_flora_mm(flora_root, "HypertreeBracketFungi", br_cyl, mat_lib.get_mat("bracket_fungus"), bracket_xfs, 520.0, 620.0)

	stats["understory_flora"] = palm_xfs.size() + fern_xfs.size() + aroid_xfs.size()

	if not fungus_xfs.is_empty():
		var mush_mesh: ArrayMesh = _build_glow_mushroom_cluster_mesh()
		_emit_sector_flora_mm(flora_root, "BioluminescentGlowFungi", mush_mesh, mat_lib.get_mat("glow_fungus"), fungus_xfs, 520.0, 520.0)
		stats["glow_fungi"] = fungus_xfs.size()

	if not grass_xfs.is_empty():
		var blade_mesh: ArrayMesh = _build_grass_clump_mesh()
		var gsh := Shader.new()
		gsh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float fade_start = 175.0;
uniform float fade_end = 245.0;

varying float v_h;
varying vec3 v_seed;

void vertex() {
	v_h = UV.y;
	v_seed = INSTANCE_CUSTOM.rgb;
	vec3 origin_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_d = length(origin_w - CAMERA_POSITION_WORLD);
	float dist_keep = 1.0 - smoothstep(fade_start, fade_end, cam_d + v_seed.z * 14.0);
	VERTEX *= dist_keep;
	float gust = sin(TIME * 1.65 + origin_w.x * 0.14 + origin_w.z * 0.11 + v_seed.x * 6.283) * 0.16
		+ cos(TIME * 2.4 + origin_w.z * 0.19 + v_seed.y * 6.283) * 0.07;
	float bend = v_h * v_h;
	VERTEX.x += gust * bend;
	VERTEX.z += gust * 0.65 * bend;
}

void fragment() {
	vec3 root_c = mix(vec3(0.024, 0.062, 0.018), vec3(0.042, 0.082, 0.024), v_seed.x);
	vec3 mid_c  = mix(vec3(0.068, 0.195, 0.038), vec3(0.112, 0.245, 0.048), v_seed.y);
	vec3 tip_c  = mix(vec3(0.165, 0.325, 0.062), vec3(0.255, 0.365, 0.078), v_seed.z);
	vec3 col = mix(root_c, mid_c, smoothstep(0.0, 0.48, v_h));
	col = mix(col, tip_c, smoothstep(0.45, 1.0, v_h));
	float rib = 0.88 + 0.18 * (1.0 - abs(UV.x * 2.0 - 1.0));
	ALBEDO = col * rib;
	ROUGHNESS = mix(0.82, 0.50, v_h);
	SPECULAR = 0.24;
	AO = mix(0.45, 1.0, smoothstep(0.0, 0.42, v_h));
	BACKLIGHT = tip_c * (0.55 * v_h + 0.12);
}
"""
		var gmat := ShaderMaterial.new()
		gmat.shader = gsh

		var grass_grp := Node3D.new()
		grass_grp.name = "HyperjungleGrassSward"
		flora_root.add_child(grass_grp)

		var g_cell: float = 180.0
		var g_buckets: Dictionary = {}
		for i_g: int in range(grass_xfs.size()):
			var gxf: Transform3D = grass_xfs[i_g]
			var gk := Vector2i(int(floorf(gxf.origin.x / g_cell)), int(floorf(gxf.origin.z / g_cell)))
			if not g_buckets.has(gk):
				g_buckets[gk] = []
			(g_buckets[gk] as Array).append(i_g)

		for gk_v: Variant in g_buckets.keys():
			var gk: Vector2i = gk_v as Vector2i
			var idxs: Array = g_buckets[gk]
			var gmm := MultiMesh.new()
			gmm.transform_format = MultiMesh.TRANSFORM_3D
			gmm.use_custom_data = true
			gmm.mesh = blade_mesh
			gmm.instance_count = idxs.size()
			for li_g: int in range(idxs.size()):
				var src_i: int = int(idxs[li_g])
				gmm.set_instance_transform(li_g, grass_xfs[src_i])
				gmm.set_instance_custom_data(li_g, grass_cols[src_i])
			var gmmi := MultiMeshInstance3D.new()
			gmmi.name = ("GrassSector_%d_%d" % [gk.x, gk.y]).validate_node_name()
			gmmi.multimesh = gmm
			gmmi.material_override = gmat
			gmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gmmi.visibility_range_end = 260.0
			grass_grp.add_child(gmmi)
		stats["grass_clumps"] = grass_xfs.size()


static func _emit_sector_flora_mm(
	parent: Node3D,
	grp_name: String,
	mesh_res: Mesh,
	mat_res: Material,
	xfs: Array[Transform3D],
	cell_m: float,
	vis_end: float
) -> void:
	if xfs.is_empty():
		return
	var grp := Node3D.new()
	grp.name = grp_name
	parent.add_child(grp)
	var buckets: Dictionary = {}
	for xf: Transform3D in xfs:
		var ck := Vector2i(int(floorf(xf.origin.x / cell_m)), int(floorf(xf.origin.z / cell_m)))
		if not buckets.has(ck):
			buckets[ck] = []
		(buckets[ck] as Array).append(xf)
	for ck_v: Variant in buckets.keys():
		var ck: Vector2i = ck_v as Vector2i
		var sub_xfs: Array = buckets[ck]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_res
		mm.instance_count = sub_xfs.size()
		for i: int in range(sub_xfs.size()):
			mm.set_instance_transform(i, sub_xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("%s_%d_%d" % [grp_name, ck.x, ck.y]).validate_node_name()
		mmi.multimesh = mm
		mmi.material_override = mat_res
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		grp.add_child(mmi)


static func _build_glow_mushroom_cluster_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = [
		[Vector3(0.0, 0.52, 0.0), 0.36, 0.55],
		[Vector3(0.32, 0.34, 0.18), 0.24, 0.36],
		[Vector3(-0.26, 0.28, -0.20), 0.20, 0.30],
	]
	for cp_v: Variant in caps:
		var cp: Array = cp_v
		var top: Vector3 = cp[0]
		var r: float = float(cp[1])
		var h: float = float(cp[2])
		_add_oriented_box_mesh(st, Vector3(top.x, h * 0.45, top.z), Vector3.UP, Vector3.RIGHT, h * 0.9, r * 0.28, r * 0.28)
		var segs: int = 8
		for si: int in range(segs):
			var a0: float = float(si) / float(segs) * TAU
			var a1: float = float(si + 1) / float(segs) * TAU
			var apex := top + Vector3(0.0, r * 0.42, 0.0)
			var b0 := top + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
			var b1 := top + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
			_emit_tri_outward(st, apex, Vector3.UP, Vector2(0.5, 0.0), b0, (b0 - top).normalized(), Vector2(0.0, 1.0), b1, (b1 - top).normalized(), Vector2(1.0, 1.0), Vector3.UP)
	return st.commit()


static func _build_grass_clump_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# 14-blade 3D rainforest sedge & grass tussock (6 tall inner blades + 8 gracefully arching outer sedge blades)
	for bi: int in range(14):
		var is_outer: bool = bi >= 6
		var ring_n: int = 8 if is_outer else 6
		var ring_i: int = (bi - 6) if is_outer else bi
		var ang: float = float(ring_i) / float(ring_n) * TAU + (0.41 if is_outer else 0.13) + float(bi % 3) * 0.09
		var fwd := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-fwd.z, 0.0, fwd.x)
		var off: Vector3 = fwd * (0.30 if is_outer else 0.10)
		var h_max: float = (0.64 + 0.18 * float(bi % 3)) if is_outer else (0.84 + 0.22 * float(bi % 3))
		var arch_out: float = 0.56 if is_outer else 0.24
		var w0: float = 0.108 if is_outer else 0.088
		for seg: int in range(3):
			var v0: float = float(seg) / 3.0
			var v1: float = float(seg + 1) / 3.0
			var y0_b: float = (v0 - 0.15 * v0 * v0) * h_max
			var y1_b: float = (v1 - 0.15 * v1 * v1) * h_max
			var p0_c: Vector3 = off + fwd * (v0 * v0 * arch_out) + Vector3(0.0, y0_b, 0.0)
			var p1_c: Vector3 = off + fwd * (v1 * v1 * arch_out) + Vector3(0.0, y1_b, 0.0)
			var hw0: float = w0 * (1.0 - v0 * 0.80)
			var hw1: float = w0 * (1.0 - v1 * 0.90)
			var nm: Vector3 = (-fwd * 0.45 + Vector3(0.0, 0.89, 0.0)).normalized()
			_emit_quad_outward(
				st,
				p0_c - side * hw0, nm, Vector2(0.0, v0),
				p0_c + side * hw0, nm, Vector2(1.0, v0),
				p1_c + side * hw1, nm, Vector2(1.0, v1),
				p1_c - side * hw1, nm, Vector2(0.0, v1)
			)
	return st.commit()
