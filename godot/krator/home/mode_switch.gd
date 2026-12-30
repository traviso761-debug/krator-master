extends HBoxContainer
## THE DEV / PARTY SWITCH at the top of the worlds (the owner, 2026-12-28: "a toggle for party/game mode at the top of the worlds
## screen"): the home screen's Biomes + World area and the Gallery's header hold one each. It sets the mode a world opened from
## the menus starts in (KGameMode.menu_choice, kept between runs); F9 still changes it inside. A world without a party
## (KratorGalleryNav.PARTY_SCENES) opens in dev mode whatever it says, and the note says which have one.

signal changed(mode: String)

const ON := Color(1.0, 0.88, 0.52)
var dev_btn: Button
var party_btn: Button


func _init() -> void:
	name = "ModeSwitch"
	add_theme_constant_override("separation", 0)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var group := ButtonGroup.new()
	dev_btn = _make("Dev", "Worlds open in dev mode: the free camera and the build panels", group)
	party_btn = _make("Party", "Worlds that have a party open in party mode: you command it, as in the game. F9 changes it inside", group)
	dev_btn.pressed.connect(func() -> void: _choose("dev"))
	party_btn.pressed.connect(func() -> void: _choose("game"))
	refresh()


func _make(t: String, tip: String, group: ButtonGroup) -> Button:
	var b := Button.new()
	b.text = t
	b.tooltip_text = tip
	b.toggle_mode = true
	b.button_group = group
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(62.0, 0.0)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", Color(0.96, 0.93, 0.86, 0.65))
	b.add_theme_color_override("font_pressed_color", Color(0.12, 0.09, 0.05))
	b.add_theme_color_override("font_hover_pressed_color", Color(0.12, 0.09, 0.05))
	for s: Array in [["normal", Color(0.05, 0.05, 0.05, 0.55)], ["hover", Color(0.18, 0.16, 0.12, 0.8)], ["pressed", ON], ["hover_pressed", ON]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = s[1]
		sb.border_color = Color(ON.r, ON.g, ON.b, 0.7)
		sb.set_border_width_all(1)
		sb.content_margin_left = 10.0
		sb.content_margin_right = 10.0
		sb.content_margin_top = 4.0
		sb.content_margin_bottom = 4.0
		b.add_theme_stylebox_override(s[0], sb)
	add_child(b)
	return b


func refresh() -> void:
	var g := KGameMode.menu_choice() == "game"
	dev_btn.set_pressed_no_signal(not g)
	party_btn.set_pressed_no_signal(g)


func _choose(mode: String) -> void:
	KGameMode.set_menu_choice(mode)
	refresh()
	changed.emit(mode)


## what the choice means for these entries ("" in dev mode)
static func note(entries: Array) -> String:
	if KGameMode.menu_choice() != "game":
		return ""
	var names: Array[String] = []
	for e_v: Variant in entries:
		var e: Dictionary = e_v
		if KratorGalleryNav.PARTY_SCENES.has(str(e.get("scene", ""))):
			var n := str(e.get("name", "")).get_slice(" — ", 0).get_slice(" - ", 0)
			if not names.has(n):
				names.append(n)
	return "Party mode in %s. Every other world has no party yet and opens in dev mode." % ", ".join(names)
