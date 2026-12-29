extends SceneTree
## New Game and Load Game (the owner, 2026-12-04), headless:
##   <godot> --headless --path godot --script res://tests/new_game_test.gd
## The origins (data/origins/origins.json, krator/korigins.gd): History Monk Novice, its text, Longsong, its clothes on
## either body with the look kept, its low stats in the fight spec, its kit (healing, water, food and the white belt).
## The saves (krator/kgame.gd): a new game written, listed, read back; what is not a game's is refused. The creator's Pick
## Origin panel (krator/origin_picker.gd) and Begin; the home screen's New Game and Load Game; the game in its place
## (krator/kgame_session.gd) on a stand-in host: the party, the kit, the opening text, F5's save and a load from it.
## A test preset store and save folder (the owner's are not touched). PASS or FAIL per check; any FAIL exits 1.

const KOrigins := preload("res://krator/korigins.gd")
const KGame := preload("res://krator/kgame.gd")
const KGameSession := preload("res://krator/kgame_session.gd")
const KPortrait := preload("res://krator/kportrait.gd")
const OriginPicker := preload("res://krator/origin_picker.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const STORE := "user://new_game_test_store.json"
const SAVES := "user://new_game_test_saves"
const TEXT := "After a long journey, you have arrived at Longsong, grand monastery of the Monks of History, where they have accepted you among their number. You must prove yourself before you are allowed more responsibility; talk to Brother Tenzin to progress in your training."
const NOVICE := "history_monk_novice"

var fails := 0
var passes := 0
var f := 0
var creator: Node3D = null
var home: Control = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _wipe_saves() -> void:
	var d := DirAccess.open(SAVES)
	if d != null:
		for fn: String in d.get_files():
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVES + "/" + fn))


## a stand-in for an esper.gd host: a party made on _make_party(""), a yaw, no sky
class Host extends Node3D:
	var party: Node3D = null
	var party_hud: Node = null
	var yaw := 0.4
	var sky: Variant = null
	var preset: Dictionary = {}

	func height_at(_x: float, _z: float) -> float:
		return 0.0

	func _make_party(_hero: String, who: Dictionary = {}) -> void:
		party = load("res://krator/party/kparty.gd").new()
		add_child(party)
		party.call("add_member", who if not who.is_empty() else {}, Vector3(3.0, 0.0, -2.0), 0.0)


func _initialize() -> void:
	PlayerAvatar.set_store_path_override(STORE)
	if FileAccess.file_exists(STORE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(STORE))
	KGame.save_dir = SAVES
	_wipe_saves()
	_data_checks()
	_save_checks()
	_picker_checks()


