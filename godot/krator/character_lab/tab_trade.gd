# Tab 5 — Jobs, Hero Stations & Caravan Trade Studio (`res://krator/character_lab/tab_trade.gd`, replaces `trade-lab.html`).
# Features:
#   - Browse & play citizen job loops from `activities.json` (`KChar.activity`)
#   - Live `Sip_*` / `Bite_*` detachable food/drink hand-prop preview with interactive fraction slider + auto mouth-contact progression
#   - Spawn & step any of the 44 `KratorHeroStationRig` animated stations beside an operator + `[E] Trigger Interaction`
#   - Preview `KratorItemCatalog` pan-cultural trade cargo + bulk containers + `KratorCaravanSpawner` rigs with live
#     `Socket_Emblem_Front` / `Socket_Seal_Top` / `Socket_Flourish_Tie` culture switching across all 12+ cultures!
class_name KratorCharTabTrade
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const KratorCharTabWardrobe := preload("res://krator/character_lab/tab_wardrobe.gd")

const TRADE_PARCEL_IDS := [
	"tea_chest", "spiced_arrack_keg", "kalamkari_cloth_bolt", "crown_flint_lens_case",
	"bronze_ingot_stack", "north_rim_amber_strongbox", "precision_gearbox", "guild_tool_chest",
	"qiviut_fleece_bale", "rice_sack", "flour_sack", "salt_block", "matted_salt_bale", "birch_tar_cask",
	"charcoal_bundle", "palm_paper_ream", "ivanchai_brick_bundle", "goldroot_bundle",
	"snowpotato_basket", "frostoat_sheaf", "placer_gold_pouch", "rupee_purse", "talent_coffer",
	"ancient_salvage_crate", "cotton_bale",
]
const COMMENT_TARGET_MODES := ["parcel", "container", "station", "edible", "caravan"]

var host: Node3D = null
var stage_root: Node3D = null
var ui_root: Control = null

var peoples: Array = []
var peoples_by_id: Dictionary = {}
var props_list: Array = []
var activities_doc: Dictionary = {}
var catalog: KratorItemCatalog = null
var caravan_spawner: KratorCaravanSpawner = null

var operator_fig: KCharFigure = null
var station_rig: KratorHeroStationRig = null
var trade_display_root: Node3D = null
var caravan_rig_root: Node3D = null

var activity_ids: Array[String] = []
var station_ids: Array[String] = []
var edible_prop_ids: Array[String] = []
var packaging_cultures: Array[String] = []
var container_kinds: Array[String] = []
var caravan_preset_ids: Array[String] = []

var current_operator_cult: String = "xanadu"
var current_station_id: String = "theodiga_great_prayer_wheel"
var current_packaging_cult: String = "xanadu"
var current_parcel_id: String = "tea_chest"
var current_container_kind: String = "slatted_crate"
var current_edible_id: String = ""
var current_caravan_id: String = "(None)"
var current_comment_mode: String = "parcel"
var comments_map: Dictionary = {}
var show_station_mode: bool = true
var contents_visible: bool = true

# UI widgets
var _syncing_ui: bool = false
var _act_search: LineEdit
var _act_list: ItemList
var _filtered_acts: Array[String] = []
var _op_cult_opt: OptionButton
var _op_cult_ids: Array[String] = []
var _edible_opt: OptionButton
var _edible_slider: HSlider
var _edible_lbl: Label
var _station_chk: CheckButton
var _station_opt: OptionButton
var _station_lore_lbl: Label

var _pkg_cult_opt: OptionButton
var _parcel_opt: OptionButton
var _container_opt: OptionButton
var _contents_chk: CheckButton
var _caravan_opt: OptionButton
var _socket_info_lbl: Label
var _comment_mode_opt: OptionButton
var _comment_target_lbl: Label
var _comment_badge_lbl: Label
var _comment_edit: TextEdit
var _comment_copy_btn: Button
var _status_lbl: Label


func setup(p_host: Node3D, p_stage_root: Node3D, p_ui_parent: Control, p_peoples: Array, p_props: Array) -> void:
	host = p_host
	stage_root = p_stage_root
	peoples = p_peoples
	peoples_by_id = StudioData.build_peoples_by_id(peoples)
	props_list = p_props
	activities_doc = StudioData.read_json_dict("activities.json")
	comments_map = StudioData.load_comments_map()
	catalog = KratorItemCatalog.shared()
	_index_data()
	_build_ui(p_ui_parent)
	_refresh_trade_dropdown_badges()
	_sync_trade_comment_panel()


