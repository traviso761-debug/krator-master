# Krator Host UI for Godot (core/host twin: 90-host-camera, 92-host-panel, 93-host-inspect, 94-host-marks).
# Provides the dark-walnut & brass Krator toolbar, live region/camera/ground/pin coordinates with clipboard export,
# auto-populated Points of Interest (places, overlooks, Strongbow arcology, Beast-Rider camps, village roads, active pin),
# case switcher, Walk/Fly & 1st/3rd-person toggles, 3D cursor pin controls, hover/click Inspector, Polygon/Distance
# measurement readout, Flora/Buildings/SDFGI toggles, and live Time-of-Day clock controls.
class_name KratorHostUI
extends CanvasLayer

const KratorSelectionStatusScript := preload("res://krator/selection_status.gd")
const KratorSettingsMenuScript := preload("res://krator/settings_menu.gd")

signal case_selected(index_path: String)
signal poi_selected(poi: Dictionary)
signal walk_toggled(on: bool)
signal first_person_toggled(on: bool)
signal ground_requested()
signal ride_toggled()
signal speed_selected(mult: float)
signal tool_changed(tool_name: String)
signal pin_action(action: String)
signal layer_toggled(layer_name: String, on: bool)
signal gi_toggled(on: bool)
signal hour_changed(hour_val: float)
signal clock_rate_selected(rate_val: float)
signal poly_action(action: String)
signal gallery_requested()
signal minimap_picked(world_xz: Vector2, shift_pressed: bool, picked_record: Dictionary)
signal graphics_applied(settings: Dictionary, spec: Dictionary)

var cases: Array = []          # [{label, path}]
var pois: Array = []           # [{label, kind, eye: Vector3, target: Vector3, walk: bool}]
var active_tool := ""          # "", "pin", "inspect", "poly"
var chrome_visible := true
var minimap_open := true
var _minimap_big := false

var left_panel: PanelContainer
var left_body: VBoxContainer
var btn_gallery: Button
var btn_shortcuts: MenuButton
var btn_fold_left: Button
var title_lbl: Label
var case_opt: OptionButton
var poi_opt: OptionButton
var row_cam: HBoxContainer
var row_tool: HBoxContainer
var row_layers: HBoxContainer
var btn_walk: Button
var btn_fp: Button
var btn_ride: Button
var btn_pin_mode: Button
var btn_fly_pin: Button
var btn_walk_pin: Button
var btn_clr_pin: Button
var btn_inspect: Button
var btn_poly: Button
var btn_flora: Button
var btn_builds: Button
var btn_cutaway: Button
var btn_gi: Button
var btn_map: Button
var btn_graphics: Button
var graphics_menu: PanelContainer = null   # krator/settings_menu.gd: the player's graphics settings (F10)
var hour_slider: HSlider
var clock_lbl: Label
var speed_btns := {}
var rate_btns := {}

var right_panel: PanelContainer
var right_body: VBoxContainer
var btn_fold_right: Button
var coords_lbl: Label
var btn_copy_cam: Button
var btn_copy_xz: Button

var detail_panel: PanelContainer
var detail_title: Label
var detail_lbl: Label
var btn_copy_detail: Button
var poly_bar: HBoxContainer
var status_window: PanelContainer = null
var selection_status: PanelContainer = null

var tooltip_panel: PanelContainer
var tooltip_lbl: Label

var minimap_panel: PanelContainer
var minimap_title: Label
var btn_map_follow: Button
var btn_map_size: Button
var minimap: KratorMinimap

var show_pill: Button
var _syncing := false
var _copy_flash := 0.0
var _current_rate := 60.0
var _saved_clock_rate := 60.0
var _last_pin_pos: Variant = null
var _registered_shortcuts: Array[Dictionary] = []
var _popup_id_to_cb: Dictionary = {}


func _ready() -> void:
	layer = 10
	_build_ui()
	if get_viewport() != null:
		get_viewport().size_changed.connect(_place_minimap)
	call_deferred("_finalize_capabilities")
	call_deferred("_make_region_map")


## THE REGION MAP on M (krator/region_map.gd), beside this UI and not in it: game mode hides the UI, and the map serves both modes
var region_map: CanvasLayer = null


func _make_region_map() -> void:
	if get_parent() == null or region_map != null:
		return
	region_map = (load("res://krator/region_map.gd") as GDScript).new()
	region_map.name = "RegionMap"
	region_map.set("host_ui", self)
	get_parent().add_child(region_map)


func _process(dt: float) -> void:
	if _copy_flash > 0.0:
		_copy_flash -= dt
		if _copy_flash <= 0.0 and btn_copy_cam != null:
			btn_copy_cam.text = "Copy View"


static func _box_style(bg: Color, border: Color, radius := 6, pad_x := 10, pad_y := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


static func _style_btn(b: Button) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(0.92, 0.86, 0.72))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.86))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.97, 0.88))
	b.add_theme_stylebox_override("normal", _box_style(Color(0.16, 0.13, 0.09, 0.94), Color(0.39, 0.28, 0.19, 0.85), 4, 7, 4))
	b.add_theme_stylebox_override("hover", _box_style(Color(0.25, 0.20, 0.13, 0.98), Color(0.72, 0.55, 0.24, 0.95), 4, 7, 4))
	b.add_theme_stylebox_override("pressed", _box_style(Color(0.60, 0.45, 0.12, 0.96), Color(0.94, 0.79, 0.36, 1.0), 4, 7, 4))
	b.add_theme_stylebox_override("disabled", _box_style(Color(0.11, 0.10, 0.08, 0.65), Color(0.25, 0.20, 0.15, 0.50), 4, 7, 4))


static func _make_btn(txt: String, tip := "", toggle := false) -> Button:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = tip
	b.toggle_mode = toggle
	_style_btn(b)
	return b


static func _tag_lbl(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(0.76, 0.68, 0.53))
	return l


