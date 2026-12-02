# Vulkan Batch Renderer & RGB Layer-Segmentation Auditor:
# 1) Pre-renders crisp 180x220 PBR portrait/upper-body thumbnails for all 25 built-in presets
#    into `res://data/characters/preset_thumbs/<id>.png`.
# 2) Renders PBR + RGB Layer-Segmentation (`set_debug_mode(1)`) contact sheets (front & back)
#    across all 12 New Heroes/PCs/NPCs and all 13 Fixed Review-Comment Targets into `--out-dir=`.
extends SceneTree

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const StudioData := preload("res://krator/character_lab/studio_data.gd")
const DIR := "res://data/characters"

const NEW_HEROES := [
	{"people": "historians", "tier": "pc_ogadei_crimson_monk", "body": "mpfb_male", "label": "Ogadei (PC)"},
	{"people": "islanders", "tier": "npc_jona_battered_isle_leader", "body": "mpfb_male", "label": "Jona (Ruler NPC)"},
	{"people": "kimr", "tier": "pc_dawron_roc_snatcher", "body": "mpfb_male", "label": "Dawron Roc-Snatcher (PC)"},
	{"people": "eternian", "tier": "pc_heir_stefania", "body": "mpfb_female", "label": "Heir Stefania (PC)"},
	{"people": "izani", "tier": "npc_eguardo_iziz", "body": "mpfb_male", "label": "Eguardo (Iziz NPC)"},
	{"people": "izani", "tier": "npc_vizelia_iziz", "body": "mpfb_female", "label": "Vizelia (Iziz NPC)"},
	{"people": "talovolci", "tier": "pc_henrix_talovolci", "body": "mpfb_male", "label": "Henrix (PC)"},
	{"people": "jimjam", "tier": "pc_darmodhi_jimjam", "body": "mpfb_male", "label": "Darmodhi (PC)"},
	{"people": "voth_arcologies", "tier": "npc_voth_assassin", "body": "mpfb_male", "label": "Voth Assassin (NPC)"},
	{"people": "beast_riders", "tier": "pc_jaqaar_tiger_tribe", "body": "mpfb_male", "label": "Jaqaar (PC)"},
	{"people": "islanders", "tier": "npc_matu_smuggler_chief", "body": "mpfb_male", "label": "Matu (Smuggler NPC)"},
	{"people": "fellgangs", "tier": "pc_rorri_the_braggart", "body": "mpfb_male", "label": "Rorri the Braggart (PC)"},
]

const FIXED_TARGETS := [
	{"people": "historians", "tier": "pc_relic_lancer", "body": "mpfb_male", "label": "#1 Remius Carbine"},
	{"people": "izani", "tier": "pc_rigo_iziz_musketeer", "body": "mpfb_male", "label": "#2 Rigo Collar"},
	{"people": "xanadu", "tier": "pc_samyu_golden_tears", "body": "mpfb_male", "label": "#3 Samyu Greataxe"},
	{"people": "beast_riders", "tier": "pc_styv_mammoth_brawler", "body": "mpfb_male", "label": "#4 Styv Axes"},
	{"people": "northern_pass_caravaneers", "tier": "pc_yuri_silkhead_mercenary", "body": "mpfb_male", "label": "#5 Yuri Cloak", "yaw_extra": PI},
	{"people": "yonni", "tier": "pc_yonni_twinless_maiden", "body": "mpfb_female", "label": "#6 Zeni (PC)"},
	{"people": "yusar", "tier": "crescent_vigilant", "body": "mpfb_male", "label": "#7 Crescent Vigilant"},
	{"people": "iron_republic", "tier": "crimson_technomancer", "body": "mpfb_male", "label": "#8 Crimson Technomancer"},
	{"people": "yuni", "tier": "yuni_hero_qiblai_legate", "body": "mpfb_male", "label": "#9 Qiblai Legate"},
	{"people": "shumari", "tier": "hero_urudiru_master", "body": "mpfb_male", "label": "#10 Urudiru Mask", "closeup_head": true},
	{"people": "izani", "tier": "phil", "body": "mpfb_male", "label": "#11 Phil Meshy Hero", "hero_glb": "heroes/phil.glb"},
	{"people": "xanadu", "tier": "sultan_court", "body": "mpfb_male", "label": "#12 Sultan Tray Arm", "clip": "idle"},
	{"people": "xanadu", "tier": "grand_vizier_of_xanadu", "body": "mpfb_male", "label": "#13 Vizier Cobra Staff"},
]

