extends SceneTree
## Vulkan 1.4 Forward+ 16-Tile Showcase for Longsong Monastery (Centerpieces, Shaders, World Props, Cham Masks/Fits, Extraplanar Vault & 24 Clips).

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const ItemCatalog := preload("res://krator/item_catalog.gd")

var out_dir: String = ""
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var peoples_by_id: Dictionary = {}
var _scene_cache: Dictionary = {}

var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

var SHOTS := [
	{"kind": "wheel", "fractured": false, "label": "01_procrastinator_wheel_intact"},
	{"kind": "wheel", "fractured": true, "label": "02_procrastinator_wheel_fractured"},
	{"kind": "vault_xp", "tier": "ls_001_chronophage", "label": "03_vault_seal_ls001_chronophage"},
	{"kind": "glb", "path": "res://data/oidong/longsong_krator_map_table.glb", "node": "KratorWorldMapTable", "yaw": 18.0, "pitch": 34.0, "label": "04_krator_world_map_table"},
	{"kind": "cham_stage", "label": "05_cataclysm_mandala_and_brazier"},
	{"kind": "glb", "path": "res://data/oidong/longsong_ops_kit.glb", "node": "LizardmenAnomalyMeter", "yaw": 28.0, "pitch": 16.0, "label": "06_lizardmen_anomaly_meter"},
	{"kind": "glb", "path": "res://data/oidong/longsong_ops_kit.glb", "node": "RadioConsole", "yaw": 26.0, "pitch": 18.0, "label": "07_salvaged_radio_console"},
	{"kind": "glb", "path": "res://data/oidong/shingkha_geomancers_lodge.glb", "node": "ShingkhaGeomancersLodge", "yaw": 34.0, "pitch": 18.0, "label": "08_shingkha_geomancers_lodge"},
	{"kind": "glb", "path": "res://data/oidong/longsong_affairs_kit.glb", "node": "DiplomaticPavilion", "yaw": 32.0, "pitch": 18.0, "label": "09_diplomatic_pavilion"},
	{"kind": "glb", "path": "res://data/oidong/longsong_econ_kit.glb", "node": "ChronoArtisanWorkbench", "yaw": 28.0, "pitch": 20.0, "label": "10_chrono_artisan_workbench"},
	{"kind": "trade", "id": "mini_procrastinator", "label": "11_mini_procrastinator_cargo"},
	{"kind": "char", "people": "historians", "tier": "cham_01_sky_watcher", "body": "mpfb_male", "clip": "cham_precession", "t": 1.6, "label": "12_cham_01_sky_watcher"},
	{"kind": "char", "people": "historians", "tier": "cham_02_shatterer", "body": "mpfb_female", "clip": "cham_shatter_leap", "t": 2.1, "label": "13_cham_02_shatterer"},
	{"kind": "char", "people": "historians", "tier": "cham_06_chrono_binder_east", "body": "mpfb_male", "clip": "cham_seal_binding", "t": 2.4, "label": "14_cham_06_chrono_binder"},
	{"kind": "char", "people": "historians", "tier": "order_clockwork_watchmaker", "body": "mpfb_female", "clip": "artisan_clockwork_tinker", "t": 1.5, "label": "15_order_clockwork_watchmaker"},
	{"kind": "char", "people": "historians", "tier": "ops_radio_archivist", "body": "mpfb_male", "clip": "ops_radio_tune", "t": 1.8, "label": "16_ops_radio_archivist"},
]


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://longsong_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	DisplayServer.window_set_size(Vector2i(640, 560))
	root.content_scale_size = Vector2i(640, 560)

	var parr := StudioData.load_merged_peoples()
	peoples_by_id = StudioData.build_peoples_by_id(parr)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.14, 0.18, 0.28)
	psm.sky_horizon_color = Color(0.34, 0.29, 0.25)
	psm.ground_horizon_color = Color(0.16, 0.14, 0.12)
	psm.ground_bottom_color = Color(0.08, 0.07, 0.06)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.11, 0.10, 0.12)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.45
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, 32.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 1.85
	key.shadow_enabled = true
	stage_root.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20.0, -142.0, 0.0)
	rim.light_color = Color(0.74, 0.86, 1.0)
	rim.light_energy = 0.85
	stage_root.add_child(rim)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(36.0, 36.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.17, 0.15, 0.14)
	fm.roughness = 0.92
	pm.material = fm
	floor_mi.mesh = pm
	stage_root.add_child(floor_mi)

	cam = Camera3D.new()
	cam.fov = 34.0
	cam.current = true
	stage_root.add_child(cam)


