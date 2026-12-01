# Krator Standalone Playable Demo Hub (`res://demo_launcher.tscn`)
# Presents the 3 curated demo experiences:
#   1. Skywatch — Grand Observatory Priory & Karavan-Peṭ (Six-Moon Night at the Sacred Hearth)
#   2. Oidong Valley & Longsong Monastery (1:1 Streamed High-Rift Open World)
#   3. Combat Lab — Monk vs Monk (Kenshi+ Tactical Combat Screen)
extends Control

const PlayerAvatar := preload("res://krator/player_avatar.gd")

var _bg_canvas: Control
var _loading_overlay: ColorRect
var _loading_lbl: Label
var _t := 0.0
var _stars := PackedVector3Array()
var _shot_path := ""
var _shot_frames := 0
var _pending_launch: Dictionary = {}
var _launch_wait := 0

const CARDS := [
	{
		"key": "1",
		"tag": "GODOT-NATIVE SETTLEMENT · SIX-MOON NIGHT",
		"title": "Skywatch Priory & Karavan-Peṭ",
		"subtitle": "Grand Observatory Spire & Jimjam Caravan Town (+3,817 m ASL)",
		"accent": Color(0.96, 0.78, 0.36),
		"bg_tint": Color(0.11, 0.095, 0.14, 0.92),
		"desc": "Stand beside the blazing Sacred Hearth at the foot of the Grand Stairs under all six Full Moons and the Ringed Sovereign. Talk to Phil & Jamṭōkku Astronomer-Priests [E / Double-Click], climb to live optical telescopes [E], or explore furnished Bazaar shops, multi-storey havelis, the Chai Tavern, and the Caravanserai.",
		"entry": {
			"scene": "res://skywatch.tscn",
			"name": "Skywatch — Grand Observatory Priory & Caravan Town",
		}
	},
	{
		"key": "2",
		"tag": "1:1 STREAMED OPEN WORLD · DAYLIGHT APPROACH",
		"title": "Oidong Valley & Longsong Monastery",
		"subtitle": "High-Rift Road, Wayside Shrine & Head Monastery of the Historians",
		"accent": Color(0.46, 0.84, 0.76),
		"bg_tint": Color(0.08, 0.12, 0.12, 0.92),
		"desc": "Walk the sunlit Oidong valley road alongside Lu-Tze past the Stone of the First Step wayside prayer-wheel shrine [E], cross the cobbled stone river bridge, meet Phil inside the Great Gate, and ascend Longsong's Great Assembly Hall, Hall of Hours, Tea Rotunda, and Red Palace.",
		"entry": {
			"scene": "res://walk.tscn",
			"case_path": "res://data/world-oidong-highrift/index.json",
			"name": "Oidong & Longsong Monastery",
		}
	},
	{
		"key": "3",
		"tag": "ANATOMICAL MARTIAL DUEL · KENSHI+ ARENA & 5-LAB STUDIO",
		"title": "Combat Lab — Monk vs Monk",
		"subtitle": "Order of Historians Posture, Strike & Limb-Damage Simulation",
		"accent": Color(0.92, 0.44, 0.34),
		"bg_tint": Color(0.14, 0.085, 0.085, 0.92),
		"desc": "Enter the Kenshi+ tactical combat screen loaded directly with two Order of Historians martial monks in live posture, guard, strike, and anatomical injury simulation — or press [1]–[5] in the Studio bar to explore Wardrobe, 6-Body Animation, Arsenal, Arena & Caravan Trade Labs.",
		"entry": {
			"scene": "res://character_lab.tscn",
			"tab": "combat",
			"preset": "monk_vs_monk",
			"name": "Combat Lab — Monk vs Monk",
		}
	},
]