func set_active(active: bool) -> void:
	if ui_root != null:
		ui_root.visible = active
	if stage_root != null:
		stage_root.visible = active
	if active:
		if operator_fig == null:
			_rebuild_trade_stage()
		_frame_trade_camera()


func get_active_figures() -> Array:
	if operator_fig != null and is_instance_valid(operator_fig):
		return [operator_fig]
	return []


func step_tab(dt: float) -> void:
	if stage_root == null or not stage_root.visible:
		return
	var sdt: float = clampf(dt, 0.0, 0.05)
	if operator_fig != null and is_instance_valid(operator_fig):
		operator_fig._process(sdt)
	if station_rig != null and is_instance_valid(station_rig):
		station_rig.step_station(sdt)


# ---------------------------------------------------------------------------
# Data Indexing & UI Construction
# ---------------------------------------------------------------------------

func _index_data() -> void:
	activity_ids.clear()
	var acts_map: Dictionary = activities_doc.get("activities", {}) as Dictionary if activities_doc.get("activities") is Dictionary else {}
	for ak_v: Variant in acts_map.keys():
		activity_ids.append(str(ak_v))
	activity_ids.sort()

	station_ids.clear()
	for sk_v: Variant in KratorHeroStationRig.STATION_SPECS.keys():
		station_ids.append(str(sk_v))
	station_ids.sort()

	edible_prop_ids.clear()
	for pv: Variant in props_list:
		var pd: Dictionary = pv as Dictionary
		if pd.get("edible") is Dictionary:
			var pid: String = str(pd.get("id", ""))
			if FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, pid]):
				edible_prop_ids.append(pid)

	packaging_cultures.clear()
	for pc_s: String in KratorItemCatalog.available_packaging_cultures():
		packaging_cultures.append(pc_s)
	if packaging_cultures.is_empty():
		packaging_cultures = ["jimjam", "xanadu", "oidong", "izani", "ardent", "iron_republic", "dasri", "lizardmen", "dalab", "fellgangs", "kimr", "sasquatch"]
	packaging_cultures.sort()

	container_kinds.clear()
	for ck_v: Variant in KratorItemCatalog.BASE_CONTAINER_SPECS.keys():
		container_kinds.append(str(ck_v))
	container_kinds.sort()

	caravan_preset_ids = ["(None)"]
	for cp_v: Variant in KratorCaravanSpawner.CORRIDOR_PRESETS.keys():
		caravan_preset_ids.append(str(cp_v))


func _build_ui(parent: Control) -> void:
	ui_root = Control.new()
	ui_root.name = "TabTradeUI"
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
	_apply_activity_filter()