func _data_checks() -> void:
	var o := KOrigins.get_origin(NOVICE)
	ok("the first origin is History Monk Novice", not KOrigins.all().is_empty() and str((KOrigins.all()[0] as Dictionary).get("id", "")) == NOVICE and str(o.get("name", "")) == "History Monk Novice")
	ok("... its text the owner's, word for word", str(o.get("text", "")) == TEXT)
	var loc: Dictionary = o.get("location", {})
	ok("... it starts at Longsong (in Greater Xanadu, on its drawn ground)", str(loc.get("station", "")) == "longsong" and ResourceLoader.exists(str(loc.get("scene", ""))) and str(loc.get("label", "")).begins_with("Longsong")
		and str(loc["scene"]) == "res://xanadu_open.tscn" and (loc["args"] as Array) == ["--drawn"])
	ok("negative: an unknown origin is none", KOrigins.get_origin("nope").is_empty())
	# any people, either body: the origin's clothes, the look kept
	var base := PlayerAvatar.sanitize_preset({"id": "t_monk", "name": "Ayo Test", "culture": "xanadu", "gender": "male", "skin": "#5a3a24", "seed": 77})
	var m := KOrigins.apply_to_preset(base, NOVICE)
	ok("the novice's clothes on a man (shirt, wrap skirt, sandals; no hat, gloves or pack)", (m["outfit"] as Dictionary) == {"head": "-", "torso": "order_m_novice_shirt", "gloves": "-", "legs": "order_m_novice_skirt", "feet": "order_m_sandals", "back": "-"}, str(m["outfit"]))
	ok("... the look kept: people, skin, ancestry, name", m["culture"] == "xanadu" and m["skin"] == base["skin"] and m["ancestry"] == base["ancestry"] and m["name"] == "Ayo Test")
	base["gender"] = "female"
	var w := KOrigins.apply_to_preset(base, NOVICE)
	ok("... and a woman's", str((w["outfit"] as Dictionary)["torso"]) == "order_f_novice_shirt" and str((w["outfit"] as Dictionary)["feet"]) == "order_f_sandals")
	ok("negative: an unknown origin leaves the preset as it was", not KOrigins.apply_to_preset(base, "nope").has("outfit"))
	# every piece it names is in the item list and on the body's kit
	var all_there := true
	for g: String in ["male", "female"]:
		for sl: Variant in (o["gear"][g] as Dictionary):
			var pid := str(o["gear"][g][sl])
			if pid != "-" and not (KItems.has_item(pid) and FileAccess.file_exists("res://data/characters/pieces/mpfb_%s/%s.glb" % [g, pid])):
				all_there = false
	ok("its pieces are items, and drawn on both bodies", all_there)
	var mr := PlayerAvatar.build_kchar_record(PlayerAvatar.sanitize_preset(m), PlayerAvatar.get_kit_dict("mpfb_male"))
	ok("... the man's figure wears them (the record's armour)", str(mr["armour"].get("torso")) == "order_m_novice_shirt" and str(mr["armour"].get("legs")) == "order_m_novice_skirt" and mr["armour"].get("head") == null, str(mr["armour"]))
	# low stats
	var sp := PlayerAvatar.build_combat_spec_from_preset(PlayerAvatar.sanitize_preset(m))
	ok("low stats: the origin's in the fight spec (martial arts 32, strength 40)", float(sp["stats"]["martial_arts"]) == 32.0 and float(sp["stats"]["strength"]) == 40.0)
	var sp0 := PlayerAvatar.build_combat_spec_from_preset(PlayerAvatar.sanitize_preset(base))
	ok("negative: a preset with no origin keeps the build's (martial arts %.0f)" % float(sp0["stats"]["martial_arts"]), float(sp0["stats"]["martial_arts"]) >= 56.0)
	ok("the preset store keeps the origin and its stats", str(PlayerAvatar.sanitize_preset(m).get("origin", "")) == NOVICE and PlayerAvatar.sanitize_preset(m).has("stats"))
	# the kit
	var inv := KInventory.new(40.0)
	var left := KOrigins.fill_inventory(inv, NOVICE)
	ok("the kit, all of it carried: a white belt, 4 bandages, 3 rations, 2 bread, a waterskin", left == 0 and inv.count("white_belt") == 1 and inv.count("bandage") == 4 and inv.count("ration") == 3 and inv.count("bread") == 2 and inv.count("waterskin") == 1)
	ok("... the white belt an item of its own (the rank)", KItems.label("white_belt") == "White belt" and str(KItems.get_item("white_belt").get("rank", "")) == "novice")
	ok("... healing (bandages tend wounds), water and food", KCombatUses.USES["tend"]["needs"]["item"].has("bandage") and KItems.category("ration") == "food" and KItems.category("bread") == "food")
	ok("... the picker's gear lines name them", " ".join(KOrigins.gear_lines(NOVICE, "male")).contains("White belt") and " ".join(KOrigins.gear_lines(NOVICE, "male")).contains("Novice's Saffron Monastic Shirt"))


	# the caravaneer (the owner, 2026-12-29: "add a caravaneer origin that starts in the caravanserai of erewhon")
	var c := KOrigins.get_origin("caravaneer")
	var cl: Dictionary = c.get("location", {})
	ok("the caravaneer starts in Erehwon's caravanserai, in Greater Xanadu", str(cl.get("station", "")) == "erehwon" and str(cl.get("scene", "")) == "res://xanadu_open.tscn"
		and str(cl.get("label", "")).contains("caravanserai") and str((cl.get("spot", {}) as Dictionary).get("town", "")) == "erehwon")
	var drawn := true
	for g2: String in ["male", "female"]:
		for sl2: Variant in (c["gear"][g2] as Dictionary):
			var pid2 := str(c["gear"][g2][sl2])
			if not (KItems.has_item(pid2) and str(KItems.get_item(pid2).get("slot", "")) == str(sl2) and FileAccess.file_exists("res://data/characters/pieces/mpfb_%s/%s.glb" % [g2, pid2])):
				drawn = false
				print("  missing: ", pid2)
	ok("... in a caravan's clothes, items and drawn on both bodies", drawn and (c["gear"]["male"] as Dictionary).size() == 6)
	var inv2 := KInventory.new(44.0)
	ok("... with tea, food, water, bandages and a yak", KOrigins.fill_inventory(inv2, "caravaneer") == 0 and inv2.count("tea_brick") == 6 and inv2.count("ration") == 6
		and inv2.count("waterskin") == 1 and inv2.count("bandage") == 3 and (c.get("beasts", []) as Array) == ["yak"])


