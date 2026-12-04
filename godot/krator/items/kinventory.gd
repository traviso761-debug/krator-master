extends RefCounted
## What someone carries, wears and holds: one inventory for the player, a party member, an NPC or a beast, the same
## rules for each.
##   const KInventory := preload("res://krator/items/kinventory.gd")
##   var inv := KInventory.new(strength)
## Three stores. `worn`: what is on the body and in the hands, by slot (KItems.EQUIP_SLOTS). `body`: the places about
## the person (belt, pockets, slung over a shoulder), more of them the stronger they are. `pack`: the page of the pack
## on the back, if one is worn: its own places, and a share of what it holds comes off the load. A thing takes one
## place whatever its shape (no fitting of shapes); like things stack where they can.
## The load is everything's weight (an item's weight is its material's: KItems). Up to what strength carries it costs
## nothing; over that the carrier slows. Strength also gates what the hands can wield and what can be lifted or pulled.
## Plain data: `to_dict()` is the save, `from_dict()` restores it; nothing here touches a node.

const KItems := preload("res://krator/items/kitems.gd")

signal changed

var strength := 15.0
var athletics := 50.0                      # carries more (or less) than its strength alone: athletic_carry
var worn: Dictionary = {}                  # slot -> item id
var body: Array = []                       # places: null or {id, n}
var pack: Array = []                       # the worn pack's places
var slung: Array = []                      # what the hands held before they were freed to haul: [{slot, id}]
var hauling := ""                          # what both hands are on ("" nothing): no wielding while it is set


func _init(p_strength: float = 15.0) -> void:
	strength = p_strength
	body.resize(body_slots(strength))


# ---------------------------------------------------------------------------
# the rules: pure functions of strength and weight
# ---------------------------------------------------------------------------

## what is carried at no cost, kg. On the generous side on purpose: 63 kg at a new character's 15, 140 at 50, 250 at 100
## what athletics does to what it carries and how fast it walks: 0.75 / 0.85 at none, 1 at 50, 1.25 / 1.15 at 100
static func athletic_carry(p_athletics: float) -> float:
	return 1.0 + (clampf(p_athletics, 0.0, 100.0) - 50.0) * 0.005


static func athletic_pace(p_athletics: float) -> float:
	return 1.0 + (clampf(p_athletics, 0.0, 100.0) - 50.0) * 0.003


static func carry_cap_kg(p_strength: float) -> float:
	return 30.0 + 2.2 * clampf(p_strength, 0.0, 100.0)


## the places about the body: 22 at strength 15, 36 at 50, 56 at 100
static func body_slots(p_strength: float) -> int:
	return 16 + 2 * int(clampf(p_strength, 0.0, 100.0) / 5.0)


## how fast an encumbered carrier moves, against unladen (burden: load over capacity). Nothing lost up to capacity; at
## twice it a third of the pace; never quite to a stop
static func speed_mult(burden: float) -> float:
	if burden <= 1.0:
		return 1.0
	if burden <= 2.0:
		return lerpf(1.0, 0.35, burden - 1.0)
	return maxf(0.15, lerpf(0.35, 0.15, burden - 2.0))


## what one pair of arms lifts and walks with (a chest, a table), kg: 63 at 15, 140 at 50
static func lift_cap_kg(p_strength: float) -> float:
	return 30.0 + 2.2 * clampf(p_strength, 0.0, 100.0)


## what one puller moves on wheels over level ground, kg all up: the pull of the arms and back over the rolling drag.
## 96 kg at strength 3 (an empty hand cart and little more), 250 at 15, 570 at 40
static func pull_cap_kg(p_strength: float, rolling: float = 0.07) -> float:
	return (4.0 + 0.9 * clampf(p_strength, 0.0, 100.0)) / maxf(0.01, rolling)


## can these carriers lift a thing of this weight between them? Two or more work a little under their sum (0.85).
## -> {ok, have (kg they lift), need (kg), short (how many more of the weakest's like it would take)}
static func can_lift(mass_kg: float, strengths: Array) -> Dictionary:
	var have := 0.0
	var least := 1e9
	for s_v: Variant in strengths:
		have += lift_cap_kg(float(s_v))
		least = minf(least, lift_cap_kg(float(s_v)))
	if strengths.size() > 1:
		have *= 0.85
	var short := 0
	if have < mass_kg and least < 1e8:
		short = int(ceil((mass_kg - have) / (least * 0.85)))
	return {"ok": have >= mass_kg and not strengths.is_empty(), "have": have, "need": mass_kg, "short": short}