func _build_left_ui(lv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(lv, "CITIZEN JOBS & DETACHABLE EDIBLES")

	_op_cult_opt = KratorCharTabWardrobe._labeled_opt(lv, "Citizen:")
	_op_cult_ids.clear()
	for pv: Variant in peoples:
		var pd: Dictionary = pv as Dictionary
		_op_cult_ids.append(str(pd.get("id", "")))
		_op_cult_opt.add_item(StudioData.short_culture_name(pd))
	var x_i: int = _op_cult_ids.find("xanadu")
	if x_i >= 0:
		_op_cult_opt.select(x_i)
	_op_cult_opt.item_selected.connect(func(idx: int):
		current_operator_cult = _op_cult_ids[clampi(idx, 0, _op_cult_ids.size() - 1)]
		_dress_operator()
	)

	_act_search = LineEdit.new()
	_act_search.placeholder_text = "Filter %d activities (SMITH, EAT, DRINK, SCRIBE...)" % activity_ids.size()
	_act_search.add_theme_font_size_override("font_size", 11)
	_act_search.text_changed.connect(func(_t: String): _apply_activity_filter())
	lv.add_child(_act_search)

	_act_list = ItemList.new()
	_act_list.custom_minimum_size = Vector2(0, 118)
	_act_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_act_list.add_theme_font_size_override("font_size", 11)
	_act_list.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < _filtered_acts.size():
			play_citizen_activity(_filtered_acts[idx])
	)
	lv.add_child(_act_list)

	# Detachable Sip_* / Bite_* Food & Drink Preview
	KratorCharTabWardrobe._sec_hdr(lv, "SIP_* / BITE_* EDIBLE STAGE TESTER")
	_edible_opt = KratorCharTabWardrobe._labeled_opt(lv, "Edible:")
	_edible_opt.add_item("(Select Food / Drink)")
	for eid: String in edible_prop_ids:
		_edible_opt.add_item(eid)
	_edible_opt.item_selected.connect(func(idx: int):
		if idx > 0 and (idx - 1) < edible_prop_ids.size():
			equip_edible_prop(edible_prop_ids[idx - 1])
	)

	var ed_row := HBoxContainer.new()
	ed_row.add_theme_constant_override("separation", 4)
	lv.add_child(ed_row)
	ed_row.add_child(KratorHostUI._tag_lbl("Portion:"))
	_edible_slider = HSlider.new()
	_edible_slider.min_value = 0.0
	_edible_slider.max_value = 1.0
	_edible_slider.step = 0.05
	_edible_slider.value = 1.0
	_edible_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edible_slider.focus_mode = Control.FOCUS_NONE
	ed_row.add_child(_edible_slider)
	_edible_lbl = KratorHostUI._tag_lbl("100%")
	_edible_lbl.custom_minimum_size = Vector2(40, 0)
	ed_row.add_child(_edible_lbl)
	_edible_slider.value_changed.connect(func(v: float):
		_edible_lbl.text = "%d%%" % int(round(v * 100.0))
		if operator_fig != null:
			operator_fig.auto_edible = false
			operator_fig.set_prop_edible(_edible_side(), v)
	)

	# Animated Hero Station Pairing (`KratorHeroStationRig`)
	KratorCharTabWardrobe._sec_hdr(lv, "HERO STATION RIGS (44 ANIMATED STATIONS)")
	_station_chk = CheckButton.new()
	_station_chk.text = "Show Paired Hero Station Rig"
	_station_chk.button_pressed = true
	_station_chk.focus_mode = Control.FOCUS_NONE
	_station_chk.add_theme_font_size_override("font_size", 11)
	_station_chk.toggled.connect(func(on: bool):
		show_station_mode = on
		_spawn_or_update_station()
	)
	lv.add_child(_station_chk)

	_station_opt = KratorCharTabWardrobe._labeled_opt(lv, "Station:")
	for sid: String in station_ids:
		var sp: Dictionary = KratorHeroStationRig.STATION_SPECS[sid] as Dictionary
		_station_opt.add_item("[%s] %s" % [str(sp.get("culture", "")), str(sp.get("title", sid))])
	var pw_i: int = station_ids.find(current_station_id)
	if pw_i >= 0:
		_station_opt.select(pw_i)
	_station_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < station_ids.size():
			select_hero_station(station_ids[idx])
	)

	var trig_btn := KratorHostUI._make_btn("⚡ Trigger Station Interaction [E]", "Fire KratorHeroStationRig.trigger_interaction() active burst & lights")
	trig_btn.add_theme_color_override("font_color", Color(1.0, 0.86, 0.46))
	trig_btn.pressed.connect(trigger_active_station)
	lv.add_child(trig_btn)

	_station_lore_lbl = KratorHostUI._tag_lbl("")
	_station_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.add_child(_station_lore_lbl)


