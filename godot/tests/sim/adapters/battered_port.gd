extends RefCounted
## Bè-tõ-pò's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads
## battered_port/bp_sim_layer.gd (tiered routes, hoists, carts, ships; stock in drawn containers, its works on the shared
## registry's lines) the way tests/battered_port_sim_test.gd loads it, and changes nothing in the sim. The scene builds the
## sim in _ready under --script (no loading screen), so it is there by the runner's tenth frame.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=battered_port --days=2 --no-flora --no-crowd
## (--no-flora skips the isle's plants and --no-crowd the figures; neither touches the sim. Do not pass --no-sim.)
const BpSim := preload("res://battered_port/bp_sim_layer.gd")
const EsDead := preload("res://esper/es_dead.gd")
const EPS := 1e-5
const USE_ACTS := ["EAT", "DRINK", "WORK", "LOAD", "UNLOAD", "CART"]
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")

var scene: Node = null
var sim: Node = null
var cits: Array = []
var _meals := {}
var _drinks := {}
var _prev := {}
var _pre_users: Array = []
var _dead_min := 0.0       # how long the longest way of who bears the dead, or is sent for them, takes (stuck_bound works it out)
var _bound := 0.0          # what stuck_bound gave
var _homeward := {}        # "from the graves > to a place" -> how long that way may take (_from_the_dead)


func scene_path() -> String:
	return "res://battered_port.tscn"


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
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--trace="):
			_trace_role = a.substr(8)
		if a.begins_with("--trace-id="):
			_trace_id = a.substr(11)
	return true


func label() -> String:
	return "Bè-tõ-pò (Battered Port)"


## the pace the layer times its walks at (bp_sim_layer.gd WALK_M_MIN, KGamePace.town_m_per_min since RECONCILE step 2)
func walk_m_min() -> float:
	return BpSim.WALK_M_MIN


func now() -> float:
	return float(sim.get("clock_min"))


## a meal or a drink is the need met (_complete sets eat or drink to 1.0), counted each minute as Esper's audit does. The
## layer's needs are lazy (decayed only when a task is chosen or done), so a stored value only ever rises at a meal or a
## drink. Those using goods at the start of the minute are kept for users() (an eater whose meal ends this minute is on
## her way somewhere else by its end)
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
		# the layer counts each meal and drink where it is had (_complete): a rise in the lazy need missed a meal begun
		# with the stored need still high
		_meals[c["id"]] = int(c.get("meals_n", 0))
		_drinks[c["id"]] = int(c.get("drinks_n", 0))
		if (_trace_role != "" and str(c["role"]) == _trace_role) or str(c["id"]) == _trace_id:
			var key := "%s@%s t1 %s" % [str(c["act"]), str(c["place"]), _stamp(float(c["t1"]))]
			if str(_trace_last.get(c["id"], "")) != key:
				_trace_last[c["id"]] = key
				if not _trace.has(c["id"]):
					_trace[c["id"]] = []
				var tsx: PackedFloat32Array = c["ts"]
				(_trace[c["id"]] as Array).append("%s %s eat %.2f pail %.2f path %.0f m over %.0f min, slot %s" % [_stamp(now()), key, float((c["needs"] as Dictionary)["eat"]),
					KTownCarry.load_kg(c.get("pail", {})), float(sim.call("_route_len", c["path"])), (tsx[tsx.size() - 1] - tsx[0]) if tsx.size() >= 2 else 0.0, str(c.get("slot", "-"))])


## --trace=<role>: each of that role's assignments (its walk's length and minutes), printed for the three who ate
## least; --trace-id=<id> the same for one citizen (extra_report)
var _trace_role := ""
var _trace_id := ""
var _trace := {}
var _trace_last := {}


func _stamp(t: float) -> String:
	return "d%d %02d:%02d" % [int(t / 1440.0), int(fposmod(t, 1440.0) / 60.0), int(fposmod(t, 60.0))]


## the text of one function in a script's source ("" when it has none)
func _body(src: String, fname: String) -> String:
	var i := src.find("func %s(" % fname)
	if i < 0:
		return ""
	var j := src.find("\nfunc ", i + 5)
	return src.substr(i) if j < 0 else src.substr(i, j - i)


