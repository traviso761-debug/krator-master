extends RefCounted
## The Citadel of Erehwon's adapter for the one town audit (tests/sim/town_audit.gd): the Sultan's household on its week (citadel/cd_sim_layer.gd). After the
## Sanctum's (adapters/sanctum.gd). It changes nothing in the sim: it stops the scene's process and steps the sim a minute at a time.
##   godot --headless --path godot --script res://tests/sim/town_audit.gd -- --town=citadel --days=2 --no-crowd --zones=none
## (`--zones=none`: the people without the building; their ways are plain data.) `--day=5` begins on the day of the Feast.
##
## Positions are (x, z) as the MOVER has them; what goods are measured by is sheared by its height (`_flat`), so that the kitchens under the feast hall are not near it.
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "PACK", "WORK", "FETCH", "DELIVER"]
const SHEAR := 4.0

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _t_start := 0.0
var _walk0 := 0.0
var _pm0 := 0.0


func scene_path() -> String:
	return "res://citadel.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	sim = sc.get("sim")
	if sim == null or (sim.get("citizens") as Array).is_empty():
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	cits = sim.get("citizens")
	for c: Dictionary in cits:
		var n: Dictionary = c["nd"]
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]
		_meals[c["id"]] = 0
		_drinks[c["id"]] = 0
	_t_start = now()
	var mt: Dictionary = sim.get("metrics")
	_walk0 = float(mt["walk_min"])
	_pm0 = float(mt["person_min"])
	return true


func label() -> String:
	return "the Citadel of Erehwon"


func walk_m_min() -> float:
	return float(sim.get("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met: what a person lacks (0 to 100) falling at once
func step(m: float) -> void:
	sim.call("step_minutes", m)
	for c: Dictionary in cits:
		var n: Dictionary = c["nd"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) < float(pv[0]) - 12.0:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) < float(pv[1]) - 8.0:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://citadel.gd")
	if src.find("tick_frame(") < 0:
		off.call("H1 day fixed", "citadel.gd does not tick the sim with the host's day")
	var ss := FileAccess.get_file_as_string("res://citadel/cd_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")
	if ss.count("KMover.follow(") != 1 or ss.find("c[\"mv_at\"] =") >= 0:
		off.call("C1 teleport", "a drawn position is written outside KMover")


func people() -> Array:
	return cits


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x + SHEAR * v.y, v.z)


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


func _pos_goods(c: Dictionary) -> Vector2:
	return _flat((sim.call("citizen_pos", c) as Dictionary)["pos3"])


func person(c: Dictionary) -> Dictionary:
	var act := str(c["act"])
	var walking := now() < float(c["t1"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]], "skip": false, "walking": walking,
		"work_place": str(c["place"]) if act in ["WORK", "DUTY"] and not walking else "", "meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]])}


func stuck_bound() -> float:
	return float(int(ceil(float(sim.call("longest_walk")))) + 10)


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


func walk_share() -> float:
	var mt: Dictionary = sim.get("metrics")
	return (float(mt["walk_min"]) - _walk0) / maxf(1.0, float(mt["person_min"]) - _pm0)


## a store hands over wherever one stands or sits at it
func _points(pid: String) -> Array:
	var p: Dictionary = (sim.get("places") as Dictionary)[pid]
	var out: Array = []
	for q: Vector3 in p["spots"]:
		out.append(_flat(q))
	for q: String in (p["line"] as Array):
		if q != "":
			out.append(_pos_goods((sim.get("_by_id") as Dictionary)[q]))
	return out


func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("places")
	var stores: Dictionary = sim.get("stores")
	for id: String in stores:
		var s: Dictionary = stores[id]
		if not (s["stock"] as Dictionary).is_empty():
			var pts := _points(str(s["at"]))
			for q: String in s["eats"]:      # (what one takes along is taken off the table one has eaten at: the dishes stand on it)
				pts.append_array(_points(q))
			out["store:" + id] = [_flat(places[str(s["at"])]["door3"]), (s["stock"] as Dictionary).duplicate(), pts]
	for c: Dictionary in cits:
		var bag: Dictionary = c["bag"]
		for g: String in bag:
			if float(bag[g]) > EPS:
				out["cit:" + str(c["id"])] = [_pos_goods(c), bag.duplicate()]
				break
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [_flat(places[str(cv["place"])]["door3"]), (cv["cargo"] as Dictionary).duplicate(), _points(str(cv["place"]))]
	return out


func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


func ledger_report() -> Variant:
	return sim.call("get_ledger_report")


func holdings() -> Variant:
	return sim.call("_holdings")


func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


func _kg_m3(st: Dictionary) -> Vector2:
	return sim.call("_kg_m3_of", st)


func stores() -> Variant:
	var out: Array = []
	var L: Dictionary = sim.get("stores")
	for id: String in L:
		var h := _kg_m3(L[id]["stock"])
		if h.x <= EPS:
			continue
		var none: bool = (L[id]["containers"] as Array).is_empty()
		out.append({"id": id, "kg": h.x, "m3": h.y, "cap_kg": -1.0 if none else float(L[id]["cap_kg"]), "cap_m3": -1.0 if none else float(L[id]["cap_m3"])})
	return out


