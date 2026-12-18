extends RefCounted
## The Kingdom of Kautoa's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 7b): Kautoa and
## Valapo, one sim (isles/is_sim_layer.gd, Esper's fork) on each town's bake. It reads the sim the way
## tests/kautoa_sim_audit_test.gd does (the town's own audit), and changes nothing in it. --town=valapo picks Valapo.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=kautoa --days=2 --no-flora
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=valapo --days=2 --no-flora
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
## C6a: on the way this long and not there (the town's own audit: Kautoa is 2 km across, a cross-town walk with room)
const STUCK_MIN := 300.0

var town := "kautoa"
var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _walk_min := 0
var _live_min := 0


func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.substr(7)


func scene_path() -> String:
	return "res://%s.tscn" % town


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
	return town.capitalize()


func walk_m_min() -> float:
	return float(sim.call("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met (eat and drink set back up), counted each minute as the town's audit does; the walk
## share is the people's minutes on the way over their minutes alive, as the town's audit reads it
func step(m: float) -> void:
	sim.call("step_minutes", m)
	var t := now()
	for c: Dictionary in cits:
		var n: Dictionary = c["needs"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) > float(pv[0]) + 0.2:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) > float(pv[1]) + 0.2:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]
		if bool(c.get("dead", false)) or str(c["act"]) in ["ESCORT", "DEAD"]:
			continue
		_live_min += 1
		if t < float(c["t1"]) and t >= float(c["t0"]):
			_walk_min += 1


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://esper.gd")
	var host := FileAccess.get_file_as_string((scene.get_script() as Script).resource_path)
	if src.find("tick_frame(") < 0 or host.find("isle_town.gd") < 0:
		off.call("H1 day fixed", "the isle host does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://isles/is_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return cits


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


func person(c: Dictionary) -> Dictionary:
	var t := now()
	var act := str(c["act"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]],
		"skip": bool(c.get("dead", false)) or act in ["ESCORT", "DEAD"],
		"walking": t < float(c["t1"]), "m_min": float(c.get("speed", walk_m_min())),
		"work_place": str(c["place"]) if act == "WORK" and t >= float(c["t1"]) else "",
		"meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]]), "dead": bool(c.get("dead", false))}


func stuck_bound() -> float:
	# a walk's time, at the slowest pace on the streets: a laden carrier walks at the porter's (town.porter_ms)
	return STUCK_MIN * walk_m_min() / float(sim.get("PORTER_M_MIN"))


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


func walk_share() -> float:
	return float(_walk_min) / maxf(1.0, float(_live_min))


## every holder's goods: a place's stock at its door, a pantry at its home's door, a bag where its carrier is, a ship
## (or a farm cart) at its dock's door while it is here, a cart where it stands
func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		if not st.is_empty():
			out["place:" + id] = [p["door"], st.duplicate()]
	for hh: Dictionary in (sim.get("households") as Array):
		var home: Dictionary = places[str(hh["home"])]
		out["pantry:" + str(hh["id"])] = [home["door"], (hh["pantry"] as Dictionary).duplicate()]
	for c: Dictionary in cits:
		var bag: Dictionary = c.get("bag", {})
		for g: String in bag:
			if float(bag[g]) > EPS:
				out["cit:" + str(c["id"])] = [_pos(c), bag.duplicate()]
				break
	var serai: Dictionary = sim.call("_serai")
	for s: Dictionary in (sim.get("ships") as Array):
		if str(s["state"]) == "here":
			var dock: Dictionary = places.get(str(s.get("quay", "")), serai)
			out["ship:" + str(s["id"])] = [dock.get("door", Vector2.ZERO), (s["cargo"] as Dictionary).duplicate()]
	for ct: Dictionary in (sim.get("carts") as Array if sim.get("carts") != null else []):
		out["cart:" + str(ct["id"])] = [ct["pos"], (ct["load"] as Dictionary).duplicate()]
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
			out.append({"id": "%s (%s)" % [id, p["key"] if str(p["key"]) != "" else p["kind"]], "kg": kg, "m3": 0.0, "cap_kg": -1.0, "cap_m3": -1.0})
			continue
		var hm: Vector2 = sim.call("held", id)
		out.append({"id": id, "kg": hm.x, "m3": hm.y, "cap_kg": float(p["cap_kg"]), "cap_m3": float(p["cap_m3"])})
	return out


## the carriers: every citizen's bag (bounded by its strength), the ships' holds and the farm carts' beds
func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		var bag: Dictionary = c.get("bag", {})
		var kg := 0.0
		for g: String in bag:
			kg += float(bag[g])
		out.append({"id": str(c["id"]), "kg": kg, "cap_kg": float(c.get("carry_kg", 30.0))})
	for s: Dictionary in (sim.get("ships") as Array):
		var kg3 := 0.0
		for g3: String in (s["cargo"] as Dictionary):
			kg3 += float((s["cargo"] as Dictionary)[g3])
		out.append({"id": "ship %s (%s)" % [s["id"], s.get("key", "")], "kg": kg3, "cap_kg": float(s.get("cap_kg", -1.0))})
	return out


func assumed() -> Array:
	return (sim.get("metrics") as Dictionary).get("store_pieces_assumed", [])


func seat_audit() -> Variant:
	var sr: Dictionary = sim.call("seat_report")
	var out: Array = []
	for line: Variant in (sr.get("audit", []) as Array):
		out.append(str(line))
	for w: Variant in (sr.get("wrong", []) as Array):
		out.append("%s thinks it holds a seat that is not its" % str(w))
	return out


func stacked() -> int:
	return int(sim.call("stacked_pairs"))


## those eating, drinking or working now, and those whose meal or work ended in the last minute and a half
func users() -> Array:
	var out: Array = []
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in ["EAT", "DRINK", "WORK"] and t >= float(c["t1"]):
			out.append(_pos(c))
			continue
		var ld: Array = c.get("last_done", [])
		if not ld.is_empty() and str(ld[0]) in ["EAT", "DRINK", "WORK"] and t - float(ld[2]) < 1.5:
			out.append(_pos(c))
	return out


func worked_places() -> Array:
	var out: Array = []
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and not (p["workers"] as Array).is_empty() and not bool(p.get("burnt", false)):
			out.append(id)
	return out


func kmoney() -> Variant:
	return sim.get("kmoney") if "kmoney" in sim else null


## T1: the player buys two kilos of a food the market has, through KTrade, and the books still close
func trade_once() -> Variant:
	var km: Variant = kmoney()
	if not sim.has_method("shop_record") or km == null:
		return null
	var shop: Dictionary = sim.call("shop_record")
	var inv: RefCounted = sim.call("get_player_inv")
	var good := "taro"
	for g: String in ["taro", "rice", "fish", "coconut", "banana", "salt"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and (shop["prices"] as Dictionary).has(g):
			good = g
			break
	var items: Dictionary = (shop.get("items", {}) as Dictionary)
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var item_id: String = str(items.get(good, "%s_%s" % [str(sim.get("town_id")), good]))
	var have: float = float(inv.call("amount", item_id))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3:
		return {"ok": false, "why": "the player's purchase at the market: %s, %s in the bag %.1f, residual %.4f" % [str(r1.get("why", "")), item_id, have, float(rep["max_abs_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %d doles, %d hungry, %d basket meals" % [cits.size(),
		(sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("drinks", 0)), int(mt.get("purchases", 0)),
		int(mt.get("doles", 0)), int(mt.get("hungry", 0)), int(mt.get("basket_meals", 0))])
	print("  goods: %d ship trades, %d carried loads (%.0f kg), %d porter trips; undelivered %.0f kg" % [int(mt.get("ship_trades", 0)),
		int(mt.get("carried_loads", 0)), float(mt.get("carried_kg", 0.0)), int(mt.get("porter_trips", 0)), float(mt.get("undelivered_kg", 0.0))])
	print("  step: nav %s ms, people %s ms, warm %s ms" % [str(mt.get("ms_nav", "?")), str(mt.get("ms_people", "?")), str(mt.get("ms_warm", "?"))])