func _build_ui() -> void:
	var panel_sb := _box_style(Color(0.094, 0.082, 0.059, 0.90), Color(0.44, 0.31, 0.21, 0.85), 6, 10, 8)

	# ---------------- Top-left Host Controls Panel
	left_panel = PanelContainer.new()
	left_panel.name = "HostPanel"
	left_panel.position = Vector2(12, 10)
	left_panel.add_theme_stylebox_override("panel", panel_sb)
	add_child(left_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	left_panel.add_child(lv)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	lv.add_child(hdr)

	btn_gallery = _make_btn("<< Gallery (F2)", "Return to the Godot Krator Worlds Gallery navigation screen (F2)")
	btn_gallery.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
	btn_gallery.add_theme_stylebox_override("normal", _box_style(Color(0.26, 0.18, 0.08, 0.96), Color(0.76, 0.56, 0.24, 0.95), 4, 8, 4))
	btn_gallery.pressed.connect(func():
		gallery_requested.emit()
		if get_signal_connection_list("gallery_requested").is_empty() and get_tree() != null:
			KratorGalleryNav.return_to_gallery(get_tree())
	)
	hdr.add_child(btn_gallery)

	title_lbl = Label.new()
	title_lbl.text = "KRATOR HOST"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color(0.90, 0.79, 0.52))
	hdr.add_child(title_lbl)

	case_opt = OptionButton.new()
	case_opt.tooltip_text = "Switch build / streamed open-world case"
	case_opt.custom_minimum_size = Vector2(155, 0)
	_style_btn(case_opt)
	case_opt.item_selected.connect(_on_case_idx)
	hdr.add_child(case_opt)

	btn_shortcuts = MenuButton.new()
	btn_shortcuts.name = "ShortcutsMenu"
	btn_shortcuts.text = "Shortcuts ▾"
	btn_shortcuts.flat = false
	btn_shortcuts.tooltip_text = "View & trigger all keyboard shortcuts for this simulation"
	_style_btn(btn_shortcuts)
	btn_shortcuts.add_theme_color_override("font_color", Color(1.0, 0.90, 0.60))
	btn_shortcuts.add_theme_stylebox_override("normal", _box_style(Color(0.20, 0.15, 0.08, 0.96), Color(0.68, 0.50, 0.22, 0.92), 4, 8, 4))
	var sc_pop := btn_shortcuts.get_popup()
	sc_pop.max_size = Vector2i(460, 620)
	sc_pop.add_theme_font_size_override("font_size", 12)
	sc_pop.add_theme_font_size_override("font_separator_size", 11)
	sc_pop.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
	sc_pop.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.88))
	sc_pop.add_theme_color_override("font_disabled_color", Color(0.68, 0.62, 0.50))
	sc_pop.add_theme_color_override("font_separator_color", Color(0.96, 0.80, 0.42))
	sc_pop.add_theme_stylebox_override("panel", _box_style(Color(0.082, 0.071, 0.052, 0.97), Color(0.76, 0.56, 0.24, 0.95), 6, 10, 8))
	sc_pop.add_theme_stylebox_override("hover", _box_style(Color(0.28, 0.21, 0.11, 0.98), Color(0.86, 0.68, 0.30, 0.95), 4, 6, 3))
	btn_shortcuts.about_to_popup.connect(_rebuild_shortcuts_popup)
	sc_pop.id_pressed.connect(_on_shortcut_popup_id)
	hdr.add_child(btn_shortcuts)

	btn_fold_left = _make_btn("–", "Collapse / expand Host controls")
	btn_fold_left.pressed.connect(func():
		left_body.visible = not left_body.visible
		btn_fold_left.text = "–" if left_body.visible else "+"
	)
	hdr.add_child(btn_fold_left)

	var btn_hide := _make_btn("Hide (H)", "Hide all UI chrome for clean screenshots (press H or F1 to restore)")
	btn_hide.pressed.connect(func(): set_chrome_visible(false))
	hdr.add_child(btn_hide)

	left_body = VBoxContainer.new()
	left_body.add_theme_constant_override("separation", 5)
	lv.add_child(left_body)

	# Row 1: Points of Interest / Camera Views dropdown
	var r_poi := HBoxContainer.new()
	r_poi.add_theme_constant_override("separation", 4)
	left_body.add_child(r_poi)
	r_poi.add_child(_tag_lbl("View / POI:"))

	poi_opt = OptionButton.new()
	poi_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poi_opt.custom_minimum_size = Vector2(250, 0)
	poi_opt.tooltip_text = "Jump camera or walker to any Point of Interest, Place, Arcology, or Camp"
	_style_btn(poi_opt)
	poi_opt.item_selected.connect(_on_poi_idx)
	r_poi.add_child(poi_opt)

	var btn_prev := _make_btn("<", "Previous Point of Interest")
	btn_prev.pressed.connect(func(): _step_poi(-1))
	r_poi.add_child(btn_prev)

	var btn_next := _make_btn(">", "Next Point of Interest")
	btn_next.pressed.connect(func(): _step_poi(1))
	r_poi.add_child(btn_next)

	# Row 2: Camera & Movement Mode
	var r_cam := HBoxContainer.new()
	row_cam = r_cam
	r_cam.add_theme_constant_override("separation", 4)
	left_body.add_child(r_cam)
	r_cam.add_child(_tag_lbl("Camera:"))

	btn_walk = _make_btn("Walk (F)", "Toggle grounded Walk mode vs WASD+QE Free-Fly camera (F)", true)
	btn_walk.button_pressed = true
	btn_walk.toggled.connect(func(on: bool):
		if not _syncing:
			walk_toggled.emit(on)
	)
	r_cam.add_child(btn_walk)

	btn_fp = _make_btn("1st Person (V)", "Toggle 1st-person eye height vs 3rd-person chase camera in Walk mode (V)", true)
	btn_fp.toggled.connect(func(on: bool):
		if not _syncing:
			first_person_toggled.emit(on)
	)
	r_cam.add_child(btn_fp)

	var btn_gnd := _make_btn("Drop Ground", "Stand walker on terrain at current XZ")
	btn_gnd.pressed.connect(func(): ground_requested.emit())
	r_cam.add_child(btn_gnd)

	btn_ride = _make_btn("Ride Road (R)", "Autopilot along nearest road or route (R)", true)
	btn_ride.toggled.connect(func(_on: bool):
		if not _syncing:
			ride_toggled.emit()
	)
	r_cam.add_child(btn_ride)

	for sp in [[0.5, "0.5x"], [1.0, "1x"], [2.0, "2x"], [4.0, "4x"]]:
		var sb := _make_btn(sp[1], "Movement / fly speed multiplier %s" % sp[1], true)
		sb.button_pressed = is_equal_approx(float(sp[0]), 1.0)
		var mult_val := float(sp[0])
		sb.pressed.connect(func():
			_select_speed_btn(mult_val)
			speed_selected.emit(mult_val)
		)
		speed_btns[mult_val] = sb
		r_cam.add_child(sb)

	# Row 3: Cursor Pin, Inspector & Polygon Measure Tools
	var r_tool := HBoxContainer.new()
	row_tool = r_tool
	r_tool.add_theme_constant_override("separation", 4)
	left_body.add_child(r_tool)
	r_tool.add_child(_tag_lbl("Cursor:"))

	btn_pin_mode = _make_btn("Pin Click (C)", "Click any 3D surface to place cursor pin (or Double-Click anytime!)", true)
	btn_pin_mode.toggled.connect(func(on: bool):
		if not _syncing:
			_set_tool_ui("pin" if on else "")
	)
	r_tool.add_child(btn_pin_mode)

	btn_fly_pin = _make_btn("Fly Pin (G)", "Fly camera to frame the active cursor pin (G)")
	btn_fly_pin.disabled = true
	btn_fly_pin.pressed.connect(func(): pin_action.emit("fly"))
	r_tool.add_child(btn_fly_pin)

	btn_walk_pin = _make_btn("Walk Pin", "Place walker on the active cursor pin (Shift+F)")
	btn_walk_pin.disabled = true
	btn_walk_pin.pressed.connect(func(): pin_action.emit("walk"))
	r_tool.add_child(btn_walk_pin)

	btn_clr_pin = _make_btn("Clr", "Remove active cursor pin")
	btn_clr_pin.disabled = true
	btn_clr_pin.pressed.connect(func(): pin_action.emit("clear"))
	r_tool.add_child(btn_clr_pin)

	btn_inspect = _make_btn("Inspect (I)", "Hover & click 3D objects to inspect core/tags records, flora & shaders (I)", true)
	btn_inspect.toggled.connect(func(on: bool):
		if not _syncing:
			_set_tool_ui("inspect" if on else "")
	)
	r_tool.add_child(btn_inspect)

	btn_poly = _make_btn("Poly/Dist (Shift+P)", "Click 3D points to measure distance & footprint area and copy JSON (Shift+P)", true)
	btn_poly.toggled.connect(func(on: bool):
		if not _syncing:
			_set_tool_ui("poly" if on else "")
	)
	r_tool.add_child(btn_poly)

	# Row 4: Layers & SDFGI
	var r_lay := HBoxContainer.new()
	row_layers = r_lay
	r_lay.add_theme_constant_override("separation", 4)
	left_body.add_child(r_lay)
	r_lay.add_child(_tag_lbl("Layers:"))

	btn_flora = _make_btn("Flora", "Show / hide streamed flora & floor", true)
	btn_flora.button_pressed = true
	btn_flora.toggled.connect(func(on: bool):
		if not _syncing:
			layer_toggled.emit("flora", on)
	)
	r_lay.add_child(btn_flora)

	btn_builds = _make_btn("Buildings", "Show / hide settlement buildings, camps, bridges & arcology", true)
	btn_builds.button_pressed = true
	btn_builds.toggled.connect(func(on: bool):
		if not _syncing:
			layer_toggled.emit("buildings", on)
	)
	r_lay.add_child(btn_builds)

	btn_cutaway = _make_btn("Cutaway (X)", "Peel nearby building roofs & outer walls and reveal all indoor & windowless rooms (X)", true)
	btn_cutaway.button_pressed = OS.get_cmdline_user_args().has("--cutaway")
	btn_cutaway.toggled.connect(func(on: bool):
		if not _syncing:
			layer_toggled.emit("cutaway", on)
	)
	r_lay.add_child(btn_cutaway)

	btn_gi = _make_btn("SDFGI", "Toggle real-time Signed Distance Field Global Illumination", true)
	btn_gi.toggled.connect(func(on: bool):
		if not _syncing:
			gi_toggled.emit(on)
	)
	r_lay.add_child(btn_gi)

	btn_map = _make_btn("Map", "Show / hide the small map (Shift+M). M opens the whole region", true)
	btn_map.button_pressed = true
	btn_map.toggled.connect(func(on: bool):
		if not _syncing:
			set_minimap_open(on)
	)
	r_lay.add_child(btn_map)

	btn_graphics = _make_btn("Graphics (F10)", "Graphics settings: tier, anti-aliasing, dynamic resolution, SDFGI, auto-exposure, render scale, vsync (F10)")
	btn_graphics.pressed.connect(toggle_graphics_menu)
	r_lay.add_child(btn_graphics)

	# Row 5: Sun Clock & Time-of-Day Slider
	var r_clk := HBoxContainer.new()
	r_clk.add_theme_constant_override("separation", 5)
	left_body.add_child(r_clk)

	clock_lbl = _tag_lbl("06:30")
	clock_lbl.custom_minimum_size = Vector2(76, 0)
	clock_lbl.add_theme_color_override("font_color", Color(0.92, 0.84, 0.65))
	r_clk.add_child(clock_lbl)

	hour_slider = HSlider.new()
	hour_slider.min_value = 0.0
	hour_slider.max_value = 24.0
	hour_slider.step = 0.05
	hour_slider.value = 6.5
	hour_slider.focus_mode = Control.FOCUS_NONE
	hour_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hour_slider.custom_minimum_size = Vector2(120, 0)
	hour_slider.tooltip_text = "Drag time of day (00:00 - 24:00)"
	hour_slider.value_changed.connect(func(v: float):
		if not _syncing:
			hour_changed.emit(v)
	)
	r_clk.add_child(hour_slider)

	for rt in [[0.0, "Hold"], [1.0, "1x"], [60.0, "60x"], [300.0, "300x"]]:
		var rb := _make_btn(rt[1], "Clock speed %s" % rt[1], true)
		rb.button_pressed = is_equal_approx(float(rt[0]), 60.0)
		var rv := float(rt[0])
		rb.pressed.connect(func():
			_select_rate_btn(rv)
			clock_rate_selected.emit(rv)
		)
		rate_btns[rv] = rb
		r_clk.add_child(rb)

	var hint := _tag_lbl("Dbl-click: drop Pin | Shift+Dbl-click: walk there | Right/Left drag: look | Mid drag: pan | Wheel: zoom")
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color(0.64, 0.58, 0.46))
	left_body.add_child(hint)

	# ---------------- Top-right Live Coordinates & Telemetry Panel
	right_panel = PanelContainer.new()
	right_panel.name = "CoordsPanel"
	right_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right_panel.position = Vector2(-12, 10)
	right_panel.add_theme_stylebox_override("panel", panel_sb)
	add_child(right_panel)

	var rv_box := VBoxContainer.new()
	rv_box.add_theme_constant_override("separation", 5)
	right_panel.add_child(rv_box)

	var rhdr := HBoxContainer.new()
	rhdr.add_theme_constant_override("separation", 5)
	rv_box.add_child(rhdr)

	var rtitle := Label.new()
	rtitle.text = "COORDINATES & TELEMETRY"
	rtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rtitle.add_theme_font_size_override("font_size", 12)
	rtitle.add_theme_color_override("font_color", Color(0.90, 0.79, 0.52))
	rhdr.add_child(rtitle)

	btn_copy_cam = _make_btn("Copy View", "Copy camera & look coordinates JSON to clipboard (Ctrl+C)")
	btn_copy_cam.pressed.connect(func():
		if btn_copy_cam.get_signal_connection_list("pressed").size() <= 1:
			_copy_camera_to_clipboard()
	)
	rhdr.add_child(btn_copy_cam)

	btn_copy_xz = _make_btn("Copy XZ", "Copy active Pin (or focus) region X, Z metres to clipboard")
	btn_copy_xz.pressed.connect(func():
		if btn_copy_xz.get_signal_connection_list("pressed").size() <= 1:
			_copy_xz_to_clipboard()
	)
	rhdr.add_child(btn_copy_xz)

	btn_fold_right = _make_btn("–", "Collapse / expand coordinates readout")
	btn_fold_right.pressed.connect(func():
		right_body.visible = not right_body.visible
		btn_fold_right.text = "–" if right_body.visible else "+"
	)
	rhdr.add_child(btn_fold_right)

	right_body = VBoxContainer.new()
	rv_box.add_child(right_body)

	coords_lbl = Label.new()
	coords_lbl.custom_minimum_size = Vector2(360, 0)
	coords_lbl.add_theme_font_size_override("font_size", 12)
	coords_lbl.add_theme_color_override("font_color", Color(0.93, 0.90, 0.82))
	right_body.add_child(coords_lbl)

	# ---------------- Bottom-left Inspector / Polygon Readout Card
	detail_panel = PanelContainer.new()
	detail_panel.name = "DetailPanel"
	detail_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	detail_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	detail_panel.position = Vector2(12, -12)
	detail_panel.visible = false
	detail_panel.add_theme_stylebox_override("panel", panel_sb)
	add_child(detail_panel)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 5)
	detail_panel.add_child(dv)

	var dhdr := HBoxContainer.new()
	dhdr.add_theme_constant_override("separation", 6)
	dv.add_child(dhdr)

	detail_title = Label.new()
	detail_title.text = "INSPECTOR"
	detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_title.add_theme_font_size_override("font_size", 12)
	detail_title.add_theme_color_override("font_color", Color(0.62, 0.91, 1.0))
	dhdr.add_child(detail_title)

	btn_copy_detail = _make_btn("Copy Info", "Copy inspected object name, tags & status to clipboard")
	btn_copy_detail.pressed.connect(func():
		if detail_lbl != null and detail_lbl.text != "":
			DisplayServer.clipboard_set(detail_title.text + "\n" + detail_lbl.text)
			flash_copied("Copied Info!")
	)
	dhdr.add_child(btn_copy_detail)

	detail_lbl = Label.new()
	detail_lbl.custom_minimum_size = Vector2(380, 0)
	detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_lbl.add_theme_font_size_override("font_size", 12)
	detail_lbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96))
	dv.add_child(detail_lbl)

	poly_bar = HBoxContainer.new()
	poly_bar.add_theme_constant_override("separation", 5)
	poly_bar.visible = false
	dv.add_child(poly_bar)

	var b_undo := _make_btn("Undo Pt (Z)", "Remove last polygon/measure vertex")
	b_undo.pressed.connect(func(): poly_action.emit("undo"))
	poly_bar.add_child(b_undo)

	var b_clr := _make_btn("Clear Poly", "Clear all polygon/measure vertices")
	b_clr.pressed.connect(func(): poly_action.emit("clear"))
	poly_bar.add_child(b_clr)

	var b_cp := _make_btn("Copy Poly JSON", "Copy [[x, z], ...] polygon coordinates to clipboard")
	b_cp.pressed.connect(func(): poly_action.emit("copy"))
	poly_bar.add_child(b_cp)

	# ---------------- Lower-left Selected Object & NPC Status Window
	status_window = KratorSelectionStatusScript.new()
	selection_status = status_window
	add_child(status_window)

	# ---------------- Bottom-right Minimap dock (core/minimap twin)
	minimap_panel = PanelContainer.new()
	minimap_panel.name = "MinimapPanel"
	minimap_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	minimap_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	minimap_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	minimap_panel.add_theme_stylebox_override("panel", _box_style(Color(0.094, 0.082, 0.059, 0.92), Color(0.44, 0.31, 0.21, 0.85), 6, 6, 6))
	add_child(minimap_panel)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 4)
	minimap_panel.add_child(mv)

	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 3)
	mv.add_child(mh)
	minimap_title = Label.new()
	minimap_title.text = "MAP"
	minimap_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	minimap_title.add_theme_font_size_override("font_size", 11)
	minimap_title.add_theme_color_override("font_color", Color(0.90, 0.79, 0.52))
	mh.add_child(minimap_title)

	btn_map_follow = _make_btn("Follow", "Keep the map centred on the viewer (drag to pan stops following)", true)
	btn_map_follow.button_pressed = true
	btn_map_follow.toggled.connect(func(on: bool):
		if minimap != null:
			minimap.follow_viewer = on
			minimap.queue_redraw()
	)
	mh.add_child(btn_map_follow)
	var b_zo := _make_btn("-", "Zoom out")
	b_zo.pressed.connect(func(): minimap.zoom_by(0.8))
	mh.add_child(b_zo)
	var b_zi := _make_btn("+", "Zoom in (or mouse wheel on the map)")
	b_zi.pressed.connect(func(): minimap.zoom_by(1.25))
	mh.add_child(b_zi)
	var b_zr := _make_btn("1:1", "Reset zoom and pan")
	b_zr.pressed.connect(func():
		minimap.reset_view()
		_syncing = true
		btn_map_follow.button_pressed = minimap.follow_viewer
		_syncing = false
	)
	mh.add_child(b_zr)
	btn_map_size = _make_btn("Large", "Toggle map size 256 / 384 px")
	btn_map_size.pressed.connect(func(): set_minimap_big(not _minimap_big))
	mh.add_child(btn_map_size)
	var b_mx := _make_btn("x", "Close the small map (Shift+M)")
	b_mx.pressed.connect(func(): set_minimap_open(false))
	mh.add_child(b_mx)

	minimap = KratorMinimap.new(256.0)
	minimap.map_clicked.connect(func(xz: Vector2, shift: bool, rec: Dictionary):
		minimap_picked.emit(xz, shift, rec)
	)
	mv.add_child(minimap)

	var mhint := _tag_lbl("Click: go there | Shift+click: walk | Wheel: zoom | Right drag: pan")
	mhint.add_theme_font_size_override("font_size", 9)
	mhint.add_theme_color_override("font_color", Color(0.64, 0.58, 0.46))
	mv.add_child(mhint)
	call_deferred("_place_minimap")

	# ---------------- Graphics settings (krator/settings_menu.gd), closed until its button or F10
	graphics_menu = KratorSettingsMenuScript.new()
	graphics_menu.add_theme_stylebox_override("panel", panel_sb)
	graphics_menu.connect("applied", func(st: Dictionary, sp: Dictionary): graphics_applied.emit(st, sp))
	add_child(graphics_menu)

	# ---------------- Minimized pill when chrome is hidden (H / F1)
	show_pill = _make_btn("UI (H)", "Restore Krator Host UI (H or F1)")
	show_pill.position = Vector2(10, 10)
	show_pill.visible = false
	show_pill.pressed.connect(func(): set_chrome_visible(true))
	add_child(show_pill)

	# ---------------- Floating Cursor Inspector Tooltip
	tooltip_panel = PanelContainer.new()
	tooltip_panel.name = "InspectorTooltip"
	tooltip_panel.visible = false
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_panel.add_theme_stylebox_override("panel", _box_style(Color(0.065, 0.062, 0.052, 0.94), Color(0.52, 0.84, 0.96, 0.92), 5, 9, 6))
	add_child(tooltip_panel)

	tooltip_lbl = Label.new()
	tooltip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_lbl.custom_minimum_size = Vector2(220, 0)
	tooltip_lbl.add_theme_font_size_override("font_size", 11)
	tooltip_lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
	tooltip_panel.add_child(tooltip_lbl)


