extends RefCounted
## Lāitwāl ("The Light Wall") Godot-native builder for the full HTML export (`res://data/lightwall/town-laid.json`).
## Runs inside the Xanadu Sphere open world (`xanadu/xa_lightwall_mount.gd`):
##   - 727 lots across `tungang.glb` (4-band Glazier Light Wall, 317 fronts + 4 shoreline lotus ponds),
##     `xanadu.glb` (gridded Xanadui bench town, bazaar, landmarks, 20 field farmhouses), and `qiblai.glb`
##     (west caravanserai + Iridescent Order Turquoise monastery recolored via `recolor_spoke_lots`);
##   - Stepped rock backing & tapered wedge buttresses behind each of the 4 Glazier wall bands;
##   - 144 striped flanking agricultural field plots draped cleanly onto the bench heightfield;
##   - Streetlamps & `KLampGlow`, plus moored cove boats (water owned by native `xd.laitwal.cove` laguna).

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaSouthSitesTown := preload("res://xanadu/xa_south_sites_town.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const KLampGlow := preload("res://krator/lamp_glow.gd")

const DATA_DIR := "res://data/lightwall"
const DEFAULT_DATUM_M := -112.0

var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := -1120.0
var _z0 := -440.0
var _step := 4.0
var _datum_m := DEFAULT_DATUM_M
var stats := {}


func load_data(dir: String = DATA_DIR) -> bool:
	var l_p := dir + "/town-laid.json"
	var gm_p := dir + "/town-ground.json"
	var gb_p := dir + "/town-ground.bin"
	if not FileAccess.file_exists(l_p) or not FileAccess.file_exists(gm_p) or not FileAccess.file_exists(gb_p):
		return false
	var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
	var gd: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
	if not (ld is Dictionary) or not (gd is Dictionary):
		return false
	laid = ld as Dictionary
	ground_meta = gd as Dictionary
	_h_q = FileAccess.get_file_as_bytes(gb_p)
	_nx = int(ground_meta.get("nx", 0))
	_nz = int(ground_meta.get("nz", 0))
	_x0 = float(ground_meta.get("x0", -1120.0))
	_z0 = float(ground_meta.get("z0", -440.0))
	_step = float(ground_meta.get("step", 4.0))
	_datum_m = float(ground_meta.get("datum_m", DEFAULT_DATUM_M))
	return _nx > 1 and _nz > 1 and _h_q.size() >= _nx * _nz * 2


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	return _datum_m + (0.0 if q == -32768 else float(q) * 0.1)


func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1:
		return _datum_m
	var fx := (x - _x0) / _step
	var fz := (z - _z0) / _step
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	if ix < 0 or iz < 0 or ix >= _nx - 1 or iz >= _nz - 1:
		return _grid_y(ix, iz)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	return lerpf(
		lerpf(_grid_y(ix, iz), _grid_y(ix + 1, iz), tx),
		lerpf(_grid_y(ix, iz + 1), _grid_y(ix + 1, iz + 1), tx),
		tz
	)


func page_lots() -> Array:
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = _datum_m + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = _datum_m + float(L["base"])
		out.append(L)
	return out


func boat_lots() -> Array:
	var out: Array = []
	for b_v: Variant in (laid.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		b["y"] = _datum_m + float(b.get("y", -0.16))
		if not b.has("kit"):
			b["kit"] = "xanadu"
		out.append(b)
	return out


func all_proto_lots() -> Array:
	var all := page_lots()
	all.append_array(boat_lots())
	return all


static func warm_materials() -> void:
	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)


func build(parent: Node3D, city: KratorMultikitCity, ext_height: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var plots := page_lots()
	var ways: Array = laid.get("ways", [])

	var st := XsLakeTownBuild.build_buildings(parent, plots, city, h_fn, ways)
	st["spoke_recolored"] = XaSouthSitesTown.recolor_spoke_lots(parent, plots)
	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, h_fn, plots)
	st["wall_bands"] = _build_wall_rock(parent)
	st["fields"] = _build_fields(parent, h_fn)
	st["cove_water"] = false
	st["lamps"] = _build_lamp_posts(parent, h_fn)

	var blots := boat_lots()
	if not blots.is_empty():
		var boat_root := city.build_plan({"lots": blots}, {})
		boat_root.name = "CoveBoats"
		parent.add_child(boat_root)
		st["boats"] = blots.size()
	else:
		st["boats"] = 0

	st["build_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


## Continuous stepped rock terraces & tapered end buttresses tightly backing each of the 4 Glazier wall bands.
func _build_wall_rock(parent: Node3D) -> int:
	var bands: Array = laid.get("wall_bands", [])
	if bands.is_empty():
		return 0
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var mat_rock: Material = mats.get("terrace_stone", mats.get("slate_wall")) as Material
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat_rock != null:
		st.set_material(mat_rock)

	var depth := 11.5
	for b_v: Variant in bands:
		var B: Dictionary = b_v
		var bz := float(B["z"]) - 0.6
		var y0 := _datum_m + float(B["y"]) - 3.5
		var y1 := _datum_m + float(B["y"]) + float(B.get("h", 10.2)) - 0.2
		var half := float(B["half"])
		XaSouthSitesTown._append_box_full(st, Vector3(0.0, 0.0, bz - depth * 0.5), Basis.IDENTITY, half * 2.0, depth, y0, y1, 0.0)
		# Tapered rock buttress wedges at west and east ends (no hard square-cut cliff slabs)
		for dir: float in [-1.0, 1.0]:
			var x_base := dir * half
			var x_tip := dir * (half + 18.0)
			var p0 := Vector3(x_base, y0, bz)
			var p1 := Vector3(x_tip, y0, bz)
			var p2 := Vector3(x_base, y1, bz - 0.8)
			var p3 := Vector3(x_base, y0, bz - depth)
			var p4 := Vector3(x_tip, y0, bz - depth)
			var p5 := Vector3(x_base, y1, bz - depth)
			var tris := [[p0, p1, p2], [p2, p1, p4], [p2, p4, p5], [p3, p5, p4]] if dir > 0.0 else [[p0, p2, p1], [p2, p4, p1], [p2, p5, p4], [p3, p4, p5]]
			for tr: Array in tris:
				st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(tr[0] as Vector3)
				st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(tr[1] as Vector3)
				st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(tr[2] as Vector3)

	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "GlazierWallRock"
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return bands.size()


## Flanking striped agricultural fields draped over the live bench heightfield (`h_fn + 0.08`).
func _build_fields(parent: Node3D, h_fn: Callable) -> int:
	var flds: Array = laid.get("fields", [])
	if flds.is_empty():
		return 0
	var crop_colors := {
		"rice_green": Color(0.24, 0.44, 0.14),
		"grain_gold": Color(0.56, 0.50, 0.18),
		"tilled_earth": Color(0.32, 0.24, 0.16),
		"pasture": Color(0.28, 0.39, 0.19),
	}
	var root := Node3D.new()
	root.name = "BenchFields"
	parent.add_child(root)

	var by_crop := {}
	for f_v: Variant in flds:
		var F: Dictionary = f_v
		var ck := str(F.get("crop", "pasture"))
		if not by_crop.has(ck):
			by_crop[ck] = []
		(by_crop[ck] as Array).append(F)

	var nx := 6
	var nz := 2
	for ck_v: Variant in by_crop.keys():
		var ck := str(ck_v)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = crop_colors.get(ck, Color(0.28, 0.39, 0.19)) as Color
		mat.roughness = 0.94
		mat.metallic = 0.0
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(mat)
		for f_v: Variant in (by_crop[ck_v] as Array):
			var F: Dictionary = f_v
			var x0 := float(F["x0"])
			var x1 := float(F["x1"])
			var z0 := float(F["z0"])
			var z1 := float(F["z1"])
			for j in range(nz):
				var za := lerpf(z0, z1, float(j) / float(nz))
				var zb := lerpf(z0, z1, float(j + 1) / float(nz))
				for i in range(nx):
					var xa := lerpf(x0, x1, float(i) / float(nx))
					var xb := lerpf(x0, x1, float(i + 1) / float(nx))
					var p00 := Vector3(xa, float(h_fn.call(xa, za)) + 0.08, za)
					var p10 := Vector3(xb, float(h_fn.call(xb, za)) + 0.08, za)
					var p11 := Vector3(xb, float(h_fn.call(xb, zb)) + 0.08, zb)
					var p01 := Vector3(xa, float(h_fn.call(xa, zb)) + 0.08, zb)
					st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p00)
					st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p10)
					st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p11)
					st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p00)
					st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p11)
					st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p01)
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.name = "Fields_" + ck
		mi.mesh = st.commit()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return flds.size()


