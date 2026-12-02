# Tab 1 — Wardrobe & Appearance Studio (`res://krator/character_lab/tab_wardrobe.gd`, replaces `cosmetic-lab.html`).
# Features:
#   - Filter outfits by Culture (merged native + legacy peoples), Class, Role, Search, and `Commented Only` toggle
#   - Role-first compact labels (`Role · Culture`), Body switcher (`mpfb_male`, `mpfb_female`, `mpfb_giant`) + Mods
#   - Macro Morphs (`height`, `weight`, `muscle`, `age`), Ancestry (`african`, `asian`, `caucasian`), & Face targets
#   - Skin / Hair / Eye ColorPickerButtons & Per-Slot Mixer (`head`, `torso`, `legs`, `feet`, `gloves`, `back`, `hair`, `beard`, `implant`) + `R`/`L` props
#   - Direct-to-disk `comments.json` + `comments_history.jsonl` editor & Named NPC/PC Preset Baker (`peoples.json`)
class_name KratorCharTabWardrobe
extends RefCounted
const StudioData := preload("res://krator/character_lab/studio_data.gd")
const DebugViews := preload("res://krator/character_lab/debug_views.gd")
const StudioHelpers := preload("res://krator/character_lab/studio_helpers.gd")
const BODIES := ["mpfb_male", "mpfb_female", "mpfb_giant"]
const MIXER_SLOTS := ["head", "torso", "legs", "feet", "gloves", "back", "hair", "beard", "implant"]
const MACRO_MORPHS := [{"id": "height", "label": "Height"}, {"id": "weight", "label": "Weight"}, {"id": "muscle", "label": "Muscle"}, {"id": "age", "label": "Age"}]
const ANC_KEYS := ["african", "asian", "caucasian"]
const PREVIEW_CLIPS := ["a_pose", "idle", "walk", "run", "combat_idle", "ual_talk", "turn_left"]
var host: Node3D = null
var stage_root: Node3D = null
var ui_root: Control = null
var peoples: Array = []
var peoples_by_id: Dictionary = {}
var props_list: Array = []
var props_by_id: Dictionary = {}
var sliders_doc: Dictionary = {}
var comments_map: Dictionary = {}
var fig: KCharFigure = null
var hero_glb_fig: Node3D = null
var active_hero_glb_path: String = ""
var current_body: String = "mpfb_male"
var current_rec: Dictionary = {}
var current_held: Dictionary = {"R": null, "L": null, "both": false}
var current_outfit_id: String = ""
var current_outfit_label: String = ""
var current_clip: String = "a_pose"
var seed_counter: int = 7
var all_outfits: Array = []
var filtered_outfits: Array = []
var slot_option_ids: Dictionary = {}     # slot -> Array[String] ("" = None)
var hand_option_ids: Dictionary = {"R": [], "L": []}
var face_target_ids: Array[String] = []
var mod_preset_list: Array = [
	{"label": "Human (Standard)", "mods": []},
	{"label": "4-Arm Flesh", "mods": ["mod_arms_flesh"]},
	{"label": "4-Arm Cyber", "mods": ["mod_arms_cyber"]},
	{"label": "Lizardman", "mods": ["mod_tail", "mod_head_lizard", "mod_legs_lizard"]},
	{"label": "Frogman", "mods": ["mod_head_frog", "mod_legs_frog"]},
	{"label": "Coyote Therian", "mods": ["mod_head_coyote"]},
]

# UI Controls
var _syncing_ui: bool = false
var _cult_opt: OptionButton
var _cult_ids: Array[String] = []
var _class_opt: OptionButton
var _role_opt: OptionButton
var _search_edit: LineEdit
var _commented_chk: CheckButton
var _outfit_list: ItemList
var _outfit_count_lbl: Label
var _body_btns: Dictionary = {}
var _mod_opt: OptionButton
var _clip_opt: OptionButton
var _macro_sliders: Dictionary = {}      # id -> {slider, val_lbl}
var _anc_sliders: Dictionary = {}        # key -> {slider, val_lbl}
var _face_opt: OptionButton
var _face_slider: HSlider
var _face_val_lbl: Label
var _skin_picker: ColorPickerButton
var _hair_picker: ColorPickerButton
var _eye_picker: ColorPickerButton
var _mixer_all_chk: CheckButton
var _slot_opts: Dictionary = {}          # slot -> OptionButton
var _hand_opts: Dictionary = {}          # "R"|"L" -> OptionButton
var _both_chk: CheckBox
var _comment_target_lbl: Label
var _comment_badge_lbl: Label
var _comment_edit: TextEdit
var _comment_copy_btn: Button
var _bake_name_edit: LineEdit
var _bake_role_opt: OptionButton
var _status_lbl: Label

