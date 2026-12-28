extends RefCounted
## Skywatch's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads
## skywatch/sw_sim_layer.gd the way tests/skywatch_sim_audit_test.gd does (the reference audit): the clock stopped in the
## host, set to 22:00 of the scene's day and settled two hours untraced, then stepped a minute at a time. Only the sim's
## read-only helpers are called; nothing in the sim changes. Positions are the town's (x, z).
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=skywatch --days=2
const SwSim := preload("res://skywatch/sw_sim_layer.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KInventoryS := preload("res://krator/items/kinventory.gd")
const EPS := 1e-4
const STUCK_TICKS := 10        # C6a: the reference audit's (the runner keeps its own floor)
const PORTER_ROLE := "Mesa Undercroft Porter"
const PORTER_WORKS := ["sw_mesa_cliff_vault", "sw_mesa_optics_cellar", "sw_mesa_almanac_depository", "sw_mesa_provisions_cellar",
	"sw_ephemeris_library", "sw_summit_observatory"]
const USE_ACTS := ["EAT", "WORK", "BUY", "DRINK"]
const LED_COLS := ["made", "imported", "exported", "consumed", "spoiled"]

var scene: Node = null
var sim: Node3D = null
var cits: Array = []
var places: Dictionary = {}
var _pts := {}            # pid -> [door, centre, spots] (page frame, Vector3)
var _bays := {}           # pid -> its cart bays
var _was_pos: Array = []  # each citizen's position before this minute
var _last_act: Array = []
var _last_place: Array = []
var _off_bed := 0
var _lived := 0
var _walking := 0
var _res0 := {}           # good -> the books' residual when the trace starts
var _prev_h: Dictionary = {}
var _bound := false


func scene_path() -> String:
	return "res://skywatch.tscn"


func bind(sc: Node) -> bool:
	if _bound:
		return true
	scene = sc
	var s: Variant = sc.get("sim_layer")
	if not (s is Node3D) or ((s as Node3D).get("citizens") as Array).is_empty():
		return false
	sim = s
	sc.set("clock_rate", 0.0)
	sc.set_process(false)
	sim.set_process(false)
	# the reference audit's start: 22:00 of the scene's day, two settling hours untraced
	sim.call("jump_to_clock", floorf(float(sim.get("_current_sky_day"))), 22.0)
	for _i: int in range(120):
		sim.call("step_minutes", 1.0)
	cits = sim.get("citizens")
	places = sim.get("places")
	for pid: String in places:
		var p: Dictionary = places[pid]
		var pts: Array = [p["door"], p["pos"]]
		pts.append_array(p["spots"] as Array)
		_pts[pid] = pts
	for c: Dictionary in cits:
		_was_pos.append(c["pos"])
		_last_act.append(str(c["act"]))
		_last_place.append(str(c["place_id"]))
	var bg: Dictionary = (sim.call("get_ledger_report") as Dictionary)["by_good"]
	for g: String in bg:
		_res0[g] = float((bg[g] as Dictionary)["residual"])
	_bound = true
	return true


func label() -> String:
	return "Skywatch"


func walk_m_min() -> float:
	return float(SwSim.WALK_M_PER_MIN)


func now() -> float:
	return float(sim.get("sim_minute"))


static func _v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## a minute, as the reference audit steps it; then what it counts in the minute: C6a's stillness on the way, C8's
## sleepers at home hidden for want of a bed slot, the time on the way
func step(_m: float) -> void:
	for ci: int in range(cits.size()):
		var c0: Dictionary = cits[ci]
		_last_act[ci] = str(c0["act"])
		_last_place[ci] = str(c0["place_id"])
		_was_pos[ci] = c0["pos"]
	sim.call("step_minutes", 1.0)
	var t := now()
	_off_bed = 0
	for ci2: int in range(cits.size()):
		var c: Dictionary = cits[ci2]
		_lived += 1
		if bool(c["moving"]):
			_walking += 1
		var pid := str(c["place_id"])
		if str(c["act"]) == "SLEEP" and t >= float(c["travel_end_min"]) and pid == str(c["home_id"]) and bool(c.get("hidden", false)):
			var hp: Dictionary = places[pid]
			if not (hp.get("bed_spots", []) as Array).is_empty() or bool(hp["walkable_interior"]):
				_off_bed += 1


## H1, H2 (the reference audit reads neither; read here as Esper's adapter reads its host): skywatch.gd ticks the sim with
## the sky's day, and the hourly production is stepped inside the people's minute (_step_slice)
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://skywatch.gd")
	if src.find("\"tick_frame\", dt, sky.day") < 0:
		off.call("H1 day fixed", "skywatch.gd does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://skywatch/sw_sim_layer.gd")
	var at := ss.find("func _step_slice(")
	if at < 0 or ss.find("_tick_hourly_production(", at) < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	var out: Array = []
	for ci: int in range(cits.size()):
		out.append(ci)
	return out


## C6a: the reference audit's stuck (walking and moved under 0.2 m this minute) is shown as "walking"; C7: the work it
## counts (at its own work place, a hero anywhere, a porter at the stores it serves) is booked to the work place
func person(ci: int) -> Dictionary:
	var c: Dictionary = cits[ci]
	var t := now()
	var act := str(c["act"])
	var pid := str(c["place_id"])
	var arrived: bool = t >= float(c["travel_end_min"])
	var still: bool = bool(c["moving"]) and (c["pos"] as Vector3).distance_to(_was_pos[ci] as Vector3) < 0.2
	var wp := ""
	if (act == "WORK" or (act == "CONTEMPLATE" and str(c.get("hero_kind", "")) == "ambro")) and arrived and (pid == str(c["work_id"]) or bool(c.get("is_hero", false)) or (str(c["role"]) == PORTER_ROLE and pid in PORTER_WORKS)):
		wp = str(c["work_id"]) if str(c["work_id"]) != "" else pid
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _v2(c["pos"] as Vector3), "act": "%s at %s" % [act, pid],
		"skip": false, "walking": still, "work_place": wp, "meals": int(c.get("meals_count", 0)), "drinks": int(c.get("drinks_count", 0))}


