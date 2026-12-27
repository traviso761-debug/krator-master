# Tab 2 — Animation & Posture Studio (`res://krator/character_lab/tab_anim_posture.gd`, replaces `animation-lab.html`).
# Features:
#   - Searchable clip browser (`clips.json` + `skeleton.json`), group filter, Play/Pause, Timeline Scrubber (`HSlider`),
#     `-1 Frame` / `+1 Frame` steppers (30 Hz), and Playback Speed (`0.1x .. 2.0x`)
#   - Simultaneous `6-Body Lineup` toggle (`Male`, `Female`, `Giant`, `Short/Stocky`, `Tall/Lean`, `4-Arm`) synced to exact frame
#   - Live Per-Joint Posture Sliders (`Spine`, `Spine1`, `Spine2`, `Neck`, `Head`, `LeftShoulder`/`RightShoulder` drop/back + pitch/roll/yaw,
#     body-global vs per-clip override) with `Save to posture.json` & `Reset`
#   - Direct-to-disk Clip Review Marks & Notes (`anim_reviews.json` + `anim_reviews_history.jsonl`)
class_name KratorCharTabAnimPosture
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const StudioHelpers := preload("res://krator/character_lab/studio_helpers.gd")
const KratorCharTabWardrobe := preload("res://krator/character_lab/tab_wardrobe.gd")

const LINEUP_SPECS := [
	{"id": "male_neutral", "label": "1. Male", "body": "mpfb_male", "people": "xanadu", "tier": "guard", "morph": {}, "mods": []},
	{"id": "female_neutral", "label": "2. Female", "body": "mpfb_female", "people": "xanadu", "tier": "guard", "morph": {}, "mods": []},
	{"id": "short_stocky", "label": "3. Short/Stocky", "body": "mpfb_male", "people": "fellgangs", "tier": "blakhed_stairman", "morph": {"height": -0.78, "weight": 0.62, "muscle": 0.60}, "mods": []},
	{"id": "tall_lean", "label": "4. Tall/Lean", "body": "mpfb_female", "people": "izani", "tier": "praetorian", "morph": {"height": 0.75, "weight": -0.72, "muscle": -0.20}, "mods": []},
	{"id": "giant_patrol", "label": "5. Giant", "body": "mpfb_giant", "people": "giants", "tier": "patrol", "morph": {"muscle": 0.55, "weight": 0.20}, "mods": []},
	{"id": "four_arm", "label": "6. 4-Arm", "body": "mpfb_male", "people": "shumari", "tier": "gedu_shu_guard_4arm", "morph": {"muscle": 0.65, "weight": 0.22}, "mods": ["mod_arms_flesh"], "lineup_scale": 1.18},
]

const POSTURE_SLIDER_DEFS := [
	{"key": "Spine", "label": "Spine Pitch", "lo": -60.0, "hi": 60.0},
	{"key": "Spine1", "label": "Spine1 Pitch", "lo": -60.0, "hi": 60.0},
	{"key": "Spine2", "label": "Spine2 Pitch", "lo": -60.0, "hi": 60.0},
	{"key": "Neck", "label": "Neck Pitch", "lo": -60.0, "hi": 60.0},
	{"key": "Head", "label": "Head Pitch", "lo": -60.0, "hi": 60.0},
	{"key": "nTurn", "label": "Head/Neck Yaw", "lo": -60.0, "hi": 60.0},
	{"key": "nSide", "label": "Neck Roll", "lo": -45.0, "hi": 45.0},
	{"key": "drop", "label": "L/R Shldr Roll", "lo": -45.0, "hi": 60.0},
	{"key": "back", "label": "L/R Shldr Yaw", "lo": -45.0, "hi": 60.0},
	{"key": "lean", "label": "Hip Lean Pitch", "lo": -45.0, "hi": 45.0},
	{"key": "pelvis", "label": "Pelvis Tilt", "lo": -45.0, "hi": 45.0},
	{"key": "l_sh_pitch", "label": "L.Shldr Pitch", "lo": -45.0, "hi": 45.0},
	{"key": "r_sh_pitch", "label": "R.Shldr Pitch", "lo": -45.0, "hi": 45.0},
]

const SPEED_OPTIONS := [0.1, 0.25, 0.5, 1.0, 1.5, 2.0]

var host: Node3D = null
var stage_root: Node3D = null
var ui_root: Control = null

var peoples: Array = []
var peoples_by_id: Dictionary = {}
var clips_doc: Dictionary = {}
var posture_doc: Dictionary = {}
var posture_disk_backup: Dictionary = {}
var anim_reviews_doc: Dictionary = {}

