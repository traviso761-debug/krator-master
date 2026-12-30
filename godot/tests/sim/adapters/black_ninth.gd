extends RefCounted
## The Black Ninth's adapter for the one town audit (tests/sim/town_audit.gd): the hundred and eighteen who live in the house and the thirty-three who come and go
## (black_ninth/bn_sim_layer.gd). It changes nothing in the sim: it turns off the scene's process and steps the sim a minute at a time.
##   godot --headless --path godot --script res://tests/sim/town_audit.gd -- --town=black_ninth --days=7 --no-crowd --zones=none
## (`--zones=none`: the people without the house, some seconds; the sim is the same one, its walk graph is plain data.)
##
## As in the Sanctum's adapter, whatever goods are measured by is given sheared by its height: nine storeys stand on one another here.
## Who is AWAY (over the pass, or gone home) is nobody the audit can see: he is skipped, and for a minute and a half after he has come round the last corner of
## the road, where he is set down.
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const SHEAR := 4.0
## what uses goods up: eating, a day's work, the kettle of whoever sits down
const USE_ACTS := ["EAT", "RATION", "WORK", "DRINK", "COUNT", "WASH", "DRESS", "TRAIN", "SELL"]
## where somebody works every day of the week, the day of silence too
const WORKED := ["gate", "mules", "kitchen", "s2"]

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _out := {}                           # who has been away at some hour of this day
var _day := -1
var _t_start := 0.0
var _walk0 := 0.0
var _pm0 := 0.0
var _traded := {}


func scene_path() -> String:
	return "res://black_ninth.tscn"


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
	_day = int(floorf(now() / 1440.0))
	var mt: Dictionary = sim.get("metrics")
	_walk0 = float(mt["walk_min"])
	_pm0 = float(mt["person_min"])
	return true


func label() -> String:
	return "the Black Ninth"


func walk_m_min() -> float:
	return float(sim.get("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met: what a person lacks (0 to 100) falling by more than 12, or 8, in a minute
func step(m: float) -> void:
	sim.call("step_minutes", m)
	var d := int(floorf(now() / 1440.0))
	if d != _day:
		_day = d
		_out.clear()
	for c: Dictionary in cits:
		if bool(c["away"]) or now() - float(c["back_t"]) < 1.5:
			_out[c["id"]] = true
		var n: Dictionary = c["nd"]
		var pv: Array = _prev[c["id"]]
		if float(n["eat"]) < float(pv[0]) - 12.0:
			_meals[c["id"]] = int(_meals[c["id"]]) + 1
		if float(n["drink"]) < float(pv[1]) - 8.0:
			_drinks[c["id"]] = int(_drinks[c["id"]]) + 1
		_prev[c["id"]] = [float(n["eat"]), float(n["drink"])]
	if _traded.is_empty() and fposmod(now(), 15.0) < m:      # (there is a shop here on three evenings of the seven: the first one there is, is bought from)
		var shop: Dictionary = sim.call("shop_record")
		if not shop.is_empty() and _something(shop) != "":
			_traded = _trade(shop)


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://sanctum.gd") + FileAccess.get_file_as_string("res://black_ninth.gd")
	if src.find("tick_frame(") < 0 or src.find("super._tick_sim(dt)") < 0:
		off.call("H1 day fixed", "black_ninth.gd does not tick the sim with the host's day")
	var ss := FileAccess.get_file_as_string("res://sanctum/sn_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")
	var own := ""
	for f: String in ["bn_sim_layer", "bn_sim_goods", "bn_folk", "bn_sim_beasts", "bn_sim_stage"]:
		own += FileAccess.get_file_as_string("res://black_ninth/%s.gd" % f)
	if own.count("KMover.follow(") != 1 or own.find("c[\"mv_at\"] =") >= 0:
		off.call("C1 teleport", "a drawn position is written outside KMover")


func people() -> Array:
	return cits


## a point for the goods' rules: its height sheared into x, so that two floors are never near each other
static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x + SHEAR * v.y, v.z)


func _pos_goods(c: Dictionary) -> Vector2:
	return _flat((sim.call("citizen_pos", c) as Dictionary)["pos3"])


func person(c: Dictionary) -> Dictionary:
	var act := str(c["act"])
	var walking := now() < float(c["t1"])
	var skip: bool = bool(c["away"]) or now() - float(c["back_t"]) < 1.6
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": (sim.call("citizen_pos", c) as Dictionary)["pos"], "act": "%s at %s" % [act, c["place"]], "skip": skip, "walking": walking and not skip,
		"work_place": str(c["place"]) if act == "WORK" and not walking else "", "meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]]), "m_min": float(c["speed"]),
		"away_day": _out.has(c["id"]) or not bool(c["resident"])}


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


## a place hands over where one stands at it
func _points(p: Dictionary) -> Array:
	var out: Array = []
	for q: Vector3 in p["spots"]:
		out.append(_flat(q))
	return out


func _door(p: Dictionary) -> Vector2:
	return _flat(((sim.get("walk") as Object).get("pos") as PackedVector3Array)[int(p["node"])])