func stuck_bound() -> float:
	return float(STUCK_TICKS)


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


func off_bed() -> int:
	return _off_bed


## C8: a home houses no more than its beds: the residents past them
func homeless() -> int:
	var n := 0
	for pid: String in places:
		var pb: Dictionary = places[pid]
		n += maxi(0, (pb.get("residents", []) as Array).size() - int(pb.get("beds", 0)))
	return n


func walk_share() -> float:
	return float(_walking) / maxf(1.0, float(_lived))


## the reference audit's holders (a place's stock and pantry, a citizen's load and bag, a laden cart, a caravan trading at
## its depot), each at one point: a place at its door, centre, spot or cart bay nearest those at it now (a citizen whose
## task is there, a cart bound to it), with all those points as its third entry, since a hand-over at any of them is
## where the town's own audit allows it; a caravan at the wagon nearest its depot. A caravan coming onto the map with its
## manifest or going off it is the road's business (the reference audit skips it): it is entered in the last answer too,
## which the runner keeps as the minute before, so the change is not read as a hand-over
func holders() -> Variant:
	var carts: Array = sim.get("carts")
	var near := {}
	for ci: int in range(cits.size()):
		var pl := str((cits[ci] as Dictionary)["place_id"])
		if not near.has(pl):
			near[pl] = []
		(near[pl] as Array).append((cits[ci] as Dictionary)["pos"])
	var tied := {}
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		for k: String in [str(ct.get("src_id", "")), str(ct.get("dst_id", "")), str(ct.get("bay_pid", "")), str(ct.get("place_id", ""))]:
			if k == "" or not places.has(k):
				continue
			tied[k] = true
			if not near.has(k):
				near[k] = []
			(near[k] as Array).append(ct["pos"])
	var out := {}
	for pid: String in places:
		var p: Dictionary = places[pid]
		var cand: Array = (_pts[pid] as Array).duplicate()
		if tied.has(pid) and not _bays.has(pid):
			var bp: Array = []
			for i: int in range(carts.size()):
				bp.append((sim.call("_depot_dock_slot", pid, i) as Dictionary)["pos"])
			_bays[pid] = bp
		if _bays.has(pid):
			cand.append_array(_bays[pid] as Array)       # (kept once a cart has used the place, so a cart just gone still finds its bay)
		var at: Vector3 = cand[0]
		var best := INF
		for a: Vector3 in (near.get(pid, []) as Array):
			for cp: Vector3 in cand:
				if a.distance_to(cp) < best:
					best = a.distance_to(cp)
					at = cp
		for src: String in ["stock", "pantry"]:
			var m: Dictionary = {}
			var sd: Dictionary = p[src]
			for g: Variant in sd:
				if absf(float(sd[g])) > 1e-6:
					m[str(g)] = float(sd[g])
			if not m.is_empty():
				# every point the place hands goods over at (the town's own audit takes a hand-over at any of a depot's)
				var all_pts: Array = []
				for cp2: Vector3 in cand:
					all_pts.append(_v2(cp2))
				out["p:%s:%s" % [pid, src]] = [_v2(at), m, all_pts]
	for ci2: int in range(cits.size()):
		var c: Dictionary = cits[ci2]
		var m2: Dictionary = {}
		var pg := str(c.get("porter_cargo_good", ""))
		if pg != "" and float(c.get("porter_cargo_qty", 0.0)) > 0.0:
			m2[pg] = float(c["porter_cargo_qty"])
		var bag: Dictionary = c.get("bag", {})
		for g2: Variant in bag:
			m2[str(g2)] = float(m2.get(str(g2), 0.0)) + float(bag[g2])
		if not m2.is_empty():
			out["cit:%d" % ci2] = [_v2(c["pos"] as Vector3), m2]
	for ki2: int in range(carts.size()):
		var ct2: Dictionary = carts[ki2]
		if str(ct2.get("good", "")) != "" and float(ct2.get("qty", 0.0)) > 0.0:
			out["k:%d" % ki2] = [_v2(ct2["pos"] as Vector3), {str(ct2["good"]): float(ct2["qty"])}]
	var cvs: Array = sim.get("caravans")
	for vi: int in range(cvs.size()):
		var cv: Dictionary = cvs[vi]
		if not bool(cv.get("visible", false)) or str(cv.get("state", "")) == "away":
			continue
		var m3: Dictionary = {}
		for sec: Variant in (cv.get("load", []) as Array):
			if str((sec as Dictionary)["good"]) != "":
				m3[str(sec["good"])] = float(m3.get(str(sec["good"]), 0.0)) + float(sec["qty"])
		var cpos: Vector3 = cv.get("pos", Vector3.ZERO)
		var dep := str(cv.get("depot_id", ""))
		var w_pts: Array = []
		for wp: Variant in (cv.get("wagon_poses", []) as Array):
			w_pts.append(_v2((wp as Dictionary)["pos"] as Vector3))
		if places.has(dep):
			var bd := INF
			for wp2: Variant in (cv.get("wagon_poses", []) as Array):
				var wv: Vector3 = (wp2 as Dictionary)["pos"]
				if wv.distance_to((places[dep] as Dictionary)["door"] as Vector3) < bd:
					bd = wv.distance_to((places[dep] as Dictionary)["door"] as Vector3)
					cpos = wv
		# (each wagon is a point the caravan loads at: its sections ride the whole train)
		out["v:%d" % vi] = [_v2(cpos), m3, w_pts]
	for k2: String in out:
		if k2.begins_with("v:") and not _prev_h.has(k2):
			_prev_h[k2] = [out[k2][0], (out[k2][1] as Dictionary).duplicate()]
	for k3: Variant in _prev_h.keys():
		if str(k3).begins_with("v:") and not out.has(k3):
			_prev_h.erase(k3)
	_prev_h = out
	return out


