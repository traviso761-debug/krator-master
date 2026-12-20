extends SceneTree
## Airuna Stages A1–A5 full town, town centre, upland drove network, & Hill Talei kit headless test:
##   & <godot> --headless --path godot --script res://tests/airuna_test.gd

const KMegalith := preload("res://krator/kmegalith.gd")
const HtArch := preload("res://hill_talei/ht_arch.gd")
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
var _smithy_check_done := false
var _forge: Node3D = null
var _last_block := ""


func _forge_rig() -> Node3D:
	for r_v: Variant in (scene.get("hero_stations") as Array):
		var r := r_v as Node3D
		if r != null and str(r.get("station_id")) == "htalei_burdinola_forge_station":
			return r
	return null


## the town centre: every centre piece laid, the forge seated on the smithy's floor (not the bare ground), and the walker
## reaching it from the square through the open front
func _check_centre() -> void:
	var ht_town: RefCounted = scene.get("town")
	var laid: Dictionary = ht_town.get("laid") as Dictionary
	var kinds := {}
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var k := str((f_v as Dictionary).get("kind", ""))
		kinds[k] = int(kinds.get(k, 0)) + 1
	ok("Airuna town centre laid (square=%d, well=%d, stones=%d, halls=%d, smithy=%d, stalls=%d)" % [
		int(kinds.get("plaza_core", 0)), int(kinds.get("well", 0)), int(kinds.get("menhirs", 0)),
		int(kinds.get("market_hall", 0)), int(kinds.get("smithy", 0)), int(kinds.get("stall", 0))],
		int(kinds.get("plaza_core", 0)) == 1 and int(kinds.get("well", 0)) == 1 and int(kinds.get("menhirs", 0)) == 1 and
		int(kinds.get("market_hall", 0)) >= 3 and int(kinds.get("smithy", 0)) == 1 and int(kinds.get("stall", 0)) >= 8)
	var seats: Dictionary = ht_town.get("station_seats") as Dictionary
	var fr := _forge_rig()
	var seat: Dictionary = seats.get("htalei_burdinola_forge_station", {}) as Dictionary
	var sp: Vector3 = seat.get("pos", Vector3.INF)
	var gy := float(scene.call("height_at", sp.x, sp.z)) if sp != Vector3.INF else 0.0
	var on_floor := false
	if fr != null and sp != Vector3.INF:
		# the smithy's floor under the forge: a ray down from above the seat hits the plinth at the seat's height
		var space := (scene as Node3D).get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(sp + Vector3(0.0, 1.0, 0.0) + Vector3(0.0, 0.0, 0.0), sp + Vector3(0.0, -2.0, 0.0))
		q.exclude = []
		var hit := space.intersect_ray(q)
		on_floor = not hit.is_empty() and absf(float((hit["position"] as Vector3).y) - sp.y) < 0.6
	ok("Burdinola forge seated in the smithy (seat=%s, rig=%s, floor %.2f m over ground, floor hit=%s)" % [
		str(sp), str(fr.global_position) if fr != null else "-", sp.y - gy, on_floor],
		fr != null and sp != Vector3.INF and fr.global_position.distance_to(sp) < 0.05 and str(seat.get("building", "")) == "ai.core.smithy" and
		sp.y >= gy - 0.05)
	# the perimeter mural closes on itself: the two faces at a corner share u, and at the wrap corner u differs by whole columns
	var fn: Callable = HtArch._make_mural_uv_fn("drystone_teal", {"id": "ai.test.corner"}, -5.0, 5.0, -3.0, 3.0, 2.0)
	var dec := func(w: Vector4) -> Vector2:
		return Vector2(w.x, fmod(w.z, 64.0))
	var a: Vector2 = dec.call(fn.call("drystone_teal", Vector3(5.0, 1.0, -3.0), Vector3(5.0, 1.0, 0.0), Vector3.RIGHT))
	var b: Vector2 = dec.call(fn.call("drystone_teal", Vector3(5.0, 1.0, -3.0), Vector3(0.0, 1.0, -3.0), Vector3.FORWARD))
	var c0: Vector2 = dec.call(fn.call("drystone_teal", Vector3(5.0, 1.0, 3.0), Vector3(5.0, 1.0, 0.0), Vector3.RIGHT))
	var c1: Vector2 = dec.call(fn.call("drystone_teal", Vector3(5.0, 1.0, 3.0), Vector3(0.0, 1.0, 3.0), Vector3.BACK))
	ok("painted walls' perimeter mural wraps the corners seamlessly (corner du=%.4f, wrap du=%.4f over n=%d columns)" % [a.x - b.x, c1.x - c0.x, int(a.y)],
		absf(a.x - b.x) < 1e-3 and a.y >= 1.0 and absf((c1.x - c0.x) - a.y) < 1e-3)
	# exterior only: the room's inner walls (and the reveals) take the plain limewash code, never a mural coordinate
	# the mural's codes ride in UV2, so UV stays small enough for its float precision (packed into UV.x, up to ~32,000,
	# the pattern crawled under a sub-millimetre camera move: the rendered z-fighting check's Airuna gables, 2026-12-15)
	var w_far: Vector4 = fn.call("drystone_teal", Vector3(-5.0, 4.0, 2.9), Vector3(-5.0, 4.0, 0.0), Vector3.LEFT)
	ok("painted walls' mural UV stays small, its codes in UV2 (uv=(%.2f, %.2f), code=(%.0f, %.0f))" % [w_far.x, w_far.y, w_far.z, w_far.w],
		absf(w_far.x) < 128.0 and absf(w_far.y) < 32.0 and w_far.z >= 1.0)
	var in_x: Vector2 = fn.call("drystone_teal", Vector3(4.35, 1.0, 0.5), Vector3(4.35, 1.0, 0.0), Vector3.LEFT)
	var in_z: Vector2 = fn.call("drystone_teal", Vector3(1.0, 1.0, -2.35), Vector3(0.0, 1.0, -2.35), Vector3.BACK)
	var reveal: Vector2 = fn.call("drystone_teal", Vector3(5.0, 1.0, 0.6), Vector3(4.7, 1.0, 0.6), Vector3.BACK)
	ok("no murals inside: inner walls & reveals are plain limewash (inner x=%s, inner z=%s, reveal=%s)" % [str(in_x), str(in_z), str(reveal)],
		in_x == HtArch.PLAIN_UV and in_z == HtArch.PLAIN_UV and reveal == HtArch.PLAIN_UV)