func _place_minimap() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var vs := vp.get_visible_rect().size
	if minimap_panel != null:
		minimap_panel.reset_size()
		minimap_panel.position = vs - minimap_panel.size - Vector2(12, 12)
	if status_window != null and status_window.has_method("place_bottom_left"):
		status_window.call("place_bottom_left")
	if detail_panel != null:
		detail_panel.reset_size()
		var dsz := detail_panel.get_combined_minimum_size()
		detail_panel.position = Vector2(12.0, maxf(12.0, vs.y - maxf(detail_panel.size.y, dsz.y) - 12.0))


# The host's look spec, environment and camera, so the graphics menu's Apply changes the running scene
# (KratorLook.apply_live on the host's own spec). Unbound, the menu saves and changes the viewport alone
func bind_graphics(spec: Dictionary, env: Environment = null, cam: Camera3D = null) -> void:
	if graphics_menu != null:
		graphics_menu.call("bind", spec, env, cam)


func toggle_graphics_menu() -> void:
	if graphics_menu == null:
		return
	graphics_menu.call("toggle")
	if graphics_menu.visible:
		var vs := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1280, 720)
		graphics_menu.reset_size()
		graphics_menu.position = ((vs - graphics_menu.size) * 0.5).max(Vector2(12, 12))


func set_minimap_open(on: bool) -> void:
	minimap_open = on
	if minimap_panel != null:
		minimap_panel.visible = chrome_visible and on
		call_deferred("_place_minimap")
	if btn_map != null:
		_syncing = true
		btn_map.button_pressed = on
		_syncing = false


func toggle_minimap() -> void:
	set_minimap_open(not minimap_open)


func set_minimap_big(big: bool) -> void:
	_minimap_big = big
	var s := 384.0 if big else 256.0
	minimap.custom_minimum_size = Vector2(s, s)
	minimap.size = Vector2(s, s)
	btn_map_size.text = "Small" if big else "Large"
	minimap.queue_redraw()
	call_deferred("_place_minimap")


func set_chrome_visible(vis: bool) -> void:
	chrome_visible = vis
	left_panel.visible = vis
	right_panel.visible = vis
	var sw_active: bool = status_window != null and bool(status_window.get("has_selection")) and active_tool != "poly"
	detail_panel.visible = vis and (active_tool == "poly" or (active_tool == "inspect" and not sw_active))
	if status_window != null:
		status_window.visible = vis and sw_active
	if tooltip_panel != null and not vis:
		tooltip_panel.visible = false
	if minimap_panel != null:
		minimap_panel.visible = vis and minimap_open
	if graphics_menu != null and not vis:
		graphics_menu.visible = false
	show_pill.visible = not vis