func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for col: String in LED_COLS:
		var by_g: Dictionary = L.get(col, {})
		for g: String in by_g:
			if not out.has(g):
				out[g] = {}
			out[g][col] = float(by_g[g])
	return out


## I1 as the reference audit reads it: each good's change against its books since the trace began (a residual the town
## carried in from before is not this run's loss); the money as the sim's report gives it
func ledger_report() -> Variant:
	var rep: Dictionary = sim.call("get_ledger_report")
	var mx := 0.0
	var bg: Dictionary = rep["by_good"]
	for g: String in bg:
		mx = maxf(mx, absf(float((bg[g] as Dictionary)["residual"]) - float(_res0.get(g, 0.0))))
	return {"max_abs_residual": mx, "money_residual": float(rep["money_residual"])}


func holdings() -> Variant:
	return sim.call("get_total_city_holdings")


func spoiled() -> float:
	var s := 0.0
	var sp: Dictionary = (sim.get("ledger") as Dictionary)["spoiled"]
	for g: Variant in sp:
		s += float(sp[g])
	return s


## I4 as the reference audit reads it (get_place_storage_usage): a place with goods and no sections drawn; a good past the
## sections of its hold (in units: what it holds of that good against what fits)
func stores() -> Variant:
	var out: Array = []
	for pid: String in places:
		var u: Dictionary = sim.call("get_place_storage_usage", pid)
		if u.is_empty():
			continue
		if bool(u.get("unbounded", false)):
			out.append({"id": pid, "kg": float(u["used_kg"]), "m3": float(u["used_m3"]), "cap_kg": -1.0, "cap_m3": -1.0})
		if float(u.get("overflow_units", 0.0)) > 0.01:
			for src: String in ["stock", "pantry"]:
				if not bool(sim.call("_has_hold", pid, src)):
					continue
				var h: Dictionary = sim.call("_place_hold", pid, src)
				for g: String in (h["over"] as Dictionary):
					var fit := 0.0
					for f: Variant in (h["fill"] as Array):
						if str((f as Array)[0]) == g:
							fit += float((f as Array)[1])
					out.append({"id": "%s %s: %s (units, not kg)" % [pid, src, g], "kg": fit + float(h["over"][g]), "m3": 0.0, "cap_kg": fit, "cap_m3": -1.0})
	return out


