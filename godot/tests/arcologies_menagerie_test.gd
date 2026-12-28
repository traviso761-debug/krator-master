extends SceneTree
## Headless verification suite for `res://arcology_menagerie.tscn` & all exported arcologies:
##   /tmp/godot --headless --path godot -s res://tests/arcologies_menagerie_test.gd
## Verifies:
##   1. `menagerie_manifest.json` (>= 38 arcologies, packFormat 2 oct8 + mipVariance, every .glb & .meta.json > 1 KB),
##   2. Every single manifest entry's `.glb` parses cleanly (`GLTFDocument.append_from_file == OK`),
##   3. Live instantiation of `res://arcology_menagerie.tscn` cycling across every `seating_mode`
##      (`drum`, `ring`, `arcodiga`, `span`, `ledge`, `noahs-regret`, `floating-city`, `sanctum`,
##      `spire`, `wheel`, `stonebow`, `veladiga`, `forest`), asserting:
##        - `> 0` meshes and `edge_bevel > 0` on architectural materials,
##        - `0` `ConcavePolygonShape3D` trimesh colliders,
##        - `0` `Label3D` nodes in 3D space,
##        - valid volumetric `StaticBody3D` (`BoxShape3D` / `CylinderShape3D`) + `HeightMapShape3D` terrain colliders,
##        - water meshes present for `"canyon_span"`, `"ocean_float"`, and `"crater_wreck"`,
##        - Day/Dusk/Night cycle preserves `volumetric_fog_emission_energy == 0.0`.

const MANIFEST_PATH := "res://data/arcologies/menagerie_manifest.json"
const TEX_PACK_PATH := "res://data/arcologies/tex/pack.json"
const DATA_ROOT := "res://data/arcologies/"

const REQUIRED_IDS: Array[String] = [
	"arcbeam", "arcodiga", "arcoindian", "arcoindian2", "arcoindian3",
	"arcube", "arckibuz", "blades", "crescent", "darco",
	"drum", "forest", "gatearc", "hexahedron", "hill",
	"hub01", "hub02", "launch", "lozenge", "monolith",
	"parabola", "plymouth", "podium", "quintagon", "ring",
	"sanctum", "shelf", "slice", "span", "spire",
	"stonebow", "tethis", "trigon", "veladiga", "wheel", "wing",
	"ledge", "noahs-regret", "floating-city",
]

const SWEEP_IDS: Array[String] = [
	"sanctum",       # mesa_plain
	"spire",         # mesa_plain
	"drum",          # sunken_pit
	"ring",          # sunken_pit
	"arcodiga",      # canyon_span
	"span",          # canyon_span
	"stonebow",      # canyon_span
	"veladiga",      # canyon_span
	"ledge",         # cliff_ledge
	"noahs-regret",  # crater_wreck
	"floating-city", # ocean_float
	"forest",        # forest_basin
	"wheel",         # forest_basin
]

var passes: int = 0
var fails: int = 0
var _step: int = 0
var _scene: Node3D = null


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + label + (("  (" + detail + ")") if detail != "" else ""))


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.content_scale_size = Vector2i(1280, 720)