var lineup_entries: Array[Dictionary] = []   # [{spec, slot_node, fig, ring}]
var lineup_six_on: bool = true
var paused: bool = false
var speed_mult: float = 1.0
var current_clip: String = "walk"
var current_time: float = 0.0
var current_duration: float = 1.0
var posture_scope: String = "clip"           # "body" | "clip"
var posture_body_key: String = "mpfb_male"

var all_clips: Array[Dictionary] = []        # [{key, label, group, loop}]
var filtered_clips: Array[Dictionary] = []
var group_ids: Array[String] = ["all"]

# UI widgets
var _syncing_ui: bool = false
var _scrubbing: bool = false
var _group_opt: OptionButton
var _search_edit: LineEdit
var _clip_list: ItemList
var _clip_count_lbl: Label
var _play_btn: Button
var _scrub_slider: HSlider
var _time_lbl: Label
var _speed_opt: OptionButton
var _lineup_chk: CheckButton
var _dress_opt: OptionButton
var _dress_cult_ids: Array[String] = []

var _scope_body_btn: Button
var _scope_clip_btn: Button
var _pose_body_opt: OptionButton
var _pose_sliders: Dictionary = {}           # key -> {slider, spin}
var _verdict_btns: Dictionary = {}           # "good"|"fix"|"bad" -> Button
var _review_note_edit: TextEdit
var _review_badge_lbl: Label
var _status_lbl: Label

func setup(p_host: Node3D, p_stage_root: Node3D, p_ui_parent: Control, p_peoples: Array) -> void:
	host = p_host
	stage_root = p_stage_root
	peoples = p_peoples
	peoples_by_id = StudioData.build_peoples_by_id(peoples)
	clips_doc = StudioData.read_json_dict("clips.json")
	posture_doc = StudioData.load_posture_doc()
	posture_disk_backup = posture_doc.duplicate(true)
	anim_reviews_doc = StudioData.load_anim_reviews_doc()
	_build_clip_catalog()
	_build_ui(p_ui_parent)

func set_active(active: bool) -> void:
	if ui_root != null:
		ui_root.visible = active
	if stage_root != null:
		stage_root.visible = active
	if active:
		if lineup_entries.is_empty():
			_spawn_lineup_figures()
		_layout_lineup_positions()
		play_clip(current_clip)

func get_active_figures() -> Array:
	var out: Array = []
	for e: Dictionary in lineup_entries:
		var slot_n: Node3D = e.get("slot_node") as Node3D
		var fg: KCharFigure = e.get("fig") as KCharFigure
		if fg != null and is_instance_valid(fg) and (slot_n == null or slot_n.visible):
			out.append(fg)
	return out

func get_lineup_sync_positions() -> Array[float]:
	var times: Array[float] = []
	for e: Dictionary in lineup_entries:
		var slot_n: Node3D = e.get("slot_node") as Node3D
		var fg: KCharFigure = e.get("fig") as KCharFigure
		if fg != null and is_instance_valid(fg) and (slot_n == null or slot_n.visible):
			times.append(fg.player.current_animation_position if fg.player != null else 0.0)
	return times

func step_tab(dt: float) -> void:
	if stage_root == null or not stage_root.visible or lineup_entries.is_empty():
		return
	if not paused and not _scrubbing and current_duration > 0.001:
		current_time = fposmod(current_time + clampf(dt, 0.0, 0.05) * speed_mult, current_duration)
		_sync_all_figures_to_time(current_time, clampf(dt, 0.0, 0.05) * speed_mult)
		_update_timeline_readout()

# ---------------------------------------------------------------------------
# Clip Catalog & UI Layout
# ---------------------------------------------------------------------------

func _build_clip_catalog() -> void:
	var cat: Dictionary = StudioHelpers.build_clip_catalog(clips_doc)
	all_clips = cat["clips"] as Array[Dictionary]
	group_ids = cat["groups"] as Array[String]
	# the clip packs' clips too (data/characters/clip-packs/*.json: clips beside anims.glb, tools/make_mpfb.py clip-pack),
	# each under its own group and under "pack: <name>"
	var seen := {}
	for cd: Dictionary in all_clips:
		seen[str(cd["key"])] = true
	var pdir := "res://data/characters/clip-packs"
	if DirAccess.dir_exists_absolute(pdir):
		var files := DirAccess.get_files_at(pdir)
		files.sort()
		for pf: String in files:
			if not pf.ends_with(".json"):
				continue
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(pdir + "/" + pf))
			if not (doc is Dictionary):
				continue
			for cv: Variant in ((doc as Dictionary).get("clips", []) as Array):
				var pc: Dictionary = cv as Dictionary
				var pk := str(pc.get("key", ""))
				if pk == "" or seen.has(pk):
					continue
				seen[pk] = true
				var pg := str(pc.get("group", "other"))
				if not group_ids.has(pg):
					group_ids.append(pg)
				all_clips.append({"key": pk, "label": "%s  [%s]" % [str(pc.get("label", pk)), pf.get_basename()], "group": pg,
					"loop": bool(pc.get("loop", true)), "hold": {}, "two_hands": []})