func setup(p_host: Node3D, p_stage_root: Node3D, p_ui_parent: Control, p_peoples: Array, p_props: Array) -> void:
	host = p_host
	stage_root = p_stage_root
	peoples = p_peoples
	peoples_by_id = StudioData.build_peoples_by_id(peoples)
	props_list = p_props
	for pv: Variant in props_list:
		if pv is Dictionary:
			var pd: Dictionary = pv as Dictionary
			props_by_id[str(pd.get("id", ""))] = pd
	sliders_doc = StudioData.read_json_dict("sliders.json")
	comments_map = StudioData.load_comments_map()
	_build_ui(p_ui_parent)

func set_active(active: bool) -> void:
	if ui_root != null:
		ui_root.visible = active
	if stage_root != null:
		stage_root.visible = active
	if active and fig == null and _has_body_pieces(current_body):
		_ensure_figure(current_body)
		_rebuild_outfit_catalog()
		if not filtered_outfits.is_empty():
			_select_filtered_outfit(0)
		else:
			roll_stranger()

func get_active_figures() -> Array:
	if hero_glb_fig != null and is_instance_valid(hero_glb_fig) and hero_glb_fig.visible:
		return [hero_glb_fig]
	if fig != null and is_instance_valid(fig):
		return [fig]
	return []

func step_tab(dt: float) -> void:
	if stage_root == null or not stage_root.visible:
		return
	var sdt: float = clampf(dt, 0.0, 0.05)
	if hero_glb_fig != null and is_instance_valid(hero_glb_fig) and hero_glb_fig.visible:
		if current_clip != "a_pose":
			hero_glb_fig._process(sdt)
		return
	if fig != null and is_instance_valid(fig):
		fig._process(sdt)

static func _has_body_pieces(body_id: String) -> bool:
	return DirAccess.dir_exists_absolute("%s/pieces/%s" % [StudioData.DATA_DIR, body_id])

# ---------------------------------------------------------------------------
# UI Layout (Left Filter/Morph Panel + Right Slot Mixer/Comments/Baker Panel)
# ---------------------------------------------------------------------------

func _build_ui(parent: Control) -> void:
	ui_root = Control.new()
	ui_root.name = "TabWardrobeUI"
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(ui_root)
	var left_panel := _make_side_panel(true)
	ui_root.add_child(left_panel)
	var lv := _make_scroll_vbox(left_panel)
	var right_panel := _make_side_panel(false)
	ui_root.add_child(right_panel)
	var rv := _make_scroll_vbox(right_panel)
	_build_left_column(lv)
	_build_right_column(rv)

static func _make_side_panel(is_left: bool) -> PanelContainer:
	return StudioHelpers.make_side_panel(is_left)

static func _make_scroll_vbox(panel: PanelContainer) -> VBoxContainer:
	return StudioHelpers.make_scroll_vbox(panel)

static func _sec_hdr(parent: Control, txt: String) -> Label:
	return StudioHelpers.sec_hdr(parent, txt)

