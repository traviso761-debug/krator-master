# The Krator Worlds Gallery, Godot-native (the twin of gallery/index.template.html): every build in this checkout that
# has been ported to Godot (krator/gallery_nav.gd finds them), by register, with a search, and each opened in Godot.
# Every host scene has a "<< Gallery (F2)" button that comes back here.
#   godot --path godot                   (a bare launch opens the Gallery: spike.gd hands over)
#   godot --path godot gallery.tscn
# A build whose data is still a Git LFS pointer (or, for the Character Lab, not built locally) is listed with the
# command that fetches it instead of an Open button that would fail.
extends Control

const BiomeTestbedNav := preload("res://krator/biome_testbed_nav.gd")
const ObjectsNav := preload("res://krator/krator_objects_nav.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const THUMB_DIR := "res://data/home/thumbs"
const BG := Color(0.071, 0.063, 0.051)
const PANEL := Color(0.112, 0.098, 0.074, 0.96)
const BORDER := Color(0.44, 0.31, 0.21, 0.85)
const BRASS := Color(0.90, 0.79, 0.52)
const INK := Color(0.93, 0.89, 0.80)
const MUTED := Color(0.70, 0.63, 0.50)

var entries: Array = []
var section_filter := ""          # "" all, else a SECTIONS key
var ready_only := false
var search: LineEdit
var count_lbl: Label
var status_lbl: Label
var body: VBoxContainer
var scroll: ScrollContainer
var section_btns := {}
var cards: Array = []             # [{entry, node}] in the order drawn
var biomes_nav: Dictionary = {}
var btn_biomes_nav: Button = null
var _open_biomes_on_start := false
var objects_nav: Dictionary = {}
var btn_objects_nav: Button = null
var _open_objects_on_start := false
var btn_studio_menu: Button = null
var studio_popup: PopupMenu = null
var avatar_opt: OptionButton = null
var avatar_thumb_rect: TextureRect = null
var avatar_name_lbl: Label = null
var avatar_meta_lbl: Label = null
var _avatar_ids: Array[String] = []
var preset_picker_modal: PanelContainer = null
var preset_picker_grid: GridContainer = null
var _status_t := 0.0
var _shot_path := ""
var _shot_frames := 0

const STUDIO_MENU_ITEMS := [
	{"id": 0, "entry_id": "lab:wardrobe", "scene": "res://character_lab.tscn", "tab": "wardrobe", "label": "1. Character & Wardrobe Studio  —  59 Peoples · 6,600+ Garments"},
	{"id": 1, "entry_id": "lab:animation", "scene": "res://character_lab.tscn", "tab": "anim", "label": "2. Animation & 6-Body Posture Lab  —  230+ Clips · 6 Body Rigs"},
	{"id": 2, "entry_id": "lab:arsenal", "scene": "res://character_lab.tscn", "tab": "arms", "label": "3. Arsenal, Grip & Livery Lab  —  638 Props · Grips & Tassels"},
	{"id": 3, "entry_id": "lab:combat", "scene": "res://character_lab.tscn", "tab": "combat", "label": "4. Kenshi+ Combat & Extraplanar Arena  —  Duels · 4-Arm · 24 Entities"},
	{"id": 4, "entry_id": "lab:trade", "scene": "res://character_lab.tscn", "tab": "trade", "label": "5. Jobs, Hero Stations & Caravan Trade Lab  —  Stations · Cargo"},
	{"id": -1},
	{"id": 5, "entry_id": "lab:look", "scene": "res://look_lab.tscn", "tab": "", "label": "Material, Bevel & Weathering Look Lab  —  1K PBR · Shaders"},
	{"id": -1},
	{"id": 6, "entry_id": "__filter_labs__", "label": "Filter Gallery: All Labs & Tools"},
]


class Emblem extends Control:
	# A banded gas giant over the crater rim: the gallery page's mark, drawn
	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.42
		draw_circle(c, r + 3.0, Color(0.44, 0.31, 0.21))
		var bands := [Color(0.82, 0.66, 0.42), Color(0.66, 0.45, 0.28), Color(0.88, 0.76, 0.55), Color(0.58, 0.38, 0.24), Color(0.78, 0.60, 0.38), Color(0.62, 0.43, 0.27)]
		var n := 28
		for i in n:
			var y0 := -r + 2.0 * r * float(i) / float(n)
			var y1 := -r + 2.0 * r * float(i + 1) / float(n)
			var ym := 0.5 * (y0 + y1)
			var hw := sqrt(maxf(0.0, r * r - ym * ym))
			draw_rect(Rect2(c.x - hw, c.y + y0, hw * 2.0, y1 - y0 + 0.6), bands[int(float(i) / float(n) * bands.size() * 1.7) % bands.size()])
		draw_arc(c, r * 1.45, deg_to_rad(200), deg_to_rad(340), 40, Color(0.90, 0.79, 0.52, 0.85), 2.0, true)
		draw_rect(Rect2(0, size.y * 0.80, size.x, size.y * 0.20), Color(0.071, 0.063, 0.051))
		var rim := PackedVector2Array([Vector2(0, size.y * 0.82), Vector2(size.x * 0.22, size.y * 0.74), Vector2(size.x * 0.42, size.y * 0.79),
			Vector2(size.x * 0.63, size.y * 0.70), Vector2(size.x * 0.85, size.y * 0.78), Vector2(size.x, size.y * 0.75)])
		draw_polyline(rim, Color(0.90, 0.79, 0.52), 2.0, true)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# a plain launch (Krator.exe with no flag) opens on the home screen: four quadrants, of which this Gallery is the
	# "browse everything" behind them. Once a run; a flag, a test or a return from a scene shows the Gallery itself
	if not KratorGalleryNav.home_redirect_done and get_tree().current_scene == self and KratorGalleryNav.res_exists("res://home.tscn") \
			and DisplayServer.get_name() != "headless" and Array(OS.get_cmdline_args() + OS.get_cmdline_user_args()).filter(func(a): return String(a).begins_with("--") and not String(a) in ["--path", "--fixed-fps", "--resolution"]).is_empty():
		KratorGalleryNav.home_redirect_done = true
		get_tree().change_scene_to_file.call_deferred("res://home.tscn")
		return
	KratorGalleryNav.home_redirect_done = true
	KratorGalleryNav.opened_from_home = false
	KratorGalleryNav.pending_entry = {}
	KratorGalleryNav.opened_from_gallery = false
	entries = KratorGalleryNav.discover_entries()
	var jump_entry_id := ""
	var jump_demo := false
	var all_cli := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	for raw_arg in all_cli:
		var arg := String(raw_arg).strip_edges()
		if arg == "--labs" or arg == "--section=labs":
			section_filter = "lab"
		elif arg.begins_with("--section="):
			var sf := arg.trim_prefix("--section=").strip_edges()
			section_filter = "vehicle" if sf in ["objects", "krator-objects"] else ("lab" if sf == "labs" else sf)
		elif arg.begins_with("--search="):
			pass
		elif arg.begins_with("--shot="):
			_shot_path = arg.trim_prefix("--shot=").strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		elif arg == "--biomes-nav":
			_open_biomes_on_start = true
		elif arg == "--objects-nav":
			_open_objects_on_start = true
		elif arg in ["--studio", "--wardrobe"]:
			jump_entry_id = "lab:wardrobe"
		elif arg in ["--anim", "--animation"]:
			jump_entry_id = "lab:animation"
		elif arg in ["--arms", "--arsenal"]:
			jump_entry_id = "lab:arsenal"
		elif arg == "--combat":
			jump_entry_id = "lab:combat"
		elif arg in ["--trade", "--jobs"]:
			jump_entry_id = "lab:trade"
		elif arg == "--look":
			jump_entry_id = "lab:look"
		elif arg == "--kits":
			jump_entry_id = "kit:inspector"
		elif arg in ["--objects", "--vehicles"]:
			jump_entry_id = "vehicle:inspector"
		elif arg in ["--biomes", "--biome-testbed"]:
			jump_entry_id = "biome:testbed"
		elif arg == "--ys":
			jump_entry_id = "native:ys"
		elif arg in ["--demo", "--hub"]:
			jump_demo = true
	_build()
	for raw_arg2 in all_cli:
		var arg2 := String(raw_arg2).strip_edges()
		if arg2.begins_with("--search=") and search != null:
			search.text = arg2.trim_prefix("--search=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	_refresh()
	if _shot_path == "":
		if jump_demo and KratorGalleryNav.res_exists("res://demo_launcher.tscn"):
			get_tree().change_scene_to_file.call_deferred("res://demo_launcher.tscn")
			return
		if jump_entry_id != "":
			_launch_by_id.call_deferred(jump_entry_id)
			return
	if _open_biomes_on_start:
		toggle_biomes_nav(true)
	elif _open_objects_on_start:
		toggle_objects_nav(true)
	elif _shot_path == "":
		search.grab_focus.call_deferred()


static func _sb(bg: Color, border: Color, radius := 6, px := 12, py := 10) -> StyleBoxFlat:
	return KratorHostUI._box_style(bg, border, radius, px, py)


func _build() -> void:
	var bgr := ColorRect.new()
	bgr.color = BG
	bgr.set_anchors_preset(Control.PRESET_FULL_RECT)
	bgr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bgr)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 18)
	add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	root.add_child(col)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 14)
	col.add_child(hdr)
	hdr.add_child(Emblem.new())
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tv)
	var title := Label.new()
	title.text = "KRATOR WORLDS — GODOT GALLERY"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", BRASS)
	tv.add_child(title)
	var sub := Label.new()
	sub.text = "Every build ported to Godot in this checkout, opened in the engine. In any world: << Gallery (F2) comes back here."
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", MUTED)
	tv.add_child(sub)
	count_lbl = Label.new()
	count_lbl.add_theme_font_size_override("font_size", 13)
	count_lbl.add_theme_color_override("font_color", INK)
	tv.add_child(count_lbl)
	var hdr_actions := VBoxContainer.new()
	hdr_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_actions.add_theme_constant_override("separation", 6)
	hdr.add_child(hdr_actions)

	var hdr_row1 := HBoxContainer.new()
	hdr_row1.alignment = BoxContainer.ALIGNMENT_END
	hdr_row1.add_theme_constant_override("separation", 8)
	hdr_actions.add_child(hdr_row1)

	var hdr_row2 := HBoxContainer.new()
	hdr_row2.alignment = BoxContainer.ALIGNMENT_END
	hdr_row2.add_theme_constant_override("separation", 8)
	hdr_actions.add_child(hdr_row2)

	if KratorGalleryNav.res_exists("res://character_lab.tscn"):
		btn_studio_menu = KratorHostUI._make_btn(
			"Character Studio  ▾",
			"Instant 1-click launch into any of the 5 Character Studio Labs (Wardrobe, Animation, Arsenal, Kenshi+ Arena, Caravan Trade) + Material Look Lab (C)"
		)
		btn_studio_menu.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
		btn_studio_menu.add_theme_stylebox_override("normal", _sb(Color(0.26, 0.17, 0.07, 0.98), Color(0.92, 0.72, 0.28, 0.98), 5, 11, 5))
		studio_popup = PopupMenu.new()
		studio_popup.add_theme_stylebox_override("panel", _sb(Color(0.10, 0.088, 0.068, 0.98), Color(0.84, 0.64, 0.28, 0.96), 6, 10, 8))
		studio_popup.add_theme_color_override("font_color", INK)
		studio_popup.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.60))
		studio_popup.add_theme_font_size_override("font_size", 13)
		for item in STUDIO_MENU_ITEMS:
			var iid := int(item.get("id", -1))
			if iid < 0:
				studio_popup.add_separator()
			else:
				studio_popup.add_item(str(item["label"]), iid)
		studio_popup.id_pressed.connect(_on_studio_menu_id_pressed)
		btn_studio_menu.add_child(studio_popup)
		btn_studio_menu.pressed.connect(_popup_studio_menu)
		hdr_row1.add_child(btn_studio_menu)

	if KratorGalleryNav.res_exists("res://biome_testbed.tscn") or KratorGalleryNav.res_exists(BiomeTestbedNav.MANIFEST_PATH):
		var bmf := BiomeTestbedNav.load_manifest()
		var nb := int(bmf.get("biome_count", 15))
		btn_biomes_nav = KratorHostUI._make_btn(
			"Biomes Testbed (%d)  ▾" % (nb if nb > 0 else 18),
			"Open the Alphabetical Biome Name → Stations Navigation Menu for the 18-Biome Godot Look Testbed (B)",
			true
		)
		btn_biomes_nav.add_theme_color_override("font_color", Color(0.86, 0.98, 0.68))
		btn_biomes_nav.add_theme_stylebox_override("normal", _sb(Color(0.14, 0.24, 0.11, 0.98), Color(0.54, 0.80, 0.34, 0.98), 5, 11, 5))
		btn_biomes_nav.toggled.connect(func(on: bool): toggle_biomes_nav(on))
		hdr_row1.add_child(btn_biomes_nav)

	if KratorGalleryNav.res_exists("res://vehicles_inspector.tscn") or KratorGalleryNav.res_exists(ObjectsNav.MANIFEST_PATH):
		var omf := ObjectsNav.load_manifest()
		var nc := int(omf.get("collection_count", 10))
		var nobj := int(omf.get("object_count", 0))
		btn_objects_nav = KratorHostUI._make_btn(
			"Krator Objects (%d)  ▾" % (nc if nc > 0 else 10),
			"Open the Alphabetical Krator Objects Navigation Menu (%d collections, %d placeable objects: vessels, mechs, vehicles, fauna, resources, plants & catalog props) (O)" % [nc, nobj],
			true
		)
		btn_objects_nav.add_theme_color_override("font_color", Color(0.68, 0.96, 0.98))
		btn_objects_nav.add_theme_stylebox_override("normal", _sb(Color(0.09, 0.22, 0.25, 0.98), Color(0.32, 0.76, 0.84, 0.98), 5, 11, 5))
		btn_objects_nav.toggled.connect(func(on: bool): toggle_objects_nav(on))
		hdr_row1.add_child(btn_objects_nav)

	var ms: HBoxContainer = preload("res://krator/home/mode_switch.gd").new()     # worlds open in dev or party mode
	ms.connect("changed", func(m: String) -> void:
		_status("Worlds open in dev mode" if m != "game" else preload("res://krator/home/mode_switch.gd").note(entries)))
	hdr_row1.add_child(ms)

	var bq := KratorHostUI._make_btn("Quit", "Close Godot")
	bq.pressed.connect(func(): get_tree().quit())
	hdr_row1.add_child(bq)

	if KratorGalleryNav.res_exists("res://kits_inspector.tscn"):
		var b_ki := KratorHostUI._make_btn("Kits Inspector  →", "Open the walkable 3D Kits Inspector & Interior Lighting Host for all ported building kits")
		b_ki.add_theme_color_override("font_color", Color(1.0, 0.90, 0.58))
		b_ki.add_theme_stylebox_override("normal", _sb(Color(0.28, 0.19, 0.08, 0.98), Color(0.84, 0.64, 0.26, 0.98), 5, 10, 5))
		b_ki.pressed.connect(func(): _launch_by_id("kit:inspector", {"id": "kit:inspector", "name": "Kits Inspector", "scene": "res://kits_inspector.tscn"}))
		hdr_row2.add_child(b_ki)

	if KratorGalleryNav.res_exists("res://vehicles_inspector.tscn") or KratorGalleryNav.res_exists(ObjectsNav.MANIFEST_PATH):
		var b_vi := KratorHostUI._make_btn("Objects Inspector  →", "Open the walkable & flyable 3D Krator Objects Inspector (Harbor Basin + Proving Ground + Menagerie)")
		b_vi.add_theme_color_override("font_color", Color(0.78, 0.94, 0.96))
		b_vi.add_theme_stylebox_override("normal", _sb(Color(0.08, 0.17, 0.20, 0.98), Color(0.28, 0.62, 0.70, 0.95), 5, 10, 5))
		b_vi.pressed.connect(func(): _launch_by_id("vehicle:inspector", {"id": "vehicle:inspector", "name": "Krator Objects Inspector", "scene": "res://vehicles_inspector.tscn"}))
		hdr_row2.add_child(b_vi)

	if KratorGalleryNav.res_exists("res://look_lab.tscn"):
		var b_lk := KratorHostUI._make_btn("Look Lab  →", "Open the Material, Bevel & Weathering Look Lab (1K PBR swatches & shaders)")
		b_lk.add_theme_color_override("font_color", Color(0.88, 0.80, 1.0))
		b_lk.add_theme_stylebox_override("normal", _sb(Color(0.16, 0.12, 0.24, 0.98), Color(0.62, 0.48, 0.86, 0.95), 5, 10, 5))
		b_lk.pressed.connect(func(): _launch_by_id("lab:look", {"id": "lab:look", "name": "Material, Bevel & Weathering Look Lab", "scene": "res://look_lab.tscn"}))
		hdr_row2.add_child(b_lk)

	if KratorGalleryNav.res_exists("res://demo_launcher.tscn"):
		var b_dh := KratorHostUI._make_btn("Demo Hub  →", "Open the 3-card Playable Demo Hub (Skywatch Priory, Oidong & Longsong, and Monk vs Monk Combat Lab)")
		b_dh.add_theme_color_override("font_color", Color(0.96, 0.86, 1.0))
		b_dh.add_theme_stylebox_override("normal", _sb(Color(0.18, 0.12, 0.26, 0.98), Color(0.68, 0.48, 0.88, 0.96), 5, 10, 5))
		b_dh.pressed.connect(func(): get_tree().change_scene_to_file("res://demo_launcher.tscn"))
		hdr_row2.add_child(b_dh)

	# Player Avatar & Recruitable PC Preset Selector Bar (with Medium Thumbnail + Preset Screen Grid)
	var av_bar := PanelContainer.new()
	av_bar.add_theme_stylebox_override("panel", _sb(Color(0.135, 0.110, 0.072, 0.97), Color(0.74, 0.56, 0.26, 0.92), 6, 12, 7))
	col.add_child(av_bar)
	var av_row := HBoxContainer.new()
	av_row.add_theme_constant_override("separation", 10)
	av_bar.add_child(av_row)

	var av_thumb_frame := PanelContainer.new()
	av_thumb_frame.add_theme_stylebox_override("panel", _sb(Color(0.06, 0.055, 0.05, 0.98), Color(0.88, 0.68, 0.28, 0.96), 5, 2, 2))
	av_row.add_child(av_thumb_frame)
	avatar_thumb_rect = TextureRect.new()
	avatar_thumb_rect.custom_minimum_size = Vector2(56.0, 68.0)
	avatar_thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar_thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	av_thumb_frame.add_child(avatar_thumb_rect)

	var av_info_col := VBoxContainer.new()
	av_info_col.alignment = BoxContainer.ALIGNMENT_CENTER
	av_info_col.add_theme_constant_override("separation", 2)
	av_row.add_child(av_info_col)

	var av_lbl := Label.new()
	av_lbl.text = "ACTIVE WORLD SPAWN AVATAR:"
	av_lbl.add_theme_font_size_override("font_size", 11)
	av_lbl.add_theme_color_override("font_color", BRASS)
	av_info_col.add_child(av_lbl)

	avatar_name_lbl = Label.new()
	avatar_name_lbl.add_theme_font_size_override("font_size", 15)
	avatar_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))
	av_info_col.add_child(avatar_name_lbl)

	avatar_meta_lbl = Label.new()
	avatar_meta_lbl.add_theme_font_size_override("font_size", 11)
	avatar_meta_lbl.add_theme_color_override("font_color", MUTED)
	av_info_col.add_child(avatar_meta_lbl)

	var av_sp := Control.new()
	av_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	av_row.add_child(av_sp)

	avatar_opt = OptionButton.new()
	avatar_opt.custom_minimum_size = Vector2(230, 0)
	avatar_opt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar_opt.tooltip_text = "Select which Recruitable PC or saved Adventurer spawns as your 3rd-person character across Krator worlds"
	KratorHostUI._style_btn(avatar_opt)
	avatar_opt.item_selected.connect(_on_avatar_preset_selected)
	av_row.add_child(avatar_opt)

	var b_pgrid := KratorHostUI._make_btn(
		"Preset Screen (P)  ▾",
		"Open the visual Character Preset Screen showing medium-size thumbnails and character names (P)"
	)
	b_pgrid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_pgrid.add_theme_color_override("font_color", Color(1.0, 0.92, 0.60))
	b_pgrid.add_theme_stylebox_override("normal", _sb(Color(0.25, 0.18, 0.08, 0.98), Color(0.88, 0.68, 0.28, 0.98), 5, 12, 6))
	b_pgrid.pressed.connect(func(): toggle_preset_picker_modal())
	av_row.add_child(b_pgrid)

	if KratorGalleryNav.res_exists("res://character_creator.tscn"):
		var b_cc := KratorHostUI._make_btn(
			"Character Creator  →",
			"Open the 3D Character Creator to customize faces, bodies, hairstyles & Recruitable PC presets"
		)
		b_cc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b_cc.add_theme_color_override("font_color", Color(0.86, 1.0, 0.76))
		b_cc.add_theme_stylebox_override("normal", _sb(Color(0.14, 0.24, 0.11, 0.98), Color(0.52, 0.82, 0.36, 0.98), 5, 12, 6))
		b_cc.pressed.connect(_open_character_creator)
		av_row.add_child(b_cc)

	if KratorGalleryNav.res_exists("res://character_lab.tscn"):
		var b_spar := KratorHostUI._make_btn(
			"Spar Preset  →",
			"Test your Active Avatar preset in a 1v1 Kenshi+ Sparring Ring duel!"
		)
		b_spar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b_spar.add_theme_color_override("font_color", Color(1.0, 0.84, 0.74))
		b_spar.add_theme_stylebox_override("normal", _sb(Color(0.30, 0.12, 0.09, 0.98), Color(0.88, 0.44, 0.32, 0.95), 5, 12, 6))
		b_spar.pressed.connect(_open_spar_active_preset)
		av_row.add_child(b_spar)

	_refresh_avatar_selector()

	# Toolbar
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _sb(PANEL, BORDER, 6, 10, 8))
	col.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	bar.add_child(row)
	search = LineEdit.new()
	search.placeholder_text = "Search builds: name, source, tag…  (Enter opens first, Esc clears)"
	search.custom_minimum_size = Vector2(300, 0)
	search.clear_button_enabled = true
	search.text_changed.connect(func(_t: String): _refresh())
	search.text_submitted.connect(func(_t: String): _open_first())
	row.add_child(search)
	var sb_all := KratorHostUI._make_btn("All", "Every register", true)
	sb_all.pressed.connect(func(): _set_section(""))
	section_btns[""] = sb_all
	row.add_child(sb_all)
	for s in KratorGalleryNav.SECTIONS:
		var key := str(s["key"])
		var b := KratorHostUI._make_btn(str(s["title"]), str(s["note"]), true)
		if key == "lab":
			b.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
		b.pressed.connect(func(): _set_section(key))
		section_btns[key] = b
		row.add_child(b)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var br := KratorHostUI._make_btn("Ready only", "Hide builds whose data is not in this checkout yet", true)
	br.toggled.connect(func(on: bool):
		ready_only = on
		_refresh()
	)
	row.add_child(br)

	# Cards
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)

	status_lbl = Label.new()
	status_lbl.add_theme_font_size_override("font_size", 12)
	status_lbl.add_theme_color_override("font_color", MUTED)
	status_lbl.text = "Click a card to open it, or press 'Character Studio ▾' (C), 'Labs & Tools' (L), 'Biomes Testbed ▾' (B), or 'Krator Objects ▾' (O)."
	col.add_child(status_lbl)

	# Alphabetical Biomes & Stations Navigation Menu overlay
	biomes_nav = BiomeTestbedNav.build_nav_drawer(
		"BIOME LOOK TESTBED — ALPHABETICAL BIOMES & STATIONS (A → Z)",
		func(bid: String, sid: String) -> void:
			_status("Opening Biome Testbed: %s / %s…" % [bid, sid])
			BiomeTestbedNav.open_station(get_tree(), bid, sid),
		func() -> void: toggle_biomes_nav(false),
		true,
		func() -> void: BiomeTestbedNav.open_station(get_tree(), "xanadu", "steppe")
	)
	var nav_panel: PanelContainer = biomes_nav["panel"]
	nav_panel.anchor_left = 0.5
	nav_panel.anchor_right = 0.5
	nav_panel.anchor_top = 0.0
	nav_panel.anchor_bottom = 1.0
	nav_panel.offset_left = -440.0
	nav_panel.offset_right = 440.0
	nav_panel.offset_top = 88.0
	nav_panel.offset_bottom = -28.0
	add_child(nav_panel)

	# Alphabetical Krator Objects Navigation Menu overlay
	objects_nav = ObjectsNav.build_nav_drawer(
		"KRATOR OBJECTS — ALPHABETICAL COLLECTIONS & ITEMS (A → Z)",
		func(cid: String, pkey: String, walk: bool) -> void:
			_status("Opening Krator Objects: %s%s…" % [cid, (" / " + pkey if pkey != "" else "")])
			ObjectsNav.open_object(get_tree(), cid, pkey, walk),
		func() -> void: toggle_objects_nav(false),
		true,
		func() -> void: ObjectsNav.open_object(get_tree(), "ringsea", "")
	)
	var obj_panel: PanelContainer = objects_nav["panel"]
	obj_panel.anchor_left = 0.5
	obj_panel.anchor_right = 0.5
	obj_panel.anchor_top = 0.0
	obj_panel.anchor_bottom = 1.0
	obj_panel.offset_left = -460.0
	obj_panel.offset_right = 460.0
	obj_panel.offset_top = 88.0
	obj_panel.offset_bottom = -28.0
	add_child(obj_panel)