var out_dir: String = ""
var stage_root: Node3D
var cam: Camera3D
var peoples_by_id: Dictionary = {}
var presets_list: Array = []

var _phase: int = 0
var _idx: int = 0
var _wait: int = 0
var _cur_node: Node3D = null
var _cur_fig: KCharFigure = null
var _cur_spec: Dictionary = {}
var _sub_mode: int = 0 # 0=PBR front, 1=RGB front, 2=RGB back
var _tmp_front_bleed: int = 0
var _tmp_open_torso: bool = false
var _audit_rows: Array = []


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://audit_out")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PlayerAvatar.RES_THUMB_DIR))

	DisplayServer.window_set_size(Vector2i(720, 880))
	root.content_scale_size = Vector2i(720, 880)

	var parr := StudioData.load_merged_peoples()
	peoples_by_id = StudioData.build_peoples_by_id(parr)
	presets_list = PlayerAvatar.make_default_presets()

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.14, 0.16, 0.22)
	psm.sky_horizon_color = Color(0.30, 0.26, 0.22)
	psm.ground_horizon_color = Color(0.16, 0.14, 0.12)
	psm.ground_bottom_color = Color(0.08, 0.07, 0.06)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.11, 0.10)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.92
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30.0, 28.0, 0.0)
	key.light_color = Color(1.0, 0.96, 0.90)
	key.light_energy = 1.75
	key.shadow_enabled = true
	stage_root.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18.0, -148.0, 0.0)
	rim.light_color = Color(0.76, 0.88, 1.0)
	rim.light_energy = 0.85
	stage_root.add_child(rim)

	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.3, 1.4, 2.2)
	fill.light_color = Color(1.0, 0.92, 0.82)
	fill.light_energy = 0.60
	fill.omni_range = 7.0
	stage_root.add_child(fill)

	cam = Camera3D.new()
	cam.fov = 34.0
	cam.current = true
	stage_root.add_child(cam)


func _clear_cur() -> void:
	if _cur_node != null and is_instance_valid(_cur_node):
		stage_root.remove_child(_cur_node)
		_cur_node.free()
	_cur_node = null
	_cur_fig = null


static func _head_crest_top_y(node: Node, base_scale: float) -> float:
	var top_y := 1.76 * base_scale
	var stack: Array = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		var nm := String(cur.name)
		# Skip held hand/back prop sockets so tall spears/longbows don't zoom out portrait framing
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
							var corner := ab.position + Vector3(ab.size.x * ix, ab.size.y * iy, ab.size.z * iz)
							var wy := (xf * corner).y
							if wy <= 2.35 * base_scale and wy > top_y:
								top_y = wy
		for ch in cur.get_children():
			stack.append(ch)
	return top_y


func _spawn_preset_thumb(p: Dictionary) -> void:
	_clear_cur()
	var fg := PlayerAvatar.spawn_figure_from_preset(p, false, true)
	fg.set_process(false)
	stage_root.add_child(fg)
	fg.play("")
	fg.rest_pose()
	fg.rotation.y = -0.22
	_cur_node = fg
	_cur_fig = fg
	var sc := fg.size if fg.size > 0.1 else 1.0
	var y_top := _head_crest_top_y(fg, sc) + 0.055 * sc
	var y_bot := 0.78 * sc
	var span := maxf(0.88 * sc, y_top - y_bot)
	var mid_y := y_top - span * 0.50
	cam.fov = 30.0
	var dist := (span * 0.50) / tan(deg_to_rad(cam.fov * 0.5)) * 1.06
	var tgt := Vector3(0.0, mid_y, 0.0)
	cam.look_at_from_position(tgt + Vector3(0.16 * sc, 0.04 * sc, dist), tgt, Vector3.UP)