func _build_left_column(lv: VBoxContainer) -> void:
	_sec_hdr(lv, "OUTFIT BROWSER (ROLE · CULTURE)")
	# Culture + Role + Class selectors
	_cult_opt = _labeled_opt(lv, "Culture:")
	_populate_culture_dropdown()
	_cult_opt.item_selected.connect(func(_i: int): _apply_outfit_filters())
	var rc_row := HBoxContainer.new()
	rc_row.add_theme_constant_override("separation", 4)
	lv.add_child(rc_row)
	_role_opt = OptionButton.new()
	_role_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	KratorHostUI._style_btn(_role_opt)
	for rf: String in StudioData.ROLE_FILTERS:
		_role_opt.add_item("Role: " + rf.replace("_", " ").capitalize())
	_role_opt.item_selected.connect(func(_i: int): _apply_outfit_filters())
	rc_row.add_child(_role_opt)
	_class_opt = OptionButton.new()
	_class_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	KratorHostUI._style_btn(_class_opt)
	for cf: String in StudioData.CLASS_FILTERS:
		_class_opt.add_item("Class: " + cf.capitalize())
	_class_opt.item_selected.connect(func(_i: int): _apply_outfit_filters())
	rc_row.add_child(_class_opt)
	var sr_row := HBoxContainer.new()
	sr_row.add_theme_constant_override("separation", 4)
	lv.add_child(sr_row)
	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search role, culture, tier, comment..."
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.add_theme_font_size_override("font_size", 11)
	_search_edit.text_changed.connect(func(_t: String): _apply_outfit_filters())
	sr_row.add_child(_search_edit)
	_commented_chk = CheckButton.new()
	_commented_chk.text = "💬 Only"
	_commented_chk.tooltip_text = "Show only outfits/models with saved review comments"
	_commented_chk.focus_mode = Control.FOCUS_NONE
	_commented_chk.add_theme_font_size_override("font_size", 11)
	_commented_chk.toggled.connect(func(_on: bool): _apply_outfit_filters())
	sr_row.add_child(_commented_chk)
	_outfit_count_lbl = KratorHostUI._tag_lbl("0 outfits")
	lv.add_child(_outfit_count_lbl)
	_outfit_list = ItemList.new()
	_outfit_list.custom_minimum_size = Vector2(0, 128)
	_outfit_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outfit_list.add_theme_font_size_override("font_size", 11)
	_outfit_list.item_selected.connect(_select_filtered_outfit)
	lv.add_child(_outfit_list)
	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 4)
	lv.add_child(nav_row)
	var prev_b := KratorHostUI._make_btn("< Prev", "Previous outfit in filtered list")
	prev_b.pressed.connect(func(): _step_outfit(-1))
	nav_row.add_child(prev_b)
	var next_b := KratorHostUI._make_btn("Next >", "Next outfit in filtered list")
	next_b.pressed.connect(func(): _step_outfit(1))
	nav_row.add_child(next_b)
	var roll_b := KratorHostUI._make_btn("Roll Stranger (R)", "Roll random stranger in selected culture")
	roll_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll_b.pressed.connect(roll_stranger)
	nav_row.add_child(roll_b)
	# Body & Preview Clip
	_sec_hdr(lv, "BODY, MODS & POSE")
	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 4)
	lv.add_child(b_row)
	var b_labels := {"mpfb_male": "Male", "mpfb_female": "Female", "mpfb_giant": "Giant"}
	for bid: String in BODIES:
		var bb := KratorHostUI._make_btn(str(b_labels[bid]), "Switch base body to " + bid, true)
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var target_b: String = bid
		bb.pressed.connect(func(): switch_body(target_b))
		b_row.add_child(bb)
		_body_btns[bid] = bb
	_mod_opt = _labeled_opt(lv, "Mods:")
	for mp_v: Variant in mod_preset_list:
		_mod_opt.add_item(str((mp_v as Dictionary)["label"]))
	_mod_opt.item_selected.connect(_on_mod_preset_selected)
	_clip_opt = _labeled_opt(lv, "Clip:")
	for cp: String in PREVIEW_CLIPS:
		_clip_opt.add_item(cp)
	_clip_opt.item_selected.connect(func(idx: int):
		current_clip = _clip_opt.get_item_text(idx)
		if hero_glb_fig != null and is_instance_valid(hero_glb_fig) and hero_glb_fig.visible:
			_sync_hero_glb_clip()
		elif fig != null:
			fig.play(current_clip)
			fig._process(0.05)
	)
	# Morph & Ancestry Sliders
	_sec_hdr(lv, "MORPHS, ANCESTRY & TINTS")
	for mm_v: Variant in MACRO_MORPHS:
		var mm: Dictionary = mm_v as Dictionary
		var mid: String = str(mm["id"])
		_macro_sliders[mid] = _make_slider_row(lv, str(mm["label"]), -1.0, 1.0, 0.0, func(val: float):
			if _syncing_ui:
				return
			if not (current_rec.get("morph") is Dictionary):
				current_rec["morph"] = {}
			(current_rec["morph"] as Dictionary)[mid] = val
			_apply_current_record()
		)
	for ak: String in ANC_KEYS:
		var anc_id: String = ak
		_anc_sliders[anc_id] = _make_slider_row(lv, anc_id.capitalize(), 0.0, 1.0, 0.33, func(val: float):
			if _syncing_ui:
				return
			if not (current_rec.get("ancestry") is Dictionary):
				current_rec["ancestry"] = {"african": 0.33, "asian": 0.33, "caucasian": 0.34}
			(current_rec["ancestry"] as Dictionary)[anc_id] = val
			_apply_current_record()
		)
	_face_opt = _labeled_opt(lv, "Face:")
	_face_opt.item_selected.connect(func(_i: int): _sync_face_slider_from_rec())
	var f_row: Dictionary = _make_slider_row(lv, "Target", -1.0, 1.0, 0.0, func(val: float):
		if _syncing_ui or face_target_ids.is_empty():
			return
		var f_idx: int = clampi(_face_opt.selected, 0, face_target_ids.size() - 1)
		var fid: String = face_target_ids[f_idx]
		if not (current_rec.get("morph") is Dictionary):
			current_rec["morph"] = {}
		(current_rec["morph"] as Dictionary)[fid] = val
		_apply_current_record()
	)
	_face_slider = f_row["slider"] as HSlider
	_face_val_lbl = f_row["val_lbl"] as Label
	var tint_row := HBoxContainer.new()
	tint_row.add_theme_constant_override("separation", 6)
	lv.add_child(tint_row)
	_skin_picker = _make_color_btn(tint_row, "Skin", Color("#c99a74"), func(c: Color):
		if not _syncing_ui:
			current_rec["skin"] = "#" + c.to_html(false)
			_apply_current_record()
	)
	_hair_picker = _make_color_btn(tint_row, "Hair", Color("#3a2a1e"), func(c: Color):
		if not _syncing_ui:
			current_rec["hair_color"] = "#" + c.to_html(false)
			_apply_current_record()
	)
	_eye_picker = _make_color_btn(tint_row, "Eye", Color("#5a3a22"), func(c: Color):
		if not _syncing_ui:
			current_rec["eye_color"] = "#" + c.to_html(false)
			_apply_current_record()
	)
	var rst_m := KratorHostUI._make_btn("Reset", "Reset morph & ancestry sliders to 0")
	rst_m.pressed.connect(func():
		current_rec["morph"] = {}
		current_rec["ancestry"] = null
		_apply_current_record()
		_sync_ui_from_record()
	)
	tint_row.add_child(rst_m)

