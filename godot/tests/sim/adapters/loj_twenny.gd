extends RefCounted
## Loj Twenny's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads the hold's sim
## (loj_twenny/lt_sim_layer.gd, its goods' densities from lt_goods.gd) the way tests/loj_twenny_sim_audit_test.gd does (the
## reference audit), and changes nothing in the sim: it turns off the scene's process and steps the sim a minute at a time.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=loj_twenny --days=2 --no-crowd
##
## Positions are the sim's own plan, (x, z) of the hold (citizen_pos()["pos"], a place's "door", a trolley's "pos"), as the
## reference audit reads them. The hold is a vertical cavern whose decks stack: dropping the height means a climb up the
## stairs reads shorter than it is (C1 can only under-count), and a hand-over between two stacked decks, or a person over a
## store on the deck below, can read as near (I2 and I3 can pass where the true distance is long). The reference audit has
## the same blind spot. C11 is not affected: the sim's stacked_pairs() measures in 3D.
##
## The scene opens at noon (the host's --hour=12): day 0 is half a day. The reference audit judges C7 and C9 only on days
## watched whole; this adapter says the same to the runner (every person away_day, no worked places, at the midnight that
## closes a day not watched whole), so the runner's C7 and C9 read the days the reference audit reads.
const LtGoods := preload("res://loj_twenny/lt_goods.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "PAIL", "WORK"]   # I3: the reference audit's users (a drink is not one of them)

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
	return "res://loj_twenny.tscn"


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
	_t_start = now()
	var mt: Dictionary = sim.get("metrics")
	_walk0 = float(mt["walk_min"])
	_pm0 = float(mt["person_min"])
	return true


func label() -> String:
	return "Loj Twenny"


## the pace the sim walks its paths at (citizen_pos: (t - t0) x walk_m_min), the reference audit's C1 base
func walk_m_min() -> float:
	return float(sim.get("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met (eat and drink set back up by more than 0.2), counted each minute as the reference
## audit does
func step(m: float) -> void:
	sim.call("step_minutes", m)
	for c: Dictionary in cits:
		var n: Dictionary = c["needs"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) > float(pv[0]) + 0.2:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) > float(pv[1]) + 0.2:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]


## H1 and H2: the reference audit's own source checks
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://loj_twenny.gd")
	if src.find("tick_frame(") < 0:
		off.call("H1 day fixed", "loj_twenny.gd does not tick the sim with the host's day")
	var ss := FileAccess.get_file_as_string("res://loj_twenny/lt_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return cits


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


## at the midnight that closes a day the reference audit does not judge (not watched whole)
func _unjudged_midnight() -> bool:
	var t := now()
	if int(t) % 1440 != 0:
		return false
	var day := int(floor(t / 1440.0))
	return not (float(day - 1) * 1440.0 >= _t_start - 0.5)


## nobody is skipped and no faster pace is given: the reference audit holds every citizen to one walk's teleport bound
func person(c: Dictionary) -> Dictionary:
	var t := now()
	var act := str(c["act"])
	var walking := t < float(c["t1"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]],
		"skip": false, "walking": walking,
		"work_place": str(c["place"]) if act == "WORK" and not walking else "",
		"meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]]), "away_day": _unjudged_midnight()}


## C6a's bound: the plan's longest walk between two places, at the drawn pace, plus 10 minutes (the reference audit's)
func stuck_bound() -> float:
	return float(int(ceil(float(sim.call("longest_walk")))) + 10)


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


## the share of the people's minutes spent on the way since the audit began (the reference audit reports it, judges nothing)
func walk_share() -> float:
	var mt: Dictionary = sim.get("metrics")
	return (float(mt["walk_min"]) - _walk0) / maxf(1.0, float(mt["person_min"]) - _pm0)


## every holder's goods, as the reference audit's _holders(): a place's stock at its door, a pantry at its home's door, a
## bag where its carrier is, a caravan here at its own door (the train at the stop, the Travellers at the shaft's foot), a
## trolley where it stands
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
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [cv.get("door", Vector2.ZERO), (cv["cargo"] as Dictionary).duplicate()]
	for ct: Dictionary in (sim.get("carts") as Array):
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


static func _kg_m3(st: Dictionary) -> Vector2:
	var kg := 0.0
	var m3 := 0.0
	for g: String in st:
		kg += maxf(0.0, float(st[g]))
		m3 += maxf(0.0, float(st[g])) / float(LtGoods.kg_m3(g))
	return Vector2(kg, m3)


## I4: the places (a place with no cap_kg holds with no containers) and the households' pantries, bounded by the pieces they
## are kept in, as the reference audit's _container_checks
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
	for hh: Dictionary in (sim.get("households") as Array):
		var hp := _kg_m3(hh["pantry"])
		out.append({"id": "the pantry of %s" % hh["id"], "kg": hp.x, "m3": hp.y, "cap_kg": float(hh["cap_kg"]), "cap_m3": float(hh["cap_m3"])})
	return out


## a carrier bounded in kg and m3 shown to the runner (which reads kg only) as the kg its load may weigh at its present mix:
## min(cap_kg, kg x cap_m3 / m3). Over it exactly when over cap_kg or over cap_m3, as the reference audit reads them.
static func _cap_of(kg: float, m3: float, cap_kg: float, cap_m3: float) -> float:
	if m3 <= EPS:
		return cap_kg
	return minf(cap_kg, kg * cap_m3 / m3)


## I5: every citizen's bag (bounded by its carry_kg), the caravans (the train and the Travellers, kg and m3; none without a
## cap_kg) and the trolleys (kg and m3)
func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		var kg := 0.0
		for g: String in (c["bag"] as Dictionary):
			kg += float((c["bag"] as Dictionary)[g])
		out.append({"id": str(c["id"]), "kg": kg, "cap_kg": float(c.get("carry_kg", 30.0))})
	for cv: Dictionary in (sim.get("caravans") as Array):
		var cm := _kg_m3(cv["cargo"])
		var cap := -1.0
		if cv.has("cap_kg"):
			cap = _cap_of(cm.x, cm.y, float(cv["cap_kg"]), float(cv["cap_m3"]))
		out.append({"id": "caravan %s" % cv["id"], "kg": cm.x, "cap_kg": cap})
	for ct: Dictionary in (sim.get("carts") as Array):
		var tm := _kg_m3(ct["load"])
		out.append({"id": str(ct["id"]), "kg": tm.x, "cap_kg": _cap_of(tm.x, tm.y, float(ct["cap_kg"]), float(ct["cap_m3"]))})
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


## two people standing still on the hold's ways within 0.6 m, in 3D (the decks stack)
func stacked() -> int:
	return int(sim.call("stacked_pairs"))


## I3, the reference audit's users: eating, taking a pail or working now, or done with one in the last minute and a half
func users() -> Array:
	var out: Array = []
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
			out.append(_pos(c))
			continue
		var ld: Array = c.get("last_done", [])
		if not ld.is_empty() and str(ld[0]) in USE_ACTS and t - float(ld[2]) < 1.5:
			out.append(_pos(c))
	return out


## C7: places with posts and workers, on days watched whole (the reference audit's)
func worked_places() -> Array:
	var out: Array = []
	if _unjudged_midnight():
		return out
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and not (p["workers"] as Array).is_empty():
			out.append(id)
	return out


func kmoney() -> Variant:
	return sim.get("kmoney") if "kmoney" in sim else null


## T1: the player buys two kilos of fungus or grain at the market, through KTrade, and the books still close
func trade_once() -> Variant:
	var km: Variant = kmoney()
	if not sim.has_method("shop_record") or km == null:
		return null
	var shop: Dictionary = sim.call("shop_record")
	var inv: RefCounted = sim.call("get_player_inv")
	var good := "fungus"
	for g: String in ["fungus", "grain"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and (shop["prices"] as Dictionary).has(g):
			good = g
			break
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("amount", "loj_" + good))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3:
		return {"ok": false, "why": "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), have, float(rep["max_abs_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	for line: String in KTownLines.report(mt["line_diag"], {}):
		print("  " + line)
	print("  refused by the gate: %s; lamps lit %s" % [str(mt["gate_refused"]), str(sim.get("lamps_lit"))])
	for g: String in ledger_cols():
		var L: Dictionary = (sim.get("ledger") as Dictionary)[g]
		print("  %s: made %.0f, used %.0f, in %.0f, out %.0f, rotted %.0f" % [g, float(L["made"]), float(L["consumed"]), float(L["imported"]),
			float(L["exported"]), float(L["spoiled"])])
	print("  the loj's allowance: %d times, %.0f chits" % [int(mt["allowances"]), float(mt["allowance_chits"])])
	print("  the chest %.0f chits, the Line's purse %.0f" % [float((sim.call("get_ledger_report") as Dictionary)["chest"]), float(sim.call("_bal", "line:g2"))])
	print("  people: %d citizens, %d households, %d meals, %d pails, %d drinks, %d purchases, %d hungry" % [cits.size(),
		(sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("pails", 0)), int(mt.get("drinks", 0)),
		int(mt.get("purchases", 0)), int(mt.get("hungry", 0))])
	print("  goods: %d caravan trades, %d trolley loads (%.0f kg); days watched %.1f from clock %.0f" % [int(mt.get("caravan_trades", 0)),
		int(mt.get("carried_loads", 0)), float(mt.get("carried_kg", 0.0)), (now() - _t_start) / 1440.0, _t_start])
	var ur: Dictionary = (sim.get("unrest") as RefCounted).call("report")
	print("  the hold: bells %d; meetings %s; unrest %s; stewards %s; strikes %s" % [int(mt.get("bells", 0)),
		str((sim.get("meetings") as RefCounted).call("report")), str(ur["stage"]), str(sim.call("steward_hands")), str(ur["strikes"])])