func toggle_biomes_nav(force_state: Variant = null) -> void:
	if biomes_nav.is_empty():
		return
	var panel: PanelContainer = biomes_nav["panel"]
	var next_vis: bool = bool(force_state) if force_state is bool else not panel.visible
	if next_vis and not objects_nav.is_empty() and (objects_nav["panel"] as Control).visible:
		toggle_objects_nav(false)
	panel.visible = next_vis
	if btn_biomes_nav != null and btn_biomes_nav.button_pressed != next_vis:
		btn_biomes_nav.set_pressed_no_signal(next_vis)
	if next_vis:
		var rf: Callable = biomes_nav["refresh"]
		rf.call("", "")
		if _shot_path == "":
			(biomes_nav["search"] as LineEdit).grab_focus.call_deferred()


func toggle_objects_nav(force_state: Variant = null) -> void:
	if objects_nav.is_empty():
		return
	var panel: PanelContainer = objects_nav["panel"]
	var next_vis: bool = bool(force_state) if force_state is bool else not panel.visible
	if next_vis and not biomes_nav.is_empty() and (biomes_nav["panel"] as Control).visible:
		toggle_biomes_nav(false)
	panel.visible = next_vis
	if btn_objects_nav != null and btn_objects_nav.button_pressed != next_vis:
		btn_objects_nav.set_pressed_no_signal(next_vis)
	if next_vis:
		var rf: Callable = objects_nav["refresh"]
		rf.call("", "")
		if _shot_path == "":
			(objects_nav["search"] as LineEdit).grab_focus.call_deferred()