func _build_right_column(rv: VBoxContainer) -> void:
	var mix_hdr := HBoxContainer.new()
	rv.add_child(mix_hdr)
	var ml := _sec_hdr(mix_hdr, "PER-SLOT MIXER & HANDS")
	ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mixer_all_chk = CheckButton.new()
	_mixer_all_chk.text = "All Kits"
	_mixer_all_chk.tooltip_text = "Show pieces from all cultures in slot dropdowns"
	_mixer_all_chk.focus_mode = Control.FOCUS_NONE
	_mixer_all_chk.add_theme_font_size_override("font_size", 10)
	_mixer_all_chk.toggled.connect(func(_on: bool): _populate_slot_dropdowns())
	mix_hdr.add_child(_mixer_all_chk)
	for sl: String in MIXER_SLOTS:
		var slot_nm: String = sl
		var opt := _labeled_opt(rv, slot_nm.capitalize() + ":")
		opt.item_selected.connect(func(idx: int): _on_slot_item_picked(slot_nm, idx))
		_slot_opts[slot_nm] = opt
	for side: String in ["R", "L"]:
		var sd: String = side
		var hopt := _labeled_opt(rv, ("R.Hand:" if sd == "R" else "L.Hand:"))
		hopt.item_selected.connect(func(idx: int): _on_hand_prop_picked(sd, idx))
		_hand_opts[sd] = hopt
	_both_chk = CheckBox.new()
	_both_chk.text = "Two-Handed Grip (both)"
	_both_chk.focus_mode = Control.FOCUS_NONE
	_both_chk.add_theme_font_size_override("font_size", 11)
	_both_chk.toggled.connect(func(on: bool):
		if not _syncing_ui:
			current_held["both"] = on
			_apply_current_hold()
	)
	rv.add_child(_both_chk)
	# Direct-to-Disk Review Comments Panel
	_sec_hdr(rv, "DIRECT-TO-DISK REVIEW COMMENTS")
	var ch_row := HBoxContainer.new()
	rv.add_child(ch_row)
	_comment_target_lbl = KratorHostUI._tag_lbl("Target: —")
	_comment_target_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_comment_target_lbl.clip_text = true
	ch_row.add_child(_comment_target_lbl)
	_comment_badge_lbl = KratorHostUI._tag_lbl("No comment")
	ch_row.add_child(_comment_badge_lbl)
	_comment_edit = TextEdit.new()
	_comment_edit.placeholder_text = "Write review note (saves directly to godot/data/characters/comments.json)..."
	_comment_edit.custom_minimum_size = Vector2(0, 58)
	_comment_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_comment_edit.add_theme_font_size_override("font_size", 11)
	rv.add_child(_comment_edit)
	var cb_row := HBoxContainer.new()
	cb_row.add_theme_constant_override("separation", 4)
	rv.add_child(cb_row)
	var save_c_btn := KratorHostUI._make_btn("Save Comment", "Write immediately to res://data/characters/comments.json + JSONL history")
	save_c_btn.add_theme_color_override("font_color", Color(0.58, 0.96, 0.68))
	save_c_btn.pressed.connect(func(): save_current_comment(_comment_edit.text))
	cb_row.add_child(save_c_btn)
	var clr_c_btn := KratorHostUI._make_btn("Clear", "Remove comment for active outfit/model")
	clr_c_btn.pressed.connect(clear_current_comment)
	cb_row.add_child(clr_c_btn)
	_comment_copy_btn = KratorHostUI._make_btn("Copy JSON", "Copy all comments JSON to clipboard")
	_comment_copy_btn.pressed.connect(func():
		DisplayServer.clipboard_set(JSON.stringify({"comments": comments_map}, "  "))
		_set_status("Copied %d comments JSON to clipboard." % comments_map.size())
	)
	cb_row.add_child(_comment_copy_btn)
	# Named NPC / PC Preset Baker
	_sec_hdr(rv, "NAMED NPC / PC PRESET BAKER")
	var bk_row1 := HBoxContainer.new()
	bk_row1.add_theme_constant_override("separation", 4)
	rv.add_child(bk_row1)
	_bake_name_edit = LineEdit.new()
	_bake_name_edit.placeholder_text = "Preset name (e.g. Warden Kelsang)..."
	_bake_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bake_name_edit.add_theme_font_size_override("font_size", 11)
	bk_row1.add_child(_bake_name_edit)
	_bake_role_opt = OptionButton.new()
	KratorHostUI._style_btn(_bake_role_opt)
	_bake_role_opt.add_item("important_npc")
	_bake_role_opt.add_item("pc")
	bk_row1.add_child(_bake_role_opt)
	var bake_btn := KratorHostUI._make_btn("Bake Preset -> peoples.json (0.0 share)", "Append named NPC/PC preset safely at end of culture's tiers in peoples.json")
	bake_btn.add_theme_color_override("font_color", Color(1.0, 0.86, 0.48))
	bake_btn.pressed.connect(func():
		var nm: String = _bake_name_edit.text.strip_edges()
		if nm == "":
			nm = "Custom Hero %d" % seed_counter
		var rl: String = _bake_role_opt.get_item_text(maxi(0, _bake_role_opt.selected))
		bake_current_preset(nm, rl)
	)
	rv.add_child(bake_btn)
	_status_lbl = KratorHostUI._tag_lbl("Ready · Single canonical home: res://data/characters/")
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_status_lbl)