func _build_ui(parent: Control) -> void:
	ui_root = Control.new()
	ui_root.name = "TabAnimPostureUI"
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(ui_root)
	var left_p := KratorCharTabWardrobe._make_side_panel(true)
	ui_root.add_child(left_p)
	var lv := KratorCharTabWardrobe._make_scroll_vbox(left_p)
	var right_p := KratorCharTabWardrobe._make_side_panel(false)
	ui_root.add_child(right_p)
	var rv := KratorCharTabWardrobe._make_scroll_vbox(right_p)
	_build_left_ui(lv)
	_build_right_ui(rv)
	_apply_clip_filters()

func _build_left_ui(lv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(lv, "CLIP LEDGER & TIMELINE SCRUBBER")
	_group_opt = KratorCharTabWardrobe._labeled_opt(lv, "Group:")
	for gid: String in group_ids:
		_group_opt.add_item("Group: " + gid.capitalize())
	_group_opt.item_selected.connect(func(_i: int): _apply_clip_filters())
	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search 200+ clips by key, label, note..."
	_search_edit.add_theme_font_size_override("font_size", 11)
	_search_edit.text_changed.connect(func(_t: String): _apply_clip_filters())
	lv.add_child(_search_edit)
	_clip_count_lbl = KratorHostUI._tag_lbl("0 clips")
	lv.add_child(_clip_count_lbl)
	_clip_list = ItemList.new()
	_clip_list.custom_minimum_size = Vector2(0, 150)
	_clip_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clip_list.add_theme_font_size_override("font_size", 11)
	_clip_list.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < filtered_clips.size():
			play_clip(str(filtered_clips[idx]["key"]))
	)
	lv.add_child(_clip_list)
	# Playback Transport & Frame Steppers
	var tr_row := HBoxContainer.new()
	tr_row.add_theme_constant_override("separation", 4)
	lv.add_child(tr_row)
	_play_btn = KratorHostUI._make_btn("Pause", "Play / Pause timeline (Space)")
	_play_btn.custom_minimum_size = Vector2(64, 0)
	_play_btn.pressed.connect(func(): set_paused_state(not paused))
	tr_row.add_child(_play_btn)
	var step_m1 := KratorHostUI._make_btn("-1 Fr", "Step backward 1 frame (1/30 s)")
	step_m1.pressed.connect(func(): step_frames(-1))
	tr_row.add_child(step_m1)
	var step_p1 := KratorHostUI._make_btn("+1 Fr", "Step forward 1 frame (1/30 s)")
	step_p1.pressed.connect(func(): step_frames(1))
	tr_row.add_child(step_p1)
	_speed_opt = OptionButton.new()
	_speed_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	KratorHostUI._style_btn(_speed_opt)
	for sp: float in SPEED_OPTIONS:
		_speed_opt.add_item("%.2fx" % sp if sp < 0.5 else "%.1fx" % sp)
	_speed_opt.select(3) # 1.0x
	_speed_opt.item_selected.connect(func(idx: int):
		speed_mult = float(SPEED_OPTIONS[clampi(idx, 0, SPEED_OPTIONS.size() - 1)])
	)
	tr_row.add_child(_speed_opt)
	_scrub_slider = HSlider.new()
	_scrub_slider.min_value = 0.0
	_scrub_slider.max_value = 1.0
	_scrub_slider.step = 0.001
	_scrub_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scrub_slider.focus_mode = Control.FOCUS_NONE
	_scrub_slider.drag_started.connect(func(): _scrubbing = true; set_paused_state(true))
	_scrub_slider.drag_ended.connect(func(_chg: bool): _scrubbing = false)
	_scrub_slider.value_changed.connect(func(u: float):
		if _syncing_ui:
			return
		set_paused_state(true)
		seek_normalized(u)
	)
	lv.add_child(_scrub_slider)
	_time_lbl = KratorHostUI._tag_lbl("0.00 / 1.00 s (Frame 0)")
	lv.add_child(_time_lbl)
	# 6-Body Simultaneous Comparison Lineup
	KratorCharTabWardrobe._sec_hdr(lv, "6-BODY COMPARISON LINEUP")
	_lineup_chk = CheckButton.new()
	_lineup_chk.text = "6-Body Simultaneous Lineup"
	_lineup_chk.tooltip_text = "Compare Male, Female, Short/Stocky, Tall/Lean, Giant & 4-Arm in exact frame sync"
	_lineup_chk.button_pressed = true
	_lineup_chk.focus_mode = Control.FOCUS_NONE
	_lineup_chk.add_theme_font_size_override("font_size", 11)
	_lineup_chk.toggled.connect(func(on: bool): set_six_body_lineup(on))
	lv.add_child(_lineup_chk)
	_dress_opt = KratorCharTabWardrobe._labeled_opt(lv, "Dress:")
	_dress_opt.add_item("Cast Signature Outfits")
	_dress_cult_ids.append("")
	for pv: Variant in peoples:
		var pd: Dictionary = pv as Dictionary
		_dress_opt.add_item(StudioData.short_culture_name(pd))
		_dress_cult_ids.append(str(pd.get("id", "")))
	_dress_opt.item_selected.connect(func(idx: int):
		var cid: String = _dress_cult_ids[clampi(idx, 0, _dress_cult_ids.size() - 1)]
		_redress_lineup(cid)
	)
	# Clip Review Marks & Notes (`anim_reviews.json`)
	KratorCharTabWardrobe._sec_hdr(lv, "CLIP REVIEW MARKS (anim_reviews.json)")
	var v_row := HBoxContainer.new()
	v_row.add_theme_constant_override("separation", 4)
	lv.add_child(v_row)
	for pair: Array in [["good", "✓ Good", Color(0.45, 0.95, 0.58)], ["fix", "⚠ Needs Fix", Color(1.0, 0.84, 0.36)], ["bad", "✗ Bad", Color(1.0, 0.44, 0.40)]]:
		var vk: String = str(pair[0])
		var vb := KratorHostUI._make_btn(str(pair[1]), "Mark clip verdict as " + vk, true)
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_color_override("font_color", pair[2] as Color)
		vb.pressed.connect(func(): _toggle_verdict(vk))
		v_row.add_child(vb)
		_verdict_btns[vk] = vb
	_review_badge_lbl = KratorHostUI._tag_lbl("Unreviewed")
	lv.add_child(_review_badge_lbl)
	_review_note_edit = TextEdit.new()
	_review_note_edit.placeholder_text = "Clip issue note (e.g. paddle clips chest at f14)..."
	_review_note_edit.custom_minimum_size = Vector2(0, 48)
	_review_note_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_review_note_edit.add_theme_font_size_override("font_size", 11)
	lv.add_child(_review_note_edit)
	var rv_btns := HBoxContainer.new()
	rv_btns.add_theme_constant_override("separation", 4)
	lv.add_child(rv_btns)
	var sv_rv := KratorHostUI._make_btn("Save Clip Note", "Write review directly to anim_reviews.json")
	sv_rv.pressed.connect(func(): save_current_clip_review(_active_verdict(), _review_note_edit.text))
	rv_btns.add_child(sv_rv)
	var cl_rv := KratorHostUI._make_btn("Clear Mark", "Remove review mark for this clip")
	cl_rv.pressed.connect(func(): save_current_clip_review("", ""))
	rv_btns.add_child(cl_rv)