## H1: the host ticks the sim with the sky's day (battered_port.gd keeps esper.gd's _process unless it writes its own) and
## the layer's tick_frame steps the people's minutes up to it; H2: the economy is stepped inside the people's slice
func host_checks(off: Callable) -> void:
	var host := FileAccess.get_file_as_string("res://battered_port.gd")
	var proc := _body(host, "_process")
	if proc == "":
		proc = _body(FileAccess.get_file_as_string("res://esper.gd"), "_process")
	if proc.find("tick_frame(") < 0:
		off.call("H1 day fixed", "battered_port.gd (or esper.gd's _process) does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://battered_port/bp_sim_layer.gd")
	if _body(ss, "tick_frame").find("step_minutes(") < 0:
		off.call("H1 day fixed", "bp_sim_layer.gd's tick_frame does not step the people's minutes to the sky's clock")
	if _body(ss, "_slice").find("_produce_hour()") < 0 or _body(ss, "step_minutes").find("_slice(") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return cits


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


## the pace it moves at now: its own (a run under the bell is RUN_M_MIN), or a hoist's cradle ridden in the last minute
## (a segment of the walk lasting a minute or more at more than the walking pace can only be a ride; a segment of no
## length in time is not counted, so a real jump still shows)
func _pace(c: Dictionary) -> float:
	var sp: float = float(c.get("speed", BpSim.WALK_M_MIN))
	var t := now()
	var ts: PackedFloat32Array = c["ts"]
	var path: Array = c["path"]
	if ts.size() < 2 or path.size() != ts.size() or t - 1.0 > float(c["t1"]):
		return sp
	for k: int in range(1, ts.size()):
		if float(ts[k]) < t - 1.0 or float(ts[k - 1]) > t:
			continue
		var dt: float = float(ts[k]) - float(ts[k - 1])
		if dt >= 1.0:
			sp = maxf(sp, (path[k - 1] as Vector2).distance_to(path[k] as Vector2) / dt)
	return sp


func person(c: Dictionary) -> Dictionary:
	var t := now()
	var act := str(c["act"])
	var dead: bool = bool(c.get("dead", false))
	var wp := ""
	if str(c["work"]) != "" and t >= float(c["t1"]):
		# a rigger's loads (LOAD, UNLOAD at the berth or the store) and a carter's trips are work for its post
		if act == "WORK" and str(c["place"]) == str(c["work"]):
			wp = str(c["work"])
		elif act in ["LOAD", "UNLOAD", "CART"]:
			wp = str(c["work"])
	return {"id": str(c["id"]), "role": str(c["role"]), "pos": _pos(c), "act": "%s at %s" % [act, c["place"]],
		"skip": dead or act == "DEAD" or bool(c.get("in_party", false)),
		"walking": t < float(c["t1"]) and act != "CART", "m_min": _pace(c),
		"work_place": wp, "meals": int(_meals[c["id"]]), "drinks": int(_drinks[c["id"]]), "dead": dead,
		"stuck_min": _dead_min if act == "BEAR" or (act == "FETCH" and str(c.get("undertake", "")) != "") else maxf(_by_hoist(c, t), _from_the_dead(c, t))}


## how long who rides a hoist on its way may take: the bound of who walks, and the ride and a wait of three cradles besides, as a commuter's way
## by hoist has them in stuck_bound (nobody's does by the ways as they are laid; from the rim home to the cove at night some take one)
func _by_hoist(c: Dictionary, t: float) -> float:
	if _bound == 0.0 or t >= float(c["t1"]) or t - float(c.get("t0", t)) < 0.9 * _bound:
		return 0.0
	var rides := 0
	for h: Dictionary in sim.get("hoists"):
		rides += (c["on"] as PackedInt32Array).count(int(h["ride"]))
	return 0.0 if rides == 0 else _bound + rides * (BpSim.HOIST_RIDE + 3.0 * BpSim.HOIST_CYCLE)


## how long who has laid somebody to rest may take from there to where they go next, home to bed as a rule: that way itself, and a margin. It can
## be longer than any commute: whoever was near the fallen is sent for, whatever part of the town they live in
func _from_the_dead(c: Dictionary, t: float) -> float:
	var path: Array = c["path"]
	var places: Dictionary = sim.get("places")
	if _bound == 0.0 or path.size() < 2 or t >= float(c["t1"]) or t - float(c.get("t0", t)) < 0.9 * _bound or not places.has(str(c["place"])):
		return 0.0
	for rest: String in ["es.pit", "es.burial"]:
		if not places.has(rest) or (path[0] as Vector2).distance_to(places[rest]["door"]) > 40.0:
			continue
		var key := rest + ">" + str(c["place"])
		if not _homeward.has(key):
			_homeward[key] = _way_min(places[rest], places[str(c["place"])], BpSim.WALK_M_MIN) + 15.0
		return _homeward[key]
	return 0.0