func _spawn_audit_target(spec: Dictionary) -> void:
	_clear_cur()
	_cur_spec = spec.duplicate(true)
	var pid := String(spec["people"])
	var tid := String(spec["tier"])
	var bid := String(spec["body"])
	if spec.has("hero_glb"):
		var hfig := KratorSimCrowd.HeroGlbFigure.make_from_glb("%s/%s" % [DIR, String(spec["hero_glb"])], 1.045)
		stage_root.add_child(hfig)
		_cur_node = hfig
		_cur_fig = null
		cam.fov = 35.0
		cam.look_at_from_position(Vector3(0.28, 1.08, 2.85), Vector3(0.0, 0.96, 0.0), Vector3.UP)
		return

	var fg := KratorSimCrowd.create_cached_figure(bid)
	fg.set_process(false)
	stage_root.add_child(fg)
	var rec := KratorSimCrowd.build_cultural_record(101, fg.kit, pid, tid)
	if peoples_by_id.has(pid):
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id[pid] as Dictionary, bid, tid)
	fg.apply(rec)
	var h_d: Dictionary = rec.get("hold", {}) if rec.get("hold") is Dictionary else {}
	if not h_d.is_empty():
		fg.hold(h_d)
	var want_clip := String(spec.get("clip", "a_pose"))
	if want_clip == "a_pose":
		fg.play("")
		fg.rest_pose()
	else:
		fg.play(want_clip)
		for _k in 8:
			fg._process(1.0 / 30.0)
	_cur_node = fg
	_cur_fig = fg
	_position_audit_cam(0.18)


func _position_audit_cam(yaw_rad: float) -> void:
	var sc := _cur_fig.size if _cur_fig != null else 1.0
	if bool(_cur_spec.get("closeup_head", false)):
		var tgt_h := Vector3(0.0, 1.54 * sc, 0.0)
		var dist_h := 1.18 * sc
		cam.fov = 28.0
		cam.look_at_from_position(tgt_h + Vector3(sin(yaw_rad) * dist_h, 0.05 * sc, cos(yaw_rad) * dist_h), tgt_h, Vector3.UP)
	else:
		var tgt := Vector3(0.0, 0.94 * sc, 0.0)
		var dist := 3.05 * sc
		cam.fov = 35.0
		cam.look_at_from_position(tgt + Vector3(sin(yaw_rad) * dist, 0.14 * sc, cos(yaw_rad) * dist), tgt, Vector3.UP)


func _analyze_rgb_image(img: Image, rec: Dictionary) -> Dictionary:
	# In debug_mode == 1 (RGB Layer Audit):
	#   Body skin = Pure RED (R > 0.72, G < 0.18, B < 0.18)
	#   Torso = GREEN, Legs = BLUE, Head = YELLOW, Gloves = CYAN, Feet = MAGENTA, Back/Cape = ORANGE
	var w := img.get_width()
	var h := img.get_height()
	var red_mid_px := 0
	var total_fg := 0
	var open_torso := false
	var arm_d: Dictionary = rec.get("armour", {}) if rec.get("armour") is Dictionary else {}
	var torso_id := String(arm_d.get("torso", "")) if arm_d.get("torso") != null else ""
	if _cur_fig != null and torso_id != "":
		for it in _cur_fig.kit.get("items", []):
			if String((it as Dictionary).get("id", "")) == torso_id and bool((it as Dictionary).get("open_torso", false)):
				open_torso = true
				break
	for y in range(int(h * 0.28), int(h * 0.62)):
		for x in range(int(w * 0.36), int(w * 0.64)):
			var c := img.get_pixel(x, y)
			if c.r > 0.18 or c.g > 0.18 or c.b > 0.18:
				total_fg += 1
			if not open_torso and c.r > 0.72 and c.g < 0.18 and c.b < 0.18:
				# Check if surrounded by green/blue garment pixels (interior bleed vs exposed neck/hands)
				var c_up := img.get_pixel(x, maxi(0, y - 8))
				var c_dn := img.get_pixel(x, mini(h - 1, y + 8))
				var up_gar := (c_up.g > 0.45 and c_up.r < 0.35) or (c_up.b > 0.45 and c_up.r < 0.35)
				var dn_gar := (c_dn.g > 0.45 and c_dn.r < 0.35) or (c_dn.b > 0.45 and c_dn.r < 0.35)
				if up_gar and dn_gar:
					red_mid_px += 1
	return {"enclosed_skin_bleed_px": red_mid_px, "open_torso": open_torso, "fg_px": total_fg}