func _build_right_ui(rv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(rv, "LIVE PER-JOINT POSTURE SLIDERS")
	var sc_row := HBoxContainer.new()
	sc_row.add_theme_constant_override("separation", 4)
	rv.add_child(sc_row)
	_scope_clip_btn = KratorHostUI._make_btn("This Clip Override", "Edit additive posture delta for the active clip", true)
	_scope_clip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scope_clip_btn.set_pressed_no_signal(true)
	_scope_clip_btn.pressed.connect(func():
		posture_scope = "clip"
		_scope_clip_btn.set_pressed_no_signal(true)
		_scope_body_btn.set_pressed_no_signal(false)
		_sync_posture_ui()
	)
	sc_row.add_child(_scope_clip_btn)
	_scope_body_btn = KratorHostUI._make_btn("Body Global", "Edit global baseline posture across every clip", true)
	_scope_body_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scope_body_btn.pressed.connect(func():
		posture_scope = "body"
		_scope_body_btn.set_pressed_no_signal(true)
		_scope_clip_btn.set_pressed_no_signal(false)
		_sync_posture_ui()
	)
	sc_row.add_child(_scope_body_btn)
	_pose_body_opt = KratorCharTabWardrobe._labeled_opt(rv, "Target:")
	_pose_body_opt.add_item("mpfb_male (+ Giant)")
	_pose_body_opt.add_item("mpfb_female")
	_pose_body_opt.item_selected.connect(func(idx: int):
		posture_body_key = "mpfb_female" if idx == 1 else "mpfb_male"
		_sync_posture_ui()
	)
	_pose_sliders = StudioHelpers.make_posture_slider_rows(rv, POSTURE_SLIDER_DEFS, func(pkey: String, v: float, from_slider: bool):
		if _syncing_ui:
			return
		_syncing_ui = true
		var w: Dictionary = _pose_sliders[pkey] as Dictionary
		if from_slider:
			(w["spin"] as SpinBox).value = v
		else:
			(w["slider"] as HSlider).value = v
		_syncing_ui = false
		_set_posture_joint_value(pkey, v)
	)
	var p_btns := HBoxContainer.new()
	p_btns.add_theme_constant_override("separation", 4)
	rv.add_child(p_btns)
	var save_p := KratorHostUI._make_btn("Save -> posture.json", "Write updated body & clip posture angles directly to res://data/characters/posture.json")
	save_p.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68))
	save_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_p.pressed.connect(save_posture_to_disk)
	p_btns.add_child(save_p)
	var rst_p := KratorHostUI._make_btn("Reset", "Reload original posture.json values from disk")
	rst_p.pressed.connect(reset_posture_from_disk)
	p_btns.add_child(rst_p)
	var clr_clip_p := KratorHostUI._make_btn("Clear Clip Override", "Remove per-clip posture overrides for the active clip & body")
	clr_clip_p.pressed.connect(_clear_current_clip_posture)
	rv.add_child(clr_clip_p)
	_status_lbl = KratorHostUI._tag_lbl("Ready · 6-Body frame-locked lineup active.")
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_status_lbl)

