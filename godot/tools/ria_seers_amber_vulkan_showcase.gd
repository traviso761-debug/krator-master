extends SceneTree
## Non-Headless Vulkan Forward+ Lit + RGB Showcase for all 34 new tiers:
##   - 12 Lower Ria v3 (Naga-Serpent apex, Near Eastern + African + SE Asian)
##   - 12 Upper Ria v3 (Swan/Hamsa apex, Egyptian/Minoan + African + SE Asian)
##   - 7 Visionary Order of the Needle (Seers, 0% ferrous iron)
##   - 3 Court of the Amber Seal (Crater banking branches)

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const KCharFigure := preload("res://krator/character/kchar_figure.gd")
const KChar := preload("res://krator/character/kchar.gd")

var out_dir: String = ""
var rgb_mode: bool = false
var stage_root: Node3D
var cam: Camera3D
var _peoples_by_id: Dictionary = {}
var _jobs: Array = []
var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null
var _mats: Dictionary = {}

const TARGETS := [
	# Lower Ria (12)
	{"people": "lower_ria", "tier": "heartland_malqaf_citizen", "sex": "male"},
	{"people": "lower_ria", "tier": "ria_sound_bluff_pilot", "sex": "female"},
	{"people": "lower_ria", "tier": "arcflow_veche_bell_smith", "sex": "male"},
	{"people": "lower_ria", "tier": "amber_seal_bank_syndic", "sex": "male"},
	{"people": "lower_ria", "tier": "river_shrine_herald", "sex": "male"},
	{"people": "lower_ria", "tier": "lower_ria_court_noble", "sex": "female"},
	{"people": "lower_ria", "tier": "uktena_naga_river_archer", "sex": "female"},
	{"people": "lower_ria", "tier": "naga_collar_spear_levy", "sex": "male"},
	{"people": "lower_ria", "tier": "krabi_buckler_barge_marine", "sex": "male"},
	{"people": "lower_ria", "tier": "daab_round_prasat_guard", "sex": "male"},
	{"people": "lower_ria", "tier": "ishtar_tower_shield_warden", "sex": "male"},
	{"people": "lower_ria", "tier": "royal_ngao_palace_champion", "sex": "male"},
	# Upper Ria (12)
	{"people": "upper_ria", "tier": "springhollows_boatlift_tender", "sex": "female"},
	{"people": "upper_ria", "tier": "compass_hills_lodestone_delver", "sex": "male"},
	{"people": "upper_ria", "tier": "weeping_fort_sap_breaker", "sex": "female"},
	{"people": "upper_ria", "tier": "pioneer_flux_technician", "sex": "female"},
	{"people": "upper_ria", "tier": "upper_ria_kente_courtier", "sex": "male"},
	{"people": "upper_ria", "tier": "benin_leopard_warden", "sex": "male"},
	{"people": "upper_ria", "tier": "hongsa_stirrup_arbalester", "sex": "male"},
	{"people": "upper_ria", "tier": "prang_crimson_lance_guard", "sex": "female"},
	{"people": "upper_ria", "tier": "silver_hongsa_buckler_duelist", "sex": "male"},
	{"people": "upper_ria", "tier": "preah_khan_oval_champion", "sex": "male"},
	{"people": "upper_ria", "tier": "silver_swan_barge_captain", "sex": "female"},
	{"people": "upper_ria", "tier": "akwala_liwayi_prang_archon", "sex": "male"},
	# Visionary Order of the Needle / Seers (7)
	{"people": "order_of_the_needle", "tier": "seer_flux_initiate", "sex": "female"},
	{"people": "order_of_the_needle", "tier": "seer_compass_pathfinder", "sex": "male"},
	{"people": "order_of_the_needle", "tier": "seer_alloy_flux_smith", "sex": "male"},
	{"people": "order_of_the_needle", "tier": "seer_extraplanar_ward_hunter", "sex": "female"},
	{"people": "order_of_the_needle", "tier": "seer_vothic_delegation_attache", "sex": "male"},
	{"people": "order_of_the_needle", "tier": "hero_seer_datacenter_archivist", "sex": "female"},
	{"people": "order_of_the_needle", "tier": "pc_seer_wayfinder", "sex": "male"},
	# Court of the Amber Seal (3)
	{"people": "amber_seal", "tier": "as_seal_bank_actuary", "sex": "male"},
	{"people": "amber_seal", "tier": "as_bottomry_underwriter", "sex": "female"},
	{"people": "amber_seal", "tier": "as_paktong_vault_warden", "sex": "male"},
	# 12 New Ria Pure-Civilian Tiers (6 Lower Ria + 6 Upper Ria)
	{"people": "lower_ria", "tier": "lri_souk_silk_weaver", "sex": "female"},
	{"people": "lower_ria", "tier": "lri_barge_porter_laborer", "sex": "male"},
	{"people": "lower_ria", "tier": "lri_malqaf_spice_merchant", "sex": "male"},
	{"people": "lower_ria", "tier": "lri_glazed_tile_potter", "sex": "female"},
	{"people": "lower_ria", "tier": "lri_canal_musician_dancer", "sex": "male"},
	{"people": "lower_ria", "tier": "lri_shrine_scribe_hooded", "sex": "female"},
	{"people": "upper_ria", "tier": "uri_dolomite_quarry_mason", "sex": "male"},
	{"people": "upper_ria", "tier": "uri_kente_silk_dyer", "sex": "female"},
	{"people": "upper_ria", "tier": "uri_minoan_terrace_lady", "sex": "female"},
	{"people": "upper_ria", "tier": "uri_agbada_river_elder", "sex": "male"},
	{"people": "upper_ria", "tier": "uri_karst_herbalist_healer", "sex": "female"},
	{"people": "upper_ria", "tier": "uri_palace_barge_steward", "sex": "male"},
]