func _popup_studio_menu() -> void:
	if studio_popup == null or btn_studio_menu == null:
		return
	toggle_biomes_nav(false)
	toggle_objects_nav(false)
	var gp := btn_studio_menu.global_position
	var sz := btn_studio_menu.size
	studio_popup.popup(Rect2i(Vector2i(int(gp.x), int(gp.y + sz.y + 4.0)), Vector2i(420, 0)))


func _on_studio_menu_id_pressed(menu_id: int) -> void:
	for item in STUDIO_MENU_ITEMS:
		if int(item.get("id", -1)) == menu_id:
			var eid := str(item.get("entry_id", ""))
			if eid == "__filter_labs__":
				_set_section("lab")
				return
			_launch_by_id(eid, {
				"id": eid,
				"name": str(item.get("label", eid)).split("—")[0].strip_edges(),
				"scene": str(item.get("scene", "res://character_lab.tscn")),
				"tab": str(item.get("tab", "")),
			})
			return


func _launch_by_id(entry_id: String, fallback: Dictionary = {}) -> void:
	var found := KratorGalleryNav.find_entry(entry_id, entries)
	if not found.is_empty():
		open(found)
		return
	if not fallback.is_empty():
		KratorGalleryNav.open_entry(get_tree(), fallback)


func _set_section(key: String) -> void:
	section_filter = key
	_refresh()
	scroll.scroll_vertical = 0


