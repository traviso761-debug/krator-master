# Tab 3 — Arsenal, Grip & Livery Studio (`res://krator/character_lab/tab_arsenal.gd`, replaces `arms-lab.html`).
# Features:
#   - Filter all `props.json` + `godot_native_props.json` items by Culture, Kind (`sword`, `polearm`, `axe`, `blunt`,
#     `shield`, `bow`, `crossbow`, `rifle`, `pistol`, `sheath`, `tool`, `food`/`drink`), and Search
#   - Equip to `RightHand`, `LeftHand`, Two-Handed (`both`), + paired hip `sheath` (`BoneAttachment3D` on `Hips`)
#   - Combat / aim / eat / drink test clips + live wind/swing toggle testing 3-node Verlet `Tassel_0 -> Tassel_0_tip` physics
#   - Interactive Grip & Offset Tuner (`SpinBox`es for `grip` mode, `low_turn`, `support` XYZ, `stock`, `point` eat/sip XYZ)
#     with live 3D gizmos & `Save to props.json`
#   - Military Outfit Livery Matcher (pair any military tier beside its cultural weapons & shields)
class_name KratorCharTabArsenal
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const StudioHelpers := preload("res://krator/character_lab/studio_helpers.gd")
const KratorCharTabWardrobe := preload("res://krator/character_lab/tab_wardrobe.gd")

const KIND_FILTERS := [
	"all", "sword", "polearm", "axe", "blunt", "shield", "bow",
	"crossbow", "rifle", "pistol", "sheath", "tool", "food", "drink",
]
const GRIP_MODES := ["fist", "trigger", "wide", "flat"]
const TEST_CLIPS := [
	"combat_idle", "ual_sword_combo", "spear_thrust", "slash_right",
	"axe_chop", "blunt_swing", "ual_shield_up", "bow_shot", "gun_shot",
	"ual_pistol_aim", "eat", "drink", "walk",
]

var host: Node3D = null
var stage_root: Node3D = null
var ui_root: Control = null

var peoples: Array = []
var peoples_by_id: Dictionary = {}
var props_list: Array = []
var props_by_id: Dictionary = {}
var filtered_props: Array = []

var fig: KCharFigure = null
var stand_root: Node3D = null
var sheath_attach: BoneAttachment3D = null
var sheath_pivot: Node3D = null
var gizmo_support_mi: MeshInstance3D = null
var gizmo_point_mi: MeshInstance3D = null

var current_body: String = "mpfb_male"
var current_livery_people: String = "xanadu"
var current_livery_tier: String = "guard"
var current_clip: String = "combat_idle"
var held_spec: Dictionary = {
	"R": "msh_xanadu_prism_zulfiqar_glaive",
	"L": "msh_xanadu_round_shield",
	"sheath": "",
	"both": false,
}
var inspected_prop_id: String = "msh_xanadu_prism_zulfiqar_glaive"
var inspected_side: String = "R"
var auto_match_livery: bool = true
var wind_swing_on: bool = true
var wind_clock: float = 0.0

# UI controls
var _syncing_ui: bool = false
var _cult_opt: OptionButton
var _cult_ids: Array[String] = []
var _kind_opt: OptionButton
var _search_edit: LineEdit
var _prop_list: ItemList
var _prop_count_lbl: Label
var _eq_r_lbl: Label
var _eq_l_lbl: Label
var _eq_sheath_lbl: Label
var _both_chk: CheckBox
var _wind_chk: CheckButton
var _clip_opt: OptionButton

var _livery_auto_chk: CheckButton
var _livery_body_opt: OptionButton
var _livery_cult_opt: OptionButton
var _livery_cult_ids: Array[String] = []
var _livery_tier_opt: OptionButton
var _livery_tier_ids: Array[String] = []

var _insp_hdr_lbl: Label
var _grip_opt: OptionButton
var _low_turn_spin: SpinBox
var _sup_spins: Array[SpinBox] = []      # [x0, y0, z0, x1, y1, z1]
var _stock_spins: Array[SpinBox] = []    # [z0, z1, hx, hy, hz] -> compact [z0, z1, half_w]
var _pt_spins: Array[SpinBox] = []       # [px, py, pz]
var _tassel_info_lbl: Label
var _comment_target_lbl: Label
var _comment_badge_lbl: Label
var _comment_edit: TextEdit
var _comment_copy_btn: Button
var comments_map: Dictionary = {}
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
	comments_map = StudioData.load_comments_map()
	_build_ui(p_ui_parent)
	_sync_prop_comment_panel()

