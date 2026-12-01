extends SceneTree
## The home screen (home.gd, data/home/home.json, krator/lore.gd), headless:
##   <godot> --headless --path godot --script res://tests/home_test.gd
## Four square areas of four colours, one a quadrant, and the character button between them; each maximizes to fill the
## window with what it holds and restores; what the areas hold is on the Gallery's entries; the lore's terms give
## tooltips. PASS or FAIL per check; any FAIL exits 1.
const KratorLore := preload("res://krator/lore.gd")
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
	var cols := {}
	var square := true
	var quads := {}
	for id: String in order:
		var p := _tile(id)
		cols[((home.get("tiles") as Dictionary)[id] as Dictionary)["color"]] = true
		if absf(p.size.x - p.size.y) > 1.0 or p.size.x < 300.0:
			square = false
		var c := p.position + p.size * 0.5
		quads["%d%d" % [int(c.x > home.size.x * 0.5), int(c.y > (home.size.y + 64.0) * 0.5)]] = true
	ok("each a large square (%d px at 1600x900), of its own colour, one to a quadrant" % int(_tile("characters").size.x), square and cols.size() == 4 and quads.size() == 4)
	var cb := _tile("character")
	var mid := cb.position + cb.size * 0.5
	ok("the character button stands where the four meet", absf(mid.x - home.size.x * 0.5) < 3.0 and cb.size.x >= 140.0 and cb.size.x < 220.0 and absf(cb.size.x - cb.size.y) < 1.0, "%s %s" % [str(mid), str(cb.size)])
	# maximize and restore, each
	var full_ok := true
	var held := {}
	for id2: String in ["characters", "world", "kits", "lore", "character"]:
		home.call("maximize", id2)
		_settle()
		var p2 := _tile(id2)
		if p2.size.x < home.size.x - 60.0 or p2.size.y < home.size.y - 110.0 or str(home.get("maxed")) != id2:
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
	ok("each area, and the character button, maximizes to fill the window and restores", full_ok, str(held))
	ok("Characters + Combat holds the Character Creator and five labs", int(held["characters"]) >= 7, str(held["characters"]))
	ok("Kits, Fauna + Objects holds the kits, vehicles, fauna and objects", int(held["kits"]) >= 60, str(held["kits"]))
	ok("the character button, maximized, lists the saved characters and what to do with one", int(held["character"]) >= 4, str(held["character"]))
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
