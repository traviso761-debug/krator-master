extends SceneTree
## The party and its screens (krator/party, krator/items' windows; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/party_test.gd
## The twin sisters in the yard: selecting, ordering, picking up, opening a chest, sliding things between the inventory
## and the body, strength refusing, hauling alone and together, a load slowing the walk, walking by hand. PASS or FAIL
## per check; any FAIL exits 1.
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
var yard: Node3D = null
var party: Node3D = null
var hud: Node = null
var f := 0
var fails := 0
var passes := 0
var said: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, manual: Vector3 = Vector3.ZERO) -> void:
	var n := int(ceil(seconds / 0.05))
	for i in range(n):
		party.call("step", 0.05, manual)


func thing(key: String) -> Dictionary:
	return (party.get("things") as Dictionary).get(str((yard.get("ids") as Dictionary).get(key, "")), {})


func tid(key: String) -> String:
	return str((yard.get("ids") as Dictionary).get(key, ""))


func down_on(p: Vector3) -> Array:
	return [p + Vector3(0.3, 12.0, 0.2), (Vector3(-0.3, -12.0, -0.2) + Vector3(0, 0.9, 0)).normalized()]


## [how many of a member's pieces are marked as put off for her own eyes, how many of those are in truth not drawn]
func own_eyes_count(m: Node3D) -> Array:
	var fig := m.get("fig") as KCharFigure
	var n := 0
	var gone := 0
	for id: Variant in fig._live:
		var mi := fig._live[id] as MeshInstance3D
		if mi != null and mi.has_meta("own_eyes"):
			n += 1
			if not mi.visible or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				gone += 1
	return [n, gone]


