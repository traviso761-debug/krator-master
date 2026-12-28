extends RefCounted
## The Sanctum's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1): the residents of the Eternal
## State's arcology interior (sanctum/sn_sim_layer.gd). It changes nothing in the sim: it turns off the scene's process and
## steps the sim a minute at a time.
##   godot --headless --path godot --script res://tests/sim/town_audit.gd -- --town=sanctum --days=2 --no-crowd --zones=none
## (`--zones=none`: the people without the building, some seconds; the sim is the same one, its walk graph is plain data.)
##
## Positions are (x, z) of the world as the MOVER drew them (citizen_pos()["pos"]). The floors of the well are stacked, and the
## audit measures on the flat: a hand-over between two floors one over the other would read as near. So everything goods are
## measured by (holders, their points, those who use them) is given sheared by its height (`_flat`): a storey of 5 m is 20 m to the
## audit, and I2 and I3 hold in three dimensions.
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "PAIL", "WORK", "TEA"]

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _t_start := 0.0
var _walk0 := 0.0
var _pm0 := 0.0
const SHEAR := 4.0


func scene_path() -> String:
	return "res://sanctum.tscn"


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
	return "the Sanctum"


func walk_m_min() -> float:
	return float(sim.get("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met: `NEED` (what a person lacks, 0 to 100) falling by more than 20 in a minute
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
	var src := FileAccess.get_file_as_string("res://sanctum.gd")
	if src.find("tick_frame(") < 0:
		off.call("H1 day fixed", "sanctum.gd does not tick the sim with the host's day")
	var ss := FileAccess.get_file_as_string("res://sanctum/sn_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")
	# (step 2a's rule, which the runner does not read yet: the mover is the one writer of where a person is drawn)
	if ss.count("KMover.follow(") != 1 or ss.find("c[\"mv_at\"] =") >= 0:
		off.call("C1 teleport", "a drawn position is written outside KMover")


func people() -> Array:
	return cits


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


## a point for the goods' rules: its height sheared into x, so that two floors are never near each other
static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x + SHEAR * v.y, v.z)


func _pos_goods(c: Dictionary) -> Vector2:
	return _flat((sim.call("citizen_pos", c) as Dictionary)["pos3"])


func person(c: Dictionary) -> Dictionary:
	var act := str(c["act"])
	var walking := now() < float(c["t1"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]], "skip": false, "walking": walking,
		"work_place": str(c["place"]) if act == "WORK" and not walking else "", "meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]])}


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


## a store hands over where one stands at it: its door, and its own standing spots; a ward at its door, its table and its beds
func _points(p: Dictionary) -> Array:
	var out: Array = []
	for q: Vector3 in p["spots"]:
		out.append(_flat(q))
	return out


func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		if not (p["stock"] as Dictionary).is_empty():
			out["place:" + id] = [_flat(p["door3"]), (p["stock"] as Dictionary).duplicate(), _points(p)]
	for hh: Dictionary in (sim.get("households") as Array):
		var home: Dictionary = places[str(hh["home"])]
		out["pantry:" + str(hh["id"])] = [_flat(home["door3"]), (hh["pantry"] as Dictionary).duplicate(), _points(home)]
	for c: Dictionary in cits:
		var bag: Dictionary = c["bag"]
		for g: String in bag:
			if float(bag[g]) > EPS:
				out["cit:" + str(c["id"])] = [_pos_goods(c), bag.duplicate()]
				break
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [_flat(places[str(cv["place"])]["door3"]), (cv["cargo"] as Dictionary).duplicate(), _points(places[str(cv["place"])])]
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
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var h := _kg_m3(p["stock"])
		if h.x <= EPS:
			continue
		var none: bool = (p["containers"] as Array).is_empty()
		out.append({"id": id, "kg": h.x, "m3": h.y, "cap_kg": -1.0 if none else float(p["cap_kg"]), "cap_m3": -1.0 if none else float(p["cap_m3"])})
	for hh: Dictionary in (sim.get("households") as Array):
		var hp := _kg_m3(hh["pantry"])
		out.append({"id": "the pantry of %s" % hh["id"], "kg": hp.x, "m3": hp.y, "cap_kg": float(hh["cap_kg"]), "cap_m3": float(hh["cap_m3"])})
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
		out.append({"id": "caravan %s" % cv["id"], "kg": cm.x, "cap_kg": _cap_of(cm.x, cm.y, float(cv["cap_kg"]), float(cv["cap_m3"]))})
	return out


func assumed() -> Array:
	return (sim.get("metrics") as Dictionary).get("store_pieces_assumed", [])


func seat_audit() -> Variant:
	var sr: Dictionary = sim.call("seat_report")
	var out: Array = []
	for line: Variant in (sr["audit"] as Array):
		out.append(str(line))
	for w: Variant in (sr["wrong"] as Array):
		out.append("%s thinks it holds a seat that is not its" % str(w))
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


func worked_places() -> Array:
	var out: Array = []
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and not (p["workers"] as Array).is_empty():
			out.append(id)
	return out


func kmoney() -> Variant:
	return sim.get("kmoney")


## T1: the player buys two kilos at the provisioner's, through KTrade, and the books still close
func trade_once() -> Variant:
	var km: RefCounted = kmoney()
	var shop: Dictionary = sim.call("shop_record")
	var inv: RefCounted = sim.call("get_player_inv")
	var good := ""
	for g: String in ["grain", "greens"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0:
			good = g
			break
	if good == "":
		return {"ok": false, "why": "the provisioner has neither grain nor greens to sell"}
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("amount", "sn_" + good))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3 or absf(float(rep["money_residual"])) > 0.01:
		return {"ok": false, "why": "%s, in the bag %.1f kg, residual %.4f, money %.4f" % [str(r1.get("why", "")), have, float(rep["max_abs_residual"]), float(rep["money_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d residents, %d households, %d meals, %d pails, %d cups and drinks, %d purchases, %d went hungry at a meal" % [cits.size(), (sim.get("households") as Array).size(), int(mt["meals"]), int(mt["pails"]),
		int(mt["drinks"]), int(mt["purchases"]), int(mt["hungry"])])
	print("  goods: %d arrivals from outside, %d loads carried (%.0f kg), %.0f kg of files sent up; heard at the screen %d" % [int(mt["caravan_trades"]), int(mt["carried_loads"]), float(mt["carried_kg"]), float(mt["files_sent"]), int(mt["heard"])])
	print("  short: %s" % str(sim.get("short")))
	var mv: Dictionary = mt["mover"]
	print("  the mover: %d catch-ups (longest %.1f m, mean %.1f) of %d people in %.1f days; warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]), float(mv["catchup_m_mean"]), cits.size(), (now() - _t_start) / 1440.0,
		str(mv["warps"]), ", ".join(PackedStringArray((mv["examples"] as Array).slice(0, 5)))])
	print("  %s" % str(sim.call("hud_line")))