## C6a's bound: the longest commute the plan makes (home to post, on the layer's own routes: the stair at STAIR_SLOW, a
## hoist its ride and a wait of three cradles), and a margin. After a landing the dead are borne from the cove to the pit, or
## laid to rest on the rim, at their bearers' pace, and those who are sent for them come from anywhere: the longest of those ways
## is the bound of who is at that, and of nobody else (person's stuck_min). find_route only fills the layer's route caches; a
## failure it counts is counted before the runner takes route_failures' baseline
func stuck_bound() -> float:
	var b := 90.0
	var places: Dictionary = sim.get("places")
	var seen := {}
	for c: Dictionary in cits:
		var w := str(c["work"])
		if w == "" or not places.has(w) or not places.has(str(c["home"])):
			continue
		var key := str(c["home"]) + ">" + w
		if seen.has(key):
			continue
		seen[key] = true
		b = maxf(b, _way_min(places[str(c["home"])], places[w], BpSim.WALK_M_MIN) + 15.0)
	var cove: Array = places.values().filter(func(p: Dictionary) -> bool: return str(p["tier"]) == "cove")
	for p: Dictionary in cove:
		for rest: String in ["es.pit", "es.burial"]:
			if places.has(rest):
				_dead_min = maxf(_dead_min, _way_min(p, places[rest], EsDead.BEAR_M_MIN) + 15.0)
	if places.has("es.pit") and not cove.is_empty():
		for p: Dictionary in places.values():
			_dead_min = maxf(_dead_min, _way_min(p, cove[0], BpSim.WALK_M_MIN) + 15.0)
	_bound = b
	return b


## from one place's door to another's at `m_min` metres a game minute, 0 where no way joins them
func _way_min(from: Dictionary, to: Dictionary, m_min: float) -> float:
	var r: Dictionary = sim.call("find_route", from["door"], to["door"], str(from["tier"]), str(to["tier"]), float(from.get("y", NAN)), float(to.get("y", NAN)))
	if not bool(r["ok"]):
		return 0.0
	var pts: Array = r["pts"]
	var kinds: Array = r["kinds"]
	var mins := 0.0
	for i: int in range(1, pts.size()):
		var kind: String = str(kinds[i]) if i < kinds.size() else "walk"
		if kind.begins_with("hoist:"):
			mins += BpSim.HOIST_RIDE + 3.0 * BpSim.HOIST_CYCLE
		else:
			mins += (pts[i - 1] as Vector2).distance_to(pts[i] as Vector2) / (m_min * (BpSim.STAIR_SLOW if kind == "stair" else 1.0))
	return mins


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


## the layer's own count: sleepers arrived home whose spot is more than 0.5 m off their bed
func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


## the layer's own count: residents past a house's beds (their bed is the door)
func homeless() -> int:
	return int((sim.get("metrics") as Dictionary).get("homeless", 0))


## the layer keeps no count of time on the way (no walk_share): MISS
## the share of the town's time on the way, counted by step (every citizen each minute, walking until its t1)
var _walk_acc := [0.0, 0.0]
var _walk_by := {}
func walk_share() -> float:
	return float(_walk_acc[0]) / maxf(1.0, float(_walk_acc[1]))