func _build_right_ui(rv: VBoxContainer) -> void:
	KratorCharTabWardrobe._sec_hdr(rv, "MODULAR TRADE CARGO & SOCKET EMBLEMS")

	_pkg_cult_opt = KratorCharTabWardrobe._labeled_opt(rv, "Brand:")
	for pc: String in packaging_cultures:
		_pkg_cult_opt.add_item("Socket Culture: " + pc.replace("_", " ").capitalize())
	var x_pc: int = packaging_cultures.find("xanadu")
	if x_pc >= 0:
		_pkg_cult_opt.select(x_pc)
	_pkg_cult_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < packaging_cultures.size():
			set_packaging_culture(packaging_cultures[idx])
	)

	# Quick 12-culture stamp buttons grid (3 cols) for instant live emblem switching!
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	rv.add_child(grid)
	for pc_btn_id: String in packaging_cultures:
		var cid_s: String = pc_btn_id
		var b := KratorHostUI._make_btn(cid_s.replace("_", " ").capitalize(), "Stamp Socket_Emblem / Seal / Flourish for " + cid_s)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(func():
			var gi: int = packaging_cultures.find(cid_s)
			if gi >= 0:
				_pkg_cult_opt.select(gi)
			set_packaging_culture(cid_s)
		)
		grid.add_child(b)

	_parcel_opt = KratorCharTabWardrobe._labeled_opt(rv, "Parcel:")
	for tp: String in TRADE_PARCEL_IDS:
		_parcel_opt.add_item(tp.replace("_", " ").capitalize())
	_parcel_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < TRADE_PARCEL_IDS.size():
			current_parcel_id = TRADE_PARCEL_IDS[idx]
			current_comment_mode = "parcel"
			_rebuild_cargo_display()
			_sync_trade_comment_panel()
	)

	_container_opt = KratorCharTabWardrobe._labeled_opt(rv, "Bulk:")
	for ck: String in container_kinds:
		var cspec: Dictionary = KratorItemCatalog.BASE_CONTAINER_SPECS[ck] as Dictionary
		_container_opt.add_item(str(cspec.get("label", ck)))
	var sc_i: int = container_kinds.find(current_container_kind)
	if sc_i >= 0:
		_container_opt.select(sc_i)
	_container_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < container_kinds.size():
			current_container_kind = container_kinds[idx]
			current_comment_mode = "container"
			_rebuild_cargo_display()
			_sync_trade_comment_panel()
	)

	_contents_chk = CheckButton.new()
	_contents_chk.text = "Show Stored Cargo Inside Container"
	_contents_chk.button_pressed = true
	_contents_chk.focus_mode = Control.FOCUS_NONE
	_contents_chk.add_theme_font_size_override("font_size", 11)
	_contents_chk.toggled.connect(func(on: bool):
		contents_visible = on
		_rebuild_cargo_display()
	)
	rv.add_child(_contents_chk)

	KratorCharTabWardrobe._sec_hdr(rv, "CARAVAN DRAFT FAUNA & WAGONS")
	_caravan_opt = KratorCharTabWardrobe._labeled_opt(rv, "Convoy:")
	for cpid: String in caravan_preset_ids:
		_caravan_opt.add_item(cpid)
	_caravan_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < caravan_preset_ids.size():
			current_caravan_id = caravan_preset_ids[idx]
			if current_caravan_id != "(None)":
				current_comment_mode = "caravan"
			_spawn_caravan_preview(current_caravan_id)
			_sync_trade_comment_panel()
	)

	_socket_info_lbl = KratorHostUI._tag_lbl("Sockets attached: —")
	_socket_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_socket_info_lbl)

	# Direct-to-Disk Review Comments for Trade Pieces, Containers, Stations & Convoys
	KratorCharTabWardrobe._sec_hdr(rv, "DIRECT-TO-DISK TRADE PIECE COMMENTS")
	_comment_mode_opt = KratorCharTabWardrobe._labeled_opt(rv, "Piece:")
	var mode_labels := {
		"parcel": "Trade Parcel (Cargo)",
		"container": "Bulk Storage Container",
		"station": "Animated Hero Station",
		"edible": "Edible Food / Drink Prop",
		"caravan": "Caravan Convoy Rig",
	}
	for cm: String in COMMENT_TARGET_MODES:
		_comment_mode_opt.add_item(str(mode_labels.get(cm, cm.capitalize())))
	_comment_mode_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < COMMENT_TARGET_MODES.size():
			current_comment_mode = COMMENT_TARGET_MODES[idx]
			_sync_trade_comment_panel()
	)

	var tch_row := HBoxContainer.new()
	rv.add_child(tch_row)
	_comment_target_lbl = KratorHostUI._tag_lbl("Target: —")
	_comment_target_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_comment_target_lbl.clip_text = true
	tch_row.add_child(_comment_target_lbl)
	_comment_badge_lbl = KratorHostUI._tag_lbl("No comment")
	tch_row.add_child(_comment_badge_lbl)

	_comment_edit = TextEdit.new()
	_comment_edit.placeholder_text = "Write review note on selected trade piece (saves directly to godot/data/characters/comments.json)..."
	_comment_edit.custom_minimum_size = Vector2(0, 56)
	_comment_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_comment_edit.add_theme_font_size_override("font_size", 11)
	rv.add_child(_comment_edit)

	var tcb_row := HBoxContainer.new()
	tcb_row.add_theme_constant_override("separation", 4)
	rv.add_child(tcb_row)
	var save_tc_btn := KratorHostUI._make_btn("Save Comment", "Write trade piece review note to res://data/characters/comments.json + JSONL history")
	save_tc_btn.add_theme_color_override("font_color", Color(0.58, 0.96, 0.68))
	save_tc_btn.pressed.connect(func(): save_current_trade_comment(_comment_edit.text))
	tcb_row.add_child(save_tc_btn)

	var clr_tc_btn := KratorHostUI._make_btn("Clear", "Clear review comment on active trade piece")
	clr_tc_btn.pressed.connect(clear_current_trade_comment)
	tcb_row.add_child(clr_tc_btn)

	_comment_copy_btn = KratorHostUI._make_btn("Copy JSON", "Copy all comments JSON to clipboard")
	_comment_copy_btn.pressed.connect(func():
		comments_map = StudioData.load_comments_map()
		DisplayServer.clipboard_set(JSON.stringify({"comments": comments_map}, "  "))
		_set_status("Copied %d comments JSON to clipboard." % comments_map.size())
	)
	tcb_row.add_child(_comment_copy_btn)

	_status_lbl = KratorHostUI._tag_lbl("Ready · Live Socket_Emblem / Seal / Flourish branding across 12 cultures.")
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_status_lbl)


