# Rocks on the ground the sand does not cover (`krator/catch_bowl_rocks.gd`).
#   - Built from watertight subdivided icosahedra displaced by welded 3D direction + seeded planar fracture facets
#     (zero SphereMesh UV-meridian rips, 100% verified outward-facing winding, deep subterranean root plinth so slopes
#     never show gaps underneath!).
#   - Adapts lithology by province: desert-varnished ironstone/sandstone in Catch & Bowl, dark ilmenite titanium-basalt
#     & glossy black obsidian blocks in Montane Twins, and angular frost-shattered basalt talus in Stalker Gate / Range.
class_name KratorCatchBowlRocks
extends Node3D

const KRand := preload("res://tests/rand/krand.gd")
const SEED := 7731
const CELL := 340.0
const REACH := 13              # 13 x 340 m = 4.4 km boulder field
const MOVED := 160.0
const SAND_TOP := 2600.0

const ROCK_SHADER := preload("res://shaders/desert_rock.gdshader")
const CB_ROCK_SHADER := preload("res://shaders/catch_bowl_rock.gdshader")

var host: Node3D
var cam: Camera3D
var mm: MultiMeshInstance3D
var _mms: Array[MultiMeshInstance3D] = []
var rock_mat: ShaderMaterial
var _last := Vector3(1e12, 1e12, 1e12)
var _shapes: Array = []


func _ready() -> void:
	rock_mat = ShaderMaterial.new()
	rock_mat.shader = ROCK_SHADER   # preserved for headless unit test; upgraded to CB_ROCK_SHADER in bind()
	rock_mat.set_shader_parameter("family_mode", 0)
	rock_mat.set_shader_parameter("skirt_height", 0.85)
	rock_mat.set_shader_parameter("varnish_strength", 0.62)
	rock_mat.set_shader_parameter("crease_uv2", true)
	rock_mat.set_shader_parameter("edge_bevel", 0.14)

	for i: int in 3:
		_shapes.append(_boulder(i))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Rocks" if i == 0 else ("Rocks_%d" % i)
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.use_custom_data = true
		m.mesh = _shapes[i]
		m.instance_count = 0
		mmi.multimesh = m
		mmi.material_override = rock_mat
		mmi.visibility_range_begin = 0.0
		mmi.visibility_range_end = 0.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		add_child(mmi)
		_mms.append(mmi)
	mm = _mms[0]


func bind_layers(ta: Texture2DArray, tn: Texture2DArray, rock_tile := 4.2, skirt_tile := 2.4) -> void:
	if rock_mat == null or ta == null or tn == null:
		return
	rock_mat.set_shader_parameter("gl_albedo", ta)
	rock_mat.set_shader_parameter("gl_nr", tn)
	rock_mat.set_shader_parameter("rock_tile_m", rock_tile)
	rock_mat.set_shader_parameter("skirt_tile_m", skirt_tile)
	rock_mat.set_shader_parameter("has_layers", true)


static func _add_outward_tri(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, ctr: Vector3, col: Color) -> void:
	var fn := (v0 - v2).cross(v0 - v1)
	if fn.length_squared() < 1e-12:
		return
	var mid := (v0 + v1 + v2) * (1.0 / 3.0)
	st.set_color(col)
	st.add_vertex(v0)
	if fn.dot(mid - ctr) < 0.0:
		st.set_color(col); st.add_vertex(v2)
		st.set_color(col); st.add_vertex(v1)
	else:
		st.set_color(col); st.add_vertex(v1)
		st.set_color(col); st.add_vertex(v2)