## every holder's goods: a place's stock at its door, a pantry at its home's door, a porter's load where it is, a ship's
## hold at its berth's quay edge (where the porters take and set down), a hoist's cradle where it is in the shaft, a cart
## where it stands
func holders() -> Variant:
	var out := {}
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		if not st.is_empty() or not (p.get("containers", []) as Array).is_empty():
			# (taken and set down anywhere in it: its door, centre, the spots its hands stand at, and its containers)
			var p_pts: Array = (p.get("spots", []) as Array).duplicate()
			p_pts.append(p["centre"])
			for cr: Dictionary in (p.get("containers", []) as Array):
				p_pts.append(Vector2(float(cr["x"]), float(cr["z"])))
			out["place:" + id] = [p["door"], st.duplicate(), p_pts]
	for hh: Dictionary in (sim.get("households") as Array):
		var home: Dictionary = places[str(hh["home"])]
		# (the pantry is in the house: taken from anywhere in it, its door, its spots or a bed)
		var h_pts: Array = (home.get("spots", []) as Array).duplicate()
		h_pts.append_array(home.get("beds", []) as Array)
		out["pantry:" + str(hh["id"])] = [home["door"], (hh["pantry"] as Dictionary).duplicate(), h_pts]
	for c: Dictionary in cits:
		var ld: Dictionary = c.get("load", {})
		if not ld.is_empty():
			out["cit:" + str(c["id"])] = [_pos(c), ld.duplicate()]
		# a worker's pail (a meal or two from the pantry, eaten at the post): filled in the house, so while its carrier is
		# still in the house (no farther from the door the pantry is put at than the house's farthest bed or spot) it stands
		# with the pantry
		var pl: Dictionary = c.get("pail", {})
		if not pl.is_empty():
			var cp: Vector2 = _pos(c)
			var hp: Dictionary = places[str(c["home"])]
			var hd: Vector2 = hp["door"]
			out["pail:" + str(c["id"])] = [hd if cp.distance_to(hd) <= _house_r(hp) else cp, pl.duplicate()]
	for sh: Dictionary in (sim.get("ships") as Array):
		if str(sh["state"]) == "here":
			var at: Vector2 = Vector2.ZERO
			if places.has(str(sh.get("pplace", ""))):
				at = (places[str(sh["pplace"])] as Dictionary)["door"]
			out["ship:" + str(sh["id"])] = [at, (sh["cargo"] as Dictionary).duplicate()]
	var t := now()
	for h: Dictionary in (sim.get("hoists") as Array):
		var bot: Vector2 = h["bottom"]
		var top: Vector2 = h["top"]
		for f: Dictionary in (h["flight"] as Array):
			var k: float = clampf((t - float(f["t0"])) / BpSim.HOIST_RIDE, 0.0, 1.0)
			var tag := "hoist:%d:%.2f" % [int(h["i"]), float(f["t0"])]
			if not (f["up"] as Dictionary).is_empty():
				out[tag + ":up"] = [bot.lerp(top, k), (f["up"] as Dictionary).duplicate()]
			if not (f["down"] as Dictionary).is_empty():
				out[tag + ":down"] = [top.lerp(bot, k), (f["down"] as Dictionary).duplicate()]
	for ct: Dictionary in (sim.get("carts") as Array):
		if not (ct["load"] as Dictionary).is_empty():
			out["cart:" + str(ct["i"])] = [(sim.call("cart_pose", ct, t) as Dictionary)["pos"], (ct["load"] as Dictionary).duplicate()]
	return out


var _house_rs := {}
## how far a house reaches from its door: its farthest bed or spot, and a step
func _house_r(hp: Dictionary) -> float:
	var id := str(hp["id"])
	if not _house_rs.has(id):
		var r := 0.0
		var door: Vector2 = hp["door"]
		for k: String in ["beds", "spots"]:
			for v: Variant in (hp.get(k, []) as Array):
				if v is Vector2:
					r = maxf(r, (v as Vector2).distance_to(door))
		_house_rs[id] = r + 1.5
	return float(_house_rs[id])


func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


## {max_abs_residual, money_residual} as Esper's (the fork kept its shape)
func ledger_report() -> Variant:
	return sim.call("get_ledger_report")


func holdings() -> Variant:
	return sim.call("_holdings")


## S1: what rotted in the places' stocks, as the layer booked it (KTownSpoil each night)
func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


## the places holding goods, with what their drawn containers hold (bp_goods.gd; a place with stock and none is "no containers")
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
		var nm: String = str(p.get("key", "")) if str(p.get("key", "")) != "" else str(p["kind"])
		if float(p.get("cap_kg", 0.0)) <= 0.0:
			out.append({"id": "%s (%s)" % [id, nm], "kg": kg, "m3": 0.0, "cap_kg": -1.0, "cap_m3": -1.0})
		else:
			var hm: Vector2 = sim.call("held", id)
			out.append({"id": "%s (%s)" % [id, nm], "kg": hm.x, "m3": hm.y, "cap_kg": float(p["cap_kg"]), "cap_m3": float(p["cap_m3"])})
	return out