class OrbitsBackdrop extends Control:
	var stars := PackedVector3Array()
	var time_s := 0.0

	func _draw() -> void:
		var sz := size
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.035, 0.038, 0.055, 1.0), true)
		# Subtle horizon glow
		for i in 12:
			var f := float(i) / 12.0
			var h := sz.y * (0.45 * (1.0 - f))
			draw_rect(Rect2(0.0, sz.y - h, sz.x, h), Color(0.14, 0.10, 0.07, 0.024), true)
		# Starfield
		for s in stars:
			var tw := 0.65 + 0.35 * sin(time_s * 1.6 + s.z * 11.0)
			draw_circle(Vector2(s.x * sz.x, s.y * sz.y), 0.9 + s.z * 1.2, Color(0.95, 0.93, 0.88, 0.28 * tw))
		# Stylized Ringed Sovereign + 6 Moons celestial astrolabe in upper center-right
		var c := Vector2(sz.x * 0.5, sz.y * 0.19)
		for ri in [110.0, 148.0, 192.0, 242.0]:
			draw_arc(c, ri, 0.0, TAU, 96, Color(0.86, 0.70, 0.36, 0.08), 1.0, true)
		draw_circle(c, 36.0, Color(0.18, 0.22, 0.30, 0.42))
		draw_arc(c, 36.0, 0.0, TAU, 64, Color(0.92, 0.78, 0.44, 0.32), 1.5, true)
		draw_arc(c, 64.0, -0.35, PI + 0.35, 64, Color(0.95, 0.84, 0.54, 0.24), 2.2, true)
		var moon_r := [82.0, 110.0, 134.0, 162.0, 192.0, 232.0]
		var moon_spd := [0.42, 0.28, 0.19, 0.13, 0.09, 0.06]
		for mi in 6:
			var ang := -0.8 + float(mi) * 0.72 + time_s * float(moon_spd[mi])
			var mp := c + Vector2(cos(ang), sin(ang) * 0.42) * float(moon_r[mi])
			draw_circle(mp, 3.6 - float(mi) * 0.2, Color(0.98, 0.88, 0.56, 0.68))


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_parse_cli()

	var rng := RandomNumberGenerator.new()
	rng.seed = 440235
	for _i in 180:
		_stars.append(Vector3(rng.randf(), rng.randf() * 0.85, rng.randf()))

	var bg := OrbitsBackdrop.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.stars = _stars
	add_child(bg)
	_bg_canvas = bg

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 64)
	margin.add_theme_constant_override("margin_right", 64)
	margin.add_theme_constant_override("margin_top", 46)
	margin.add_theme_constant_override("margin_bottom", 38)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.alignment = BoxContainer.ALIGNMENT_BEGIN
	root_v.add_theme_constant_override("separation", 24)
	margin.add_child(root_v)

	# Title Block
	var header_v := VBoxContainer.new()
	header_v.alignment = BoxContainer.ALIGNMENT_CENTER
	header_v.add_theme_constant_override("separation", 6)
	root_v.add_child(header_v)

	var overline := Label.new()
	overline.text = "CHRONICLES OF THE RINGED SOVEREIGN · GODOT 4.7 FORWARD+ DEMO"
	overline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overline.add_theme_font_size_override("font_size", 13)
	overline.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38, 0.92))
	header_v.add_child(overline)

	var title := Label.new()
	title.text = "K R A T O R"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
	header_v.add_child(title)

	var sub := Label.new()
	sub.text = "Select an experience to launch  ·  Press [1], [2], or [3] or click a card below"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.76, 0.74, 0.68))
	header_v.add_child(sub)

	# 3-Card Row
	var cards_h := HBoxContainer.new()
	cards_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_h.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_h.add_theme_constant_override("separation", 24)
	root_v.add_child(cards_h)

	for ci in CARDS.size():
		var cd: Dictionary = CARDS[ci]
		cards_h.add_child(_make_card(cd))

	# Controls & Footer Bar
	var footer_h := HBoxContainer.new()
	root_v.add_child(footer_h)

	var ctrl_lbl := Label.new()
	ctrl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctrl_lbl.text = "Controls:  WASD Move  ·  Shift Sprint  ·  Right-Drag / Mouse Look  ·  [E] / Double-Click (Talk / Doors / Telescopes / Shrines)  ·  [V] 1st/3rd Person  ·  [F] Walk/Fly  ·  [F2] Return to Hub"
	ctrl_lbl.add_theme_font_size_override("font_size", 13)
	ctrl_lbl.add_theme_color_override("font_color", Color(0.70, 0.68, 0.62))
	footer_h.add_child(ctrl_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	footer_h.add_child(btn_row)

	var av_lbl := Label.new()
	av_lbl.text = "Active Avatar:"
	av_lbl.add_theme_font_size_override("font_size", 13)
	av_lbl.add_theme_color_override("font_color", Color(0.92, 0.78, 0.44))
	btn_row.add_child(av_lbl)

	var av_opt := OptionButton.new()
	av_opt.custom_minimum_size = Vector2(205.0, 34.0)
	av_opt.tooltip_text = "Select saved Adventurer preset for 3rd-person world exploration & Sparring Arena"
	var st_av := PlayerAvatar.load_store()
	var sel_av := String(st_av.get("selected_id", ""))
	var av_list: Array = st_av.get("presets", [])
	var av_ids := PackedStringArray()
	var av_sel_idx := 0
	for ai in av_list.size():
		var ap: Dictionary = av_list[ai]
		var ap_id := String(ap.get("id", ""))
		var cmeta := PlayerAvatar.get_culture_meta(String(ap.get("culture", "jimjam")))
		var short_c := String(cmeta.get("label", "")).split("(")[0].strip_edges()
		av_opt.add_item("%s (%s)" % [String(ap.get("name", "Wayfarer")), short_c])
		av_ids.append(ap_id)
		if ap_id == sel_av:
			av_sel_idx = ai
	if av_opt.item_count > 0:
		av_opt.select(av_sel_idx)
	av_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < av_ids.size():
			PlayerAvatar.set_active_preset_id(av_ids[idx])
	)
	btn_row.add_child(av_opt)

	if FileAccess.file_exists("res://character_creator.tscn"):
		var cc_btn := Button.new()
		cc_btn.text = "Character Creator"
		cc_btn.custom_minimum_size = Vector2(150.0, 34.0)
		cc_btn.pressed.connect(func():
			_begin_launch({
				"id": "lab:character_creator",
				"name": "Character Creator",
				"scene": "res://character_creator.tscn",
			})
		)
		btn_row.add_child(cc_btn)

	if KratorGalleryNav.res_exists("res://character_lab.tscn"):
		var studio_btn := Button.new()
		studio_btn.text = "5-Lab Character Studio [4]"
		studio_btn.tooltip_text = "Open the 5-Lab Character Studio (Wardrobe, 6-Body Animation, Arsenal, Kenshi+ Arena, Caravan Trade) — F2 returns here"
		studio_btn.custom_minimum_size = Vector2(200.0, 34.0)
		studio_btn.pressed.connect(func():
			_begin_launch({
				"id": "lab:wardrobe",
				"scene": "res://character_lab.tscn",
				"tab": "wardrobe",
				"name": "Character & Wardrobe Studio",
			})
		)
		btn_row.add_child(studio_btn)

	if KratorGalleryNav.res_exists("res://gallery.tscn"):
		var gal_btn := Button.new()
		gal_btn.text = "All Worlds & Labs Gallery"
		gal_btn.tooltip_text = "Open the full Krator Worlds & Studio Labs Gallery"
		gal_btn.custom_minimum_size = Vector2(184.0, 34.0)
		gal_btn.pressed.connect(func():
			KratorGalleryNav.opened_from_demo_hub = false
			get_tree().change_scene_to_file("res://gallery.tscn")
		)
		btn_row.add_child(gal_btn)

	var quit_btn := Button.new()
	quit_btn.text = "Quit Desktop"
	quit_btn.custom_minimum_size = Vector2(120.0, 34.0)
	quit_btn.pressed.connect(func(): get_tree().quit(0))
	btn_row.add_child(quit_btn)

	# Loading transition curtain
	_loading_overlay = ColorRect.new()
	_loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.color = Color(0.03, 0.03, 0.04, 0.92)
	_loading_overlay.visible = false
	add_child(_loading_overlay)

	_loading_lbl = Label.new()
	_loading_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_lbl.add_theme_font_size_override("font_size", 24)
	_loading_lbl.add_theme_color_override("font_color", Color(0.97, 0.88, 0.56))
	_loading_overlay.add_child(_loading_lbl)