# ---------------------------------------------------------------------------
# 6-Body Lineup Spawning, Exact Frame Sync & Posture Application
# ---------------------------------------------------------------------------

func _spawn_lineup_figures() -> void:
	for e: Dictionary in lineup_entries:
		var sn: Node3D = e.get("slot_node") as Node3D
		if sn != null and is_instance_valid(sn):
			if sn.get_parent() != null:
				sn.get_parent().remove_child(sn)
			sn.queue_free()
	lineup_entries.clear()
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.76, 0.58, 0.24)
	ring_mat.metallic = 0.65
	ring_mat.roughness = 0.36
	for i: int in range(LINEUP_SPECS.size()):
		var sp: Dictionary = LINEUP_SPECS[i] as Dictionary
		var bid: String = str(sp["body"])
		if not DirAccess.dir_exists_absolute("%s/pieces/%s" % [StudioData.DATA_DIR, bid]):
			continue
		var slot_n := Node3D.new()
		slot_n.name = "LineupSlot_%d" % i
		stage_root.add_child(slot_n)
		var ring_mi := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.36
		torus.outer_radius = 0.40
		torus.rings = 32
		torus.ring_segments = 8
		torus.material = ring_mat
		ring_mi.mesh = torus
		ring_mi.position.y = 0.004
		slot_n.add_child(ring_mi)
		var fg := KratorSimCrowd.create_cached_figure(bid)
		fg.name = "Fig_" + str(sp["id"])
		fg.cloth = true
		slot_n.add_child(fg)
		var rec: Dictionary = _build_cast_record(fg, sp, "")
		fg.apply(rec)
		lineup_entries.append({"spec": sp, "slot_node": slot_n, "fig": fg, "ring": ring_mi})
	_push_posture_doc_to_figures()