func set_tooltip(text: String, screen_pos: Vector2) -> void:
	if tooltip_panel == null or tooltip_lbl == null:
		return
	if not chrome_visible or text.strip_edges() == "":
		tooltip_panel.visible = false
		return
	tooltip_lbl.text = text
	tooltip_panel.reset_size()
	tooltip_panel.visible = true
	var vp := get_viewport()
	var pos := screen_pos + Vector2(18.0, 18.0)
	if vp != null:
		var vs := vp.get_visible_rect().size
		var sz := tooltip_panel.size
		if pos.x + sz.x > vs.x - 10.0:
			pos.x = maxf(10.0, screen_pos.x - sz.x - 14.0)
		if pos.y + sz.y > vs.y - 10.0:
			pos.y = maxf(10.0, screen_pos.y - sz.y - 14.0)
	tooltip_panel.position = pos


func hide_tooltip() -> void:
	if tooltip_panel != null:
		tooltip_panel.visible = false


# Fly-only scenes (spike.gd, catch_bowl.gd): hide the walker's buttons.
func set_standalone_mode(is_standalone: bool) -> void:
	btn_walk.visible = not is_standalone
	btn_fp.visible = not is_standalone
	btn_ride.visible = not is_standalone
	btn_walk_pin.visible = not is_standalone
	for c in row_cam.get_children():
		if c is Button and c.text == "Drop Ground":
			c.visible = not is_standalone


func sync_standalone_state(title: String, hour_val: float, rate_val: float, gi_on: bool, has_pin: bool) -> void:
	_syncing = true
	title_lbl.text = "KRATOR HOST — %s" % title.to_upper()
	btn_gi.button_pressed = gi_on
	btn_fly_pin.disabled = not has_pin
	btn_walk_pin.disabled = not has_pin
	btn_clr_pin.disabled = not has_pin
	var hr := fposmod(hour_val, 24.0)
	if not hour_slider.has_focus():
		hour_slider.value = hr
	clock_lbl.text = "%02d:%02d" % [int(hr), int(fmod(hr * 60.0, 60.0))]
	_current_rate = rate_val
	if rate_val > 0.0:
		_saved_clock_rate = rate_val
	_select_rate_btn(rate_val)
	_syncing = false


func show_selection_status(data: Dictionary) -> void:
	if status_window != null and status_window.has_method("show_status"):
		status_window.call("show_status", data, chrome_visible)
		call_deferred("_place_minimap")


static func format_standalone_coords(cam: Camera3D, ground_y: float, pin_pos: Variant, extra_line := "") -> String:
	var p := cam.global_position
	var f := -cam.global_transform.basis.z
	var yaw_deg := fposmod(rad_to_deg(atan2(f.x, -f.z)), 360.0)
	var pitch_deg := rad_to_deg(asin(clampf(f.y, -1.0, 1.0)))
	var lines := PackedStringArray()
	lines.append("Cam:    x %8.1f   y %7.1f   z %8.1f  (AGL %s m)" % [p.x, p.y, p.z, "%.1f" % (p.y - ground_y) if is_finite(ground_y) else "?"])
	lines.append("Look:   heading %5.1f°   pitch %+5.1f°" % [yaw_deg, pitch_deg])
	lines.append("Ground: %s m" % ("%.1f" % ground_y if is_finite(ground_y) else "?"))
	if pin_pos is Vector3:
		var pv: Vector3 = pin_pos
		lines.append("Pin:    x %8.1f   y %7.1f   z %8.1f  (%.0f m away)" % [pv.x, pv.y, pv.z, p.distance_to(pv)])
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	lines.append("Perf:   %d FPS | %d draws | %.2fM tris" % [Engine.get_frames_per_second(), draws, float(prims) / 1000000.0])
	if extra_line != "":
		lines.append(extra_line)
	return "\n".join(lines)


func _set_tool_ui(t: String, emit_sig := true) -> void:
	active_tool = t
	_syncing = true
	btn_pin_mode.button_pressed = (t == "pin")
	btn_inspect.button_pressed = (t == "inspect")
	btn_poly.button_pressed = (t == "poly")
	_syncing = false
	poly_bar.visible = (t == "poly")
	var sw_on: bool = status_window != null and bool(status_window.get("has_selection")) and t != "poly"
	detail_panel.visible = chrome_visible and (t == "poly" or (t == "inspect" and not sw_on))
	if status_window != null:
		status_window.visible = chrome_visible and sw_on
	if t != "inspect":
		hide_tooltip()
	if t == "inspect":
		detail_title.text = "OBJECT & RECORD INSPECTOR (hover or click)"
	elif t == "poly":
		detail_title.text = "POLYGON & DISTANCE MEASURE (click points)"
	if emit_sig:
		tool_changed.emit(t)


func set_active_tool(t: String) -> void:
	_set_tool_ui(t, false)


func set_detail_text(title: String, body: String, show_poly_btns := false) -> void:
	detail_title.text = title
	detail_lbl.text = body
	poly_bar.visible = show_poly_btns
	detail_panel.visible = chrome_visible and body != ""


func flash_copied(msg := "Copied!") -> void:
	btn_copy_cam.text = msg
	_copy_flash = 1.4


func _select_speed_btn(mult_val: float) -> void:
	_syncing = true
	for k in speed_btns:
		(speed_btns[k] as Button).button_pressed = is_equal_approx(float(k), mult_val)
	_syncing = false


func _select_rate_btn(rv: float) -> void:
	_syncing = true
	for k in rate_btns:
		(rate_btns[k] as Button).button_pressed = is_equal_approx(float(k), rv)
	_syncing = false


func populate_cases(current_index_path: String) -> void:
	cases.clear()
	case_opt.clear()
	var d := DirAccess.open("res://data")
	var names := PackedStringArray()
	if d != null:
		d.list_dir_begin()
		var nm := d.get_next()
		while nm != "":
			if d.current_is_dir() and not nm.begins_with("."):
				var ip := "res://data/%s/index.json" % nm
				if FileAccess.file_exists(ip):
					names.append(nm)
			nm = d.get_next()
		d.list_dir_end()
	names.sort()
	if current_index_path != "" and FileAccess.file_exists(current_index_path):
		var found := false
		for nm in names:
			if ("res://data/%s/index.json" % nm) == current_index_path:
				found = true
				break
		if not found:
			cases.append({"label": current_index_path.get_base_dir().get_file(), "path": current_index_path})
	for nm in names:
		cases.append({"label": nm, "path": "res://data/%s/index.json" % nm})
	_syncing = true
	var sel := 0
	for i in cases.size():
		case_opt.add_item(str(cases[i]["label"]), i)
		if str(cases[i]["path"]) == current_index_path:
			sel = i
	if cases.size() > 0:
		case_opt.select(sel)
	case_opt.visible = cases.size() > 1
	_syncing = false


func _on_case_idx(idx: int) -> void:
	if _syncing or idx < 0 or idx >= cases.size():
		return
	case_selected.emit(str(cases[idx]["path"]))


# A host without index.json cases (spike.gd): its own [{label, path}] list; `path` is what case_selected carries.
func set_custom_cases(list: Array, current_path: String) -> void:
	cases = list.duplicate()
	_syncing = true
	case_opt.clear()
	var sel := 0
	for i in cases.size():
		case_opt.add_item(str(cases[i]["label"]), i)
		if str(cases[i]["path"]) == current_path:
			sel = i
	if cases.size() > 0:
		case_opt.select(sel)
	case_opt.visible = cases.size() > 1
	_syncing = false


# A host's own views: [{label, eye: Vector3, target: Vector3}]; poi_selected carries the chosen one.
func set_custom_pois(list: Array) -> void:
	pois = list.duplicate()
	_syncing = true
	poi_opt.clear()
	poi_opt.add_item("— Select View (%d) —" % pois.size(), 0)
	for i in pois.size():
		poi_opt.add_item(str(pois[i]["label"]), i + 1)
	poi_opt.select(0)
	_syncing = false


static func _pretty_id(raw: String) -> String:
	var tail := raw.split("/")[-1].replace("-", " ").replace("_", " ")
	var parts := tail.split(" ", false)
	var out := PackedStringArray()
	for p in parts:
		out.append(p.substr(0, 1).to_upper() + p.substr(1))
	return " ".join(out) if not out.is_empty() else raw


