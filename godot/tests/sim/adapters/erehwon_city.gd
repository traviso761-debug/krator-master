extends "res://tests/sim/adapters/erewhon.gd"
## Erehwon City in the open world (xanadu/xa_placed_erehwon_sim.gd: Erewhon's sim on the 1,524 buildings the open world draws,
## a person a drawn bed, about 15,000), read as Erewhon's adapter reads the small town. Its scene builds it with nothing drawn.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=erehwon_city --days=2


func scene_path() -> String:
	return "res://tests/sim/erehwon_city_scene.tscn"


func label() -> String:
	return "Erehwon City"


## H1, H2 on the city's own script: the open world's mount ticks it with the sky's day, and its hour's work and its people's
## tasks come off the one clock
func host_checks(off: Callable) -> void:
	if _body(FileAccess.get_file_as_string("res://xanadu/xa_erehwon_city_mount.gd"), "tick").find("tick_frame") < 0:
		off.call("H1 day fixed", "xa_erehwon_city_mount.gd does not tick the city's sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://xanadu/xa_placed_erehwon_sim.gd")
	var sm := _body(ss, "step_minutes")
	if sm.find("_hour_chores(") < 0 or sm.find("_run_due()") < 0 or _body(ss, "_hour_chores").find("_produce_hour") < 0:
		off.call("H2 two clocks", "the city's economy is not stepped by the people's minute")


## the longest walk it gives anyone: the most a commute or a district market's round runs to by the streets
func stuck_bound() -> float:
	var places: Dictionary = sim.get("places")
	var longest := 0.0
	var seen := {}
	for c: Dictionary in cits:
		var w := str(c["work"])
		if w != "" and not seen.has(str(c["home"]) + w):
			seen[str(c["home"]) + w] = true
			longest = maxf(longest, _way_m(places[str(c["home"])]["door"], places[w]["door"]))
	for id: String in (sim.get("_served") as Array):
		longest = maxf(longest, _way_m(places[(sim.get("depot_of") as Dictionary)[id]]["door"], places[id]["door"]))
	return maxf(90.0, longest / ErSim.WALK_M_MIN + 15.0)


func _way_m(a: Vector2, b: Vector2) -> float:
	var pts: Array = sim.call("find_route", a, b)
	var L := 0.0
	for i: int in range(1, pts.size()):
		L += (pts[i - 1] as Vector2).distance_to(pts[i] as Vector2)
	return L


func extra_report() -> void:
	var r: Dictionary = sim.call("city_report")
	for k: String in r:
		print("  city %s: %s" % [k, str(r[k])])
	print("  setup %d ms" % int(scene.get("setup_ms")))
	var none := {}
	var most := {}
	for c: Dictionary in cits:
		if int(_meals[c["id"]]) == 0:
			var d := str((sim.get("depot_of") as Dictionary).get(str(c["home"]), ""))
			none[d] = int(none.get(d, 0)) + 1
	print("  unfed by market: ", none)
	for id: String in (sim.get("depots") as Array):
		var p: Dictionary = (sim.get("places") as Dictionary)[id]
		var h: Vector2 = sim.call("held", id)
		var T: Dictionary = (sim.get("target") as Dictionary)[id]
		var tk := 0.0
		for g: String in T:
			tk += float(T[g])
		most[id] = [p["key"], "%.0f,%.0f" % [p["door"].x, p["door"].y], int(p["cap_kg"]), int(tk), int(h.x), int(p["stock"].get("grain", 0.0))]
	print("  markets [key, at, room, target, held, grain]: ", most)
	super.extra_report()