func set_active(active: bool) -> void:
	if ui_root != null:
		ui_root.visible = active
	if stage_root != null:
		stage_root.visible = active
	if active:
		if fig == null:
			_spawn_soldier_and_stand()
		_frame_arsenal_camera()

func get_active_figures() -> Array:
	if fig != null and is_instance_valid(fig):
		return [fig]
	return []

func step_tab(dt: float) -> void:
	if fig == null or not is_instance_valid(fig) or stage_root == null or not stage_root.visible:
		return
	var sdt: float = clampf(dt, 0.0, 0.05)
	if wind_swing_on:
		wind_clock += sdt
		fig.rotation.y = sin(wind_clock * 2.4) * 0.24
		# Drive 3-node Verlet `Tassel_0 -> Tassel_0_tip` with crosswind gusts
		var gust := Vector3(sin(wind_clock * 4.2) * 0.0085, 0.0, cos(wind_clock * 3.1) * 0.0055) * sdt * 60.0
		for sd_k: Variant in fig._tassel_map.keys():
			var ts: Dictionary = fig._tassel_map[sd_k] as Dictionary
			if bool(ts.get("init", false)):
				ts["w1"] = (ts["w1"] as Vector3) + gust
				ts["w2"] = (ts["w2"] as Vector3) + gust * 1.45
	else:
		fig.rotation.y = 0.0
	fig._process(sdt)
	_update_grip_gizmos()

# ---------------------------------------------------------------------------
# UI Construction
# ---------------------------------------------------------------------------

func _build_ui(parent: Control) -> void:
	ui_root = Control.new()
	ui_root.name = "TabArsenalUI"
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
	_apply_prop_filters()

func _build_left_ui(lv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(lv, "ARSENAL & PROP CATALOG")
	_cult_opt = KratorCharTabWardrobe._labeled_opt(lv, "Culture:")
	_populate_prop_cultures()
	_cult_opt.item_selected.connect(func(_i: int): _apply_prop_filters())
	_kind_opt = KratorCharTabWardrobe._labeled_opt(lv, "Kind:")
	for kf: String in KIND_FILTERS:
		_kind_opt.add_item("Kind: " + kf.capitalize())
	_kind_opt.item_selected.connect(func(_i: int): _apply_prop_filters())
	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search 540+ arms, shields, bows, food..."
	_search_edit.add_theme_font_size_override("font_size", 11)
	_search_edit.text_changed.connect(func(_t: String): _apply_prop_filters())
	lv.add_child(_search_edit)
	_prop_count_lbl = KratorHostUI._tag_lbl("0 props")
	lv.add_child(_prop_count_lbl)
	_prop_list = ItemList.new()
	_prop_list.custom_minimum_size = Vector2(0, 155)
	_prop_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prop_list.add_theme_font_size_override("font_size", 11)
	_prop_list.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < filtered_props.size():
			equip_prop_auto(str((filtered_props[idx] as Dictionary)["id"]))
	)
	lv.add_child(_prop_list)
	var eq_btns := HBoxContainer.new()
	eq_btns.add_theme_constant_override("separation", 4)
	lv.add_child(eq_btns)
	var b_er := KratorHostUI._make_btn("-> R.Hand", "Equip selected prop in RightHand")
	b_er.pressed.connect(func(): _equip_selected_to("R"))
	eq_btns.add_child(b_er)
	var b_el := KratorHostUI._make_btn("-> L.Hand", "Equip selected prop in LeftHand")
	b_el.pressed.connect(func(): _equip_selected_to("L"))
	eq_btns.add_child(b_el)
	var b_sh := KratorHostUI._make_btn("-> Sheath", "Mount selected scabbard/prop on Hip Sheath")
	b_sh.pressed.connect(func(): _equip_selected_to("sheath"))
	eq_btns.add_child(b_sh)
	var b_clr := KratorHostUI._make_btn("Clear", "Unequip hands & sheath")
	b_clr.pressed.connect(func():
		held_spec = {"R": null, "L": null, "sheath": "", "both": false}
		_refresh_equipped_props()
	)
	eq_btns.add_child(b_clr)
	_eq_r_lbl = KratorHostUI._tag_lbl("R: —")
	_eq_l_lbl = KratorHostUI._tag_lbl("L: —")
	_eq_sheath_lbl = KratorHostUI._tag_lbl("Hip Sheath: —")
	lv.add_child(_eq_r_lbl)
	lv.add_child(_eq_l_lbl)
	lv.add_child(_eq_sheath_lbl)
	var tg_row := HBoxContainer.new()
	tg_row.add_theme_constant_override("separation", 6)
	lv.add_child(tg_row)
	_both_chk = CheckBox.new()
	_both_chk.text = "2-Handed (both)"
	_both_chk.focus_mode = Control.FOCUS_NONE
	_both_chk.add_theme_font_size_override("font_size", 11)
	_both_chk.toggled.connect(func(on: bool):
		if not _syncing_ui:
			held_spec["both"] = on
			_refresh_equipped_props()
	)
	tg_row.add_child(_both_chk)
	_wind_chk = CheckButton.new()
	_wind_chk.text = "Verlet Tassel Wind"
	_wind_chk.tooltip_text = "Live swing & wind gusts to test 3-node Verlet Tassel_0 -> Tassel_0_tip chains"
	_wind_chk.button_pressed = true
	_wind_chk.focus_mode = Control.FOCUS_NONE
	_wind_chk.add_theme_font_size_override("font_size", 11)
	_wind_chk.toggled.connect(func(on: bool): wind_swing_on = on)
	tg_row.add_child(_wind_chk)
	_clip_opt = KratorCharTabWardrobe._labeled_opt(lv, "Clip:")
	for tc: String in TEST_CLIPS:
		_clip_opt.add_item(tc)
	_clip_opt.item_selected.connect(func(idx: int):
		current_clip = _clip_opt.get_item_text(idx)
		if fig != null:
			fig.play(current_clip)
			fig._process(0.05)
	)

