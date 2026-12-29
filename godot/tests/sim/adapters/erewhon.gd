extends RefCounted
## Erehwon's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads erewhon/er_sim_layer.gd
## (a small rewrite with Esper's API shape: street Dijkstra, beds from the furnishing plan, stock as loose floats, money on
## KMoney accounts, production by the hands at work) the way tests/erewhon_test.gd loads it, and changes nothing in the sim.
## The scene (erewhon.gd on esper.gd) builds the sim in _ready, so it is there by the runner's tenth frame.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=erewhon --days=2 --no-crowd
## (--no-crowd skips the figures, as erewhon_test.gd does with enable_crowd = false; the sim is the same without them.)
const ErSim := preload("res://erewhon/er_sim_layer.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "DRINK", "WORK"]
const KTrade := preload("res://krator/items/ktrade.gd")

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _pre_users: Array = []


func scene_path() -> String:
	return "res://erewhon.tscn"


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
	return "Erehwon"


## the pace the layer times its walks at (er_sim_layer.gd WALK_M_MIN, KGamePace.town_m_per_min since RECONCILE step 2)
func walk_m_min() -> float:
	return ErSim.WALK_M_MIN


func now() -> float:
	return float(sim.get("clock_min"))


## a meal is the eat need set back to full (_complete's EAT sets it to 1.0); a BUY also lifts eat by 0.35 with nothing
## eaten (to under 0.8, since a BUY is chosen below 0.45), so a rise that stops short of full is not counted as a meal. A
## drink is the drink need set back to 1.0. Those using goods at the start of the minute are kept for users()
func step(m: float) -> void:
	var t0 := now()
	_pre_users = []
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t0 >= float(c["t1"]):
			_pre_users.append(_pos(c))
		# (citizen-minutes lived and on the way: before its arrival, t1, a citizen is walking, as Esper counts it)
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


## the text of one function in a script's source ("" when it has none)
func _body(src: String, fname: String) -> String:
	var i := src.find("func %s(" % fname)
	if i < 0:
		return ""
	var j := src.find("\nfunc ", i + 5)
	return src.substr(i) if j < 0 else src.substr(i, j - i)


## H1: the host ticks the sim with the sky's day (erewhon.gd keeps esper.gd's _process unless it writes its own) and the
## layer's tick_frame steps the people's minutes up to it; H2: the economy (_produce_hour) is stepped inside the people's
## slices (er_sim_layer.gd has no _slice: step_minutes slices by SLICE_MIN itself)
func host_checks(off: Callable) -> void:
	var host := FileAccess.get_file_as_string("res://erewhon.gd")
	var proc := _body(host, "_process")
	if proc == "":
		proc = _body(FileAccess.get_file_as_string("res://esper.gd"), "_process")
	if proc.find("tick_frame(") < 0:
		off.call("H1 day fixed", "erewhon.gd (or esper.gd's _process) does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://erewhon/er_sim_layer.gd")
	if _body(ss, "tick_frame").find("step_minutes(") < 0:
		off.call("H1 day fixed", "er_sim_layer.gd's tick_frame does not step the people's minutes to the sky's clock")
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
		"skip": false, "walking": t < float(c["t1"]), "m_min": float(c.get("speed", ErSim.WALK_M_MIN)),
		"work_place": str(c["place"]) if act == "WORK" and t >= float(c["t1"]) else "",
		"meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]])}


## C6a's bound: the longest walk the town gives anyone, plus 15 minutes: a home-to-post commute, or a caravan haul
## from a store to the halt (the mint's pottery, 386 m), by the layer's routes at its pace. The flat 90 minutes it was
## dated from the 72 m minute; at the shared pace it is 386 m, and the mint's hands read as stuck (RECONCILE step 2).
## The routes counted here are not the run's: route_failures is put back
func stuck_bound() -> float:
	var places: Dictionary = sim.get("places")
	var mt: Dictionary = sim.get("metrics")
	var fails0: int = int(mt.get("route_failures", 0))
	var pairs := {}
	for c: Dictionary in cits:
		var w := str(c["work"])
		if w != "" and places.has(w) and places.has(str(c["home"])):
			pairs[str(c["home"]) + ">" + w] = [str(c["home"]), w]
	var halt := ""
	var cvs: Array = sim.get("caravans")
	if not cvs.is_empty():
		halt = str(sim.call("_caravan_halt", cvs[0]))
	if halt != "":
		for id: String in places:
			if bool((places[id] as Dictionary).get("store", false)):
				pairs[id + ">" + halt] = [id, halt]
	# (and a load goes from any store to any other place that keeps goods: JOB_M bounds only how far its porter comes for it)
	for id: String in places:
		if bool((places[id] as Dictionary).get("store", false)):
			for to: String in places:
				if to != id and not ((places[to] as Dictionary).get("stock", {}) as Dictionary).is_empty():
					pairs[id + ">" + to] = [id, to]
	var longest := 0.0
	for pr: Array in pairs.values():
		var pts: Array = sim.call("find_route", (places[pr[0]] as Dictionary)["door"], (places[pr[1]] as Dictionary)["door"])
		var L := 0.0
		for i: int in range(1, pts.size()):
			L += (pts[i - 1] as Vector2).distance_to(pts[i] as Vector2)
		longest = maxf(longest, L / ErSim.WALK_M_MIN)
	mt["route_failures"] = fails0
	return maxf(90.0, longest + 15.0)


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


## a straight read of what the layer holds (it has no off_bed_sleepers): sleepers arrived home whose spot is more than
## 0.5 m off their bed. _assign puts a sleeper's spot on its bed, so this reads what the layer does, not a new rule
func off_bed() -> int:
	var n := 0
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) == "SLEEP" and t >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(c["bed"] as Vector2) > 0.5:
				n += 1
	return n


