extends RefCounted
## Esper's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads esper/es_sim_layer.gd
## the way tests/esper_sim_audit_test.gd does (the reference audit), and changes nothing in the sim.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=esper --days=2 --no-desert
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}


func scene_path() -> String:
	return "res://esper.tscn"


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
	return "Esper"


func walk_m_min() -> float:
	return float(sim.get("WALK_M_MIN"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met (eat and drink set back up), counted each minute as Esper's audit does
var _tr_last := ""
func step(m: float) -> void:
	sim.call("step_minutes", m)
	if OS.get_environment("ES_TRACE_HUT") != "":
		for c0: Dictionary in cits:
			if c0.has("hut") and str(c0["id"]) == OS.get_environment("ES_TRACE_HUT"):
				var line := "%s %s" % [str(c0["act"]), str(c0["place"])]
				if line != _tr_last:
					var cm: float = float(sim.get("clock_min"))
					print("TRACE %02d:%02d d%d %s  eat %.2f bag %.2f hutnight %s" % [int(fmod(cm, 1440.0) / 60.0), int(fmod(cm, 60.0)),
						int(cm / 1440.0), line, float(c0["needs"]["eat"]), float(sim.call("_packed_kg", c0)), str(sim.call("_hut_night", c0, -1))])
					_tr_last = line
	for c: Dictionary in cits:
		var n: Dictionary = c["needs"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) > float(pv[0]) + 0.2:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) > float(pv[1]) + 0.2:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://esper.gd")
	if src.find("tick_frame(") < 0:
		off.call("H1 day fixed", "esper.gd does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://esper/es_sim_layer.gd")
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


## C6a's bound: the longest commute the plan makes, at the drawn pace, and a margin
func stuck_bound() -> float:
	var b := 90.0
	for c: Dictionary in cits:
		if str(c.get("work", "")) != "":
			b = maxf(b, float(sim.call("_walk_min", str(c["home"]), str(c["work"]))) + 15.0)
	return b


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


func walk_share() -> float:
	return float(sim.call("walk_share"))


## every holder's goods: a place's stock at its door, a pantry at its home's door, a bag where its carrier is, a caravan
## at the serai, a cart where it stands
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
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [serai.get("door", Vector2.ZERO), (cv["cargo"] as Dictionary).duplicate()]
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


## the carriers: every citizen's bag (bounded by its strength) and the caravans
func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		var bag: Dictionary = c.get("bag", {})
		var kg := 0.0
		for g: String in bag:
			kg += float(bag[g])
		out.append({"id": str(c["id"]), "kg": kg, "cap_kg": float(c.get("carry_kg", 30.0))})
	for cv: Dictionary in (sim.get("caravans") as Array):
		var kg3 := 0.0
		for g3: String in (cv["cargo"] as Dictionary):
			kg3 += float((cv["cargo"] as Dictionary)[g3])
		out.append({"id": "caravan %s (%d camels)" % [cv["id"], int(cv["camels"])], "kg": kg3, "cap_kg": float(cv.get("cap_kg", -1.0))})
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


## those eating, drinking or working now, and those whose meal or work ended in the last minute and a half (the eater
## has her next task already, from where she ate)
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
	var good := "dates"
	for g: String in ["dates", "grain", "bread", "salt", "tea"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and (shop["prices"] as Dictionary).has(g):
			good = g
			break
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("amount", "esper_" + good))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3:
		return {"ok": false, "why": "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), have, float(rep["max_abs_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %d doles, %d hungry" % [cits.size(),
		(sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("drinks", 0)), int(mt.get("purchases", 0)),
		int(mt.get("doles", 0)), int(mt.get("hungry", 0))])
	var wba: Dictionary = sim.get("walk_by_act")
	var lived: float = float((sim.get("_walk_acc") as Array)[1])
	var wk: Array = wba.keys()
	wk.sort_custom(func(x: String, y: String) -> bool: return float(wba[x]) > float(wba[y]))
	var wl: Array = []
	for k: String in wk.slice(0, 8):
		wl.append("%s %.1f%%" % [k, 100.0 * float(wba[k]) / maxf(1.0, lived)])
	print("  walking by what for: " + ", ".join(wl))
	var wf: Array = []
	for k2: String in mt:
		if k2.begins_with("work_from_"):
			wf.append("%s %.1f%%" % [k2.trim_prefix("work_from_"), 100.0 * float(mt[k2]) / maxf(1.0, lived)])
	print("  walks to work, from: " + ", ".join(wf))
	var huts := 0
	var hut_beds := 0
	for pid: String in (sim.get("places") as Dictionary):
		var hp: Dictionary = (sim.get("places") as Dictionary)[pid]
		if str(hp.get("kind", "")) == "hut":
			huts += 1
			hut_beds += (hp.get("beds", []) as Array).size()
	var hist := {}
	for c_v: Variant in cits:
		var c: Dictionary = c_v
		if str(c.get("work", "")) != "" and str(c.get("role", "")) != "lancer":
			var wm: float = float(sim.call("_walk_min", str(c["home"]), str(c["work"])))
			var b: int = mini(int(wm / 10.0) * 10, 60)
			hist[b] = int(hist.get(b, 0)) + 1
			if wm >= 60.0:
				var rk := "%s%s%s" % [str(c.get("role", "")), "+hut" if c.has("hut") else "", " " + str((sim.get("places") as Dictionary)[str(c["work"])]["kind"])]
				hist[rk] = int(hist.get(rk, 0)) + 1
	var hl: Array = []
	for k3: Variant in hist:
		hl.append("%s: %d" % [str(k3), int(hist[k3])])
	print("  field huts: %d, %d beds, %d sleepers; workers by minutes' walk from home: %s" % [huts, hut_beds,
		int(mt.get("hut_sleepers", 0)), ", ".join(hl)])
	print("  goods: %d caravan trades, %d carried loads (%.0f kg), %d porter trips" % [int(mt.get("caravan_trades", 0)),
		int(mt.get("carried_loads", 0)), float(mt.get("carried_kg", 0.0)), int(mt.get("porter_trips", 0))])
