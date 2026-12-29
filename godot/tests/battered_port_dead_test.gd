extends SceneTree
## Battered Port's dead (esper/es_dead.gd on battered_port/bp_sim_layer.gd): two guards of the Ring killed in a landing,
## one on the quay and one on the rim, are fetched, borne, laid out, mourned and buried, with no job left over. The walk
## estimate the funeral is planned by (_walk_min) is held against the walks the sim gives. Headless, the sim alone:
##   <godot> --headless --path godot --script res://tests/battered_port_dead_test.gd
const BpSim := preload("res://battered_port/bp_sim_layer.gd")

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var s: Node3D = BpSim.new()
	root.add_child(s)
	s.call("setup_simulation", null, null, 0.0, 6.0, null)
	s.set("landings_enabled", false)
	s.set("raid", {})
	s.call("step_minutes", 30.0)
	var dl: Node = s.get("dead_layer")
	var reg: RefCounted = dl.get("reg")
	var citizens: Array = s.get("citizens")
	# a landing beaten off, and two of the guards who fell in it
	var r: Dictionary = s.call("make_raid", "fields", float(s.get("clock_min")) + 40.0)
	r["force_outcome"] = "broken"
	while str(r["state"]) != "contact" and float(s.get("clock_min")) < 720.0:
		s.call("step_minutes", 2.0)
	ok("the landing is struck", str(r["state"]) == "contact", str(r["state"]))
	var guards: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["role"]) == "guard" and str(c["age"]) == "adult" and not c.has("hero") and guards.size() < 2 \
				and (guards.is_empty() or str((guards[0] as Dictionary)["hh"]) != str(c["hh"])):
			guards.append(c)
	var spots: Array = [r["target_pt"], Vector2(-120.0, -560.0)]
	var ids: Array = []
	for i in range(guards.size()):
		var g: Dictionary = guards[i]
		g["dead"] = true
		s.call("_choose_task", g)
		ids.append(str(dl.call("unseen", str(g["name"]), "friend", spots[i], str(g["id"]))))
	ok("two guards lie dead", ids.size() == 2)
	var st := func(id: String) -> String: return str((reg.call("get_rec", id) as Dictionary).get("state", ""))
	var borne := {}
	var at_grave := {}               # corpse id -> the most mourners standing at the grave at once
	while float(s.get("clock_min")) < 24.0 * 60.0:
		s.call("step_minutes", 2.0)
		var now: float = float(s.get("clock_min"))
		var done := true
		for id: String in ids:
			if st.call(id) == "borne":
				borne[id] = true
			var n := 0
			for c_v: Variant in citizens:
				var c: Dictionary = c_v
				if str(c["act"]) == "MOURN" and str(c["place"]) == "es.funeral.%s" % id and now >= float(c["t1"]):
					n += 1
			at_grave[id] = maxi(int(at_grave.get(id, 0)), n)
			done = done and st.call(id) == "buried"
		if done and (dl.get("jobs") as Dictionary).is_empty():
			break
	var rep: Dictionary = dl.call("report")
	print("      said: ", dl.get("said"))
	print("      by %.1f h: %s; at the graves %s" % [float(s.get("clock_min")) / 60.0, str(rep), str(at_grave)])
	for i in range(ids.size()):
		var where: String = ["on the quay", "on the rim"][i]
		ok("the guard killed %s is borne" % where, borne.has(ids[i]))
		ok("... mourned at the grave", int(at_grave.get(ids[i], 0)) >= 3, "%d at once" % int(at_grave.get(ids[i], 0)))
		ok("... and buried", st.call(ids[i]) == "buried", st.call(ids[i]))
	ok("a funeral and a grave each", int(rep["funerals"]) == 2 and int(rep["graves"]) == 2 and int(rep["funerals_on"]) == 0)
	var undertaking := 0
	for c_v: Variant in citizens:
		if (c_v as Dictionary).has("undertake"):
			undertaking += 1
	ok("no job is left over", (dl.get("jobs") as Dictionary).is_empty() and undertaking == 0, "%d jobs, %d bearers" % [(dl.get("jobs") as Dictionary).size(), undertaking])
	_walks(s)
	print("battered_port_dead_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## the estimate against the walk _assign gives, from homes on both tiers to the burial ground
func _walks(s: Node3D) -> void:
	if not s.has_method("_walk_min"):
		ok("the sim estimates a walk (_walk_min)", false)
		return
	var places: Dictionary = s.get("places")
	var worst := 0.0
	var n := {"rim": 0, "cove": 0}
	var by_way := {"stair": 0, "hoist": 0}
	var seats: int = (s.get("_hoist_seats") as Dictionary).size()
	var homes := {}
	for c_v: Variant in (s.get("citizens") as Array):
		var c: Dictionary = c_v
		var home: String = str(c["home"])
		var tier: String = str((places[home] as Dictionary)["tier"])
		if homes.has(home) or int(n[tier]) >= 20:
			continue
		homes[home] = c
		n[tier] = int(n[tier]) + 1
		s.call("_walk_min", home, "es.burial")
	ok("an estimate books no hoist seat", (s.get("_hoist_seats") as Dictionary).size() == seats)
	for home: String in homes:
		var c: Dictionary = homes[home]
		var H: Dictionary = places[home]
		c["place"] = home
		c["spot"] = H["door"]
		c["t1"] = float(s.get("clock_min"))
		var route: Dictionary = s.call("find_route", H["door"], (places["es.burial"] as Dictionary)["door"], str(H["tier"]), "rim")
		for w: String in by_way:
			for k_v: Variant in (route["kinds"] as Array):
				if str(k_v).begins_with(w):
					by_way[w] = int(by_way[w]) + 1
					break
		s.call("_assign", c, "es.burial", "MOURN", 1.0)
		worst = maxf(worst, absf(float(c["t1"]) - float(c["t0"]) - float(s.call("_walk_min", home, "es.burial"))))
	# (a cradle comes within its cycle and the estimate takes the mean, so half a cycle either way, and a step to a spot: 40 m)
	var may: float = float(s.get("HOIST_CYCLE")) * 0.5 + 40.0 / float(s.get("WALK_M_MIN"))
	ok("the walk estimate is the walk, to half a hoist cycle", int(n["rim"]) > 0 and int(n["cove"]) > 0 and worst <= may,
		"worst %.2f min (%.1f may be) over %d rim and %d cove homes; ways %s" % [worst, may, int(n["rim"]), int(n["cove"]), str(by_way)])
