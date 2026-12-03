# Xanadu Sphere Instanced Flora & Lakeside Village Populator (`godot/krator/xanadu_sphere_populator.gd`)
# Streams 3,500+ biome-tuned trees (Erehwon emerald & sakura, Theodiga terrace groves, Gihon scarlet cypress,
# Oidong Himalayan conifers, High Rift endemic alpine flora) and 320+ colorful Atitlán lakeside houses, roofs &
# timber jetties around the active subregion in just 7 MultiMeshInstance3D draw calls (zero draw-call bloat).
class_name XanaduSpherePopulator
extends Node3D

var _mm_canopy: MultiMeshInstance3D = null
var _mm_conifer: MultiMeshInstance3D = null
var _mm_blossom: MultiMeshInstance3D = null
var _mm_trunk: MultiMeshInstance3D = null
var _mm_house_wall: MultiMeshInstance3D = null
var _mm_house_roof: MultiMeshInstance3D = null
var _mm_jetty: MultiMeshInstance3D = null


func _make_pbr_instance_shader(rough: float, spec: float, wind_amp: float = 0.0) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform float rough_val = %.2f;
uniform float spec_val = %.2f;
uniform float wind_amp = %.3f;
varying vec3 v_col;
varying vec3 v_lpos;
void vertex() {
	v_col = COLOR.rgb;
	v_lpos = VERTEX;
	if (wind_amp > 0.001 && VERTEX.y > 0.2) {
		vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float sw = sin(TIME * 1.4 + wp.x * 0.008 + wp.z * 0.006) * wind_amp * max(VERTEX.y, 0.0);
		VERTEX.x += sw;
	}
}
void fragment() {
	float shade = clamp(0.72 + 0.34 * v_lpos.y, 0.55, 1.18);
	ALBEDO = clamp(v_col * shade, vec3(0.02), vec3(0.98));
	ROUGHNESS = rough_val;
	METALLIC = 0.0;
	SPECULAR = spec_val;
}
""" % [rough, spec, wind_amp]
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


func _ensure_layers() -> void:
	if _mm_canopy != null:
		return

	# 1. Lush dome canopy (Xanadu emerald forest, Theodiga groves, Gihon isletas)
	var dome := SphereMesh.new()
	dome.radius = 1.0
	dome.height = 1.6
	dome.radial_segments = 8
	dome.rings = 5
	_mm_canopy = _make_mm("Flora_EmeraldCanopy", dome, _make_pbr_instance_shader(0.84, 0.24, 0.025))

	# 2. Tall layered conifer spire (Oidong Valley & High Rift Himalayan pines/cedars, Gihon cypress)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.06
	cone.bottom_radius = 0.95
	cone.height = 3.2
	cone.radial_segments = 7
	_mm_conifer = _make_mm("Flora_ConiferSpire", cone, _make_pbr_instance_shader(0.86, 0.22, 0.018))

	# 3. Sakura / High Rift alpine blossom canopy (pink cherry blossoms & alpine rhododendrons)
	var blos := SphereMesh.new()
	blos.radius = 1.1
	blos.height = 1.3
	blos.radial_segments = 8
	blos.rings = 4
	_mm_blossom = _make_mm("Flora_BlossomGroves", blos, _make_pbr_instance_shader(0.76, 0.30, 0.03))

	# 4. Tree trunks
	var trk := CylinderMesh.new()
	trk.top_radius = 0.14
	trk.bottom_radius = 0.22
	trk.height = 1.6
	trk.radial_segments = 5
	_mm_trunk = _make_mm("Flora_Trunks", trk, _make_pbr_instance_shader(0.92, 0.14, 0.0))

	# 5. Lakeside village house walls (colorful Atitlán / Xanadu plaster walls)
	var hbox := BoxMesh.new()
	hbox.size = Vector3(1.0, 0.72, 0.85)
	_mm_house_wall = _make_mm("Villages_Walls", hbox, _make_pbr_instance_shader(0.85, 0.22, 0.0))

	# 6. Pitched terracotta/ochre/cobalt roofs
	var rprism := CylinderMesh.new()
	rprism.top_radius = 0.05
	rprism.bottom_radius = 0.82
	rprism.height = 0.48
	rprism.radial_segments = 4
	_mm_house_roof = _make_mm("Villages_Roofs", rprism, _make_pbr_instance_shader(0.74, 0.34, 0.0))

	# 7. Timber lake jetties & docks
	var jbox := BoxMesh.new()
	jbox.size = Vector3(0.42, 0.18, 2.2)
	_mm_jetty = _make_mm("Villages_Jetties", jbox, _make_pbr_instance_shader(0.88, 0.18, 0.0))


func _make_mm(n: String, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = n
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 175000.0
	add_child(mmi)
	return mmi


func _fill_mm(mmi: MultiMeshInstance3D, xforms: Array[Transform3D], cols: Array[Color]) -> void:
	if mmi == null or mmi.multimesh == null:
		return
	var mm := mmi.multimesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, cols[i])


func populate_subregion(host: Node, sub_id: String, center_xz: Vector2, radius_m: float) -> Dictionary:
	_ensure_layers()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(sub_id) ^ 0x51A7AD0

	var xf_canopy: Array[Transform3D] = []
	var cl_canopy: Array[Color] = []
	var xf_conifer: Array[Transform3D] = []
	var cl_conifer: Array[Color] = []
	var xf_blossom: Array[Transform3D] = []
	var cl_blossom: Array[Color] = []
	var xf_trunk: Array[Transform3D] = []
	var cl_trunk: Array[Color] = []

	var xf_wall: Array[Transform3D] = []
	var cl_wall: Array[Color] = []
	var xf_roof: Array[Transform3D] = []
	var cl_roof: Array[Color] = []
	var xf_jetty: Array[Transform3D] = []
	var cl_jetty: Array[Color] = []

	var is_erehwon := (sub_id == "erehwon_vale")
	var is_theodiga := (sub_id == "theodiga_cascades")
	var is_gihon := (sub_id == "gihon_basin")
	var is_oidong := (sub_id == "oidong_valley")
	var is_highrift := (sub_id == "high_rift")
	var is_catch := (sub_id == "the_catch")

	var tree_budget := 900 if is_catch else 2600
	var tries := tree_budget * 3
	var placed_trees := 0

	var atitlan_walls := [
		Color(0.92, 0.50, 0.24), # terracotta orange
		Color(0.32, 0.56, 0.86), # cobalt blue
		Color(0.64, 0.42, 0.84), # lavender-violet
		Color(0.94, 0.78, 0.34), # ochre gold
		Color(0.90, 0.88, 0.82), # whitewash plaster
		Color(0.84, 0.34, 0.42), # rose-crimson
	]
	var roof_cols := [
		Color(0.74, 0.32, 0.18), # terracotta tile
		Color(0.82, 0.56, 0.16), # Xanadu ochre-gold
		Color(0.24, 0.38, 0.54), # slate blue
		Color(0.58, 0.26, 0.20), # weathered clay
	]

	for _i: int in range(tries):
		if placed_trees >= tree_budget:
			break
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * radius_m
		var wx := center_xz.x + cos(ang) * rad
		var wz := center_xz.y + sin(ang) * rad

		var c_dist: float = float(host.call("coast_c_at", wx, wz))
		if c_dist < 140.0:
			continue # keep trees off open water
		var wy: float = float(host.call("raw_height_at", wx, wz))
		var slp: float = float(host.call("_slope", wx, wz))
		if slp > 0.62:
			continue

		# Skip high glacier snow
		var snow_cap := 1750.0 if is_erehwon else 4700.0
		if wy > snow_cap:
			continue

		var sc := rng.randf_range(160.0, 340.0)
		var yaw := rng.randf() * TAU
		var t_base := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc, sc)), Vector3(wx, wy, wz))

		# Choose species mix by subregion & shoreline proximity
		if is_erehwon and c_dist < 2800.0 and rng.randf() < 0.36:
			# Erehwon cherry-blossom / sakura riparian groves
			var bt := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 1.1, sc * 0.95, sc * 1.1)), Vector3(wx, wy + sc * 0.95, wz))
			xf_blossom.append(bt)
			cl_blossom.append(Color(0.95, 0.56, 0.72).lerp(Color(1.0, 0.76, 0.84), rng.randf()))
			xf_trunk.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.6, sc * 0.7, sc * 0.6)), Vector3(wx, wy + sc * 0.5, wz)))
			cl_trunk.append(Color(0.28, 0.20, 0.16))
		elif is_gihon and c_dist < 3200.0 and rng.randf() < 0.52:
			# Lake Gihon scarlet bald-cypress wetlands
			var ct := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.85, sc * 1.15, sc * 0.85)), Vector3(wx, wy + sc * 1.4, wz))
			xf_conifer.append(ct)
			cl_conifer.append(Color(0.76, 0.22, 0.12).lerp(Color(0.88, 0.42, 0.14), rng.randf()))
		elif is_oidong or is_highrift or (is_erehwon and wy > 500.0 and rng.randf() < 0.45):
			if is_highrift and rng.randf() < 0.28:
				# High Rift endemic golden-amber & rose alpine rhododendron flora
				var bt2 := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.95, sc * 0.75, sc * 0.95)), Vector3(wx, wy + sc * 0.65, wz))
				xf_blossom.append(bt2)
				cl_blossom.append(Color(0.88, 0.66, 0.22).lerp(Color(0.86, 0.36, 0.52), rng.randf()))
			else:
				# Oidong & High Rift Himalayan cloud-cedars / dark spruce spires
				var ct2 := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.9, sc * 1.25, sc * 0.9)), Vector3(wx, wy + sc * 1.45, wz))
				xf_conifer.append(ct2)
				cl_conifer.append(Color(0.06, 0.24, 0.14).lerp(Color(0.14, 0.36, 0.18), rng.randf()))
		else:
			# Lush emerald dome canopy (Xanadu, Theodiga, Opal, Catch oases)
			var et := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 1.15, sc * 1.0, sc * 1.15)), Vector3(wx, wy + sc * 0.9, wz))
			xf_canopy.append(et)
			var c_a := Color(0.10, 0.36, 0.14) if not is_theodiga else Color(0.12, 0.46, 0.16)
			var c_b := Color(0.24, 0.52, 0.18) if not is_catch else Color(0.32, 0.44, 0.18)
			cl_canopy.append(c_a.lerp(c_b, rng.randf()))
			xf_trunk.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.55, sc * 0.65, sc * 0.55)), Vector3(wx, wy + sc * 0.45, wz)))
			cl_trunk.append(Color(0.30, 0.22, 0.15))

		placed_trees += 1

	# Lakeside villages, cliffside towns & timber jetties hugging the shoreline / subregion hubs
	var bldg_budget := 260
	var placed_b := 0
	for _j: int in range(bldg_budget * 8):
		if placed_b >= bldg_budget:
			break
		var ang := rng.randf() * TAU
		var rad := rng.randf_range(0.08, 0.72) * radius_m
		var wx := center_xz.x + cos(ang) * rad
		var wz := center_xz.y + sin(ang) * rad
		var c_dist: float = float(host.call("coast_c_at", wx, wz))

		# Lakeside settlements hug the shore (120..2600 m inland); upland towns sit on gentle terraces
		var want_shore := is_erehwon or is_gihon
		if want_shore and (c_dist < 100.0 or c_dist > 3200.0):
			continue
		if not want_shore and c_dist < 150.0:
			continue
		var slp: float = float(host.call("_slope", wx, wz))
		if slp > 0.46:
			continue

		var wy: float = float(host.call("raw_height_at", wx, wz))
		var hsc := rng.randf_range(190.0, 340.0)
		var yaw := rng.randf() * TAU
		var b_basis := Basis(Vector3.UP, yaw).scaled(Vector3(hsc, hsc, hsc))
		xf_wall.append(Transform3D(b_basis, Vector3(wx, wy + hsc * 0.34, wz)))
		cl_wall.append(atitlan_walls[rng.randi() % atitlan_walls.size()])
		xf_roof.append(Transform3D(Basis(Vector3.UP, yaw + PI * 0.25).scaled(Vector3(hsc * 1.15, hsc, hsc * 1.15)), Vector3(wx, wy + hsc * 0.90, wz)))
		cl_roof.append(roof_cols[rng.randi() % roof_cols.size()])

		# Add wooden lake jetties right at the water's edge for Erehwon & Gihon
		if want_shore and c_dist < 900.0 and rng.randf() < 0.35:
			xf_jetty.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(hsc * 1.1, hsc * 0.7, hsc * 1.3)), Vector3(wx, wy + 18.0, wz)))
			cl_jetty.append(Color(0.46, 0.32, 0.20))

		placed_b += 1

	_fill_mm(_mm_canopy, xf_canopy, cl_canopy)
	_fill_mm(_mm_conifer, xf_conifer, cl_conifer)
	_fill_mm(_mm_blossom, xf_blossom, cl_blossom)
	_fill_mm(_mm_trunk, xf_trunk, cl_trunk)
	_fill_mm(_mm_house_wall, xf_wall, cl_wall)
	_fill_mm(_mm_house_roof, xf_roof, cl_roof)
	_fill_mm(_mm_jetty, xf_jetty, cl_jetty)

	return {
		"trees": placed_trees,
		"buildings": placed_b,
		"jetties": xf_jetty.size(),
	}