func _save_checks() -> void:
	var p := PlayerAvatar.sanitize_preset({"id": "t_save", "name": "Tashi Test", "culture": "historians", "gender": "male", "seed": 5})
	var rec := KGame.new_game(p, NOVICE)
	ok("a new game's record: the origin, its place, the objective to talk to Brother Tenzin", rec.get("origin") == NOVICE and str(rec["location"]["station"]) == "longsong" and str((rec["objectives"] as Array)[0]["text"]) == "Talk to Brother Tenzin")
	ok("... the character in the novice's clothes", str((rec["preset"]["outfit"] as Dictionary)["torso"]) == "order_m_novice_shirt")
	ok("negative: no game from an unknown origin", KGame.new_game(p, "nope").is_empty())
	ok("the game's character is its own (preset id game_<slot>: its portrait its own)", str(rec["preset"]["id"]) == "game_" + str(rec["slot"]))
	ok("negative: headless, no portrait is drawn (the silhouette card stays)", not KPortrait.ensure(root, rec["preset"]) and not KPortrait.has_portrait(rec["preset"]))
	ok("... a built-in character's drawn portrait is found (none made again)", KPortrait.has_portrait({"id": "pc_kira"}))
	ok("written", KGame.write(rec))
	var ls := KGame.list_saves()
	ok("listed for Load Game", ls.size() == 1 and str(ls[0]["slot"]) == str(rec["slot"]) and str(ls[0]["label"]).contains("History Monk Novice"), str(ls))
	var back := KGame.read(str(rec["slot"]))
	ok("read back the same", back.get("origin") == NOVICE and back.get("name") == "Tashi Test" and (back["preset"]["stats"] as Dictionary).size() == 10)
	ok("negative: no save, no game", KGame.read("missing").is_empty())
	var bad := FileAccess.open(SAVES + "/not_a_game.json", FileAccess.WRITE)
	bad.store_string("{\"presets\": []}")
	bad.close()
	ok("negative: a file that is not a game's is neither read nor listed", KGame.read("not_a_game").is_empty() and KGame.list_saves().size() == 1)
	ok("negative: a record that is not a game's is not written", not KGame.write({"slot": "x"}))
	# the scene opens into a game only as its place
	KGame.current = rec
	KratorGalleryNav.pending_entry = {"id": "oidong"}
	ok("negative: a page opened from the gallery is no game", KGame.for_scene().is_empty())
	KratorGalleryNav.pending_entry = KGame.entry_of(rec)
	ok("the game's place opens into it (entry %s, %s)" % [str(KGame.entry_of(rec)["id"]), str(KGame.entry_of(rec)["scene"])], KGame.for_scene() == rec and str(KGame.entry_of(rec)["scene"]) == "res://xanadu_open.tscn"
		and (KGame.entry_of(rec)["args"] as Array) == ["--drawn"] and KGame.station_or("x") == "longsong")
	KGame.current = {}
	KratorGalleryNav.pending_entry = {}


func _picker_checks() -> void:
	var pk := OriginPicker.new()
	root.add_child(pk)
	pk.setup("female")
	var got := [""]
	pk.origin_chosen.connect(func(id: String): got[0] = id)
	ok("the picker opens on the first origin, its text and place shown", pk.is_open() and pk.shown == NOVICE and pk._text.text == TEXT and pk._where.text.begins_with("Longsong"))
	ok("... its gear for the body (a woman's shirt), its stats", pk._gear.text.contains("Novice's") and pk._gear.text.contains("Bandages ×4") and pk._stats.text.contains("Martial arts 32"), pk._gear.text)
	ok("... no strip before one is chosen", not pk.strip.visible)
	pk.choose("nope")
	ok("negative: an unknown origin is not chosen", pk.chosen == "" and got[0] == "")
	pk.choose(NOVICE)
	ok("chosen: the picker closes, the strip says which, Begin on it", not pk.is_open() and pk.strip.visible and pk._strip_lbl.text.contains("History Monk Novice") and got[0] == NOVICE)
	pk.queue_free()