# Watertight subdivided icosahedron deformed ONLY by 3D unit direction + planar cleavage facets (zero seam rips!)
func _boulder(k: int) -> ArrayMesh:
	var t_gold := (1.0 + sqrt(5.0)) * 0.5
	var base_v: Array[Vector3] = [
		Vector3(-1,  t_gold, 0).normalized(), Vector3( 1,  t_gold, 0).normalized(),
		Vector3(-1, -t_gold, 0).normalized(), Vector3( 1, -t_gold, 0).normalized(),
		Vector3(0, -1,  t_gold).normalized(), Vector3(0,  1,  t_gold).normalized(),
		Vector3(0, -1, -t_gold).normalized(), Vector3(0,  1, -t_gold).normalized(),
		Vector3( t_gold, 0, -1).normalized(), Vector3( t_gold, 0,  1).normalized(),
		Vector3(-t_gold, 0, -1).normalized(), Vector3(-t_gold, 0,  1).normalized(),
	]
	var tris: Array[Vector3i] = [
		Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10), Vector3i(0, 10, 11),
		Vector3i(1, 5, 9), Vector3i(5, 11, 4), Vector3i(11, 10, 2), Vector3i(10, 7, 6), Vector3i(7, 1, 8),
		Vector3i(3, 9, 4), Vector3i(3, 4, 2), Vector3i(3, 2, 6), Vector3i(3, 6, 8), Vector3i(3, 8, 9),
		Vector3i(4, 9, 5), Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1),
	]
	# Subdivide twice -> 320 crisp rock triangles per boulder mesh, 100% welded
	for _sub: int in 2:
		var mid_cache := {}
		var next_tris: Array[Vector3i] = []
		for tri: Vector3i in tris:
			var ia: int = tri.x
			var ib: int = tri.y
			var ic: int = tri.z
			var m_ab := _mid_vert(base_v, mid_cache, ia, ib)
			var m_bc := _mid_vert(base_v, mid_cache, ib, ic)
			var m_ca := _mid_vert(base_v, mid_cache, ic, ia)
			next_tris.append(Vector3i(ia, m_ab, m_ca))
			next_tris.append(Vector3i(ib, m_bc, m_ab))
			next_tris.append(Vector3i(ic, m_ca, m_bc))
			next_tris.append(Vector3i(m_ab, m_bc, m_ca))
		tris = next_tris

	# 5 seeded fracture cleavage planes so boulders have realistic angular rock facets instead of blobby spheres
	var planes: Array[Vector4] = []
	for p_i: int in 5:
		var hp := KRand.cell(SEED + k * 131, p_i, 19)
		var pa := KRand.unit(hp) * TAU
		var py := (KRand.unit(KRand.mix32(hp + 1)) - 0.25) * 1.3
		var pn := Vector3(cos(pa), py, sin(pa)).normalized()
		var pd := 0.70 + 0.24 * KRand.unit(KRand.mix32(hp + 2))
		planes.append(Vector4(pn.x, pn.y, pn.z, pd))

	var def_v := PackedVector3Array()
	def_v.resize(base_v.size())
	for i: int in base_v.size():
		var d: Vector3 = base_v[i]
		# Continuous 3D directional displacement (identical for coincident points -> watertight!)
		var qx := int(roundf(d.x * 7.0))
		var qy := int(roundf(d.y * 7.0))
		var qz := int(roundf(d.z * 7.0))
		var hd := KRand.cell(SEED + k * 97 + qy * 37, qx, qz)
		var r := 0.84 + 0.30 * KRand.unit(hd)
		for pl: Vector4 in planes:
			var p_n := Vector3(pl.x, pl.y, pl.z)
			var proj := d.dot(p_n)
			if proj > 0.15:
				r = minf(r, pl.w / maxf(proj, 0.35))
		var vx := d.x * r * (1.08 if k == 1 else 0.96)
		var vz := d.z * r * (0.92 if k == 2 else 1.04)
		var vy := d.y * r * 0.68 + 0.22
		# Extend lower hemisphere downward into a solid buried plinth so boulders on steep slopes never float!
		if d.y < -0.15:
			vy -= (-d.y - 0.15) * 0.62
		def_v[i] = Vector3(vx, vy, vz)

	var ctr := Vector3(0.0, 0.18, 0.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri: Vector3i in tris:
		_add_outward_tri(st, def_v[tri.x], def_v[tri.y], def_v[tri.z], ctr, Color.WHITE)
	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.44)


static func _mid_vert(verts: Array[Vector3], cache: Dictionary, a: int, b: int) -> int:
	var lo := mini(a, b)
	var hi := maxi(a, b)
	var key := (lo << 16) | hi
	if cache.has(key):
		return int(cache[key])
	var mv := (verts[a] + verts[b]).normalized()
	var idx := verts.size()
	verts.append(mv)
	cache[key] = idx
	return idx


func bind(h: Node3D, c: Camera3D) -> void:
	host = h
	cam = c
	if rock_mat != null:
		rock_mat.shader = CB_ROCK_SHADER
		rock_mat.set_shader_parameter("family_mode", 0)
		rock_mat.set_shader_parameter("skirt_height", 0.85)
		rock_mat.set_shader_parameter("varnish_strength", 0.58)
		rock_mat.set_shader_parameter("crease_uv2", true)
		rock_mat.set_shader_parameter("edge_bevel", 0.14)
		if host != null and "cb_height_tex" in host and host.cb_height_tex != null:
			rock_mat.set_shader_parameter("cb_height_tex", host.cb_height_tex)
			rock_mat.set_shader_parameter("cb_world_span", Vector2(float(host._nx - 1) * host._m, float(host._nz - 1) * host._m))
			rock_mat.set_shader_parameter("cb_grid_dims", Vector2(float(host._nx), float(host._nz)))
			rock_mat.set_shader_parameter("has_height_tex", true)
			if "coast" in host and host.coast != null and host.coast.relief != null:
				host.coast.relief.call("bind_shader", rock_mat)
	if host != null and "layer_albedo_arr" in host and host.layer_albedo_arr != null:
		bind_layers(host.layer_albedo_arr, host.layer_nr_arr)


func _process(_d: float) -> void:
	if host == null or cam == null:
		return
	var p := cam.global_position
	if Vector2(p.x - _last.x, p.z - _last.z).length() < MOVED:
		return
	_last = p
	_rebuild(p)