func _get_glb(res_path: String) -> Node3D:
	if _scene_cache.has(res_path):
		return _scene_cache[res_path] as Node3D
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(res_path), st) != OK:
		push_error("Failed loading GLB: " + res_path)
		return null
	var sc := doc.generate_scene(st) as Node3D
	_scene_cache[res_path] = sc
	return sc


func _hide_colliders(n: Node3D) -> void:
	for m_v in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m_v as MeshInstance3D
		var low := String(mi.name).to_lower()
		if low.ends_with("-convcolonly") or low.contains("collider"):
			mi.visible = false


func _clear_cur() -> void:
	if _cur != null and is_instance_valid(_cur):
		stage_root.remove_child(_cur)
		_cur.free()
	_cur = Node3D.new()
	stage_root.add_child(_cur)


func _frame_node(n: Node3D, yaw_deg: float = 30.0, pitch_deg: float = 18.0) -> void:
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	var any_m := false
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Node3D and not (cur as Node3D).visible:
			continue
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var low_nm := String(mi.name).to_lower()
			if mi.visible and mi.mesh != null and not low_nm.contains("collider") and not low_nm.ends_with("-convcolonly"):
				var ab := mi.mesh.get_aabb()
				if ab.size.length() < 40.0:
					var xf := mi.global_transform
					for ix in 2:
						for iy in 2:
							for iz in 2:
								var p := xf * (ab.position + Vector3(ab.size.x * ix, ab.size.y * iy, ab.size.z * iz))
								bmin = bmin.min(p)
								bmax = bmax.max(p)
								any_m = true
		for ch in cur.get_children():
			stack.append(ch)
	if not any_m:
		bmin = Vector3(-0.8, 0.0, -0.8)
		bmax = Vector3(0.8, 1.8, 0.8)
	var ctr := (bmin + bmax) * 0.5
	var sz := (bmax - bmin)
	var rad := maxf(0.45, maxf(sz.y * 0.58, maxf(sz.x, sz.z) * 0.52))
	cam.fov = 34.0
	var dist := rad / tan(deg_to_rad(cam.fov * 0.5)) * 1.18
	var yr := deg_to_rad(yaw_deg)
	var pr := deg_to_rad(pitch_deg)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _spawn_figure(pid: String, tid: String, bid: String, clip: String, seek_t: float) -> Node3D:
	var fg := KratorSimCrowd.create_cached_figure(bid)
	_cur.add_child(fg)
	var rec := KratorSimCrowd.build_cultural_record(202, fg.kit, pid, tid)
	if peoples_by_id.has(pid):
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id[pid] as Dictionary, bid, tid)
	fg.apply(rec)
	var h_d: Dictionary = rec.get("hold", {}) if rec.get("hold") is Dictionary else {}
	if not h_d.is_empty():
		fg.hold(h_d)
	if clip != "" and fg.player != null and fg.player.has_animation(clip):
		fg.play(clip)
		fg.player.seek(seek_t, true)
	else:
		fg.play("")
		fg.rest_pose()
	return fg


