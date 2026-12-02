extends SceneTree
## Airuna Stages A1–A3 full town, upland drove network, & Hill Talei kit headless test:
##   & <godot> --headless --path godot --script res://tests/airuna_test.gd

const KMegalith := preload("res://krator/kmegalith.gd")
const D := "res://data/airuna/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "airuna-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://airuna.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _walk_start_z := 0.0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Airuna baked ground, airuna-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://airuna.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_life()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Airuna world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Airuna's fairground (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		_walk_start_z = w.global_position.z
	if frame > 60 and frame < 140:
		var wm: CharacterBody3D = scene.get("walker")
		wm.velocity = Vector3(0.0, -3.0, -4.5)
		wm.move_and_slide()
	var fn: Variant = scene.get("fauna")
	var fn_done: bool = fn == null or bool(fn.call("poll"))
	if frame == 140 and not _walk_check_done:
		_walk_check_done = true
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		var dz := _walk_start_z - w2.global_position.z
		ok("walker crosses fairground toward sanctuary (dz=%.1f m, on_floor=%s)" % [dz, w2.is_on_floor()],
			w2.is_on_floor() and dz > 2.5 and absf(w2.global_position.y - gy2) < 0.8)
	if _walk_check_done and (fn_done or frame >= 900):
		var fst: Dictionary = fn.get("stats") as Dictionary if fn != null else {}
		var miss: Array = fst.get("missing", []) as Array
		var species_arr: Array = fn.get("SPECIES") as Array if fn != null else []
		ok("Hill Talei upland fauna ready (flocks=%d, sheep=%d, goats=%d, ponies=%d, ibex=%d, eagles=%d, missing=%d)" % [
			int(fst.get("flocks", 0)), int(fst.get("sheep", 0)), int(fst.get("goats", 0)),
			int(fst.get("ponies", 0)), int(fst.get("ibex", 0)), int(fst.get("eagles", 0)), miss.size()],
			fn_done and int(fst.get("total", 0)) >= 30 and not species_arr.has("cushion-llama") and miss.is_empty())
		var trimesh_n := _count_trimesh(scene.get("world_root"))
		ok("zero ConcavePolygonShape3D under Airuna world root after Stage A4 (%d)" % trimesh_n, trimesh_n == 0)
		print("Airuna: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Airuna ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Airuna seat matches px (1032, 1050) (got %s)" % str(px), px.distance_to(Vector2(1032.0, 1050.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Airuna datum inside 2350..3000 m (%.1f m)" % datum, datum >= 2350.0 and datum <= 3000.0)
	ok("Airuna far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")
	var ribbons := int((scene.get("stats") as Dictionary).get("water_ribbons", 0))
	ok("Airuna valley streams baked (ribbons=%d)" % ribbons, ribbons >= 1)


func _check_life() -> void:
	var fn: Variant = scene.get("fauna")
	var ai_host: Variant = scene.get("host")
	var host_title := str(ai_host.get("map_title")) if ai_host != null else ""
	ok("Airuna mounts HtFauna (zero llamas) & HtHost (%s)" % host_title,
		fn != null and str(fn.get_script().resource_path).ends_with("ht_fauna.gd") and
		ai_host != null and host_title.find("AIRUNA") >= 0)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var chunks := int(st.get("town_chunks", 0))
	var pieces := int(st.get("town_pieces", 0))
	var shapes := int(st.get("town_shapes", 0))
	ok("Airuna baked town builds into chunks (chunks=%d, pieces=%d, shapes=%d)" % [chunks, pieces, shapes],
		bool(m.get("town_loaded", false)) and chunks >= 10 and pieces >= 1000 and shapes >= 1000)
	var tmats: Dictionary = scene.get_meta("town_mats", {})
	ok("Painted Hill Talei stone & Megalith materials built",
		tmats.has("drystone_teal") and tmats.has("drystone_red") and tmats.has("drystone_ochre") and tmats.has("frieze_teal") and
		tmats.has("mega_inert") and tmats.has("mega_glow_cyan") and tmats.has("mega_glow_amber") and
		tmats.has("mega_ruined_cyan") and tmats.has("mega_ruined_amber") and tmats.has("mega_lunar_cyan") and
		tmats.has("mega_slit_cyan") and tmats.has("mega_slit_ruined_cyan") and tmats.has("mega_slit_lunar"))
	var mg_c: Variant = tmats.get("mega_glow_cyan")
	var ms_c: Variant = tmats.get("mega_slit_cyan")
	var dt_m: ShaderMaterial = tmats.get("drystone_teal") as ShaderMaterial
	var ma: Variant = dt_m.get_shader_parameter("mural_array") if dt_m != null else null
	ok("Hill Talei procedural mural Texture2DArray built (layers=%d)" % [ma.get_layers() if ma is Texture2DArray else -1],
		ma is Texture2DArray and (ma as Texture2DArray).get_layers() == 8)
	var lunar_p := KMegalith.update_lunar_phase(tmats, scene.get("sky"))
	var mg_l: ShaderMaterial = tmats.get("mega_lunar_cyan") as ShaderMaterial
	ok("Megalith flickering & lunar shader uniforms wired (lunar_phase=%.3f)" % lunar_p,
		mg_c is ShaderMaterial and ms_c is ShaderMaterial and mg_l != null and
		(mg_c as ShaderMaterial).get_shader_parameter("activity_duty") != null and
		(ms_c as ShaderMaterial).get_shader_parameter("flicker_amt") != null and
		float(mg_l.get_shader_parameter("lunar_phase")) >= 0.0 and
		float(mg_l.get_shader_parameter("lunar_phase")) <= 1.0)
	var ht_town: RefCounted = scene.get("town")
	var megas: Array = (ht_town.get("laid") as Dictionary).get("megaliths", []) as Array
	var seeds := {}
	var forms := {}
	for mv: Variant in megas:
		var md: Dictionary = mv
		seeds[int(md.get("design_seed", -1))] = true
		forms[str(md.get("formation", "solo"))] = true
	ok("Airuna procedural Megaliths unique & varied (%d sets, formations=%s)" % [megas.size(), ",".join(forms.keys())],
		megas.size() >= 25 and seeds.size() == megas.size() and
		forms.has("solo") and forms.has("twins") and forms.has("triplets") and forms.has("circle"))
	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("zero ConcavePolygonShape3D under Airuna world root (%d)" % trimesh_n, trimesh_n == 0)
	var plaques := _count_named(scene.get("town_root"), "Plaque")
	ok("Talei house & stele plaques carved (plaques=%d)" % plaques, plaques >= 100)
	var wheels := get_nodes_in_group("kspin").size()
	ok("Burdinola forge waterwheels registered in kspin (wheels=%d)" % wheels, wheels >= 4)
	var hs_n := int(m.get("hero_stations", 0))
	ok("Airuna Stage A4 hero stations mounted (count=%d)" % hs_n, hs_n == 2)


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


func _count_named(n: Node, target: String) -> int:
	if n == null:
		return 0
	var c := 1 if str(n.name).begins_with(target) else 0
	for ch in n.get_children():
		c += _count_named(ch, target)
	return c


func _count_trimesh(n: Node) -> int:
	if n == null:
		return 0
	var c := 0
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		c += 1
	for ch in n.get_children():
		c += _count_trimesh(ch)
	return c