static func can_pull(mass_kg: float, strengths: Array, rolling: float = 0.07) -> Dictionary:
	var have := 0.0
	for s_v: Variant in strengths:
		have += pull_cap_kg(float(s_v), rolling)
	return {"ok": have >= mass_kg and not strengths.is_empty(), "have": have, "need": mass_kg}


# ---------------------------------------------------------------------------
# what it weighs
# ---------------------------------------------------------------------------

func set_strength(v: float) -> void:
	strength = v
	var want := body_slots(v)
	if want > body.size():
		body.resize(want)
	else:
		# weaker: the empty places at the end go; a place with something in it stays until it is emptied
		while body.size() > want and body[body.size() - 1] == null:
			body.pop_back()
	changed.emit()


static func _page_kg(page: Array) -> float:
	var kg := 0.0
	for p_v: Variant in page:
		if p_v != null:
			kg += KItems.kg(str((p_v as Dictionary)["id"])) * float((p_v as Dictionary)["n"])
	return kg


func worn_kg() -> float:
	var kg := 0.0
	for slot: String in worn:
		kg += KItems.kg(str(worn[slot]))
	for s_v: Variant in slung:
		kg += KItems.kg(str((s_v as Dictionary)["id"]))
	return kg


func body_kg() -> float:
	return _page_kg(body)


func pack_kg() -> float:
	return _page_kg(pack)


func pack_spec() -> Dictionary:
	return KItems.pack_spec(str(worn.get("back", ""))) if worn.has("back") else {}


## everything, at its true weight
func gross_kg() -> float:
	return worn_kg() + body_kg() + pack_kg()


## what the carrier feels: the pack takes its share off what is in it
func load_kg() -> float:
	return worn_kg() + body_kg() + pack_kg() * (1.0 - float(pack_spec().get("reduce", 0.0)))


func cap_kg() -> float:
	return carry_cap_kg(strength) * athletic_carry(athletics)


func burden() -> float:
	return load_kg() / cap_kg()


func speed() -> float:
	return speed_mult(burden())


func encumbered() -> bool:
	return burden() > 1.0


# ---------------------------------------------------------------------------
# the places
# ---------------------------------------------------------------------------

func page(name: String) -> Array:
	return pack if name == "pack" else body


func free_places(name: String) -> int:
	var n := 0
	for p_v: Variant in page(name):
		if p_v == null:
			n += 1
	return n


func count(id: String) -> int:
	var n := 0
	for pg: Array in [body, pack]:
		for p_v: Variant in pg:
			if p_v != null and str((p_v as Dictionary)["id"]) == id:
				n += int((p_v as Dictionary)["n"])
	return n


## put n of a thing in a page: onto stacks of its like first, then the empty places. -> how many found no place
func _add_to(pg: Array, id: String, n: int) -> int:
	var cap := KItems.stack_max(id)
	if cap > 1:
		for p_v: Variant in pg:
			if n <= 0:
				break
			if p_v != null and str((p_v as Dictionary)["id"]) == id and int((p_v as Dictionary)["n"]) < cap:
				var take := mini(n, cap - int((p_v as Dictionary)["n"]))
				(p_v as Dictionary)["n"] = int((p_v as Dictionary)["n"]) + take
				n -= take
	for i in range(pg.size()):
		if n <= 0:
			break
		if pg[i] == null:
			var take2 := mini(n, cap)
			pg[i] = {"id": id, "n": take2}
			n -= take2
	return n


## pick a thing up: about the body first, then into the pack ("body" or "pack" to say which). Weight never stops it
## (an overloaded carrier slows); places do. -> how many could not be taken
func add(id: String, n: int = 1, where: String = "auto") -> int:
	var left := n
	if where != "pack":
		left = _add_to(body, id, left)
	if left > 0 and where != "body":
		left = _add_to(pack, id, left)
	if left != n:
		changed.emit()
	return left


## goods by measure (grain by the part-filled sack, a porter's load): `qty` of a thing, which need not be a whole
## number, as one entry with its like. A carrier's load is never refused for want of a place: it makes one.
func add_bulk(id: String, qty: float) -> void:
	if qty <= 0.0:
		return
	for pg: Array in [body, pack]:
		for p_v: Variant in pg:
			if p_v != null and str((p_v as Dictionary)["id"]) == id:
				(p_v as Dictionary)["n"] = float((p_v as Dictionary)["n"]) + qty
				changed.emit()
				return
	var i := _first_free(body)
	if i < 0:
		body.append(null)
		i = body.size() - 1
	body[i] = {"id": id, "n": qty}
	changed.emit()


