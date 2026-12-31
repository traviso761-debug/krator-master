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
	ok("Characters + Combat holds the Thunderdome hero card, Character Creator and labs", int(held["characters"]) >= 8, str(held["characters"]))
	var char_groups: Array = (((home.get("tiles") as Dictionary)["characters"] as Dictionary)["q"] as Dictionary)["groups"]
	var td_first := not char_groups.is_empty() and str((char_groups[0] as Dictionary).get("kind", "")) == "hero" \
		and ((char_groups[0] as Dictionary).get("entries", []) as Array).has("native:thunderdome-arena")
	var compact_hero := (((home.get("tiles") as Dictionary)["characters"] as Dictionary)["compact"] as Node).find_child("CompactHero_native_thunderdome-arena", true, false) as Button
	home.call("maximize", "character", true)
	var char_screen_btns: Array = []
	_buttons(((home.get("tiles") as Dictionary)["character"] as Dictionary)["holder"], char_screen_btns)
	var td_on_char_screen := char_screen_btns.any(func(b: BaseButton) -> bool: return b is Button and (b as Button).text.contains("Thunderdome"))
	home.call("restore")
	_settle()
	ok("The Thunderdome stands prominently at the top of Characters + Combat and on the Characters screen", td_first and compact_hero != null and td_on_char_screen)
	var world_groups: Array = (((home.get("tiles") as Dictionary)["world"] as Dictionary)["q"] as Dictionary)["groups"]
	var w_t0 := str((world_groups[0] as Dictionary).get("title", "")) if world_groups.size() > 0 else ""
	var w_t1 := str((world_groups[1] as Dictionary).get("title", "")) if world_groups.size() > 1 else ""
	var items_added: Array = (home.call("_group_items", world_groups[0]) as Array) if world_groups.size() > 0 else []
	var items_updated: Array = (home.call("_group_items", world_groups[1]) as Array) if world_groups.size() > 1 else []
	var n_added := items_added.size()
	var n_updated := items_updated.size()
	ok("Biomes + World leads with Recently added (%d) and Recently updated (%d) sections" % [n_added, n_updated],
		w_t0 == "Recently added" and w_t1 == "Recently updated" and n_added >= 5 and n_updated >= 5, "%s, %s" % [w_t0, w_t1])
	var sorted_recent := true
	for lst: Array in [items_added, items_updated]:
		for ri in range(lst.size()):
			var ts_here := int((lst[ri] as Dictionary).get("ts", 0))
			if ts_here <= 0 or (ri > 0 and ts_here > int((lst[ri - 1] as Dictionary).get("ts", 0))):
				sorted_recent = false
	ok("Recently added and Recently updated are sorted most-recent-first", sorted_recent,
		"top added=%d, top updated=%d" % [int((items_added[0] as Dictionary).get("ts", 0)) if n_added > 0 else 0, int((items_updated[0] as Dictionary).get("ts", 0)) if n_updated > 0 else 0])
	ok("Kits, Fauna + Objects holds the kits, vehicles, fauna and objects", int(held["kits"]) >= 60, str(held["kits"]))
	ok("the character screen lists the saved characters and what to do with one", int(held["character"]) >= 4, str(held["character"]))
	# the arcologies on the kits page (the owner, 2026-12-28): the great ones, and every one of the Menagerie's
	var arc := {}
	for g_v: Variant in ((((home.get("tiles") as Dictionary)["kits"] as Dictionary)["q"] as Dictionary)["groups"] as Array):
		for it_v: Variant in (home.call("_group_items", g_v) as Array):
			var aid := str(((it_v as Dictionary)["entry"] as Dictionary).get("id", ""))
			if aid.begins_with("arcology:") or aid in ["native:forbidden-city", "native:strongbow", "native:arcology-menagerie"]:
				arc[aid] = bool(((it_v as Dictionary)["entry"] as Dictionary).get("ready", false))
	ok("the kits page holds the arcologies, great and small, and not the one that is never named", arc.size() >= 50 and arc.has("native:forbidden-city") and not arc.has("arcology:hub01"),
		"%d, %d of them ready" % [arc.size(), arc.values().count(true)])
	# nothing left out (the owner, 2026-12-28): every entry of the Gallery is on one of the areas but the two ruled out
	var shown := {}
	for tid: String in ["characters", "world", "kits"]:
		for g_v: Variant in ((((home.get("tiles") as Dictionary)[tid] as Dictionary)["q"] as Dictionary)["groups"] as Array):
			for it_v: Variant in (home.call("_group_items", g_v) as Array):
				shown[str(((it_v as Dictionary)["entry"] as Dictionary)["id"])] = true
				for ne_v: Variant in ((it_v as Dictionary).get("near", []) as Array):
					shown[str((ne_v as Dictionary)["id"])] = true
	var left: Array = []
	var named_hub := false
	var entries_n := 0
	for eid: String in (home.get("by_id") as Dictionary):
		entries_n += 1
		var nm := str(((home.get("by_id") as Dictionary)[eid] as Dictionary).get("name", ""))
		var ruled := eid == "arcology:parabola" or nm.containsn("Hub 01") or nm.containsn("Hub01")
		if not shown.has(eid) and not ruled:
			left.append(eid)
		elif shown.has(eid) and ruled:
			named_hub = true
	print("      page: ", ((((home.get("tiles") as Dictionary)["kits"] as Dictionary)["q"] as Dictionary)["groups"] as Array).map(func(g: Dictionary) -> String: return "%s (%d)" % [g["title"], (home.call("_group_items", g) as Array).size()]))
	ok("every one of the Gallery's %d entries is on an area" % entries_n, left.is_empty() and not named_hub, str(left))
	var shelved := 0
	for eid2: String in (home.get("by_id") as Dictionary):
		if eid2.begins_with("model:"):
			shelved += 1
	ok("the game's own model folders have cards, and so has a scene nobody listed", shelved >= 20 and shown.has("scene:battered_port") and shown.has("model:statues"), "%d shelves" % shelved)
	# the Dev / Party switch on the world area's title row (the owner, 2026-12-28)
	KGameMode.choice_path = "user://worlds_mode_test.txt"
	KGameMode.set_menu_choice("dev")
	var sw: Control = home.get("mode_switch")
	var wt: Dictionary = (home.get("tiles") as Dictionary)["world"]
	ok("the switch stands in the world area, at home and opened", sw != null and (wt["panel"] as Control).is_ancestor_of(sw) and sw.is_visible_in_tree()
		and (wt["panel"] as Control).get_global_rect().encloses(sw.get_global_rect()), str(sw.get_global_rect() if sw != null else Rect2()))
	(sw.get("party_btn") as Button).pressed.emit()
	ok("Party is kept for the next run, and the area says which worlds have one", FileAccess.get_file_as_string(KGameMode.choice_path) == "game"
		and (wt["blurb"] as Label).text.contains("Girder") and (wt["blurb"] as Label).text.contains("Mav"), (wt["blurb"] as Label).text)
	KGameMode.from_menu = KGameMode.menu_choice()
	var h1 := Node.new()
	root.add_child(h1)
	ok("a world opened from the menu starts in party mode", KGameMode.attach(h1).is_game())
	(sw.get("dev_btn") as Button).pressed.emit()
	KGameMode.from_menu = KGameMode.menu_choice()
	var h2 := Node.new()
	root.add_child(h2)
	ok("and in dev mode when Dev is chosen", not KGameMode.attach(h2, {"start": "game"}).is_game() and not (wt["blurb"] as Label).text.contains("Girder"))
	KGameMode.from_menu = ""
	h1.queue_free()
	h2.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(KGameMode.choice_path))
	KGameMode.choice_path = ""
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