## a carrier bounded in kg and m3 shown to the runner (which reads kg only) as the kg its load may weigh at its present mix
static func _cap_of(kg: float, m3: float, cap_kg: float, cap_m3: float) -> float:
	return cap_kg if m3 <= EPS else minf(cap_kg, kg * cap_m3 / m3)


func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		out.append({"id": str(c["id"]), "kg": _kg_m3(c["bag"]).x, "cap_kg": float(c["carry_kg"])})
	for cv: Dictionary in (sim.get("caravans") as Array):
		var cm := _kg_m3(cv["cargo"])
		out.append({"id": str(cv["name"]), "kg": cm.x, "cap_kg": _cap_of(cm.x, cm.y, float(cv["cap_kg"]), float(cv["cap_m3"]))})
	return out


func assumed() -> Array:
	return (sim.get("metrics") as Dictionary).get("store_pieces_assumed", [])


func seat_audit() -> Variant:
	var out: Array = []
	for line: Variant in ((sim.call("seat_report") as Dictionary)["audit"] as Array):
		out.append(str(line))
	return out


func stacked() -> int:
	return int(sim.call("stacked_pairs"))


func users() -> Array:
	var out: Array = []
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
			out.append(_pos_goods(c))
			continue
		var ld: Array = c["last_done"]
		if not ld.is_empty() and str(ld[0]) in USE_ACTS and t - float(ld[2]) < 1.5:
			out.append(_pos_goods(c))
	return out


## the places the book sends somebody to for an hour's work or more on the day that is just over (on the first day: from two hours after the run began)
func worked_places() -> Array:
	var day := int(now() / 1440.0) - 1
	return sim.call("posts_of", day, maxf(60.0, _t_start + 120.0 - day * 1440.0))


func kmoney() -> Variant:
	return sim.get("kmoney")


## T1: the visitor buys two kilos of tea at the counter in the street, and the books still close
func trade_once() -> Variant:
	var km: RefCounted = kmoney()
	var shop: Dictionary = sim.call("shop_record")
	var inv: RefCounted = sim.call("get_player_inv")
	var good := "tea"
	if float((shop["stock"] as Dictionary).get(good, 0.0)) < 2.0:
		return {"ok": false, "why": "the tea counter has no tea"}
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("amount", str((shop["items"] as Dictionary)[good])))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3 or absf(float(rep["money_residual"])) > 0.01:
		return {"ok": false, "why": "%s, in the bag %.1f kg, residual %.4f, money %.4f" % [str(r1.get("why", "")), have, float(rep["max_abs_residual"]), float(rep["money_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d of the household, %d meals, %d went hungry at one; %d times somebody waited for a place" % [cits.size(), int(mt["meals"]), int(mt["hungry"]), int(mt["waits"])])
	for q: String in (mt["hungry_eg"] as Array).slice(0, 12):
		print("    hungry: ", q)
	print("  goods: %d carts, %d loads carried (%.0f kg), %.0f kg brought where there was no room; paid out %.0f quds" % [int(mt["caravan_trades"]), int(mt["carried_loads"]), float(mt["carried_kg"]), float(mt["undelivered_kg"]), float(mt["paid"])])
	var rep: Dictionary = sim.call("get_ledger_report")
	for g: String in rep["goods"]:
		var r: Dictionary = rep["goods"][g]
		print("    %-7s now %7.1f  made %6.1f  used %6.1f  in %6.1f  out %6.1f  spoiled %5.1f" % [g, r["closing"], r["made"], r["consumed"], r["imported"], r["exported"], r["spoiled"]])
	print("  short: %s" % str(sim.get("short")))
	var low := PackedStringArray()
	for id: String in (sim.get("stores") as Dictionary):
		var s: Dictionary = sim.get("stores")[id]
		for g: String in s["keep"]:
			if float((s["stock"] as Dictionary).get(g, 0.0)) < 0.25 * float(s["keep"][g]):
				low.append("%s %s %.1f of %.1f" % [id, g, float((s["stock"] as Dictionary).get(g, 0.0)), float(s["keep"][g])])
	print("  low: ", ", ".join(low))
	print("  the Treasury has %.0f quds" % float(rep["treasury"]))
	var mv: Dictionary = mt["mover"]
	print("  the mover: %d catch-ups (longest %.1f m, mean %.1f) of %d people in %.1f days; warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]), float(mv["catchup_m_mean"]), cits.size(), (now() - _t_start) / 1440.0,
		str(mv["warps"]), ", ".join(PackedStringArray((mv["examples"] as Array).slice(0, 5)))])
	if not (mt.get("stacked_eg", {}) as Dictionary).is_empty():
		print("  stacked: ", ", ".join(PackedStringArray((mt["stacked_eg"] as Dictionary).keys().slice(0, 8))))
	print("  %s" % str(sim.call("hud_line")))