func _build_right_ui(rv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(rv, "MILITARY OUTFIT LIVERY MATCHER")
	_livery_auto_chk = CheckButton.new()
	_livery_auto_chk.text = "Auto-Match Soldier Livery to Prop Culture"
	_livery_auto_chk.button_pressed = true
	_livery_auto_chk.focus_mode = Control.FOCUS_NONE
	_livery_auto_chk.add_theme_font_size_override("font_size", 11)
	_livery_auto_chk.toggled.connect(func(on: bool): auto_match_livery = on)
	rv.add_child(_livery_auto_chk)
	_livery_body_opt = KratorCharTabWardrobe._labeled_opt(rv, "Body:")
	for bid: String in ["mpfb_male", "mpfb_female", "mpfb_giant"]:
		_livery_body_opt.add_item(bid)
	_livery_body_opt.item_selected.connect(func(idx: int):
		current_body = _livery_body_opt.get_item_text(idx)
		_spawn_soldier_and_stand()
	)
	_livery_cult_opt = KratorCharTabWardrobe._labeled_opt(rv, "Polity:")
	_livery_cult_ids.clear()
	for pv: Variant in peoples:
		var pd: Dictionary = pv as Dictionary
		var pid: String = str(pd.get("id", ""))
		_livery_cult_ids.append(pid)
		_livery_cult_opt.add_item(StudioData.short_culture_name(pd))
	var x_idx: int = _livery_cult_ids.find("xanadu")
	if x_idx >= 0:
		_livery_cult_opt.select(x_idx)
	_livery_cult_opt.item_selected.connect(func(idx: int):
		current_livery_people = _livery_cult_ids[clampi(idx, 0, _livery_cult_ids.size() - 1)]
		_populate_livery_tiers(current_livery_people)
		_apply_livery_outfit()
	)
	_livery_tier_opt = KratorCharTabWardrobe._labeled_opt(rv, "Tier:")
	_populate_livery_tiers(current_livery_people)
	_livery_tier_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < _livery_tier_ids.size():
			current_livery_tier = _livery_tier_ids[idx]
			_apply_livery_outfit()
	)
	# Interactive Grip & Offset Tuner (`props.json`)
	KratorCharTabWardrobe._sec_hdr(rv, "INTERACTIVE GRIP & OFFSET TUNER")
	_insp_hdr_lbl = KratorHostUI._tag_lbl("Inspecting: —")
	_insp_hdr_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_insp_hdr_lbl)
	_tassel_info_lbl = KratorHostUI._tag_lbl("Tassel_0: —")
	rv.add_child(_tassel_info_lbl)
	_grip_opt = KratorCharTabWardrobe._labeled_opt(rv, "Grip:")
	for gm: String in GRIP_MODES:
		_grip_opt.add_item(gm)
	_grip_opt.item_selected.connect(func(_i: int): _on_tuner_edited())
	_low_turn_spin = _make_single_spin(rv, "low_turn (°):", -180.0, 180.0, 1.0)
	_sup_spins.clear()
	var s0: Array[SpinBox] = _make_vec3_spins(rv, "Support A:", -1.5, 2.0, 0.01)
	var s1: Array[SpinBox] = _make_vec3_spins(rv, "Support B:", -1.5, 2.0, 0.01)
	_sup_spins.append_array(s0)
	_sup_spins.append_array(s1)
	_stock_spins = _make_vec3_spins(rv, "Stock Z/W:", -1.5, 1.5, 0.01)
	_pt_spins = _make_vec3_spins(rv, "Eat/Sip Pt:", -0.8, 0.8, 0.005)
	var sv_row := HBoxContainer.new()
	sv_row.add_theme_constant_override("separation", 4)
	rv.add_child(sv_row)
	var sv_btn := KratorHostUI._make_btn("Save Grip -> props.json", "Write tuned grip, low_turn, support, stock & eat/sip point directly to props.json")
	sv_btn.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68))
	sv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv_btn.pressed.connect(save_inspected_prop_to_disk)
	sv_row.add_child(sv_btn)
	var rst_btn := KratorHostUI._make_btn("Reset", "Reload prop values from disk")
	rst_btn.pressed.connect(func():
		props_list = StudioData.load_merged_props_list()
		for pv: Variant in props_list:
			var pd: Dictionary = pv as Dictionary
			props_by_id[str(pd.get("id", ""))] = pd
		_sync_tuner_from_prop()
		_refresh_equipped_props()
		_set_status("Reloaded prop grip specs from disk.")
	)
	sv_row.add_child(rst_btn)
	KratorCharTabWardrobe._sec_hdr(rv, "DIRECT-TO-DISK PROP COMMENTS")
	var pch_row := HBoxContainer.new()
	rv.add_child(pch_row)
	_comment_target_lbl = KratorHostUI._tag_lbl("Target: —")
	_comment_target_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_comment_target_lbl.clip_text = true
	pch_row.add_child(_comment_target_lbl)
	_comment_badge_lbl = KratorHostUI._tag_lbl("No comment")
	pch_row.add_child(_comment_badge_lbl)
	_comment_edit = TextEdit.new()
	_comment_edit.placeholder_text = "Write review note on inspected prop (saves to godot/data/characters/comments.json)..."
	_comment_edit.custom_minimum_size = Vector2(0, 52)
	_comment_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_comment_edit.add_theme_font_size_override("font_size", 11)
	rv.add_child(_comment_edit)
	var pcb_row := HBoxContainer.new()
	pcb_row.add_theme_constant_override("separation", 4)
	rv.add_child(pcb_row)
	var save_pc_btn := KratorHostUI._make_btn("Save Comment", "Write prop comment directly to comments.json + JSONL history")
	save_pc_btn.add_theme_color_override("font_color", Color(0.58, 0.96, 0.68))
	save_pc_btn.pressed.connect(func(): save_current_prop_comment(_comment_edit.text))
	pcb_row.add_child(save_pc_btn)
	var clr_pc_btn := KratorHostUI._make_btn("Clear", "Clear comment on active prop")
	clr_pc_btn.pressed.connect(clear_current_prop_comment)
	pcb_row.add_child(clr_pc_btn)
	_comment_copy_btn = KratorHostUI._make_btn("Copy JSON", "Copy all comments JSON to clipboard")
	_comment_copy_btn.pressed.connect(func():
		comments_map = StudioData.load_comments_map()
		DisplayServer.clipboard_set(JSON.stringify({"comments": comments_map}, "  "))
		_set_status("Copied %d comments JSON to clipboard." % comments_map.size())
	)
	pcb_row.add_child(_comment_copy_btn)
	_status_lbl = KratorHostUI._tag_lbl("Ready · Cyan sphere = Support · Gold sphere = Eat/Sip point.")
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_status_lbl)