static func build_pois(stream: KratorWorldStream, pin_reg = null) -> Array:
	var list: Array = []
	if stream == null or stream.index.is_empty():
		return list
	var I: Dictionary = stream.index
	var pls: Array = I.get("places", [])

	# 1. Region Aerial Overview
	var bx0 := INF
	var bz0 := INF
	var bx1 := -INF
	var bz1 := -INF
	for p in pls:
		if p.get("box") is Array:
			var b: Array = p["box"]
			bx0 = minf(bx0, float(b[0])); bz0 = minf(bz0, float(b[1]))
			bx1 = maxf(bx1, float(b[2])); bz1 = maxf(bz1, float(b[3]))
	if not is_finite(bx0):
		for c in I.get("chunk", {}).get("list", []):
			var cb: Array = c["box"]
			bx0 = minf(bx0, float(cb[0])); bz0 = minf(bz0, float(cb[1]))
			bx1 = maxf(bx1, float(cb[2])); bz1 = maxf(bz1, float(cb[3]))
	if is_finite(bx0):
		var cx := 0.5 * (bx0 + bx1)
		var cz := 0.5 * (bz0 + bz1)
		var span := clampf(maxf(bx1 - bx0, bz1 - bz0) * 0.45, 900.0, 9500.0)
		if stream.covering(cx, cz) == "" and not pls.is_empty() and pls[0].get("pin") is Array:
			cx = float(pls[0]["pin"][0])
			cz = float(pls[0]["pin"][1])
			var pb0: Array = pls[0].get("box", [cx - 1200.0, cz - 1200.0, cx + 1200.0, cz + 1200.0])
			span = clampf(maxf(float(pb0[2]) - float(pb0[0]), float(pb0[3]) - float(pb0[1])) * 1.4, 1800.0, 6500.0)
		var ch := stream.height_at(cx, cz)
		var grounded0 := is_finite(ch)
		var base_y := ch if grounded0 else 0.0
		list.append({
			"label": "[Overview] %s Region" % _pretty_id(str(I.get("region", "World"))),
			"kind": "overview",
			"eye": Vector3(cx + span * 0.45, base_y + span * 0.48, cz + span * 0.72),
			"target": Vector3(cx, base_y + 20.0, cz),
			"rel_eye_y": span * 0.48,
			"rel_target_y": 20.0,
			"grounded": grounded0,
			"walk": false
		})

	# 2. Primary Route Start
	if I.get("route") is Dictionary and I["route"].has("link"):
		var rlink := stream.road(str(I["route"]["link"]))
		var rpts: Array = rlink.get("pts", [])
		if rpts.size() > 0:
			var first_pt: Array = rpts[-1] if rlink.get("from") != I["route"].get("from") else rpts[0]
			var rx := float(first_pt[0])
			var rz := float(first_pt[1])
			var rgh := stream.height_at(rx, rz)
			var ry := float(first_pt[2]) if first_pt.size() >= 3 else (rgh if is_finite(rgh) else 0.0)
			list.append({
				"label": "[Route] Start (%s km)" % str(I["route"].get("km", "?")),
				"kind": "route",
				"eye": Vector3(rx, ry + 2.0, rz + 8.0),
				"target": Vector3(rx, ry, rz),
				"rel_eye_y": 2.0,
				"rel_target_y": 0.0,
				"grounded": first_pt.size() >= 3 or is_finite(rgh),
				"walk": true
			})

	# 3. Every Place (Overlook & Walk views, Strongbow Arcology + Oidong Great Cataract, Longsong Monastery, and inner Villages)
	var seen_pts: Array = []
	for p in pls:
		var pid := str(p.get("id", ""))
		var pname := str(p.get("name", pid))
		var pin: Array = p.get("pin", [0.0, 0.0])
		var px := float(pin[0])
		var pz := float(pin[1])
		var py_raw := stream.height_at(px, pz)
		var py_ok := is_finite(py_raw)
		var py := py_raw if py_ok else 0.0
		var pbox: Array = p.get("box", [px - 800.0, pz - 800.0, px + 800.0, pz + 800.0])
		var pspan := maxf(float(pbox[2]) - float(pbox[0]), float(pbox[3]) - float(pbox[1]))
		var dist := clampf(pspan * 0.26, 260.0, 720.0)
		if p.get("arcology") is Dictionary:
			var arc_at: Array = p["arcology"]["at"]
			var ax := float(arc_at[0])
			var ay := float(arc_at[1])
			var az := float(arc_at[2])
			list.append({
				"label": "[Arcology] %s Overlook" % pname,
				"kind": "arcology",
				"eye": Vector3(ax - 1550.0, ay - 80.0, az + 420.0),
				"target": Vector3(ax + 40.0, ay - 260.0, az),
				"grounded": true,
				"walk": false
			})
			list.append({
				"label": "[Arcology] %s Canyon Floor" % pname,
				"kind": "arcology",
				"eye": Vector3(ax - 1150.0, ay - 460.0, az - 180.0),
				"target": Vector3(ax + 40.0, ay - 220.0, az),
				"grounded": true,
				"walk": false
			})
			list.append({
				"label": "[Walk] %s Plateau" % pname,
				"kind": "place_walk",
				"eye": Vector3(ax + 132.0, ay + 3.0, az),
				"target": Vector3(ax + 120.0, ay, az),
				"grounded": true,
				"walk": true
			})
			if float(pbox[3]) >= -71000.0:
				list.append({
					"label": "[Cataract] Oidong Great Falls Overlook",
					"kind": "cataract",
					"eye": Vector3(-610620.0, 760.0, -71950.0),
					"target": Vector3(-610010.0, 520.0, -71610.0),
					"grounded": true,
					"walk": false
				})
				list.append({
					"label": "[Cataract] Canyon Plunge Pool",
					"kind": "cataract",
					"eye": Vector3(-610460.0, 225.0, -71770.0),
					"target": Vector3(-610130.0, 210.0, -71650.0),
					"grounded": true,
					"walk": false
				})
				list.append({
					"label": "[Walk] Oidong Falls Rim",
					"kind": "place_walk",
					"eye": Vector3(-609880.0, 1335.0, -71470.0),
					"target": Vector3(-609910.0, 1326.0, -71515.0),
					"grounded": true,
					"walk": true
				})
		else:
			var hpois: Array = p.get("hamlet_pois", [])
			var on_pin := false
			for hp in hpois:
				if hp is Dictionary and Vector2(float(hp.get("x", px)), float(hp.get("z", pz))).distance_to(Vector2(px, pz)) < 250.0:
					on_pin = true
					break
			if p.get("monastery") is Dictionary:
				var M: Dictionary = p["monastery"]
				var mat: Array = M.get("at", [px, py, pz])
				var m_orig := Vector3(float(mat[0]), float(mat[1]), float(mat[2]))
				var m_rot := Basis(Vector3.UP, float(M.get("ry", 0.0)))
				var gate_w := m_orig + m_rot * Vector3(0.0, 0.0, -218.0)
				var bridge_w := m_orig + m_rot * Vector3(0.0, 0.0, -274.0)
				list.append({
					"label": "[Overlook] %s (%s)" % [pname, pid],
					"kind": "place_overlook",
					"eye": m_orig + m_rot * Vector3(-95.0, 128.0, -470.0),
					"target": m_orig + m_rot * Vector3(0.0, 18.0, 55.0),
					"grounded": true,
					"walk": false
				})
				list.append({
					"label": "[Walk] %s — The Great Gate (Front Entrance)" % pname,
					"kind": "place_walk",
					"eye": gate_w + m_rot * Vector3(0.0, 3.2, -16.0),
					"target": m_orig + m_rot * Vector3(0.0, 2.0, -196.0),
					"grounded": true,
					"walk": true
				})
				list.append({
					"label": "[Walk] %s — Causeway Foot (South Bank)" % pname,
					"kind": "place_walk",
					"eye": bridge_w + m_rot * Vector3(0.0, 3.2, -14.0),
					"target": gate_w,
					"grounded": true,
					"walk": true
				})
				for mv in M.get("views", []):
					if not (mv is Dictionary):
						continue
					var ev: Array = mv.get("eye", [])
					var tv: Array = mv.get("target", [])
					if ev.size() < 3 or tv.size() < 3:
						continue
					var vkind := str(mv.get("kind", "interior"))
					var vtag := "Vault" if vkind == "vault" else ("Monastery" if vkind == "monastery_ext" else "Interior")
					list.append({
						"label": "[%s] %s" % [vtag, str(mv.get("label", vtag))],
						"kind": vkind,
						"eye": m_orig + m_rot * Vector3(float(ev[0]), float(ev[1]), float(ev[2])),
						"target": m_orig + m_rot * Vector3(float(tv[0]), float(tv[1]), float(tv[2])),
						"grounded": true,
						"exact": true,
						"walk": false
					})
			elif not hpois.is_empty() and not on_pin:
				var h0: Dictionary = hpois[0]
				var hx := float(h0.get("x", px))
				var hz := float(h0.get("z", pz))
				var hy_raw := stream.height_at(hx, hz)
				var hy_ok := is_finite(hy_raw)
				var hy := hy_raw if hy_ok else py
				list.append({
					"label": "[Overlook] %s (%s)" % [pname, pid],
					"kind": "place_overlook",
					"eye": Vector3(hx - 430.0, hy + 215.0, hz - 540.0),
					"target": Vector3(hx - 40.0, hy + 10.0, hz),
					"rel_eye_y": 215.0,
					"rel_target_y": 10.0,
					"grounded": hy_ok or py_ok,
					"walk": false
				})
				list.append({
					"label": "[Walk] %s — %s" % [pname, str(h0.get("name", pid))],
					"kind": "place_walk",
					"eye": Vector3(hx, hy + 2.0, hz + 10.0),
					"target": Vector3(hx, hy, hz),
					"rel_eye_y": 2.0,
					"rel_target_y": 0.0,
					"grounded": hy_ok or py_ok,
					"walk": true
				})
			else:
				list.append({
					"label": "[Overlook] %s (%s)" % [pname, pid],
					"kind": "place_overlook",
					"eye": Vector3(px + dist * 0.48, py + dist * 0.42, pz + dist * 0.68),
					"target": Vector3(px, py + 12.0, pz),
					"rel_eye_y": dist * 0.42,
					"rel_target_y": 12.0,
					"grounded": py_ok,
					"walk": false
				})
				list.append({
					"label": "[Walk] %s (%s)" % [pname, pid],
					"kind": "place_walk",
					"eye": Vector3(px, py + 2.0, pz + 9.0),
					"target": Vector3(px, py, pz),
					"rel_eye_y": 2.0,
					"rel_target_y": 0.0,
					"grounded": py_ok,
					"walk": true
				})
			for hp in hpois:
				if not (hp is Dictionary):
					continue
				var vx := float(hp.get("x", px))
				var vz := float(hp.get("z", pz))
				seen_pts.append(Vector2(vx, vz))
				if on_pin and Vector2(vx, vz).distance_to(Vector2(px, pz)) < 80.0:
					continue
				var vy_raw := stream.height_at(vx, vz)
				var vy_ok := is_finite(vy_raw)
				var vy := vy_raw if vy_ok else py
				var focus_str := str(hp.get("focus", "village"))
				var vtag := "Monastery" if focus_str == "monastery" else "Village"
				var vname := str(hp.get("name", hp.get("id", vtag)))
				list.append({
					"label": "[%s] %s" % [vtag, vname],
					"kind": "village",
					"eye": Vector3(vx + 165.0, vy + 105.0, vz + 215.0),
					"target": Vector3(vx, vy + 8.0, vz),
					"rel_eye_y": 105.0,
					"rel_target_y": 8.0,
					"grounded": vy_ok or py_ok,
					"walk": false
				})

	# 4. Streamed Outlying Villages (all 17 Oidong & High Rift villages outside 1:1 place boxes)
	if stream.stream_villages != null:
		for v_raw in stream.stream_villages.villages_only:
			var vd: Dictionary = v_raw
			if bool(vd.get("in_place", false)):
				continue
			var vx := float(vd.get("x", 0.0))
			var vz := float(vd.get("z", 0.0))
			var end_pt: Array = vd.get("end", [vx, vz])
			var ex := float(end_pt[0]) if end_pt.size() >= 2 else vx
			var ez := float(end_pt[1]) if end_pt.size() >= 2 else vz
			seen_pts.append(Vector2(vx, vz))
			seen_pts.append(Vector2(ex, ez))
			var vy_raw := stream.height_at(vx, vz)
			var vy_ok := is_finite(vy_raw)
			var vy := vy_raw if vy_ok else 0.0
			var approach := Vector2(ex - vx, ez - vz)
			if approach.length() < 8.0:
				approach = Vector2(0.55, 0.83)
			else:
				approach = approach.normalized()
			var vname := str(vd.get("name", vd.get("id", "Village")))
			var focus_s := str(vd.get("focus", "farming"))
			var tag_v := "Camp" if focus_s == "mine" else "Village"
			list.append({
				"label": "[%s] %s" % [tag_v, vname],
				"kind": "village",
				"eye": Vector3(vx + approach.x * 135.0, vy + 46.0, vz + approach.y * 135.0),
				"target": Vector3(vx, vy + 6.0, vz),
				"rel_eye_y": 46.0,
				"rel_target_y": 6.0,
				"grounded": vy_ok,
				"walk": false
			})

	# 5. Camp & Village POIs from roads (e.g. all 9 Beast-Rider camps in Pinnacle)
	for rd in I.get("roads", []):
		var rkind := str(rd.get("kind", ""))
		if not (rkind in ["camp", "village", "hamlet"]):
			continue
		var pts: Array = rd.get("pts", [])
		if pts.is_empty():
			continue
		var p0: Array = pts[0]
		var cx := float(p0[0])
		var cz := float(p0[1])
		var dup := false
		for sp in seen_pts:
			if Vector2(cx, cz).distance_to(sp as Vector2) < 120.0:
				dup = true
				break
		if dup or seen_pts.size() >= 18:
			continue
		seen_pts.append(Vector2(cx, cz))
		var cy_raw := stream.height_at(cx, cz)
		var cy_ok := p0.size() >= 3 or is_finite(cy_raw)
		var cy := float(p0[2]) if p0.size() >= 3 else (cy_raw if is_finite(cy_raw) else 0.0)
		var tag := "Camp" if rkind == "camp" else "Village"
		var raw_nm := str(rd.get("from", rd.get("id", tag)))
		var nice_nm := _pretty_id(raw_nm)
		var look_x := float(pts[mini(1, pts.size() - 1)][0])
		var look_z := float(pts[mini(1, pts.size() - 1)][1])
		var dir2 := Vector2(look_x - cx, look_z - cz)
		if dir2.length() < 1.0:
			dir2 = Vector2(0.0, -1.0)
		else:
			dir2 = dir2.normalized()
		list.append({
			"label": "[%s] %s" % [tag, nice_nm],
			"kind": rkind,
			"eye": Vector3(cx - dir2.x * 12.0, cy + 3.0, cz - dir2.y * 12.0),
			"target": Vector3(cx, cy, cz),
			"rel_eye_y": 3.0,
			"rel_target_y": 0.0,
			"grounded": cy_ok,
			"walk": true
		})

	# 5. Active Pin (when placed)
	if pin_reg is Vector3:
		var pv: Vector3 = pin_reg
		list.append({
			"label": "[Pin] Cursor Pin (%.0f, %.0f)" % [pv.x, pv.z],
			"kind": "pin",
			"eye": pv + Vector3(0.0, 38.0, 68.0),
			"target": pv,
			"grounded": true,
			"walk": false
		})
	return list


