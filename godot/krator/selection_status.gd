# KratorSelectionStatus: Lower-left Status Window for selected 3D objects & NPCs.
# - Anchored in the lower-left corner of KratorHostUI (`PRESET_BOTTOM_LEFT`, `12 px` margin).
# - For NPCs: displays Current Activity, Disposition toward player (attitude label + bipolar/fill bar),
#   Combat Health & Bars (`Health`, `Blood`, `Poise`, `Focus` + 7-limb Kenshi-style health grid), and live Need Bars.
# - For Objects (Buildings, Hauling Carts, Trade Caravans, Telescopes, Minarets, Props, Flora):
#   displays structured object properties and live cargo/stock bars.
class_name KratorSelectionStatus
extends PanelContainer

signal closed()
signal citizen_selected(cit_idx: int)
signal equipment_requested()
signal inventory_requested()


class BarMeter extends Control:
	var ratio: float = 1.0
	var fill_color: Color = Color(0.28, 0.78, 0.44)
	var bg_color: Color = Color(0.05, 0.045, 0.04, 0.92)
	var border_color: Color = Color(0.36, 0.28, 0.18, 0.85)
	var value_text: String = ""
	var center_tick: bool = false

	func _init(min_h: float = 13.0) -> void:
		custom_minimum_size = Vector2(72.0, min_h)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_bar(p_ratio: float, p_col: Color, p_txt: String = "", p_center_tick: bool = false) -> void:
		ratio = clampf(p_ratio, 0.0, 1.0)
		fill_color = p_col
		value_text = p_txt
		center_tick = p_center_tick
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, bg_color, true)
		var inner_w: float = maxf(0.0, (size.x - 2.0) * ratio)
		if inner_w > 0.5:
			draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(inner_w, maxf(1.0, size.y - 2.0))), fill_color, true)
			# Subtle top highlight for crisp game-HUD readability
			draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(inner_w, maxf(1.0, (size.y - 2.0) * 0.32))), Color(1.0, 1.0, 1.0, 0.14), true)
		if center_tick:
			var cx: float = floorf(size.x * 0.5) + 0.5
			draw_line(Vector2(cx, 1.0), Vector2(cx, size.y - 1.0), Color(0.95, 0.88, 0.68, 0.55), 1.0)
		draw_rect(r, border_color, false, 1.0)
		if value_text != "":
			var fnt: Font = ThemeDB.fallback_font
			if fnt != null:
				var fsz: int = 9 if size.y < 13.5 else 10
				var tsz: Vector2 = fnt.get_string_size(value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
				var tx: float = maxf(4.0, size.x - tsz.x - 4.0)
				var ty: float = floorf((size.y + tsz.y * 0.68) * 0.5)
				draw_string_outline(fnt, Vector2(tx, ty), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 2, Color(0.04, 0.03, 0.02, 0.92))
				draw_string(fnt, Vector2(tx, ty), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(0.97, 0.94, 0.86))


var has_selection: bool = false
var current_data: Dictionary = {}
var bottom_margin: float = 12.0

var _badge_lbl: Label
var _title_lbl: Label
var _close_btn: Button
var _subtitle_lbl: Label

var _npc_box: VBoxContainer
var _act_panel: PanelContainer
var _act_lbl: Label
var _disp_val_lbl: Label
var _disp_bar: BarMeter
var _combat_hdr_lbl: Label
var _combat_bar_rows: Array = []   # [{lbl, bar}]
var _limb_cells: Array = []        # [{lbl, bar}]
var _need_hdr_lbl: Label
var _need_cells: Array = []        # [{lbl, bar}]
var _ties_box: VBoxContainer
var _household_lbl: Label
var _ties_flow: HFlowContainer
var _cond_box: VBoxContainer         # CONDITION: what is on it now (burning, frozen, poisoned...), as pills ("effects")
var _cond_flow: HFlowContainer
var _det_box: VBoxContainer          # KIT & SKILLS: [label, value] rows ("details": its style, weapon, armour, arms, skills)
var _det_grid: GridContainer
var _det_head: Button
var det_open := false                 # KIT & SKILLS shown (its header toggles it; collapsed to start)

var _obj_box: VBoxContainer
var _prop_grid: GridContainer
var _obj_bars_box: VBoxContainer

var _disp_box: VBoxContainer
var _heat_box: VBoxContainer
var _heat_val_lbl: Label
var _heat_bar: BarMeter
var _heat_air_lbl: Label
var _who_box: HBoxContainer
var _who_portrait: TextureRect
var _who_load_lbl: Label
var _who_load_bar: BarMeter
var _who_equip_btn: Button
var _who_inv_btn: Button


func _init() -> void:
	name = "SelectionStatusWindow"
	custom_minimum_size = Vector2(352.0, 0.0)
	visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.082, 0.071, 0.054, 0.94)
	sb.border_color = Color(0.76, 0.58, 0.26, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 9.0
	add_theme_stylebox_override("panel", sb)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 5)
	add_child(root_vb)

	# 1. Header Row: Badge + Name + Close [x]
	var hdr_hb := HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 6)
	root_vb.add_child(hdr_hb)

	var badge_pc := PanelContainer.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.24, 0.17, 0.08, 0.95)
	bsb.border_color = Color(0.84, 0.66, 0.30, 0.85)
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(3)
	bsb.content_margin_left = 5.0
	bsb.content_margin_right = 5.0
	bsb.content_margin_top = 1.0
	bsb.content_margin_bottom = 1.0
	badge_pc.add_theme_stylebox_override("panel", bsb)
	hdr_hb.add_child(badge_pc)

	_badge_lbl = Label.new()
	_badge_lbl.text = "SELECTED"
	_badge_lbl.add_theme_font_size_override("font_size", 9)
	_badge_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.52))
	badge_pc.add_child(_badge_lbl)

	_title_lbl = Label.new()
	_title_lbl.text = "Object"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.clip_text = true
	_title_lbl.add_theme_font_size_override("font_size", 13)
	_title_lbl.add_theme_color_override("font_color", Color(0.98, 0.93, 0.80))
	hdr_hb.add_child(_title_lbl)

	_close_btn = Button.new()
	_close_btn.text = "×"
	_close_btn.tooltip_text = "Clear selection"
	_close_btn.focus_mode = Control.FOCUS_NONE
	_close_btn.custom_minimum_size = Vector2(20.0, 18.0)
	_close_btn.add_theme_font_size_override("font_size", 11)
	_close_btn.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62))
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.16, 0.13, 0.09, 0.92)
	csb.border_color = Color(0.42, 0.32, 0.20, 0.85)
	csb.set_border_width_all(1)
	csb.set_corner_radius_all(3)
	_close_btn.add_theme_stylebox_override("normal", csb)
	_close_btn.pressed.connect(func() -> void:
		clear_selection()
		closed.emit()
	)
	hdr_hb.add_child(_close_btn)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.add_theme_font_size_override("font_size", 10)
	_subtitle_lbl.add_theme_color_override("font_color", Color(0.76, 0.70, 0.56))
	_subtitle_lbl.clip_text = true
	root_vb.add_child(_subtitle_lbl)

	# 1b. Body Heat (Esper's climate, settlements/esper/PLAN.md section 6): a bipolar bar, cold left, comfortable at the tick,
	# hot right, with the air and the felt temperature. Shown only when the data carries `heat` (Skywatch's never does).
	_heat_box = VBoxContainer.new()
	_heat_box.name = "BodyHeatBox"
	_heat_box.visible = false
	_heat_box.add_theme_constant_override("separation", 2)
	root_vb.add_child(_heat_box)
	var heat_hdr := HBoxContainer.new()
	_heat_box.add_child(heat_hdr)
	var heat_tag := _sec_lbl("BODY HEAT")
	heat_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heat_hdr.add_child(heat_tag)
	_heat_val_lbl = Label.new()
	_heat_val_lbl.name = "BodyHeatLabel"
	_heat_val_lbl.add_theme_font_size_override("font_size", 10)
	heat_hdr.add_child(_heat_val_lbl)
	_heat_bar = BarMeter.new(12.0)
	_heat_box.add_child(_heat_bar)
	_heat_air_lbl = Label.new()
	_heat_air_lbl.add_theme_font_size_override("font_size", 9)
	_heat_air_lbl.add_theme_color_override("font_color", Color(0.78, 0.74, 0.62))
	_heat_box.add_child(_heat_air_lbl)

	# 2. NPC Status Body (`Activity`, `Disposition`, `Combat Health & 7-Limb Bars`, `Need Bars`)
	_npc_box = VBoxContainer.new()
	_npc_box.name = "NpcBody"
	_npc_box.add_theme_constant_override("separation", 5)
	root_vb.add_child(_npc_box)

	_act_panel = PanelContainer.new()
	var asb := StyleBoxFlat.new()
	asb.bg_color = Color(0.13, 0.11, 0.075, 0.95)
	asb.border_color = Color(0.56, 0.44, 0.22, 0.80)
	asb.set_border_width_all(1)
	asb.set_corner_radius_all(4)
	asb.content_margin_left = 7.0
	asb.content_margin_right = 7.0
	asb.content_margin_top = 4.0
	asb.content_margin_bottom = 4.0
	_act_panel.add_theme_stylebox_override("panel", asb)
	_npc_box.add_child(_act_panel)

	_act_lbl = Label.new()
	_act_lbl.name = "ActivityLabel"
	_act_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_act_lbl.add_theme_font_size_override("font_size", 11)
	_act_lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.58))
	_act_panel.add_child(_act_lbl)

	# Disposition Row
	var disp_vb := VBoxContainer.new()
	_disp_box = disp_vb
	disp_vb.add_theme_constant_override("separation", 2)
	_npc_box.add_child(disp_vb)

	var disp_hdr := HBoxContainer.new()
	disp_vb.add_child(disp_hdr)
	var disp_tag := _sec_lbl("DISPOSITION TOWARD PLAYER")
	disp_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	disp_hdr.add_child(disp_tag)
	_disp_val_lbl = Label.new()
	_disp_val_lbl.name = "DispositionLabel"
	_disp_val_lbl.add_theme_font_size_override("font_size", 10)
	_disp_val_lbl.add_theme_color_override("font_color", Color(0.62, 0.94, 0.68))
	disp_hdr.add_child(_disp_val_lbl)

	_disp_bar = BarMeter.new(11.0)
	disp_vb.add_child(_disp_bar)

	# Combat Health & Vitals Section
	_combat_hdr_lbl = _sec_lbl("COMBAT HEALTH & BARS")
	_npc_box.add_child(_combat_hdr_lbl)

	var c_grid := GridContainer.new()
	c_grid.columns = 2
	c_grid.add_theme_constant_override("h_separation", 8)
	c_grid.add_theme_constant_override("v_separation", 3)
	_npc_box.add_child(c_grid)
	for _ci: int in range(8):
		var cell_hb := HBoxContainer.new()
		cell_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell_hb.add_theme_constant_override("separation", 4)
		var clbl := Label.new()
		clbl.custom_minimum_size = Vector2(40.0, 0.0)
		clbl.add_theme_font_size_override("font_size", 10)
		clbl.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72))
		var cbar := BarMeter.new(13.0)
		cell_hb.add_child(clbl)
		cell_hb.add_child(cbar)
		c_grid.add_child(cell_hb)
		_combat_bar_rows.append({"lbl": clbl, "bar": cbar})

	# 7-Limb Health Grid (`Head`, `Chest`, `Stomach`, `L.Arm`, `R.Arm`, `L.Leg`, `R.Leg`)
	var limb_grid := GridContainer.new()
	limb_grid.columns = 2
	limb_grid.add_theme_constant_override("h_separation", 8)
	limb_grid.add_theme_constant_override("v_separation", 2)
	_npc_box.add_child(limb_grid)
	for _li: int in range(7):
		var l_hb := HBoxContainer.new()
		l_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_hb.add_theme_constant_override("separation", 4)
		var llbl := Label.new()
		llbl.custom_minimum_size = Vector2(44.0, 0.0)
		llbl.add_theme_font_size_override("font_size", 9)
		llbl.add_theme_color_override("font_color", Color(0.74, 0.70, 0.60))
		var lbar := BarMeter.new(10.0)
		l_hb.add_child(llbl)
		l_hb.add_child(lbar)
		limb_grid.add_child(l_hb)
		_limb_cells.append({"lbl": llbl, "bar": lbar})

	# Condition: what is on it now (a host that sends "effects"; none sent, it hides)
	_cond_box = VBoxContainer.new()
	_cond_box.visible = false
	_cond_box.add_theme_constant_override("separation", 3)
	_npc_box.add_child(_cond_box)
	_cond_box.add_child(_sec_lbl("CONDITION"))
	_cond_flow = HFlowContainer.new()
	_cond_flow.add_theme_constant_override("h_separation", 4)
	_cond_flow.add_theme_constant_override("v_separation", 3)
	_cond_box.add_child(_cond_flow)
	# Kit & skills: [label, value] rows (a host that sends "details")
	_det_box = VBoxContainer.new()
	_det_box.visible = false
	_det_box.add_theme_constant_override("separation", 3)
	_npc_box.add_child(_det_box)
	# (collapsed until clicked: it is long, and the window is short of room)
	_det_head = Button.new()
	_det_head.flat = true
	_det_head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_det_head.focus_mode = Control.FOCUS_NONE
	_det_head.add_theme_font_size_override("font_size", 9)
	for c_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_det_head.add_theme_color_override(c_name, Color(0.76, 0.68, 0.52) if c_name == "font_color" else Color(0.98, 0.88, 0.62))
	_det_head.add_theme_constant_override("h_separation", 0)
	var hsb := StyleBoxEmpty.new()
	for st_name: String in ["normal", "hover", "pressed", "focus"]:
		_det_head.add_theme_stylebox_override(st_name, hsb)
	_det_head.tooltip_text = "Show or hide the kit and skills"
	_det_head.pressed.connect(func() -> void:
		det_open = not det_open
		_det_grid.visible = det_open
		_det_head.text = ("▾ " if det_open else "▸ ") + "KIT & SKILLS" + ("" if det_open else "  (%d)" % (_det_grid.get_child_count() / 2)))
	_det_box.add_child(_det_head)
	_det_grid = GridContainer.new()
	_det_grid.visible = det_open
	_det_grid.columns = 2
	_det_grid.add_theme_constant_override("h_separation", 10)
	_det_grid.add_theme_constant_override("v_separation", 2)
	_det_box.add_child(_det_grid)

	# Need Bars Section
	_need_hdr_lbl = _sec_lbl("NEED BARS (FULFILLMENT)")
	_npc_box.add_child(_need_hdr_lbl)
	var need_grid := GridContainer.new()
	need_grid.columns = 2
	need_grid.add_theme_constant_override("h_separation", 8)
	need_grid.add_theme_constant_override("v_separation", 3)
	_npc_box.add_child(need_grid)
	for _ni: int in range(6):
		var n_hb := HBoxContainer.new()
		n_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_hb.add_theme_constant_override("separation", 4)
		var nlbl := Label.new()
		nlbl.custom_minimum_size = Vector2(40.0, 0.0)
		nlbl.add_theme_font_size_override("font_size", 10)
		nlbl.add_theme_color_override("font_color", Color(0.84, 0.80, 0.70))
		var nbar := BarMeter.new(12.0)
		n_hb.add_child(nlbl)
		n_hb.add_child(nbar)
		need_grid.add_child(n_hb)
		_need_cells.append({"lbl": nlbl, "bar": nbar})

	# Household & Social Ties Section (clickable jump-to-citizen pills)
	_ties_box = VBoxContainer.new()
	_ties_box.name = "HouseholdAndTiesBox"
	_ties_box.visible = false
	_ties_box.add_theme_constant_override("separation", 3)
	_npc_box.add_child(_ties_box)
	_ties_box.add_child(_sec_lbl("HOUSEHOLD & TIES"))

	_household_lbl = Label.new()
	_household_lbl.name = "HouseholdSummaryLabel"
	_household_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_household_lbl.add_theme_font_size_override("font_size", 10)
	_household_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.72))
	_ties_box.add_child(_household_lbl)

	_ties_flow = HFlowContainer.new()
	_ties_flow.name = "SocialTiesFlow"
	_ties_flow.add_theme_constant_override("h_separation", 4)
	_ties_flow.add_theme_constant_override("v_separation", 3)
	_ties_box.add_child(_ties_flow)

	# 3. Selected World Object Body (`Properties` + `Cargo/Stock Bars`)
	_obj_box = VBoxContainer.new()
	_obj_box.name = "ObjectBody"
	_obj_box.visible = false
	_obj_box.add_theme_constant_override("separation", 5)
	root_vb.add_child(_obj_box)

	_prop_grid = GridContainer.new()
	_prop_grid.columns = 2
	_prop_grid.add_theme_constant_override("h_separation", 10)
	_prop_grid.add_theme_constant_override("v_separation", 3)
	_obj_box.add_child(_prop_grid)

	_obj_bars_box = VBoxContainer.new()
	_obj_bars_box.add_theme_constant_override("separation", 3)
	_obj_box.add_child(_obj_bars_box)

	# 4. Who or what is selected, bottommost left: its picture, what it carries against what it can, and the buttons that
	# open its equipment and its inventory. Shown only when the data carries `portrait` (a host with a party sends it).
	_who_box = HBoxContainer.new()
	_who_box.name = "WhoBox"
	_who_box.visible = false
	_who_box.add_theme_constant_override("separation", 8)
	root_vb.add_child(_who_box)
	var pf := PanelContainer.new()
	var pfs := StyleBoxFlat.new()
	pfs.bg_color = Color(0.05, 0.045, 0.04, 0.95)
	pfs.border_color = Color(0.76, 0.58, 0.26, 0.92)
	pfs.set_border_width_all(1)
	pfs.set_corner_radius_all(4)
	pf.add_theme_stylebox_override("panel", pfs)
	_who_box.add_child(pf)
	_who_portrait = TextureRect.new()
	_who_portrait.name = "Portrait"
	_who_portrait.custom_minimum_size = Vector2(72.0, 72.0)
	_who_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_who_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pf.add_child(_who_portrait)
	var who_vb := VBoxContainer.new()
	who_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who_vb.alignment = BoxContainer.ALIGNMENT_END
	who_vb.add_theme_constant_override("separation", 4)
	_who_box.add_child(who_vb)
	_who_load_lbl = Label.new()
	_who_load_lbl.add_theme_font_size_override("font_size", 10)
	_who_load_lbl.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	who_vb.add_child(_who_load_lbl)
	_who_load_bar = BarMeter.new(13.0)
	who_vb.add_child(_who_load_bar)
	var who_btns := HBoxContainer.new()
	who_btns.add_theme_constant_override("separation", 6)
	who_vb.add_child(who_btns)
	_who_equip_btn = Button.new()
	_who_equip_btn.name = "EquipmentButton"
	_who_equip_btn.text = "Equipment"
	_who_equip_btn.tooltip_text = "What is worn and held: drag things on and off the body (E)"
	_who_equip_btn.focus_mode = Control.FOCUS_NONE
	_who_equip_btn.add_theme_font_size_override("font_size", 11)
	_who_equip_btn.pressed.connect(func() -> void: equipment_requested.emit())
	who_btns.add_child(_who_equip_btn)
	_who_inv_btn = Button.new()
	_who_inv_btn.name = "InventoryButton"
	_who_inv_btn.text = "Inventory"
	_who_inv_btn.tooltip_text = "What is carried (I)"
	_who_inv_btn.focus_mode = Control.FOCUS_NONE
	_who_inv_btn.add_theme_font_size_override("font_size", 11)
	_who_inv_btn.pressed.connect(func() -> void: inventory_requested.emit())
	who_btns.add_child(_who_inv_btn)