func _make_single_spin(parent: Control, lbl_txt: String, lo: float, hi: float, stp: float) -> SpinBox:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	parent.add_child(hb)
	var l := KratorHostUI._tag_lbl(lbl_txt)
	l.custom_minimum_size = Vector2(82, 0)
	hb.add_child(l)
	var sp := SpinBox.new()
	sp.min_value = lo
	sp.max_value = hi
	sp.step = stp
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.value_changed.connect(func(_v: float): _on_tuner_edited())
	hb.add_child(sp)
	return sp

func _make_vec3_spins(parent: Control, lbl_txt: String, lo: float, hi: float, stp: float) -> Array[SpinBox]:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 3)
	parent.add_child(hb)
	var l := KratorHostUI._tag_lbl(lbl_txt)
	l.custom_minimum_size = Vector2(72, 0)
	hb.add_child(l)
	var arr: Array[SpinBox] = []
	for _i: int in range(3):
		var sp := SpinBox.new()
		sp.min_value = lo
		sp.max_value = hi
		sp.step = stp
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.custom_minimum_size = Vector2(58, 0)
		sp.value_changed.connect(func(_v: float): _on_tuner_edited())
		hb.add_child(sp)
		arr.append(sp)
	return arr

# ---------------------------------------------------------------------------
# Soldier, Hip Sheath, Side-by-Side Livery Stand & Live Gizmos
# ---------------------------------------------------------------------------