## metrics["homeless"] is never written by the layer, which deals beds by modulo (beds[k % beds.size()]); a straight read
## of its records instead: the people of a house past its beds, who share a bed another of the house already has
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


## the layer keeps no count of time on the way: MISS
## the share of the town's time on the way, counted by step (every citizen each minute, walking until its t1)
var _walk_acc := [0.0, 0.0]
var _walk_by := {}
func walk_share() -> float:
	return float(_walk_acc[0]) / maxf(1.0, float(_walk_acc[1]))


## every holder's goods: a place's stock at its door or its spots, a pantry anywhere in its house (door, spots, beds), a
## shopper's bag where the shopper is drawn, a caravan's packs at the end of its route (the Great Caravan Halt, where it
## trades)
var _seat_pts := {}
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
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		if not st.is_empty() or not (p.get("containers", []) as Array).is_empty():
			# (taken and set down at its door, the spots its hands stand at, and its containers)
			var p_pts: Array = (p.get("spots", []) as Array).duplicate()
			for cr: Dictionary in (p.get("containers", []) as Array):
				p_pts.append(Vector2(float(cr["x"]), float(cr["z"])))
			out["place:" + id] = [p["door"], st.duplicate(), p_pts]
	for hh: Dictionary in (sim.get("households") as Array):
		var home: Dictionary = places[str(hh["home"])]
		var h_pts: Array = (home.get("spots", []) as Array).duplicate()
		h_pts.append_array(home.get("beds", []) as Array)
		h_pts.append_array(_home_seats(str(hh["home"])))     # (its furnished rooms' seats: a bag is set down from one)
		out["pantry:" + str(hh["id"])] = [home["door"], (hh["pantry"] as Dictionary).duplicate(), h_pts]
	for c: Dictionary in cits:
		for k_b: String in ["bag", "load"]:
			var bag: Dictionary = c.get(k_b, {})
			if not bag.is_empty():
				out["%s:%s" % [k_b, str(c["id"])]] = [sim.call("citizen_pos", c)["pos"], bag.duplicate()]
	out["ferry"] = [sim.call("ferry_pos"), ((sim.get("ferry") as Dictionary)["cargo"] as Dictionary).duplicate()]
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			var route: Array = cv["route"]
			var at: Vector2 = (route[-1] as Vector2) if not route.is_empty() else Vector2.ZERO
			# (each pack beast is a point it loads at: the hands come to the train, not to its lead)
			var b_pts: Array = []
			for k: int in range(int(cv.get("glyptodonts", 1))):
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


