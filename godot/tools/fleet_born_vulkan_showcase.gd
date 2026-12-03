extends SceneTree
## Non-Headless Vulkan Forward+ Showcase for Fleet-Born (cFlīt-qBōn) & Shore-Kin:
##   Batch 1 (16 tiles): Close-up Dive-Lineage Face Portraits (plum-indigo sclerae/lips, nictitating inner lids, valved nostrils vs Shore-Kin) + Full-Body 1K PBR Wardrobes & Non-Ferrous Props
##   Batch 2 (16 tiles): 5 Specialist Vessels (89m-89q), 2 Rigged Pelagic Fauna, Hero Stations, Trade Cargo & Shoal Setpieces

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

var out_dir: String = ""
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var _scene_cache: Dictionary = {}
var _peoples_by_id: Dictionary = {}

var _all_jobs: Array = []
var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

const CHAR_SHOTS := [
	{"kind": "char", "people": "cflit_qbon", "tier": "pc_fleetborn_trench_diver", "sex": "male", "skin": "#dfe6ed", "closeup": true, "clip": "rest", "yaw": 8.0, "pitch": 3.0, "label": "c01_portrait_beluga_pearl_diver"},
	{"kind": "char", "people": "cflit_qbon", "tier": "pc_fleetborn_trench_diver", "sex": "female", "skin": "#dfa6ae", "nict": 0.72, "closeup": true, "clip": "rest", "yaw": -8.0, "pitch": 3.0, "label": "c02_portrait_amazon_boto_pink_diver"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_trench_free_diver", "sex": "male", "skin": "#8f857b", "closeup": true, "clip": "rest", "yaw": 8.0, "pitch": 3.0, "label": "c03_portrait_dugong_taupe_diver"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_trench_free_diver", "sex": "female", "skin": "#2b3544", "closeup": true, "clip": "rest", "yaw": -8.0, "pitch": 3.0, "label": "c04_portrait_humpback_slate_diver"},
	{"kind": "char", "people": "cflit_qbon", "tier": "pc_fleetborn_trench_diver", "sex": "male", "skin": "#dfe6ed", "closeup": false, "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c05_pc_trench_diver_beluga"},
	{"kind": "char", "people": "cflit_qbon", "tier": "pc_unshackled_chain_cutter", "sex": "female", "skin": "#dfa6ae", "closeup": false, "clip": "idle", "yaw": -18.0, "pitch": 8.0, "label": "c06_pc_unshackled_boto_pink"},
	{"kind": "char", "people": "cflit_qbon", "tier": "npc_qdip_cwad_warden_keel_brine", "sex": "male", "skin": "#2b3544", "closeup": false, "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c07_npc_warden_keel_brine_humpback"},
	{"kind": "char", "people": "cflit_qbon", "tier": "npc_cflit_smelt_master_tide_swell", "sex": "female", "skin": "#8f857b", "closeup": false, "clip": "idle", "yaw": -16.0, "pitch": 8.0, "label": "c08_npc_smelt_master_dugong"},
	{"kind": "char", "people": "cflit_qbon", "tier": "npc_arcoforte_caretaker_speaker", "sex": "male", "skin": "#c6d0db", "closeup": false, "clip": "idle", "yaw": 16.0, "pitch": 8.0, "label": "c09_npc_caretaker_speaker"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_brucite_vent_harvester", "sex": "female", "skin": "#c48793", "closeup": false, "clip": "idle", "yaw": -20.0, "pitch": 8.0, "label": "c10_fb_brucite_vent_harvester"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_boarder_chain_ward", "sex": "male", "skin": "#36404e", "closeup": false, "clip": "idle", "yaw": 22.0, "pitch": 8.0, "label": "c11_fb_boarder_chain_ward"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_lithophone_tide_cantor", "sex": "female", "skin": "#dfe6ed", "closeup": false, "clip": "cflit_lithophone_duet_strike", "yaw": -16.0, "pitch": 8.0, "label": "c12_fb_lithophone_tide_cantor"},
	{"kind": "char", "people": "cflit_qbon", "tier": "fb_hydrophone_tsunami_watch", "sex": "male", "skin": "#545e6b", "closeup": false, "clip": "cflit_semaphore_wave", "yaw": 16.0, "pitch": 8.0, "label": "c13_fb_hydrophone_tsunami_watch"},
	{"kind": "char", "people": "shore_kin", "tier": "npc_shorekin_byssus_syndic", "sex": "female", "closeup": false, "clip": "sk_byssus_spindle_twist", "yaw": 16.0, "pitch": 8.0, "label": "c14_npc_shorekin_byssus_syndic"},
	{"kind": "char", "people": "shore_kin", "tier": "sk_kauri_chute_logger", "sex": "male", "closeup": false, "clip": "sk_kauri_peavey_heave", "yaw": -18.0, "pitch": 8.0, "label": "c15_sk_kauri_chute_logger"},
	{"kind": "char", "people": "shore_kin", "tier": "sk_paktong_customs_weigher", "sex": "male", "closeup": false, "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c16_sk_paktong_customs_weigher"},
]

const WORLD_SHOTS := [
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_deep_ward_vessels.glb", "node": "arkBellScow", "yaw": 38.0, "pitch": 20.0, "label": "w01_vessel_ark_bell_scow"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_deep_ward_vessels.glb", "node": "arkHydroSkiff", "yaw": 40.0, "pitch": 18.0, "label": "w02_vessel_ark_hydro_skiff"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_deep_ward_vessels.glb", "node": "arkCisternHulk", "yaw": 36.0, "pitch": 20.0, "label": "w03_vessel_ark_cistern_hulk"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_deep_ward_vessels.glb", "node": "arkBarterLighter", "yaw": 38.0, "pitch": 18.0, "label": "w04_vessel_ark_barter_lighter"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_deep_ward_vessels.glb", "node": "skByssusProa", "yaw": 40.0, "pitch": 18.0, "label": "w05_vessel_sk_byssus_proa"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_pelagic_fauna_rigged.glb", "node": "fb_click_porpoise", "yaw": 52.0, "pitch": 14.0, "label": "w06_fauna_fb_click_porpoise"},
	{"kind": "glb", "path": "res://data/vehicles/fleetborn_pelagic_fauna_rigged.glb", "node": "fb_drownlands_trench_ray", "yaw": 42.0, "pitch": 26.0, "label": "w07_fauna_fb_drownlands_trench_ray"},
	{"kind": "glb", "path": "res://data/stations/fleet_born/fb_trench_hydrophone_tsunami_gong_rig.glb", "node": "", "yaw": 30.0, "pitch": 16.0, "label": "w08_station_hydrophone_tsunami_gong"},
	{"kind": "glb", "path": "res://data/stations/fleet_born/fb_moonpool_nephrite_dive_winch_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "w09_station_moonpool_dive_winch"},
	{"kind": "glb", "path": "res://data/stations/fleet_born/fb_paktong_bellows_smelt_hearth_rig.glb", "node": "", "yaw": 30.0, "pitch": 18.0, "label": "w10_station_paktong_bellows_smelt"},
	{"kind": "glb", "path": "res://data/stations/fleet_born/fb_seven_bar_nephrite_lithophone_rig.glb", "node": "", "yaw": 28.0, "pitch": 16.0, "label": "w11_station_seven_bar_lithophone"},
	{"kind": "glb", "path": "res://data/stations/fleet_born/dw_sacrificial_nickel_ash_retort_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "w12_station_nickel_ash_retort"},
	{"kind": "glb", "path": "res://data/props/trade/frost_coral_brine_carboy.glb", "node": "", "yaw": 34.0, "pitch": 20.0, "label": "w13_cargo_frost_coral_carboy"},
	{"kind": "glb", "path": "res://data/props/trade/paktong_ingot_nephrite_cradle.glb", "node": "", "yaw": 34.0, "pitch": 22.0, "label": "w14_cargo_paktong_ingot_cradle"},
	{"kind": "glb", "path": "res://data/props/fleetborn_drownlands_trailside_kit.glb", "node": "DW_CyclopeanNephriteMooringRing", "yaw": 30.0, "pitch": 18.0, "label": "w15_setpiece_nephrite_mooring_ring"},
	{"kind": "glb", "path": "res://data/props/fleetborn_drownlands_trailside_kit.glb", "node": "DW_ProuTorreWaveSplitterBeacon", "yaw": 32.0, "pitch": 16.0, "label": "w16_setpiece_prou_torre_beacon"},
]


func _initialize() -> void:
	var chars_only := false
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a: String = raw.strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a == "--chars-only":
			chars_only = true
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://fleet_born_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	for p_v: Variant in KCharNativeKits.load_merged_peoples_array("res://data/characters"):
		var pd: Dictionary = p_v as Dictionary
		if pd.has("id"):
			_peoples_by_id[String(pd["id"])] = pd

	for s1: Dictionary in CHAR_SHOTS:
		_all_jobs.append(s1)
	if not chars_only:
		for s2: Dictionary in WORLD_SHOTS:
			_all_jobs.append(s2)

	DisplayServer.window_set_size(Vector2i(760, 680))
	root.content_scale_size = Vector2i(760, 680)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.13, 0.22, 0.34)
	psm.sky_horizon_color = Color(0.32, 0.38, 0.42)
	psm.ground_horizon_color = Color(0.14, 0.17, 0.19)
	psm.ground_bottom_color = Color(0.07, 0.09, 0.11)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.12, 0.15)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.40
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-34.0, 30.0, 0.0)
	key.light_color = Color(1.0, 0.97, 0.92)
	key.light_energy = 1.95
	key.shadow_enabled = true
	stage_root.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18.0, -135.0, 0.0)
	fill.light_color = Color(0.72, 0.88, 1.0)
	fill.light_energy = 0.92
	stage_root.add_child(fill)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120.0, 120.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.15, 0.17, 0.19)
	fm.roughness = 0.90
	pm.material = fm
	floor_mi.mesh = pm
	stage_root.add_child(floor_mi)

	cam = Camera3D.new()
	cam.fov = 32.0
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
	for m_v: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m_v as MeshInstance3D
		var low := String(mi.name).to_lower()
		if low.ends_with("-convcolonly") or low.contains("collider"):
			mi.visible = false


