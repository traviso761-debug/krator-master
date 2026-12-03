extends SceneTree
## Non-Headless Vulkan Forward+ Showcase for Zeijani, Andarū, Islanders, Hookfleet, The Throne & Ring Sea Mariners/Pirates:
##   Batch 1 (16 tiles): Sovereigns, Pirate Captains & Cultural 1K PBR Wardrobes + Held Props across all 6 peoples
##   Batch 2 (16 tiles): Watercraft (89r-89t + newly wired ringsea.glb hulls), 5 Rigged Fauna, Hero Stations, Cargo & Setpieces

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
	{"kind": "char", "people": "zeijani", "tier": "hero_dhelv_lamp_mother_archon", "sex": "female", "clip": "idle", "yaw": 16.0, "pitch": 8.0, "label": "c01_zej_lamp_mother_archon"},
	{"kind": "char", "people": "zeijani", "tier": "pc_zeijani_tube_warden", "sex": "male", "clip": "zeijani_canary_dead_air_check", "yaw": -18.0, "pitch": 8.0, "label": "c02_zej_pc_tube_warden"},
	{"kind": "char", "people": "andaru", "tier": "hero_throne_plume_archon", "sex": "male", "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c03_and_hero_plume_archon"},
	{"kind": "char", "people": "andaru", "tier": "pc_staghorn_outrider", "sex": "female", "clip": "andaru_gag_cake_fume_lob", "yaw": -18.0, "pitch": 8.0, "label": "c04_and_pc_staghorn_outrider"},
	{"kind": "char", "people": "islanders", "tier": "heri_exile_king", "sex": "male", "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c05_isl_heri_exile_king"},
	{"kind": "char", "people": "islanders", "tier": "hero_taikoro_rumah_matriarch", "sex": "female", "clip": "idle", "yaw": -16.0, "pitch": 8.0, "label": "c06_isl_taikoro_rumah_matriarch"},
	{"kind": "char", "people": "islanders", "tier": "valapo_charcoal_ironwright", "sex": "male", "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c07_isl_valapo_ironwright"},
	{"kind": "char", "people": "islanders", "tier": "tauranga_free_rumah_warden", "sex": "female", "clip": "idle", "yaw": -18.0, "pitch": 8.0, "label": "c08_isl_tauranga_rumah_warden"},
	{"kind": "char", "people": "throne_kipuka", "tier": "hero_vaipou_kipuka_elder", "sex": "male", "clip": "idle", "yaw": 16.0, "pitch": 8.0, "label": "c09_tk_vaipou_kipuka_elder"},
	{"kind": "char", "people": "throne_kipuka", "tier": "pc_throne_ranj_runner", "sex": "female", "clip": "idle", "yaw": -18.0, "pitch": 8.0, "label": "c10_tk_pc_ranj_runner"},
	{"kind": "char", "people": "hookfleet", "tier": "hero_port_mira_harbourmaster", "sex": "male", "clip": "hookfleet_truce_seal_decree", "yaw": 18.0, "pitch": 8.0, "label": "c11_hf_port_mira_harbourmaster"},
	{"kind": "char", "people": "hookfleet", "tier": "pc_salvage_tug_skipper", "sex": "female", "clip": "hookfleet_salvage_torch_cut", "yaw": -18.0, "pitch": 8.0, "label": "c12_hf_pc_salvage_tug_skipper"},
	{"kind": "char", "people": "ring_sea_mariners", "tier": "hero_bloody_ruephus", "sex": "male", "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c13_rsm_hero_bloody_ruephus"},
	{"kind": "char", "people": "ring_sea_mariners", "tier": "pf_marxal_restorationist", "sex": "male", "clip": "idle", "yaw": -18.0, "pitch": 8.0, "label": "c14_rsm_pf01_vasko_marxal"},
	{"kind": "char", "people": "ring_sea_mariners", "tier": "hero_pf03_trierarch_nerissa", "sex": "female", "clip": "idle", "yaw": 18.0, "pitch": 8.0, "label": "c15_rsm_pf03_trierarch_nerissa"},
	{"kind": "char", "people": "ring_sea_mariners", "tier": "hero_pf04_brimstone_goro", "sex": "male", "clip": "idle", "yaw": -18.0, "pitch": 8.0, "label": "c16_rsm_pf04_brimstone_goro"},
]

