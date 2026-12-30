extends RefCounted
## Gihon's adapter for the shared town audit (`res://tests/sim/town_audit.gd`).
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=gihon --days=10 --no-crowd

const GhSim := preload("res://gihon/gh_sim.gd")
const GhWorks := preload("res://gihon/gh_works.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "DRINK", "WORK"]

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _pre_users: Array = []
var _walk_acc := [0.0, 0.0]
var _walk_by := {}
var _seat_pts := {}
var _seat_samples := 0
var _sat_sum := 0
var _sat_max := 0
var _sat_by_act := {}


func scene_path() -> String:
	return "res://gihon.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	sim = sc.get("sim")
	if sim == null:
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	cits = sim.get("citizens")
	for c: Dictionary in cits:
		var n: Dictionary = c["needs"]
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]
		_meals[c["id"]] = 0
		_drinks[c["id"]] = 0
	return true


func label() -> String:
	return "Gihon"


func walk_m_min() -> float:
	return GhSim.WALK_M_MIN


func now() -> float:
	return float(sim.get("clock_min"))


func step(m: float) -> void:
	var t0 := now()
	_pre_users = []
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t0 >= float(c["t1"]):
			_pre_users.append(_pos(c))
		_walk_acc[1] += m
		if t0 < float(c["t1"]):
			_walk_acc[0] += m
			_walk_by[str(c["act"])] = float(_walk_by.get(str(c["act"]), 0.0)) + m
	sim.call("step_minutes", m)
	for c: Dictionary in cits:
		var n: Dictionary = c["needs"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) > float(pv[0]) + 0.2 and float(n["eat"]) >= 0.999:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) > float(pv[1]) + 0.2 and float(n["drink"]) >= 0.999:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]


func _body(src: String, fname: String) -> String:
	var i := src.find("func %s(" % fname)
	if i < 0:
		return ""
	var j := src.find("\nfunc ", i + 5)
	return src.substr(i) if j < 0 else src.substr(i, j - i)


func host_checks(off: Callable) -> void:
	var host_src := FileAccess.get_file_as_string("res://gihon.gd")
	var proc := _body(host_src, "_process")
	if proc.find("tick_frame") < 0 or proc.find("sky.day") < 0:
		off.call("H1 day fixed", "gihon.gd's _process does not tick the sim with sky.day and sky.hour")
	var ss := FileAccess.get_file_as_string("res://gihon/gh_sim.gd")
	if _body(ss, "tick_frame").find("step_minutes(") < 0:
		off.call("H1 day fixed", "gh_sim.gd's tick_frame does not step the people's minutes to the sky's clock")
	var sm := _body(ss, "step_minutes")
	if sm.find("_produce_hour()") < 0 or sm.find("SLICE_MIN") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return cits


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


func person(c: Dictionary) -> Dictionary:
	var t := now()
	var act := str(c["act"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]],
		"skip": false, "walking": t < float(c["t1"]), "m_min": float(c.get("speed", GhSim.WALK_M_MIN)),
		"work_place": str(c["place"]) if act == "WORK" and t >= float(c["t1"]) else "",
		"meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]])}


func stuck_bound() -> float:
	var places: Dictionary = sim.get("sim_places")
	var mt: Dictionary = sim.get("metrics")
	var fails0: int = int(mt.get("route_failures", 0))
	var pairs := {}
	for c: Dictionary in cits:
		var w := str(c["work"])
		if w != "" and places.has(w) and places.has(str(c["home"])):
			pairs[str(c["home"]) + ">" + w] = [str(c["home"]), w]
	for cv: Dictionary in (sim.get("caravans") as Array):
		var halt := str(sim.call("_caravan_halt", cv))
		if halt != "":
			for id: String in places:
				if bool((places[id] as Dictionary).get("store", false)) or not ((places[id] as Dictionary).get("lines", []) as Array).is_empty():
					pairs[id + ">" + halt] = [id, halt]
	var longest := 0.0
	for pr: Array in pairs.values():
		var pts: Array = sim.call("find_route", (places[pr[0]] as Dictionary)["door"], (places[pr[1]] as Dictionary)["door"])
		var L := 0.0
		for i: int in range(1, pts.size()):
			L += (pts[i - 1] as Vector2).distance_to(pts[i] as Vector2)
		longest = maxf(longest, L / GhSim.WALK_M_MIN)
	mt["route_failures"] = fails0
	return maxf(90.0, longest + 15.0)


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	var n := 0
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) == "SLEEP" and t >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(c["bed"] as Vector2) > 0.5:
				n += 1
	return n