func _spawn_soldier_and_stand() -> void:
	for ch: Node in stage_root.get_children():
		stage_root.remove_child(ch)
		ch.queue_free()
	fig = null
	sheath_attach = null
	sheath_pivot = null
	if not DirAccess.dir_exists_absolute("%s/pieces/%s" % [StudioData.DATA_DIR, current_body]):
		return
	fig = KratorSimCrowd.create_cached_figure(current_body)
	fig.name = "ArsenalSoldier"
	fig.cloth = true
	fig.position = Vector3(-0.34, 0.0, 0.0)
	stage_root.add_child(fig)
	# Hip Sheath BoneAttachment3D on `Hips` matching 50-figure.js `hipSheathGroup()`
	var hips_idx: int = fig.skeleton.find_bone("Hips")
	if hips_idx >= 0:
		sheath_attach = BoneAttachment3D.new()
		sheath_attach.name = "HipSheathAttach"
		fig.skeleton.add_child(sheath_attach)
		sheath_attach.bone_idx = hips_idx
		sheath_pivot = Node3D.new()
		sheath_pivot.position = Vector3(0.168, -0.045, 0.035)
		sheath_pivot.rotation = Vector3(0.68, 0.08, -0.16)
		sheath_attach.add_child(sheath_pivot)
	stand_root = Node3D.new()
	stand_root.name = "LiveryWeaponStand"
	stand_root.position = Vector3(0.72, 0.0, -0.10)
	stage_root.add_child(stand_root)
	gizmo_support_mi = _make_gizmo_sphere(Color(0.20, 0.94, 1.0), 0.022)
	gizmo_point_mi = _make_gizmo_sphere(Color(1.0, 0.80, 0.18), 0.020)
	stage_root.add_child(gizmo_support_mi)
	stage_root.add_child(gizmo_point_mi)
	_apply_livery_outfit()
	_refresh_equipped_props()
	_sync_tuner_from_prop()

static func _make_gizmo_sphere(col: Color, rad: float) -> MeshInstance3D:
	return StudioHelpers.make_gizmo_sphere(col, rad)

func _populate_prop_cultures() -> void:
	_cult_opt.clear()
	_cult_ids = ["all"]
	_cult_opt.add_item("All Cultures (%d props)" % props_list.size())
	var counts: Dictionary = {}
	var labels: Dictionary = {}
	for pv: Variant in props_list:
		var pd: Dictionary = pv as Dictionary
		var pk: String = str(pd.get("people", "general"))
		counts[pk] = int(counts.get(pk, 0)) + 1
		if not labels.has(pk):
			labels[pk] = str(pd.get("culture_label", pk.capitalize()))
	var keys: Array = counts.keys()
	keys.sort()
	for k_v: Variant in keys:
		var k: String = str(k_v)
		_cult_ids.append(k)
		_cult_opt.add_item("%s (%d)" % [str(labels[k]), int(counts[k])])

func _populate_livery_tiers(people_id: String) -> void:
	_livery_tier_opt.clear()
	_livery_tier_ids.clear()
	var p: Dictionary = peoples_by_id.get(people_id, {}) as Dictionary
	var sex: String = current_body.trim_prefix("mpfb_")
	var outfits_all: Dictionary = p.get("outfits", {}) as Dictionary if p.get("outfits") is Dictionary else {}
	var omap: Dictionary = outfits_all.get(sex, outfits_all.get("male", {})) as Dictionary if outfits_all.get(sex, outfits_all.get("male", {})) is Dictionary else {}
	var tlabels: Dictionary = p.get("tier_labels", {}) as Dictionary if p.get("tier_labels") is Dictionary else {}
	# Sort military tiers first so Livery Matcher defaults to warriors/guards!
	var mil_first: Array[String] = []
	var rest_t: Array[String] = []
	for tk_v: Variant in omap.keys():
		var tk: String = str(tk_v)
		var od: Dictionary = omap[tk] as Dictionary if omap[tk] is Dictionary else {}
		var meta: Dictionary = StudioData.classify_tier_roles(tk, od, 0.1)
		if (meta["roles"] as Dictionary).has("military"):
			mil_first.append(tk)
		else:
			rest_t.append(tk)
	for tk2: String in (mil_first + rest_t):
		_livery_tier_ids.append(tk2)
		var tag: String = "[MIL] " if mil_first.has(tk2) else ""
		_livery_tier_opt.add_item(tag + str(tlabels.get(tk2, tk2.replace("_", " ").capitalize())))
	if not _livery_tier_ids.is_empty():
		var want_i: int = _livery_tier_ids.find(current_livery_tier)
		if want_i < 0:
			want_i = 0
			current_livery_tier = _livery_tier_ids[0]
		_livery_tier_opt.select(want_i)