static func _labeled_opt(parent: Control, lbl_txt: String) -> OptionButton:
	return StudioHelpers.labeled_opt(parent, lbl_txt)

static func _make_slider_row(parent: Control, lbl_txt: String, lo: float, hi: float, def_v: float, on_chg: Callable) -> Dictionary:
	return StudioHelpers.make_slider_row(parent, lbl_txt, lo, hi, def_v, on_chg)

static func _make_color_btn(parent: Control, lbl_txt: String, col: Color, on_col: Callable) -> ColorPickerButton:
	return StudioHelpers.make_color_btn(parent, lbl_txt, col, on_col)

func _populate_culture_dropdown() -> void:
	_cult_opt.clear()
	_cult_ids.clear()
	_cult_opt.add_item("All Cultures (%d)" % peoples.size())
	_cult_ids.append("all")
	var sorted_p: Array = peoples.duplicate()
	sorted_p.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return StudioData.short_culture_name(a).naturalnocasecmp_to(StudioData.short_culture_name(b)) < 0
	)
	for pv: Variant in sorted_p:
		var p: Dictionary = pv as Dictionary
		var tag: String = " [Native 1K]" if bool(p.get("godot_native", false)) else ""
		_cult_opt.add_item(StudioData.short_culture_name(p) + tag)
		_cult_ids.append(str(p.get("id", "")))

func _ensure_figure(body_id: String) -> void:
	if fig != null and is_instance_valid(fig) and current_body == body_id:
		return
	if fig != null and is_instance_valid(fig):
		if fig.get_parent() != null:
			fig.get_parent().remove_child(fig)
		fig.queue_free()
		fig = null
	current_body = body_id
	for bid: String in _body_btns.keys():
		(_body_btns[bid] as Button).set_pressed_no_signal(bid == current_body)
	if not _has_body_pieces(body_id):
		return
	fig = KratorSimCrowd.create_cached_figure(body_id)
	fig.name = "WardrobeFigure"
	fig.cloth = true
	stage_root.add_child(fig)
	face_target_ids = StudioHelpers.populate_face_targets(fig, sliders_doc, _face_opt)
	hand_option_ids = StudioHelpers.populate_hand_dropdowns(props_list, _hand_opts)

func _populate_slot_dropdowns() -> void:
	slot_option_ids = StudioHelpers.populate_slot_dropdowns(
		fig, current_rec, MIXER_SLOTS, _slot_opts, _mixer_all_chk != null and _mixer_all_chk.button_pressed
	)

func _worn_slot_id(sl: String) -> String:
	return StudioHelpers.worn_slot_id(current_rec, sl)

func _rebuild_outfit_catalog() -> void:
	all_outfits = StudioData.build_outfit_entries(peoples, current_body)
	_apply_outfit_filters()

func _apply_outfit_filters() -> void:
	var want_cult: String = _cult_ids[clampi(_cult_opt.selected, 0, _cult_ids.size() - 1)] if not _cult_ids.is_empty() else "all"
	var want_role: String = StudioData.ROLE_FILTERS[clampi(_role_opt.selected, 0, StudioData.ROLE_FILTERS.size() - 1)]
	var want_cls: String = StudioData.CLASS_FILTERS[clampi(_class_opt.selected, 0, StudioData.CLASS_FILTERS.size() - 1)]
	filtered_outfits = StudioHelpers.filter_wardrobe_outfits(
		all_outfits, want_cult, want_role, want_cls, _search_edit.text, _commented_chk.button_pressed, comments_map, _outfit_list
	)
	_outfit_count_lbl.text = "%d / %d outfits (%d commented)" % [filtered_outfits.size(), all_outfits.size(), comments_map.size()]