func _process(_dt: float) -> bool:
	f += 1
	if f == 2:
		KGame.creating = true
		creator = (load("res://character_creator.tscn") as PackedScene).instantiate() as Node3D
		root.add_child(creator)
	elif f == 8:
		var pk: Control = creator.get("origin_picker")
		ok("New Game: the creator opens with the Pick Origin panel", creator.get("new_game_mode") == true and pk != null and bool(pk.call("is_open")) and not KGame.creating)
		creator.set("begin_opens", false)
		ok("negative: Begin with no origin chosen makes no game", (creator.call("begin_game") as Dictionary).is_empty())
		pk.call("choose", NOVICE)
	elif f == 12:
		var fig: KCharFigure = creator.get("fig")
		var arm: Dictionary = fig.record.get("armour", {}) if fig != null else {}
		var g := str((creator.get("current_preset") as Dictionary)["gender"])
		ok("chosen: the creator's figure in the novice's clothes", str(arm.get("torso", "")) == "order_%s_novice_shirt" % g.left(1) and str(arm.get("feet", "")) == "order_%s_sandals" % g.left(1), str(arm))
		creator.call("_set_gender", "female" if g == "male" else "male")
	elif f == 16:
		var fig2: KCharFigure = creator.get("fig")
		var g2 := str((creator.get("current_preset") as Dictionary)["gender"])
		ok("... the body changed, still the novice's (now %s's)" % g2, str(fig2.record["armour"].get("torso", "")) == "order_%s_novice_shirt" % g2.left(1))
		var n0 := KGame.list_saves().size()
		var rec: Dictionary = creator.call("begin_game")
		ok("Begin: the game made and saved", not rec.is_empty() and rec["origin"] == NOVICE and KGame.list_saves().size() == n0 + 1)
		creator.queue_free()
		home = (load("res://home.tscn") as PackedScene).instantiate() as Control
		root.add_child(home)
		home.set_anchors_preset(Control.PRESET_TOP_LEFT)
		home.size = Vector2(1600.0, 900.0)
	elif f == 22:
		var names: Array = []
		for c in (home.get("menu") as Node).get_children():
			if c is Button:
				names.append((c as Button).text)
		ok("the home menu has New Game and Load Game", names.has("New Game") and names.has("Load Game"), str(names))
		var n := int(home.call("fill_load_menu"))
		ok("Load Game lists the saved games (%d)" % n, n == KGame.list_saves().size() and n >= 2 and (home.get("load_popup") as PopupMenu).get_item_text(0).contains("History Monk Novice"))
		ok("negative: no such save, no load", not bool(home.call("load_game", "missing")))
		home.queue_free()
		_session_checks()
		_finish()
		return true
	return false


func _session_checks() -> void:
	var rec := KGame.new_game(PlayerAvatar.sanitize_preset({"id": "t_sess", "name": "Pema Test", "culture": "jimjam", "gender": "female", "seed": 9}), NOVICE)
	KGame.write(rec)
	var host := Host.new()
	host.preset = rec["preset"]
	root.add_child(host)
	var s := KGameSession.new()
	host.add_child(s)
	ok("in the place: the player stands in the party, as the game's character", bool(s.setup(host, rec)) and s.member != null and str(s.member.get("who")) == "Pema Test")
	ok("... walked by hand from her own eyes, her figure not drawn (no face before the eye)", bool(host.party.get("first_person")) and bool(s.member.get("manual")) and not (s.member.get("fig") as Node3D).visible)
	var inv: RefCounted = s.member.get("inv")
	ok("... with the novice's kit", int(inv.call("count", "white_belt")) == 1 and int(inv.call("count", "bandage")) == 4 and int(inv.call("count", "waterskin")) == 1)
	ok("... wearing the novice's clothes (as items)", str((inv.get("worn") as Dictionary).get("torso", "")) == "order_f_novice_shirt")
	ok("... low stats on the member (strength 40)", float(s.member.get("strength")) == 40.0)
	ok("... a full waterskin", int(s.member.get_meta("skin_draughts", 0)) == 6)
	ok("... the opening text shown, the objective in the corner", s.intro != null and s.obj_lbl.text.contains("Talk to Brother Tenzin"))
	var prog: RefCounted = s.get("progress")
	ok("... her growth from the origin's stats (martial arts 32), on her for the fight", prog != null and float(prog.call("skill", "martial_arts")) == 32.0
		and float((s.member.get_meta("combat_stats") as Dictionary).get("martial_arts", 0.0)) == 32.0)
	prog.call("add", "martial_arts", 2.5)
	prog.call("apply", s.member)
	inv.call("remove", "bread", 2)
	s.close_intro()
	ok("Begin closes the text, and saves", s.intro == null)
	var back := KGame.read(str(rec["slot"]))
	ok("the save has the inventory as it is (no bread now), where the player stands, the text seen", back.get("intro_seen") == true and (back["location"]["pos"] as Array).size() == 3 and float(back["location"]["pos"][0]) == 3.0)
	_tenzin_checks(s, rec)
	host.queue_free()
	# Load Game: from the save, not the origin's kit
	var host2 := Host.new()
	host2.preset = back["preset"]
	root.add_child(host2)
	var s2 := KGameSession.new()
	host2.add_child(s2)
	s2.setup(host2, back)
	var inv2: RefCounted = s2.member.get("inv")
	ok("loaded: the saved inventory (no bread), not a fresh kit", int(inv2.call("count", "bread")) == 0 and int(inv2.call("count", "bandage")) == 4)
	ok("... no opening text again", s2.intro == null)
	var prog2: RefCounted = s2.get("progress")
	ok("loaded: her growth as saved (martial arts 34.5, what she gained), on her", absf(float(prog2.call("skill", "martial_arts")) - 34.5) < 1e-3
		and absf(float(prog2.get("total")) - 2.5) < 1e-3 and absf(float((s2.member.get_meta("combat_stats") as Dictionary)["martial_arts"]) - 34.5) < 1e-3)
	ok("negative: this host has no monastery, so no dojo", s2.get("dojo") == null)
	host2.queue_free()


