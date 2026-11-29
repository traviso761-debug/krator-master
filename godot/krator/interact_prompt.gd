# Contextual [E] Interaction Tooltip & Wayside Toast HUD (`KratorInteractPrompt`)
# Shared across Skywatch (`godot/skywatch.gd`) and Oidong / World Host (`godot/walk.gd`).
# Displays a sleek Krator obsidian-and-brass HUD prompt whenever the player is within interaction
# range of an operable door, telescope/instrument, or wayside shrine / plaque, and hides cleanly
# when out of range or when UI chrome is suppressed (`--no-ui` / screenshot capture).
extends CanvasLayer

var _root_ctrl: Control
var _prompt_panel: PanelContainer
var _key_lbl: Label
var _action_lbl: Label
var _sub_lbl: Label
var _toast_panel: PanelContainer
var _toast_title: Label
var _toast_body: Label
var _toast_timer := 0.0
var suppressed := false


func _init() -> void:
	layer = 18
	name = "InteractPromptHUD"


func _ready() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "Root"
	_root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root_ctrl)

	# 1. Contextual [E] Prompt Pill (bottom-center)
	_prompt_panel = PanelContainer.new()
	_prompt_panel.name = "PromptPill"
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 1.0
	_prompt_panel.anchor_bottom = 1.0
	_prompt_panel.offset_left = -190.0
	_prompt_panel.offset_right = 190.0
	_prompt_panel.offset_top = -108.0
	_prompt_panel.offset_bottom = -56.0
	_prompt_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH

	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.06, 0.055, 0.05, 0.88)
	pill_sb.border_color = Color(0.84, 0.68, 0.34, 0.86)
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(8)
	pill_sb.content_margin_left = 14.0
	pill_sb.content_margin_right = 16.0
	pill_sb.content_margin_top = 8.0
	pill_sb.content_margin_bottom = 8.0
	pill_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	pill_sb.shadow_size = 6
	_prompt_panel.add_theme_stylebox_override("panel", pill_sb)
	_root_ctrl.add_child(_prompt_panel)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 12)
	_prompt_panel.add_child(hbox)

	var key_box := PanelContainer.new()
	key_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_box.custom_minimum_size = Vector2(30.0, 28.0)
	var key_sb := StyleBoxFlat.new()
	key_sb.bg_color = Color(0.20, 0.16, 0.09, 0.96)
	key_sb.border_color = Color(0.96, 0.80, 0.40, 0.95)
	key_sb.set_border_width_all(1)
	key_sb.set_corner_radius_all(5)
	key_sb.content_margin_left = 8.0
	key_sb.content_margin_right = 8.0
	key_sb.content_margin_top = 3.0
	key_sb.content_margin_bottom = 3.0
	key_box.add_theme_stylebox_override("panel", key_sb)
	hbox.add_child(key_box)

	_key_lbl = Label.new()
	_key_lbl.text = "E"
	_key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_key_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_key_lbl.add_theme_font_size_override("font_size", 15)
	_key_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.48))
	key_box.add_child(_key_lbl)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 1)
	hbox.add_child(vbox)

	_action_lbl = Label.new()
	_action_lbl.text = "Interact"
	_action_lbl.add_theme_font_size_override("font_size", 15)
	_action_lbl.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
	vbox.add_child(_action_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.text = ""
	_sub_lbl.visible = false
	_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.72, 0.58))
	vbox.add_child(_sub_lbl)

	# 2. Brief Wayside / Plaque Inspection Toast (above prompt pill)
	_toast_panel = PanelContainer.new()
	_toast_panel.name = "InteractToast"
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 1.0
	_toast_panel.anchor_bottom = 1.0
	_toast_panel.offset_left = -270.0
	_toast_panel.offset_right = 270.0
	_toast_panel.offset_top = -206.0
	_toast_panel.offset_bottom = -120.0
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH

	var toast_sb := StyleBoxFlat.new()
	toast_sb.bg_color = Color(0.08, 0.065, 0.055, 0.92)
	toast_sb.border_color = Color(0.88, 0.70, 0.34, 0.90)
	toast_sb.set_border_width_all(1)
	toast_sb.set_corner_radius_all(8)
	toast_sb.content_margin_left = 18.0
	toast_sb.content_margin_right = 18.0
	toast_sb.content_margin_top = 10.0
	toast_sb.content_margin_bottom = 10.0
	_toast_panel.add_theme_stylebox_override("panel", toast_sb)
	_root_ctrl.add_child(_toast_panel)

	var tv := VBoxContainer.new()
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_theme_constant_override("separation", 4)
	_toast_panel.add_child(tv)

	_toast_title = Label.new()
	_toast_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_title.add_theme_font_size_override("font_size", 14)
	_toast_title.add_theme_color_override("font_color", Color(0.98, 0.84, 0.44))
	tv.add_child(_toast_title)

	_toast_body = Label.new()
	_toast_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_body.custom_minimum_size = Vector2(490.0, 0.0)
	_toast_body.add_theme_font_size_override("font_size", 13)
	_toast_body.add_theme_color_override("font_color", Color(0.93, 0.90, 0.84))
	tv.add_child(_toast_body)


func set_prompt(action_text: String, subtitle_text := "", key_text := "E") -> void:
	if _prompt_panel == null:
		return
	if suppressed or action_text == "":
		_prompt_panel.visible = false
		return
	_key_lbl.text = key_text
	_action_lbl.text = action_text
	var clean_sub := subtitle_text.strip_edges()
	_sub_lbl.text = clean_sub
	_sub_lbl.visible = clean_sub != ""
	_prompt_panel.visible = true


func show_toast(title_text: String, body_text: String, duration := 4.8) -> void:
	if _toast_panel == null or suppressed:
		return
	_toast_title.text = title_text
	_toast_body.text = body_text
	_toast_timer = maxf(0.5, duration)
	_toast_panel.modulate.a = 1.0
	_toast_panel.visible = true


func _process(dt: float) -> void:
	if suppressed:
		if _prompt_panel != null:
			_prompt_panel.visible = false
		if _toast_panel != null:
			_toast_panel.visible = false
		return
	if _toast_timer > 0.0 and _toast_panel != null:
		_toast_timer -= dt
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
		elif _toast_timer < 0.6:
			_toast_panel.modulate.a = clampf(_toast_timer / 0.6, 0.0, 1.0)