## the layer's report is {ok, max_err, rows}: the goods' worst row error and the qud row's error, in the runner's shape
func ledger_report() -> Variant:
	var rep: Dictionary = sim.call("get_ledger_report")
	var rows: Dictionary = rep.get("rows", {})
	var worst := 0.0
	for g: String in rows:
		if g != "qud":
			worst = maxf(worst, float((rows[g] as Dictionary).get("error", 0.0)))
	var mres := float((rows.get("qud", {}) as Dictionary).get("error", 0.0))
	return {"max_abs_residual": worst, "money_residual": mres}


func holdings() -> Variant:
	return sim.call("_sum_goods")


## S1: what rotted in the places' stocks, as the layer booked it (KTownSpoil each night)
func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


## the places holding goods, with what their drawn containers hold (er_goods.gd; a place with stock and none is "no containers")
func stores() -> Variant:
	var out: Array = []
	var places: Dictionary = sim.get("places")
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


## the carriers: the Great Caravan's pack-glyptodont trains (their packs' burden, caravan_cap), and
## the shoppers carrying their bags home (BAG_KG) and the hands carrying a caravan's purchase to the halt (HAUL_KG)
func carriers() -> Variant:
	var out: Array = []
	var cm: Dictionary = (ErSim as GDScript).get_script_constant_map()
	for c: Dictionary in cits:
		if not (c.get("bag", {}) as Dictionary).is_empty():
			out.append({"id": str(c["id"]) + " (bag)", "kg": float(sim.call("_bag_kg", c)), "cap_kg": float(cm["BAG_KG"])})
		var ld: Dictionary = c.get("load", {})
		if not ld.is_empty():
			var kg := 0.0
			for g: String in ld:
				kg += float(ld[g])
			out.append({"id": str(c["id"]) + " (haul)", "kg": kg, "cap_kg": float(cm["HAUL_KG"])})
	var fkg := 0.0
	for g_f: String in ((sim.get("ferry") as Dictionary)["cargo"] as Dictionary):
		fkg += float(sim.get("ferry")["cargo"][g_f])
	out.append({"id": "provision boat", "kg": fkg, "cap_kg": float(cm["FERRY_KG"])})
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "gone":
			continue
		out.append({"id": "caravan %s (%d glyptodonts)" % [cv["id"], int(cv.get("glyptodonts", 0))], "kg": float(sim.call("caravan_kg", cv)),
			"cap_kg": float(sim.call("caravan_cap", cv))})
	return out


## every container is a piece with a rule in cargo_amounts.json (er_goods.gd counts no other), so none is assumed
func assumed() -> Array:
	return []


## the seats (krator/kseats.gd, from the furnished rooms since RECONCILE step 7b): no seat held twice, every holder's
## seat its own; null (MISS) when the scene built no seats. Each call also counts who is sat, for the report
var _seat_samples := 0
var _sat_sum := 0
var _sat_max := 0
var _sat_by_act := {}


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


## people standing still out of doors within 0.6 m of another, where the layer draws them (citizen_pos), as Esper's
## stacked_pairs counts them. Since RECONCILE step 7 the layer deals standing slots on KTownPlaces with the town-wide
## stand grid (it put everyone dealt the same spot on one point, spots[seed % n]), so this is read now. Sitters (drawn
## since step 7b, as Esper's are) are on their seat's floor: two on storeys more than 1.5 m apart (a tower house's rooms
## laid out alike, one above the other) are not stacked, though their plan positions meet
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


## those eating, drinking or working now, and those who were at it at the start of the last minute
func users() -> Array:
	var out: Array = _pre_users.duplicate()
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
			out.append(_pos(c))
	return out


## the places with posts and a hand: the layer never fills a place's workers list, so the hands are read from the
## citizens' work field (_populate deals the posts to the adults there)
func worked_places() -> Array:
	var have := {}
	for c: Dictionary in cits:
		if str(c["work"]) != "":
			have[str(c["work"])] = true
	var out: Array = []
	var places: Dictionary = sim.get("places")
	for id: String in have:
		if places.has(id) and int((places[id] as Dictionary)["posts"]) > 0:
			out.append(id)
	return out


## M1: the layer's KMoney accounts (treasury, tills, purses, trains, the player), its old fields mirrors of them
func kmoney() -> Variant:
	return sim.get("kmoney")