func _apply_livery_outfit() -> void:
	if fig == null:
		return
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(208, fig.kit, current_livery_people, current_livery_tier)
	fig.apply(rec)
	fig.play(current_clip)
	fig._process(0.05)
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func _matches_kind_filter(pd: Dictionary, kf: String) -> bool:
	return StudioHelpers.matches_kind_filter(pd, kf)

func _apply_prop_filters() -> void:
	var want_c: String = _cult_ids[clampi(_cult_opt.selected, 0, _cult_ids.size() - 1)] if not _cult_ids.is_empty() else "all"
	var want_k: String = KIND_FILTERS[clampi(_kind_opt.selected, 0, KIND_FILTERS.size() - 1)]
	var q: String = _search_edit.text.strip_edges().to_lower()
	filtered_props.clear()
	_prop_list.clear()
	var sel_idx: int = -1
	for pv: Variant in props_list:
		var pd: Dictionary = pv as Dictionary
		var pid: String = str(pd.get("id", ""))
		if pid == "arrow":
			continue
		if want_c != "all" and str(pd.get("people", "general")) != want_c:
			continue
		if not _matches_kind_filter(pd, want_k):
			continue
		if q != "":
			var hay: String = (pid + " " + str(pd.get("label", "")) + " " + str(pd.get("kind", "")) + " " + str(pd.get("people", ""))).to_lower()
			if not hay.contains(q):
				continue
		if pid == inspected_prop_id:
			sel_idx = filtered_props.size()
		filtered_props.append(pd)
		var sh_tag: String = " [+sheath]" if pd.get("sheath") != null else ""
		_prop_list.add_item("[%s] %s%s" % [str(pd.get("kind", "prop")), str(pd.get("label", pid)), sh_tag])
	if sel_idx >= 0:
		_prop_list.select(sel_idx)
	_prop_count_lbl.text = "%d / %d props" % [filtered_props.size(), props_list.size()]

func _equip_selected_to(slot_target: String) -> void:
	var sel: PackedInt32Array = _prop_list.get_selected_items()
	if sel.is_empty() or sel[0] >= filtered_props.size():
		return
	var pid: String = str((filtered_props[sel[0]] as Dictionary)["id"])
	if slot_target == "sheath":
		held_spec["sheath"] = pid
	else:
		held_spec[slot_target] = pid
		inspected_prop_id = pid
		inspected_side = slot_target
	_refresh_equipped_props()
	_sync_tuner_from_prop()

func equip_prop_auto(pid: String) -> void:
	if not props_by_id.has(pid):
		return
	var pd: Dictionary = props_by_id[pid] as Dictionary
	var pkind: String = str(pd.get("kind", ""))
	if pkind == "sheath":
		held_spec["sheath"] = pid
	elif pkind in ["shield", "bow"] or str(pd.get("hand", "R")) == "L":
		held_spec["L"] = pid
		held_spec["both"] = false
		if pkind == "bow":
			held_spec["R"] = str(pd.get("arrow", "arrow"))
		inspected_side = "L"
	else:
		held_spec["R"] = pid
		if pd.get("sheath") != null:
			held_spec["sheath"] = str(pd["sheath"])
		if pkind in ["rifle", "crossbow"] and held_spec.get("L") == null:
			held_spec["both"] = true
		inspected_side = "R"
	inspected_prop_id = pid
	if auto_match_livery:
		var p_cult: String = str(pd.get("people", ""))
		if peoples_by_id.has(p_cult) and p_cult != current_livery_people:
			current_livery_people = p_cult
			var c_idx: int = _livery_cult_ids.find(p_cult)
			if c_idx >= 0:
				_livery_cult_opt.select(c_idx)
			_populate_livery_tiers(p_cult)
			_apply_livery_outfit()
	_refresh_equipped_props()
	_sync_tuner_from_prop()