func _make_card(cd: Dictionary) -> PanelContainer:
	var accent: Color = cd["accent"]
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(360.0, 420.0)

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = cd["bg_tint"]
	sb_norm.border_color = Color(accent.r, accent.g, accent.b, 0.55)
	sb_norm.set_border_width_all(2)
	sb_norm.set_corner_radius_all(12)
	sb_norm.content_margin_left = 26.0
	sb_norm.content_margin_right = 26.0
	sb_norm.content_margin_top = 24.0
	sb_norm.content_margin_bottom = 24.0
	sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb_norm.shadow_size = 10

	var sb_hov := sb_norm.duplicate() as StyleBoxFlat
	sb_hov.border_color = Color(accent.r, accent.g, accent.b, 0.98)
	sb_hov.bg_color = Color(cd["bg_tint"].r + 0.03, cd["bg_tint"].g + 0.03, cd["bg_tint"].b + 0.03, 0.96)
	panel.add_theme_stylebox_override("panel", sb_norm)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	var top_h := HBoxContainer.new()
	v.add_child(top_h)

	var tag_lbl := Label.new()
	tag_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tag_lbl.text = str(cd["tag"])
	tag_lbl.add_theme_font_size_override("font_size", 12)
	tag_lbl.add_theme_color_override("font_color", accent)
	top_h.add_child(tag_lbl)

	var key_badge := Label.new()
	key_badge.text = "[ %s ]" % str(cd["key"])
	key_badge.add_theme_font_size_override("font_size", 13)
	key_badge.add_theme_color_override("font_color", Color(0.95, 0.90, 0.76, 0.85))
	top_h.add_child(key_badge)

	var t_lbl := Label.new()
	t_lbl.text = str(cd["title"])
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_lbl.add_theme_font_size_override("font_size", 26)
	t_lbl.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	v.add_child(t_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = str(cd["subtitle"])
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.80, 0.70))
	v.add_child(sub_lbl)

	var sep := HSeparator.new()
	sep.modulate = Color(accent.r, accent.g, accent.b, 0.35)
	v.add_child(sep)

	var desc_lbl := Label.new()
	desc_lbl.text = str(cd["desc"])
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_lbl.add_theme_font_size_override("font_size", 15)
	desc_lbl.add_theme_color_override("font_color", Color(0.88, 0.87, 0.84))
	v.add_child(desc_lbl)

	var launch_btn := Button.new()
	launch_btn.text = "Enter %s  ->" % str(cd["title"]).split("—")[0].strip_edges()
	launch_btn.custom_minimum_size = Vector2(0.0, 46.0)
	launch_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(accent.r * 0.28, accent.g * 0.28, accent.b * 0.28, 0.95)
	b_sb.border_color = accent
	b_sb.set_border_width_all(1)
	b_sb.set_corner_radius_all(7)
	var b_hov := b_sb.duplicate() as StyleBoxFlat
	b_hov.bg_color = Color(accent.r * 0.44, accent.g * 0.44, accent.b * 0.44, 1.0)
	launch_btn.add_theme_stylebox_override("normal", b_sb)
	launch_btn.add_theme_stylebox_override("hover", b_hov)
	launch_btn.add_theme_stylebox_override("pressed", b_hov)
	launch_btn.add_theme_font_size_override("font_size", 16)
	launch_btn.add_theme_color_override("font_color", Color(0.99, 0.97, 0.92))
	var entry_dict: Dictionary = cd["entry"]
	launch_btn.pressed.connect(func(): _begin_launch(entry_dict))
	launch_btn.mouse_entered.connect(func(): panel.add_theme_stylebox_override("panel", sb_hov))
	launch_btn.mouse_exited.connect(func(): panel.add_theme_stylebox_override("panel", sb_norm))
	v.add_child(launch_btn)

	return panel