## -> how much was taken out (all of it when qty < 0)
func remove_bulk(id: String, qty: float = -1.0) -> float:
	var got := 0.0
	for pg: Array in [body, pack]:
		for i in range(pg.size()):
			if pg[i] != null and str((pg[i] as Dictionary)["id"]) == id:
				var have := float((pg[i] as Dictionary)["n"])
				var take := have if qty < 0.0 else minf(qty - got, have)
				got += take
				if have - take <= 1e-6:
					pg[i] = null
				else:
					(pg[i] as Dictionary)["n"] = have - take
	if got > 0.0:
		changed.emit()
	return got


## how much of a thing is carried, by measure
func amount(id: String) -> float:
	var n := 0.0
	for pg: Array in [body, pack]:
		for p_v: Variant in pg:
			if p_v != null and str((p_v as Dictionary)["id"]) == id:
				n += float((p_v as Dictionary)["n"])
	return n


## take n of a thing out, from wherever it is. -> how many were taken
func remove(id: String, n: int = 1) -> int:
	var got := 0
	for pg: Array in [body, pack]:
		for i in range(pg.size()):
			if got >= n:
				break
			if pg[i] != null and str((pg[i] as Dictionary)["id"]) == id:
				var take := mini(n - got, int((pg[i] as Dictionary)["n"]))
				(pg[i] as Dictionary)["n"] = int((pg[i] as Dictionary)["n"]) - take
				got += take
				if int((pg[i] as Dictionary)["n"]) <= 0:
					pg[i] = null
	if got > 0:
		changed.emit()
	return got


## what is at a place, taken out (the whole stack, or n of it). -> {id, n} or {}
func take_at(page_name: String, index: int, n: int = -1) -> Dictionary:
	var pg := page(page_name)
	if index < 0 or index >= pg.size() or pg[index] == null:
		return {}
	var st: Dictionary = pg[index]
	var take := int(st["n"]) if n < 0 else mini(n, int(st["n"]))
	st["n"] = int(st["n"]) - take
	if int(st["n"]) <= 0:
		pg[index] = null
	changed.emit()
	return {"id": st["id"], "n": take}


## one place to another (within a page or between the two): onto an empty place, onto its like (stacking), or the two
## change places
func move(from_page: String, from_i: int, to_page: String, to_i: int) -> Dictionary:
	var a := page(from_page)
	var b := page(to_page)
	if from_i < 0 or from_i >= a.size() or to_i < 0 or to_i >= b.size() or a[from_i] == null:
		return {"ok": false, "why": "Nothing there."}
	if from_page == to_page and from_i == to_i:
		return {"ok": true, "why": ""}
	var src: Dictionary = a[from_i]
	if b[to_i] != null and str((b[to_i] as Dictionary)["id"]) == str(src["id"]) and KItems.stack_max(str(src["id"])) > 1:
		var room := KItems.stack_max(str(src["id"])) - int((b[to_i] as Dictionary)["n"])
		var take := mini(room, int(src["n"]))
		(b[to_i] as Dictionary)["n"] = int((b[to_i] as Dictionary)["n"]) + take
		src["n"] = int(src["n"]) - take
		if int(src["n"]) <= 0:
			a[from_i] = null
	else:
		var t: Variant = b[to_i]
		b[to_i] = src
		a[from_i] = t
	changed.emit()
	return {"ok": true, "why": ""}


# ---------------------------------------------------------------------------
# wearing and wielding
# ---------------------------------------------------------------------------

## may this go in that slot, for this carrier? -> {ok, why}
func can_equip(id: String, slot: String) -> Dictionary:
	var slots := KItems.equip_slots(id)
	if not slots.has(slot):
		return {"ok": false, "why": "%s does not go there." % KItems.label(id)}
	if slot.begins_with("hand"):
		if hauling != "":
			return {"ok": false, "why": "Both hands are on %s." % hauling}
		var need := KItems.wield_need(id)
		if need > strength:
			return {"ok": false, "why": "Too heavy to wield: %s takes strength %d (%d here)." % [KItems.label(id), int(ceil(need)), int(strength)]}
	return {"ok": true, "why": ""}


func _first_free(pg: Array) -> int:
	for i in range(pg.size()):
		if pg[i] == null:
			return i
	return -1


## somewhere to put one thing down in the inventory: the page asked for, else the other. -> [page name, index] or []
func _a_place(prefer: String = "body") -> Array:
	var order: Array = ["pack", "body"] if prefer == "pack" else ["body", "pack"]
	for name: String in order:
		var i := _first_free(page(name))
		if i >= 0:
			return [name, i]
	return []


