extends SceneTree
## Battered Port's works on the shared registry (krator/sim/RECONCILE.md "Battered Port on the registry"): from nearly
## empty stores and larders, five days run every chain to its end, each on its registry inputs, in bounded containers.
##   godot --headless --path godot --script res://tests/battered_port_works_test.gd -- [--days=5]
const BpSim := preload("res://battered_port/bp_sim_layer.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")

const LEFT := 0.1                  # of the opening stores and larders
## the foods the town eats, left whole in the stores: a town with a tenth of its food starves before it works
const FOODS := ["sweet_potato", "taro", "fish", "rice", "alecap", "wheat"]
## what must be made in the days run (leather, sake and brick lie longer than that in the pit, the vat and the kiln)
const MADE := ["coal", "iron-ore", "nickel-ore", "coke_coal", "iron", "nickel", "nickel_steel", "clay", "marble", "lime", "celadon",
	"timber", "ship_timber", "hemp", "yarn", "sail_hemp", "kelp", "alkali", "potash", "paper", "uncensored_books", "tea-leaf", "tea",
	"fodder", "livestock", "meat", "milk", "flour", "bread", "rice", "sweet_potato", "taro", "fish", "alecap", "fuelwood"]

var fails := 0
var passes := 0


func ok(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if cond:
		passes += 1
	else:
		fails += 1


func _initialize() -> void:
	var days := 5
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--days="):
			days = int(a.substr(7))
	var sim: Node3D = BpSim.new()
	root.add_child(sim)
	sim.call("setup_simulation", null, null, 0.0, 5.0, null)
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var st: Dictionary = places[id]["stock"]
		for g: String in st:
			if MADE.has(g) and not FOODS.has(g):
				st[g] = float(st[g]) * LEFT
	for hh: Dictionary in sim.get("households"):
		for g2: String in hh["pantry"]:
			hh["pantry"][g2] = float(hh["pantry"][g2]) * LEFT
	sim.call("reset_ledger")
	var staff := {}
	for id2: String in places:
		var p: Dictionary = places[id2]
		if not (p["lines"] as Array).is_empty():
			var r: Array = staff.get(str(p["key"]), [0, 0])
			staff[str(p["key"])] = [int(r[0]) + (p["workers"] as Array).size(), int(r[1]) + int(p["posts"])]
	var bare: Array = []
	for k: String in staff:
		if int(staff[k][0]) * 2 < int(staff[k][1]):
			bare.append("%s %d of %d" % [k, staff[k][0], staff[k][1]])
	ok(bare.is_empty(), "every kind of works has half its hands or more (short: %s)" % ", ".join(PackedStringArray(bare)))
	var over: Array = []
	var twice := 0
	for h in range(days * 24):
		sim.call("step_minutes", 60.0)
		if h % 6 != 5:
			continue
		for id3: String in places:
			var hold: Vector2 = sim.call("held", id3)
			var cap: Vector2 = Vector2(float(places[id3].get("cap_kg", 0.0)), float(places[id3].get("cap_m3", 0.0)))
			if (hold.x > cap.x + 0.5 or hold.y > cap.y + 0.01) and cap.x > 0.0 and not over.has(id3):
				over.append(id3)
		# one order a good at a time: what is asked of the stores for a place never passes what it keeps
		var asked := {}
		for w: Dictionary in sim.call("_wants_of", "deliver"):
			if (places[w["to"]]["keep"] as Dictionary).has(w["g"]) and not bool(places[w["to"]]["store"]):
				var key := "%s|%s" % [w["to"], w["g"]]
				asked[key] = float(asked.get(key, 0.0)) + KTownCarry.asked(w)
		for key2: String in asked:
			var kp: PackedStringArray = key2.split("|")
			if float(asked[key2]) > float(places[kp[0]]["keep"][kp[1]]) + 0.5:
				twice += 1
	var m: Dictionary = sim.get("metrics")
	for ln: String in KTownLines.report(m.get("line_diag", {}), sim.get("short")):
		print("  ", ln)
	var L: Dictionary = sim.get("ledger")
	var none: Array = []
	for g3: String in MADE:
		if float((L.get(g3, {}) as Dictionary).get("made", 0.0)) <= 0.0:
			none.append(g3)
	ok(none.is_empty(), "%d goods made in %d days (none made: %s)" % [MADE.size() - none.size(), days, ", ".join(PackedStringArray(none))])
	var ns: float = float(L["nickel_steel"]["made"])
	ok(ns > 0.0 and float(L["iron"]["consumed"]) >= 1.1 * ns - 0.01 and float(L["nickel"]["consumed"]) >= 0.05 * ns - 0.01,
		"nickel steel takes its iron and nickel (%.0f kg from %.0f and %.1f)" % [ns, float(L["iron"]["consumed"]), float(L["nickel"]["consumed"])])
	ok(float(L["livestock"]["consumed"]) > 100.0, "the pens' beasts reach the butchers (%.0f kg of %.0f raised)" % [float(L["livestock"]["consumed"]), float(L["livestock"]["made"])])
	ok(float(L["flour"]["consumed"]) > 0.0 and float(L["wheat"]["consumed"]) > float(L["flour"]["made"]), "bread is made of flour, flour of wheat")
	ok(over.is_empty(), "no place holds more than its containers (%s)" % str(over.slice(0, 6)))
	ok(twice == 0, "no place has more of a good on order than it keeps (%d)" % twice)
	ok(int(m.get("hungry", 0)) == 0, "no one goes hungry on what the port makes and buys")
	var rep: Dictionary = sim.call("get_ledger_report")
	ok(bool(rep["ok"]), "the ledger closes: goods %.5f, money %.5f" % [float(rep["max_abs_residual"]), float(rep["money_residual"])])
	var cove_b := 0
	for id4: String in places:
		if str(places[id4]["key"]) == "et_butcher" and str(places[id4]["tier"]) == "cove":
			cove_b += (places[id4]["lines"] as Array).size()
	ok(cove_b == 0, "(neg) the cove's butchers slaughter nothing")
	ok(float((L.get("silver", {}) as Dictionary).get("made", 0.0)) == 0.0 and float((L.get("jade", {}) as Dictionary).get("made", 0.0)) == 0.0, "(neg) what only the ships bring is not made here")
	print("battered_port_works_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails else 0)
