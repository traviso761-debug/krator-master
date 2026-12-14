extends SceneTree
## Kautoa's quest hooks (isles/is_hooks.gd; the proposal's step K4), headless: each hook is a state the sim reaches. For each
## the test checks there is no notice before (NEG), brings the state about through the sim's own entry point, checks the
## notice stands with a real giver, then clears the state and checks the notice comes down (the state can come again).
## Then the sim runs two days on its own and the notices it reaches are reported.
##   & <godot> --headless --path godot --script res://tests/kautoa_hooks_test.gd

var scene: Node3D = null
var sim: Node3D = null
var hooks: RefCounted = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  %s %s" % [name, detail])
	else:
		fails += 1
		print("FAIL  %s %s" % [name, detail])


func _initialize() -> void:
	scene = (load("res://kautoa.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _n(hook: int) -> Array:
	hooks.call("hour", sim)
	return hooks.call("notices", hook)


func _givers_real(n: Dictionary) -> bool:
	for g: Variant in (n.get("givers", []) as Array):
		if str(g) == "" or (sim.call("_cit", str(g)) as Dictionary).is_empty():
			return false
	return not (n.get("givers", []) as Array).is_empty()


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 10:
		return false
	sim = scene.get("sim")
	if sim == null or (sim.get("citizens") as Array).is_empty():
		return false
	hooks = sim.get("hooks")
	ok("the ward plan's sim has its hooks", hooks != null)
	if hooks == null:
		quit(1)
		return true
	var places: Dictionary = sim.get("places")
	var m: Dictionary = sim.get("metrics")
	ok("the households are by compound", int(m.get("wards_homes_new", 0)) > 300 and int(m.get("wards_people_rehoused", 0)) == int(m.get("wards_people_census", -1)),
		"(%d compound homes, %d of the census's %d people)" % [int(m.get("wards_homes_new", 0)), int(m.get("wards_people_rehoused", 0)), int(m.get("wards_people_census", 0))])
	ok("the trades work in the under-houses", int(m.get("wards_trades_moved", 0)) > 0 and int(m.get("wards_trades_unplaced", 0)) == 0,
		"(%d moved, %d unplaced)" % [int(m.get("wards_trades_moved", 0)), int(m.get("wards_trades_unplaced", 0))])
	var plots: Array = (sim.get("place_ids") as Array).filter(func(id: String) -> bool: return bool((places[id] as Dictionary).get("ward_plot", false)))
	var worked := plots.filter(func(id: String) -> bool: return not ((places[id] as Dictionary)["workers"] as Array).is_empty())
	ok("the ward plots are fields worked by the wards' people", plots.size() >= 10 and worked.size() >= plots.size() / 2,
		"(%d plots, %d worked)" % [plots.size(), worked.size()])
	# 1 the tomb that moved
	var cont: Dictionary = hooks.get("contested")
	ok("NEG 1 no tomb notice before a tomb is raised", _n(1).is_empty())
	if not cont.is_empty():
		var plot: String = cont.keys()[0]
		hooks.call("raise_tomb", sim, plot, str(cont[plot][1]))
		var n1: Array = _n(1)
		ok("1 a tomb on a contested plot posts the notice, both ward heads its givers", n1.size() == 1 and _givers_real(n1[0]) and (n1[0]["givers"] as Array).size() == 2, str(n1.map(func(n: Dictionary) -> Variant: return n["givers"])))
		hooks.call("settle_tomb", plot)
		ok("1 settled, the notice comes down", _n(1).is_empty())
	else:
		ok("1 a contested plot exists", false, "(none)")
	# 2 a daughter's bay
	ok("NEG 2 no bay notice before a betrothal", _n(2).is_empty())
	var hh := ""
	for H_v: Variant in (sim.get("households") as Array):
		if str(((places.get(str((H_v as Dictionary)["home"]), {})) as Dictionary).get("compound", "")) != "":
			hh = str((H_v as Dictionary)["id"])
			break
	hooks.call("betroth", sim, hh)
	var n2: Array = _n(2)
	ok("2 a betrothal with no timber in the town posts the notice", n2.size() == 1 and _givers_real(n2[0]) and float(n2[0]["state"]["town_timber_kg"]) < 1200.0, str(n2.map(func(n: Dictionary) -> Variant: return n["state"])))
	var st: Dictionary = sim.call("_store_for", "timber")
	if not st.is_empty():
		sim.call("_put", st, "timber", 1300.0)
	ok("2 the timber in, the notice comes down", _n(2).is_empty())
	# 3 the naval base's keys
	var ars: String = hooks.get("arsenal")
	var n3: Array = _n(3)
	ok("3 the old arsenal is sealed with goods on its books, and its notice stands", ars != "" and n3.size() == 1 and _givers_real(n3[0]), "(%s, %s)" % [ars, str(n3.map(func(n: Dictionary) -> Variant: return n["state"]))])
	if ars != "":
		(places[ars] as Dictionary)["sealed"] = false
		ok("NEG 3 unsealed, the notice comes down", _n(3).is_empty())
		(places[ars] as Dictionary)["sealed"] = true
	# 4 short weight at the quay
	var ship: Dictionary = {}
	for s_v: Variant in (sim.get("ships") as Array):
		if str((s_v as Dictionary).get("route", "")) != "farms":
			ship = s_v
			break
	ship["short_kg"] = 0.0
	ok("NEG 4 no short-weight notice from a true bill", _n(4).is_empty())
	hooks.call("skim", sim, str(ship["id"]), 0.1)
	sim.call("_load_far", ship)
	var n4: Array = _n(4)
	ok("4 a ship loaded short of its bill posts the notice", n4.size() == 1 and float(n4[0]["state"]["short_kg"]) > 0.0 and _givers_real(n4[0]), str(n4.map(func(n: Dictionary) -> Variant: return n["state"])))
	ship["short_kg"] = 0.0
	ok("4 its next voyage billed true, the notice comes down", _n(4).is_empty())
	# 5 the royal landing
	ok("NEG 5 no landing notice with the landing empty", _n(5).is_empty())
	hooks.call("land_visitor", sim, "oruwa")
	var n5: Array = _n(5)
	ok("5 a canoe at the royal landing posts the notice", n5.size() == 1 and _givers_real(n5[0]) and hooks.get("royal_berth") != Vector2.INF, str(n5.map(func(n: Dictionary) -> Variant: return n["state"])))
	(hooks.get("visitors") as Array).clear()
	ok("5 the crew found, the notice comes down", _n(5).is_empty())
	# 6 a hungry ward
	ok("NEG 6 no hungry-ward notice with every plot sound", _n(6).is_empty())
	var plot6: String = plots[0] if not plots.is_empty() else ""
	var ward6: String = str((places.get(plot6, {}) as Dictionary).get("ward", ""))
	hooks.call("blight", sim, plot6)
	ok("NEG 6 a blight alone, the ward fed, posts no notice", _n(6).is_empty())
	for H_v2: Variant in (sim.get("households") as Array):
		var H: Dictionary = H_v2
		if str((places.get(str(H["home"]), {}) as Dictionary).get("ward", "")) != ward6:
			continue
		H["pantry"] = {}
		var acct := "hh:" + str(H["id"])
		sim.call("_pay", acct, str(sim.get("treasury")), float(sim.call("_bal", acct)), "test: the ward's purses spent")
	var n6: Array = _n(6)
	ok("6 a blighted plot and its ward's households without food or money post the notice", n6.size() == 1 and _givers_real(n6[0]), str(n6.map(func(n: Dictionary) -> Variant: return n["state"])))
	(places[plot6] as Dictionary)["blight"] = false
	ok("6 replanted, the notice comes down", _n(6).is_empty())
	# 7 the rider's rookery
	ok("NEG 7 no loose-mount notice with every mount in", _n(7).is_empty())
	var stable := ""
	for id: String in sim.get("place_ids"):
		if int((places[id] as Dictionary).get("mounts", 0)) > 0:
			stable = id
			break
	hooks.call("escape", sim, stable)
	var n7: Array = _n(7)
	ok("7 a mount loose in the hills posts the notice", stable != "" and n7.size() == 1 and _givers_real(n7[0]), str(n7.map(func(n: Dictionary) -> Variant: return n["state"])))
	hooks.call("recapture", sim, 0)
	ok("7 brought back, the notice comes down", _n(7).is_empty())
	# the sim on its own for two days: what it reaches
	var t0 := Time.get_ticks_msec()
	for _i in range(2 * 1440 / 2):
		sim.call("step_minutes", 2.0)
	var hist: Array = hooks.get("history")
	var ups := {}
	for h: Array in hist:
		if str(h[1]) == "up":
			var k := str(h[2]).get_slice(":", 0)
			ups[k] = int(ups.get(k, 0)) + 1
	print("  two days on its own (%d ms): notices posted %s; standing %d" % [Time.get_ticks_msec() - t0, str(ups), (hooks.call("notices", 0) as Array).size()])
	print("kautoa_hooks_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