func _step_outfit(delta: int) -> void:
	if filtered_outfits.is_empty():
		return
	var cur: int = _outfit_list.get_selected_items()[0] if not _outfit_list.get_selected_items().is_empty() else 0
	var nxt: int = posmod(cur + delta, filtered_outfits.size())
	_outfit_list.select(nxt)
	_outfit_list.ensure_current_is_visible()
	_select_filtered_outfit(nxt)

func _select_filtered_outfit(idx: int) -> void:
	if idx < 0 or idx >= filtered_outfits.size():
		return
	var oe: Dictionary = filtered_outfits[idx] as Dictionary
	select_culture_and_tier(str(oe["people_id"]), str(oe["tier"]), current_body)

func select_culture_and_tier(people_id: String, tier_id: String, body_id: String = "") -> void:
	var b_use: String = body_id if body_id != "" else current_body
	if b_use != current_body or fig == null:
		_ensure_figure(b_use)
		_rebuild_outfit_catalog()
	if fig == null:
		return
	var p: Dictionary = peoples_by_id.get(people_id, {}) as Dictionary
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(seed_counter * 37 + 11, fig.kit, people_id, tier_id)
	StudioData.apply_outfit_set_overrides(rec, p, current_body, tier_id)
	var sex: String = current_body.trim_prefix("mpfb_")
	var oset: Dictionary = {}
	if p.get("outfits") is Dictionary and (p["outfits"] as Dictionary).get(sex) is Dictionary:
		var smap: Dictionary = (p["outfits"] as Dictionary)[sex] as Dictionary
		if smap.get(tier_id) is Dictionary:
			oset = smap[tier_id] as Dictionary
	current_rec = rec
	current_outfit_id = "%s.%s" % [people_id, tier_id] if tier_id != "" else people_id
	current_outfit_label = StudioData.format_role_first(tier_id, oset, p) if not p.is_empty() else current_outfit_id
	var want_hero_glb: String = str(oset.get("hero_glb", ""))
	if want_hero_glb == "" and current_outfit_id == "izani.phil":
		want_hero_glb = "heroes/phil.glb"
	_set_hero_glb_override(want_hero_glb, float(oset.get("hero_scale", 1.045)))
	var h_spec: Dictionary = rec.get("hold", {}) as Dictionary if rec.get("hold") is Dictionary else {}
	current_held = {
		"R": h_spec.get("R", null),
		"L": h_spec.get("L", null),
		"both": bool(h_spec.get("both", false)),
	}
	_apply_current_record()
	_apply_current_hold()
	_sync_ui_from_record()
	_frame_figure_camera()

func switch_body(body_id: String) -> void:
	if not _has_body_pieces(body_id):
		_set_status("Body pieces missing for " + body_id)
		return
	var prev_people: String = str(current_rec.get("people", "historians"))
	var prev_tier: String = str(current_rec.get("tier", ""))
	_ensure_figure(body_id)
	_rebuild_outfit_catalog()
	select_culture_and_tier(prev_people, prev_tier, body_id)

func roll_stranger() -> void:
	seed_counter += 1
	if fig == null:
		_ensure_figure(current_body)
	if fig == null:
		return
	var want_cult: String = _cult_ids[clampi(_cult_opt.selected, 0, _cult_ids.size() - 1)] if not _cult_ids.is_empty() else "all"
	var p: Dictionary = peoples_by_id.get(want_cult, peoples[seed_counter % peoples.size()] if not peoples.is_empty() else {}) as Dictionary
	var pid: String = str(p.get("id", "historians"))
	_set_hero_glb_override("", 1.0)
	current_rec = KChar.stranger(seed_counter * 101 + 7, fig.kit, p)
	var tid: String = str(current_rec.get("tier", ""))
	current_outfit_id = "%s.%s" % [pid, tid] if tid != "" else pid
	current_outfit_label = "%s · %s" % [tid.replace("_", " ").capitalize() if tid != "" else "Stranger", StudioData.short_culture_name(p)]
	var h_spec: Dictionary = current_rec.get("hold", {}) as Dictionary if current_rec.get("hold") is Dictionary else {}
	current_held = {"R": h_spec.get("R", null), "L": h_spec.get("L", null), "both": bool(h_spec.get("both", false))}
	_apply_current_record()
	_apply_current_hold()
	_sync_ui_from_record()
	_frame_figure_camera()

func _on_mod_preset_selected(idx: int) -> void:
	if _syncing_ui or idx < 0 or idx >= mod_preset_list.size() or fig == null:
		return
	var mp: Dictionary = mod_preset_list[idx] as Dictionary
	current_rec["mods"] = (mp["mods"] as Array).duplicate(true)
	_apply_current_record()
	_populate_slot_dropdowns()