func matches(e: Dictionary, q: String) -> bool:
	if section_filter != "" and str(e.get("section", "")) != section_filter:
		return false
	if ready_only and not bool(e.get("ready", false)):
		return false
	if q == "":
		return true
	var hay := " ".join([
		str(e.get("name", "")),
		str(e.get("subtitle", "")),
		str(e.get("source", "")),
		str(e.get("tag", "")),
		str(e.get("badge", "")),
		str(e.get("blurb", "")),
		str(e.get("id", "")),
	]).to_lower()
	for w in q.to_lower().split(" ", false):
		if not hay.contains(w):
			return false
	return true


func _refresh() -> void:
	var sec_totals := {}
	for s in KratorGalleryNav.SECTIONS:
		sec_totals[str(s["key"])] = 0
	for e0 in entries:
		var sk := str(e0.get("section", ""))
		if sec_totals.has(sk) and (not ready_only or bool(e0.get("ready", false))):
			sec_totals[sk] = int(sec_totals[sk]) + 1
	if section_btns.has(""):
		var total_vis := 0
		for sk2 in sec_totals:
			total_vis += int(sec_totals[sk2])
		(section_btns[""] as Button).text = "All (%d)" % total_vis
	for s2 in KratorGalleryNav.SECTIONS:
		var k2 := str(s2["key"])
		if section_btns.has(k2):
			(section_btns[k2] as Button).text = "%s (%d)" % [str(s2["title"]), int(sec_totals.get(k2, 0))]
	for k in section_btns:
		section_btns[k].button_pressed = (k == section_filter)
	for c in body.get_children():
		c.queue_free()
	cards.clear()
	var q := search.text.strip_edges() if search != null else ""
	var shown := 0
	var n_ready := 0
	for e in entries:
		if bool(e.get("ready", false)):
			n_ready += 1
	for s in KratorGalleryNav.SECTIONS:
		var key := str(s["key"])
		var list: Array = []
		for e in entries:
			if str(e.get("section", "")) == key and matches(e, q):
				list.append(e)
		if list.is_empty():
			continue
		var h := Label.new()
		h.text = "%s  (%d)" % [str(s["title"]).to_upper(), list.size()]
		h.add_theme_font_size_override("font_size", 16)
		h.add_theme_color_override("font_color", BRASS)
		body.add_child(h)
		var note := Label.new()
		note.text = str(s["note"])
		note.add_theme_font_size_override("font_size", 12)
		note.add_theme_color_override("font_color", MUTED)
		body.add_child(note)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 10)
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(flow)
		for e in list:
			var card := _card(e)
			flow.add_child(card)
			cards.append({"entry": e, "node": card})
			shown += 1
	if shown == 0:
		var none := Label.new()
		none.text = "No build matches \"%s\"." % q
		none.add_theme_color_override("font_color", MUTED)
		body.add_child(none)
	count_lbl.text = "%d ported builds & labs, %d ready to open in this checkout%s" % [entries.size(), n_ready,
		("  —  showing %d" % shown) if shown != entries.size() else ""]