# ---------------------------------------------------------------------------
# Stage Spawning: Operator + Hero Station + Branded Cargo Display + Caravan
# ---------------------------------------------------------------------------

func _rebuild_trade_stage() -> void:
	for ch: Node in stage_root.get_children():
		stage_root.remove_child(ch)
		ch.queue_free()
	operator_fig = null
	station_rig = null
	trade_display_root = null
	caravan_rig_root = null

	if DirAccess.dir_exists_absolute("%s/pieces/mpfb_male" % StudioData.DATA_DIR):
		operator_fig = KratorSimCrowd.create_cached_figure("mpfb_male")
		operator_fig.name = "StationOperator"
		operator_fig.cloth = true
		stage_root.add_child(operator_fig)
		_dress_operator()

	trade_display_root = Node3D.new()
	trade_display_root.name = "TradeCargoDisplay"
	trade_display_root.position = Vector3(1.25, 0.0, 0.35)
	stage_root.add_child(trade_display_root)

	caravan_spawner = KratorCaravanSpawner.new()
	caravan_spawner.name = "StudioCaravanSpawner"
	caravan_spawner.position = Vector3(0.0, 0.0, -2.4)
	stage_root.add_child(caravan_spawner)

	_spawn_or_update_station()
	_rebuild_cargo_display()


func _dress_operator() -> void:
	if operator_fig == null:
		return
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(314, operator_fig.kit, current_operator_cult, "")
	operator_fig.apply(rec)
	if station_rig != null and show_station_mode:
		_bind_operator_to_station()
	else:
		operator_fig.play("idle")
		operator_fig._process(0.05)
	if host != null and host.has_method("refresh_active_debug_mode"):
		host.call("refresh_active_debug_mode")


func _apply_activity_filter() -> void:
	var q: String = _act_search.text.strip_edges().to_upper() if _act_search != null else ""
	_filtered_acts.clear()
	_act_list.clear()
	for aid: String in activity_ids:
		if q != "" and not aid.contains(q):
			continue
		_filtered_acts.append(aid)
		_act_list.add_item(aid)


func play_citizen_activity(act_id: String) -> void:
	if operator_fig == null:
		return
	var resolved: Dictionary = KChar.activity(activities_doc, act_id, {"seed": 42, "people": current_operator_cult})
	var clip_nm: String = str(resolved.get("clip", "idle"))
	var prop_spec: Variant = resolved.get("prop")
	var hold_d: Dictionary = {"R": null, "L": null, "both": false}
	if prop_spec is Dictionary:
		var pd: Dictionary = prop_spec as Dictionary
		for sd: String in ["R", "L"]:
			if pd.get(sd) != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, str(pd[sd])]):
				hold_d[sd] = str(pd[sd])
		hold_d["both"] = bool(pd.get("both", false))
	elif prop_spec is String and str(prop_spec) != "":
		if FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, str(prop_spec)]):
			hold_d["R"] = str(prop_spec)

	if not operator_fig.player.has_animation(clip_nm):
		clip_nm = "idle"
	operator_fig.auto_edible = true
	operator_fig.hold(operator_fig.hold_for(clip_nm, hold_d))
	operator_fig.play(clip_nm)
	operator_fig._process(0.08)
	_set_status("Activity %s -> clip '%s', prop %s" % [act_id, clip_nm, str(hold_d.get("R", "none"))])


func equip_edible_prop(prop_id: String) -> void:
	current_edible_id = prop_id
	current_comment_mode = "edible"
	_sync_trade_comment_panel()
	if operator_fig == null:
		return
	var p_spec: Dictionary = KratorItemCatalog.get_char_prop_spec(prop_id)
	var ed_d: Dictionary = p_spec.get("edible", {}) as Dictionary if p_spec.get("edible") is Dictionary else {}
	var is_drink: bool = str(ed_d.get("kind", "")) == "drink"
	var want_clip: String = "drink" if is_drink else "eat"
	if not operator_fig.player.has_animation(want_clip):
		want_clip = "idle"
	operator_fig.auto_edible = true
	operator_fig.hold(operator_fig.hold_for(want_clip, {"R": prop_id, "L": null, "both": false}))
	operator_fig.play(want_clip)
	operator_fig.set_prop_edible(_edible_side(), _edible_slider.value)
	operator_fig._process(0.08)
	_set_status("Equipped edible '%s' (%s) with progressive Sip_*/Bite_* stages." % [prop_id, "drink" if is_drink else "food"])