func _build_cast_record(fg: KCharFigure, sp: Dictionary, override_cult: String) -> Dictionary:
	var pid: String = override_cult if (override_cult != "" and peoples_by_id.has(override_cult)) else str(sp["people"])
	var tid: String = "" if override_cult != "" else str(sp["tier"])
	if not peoples_by_id.has(pid):
		pid = "xanadu"
		tid = ""
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(101, fg.kit, pid, tid)
	if tid != "" and peoples_by_id.has(pid):
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id[pid] as Dictionary, fg.body, tid)
	if sp.has("lineup_scale"):
		rec["scale"] = float(sp["lineup_scale"])
	var req_mods: Array = sp.get("mods", []) as Array
	if not req_mods.is_empty():
		var m_copy: Array = []
		for mv: Variant in req_mods:
			m_copy.append(str(mv))
		rec["mods"] = m_copy
		# Ensure 4-arm top fits when overriding culture
		for sl: String in ["torso", "legs", "feet"]:
			var aid: Variant = (rec["armour"] as Dictionary).get(sl)
			if aid != null:
				var ok_fit: bool = false
				for it_v: Variant in (fg.kit["items"] as Array):
					var it: Dictionary = it_v as Dictionary
					if str(it.get("id", "")) == str(aid) and KChar.fits(it, rec, fg.kit):
						ok_fit = true
						break
				if not ok_fit:
					(rec["armour"] as Dictionary)[sl] = null
	var morph_ov: Dictionary = sp.get("morph", {}) as Dictionary
	if not (rec.get("morph") is Dictionary):
		rec["morph"] = {}
	for mk_v: Variant in morph_ov.keys():
		(rec["morph"] as Dictionary)[str(mk_v)] = float(morph_ov[mk_v])
	return rec

func _redress_lineup(cult_id: String) -> void:
	for e: Dictionary in lineup_entries:
		var fg: KCharFigure = e["fig"] as KCharFigure
		var sp: Dictionary = e["spec"] as Dictionary
		fg.apply(_build_cast_record(fg, sp, cult_id))
	_equip_clip_props_on_lineup(current_clip)
	_sync_all_figures_to_time(current_time, 0.02)
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func set_six_body_lineup(on: bool) -> void:
	lineup_six_on = on
	if _lineup_chk != null:
		_lineup_chk.set_pressed_no_signal(on)
	_layout_lineup_positions()
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func _layout_lineup_positions() -> void:
	if lineup_entries.is_empty():
		return
	if not lineup_six_on:
		for i: int in range(lineup_entries.size()):
			var sn0: Node3D = lineup_entries[i]["slot_node"] as Node3D
			sn0.visible = (i == 0)
			sn0.position = Vector3.ZERO
		if host != null and host.has_method("set_studio_camera"):
			host.call("set_studio_camera", Vector3(0.0, 0.96, 0.0), 3.6, 0.35, -0.10)
		return
	# Compact curved arc so all 6 bodies (including Giant & 4-Arm) frame crisply between Left and Right Studio panels!
	var xs: Array[float] = []
	var cur_x: float = 0.0
	for i: int in range(lineup_entries.size()):
		var fg_i: KCharFigure = lineup_entries[i]["fig"] as KCharFigure
		if i > 0:
			var fg_prev: KCharFigure = lineup_entries[i - 1]["fig"] as KCharFigure
			cur_x += 0.40 * (fg_prev.size + fg_i.size)
		xs.append(cur_x)
	var mid_x: float = cur_x * 0.5
	for j: int in range(lineup_entries.size()):
		var sn: Node3D = lineup_entries[j]["slot_node"] as Node3D
		sn.visible = true
		var px: float = xs[j] - mid_x
		sn.position = Vector3(px, 0.0, -0.05 * absf(px))
	if host != null and host.has_method("set_studio_camera"):
		host.call("set_studio_camera", Vector3(0.0, 1.06, 0.0), 9.85, 0.0, -0.10)

func play_clip(clip_key: String) -> void:
	current_clip = clip_key
	current_time = 0.0
	current_duration = 1.0
	_equip_clip_props_on_lineup(clip_key)
	for e: Dictionary in lineup_entries:
		var fg: KCharFigure = e["fig"] as KCharFigure
		if fg.player != null and fg.player.has_animation(clip_key):
			var anim: Animation = fg.player.get_animation(clip_key)
			anim.loop_mode = Animation.LOOP_LINEAR
			current_duration = maxf(0.05, anim.length)
			fg.player.stop()                         # (no fade: this tab only seeks, to the clip's start first,
			fg.play(clip_key)                        # and the figure stood in the clip before)
			fg._pose_fade = KCharFigure.POSTURE_FADE
	_sync_all_figures_to_time(0.0, 0.02)
	_update_timeline_readout()
	_sync_posture_ui()
	_sync_review_ui()

func _equip_clip_props_on_lineup(clip_key: String) -> void:
	var cinfo: Dictionary = {}
	for cd: Dictionary in all_clips:
		if str(cd.get("key", "")) == clip_key:
			cinfo = cd
			break
	var hold_spec: Dictionary = {"R": null, "L": null, "both": false}
	if cinfo.get("hold") is Dictionary:
		var hmap: Dictionary = cinfo["hold"] as Dictionary
		for sd: String in ["R", "L"]:
			if hmap.get(sd) is Array and not (hmap[sd] as Array).is_empty():
				var cand: String = str((hmap[sd] as Array)[0])
				if FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, cand]):
					hold_spec[sd] = cand
	var th_arr: Array = cinfo.get("two_hands", []) as Array if cinfo.get("two_hands") is Array else []
	if hold_spec.get("R") != null and th_arr.has(str(hold_spec["R"])):
		hold_spec["both"] = true
	for e: Dictionary in lineup_entries:
		var fg: KCharFigure = e["fig"] as KCharFigure
		fg.hold(hold_spec)