func _spawn_shot(s: Dictionary) -> void:
	_clear_cur()
	floor_mi.visible = true
	var kind := String(s["kind"])

	if kind == "wheel":
		var src := _get_glb("res://data/oidong/longsong_procrastinator_wheel.glb")
		if src != null:
			var dup := src.duplicate() as Node3D
			_hide_colliders(dup)
			var frac := bool(s["fractured"])
			var g_int := dup.find_child("WheelIntactGroup*", true, false) as Node3D
			var g_fr := dup.find_child("WheelFracturedGroup*", true, false) as Node3D
			if g_int != null:
				g_int.visible = not frac
			if g_fr != null:
				g_fr.visible = frac
			_cur.add_child(dup)
		_frame_node(_cur, 28.0, 14.0)

	elif kind == "vault_xp":
		var src_v := _get_glb("res://data/oidong/longsong_vault_seals_kit.glb")
		if src_v != null:
			for nm in ["VaultLattice_Intact", "SealPedestal_Base", "SealPlaque_LS001"]:
				var nd := src_v.find_child(nm + "*", true, false) as Node3D
				if nd != null:
					var d := nd.duplicate() as Node3D
					d.transform = Transform3D.IDENTITY
					if nm == "SealPlaque_LS001":
						d.position = Vector3(1.15, 0.0, 1.35)
					_hide_colliders(d)
					_cur.add_child(d)
		var xp_fg := _spawn_figure("extraplanar", String(s["tier"]), "mpfb_male", "xp_frozen_strain", 1.2)
		xp_fg.position = Vector3(0.0, 0.42, 0.0)
		xp_fg.scale = Vector3.ONE * 1.65
		cam.fov = 34.0
		cam.look_at_from_position(Vector3(3.2, 3.1, 8.8), Vector3(0.0, 2.3, 0.0), Vector3.UP)

	elif kind == "cham_stage":
		var src_c := _get_glb("res://data/oidong/longsong_cham_stage.glb")
		if src_c != null:
			var dup_c := src_c.duplicate() as Node3D
			_hide_colliders(dup_c)
			var fl := dup_c.find_child("ActFlameCore*", true, false) as MeshInstance3D
			if fl != null:
				var sm_f := ShaderMaterial.new()
				sm_f.shader = load("res://shaders/longsong_ritual_brazier.gdshader")
				fl.material_override = sm_f
			var smk := dup_c.find_child("IncenseSmokePlume*", true, false) as MeshInstance3D
			if smk != null:
				var sm_s := ShaderMaterial.new()
				sm_s.shader = load("res://shaders/longsong_incense_smoke.gdshader")
				smk.material_override = sm_s
			_cur.add_child(dup_c)
		_frame_node(_cur, 26.0, 32.0)

	elif kind == "glb":
		var src_g := _get_glb(String(s["path"]))
		if src_g != null:
			var nd_g := src_g.find_child(String(s["node"]) + "*", true, false) as Node3D
			if nd_g == null:
				nd_g = src_g
			var dup_g := nd_g.duplicate() as Node3D
			dup_g.transform = Transform3D.IDENTITY
			_hide_colliders(dup_g)
			_cur.add_child(dup_g)
		_frame_node(_cur, float(s.get("yaw", 30.0)), float(s.get("pitch", 18.0)))

	elif kind == "trade":
		var cat := ItemCatalog.shared()
		var prop_n := cat.instantiate_storage_container(String(s["id"]), {}, false, 1, "longsong")
		_cur.add_child(prop_n)
		_frame_node(_cur, 32.0, 22.0)

	elif kind == "char":
		_spawn_figure(String(s["people"]), String(s["tier"]), String(s["body"]), String(s["clip"]), float(s.get("t", 1.0)))
		_frame_node(_cur, 18.0, 10.0)


func _process(_dt: float) -> bool:
	if _idx >= SHOTS.size():
		for sc_v in _scene_cache.values():
			if sc_v != null and is_instance_valid(sc_v):
				(sc_v as Node).free()
		_scene_cache.clear()
		print("LONGSONG_SHOWCASE_DONE count=", SHOTS.size())
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(SHOTS[_idx] as Dictionary)
	_wait += 1
	if _wait >= 5:
		var img := root.get_viewport().get_texture().get_image()
		var p := "%s/%s.png" % [out_dir, String((SHOTS[_idx] as Dictionary)["label"])]
		img.save_png(p)
		print("LONGSONG_SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