# Streams chunks/places around a POI, anchors ungrounded heights once loaded, and lifts overlook cameras over intervening ridges
static func resolve_poi(stream: KratorWorldStream, poi: Dictionary, load_r := 20000.0, keep_r := 28000.0) -> Dictionary:
	var out := poi.duplicate()
	if stream == null or out.is_empty():
		return out
	var eye: Vector3 = out["eye"]
	var target: Vector3 = out["target"]
	var as_walk := bool(out.get("walk", false))
	var focus := target if as_walk else eye
	var was := stream.threaded
	stream.threaded = false
	if absf(focus.x - float(stream.origin[0])) > KratorWorldStream.REBASE or absf(focus.z - float(stream.origin[2])) > KratorWorldStream.REBASE:
		stream.rebase(focus.x, focus.z)
	stream.update(Vector2(focus.x, focus.z), load_r, keep_r)
	if stream.covering(target.x, target.z) == "":
		stream.update(Vector2(target.x, target.z), load_r, keep_r)
	stream.threaded = was

	if bool(out.get("exact", false)) or str(out.get("kind", "")) in ["interior", "vault"]:
		out["eye"] = eye
		out["target"] = target
		return out

	var gh_t := stream.height_at(target.x, target.z)
	if not bool(out.get("grounded", true)) and is_finite(gh_t):
		target.y = gh_t + float(out.get("rel_target_y", 0.0))
		eye.y = gh_t + float(out.get("rel_eye_y", 20.0))
		out["grounded"] = true
	elif as_walk and is_finite(gh_t):
		target.y = gh_t
		eye.y = maxf(eye.y, gh_t + 2.0)
	if as_walk:
		var gh_ew := stream.height_at(eye.x, eye.z)
		if is_finite(gh_ew):
			eye.y = maxf(eye.y, gh_ew + 2.0)

	if not as_walk:
		var gh_e := stream.height_at(eye.x, eye.z)
		var base_eye_y := eye.y
		if is_finite(gh_e):
			eye.y = maxf(eye.y, gh_e + 12.0)
		var need_y := eye.y
		for s in range(1, 16):
			var t := float(s) / 16.0
			if t > 0.88:
				break
			var sx := lerpf(eye.x, target.x, t)
			var sz := lerpf(eye.z, target.z, t)
			var sh := stream.height_at(sx, sz)
			if is_finite(sh):
				var clear_y := (sh + 8.0 - target.y * t) / maxf(1.0 - t, 0.12)
				need_y = maxf(need_y, clear_y)
		eye.y = minf(need_y, base_eye_y + 2600.0)

	out["eye"] = eye
	out["target"] = target
	return out


func refresh_pois(stream: KratorWorldStream, pin_reg = null) -> void:
	pois = build_pois(stream, pin_reg)
	_syncing = true
	poi_opt.clear()
	poi_opt.add_item("— Select Point of Interest (%d) —" % pois.size(), 0)
	for i in pois.size():
		poi_opt.add_item(str(pois[i]["label"]), i + 1)
	poi_opt.select(0)
	_syncing = false


func _on_poi_idx(item_idx: int) -> void:
	if _syncing or item_idx <= 0 or item_idx - 1 >= pois.size():
		return
	poi_selected.emit(pois[item_idx - 1])


func _step_poi(delta_idx: int) -> void:
	if pois.is_empty():
		return
	var cur := poi_opt.selected - 1
	var nxt := posmod((0 if cur < 0 else cur + delta_idx), pois.size())
	_syncing = true
	poi_opt.select(nxt + 1)
	_syncing = false
	poi_selected.emit(pois[nxt])


func sync_state(W: KratorWorldWalk, region_name: String, minute: float, rate: float, gi_on: bool, has_pin: bool) -> void:
	_syncing = true
	title_lbl.text = "KRATOR HOST — %s" % region_name.to_upper()
	btn_walk.button_pressed = W.walk_mode
	btn_walk.text = "Walk (F)" if W.walk_mode else "Free Fly (F)"
	btn_fp.disabled = not W.walk_mode
	btn_fp.button_pressed = W.first_person
	btn_fp.text = "1st Person (V)" if W.first_person else "3rd Person (V)"
	btn_ride.button_pressed = W.driving
	btn_gi.button_pressed = gi_on
	btn_fly_pin.disabled = not has_pin
	btn_walk_pin.disabled = not has_pin
	btn_clr_pin.disabled = not has_pin
	var hr := fmod(minute, 1440.0) / 60.0
	if not hour_slider.has_focus():
		hour_slider.value = hr
	clock_lbl.text = "D%d %02d:%02d" % [int(minute / 1440.0) + 1, int(hr), int(fmod(minute, 60.0))]
	_select_rate_btn(rate)
	_syncing = false


static func format_coords(W: KratorWorldWalk, indoors: bool, pin_reg: Variant, carts_shown: int) -> String:
	var cr := W.cam_region()
	var lk := W.look_region(50.0)
	var wxz := W.region_xz()
	var focus := W.focus_region_xz()
	var gh := W.stream.height_at(focus.x, focus.y)
	var agl := cr.y - gh if is_finite(gh) else NAN
	var plc := W.stream.place_covering(focus.x, focus.y)
	var src_tag := "8m place:%s" % plc if plc != "" else ("64m %s" % W.stream.covering(focus.x, focus.y) if W.stream.covering(focus.x, focus.y) != "" else "unloaded")
	var mode_str := ("ROAD AUTOPILOT" if W.driving else ("WALK 1st" if W.first_person else "WALK 3rd")) if W.walk_mode else ("FREE FLY (%.0f m/s)" % W.fly_speed_mps())
	if indoors:
		mode_str += "  [INDOORS]"
	var yaw_deg := fposmod(rad_to_deg(W._yaw), 360.0)
	var pitch_deg := rad_to_deg(W._pitch)
	var lines := PackedStringArray()
	lines.append("Mode:   %s" % mode_str)
	lines.append("Cam:    x %8.1f   y %7.1f   z %8.1f  (AGL %s m)" % [cr.x, cr.y, cr.z, "%.1f" % agl if is_finite(agl) else "?"])
	lines.append("Look:   yaw %5.1f°   pitch %+5.1f°   -> [%.0f, %.0f, %.0f]" % [yaw_deg, pitch_deg, lk.x, lk.y, lk.z])
	lines.append("Ground: %s m (%s)   feet %.1f m" % ["%.1f" % gh if is_finite(gh) else "?", src_tag, W.feet_y()])
	if pin_reg is Vector3:
		var pv: Vector3 = pin_reg
		lines.append("Pin:    x %8.1f   y %7.1f   z %8.1f  (%.0f m away)" % [pv.x, pv.y, pv.z, cr.distance_to(pv)])
	else:
		lines.append("Walker: x %8.1f   z %8.1f   (double-click to Pin)" % [wxz.x, wxz.y])
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var open_pl := ", ".join(PackedStringArray(W.stream.places_open.keys()))
	if open_pl == "":
		open_pl = "none"
	var traf := " | carts %d" % carts_shown if carts_shown > 0 else ""
	lines.append("Perf:   %d FPS | %d draws | %.2fM tris | chunks %d | places %s | reb %d%s" % [
		Engine.get_frames_per_second(), draws, float(prims) / 1000000.0,
		W.stream.chunks.size(), open_pl, W.stream.rebases, traf])
	return "\n".join(lines)