## the hand the previewed food or drink is in (hold_for: the one its clip lifts)
func _edible_side() -> String:
	return "L" if operator_fig.held["L"] == current_edible_id else "R"


func select_hero_station(sid: String) -> void:
	current_station_id = sid
	current_comment_mode = "station"
	show_station_mode = true
	if _station_chk != null:
		_station_chk.set_pressed_no_signal(true)
	var st_idx: int = station_ids.find(sid)
	if st_idx >= 0 and _station_opt != null:
		_station_opt.select(st_idx)
	var sp: Dictionary = KratorHeroStationRig.STATION_SPECS.get(sid, {}) as Dictionary
	var st_cult: String = str(sp.get("culture", ""))
	if peoples_by_id.has(st_cult):
		current_operator_cult = st_cult
		var ci: int = _op_cult_ids.find(st_cult)
		if ci >= 0 and _op_cult_opt != null:
			_op_cult_opt.select(ci)
	_spawn_or_update_station()
	_dress_operator()
	_sync_trade_comment_panel()


func _spawn_or_update_station() -> void:
	if station_rig != null and is_instance_valid(station_rig):
		if station_rig.get_parent() != null:
			station_rig.get_parent().remove_child(station_rig)
		station_rig.queue_free()
		station_rig = null

	if not show_station_mode:
		if operator_fig != null:
			operator_fig.position = Vector3(-0.65, 0.0, 0.25)
			operator_fig.rotation.y = 0.25
		_station_lore_lbl.text = "Station hidden (Citizen solo mode)."
		return

	var xform := Transform3D(Basis.from_euler(Vector3(0.0, 0.72, 0.0)), Vector3(-0.72, 0.0, -0.25))
	station_rig = KratorHeroStationRig.make(current_station_id, xform) as KratorHeroStationRig
	if station_rig != null:
		station_rig.occupied = true
		stage_root.add_child(station_rig)
		_station_lore_lbl.text = "%s — %s" % [station_rig.title, station_rig.lore]
		_bind_operator_to_station()
		_frame_trade_camera()


func _bind_operator_to_station() -> void:
	if operator_fig == null or station_rig == null:
		return
	var op_xf: Transform3D = station_rig.get_operator_world_transform()
	operator_fig.global_transform = op_xf
	var hold_d: Dictionary = {"R": null, "L": null, "both": false}
	if station_rig.npc_prop != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, station_rig.npc_prop]):
		hold_d["R"] = station_rig.npc_prop
	operator_fig.hold(hold_d)
	var c_nm: String = station_rig.npc_clip if operator_fig.player.has_animation(station_rig.npc_clip) else "idle"
	operator_fig.play(KCharFigure.KCharStand.of(c_nm, operator_fig.player))      # (at a wheel or a load he stands, and does not tread on the spot)
	operator_fig._process(0.12)
	station_rig.step_station(0.15)
	# Unused warning guard for op_xf
	if op_xf.origin.y < -9999.0:
		pass


func trigger_active_station() -> Dictionary:
	if station_rig == null or not is_instance_valid(station_rig):
		return {}
	var rep: Dictionary = station_rig.trigger_interaction()
	station_rig.step_station(0.08)
	_set_status("Triggered station: %s" % str(rep.get("title", current_station_id)))
	return rep


func set_packaging_culture(cult_id: String) -> int:
	current_packaging_cult = cult_id
	return _rebuild_cargo_display()


