extends SceneTree
## Vulkan 1.4 Forward+ 16-Tile Showcase for The Eternal State, Farside & Farport, Hayrant, Valley/Wheel/Yusar & Battered Isle:
## Procedural Beasts, Rigged Ancient Keeper Walkers, Vessels/Crawler, Hero Stations & 72-Sign Trailside Setpieces.

var out_dir: String = ""
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var _scene_cache: Dictionary = {}

var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

var SHOTS := [
	{"path": "res://data/vehicles/farside_battered_fauna_rigged.glb", "node": "farside_lung_octopus", "yaw": 46.0, "pitch": 18.0, "label": "01_fauna_farside_lung_octopus"},
	{"path": "res://data/vehicles/farside_battered_fauna_rigged.glb", "node": "farside_kelp_goat", "yaw": 48.0, "pitch": 14.0, "label": "02_fauna_farside_kelp_goat"},
	{"path": "res://data/vehicles/farside_battered_fauna_rigged.glb", "node": "farside_mudfish", "yaw": 48.0, "pitch": 16.0, "label": "03_fauna_farside_mudfish"},
	{"path": "res://data/vehicles/farside_battered_fauna_rigged.glb", "node": "battered_sound_seal", "yaw": 50.0, "pitch": 14.0, "label": "04_fauna_battered_sound_seal"},
	{"path": "res://data/vehicles/ancient_keeper_walkers_rigged.glb", "node": "anc_watcher", "yaw": 42.0, "pitch": 16.0, "label": "05_mech_ancient_watcher"},
	{"path": "res://data/vehicles/ancient_keeper_walkers_rigged.glb", "node": "anc_tripod", "yaw": 40.0, "pitch": 14.0, "label": "06_mech_ancient_tripod"},
	{"path": "res://data/vehicles/ancient_keeper_walkers_rigged.glb", "node": "anc_lifter", "yaw": 42.0, "pitch": 18.0, "label": "07_mech_ancient_lifter"},
	{"path": "res://data/vehicles/eternia_valley_fleet.glb", "node": "et_canal_barge", "yaw": 38.0, "pitch": 18.0, "label": "08_vessel_et_canal_barge"},
	{"path": "res://data/vehicles/eternia_valley_fleet.glb", "node": "farport_overseas_trader_hull", "yaw": 40.0, "pitch": 18.0, "label": "09_vessel_farport_overseas_hull"},
	{"path": "res://data/vehicles/eternia_valley_fleet.glb", "node": "bp_blockade_lugger", "yaw": 38.0, "pitch": 18.0, "label": "10_vessel_bp_blockade_lugger"},
	{"path": "res://data/stations/eternian_state/eternian_anker_clock_parade_rig.glb", "node": "", "yaw": 28.0, "pitch": 16.0, "label": "11_station_eternian_anker_clock"},
	{"path": "res://data/stations/eternian_state/eternian_pneumatic_tube_dispatch_rig.glb", "node": "", "yaw": 30.0, "pitch": 18.0, "label": "12_station_eternian_pneumatic_dispatch"},
	{"path": "res://data/stations/eternian_state/hayrant_cyber_totem_resonator_rig.glb", "node": "", "yaw": 30.0, "pitch": 14.0, "label": "13_station_hayrant_cyber_totem"},
	{"path": "res://data/stations/eternian_state/battered_port_tsunami_cliff_hoist_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "14_station_battered_tsunami_hoist"},
	{"path": "res://data/props/eternia_nw_valley_trailside_kit.glb", "node": "Farport_MaGeQuarantineBoundaryStele", "yaw": 26.0, "pitch": 16.0, "label": "15_trailside_farport_mage_stele"},
	{"path": "res://data/props/eternia_nw_valley_trailside_kit.glb", "node": "BatteredIsle_ChiselledLintelAndDrawdownGongWell", "yaw": 28.0, "pitch": 16.0, "label": "16_trailside_battered_chiselled_lintel"},
]


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://eternian_world_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	DisplayServer.window_set_size(Vector2i(640, 560))
	root.content_scale_size = Vector2i(640, 560)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.16, 0.21, 0.32)
	psm.sky_horizon_color = Color(0.38, 0.33, 0.28)
	psm.ground_horizon_color = Color(0.18, 0.16, 0.14)
	psm.ground_bottom_color = Color(0.09, 0.08, 0.07)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.11, 0.13)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.42
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, 34.0, 0.0)
	key.light_color = Color(1.0, 0.96, 0.90)
	key.light_energy = 1.90
	key.shadow_enabled = true
	stage_root.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-22.0, -140.0, 0.0)
	rim.light_color = Color(0.76, 0.88, 1.0)
	rim.light_energy = 0.90
	stage_root.add_child(rim)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120.0, 120.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.18, 0.16, 0.15)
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
				if ab.size.length() < 120.0:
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
	var rad := maxf(0.45, maxf(sz.y * 0.56, maxf(sz.x, sz.z) * 0.50))
	cam.fov = 34.0
	var dist := rad / tan(deg_to_rad(cam.fov * 0.5)) * 1.16
	var yr := deg_to_rad(yaw_deg)
	var pr := deg_to_rad(pitch_deg)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _spawn_shot(s: Dictionary) -> void:
	_clear_cur()
	floor_mi.visible = true
	var src_g := _get_glb(String(s["path"]))
	if src_g != null:
		var node_nm := String(s.get("node", ""))
		var nd_g: Node3D = null
		if node_nm != "":
			nd_g = src_g.find_child(node_nm + "*", true, false) as Node3D
		if nd_g == null:
			nd_g = src_g
		var dup_g := nd_g.duplicate() as Node3D
		dup_g.transform = Transform3D.IDENTITY
		_hide_colliders(dup_g)
		_cur.add_child(dup_g)
	_frame_node(_cur, float(s.get("yaw", 30.0)), float(s.get("pitch", 18.0)))


func _process(_dt: float) -> bool:
	if _idx >= SHOTS.size():
		for sc_v in _scene_cache.values():
			if sc_v != null and is_instance_valid(sc_v):
				(sc_v as Node).free()
		_scene_cache.clear()
		print("ETERNIAN_SHOWCASE_DONE count=", SHOTS.size())
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(SHOTS[_idx] as Dictionary)
	_wait += 1
	if _wait >= 5:
		var img := root.get_viewport().get_texture().get_image()
		var p := "%s/%s.png" % [out_dir, String((SHOTS[_idx] as Dictionary)["label"])]
		img.save_png(p)
		print("ETERNIAN_SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