# ---------------------------------------------------------------------------
# Standardized Capabilities, Clipboard Export, `Shortcuts ▾` Dropdown & Universal Hotkeys
# ---------------------------------------------------------------------------
func _finalize_capabilities() -> void:
	if case_opt != null and cases.size() <= 1:
		case_opt.visible = false
	if row_tool != null and get_signal_connection_list("tool_changed").is_empty():
		row_tool.visible = false
	if minimap != null:
		var mm_has_data: bool = minimap.relief_tex != null or minimap.relief_img != null or not minimap.records.is_empty()
		if not mm_has_data and get_signal_connection_list("minimap_picked").is_empty():
			if btn_map != null:
				btn_map.visible = false
			set_minimap_open(false)
	_rebuild_shortcuts_popup()


func register_shortcut(
	id: String,
	section: String,
	label: String,
	key_text: String,
	keycode: Key = KEY_NONE,
	callback: Callable = Callable(),
	shift: bool = false,
	handle_key: bool = true
) -> void:
	var rec := {
		"id": id,
		"section": section,
		"label": label,
		"key_text": key_text,
		"keycode": int(keycode),
		"callback": callback,
		"shift": shift,
		"handle_key": handle_key,
	}
	for i: int in range(_registered_shortcuts.size()):
		if str(_registered_shortcuts[i].get("id", "")) == id:
			_registered_shortcuts[i] = rec
			_rebuild_shortcuts_popup()
			return
	_registered_shortcuts.append(rec)
	_rebuild_shortcuts_popup()


func _has_registered_key(keycode: Key, shift: bool) -> bool:
	for sc: Dictionary in _registered_shortcuts:
		if int(sc.get("keycode", KEY_NONE)) == int(keycode) and bool(sc.get("shift", false)) == shift:
			return true
	return false


func open_shortcuts_menu() -> void:
	if btn_shortcuts == null:
		return
	_rebuild_shortcuts_popup()
	btn_shortcuts.show_popup()


func trigger_shortcut_by_id(id: String) -> bool:
	_rebuild_shortcuts_popup()
	for pid: Variant in _popup_id_to_cb.keys():
		var ent: Dictionary = _popup_id_to_cb[pid] as Dictionary
		if str(ent.get("id", "")) == id:
			var cb: Callable = ent.get("cb", Callable()) as Callable
			if cb.is_valid():
				cb.call()
				return true
	return false


func _on_shortcut_popup_id(item_id: int) -> void:
	if _popup_id_to_cb.has(item_id):
		var ent: Dictionary = _popup_id_to_cb[item_id] as Dictionary
		var cb: Callable = ent.get("cb", Callable()) as Callable
		if cb.is_valid():
			cb.call()


func _add_popup_entry(pop: PopupMenu, next_id: int, id: String, label: String, key_text: String, cb: Callable, enabled := true) -> int:
	var txt := "%s   [%s]" % [label, key_text] if key_text != "" else label
	pop.add_item(txt, next_id)
	var idx := pop.get_item_index(next_id)
	pop.set_item_disabled(idx, not enabled or not cb.is_valid())
	if enabled and cb.is_valid():
		_popup_id_to_cb[next_id] = {"id": id, "cb": cb}
	return next_id + 1


func _rebuild_shortcuts_popup() -> void:
	if btn_shortcuts == null:
		return
	var pop := btn_shortcuts.get_popup()
	pop.clear()
	_popup_id_to_cb.clear()
	var nid := 100

	# 1. Camera & Navigation
	pop.add_separator("CAMERA & NAVIGATION")
	nid = _add_popup_entry(pop, nid, "info_move", "Move / Strafe · Jump / Fly Up-Down · Sprint", "WASD · Space/E/Q · Shift", Callable(), false)
	if btn_walk != null and btn_walk.visible and not get_signal_connection_list("walk_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "walk_toggle", "Toggle Walk / Free-Fly Camera", "F", func() -> void:
			var nw := not btn_walk.button_pressed
			_syncing = true; btn_walk.button_pressed = nw; _syncing = false
			walk_toggled.emit(nw)
		)
	if btn_fp != null and btn_fp.visible and not get_signal_connection_list("first_person_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "fp_toggle", "Toggle 1st / 3rd Person View", "V", func() -> void:
			if btn_fp.disabled:
				return
			var nfp := not btn_fp.button_pressed
			_syncing = true; btn_fp.button_pressed = nfp; _syncing = false
			first_person_toggled.emit(nfp)
		, not btn_fp.disabled)
	if btn_walk != null and btn_walk.visible and not get_signal_connection_list("ground_requested").is_empty():
		nid = _add_popup_entry(pop, nid, "drop_ground", "Drop Walker to Ground", "Shift+G", func() -> void:
			ground_requested.emit()
		)
	if btn_ride != null and btn_ride.visible and not get_signal_connection_list("ride_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "ride_road", "Toggle Road Autopilot", "R", func() -> void:
			_syncing = true; btn_ride.button_pressed = not btn_ride.button_pressed; _syncing = false
			ride_toggled.emit()
		)
	if not pois.is_empty():
		nid = _add_popup_entry(pop, nid, "poi_prev", "Previous Point of Interest", "< / ,", func() -> void: _step_poi(-1))
		nid = _add_popup_entry(pop, nid, "poi_next", "Next Point of Interest", "> / .", func() -> void: _step_poi(1))
	if not get_signal_connection_list("speed_selected").is_empty():
		nid = _add_popup_entry(pop, nid, "cycle_speed", "Cycle Movement Speed (0.5x–4x)", "1–4", func() -> void:
			var order := [0.5, 1.0, 2.0, 4.0]
			var cur_i := 1
			for oi: int in range(order.size()):
				var b_sp := speed_btns.get(order[oi]) as Button
				if b_sp != null and b_sp.button_pressed:
					cur_i = oi
					break
			var nm := float(order[(cur_i + 1) % order.size()])
			_select_speed_btn(nm)
			speed_selected.emit(nm)
		)
	for sc_cam: Dictionary in _registered_shortcuts:
		if str(sc_cam.get("section", "")) == "Camera & Navigation":
			nid = _add_popup_entry(pop, nid, str(sc_cam["id"]), str(sc_cam["label"]), str(sc_cam["key_text"]), sc_cam["callback"] as Callable)

	# 2. Settlement & Simulation (scene-specific + Party/Dev Mode F9)
	var gm := KGameMode.of(self)
	var has_sim_sec := (gm != null)
	for sc_chk: Dictionary in _registered_shortcuts:
		if str(sc_chk.get("section", "")) == "Settlement & Simulation":
			has_sim_sec = true
			break
	if has_sim_sec:
		pop.add_separator("SETTLEMENT & SIMULATION")
		for sc_sim: Dictionary in _registered_shortcuts:
			if str(sc_sim.get("section", "")) == "Settlement & Simulation":
				nid = _add_popup_entry(pop, nid, str(sc_sim["id"]), str(sc_sim["label"]), str(sc_sim["key_text"]), sc_sim["callback"] as Callable)
		if gm != null and not _has_registered_key(KEY_F9, false):
			nid = _add_popup_entry(pop, nid, "game_mode_f9", "Toggle Party / Dev Mode", "F9", func() -> void:
				var g := KGameMode.of(self)
				if g != null:
					g.toggle()
			)

	# 3. Cursor & Inspection
	if row_tool != null and row_tool.visible:
		pop.add_separator("CURSOR & INSPECTION")
		nid = _add_popup_entry(pop, nid, "tool_pin", "Cursor Pin Tool (or Double-Click)", "C", func() -> void:
			_set_tool_ui("" if active_tool == "pin" else "pin")
		)
		nid = _add_popup_entry(pop, nid, "fly_pin", "Fly Camera to Active Pin", "G", func() -> void:
			pin_action.emit("fly")
		, not btn_fly_pin.disabled)
		if btn_walk_pin != null and btn_walk_pin.visible:
			nid = _add_popup_entry(pop, nid, "walk_pin", "Place Walker on Active Pin", "Shift+F", func() -> void:
				pin_action.emit("walk")
			, not btn_walk_pin.disabled)
		nid = _add_popup_entry(pop, nid, "tool_inspect", "Object & Record Inspector", "I", func() -> void:
			_set_tool_ui("" if active_tool == "inspect" else "inspect")
		)
		nid = _add_popup_entry(pop, nid, "tool_poly", "Polygon & Distance Measure", "Shift+P", func() -> void:
			_set_tool_ui("" if active_tool == "poly" else "poly")
		)

	# 4. World, Layers & Time
	pop.add_separator("WORLD, LAYERS & UI")
	if btn_map != null and btn_map.visible:
		nid = _add_popup_entry(pop, nid, "region_map", "Region Map (zoom, click to go)", "M", func() -> void:
			if region_map != null:
				region_map.call("toggle"))
		nid = _add_popup_entry(pop, nid, "toggle_map", "Show / Hide 2D Minimap", "Shift+M", func() -> void: toggle_minimap())
	if btn_flora != null and btn_flora.visible and not get_signal_connection_list("layer_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "toggle_flora", "Toggle Flora Layer", "Shift+1", func() -> void:
			var nf := not btn_flora.button_pressed
			_syncing = true; btn_flora.button_pressed = nf; _syncing = false
			layer_toggled.emit("flora", nf)
		)
	if btn_builds != null and btn_builds.visible and not get_signal_connection_list("layer_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "toggle_builds", "Toggle Buildings Layer", "Shift+2", func() -> void:
			var nb := not btn_builds.button_pressed
			_syncing = true; btn_builds.button_pressed = nb; _syncing = false
			layer_toggled.emit("buildings", nb)
		)
	if btn_gi != null and btn_gi.visible and not get_signal_connection_list("gi_toggled").is_empty():
		nid = _add_popup_entry(pop, nid, "toggle_gi", "Toggle Real-Time SDFGI", "Shift+3", func() -> void:
			var ng := not btn_gi.button_pressed
			_syncing = true; btn_gi.button_pressed = ng; _syncing = false
			gi_toggled.emit(ng)
		)
	for sc_wld: Dictionary in _registered_shortcuts:
		if str(sc_wld.get("section", "")) == "World, Layers & UI":
			nid = _add_popup_entry(pop, nid, str(sc_wld["id"]), str(sc_wld["label"]), str(sc_wld["key_text"]), sc_wld["callback"] as Callable)
	if not get_signal_connection_list("clock_rate_selected").is_empty():
		nid = _add_popup_entry(pop, nid, "clock_hold", "Hold / Resume World Clock", "0", func() -> void: _toggle_clock_hold())
		if not _has_registered_key(KEY_BRACKETLEFT, false) and not _has_registered_key(KEY_BRACKETRIGHT, false):
			nid = _add_popup_entry(pop, nid, "clock_slower", "Slow Down World Clock", "[", func() -> void: _step_clock_rate(-1))
			nid = _add_popup_entry(pop, nid, "clock_faster", "Speed Up World Clock", "]", func() -> void: _step_clock_rate(1))
	if graphics_menu != null:
		nid = _add_popup_entry(pop, nid, "graphics_menu", "Graphics Settings", "F10", func() -> void: toggle_graphics_menu())
	nid = _add_popup_entry(pop, nid, "copy_view", "Copy Camera View JSON", "Ctrl+C", func() -> void:
		btn_copy_cam.pressed.emit()
	)
	nid = _add_popup_entry(pop, nid, "toggle_ui", "Hide / Restore All UI Chrome", "H / F1", func() -> void:
		set_chrome_visible(not chrome_visible)
	)
	nid = _add_popup_entry(pop, nid, "return_gallery", "Return to Worlds Gallery", "F2", func() -> void:
		gallery_requested.emit()
		if get_signal_connection_list("gallery_requested").is_empty() and get_tree() != null:
			KratorGalleryNav.return_to_gallery(get_tree())
	)


