extends RefCounted
## Continuous Triplanar PBR Heightfield, SE `-85 m` Fault-Graben Escape Trench, Lost-City `pH 11.4`
## `brucitestack` Hydrothermal Chimneys, Emissive `frost-coral` Ledges, `Tealcoppice` Terraces &
## `+48..+125.4 m` *Araucaria*/*Agathis* Refuge Forest Crown for Deep-Ward (`px [148, 492]`).

const CROWN_PEAK_XZ: Vector2 = Vector2(-285.0, -35.0)
const CROWN_PEAK_Y: float = 125.4
const TRIMLINE_Y: float = 48.0
const PROU_TORRE_XZ: Vector2 = Vector2(58.0, -168.0)

var mat_lib: RefCounted = null
var ocean_mesh: MeshInstance3D = null
var vent_positions: Array[Vector3] = []
var frost_coral_positions: Array[Vector3] = []

var stats: Dictionary = {
	"terrain_tris": 0,
	"brucite_chimneys": 0,
	"frost_coral_ledges": 0,
	"refuge_trees": 0,
	"mangrove_clusters": 0,
	"tealcoppice_rows": 0,
}


static func _hash2(ix: int, iz: int) -> float:
	var h: int = (ix * 374761393 + iz * 668265263) ^ 0x5BF03635
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0x7FFFFF) / float(0x7FFFFF)


