# Xanadu Sphere Actual Biome Flora, Features & Lakeside Village Populator (`godot/krator/xanadu_sphere_populator.gd`)
# 1. Lazily streams ACTUAL biome-testbed GLB flora & feature patches (`godot/data/biome-testbed/<biome>/<station>/world.glb`)
#    with EXT_mesh_gpu_instancing support (`KratorGltfInstancing`) right onto the active subregion's shores, terraces & valleys:
#      - Xanadu (`xanadu/floor`, `xanadu/cloud`) -> Erehwon, Theodiga, Gihon, Opal Valley
#      - Oidong (`oidong/hearths`, `oidong/passes`) -> Oidong Valley
#      - High Rift (`highrift/valley`, `highrift/wedge`) -> High Rift endemic flora & basalt features
#      - God's Hearth (`godshearth/terraces`, `godshearth/ventgrove`) -> Prismatic hydrothermal terraces & vent groves
#      - The Catch (`catch/oasis`, `catch/fan`) -> Oasis palms, acacias & desert fans
# 2. Plus instanced far-canopy MultiMesh forest carpet & colorful Atitlán lakeside villages / jetties (7 draw calls).
class_name XanaduSpherePopulator
extends Node3D

const GltfInstancing := preload("res://krator/gltf_instancing.gd")

const SUBREGION_BIOME_GLBS := {
	"erehwon_vale": [
		{"glb": "res://data/biome-testbed/xanadu/floor/world.glb", "scale": 34.0, "count": 4, "shore": true},
		{"glb": "res://data/biome-testbed/xanadu/cloud/world.glb", "scale": 36.0, "count": 3, "shore": false},
	],
	"theodiga_cascades": [
		{"glb": "res://data/biome-testbed/xanadu/cloud/world.glb", "scale": 34.0, "count": 4, "shore": false},
		{"glb": "res://data/biome-testbed/xanadu/floor/world.glb", "scale": 32.0, "count": 2, "shore": false},
	],
	"gihon_basin": [
		{"glb": "res://data/biome-testbed/xanadu/floor/world.glb", "scale": 36.0, "count": 4, "shore": true},
		{"glb": "res://data/biome-testbed/xanadu/steppe/world.glb", "scale": 34.0, "count": 2, "shore": false},
	],
	"opal_valley": [
		{"glb": "res://data/biome-testbed/xanadu/steppe/world.glb", "scale": 34.0, "count": 4, "shore": false},
	],
	"oidong_valley": [
		{"glb": "res://data/biome-testbed/oidong/hearths/world.glb", "scale": 38.0, "count": 4, "shore": false},
		{"glb": "res://data/biome-testbed/oidong/passes/world.glb", "scale": 36.0, "count": 3, "shore": false},
	],
	"high_rift": [
		{"glb": "res://data/biome-testbed/highrift/valley/world.glb", "scale": 40.0, "count": 4, "shore": false},
		{"glb": "res://data/biome-testbed/highrift/wedge/world.glb", "scale": 38.0, "count": 3, "shore": false},
	],
	"twins_pass": [
		{"glb": "res://data/biome-testbed/oidong/passes/world.glb", "scale": 34.0, "count": 3, "shore": false},
		{"glb": "res://data/biome-testbed/catch/fan/world.glb", "scale": 32.0, "count": 2, "shore": false},
	],
	"godshearth": [
		{"glb": "res://data/biome-testbed/godshearth/terraces/world.glb", "scale": 42.0, "count": 4, "shore": false},
		{"glb": "res://data/biome-testbed/godshearth/ventgrove/world.glb", "scale": 38.0, "count": 3, "shore": false},
	],
	"the_catch": [
		{"glb": "res://data/biome-testbed/catch/oasis/world.glb", "scale": 36.0, "count": 4, "shore": false},
		{"glb": "res://data/biome-testbed/catch/fan/world.glb", "scale": 34.0, "count": 2, "shore": false},
	],
}