func _check_smithy_walk() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var d := Vector2(w.global_position.x - _forge.global_position.x, w.global_position.z - _forge.global_position.z).length()
	var fwd := Vector2(_forge.global_position.x - w.global_position.x, _forge.global_position.z - w.global_position.z).normalized()
	var near: Node3D = KratorHeroStationRig.find_nearest_interactable(scene.get("hero_stations") as Array, w.global_position + Vector3(0.0, 1.0, 0.0), 4.2, fwd)
	ok("walker walks from the square into the smithy up to the forge (d=%.2f m, dy=%.2f m, on_floor=%s, [E] target=%s, blocked by %s, at %s)" % [
		d, w.global_position.y - _forge.global_position.y, w.is_on_floor(), str(near.get("station_id")) if near != null else "none", _last_block, str(w.global_position)],
		d < 2.6 and absf(w.global_position.y - _forge.global_position.y) < 0.5 and w.is_on_floor() and near == _forge)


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
		_check_centre()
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
		# the smithy walk-up: from the square in front of the smithy, straight in through its open front to the forge
		_forge = _forge_rig()
		if _forge != null:
			scene.call("_place_walker", _forge.global_position.x, _forge.global_position.z - 7.0)
	if frame > 140 and frame < 170 and _forge != null:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	if frame >= 170 and frame < 330 and _forge != null:
		var wf: CharacterBody3D = scene.get("walker")
		var to_f := _forge.global_position - wf.global_position
		to_f.y = 0.0
		var spd := 2.6 if to_f.length() > 1.4 else 0.0
		var dir := to_f.normalized() if to_f.length() > 0.01 else Vector3.ZERO
		wf.velocity = Vector3(dir.x * spd, -3.0, dir.z * spd)
		wf.move_and_slide()
		for ci in range(wf.get_slide_collision_count()):
			var col := wf.get_slide_collision(ci)
			if absf(col.get_normal().y) < 0.5 and col.get_collider() is Node:
				_last_block = "%s @ %s" % [str((col.get_collider() as Node).get_path()).get_slice("/", 6) + "/" + str((col.get_collider() as Node).name), str(col.get_position())]
	if frame == 330 and not _smithy_check_done:
		_smithy_check_done = true
		_check_smithy_walk()
	if _walk_check_done and _smithy_check_done and (fn_done or frame >= 900):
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