const WORLD_SHOTS := [
	{"kind": "glb", "path": "res://data/vehicles/ringsea_corsair_and_shoal_vessels.glb", "node": "rs_pirate_prize_xebec", "yaw": 38.0, "pitch": 20.0, "label": "w01_vessel_prize_xebec"},
	{"kind": "glb", "path": "res://data/vehicles/ringsea_corsair_and_shoal_vessels.glb", "node": "rs_isl_vinta_skiff", "yaw": 40.0, "pitch": 18.0, "label": "w02_vessel_isl_vinta_skiff"},
	{"kind": "glb", "path": "res://data/vehicles/ringsea_corsair_and_shoal_vessels.glb", "node": "rs_throne_vaipou_dugout", "yaw": 38.0, "pitch": 20.0, "label": "w03_vessel_vaipou_dugout"},
	{"kind": "glb", "path": "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb", "node": "islander_village_taro_pig", "yaw": 42.0, "pitch": 18.0, "label": "w04_fauna_islander_taro_pig"},
	{"kind": "glb", "path": "res://data/stations/ringsea_throne/valapo_twin_bellows_iron_hearth_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "w05_station_valapo_bellows_hearth"},
	{"kind": "glb", "path": "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb", "node": "rs_giant_sea_lion", "yaw": 44.0, "pitch": 16.0, "label": "w06_fauna_rs_giant_sea_lion"},
	{"kind": "glb", "path": "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb", "node": "zeijani_cave_olm_salamander", "yaw": 42.0, "pitch": 20.0, "label": "w07_fauna_zeijani_cave_olm"},
	{"kind": "glb", "path": "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb", "node": "throne_maleo_geothermal_bird", "yaw": 40.0, "pitch": 16.0, "label": "w08_fauna_throne_maleo_bird"},
	{"kind": "glb", "path": "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb", "node": "rs_wild_coconut_crab", "yaw": 36.0, "pitch": 22.0, "label": "w09_fauna_rs_coconut_crab"},
	{"kind": "glb", "path": "res://data/stations/ringsea_throne/zeijani_rolling_tuff_gate_counterweight_rig.glb", "node": "", "yaw": 30.0, "pitch": 18.0, "label": "w10_station_zeijani_rolling_tuff_gate"},
	{"kind": "glb", "path": "res://data/stations/ringsea_throne/kautoa_royal_shell_mint_drill_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "w11_station_kautoa_shell_mint"},
	{"kind": "glb", "path": "res://data/stations/ringsea_throne/port_mira_ranjrum_pot_still_rig.glb", "node": "", "yaw": 30.0, "pitch": 18.0, "label": "w12_station_port_mira_ranjrum_still"},
	{"kind": "glb", "path": "res://data/stations/ringsea_throne/noahs_regret_lantaka_proofing_battery_rig.glb", "node": "", "yaw": 32.0, "pitch": 18.0, "label": "w13_station_noahs_regret_lantaka"},
	{"kind": "glb", "path": "res://data/props/trade/port_mira_ranjrum_cask_pallet.glb", "node": "", "yaw": 34.0, "pitch": 20.0, "label": "w14_cargo_port_mira_ranjrum_pallet"},
	{"kind": "glb", "path": "res://data/props/world/ringsea_throne_trailside_kit.glb", "node": "Zeijani_BismuthThundereggKivaShrine", "yaw": 30.0, "pitch": 18.0, "label": "w15_setpiece_zeijani_thunderegg_shrine"},
	{"kind": "glb", "path": "res://data/props/world/ringsea_throne_trailside_kit.glb", "node": "PortMira_FiftyKmTruceBoundaryBuoy", "yaw": 32.0, "pitch": 16.0, "label": "w16_setpiece_port_mira_truce_buoy"},
]


func _initialize() -> void:
	var world_only := false
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a: String = raw.strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a == "--world-only":
			world_only = true
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://ringsea_throne_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	for p_v: Variant in KCharNativeKits.load_merged_peoples_array("res://data/characters"):
		var pd: Dictionary = p_v as Dictionary
		if pd.has("id"):
			_peoples_by_id[String(pd["id"])] = pd

	if not world_only:
		for s1: Dictionary in CHAR_SHOTS:
			_all_jobs.append(s1)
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
	psm.sky_top_color = Color(0.14, 0.23, 0.35)
	psm.sky_horizon_color = Color(0.34, 0.40, 0.44)
	psm.ground_horizon_color = Color(0.15, 0.17, 0.19)
	psm.ground_bottom_color = Color(0.08, 0.09, 0.11)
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
	fill.light_color = Color(0.74, 0.88, 1.0)
	fill.light_energy = 0.92
	stage_root.add_child(fill)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(140.0, 140.0)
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
	for old_v: Variant in _scene_cache.values():
		if old_v != null and is_instance_valid(old_v):
			(old_v as Node).free()
	_scene_cache.clear()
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
				if ab.size.length() < 160.0:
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

	fig.apply(rec)
	var hold_v: Variant = chosen.get("hold", chosen.get("props", null))
	if hold_v is Dictionary:
		fig.hold(hold_v as Dictionary)
	var clip_nm: String = String(s.get("clip", "idle"))
	fig.play(clip_nm)
	for _step_i in 18:
		fig._process(1.0 / 30.0)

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
		print("RINGSEA_THRONE_SHOWCASE_DONE count=", _all_jobs.size())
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
		print("RINGSEA_THRONE_SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