var _mm_canopy: MultiMeshInstance3D = null
var _mm_conifer: MultiMeshInstance3D = null
var _mm_blossom: MultiMeshInstance3D = null
var _mm_trunk: MultiMeshInstance3D = null
var _mm_house_wall: MultiMeshInstance3D = null
var _mm_house_roof: MultiMeshInstance3D = null
var _mm_jetty: MultiMeshInstance3D = null

var _biome_root: Node3D = null
var _biome_buckets: Dictionary = {}      # sub_id -> Node3D
var _biome_templates: Dictionary = {}    # glb_path -> Node3D

# THE LAKESIDE VILLAGES (fixed 2026-12-04; they were single boxes 180-320 m across, one wall a third of the frame from the
# Erehwon quay): villages of HOUSES_PER_VILLAGE houses, each HOUSE_W m across (house scale, drawn metres: the same at 1:1
# and under the 1:30 compression, where only the ground between villages is squeezed), seated on the host's drawn height
# (height_at), kept off the water (coast_c_at >= HOUSE_DRY_M) and out of every real town's footprint (towns.json:
# mount_r, at least TOWN_CLEAR_MIN_M), so no village stands in a town drawn 1:1 by its own scene
const HOUSE_W := Vector2(6.0, 15.0)
const HOUSE_WALL_H := Vector2(3.2, 6.0)
const HOUSES_PER_VILLAGE := Vector2i(6, 16)
const HOUSE_DRY_M := 25.0
const TOWN_CLEAR_MIN_M := 2500.0
const TOWNS_JSON := "res://data/xanadu-sphere/towns.json"
var _towns_xz: Array = []                # [Vector2 host xz, clear radius m], read once from towns.json
var _last_populate: Array = []           # [sub_id, center_xz, radius_m]: repopulate() re-seats on a vertical_exag change
var last_xforms: Dictionary = {}         # MultiMesh name -> the transforms it was filled with (the headless renderer keeps none)
var _last_houses: Array = []             # [xz, width, base y, ground lo, ground hi] per house of the last call (the test reads it)


func _exit_tree() -> void:
	for k: String in _biome_templates.keys():
		var n: Node = _biome_templates[k] as Node
		if n != null and is_instance_valid(n):
			n.free()
	_biome_templates.clear()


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

	_biome_root = Node3D.new()
	_biome_root.name = "ActualBiomeFloraPatches"
	add_child(_biome_root)

	var dome := SphereMesh.new()
	dome.radius = 1.0; dome.height = 1.6; dome.radial_segments = 8; dome.rings = 5
	_mm_canopy = _make_mm("Flora_EmeraldCanopy", dome, _make_pbr_instance_shader(0.84, 0.24, 0.025))

	var cone := CylinderMesh.new()
	cone.top_radius = 0.06; cone.bottom_radius = 0.95; cone.height = 3.2; cone.radial_segments = 7
	_mm_conifer = _make_mm("Flora_ConiferSpire", cone, _make_pbr_instance_shader(0.86, 0.22, 0.018))

	var blos := SphereMesh.new()
	blos.radius = 1.1; blos.height = 1.3; blos.radial_segments = 8; blos.rings = 4
	_mm_blossom = _make_mm("Flora_BlossomGroves", blos, _make_pbr_instance_shader(0.76, 0.30, 0.03))

	var trk := CylinderMesh.new()
	trk.top_radius = 0.14; trk.bottom_radius = 0.22; trk.height = 1.6; trk.radial_segments = 5
	_mm_trunk = _make_mm("Flora_Trunks", trk, _make_pbr_instance_shader(0.92, 0.14, 0.0))

	var hbox := BoxMesh.new()
	hbox.size = Vector3(1.0, 0.72, 0.85)
	_mm_house_wall = _make_mm("Villages_Walls", hbox, _make_pbr_instance_shader(0.85, 0.22, 0.0))

	var rprism := CylinderMesh.new()
	rprism.top_radius = 0.05; rprism.bottom_radius = 0.82; rprism.height = 0.48; rprism.radial_segments = 4
	_mm_house_roof = _make_mm("Villages_Roofs", rprism, _make_pbr_instance_shader(0.74, 0.34, 0.0))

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
	last_xforms[mmi.name] = xforms.duplicate()
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, cols[i])