func _sync_all_figures_to_time(t_sec: float, step_dt: float) -> void:
	var extra_l_p: float = _get_posture_val("l_sh_pitch")
	var extra_r_p: float = _get_posture_val("r_sh_pitch")
	for e: Dictionary in lineup_entries:
		var fg: KCharFigure = e["fig"] as KCharFigure
		if fg == null or fg.player == null or not fg.player.has_animation(current_clip):
			continue
		if fg._clip != current_clip or fg.player.current_animation != current_clip:
			fg.player.stop()
			fg.play(current_clip)
		fg._pose_fade = KCharFigure.POSTURE_FADE
		fg._since = INF                              # (no fade, so nothing for the hands to come over from: the clip's own hold)
		fg.skeleton.set_bone_pose_position(fg._hips, KChar._v(fg.skel["joints"][fg._hips]["t"]))
		fg.player.seek(clampf(t_sec, 0.0, current_duration), true)
		fg._at_end = not fg.player.is_playing()      # (scrubbed to its last frame: held there, with the posture)
		fg.skeleton.set_bone_pose_position(fg._hips, fg.skeleton.get_bone_pose_position(fg._hips) + (fg.morph["d"][fg._hips] as Vector3))
		fg._after_clip(step_dt)
		if absf(extra_l_p) > 0.01:
			var bl: int = fg.skeleton.find_bone("LeftShoulder")
			if bl >= 0:
				fg._turn(bl, Quaternion(Vector3.RIGHT, deg_to_rad(extra_l_p)))
		if absf(extra_r_p) > 0.01:
			var br: int = fg.skeleton.find_bone("RightShoulder")
			if br >= 0:
				fg._turn(br, Quaternion(Vector3.RIGHT, deg_to_rad(extra_r_p)))

func set_paused_state(p: bool) -> void:
	paused = p
	if _play_btn != null:
		_play_btn.text = "Play" if paused else "Pause"

func step_frames(frame_delta: int) -> void:
	set_paused_state(true)
	var dt_frame: float = float(frame_delta) / 30.0
	current_time = fposmod(current_time + dt_frame, maxf(0.05, current_duration))
	_sync_all_figures_to_time(current_time, 1.0 / 30.0)
	_update_timeline_readout()

func seek_normalized(u: float) -> void:
	current_time = clampf(u, 0.0, 1.0) * current_duration
	_sync_all_figures_to_time(current_time, 0.0)
	_update_timeline_readout()

func _update_timeline_readout() -> void:
	if _time_lbl == null or _scrub_slider == null:
		return
	var fr: int = int(round(current_time * 30.0))
	_time_lbl.text = "%s · %.2f / %.2f s (Frame %d)" % [current_clip, current_time, current_duration, fr]
	if not _scrubbing:
		_syncing_ui = true
		_scrub_slider.value = current_time / maxf(0.05, current_duration)
		_syncing_ui = false

func _apply_clip_filters() -> void:
	var want_g: String = group_ids[clampi(_group_opt.selected, 0, group_ids.size() - 1)] if _group_opt != null else "all"
	var q: String = _search_edit.text.strip_edges().to_lower() if _search_edit != null else ""
	var revs: Dictionary = anim_reviews_doc.get("reviews", {}) as Dictionary if anim_reviews_doc.get("reviews") is Dictionary else {}
	filtered_clips.clear()
	_clip_list.clear()
	var sel_idx: int = -1
	for cd: Dictionary in all_clips:
		var ck: String = str(cd["key"])
		var cg: String = str(cd["group"])
		if want_g != "all" and cg != want_g:
			continue
		var rv: Dictionary = revs.get(ck, {}) as Dictionary if revs.get(ck) is Dictionary else {}
		if q != "":
			var hay: String = (ck + " " + str(cd["label"]) + " " + cg + " " + str(rv.get("note", ""))).to_lower()
			if not hay.contains(q):
				continue
		var v_tag: String = ""
		var verd: String = str(rv.get("verdict", ""))
		if verd == "good":
			v_tag = "[✓] "
		elif verd == "fix":
			v_tag = "[⚠] "
		elif verd == "bad":
			v_tag = "[✗] "
		if ck == current_clip:
			sel_idx = filtered_clips.size()
		filtered_clips.append(cd)
		_clip_list.add_item("%s%s (%s)" % [v_tag, str(cd["label"]), ck])
	if sel_idx >= 0:
		_clip_list.select(sel_idx)
	_clip_count_lbl.text = "%d / %d clips (%d reviewed)" % [filtered_clips.size(), all_clips.size(), revs.size()]

