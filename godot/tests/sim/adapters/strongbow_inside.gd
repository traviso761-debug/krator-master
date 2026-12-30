extends RefCounted
## Strongbow Arcology resident simulation adapter for the unified 25-rule town audit (`tests/sim/town_audit.gd`).
## Run headless:
##   godot --headless --path godot --script res://tests/sim/town_audit.gd -- --town=strongbow_inside --days=2 --no-crowd --zones=none

const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const SHEAR := 4.0
const USE_ACTS := ["EAT", "DRINK", "WORK"]
const WORKED := ["t3.gate", "t3.reg", "t3.assay", "t3.garden", "lob.shop"]

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _walk0 := 0.0
var _pm0 := 0.0
var _traded := {}


func scene_path() -> String:
	return "res://strongbow_inside.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	sim = sc.get("sim")
	if sim == null or (sim.get("citizens") as Array).is_empty():
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	cits = sim.get("citizens")
	var mt: Dictionary = sim.get("metrics")
	_walk0 = float(mt["walk_min"])
	_pm0 = float(mt["person_min"])
	return true


func label() -> String:
	return "Strongbow Arcology (T3 & Lobby Bazaar)"


func walk_m_min() -> float:
	return float(sim.get("walk_m_min"))


func now() -> float:
	return float(sim.get("clock_min"))


func step(m: float) -> void:
	sim.call("step_minutes", m)
	if _traded.is_empty() and now() > 100.0:
		var shop: Dictionary = sim.call("shop_record")
		if not shop.is_empty() and float((shop["stock"] as Dictionary).get("beans", 0.0)) >= 2.0:
			_traded = _trade(shop)


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://sanctum.gd") + FileAccess.get_file_as_string("res://strongbow_inside.gd")
	if src.find("tick_frame(") < 0:
		off.call("H1 day fixed", "strongbow_inside.gd does not tick the sim with the host's clock")
	var ss := FileAccess.get_file_as_string("res://strongbow/inside/sbi_sim_layer.gd")
	if ss.find("_produce_hour(") < 0 or ss.find("func _slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")
	if ss.count("KMover.follow(") != 1:
		off.call("C1 teleport", "resident movement is not routed through KMover.follow")


func people() -> Array:
	return cits


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x + SHEAR * v.y, v.z)


func _pos_goods(c: Dictionary) -> Vector2:
	return _flat((sim.call("citizen_pos", c) as Dictionary)["pos3"])


func person(c: Dictionary) -> Dictionary:
	var act := str(c["act"])
	var walking := bool(c["walking"])
	return {
		"id": str(c["id"]), "role": str(c["role"]), "pos": (sim.call("citizen_pos", c) as Dictionary)["pos"],
		"act": "%s at %s" % [act, c["place"]], "skip": false, "walking": walking,
		"work_place": str(c["place"]) if act == "WORK" and not walking else "",
		"meals": int(c["meals"]), "drinks": int(c["drinks"]), "m_min": float(c["speed"]), "away_day": false,
	}


func stuck_bound() -> float:
	return float(sim.call("longest_walk")) + 10.0


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


func walk_share() -> float:
	var mt: Dictionary = sim.get("metrics")
	return (float(mt["walk_min"]) - _walk0) / maxf(1.0, float(mt["person_min"]) - _pm0)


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
		var bag: Dictionary = c["bag"]
		if not bag.is_empty():
			out["cit:" + str(c["id"])] = [_pos_goods(c), bag.duplicate()]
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


func carriers() -> Variant:
	var out: Array = []
	for c: Dictionary in cits:
		out.append({"id": str(c["id"]), "kg": float(sim.call("_bag_kg", c)), "cap_kg": float(c["carry_kg"])})
	return out


func assumed() -> Array:
	return (sim.get("metrics") as Dictionary).get("store_pieces_assumed", [])


func seat_audit() -> Variant:
	var sr: Dictionary = sim.call("seat_report")
	return sr["audit"]


func stacked() -> int:
	return int(sim.call("stacked_pairs"))


func users() -> Array:
	var out: Array = []
	var t := now()
	for c: Dictionary in cits:
		if (str(c["act"]) in USE_ACTS and not bool(c["walking"])) or (t - float(c["last_use_t"]) < 1.5):
			out.append(_pos_goods(c))
	return out


func worked_places() -> Array:
	return WORKED


func kmoney() -> Variant:
	return sim.get("kmoney")


func _trade(shop: Dictionary) -> Dictionary:
	var km: RefCounted = kmoney()
	var inv: RefCounted = sim.call("get_player_inv")
	var g := "beans"
	km.call("mint", "player", int(shop["prices"][g]) * 2, "carrier purse")
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", g, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", g, 2.0)
	var r2: Dictionary = KTrade.sell(km, shop, inv, "player", g, 1)
	if bool(r2["ok"]):
		sim.call("book_player_trade", "sell", g, 1.0)
	var rep: Dictionary = sim.call("get_ledger_report")
	var have := float(inv.call("amount", "sb_good_" + g))
	if not bool(r1["ok"]) or not bool(r2["ok"]) or absf(have - 1.0) > 1e-6 or float(rep["max_abs_residual"]) > 1e-3 or absf(float(rep["money_residual"])) > 0.01:
		return {"ok": false, "why": "%s: %s; %s; bag %.1f, res %.4f, money %.4f" % [g, str(r1.get("why", "")), str(r2.get("why", "")), have, float(rep["max_abs_residual"]), float(rep["money_residual"])]}
	return {"ok": true, "why": "bought 2 kg %s at %s, sold 1 kg back" % [g, shop["name"]]}


func trade_once() -> Variant:
	return _traded if not _traded.is_empty() else {"ok": false, "why": "no trade executed"}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  %s · %d meals, %d drinks, %d loads (%.0f kg)" % [str(sim.call("hud_line")), int(mt["meals"]), int(mt["drinks"]), int(mt["carried_loads"]), float(mt["carried_kg"])])