func _clear_cur() -> void:
	if _cur != null and is_instance_valid(_cur):
		stage_root.remove_child(_cur)
		_cur.free()
	KCharFigure._cache.clear()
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
		for ch: Node in cur.get_children():
			stack.append(ch)
	if not any_m:
		bmin = Vector3(-0.8, 0.0, -0.8)
		bmax = Vector3(0.8, 1.8, 0.8)
	var ctr := (bmin + bmax) * 0.5
	var sz := (bmax - bmin)
	var rad := maxf(0.45, maxf(sz.y * 0.56, maxf(sz.x, sz.z) * 0.50))
	cam.fov = 32.0
	var dist := rad / tan(deg_to_rad(cam.fov * 0.5)) * 1.15
	var yr := deg_to_rad(yaw_deg)
	var pr := deg_to_rad(pitch_deg)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _spawn_char_shot(s: Dictionary) -> void:
	_clear_cur()
	var pid: String = String(s["people"])
	var tid: String = String(s["tier"])
	var sex: String = String(s["sex"])
	var body_id: String = "mpfb_female" if sex == "female" else "mpfb_male"
	var fig := KCharFigure.new()
	fig.load_body("res://data/characters", body_id)
	KCharNativeKits.merge_props_map("res://data/characters", fig.props)
	_cur.add_child(fig)

	var ppl: Dictionary = _peoples_by_id.get(pid, {}) as Dictionary
	var rec: Dictionary = KChar.stranger(42 + _idx * 7, fig.kit, ppl)
	rec["people"] = pid
	rec["sex"] = sex
	if s.has("skin"):
		rec["skin"] = s["skin"]
	if pid == "cflit_qbon":
		rec["hair"] = null
		rec["beard"] = null
	var outfits_all: Dictionary = ppl.get("outfits", {}) as Dictionary
	var sex_dict: Dictionary = outfits_all.get(sex, {}) as Dictionary
	var chosen_v: Variant = sex_dict.get(tid, {})
	var chosen: Dictionary = chosen_v as Dictionary if chosen_v is Dictionary else {}
	var arm_dict: Dictionary = {}
	for sl: String in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
		if chosen.has(sl) and chosen[sl] != null:
			arm_dict[sl] = chosen[sl]
	if not arm_dict.is_empty():
		rec["armour"] = arm_dict
	if chosen.has("mods") and chosen["mods"] is Array:
		rec["mods"] = (chosen["mods"] as Array).duplicate(true)
	if bool(s.get("closeup", false)):
		rec["beard"] = null
		if pid == "shore_kin" and rec.get("armour") is Dictionary:
			(rec["armour"] as Dictionary).erase("head")
	if ppl.has("sclera_color"):
		rec["sclera_color"] = ppl["sclera_color"]
	if ppl.has("nictitating"):
		rec["nictitating"] = ppl["nictitating"]
	if s.has("nict"):
		rec["nictitating"] = float(s["nict"])
	if ppl.has("lip_color"):
		rec["lip_color"] = ppl["lip_color"]
	if ppl.has("nail_color"):
		rec["nail_color"] = ppl["nail_color"]

	fig.apply(rec)
	var hold_v: Variant = chosen.get("hold", chosen.get("props", null))
	if not bool(s.get("closeup", false)) and hold_v is Dictionary:
		fig.hold(hold_v as Dictionary)
	var clip_nm: String = String(s.get("clip", "idle"))
	if clip_nm == "rest":
		fig.rest_pose()
	else:
		fig.play(clip_nm)
		for _step_i in 18:
			fig._process(1.0 / 30.0)

	if bool(s.get("closeup", false)):
		floor_mi.visible = false
		var head_idx: int = fig.skeleton.find_bone("Head")
		var head_pos: Vector3 = Vector3(0.0, 1.58, 0.0)
		if head_idx >= 0:
			head_pos = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(head_idx).origin + Vector3(0.0, 0.065, 0.0)
		cam.fov = 22.0
		var yr := deg_to_rad(float(s.get("yaw", 8.0)))
		var pr := deg_to_rad(float(s.get("pitch", 3.0)))
		var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
		cam.look_at_from_position(head_pos + dir * 0.72, head_pos, Vector3.UP)
	else:
		floor_mi.visible = true
		cam.fov = 30.0
		var ctr := Vector3(0.0, 0.93, 0.0)
		var yr2 := deg_to_rad(float(s.get("yaw", 18.0)))
		var pr2 := deg_to_rad(float(s.get("pitch", 8.0)))
		var dir2 := Vector3(sin(yr2) * cos(pr2), sin(pr2), cos(yr2) * cos(pr2))
		cam.look_at_from_position(ctr + dir2 * 3.65, ctr, Vector3.UP)


func _spawn_glb_shot(s: Dictionary) -> void:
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
	if _idx >= _all_jobs.size():
		for sc_v: Variant in _scene_cache.values():
			if sc_v != null and is_instance_valid(sc_v):
				(sc_v as Node).free()
		_scene_cache.clear()
		print("FLEET_BORN_SHOWCASE_DONE count=", _all_jobs.size())
		quit(0)
		return true
	var job: Dictionary = _all_jobs[_idx] as Dictionary
	if _wait == 0:
		if String(job["kind"]) == "char":
			_spawn_char_shot(job)
		else:
			_spawn_glb_shot(job)
	_wait += 1
	if _wait >= 6:
		var img := root.get_viewport().get_texture().get_image()
		var p := "%s/%s.png" % [out_dir, String(job["label"])]
		img.save_png(p)
		print("FLEET_BORN_SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