static var _thumb_cache: Dictionary = {}


static func _load_card_thumb(id: String) -> Texture2D:
	var p := "%s/%s.jpg" % [THUMB_DIR, id.replace(":", "_")]
	if _thumb_cache.has(p):
		return _thumb_cache[p] as Texture2D
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	if img == null or img.is_empty():
		return null
	var tex := ImageTexture.create_from_image(img)
	_thumb_cache[p] = tex
	return tex


func _card(e: Dictionary) -> Control:
	var ready := bool(e.get("ready", false))
	var has_accent: bool = e.get("accent") is Color
	var accent_col: Color = (e["accent"] as Color) if has_accent else BRASS
	var thumb_tex := _load_card_thumb(str(e.get("id", "")))
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(376, 368 if thumb_tex != null else 184)
	var border_c := (Color(accent_col.r, accent_col.g, accent_col.b, 0.72) if has_accent else BORDER) if ready else Color(0.35, 0.28, 0.22, 0.7)
	p.add_theme_stylebox_override("panel", _sb(PANEL, border_c, 8, 12, 9))
	p.tooltip_text = str(e.get("id", ""))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	if thumb_tex != null:
		var img_wrap := PanelContainer.new()
		img_wrap.add_theme_stylebox_override("panel", _sb(Color(0.05, 0.045, 0.04, 1.0), border_c.darkened(0.2), 5, 2, 2))
		var tr := TextureRect.new()
		tr.texture = thumb_tex
		tr.custom_minimum_size = Vector2(348, 148)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_meta("has_picture", true)
		img_wrap.add_child(tr)
		v.add_child(img_wrap)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	v.add_child(top)
	var nm := Label.new()
	nm.text = str(e.get("name", e.get("id", "?")))
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(220, 0)
	nm.add_theme_font_size_override("font_size", 15)
	nm.add_theme_color_override("font_color", INK if ready else MUTED)
	top.add_child(nm)
	var badge_txt := str(e.get("badge", e.get("tag", "")))
	if badge_txt != "":
		var badge_bg := Color(accent_col.r * 0.25, accent_col.g * 0.25, accent_col.b * 0.25, 0.96) if has_accent else Color(0.30, 0.22, 0.10)
		var badge_fg := accent_col.lightened(0.18) if has_accent else BRASS
		top.add_child(_badge(badge_txt, badge_bg, badge_fg))
	if not ready:
		top.add_child(_badge("needs data", Color(0.32, 0.12, 0.08), Color(1.0, 0.62, 0.45)))
	var subtitle_txt := str(e.get("subtitle", "")).strip_edges()
	if subtitle_txt != "":
		var sub_l := Label.new()
		sub_l.text = subtitle_txt
		sub_l.clip_text = true
		sub_l.add_theme_font_size_override("font_size", 11)
		sub_l.add_theme_color_override("font_color", accent_col.lightened(0.12) if ready else MUTED)
		v.add_child(sub_l)
	var bl := Label.new()
	bl.text = str(e.get("blurb", ""))
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size = Vector2(348, 0)
	bl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bl.add_theme_font_size_override("font_size", 12)
	bl.add_theme_color_override("font_color", Color(0.84, 0.80, 0.72))
	bl.max_lines_visible = 3 if subtitle_txt != "" else 4
	v.add_child(bl)
	var meta := PackedStringArray()
	if str(e.get("source", "")) != "":
		meta.append(str(e["source"]))
	if float(e.get("mb", 0.0)) > 0.05:
		meta.append("%.1f MB" % float(e["mb"]))
	if int(e.get("tris", 0)) > 0:
		meta.append("%s tris" % _thousands(int(e["tris"])))
	if int(e.get("records", 0)) > 0:
		meta.append("%s records" % _thousands(int(e["records"])))
	var ml := Label.new()
	ml.text = "  ·  ".join(meta)
	ml.clip_text = true
	ml.add_theme_font_size_override("font_size", 11)
	ml.add_theme_color_override("font_color", MUTED)
	v.add_child(ml)
	var act := HBoxContainer.new()
	v.add_child(act)
	if ready:
		var b := KratorHostUI._make_btn("Open in Godot  →", "Open %s (%s)" % [str(e.get("name", "")), str(e.get("scene", ""))])
		b.add_theme_color_override("font_color", Color(1.0, 0.90, 0.60))
		b.pressed.connect(func(): open(e))
		act.add_child(b)
		if str(e.get("id", "")) == "biome:testbed":
			var b_st := KratorHostUI._make_btn("Stations Menu (A→Z) ▾", "Browse all 18 biomes alphabetically and jump directly to any station")
			b_st.add_theme_color_override("font_color", Color(0.86, 0.98, 0.68))
			b_st.pressed.connect(func(): toggle_biomes_nav(true))
			act.add_child(b_st)
		elif str(e.get("id", "")) in ["lab:character_creator", "lab:characters"]:
			var b_sp := KratorHostUI._make_btn("Spar Preset  →", "Launch Kenshi+ Sparring Arena with your Active Avatar preset")
			b_sp.add_theme_color_override("font_color", Color(1.0, 0.84, 0.72))
			b_sp.pressed.connect(_open_spar_active_preset)
			act.add_child(b_sp)
	else:
		var hint := str(e.get("lfs_hint", ""))
		var b2 := KratorHostUI._make_btn("Copy fetch command", hint)
		b2.pressed.connect(func():
			DisplayServer.clipboard_set(hint)
			_status("Copied: %s   (run it in the repo root, then reopen the Gallery)" % hint)
		)
		act.add_child(b2)
		var b3 := KratorHostUI._make_btn("Try anyway", "Open it without the data: the scene says what is missing")
		b3.pressed.connect(func(): open(e))
		act.add_child(b3)
	return p