## I5: a laden cart against what its bed holds of its good, each wagon section of a caravan in town, and (the reference
## audit's I6) each citizen's load against what it can lift. Carts and wagons in units, not kg
func carriers() -> Variant:
	var out: Array = []
	var carts: Array = sim.get("carts")
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var g := str(ct.get("good", ""))
		if g != "" and float(ct.get("qty", 0.0)) > 0.0:
			out.append({"id": "cart %d (%s, units)" % [ki, g], "kg": float(ct["qty"]), "cap_kg": float(sim.call("_cart_load_max", ct, g))})
	var cvs: Array = sim.get("caravans")
	for vi: int in range(cvs.size()):
		var cv: Dictionary = cvs[vi]
		if not bool(cv.get("visible", false)):
			continue
		for sec: Variant in (cv.get("load", []) as Array):
			var sg := str((sec as Dictionary)["good"])
			if sg != "":
				out.append({"id": "caravan %d section (%s, units)" % [vi, sg], "kg": float(sec["qty"]), "cap_kg": float(sim.call("_wagon_sec_cap", sg))})
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		var inv: RefCounted = c.get("inv")
		if inv != null:
			out.append({"id": "%s (%s)" % [str(c["id"]), str(c["role"])], "kg": float(inv.call("load_kg")),
				"cap_kg": KInventoryS.lift_cap_kg(float((c["combat"] as Dictionary)["strength"]))})
	return out


func assumed() -> Array:
	return []


## no seats: Skywatch's places hold no KSeats (MISS)
func seat_audit() -> Variant:
	return null


func stacked() -> int:
	return -1