func _begin_launch(entry: Dictionary) -> void:
	if not _pending_launch.is_empty():
		return
	_pending_launch = entry.duplicate(true)
	_loading_lbl.text = "Loading %s..." % str(entry.get("name", "World"))
	_loading_overlay.visible = true
	_launch_wait = 2


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = (event as InputEventKey).keycode
		if kc == KEY_1 or kc == KEY_KP_1:
			_begin_launch(CARDS[0]["entry"])
		elif kc == KEY_2 or kc == KEY_KP_2:
			_begin_launch(CARDS[1]["entry"])
		elif kc == KEY_3 or kc == KEY_KP_3:
			_begin_launch(CARDS[2]["entry"])
		elif kc == KEY_4 or kc == KEY_KP_4:
			_begin_launch({"id": "lab:wardrobe", "scene": "res://character_lab.tscn", "tab": "wardrobe", "name": "Character & Wardrobe Studio"})
		elif kc == KEY_F2 and KratorGalleryNav.res_exists("res://gallery.tscn"):
			KratorGalleryNav.opened_from_demo_hub = false
			get_tree().change_scene_to_file("res://gallery.tscn")
		elif kc == KEY_ESCAPE:
			get_tree().quit(0)


func _parse_cli() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		if a.begins_with("--shot="):
			_shot_path = a.substr(7).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		elif a == "--skywatch":
			call_deferred("_begin_launch", CARDS[0]["entry"])
		elif a == "--oidong":
			call_deferred("_begin_launch", CARDS[1]["entry"])
		elif a == "--combat":
			call_deferred("_begin_launch", CARDS[2]["entry"])
		elif a in ["--studio", "--wardrobe"]:
			call_deferred("_begin_launch", {"id": "lab:wardrobe", "scene": "res://character_lab.tscn", "tab": "wardrobe", "name": "Character & Wardrobe Studio"})
		elif a in ["--anim", "--animation"]:
			call_deferred("_begin_launch", {"id": "lab:animation", "scene": "res://character_lab.tscn", "tab": "anim", "name": "Animation & 6-Body Posture Lab"})
		elif a in ["--arms", "--arsenal"]:
			call_deferred("_begin_launch", {"id": "lab:arsenal", "scene": "res://character_lab.tscn", "tab": "arms", "name": "Arsenal, Grip & Livery Lab"})
		elif a in ["--trade", "--jobs"]:
			call_deferred("_begin_launch", {"id": "lab:trade", "scene": "res://character_lab.tscn", "tab": "trade", "name": "Jobs, Hero Stations & Caravan Trade Lab"})


func _process(dt: float) -> void:
	_t += dt
	if _bg_canvas != null:
		_bg_canvas.set("time_s", _t)
		_bg_canvas.queue_redraw()
	if _launch_wait > 0:
		_launch_wait -= 1
		if _launch_wait == 0 and not _pending_launch.is_empty():
			KratorGalleryNav.opened_from_demo_hub = true
			KratorGalleryNav.open_entry(get_tree(), _pending_launch)
			return
	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 6:
			var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
			DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
			var img := get_viewport().get_texture().get_image()
			if img != null:
				img.save_png(abs_p)
				print("WROTE_HUB_SHOT ", abs_p)
			_shot_path = ""
			get_tree().quit(0)