static func _thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


func _badge(txt: String, bg: Color, fg: Color) -> Control:
	var pc := PanelContainer.new()
	pc.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pc.add_theme_stylebox_override("panel", _sb(bg, fg.darkened(0.3), 4, 6, 2))
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", fg)
	pc.add_child(l)
	return pc


func _refresh_avatar_selector() -> void:
	if avatar_opt == null:
		return
	var st := PlayerAvatar.load_store()
	var sel_id := String(st.get("selected_id", ""))
	var list: Array = st.get("presets", [])
	avatar_opt.clear()
	_avatar_ids.clear()
	var sel_idx := 0
	for i in list.size():
		var p: Dictionary = list[i]
		var pid := String(p.get("id", ""))
		var cmeta := PlayerAvatar.get_culture_meta(String(p.get("culture", "jimjam")))
		var short_cult := String(cmeta.get("label", p.get("culture", ""))).split("(")[0].strip_edges()
		var pc_tag := "[PC] " if String(p.get("preset_kind", "")) == "pc" else ""
		var star := "★ " if pid == sel_id else ""
		avatar_opt.add_item("%s%s%s (%s)" % [star, pc_tag, String(p.get("name", "Wayfarer")), short_cult])
		_avatar_ids.append(pid)
		if pid == sel_id:
			sel_idx = i
	if avatar_opt.item_count > 0:
		avatar_opt.select(sel_idx)
	var act := PlayerAvatar.get_active_preset()
	if avatar_thumb_rect != null:
		avatar_thumb_rect.texture = PlayerAvatar.get_preset_thumbnail_texture(act)
	if avatar_name_lbl != null:
		avatar_name_lbl.text = String(act.get("name", "Wayfarer"))
	if avatar_meta_lbl != null:
		avatar_meta_lbl.text = "%s  ·  %s" % [
			String(act.get("subtitle", "Adventurer")),
			String(act.get("gender", "male")).capitalize()
		]
	if preset_picker_modal != null and preset_picker_modal.visible:
		_rebuild_preset_picker_grid()


