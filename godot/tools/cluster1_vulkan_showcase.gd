extends SceneTree
## Vulkan Forward+ Showcase & Preset Thumbnail Renderer for Cluster 1 (Yuni, Geomancers & Qiblai).

const HeroStationRig := preload("res://krator/hero_station_rig.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const StudioData := preload("res://krator/character_lab/studio_data.gd")

var out_dir: String = ""
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var peoples_by_id: Dictionary = {}
var missing_presets: Array = []
var _vloader: KratorVehiclesLoader = null
var _fauna_scene: Node3D = null
var _wagon_scene: Node3D = null

var _phase: int = 0 # 0 = missing preset thumbs, 1 = 16 showcase shots
var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

var SHOTS := [
	{"kind": "station", "id": "locus_starfish_rotary_kelly_rig", "label": "01_locus_starfish_derrick"},
	{"kind": "station", "id": "verge_naphtha_cableway_hoist_rig", "label": "02_verge_naphtha_hoist"},
	{"kind": "station", "id": "qiblai_water_great_wheel_rig", "label": "03_qiblai_great_wheel"},
	{"kind": "station", "id": "compass_lodestone_flux_theodolite_rig", "label": "04_compass_theodolite"},
	{"kind": "catalog", "node": "yuni_court_hyperboloid_throne", "label": "05_yuni_hyperboloid_throne"},
	{"kind": "catalog", "node": "geo_court_strata_relief_table", "label": "06_geo_strata_relief_table"},
	{"kind": "catalog", "node": "qiblai_court_prismarch_seat", "label": "07_qiblai_prismarch_seat"},
	{"kind": "catalog", "node": "geo_compass_ceramic_gimbal_table", "label": "08_compass_gimbal_table"},
	{"kind": "wagon", "node": "locus_naphtha_tank_wagon", "label": "09_locus_naphtha_tank_wagon"},
	{"kind": "fauna", "node": "bactrian-camel", "tack": "Slot_Tack_YuniGuild", "label": "10_camel_yuni_guild_tack"},
	{"kind": "hero", "people": "yuni", "tier": "hero_high_emmo_of_yuni", "body": "mpfb_male", "label": "11_hero_high_emmo_yuni"},
	{"kind": "hero", "people": "geomancers", "tier": "hero_locus_arch_rector", "body": "mpfb_male", "label": "12_hero_locus_arch_rector"},
	{"kind": "hero", "people": "geomancers", "tier": "hero_shell_northern_syndic", "body": "mpfb_female", "label": "13_hero_shell_syndic"},
	{"kind": "hero", "people": "xanadu", "tier": "hero_arch_prismarch_of_qiblai", "body": "mpfb_male", "label": "14_hero_arch_prismarch"},
	{"kind": "hero", "people": "yuni", "tier": "pc_yuni_white_blade_captain", "body": "mpfb_male", "label": "15_pc_yuni_white_blade"},
	{"kind": "hero", "people": "geomancers", "tier": "pc_compass_lithomancer", "body": "mpfb_female", "label": "16_pc_compass_lithomancer"},
]


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://cluster1_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PlayerAvatar.RES_THUMB_DIR))

	DisplayServer.window_set_size(Vector2i(640, 560))
	root.content_scale_size = Vector2i(640, 560)

	var parr := StudioData.load_merged_peoples()
	peoples_by_id = StudioData.build_peoples_by_id(parr)
	for p in PlayerAvatar.make_default_presets():
		var pid := String((p as Dictionary).get("id", ""))
		var tp := "%s/%s.png" % [PlayerAvatar.RES_THUMB_DIR, pid]
		if pid != "" and not FileAccess.file_exists(tp):
			missing_presets.append(p)
	if missing_presets.is_empty():
		_phase = 1

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.18, 0.22, 0.32)
	psm.sky_horizon_color = Color(0.36, 0.32, 0.28)
	psm.ground_horizon_color = Color(0.18, 0.16, 0.14)
	psm.ground_bottom_color = Color(0.09, 0.08, 0.07)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13, 0.12, 0.11)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-36.0, 34.0, 0.0)
	key.light_color = Color(1.0, 0.96, 0.90)
	key.light_energy = 1.85
	key.shadow_enabled = true
	stage_root.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20.0, -142.0, 0.0)
	rim.light_color = Color(0.76, 0.88, 1.0)
	rim.light_energy = 0.85
	stage_root.add_child(rim)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20.0, 20.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.19, 0.17, 0.15)
	fm.roughness = 0.92
	pm.material = fm
	floor_mi.mesh = pm
	stage_root.add_child(floor_mi)

	cam = Camera3D.new()
	cam.fov = 34.0
	cam.current = true
	stage_root.add_child(cam)


