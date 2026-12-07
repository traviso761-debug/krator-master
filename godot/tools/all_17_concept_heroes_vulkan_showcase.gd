extends SceneTree
## Non-Headless Vulkan Forward+ Showcase for ALL 17 Concept-Sheet Heroes & PCs (Sheets 1, 2 & 3).

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const KCharFigure := preload("res://krator/character/kchar_figure.gd")
const KChar := preload("res://krator/character/kchar.gd")

var out_dir: String = ""
var rgb_mode: bool = false
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var _peoples_by_id: Dictionary = {}

var _all_jobs: Array = []
var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

const CHAR_SHOTS := [
	# Sheet 1: 4 Iziz Guild Members / Expats in Xanadu
	{"people": "xanadu_expats", "tier": "xan_iziz_guild_alchemist_03", "sex": "male", "yaw": 12.0, "label": "s1_03_alchemist"},
	{"people": "xanadu_expats", "tier": "xan_iziz_guild_archivist_09", "sex": "male", "yaw": 12.0, "label": "s1_09_archivist"},
	{"people": "xanadu_expats", "tier": "xan_iziz_guild_enforcer_18", "sex": "male", "yaw": 12.0, "label": "s1_18_enforcer"},
	{"people": "xanadu_expats", "tier": "xan_iziz_guild_apprentice_12", "sex": "male", "yaw": 12.0, "label": "s1_12_apprentice"},
	# Sheet 2: 6 PCs & Named NPCs
	{"people": "yuni", "tier": "pc_yuni_alchemist_13", "sex": "female", "yaw": 12.0, "label": "s2_13_yuni_pc"},
	{"people": "chichani", "tier": "pc_voth_caravaneer_m_15", "sex": "male", "yaw": 12.0, "label": "s2_15_voth_m"},
	{"people": "chichani", "tier": "pc_voth_caravaneer_f_06", "sex": "female", "yaw": 12.0, "label": "s2_06_voth_f"},
	{"people": "izani", "tier": "hero_izani_noblewoman_18", "sex": "female", "yaw": 12.0, "label": "s2_18_izani_noble"},
	{"people": "catch_twins_caravaneers", "tier": "pc_arcology_diver_11", "sex": "male", "yaw": 12.0, "label": "s2_11_arcology_diver"},
	{"people": "historians", "tier": "pc_historian_monk_08", "sex": "female", "yaw": 12.0, "label": "s2_08_history_monk"},
	# Sheet 3: 7 Named NPCs & PCs + Held Bespoke Weapons
	{"people": "eternian", "tier": "hero_heir_julian_01", "sex": "male", "yaw": 14.0, "label": "s3_01_heir_julian"},
	{"people": "upper_ria", "tier": "hero_upper_ria_general_05", "sex": "male", "yaw": 14.0, "label": "s3_05_ria_gen_halberd"},
	{"people": "upper_ria", "tier": "hero_upper_ria_general_07", "sex": "male", "yaw": 14.0, "label": "s3_07_ria_gen_arquebus"},
	{"people": "chichani", "tier": "hero_chichani_priestess_08", "sex": "female", "yaw": 12.0, "label": "s3_08_chichani_priestess"},
	{"people": "upper_ria", "tier": "hero_upper_ria_noblewoman_02", "sex": "female", "yaw": 12.0, "label": "s3_02_ria_noble_jian"},
	{"people": "upper_ria", "tier": "hero_upper_ria_noblewoman_15", "sex": "female", "yaw": 12.0, "label": "s3_15_ria_noble_crescent"},
	{"people": "scyvoi", "tier": "pc_scyvoi_flame_archer_11", "sex": "female", "yaw": 14.0, "label": "s3_11_scyvoi_pc"},
]


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a: String = raw.strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a == "--rgb":
			rgb_mode = true
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://all_17_heroes_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	for p_v: Variant in KCharNativeKits.load_merged_peoples_array("res://data/characters"):
		var pd: Dictionary = p_v as Dictionary
		if pd.has("id"):
			_peoples_by_id[String(pd["id"])] = pd

	for s1: Dictionary in CHAR_SHOTS:
		_all_jobs.append(s1)

	DisplayServer.window_set_size(Vector2i(560, 720))
	root.content_scale_size = Vector2i(560, 720)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.22, 0.25, 0.30)
	psm.sky_horizon_color = Color(0.45, 0.46, 0.49)
	psm.ground_horizon_color = Color(0.26, 0.27, 0.29)
	psm.ground_bottom_color = Color(0.16, 0.17, 0.19)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.18, 0.19, 0.22)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.12
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.10
	env.glow_enabled = true
	env.glow_intensity = 0.45
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30.0, 28.0, 0.0)
	key.light_color = Color(1.0, 0.97, 0.92)
	key.light_energy = 1.95
	key.shadow_enabled = true
	stage_root.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-16.0, -135.0, 0.0)
	fill.light_color = Color(0.78, 0.90, 1.0)
	fill.light_energy = 0.95
	stage_root.add_child(fill)

	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(140.0, 140.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.20, 0.21, 0.24)
	fm.roughness = 0.92
	pm.material = fm
	floor_mi.mesh = pm
	stage_root.add_child(floor_mi)

	cam = Camera3D.new()
	cam.fov = 30.0
	cam.current = true
	stage_root.add_child(cam)