func _make_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a: String = raw.strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a == "--rgb":
			rgb_mode = true
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://ria_seers_amber_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	_mats = {
		"skin": _make_mat(Color(1.0, 0.12, 0.12)),
		"torso": _make_mat(Color(0.10, 0.90, 0.20)),
		"legs": _make_mat(Color(0.15, 0.35, 1.0)),
		"gloves": _make_mat(Color(0.10, 0.92, 0.95)),
		"feet": _make_mat(Color(0.98, 0.92, 0.12)),
		"head": _make_mat(Color(0.95, 0.15, 0.95)),
		"back": _make_mat(Color(0.95, 0.95, 0.95)),
		"hair": _make_mat(Color(1.0, 0.55, 0.05)),
	}

	for p_v: Variant in KCharNativeKits.load_merged_peoples_array("res://data/characters"):
		var pd: Dictionary = p_v as Dictionary
		if pd.has("id"):
			_peoples_by_id[String(pd["id"])] = pd

	for t: Dictionary in TARGETS:
		_jobs.append(t)

	DisplayServer.window_set_size(Vector2i(440, 620))
	root.content_scale_size = Vector2i(440, 620)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	if rgb_mode:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.0, 0.0, 0.0)
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	else:
		var sky := Sky.new()
		var psm := ProceduralSkyMaterial.new()
		psm.sky_top_color = Color(0.22, 0.25, 0.30)
		psm.sky_horizon_color = Color(0.45, 0.46, 0.49)
		sky.sky_material = psm
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.18, 0.19, 0.22)
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = 1.15
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = env
	stage_root.add_child(we)

	if not rgb_mode:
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


func _apply_rgb(fig: Node3D, arm_dict: Dictionary, hair_id: Variant, beard_id: Variant) -> void:
	var gid_to_slot: Dictionary = {}
	for sl: String in arm_dict.keys():
		var v: Variant = arm_dict[sl]
		if v is String and String(v) != "":
			gid_to_slot[String(v).replace("|", "__").replace("/", "_").to_lower()] = sl
	if hair_id is String and String(hair_id) != "":
		gid_to_slot[String(hair_id).replace("|", "__").replace("/", "_").to_lower()] = "hair"
	if beard_id is String and String(beard_id) != "":
		gid_to_slot[String(beard_id).replace("|", "__").replace("/", "_").to_lower()] = "hair"
	for n_v: Node in fig.find_children("*", "MeshInstance3D", true, false):
		var mi := n_v as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm: String = String(mi.name).to_lower()
		var sl: String = "skin"
		if gid_to_slot.has(nm):
			sl = String(gid_to_slot[nm])
		elif nm.contains("hair") or nm.contains("beard") or nm.contains("afro"):
			sl = "hair"
		else:
			for k_v: Variant in gid_to_slot.keys():
				var k: String = String(k_v)
				if nm == k or nm.begins_with(k + "_") or nm.contains(k):
					sl = String(gid_to_slot[k])
					break
		mi.material_override = _mats.get(sl, _mats["torso"])


func _spawn_shot(s: Dictionary) -> void:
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
	var rec: Dictionary = KChar.stranger(55 + _idx * 11, fig.kit, ppl)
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
	fig.apply(rec)
	var hold_v: Variant = chosen.get("hold", null)
	if hold_v is Dictionary and not rgb_mode:
		fig.hold(hold_v as Dictionary)
	fig.play("idle")
	for _i in 12:
		fig._process(1.0 / 30.0)
	if rgb_mode:
		_apply_rgb(fig, arm_dict, rec.get("hair", null), rec.get("beard", null))

	var ctr := Vector3(0.0, 1.02, 0.0)
	var yr := deg_to_rad(14.0)
	var pr := deg_to_rad(5.0)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * 4.15, ctr, Vector3.UP)


func _process(_delta: float) -> bool:
	if _idx >= _jobs.size():
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(_jobs[_idx] as Dictionary)
		_wait = 4
		return false
	_wait -= 1
	if _wait > 0:
		return false
	var img: Image = root.get_texture().get_image()
	var s: Dictionary = _jobs[_idx] as Dictionary
	var fn: String = "%02d_%s_%s.png" % [_idx, String(s["people"]), String(s["tier"])]
	img.save_png(out_dir.path_join(fn))
	print("SHOT OK: ", fn)
	_idx += 1
	return false