## the carriers: a porter's load (bounded by its KInventory's carry cap, kept by the layer in _invs), a hoist's cradle
## (HOIST_GOODS each way), a cart (CART_CAP), a ship's hold (its hull's burden, ship_cap)
func carriers() -> Variant:
	var out: Array = []
	var invs: Dictionary = sim.get("_invs")
	for c: Dictionary in cits:
		var ld: Dictionary = c.get("load", {})
		if ld.is_empty():
			continue
		var kg := 0.0
		for g: String in ld:
			kg += float(ld[g])
		var cap := -1.0
		if invs.has(int(c["idx"])):
			cap = float((invs[int(c["idx"])] as RefCounted).call("cap_kg"))
		out.append({"id": "%s (%s)" % [c["id"], c["role"]], "kg": kg, "cap_kg": cap})
	for h: Dictionary in (sim.get("hoists") as Array):
		for f: Dictionary in (h["flight"] as Array):
			for dir: String in ["up", "down"]:
				var kg2 := 0.0
				for g2: String in (f[dir] as Dictionary):
					kg2 += float((f[dir] as Dictionary)[g2])
				if kg2 > EPS:
					out.append({"id": "hoist %s cradle %s" % [h["id"], dir], "kg": kg2, "cap_kg": BpSim.HOIST_GOODS})
	for ct: Dictionary in (sim.get("carts") as Array):
		var kg3 := 0.0
		for g3: String in (ct["load"] as Dictionary):
			kg3 += float((ct["load"] as Dictionary)[g3])
		out.append({"id": "cart %d" % int(ct["i"]), "kg": kg3, "cap_kg": BpSim.CART_CAP})
	for sh: Dictionary in (sim.get("ships") as Array):
		if str(sh["state"]) == "gone":
			continue
		out.append({"id": "ship %s (%s)" % [sh["id"], sh["vessel"]], "kg": float(sim.call("ship_kg", sh)), "cap_kg": float(sim.call("ship_cap", sh))})
	return out


## every container is a piece with a rule in cargo_amounts.json or a catalog container spec (bp_goods.gd lays no other)
func assumed() -> Array:
	return []


## the layer seats nobody (no seat_report): MISS
func seat_audit() -> Variant:
	return null


func stacked() -> int:
	var n := int(sim.call("stacked_pairs"))
	if n > 0:
		_stack_tally()
	return n


## which (act at place) pairs stand within 0.6 m, tallied over the run for extra_report (the runner prints counts only)
var _stack_by := {}
func _stack_tally() -> void:
	var seen: Array = []
	for c: Dictionary in cits:
		var cp: Dictionary = sim.call("citizen_pos", c)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		var q: Vector2 = cp["pos"]
		var me := "%s@%s s%s off %.1f" % [c["act"], c["place"], str(c.get("slot", "-")), q.distance_to(c["spot"] as Vector2)]
		for o: Array in seen:
			if (o[0] as Vector2).distance_to(q) < 0.6:
				var k := "%s + %s" % [o[1], me]
				_stack_by[k] = int(_stack_by.get(k, 0)) + 1
		seen.append([q, me])


## those eating, drinking, working, loading or carting now, and those who were at it at the start of the last minute
func users() -> Array:
	var out: Array = _pre_users.duplicate()
	var t := now()
	for c: Dictionary in cits:
		if str(c["act"]) in USE_ACTS and t >= float(c["t1"]):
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


