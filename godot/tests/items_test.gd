extends SceneTree
## Items and the inventory (krator/items/kitems.gd, kinventory.gd; data/items), headless:
##   <godot> --headless --path godot --script res://tests/items_test.gd
## Every prop and garment is an item whose weight comes from its material; one inventory for anyone; places and
## carrying by strength; a pack with its own page that lightens what it holds; an overloaded carrier slows; strength
## gates what is wielded, lifted and pulled; hands freed to haul. PASS or FAIL per check; any FAIL exits 1.
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _mid(ids: Array) -> float:
	var xs: Array = []
	for id_v: Variant in ids:
		xs.append(KItems.kg(str(id_v)))
	xs.sort()
	return float(xs[xs.size() / 2]) if not xs.is_empty() else 0.0


func _by_mat(slot: String, mat: String) -> Array:
	var out: Array = []
	for id_v: Variant in KItems.ids_where("slot", slot):
		if str(KItems.get_item(str(id_v)).get("mat", "")) == mat:
			out.append(id_v)
	return out


func _heaviest(ids: Array) -> String:
	var best := ""
	for id_v: Variant in ids:
		if best == "" or KItems.kg(str(id_v)) > KItems.kg(best):
			best = str(id_v)
	return best


func _lightest(ids: Array) -> String:
	var best := ""
	for id_v: Variant in ids:
		if best == "" or KItems.kg(str(id_v)) < KItems.kg(best):
			best = str(id_v)
	return best