func _refresh_equipped_props() -> void:
	if fig == null:
		return
	for k_v: Variant in props_by_id.keys():
		fig.props[str(k_v)] = props_by_id[k_v]
	var clean_h: Dictionary = {"both": bool(held_spec.get("both", false))}
	for sd: String in ["R", "L"]:
		var pid_v: Variant = held_spec.get(sd)
		if pid_v != null and str(pid_v) != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, str(pid_v)]):
			clean_h[sd] = str(pid_v)
	fig.hold(clean_h)
	# Auto-resolve paired hip sheath
	var sh_id: String = str(held_spec.get("sheath", ""))
	if sh_id == "" and clean_h.get("R") != null:
		var rp: Dictionary = props_by_id.get(str(clean_h["R"]), {}) as Dictionary
		if rp.get("sheath") != null:
			sh_id = str(rp["sheath"])
	if sheath_pivot != null:
		for ch: Node in sheath_pivot.get_children():
			sheath_pivot.remove_child(ch)
			ch.queue_free()
		if sh_id != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, sh_id]):
			var sh_node: Node = KCharFigure._scene("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, sh_id])
			if sh_node != null:
				sheath_pivot.add_child(sh_node)
	_rebuild_livery_stand(str(clean_h.get("R", "")), str(clean_h.get("L", "")))
	_eq_r_lbl.text = "R: " + (str(clean_h["R"]) if clean_h.has("R") else "(Empty)")
	_eq_l_lbl.text = "L: " + (str(clean_h["L"]) if clean_h.has("L") else "(Empty)")
	_eq_sheath_lbl.text = "Hip Sheath: " + (sh_id if sh_id != "" else "(None)")
	_syncing_ui = true
	_both_chk.set_pressed_no_signal(bool(clean_h["both"]))
	_syncing_ui = false
	# Report active Verlet tassel chains
	var ts_sides: Array[String] = []
	for sd2: String in ["R", "L"]:
		if fig._tassel_map.has(sd2):
			ts_sides.append(sd2)
	_tassel_info_lbl.text = ("Verlet Tassel_0 -> Tassel_0_tip: ACTIVE on " + ", ".join(ts_sides)) if not ts_sides.is_empty() else "Verlet Tassel_0: none on current prop"
	fig._process(0.04)
	_update_grip_gizmos()
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")

func _rebuild_livery_stand(r_id: String, l_id: String) -> void:
	StudioHelpers.rebuild_livery_stand(stand_root, r_id, l_id)

func _frame_arsenal_camera() -> void:
	if host != null and host.has_method("set_studio_camera"):
		host.call("set_studio_camera", Vector3(0.10, 0.98, 0.0), 3.45, 0.22, -0.10)

func _sync_tuner_from_prop() -> void:
	if not props_by_id.has(inspected_prop_id):
		_insp_hdr_lbl.text = "Inspecting: (None)"
		return
	_syncing_ui = true
	var pd: Dictionary = props_by_id[inspected_prop_id] as Dictionary
	_insp_hdr_lbl.text = "%s (%s · %s)" % [str(pd.get("label", inspected_prop_id)), inspected_prop_id, str(pd.get("kind", "prop"))]
	_grip_opt.select(maxi(0, GRIP_MODES.find(str(pd.get("grip", "fist")))))
	_low_turn_spin.value = float(pd.get("low_turn", 0.0))
	var sup: Array = pd.get("support", []) as Array if pd.get("support") is Array else []
	for i: int in range(6):
		_sup_spins[i].value = float(sup[i]) if i < sup.size() else 0.0
	var stk: Array = pd.get("stock", []) as Array if pd.get("stock") is Array else []
	for j: int in range(3):
		_stock_spins[j].value = float(stk[j]) if j < stk.size() else 0.0
	var pt: Array = pd.get("point", []) as Array if pd.get("point") is Array else []
	for k: int in range(3):
		_pt_spins[k].value = float(pt[k]) if k < pt.size() else 0.0
	_syncing_ui = false
	_update_grip_gizmos()
	_sync_prop_comment_panel()

func _sync_prop_comment_panel() -> void:
	if _comment_target_lbl == null or _comment_edit == null:
		return
	comments_map = StudioData.load_comments_map()
	var ckey: String = "prop:" + inspected_prop_id if inspected_prop_id != "" else "prop:none"
	var pd: Dictionary = props_by_id.get(inspected_prop_id, {}) as Dictionary
	var lbl: String = "%s (%s)" % [str(pd.get("label", inspected_prop_id)), inspected_prop_id] if inspected_prop_id != "" else "(None)"
	var entry: Dictionary = comments_map.get(ckey, {}) as Dictionary if comments_map.get(ckey) is Dictionary else {}
	_comment_target_lbl.text = "Target: " + lbl
	var txt: String = str(entry.get("text", ""))
	_comment_edit.text = txt
	_comment_badge_lbl.text = "💬 Saved" if txt.strip_edges() != "" else "No comment"
	_comment_badge_lbl.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68) if txt.strip_edges() != "" else Color(0.72, 0.68, 0.58))
	if _comment_copy_btn != null:
		_comment_copy_btn.text = "Copy JSON (%d)" % comments_map.size()