func _on_slot_item_picked(slot_nm: String, idx: int) -> void:
	if _syncing_ui or not slot_option_ids.has(slot_nm):
		return
	var ids: Array = slot_option_ids[slot_nm] as Array
	if idx < 0 or idx >= ids.size():
		return
	var chosen: String = str(ids[idx])
	var val: Variant = chosen if chosen != "" else null
	if slot_nm == "hair" or slot_nm == "beard":
		current_rec[slot_nm] = val
	else:
		if not (current_rec.get("armour") is Dictionary):
			current_rec["armour"] = {}
		(current_rec["armour"] as Dictionary)[slot_nm] = val
	_apply_current_record()

func _on_hand_prop_picked(side: String, idx: int) -> void:
	if _syncing_ui or not hand_option_ids.has(side):
		return
	var ids: Array = hand_option_ids[side] as Array
	if idx < 0 or idx >= ids.size():
		return
	var pid: String = str(ids[idx])
	current_held[side] = pid if pid != "" else null
	_apply_current_hold()

func _set_hero_glb_override(rel_glb: String, body_scale: float = 1.045) -> void:
	var full_p: String = "%s/%s" % [StudioData.DATA_DIR, rel_glb.trim_prefix("/")] if rel_glb != "" else ""
	if full_p == "" or not FileAccess.file_exists(full_p):
		if hero_glb_fig != null and is_instance_valid(hero_glb_fig):
			if hero_glb_fig.get_parent() != null:
				hero_glb_fig.get_parent().remove_child(hero_glb_fig)
			hero_glb_fig.queue_free()
		hero_glb_fig = null
		active_hero_glb_path = ""
		if fig != null and is_instance_valid(fig):
			fig.visible = true
		return
	if hero_glb_fig == null or not is_instance_valid(hero_glb_fig) or active_hero_glb_path != full_p:
		if hero_glb_fig != null and is_instance_valid(hero_glb_fig):
			if hero_glb_fig.get_parent() != null:
				hero_glb_fig.get_parent().remove_child(hero_glb_fig)
			hero_glb_fig.queue_free()
		hero_glb_fig = KratorSimCrowd.HeroGlbFigure.make_from_glb(full_p, body_scale)
		active_hero_glb_path = full_p
		stage_root.add_child(hero_glb_fig)
	hero_glb_fig.visible = true
	if fig != null and is_instance_valid(fig):
		fig.visible = false
	_sync_hero_glb_clip()

func _sync_hero_glb_clip() -> void:
	if hero_glb_fig == null or not is_instance_valid(hero_glb_fig):
		return
	var p_anim: AnimationPlayer = hero_glb_fig.get("player") as AnimationPlayer
	if p_anim == null:
		return
	if current_clip == "a_pose":
		p_anim.stop()
		if hero_glb_fig.get("skeleton") is Skeleton3D:
			(hero_glb_fig.get("skeleton") as Skeleton3D).reset_bone_poses()
	else:
		var resolved_c: String = KratorSimCrowd._resolve_anim(hero_glb_fig, current_clip)
		hero_glb_fig.call("play", resolved_c)
		hero_glb_fig._process(0.05)

func _apply_current_record() -> void:
	if fig == null:
		return
	fig.apply(current_rec)
	fig.play(current_clip)
	fig._process(0.05)
	if hero_glb_fig != null and is_instance_valid(hero_glb_fig) and hero_glb_fig.visible:
		fig.visible = false
		_sync_hero_glb_clip()
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func _apply_current_hold() -> void:
	if fig == null:
		return
	var clean: Dictionary = {"both": bool(current_held.get("both", false))}
	for sd: String in ["R", "L"]:
		var pid: Variant = current_held.get(sd)
		if pid != null and str(pid) != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, str(pid)]):
			clean[sd] = str(pid)
	fig.hold(clean)
	fig._process(0.02)
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func _frame_figure_camera() -> void:
	if host != null and host.has_method("set_studio_camera") and fig != null:
		host.call("set_studio_camera", Vector3(0.0, 0.94 * fig.size, 0.0), 3.65 * fig.size, 0.42, -0.10)