## what changing the pack would take: the things in the old one need places in the new one or about the body
func _repack(new_id: String) -> Dictionary:
	var held: Array = []
	for p_v: Variant in pack:
		if p_v != null:
			held.append(p_v)
	var new_n := int(KItems.pack_spec(new_id).get("slots", 0)) if new_id != "" else 0
	if held.size() > new_n + free_places("body"):
		return {"ok": false, "why": "The pack holds %d things and there is room for %d: empty it first." % [held.size(), new_n + free_places("body")]}
	pack = []
	pack.resize(new_n)
	for st_v: Variant in held:
		var i := _first_free(pack)
		if i >= 0:
			pack[i] = st_v
		else:
			body[_first_free(body)] = st_v
	return {"ok": true, "why": ""}


## wear or wield what is at a place. slot "": the first of its slots that is free (else its first). What was in the slot
## goes back to the place this came from. A two-handed thing empties the other hand into the inventory.
func equip_from(page_name: String, index: int, slot: String = "") -> Dictionary:
	var pg := page(page_name)
	if index < 0 or index >= pg.size() or pg[index] == null:
		return {"ok": false, "why": "Nothing there."}
	var id := str((pg[index] as Dictionary)["id"])
	var slots := KItems.equip_slots(id)
	if slots.is_empty():
		return {"ok": false, "why": "%s is not worn or wielded." % KItems.label(id)}
	if slot == "":
		slot = slots[0]
		for s: String in slots:
			if not worn.has(s):
				slot = s
				break
	var chk := can_equip(id, slot)
	if not bool(chk["ok"]):
		return chk
	var two := slot.begins_with("hand") and KItems.hands(id) == 2
	var other := "hand_l" if slot == "hand_r" else "hand_r"
	# with the place this comes from freed (when it is the last of a stack), is there room for what comes off?
	var frees := 1 if int((pg[index] as Dictionary)["n"]) == 1 else 0
	var comes_off := (1 if worn.has(slot) else 0) + (1 if two and worn.has(other) else 0)
	# a two-handed thing held already fills both hands: taking either hand takes it off
	var held_two := ""
	for hs: String in ["hand_r", "hand_l"]:
		if slot.begins_with("hand") and hs != slot and worn.has(hs) and KItems.hands(str(worn[hs])) == 2 and not two:
			held_two = hs
			comes_off += 1
	if comes_off > frees + free_places("body") + free_places("pack"):
		return {"ok": false, "why": "No place to put what comes off."}
	if slot == "back":
		pg[index] = null if frees == 1 else pg[index]          # (a pack does not stack)
		var old_pack := str(worn.get("back", ""))
		var rp := _repack(id if KItems.is_pack(id) else "")
		if not bool(rp["ok"]):
			pg[index] = {"id": id, "n": 1}
			return rp
		worn["back"] = id
		if old_pack != "":
			var pl := _a_place(page_name)
			page(str(pl[0]))[int(pl[1])] = {"id": old_pack, "n": 1}
		changed.emit()
		return {"ok": true, "why": ""}
	var back_to: Array = []                    # what comes off, to be put down after the place is freed
	if worn.has(slot):
		back_to.append(str(worn[slot]))
	if two and worn.has(other):
		back_to.append(str(worn[other]))
		worn.erase(other)
	if held_two != "":
		back_to.append(str(worn[held_two]))
		worn.erase(held_two)
	(pg[index] as Dictionary)["n"] = int((pg[index] as Dictionary)["n"]) - 1
	if int((pg[index] as Dictionary)["n"]) <= 0:
		pg[index] = null
	worn[slot] = id
	for old_id: String in back_to:
		if pg[index] == null:
			pg[index] = {"id": old_id, "n": 1}
		else:
			var pl2 := _a_place(page_name)
			page(str(pl2[0]))[int(pl2[1])] = {"id": old_id, "n": 1}
	changed.emit()
	return {"ok": true, "why": ""}


## take off what is in a slot, into the inventory (a place named, or the first free)
func unequip(slot: String, to_page: String = "body", to_index: int = -1) -> Dictionary:
	if not worn.has(slot):
		return {"ok": false, "why": "Nothing there."}
	var id := str(worn[slot])
	var pg := page(to_page)
	var at: Array = [to_page, to_index]
	if to_index < 0 or to_index >= pg.size() or pg[to_index] != null:
		at = _a_place(to_page)
	if slot == "back" and KItems.is_pack(id):
		# the pack's own page goes with it: what it holds needs places about the body, and so does the pack
		var held := pack.size() - free_places("pack")
		if held + 1 > free_places("body"):
			return {"ok": false, "why": "The pack holds %d things and there are %d places about the body: empty it first." % [held, free_places("body")]}
		worn.erase("back")
		_repack("")
		body[_first_free(body)] = {"id": id, "n": 1}
		changed.emit()
		return {"ok": true, "why": ""}
	if at.is_empty():
		return {"ok": false, "why": "No place to put it."}
	worn.erase(slot)
	page(str(at[0]))[int(at[1])] = {"id": id, "n": 1}
	changed.emit()
	return {"ok": true, "why": ""}