func _copy_camera_to_clipboard() -> void:
	if get_viewport() == null:
		return
	var c := get_viewport().get_camera_3d()
	if c == null:
		return
	var p := c.global_position
	var f := -c.global_transform.basis.z
	var yaw_deg := fposmod(rad_to_deg(atan2(f.x, -f.z)), 360.0)
	var pitch_deg := rad_to_deg(asin(clampf(f.y, -1.0, 1.0)))
	var payload := JSON.stringify({
		"cam": [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)],
		"heading_deg": snappedf(yaw_deg, 0.1),
		"pitch_deg": snappedf(pitch_deg, 0.1),
		"cam_arg": "%.1f,%.1f,%.1f,%.1f,%.1f" % [p.x, p.y, p.z, yaw_deg, pitch_deg],
	})
	DisplayServer.clipboard_set(payload)
	flash_copied("Copied!")


func _copy_xz_to_clipboard() -> void:
	if _last_pin_pos is Vector3:
		var pv: Vector3 = _last_pin_pos
		DisplayServer.clipboard_set("%.1f, %.1f" % [pv.x, pv.z])
		flash_copied("Copied XZ!")
		return
	if get_viewport() != null and get_viewport().get_camera_3d() != null:
		var cp := get_viewport().get_camera_3d().global_position
		DisplayServer.clipboard_set("%.1f, %.1f" % [cp.x, cp.z])
		flash_copied("Copied XZ!")


func _toggle_clock_hold() -> void:
	var nr := 0.0 if _current_rate > 0.0 else maxf(1.0, _saved_clock_rate)
	if _current_rate > 0.0:
		_saved_clock_rate = _current_rate
	_current_rate = nr
	_select_rate_btn(nr)
	clock_rate_selected.emit(nr)


func _step_clock_rate(dir: int) -> void:
	var tiers := [0.0, 1.0, 60.0, 300.0]
	var cur_i := 0
	var best_d := INF
	for i: int in range(tiers.size()):
		var d := absf(float(tiers[i]) - _current_rate)
		if d < best_d:
			best_d = d
			cur_i = i
	var nxt_i := clampi(cur_i + dir, 0, tiers.size() - 1)
	var nr := float(tiers[nxt_i])
	_current_rate = nr
	if nr > 0.0:
		_saved_clock_rate = nr
	_select_rate_btn(nr)
	clock_rate_selected.emit(nr)


func _unhandled_input(ev: InputEvent) -> void:
	var gm := KGameMode.of(self)
	if gm != null and gm.is_game():
		return
	if not (ev is InputEventKey):
		return
	var ke := ev as InputEventKey
	if not ke.pressed or ke.echo or ke.alt_pressed or ke.meta_pressed:
		return
	if get_viewport() != null:
		var fo := get_viewport().gui_get_focus_owner()
		if fo is LineEdit or fo is TextEdit:
			return

	if ke.ctrl_pressed:
		if ke.keycode == KEY_C and btn_copy_cam != null:
			btn_copy_cam.pressed.emit()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		return

	# 1. Host-registered shortcuts take priority (guaranteeing zero double-toggles)
	for sc: Dictionary in _registered_shortcuts:
		if not bool(sc.get("handle_key", true)):
			continue
		if int(sc.get("keycode", KEY_NONE)) == ke.keycode and bool(sc.get("shift", false)) == ke.shift_pressed:
			var cb: Callable = sc.get("callback", Callable()) as Callable
			if cb.is_valid():
				cb.call()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
				return

	# 2. Universal KratorHostUI keyboard shortcuts
	match ke.keycode:
		KEY_H, KEY_F1:
			set_chrome_visible(not chrome_visible)
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		KEY_F2:
			gallery_requested.emit()
			if get_signal_connection_list("gallery_requested").is_empty() and get_tree() != null:
				KratorGalleryNav.return_to_gallery(get_tree())
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		KEY_F10:
			toggle_graphics_menu()
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
		KEY_M:
			if btn_map != null and btn_map.visible:
				toggle_minimap()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_COMMA:
			if not pois.is_empty():
				_step_poi(-1)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_PERIOD:
			if not pois.is_empty():
				_step_poi(1)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_F:
			if ke.shift_pressed and row_tool != null and row_tool.visible and not btn_walk_pin.disabled and not get_signal_connection_list("pin_action").is_empty():
				pin_action.emit("walk")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
			elif not ke.shift_pressed and btn_walk != null and btn_walk.visible and not get_signal_connection_list("walk_toggled").is_empty():
				var nw := not btn_walk.button_pressed
				_syncing = true; btn_walk.button_pressed = nw; _syncing = false
				walk_toggled.emit(nw)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_V:
			if not ke.shift_pressed and btn_fp != null and btn_fp.visible and not btn_fp.disabled and not get_signal_connection_list("first_person_toggled").is_empty():
				var nfp := not btn_fp.button_pressed
				_syncing = true; btn_fp.button_pressed = nfp; _syncing = false
				first_person_toggled.emit(nfp)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_G:
			if not ke.shift_pressed and row_tool != null and row_tool.visible and not btn_fly_pin.disabled and not get_signal_connection_list("pin_action").is_empty():
				pin_action.emit("fly")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
			elif not get_signal_connection_list("ground_requested").is_empty():
				ground_requested.emit()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_R:
			if not ke.shift_pressed and btn_ride != null and btn_ride.visible and not get_signal_connection_list("ride_toggled").is_empty():
				_syncing = true; btn_ride.button_pressed = not btn_ride.button_pressed; _syncing = false
				ride_toggled.emit()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_1, KEY_2, KEY_3, KEY_4:
			if ke.shift_pressed:
				if ke.keycode == KEY_1 and btn_flora != null and btn_flora.visible and not get_signal_connection_list("layer_toggled").is_empty():
					var nf := not btn_flora.button_pressed
					_syncing = true; btn_flora.button_pressed = nf; _syncing = false
					layer_toggled.emit("flora", nf)
					if get_viewport() != null:
						get_viewport().set_input_as_handled()
				elif ke.keycode == KEY_2 and btn_builds != null and btn_builds.visible and not get_signal_connection_list("layer_toggled").is_empty():
					var nb := not btn_builds.button_pressed
					_syncing = true; btn_builds.button_pressed = nb; _syncing = false
					layer_toggled.emit("buildings", nb)
					if get_viewport() != null:
						get_viewport().set_input_as_handled()
				elif ke.keycode == KEY_3 and btn_gi != null and btn_gi.visible and not get_signal_connection_list("gi_toggled").is_empty():
					var ng := not btn_gi.button_pressed
					_syncing = true; btn_gi.button_pressed = ng; _syncing = false
					gi_toggled.emit(ng)
					if get_viewport() != null:
						get_viewport().set_input_as_handled()
			elif not get_signal_connection_list("speed_selected").is_empty():
				var sp_map := {KEY_1: 0.5, KEY_2: 1.0, KEY_3: 2.0, KEY_4: 4.0}
				var sm := float(sp_map[ke.keycode])
				_select_speed_btn(sm)
				speed_selected.emit(sm)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_C:
			if not ke.shift_pressed and row_tool != null and row_tool.visible:
				_set_tool_ui("" if active_tool == "pin" else "pin")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_I:
			if not ke.shift_pressed and row_tool != null and row_tool.visible:
				_set_tool_ui("" if active_tool == "inspect" else "inspect")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_P:
			if row_tool != null and row_tool.visible and (ke.shift_pressed or not _has_registered_key(KEY_P, false)):
				_set_tool_ui("" if active_tool == "poly" else "poly")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_Z, KEY_BACKSPACE:
			if row_tool != null and row_tool.visible and active_tool == "poly":
				poly_action.emit("undo")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_0:
			if not get_signal_connection_list("clock_rate_selected").is_empty():
				_toggle_clock_hold()
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_BRACKETLEFT:
			if not get_signal_connection_list("clock_rate_selected").is_empty():
				_step_clock_rate(-1)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_BRACKETRIGHT:
			if not get_signal_connection_list("clock_rate_selected").is_empty():
				_step_clock_rate(1)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if active_tool != "":
				_set_tool_ui("")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
			elif status_window != null and status_window.visible and bool(status_window.get("has_selection")):
				status_window.call("clear_selection")
				status_window.emit_signal("closed")
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