## those eating, working, buying or drinking at their place now or the minute before (where they stood then), a caravan's
## people in town at their place, a caravan trading at its depot
func users() -> Array:
	var out: Array = []
	var t := now()
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		if t >= float(c["travel_end_min"]) and str(c["act"]) in USE_ACTS:
			out.append(_v2(c["pos"] as Vector3))
		if str(_last_act[ci]) in USE_ACTS:
			out.append(_v2(_was_pos[ci] as Vector3))
	for v: Variant in (sim.get("visitors") as Array):
		var vd: Dictionary = v
		if bool(vd.get("in_town", false)) and places.has(str(vd.get("place_id", ""))):
			out.append(_v2((places[str(vd["place_id"])] as Dictionary)["door"] as Vector3))
	for cv: Dictionary in (sim.get("caravans") as Array):
		if places.has(str(cv.get("depot_id", ""))) and str(cv.get("state", "")) in ["trading", "outbound"]:
			out.append(_v2((places[str(cv["depot_id"])] as Dictionary)["door"] as Vector3))
	return out


## C7: each work place with a worker not resting on the day just ended
func worked_places() -> Array:
	var wday: int = posmod(int(floorf(now() / 1440.0)) - 1, 7)
	var out := {}
	for c: Dictionary in cits:
		var w := str(c["work_id"])
		if w != "" and places.has(w) and not bool(c["dependant"]) and int(c["rest_day"]) != wday:
			out[w] = true
	return out.keys()


func kmoney() -> Variant:
	return sim.get("kmoney")


## T1 (the reference audit has none; the host's trade screen does this): the player buys two units of a good a shop has,
## through KTrade, booked as skywatch.gd books it, and the books still close
func trade_once() -> Variant:
	var km: RefCounted = sim.get("kmoney")
	if km == null:
		return null
	var ids: Array = places.keys()
	ids.sort()
	for pid: String in ids:
		if ((places[pid] as Dictionary).get("shop", []) as Array).is_empty():
			continue
		var shop: Dictionary = sim.call("shop_record", pid)
		for g: String in (shop["prices"] as Dictionary):
			if float((shop["stock"] as Dictionary).get(g, 0.0)) < 2.0:
				continue
			if not shop.has("ledger"):
				KTrade.open_shop(km, shop)
			var inv: RefCounted = sim.call("get_player_inv")
			var had: float = float(inv.call("amount", SwSim.item_of(g)))
			var r1: Dictionary = KTrade.buy(km, shop, inv, "player", g, 2)
			if bool(r1["ok"]):
				sim.call("book_player_trade", "buy", g, 2)
			var res: float = float((ledger_report() as Dictionary)["max_abs_residual"])
			var have: float = float(inv.call("amount", SwSim.item_of(g))) - had
			if not bool(r1["ok"]) or have < 2.0 - 1e-6 or res > 1e-3:
				return {"ok": false, "why": "the player's purchase of %s at %s: %s, in the bag %.1f, residual %.4f" % [g, pid, str(r1.get("why", "")), have, res]}
			return {"ok": true, "why": ""}
	return {"ok": false, "why": "no shop has two units of anything it sells"}


func extra_report() -> void:
	var met: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d meals (%d eaten out), %d drinks, %d errands, %d bags home; %d porter hauls, %d cart deliveries, %d caravan trades, %d route failures" % [
		cits.size(), int(met.get("meals_eaten", 0)), int(met.get("eaten_out", 0)), int(met.get("drinks_had", 0)), int(met.get("errands_completed", 0)),
		int(met.get("bags_brought_home", 0)), int(met.get("porter_hauls", 0)), int(met.get("cart_deliveries", 0)), int(met.get("caravan_trades", 0)),
		int(met.get("route_failures", 0))])
	print("  housing: %d jobs left open and %d dependants not settled for want of a free bed" % [int(sim.get("_jobs_unfilled_no_bed")), int(sim.get("_dependants_unhoused"))])
	# the mover (krator/kmover.gd): a catch-up is a rule that set someone somewhere with no way, walked there instead
	var mv: Dictionary = met.get("mover", {})
	if not mv.is_empty():
		print("  mover: %d catch-ups (max %.0f m, mean %.0f m), warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]), float(mv["catchup_m_mean"]), str(mv["warps"]), ", ".join(PackedStringArray(mv["examples"]))])