## what a hand holds, counting a two-handed thing in the other hand
func in_hand(slot: String) -> String:
	if worn.has(slot):
		return str(worn[slot])
	var other := "hand_l" if slot == "hand_r" else "hand_r"
	if worn.has(other) and KItems.hands(str(worn[other])) == 2:
		return str(worn[other])
	return ""


# ---------------------------------------------------------------------------
# hauling: both hands on a thing too big to carry
# ---------------------------------------------------------------------------

## free the hands for a haul: what they held is slung (on the back or at the hip: it is still carried, and comes back to
## hand when the haul ends)
func begin_haul(what: String) -> void:
	for slot: String in ["hand_r", "hand_l"]:
		if worn.has(slot):
			slung.append({"slot": slot, "id": worn[slot]})
			worn.erase(slot)
	hauling = what
	changed.emit()


func end_haul() -> void:
	hauling = ""
	for s_v: Variant in slung:
		worn[str((s_v as Dictionary)["slot"])] = (s_v as Dictionary)["id"]
	slung.clear()
	changed.emit()


# ---------------------------------------------------------------------------
# to and from a character, and the save
# ---------------------------------------------------------------------------

## what a character record wears and what it holds, as the worn store (every article on a character is an item)
func wear_from(rec: Dictionary, held: Dictionary = {}) -> void:
	var arm: Dictionary = rec.get("armour", {}) if rec.get("armour") is Dictionary else {}
	for slot: String in KItems.GARMENT_SLOTS:
		if arm.get(slot) != null and str(arm[slot]) != "":
			worn[slot] = str(arm[slot])
	if held.get("R") != null and str(held["R"]) != "":
		worn["hand_r"] = str(held["R"])
	if held.get("L") != null and str(held["L"]) != "":
		worn["hand_l"] = str(held["L"])
	# the pack's page is as large as the pack worn (what is in it stays in it)
	var page_n := int(pack_spec().get("slots", 0)) if worn.has("back") else 0
	if pack.size() < page_n:
		pack.resize(page_n)
	changed.emit()


## the worn store written onto a character record (its garment slots); -> true if anything changed
func apply_to(rec: Dictionary) -> bool:
	if not (rec.get("armour") is Dictionary):
		rec["armour"] = {}
	var arm: Dictionary = rec["armour"]
	var dirty := false
	for slot: String in KItems.GARMENT_SLOTS:
		var want: Variant = worn.get(slot, null)
		if arm.get(slot) != want:
			arm[slot] = want
			dirty = true
	return dirty


## what the hands should show (KCharFigure.hold's argument). Nothing while hauling.
func held_want() -> Dictionary:
	var r: Variant = worn.get("hand_r", null)
	var l: Variant = worn.get("hand_l", null)
	var both := (r != null and KItems.hands(str(r)) == 2) or (l != null and KItems.hands(str(l)) == 2)
	# a thing its host draws itself (a record with "host_drawn": the rocket launcher, KDestructLauncherArm) has no prop
	# model for the figure's hands to load: the hands are left empty and the host draws it
	if r != null and bool(KItems.get_item(str(r)).get("host_drawn", false)):
		r = null
	if l != null and bool(KItems.get_item(str(l)).get("host_drawn", false)):
		l = null
	return {"R": r, "L": l, "both": both}


func to_dict() -> Dictionary:
	return {"strength": strength, "worn": worn.duplicate(), "body": body.duplicate(true), "pack": pack.duplicate(true),
		"slung": slung.duplicate(true), "hauling": hauling}


func from_dict(d: Dictionary) -> void:
	strength = float(d.get("strength", strength))
	worn = (d.get("worn", {}) as Dictionary).duplicate()
	body = (d.get("body", []) as Array).duplicate(true)
	pack = (d.get("pack", []) as Array).duplicate(true)
	slung = (d.get("slung", []) as Array).duplicate(true)
	hauling = str(d.get("hauling", ""))
	if body.size() < body_slots(strength):
		body.resize(body_slots(strength))
	# JSON gives floats for counts
	for pg: Array in [body, pack]:
		for p_v: Variant in pg:
			if p_v != null:
				(p_v as Dictionary)["n"] = int((p_v as Dictionary)["n"])
	changed.emit()