func money_mirror_off() -> Array:
	return sim.call("money_mirror_off")


## T1: the player buys two kilos of a good the market holds through KTrade, as the trade window does, and the goods
## and money books still close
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
	var have: float = float(inv.call("amount", "er_" + good))
	var off: Array = sim.call("money_mirror_off")
	var resid: float = float(rep.get("max_abs_residual", rep.get("max_err", 0.0)))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or resid > 1e-3 or not off.is_empty():
		return {"ok": false, "why": "the player's purchase of %s at the market: %s, in the bag %.1f kg, residual %.4f, %s" % [good, str(r1.get("why", "")), have,
			resid, str(off.slice(0, 2))]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %.0f work hours" % [cits.size(),
		(sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("drinks", 0)), int(mt.get("purchases", 0)),
		float(mt.get("work_hours", 0.0))])
	print("  housing: %d lodged in houses with beds to spare, %d with no bed in the town, %d bed points given twice" % [int(mt.get("lodgers", 0)),
		int(mt.get("unhoused", 0)), int(mt.get("bed_points_twice", 0))])
	print("  standing: slots dealt on KTownPlaces, the farthest %d rings (%.1f m) round its place's spots, at %s" % [int(mt.get("slot_ring_max", 0)),
		1.1 * float(mt.get("slot_ring_max", 0)), str(mt.get("slot_ring_at", "-"))])
	if sim.get("seats") != null:
		var rp: Dictionary = (sim.get("seats") as RefCounted).call("report")
		print("  seats: %d in furnished rooms (%d at tables, %d tables, %d hearths); sat %.1f on average, %d at most; sat-samples by act %s" % [
			int(rp["seats"]), int(rp["at_tables"]), int(rp["tables"]), int(rp["hearths"]), float(_sat_sum) / maxf(1.0, float(_seat_samples)),
			_sat_max, JSON.stringify(_sat_by_act)])
	var cap_t := 0.0
	var held_t := 0.0
	for id_c: String in (sim.get("places") as Dictionary):
		var pc: Dictionary = (sim.get("places") as Dictionary)[id_c]
		cap_t += float(pc.get("cap_kg", 0.0))
		held_t += (sim.call("held", id_c) as Vector2).x
	print("  containers: %d store pieces laid, %.0f kg of room, %.0f held; %.0f kg made or sold that did not fit, %d works hours full, %d hauls back" % [
		int(mt.get("store_pieces_laid", 0)), cap_t, held_t, float(mt.get("over_room", 0.0)), int(mt.get("works_full_hours", 0)), int(mt.get("hauls_back", 0))])
	print("  goods: %.0f made, %d caravans in, %d trades, %d out; treasury %.0f qud" % [float(mt.get("produced", 0.0)),
		int(mt.get("caravan_arrivals", 0)), int(mt.get("caravan_trades", 0)), int(mt.get("caravan_departures", 0)),
		float((sim.get("money") as Dictionary).get("treasury", 0.0))])
	# the registry's lines: what bounded each, and the porters (RECONCILE "Erewhon on the registry")
	for ln: String in KTownLines.report(mt.get("line_diag", {}), sim.get("short")):
		print("  ", ln)
	print("  porters: %d trips, %.0f kg carried, %d loads back; refused by the gate: %s" % [int(mt.get("porter_trips", 0)),
		float(mt.get("carried_kg", 0.0)), int(mt.get("loads_back", 0)), str(mt.get("gate_refused", []))])
	var L: Dictionary = sim.get("ledger")
	var now_kg: Dictionary = sim.call("_town_stock")
	for g: String in L:
		var r: Dictionary = L[g]
		if float(r["made"]) + float(r["imported"]) + float(r["consumed"]) + float(now_kg.get(g, 0.0)) > 0.01:
			print("  good %s: made %.2f, imported %.2f, used %.2f, spoiled %.2f, exported %.2f; places hold %.2f" % [g, float(r["made"]),
				float(r["imported"]), float(r["consumed"]), float(r["spoiled"]), float(r["exported"]), float(now_kg.get(g, 0.0))])
	var purse_lo := INF
	var poor := 0
	var larder := 0.0
	for hh: Dictionary in (sim.get("households") as Array):
		purse_lo = minf(purse_lo, float(hh["purse"]))
		poor += 1 if float(hh["purse"]) < 2.0 else 0
		for g2: String in ["grain", "fish", "fruit", "salted-fish"]:
			larder += float((hh["pantry"] as Dictionary).get(g2, 0.0))
	print("  houses: %.0f kg of food in the pantries, lowest purse %.1f, %d under 2 qud; dole %.0f kg, %.0f qud" % [larder, purse_lo,
		poor, float(mt.get("dole_kg", 0.0)), float(mt.get("dole_qud", 0.0))])
	var earners := {}
	for c_e: Dictionary in cits:
		if str(c_e["work"]) != "" and str(c_e["age"]) == "adult":
			earners[str(c_e["hh"])] = int(earners.get(str(c_e["hh"]), 0)) + 1
	print("  houses with nobody at a post: %d of %d" % [(sim.get("households") as Array).size() - earners.size(), (sim.get("households") as Array).size()])
	var wk: Array = _walk_by.keys()
	wk.sort_custom(func(a: String, b: String) -> bool: return float(_walk_by[a]) > float(_walk_by[b]))
	var wl := PackedStringArray()
	for a_w: String in wk:
		wl.append("%s %.1f%%" % [a_w, 100.0 * float(_walk_by[a_w]) / maxf(1.0, float(_walk_acc[0]))])
	print("  walking by act: %s" % ", ".join(wl))
	print("  provision boat: %d crossings, %.0f kg landed on the isle" % [int(mt.get("ferry_trips", 0)), float(mt.get("ferry_kg", 0.0))])
	# (the houses that ate least, and where they stood at the end)
	var hm := {}
	for c_m: Dictionary in cits:
		if not hm.has(str(c_m["hh"])):
			hm[str(c_m["hh"])] = []
		(hm[str(c_m["hh"])] as Array).append(int(_meals[c_m["id"]]))
	var least: Array = []
	for hk: String in hm:
		var sm := 0.0
		for v: int in hm[hk]:
			sm += v
		least.append([sm / float((hm[hk] as Array).size()), hk])
	least.sort()
	for lr: Array in least.slice(0, 8):
		for hh2: Dictionary in (sim.get("households") as Array):
			if str(hh2["id"]) == str(lr[1]):
				var ph: Dictionary = (sim.get("places") as Dictionary)[str(hh2["home"])]
				var acts := PackedStringArray()
				for c_n: Dictionary in cits:
					if str(c_n["hh"]) == str(lr[1]) and acts.size() < 5:
						acts.append("%s at %s eat %.2f" % [c_n["act"], c_n["place"], float((c_n["needs"] as Dictionary)["eat"])])
				var fd: Dictionary = sim.call("_food_near", {"spot": ph["door"], "is_isle": ph.get("is_isle", false)})
				print("  least fed: %s %s %s, %d people, %.1f meals each, purse %.1f, food at %s %.0f m; %s" % [lr[1], hh2["home"], ph["key"],
					(hm[str(lr[1])] as Array).size(), float(lr[0]), float(hh2["purse"]), str(fd.get("id", "none")),
					(ph["door"] as Vector2).distance_to(fd.get("door", ph["door"]) as Vector2), "; ".join(acts)])
	for id_l: String in ["er.lot.15", "er.lot.16", "er.lot.17"]:
		var pl: Dictionary = (sim.get("places") as Dictionary).get(id_l, {})
		var hands := PackedStringArray()
		for c_l: Dictionary in cits:
			if str(c_l["work"]) == id_l:
				hands.append("%s %s at %s eat %.2f purse %.1f" % [c_l["id"], c_l["act"], c_l["place"], float((c_l["needs"] as Dictionary)["eat"]), float((sim.call("_hh", c_l) as Dictionary)["purse"])])
		print("  %s %s: %s" % [id_l, str(pl.get("key", "")), "; ".join(hands)])
	var mv: Dictionary = mt.get("mover", {})
	if not mv.is_empty():
		print("  mover: %d catch-ups (max %.0f m, mean %.0f m), warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]),
			float(mv["catchup_m_mean"]), JSON.stringify(mv["warps"]), ", ".join(PackedStringArray(mv["examples"] as Array))])