## The Sinter Lake cove (`xd.laitwal.cove`) is registered and drawn natively by `xa_region_ground`
## (`XaLightwallMount.register_cove`), so no rectangular flat plane is created here.
func _build_cove_water(_parent: Node3D) -> bool:
	return false


func _build_lamp_posts(parent: Node3D, h_fn: Callable) -> int:
	var lamps: Array = laid.get("lamps", [])
	if lamps.is_empty():
		return 0
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_post: Material = mats.get("bronze_trim") as Material
	var mat_globe: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material if hlp != null else null

	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.06
	post_mesh.bottom_radius = 0.11
	post_mesh.height = 3.6
	post_mesh.radial_segments = 6
	post_mesh.material = mat_post

	var globe_mesh := SphereMesh.new()
	globe_mesh.radius = 0.16
	globe_mesh.height = 0.32
	globe_mesh.radial_segments = 8
	globe_mesh.rings = 4
	globe_mesh.material = mat_globe

	var mm_p := MultiMesh.new()
	mm_p.transform_format = MultiMesh.TRANSFORM_3D
	mm_p.mesh = post_mesh
	mm_p.instance_count = lamps.size()

	var mm_g := MultiMesh.new()
	mm_g.transform_format = MultiMesh.TRANSFORM_3D
	mm_g.mesh = globe_mesh
	mm_g.instance_count = lamps.size()

	for i in range(lamps.size()):
		var L: Dictionary = lamps[i]
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := float(h_fn.call(lx, lz))
		mm_p.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 1.75, lz)))
		mm_g.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 3.68, lz)))

	var root := Node3D.new()
	root.name = "StreetLamps"
	var mp := MultiMeshInstance3D.new(); mp.name = "LampPosts"; mp.multimesh = mm_p; root.add_child(mp)
	var mg := MultiMeshInstance3D.new(); mg.name = "LampGlobes"; mg.multimesh = mm_g; mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mg)
	parent.add_child(root)
	return lamps.size()


static func add_lamp_lights(town_node: Node3D, laid_doc: Dictionary, h_fn: Callable) -> int:
	var lamps: Array = laid_doc.get("lamps", [])
	if lamps.is_empty():
		return 0
	var heads: Array = []
	for L_v: Variant in lamps:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		heads.append(Vector3(lx, float(h_fn.call(lx, lz)) + 3.68, lz))
	KLampGlow.attach(town_node, heads)
	return heads.size()
