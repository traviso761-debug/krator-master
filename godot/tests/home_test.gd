extends SceneTree
## The home screen (home.gd, data/home/home.json, krator/lore.gd), headless:
##   <godot> --headless --path godot --script res://tests/home_test.gd
## The saved characters in a strip across the top that scrolls without end, a thin menu bar under it, and four areas of
## four colours taking the rest, each showing its main things as small buttons; each maximizes to fill the window under
## the bars with its full list and restores; what the areas hold is on the Gallery's entries; the lore's terms give
## tooltips. PASS or FAIL per check; any FAIL exits 1.
const KratorLore := preload("res://krator/lore.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
var home: Control = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	home = (load("res://home.tscn") as PackedScene).instantiate() as Control
	root.add_child(home)
	# a headless window has no size of its own: the screen is laid out at 1600 x 900
	home.set_anchors_preset(Control.PRESET_TOP_LEFT)
	home.size = Vector2(1600.0, 900.0)


func _tile(id: String) -> PanelContainer:
	return ((home.get("tiles") as Dictionary)[id] as Dictionary)["panel"] as PanelContainer


func _settle() -> void:
	for k in range(40):
		home.call("_process", 0.05)


func _buttons(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is BaseButton:
			out.append(c)
		_buttons(c, out)


func _process(_dt: float) -> bool:
	f += 1
	if f < 6:
		return false
	# (not laid out by hand: the screen must come out right from its own frames)
	var order: Array = home.get("order")
	ok("four quadrants, in the order the owner gave them", order == ["characters", "world", "kits", "lore"], str(order))
	# the character strip across the top, the thin menu bar under it
	var strip := home.get("strip") as Control
	var menu := home.get("menu") as Control
	var presets: Array = home.get("strip_presets")
	var CW := float(home.get("CARD_W"))
	ok("the character strip runs across the top (%d characters), a thin menu bar under it" % presets.size(),
		strip.position.y < 12.0 and strip.size.x > home.size.x - 40.0 and strip.size.y <= 100.0 and presets.size() >= 3
		and menu.position.y >= strip.position.y + strip.size.y and menu.size.y <= 40.0, "%s %s / %s %s" % [str(strip.position), str(strip.size), str(menu.position), str(menu.size)])
	var names := {}
	for mb in menu.get_children():
		if mb is Button:
			names[(mb as Button).text] = true
	ok("the menu bar: Characters, Gallery, Options, Exit", names.has("Characters") and names.has("Gallery") and names.has("Options") and names.has("Exit"), str(names.keys()))
	# the strip has no end: scrolled past the last character, or back before the first, every card still shows one
	var wraps := true
	var seen := {}
	for off: float in [0.0, CW * float(presets.size()) + 40.0, -CW * 3.0 - 20.0, CW * 1000.0]:
		home.set("strip_to", off)
		home.set("strip_off", off)
		home.call("_layout")
		var shown := 0
		for c_v: Variant in (home.get("strip_cards") as Array):
			var cb := c_v as Button
			if not cb.visible:
				continue
			var at := int(cb.get_meta("shown"))
			if at < 0 or at >= presets.size() or (cb.find_child("Name", true, false) as Label).text == "":
				wraps = false
			if cb.position.x < strip.size.x and cb.position.x + cb.size.x > 0.0:
				shown += 1
				seen[at] = true
		if shown < int(strip.size.x / CW):
			wraps = false
	home.set("strip_to", 0.0)
	home.set("strip_off", 0.0)
	ok("the strip scrolls without end either way, full of cards wherever it stands", wraps, "%d of %d characters seen" % [seen.size(), presets.size()])
	var before := str(PlayerAvatar.load_store().get("selected_id", ""))
	var pick: Button = null
	for c_v2: Variant in (home.get("strip_cards") as Array):
		var cb2 := c_v2 as Button
		if cb2.visible and str((presets[int(cb2.get_meta("shown"))] as Dictionary).get("id", "")) != before:
			pick = cb2
			break
	var want := str((presets[int(pick.get_meta("shown"))] as Dictionary).get("id", "")) if pick != null else ""
	if pick != null:
		pick.pressed.emit()
	ok("a click on a card makes that character the one played", pick != null and str(PlayerAvatar.load_store().get("selected_id", "")) == want, want)
	PlayerAvatar.set_active_preset_id(before)
	home.call("_refresh_strip")
	# the four areas take the rest of the window
	var cols := {}
	var quads := {}
	var area := 0.0
	var top := menu.position.y + menu.size.y
	var under := true
	var small := {}
	for id: String in order:
		var p := _tile(id)
		cols[((home.get("tiles") as Dictionary)[id] as Dictionary)["color"]] = true
		area += p.size.x * p.size.y
		if p.position.y < top or p.position.y + p.size.y > home.size.y:
			under = false
		var c := p.position + p.size * 0.5
		quads["%d%d" % [int(c.x > home.size.x * 0.5), int(c.y > (home.size.y + top) * 0.5)]] = true
		var sb: Array = []
		_buttons(((home.get("tiles") as Dictionary)[id] as Dictionary)["compact"], sb)
		small[id] = sb.size()
	var rest := home.size.x * (home.size.y - top)
	ok("the four areas, each its own colour, one to a quadrant, take the rest of the window (%d %% of it)" % int(area / rest * 100.0),
		cols.size() == 4 and quads.size() == 4 and under and area / rest > 0.90, "%s" % str(_tile("characters").size))
	ok("each area shows its main things as small buttons at home, in a box that scrolls", int(small["characters"]) >= 6 and int(small["world"]) >= 10 and int(small["kits"]) >= 3 and int(small["lore"]) >= 2
		and ((home.get("tiles") as Dictionary)["world"] as Dictionary)["compact"] is ScrollContainer, str(small))
	var folded: Button = null
	var kb: Array = []
	_buttons(((home.get("tiles") as Dictionary)["kits"] as Dictionary)["compact"], kb)
	for b_k: Variant in kb:
		if (b_k as Button).text.contains("▸"):
			folded = b_k as Button
			break
	if folded != null:
		folded.pressed.emit()
		_settle()
	ok("a long list is one button at home (%s), and a click on it opens the area's full list" % (folded.text if folded != null else "none"), folded != null and str(home.get("maxed")) == "kits")
	home.call("restore")
	_settle()
	ok("the character screen is off the home view: it opens from the menu bar", not _tile("character").visible)
	# maximize and restore, each
	var full_ok := true
	var held := {}
	for id2: String in ["characters", "world", "kits", "lore", "character"]:
		home.call("maximize", id2)
		_settle()
		var p2 := _tile(id2)
		if p2.size.x < home.size.x - 60.0 or p2.size.y < home.size.y - top - 40.0 or p2.position.y < top or str(home.get("maxed")) != id2:
			full_ok = false
		for other: String in ["characters", "world", "kits", "lore", "character"]:
			if other != id2 and _tile(other).visible:
				full_ok = false
		var bs: Array = []
		_buttons(((home.get("tiles") as Dictionary)[id2] as Dictionary)["holder"], bs)
		held[id2] = bs.size()
		home.call("restore")
		_settle()
		if str(home.get("maxed")) != "" or not _tile("world").visible or _tile(id2).size.x > home.size.x * 0.5:
			full_ok = false
	ok("each area, and the character screen, maximizes to fill the window under the bars and restores", full_ok, str(held))
	ok("Characters + Combat holds the Character Creator and five labs", int(held["characters"]) >= 7, str(held["characters"]))
	ok("Kits, Fauna + Objects holds the kits, vehicles, fauna and objects", int(held["kits"]) >= 60, str(held["kits"]))
	ok("the character screen lists the saved characters and what to do with one", int(held["character"]) >= 4, str(held["character"]))
	# the world: provinces, majors with a picture or a tile and their minor places as links, biomes
	home.call("maximize", "world", true)
	var wb: Array = []
	_buttons(((home.get("tiles") as Dictionary)["world"] as Dictionary)["holder"], wb)
	var links := 0
	var pictures := 0
	var texts := PackedStringArray()
	for b_v: Variant in wb:
		if b_v is LinkButton:
			links += 1
			texts.append((b_v as LinkButton).text)
		else:
			for tr in (b_v as Node).find_children("*", "TextureRect", true, false):
				if (tr as Node).has_meta("has_picture"):
					pictures += 1
	ok("Biomes + World: %d minor places as plain links under their major settlement (Solta under Esper, the Resinmonger Estates under Mantis)" % links,
		links >= 6 and texts.has("Solta") and texts.has("Resinmonger Estates"), str(texts))
	ok("a major settlement with a picture on disk shows it (%d)" % pictures, pictures >= 1)
	var by_id: Dictionary = home.get("by_id")
	ok("Esper, Solta and Mantis are entries of the Gallery now", by_id.has("native:esper") and by_id.has("native:solta") and by_id.has("native:mantis"))
	home.call("restore")
	_settle()
	# lore
	var n_lore := KratorLore.entries().size()
	if n_lore == 0:
		print("SKIP  no encyclopedia at res://data/lore/encyclopedia.json yet")
	else:
		var bad := 0
		for e_v: Variant in KratorLore.entries():
			var e: Dictionary = e_v
			var txt := str(e.get("text", ""))
			if txt.contains("\n") or txt.length() > 600 or txt.length() < 80 or KratorLore.find(str(e.get("title", ""))).is_empty():
				bad += 1
		ok("the encyclopedia: %d entries, each one paragraph of at most 600 characters, found by its title" % n_lore, n_lore >= 40 and bad == 0, "%d bad" % bad)
		var first: Dictionary = KratorLore.entries()[0]
		var tip := KratorLore.tip(str(first.get("title", "")))
		ok("a lore term gives a tooltip: its title, then its paragraph wrapped", tip.begins_with(str(first.get("title", ""))) and tip.split("\n").size() >= 2)
		ok("a term the lore does not have gives none", KratorLore.tip("zzz-not-a-term") == "")
	print("home_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