func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		if not (p["stock"] as Dictionary).is_empty():
			out["place:" + id] = [_door(p), (p["stock"] as Dictionary).duplicate(), _points(p)]
	for c: Dictionary in cits:
		var has := {}
		for part: String in ["bag", "load"]:
			for g: String in (c[part] as Dictionary):
				if float(c[part][g]) > EPS:
					has[g] = float(has.get(g, 0.0)) + float(c[part][g])
		if not has.is_empty():
			out["cit:" + str(c["id"])] = [_pos_goods(c), has]
	for b: Dictionary in sim.get("beasts"):
		if not (b["load"] as Dictionary).is_empty():
			out["beast:" + str(b["id"])] = [_flat(b["at"]), (b["load"] as Dictionary).duplicate()]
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
		var v: Vector2 = sim.call("held", id)
		if v.x <= EPS:
			continue
		var none: bool = (p["boxes"] as Array).is_empty()
		out.append({"id": id, "kg": v.x, "m3": v.y, "cap_kg": -1.0 if none else float(p["cap_kg"]), "cap_m3": -1.0 if none else float(p["cap_m3"])})
	return out


## a carrier bounded in kg and m3 shown to the runner (which reads kg only) as the kg its load may weigh at its present mix
static func _cap_of(kg: float, m3: float, cap_kg: float, cap_m3: float) -> float:
	return cap_kg if m3 <= EPS else minf(cap_kg, kg * cap_m3 / m3)


func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		out.append({"id": str(c["id"]), "kg": float(sim.call("_bag_kg", c)), "cap_kg": float(c["carry_kg"])})
	for b: Dictionary in sim.get("beasts"):
		var v: Vector2 = sim.call("_m3", b["load"])
		out.append({"id": str(b["id"]), "kg": v.x, "cap_kg": _cap_of(v.x, v.y, float(b["cap_kg"]), float(b["cap_m3"]))})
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
		if bool(c["away"]):
			continue
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
			out.append(_pos_goods(c))
			continue
		var ld: Array = c["last_done"]
		if not ld.is_empty() and str(ld[0]) in USE_ACTS and t - float(ld[2]) < 1.5:
			out.append(_pos_goods(c))
	for b: Dictionary in sim.get("beasts"):      # (a mule at its trough is a user of barley)
		if str(b["state"]) == "stands":
			out.append(_flat(b["at"]))
	return out


func worked_places() -> Array:
	return WORKED


func kmoney() -> Variant:
	return sim.get("kmoney")


static func _something(shop: Dictionary) -> String:
	for g: String in ["tea", "wares", "cloth", "salt", "iron", "powder", "gunlocks"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0:
			return g
	return ""


## the visitor buys two kilos of what there is through KTrade, sells one of them back, and the books still close
func _trade(shop: Dictionary) -> Dictionary:
	var km: RefCounted = kmoney()
	var inv: RefCounted = sim.call("get_player_inv")
	var g := _something(shop)
	km.call("mint", "player", int(shop["prices"][g]) * 2, "out of the bag")
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", g, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", g, 2)
	var r2: Dictionary = KTrade.sell(km, shop, inv, "player", g, 1)
	if bool(r2["ok"]):
		sim.call("book_player_trade", "sell", g, 1)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have: float = float(inv.call("count", "bs_" + g))
	if not bool(r1["ok"]) or not bool(r2["ok"]) or absf(have - 1.0) > 1e-6 or float(rep["max_abs_residual"]) > 1e-3 or absf(float(rep["money_residual"])) > 0.01:
		return {"ok": false, "why": "%s: %s; %s; in the bag %.1f, residual %.4f, money %.4f" % [g, str(r1.get("why", "")), str(r2.get("why", "")), have, float(rep["max_abs_residual"]), float(rep["money_residual"])]}
	return {"ok": true, "why": "two of %s from %s, and one of them back" % [g, shop["keeper"]]}


func trade_once() -> Variant:
	return _traded if not _traded.is_empty() else {"ok": false, "why": "nobody has had anything to sell"}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d (%d who live here), %d meals, %d went hungry at one, longest way %.0f minutes, %d times a place was taken" % [cits.size(), cits.filter(func(c: Dictionary) -> bool: return bool(c["resident"])).size(), int(mt["meals"]), int(mt["hungry"]),
		float(sim.call("longest_walk")), int(mt.get("waits", 0))])
	print("  goods: %d loads carried (%.0f kg); short: %s; traded: %s" % [int(mt["carried_loads"]), float(mt["carried_kg"]), str(sim.get("short")), str(_traded)])
	print("  brought and sent: %s" % str(sim.get("sums")))
	var mv: Dictionary = mt["mover"]
	print("  the mover: %d catch-ups (longest %.1f m) of %d people in %.1f days; warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]), cits.size(), (now() - _t_start) / 1440.0, str(mv["warps"]),
		", ".join(PackedStringArray((mv["examples"] as Array).slice(0, 5)))])
	print("  %s" % str(sim.call("hud_line")))