func save_current_prop_comment(text_val: String) -> int:
	if inspected_prop_id == "":
		return ERR_INVALID_PARAMETER
	var ckey: String = "prop:" + inspected_prop_id
	var pd: Dictionary = props_by_id.get(inspected_prop_id, {}) as Dictionary
	var entry: Dictionary = {
		"key": ckey,
		"label": "%s (%s · %s)" % [str(pd.get("label", inspected_prop_id)), inspected_prop_id, str(pd.get("people", ""))],
		"text": text_val.strip_edges(),
		"propId": inspected_prop_id,
		"kind": str(pd.get("kind", "")),
		"people": str(pd.get("people", "")),
		"updated": StudioData.iso_now(),
	}
	var err: int = StudioData.save_comment_entry(ckey, entry)
	comments_map = StudioData.load_comments_map()
	_sync_prop_comment_panel()
	_set_status("Saved prop comment [%s] -> data/characters/comments.json (%d total)." % [ckey, comments_map.size()] if err == OK else ("Save error: %d" % err))
	return err

func clear_current_prop_comment() -> int:
	if _comment_edit != null:
		_comment_edit.text = ""
	return save_current_prop_comment("")

func _build_tuner_patch() -> Dictionary:
	return StudioHelpers.build_tuner_patch(GRIP_MODES, _grip_opt.selected, _low_turn_spin.value, _sup_spins, _stock_spins, _pt_spins)

func _on_tuner_edited() -> void:
	if _syncing_ui or not props_by_id.has(inspected_prop_id):
		return
	var pd: Dictionary = (props_by_id[inspected_prop_id] as Dictionary).duplicate(true)
	var patch: Dictionary = _build_tuner_patch()
	for k_v: Variant in patch.keys():
		var k: String = str(k_v)
		if patch[k] == null:
			pd.erase(k)
		else:
			pd[k] = patch[k]
	props_by_id[inspected_prop_id] = pd
	if fig != null:
		fig.props[inspected_prop_id] = pd
		fig._after_clip(0.0)
	_update_grip_gizmos()

func _update_grip_gizmos() -> void:
	if fig == null or gizmo_support_mi == null or gizmo_point_mi == null:
		return
	var holder: Node3D = fig._holders.get(inspected_side) as Node3D
	if holder == null or not is_instance_valid(holder) or not props_by_id.has(inspected_prop_id):
		gizmo_support_mi.visible = false
		gizmo_point_mi.visible = false
		return
	var h_xf: Transform3D = holder.global_transform
	var sup_mid := Vector3(
		(_sup_spins[0].value + _sup_spins[3].value) * 0.5,
		(_sup_spins[1].value + _sup_spins[4].value) * 0.5,
		(_sup_spins[2].value + _sup_spins[5].value) * 0.5
	)
	gizmo_support_mi.visible = sup_mid.length_squared() > 1e-5
	gizmo_support_mi.global_position = h_xf * sup_mid
	var pt_v := Vector3(_pt_spins[0].value, _pt_spins[1].value, _pt_spins[2].value)
	gizmo_point_mi.visible = pt_v.length_squared() > 1e-5
	# where the lips meet it in that hand: a cup or a food is turned over in the left one
	var own: Variant = fig._own_point(inspected_side) if fig.held.get(inspected_side) == inspected_prop_id else null
	gizmo_point_mi.global_position = h_xf * ((own as Vector3) if own != null else pt_v)

func save_inspected_prop_to_disk() -> Dictionary:
	if inspected_prop_id == "":
		return {"ok": false}
	var res: Dictionary = StudioData.save_prop_grip_patch(inspected_prop_id, _build_tuner_patch())
	if bool(res.get("ok", false)):
		props_by_id[inspected_prop_id] = res["prop"]
		_set_status("Saved '%s' grip -> %s." % [inspected_prop_id, str(res["file"])])
	else:
		_set_status("Save failed for '%s'." % inspected_prop_id)
	return res

func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