func _labels(n: Node, out: Array) -> void:
	if n is Label3D:
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		# a script error ended the run part way: say so once and stop (a frame is not a second try)
		print("FAIL  the run stopped on a script error")
		quit(1)
		return true
	party = yard.get("party")
	hud = yard.get("hud")
	party.connect("message", func(t: String): said.append(t))
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here: no character pieces in this checkout")
		quit(0)
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var ki: RefCounted = kira.get("inv")
	var ri: RefCounted = kiri.get("inv")
	ok("the twin sisters stand in the yard: %s and %s, strength %d and %d" % [str(kira.get("who")), str(kiri.get("who")), int(kira.get("strength")), int(kiri.get("strength"))],
		str(kira.get("who")) == "Kira" and str(kiri.get("who")) == "Kiri" and kira.get("fig") != null and kiri.get("fig") != null)
	ok("what each wears and holds is in her inventory as items: Kira %d things, %.1f kg; Kiri %d, %.1f kg" % [(ki.get("worn") as Dictionary).size(), float(ki.call("worn_kg")), (ri.get("worn") as Dictionary).size(), float(ri.call("worn_kg"))],
		(ki.get("worn") as Dictionary).size() >= 3 and (ki.get("worn") as Dictionary).has("hand_r") and (ri.get("worn") as Dictionary).has("hand_l") and float(ki.call("worn_kg")) > 1.0)
	# ---- selecting --------------------------------------------------------------------------------------------------
	party.call("select", kiri)
	var ring_k: bool = (kira.get("_ring") as Node3D).visible
	var ring_r: bool = (kiri.get("_ring") as Node3D).visible and (kiri.get("_arrow") as Node3D).visible
	ok("the one selected has the ring at her feet and the arrow over her head; the other has neither", ring_r and not ring_k and party.call("leader") == kiri)
	var st: Dictionary = (hud.get("status") as Object).get("current_data")
	ok("the status window, the portrait and the screens follow her: %s" % str(st.get("name", "")), str(st.get("name", "")) == "Kiri" and st.get("portrait") == kiri.get("portrait") and (hud.get("inv_win") as Object).get("inv") == ri
		and ((hud.get("status") as Object).get("_who_box") as Control).visible)
	var hit: Dictionary = party.call("click", down_on(kira.call("feet"))[0], down_on(kira.call("feet"))[1], false, false)
	ok("a left click on the other sister selects her", str(hit.get("kind", "")) == "member" and party.call("leader") == kira and not (kiri.get("_ring") as Node3D).visible)
	party.call("click", down_on(kiri.call("feet"))[0], down_on(kiri.call("feet"))[1], false, true)
	ok("shift adds: both are selected, the first still leads", (party.get("selected") as Array).size() == 2 and party.call("leader") == kira)
	ok("the row of portraits at the foot of the screen has one for each", (hud.get("row") as Node).get_child_count() == (party.get("members") as Array).size())
	# ctrl click: in or out of the selection; a dragged box: everyone in it
	party.call("click", down_on(kiri.call("feet"))[0], down_on(kiri.call("feet"))[1], false, false, true)
	var out_one: bool = (party.get("selected") as Array).size() == 1 and party.call("leader") == kira and not (kiri.get("_ring") as Node3D).visible
	party.call("click", down_on(kiri.call("feet"))[0], down_on(kiri.call("feet"))[1], false, false, true)
	var in_again: bool = (party.get("selected") as Array).size() == 2
	party.call("select", kira)
	party.call("toggle", kira)
	ok("a ctrl click takes a selected character out and puts her back; the last one selected is never dropped", out_one and in_again and (party.get("selected") as Array).size() == 1)
	# (a stand-in for the camera: the ground seen straight down, a hundred pixels a metre)
	var flat := func(p: Vector3) -> Vector2: return Vector2(p.x, p.z) * 100.0
	var kf: Vector3 = kira.call("feet")
	var rf: Vector3 = kiri.call("feet")
	var both_box := Rect2(flat.call(kf), Vector2.ZERO).expand(flat.call(rf)).grow(30.0)
	party.call("select", kira)
	var n_box: int = party.call("select_in_rect", both_box, flat)
	var all_in: bool = n_box == 2 and (party.get("selected") as Array).size() == 2
	var n_one: int = party.call("select_in_rect", Rect2(flat.call(rf) - Vector2(20, 20), Vector2(40, 40)), flat)
	var one_in: bool = n_one == 1 and (party.get("selected") as Array).size() == 1 and party.call("leader") == kiri
	var n_add: int = party.call("select_in_rect", Rect2(flat.call(kf) + Vector2(20, 20), Vector2(-40, -40)), flat, Callable(), true)
	var added: bool = n_add == 1 and (party.get("selected") as Array).size() == 2
	var n_none: int = party.call("select_in_rect", Rect2(Vector2(90000, 90000), Vector2(50, 50)), flat)
	ok("a box dragged over them selects everyone in it (whichever way it was dragged), adds to those selected with shift or ctrl, and an empty one changes nothing",
		all_in and one_in and added and n_none == 0 and (party.get("selected") as Array).size() == 2, "%d %d %d %d" % [n_box, n_one, n_add, n_none])
	party.call("select", kira)
	party.call("select", kiri, true)
	# ---- orders -----------------------------------------------------------------------------------------------------
	var spot := Vector3(3.0, 0.0, 8.0)
	var g: Dictionary = party.call("click", spot + Vector3(0, 10, 0), Vector3.DOWN, true, false)
	run(0.5)
	var on_way: bool = bool(kira.get("moving")) and bool(kiri.get("moving"))
	run(8.0)
	var dk := Vector2((kira.call("feet") as Vector3).x - spot.x, (kira.call("feet") as Vector3).z - spot.z).length()
	var dr := Vector2((kiri.call("feet") as Vector3).x - spot.x, (kiri.call("feet") as Vector3).z - spot.z).length()
	ok("a right click on the ground sends the selected there, side by side (%.2f m and %.2f m from it)" % [dk, dr], str(g.get("kind", "")) == "ground" and on_way and dk < 0.7 and dr < 0.7 and absf(dk - dr) < 0.3 and (kira.call("feet") as Vector3).distance_to(kiri.call("feet")) > 0.6)
	# ---- picking up -------------------------------------------------------------------------------------------------
	party.call("select", kira)
	var spear := thing("spear")
	var tip: String = party.call("hover", down_on(spear["pos"])[0], down_on(spear["pos"])[1])
	ok("the tooltip says what a click would do: %s" % tip, tip.begins_with("Pick up"))
	var before: int = ki.call("count", str(spear["item_id"]))
	party.call("click", down_on(spear["pos"])[0], down_on(spear["pos"])[1], false, false)
	run(12.0)
	ok("a left click on a thing sends her to it and she picks it up: %s" % (str(said[-1]) if not said.is_empty() else ""), int(ki.call("count", str(spear["item_id"]))) == before + 1 and thing("spear").is_empty())
	var bread := thing("bread")
	party.call("order_interact", tid("bread"))
	run(8.0)
	ok("three loaves take one place", int(ki.call("count", "bread")) == 3 and thing("bread").is_empty())
	# ---- the body and the inventory ---------------------------------------------------------------------------------
	hud.call("toggle_equipment", true)
	var eq: Object = hud.get("eq_win")
	var iw: Object = hud.get("inv_win")
	ok("the Equipment button opens the body and the inventory beside it", (eq as Control).visible and (iw as Control).visible and (eq.get("slots") as Dictionary).size() == 8)
	var was_r := str((ki.get("worn") as Dictionary).get("hand_r", ""))
	var spear_i := -1
	for i in range((ki.get("body") as Array).size()):
		if (ki.get("body") as Array)[i] != null and str(((ki.get("body") as Array)[i] as Dictionary)["id"]) == str(spear["item_id"]):
			spear_i = i
	var from_slot: Control = (iw.get("slots") as Array)[spear_i]
	var hand: Control = (eq.get("slots") as Dictionary)["hand_r"]
	var drag := {"krator_item": true, "inv": ki, "where": "body", "index": spear_i, "slot": "", "id": str(spear["item_id"]), "n": 1}
	var can: bool = hand.call("_can_drop_data", Vector2.ZERO, drag) and not ((eq.get("slots") as Dictionary)["head"] as Control).call("_can_drop_data", Vector2.ZERO, drag)
	var did: bool = hand.call("take_drop", drag)
	kira.call("step", 0.05)
	ok("the spear slid from the inventory onto her right hand (and only a hand takes it); what she held goes to the inventory", can and did and str((ki.get("worn") as Dictionary).get("hand_r", "")) == str(spear["item_id"]) and int(ki.call("count", was_r)) == 1, "%s -> %s" % [was_r, str((ki.get("worn") as Dictionary).get("hand_r", ""))])
	ok("and her figure holds it", str(((kira.get("fig") as Object).get("held") as Dictionary).get("R")) == str(spear["item_id"]))
	var back_i: int = (ki.get("body") as Array).find(null)
	var pg_slot: Control = (iw.get("slots") as Array)[back_i]
	var off: bool = pg_slot.call("take_drop", {"krator_item": true, "inv": ki, "where": "worn", "index": -1, "slot": "hand_r", "id": str(spear["item_id"]), "n": 1})
	ok("and slid off again to a place in the inventory", off and not (ki.get("worn") as Dictionary).has("hand_r") and (ki.get("body") as Array)[back_i] != null)
	var torso0 := str((ki.get("worn") as Dictionary).get("torso", ""))
	if not thing("plate").is_empty():
		var plate_id := str(thing("plate")["item_id"])
		ki.call("add", plate_id)
		var pi := -1
		for i2 in range((ki.get("body") as Array).size()):
			if (ki.get("body") as Array)[i2] != null and str(((ki.get("body") as Array)[i2] as Dictionary)["id"]) == plate_id:
				pi = i2
		var q: bool = ((iw.get("slots") as Array)[pi] as Control).call("quick")
		kira.call("step", 0.05)
		ok("a double click wears armour from the inventory: her figure is dressed in it, and what she wore is in its place", q and str((ki.get("worn") as Dictionary).get("torso", "")) == plate_id
			and str((((kira.get("fig") as Object).get("record") as Dictionary)["armour"] as Dictionary)["torso"]) == plate_id and (torso0 == "" or int(ki.call("count", torso0)) == 1))
	# strength refuses, with the reason
	ki.call("set_strength", 4.0)
	var heavy := ""
	for id_v: Variant in KItems.ids_where("kind", "sword"):
		if heavy == "" or KItems.kg(str(id_v)) > KItems.kg(heavy):
			heavy = str(id_v)
	ki.call("add", heavy)
	var hi := -1
	for i3 in range((ki.get("body") as Array).size()):
		if (ki.get("body") as Array)[i3] != null and str(((ki.get("body") as Array)[i3] as Dictionary)["id"]) == heavy:
			hi = i3
	var n_said := said.size()
	var refused: bool = not hand.call("take_drop", {"krator_item": true, "inv": ki, "where": "body", "index": hi, "slot": "", "id": heavy, "n": 1})
	ok("a weakling's hand refuses a heavy sword, and the screen says why: %s" % str((hud.get("toast") as Label).text), refused and str((hud.get("toast") as Label).text).contains("strength") and not (ki.get("worn") as Dictionary).has("hand_r"))
	ki.call("set_strength", float(kira.get("strength")))
	ki.call("remove", heavy, 1)
	var loaf_i := -1
	for i6 in range((ki.get("body") as Array).size()):
		if (ki.get("body") as Array)[i6] != null and str(((ki.get("body") as Array)[i6] as Dictionary)["id"]) == "bread":
			loaf_i = i6
	var n_things: int = (party.get("things") as Dictionary).size()
	var dropped: String = hud.call("drop_to_world", {"krator_item": true, "inv": ki, "where": "body", "index": loaf_i, "slot": "", "id": "bread", "n": 3})
	var dt_: Dictionary = (party.get("things") as Dictionary).get(dropped, {})
	ok("a thing dragged off the screens is put on the ground at her feet, to be picked up again", dropped != "" and int(ki.call("count", "bread")) == 0 and (party.get("things") as Dictionary).size() == n_things + 1
		and int(dt_.get("n", 0)) == 3 and (dt_["pos"] as Vector3).distance_to(kira.call("feet")) < 1.0)
	hud.call("close_all")
	# ---- a chest ----------------------------------------------------------------------------------------------------
	var larder := thing("larder")
	ok("a chest's tooltip: %s" % str(party.call("interaction_text", tid("larder"))).replace("\n", " / "), str(party.call("interaction_text", tid("larder"))).begins_with("Open Larder chest"))
	party.call("order_interact", tid("larder"))
	run(12.0)
	var sw: Object = hud.get("store_win")
	ok("she walks to it and it opens beside her own inventory", (sw as Control).visible and sw.get("inv") == larder["inv"] and (iw as Control).visible)
	var li: RefCounted = larder["inv"]
	var cup_i := -1
	for i4 in range((li.get("body") as Array).size()):
		if (li.get("body") as Array)[i4] != null and str(((li.get("body") as Array)[i4] as Dictionary)["id"]) == "cup":
			cup_i = i4
	var free_i: int = (ki.get("body") as Array).find(null)
	var cups: int = li.call("count", "cup")
	var took: bool = ((iw.get("slots") as Array)[free_i] as Control).call("take_drop", {"krator_item": true, "inv": li, "where": "body", "index": cup_i, "slot": "", "id": "cup", "n": 1})
	var gave: bool = ((sw.get("slots") as Array)[cup_i] as Control).call("take_drop", {"krator_item": true, "inv": ki, "where": "body", "index": free_i, "slot": "", "id": "cup", "n": 1})
	ok("things slide from the chest to her and back (the same inventory for both)", took and gave and int(ki.call("count", "cup")) == 0 and int(li.call("count", "cup")) == cups)
	# two inventories open: a double click on a thing sends it across to the other, and a double click there sends it back
	cup_i = -1
	for i7 in range((li.get("body") as Array).size()):
		if (li.get("body") as Array)[i7] != null and str(((li.get("body") as Array)[i7] as Dictionary)["id"]) == "cup":
			cup_i = i7
	var dbl := InputEventMouseButton.new()
	dbl.button_index = MOUSE_BUTTON_LEFT
	dbl.pressed = true
	dbl.double_click = true
	((sw.get("slots") as Array)[cup_i] as Control).call("_gui_input", dbl)
	var hers_after: int = ki.call("count", "cup")
	var kept_after: int = li.call("count", "cup")
	var hers_i := -1
	for i8 in range((ki.get("body") as Array).size()):
		if (ki.get("body") as Array)[i8] != null and str(((ki.get("body") as Array)[i8] as Dictionary)["id"]) == "cup":
			hers_i = i8
	if hers_i >= 0:
		((iw.get("slots") as Array)[hers_i] as Control).call("_gui_input", dbl)
	ok("with both open, a double click on a thing in the chest hands it across to her (%d of %d), and a double click on it in hers hands it back" % [hers_after, cups],
		hers_after > 0 and kept_after == cups - hers_after and int(ki.call("count", "cup")) == 0 and int(li.call("count", "cup")) == cups)
	hud.call("close_all")
	# with only her own open, a double click wears or wields as before
	hud.call("toggle_inventory", true)
	var sword_i := -1
	for i9 in range((ki.get("body") as Array).size()):
		var e9: Variant = (ki.get("body") as Array)[i9]
		if e9 != null and not KItems.equip_slots(str((e9 as Dictionary)["id"])).is_empty():
			sword_i = i9
			break
	if sword_i >= 0:
		var worn_id := str(((ki.get("body") as Array)[sword_i] as Dictionary)["id"])
		((iw.get("slots") as Array)[sword_i] as Control).call("_gui_input", dbl)
		ok("with only her own open, a double click wears or wields (%s)" % worn_id, (ki.get("worn") as Dictionary).values().has(worn_id))
	hud.call("close_all")
	# ---- hauling ----------------------------------------------------------------------------------------------------
	var crate := thing("crate")
	var coffer := thing("coffer")
	var ingots := thing("ingots")
	var lift1 := KInventory.lift_cap_kg(float(kira.get("strength")))
	print("      loads: crate %.0f kg, barrel %.0f, bale %.0f, salt %.0f, coffer %.0f, ingots %.0f; one sister lifts %.0f, both %.0f" % [float(party.call("thing_mass", crate)), float(party.call("thing_mass", thing("barrel"))),
		float(party.call("thing_mass", thing("bale"))), float(party.call("thing_mass", thing("salt"))), float(party.call("thing_mass", coffer)), float(party.call("thing_mass", ingots)), lift1, lift1 * 2.0 * 0.85])
	party.call("select", kira)
	var r1: Dictionary = party.call("order_interact", tid("crate"), [], true)
	run(14.0)
	var slung_n: int = (ki.get("slung") as Array).size()
	ok("one sister hauls a crate: she goes to it, her hands are freed (what she held is slung), and up it comes", bool(r1["ok"]) and bool(crate.get("carried", false)) and str(ki.get("hauling")) != "" and not (ki.get("worn") as Dictionary).has("hand_r") and ((kira.get("fig") as Object).get("held") as Dictionary).get("R") == null,
		"%d slung" % slung_n)
	var c0: Vector3 = crate["pos"]
	party.call("order_move", Vector3(-12.0, 0.0, 3.0))
	run(3.0)
	var mid: Vector3 = crate["pos"]
	var gap := Vector2(mid.x - (kira.call("feet") as Vector3).x, mid.z - (kira.call("feet") as Vector3).z).length()
	# her hands while she walks with it: the walk leans her back from the load, and her trunk comes round to her hands
	var walk_short := 0.0
	var walk_sum := 0.0
	var walk_n := 0
	for i10 in range(60):
		party.call("step", 0.05, Vector3.ZERO)
		var hs_w: Dictionary = (kira.get("fig") as Object).get("hands_short")
		walk_short = maxf(walk_short, maxf(float(hs_w["R"]), float(hs_w["L"])))
		walk_sum += float(hs_w["R"]) + float(hs_w["L"])
		walk_n += 2
	ok("walking, her hands stay on its handholds (a wrist %.0f mm off at the worst, %.0f mm on average; they rode 150 mm clear before)" % [walk_short * 1000.0, walk_sum / float(walk_n) * 1000.0],
		bool(kira.get("moving")) and walk_short < 0.06 and walk_sum / float(walk_n) < 0.015)
	run(9.0)
	var c1: Vector3 = crate["pos"]
	ok("and walks with it where she is sent (%.1f m, the crate %.2f m from her, off the ground)" % [c0.distance_to(c1), gap], Vector2(c1.x + 12.0, c1.z - 3.0).length() < 0.2 and gap < 1.3 and mid.y > 0.04 and bool(kira.get("carry_clip")))
	var kfig: Object = kira.get("fig")
	var short1: Dictionary = kfig.get("hands_short")
	var on1: Dictionary = kfig.get("hands_on")
	ok("her hands are on it: each wrist within %.0f mm and %.0f mm of its handhold on the crate's near end" % [float(short1["R"]) * 1000.0, float(short1["L"]) * 1000.0],
		on1.has("R") and on1.has("L") and float(short1["R"]) < 0.03 and float(short1["L"]) < 0.03 and ((on1["R"] as Vector3) - (crate["pos"] as Vector3)).length() < 1.2)
	var down: Dictionary = party.call("order_interact", tid("crate"), [], true)
	ok("put down: the crate on the ground where she stood, her hands her own again", bool(down["ok"]) and not bool(crate.get("carried", true)) and absf((crate["pos"] as Vector3).y) < 0.01 and str(ki.get("hauling")) == "" and (ki.get("slung") as Array).is_empty()
		and (ki.get("worn") as Dictionary).size() >= 3 and ((kira.get("fig") as Object).get("hands_on") as Dictionary).is_empty())
	var alone: Dictionary = party.call("order_interact", tid("coffer"), [kira], true)
	ok("the coffer is too heavy for one: %s" % str(alone.get("why", "")), not bool(alone["ok"]) and str(alone["why"]).contains("more"))
	party.call("select", kira)
	party.call("select", kiri, true)
	var both: Dictionary = party.call("order_interact", tid("coffer"), [], true)
	run(16.0)
	ok("the two of them lift it together, one at each end", bool(both["ok"]) and bool(coffer.get("carried", false)) and str(ri.get("hauling")) != "" and bool(kiri.get("slaved")),
		"order %s (%s), carried %s, hauling '%s', slaved %s" % [str(both.get("ok")), str(both.get("why", "")), str(coffer.get("carried", false)), str(ri.get("hauling")), str(kiri.get("slaved"))])
	if (party.get("hauls") as Array).is_empty():   # the rest walks the haul: without one it proves nothing, and indexing it stops the run
		print("party_test: %d passed, %d failed (stopped: no haul to walk)" % [passes, fails])
		quit(1)
		return true
	party.call("order_move", Vector3(0.0, 0.0, 0.0))
	run(1.5)
	var pace: float = party.call("haul_speed", (party.get("hauls") as Array)[0])
	run(16.0)
	var cf: Vector3 = coffer["pos"]
	var spread := (kira.call("feet") as Vector3).distance_to(kiri.call("feet"))
	ok("and carry it between them, slowly (%.2f m/s), to where they are sent" % pace, Vector2(cf.x, cf.z).length() < 0.2 and pace < 1.0 and spread > 1.0 and spread < 3.5)
	var worst := 0.0
	for hm: Node3D in [kira, kiri]:
		var hs: Dictionary = (hm.get("fig") as Object).get("hands_short")
		worst = maxf(worst, maxf(float(hs["R"]), float(hs["L"])))
	var yaw_gap := absf(wrapf(float(kira.get("yaw")) - float(kiri.get("yaw")), -PI, PI))
	ok("as a litter is carried: one before it and one behind, both facing the way they go, all four hands on its ends (the worst wrist %.0f mm off)" % (worst * 1000.0), worst < 0.03 and yaw_gap < 0.05)
	party.call("put_down", tid("coffer"))
	var cant: Dictionary = party.call("order_interact", tid("ingots"), [], true)
	ok("the ingots are more than both can shift: %s" % str(cant.get("why", "")), not bool(cant["ok"]) and (party.get("hauls") as Array).is_empty())
	# ---- the cart ---------------------------------------------------------------------------------------------------
	var cart := thing("cart")
	if cart.is_empty():
		print("SKIP  no cart: the trailer pack is not in this checkout")
	else:
		party.call("select", kiri)
		var ctip: String = party.call("interaction_text", tid("cart"))
		var pull: Dictionary = party.call("order_interact", tid("cart"), [], true)
		run(14.0)
		var kin: Dictionary = cart["kin"]
		ok("a cart (%.0f kg): %s" % [float(party.call("thing_mass", cart)), ctip.replace("
", " / ")], bool(pull["ok"]) and bool(cart.get("carried", false)) and bool(kiri.get("pull_clip")) and str(ri.get("hauling")) != "")
		# pulled round a corner: out, then hard to the side
		var a0: Vector3 = kin["pos"]
		var worst_slip := 0.0
		var worst_turn := 0.0
		var rolled := 0.0
		party.call("order_move", Vector3(2.0, 0.0, 9.0))
		for leg in range(2):
			for i5 in range(240):
				var y0 := float(kin["yaw"])
				party.call("step", 0.05)
				worst_slip = maxf(worst_slip, absf(float(kin["slip"])))
				worst_turn = maxf(worst_turn, absf(wrapf(float(kin["yaw"]) - y0, -PI, PI)))
				rolled += float(kin["roll"])
			if leg == 0:
				party.call("order_move", Vector3(2.5, 0.0, -6.0))
		var a1: Vector3 = kin["pos"]
		var behind := Vector2(a1.x - (kiri.call("feet") as Vector3).x, a1.z - (kiri.call("feet") as Vector3).z).length()
		ok("pulled round a corner it rolls on its wheels: %.1f m rolled, never more than %.2f mm sideways or %.1f degrees a step, the wheels turned %.0f degrees" % [rolled, worst_slip * 1000.0, rad_to_deg(worst_turn), rad_to_deg(float(kin["wheel_angle_l"]))],
			rolled > 8.0 and worst_slip < 0.001 and worst_turn < deg_to_rad(8.0) and float(kin["wheel_angle_l"]) > 6.0 and absf(float(kin["wheel_angle_l"]) - float(kin["wheel_angle_r"])) > 0.05)
		ok("and trails its puller at its drawbar's length (%.2f m), never beside or ahead of her" % behind, behind > 1.8 and behind < 3.4 and a0.distance_to(a1) > 5.0)
		var cinv: RefCounted = cart["inv"]
		KItems.register("cask_full", {"n": "Full cask", "volume_m3": 0.12, "mat": "water", "cat": "goods"})
		cinv.call("add", "cask_full", 4)
		var pace_l := float(kiri.get("pace"))
		party.call("step", 0.05)
		ok("its load slows her (%.0f kg all up: %d %% of her pace, %d %% empty)" % [float(party.call("thing_mass", cart)), int(float(kiri.get("pace")) * 100.0), int(pace_l * 100.0)], float(kiri.get("pace")) < pace_l)
		party.call("put_down", tid("cart"))
		ok("let go, the cart stays on its wheels where it is and her hands are her own", not bool(cart.get("carried", true)) and (cart["pos"] as Vector3).distance_to(a1) < 0.2 and str(ri.get("hauling")) == "" and not bool(kiri.get("pull_clip")) and float(kiri.get("pace")) == 1.0)
		var weak_try := KInventory.can_pull(float(party.call("thing_mass", cart)), [4.0], 0.07)
		ok("a weakling could not pull it loaded (%.0f kg against %.0f)" % [float(weak_try["need"]), float(weak_try["have"])], not bool(weak_try["ok"]))
	# ---- a load slows the walk --------------------------------------------------------------------------------------
	party.call("select", kiri)
	kiri.call("place", Vector3(0.0, 0.0, 10.0))
	party.call("order_move", Vector3(6.0, 0.0, 10.0))
	run(2.0)
	var light := (kiri.call("feet") as Vector3).x
	var shield := "lead_pig"
	KItems.register(shield, {"n": "Pig of lead", "volume_m3": 0.0026, "mat": "iron", "cat": "goods"})
	while float(ri.call("burden")) < 2.0 and int(ri.call("add", shield, 1)) == 0:
		pass
	kiri.call("place", Vector3(0.0, 0.0, 10.0))
	party.call("order_move", Vector3(6.0, 0.0, 10.0))
	run(2.0)
	var laden := (kiri.call("feet") as Vector3).x
	ok("overloaded (%.0f kg of %.0f) she walks %.1f m in the time she walked %.1f" % [float(ri.call("load_kg")), float(ri.call("cap_kg")), laden, light], float(ri.call("burden")) > 1.5 and laden < light * 0.7 and laden > 0.3)
	ri.call("remove", shield, 99)
	# ---- by hand ----------------------------------------------------------------------------------------------------
	party.call("select", kira)
	kira.call("stop")
	party.call("set_first_person", true)
	var p0: Vector3 = kira.call("feet")
	party.call("order_move", Vector3(9.0, 0.0, 9.0))
	run(1.0, Vector3(0.0, 0.0, -1.9))
	var p1: Vector3 = kira.call("feet")
	ok("walked by hand, from her own eyes: she goes where the keys send her, orders do not move her", bool(kira.get("manual")) and absf((p1.z - p0.z) + 1.9) < 0.15 and absf(p1.x - p0.x) < 0.05
		and (party.call("eye") as Vector3).y > 1.35, "eye %.2f m up" % (party.call("eye") as Vector3).y)
	# her body is drawn (her arms, what she holds); her head's pieces are not, and the eye is before her face
	var put_off: Array = own_eyes_count(kira)
	var eye_v: Vector3 = party.call("eye")
	var ahead := (eye_v - (kira.call("feet") as Vector3)).dot(Vector3(sin(float(kira.get("yaw"))), 0.0, cos(float(kira.get("yaw")))))
	ok("... her own body is drawn, her hair, headgear and face pieces are not, and the eye is before her face", (kira.get("fig") as Node3D).visible and put_off[0] >= 4 and put_off[1] == put_off[0] and ahead > 0.08,
		"%d of her head's pieces off, %d still drawn; the eye %.2f m before her" % [put_off[0], put_off[0] - put_off[1], ahead])
	party.call("set_first_person", false)
	ok("and back: all of her drawn again, orders move her", (kira.get("fig") as Node3D).visible and not bool(kira.get("manual")) and own_eyes_count(kira)[0] == 0)
	var labels: Array = []
	_labels(yard, labels)
	ok("no lettering in the world", labels.is_empty())
	# ---- the actions panel: every key as a button, every demo in the list -----------------------------------------------
	var ap: Node = yard.get("actions_ui")
	var btns: Dictionary = ap.get("buttons") if ap != null else {}
	var want := ["Raid", "First person", "Parry", "Dodge", "Aim at", "Warhead", "Inventory", "Equipment", "Next", "Put down", "Clock", "Back", "Run", "Spawn houses"]
	var missing := want.filter(func(w: String) -> bool: return not btns.has(w))
	var dl: OptionButton = ap.get("demo_btn") if ap != null else null
	ok("the actions panel has a button for each key, the demos' list and Run", missing.is_empty() and dl != null and dl.item_count == (yard.call("demo_names") as Array).size()
		and dl.item_count >= 30, "missing %s; %d demos" % [str(missing), dl.item_count if dl != null else -1])
	party.call("select", kira)
	(btns["Next"] as Button).pressed.emit()
	var next_ok: bool = party.call("leader") == kiri
	(btns["Inventory"] as Button).pressed.emit()
	var inv_ok: bool = (hud.get("inv_win") as Control).visible
	(btns["Inventory"] as Button).pressed.emit()
	var foes0: int = (yard.get("combat").get("foes") as Array).size()
	(btns["Raid"] as Button).pressed.emit()
	var raid_ok: bool = (yard.get("combat").get("foes") as Array).size() == foes0 + 3
	ok("its buttons do what the keys do: Next selects Kiri, Inventory opens hers, Raid brings three raiders", next_ok and inv_ok and raid_ok,
		"next %s, inventory %s, raid %s" % [next_ok, inv_ok, raid_ok])
	ok("Spawn houses shows while no house stands (the yard a test's fixture)", (btns["Spawn houses"] as Button).visible == (yard.get("houses_dw") == null))
	print("party_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
