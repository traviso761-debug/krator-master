extends SceneTree
## Skywatch's stores and caravans hold only what is drawn for them (godot/krator/CARGO.md), headless:
##   godot --headless --path godot --script res://tests/skywatch_storage_test.gd
## Every container of a bay is drawn; a place's goods lie in its containers' sections (a good to a section, bounded by
## its room, strength and what its floor shows); nothing is over; a caravan carries a manifest its wagons hold and lands
## only that. Each check has a negative that must fail.
var sw: Node3D = null
var f := 0
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what, ("  (" + note + ")") if note != "" else "")
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _process(_dt: float) -> bool:
	f += 1
	if f != 6:
		return false
	var sim: Node3D = sw.get("sim_layer")
	var places: Dictionary = sim.get("places")
	var stores: Array = sim.get("storage_containers")

	# 1. every container a bay has is drawn
	var short: Array = []
	for e: Dictionary in stores:
		var n: Node3D = e["node"]
		var drawn := (n.get_meta("storage_grid", []) as Array).size()
		if drawn != maxi(1, int(e["bay_count"])):
			short.append("%s %d of %d" % [str(e["name"]), drawn, int(e["bay_count"])])
	ok("every bay draws all its containers (%d bays)" % stores.size(), short.is_empty(), str(short.slice(0, 6)))
	ok("NEG the old drawing (at most three) would fall short", stores.any(func(e: Dictionary) -> bool: return int(e["bay_count"]) > 3))

	# 2. a day of the sim: nothing over its containers, and the places holding goods with no containers named
	_report(sim, "at the start")
	sim.call("step_minutes", 24.0 * 60.0)
	var rep: Dictionary = _report(sim, "after a day")
	var ns: Dictionary = sim.get("_no_section")
	var ns_keys: Array = ns.keys()
	ns_keys.sort_custom(func(a: String, b: String) -> bool: return int(ns[a]) > int(ns[b]))
	print("      wanted room for a good no container of the place takes: ", ns_keys.size(), " ", ns_keys.slice(0, 40))
	ok("after a day no store holds more than its containers do", float(rep["overflow_units"]) < 0.01 and int(rep["overflow_places"]) == 0,
		"%.1f units over in %d places" % [float(rep["overflow_units"]), int(rep["overflow_places"])])
	ok("no place keeps goods without a container drawn for them", int(rep["unbounded_places"]) == 0, "%d places" % int(rep["unbounded_places"]))
	ok("and the town's books still close", bool((sim.call("get_ledger_report") as Dictionary).get("ok", false)))

	# 3. one store's drawing is its hold: a good to a section, the drawn kilograms its units
	var best := -1
	var most := 0.0
	for si in range(stores.size()):
		var e: Dictionary = stores[si]
		if int(e.get("sec_count", 0)) == 0:
			continue
		var kg := 0.0
		for row: Variant in (sim.call("_bay_loads", e) as Array):
			for sl: Variant in (row as Array):
				kg += float((sl as Array)[1])
		if kg > most:
			most = kg
			best = si
	var eb: Dictionary = stores[best]
	sim.call("set_selected_storage", best)
	var cont: Node3D = (eb["node"] as Node3D).get_node("StoredContents")
	var drawn_kg := 0.0
	var over_kg := 0.0
	for ld: Node in cont.get_children():
		drawn_kg += float(ld.get_meta("cargo_kg", 0.0)) - float(ld.get_meta("cargo_overflow_kg", 0.0))
		over_kg += float(ld.get_meta("cargo_overflow_kg", 0.0))
	ok("the fullest bay (%s) draws its %.0f kg in its containers, a load to each section holding goods" % [str(eb["name"]), most],
		cont.visible and absf(drawn_kg + over_kg - most) < 0.5 and cont.get_child_count() > 0, "%.1f kg laid, %.1f packed past the floor, %d loads" % [drawn_kg, over_kg, cont.get_child_count()])
	sim.call("set_selected_storage", -1)
	var pid := str(eb["place_id"])
	var stk: Dictionary = (places[pid] as Dictionary)[str(eb["source_key"])]
	var g0 := ""
	for g: String in (eb["goods_filter"] as Array):
		if float(stk.get(g, 0.0)) > 0.5:
			g0 = g
			break
	var room := float(sim.call("get_place_remaining_units_for_good", pid, g0, str(eb["source_key"])))
	var had := float(stk[g0])
	stk[g0] = had + room + 5.0
	var ov: Dictionary = sim.call("get_place_storage_usage", pid)
	ok("NEG five units of %s past the room left are an overflow" % g0, float(ov["overflow_units"]) >= 4.99, "%.2f over" % float(ov["overflow_units"]))
	stk[g0] = had

	# 4. caravans: a manifest its wagons hold, landed and no more
	var cvs: Array = sim.get("caravans")
	var bad: Array = []
	var held := 0
	for cv: Dictionary in cvs:
		var load: Array = cv.get("load", []) as Array
		for sec: Variant in load:
			var sd: Dictionary = sec as Dictionary
			if str(sd["good"]) == "":
				continue
			held += 1
			var cap := float(sim.call("_wagon_sec_cap", str(sd["good"])))
			if float(sd["qty"]) > cap + 1e-3:
				bad.append("%s %s %.1f > %.1f" % [str(cv["convoy_kind"]), str(sd["good"]), float(sd["qty"]), cap])
	ok("every caravan's load lies in its wagons' sections, none over (%d sections loaded)" % held, bad.is_empty(), str(bad))
	var no_room: Array = []
	for kind: String in (sim.get("CARAVAN_IMPORTS") as Dictionary):
		for g: String in (sim.get("CARAVAN_IMPORTS") as Dictionary)[kind]:
			if float(sim.call("_wagon_sec_cap", g)) < 1.0:
				no_room.append(g)
	for kind2: String in (sim.get("CARAVAN_TRADE") as Dictionary):
		for g2: String in ((sim.get("CARAVAN_TRADE") as Dictionary)[kind2] as Dictionary)["out"]:
			if float(sim.call("_wagon_sec_cap", g2)) < 1.0:
				no_room.append(g2)
	ok("every good a caravan trades fits a strip of a wagon's bed", no_room.is_empty(), str(no_room))
	var met: Dictionary = sim.get("metrics")
	print("      caravan trades %d, imports landed beyond a manifest %.2f; produced %.0f, cart deliveries %d, meals %d, imported %s" % [int(met.get("caravan_trades", 0)), float(met.get("caravan_unmanifested", 0.0)),
		float(met.get("goods_produced", 0.0)), int(met.get("cart_deliveries", 0)), int(met.get("meals_had", met.get("meals", 0))), str(((sim.get("ledger") as Dictionary).get("imported", {})))])
	ok("no caravan landed more than it carried", float(met.get("caravan_unmanifested", 0.0)) < 1e-3)

	print("skywatch_storage_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true


func _report(sim: Node3D, when: String) -> Dictionary:
	var rep: Dictionary = sim.call("get_city_storage_budget_report")
	var places: Dictionary = sim.get("places")
	var worst: Array = []
	var unb: Array = []
	for pid: String in places:
		var u: Dictionary = sim.call("get_place_storage_usage", pid)
		if float(u.get("overflow_units", 0.0)) > 0.01:
			worst.append("%s %s" % [pid, str(u["over_goods"])])
		if bool(u.get("unbounded", false)):
			unb.append(pid)
	print("      %s: %.1f units over in %d places %s; %d places with goods and no containers %s" % [when, float(rep["overflow_units"]),
		int(rep["overflow_places"]), str(worst.slice(0, 8)), unb.size(), str(unb.slice(0, 12))])
	return rep