func _process(_dt: float) -> bool:
	# Phase 0: 25 preset thumbnails (always regenerate cleanly in A-pose head-to-hip framing)
	if _phase == 0:
		if _idx >= presets_list.size():
			_phase = 1
			_idx = 0
			_sub_mode = 0
			_wait = 0
			return false
		if _wait == 0:
			_spawn_preset_thumb(presets_list[_idx] as Dictionary)
		_wait += 1
		if _wait >= 4:
			var img := root.get_viewport().get_texture().get_image()
			img.resize(180, 220, Image.INTERPOLATE_LANCZOS)
			var pid := String((presets_list[_idx] as Dictionary)["id"])
			var out_p := "%s/%s.png" % [ProjectSettings.globalize_path(PlayerAvatar.RES_THUMB_DIR), pid]
			img.save_png(out_p)
			print("THUMB_OK ", pid, " -> ", out_p)
			_idx += 1
			_wait = 0
		return false

	# Phase 1: 12 New Heroes + 13 Fixed Targets (PBR + RGB Front + RGB Back)
	var all_targets := NEW_HEROES + FIXED_TARGETS
	if _phase == 1:
		if _idx >= all_targets.size():
			_clear_cur()
			var rep_path := "%s/rgb_audit_report.json" % out_dir
			var f := FileAccess.open(rep_path, FileAccess.WRITE)
			if f != null:
				f.store_string(JSON.stringify({"results": _audit_rows}, "  "))
				f.close()
			print("AUDIT_COMPLETE count=", _audit_rows.size(), " report=", rep_path)
			quit(0)
			return true

		var spec: Dictionary = all_targets[_idx]
		var slug := "%02d_%s_%s" % [_idx + 1, String(spec["people"]), String(spec["tier"])]
		if _wait == 0:
			if _sub_mode == 0:
				_spawn_audit_target(spec)
				if _cur_fig != null:
					_cur_fig.set_debug_mode(0)
					if spec.has("yaw_extra"):
						_position_audit_cam(float(spec["yaw_extra"]))
			elif _sub_mode == 1:
				if _cur_fig != null:
					_cur_fig.set_debug_mode(1)
					_position_audit_cam(0.08)
			elif _sub_mode == 2:
				if _cur_fig != null:
					_cur_fig.set_debug_mode(1)
					_position_audit_cam(PI + 0.08)
		_wait += 1
		if _wait >= 4:
			var img2 := root.get_viewport().get_texture().get_image()
			if _sub_mode == 0:
				img2.save_png("%s/%s_pbr.png" % [out_dir, slug])
				if _cur_fig == null:
					# HeroGlbFigure (e.g. Phil) has no modular layer shader; record clean pass
					_audit_rows.append({"target": slug, "label": spec["label"], "hero_glb": true, "front_bleed_px": 0, "back_bleed_px": 0})
					print("RENDER_OK ", slug, " (hero_glb)")
					_idx += 1
					_sub_mode = 0
					_wait = 0
					return false
				_sub_mode = 1
				_wait = 0
			elif _sub_mode == 1:
				img2.save_png("%s/%s_rgb_front.png" % [out_dir, slug])
				var st_f := _analyze_rgb_image(img2, _cur_fig.record)
				_tmp_front_bleed = int(st_f["enclosed_skin_bleed_px"])
				_tmp_open_torso = bool(st_f["open_torso"])
				_sub_mode = 2
				_wait = 0
			elif _sub_mode == 2:
				img2.save_png("%s/%s_rgb_back.png" % [out_dir, slug])
				var st_b := _analyze_rgb_image(img2, _cur_fig.record)
				var row := {
					"target": slug,
					"label": spec["label"],
					"open_torso": _tmp_open_torso,
					"front_bleed_px": _tmp_front_bleed,
					"back_bleed_px": int(st_b["enclosed_skin_bleed_px"]),
				}
				_audit_rows.append(row)
				print("AUDIT_ROW ", slug, " front_bleed=", row["front_bleed_px"], " back_bleed=", row["back_bleed_px"])
				_idx += 1
				_sub_mode = 0
				_wait = 0
		return false
	return false