func _load_glb_scene(res_path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(res_path), st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


func _clear_cur() -> void:
	if _cur != null and is_instance_valid(_cur):
		stage_root.remove_child(_cur)
		_cur.free()
	_cur = Node3D.new()
	stage_root.add_child(_cur)


func _head_crest_top_y(fg: Node3D, base_scale: float) -> float:
	var top_y := 1.76 * base_scale
	var stack: Array = [fg]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		var nm := String(cur.name)
		if nm.begins_with("Hold_") or nm.begins_with("Prop_"):
			continue
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.visible and mi.mesh != null:
				var ab := mi.mesh.get_aabb()
				var xf := mi.global_transform
				for ix in 2:
					for iy in 2:
						for iz in 2:
							var wy := (xf * (ab.position + Vector3(ab.size.x * ix, ab.size.y * iy, ab.size.z * iz))).y
							if wy <= 2.35 * base_scale and wy > top_y:
								top_y = wy
		for ch in cur.get_children():
			stack.append(ch)
	return top_y


func _spawn_thumb(p: Dictionary) -> void:
	_clear_cur()
	floor_mi.visible = false
	DisplayServer.window_set_size(Vector2i(720, 880))
	root.content_scale_size = Vector2i(720, 880)
	var fg := PlayerAvatar.spawn_figure_from_preset(p, false, true)
	fg.set_process(false)
	_cur.add_child(fg)
	fg.play("")
	fg.rest_pose()
	fg.rotation.y = -0.22
	var sc := fg.size if fg.size > 0.1 else 1.0
	var y_top := _head_crest_top_y(fg, sc) + 0.055 * sc
	var y_bot := 0.78 * sc
	var span := maxf(0.88 * sc, y_top - y_bot)
	var mid_y := y_top - span * 0.50
	cam.fov = 30.0
	var dist := (span * 0.50) / tan(deg_to_rad(cam.fov * 0.5)) * 1.06
	var tgt := Vector3(0.0, mid_y, 0.0)
	cam.look_at_from_position(tgt + Vector3(0.16 * sc, 0.04 * sc, dist), tgt, Vector3.UP)


func _frame_node(n: Node3D, yaw_deg: float = 32.0, pitch_deg: float = 18.0) -> void:
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	var any_m := false
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var low_nm := String(mi.name).to_lower()
			if mi.visible and mi.mesh != null and not low_nm.contains("collider") and not low_nm.ends_with("-convcolonly"):
				var ab := mi.mesh.get_aabb()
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


func _spawn_shot(s: Dictionary) -> void:
	_clear_cur()
	floor_mi.visible = true
	DisplayServer.window_set_size(Vector2i(640, 560))
	root.content_scale_size = Vector2i(640, 560)

	var kind := String(s["kind"])
	if kind == "station":
		var rig := HeroStationRig.make(String(s["id"]))
		_cur.add_child(rig)
		rig.trigger_interaction(null)
		rig.step_station(0.45)
		_frame_node(_cur, 34.0, 20.0)
	elif kind == "catalog":
		if _vloader == null:
			_vloader = KratorVehiclesLoader.new()
		var P: Dictionary = _vloader.get_proto("catalog-props", String(s["node"]), 0)
		for s_v in (P.get("surfaces", []) as Array):
			var am: ArrayMesh = (s_v as Dictionary).get("array_mesh", null)
			if am != null:
				var mi := MeshInstance3D.new()
				mi.mesh = am
				_cur.add_child(mi)
		_frame_node(_cur, 32.0, 20.0)
	elif kind == "wagon":
		if _wagon_scene == null:
			_wagon_scene = _load_glb_scene("res://data/vehicles/cluster1_wagons.glb")
		if _wagon_scene != null:
			var wn := _wagon_scene.find_child(String(s["node"]) + "*", true, false)
			if wn == null:
				wn = _wagon_scene
			if wn is Node3D:
				var dup := (wn as Node3D).duplicate() as Node3D
				dup.transform = Transform3D.IDENTITY
				for m_ch in dup.find_children("*", "MeshInstance3D", true, false):
					var m_nm := String(m_ch.name).to_lower()
					if m_nm.ends_with("-convcolonly") or m_nm.contains("collider"):
						(m_ch as MeshInstance3D).visible = false
				_cur.add_child(dup)
		_frame_node(_cur, 36.0, 18.0)
	elif kind == "fauna":
		if _fauna_scene == null:
			_fauna_scene = _load_glb_scene("res://data/vehicles/fauna_rigged.glb")
		if _fauna_scene != null:
			var full_dup := _fauna_scene.duplicate() as Node3D
			_cur.add_child(full_dup)
			var want_tack := String(s.get("tack", ""))
			for ch_top in full_dup.get_children():
				if ch_top is Node3D:
					(ch_top as Node3D).visible = (String(ch_top.name) == String(s["node"]))
					if (ch_top as Node3D).visible:
						(ch_top as Node3D).transform = Transform3D.IDENTITY
						for tk in ch_top.find_children("Slot_Tack_*", "Node3D", true, false):
							(tk as Node3D).visible = (want_tack != "" and String(tk.name) == want_tack)
		_frame_node(_cur, 52.0, 16.0)
	elif kind == "hero":
		var pid := String(s["people"])
		var tid := String(s["tier"])
		var bid := String(s["body"])
		var fg := KratorSimCrowd.create_cached_figure(bid)
		fg.set_process(false)
		_cur.add_child(fg)
		var rec := KratorSimCrowd.build_cultural_record(101, fg.kit, pid, tid)
		if peoples_by_id.has(pid):
			StudioData.apply_outfit_set_overrides(rec, peoples_by_id[pid] as Dictionary, bid, tid)
		fg.apply(rec)
		var h_d: Dictionary = rec.get("hold", {}) if rec.get("hold") is Dictionary else {}
		if not h_d.is_empty():
			fg.hold(h_d)
		fg.play("")
		fg.rest_pose()
		_frame_node(_cur, 18.0, 10.0)


func _process(_dt: float) -> bool:
	if _phase == 0:
		if _idx >= missing_presets.size():
			_phase = 1
			_idx = 0
			_wait = 0
			return false
		if _wait == 0:
			_spawn_thumb(missing_presets[_idx] as Dictionary)
		_wait += 1
		if _wait >= 4:
			var img := root.get_viewport().get_texture().get_image()
			img.resize(180, 220, Image.INTERPOLATE_LANCZOS)
			var pid := String((missing_presets[_idx] as Dictionary)["id"])
			var tp := ProjectSettings.globalize_path("%s/%s.png" % [PlayerAvatar.RES_THUMB_DIR, pid])
			img.save_png(tp)
			print("THUMB_OK ", tp)
			_idx += 1
			_wait = 0
		return false

	if _idx >= SHOTS.size():
		_vloader = null
		if _fauna_scene != null:
			_fauna_scene.free()
		if _wagon_scene != null:
			_wagon_scene.free()
		print("CLUSTER1_SHOWCASE_DONE count=", SHOTS.size())
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(SHOTS[_idx] as Dictionary)
	_wait += 1
	if _wait >= 4:
		var img := root.get_viewport().get_texture().get_image()
		var p := "%s/%s.png" % [out_dir, String((SHOTS[_idx] as Dictionary)["label"])]
		img.save_png(p)
		print("SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