static func _sec_lbl(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", Color(0.84, 0.70, 0.42))
	return l


static func _health_color(r: float) -> Color:
	if r >= 0.65:
		return Color(0.26, 0.76, 0.42)
	elif r >= 0.32:
		return Color(0.90, 0.68, 0.22)
	return Color(0.86, 0.24, 0.22)


func clear_selection() -> void:
	has_selection = false
	current_data = {}
	visible = false


func show_status(data: Dictionary, chrome_vis: bool = true) -> void:
	if data.is_empty():
		clear_selection()
		return
	has_selection = true
	current_data = data
	_badge_lbl.text = str(data.get("badge", "SELECTED")).to_upper()
	_title_lbl.text = str(data.get("name", "Selected"))
	_subtitle_lbl.text = str(data.get("subtitle", ""))

	var is_npc: bool = str(data.get("kind", "")) == "npc"
	_npc_box.visible = is_npc
	_obj_box.visible = not is_npc
	_show_heat(data.get("heat", {}) as Dictionary)

	if is_npc:
		_act_lbl.text = "Activity: %s" % str(data.get("activity_text", "Idle"))
		var disp: float = float(data.get("disposition", 50.0))
		var disp_r: float = clampf((disp + 100.0) / 200.0, 0.0, 1.0)
		var d_col := Color(0.28, 0.80, 0.48) if disp >= 35.0 else (Color(0.86, 0.72, 0.28) if disp >= -10.0 else Color(0.86, 0.26, 0.24))
		_disp_val_lbl.text = str(data.get("disposition_label", "%+d" % int(round(disp))))
		_disp_val_lbl.add_theme_color_override("font_color", d_col.lightened(0.22))
		_disp_bar.set_bar(disp_r, d_col, "", true)

		# a host without dispositions or combat (Esper) sends none: those rows hide (Skywatch always sends both)
		_disp_box.visible = data.has("disposition")
		_combat_hdr_lbl.visible = not (data.get("combat_bars", []) as Array).is_empty() or not (data.get("limbs", []) as Array).is_empty()
		var csum: String = str(data.get("combat_summary", ""))
		_combat_hdr_lbl.text = "COMBAT HEALTH  ·  %s" % csum if csum != "" else "COMBAT HEALTH & BARS"

		var cbars: Array = data.get("combat_bars", []) as Array
		for i: int in range(_combat_bar_rows.size()):
			var row_d: Dictionary = _combat_bar_rows[i] as Dictionary
			var lbl_c := row_d["lbl"] as Label
			var bar_c := row_d["bar"] as BarMeter
			if i < cbars.size():
				var bd: Dictionary = cbars[i] as Dictionary
				var cur_v: float = float(bd.get("cur", 100.0))
				var max_v: float = maxf(1.0, float(bd.get("max", 100.0)))
				lbl_c.text = str(bd.get("label", "HP"))
				bar_c.set_bar(cur_v / max_v, bd.get("color", Color(0.28, 0.78, 0.44)) as Color, "%d/%d" % [int(round(cur_v)), int(round(max_v))])
				(lbl_c.get_parent() as Control).visible = true
			else:
				(lbl_c.get_parent() as Control).visible = false

		var limbs: Array = data.get("limbs", []) as Array
		for li: int in range(_limb_cells.size()):
			var lcell: Dictionary = _limb_cells[li] as Dictionary
			var llbl := lcell["lbl"] as Label
			var lbar := lcell["bar"] as BarMeter
			if li < limbs.size():
				var ld: Dictionary = limbs[li] as Dictionary
				var lcur: float = float(ld.get("cur", 100.0))
				var lmax: float = maxf(1.0, float(ld.get("max", 100.0)))
				var lr: float = clampf(lcur / lmax, 0.0, 1.0)
				llbl.text = str(ld.get("label", "Limb"))
				# (a note: crippled, bleeding, plated, a prosthetic; its whole say in the tooltip)
				var note: String = str(ld.get("note", ""))
				lbar.set_bar(lr, _health_color(lr), ("%d · %s" % [int(round(lcur)), note]) if note != "" else "%d" % int(round(lcur)))
				(llbl.get_parent() as Control).tooltip_text = str(ld.get("tip", ""))
				(llbl.get_parent() as Control).visible = true
			else:
				(llbl.get_parent() as Control).visible = false

		# what is on it now: a pill each, harmful ones red, with how strong
		var effs: Array = data.get("effects", []) as Array
		_cond_box.visible = not effs.is_empty()
		for ch_e: Node in _cond_flow.get_children():
			_cond_flow.remove_child(ch_e)   # (a freed row must not hold the window tall this frame)
			ch_e.queue_free()
		for ev: Variant in effs:
			if not (ev is Dictionary):
				continue
			var ed: Dictionary = ev as Dictionary
			var bad: bool = bool(ed.get("harmful", true))
			var pill := Label.new()
			pill.text = str(ed.get("label", "")) + (("  %d%%" % int(round(float(ed["level"]) * 100.0))) if ed.has("level") else "")
			pill.tooltip_text = str(ed.get("tip", ""))
			pill.mouse_filter = Control.MOUSE_FILTER_PASS
			pill.add_theme_font_size_override("font_size", 9)
			pill.add_theme_color_override("font_color", Color(1.0, 0.74, 0.68) if bad else Color(0.74, 0.92, 1.0))
			var psb := StyleBoxFlat.new()
			psb.bg_color = Color(0.26, 0.09, 0.08, 0.92) if bad else Color(0.08, 0.16, 0.24, 0.92)
			psb.border_color = (ed.get("color", Color(0.80, 0.34, 0.30) if bad else Color(0.36, 0.62, 0.90)) as Color)
			psb.set_border_width_all(1)
			psb.set_corner_radius_all(3)
			psb.content_margin_left = 5.0
			psb.content_margin_right = 5.0
			pill.add_theme_stylebox_override("normal", psb)
			_cond_flow.add_child(pill)
		var dets: Array = data.get("details", []) as Array
		_det_box.visible = not dets.is_empty()
		for ch_d: Node in _det_grid.get_children():
			_det_grid.remove_child(ch_d)   # (a freed row must not hold the window tall this frame)
			ch_d.queue_free()
		for dv: Variant in dets:
			if dv is Array and (dv as Array).size() >= 2:
				var dk := Label.new()
				dk.text = str((dv as Array)[0]) + ":"
				dk.add_theme_font_size_override("font_size", 9)
				dk.add_theme_color_override("font_color", Color(0.76, 0.68, 0.52))
				var dvl := Label.new()
				dvl.text = str((dv as Array)[1])
				dvl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				dvl.custom_minimum_size = Vector2(230.0, 0.0)
				dvl.add_theme_font_size_override("font_size", 9)
				dvl.add_theme_color_override("font_color", Color(0.94, 0.92, 0.86))
				_det_grid.add_child(dk)
				_det_grid.add_child(dvl)
		_det_head.text = ("▾ " if det_open else "▸ ") + "KIT & SKILLS" + ("" if det_open else "  (%d)" % (_det_grid.get_child_count() / 2))

		var nbars: Array = data.get("need_bars", []) as Array
		_need_hdr_lbl.visible = not nbars.is_empty()      # (nobody's needs are sent for a fighter: no heading over nothing)
		for ni: int in range(_need_cells.size()):
			var ncell: Dictionary = _need_cells[ni] as Dictionary
			var nlbl := ncell["lbl"] as Label
			var nbar := ncell["bar"] as BarMeter
			if ni < nbars.size():
				var nd: Dictionary = nbars[ni] as Dictionary
				var pct: float = clampf(float(nd.get("pct", 80.0)), 0.0, 100.0)
				nlbl.text = str(nd.get("label", "Need"))
				nbar.set_bar(pct / 100.0, _health_color(pct / 100.0), "%d%%" % int(round(pct)))
				(nlbl.get_parent() as Control).visible = true
			else:
				(nlbl.get_parent() as Control).visible = false

		var hh_sum: String = str(data.get("household_summary", ""))
		var sties: Array = data.get("social_ties", []) as Array
		if _ties_box != null:
			for ch_t: Node in _ties_flow.get_children():
				_ties_flow.remove_child(ch_t)   # (a freed row must not hold the window tall this frame)
				ch_t.queue_free()
			var has_social: bool = (hh_sum != "") or (not sties.is_empty())
			_ties_box.visible = has_social
			if has_social:
				_household_lbl.text = hh_sum
				_household_lbl.visible = hh_sum != ""
				for tv: Variant in sties:
					if not (tv is Dictionary):
						continue
					var td: Dictionary = tv as Dictionary
					var tidx: int = int(td.get("idx", -1))
					var aff_v: int = int(roundf(float(td.get("affinity", 50.0))))
					var tbtn := Button.new()
					tbtn.focus_mode = Control.FOCUS_NONE
					tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
					tbtn.text = "%s: %s (%+d)" % [str(td.get("label", "Kin")), str(td.get("name", "Citizen")), aff_v]
					tbtn.tooltip_text = "Select %s (%s)" % [str(td.get("name", "")), str(td.get("role", ""))]
					tbtn.add_theme_font_size_override("font_size", 9)
					var is_neg: bool = aff_v < 0
					tbtn.add_theme_color_override("font_color", Color(1.0, 0.72, 0.68) if is_neg else Color(0.98, 0.90, 0.66))
					var tsb := StyleBoxFlat.new()
					tsb.bg_color = Color(0.22, 0.10, 0.10, 0.92) if is_neg else Color(0.16, 0.13, 0.08, 0.92)
					tsb.border_color = Color(0.76, 0.34, 0.30, 0.85) if is_neg else Color(0.68, 0.54, 0.26, 0.85)
					tsb.set_border_width_all(1)
					tsb.set_corner_radius_all(3)
					tsb.content_margin_left = 5.0
					tsb.content_margin_right = 5.0
					tsb.content_margin_top = 1.0
					tsb.content_margin_bottom = 1.0
					tbtn.add_theme_stylebox_override("normal", tsb)
					if tidx >= 0:
						tbtn.pressed.connect(func() -> void: citizen_selected.emit(tidx))
					_ties_flow.add_child(tbtn)
	else:
		for ch: Node in _prop_grid.get_children():
			_prop_grid.remove_child(ch)   # (a freed row must not hold the window tall this frame)
			ch.queue_free()
		var props: Array = data.get("properties", []) as Array
		for pv: Variant in props:
			if pv is Array and (pv as Array).size() >= 2:
				var pa: Array = pv as Array
				var kl := Label.new()
				kl.text = str(pa[0]) + ":"
				kl.add_theme_font_size_override("font_size", 10)
				kl.add_theme_color_override("font_color", Color(0.76, 0.68, 0.52))
				var vl := Label.new()
				vl.text = str(pa[1])
				vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				vl.custom_minimum_size = Vector2(210.0, 0.0)
				vl.add_theme_font_size_override("font_size", 10)
				vl.add_theme_color_override("font_color", Color(0.94, 0.92, 0.86))
				_prop_grid.add_child(kl)
				_prop_grid.add_child(vl)

		for ch2: Node in _obj_bars_box.get_children():
			_obj_bars_box.remove_child(ch2)   # (a freed row must not hold the window tall this frame)
			ch2.queue_free()
		var obars: Array = data.get("bars", []) as Array
		for obv: Variant in obars:
			if obv is Dictionary:
				var ob: Dictionary = obv as Dictionary
				var ohb := HBoxContainer.new()
				ohb.add_theme_constant_override("separation", 6)
				var olbl := Label.new()
				olbl.custom_minimum_size = Vector2(78.0, 0.0)
				olbl.text = str(ob.get("label", "Stock"))
				olbl.add_theme_font_size_override("font_size", 10)
				olbl.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
				var obar := BarMeter.new(13.0)
				var ocur: float = float(ob.get("cur", 0.0))
				var omax: float = maxf(1.0, float(ob.get("max", 100.0)))
				obar.set_bar(ocur / omax, ob.get("color", Color(0.46, 0.78, 0.44)) as Color, "%.0f / %.0f" % [ocur, omax])
				ohb.add_child(olbl)
				ohb.add_child(obar)
				_obj_bars_box.add_child(ohb)

	# who or what it is, bottommost left: {portrait: Texture2D, carry: {cur, max} kg, equipment: bool (it has things to wear)}
	_who_box.visible = data.has("portrait")
	if _who_box.visible:
		_who_portrait.texture = data.get("portrait") as Texture2D
		var carry: Dictionary = data.get("carry", {}) as Dictionary
		var c_cur: float = float(carry.get("cur", 0.0))
		var c_max: float = maxf(1.0, float(carry.get("max", 1.0)))
		_who_load_lbl.visible = not carry.is_empty()
		_who_load_bar.visible = not carry.is_empty()
		_who_load_lbl.text = "Carrying %.1f of %.0f kg%s" % [c_cur, c_max, ("  ·  slowed to %d %%" % int(round(float(carry.get("speed", 1.0)) * 100.0))) if c_cur > c_max else ""]
		_who_load_bar.set_bar(c_cur / c_max, Color(0.86, 0.26, 0.24) if c_cur > c_max else Color(0.60, 0.66, 0.36), "%d%%" % int(round(c_cur / c_max * 100.0)))
		_who_equip_btn.visible = bool(data.get("equipment", true))
		_who_inv_btn.visible = bool(data.get("equipment", true))

	visible = chrome_vis
	place_bottom_left()
	call_deferred("place_bottom_left")


## heat: {value: -1 (cold) .. 0 (comfortable) .. +1 (hot), label, air_c, felt_c, where}
func _show_heat(h: Dictionary) -> void:
	if _heat_box == null:
		return
	_heat_box.visible = not h.is_empty()
	if h.is_empty():
		return
	var v: float = clampf(float(h.get("value", 0.0)), -1.0, 1.0)
	var col: Color
	if v >= 0.0:
		col = Color(0.92, 0.80, 0.32).lerp(Color(0.92, 0.26, 0.16), clampf(v, 0.0, 1.0)) if v > 0.25 else Color(0.40, 0.80, 0.46)
	else:
		col = Color(0.40, 0.80, 0.46).lerp(Color(0.34, 0.56, 0.96), clampf(-v * 1.4, 0.0, 1.0))
	_heat_bar.set_bar((v + 1.0) * 0.5, col, "", true)
	_heat_val_lbl.text = str(h.get("label", ""))
	_heat_val_lbl.add_theme_color_override("font_color", col.lightened(0.25))
	_heat_air_lbl.text = "Air %+.0f °C  ·  feels %+.0f °C  ·  %s" % [float(h.get("air_c", 0.0)), float(h.get("felt_c", 0.0)), str(h.get("where", ""))]


func place_bottom_left() -> void:
	reset_size()
	var min_sz: Vector2 = get_combined_minimum_size()
	var eff_sz := Vector2(maxf(size.x, min_sz.x), maxf(size.y, min_sz.y))
	size = eff_sz
	var vp := get_viewport()
	if vp != null:
		var vs: Vector2 = vp.get_visible_rect().size
		if vs.y > 40.0:
			var min_top: float = 12.0
			var left_x: float = 12.0
			var par := get_parent()
			if par != null:
				var hp := par.get_node_or_null("HostPanel") as Control
				if hp != null and hp.visible:
					min_top = maxf(min_top, hp.position.y + hp.size.y + 8.0)
				var ag := par.get_node_or_null("AirGauges") as Control
				if ag != null and ag.visible:
					left_x = maxf(left_x, ag.position.x + maxf(ag.size.x, 198.0) + 12.0)
			position = Vector2(left_x, maxf(min_top, vs.y - eff_sz.y - bottom_margin))
