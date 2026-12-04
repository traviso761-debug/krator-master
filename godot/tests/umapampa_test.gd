extends SceneTree
## Umapampa Stages U1–U2 full 4.5k town, highland-fusion Jimjamite Quarter, Lunar Sanctuary & physics headless test:
##   & <godot> --headless --path godot --script res://tests/umapampa_test.gd

const KMegalith := preload("res://krator/kmegalith.gd")
const D := "res://data/umapampa/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "umapampa-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://umapampa.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _walk_start_z := 0.0
var _sanct_x := 0.0
var _sanct_z := 0.0
var _ham_x := 0.0
var _ham_z := 0.0
var _cmp_x := 0.0
var _cmp_z := 0.0
var _mcmp_x := 0.0
var _mcmp_z := 0.0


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
	ok("Umapampa baked ground, umapampa-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://umapampa.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Umapampa world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Umapampa Plaza (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		_walk_start_z = w.global_position.z
	if frame > 60 and frame < 130:
		var wm: CharacterBody3D = scene.get("walker")
		wm.velocity = Vector3(0.0, -3.0, -4.5)
		wm.move_and_slide()
	if frame == 130:
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		var dz := _walk_start_z - w2.global_position.z
		ok("walker crosses Plaza toward Almanac Press (dz=%.1f m, on_floor=%s)" % [dz, w2.is_on_floor()],
			w2.is_on_floor() and dz > 2.5 and absf(w2.global_position.y - gy2) < 0.8)
		scene.call("_place_walker", _sanct_x, _sanct_z)
	if frame > 130 and frame < 190:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	if frame == 190:
		var w3: CharacterBody3D = scene.get("walker")
		var gy3: float = scene.call("height_at", w3.global_position.x, w3.global_position.z)
		ok("walker settles on NE Sanctuary Ridge beside Vigil Hall (on_floor=%s, %.2f m)" % [w3.is_on_floor(), w3.global_position.y - gy3],
			w3.is_on_floor() and absf(w3.global_position.y - gy3) < 0.8)
		scene.call("_place_walker", _ham_x, _ham_z)
	if frame > 190 and frame < 250:
		var ws3: CharacterBody3D = scene.get("walker")
		ws3.velocity = Vector3(0.0, -3.0, 0.0)
		ws3.move_and_slide()
	if frame == 250:
		var w4: CharacterBody3D = scene.get("walker")
		var gy4: float = scene.call("height_at", w4.global_position.x, w4.global_position.z)
		ok("walker settles at outlying Guari hamlet (on_floor=%s, %.2f m)" % [w4.is_on_floor(), w4.global_position.y - gy4],
			w4.is_on_floor() and absf(w4.global_position.y - gy4) < 0.8)
		scene.call("_place_walker", _cmp_x, _cmp_z)
	if frame > 250 and frame < 310:
		var ws4: CharacterBody3D = scene.get("walker")
		ws4.velocity = Vector3(0.0, -3.0, 0.0)
		ws4.move_and_slide()
	if frame == 310:
		var w5: CharacterBody3D = scene.get("walker")
		var gy5: float = scene.call("height_at", w5.global_position.x, w5.global_position.z)
		ok("walker settles at seasonal wormwick/shearing camp (on_floor=%s, %.2f m)" % [w5.is_on_floor(), w5.global_position.y - gy5],
			w5.is_on_floor() and absf(w5.global_position.y - gy5) < 0.8)
		scene.call("_place_walker", _mcmp_x, _mcmp_z)
	if frame > 310 and frame < 370:
		var ws5: CharacterBody3D = scene.get("walker")
		ws5.velocity = Vector3(0.0, -3.0, 0.0)
		ws5.move_and_slide()
	if frame == 370 and not _walk_check_done:
		_walk_check_done = true
		var w6: CharacterBody3D = scene.get("walker")
		var gy6: float = scene.call("height_at", w6.global_position.x, w6.global_position.z)
		ok("walker settles at SE Maidan festival pilgrim camp (on_floor=%s, %.2f m)" % [w6.is_on_floor(), w6.global_position.y - gy6],
			w6.is_on_floor() and absf(w6.global_position.y - gy6) < 0.8)
		print("Umapampa: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Umapampa ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Umapampa seat matches px (1104, 828) (got %s)" % str(px), px.distance_to(Vector2(1104.0, 828.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Umapampa datum inside 3400..4200 m (%.1f m)" % datum, datum >= 3400.0 and datum <= 4200.0)
	ok("Umapampa far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var chunks := int(st.get("town_chunks", 0))
	var pieces := int(st.get("town_pieces", 0))
	var shapes := int(st.get("town_shapes", 0))
	var inverted := int(st.get("town_inverted", -1))
	ok("Umapampa baked 4.5k town builds into chunks (chunks=%d, pieces=%d, shapes=%d, inv=%d)" % [chunks, pieces, shapes, inverted],
		bool(m.get("town_loaded", false)) and chunks >= 12 and pieces >= 350 and shapes >= 400)

	var um_town: RefCounted = scene.get("town")
	var laid: Dictionary = um_town.get("laid") as Dictionary
	var census: Dictionary = laid.get("census", {}) as Dictionary
	var pop := int(census.get("people", 0))
	var dists: Dictionary = census.get("byDistrict", {}) as Dictionary
	var g_pop := int(dists.get("Guari Core", 0))
	var j_pop := int(dists.get("Umapampa-Pettai", 0))
	ok("Census fits 4-5k sanctuary envelope (%d total: Guari=%d, Quarter=%d)" % [pop, g_pop, j_pop],
		pop >= 4000 and pop <= 5000 and g_pop >= 2400 and j_pop >= 1000)

	var megas: Array = laid.get("megaliths", []) as Array
	var circle_ok := false
	for mv: Variant in megas:
		if mv is Dictionary and str((mv as Dictionary).get("id", "")) == "um.megalith.lunar":
			var md: Dictionary = mv as Dictionary
			circle_ok = str(md.get("formation", "")) == "circle" and int(md.get("count", 0)) == 13 and str(md.get("cycle", "")) == "lunar"
	ok("NE Sanctuary Ridge 13-stone lunar-aligned Megalith circle placed", circle_ok)

	var vigil := scene.call("_find_laid_rec", "fixed", "um.vigil_hall") as Dictionary
	var mega := scene.call("_find_laid_rec", "megaliths", "um.megalith.lunar") as Dictionary
	_sanct_x = (float(vigil.get("x", 180.0)) + float(mega.get("x", 220.0))) * 0.5
	_sanct_z = (float(vigil.get("z", -180.0)) + float(mega.get("z", -220.0))) * 0.5

	var tmats: Dictionary = scene.get_meta("town_mats", {})
	var lunar_p := KMegalith.update_lunar_phase(tmats, scene.get("sky"), "double")
	var mg_l: ShaderMaterial = tmats.get("mega_lunar_cyan") as ShaderMaterial
	var ms_l: ShaderMaterial = tmats.get("mega_slit_lunar") as ShaderMaterial
	ok("Lunar Megalith & fused lime/copper materials wired (double_bright_phase=%.3f)" % lunar_p,
		tmats.has("jj_lime_terracotta") and tmats.has("jj_lime_sulfur") and tmats.has("jj_copper") and
		mg_l != null and ms_l != null and
		float(mg_l.get_shader_parameter("lunar_phase")) >= 0.0 and float(mg_l.get_shader_parameter("lunar_phase")) <= 1.0 and
		float(ms_l.get_shader_parameter("lunar_phase")) >= 0.0 and float(ms_l.get_shader_parameter("lunar_phase")) <= 1.0)

	var hist := scene.call("_find_laid_rec", "fixed", "um.historians_cell") as Dictionary
	var py_ne := scene.call("_find_laid_rec", "fixed", "um.sightline.ring_ne") as Dictionary
	var py_ve := scene.call("_find_laid_rec", "fixed", "um.sightline.veil_s") as Dictionary
	ok("Historians Watch-Cell & Horizon Pylons placed on Sanctuary Ridge",
		not hist.is_empty() and not py_ne.is_empty() and not py_ve.is_empty())

	var um_host: Variant = scene.get("host")
	var host_title := str(um_host.get("map_title")) if um_host != null else ""
	ok("Dedicated Umapampa host minimap mounted (%s)" % host_title, um_host != null and host_title.find("UMAPAMPA") >= 0)

	var roads_out: Array = laid.get("roads_out", []) as Array
	var hamlets: Array = laid.get("hamlets", []) as Array
	var cairns: Array = laid.get("cairns", []) as Array
	var camps: Array = laid.get("camps", []) as Array
	var mcamps: Array = laid.get("maidan_camps", []) as Array
	ok("Stage U3+Maidan data present (roads=%d, hamlets=%d, cairns=%d, camps=%d, maidan_camps=%d, pieces=%d)" % [roads_out.size(), hamlets.size(), cairns.size(), camps.size(), mcamps.size(), pieces],
		roads_out.size() == 4 and hamlets.size() == 18 and cairns.size() == 6 and camps.size() == 12 and mcamps.size() == 2 and pieces >= 700)
	if not hamlets.is_empty():
		var hs: Dictionary = (hamlets[0] as Dictionary).get("site", {}) as Dictionary
		_ham_x = float(hs.get("x", -1100.0))
		_ham_z = float(hs.get("z", -1100.0))
	if not camps.is_empty():
		var cs: Dictionary = (camps[0] as Dictionary).get("site", {}) as Dictionary
		_cmp_x = float(cs.get("x", -1650.0))
		_cmp_z = float(cs.get("z", -1270.0))
	if not mcamps.is_empty():
		var mcs: Dictionary = (mcamps[0] as Dictionary).get("site", {}) as Dictionary
		_mcmp_x = float(mcs.get("x", 280.0))
		_mcmp_z = float(mcs.get("z", 280.0))

	var camp_root: Node3D = um_town.get("festival_camp_root") as Node3D
	var bright_p := float(scene.call("set_festival_mode", "double-bright"))
	var ember_mat: StandardMaterial3D = tmats.get("jj_ember_glow") as StandardMaterial3D
	var bright_e := ember_mat.emission_energy_multiplier if ember_mat != null else 0.0
	var bright_vis := camp_root != null and camp_root.visible
	var bright_cols := _count_enabled_colliders(camp_root)

	var rust_p := float(scene.call("set_festival_mode", "rust-cinder"))
	var rust_cols := _count_enabled_colliders(camp_root)

	var dark_p := float(scene.call("set_festival_mode", "double-dark"))
	var dark_e := ember_mat.emission_energy_multiplier if ember_mat != null else 9.0
	var dark_vis := camp_root.visible if camp_root != null else true
	var dark_cols := _count_enabled_colliders(camp_root)
	scene.call("set_festival_mode", "live")
	ok("Festival mode toggle drives Megalith lunar_phase, shuttering & SE Maidan camp collider toggle (bright=%.2f/%.2f/%d, rust=%.2f/%d, dark=%.2f/%.2f/%d)" % [bright_p, bright_e, bright_cols, rust_p, rust_cols, dark_p, dark_e, dark_cols],
		is_equal_approx(bright_p, 1.0) and bright_e >= 2.5 and bright_vis and bright_cols > 0 and
		absf(rust_p - 0.62) < 0.05 and rust_cols > 0 and
		is_equal_approx(dark_p, 0.0) and dark_e <= 0.2 and not dark_vis and dark_cols == 0)

	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("zero ConcavePolygonShape3D under Umapampa world root (%d)" % trimesh_n, trimesh_n == 0)
	var plaques := _count_named(scene.get("town_root"), "Plaque")
	ok("Qori & Jamtōkku lintel plaques carved (plaques=%d)" % plaques, plaques >= 15)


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


func _count_enabled_colliders(n: Node) -> int:
	if n == null:
		return 0
	var c := 1 if (n is CollisionShape3D and not (n as CollisionShape3D).disabled) else 0
	for ch in n.get_children():
		c += _count_enabled_colliders(ch)
	return c