# ---------------------------------------------------------------------------
# Posture Editing & Disk Persistence (`posture.json`)
# ---------------------------------------------------------------------------

func _get_posture_val(pkey: String) -> float:
	return StudioHelpers.get_posture_val(posture_doc, posture_body_key, posture_scope, current_clip, pkey)

func _set_posture_joint_value(pkey: String, total_val: float) -> void:
	StudioHelpers.set_posture_joint_value(posture_doc, posture_body_key, posture_scope, current_clip, pkey, total_val)
	_push_posture_doc_to_figures()
	_sync_all_figures_to_time(current_time, 0.0)

func _push_posture_doc_to_figures() -> void:
	StudioHelpers.push_posture_doc_to_figures(posture_doc, lineup_entries)

func _sync_posture_ui() -> void:
	_syncing_ui = true
	for pkey: String in _pose_sliders.keys():
		var w: Dictionary = _pose_sliders[pkey] as Dictionary
		var v: float = _get_posture_val(pkey)
		(w["slider"] as HSlider).value = v
		(w["spin"] as SpinBox).value = v
	_syncing_ui = false

func _clear_current_clip_posture() -> void:
	if posture_doc.get("clips") is Dictionary:
		var clips_d: Dictionary = posture_doc["clips"] as Dictionary
		if clips_d.get(current_clip) is Dictionary:
			(clips_d[current_clip] as Dictionary).erase(posture_body_key)
	_push_posture_doc_to_figures()
	_sync_posture_ui()
	_sync_all_figures_to_time(current_time, 0.0)
	_set_status("Cleared per-clip posture override for %s (%s)." % [current_clip, posture_body_key])

func save_posture_to_disk() -> int:
	var err: int = StudioData.save_posture_doc(posture_doc)
	if err == OK:
		posture_disk_backup = posture_doc.duplicate(true)
		_set_status("Saved posture -> data/characters/posture.json.")
	else:
		_set_status("Failed saving posture.json: err %d" % err)
	return err

func reset_posture_from_disk() -> void:
	posture_doc = StudioData.load_posture_doc()
	_push_posture_doc_to_figures()
	_sync_posture_ui()
	_sync_all_figures_to_time(current_time, 0.0)
	_set_status("Reloaded posture.json from disk.")

# ---------------------------------------------------------------------------
# Clip Reviews (`anim_reviews.json`)
# ---------------------------------------------------------------------------

func _active_verdict() -> String:
	for vk: String in _verdict_btns.keys():
		if (_verdict_btns[vk] as Button).button_pressed:
			return vk
	return ""

func _toggle_verdict(vk: String) -> void:
	var was_on: bool = (_verdict_btns[vk] as Button).button_pressed
	for k: String in _verdict_btns.keys():
		(_verdict_btns[k] as Button).set_pressed_no_signal(k == vk and was_on)
	save_current_clip_review(vk if was_on else "", _review_note_edit.text)

func _sync_review_ui() -> void:
	var revs: Dictionary = anim_reviews_doc.get("reviews", {}) as Dictionary if anim_reviews_doc.get("reviews") is Dictionary else {}
	var rv: Dictionary = revs.get(current_clip, {}) as Dictionary if revs.get(current_clip) is Dictionary else {}
	var verd: String = str(rv.get("verdict", "")) if rv.get("verdict") != null else ""
	for k: String in _verdict_btns.keys():
		(_verdict_btns[k] as Button).set_pressed_no_signal(k == verd)
	_review_note_edit.text = str(rv.get("note", ""))
	_review_badge_lbl.text = ("Verdict: " + verd.to_upper()) if verd != "" else ("Note saved" if _review_note_edit.text != "" else "Unreviewed")

func save_current_clip_review(verdict: String, note_txt: String) -> int:
	var err: int = StudioData.save_anim_review(current_clip, verdict, note_txt, current_clip)
	anim_reviews_doc = StudioData.load_anim_reviews_doc()
	_apply_clip_filters()
	_sync_review_ui()
	_set_status("Saved clip review -> anim_reviews.json." if err == OK else ("Review save error %d" % err))
	return err

func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