func _initialize() -> void:
	# ---- the items --------------------------------------------------------------------------------------------------
	var bad := 0
	var cats := {}
	for id_v: Variant in KItems.all_ids():
		var it := KItems.get_item(str(id_v))
		cats[str(it.get("cat", ""))] = true
		if float(it.get("kg", 0.0)) <= 0.0 or str(it.get("n", "")) == "" or KItems.density(str(it.get("mat", ""))) <= 0.0 or KItems.material_label(str(it.get("mat", ""))) == "":
			bad += 1
	ok("every prop and garment is an item (%d) with a name, a material and a weight" % KItems.count(), KItems.count() >= 5000 and bad == 0, "%d bad; %s" % [bad, str(cats.keys())])
	ok("weapons, shields, tools, food, clothing, armour and packs are all there",
		cats.has("weapon") and cats.has("shield") and cats.has("tool") and cats.has("food") and cats.has("clothing") and cats.has("armour") and cats.has("pack"))
	var sw := _mid(KItems.ids_where("kind", "sword"))
	var sp := _mid(KItems.ids_where("kind", "spear"))
	var dg := _mid(KItems.ids_where("kind", "dagger"))
	var sh := _mid(KItems.ids_where("kind", "shield"))
	ok("a middling sword %.2f kg, spear %.2f, dagger %.2f, shield %.2f" % [sw, sp, dg, sh], sw > 0.9 and sw < 1.8 and sp > 1.4 and sp < 2.8 and dg < 0.6 and sh > 3.0 and sh < 6.0)
	var steel := _mid(_by_mat("torso", "steel"))
	var mail := _mid(_by_mat("torso", "mail"))
	var linen := _mid(_by_mat("torso", "linen"))
	var silk := _mid(_by_mat("torso", "silk"))
	ok("weight is the material's: on the torso plate %.1f kg, mail %.1f, linen %.2f, silk %.2f" % [steel, mail, linen, silk], steel > 4.0 and mail > 5.0 and linen < 0.8 and silk < linen and linen < steel)
	ok("a thing the table does not have still weighs something, and says it is unknown", KItems.kg("no-such-thing") > 0.0 and bool(KItems.get_item("no-such-thing").get("unknown", false)))
	KItems.register("oak_chest", {"n": "Oak chest", "volume_m3": 0.9 * 0.5 * 0.5, "solid": 0.28, "mat": "hardwood", "cat": "furniture", "haul": true})
	ok("a host's own thing weighs its volume in its material (an oak chest %.0f kg)" % KItems.kg("oak_chest"), absf(KItems.kg("oak_chest") - 0.225 * 0.28 * 750.0) < 0.5)
	# ---- carrying by strength -----------------------------------------------------------------------------------------
	var weak := KInventory.new(5.0)
	var mid := KInventory.new(15.0)
	var strong := KInventory.new(60.0)
	ok("strength carries: %d kg at 5, %d at 15, %d at 60, %d at 100" % [int(weak.cap_kg()), int(mid.cap_kg()), int(strong.cap_kg()), int(KInventory.carry_cap_kg(100.0))],
		weak.cap_kg() < mid.cap_kg() and mid.cap_kg() < strong.cap_kg() and mid.cap_kg() >= 55.0)
	ok("and gives places about the body: %d at 5, %d at 15, %d at 60" % [weak.body.size(), mid.body.size(), strong.body.size()], weak.body.size() < mid.body.size() and mid.body.size() < strong.body.size())
	# ---- places, stacks ---------------------------------------------------------------------------------------------
	var arrow := str(KItems.ids_where("kind", "arrow")[0])
	var food := str(KItems.ids_where("kind", "food")[0])
	var sword := _lightest(KItems.ids_where("kind", "sword"))
	var inv := KInventory.new(15.0)
	var left := inv.add(arrow, 30)
	var used := inv.body.size() - inv.free_places("body")
	ok("like things stack (30 arrows in %d places of %d), a sword takes one place whatever its shape" % [used, KItems.stack_max(arrow)], left == 0 and used == 2 and inv.add(sword) == 0 and inv.body.size() - inv.free_places("body") == 3 and inv.count(arrow) == 30)
	var full := KInventory.new(5.0)
	var over := full.add(sword, 40)
	ok("places run out, not weight: a carrier with %d places takes %d swords of 40" % [full.body.size(), 40 - over], over == 40 - full.body.size())
	ok("taking out: 12 arrows of 30 leaves 18", inv.remove(arrow, 12) == 12 and inv.count(arrow) == 18)
	# ---- the pack ---------------------------------------------------------------------------------------------------
	var packs := KItems.ids_where("cat", "pack")
	var big := ""
	for p_v: Variant in packs:
		if big == "" or int(KItems.pack_spec(str(p_v)).get("slots", 0)) > int(KItems.pack_spec(big).get("slots", 0)):
			big = str(p_v)
	var pk := KItems.pack_spec(big)
	var p_inv := KInventory.new(15.0)
	p_inv.add(big)
	var eq := p_inv.equip_from("body", 0)
	ok("a pack on the back opens its own page: %s, %d places" % [KItems.label(big), p_inv.pack.size()], bool(eq["ok"]) and p_inv.pack.size() == int(pk["slots"]) and p_inv.worn.get("back") == big and p_inv.free_places("body") == p_inv.body.size())
	var heavy := _heaviest(KItems.ids_where("kind", "shield"))
	p_inv.add(heavy, 4, "pack")
	var gross := p_inv.gross_kg()
	var felt := p_inv.load_kg()
	ok("and takes %d %% off what it holds: %.1f kg carried feels like %.1f" % [int(float(pk["reduce"]) * 100.0), gross, felt],
		absf((gross - felt) - KItems.kg(heavy) * 4.0 * float(pk["reduce"])) < 0.01 and felt < gross)
	var off := p_inv.unequip("back")
	ok("a pack comes off with what it holds going about the body; refused when there is no room", bool(off["ok"]) and p_inv.pack.is_empty() and p_inv.count(heavy) == 4 and p_inv.count(big) == 1)
	var tight := KInventory.new(0.0)
	tight.add(big)
	tight.equip_from("body", 0)
	tight.add(sword, tight.body.size(), "body")
	tight.add(heavy, 3, "pack")
	ok("(refused: %s)" % str(tight.unequip("back")["why"]), not bool(tight.unequip("back")["ok"]) and tight.worn.has("back"))
	# ---- the load slows ---------------------------------------------------------------------------------------------
	var lug := KInventory.new(15.0)
	ok("up to what strength carries, nothing is lost", lug.speed() == 1.0)
	var n_at := 0
	while lug.burden() <= 1.0 and lug.add(heavy) == 0:
		n_at += 1
	var s1 := lug.speed()
	ok("over it the carrier slows (%d shields, %.0f kg of %.0f: %d %% of the pace)" % [n_at, lug.load_kg(), lug.cap_kg(), int(s1 * 100.0)], lug.encumbered() and s1 < 1.0 and s1 > 0.35)
	ok("a third of the pace at twice the load, never to a stop", absf(KInventory.speed_mult(2.0) - 0.35) < 1e-6 and KInventory.speed_mult(9.0) >= 0.15 and KInventory.speed_mult(1.5) < KInventory.speed_mult(1.2))
	# ---- strength and the hands -------------------------------------------------------------------------------------
	var broad := _heaviest(KItems.ids_where("kind", "sword"))
	weak.add(broad)
	strong.add(broad)
	var w_try := weak.equip_from("body", 0)
	var s_try := strong.equip_from("body", 0)
	ok("a weakling cannot wield a heavy broadsword (%s, %.1f kg, strength %d): %s" % [KItems.label(broad), KItems.kg(broad), int(KItems.wield_need(broad)), str(w_try["why"])],
		not bool(w_try["ok"]) and weak.count(broad) == 1 and bool(s_try["ok"]) and strong.in_hand("hand_r") == broad)
	ok("but can carry it", weak.count(broad) == 1 and not weak.worn.has("hand_r"))
	var two := ""
	for id_v2: Variant in KItems.ids_where("kind", "spear"):
		if KItems.hands(str(id_v2)) == 2 and KItems.wield_need(str(id_v2)) <= 60.0:
			two = str(id_v2)
			break
	var shield := _lightest(KItems.ids_where("kind", "shield"))
	var th := KInventory.new(60.0)
	th.add(sword)
	th.add(shield)
	th.equip_from("body", 0)
	th.equip_from("body", 1)
	var both_hands: bool = th.worn.get("hand_r") == sword and th.worn.get("hand_l") == shield
	th.add(two)
	var t_try := th.equip_from("body", 0)
	ok("sword and shield a hand each; a two-handed spear takes both, and what they held goes back about the body",
		both_hands and bool(t_try["ok"]) and th.in_hand("hand_r") == two and th.in_hand("hand_l") == two and th.count(sword) == 1 and th.count(shield) == 1, str(t_try))
	ok("what the figure should hold: %s" % str(th.held_want()), bool(th.held_want()["both"]))
	# ---- wearing ----------------------------------------------------------------------------------------------------
	var shirt := str(_by_mat("torso", "linen")[0])
	var plate := _heaviest(_by_mat("torso", "steel"))
	var w := KInventory.new(15.0)
	var rec := {"armour": {"torso": shirt, "legs": null, "feet": null, "head": null, "back": null, "implant": null, "gloves": null}}
	w.wear_from(rec, {"R": sword, "L": null})
	ok("what a character wears and holds are items already: the shirt on the torso, the sword in the hand", w.worn.get("torso") == shirt and w.worn.get("hand_r") == sword and absf(w.load_kg() - KItems.kg(shirt) - KItems.kg(sword)) < 1e-6)
	w.add(plate)
	var e2 := w.equip_from("body", 0)
	ok("armour on from the inventory, and what it replaces goes to the place it came from", bool(e2["ok"]) and w.worn.get("torso") == plate and w.body[0] != null and str((w.body[0] as Dictionary)["id"]) == shirt)
	ok("the record follows", w.apply_to(rec) and (rec["armour"] as Dictionary)["torso"] == plate)
	ok("a thing only goes where it is worn: %s" % str(w.can_equip(plate, "head")["why"]), not bool(w.can_equip(plate, "head")["ok"]) and not bool(w.can_equip(food, "hand_r")["ok"]) == KItems.equip_slots(food).is_empty())
	var u := w.unequip("torso")
	ok("and off again", bool(u["ok"]) and not w.worn.has("torso") and w.count(plate) == 1)
	# ---- hauling ----------------------------------------------------------------------------------------------------
	th.begin_haul("the chest")
	var blocked := th.can_equip(sword, "hand_r")
	var kg_h := th.load_kg()
	ok("to haul, the hands are freed and what they held is slung, still carried: %s" % str(blocked["why"]), th.in_hand("hand_r") == "" and not bool(blocked["ok"]) and th.slung.size() == 1 and kg_h > KItems.kg(two))
	th.end_haul()
	ok("and comes back to hand after", th.in_hand("hand_r") == two and th.slung.is_empty() and th.hauling == "")
	var chest := KItems.kg("oak_chest") + 45.0
	var one_weak := KInventory.can_lift(chest, [5.0])
	var two_mid := KInventory.can_lift(chest, [15.0, 15.0])
	ok("a %d kg chest: a weakling alone cannot lift it (lifts %d), two ordinary people can (%d)" % [int(chest), int(one_weak["have"]), int(two_mid["have"])], not bool(one_weak["ok"]) and int(one_weak["short"]) >= 1 and bool(two_mid["ok"]))
	var cart := 85.0 + 260.0
	ok("a loaded cart of %d kg: a weakling cannot pull it (%d), a strong puller can (%d); the empty cart anyone can" % [int(cart), int(KInventory.pull_cap_kg(4.0)), int(KInventory.pull_cap_kg(40.0))],
		not bool(KInventory.can_pull(cart, [4.0])["ok"]) and bool(KInventory.can_pull(cart, [40.0])["ok"]) and bool(KInventory.can_pull(85.0, [4.0])["ok"]))
	# ---- the save ---------------------------------------------------------------------------------------------------
	var saved := JSON.stringify(th.to_dict())
	var back := KInventory.new()
	back.from_dict(JSON.parse_string(saved) as Dictionary)
	ok("an inventory saves and comes back the same", JSON.stringify(back.to_dict()) == saved and absf(back.load_kg() - th.load_kg()) < 1e-6 and back.count(sword) == 1)
	print("items_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