## Brother Tenzin at Longsong (the origin's npcs): his talk heard to its end moves the novice on (this host has no
## monastery case, so his spot is taken as written, on its flat ground)
func _tenzin_checks(s: Node, rec: Dictionary) -> void:
	var people: Array = s.get("people")
	ok("Brother Tenzin stands in the place, a figure on the ground", people.size() == 1 and str((people[0]["rec"] as Dictionary).get("name", "")) == "Brother Tenzin" and (people[0]["member"] as Node3D).is_inside_tree() and (people[0]["member"] as Node3D).get("fig") != null)
	var tz: Node3D = people[0]["member"]
	ok("... at his spot, facing the gate (-z)", tz.position.distance_to(Vector3(-3.0, 0.0, -172.0)) < 0.01 and cos(float(tz.get("yaw"))) < -0.9, str(tz.position))
	var talk: CanvasLayer = s.get("talk")
	var e: Dictionary = people[0]["entry"]
	ok("... in the talk window, his welcome first (4 lines)", (talk.get("extra_npcs") as Array).has(e) and (e["talk_lines"] as Array).size() == 4 and str(e["talk_lines"][0]).begins_with("So you are the one"))
	ok("negative: no talk from 170 m off", not bool(s.call("talk_nearest", s.member.call("feet"))) and not bool(talk.call("is_open")))
	s.member.call("place", Vector3(-3.0, 0.0, -174.5))
	ok("E beside him: the talk opens", bool(s.call("talk_nearest", s.member.call("feet"))) and bool(talk.call("is_open")))
	s.call("_process", 0.016)
	talk.call("advance_or_close")
	s.call("_process", 0.016)
	talk.call("close_talk")
	s.call("_process", 0.016)
	ok("negative: walked off after two lines, the objective still open", s.obj_lbl.text.contains("Talk to Brother Tenzin") and not ((rec["objectives"] as Array)[0] as Dictionary)["done"])
	ok("again: the talk opens", bool(s.call("talk_nearest", s.member.call("feet"))))
	for i: int in 3:
		s.call("_process", 0.016)
		talk.call("advance_or_close")
	s.call("_process", 0.016)
	ok("... the last line shown, still open", bool(talk.call("is_open")) and int(talk.get("_step_idx")) == 3)
	talk.call("advance_or_close")
	s.call("_process", 0.016)
	var objs: Array = rec["objectives"]
	ok("heard to its end: talking to Tenzin done, the dawn lesson the objective", not bool(talk.call("is_open")) and bool((objs[0] as Dictionary)["done"]) and objs.size() == 2 and str((objs[1] as Dictionary)["id"]) == "novice_first_lesson" and s.obj_lbl.text.contains("training ground") and not s.obj_lbl.text.contains("Talk to Brother Tenzin"), s.obj_lbl.text)
	var back := KGame.read(str(rec["slot"]))
	ok("... and saved", (back["objectives"] as Array).size() == 2 and bool((back["objectives"] as Array)[0]["done"]))
	ok("then he says his after-line", (e["talk_lines"] as Array).size() == 1 and str(e["talk_lines"][0]).begins_with("Dawn, novice"))
	var after: Array = s.call("talk_lines_for", people[0]["rec"])
	ok("negative: hearing it moves nothing", not bool(s.call("finish_talk", people[0]["rec"], after[0])) and (rec["objectives"] as Array).size() == 2)
	ok("negative: the welcome again does not finish what is done", not bool(s.call("finish_talk", people[0]["rec"], ((people[0]["rec"] as Dictionary)["talks"] as Array)[0])))


func _finish() -> void:
	_wipe_saves()
	if FileAccess.file_exists(STORE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(STORE))
	print("new_game_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