func _clean_biome_patch(node: Node) -> void:
	for ch: Node in node.get_children():
		if ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			ch.queue_free()
			continue
		if ch is MeshInstance3D:
			var mi := ch as MeshInstance3D
			var nm := mi.name.to_lower()
			# Hide flat ground/water skirts from testbed patches so only real 3D flora, rocks & features sit on our open-world terrain
			if "ground" in nm or "terrain" in nm or "water" in nm or "plane" in nm:
				mi.visible = false
				continue
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 165000.0
			mi.visibility_range_end_margin = 12000.0
		elif ch is MultiMeshInstance3D:
			var mmi := ch as MultiMeshInstance3D
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 165000.0
			mmi.visibility_range_end_margin = 12000.0
		_clean_biome_patch(ch)


func _load_biome_template(glb_path: String) -> Node3D:
	if _biome_templates.has(glb_path):
		return _biome_templates[glb_path] as Node3D
	if not FileAccess.file_exists(glb_path):
		return null
	var bytes := FileAccess.get_file_as_bytes(glb_path)
	if bytes.is_empty():
		return null
	var doc := GLTFDocument.new()
	var ext := GltfInstancing.new()
	doc.register_gltf_document_extension(ext, true)
	var state := GLTFState.new()
	var err := doc.append_from_buffer(bytes, "", state)
	doc.unregister_gltf_document_extension(ext)
	if err != OK:
		return null
	var gen := doc.generate_scene(state)
	if not (gen is Node3D):
		if gen != null:
			gen.free()
		return null
	var n3 := gen as Node3D
	_clean_biome_patch(n3)
	_biome_templates[glb_path] = n3
	return n3


## the drawn ground (the host's height_at: raw x vertical_exag), where every instance stands: the populator is a child of
## the host, not of terrain_root, so it seats itself
func ground_y(host: Node, wx: float, wz: float) -> float:
	if host.has_method("drawn_height_at"):
		return float(host.call("drawn_height_at", wx, wz))
	return float(host.call("height_at", wx, wz))


## the real towns' footprints, in the host's frame (towns.json pin_px through host.px_to_world)
func _ensure_towns(host: Node) -> void:
	if not _towns_xz.is_empty() or not host.has_method("px_to_world"):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(TOWNS_JSON))
	if not (doc is Dictionary):
		return
	for t_any: Variant in ((doc as Dictionary).get("towns", []) as Array):
		var t: Dictionary = t_any as Dictionary
		var pp: Array = t.get("pin_px", []) as Array
		if pp.size() < 2:
			continue
		var xz: Vector2 = host.call("px_to_world", float(pp[0]), float(pp[1]))
		_towns_xz.append([xz, maxf(float(t.get("mount_r", 0.0)), TOWN_CLEAR_MIN_M)])


func in_town_footprint(wx: float, wz: float) -> bool:
	for tr: Array in _towns_xz:
		if (tr[0] as Vector2).distance_to(Vector2(wx, wz)) < float(tr[1]):
			return true
	return false


## re-seat on the host's current vertical_exag (the Vertical Contrast slider)
func repopulate(host: Node) -> void:
	if _last_populate.size() == 3:
		populate_subregion(host, String(_last_populate[0]), _last_populate[1] as Vector2, float(_last_populate[2]))