func _rebuild_cargo_display() -> int:
	if trade_display_root == null or catalog == null:
		return 0
	for ch: Node in trade_display_root.get_children():
		trade_display_root.remove_child(ch)
		ch.queue_free()

	var total_sockets_attached: int = 0

	# 1) Bulk Storage Container (`min_y = 0.000 m`) with live cultural emblem + seal + visible cargo contents
	var stored := {current_parcel_id: 3.0, "bronze_ingot_stack": 2.0}
	var cont_node: Node3D = catalog.instantiate_storage_container(current_container_kind, stored, contents_visible, 1, current_packaging_cult)
	cont_node.position = Vector3(0.0, 0.0, -0.32)
	trade_display_root.add_child(cont_node)
	total_sockets_attached += KratorItemCatalog.apply_cultural_packaging(cont_node, current_packaging_cult)

	# 2) Foreground Trio of Pan-Cultural Socketed Trade Parcels (`Socket_Emblem_Front`, `Socket_Seal_Top`, `Socket_Flourish_Tie`)
	var showcase_parcels := [current_parcel_id, "spiced_arrack_keg", "kalamkari_cloth_bolt"]
	if current_parcel_id == "spiced_arrack_keg":
		showcase_parcels[1] = "tea_chest"
	elif current_parcel_id == "kalamkari_cloth_bolt":
		showcase_parcels[2] = "crown_flint_lens_case"

	for i: int in range(showcase_parcels.size()):
		var pid: String = str(showcase_parcels[i])
		var p_node: Node3D = catalog.instantiate_item_prop(pid, 1.0, current_packaging_cult)
		p_node.position = Vector3((float(i) - 1.0) * 0.56, 0.0, 0.44)
		p_node.rotation.y = -0.18 + float(i) * 0.18
		trade_display_root.add_child(p_node)
		total_sockets_attached += KratorItemCatalog.apply_cultural_packaging(p_node, current_packaging_cult)

	if _socket_info_lbl != null:
		_socket_info_lbl.text = "Culture '%s' -> %d Socket_Emblem / Seal / Flourish badges attached across container + 3 parcels." % [
			current_packaging_cult, total_sockets_attached
		]
	return total_sockets_attached


func _spawn_caravan_preview(preset_id: String) -> void:
	if caravan_spawner == null:
		return
	for ch: Node in caravan_spawner.get_children():
		caravan_spawner.remove_child(ch)
		ch.queue_free()
	caravan_spawner.active_rigs.clear()
	if preset_id == "(None)" or preset_id == "":
		return
	var rig: Dictionary = caravan_spawner.spawn_hitched_rig(preset_id)
	if not rig.is_empty() and rig.get("container") is Node3D:
		(rig["container"] as Node3D).rotation.y = PI * 0.35
		_set_status("Spawned caravan rig '%s' behind cargo display." % preset_id)


func _compute_station_height() -> float:
	if station_rig == null or not is_instance_valid(station_rig):
		return 2.0
	var max_y: float = 1.9
	for mn: Node in station_rig.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = mn as MeshInstance3D
		if mi != null and mi.mesh != null:
			var ab: AABB = mi.get_aabb()
			var local_top: Vector3 = mi.position + Vector3(0.0, ab.position.y + ab.size.y, 0.0)
			max_y = maxf(max_y, local_top.y)
	return clampf(max_y, 1.8, 5.2)


func _frame_trade_camera() -> void:
	if host != null and host.has_method("set_studio_camera"):
		var st_h: float = _compute_station_height() if show_station_mode else 2.0
		var dist_use: float = maxf(5.15, st_h * 1.55 + 1.75)
		var y_use: float = clampf(st_h * 0.44, 0.96, 1.80)
		host.call("set_studio_camera", Vector3(0.22, y_use, -0.05), dist_use, 0.20, -0.14)


func active_trade_comment_info() -> Dictionary:
	match current_comment_mode:
		"container":
			var cspec: Dictionary = KratorItemCatalog.BASE_CONTAINER_SPECS.get(current_container_kind, {}) as Dictionary
			return {
				"key": "trade_container:" + current_container_kind,
				"label": "%s (%s) · Bulk Container [%s]" % [str(cspec.get("label", current_container_kind)), current_container_kind, current_packaging_cult],
				"tradeKind": "container",
				"tradeId": current_container_kind,
				"packagingCulture": current_packaging_cult,
			}
		"station":
			var sspec: Dictionary = KratorHeroStationRig.STATION_SPECS.get(current_station_id, {}) as Dictionary
			return {
				"key": "trade_station:" + current_station_id,
				"label": "%s (%s) · Hero Station" % [str(sspec.get("title", current_station_id)), str(sspec.get("culture", ""))],
				"tradeKind": "station",
				"tradeId": current_station_id,
				"packagingCulture": str(sspec.get("culture", current_operator_cult)),
			}
		"edible":
			var eid: String = current_edible_id if current_edible_id != "" else (edible_prop_ids[0] if not edible_prop_ids.is_empty() else "none")
			return {
				"key": "trade_edible:" + eid,
				"label": "%s · Edible Prop" % eid,
				"tradeKind": "edible",
				"tradeId": eid,
				"packagingCulture": current_operator_cult,
			}
		"caravan":
			var cvid: String = current_caravan_id if current_caravan_id != "(None)" and current_caravan_id != "" else "none"
			return {
				"key": "trade_caravan:" + cvid,
				"label": "%s · Caravan Convoy" % cvid,
				"tradeKind": "caravan",
				"tradeId": cvid,
				"packagingCulture": current_packaging_cult,
			}
		_:
			return {
				"key": "trade_parcel:" + current_parcel_id,
				"label": "%s · Trade Parcel [%s]" % [current_parcel_id.replace("_", " ").capitalize(), current_packaging_cult],
				"tradeKind": "parcel",
				"tradeId": current_parcel_id,
				"packagingCulture": current_packaging_cult,
			}