func _on_avatar_preset_selected(idx: int) -> void:
	if idx < 0 or idx >= _avatar_ids.size():
		return
	var pid := _avatar_ids[idx]
	PlayerAvatar.set_active_preset_id(pid)
	_refresh_avatar_selector()
	var act := PlayerAvatar.get_active_preset()
	_status("Active world-spawn character set to: %s (%s)" % [String(act.get("name", "")), String(act.get("subtitle", ""))])


func toggle_preset_picker_modal(force_val: Variant = null) -> void:
	if preset_picker_modal == null:
		_build_preset_picker_modal()
	var next_on := (not preset_picker_modal.visible) if force_val == null else bool(force_val)
	preset_picker_modal.visible = next_on
	if next_on:
		_rebuild_preset_picker_grid()


func _build_preset_picker_modal() -> void:
	preset_picker_modal = PanelContainer.new()
	preset_picker_modal.visible = false
	preset_picker_modal.anchor_left = 0.0
	preset_picker_modal.anchor_right = 1.0
	preset_picker_modal.anchor_top = 0.0
	preset_picker_modal.anchor_bottom = 1.0
	preset_picker_modal.offset_left = 48.0
	preset_picker_modal.offset_right = -48.0
	preset_picker_modal.offset_top = 56.0
	preset_picker_modal.offset_bottom = -36.0
	preset_picker_modal.add_theme_stylebox_override("panel", _sb(Color(0.072, 0.064, 0.050, 0.985), Color(0.88, 0.68, 0.28, 0.96), 8, 18, 14))
	add_child(preset_picker_modal)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	preset_picker_modal.add_child(vb)

	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 10)
	vb.add_child(mh)
	var m_ttl := Label.new()
	m_ttl.text = "CHARACTER PRESET SCREEN — CHOOSE WORLD SPAWN AVATAR"
	m_ttl.add_theme_font_size_override("font_size", 17)
	m_ttl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.50))
	m_ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mh.add_child(m_ttl)

	var b_edit := KratorHostUI._make_btn("Customize in 3D Creator →", "Open the 3D Character Creator for the selected preset")
	b_edit.add_theme_color_override("font_color", Color(0.86, 1.0, 0.76))
	b_edit.pressed.connect(func():
		toggle_preset_picker_modal(false)
		_open_character_creator()
	)
	mh.add_child(b_edit)

	var b_cls := KratorHostUI._make_btn("Close (P / Esc)", "Close Character Preset Screen")
	b_cls.add_theme_color_override("font_color", Color(1.0, 0.82, 0.72))
	b_cls.pressed.connect(func(): toggle_preset_picker_modal(false))
	mh.add_child(b_cls)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	preset_picker_grid = GridContainer.new()
	preset_picker_grid.columns = 5
	preset_picker_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_picker_grid.add_theme_constant_override("h_separation", 12)
	preset_picker_grid.add_theme_constant_override("v_separation", 12)
	sc.add_child(preset_picker_grid)