## M1: the layer's KMoney accounts (treasury, tills, purses, ships, the player), its old fields mirrors of them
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
	var have: float = float(inv.call("amount", str(sim.call("item_of", good))))
	var off: Array = sim.call("money_mirror_off")
	var resid: float = float(rep.get("max_abs_residual", rep.get("max_err", 0.0)))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or resid > 1e-3 or not off.is_empty():
		return {"ok": false, "why": "the player's purchase of %s at the market: %s, in the bag %.1f kg, residual %.4f, %s" % [good, str(r1.get("why", "")), have,
			resid, str(off.slice(0, 2))]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %d doles, %d hungry, %d homeless" % [cits.size(),
		(sim.get("households") as Array).size(), int(mt.get("meals", 0)), int(mt.get("drinks", 0)), int(mt.get("purchases", 0)),
		int(mt.get("doles", 0)), int(mt.get("hungry", 0)), int(mt.get("homeless", 0))])
	var cap_t := 0.0
	var held_t := 0.0
	for id_c: String in (sim.get("places") as Dictionary):
		cap_t += float(((sim.get("places") as Dictionary)[id_c] as Dictionary).get("cap_kg", 0.0))
		held_t += (sim.call("held", id_c) as Vector2).x
	var mc: Dictionary = sim.get("metrics")
	print("  containers: %d store pieces, %.0f kg of room, %.0f held; %.0f kg that did not fit, %d works hours full, waits: %d porter, %d cart, %d cradle" % [
		int(mc.get("store_pieces_laid", 0)), cap_t, held_t, float(mc.get("over_room", 0.0)), int(mc.get("works_full_hours", 0)),
		int(mc.get("porter_waits", 0)), int(mc.get("cart_waits", 0)), int(mc.get("cradle_waits", 0))])
	var wb: Array = _walk_by.keys()
	wb.sort_custom(func(a: String, b: String) -> bool: return float(_walk_by[a]) > float(_walk_by[b]))
	var wl: Array = []
	for k: String in wb.slice(0, 8):
		wl.append("%s %.1f%%" % [k, 100.0 * float(_walk_by[k]) / maxf(1.0, float(_walk_acc[1]))])
	print("  walking by what for: " + ", ".join(wl))
	print("  goods: %d ships in, %d out, %d porter trips, %d hoist runs (%.0f up, %.0f down), %d cart trips, %.0f made" % [
		int(mt.get("caravan_arrivals", 0)), int(mt.get("caravan_departures", 0)), int(mt.get("porter_trips", 0)), int(mt.get("hoist_runs", 0)),
		float(mt.get("hoist_goods_up", 0.0)), float(mt.get("hoist_goods_down", 0.0)), int(mt.get("cart_trips", 0)), float(mt.get("produced", 0.0))])
	# the registry's lines: what bounded each (RECONCILE "Battered Port on the registry"), and each good's books
	for ln: String in KTownLines.report(mt.get("line_diag", {}), sim.get("short")):
		print("  ", ln)
	print("  refused by the gate: %s" % str(mt.get("gate_refused", [])))
	var bk: Dictionary = sim.get("ledger")
	for g_b: String in bk:
		var rb: Dictionary = bk[g_b]
		if float(rb["made"]) + float(rb["imported"]) + float(rb["consumed"]) + float(rb["opening"]) > 0.01:
			print("  good %s: opened %.0f, made %.1f, imported %.1f, used %.1f, spoiled %.1f, exported %.1f" % [g_b, float(rb["opening"]), float(rb["made"]),
				float(rb["imported"]), float(rb["consumed"]), float(rb["spoiled"]), float(rb["exported"])])
	if _trace_role != "" or _trace_id != "":
		var ids: Array = _trace.keys()
		ids.sort_custom(func(a: Variant, b: Variant) -> bool: return int(_meals[a]) < int(_meals[b]))
		for id: Variant in ids.slice(0, 3):
			var cc: Dictionary = {}
			for c2: Dictionary in cits:
				if c2["id"] == id:
					cc = c2
			print("  trace %s (%s, shift %s, home %s, work %s, %d meals):" % [id, str(cc.get("role", "")), str(cc.get("shift", "")), str(cc.get("home", "")), str(cc.get("work", "")), int(_meals[id])])
			for ln: Variant in (_trace[id] as Array):
				print("    " + str(ln))
	var sk: Array = _stack_by.keys()
	sk.sort_custom(func(x: Variant, y: Variant) -> bool: return int(_stack_by[x]) > int(_stack_by[y]))
	for k2: Variant in sk.slice(0, 8):
		print("  stacked: %d x %s" % [int(_stack_by[k2]), k2])
	var plc: Dictionary = sim.get("places")
	var qid: String = str(sim.get("_quay_id"))
	for h3: Dictionary in (sim.get("hoists") as Array):
		var ft: String = str(h3["foot"])
		var r3: Dictionary = sim.call("find_route", (plc[qid] as Dictionary)["door"], (plc[ft] as Dictionary)["door"], "cove", "cove", float((plc[qid] as Dictionary)["y"]), float((plc[ft] as Dictionary)["y"]))
		print("  quay to %s: walk %.0f min, line %.0f m, route kinds %s" % [ft, float(sim.call("_walk_between", qid, ft)),
			((plc[qid] as Dictionary)["door"] as Vector2).distance_to((plc[ft] as Dictionary)["door"] as Vector2), str(r3["kinds"])])
	print("  tunnel far ends from the cove:%s" % str(mt.get("tunnel_ends", " none")))
	print("  venues passed over full: %d" % int(mt.get("venue_full", 0)))
	print("  cove pieces joined across:%s" % str(mt.get("cove_gaps", " none")))
	print("  posts left open for the walk: %d" % int(mt.get("posts_too_far", 0)))
	var open_n := {"cove": 0, "rim": 0}
	var open_avail := {"cove": 0.0, "rim": 0.0}
	for d: Dictionary in (sim.call("_wants_of", "deliver") as Array):
		open_n[d["tier"]] = int(open_n[d["tier"]]) + 1
		open_avail[d["tier"]] = float(open_avail[d["tier"]]) + maxf(0.0, float(sim.call("_delivery_avail", d)))
	print("  deliveries: %d hand jobs" % int(mt.get("delivery_hand_jobs", 0)))
	var rim_far := 0
	var rim_far_kg := 0.0
	var rim_made_kg := 0.0
	var by_from := {}
	for d2: Dictionary in (sim.call("_wants_of", "deliver") as Array):
		if str(d2["tier"]) != "rim":
			continue
		var av: float = maxf(0.0, float(sim.call("_delivery_avail", d2)))
		if float(d2["pay"]) <= 0.0:
			rim_made_kg += av
		if float(sim.call("_walk_between", str(d2["from"]), str(d2["to"]))) > 60.0:
			rim_far += 1
			rim_far_kg += av
		by_from[d2["from"]] = float(by_from.get(d2["from"], 0.0)) + av
	var tops: Array = by_from.keys()
	tops.sort_custom(func(a2: Variant, b2: Variant) -> bool: return float(by_from[a2]) > float(by_from[b2]))
	var top_s := ""
	for k: Variant in tops.slice(0, 5):
		var pl: Dictionary = (sim.get("places") as Dictionary)[k]
		top_s += " %s(%s, %d hands) %.0f kg;" % [k, str(pl.get("kind", "")), (pl["workers"] as Array).size(), float(by_from[k])]
	var rim_stores := 0
	for pid: String in (sim.get("places") as Dictionary):
		var pp: Dictionary = (sim.get("places") as Dictionary)[pid]
		if bool(pp["store"]) and str(pp["tier"]) == "rim":
			rim_stores += 1
	print("  rim stores: %d" % rim_stores)
	print("  rim deliveries open: %d over an hour's walk (%.0f kg), %.0f kg made goods; most from:%s" % [rim_far, rim_far_kg, rim_made_kg, top_s])
	print("  deliveries: %d orders, %d loads; open cove %d (%.0f kg ready), rim %d (%.0f kg ready)" % [int(mt.get("delivery_orders", 0)),
		int(mt.get("delivery_loads", 0)), int(open_n["cove"]), float(open_avail["cove"]), int(open_n["rim"]), float(open_avail["rim"])])
	var hs: Array = sim.get("hoists")
	var foot_kg := []
	for h: Dictionary in hs:
		var kg := 0.0
		var st: Dictionary = ((sim.get("places") as Dictionary)[h["foot"]] as Dictionary)["stock"]
		for g: String in st:
			kg += float(st[g])
		foot_kg.append("%.0f (claimed %.0f)" % [kg, float(h.get("claimed_feed", 0.0))])
	print("  hoist feet: %d feed jobs, %d picks, %d lowered picks, %d carried back; at the feet %s" % [int(mt.get("hoist_feed_jobs", 0)),
		int(mt.get("hoist_feed_picks", 0)), int(mt.get("hoist_unfeed_picks", 0)), int(mt.get("porter_carried_back", 0)), ", ".join(PackedStringArray(foot_kg))])
	var mv: Dictionary = mt.get("mover", {})
	if not mv.is_empty():
		print("  mover: %d catch-ups (max %.0f m, mean %.0f m), warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]),
			float(mv["catchup_m_mean"]), JSON.stringify(mv["warps"]), ", ".join(PackedStringArray(mv["examples"] as Array))])