func _has_saved_comment(ckey: String) -> bool:
	if not comments_map.has(ckey) or not (comments_map[ckey] is Dictionary):
		return false
	return str((comments_map[ckey] as Dictionary).get("text", "")).strip_edges() != ""


func _refresh_trade_dropdown_badges() -> void:
	if _parcel_opt != null:
		for i: int in range(mini(_parcel_opt.item_count, TRADE_PARCEL_IDS.size())):
			var pid: String = TRADE_PARCEL_IDS[i]
			var pfx: String = "💬 " if _has_saved_comment("trade_parcel:" + pid) else ""
			_parcel_opt.set_item_text(i, pfx + pid.replace("_", " ").capitalize())
	if _container_opt != null:
		for j: int in range(mini(_container_opt.item_count, container_kinds.size())):
			var ck: String = container_kinds[j]
			var cspec: Dictionary = KratorItemCatalog.BASE_CONTAINER_SPECS[ck] as Dictionary
			var pfx2: String = "💬 " if _has_saved_comment("trade_container:" + ck) else ""
			_container_opt.set_item_text(j, pfx2 + str(cspec.get("label", ck)))
	if _station_opt != null:
		for k: int in range(mini(_station_opt.item_count, station_ids.size())):
			var sid: String = station_ids[k]
			var sp: Dictionary = KratorHeroStationRig.STATION_SPECS[sid] as Dictionary
			var pfx3: String = "💬 " if _has_saved_comment("trade_station:" + sid) else ""
			_station_opt.set_item_text(k, "%s[%s] %s" % [pfx3, str(sp.get("culture", "")), str(sp.get("title", sid))])


func _sync_trade_comment_panel() -> void:
	if _comment_target_lbl == null or _comment_edit == null:
		return
	comments_map = StudioData.load_comments_map()
	var m_idx: int = COMMENT_TARGET_MODES.find(current_comment_mode)
	if m_idx >= 0 and _comment_mode_opt != null and _comment_mode_opt.selected != m_idx:
		_comment_mode_opt.select(m_idx)
	var info: Dictionary = active_trade_comment_info()
	var ckey: String = str(info["key"])
	var entry: Dictionary = comments_map.get(ckey, {}) as Dictionary if comments_map.get(ckey) is Dictionary else {}
	_comment_target_lbl.text = "Target: " + str(info["label"])
	var txt: String = str(entry.get("text", ""))
	_comment_edit.text = txt
	_comment_badge_lbl.text = "💬 Saved" if txt.strip_edges() != "" else "No comment"
	_comment_badge_lbl.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68) if txt.strip_edges() != "" else Color(0.72, 0.68, 0.58))
	if _comment_copy_btn != null:
		_comment_copy_btn.text = "Copy JSON (%d)" % comments_map.size()


func save_current_trade_comment(text_val: String) -> int:
	var info: Dictionary = active_trade_comment_info()
	var ckey: String = str(info["key"])
	var entry: Dictionary = {
		"key": ckey,
		"label": str(info["label"]),
		"text": text_val.strip_edges(),
		"tradeKind": str(info["tradeKind"]),
		"tradeId": str(info["tradeId"]),
		"packagingCulture": str(info["packagingCulture"]),
		"updated": StudioData.iso_now(),
	}
	var err: int = StudioData.save_comment_entry(ckey, entry)
	comments_map = StudioData.load_comments_map()
	_refresh_trade_dropdown_badges()
	_sync_trade_comment_panel()
	_set_status("Saved trade comment [%s] -> data/characters/comments.json (%d total)." % [ckey, comments_map.size()] if err == OK else ("Save error: %d" % err))
	return err


func clear_current_trade_comment() -> int:
	if _comment_edit != null:
		_comment_edit.text = ""
	return save_current_trade_comment("")


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