func _ensure_actual_biome_patches(host: Node, sub_id: String, center_xz: Vector2, radius_m: float, rng: RandomNumberGenerator) -> int:
	if _biome_root == null:
		return 0
	for k: String in _biome_buckets.keys():
		var b: Node3D = _biome_buckets[k] as Node3D
		if b != null:
			b.visible = (k == sub_id)
	if _biome_buckets.has(sub_id):
		# already placed: re-seat on the drawn ground (vertical_exag may have moved)
		for ch: Node in (_biome_buckets[sub_id] as Node3D).get_children():
			var n3 := ch as Node3D
			if n3 != null:
				n3.position.y = ground_y(host, n3.position.x, n3.position.z) + float(n3.get_meta("ground_off", 8.0))
		return (_biome_buckets[sub_id] as Node3D).get_child_count()

	var bucket := Node3D.new()
	bucket.name = ("BiomeFlora_" + sub_id).validate_node_name()
	_biome_root.add_child(bucket)
	_biome_buckets[sub_id] = bucket

	var specs: Array = SUBREGION_BIOME_GLBS.get(sub_id, []) as Array
	var spawned := 0
	for sp_any: Variant in specs:
		if not (sp_any is Dictionary):
			continue
		var sp: Dictionary = sp_any as Dictionary
		var tmpl := _load_biome_template(String(sp["glb"]))
		if tmpl == null:
			continue
		var want_n := int(sp.get("count", 3))
		var sc := float(sp.get("scale", 36.0))
		var want_shore := bool(sp.get("shore", false))
		var placed := 0
		for _t: int in range(want_n * 18):
			if placed >= want_n:
				break
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(0.06, 0.42) * radius_m
			var wx := center_xz.x + cos(ang) * rad
			var wz := center_xz.y + sin(ang) * rad
			var c_dist: float = float(host.call("coast_c_at", wx, wz))
			if c_dist < 180.0:
				continue
			if want_shore and c_dist > 4500.0:
				continue
			if in_town_footprint(wx, wz):
				continue
			var wy := ground_y(host, wx, wz)
			var inst := tmpl.duplicate() as Node3D
			if inst == null:
				continue
			inst.name = ("Patch_%d_%d" % [spawned, placed]).validate_node_name()
			inst.set_meta("ground_off", 8.0)
			inst.position = Vector3(wx, wy + 8.0, wz)
			inst.scale = Vector3.ONE * sc
			inst.rotation.y = rng.randf() * TAU
			bucket.add_child(inst)
			placed += 1
			spawned += 1
	return spawned


