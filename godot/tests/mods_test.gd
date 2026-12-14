extends SceneTree
## Stat mods (krator/kmods.gd; the catalogue krator/sim/mods.json, the rules items.mods: the Sim master 38ed38d97), headless:
##   <godot> --headless --path godot --script res://tests/mods_test.gd
## The catalogue (a cyber and a bio mod for each skill, the visible ones with a look), the bonus (10% a mod, mods on a stat
## add, never past 100), the fees doubling with each mod the body carries (the prosthetic arms counted, a people's own
## parts not), taking one out at half its place's fee, the fitters (the kind's place, its skill at least 40), the store
## apart from the inventory, the save. PASS or FAIL per check; any FAIL exits 1.

const KMods := preload("res://krator/kmods.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KProgress := preload("res://krator/kprogress.gd")
const KInventory := preload("res://krator/items/kinventory.gd")

var fails := 0
var passes := 0


class Body extends Node3D:
	var preset := {}
	var who := "Tashi"
	var inv: RefCounted = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _body(preset: Dictionary = {}) -> Body:
	var b := Body.new()
	b.preset = preset
	b.inv = KInventory.new(40.0)
	root.add_child(b)
	return b


func _initialize() -> void:
	# the catalogue
	var cat := KMods.catalogue()
	var per_stat := {}
	var vis := 0
	var looks_ok := true
	for id: String in cat:
		var md: Dictionary = cat[id]
		var key := "%s/%s" % [str(md["stat"]), str(md["kind"])]
		per_stat[key] = int(per_stat.get(key, 0)) + 1
		if bool(md.get("visible", false)):
			vis += 1
			looks_ok = looks_ok and str(md.get("look", "")) != ""
	var each := true
	for k: String in KProgress.SKILLS:
		each = each and int(per_stat.get(k + "/cyber", 0)) == 1 and int(per_stat.get(k + "/bio", 0)) == 1
	ok("the catalogue: 28, a cyber and a bio for every skill", cat.size() == 28 and each, "%d mods" % cat.size())
	ok("16 visible, each with its look", vis == 16 and looks_ok, "%d visible" % vis)

	# the bonus
	var b := _body()
	var p: RefCounted = KProgress.of(b)
	(p.get("skills") as Dictionary)["perception"] = 40.0
	var clinic := {"at": "cyber_clinic", "skill": 55.0}
	var shaper := {"at": "flesh_shaper", "skill": 48.0}
	var purse := {"units": 10000.0}
	var r1: Dictionary = KMods.install(b, "mod_cy_eyes", clinic, purse)
	ok("a cyber clinic fits cyber eyes, the first mod for 100", bool(r1["ok"]) and float(r1["fee"]) == 100.0 and float(purse["units"]) == 9900.0, str(r1))
	ok("+10% perception", absf(float(p.call("effective", "perception")) - 44.0) < 1e-6, "%.2f" % float(p.call("effective", "perception")))
	var r2: Dictionary = KMods.install(b, "mod_bio_cateye", shaper, purse)
	ok("a flesh-shaper grows in the cat-eye graft, the second for 200", bool(r2["ok"]) and float(r2["fee"]) == 200.0, str(r2))
	ok("mods on one stat add: +20%", absf(float(p.call("effective", "perception")) - 48.0) < 1e-6, "%.2f" % float(p.call("effective", "perception")))
	ok("NEG: no other stat moved", absf(float(p.call("effective", "dodge")) - float(p.call("skill", "dodge"))) < 1e-6)
	(p.get("skills") as Dictionary)["perception"] = 95.0
	ok("never past 100", float(p.call("effective", "perception")) == 100.0)
	(p.get("skills") as Dictionary)["perception"] = 40.0
	ok("the fight reads it (combat_stats)", absf(float((p.call("combat_stats") as Dictionary)["perception"]) - 48.0) < 1e-6)
	var r3: Dictionary = KMods.install(b, "mod_cy_servospine", clinic, purse)
	ok("the third for 400 (fees double)", bool(r3["ok"]) and float(r3["fee"]) == 400.0 and KMods.fee_next(b) == 800.0, "next %.0f" % KMods.fee_next(b))

	# the fitters
	var nb := _body()
	var np: RefCounted = KProgress.of(nb)
	var pr2 := {"units": 1000.0}
	ok("NEG: a flesh-shaper does not fit a cyber mod", not bool(KMods.install(nb, "mod_cy_eyes", {"at": "flesh_shaper", "skill": 80.0}, pr2)["ok"]))
	ok("NEG: a clinic under mechanics 40 does not", not bool(KMods.install(nb, "mod_cy_eyes", {"at": "cyber_clinic", "skill": 39.0}, pr2)["ok"]))
	ok("NEG: no fitter, nothing moves", not bool(KMods.install(nb, "mod_cy_eyes", {}, pr2)["ok"]) and (np.get("mods") as Array).is_empty() and float(pr2["units"]) == 1000.0)
	var poor := {"units": 50.0}
	var rp: Dictionary = KMods.install(nb, "mod_cy_eyes", clinic, poor)
	ok("NEG: short of the fee, nothing is fitted or paid", not bool(rp["ok"]) and float(poor["units"]) == 50.0 and (np.get("mods") as Array).is_empty(), str(rp.get("why", "")))
	ok("NEG: the same mod twice is refused", not bool(KMods.install(b, "mod_cy_eyes", clinic, purse)["ok"]))
	# paid from a money account (krator/items/kmoney.gd): rupees changed for the clinic's Talents
	var km := KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0}, "rupee": {"name": "rupee", "talent": 1.0 / 12.0}})
	km.account({"id": "me", "kind": "player", "currency": "rupee"})
	km.account({"id": "clinic", "kind": "workplace", "currency": "talent"})
	km.mint("me", 2000 * 100, "a purse")
	km.mint("changer:talent", 500 * 100, "the changers' float")
	km.open_books()
	var ab := _body()
	var ra: Dictionary = KMods.install(ab, "mod_cy_eyes", clinic, {"money": km, "account": "me", "to": "clinic"})
	ok("a mod paid from a rupee account: the clinic gets its 100 Talents, the buyer pays its worth and the spread", bool(ra["ok"]) and km.balance("clinic") >= 100 * 100 and km.balance("me") < 2000 * 100 - 1200 * 100 and km.check().is_empty(), "%d %d" % [km.balance("clinic"), km.balance("me")])
	km.account({"id": "pauper", "kind": "player", "currency": "rupee"})
	km.mint("pauper", 1000, "a few coins")
	var pb := _body()
	var rb: Dictionary = KMods.install(pb, "mod_cy_eyes", clinic, {"money": km, "account": "pauper", "to": "clinic"})
	ok("NEG: an account short of the fee pays nothing and is fitted with nothing", not bool(rb["ok"]) and km.balance("pauper") == 1000 and (KProgress.of(pb).get("mods") as Array).is_empty())
	ok("NEG: no such mod", not bool(KMods.install(b, "mod_wings", clinic, purse)["ok"]))

	# their own store: not in the inventory, not on the worn slots; only a fitter takes one out
	var inv: RefCounted = b.inv
	var in_inv := 0
	for id_v: Variant in (p.get("mods") as Array):
		in_inv += int(inv.call("count", str(id_v)))
	ok("a mod is in its own store, never in the inventory (no drag, drop, trade or loot)", in_inv == 0 and (p.get("mods") as Array).size() == 3)
	ok("NEG: no fitter, none comes out", not bool(KMods.remove(b, "mod_cy_eyes", {}, purse)["ok"]) and (p.get("mods") as Array).has("mod_cy_eyes"))
	var before := float(purse["units"])
	var rr: Dictionary = KMods.remove(b, "mod_bio_cateye", shaper, purse)
	ok("taking one out costs half its place's fee (the 2nd: 100)", bool(rr["ok"]) and float(rr["fee"]) == 100.0 and absf(before - float(purse["units"]) - 100.0) < 1e-6, str(rr))
	ok("... and frees the place: the next is the third's fee again", KMods.fee_next(b) == 400.0 and absf(float(p.call("effective", "perception")) - 44.0) < 1e-6, "next %.0f" % KMods.fee_next(b))

	# the prosthetic arms count; a people's own body does not
	var arms := _body({"mods": ["mod_arms_cyber"]})
	var lizard := _body({"mods": ["mod_head_lizard", "mod_tail_lizard"]})
	ok("the prosthetic arms count: the first stat mod is the second fitting (200)", KMods.fee_next(arms) == 200.0)
	ok("NEG: a people's own parts do not count (100)", KMods.fee_next(lizard) == 100.0)

	# what the figure draws: the visible only
	var looks: Array = KMods.visible_looks(b)
	var ids: Array = looks.map(func(l: Variant) -> String: return str((l as Dictionary)["id"]))
	KMods.install(b, "mod_bio_myograft", shaper, purse)
	var looks2: Array = KMods.visible_looks(b)
	ok("the figure is given the visible mods' looks", ids.has("mod_cy_eyes") and ids.has("mod_cy_servospine") and looks.size() == 2)
	ok("NEG: an unseen mod draws nothing", looks2.size() == 2 and absf(float(p.call("effective", "strength")) - float(p.call("skill", "strength")) * 1.2) < 1e-6)

	# the save
	var d: Dictionary = p.call("to_dict")
	var p2: RefCounted = KProgress.new()
	p2.call("from_dict", d)
	ok("saved and loaded with the character", (p2.get("mods") as Array) == (p.get("mods") as Array) and absf(float(p2.call("effective", "perception")) - float(p.call("effective", "perception"))) < 1e-6)

	print("mods_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