static func _vnoise(x: float, z: float) -> float:
	var ix: int = int(floorf(x))
	var iz: int = int(floorf(z))
	var fx: float = x - float(ix)
	var fz: float = z - float(iz)
	var ux: float = fx * fx * (3.0 - 2.0 * fx)
	var uz: float = fz * fz * (3.0 - 2.0 * fz)
	var a: float = _hash2(ix, iz)
	var b: float = _hash2(ix + 1, iz)
	var c: float = _hash2(ix, iz + 1)
	var d: float = _hash2(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _fbm(x: float, z: float) -> float:
	var v: float = 0.0
	var amp: float = 0.5
	var px: float = x
	var pz: float = z
	for _i: int in range(4):
		v += amp * _vnoise(px, pz)
		px = px * 2.03 + 17.3
		pz = pz * 2.03 + 31.1
		amp *= 0.5
	return v


static func _smooth01(a: float, b: float, x: float) -> float:
	var t: float = clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Exact analytical bathymetry + skerry topography at Deep-Ward (`px [148, 492]`):
## - Western Shield (`x < -140 m` rising past `+48 m` trimline to `+125.4 m` at `(-285, -35)`).
## - S2 Laterite Terraces (`+14..+38 m` across `x in [-192, -124]`).
## - S1 Cyclopean Nephrite Mooring Ledge (`+3.2 m` at `x in [-112, -72], z in [-32, +24]`) &
##   Shallow Hull-Scrape Spit (`-1.85..+1.9 m` at `x in [-102, -56], z in [-118, -42]`).
## - Inner Lee Roadstead (`-3.5..-5.5 m` calm floor across `x in [-62, +104], z in [-135, +105]`).
## - NE Shoal Rib (`+2.6 m` at `(58, -168)` for S3 `Prou-Torre` + low-tide basalt causeway).
## - SE Fault-Graben Escape Trench (`-6 m` lip at `x ~ +118 m` plunging to `-85.0 m` floor across `x >= +158 m`).
static func height_at(x: float, z: float) -> float:
	var rough: float = (_fbm(x * 0.018, z * 0.018) - 0.5) * 2.2
	var detail: float = (_vnoise(x * 0.065, z * 0.065) - 0.5) * 0.55

	# Base sheltered Inner Lee Roadstead floor (-4.6 m, safely inside -3.5..-5.5 m)
	var h: float = -4.60 + rough * 0.32 + detail * 0.18

	# 1. Western High Refuge Skerry Shield (`x < -66 m` rising to `+125.4 m` at `(-285, -35)`)
	if x < -52.0:
		# Shore rise onto S1 (+3.2 m bench)
		var w_s1: float = _smooth01(-64.0, -76.0, x) * (1.0 - _smooth01(145.0, 220.0, absf(z + 10.0)))
		h = lerpf(h, 3.35 + detail * 0.25, w_s1)

		# S2 Sacrificial Tealcoppice Mid-Benches (+16.5 m and +29.5 m across x in [-192, -118])
		var w_t1: float = _smooth01(-112.0, -128.0, x) * (1.0 - _smooth01(115.0, 185.0, absf(z + 15.0)))
		h = maxf(h, lerpf(-4.6, 17.2 + rough * 0.45, w_t1))

		var w_t2: float = _smooth01(-150.0, -166.0, x) * (1.0 - _smooth01(120.0, 195.0, absf(z + 18.0)))
		h = maxf(h, lerpf(-4.6, 30.4 + rough * 0.55, w_t2))

		# S3 High Ultramafic Sea-Cliff & +48..+125.4 m Refuge Crown centered at (-285, -35)
		var dx_c: float = (x - CROWN_PEAK_XZ.x) / 142.0
		var dz_c: float = (z - CROWN_PEAK_XZ.y) / 215.0
		var r2_c: float = dx_c * dx_c + dz_c * dz_c
		if r2_c < 1.85:
			var dome: float = clampf(1.0 - r2_c * 0.62, 0.0, 1.0)
			var crown_h: float = -6.0 + (CROWN_PEAK_Y + 6.0) * pow(dome, 1.38) + rough * 1.15 * (1.0 - exp(-r2_c * 6.0))
			# Crisp exact peak cap at +125.4 m around (-285, -35)
			var peak_flat: float = exp(-r2_c * 18.0)
			crown_h = lerpf(crown_h, CROWN_PEAK_Y, peak_flat)
			var shield_gate: float = _smooth01(-174.0, -204.0, x)
			h = maxf(h, lerpf(h, crown_h, shield_gate))

	# 2. Exact Flat S1 Cyclopean Nephrite Mooring Quay (`x in [-112, -72]`, `z in [-32, +24]` -> `y = +3.20 m`)
	var q_mask: float = (1.0 - _smooth01(20.0, 26.0, absf(x - (-92.0)))) * (1.0 - _smooth01(28.0, 35.0, absf(z - (-4.0))))
	if q_mask > 0.001:
		h = lerpf(h, 3.20, q_mask)

	# 3. S1 Shallow Hull-Scrape Sand/Shingle Spit (`x in [-102, -54]`, `z in [-118, -44]` -> `-1.85..+1.90 m`)
	var sp_z: float = (1.0 - _smooth01(34.0, 42.0, absf(z - (-80.0))))
	var sp_x: float = (1.0 - _smooth01(24.0, 30.0, absf(x - (-78.0))))
	var sp_mask: float = sp_z * sp_x
	if sp_mask > 0.001:
		var u_spit: float = clampf((x - (-100.0)) / 44.0, 0.0, 1.0)
		var spit_y: float = lerpf(2.05, -1.85, u_spit)
		h = lerpf(h, spit_y, sp_mask * 0.92)

	# 4. S3 NE Columnar-Basalt Shoal Rib (`Prou-Torre` site at `(58, -168)` + walkable basalt causeway from `(-80, -110)`)
	var d_pt: float = Vector2(x - PROU_TORRE_XZ.x, z - PROU_TORRE_XZ.y).length()
	if d_pt < 38.0:
		var pt_m: float = 1.0 - _smooth01(14.0, 36.0, d_pt)
		h = maxf(h, lerpf(-4.2, 2.65, pt_m))
	# Basalt shoal causeway segment from (-78, -108) to (58, -168)
	var pa: Vector2 = Vector2(-78.0, -108.0)
	var pb: Vector2 = PROU_TORRE_XZ
	var ab: Vector2 = pb - pa
	var t_cw: float = clampf((Vector2(x, z) - pa).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var proj_cw: Vector2 = pa + ab * t_cw
	var dist_cw: float = Vector2(x, z).distance_to(proj_cw)
	if dist_cw < 14.0:
		var cw_m: float = 1.0 - _smooth01(3.2, 13.5, dist_cw)
		h = maxf(h, lerpf(-4.2, 2.25, cw_m))

	# 5. SE Fault-Graben Escape Trench (`-6 m` lip along `x + 0.22*z = 122 m`, plunging steeply to `-85.0 m` floor!)
	var fault_u: float = x + z * 0.22 + sin(z * 0.024) * 5.5
	if fault_u > 106.0:
		var lip_drop: float = _smooth01(106.0, 122.0, fault_u)
		var wall_drop: float = _smooth01(122.0, 158.0, fault_u)
		var trench_y: float = lerpf(-5.8, -85.0, wall_drop) + rough * 0.65 * wall_drop
		trench_y = clampf(trench_y, -87.5, -5.5)
		var t_blend: float = clampf(lip_drop, 0.0, 1.0) * (1.0 - _smooth01(240.0, 310.0, absf(z - 35.0)))
		h = lerpf(h, trench_y, t_blend)

	# Far eastern & southern open sound bathymetry beyond roadstead
	var far_sea: float = _smooth01(320.0, 620.0, maxf(x, z - 80.0))
	h = lerpf(h, -62.0 + rough * 1.4, far_sea)

	return h


static func normal_at(x: float, z: float) -> Vector3:
	var e: float = 1.25
	var hL: float = height_at(x - e, z)
	var hR: float = height_at(x + e, z)
	var hD: float = height_at(x, z - e)
	var hU: float = height_at(x, z + e)
	return Vector3(hL - hR, 2.0 * e, hD - hU).normalized()


func build(terrain_root: Node3D, water_root: Node3D, flora_root: Node3D, p_mats: RefCounted) -> void:
	mat_lib = p_mats
	_build_heightfield_meshes(terrain_root)
	_build_ocean_surface(water_root)
	_build_brucite_chimneys_and_frost_coral(terrain_root)
	_build_drownlands_flora(flora_root)


func update_tide_level(tide_y: float, drill_surge: float = 0.0) -> void:
	if ocean_mesh != null:
		ocean_mesh.position.y = tide_y
	var tmat: ShaderMaterial = mat_lib.get("terrain_mat") as ShaderMaterial
	if tmat != null:
		tmat.set_shader_parameter("tide_y", tide_y)
	var omat: ShaderMaterial = mat_lib.get("ocean_mat") as ShaderMaterial
	if omat != null:
		omat.set_shader_parameter("tide_y", tide_y)
		omat.set_shader_parameter("drill_surge", drill_surge)


func _build_heightfield_meshes(terrain_root: Node3D) -> void:
	var tmat: Material = mat_lib.call("get_mat", "terrain") as Material

	# 1. High-resolution Walkable & Diveable Near Grid (`[-390..+360, -300..+300]`, `3.0 m` step) with physics collider!
	var near_mi: MeshInstance3D = _make_grid_patch(-390.0, 360.0, -300.0, 300.0, 3.0, tmat, true)
	near_mi.name = "DeepWardTerrainNear"
	terrain_root.add_child(near_mi)

	# 2. Seamless Outer Horizon Ring Patches (`±1,800 m`, `24.0 m` step, visual skirt)
	var ring_boxes: Array[Array] = [
		[-1800.0, -390.0, -1800.0, 1800.0],
		[360.0, 1800.0, -1800.0, 1800.0],
		[-390.0, 360.0, -1800.0, -300.0],
		[-390.0, 360.0, 300.0, 1800.0],
	]
	for idx: int in range(ring_boxes.size()):
		var b: Array = ring_boxes[idx]
		var far_mi: MeshInstance3D = _make_grid_patch(float(b[0]), float(b[1]), float(b[2]), float(b[3]), 24.0, tmat, false)
		far_mi.name = "DeepWardTerrainFar_%d" % idx
		terrain_root.add_child(far_mi)


func _make_grid_patch(x0: float, x1: float, z0: float, z1: float, step_m: float, mat: Material, with_collider: bool) -> MeshInstance3D:
	var nx: int = maxi(2, int(roundf((x1 - x0) / step_m)))
	var nz: int = maxi(2, int(roundf((z1 - z0) / step_m)))
	var v_cnt: int = (nx + 1) * (nz + 1)

	var verts: PackedVector3Array = PackedVector3Array()
	var nrms: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	verts.resize(v_cnt)
	nrms.resize(v_cnt)
	uvs.resize(v_cnt)

	var vi: int = 0
	for iz: int in range(nz + 1):
		var z: float = lerpf(z0, z1, float(iz) / float(nz))
		for ix: int in range(nx + 1):
			var x: float = lerpf(x0, x1, float(ix) / float(nx))
			var y: float = height_at(x, z)
			verts[vi] = Vector3(x, y, z)
			nrms[vi] = normal_at(x, z)
			uvs[vi] = Vector2(x * 0.25, z * 0.25)
			vi += 1

	var indices: PackedInt32Array = PackedInt32Array()
	indices.resize(nx * nz * 6)
	var ii: int = 0
	var stride: int = nx + 1
	for iz2: int in range(nz):
		for ix2: int in range(nx):
			var i00: int = iz2 * stride + ix2
			var i10: int = i00 + 1
			var i01: int = i00 + stride
			var i11: int = i01 + 1
			# Clockwise outward (+Y) winding in Godot 4 Vulkan!
			indices[ii] = i00
			indices[ii + 1] = i10
			indices[ii + 2] = i11
			indices[ii + 3] = i00
			indices[ii + 4] = i11
			indices[ii + 5] = i01
			ii += 6

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = nrms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var am: ArrayMesh = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	am.surface_set_material(0, mat)

	stats["terrain_tris"] = int(stats["terrain_tris"]) + nx * nz * 2

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	if with_collider:
		var sb: StaticBody3D = StaticBody3D.new()
		sb.name = "TerrainStaticBody"
		var cs: CollisionShape3D = CollisionShape3D.new()
		var shape: ConcavePolygonShape3D = am.create_trimesh_shape()
		shape.backface_collision = true
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)

	return mi


func _build_ocean_surface(water_root: Node3D) -> void:
	var omat: Material = mat_lib.call("get_mat", "ocean") as Material
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(3600.0, 3600.0)
	pm.subdivide_width = 160
	pm.subdivide_depth = 160
	pm.material = omat

	ocean_mesh = MeshInstance3D.new()
	ocean_mesh.name = "TidalOceanSurface"
	ocean_mesh.mesh = pm
	ocean_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(ocean_mesh)


## Builds `18×` Lost-City `pH 11.4` white carbonate `brucitestack` hydrothermal chimneys (`-28..-85 m`)
## with rising warm bubble/shimmer columns + `28×` glowing cyan-teal `frost-coral` ledges (`-24..-78 m`)
## along the faulted coal-measure / serpentinite trench grotto!
func _build_brucite_chimneys_and_frost_coral(terrain_root: Node3D) -> void:
	var grotto_root: Node3D = Node3D.new()
	grotto_root.name = "BruciteTrenchGrotto"
	terrain_root.add_child(grotto_root)

	var bruc_mat: Material = mat_lib.call("get_mat", "brucite_chimney") as Material
	var crown_mat: Material = mat_lib.call("get_mat", "brucite_vent_crown") as Material
	var shimmer_mat: Material = mat_lib.call("get_mat", "vent_shimmer") as Material
	var coral_mat: Material = mat_lib.call("get_mat", "frost_coral") as Material
	var coal_mat: Material = mat_lib.call("get_mat", "coal_strata") as Material

	vent_positions.clear()
	frost_coral_positions.clear()

	# Hero cluster right beside the Diving Bell target (`(158, -52, 12)`) + full trench line!
	var chimney_xz: Array[Vector2] = [
		Vector2(166.0, 8.0),
		Vector2(169.0, 18.0),
		Vector2(152.0, 22.0),
		Vector2(175.0, 4.0),
		Vector2(162.0, -4.0),
		Vector2(180.0, 26.0),
		Vector2(156.0, 34.0),
		Vector2(172.0, -16.0),
		Vector2(188.0, 12.0),
		Vector2(164.0, 46.0),
		Vector2(184.0, -24.0),
		Vector2(194.0, 36.0),
		Vector2(148.0, -10.0),
		Vector2(176.0, 56.0),
		Vector2(198.0, -6.0),
		Vector2(158.0, -32.0),
		Vector2(190.0, 50.0),
		Vector2(168.0, 68.0),
	]

	for i: int in range(chimney_xz.size()):
		var xz: Vector2 = chimney_xz[i]
		var by: float = height_at(xz.x, xz.y)
		# Hero chimneys near the diving bell reach up to y = -46..-50 m so divers & bell crew inspect them eye-to-eye!
		var h_tot: float = 24.0 - float(i % 4) * 3.2 if i < 6 else (9.5 + float((i * 5) % 9) * 1.4)
		var r_base: float = 1.45 + float(i % 3) * 0.38

		var stack_node: Node3D = Node3D.new()
		stack_node.name = "BruciteChimney_%02d" % i
		stack_node.position = Vector3(xz.x, by - 0.6, xz.y)
		grotto_root.add_child(stack_node)

		# Fluted 3-tier Lost-City carbonate/aragonite pagoda-spire chimney + parasitic side spires
		var cur_y: float = 0.0
		for tier_k: int in range(3):
			var seg_h: float = h_tot * (0.42 if tier_k == 0 else (0.34 if tier_k == 1 else 0.24))
			var rb: float = r_base * pow(0.72, float(tier_k))
			var rt: float = rb * 0.68
			var cyl: CylinderMesh = CylinderMesh.new()
			cyl.bottom_radius = rb
			cyl.top_radius = rt
			cyl.height = seg_h
			cyl.radial_segments = 12
			var m_seg: MeshInstance3D = MeshInstance3D.new()
			m_seg.mesh = cyl
			m_seg.material_override = crown_mat if tier_k == 2 else bruc_mat
			m_seg.position = Vector3(0.0, cur_y + seg_h * 0.5, 0.0)
			stack_node.add_child(m_seg)

			# Carbonate limeshelf flange collar at each tier step
			var flange: CylinderMesh = CylinderMesh.new()
			flange.bottom_radius = rt * 1.38
			flange.top_radius = rt * 1.18
			flange.height = 0.42
			flange.radial_segments = 12
			var m_fl: MeshInstance3D = MeshInstance3D.new()
			m_fl.mesh = flange
			m_fl.material_override = crown_mat
			m_fl.position = Vector3(0.0, cur_y + seg_h * 0.88, 0.0)
			stack_node.add_child(m_fl)
			cur_y += seg_h * 0.94

		# Twin parasitic side-flutes
		for side_i: int in range(2):
			var ang: float = float(i) * 1.3 + float(side_i) * 2.4
			var sub_h: float = h_tot * (0.52 + 0.14 * float(side_i))
			var scyl: CylinderMesh = CylinderMesh.new()
			scyl.bottom_radius = r_base * 0.48
			scyl.top_radius = r_base * 0.22
			scyl.height = sub_h
			scyl.radial_segments = 10
			var m_sub: MeshInstance3D = MeshInstance3D.new()
			m_sub.mesh = scyl
			m_sub.material_override = bruc_mat
			m_sub.position = Vector3(cos(ang) * r_base * 0.68, sub_h * 0.5, sin(ang) * r_base * 0.68)
			stack_node.add_child(m_sub)

		# Rising pH 11.4 warm hydrothermal shimmer & H2 micro-bubble column!
		var plume_h: float = 14.0
		var plume_cyl: CylinderMesh = CylinderMesh.new()
		plume_cyl.bottom_radius = r_base * 0.34
		plume_cyl.top_radius = r_base * 0.95
		plume_cyl.height = plume_h
		plume_cyl.radial_segments = 10
		plume_cyl.cap_top = false
		plume_cyl.cap_bottom = false
		var m_plume: MeshInstance3D = MeshInstance3D.new()
		m_plume.mesh = plume_cyl
		m_plume.material_override = shimmer_mat
		m_plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_plume.position = Vector3(0.0, cur_y + plume_h * 0.48, 0.0)
		stack_node.add_child(m_plume)

		if i < 6:
			var vl: OmniLight3D = OmniLight3D.new()
			vl.light_color = Color(0.28, 0.88, 0.95)
			vl.light_energy = 2.4
			vl.omni_range = 28.0
			vl.position = Vector3(0.0, cur_y + 1.2, 0.0)
			stack_node.add_child(vl)

		var sb_c: StaticBody3D = StaticBody3D.new()
		var cs_c: CollisionShape3D = CollisionShape3D.new()
		var col_cyl: CylinderShape3D = CylinderShape3D.new()
		col_cyl.radius = r_base * 0.85
		col_cyl.height = cur_y
		cs_c.shape = col_cyl
		cs_c.position = Vector3(0.0, cur_y * 0.5, 0.0)
		sb_c.add_child(cs_c)
		stack_node.add_child(sb_c)

		vent_positions.append(Vector3(xz.x, by + cur_y, xz.y))
		stats["brucite_chimneys"] = int(stats["brucite_chimneys"]) + 1

	# Faulted SE Coal-Measure Bench Steps + `28×` Glowing Cyan-Teal `frost-coral` Ledges (`-24..-78 m`),
	# physically grounded into the fault-scarp wall / seafloor (zero floating shelves per pitfalls.md §9!)
	for ci: int in range(28):
		var z_c: float = -34.0 + float(ci) * 4.1
		var x_c: float = 136.0 + float(ci % 5) * 4.6 - z_c * 0.16
		if ci < 8:
			# Cluster 8 lush glowing ledges along the scarp & chimney pedestals directly around the -52 m diving bell `(158, -52, 12)`!
			var ang_l: float = PI * 0.65 + float(ci) * 0.24
			x_c = 158.0 + cos(ang_l) * (9.5 + float(ci % 2) * 2.5)
			z_c = 12.0 + sin(ang_l) * 11.0
		var bed_y: float = height_at(x_c, z_c)
		var target_y: float = clampf(bed_y + 3.2 + float(ci % 4) * 2.4, -78.0, -24.0)
		var pillar_h: float = maxf(1.2, target_y - bed_y + 1.0)

		var ledge_root: Node3D = Node3D.new()
		ledge_root.name = "FrostCoralLedge_%02d" % ci
		ledge_root.position = Vector3(x_c, target_y, z_c)
		ledge_root.rotation.y = float(ci) * 0.62
		grotto_root.add_child(ledge_root)

		# Grounded coal-measure bedrock buttress column down into seafloor/scarp (zero floating blocks!)
		var pil_c: CylinderMesh = CylinderMesh.new()
		pil_c.bottom_radius = 1.85
		pil_c.top_radius = 1.45
		pil_c.height = pillar_h
		pil_c.radial_segments = 9
		var m_pil: MeshInstance3D = MeshInstance3D.new()
		m_pil.mesh = pil_c
		m_pil.material_override = coal_mat
		m_pil.position = Vector3(-0.35, -pillar_h * 0.5 + 0.1, 0.0)
		ledge_root.add_child(m_pil)

		# Branching cyan-teal bioluminescent `frost-coral` fan & plate colony
		for br: int in range(4):
			var fan_c: CylinderMesh = CylinderMesh.new()
			fan_c.bottom_radius = 0.22
			fan_c.top_radius = 0.95 + 0.25 * float(br % 2)
			fan_c.height = 0.36
			fan_c.radial_segments = 10
			var m_fan: MeshInstance3D = MeshInstance3D.new()
			m_fan.mesh = fan_c
			m_fan.material_override = coral_mat
			m_fan.position = Vector3(0.35 * float(br - 1), 0.22 + 0.28 * float(br), (float(br % 2) - 0.5) * 0.7)
			m_fan.rotation = Vector3(0.18 * float(br - 1), float(br) * 0.9, -0.14)
			ledge_root.add_child(m_fan)

		frost_coral_positions.append(Vector3(x_c, target_y, z_c))
		stats["frost_coral_ledges"] = int(stats["frost_coral_ledges"]) + 1


## Builds Drownlands ecological zonation (`biomes/drownlands/PLAN.md` §2):
## 1. `+48..+125.4 m` Un-swept *Araucaria* & *Agathis* candelabra refuge forest crown (`S3`, strictly above `+48 m` trimline!)
## 2. `+14..+38 m` Rotational teal-leafed `tealcoppice` / *Pycnandra* nickel-phytomining plots (`S2`)
## 3. `-1.2..+8 m` Amphibious `verdigrismangrove` braided prop-root trees along serpentinite coves
## 4. `< -18 m` Submarine `shoalkelp` & `ribbonseagrass` beds terminating cleanly at the trench lip!
func _build_drownlands_flora(flora_root: Node3D) -> void:
	var bark_m: Material = mat_lib.call("get_mat", "araucaria_bark") as Material
	var crown_m: Material = mat_lib.call("get_mat", "araucaria_foliage") as Material
	var mg_bark_m: Material = mat_lib.call("get_mat", "mangrove_bark") as Material
	var teal_m: Material = mat_lib.call("get_mat", "tealcoppice_foliage") as Material
	var kelp_m: Material = mat_lib.call("get_mat", "kelp_frond") as Material

	# 1. S3 High Refuge Crown Candelabra *Araucaria* & *Agathis* Grove (`y >= +48.5 m` up to `+125.4 m`)
	var crown_grp: Node3D = Node3D.new()
	crown_grp.name = "RefugeCrownAraucariaForest"
	flora_root.add_child(crown_grp)

	for ti: int in range(54):
		var ang: float = float(ti) * 2.399963
		var rad: float = 9.0 + sqrt(float(ti)) * 15.5
		var tx: float = CROWN_PEAK_XZ.x + cos(ang) * rad * 0.78
		var tz: float = CROWN_PEAK_XZ.y + sin(ang) * rad * 1.15
		# Keep lookout terrace clear right at (-280, -35)
		if Vector2(tx - (-278.0), tz - (-35.0)).length() < 9.5:
			continue
		var ty: float = height_at(tx, tz)
		if ty < TRIMLINE_Y + 1.0:
			continue
		var tree_h: float = 14.5 + float(ti % 5) * 2.8
		var tree: Node3D = Node3D.new()
		tree.position = Vector3(tx, ty - 0.35, tz)
		tree.rotation.y = ang
		crown_grp.add_child(tree)

		var trunk_msh: CylinderMesh = CylinderMesh.new()
		trunk_msh.bottom_radius = 0.58
		trunk_msh.top_radius = 0.28
		trunk_msh.height = tree_h
		trunk_msh.radial_segments = 8
		var mi_tr: MeshInstance3D = MeshInstance3D.new()
		mi_tr.mesh = trunk_msh
		mi_tr.material_override = bark_m
		mi_tr.position = Vector3(0.0, tree_h * 0.5, 0.0)
		tree.add_child(mi_tr)

		# Iconic flat-topped candelabra *Araucaria* tiered branch whorls
		for wh: int in range(3):
			var wy: float = tree_h * (0.68 + 0.14 * float(wh))
			var wr: float = (4.4 - float(wh) * 0.85) * (0.88 + 0.18 * float(ti % 3))
			var pad_msh: CylinderMesh = CylinderMesh.new()
			pad_msh.bottom_radius = wr * 0.75
			pad_msh.top_radius = wr
			pad_msh.height = 1.35
			pad_msh.radial_segments = 9
			var mi_pad: MeshInstance3D = MeshInstance3D.new()
			mi_pad.mesh = pad_msh
			mi_pad.material_override = crown_m
			mi_pad.position = Vector3(0.0, wy, 0.0)
			tree.add_child(mi_pad)

		stats["refuge_trees"] = int(stats["refuge_trees"]) + 1

	# 2. S2 Sacrificial `Tealcoppice` / *Pycnandra* Nickel-Hyperaccumulator Coppice Plots (`+14..+38 m`)
	var coppice_grp: Node3D = Node3D.new()
	coppice_grp.name = "TealcoppiceTerracePlots"
	flora_root.add_child(coppice_grp)

	var plot_rows_x: Array[float] = [-136.0, -144.0, -166.0, -176.0]
	for rx_i: int in range(plot_rows_x.size()):
		var px: float = plot_rows_x[rx_i]
		for zi: int in range(-6, 7):
			var pz: float = float(zi) * 8.5 + 6.0
			# Keep stair corridor around z in [-28, -14] clear!
			if pz > -30.0 and pz < -12.0:
				continue
			var py: float = height_at(px, pz)
			if py < 13.5 or py > 40.0:
				continue
			var bush: Node3D = Node3D.new()
			bush.position = Vector3(px, py - 0.15, pz)
			bush.rotation.y = float(zi) * 0.9
			coppice_grp.add_child(bush)

			# Coppiced multi-stem stool + vivid teal-blue nickel-sap foliage crown
			for st_i: int in range(3):
				var sang: float = float(st_i) * TAU / 3.0
				var stem: CylinderMesh = CylinderMesh.new()
				stem.bottom_radius = 0.14
				stem.top_radius = 0.08
				stem.height = 1.65
				stem.radial_segments = 6
				var m_st: MeshInstance3D = MeshInstance3D.new()
				m_st.mesh = stem
				m_st.material_override = mg_bark_m
				m_st.position = Vector3(cos(sang) * 0.28, 0.78, sin(sang) * 0.28)
				m_st.rotation.z = 0.18 * cos(sang)
				bush.add_child(m_st)

			var crown_s: SphereMesh = SphereMesh.new()
			crown_s.radius = 1.45
			crown_s.height = 1.85
			crown_s.radial_segments = 10
			crown_s.rings = 6
			var m_cr: MeshInstance3D = MeshInstance3D.new()
			m_cr.mesh = crown_s
			m_cr.material_override = teal_m
			m_cr.position = Vector3(0.0, 1.85, 0.0)
			bush.add_child(m_cr)
			stats["tealcoppice_rows"] = int(stats["tealcoppice_rows"]) + 1

	# 3. Amphibious `verdigrismangrove` Prop-Root Clusters along sheltered serpentinite margins (`z > +34` & `z < -122`)
	var mg_grp: Node3D = Node3D.new()
	mg_grp.name = "VerdigrisMangroveMargins"
	flora_root.add_child(mg_grp)

	var mg_spots: Array[Vector2] = [
		Vector2(-74.0, 42.0), Vector2(-68.0, 56.0), Vector2(-78.0, 70.0), Vector2(-66.0, 84.0),
		Vector2(-84.0, 50.0), Vector2(-90.0, -126.0), Vector2(-78.0, -134.0), Vector2(-64.0, -124.0),
	]
	for mi_idx: int in range(mg_spots.size()):
		var mp: Vector2 = mg_spots[mi_idx]
		var my: float = height_at(mp.x, mp.y)
		var mg: Node3D = Node3D.new()
		mg.position = Vector3(mp.x, my, mp.y)
		mg_grp.add_child(mg)

		var main_h: float = 5.4 + float(mi_idx % 3) * 1.1
		var tr_c: CylinderMesh = CylinderMesh.new()
		tr_c.bottom_radius = 0.28
		tr_c.top_radius = 0.16
		tr_c.height = main_h
		tr_c.radial_segments = 7
		var m_mt: MeshInstance3D = MeshInstance3D.new()
		m_mt.mesh = tr_c
		m_mt.material_override = mg_bark_m
		m_mt.position = Vector3(0.0, main_h * 0.5 + 0.8, 0.0)
		mg.add_child(m_mt)

		# Arched elastoplastic stilt/prop-roots wading into the surf
		for ri: int in range(5):
			var rang: float = float(ri) * TAU / 5.0
			var prop_c: CylinderMesh = CylinderMesh.new()
			prop_c.bottom_radius = 0.09
			prop_c.top_radius = 0.11
			prop_c.height = 2.8
			prop_c.radial_segments = 6
			var m_pr: MeshInstance3D = MeshInstance3D.new()
			m_pr.mesh = prop_c
			m_pr.material_override = mg_bark_m
			m_pr.position = Vector3(cos(rang) * 0.95, 0.75, sin(rang) * 0.95)
			m_pr.rotation = Vector3(sin(rang) * 0.52, 0.0, -cos(rang) * 0.52)
			mg.add_child(m_pr)

		var mg_canopy: SphereMesh = SphereMesh.new()
		mg_canopy.radius = 2.65
		mg_canopy.height = 2.40
		mg_canopy.radial_segments = 10
		mg_canopy.rings = 6
		var m_mc: MeshInstance3D = MeshInstance3D.new()
		m_mc.mesh = mg_canopy
		m_mc.material_override = teal_m
		m_mc.position = Vector3(0.0, main_h + 0.9, 0.0)
		mg.add_child(m_mc)
		stats["mangrove_clusters"] = int(stats["mangrove_clusters"]) + 1

	# 4. Submarine Tethered `shoalkelp` Streamers along the `-6..-18 m` Trench Lip (visually marking the drop-off!)
	var kelp_grp: Node3D = Node3D.new()
	kelp_grp.name = "ShoalKelpLipBelt"
	flora_root.add_child(kelp_grp)

	for ki: int in range(22):
		var kz: float = -65.0 + float(ki) * 7.2
		var kx: float = 110.0 - kz * 0.20 + sin(float(ki) * 1.9) * 3.5
		var ky: float = height_at(kx, kz)
		if ky < -24.0 or ky > -3.0:
			continue
		var kh: float = clampf(-ky - 0.8, 2.2, 11.0)
		var kc: CylinderMesh = CylinderMesh.new()
		kc.bottom_radius = 0.12
		kc.top_radius = 0.36
		kc.height = kh
		kc.radial_segments = 6
		var m_k: MeshInstance3D = MeshInstance3D.new()
		m_k.mesh = kc
		m_k.material_override = kelp_m
		m_k.position = Vector3(kx, ky + kh * 0.5, kz)
		m_k.rotation.z = -0.12
		kelp_grp.add_child(m_k)