func _sync_ui_from_record() -> void:
	_syncing_ui = true
	var mv: Dictionary = current_rec.get("morph", {}) as Dictionary if current_rec.get("morph") is Dictionary else {}
	for mid: String in _macro_sliders.keys():
		var w: Dictionary = _macro_sliders[mid] as Dictionary
		var v: float = float(mv.get(mid, 0.0))
		(w["slider"] as HSlider).value = v
		(w["val_lbl"] as Label).text = "%.2f" % v
	var av: Dictionary = current_rec.get("ancestry", {}) as Dictionary if current_rec.get("ancestry") is Dictionary else {}
	for ak: String in _anc_sliders.keys():
		var aw: Dictionary = _anc_sliders[ak] as Dictionary
		var val_a: float = float(av.get(ak, 0.33))
		(aw["slider"] as HSlider).value = val_a
		(aw["val_lbl"] as Label).text = "%.2f" % val_a
	_sync_face_slider_from_rec()
	if current_rec.get("skin") != null:
		_skin_picker.color = Color(str(current_rec["skin"]))
	if current_rec.get("hair_color") != null:
		_hair_picker.color = Color(str(current_rec["hair_color"]))
	if current_rec.get("eye_color") != null:
		_eye_picker.color = Color(str(current_rec["eye_color"]))
	_populate_slot_dropdowns()
	for sd: String in ["R", "L"]:
		var ids_h: Array = hand_option_ids[sd] as Array
		var cur_p: String = str(current_held.get(sd, "")) if current_held.get(sd) != null else ""
		(_hand_opts[sd] as OptionButton).select(maxi(0, ids_h.find(cur_p)))
	_both_chk.set_pressed_no_signal(bool(current_held.get("both", false)))
	_sync_comment_panel()
	_syncing_ui = false

func _sync_face_slider_from_rec() -> void:
	if face_target_ids.is_empty() or _face_slider == null:
		return
	var prev: bool = _syncing_ui
	_syncing_ui = true
	var f_idx: int = clampi(_face_opt.selected, 0, face_target_ids.size() - 1)
	var fid: String = face_target_ids[f_idx]
	var mv: Dictionary = current_rec.get("morph", {}) as Dictionary if current_rec.get("morph") is Dictionary else {}
	var fv: float = float(mv.get(fid, 0.0))
	_face_slider.value = fv
	_face_val_lbl.text = "%.2f" % fv
	_syncing_ui = prev

func active_comment_key() -> String:
	if current_outfit_id != "":
		return "outfit:" + current_outfit_id
	var t_id: String = _worn_slot_id("torso")
	if t_id != "":
		return "torso:" + t_id
	return "custom:" + current_body

func _sync_comment_panel() -> void:
	var ckey: String = active_comment_key()
	var torso_s: String = _worn_slot_id("torso")
	var entry: Dictionary = StudioData.find_comment_for_outfit(comments_map, current_outfit_id, torso_s)
	if entry.is_empty() and comments_map.has(ckey) and comments_map[ckey] is Dictionary:
		entry = comments_map[ckey] as Dictionary
	_comment_target_lbl.text = "Target: " + (current_outfit_label if current_outfit_label != "" else ckey)
	var txt: String = str(entry.get("text", ""))
	_comment_edit.text = txt
	_comment_badge_lbl.text = "💬 Saved" if txt.strip_edges() != "" else "No comment"
	_comment_badge_lbl.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68) if txt.strip_edges() != "" else Color(0.72, 0.68, 0.58))
	if _comment_copy_btn != null:
		_comment_copy_btn.text = "Copy JSON (%d)" % comments_map.size()

func save_current_comment(text_val: String) -> int:
	var ckey: String = active_comment_key()
	var entry: Dictionary = {
		"key": ckey,
		"label": current_outfit_label if current_outfit_label != "" else ckey,
		"text": text_val.strip_edges(),
		"namedId": null,
		"outfitId": current_outfit_id if current_outfit_id != "" else null,
		"torso": _worn_slot_id("torso") if _worn_slot_id("torso") != "" else null,
		"body": current_body,
		"updated": StudioData.iso_now(),
		"record": current_rec.duplicate(true),
	}
	var err: int = StudioData.save_comment_entry(ckey, entry)
	comments_map = StudioData.load_comments_map()
	_apply_outfit_filters()
	_sync_comment_panel()
	_set_status("Saved comment -> data/characters/comments.json (%d total)." % comments_map.size() if err == OK else ("Save error: %d" % err))
	return err

func clear_current_comment() -> int:
	_comment_edit.text = ""
	return save_current_comment("")

func bake_current_preset(preset_name: String, role_type: String) -> Dictionary:
	var pid: String = str(current_rec.get("people", "historians"))
	if pid == "" or not peoples_by_id.has(pid):
		pid = "historians"
	var res: Dictionary = StudioData.bake_named_preset_to_peoples(pid, preset_name, role_type, current_body, current_rec, current_held)
	if bool(res.get("ok", false)):
		peoples = StudioData.load_merged_peoples()
		peoples_by_id = StudioData.build_peoples_by_id(peoples)
		_rebuild_outfit_catalog()
		_set_status("Baked '%s' (%s, 0.0 share) -> %s [%s]" % [preset_name, role_type, str(res["file"]), str(res["tier_id"])])
	else:
		_set_status("Bake failed: " + str(res.get("error", res.get("err", "unknown"))))
	return res

func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