func _clear_cur() -> void:
	if _cur != null and is_instance_valid(_cur):
		stage_root.remove_child(_cur)
		_cur.free()
	KCharFigure._cache.clear()
	_cur = Node3D.new()
	stage_root.add_child(_cur)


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
	if chosen.has("hair") and chosen["hair"] != null:
		rec["hair"] = chosen["hair"]
	else:
		rec["hair"] = null
	if chosen.has("beard") and chosen["beard"] != null:
		rec["beard"] = chosen["beard"]
	else:
		rec["beard"] = null
	if chosen.has("skin") and chosen["skin"] is Array and not (chosen["skin"] as Array).is_empty():
		rec["skin"] = chosen["skin"][0]
	if chosen.has("hair_colors") and chosen["hair_colors"] is Array and not (chosen["hair_colors"] as Array).is_empty():
		rec["hair_color"] = chosen["hair_colors"][0]
	if chosen.has("eye_colors") and chosen["eye_colors"] is Array and not (chosen["eye_colors"] as Array).is_empty():
		rec["eye_color"] = chosen["eye_colors"][0]
	if chosen.has("morph") and chosen["morph"] is Dictionary:
		var m_rec: Dictionary = rec.get("morph", {}) as Dictionary
		for mk: Variant in (chosen["morph"] as Dictionary).keys():
			m_rec[mk] = (chosen["morph"] as Dictionary)[mk]
		rec["morph"] = m_rec

	fig.apply(rec)
	var hold_v: Variant = chosen.get("hold", chosen.get("props", null))
	if hold_v is Dictionary:
		fig.hold(hold_v as Dictionary)
	fig.play("idle")
	for _step_i in 18:
		fig._process(1.0 / 30.0)
	if rgb_mode:
		_apply_rgb_audit_materials(fig)

	var ctr := Vector3(0.0, 0.96, 0.0)
	var yr := deg_to_rad(float(s.get("yaw", 12.0)))
	var pr := deg_to_rad(6.0)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * 3.85, ctr, Vector3.UP)


func _rgb_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _apply_rgb_audit_materials(fig: Node3D) -> void:
	# Flat unlit RGB Layer-Segmentation palette:
	# skin/body=RED, torso=GREEN, legs=BLUE, gloves=CYAN, feet=YELLOW, head=MAGENTA, back=WHITE, hair/beard=ORANGE
	for n_v: Node in fig.find_children("*", "MeshInstance3D", true, false):
		var mi := n_v as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm := String(mi.name).to_lower()
		var col := Color(1.0, 0.12, 0.12)  # default skin/body = RED
		if nm.contains("hair") or nm.contains("beard") or nm.contains("afro"):
			col = Color(1.0, 0.55, 0.05)   # ORANGE
		elif nm.contains("_head") or nm.contains("helm") or nm.contains("turban"):
			col = Color(0.95, 0.15, 0.95)  # MAGENTA
		elif nm.contains("_torso"):
			col = Color(0.10, 0.90, 0.20)  # GREEN
		elif nm.contains("_legs"):
			col = Color(0.15, 0.35, 1.0)   # BLUE
		elif nm.contains("_gloves"):
			col = Color(0.10, 0.92, 0.95)  # CYAN
		elif nm.contains("_feet"):
			col = Color(0.98, 0.92, 0.12)  # YELLOW
		elif nm.contains("_back"):
			col = Color(0.95, 0.95, 0.95)  # WHITE
		mi.material_override = _rgb_mat(col)


func _process(_delta: float) -> bool:
	if _idx >= _all_jobs.size():
		quit(0)
		return true
	if _wait == 0:
		_spawn_char_shot(_all_jobs[_idx] as Dictionary)
		_wait = 6
		return false
	_wait -= 1
	if _wait > 0:
		return false
	var img: Image = root.get_texture().get_image()
	var lbl: String = String((_all_jobs[_idx] as Dictionary)["label"])
	img.save_png(out_dir.path_join(lbl + ".png"))
	print("SHOT OK: ", lbl)
	_idx += 1
	return false