func _rebuild_preset_picker_grid() -> void:
	if preset_picker_grid == null:
		return
	for ch in preset_picker_grid.get_children():
		ch.queue_free()
	var st := PlayerAvatar.load_store()
	var active_id := String(st.get("selected_id", ""))
	var list: Array = st.get("presets", [])
	for pv in list:
		if not (pv is Dictionary):
			continue
		var p: Dictionary = pv
		var pid := String(p.get("id", ""))
		var is_act := (pid == active_id)
		var is_pc := String(p.get("preset_kind", "")) == "pc"
		var b_col := Color(1.0, 0.88, 0.44) if is_act else (Color(0.68, 0.50, 0.24, 0.90) if is_pc else BORDER)
		var bg_c := Color(0.18, 0.145, 0.088, 0.98) if is_act else PANEL

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(186.0, 268.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _sb(bg_c, b_col, 6, 8, 8))

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var img_f := PanelContainer.new()
		img_f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		img_f.add_theme_stylebox_override("panel", _sb(Color(0.055, 0.05, 0.045, 0.98), b_col.darkened(0.15), 5, 2, 2))
		cv.add_child(img_f)

		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(168.0, 204.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.texture = PlayerAvatar.get_preset_thumbnail_texture(p)
		img_f.add_child(tr)

		var nm := Label.new()
		nm.text = ("★ " if is_act else "") + String(p.get("name", "Wayfarer"))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.max_lines_visible = 2
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm.add_theme_font_size_override("font_size", 13)
		nm.add_theme_color_override("font_color", Color(1.0, 0.90, 0.48) if is_act else INK)
		cv.add_child(nm)

		var sub := Label.new()
		sub.text = String(p.get("subtitle", ""))
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.clip_text = true
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", Color(0.84, 0.92, 0.72) if is_pc else MUTED)
		cv.add_child(sub)

		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.pressed.connect(func():
			PlayerAvatar.set_active_preset_id(pid)
			toggle_preset_picker_modal(false)
			_refresh_avatar_selector()
			_status("★ Active world-spawn avatar set to: %s" % String(p.get("name", "")))
		)
		card.add_child(hit)
		preset_picker_grid.add_child(card)


func _open_character_creator() -> void:
	for e in entries:
		if str(e.get("id", "")) == "lab:character_creator":
			open(e)
			return
	KratorGalleryNav.open_entry(get_tree(), {
		"id": "lab:character_creator",
		"name": "Character Presets & World Avatar Creator",
		"scene": "res://character_creator.tscn",
	})


func _open_spar_active_preset() -> void:
	var act := PlayerAvatar.get_active_preset()
	KratorGalleryNav.open_entry(get_tree(), {
		"id": "lab:character_creator_spar",
		"name": "Sparring Arena — " + String(act.get("name", "Adventurer")),
		"scene": "res://character_lab.tscn",
		"mode": "combat",
		"preset": "player_preset_duel",
		"user_preset_id": String(act.get("id", "")),
	})


func open(e: Dictionary) -> void:
	_status("Opening %s…" % str(e.get("name", "")))
	KratorGalleryNav.open_entry(get_tree(), e)


func _open_first() -> void:
	for c in cards:
		if bool(c["entry"].get("ready", false)):
			open(c["entry"])
			return
	_status("No ready build matches the search.")


func _status(t: String) -> void:
	status_lbl.text = t
	_status_t = 6.0


func _process(dt: float) -> void:
	if _status_t > 0.0:
		_status_t -= dt
	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 6:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_SHOT " + abs_p)
			_shot_path = ""
			get_tree().quit(0)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var kc := (ev as InputEventKey).keycode
		if kc == KEY_ESCAPE:
			if preset_picker_modal != null and preset_picker_modal.visible:
				toggle_preset_picker_modal(false)
				return
			if not objects_nav.is_empty() and (objects_nav["panel"] as Control).visible:
				toggle_objects_nav(false)
				return
			if not biomes_nav.is_empty() and (biomes_nav["panel"] as Control).visible:
				toggle_biomes_nav(false)
				return
			search.text = ""
			_refresh()
		elif kc == KEY_P and (search == null or not search.has_focus()):
			toggle_preset_picker_modal()
		elif kc == KEY_B and (search == null or not search.has_focus()):
			toggle_biomes_nav()
		elif kc == KEY_O and (search == null or not search.has_focus()):
			toggle_objects_nav()
		elif kc == KEY_C and (search == null or not search.has_focus()):
			_popup_studio_menu()
		elif kc == KEY_L and (search == null or not search.has_focus()):
			_set_section("lab" if section_filter != "lab" else "")
		elif kc == KEY_N and (search == null or not search.has_focus()):
			var fo := get_viewport().gui_get_focus_owner()
			if not (fo is LineEdit):
				_open_character_creator()


func _input(ev: InputEvent) -> void:
	# Esc inside the search box clears it too (the LineEdit keeps the key from _unhandled_input)
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev as InputEventKey).keycode == KEY_ESCAPE and search.has_focus():
		search.text = ""
		_refresh()
		get_viewport().set_input_as_handled()