func homeless() -> int:
	var n := 0
	var taken := {}
	for c: Dictionary in cits:
		var b: Vector2 = c["bed"]
		var key := "%s|%.2f|%.2f" % [c["home"], b.x, b.y]
		if taken.has(key):
			n += 1
		else:
			taken[key] = true
	return n


func walk_share() -> float:
	return float(_walk_acc[0]) / maxf(1.0, float(_walk_acc[1]))


func _home_seats(home: String) -> Array:
	var S: RefCounted = sim.get("seats")
	if S == null:
		return []
	if _seat_pts.is_empty():
		var by: Dictionary = S.get("by_id")
		for sid: String in by:
			var rm := str((by[sid] as Dictionary).get("room", ""))
			if not _seat_pts.has(rm):
				_seat_pts[rm] = []
			var st: Vector3 = S.call("stand_spot", sid)
			(_seat_pts[rm] as Array).append(Vector2(st.x, st.z))
	return _seat_pts.get(home, [])


func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("sim_places")
	for id: String in places:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		if not st.is_empty() or not (p.get("containers", []) as Array).is_empty():
			var p_pts: Array = (p.get("spots", []) as Array).duplicate()
			for cr: Dictionary in (p.get("containers", []) as Array):
				p_pts.append(Vector2(float(cr["x"]), float(cr["z"])))
			out["place:" + id] = [p["door"], st.duplicate(), p_pts]
	for hh: Dictionary in (sim.get("households") as Array):
		var home: Dictionary = places[str(hh["home"])]
		var h_pts: Array = (home.get("spots", []) as Array).duplicate()
		h_pts.append_array(home.get("beds", []) as Array)
		h_pts.append_array(_home_seats(str(hh["home"])))
		out["pantry:" + str(hh["id"])] = [home["door"], (hh["pantry"] as Dictionary).duplicate(), h_pts]
	for c: Dictionary in cits:
		for k_b: String in ["bag", "load"]:
			var bag: Dictionary = c.get(k_b, {})
			if not bag.is_empty():
				out["%s:%s" % [k_b, str(c["id"])]] = [sim.call("citizen_pos", c)["pos"], bag.duplicate()]
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			var route: Array = cv["route"]
			var at: Vector2 = (route[-1] as Vector2) if not route.is_empty() else Vector2.ZERO
			var b_pts: Array = [at]
			for k: int in range(maxi(1, int(cv.get("beasts", 1)))):
				var po: Dictionary = sim.call("_caravan_pose", cv, k, float(sim.get("clock_min")))
				if bool(po.get("on", false)):
					b_pts.append(po["pos"])
			out["cv:" + str(cv["id"])] = [at, (cv["cargo"] as Dictionary).duplicate(), b_pts]
	return out


func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


func ledger_report() -> Variant:
	var rep: Dictionary = sim.call("get_ledger_report")
	return {"max_abs_residual": float(rep.get("max_abs_residual", 0.0)), "money_residual": float(rep.get("money_residual", 0.0))}


func holdings() -> Variant:
	return sim.call("_sum_goods_booked")


func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


func stores() -> Variant:
	var out: Array = []
	var places: Dictionary = sim.get("sim_places")
	for id: String in places:
		var p: Dictionary = places[id]
		var kg := 0.0
		for g: String in (p["stock"] as Dictionary):
			kg += maxf(0.0, float((p["stock"] as Dictionary)[g]))
		if kg <= EPS:
			continue
		if not p.has("cap_kg"):
			out.append({"id": "%s (%s)" % [id, p["key"]], "kg": kg, "m3": 0.0, "cap_kg": -1.0, "cap_m3": -1.0})
		else:
			var hm: Vector2 = sim.call("held", id)
			out.append({"id": id, "kg": hm.x, "m3": hm.y, "cap_kg": float(p["cap_kg"]), "cap_m3": float(p["cap_m3"])})
	return out


func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		if not (c.get("bag", {}) as Dictionary).is_empty():
			out.append({"id": str(c["id"]) + " (bag)", "kg": float(sim.call("_bag_kg", c)), "cap_kg": GhSim.BAG_KG})
		var ld: Dictionary = c.get("load", {})
		if not ld.is_empty():
			var kg := 0.0
			for g: String in ld:
				kg += float(ld[g])
			out.append({"id": str(c["id"]) + " (haul)", "kg": kg, "cap_kg": GhSim.HAUL_KG})
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "gone":
			continue
		out.append({"id": "%s %s" % [cv["kind"], cv["id"]], "kg": float(sim.call("caravan_kg", cv)), "cap_kg": float(sim.call("caravan_cap", cv))})
	return out