func _process(_dt: float) -> bool:
	if _step == 0:
		_step = 1
		_run_manifest_and_glb_audit()
		return false
	if _step == 1:
		_step = 2
		_instantiate_scene()
		return false
	if _step == 2:
		_step = 3
		_run_live_scene_sweep()
		return false
	if _step == 3:
		_step = 4
		if _scene != null and is_instance_valid(_scene):
			root.remove_child(_scene)
			_scene.free()
			_scene = null
		KratorKmat.clear_shared_maps()
		print("\n%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _file_len(res_path: String) -> int:
	if not FileAccess.file_exists(res_path):
		return -1
	var f: FileAccess = FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return -1
	var ln: int = int(f.get_length())
	f.close()
	return ln


func _run_manifest_and_glb_audit() -> void:
	ok("menagerie_manifest.json exists", FileAccess.file_exists(MANIFEST_PATH), MANIFEST_PATH)
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var doc_v: Variant = KData.read_json(MANIFEST_PATH)
	ok("menagerie_manifest.json is valid JSON Dictionary", doc_v is Dictionary)
	if not (doc_v is Dictionary):
		return
	var doc: Dictionary = doc_v as Dictionary
	ok("manifest packFormat == 2 & normalEncoding == oct8",
		int(doc.get("packFormat", 0)) == 2 and str(doc.get("normalEncoding", "")) == "oct8",
		"packFormat=%s enc=%s" % [str(doc.get("packFormat")), str(doc.get("normalEncoding"))])

	# Shared tex/pack.json check
	ok("shared tex/pack.json exists", FileAccess.file_exists(TEX_PACK_PATH), TEX_PACK_PATH)
	if FileAccess.file_exists(TEX_PACK_PATH):
		var p_v: Variant = KData.read_json(TEX_PACK_PATH)
		if p_v is Dictionary:
			var pdoc: Dictionary = p_v as Dictionary
			var fams_v: Variant = pdoc.get("families", {})
			var fams: Dictionary = fams_v as Dictionary if fams_v is Dictionary else {}
			var oct8_cnt: int = 0
			var mipvar_cnt: int = 0
			for fk_v: Variant in fams.keys():
				var fd_v: Variant = fams[fk_v]
				if fd_v is Dictionary:
					var fd: Dictionary = fd_v as Dictionary
					if int(fd.get("packVersion", 0)) == 2 and str(fd.get("normalEncoding", "")) == "oct8":
						oct8_cnt += 1
					var mv_v: Variant = fd.get("mipVariance", [])
					if mv_v is Array and (mv_v as Array).size() >= 8:
						mipvar_cnt += 1
			ok("shared tex/pack.json has packFormat 2 oct8 + mipVariance families",
				fams.size() >= 15 and oct8_cnt >= 10 and mipvar_cnt >= 10,
				"fams=%d oct8=%d mipVar=%d" % [fams.size(), oct8_cnt, mipvar_cnt])

	var arr_v: Variant = doc.get("arcologies", [])
	var entries: Array = arr_v as Array if arr_v is Array else []
	ok("manifest lists >= 38 exported arcologies", entries.size() >= 38, "count=%d" % entries.size())

	var by_id := {}
	var bad_files: Array[String] = []
	var bad_glbs: Array[String] = []

	for ev: Variant in entries:
		if not (ev is Dictionary):
			continue
		var e: Dictionary = ev as Dictionary
		var aid: String = str(e.get("id", ""))
		by_id[aid] = e
		var glb_p: String = DATA_ROOT + str(e.get("glb", ""))
		var meta_p: String = DATA_ROOT + str(e.get("meta", ""))
		var glb_len: int = _file_len(glb_p)
		var meta_len: int = _file_len(meta_p)
		if glb_len <= 1024 or meta_len <= 256:
			bad_files.append("%s(glb=%d,meta=%d)" % [aid, glb_len, meta_len])
			continue
		# Parse every manifest entry's GLB header + buffers via GLTFDocument to guarantee clean loadability!
		var gdoc := GLTFDocument.new()
		var gst := GLTFState.new()
		var err: Error = gdoc.append_from_file(ProjectSettings.globalize_path(glb_p), gst)
		if err != OK:
			bad_glbs.append("%s(err=%d)" % [aid, err])

	ok("every manifest entry's .glb (> 1 KB) and .meta.json exist on disk", bad_files.is_empty(), ", ".join(bad_files))
	ok("every manifest entry's .glb parses cleanly via GLTFDocument (%d checked)" % entries.size(), bad_glbs.is_empty(), ", ".join(bad_glbs))

	var missing_req: Array[String] = []
	for req_id: String in REQUIRED_IDS:
		if not by_id.has(req_id):
			missing_req.append(req_id)
	ok("all 39 required target & settlement arcology IDs present", missing_req.is_empty(), ", ".join(missing_req))


func _instantiate_scene() -> void:
	Engine.set_meta("krator_arcology_id", "sanctum")
	var packed: PackedScene = load("res://arcology_menagerie.tscn") as PackedScene
	ok("res://arcology_menagerie.tscn loads as PackedScene", packed != null)
	if packed == null:
		return
	_scene = packed.instantiate() as Node3D
	ok("ArcologyMenagerie instantiates as Node3D", _scene != null)
	if _scene != null:
		root.add_child(_scene)


func _audit_current_arcology(expected_id: String) -> void:
	var cur_id: String = str(_scene.get("current_id"))
	var meta_v: Variant = _scene.get("current_meta")
	var meta: Dictionary = meta_v as Dictionary if meta_v is Dictionary else {}
	var seat: String = str(meta.get("seating_mode", ""))

	var mesh_cnt: int = 0
	var bevel_mat_cnt: int = 0
	var trimesh_cnt: int = 0
	var box_cyl_cnt: int = 0
	var heightmap_cnt: int = 0
	var label3d_cnt: int = 0

	var stack: Array[Node] = [_scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label3D:
			var txt: String = (n as Label3D).text.strip_edges()
			if txt != "":
				label3d_cnt += 1
		elif n is CollisionShape3D:
			var shp: Shape3D = (n as CollisionShape3D).shape
			if shp is ConcavePolygonShape3D:
				trimesh_cnt += 1
			elif shp is BoxShape3D or shp is CylinderShape3D:
				box_cyl_cnt += 1
			elif shp is HeightMapShape3D:
				heightmap_cnt += 1
		var m: Mesh = null
		if n is MeshInstance3D:
			m = (n as MeshInstance3D).mesh
			var mo: Material = (n as MeshInstance3D).material_override
			if mo is ShaderMaterial:
				var eb0: Variant = (mo as ShaderMaterial).get_shader_parameter("edge_bevel")
				if (eb0 is float or eb0 is int) and float(eb0) > 0.001:
					bevel_mat_cnt += 1
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
			m = (n as MultiMeshInstance3D).multimesh.mesh
		if m != null:
			mesh_cnt += 1
			for s: int in range(m.get_surface_count()):
				var sm: Material = m.surface_get_material(s)
				if sm is ShaderMaterial:
					var eb: Variant = (sm as ShaderMaterial).get_shader_parameter("edge_bevel")
					if (eb is float or eb is int) and float(eb) > 0.001:
						bevel_mat_cnt += 1
		for ch: Node in n.get_children():
			stack.append(ch)

	var water_root: Node3D = _scene.get("water_root") as Node3D
	var water_meshes: int = water_root.get_child_count() if water_root != null else 0
	var needs_water: bool = seat in ["canyon_span", "ocean_float", "crater_wreck"]

	ok("[%s | %s] loaded with meshes=%d, edge_bevel_surfaces=%d" % [expected_id, seat, mesh_cnt, bevel_mat_cnt],
		cur_id == expected_id and mesh_cnt > 1 and bevel_mat_cnt > 0,
		"cur=%s meshes=%d bevel=%d" % [cur_id, mesh_cnt, bevel_mat_cnt])
	ok("[%s] 0 ConcavePolygonShape3D trimesh & 0 English Label3D" % expected_id,
		trimesh_cnt == 0 and label3d_cnt == 0,
		"trimesh=%d label3d=%d" % [trimesh_cnt, label3d_cnt])
	ok("[%s] volumetric StaticBody3D (%d shapes) + HeightMapShape3D (%d)" % [expected_id, box_cyl_cnt, heightmap_cnt],
		box_cyl_cnt >= 3 and heightmap_cnt >= 1)
	if needs_water:
		ok("[%s | %s] water shader mesh present" % [expected_id, seat], water_meshes >= 1, "water_meshes=%d" % water_meshes)


func _run_live_scene_sweep() -> void:
	if _scene == null:
		return
	# Verify Engine meta direct-launch landed on `sanctum`
	ok("Engine.get_meta('krator_arcology_id') direct-launch resolved", str(_scene.get("current_id")) == "sanctum")

	var seen_modes := {}
	for aid: String in SWEEP_IDS:
		var loaded: bool = bool(_scene.call("load_arcology", aid))
		ok("load_arcology('%s') succeeded" % aid, loaded)
		if loaded:
			var meta_v: Variant = _scene.get("current_meta")
			if meta_v is Dictionary:
				seen_modes[str((meta_v as Dictionary).get("seating_mode", ""))] = true
			_audit_current_arcology(aid)

	ok("sweep exercised all 7 seating_modes",
		seen_modes.size() >= 7,
		"modes=" + ", ".join(PackedStringArray(seen_modes.keys())))

	# Test alias resolution (`torus` -> `ring`) and Day/Dusk/Night zero night-glow atmosphere
	var alias_ok: bool = bool(_scene.call("load_arcology", "torus"))
	ok("alias 'torus' resolves cleanly to 'ring'", alias_ok and str(_scene.get("current_id")) == "ring")

	for ti: int in range(3):
		_scene.call("cycle_time_of_day")
		var sky_n: Node = _scene.get("sky") as Node
		var env_v: Variant = sky_n.get("env") if sky_n != null else null
		var fog_emit: float = (env_v as Environment).volumetric_fog_emission_energy if env_v is Environment else -1.0
		ok("time-of-day step %d preserves volumetric_fog_emission_energy == 0.0" % ti, is_equal_approx(fog_emit, 0.0), "fog_emit=%.4f" % fog_emit)