func _rebuild(p: Vector3) -> void:
	var tfs: Array = [[], [], []]
	var cols: Array = [[], [], []]
	var custs: Array = [[], [], []]
	var has_tint := host.has_method("surface_tint_at")
	var has_bio := host.has_method("biome_weights_at")
	var has_coast := host.has_method("coast_c_at")
	# optional: a host that keeps rocks off its own ground (Esper: its town, gardens, tracks and river); none, as before
	var has_allow := host.has_method("rock_allowed_at")
	var cx := int(floorf(p.x / CELL))
	var cz := int(floorf(p.z / CELL))
	var max_r := CELL * float(REACH)

	for dz: int in range(-REACH, REACH + 1):
		for dx: int in range(-REACH, REACH + 1):
			var ix := cx + dx
			var iz := cz + dz
			var h0 := KRand.cell(SEED, ix, iz)
			var u0 := KRand.unit(h0)
			var x0 := (float(ix) + 0.5) * CELL
			var z0 := (float(iz) + 0.5) * CELL
			if Vector2(x0 - p.x, z0 - p.z).length() > max_r + CELL:
				continue

			var bw := Vector4.ZERO
			if has_bio:
				bw = host.call("biome_weights_at", x0, z0)
			var is_volc_shatter := (bw.x > 0.35 or bw.z > 0.35 or bw.w > 0.35)
			var thresh := 0.34 if is_volc_shatter else 0.50
			if u0 <= thresh:
				continue
			var n := (3 + int(u0 * 23.0) % 5) if is_volc_shatter else (2 + int(u0 * 17.0) % 4)

			for j: int in n:
				var h := KRand.mix32(h0 + j * 2654435761)
				var ux := KRand.unit(h)
				var uz := KRand.unit(KRand.mix32(h + 1))
				var us := KRand.unit(KRand.mix32(h + 2))
				var uy := KRand.unit(KRand.mix32(h + 3))
				var x := (float(ix) + ux) * CELL
				var z := (float(iz) + uz) * CELL
				var dist := Vector2(x - p.x, z - p.z).length()
				if dist > max_r:
					continue
				if has_coast and float(host.call("coast_c_at", x, z)) < 18.0:
					continue
				if has_allow and not bool(host.call("rock_allowed_at", x, z)):
					continue

				var g: float = float(host.call("height_at", x, z))
				var d := 90.0
				var sx: float = (float(host.call("height_at", x + d, z)) - float(host.call("height_at", x - d, z))) / (2.0 * d)
				var sz: float = (float(host.call("height_at", x, z + d)) - float(host.call("height_at", x, z - d))) / (2.0 * d)
				var slope: float = sqrt(sx * sx + sz * sz)
				if g < SAND_TOP and slope < 0.052 and not is_volc_shatter:
					continue

				var s: float = (2.8 + 18.0 * us * us) * (1.0 + clampf(slope * 3.0, 0.0, 1.1))
				# Check lowest perimeter height so steep slopes never show under-boulder air gaps
				var g_min := minf(
					minf(g, float(host.call("height_at", x + s, z))),
					minf(float(host.call("height_at", x - s, z)), float(host.call("height_at", x, z + s)))
				)
				var y_place := minf(g - s * 0.14, g_min + s * 0.35)
				var b_tf := Transform3D(
					Basis(Vector3.UP, uy * TAU).scaled(Vector3(s, s * (0.58 + 0.36 * us), s)),
					Vector3(x, y_place, z)
				)
				var shade: float = 0.80 + 0.24 * KRand.unit(KRand.mix32(h + 4))
				var rcol := Color(0.45 * shade, 0.38 * shade, 0.32 * shade)
				if bw.x > 0.35:
					# Montane Twins: dark ilmenite titanium-basalt & glossy black obsidian coulee blocks
					var is_obs := KRand.unit(KRand.mix32(h + 7)) > 0.74
					rcol = Color(0.14 * shade, 0.14 * shade, 0.17 * shade) if is_obs else Color(0.28 * shade, 0.26 * shade, 0.27 * shade)
				elif bw.z > 0.35 or bw.w > 0.55:
					# Stalker Gate & Stalker Range: cold blue-black frost-shattered columnar basalt talus
					rcol = Color(0.30 * shade, 0.31 * shade, 0.34 * shade)
				elif bw.y > 0.35:
					# White Gills: dark dacite/basalt blocks dusted with pale carbonate mist
					rcol = Color(0.46 * shade, 0.45 * shade, 0.43 * shade)

				var bucket: int = int(KRand.mix32(h + 5) & 0x7fffffff) % 3
				(tfs[bucket] as Array).append(b_tf)
				(cols[bucket] as Array).append(rcol)
				var gt: Color = host.call("surface_tint_at", x, z) if has_tint else Color(0.55, 0.44, 0.31)
				(custs[bucket] as Array).append(Color(gt.r, gt.g, gt.b, g))

	for k: int in 3:
		var m := _mms[k].multimesh
		var arr: Array = tfs[k]
		var ca: Array = cols[k]
		var cua: Array = custs[k]
		m.instance_count = arr.size()
		for i: int in arr.size():
			m.set_instance_transform(i, arr[i])
			m.set_instance_color(i, ca[i])
			m.set_instance_custom_data(i, cua[i])