func assumed() -> Array:
	return []


func seat_audit() -> Variant:
	if sim.get("seats") == null:
		return null
	var sr: Dictionary = sim.call("seat_report")
	_seat_samples += 1
	_sat_sum += int(sr.get("sat", 0))
	_sat_max = maxi(_sat_max, int(sr.get("sat", 0)))
	for a: String in (sr.get("by_act", {}) as Dictionary):
		_sat_by_act[a] = int(_sat_by_act.get(a, 0)) + int(sr["by_act"][a])
	var out: Array = []
	for line: Variant in (sr.get("audit", []) as Array):
		out.append(str(line))
	for w: Variant in (sr.get("wrong", []) as Array):
		out.append("%s thinks it holds a seat that is not its" % str(w))
	return out


func stacked() -> int:
	var S: RefCounted = sim.get("seats")
	var by: Dictionary = S.get("by_id") if S != null else {}
	var pts: Array = []
	var floors: Array = []
	for c: Dictionary in cits:
		var cp: Dictionary = sim.call("citizen_pos", c)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		pts.append(cp["pos"])
		floors.append(float((by[str(cp["seat"])] as Dictionary)["floor_y"]) if cp.has("seat") and by.has(str(cp["seat"])) else null)
	return KTownPlaces.stacked(pts, 0.6, floors)


func users() -> Array:
	var out: Array = _pre_users.duplicate()
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
			out.append(_pos(c))
	return out


func worked_places() -> Array:
	var have := {}
	for c: Dictionary in cits:
		if str(c["work"]) != "":
			have[str(c["work"])] = true
	var out: Array = []
	var places: Dictionary = sim.get("sim_places")
	for id: String in have:
		if places.has(id) and int((places[id] as Dictionary)["posts"]) > 0:
			out.append(id)
	return out


func kmoney() -> Variant:
	return sim.get("kmoney")


func money_mirror_off() -> Array:
	return sim.call("money_mirror_off")


func trade_once() -> Variant:
	var km: Variant = kmoney()
	if not sim.has_method("shop_record") or km == null:
		return null
	var shop: Dictionary = sim.call("shop_record")
	if shop.is_empty():
		return {"ok": false, "why": "no market to trade at"}
	var inv: RefCounted = sim.call("get_player_inv")
	var good := ""
	var cheapest := INF
	for g: String in (shop["prices"] as Dictionary):
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and float((shop["prices"] as Dictionary)[g]) < cheapest:
			cheapest = float((shop["prices"] as Dictionary)[g])
			good = g
	if good == "":
		return {"ok": false, "why": "the market holds nothing to sell"}
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("amount", "gh_" + good))
	var off: Array = sim.call("money_mirror_off")
	var resid: float = float(rep.get("max_abs_residual", rep.get("max_err", 0.0)))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or resid > 1e-3 or not off.is_empty():
		return {"ok": false, "why": "player purchase of %s: %s, bag %.1f, residual %.4f, %s" % [good, str(r1.get("why", "")), have, resid, str(off)]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %.0f work hours" % [
		cits.size(), (sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("drinks", 0)),
		int(mt.get("purchases", 0)), float(mt.get("work_hours", 0.0))])
	if sim.get("seats") != null:
		var rp: Dictionary = (sim.get("seats") as RefCounted).call("report")
		print("  seats: %d in furnished rooms (%d at tables); sat %.1f avg, %d max; by act %s" % [
			int(rp["seats"]), int(rp["at_tables"]), float(_sat_sum) / maxf(1.0, float(_seat_samples)),
			_sat_max, JSON.stringify(_sat_by_act)])
	print("  goods: %.0f kg made, %d convoys in, %d trades, %d out; qud struck %d, bullion %.1f kg, treasury %.0f qud" % [
		float(mt.get("produced", 0.0)), int(mt.get("caravan_arrivals", 0)), int(mt.get("caravan_trades", 0)),
		int(mt.get("caravan_departures", 0)), int(sim.get("qud_struck")), float(sim.get("gold_bullion_kg")),
		float((sim.get("money") as Dictionary).get("treasury", 0.0))])
	for ln: String in KTownLines.report(mt.get("line_diag", {}), sim.get("short")):
		print("  ", ln)
	print("  porters: %d trips, %.0f kg carried, %d hauls to barges/caravans" % [
		int(mt.get("porter_trips", 0)), float(mt.get("carried_kg", 0.0)), int(mt.get("caravan_hauls", 0))])