func populate_subregion(host: Node, sub_id: String, center_xz: Vector2, radius_m: float) -> Dictionary:
	_ensure_layers()
	_ensure_towns(host)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(sub_id) ^ 0x51A7AD0

	# 1. Stream ACTUAL biome-testbed flora & feature GLB patches for this subregion
	var actual_patches := _ensure_actual_biome_patches(host, sub_id, center_xz, radius_m, rng)

	# 2. Far-field MultiMesh forest carpet & colorful Atitlán lakeside villages (7 draw calls)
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

	var tree_budget := 700 if is_catch else 2000
	var placed_trees := 0
	var atitlan_walls := [
		Color(0.92, 0.50, 0.24), Color(0.32, 0.56, 0.86), Color(0.64, 0.42, 0.84),
		Color(0.94, 0.78, 0.34), Color(0.90, 0.88, 0.82), Color(0.84, 0.34, 0.42),
	]
	var roof_cols := [
		Color(0.74, 0.32, 0.18), Color(0.82, 0.56, 0.16), Color(0.24, 0.38, 0.54), Color(0.58, 0.26, 0.20),
	]

	for _i: int in range(tree_budget * 3):
		if placed_trees >= tree_budget:
			break
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * radius_m
		var wx := center_xz.x + cos(ang) * rad
		var wz := center_xz.y + sin(ang) * rad
		var c_dist: float = float(host.call("coast_c_at", wx, wz))
		if c_dist < 140.0:
			continue
		var raw_y: float = float(host.call("raw_height_at", wx, wz))
		if float(host.call("_slope", wx, wz)) > 0.62:
			continue
		if raw_y > (1750.0 if is_erehwon else 4700.0):
			continue
		if in_town_footprint(wx, wz):
			continue
		var wy := ground_y(host, wx, wz)
		var sc := rng.randf_range(140.0, 290.0)
		var yaw := rng.randf() * TAU

		if is_erehwon and c_dist < 2800.0 and rng.randf() < 0.36:
			xf_blossom.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 1.1, sc * 0.95, sc * 1.1)), Vector3(wx, wy + sc * 0.95, wz)))
			cl_blossom.append(Color(0.95, 0.56, 0.72).lerp(Color(1.0, 0.76, 0.84), rng.randf()))
			xf_trunk.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.6, sc * 0.7, sc * 0.6)), Vector3(wx, wy + sc * 0.5, wz)))
			cl_trunk.append(Color(0.28, 0.20, 0.16))
		elif is_gihon and c_dist < 3200.0 and rng.randf() < 0.52:
			xf_conifer.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.85, sc * 1.15, sc * 0.85)), Vector3(wx, wy + sc * 1.4, wz)))
			cl_conifer.append(Color(0.76, 0.22, 0.12).lerp(Color(0.88, 0.42, 0.14), rng.randf()))
		elif is_oidong or is_highrift or (is_erehwon and raw_y > 500.0 and rng.randf() < 0.45):
			if is_highrift and rng.randf() < 0.28:
				xf_blossom.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.95, sc * 0.75, sc * 0.95)), Vector3(wx, wy + sc * 0.65, wz)))
				cl_blossom.append(Color(0.88, 0.66, 0.22).lerp(Color(0.86, 0.36, 0.52), rng.randf()))
			else:
				xf_conifer.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.9, sc * 1.25, sc * 0.9)), Vector3(wx, wy + sc * 1.45, wz)))
				cl_conifer.append(Color(0.06, 0.24, 0.14).lerp(Color(0.14, 0.36, 0.18), rng.randf()))
		else:
			xf_canopy.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 1.15, sc * 1.0, sc * 1.15)), Vector3(wx, wy + sc * 0.9, wz)))
			var c_a := Color(0.10, 0.36, 0.14) if not is_theodiga else Color(0.12, 0.46, 0.16)
			var c_b := Color(0.24, 0.52, 0.18) if not is_catch else Color(0.32, 0.44, 0.18)
			cl_canopy.append(c_a.lerp(c_b, rng.randf()))
			xf_trunk.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc * 0.55, sc * 0.65, sc * 0.55)), Vector3(wx, wy + sc * 0.45, wz)))
			cl_trunk.append(Color(0.30, 0.22, 0.15))
		placed_trees += 1

	# villages: a centre on dry, gentle ground out of every town's footprint, then HOUSES_PER_VILLAGE houses round it at
	# house scale; each house's walls run from below its lowest corner on the drawn ground, so none floats on a slope
	var village_budget := 24
	var want_shore := is_erehwon or is_gihon
	var villages := 0
	var placed_b := 0
	_last_houses.clear()
	for _j: int in range(village_budget * 12):
		if villages >= village_budget:
			break
		var ang := rng.randf() * TAU
		var rad := rng.randf_range(0.08, 0.70) * radius_m
		var vx := center_xz.x + cos(ang) * rad
		var vz := center_xz.y + sin(ang) * rad
		var c_dist: float = float(host.call("coast_c_at", vx, vz))
		if want_shore and (c_dist < HOUSE_DRY_M + 40.0 or c_dist > 3200.0):
			continue
		if not want_shore and c_dist < 150.0:
			continue
		if float(host.call("_slope", vx, vz)) > 0.46 or in_town_footprint(vx, vz):
			continue
		var n_houses := rng.randi_range(HOUSES_PER_VILLAGE.x, HOUSES_PER_VILLAGE.y)
		var spread := 18.0 + 6.0 * float(n_houses)
		var mine: Array[Vector3] = []          # x, z, radius of each house placed in this village
		for _h: int in range(n_houses * 6):
			if mine.size() >= n_houses:
				break
			var ha := rng.randf() * TAU
			var hr := sqrt(rng.randf()) * spread
			var hx := vx + cos(ha) * hr
			var hz := vz + sin(ha) * hr
			var w := rng.randf_range(HOUSE_W.x, HOUSE_W.y)
			var d := w * rng.randf_range(0.6, 0.85)
			var foot := 0.5 * Vector2(w, d).length()
			var clash := false
			for o: Vector3 in mine:
				if Vector2(o.x - hx, o.y - hz).length() < o.z + foot + 3.0:
					clash = true
					break
			if clash or in_town_footprint(hx, hz):
				continue
			if float(host.call("coast_c_at", hx, hz)) < HOUSE_DRY_M + foot:
				continue
			var yaw := rng.randf() * TAU
			var bx := Vector3(cos(yaw), 0.0, -sin(yaw)) * (0.5 * w)
			var bz := Vector3(sin(yaw), 0.0, cos(yaw)) * (0.5 * d)
			var g_lo := INF
			var g_hi := -INF
			for cx: float in [-1.0, 1.0]:
				for cz: float in [-1.0, 1.0]:
					var p := Vector3(hx, 0.0, hz) + bx * cx + bz * cz
					var g := ground_y(host, p.x, p.z)
					g_lo = minf(g_lo, g)
					g_hi = maxf(g_hi, g)
			var base := g_lo - 0.4
			var wall_h := rng.randf_range(HOUSE_WALL_H.x, HOUSE_WALL_H.y) + (g_hi - base)
			var roof_h := 0.32 * w
			xf_wall.append(Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(w, wall_h / 0.72, d / 0.85)), Vector3(hx, base + 0.5 * wall_h, hz)))
			cl_wall.append(atitlan_walls[rng.randi() % atitlan_walls.size()])
			# the roof prism: a 4-sided cone turned 45 degrees, its square base 1.16 across, eaves 10% over the walls
			xf_roof.append(Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(w * 1.1 / 1.16, roof_h / 0.48, d * 1.1 / 1.16)) * Basis(Vector3.UP, PI * 0.25),
				Vector3(hx, base + wall_h + 0.5 * roof_h, hz)))
			cl_roof.append(roof_cols[rng.randi() % roof_cols.size()])
			mine.append(Vector3(hx, hz, foot))
			_last_houses.append([Vector2(hx, hz), w, base, g_lo, g_hi])
			placed_b += 1
		if mine.size() < 3:
			continue
		villages += 1
		# a jetty or two where the village meets the water: from the shore point down the coast field's gradient, 2 m wide
		if want_shore and c_dist < 600.0:
			var e := 40.0
			var gx: float = float(host.call("coast_c_at", vx + e, vz)) - float(host.call("coast_c_at", vx - e, vz))
			var gz: float = float(host.call("coast_c_at", vx, vz + e)) - float(host.call("coast_c_at", vx, vz - e))
			var dir := -Vector2(gx, gz).normalized()
			if dir.length() > 0.5:
				var sp := Vector2(vx, vz) + dir * maxf(c_dist, 0.0)
				for _k: int in range(rng.randi_range(1, 2)):
					var off := Vector2(-dir.y, dir.x) * rng.randf_range(-20.0, 20.0)
					var ln := rng.randf_range(12.0, 26.0)
					var mid := sp + off + dir * (0.5 * ln - 2.0)
					var jy := maxf(ground_y(host, (sp + off).x, (sp + off).y), 0.0) + 0.9
					xf_jetty.append(Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)).scaled_local(Vector3(2.2 / 0.42, 0.4 / 0.18, ln / 2.2)), Vector3(mid.x, jy, mid.y)))
					cl_jetty.append(Color(0.46, 0.32, 0.20))
	_last_populate = [sub_id, center_xz, radius_m]

	_fill_mm(_mm_canopy, xf_canopy, cl_canopy)
	_fill_mm(_mm_conifer, xf_conifer, cl_conifer)
	_fill_mm(_mm_blossom, xf_blossom, cl_blossom)
	_fill_mm(_mm_trunk, xf_trunk, cl_trunk)
	_fill_mm(_mm_house_wall, xf_wall, cl_wall)
	_fill_mm(_mm_house_roof, xf_roof, cl_roof)
	_fill_mm(_mm_jetty, xf_jetty, cl_jetty)

	return {
		"actual_biome_patches": actual_patches,
		"trees": placed_trees,
		"buildings": placed_b,
		"villages": villages,
		"jetties": xf_jetty.size(),
	}
