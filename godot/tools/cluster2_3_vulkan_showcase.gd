extends SceneTree
## Vulkan 1.4 Forward+ Showcase & Preset Thumbnail Renderer for Cluster 2 (Catch/Twins Overhaul, Dasri, Abyss, Coyotes, Bandits) & Cluster 3 (Beast Riders, Painted Men, Korona, Silkhead).

const HeroStationRig := preload("res://krator/hero_station_rig.gd")
const TrailsideSetpieces := preload("res://krator/trailside_setpieces.gd")
const CaravanSpawner := preload("res://krator/caravan_spawner.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const StudioData := preload("res://krator/character_lab/studio_data.gd")

var out_dir_c2: String = ""
var out_dir_c3: String = ""
var stage_root: Node3D
var floor_mi: MeshInstance3D
var cam: Camera3D
var peoples_by_id: Dictionary = {}
var missing_presets: Array = []

var _phase: int = 0 # 0 = missing preset thumbs, 1 = C2 16 shots, 2 = C3 16 shots
var _idx: int = 0
var _wait: int = 0
var _cur: Node3D = null

var SHOTS_C2 := [
	{"kind": "setpiece", "id": "Catch_StairTheodigaBorePortal", "label": "01_stair_theodiga_bore_portal"},
	{"kind": "setpiece", "id": "Catch_BabAlHawaVentSanctuary", "label": "02_bab_al_hawa_vent_sanctuary"},
	{"kind": "setpiece", "id": "Twins_SinterGateTollCompound", "label": "03_twins_sinter_gate_compound"},
	{"kind": "setpiece", "id": "Twins_HallOfTallyMarksVault", "label": "04_twins_hall_of_tally_vault"},
	{"kind": "setpiece", "id": "Xanadu_ExpatFactorCompoundGate", "label": "05_xanadu_expat_compound_gate"},
	{"kind": "station", "id": "abyss_salt_crystal_altar_rig", "label": "06_abyss_salt_crystal_altar"},
	{"kind": "station", "id": "tabisti_zsolnay_windtower_shadirvan_rig", "label": "07_tabisti_zsolnay_windtower"},
	{"kind": "station", "id": "coyote_gate_protome_toll_scale_rig", "label": "08_coyote_protome_toll_scale"},
	{"kind": "fauna", "id": "abyss_riding_lizard", "tack": "Slot_Tack_GeomancerSurvey", "label": "09_abyss_riding_lizard"},
	{"kind": "fauna", "id": "outlands_pack_ostrich", "tack": "Slot_Tack_SunriseSaffronPack", "label": "10_outlands_pack_ostrich"},
	{"kind": "fauna", "id": "bactrian-camel", "tack": "Slot_Tack_XanaduCaravan", "label": "11_camel_remesh_xanadu_tack"},
	{"kind": "fauna", "id": "strongbow_basalt_mule", "tack": "Slot_Tack_LavaTubePack", "label": "12_mule_remesh_lavatube_tack"},
	{"kind": "char", "people": "coyote_men", "tier": "hero_king_of_coyote_canyon", "body": "mpfb_male", "label": "13_hero_king_coyote_canyon"},
	{"kind": "char", "people": "coyote_men", "tier": "pc_howl_trickster_runner", "body": "mpfb_male", "label": "14_pc_howl_trickster_runner"},
	{"kind": "char", "people": "tabisti", "tier": "hero_ahedman_of_liikofi", "body": "mpfb_male", "label": "15_hero_ahedman_of_liikofi"},
	{"kind": "char", "people": "bandits", "tier": "boss_unit_zero_nine_bf07", "body": "mpfb_male", "label": "16_boss_unit_zero_nine_bf07"},
]

var SHOTS_C3 := [
	{"kind": "station", "id": "br_mav_baobab_crawler_capstan_rig", "label": "01_br_baobab_crawler_capstan"},
	{"kind": "station", "id": "pm_pukamani_bullroarer_wind_rig", "label": "02_pm_bullroarer_wind_rig"},
	{"kind": "station", "id": "kor_silkhead_gorge_winch_rig", "label": "03_kor_silkhead_gorge_winch"},
	{"kind": "setpiece", "id": "Korona_ManEaterPitcher", "label": "04_korona_maneater_pitcher"},
	{"kind": "setpiece", "id": "PM_WandjinaOverhangRockArtSlab", "label": "05_pm_wandjina_rock_art"},
	{"kind": "fauna", "id": "br_quetzalcoatlus", "tack": "Slot_Tack_MavParamount", "label": "06_br_quetzalcoatlus_mount"},
	{"kind": "fauna", "id": "br_giant_dragonfly", "tack": "Slot_Tack_ReedSkimmer", "label": "07_br_giant_dragonfly_mount"},
	{"kind": "fauna", "id": "br_ridge_raptor", "tack": "Slot_Tack_ThreeClawWar", "label": "08_br_ridge_raptor_mount"},
	{"kind": "fauna", "id": "br_jungle_mammoth", "tack": "Slot_Tack_WarHowdah", "label": "09_br_jungle_mammoth_mount"},
	{"kind": "fauna", "id": "br_draught_millipede", "tack": "Slot_Tack_LongcrawlerPanniers", "label": "10_br_draught_millipede_mount"},
	{"kind": "fauna", "id": "kor_tepui_toad_steed", "tack": "Slot_Tack_ReedGuideSaddle", "label": "11_kor_tepui_toad_steed"},
	{"kind": "char", "people": "beast_riders", "tier": "npc_high_chief_mav_heir", "body": "mpfb_male", "label": "12_npc_high_chief_mav_heir"},
	{"kind": "char", "people": "painted_men", "tier": "npc_pm4_broken_stair_ambusher", "body": "mpfb_male", "label": "13_npc_pm4_painted_warleader"},
	{"kind": "char", "people": "korona_tribes", "tier": "beaked_tepui_whistler", "body": "mpfb_female", "label": "14_korona_beaked_whistler"},
	{"kind": "char", "people": "korona_tribes", "tier": "pc_korona_toad_pathfinder", "body": "mpfb_male", "label": "15_pc_korona_toad_pathfinder"},
	{"kind": "char", "people": "silkhead", "tier": "npc_silkhead_high_syndic", "body": "mpfb_female", "label": "16_npc_silkhead_high_syndic"},
]


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-c2="):
			out_dir_c2 = a.trim_prefix("--out-c2=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--out-c3="):
			out_dir_c3 = a.trim_prefix("--out-c3=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir_c2 == "":
		out_dir_c2 = ProjectSettings.globalize_path("user://cluster2_shots")
	if out_dir_c3 == "":
		out_dir_c3 = ProjectSettings.globalize_path("user://cluster3_shots")
	DirAccess.make_dir_recursive_absolute(out_dir_c2)
	DirAccess.make_dir_recursive_absolute(out_dir_c3)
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
	env.glow_enabled = true
	env.glow_intensity = 0.35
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
	pm.size = Vector2(40.0, 40.0)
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
							if wy <= 2.45 * base_scale and wy > top_y:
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
		if cur is Node3D and not (cur as Node3D).visible:
			continue
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var low_nm := String(mi.name).to_lower()
			if mi.visible and mi.mesh != null and not low_nm.contains("collider") and not low_nm.ends_with("-convcolonly"):
				var ab := mi.mesh.get_aabb()
				if ab.size.length() < 60.0:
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
		if rig != null:
			_cur.add_child(rig)
			rig.trigger_interaction(null)
			rig.step_station(0.45)
		_frame_node(_cur, 34.0, 20.0)

	elif kind == "setpiece":
		TrailsideSetpieces.ensure_prototypes_loaded()
		var sp_id := String(s["id"])
		if TrailsideSetpieces._glb_root_cache.has(sp_id):
			var proto := TrailsideSetpieces._glb_root_cache[sp_id] as Node3D
			var dup := proto.duplicate() as Node3D
			dup.transform = Transform3D.IDENTITY
			_cur.add_child(dup)
		_frame_node(_cur, 32.0, 20.0)

	elif kind == "fauna":
		var fid := String(s["id"])
		var fspec: Dictionary = CaravanSpawner.FAUNA_SPECS.get(fid, {}) as Dictionary
		if not fspec.is_empty():
			var inst := CaravanSpawner._instantiate_named_entry(String(fspec["glb_path"]), String(fspec["node_name"]), false, {"id": fid})
			if inst != null:
				_cur.add_child(inst)
				var want_tack := String(s.get("tack", ""))
				for tk in inst.find_children("Slot_*", "Node3D", true, false):
					(tk as Node3D).visible = (want_tack != "" and String(tk.name) == want_tack)
		_frame_node(_cur, 50.0, 16.0)

	elif kind == "char":
		var pid := String(s["people"])
		var tid := String(s["tier"])
		var bid := String(s["body"])
		var fg := KratorSimCrowd.create_cached_figure(bid)
		fg.set_process(false)
		_cur.add_child(fg)
		var rec := KratorSimCrowd.build_cultural_record(303, fg.kit, pid, tid)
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

	if _phase == 1:
		if _idx >= SHOTS_C2.size():
			_phase = 2
			_idx = 0
			_wait = 0
			return false
		if _wait == 0:
			_spawn_shot(SHOTS_C2[_idx] as Dictionary)
		_wait += 1
		if _wait >= 4:
			var img2 := root.get_viewport().get_texture().get_image()
			var p2 := "%s/%s.png" % [out_dir_c2, String((SHOTS_C2[_idx] as Dictionary)["label"])]
			img2.save_png(p2)
			print("C2_SHOT_OK ", p2)
			_idx += 1
			_wait = 0
		return false

	if _idx >= SHOTS_C3.size():
		CaravanSpawner.clear_cache()
		TrailsideSetpieces.clear_prototype_cache()
		print("CLUSTER2_3_SHOWCASE_DONE")
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(SHOTS_C3[_idx] as Dictionary)
	_wait += 1
	if _wait >= 4:
		var img3 := root.get_viewport().get_texture().get_image()
		var p3 := "%s/%s.png" % [out_dir_c3, String((SHOTS_C3[_idx] as Dictionary)["label"])]
		img3.save_png(p3)
		print("C3_SHOT_OK ", p3)
		_idx += 1
		_wait = 0
	return false
