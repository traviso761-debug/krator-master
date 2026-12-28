extends RefCounted
## Longsong's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads the monastery's
## people (oidong/ov_monastery_sim.gd) and goods (oidong/ov_monastery_econ.gd) the way tests/longsong_sim_audit_test.gd
## does (the reference audit), steps the people a minute at a time on the sky's clock as that audit does, and changes
## nothing in the sim. Positions are the page frame's (x, z): the runner reads a plan, not heights.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=longsong --days=2 --no-flora --no-villages --no-shrines
const MSim := preload("res://oidong/ov_monastery_sim.gd")
const Econ := preload("res://oidong/ov_monastery_econ.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
const ARRIVE_M := 3.0          # C6a: at its place and this far from its spot is stuck too (the reference audit's)
const BED_M := 1.5             # C8
const PRESENT_MIN := 16 * 60   # C9: in the monastery this much of the day, or the day's meals are not counted
const SLEEP_ACTS := ["SLEEP", "REST", "REST_W", "REST_C", "LODGE"]
const LED_COLS := ["made", "imported", "exported", "consumed", "spoiled", "used"]

var scene: Node = null
var ms: Node3D = null
var me: Node3D = null
var people_a: Array = []
var viewer := Vector3.ZERO
var _cand := {}            # depot id -> [default point, other points] where its goods change hands (page frame)
var _mode0 := {}           # id -> the mode before this minute
var _stuck := {}           # id -> the reference audit's stuck predicate this minute
var _present := {}         # id -> minutes in the monastery this day
var _away_day := {}        # id -> the day just ended had too few minutes present to count its meals
var _off_bed := 0
var _lived := 0
var _walking := 0


func scene_path() -> String:
	return "res://oidong.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	ms = sc.get("monastery_sim")
	me = sc.get("monastery_econ")
	if ms == null or me == null or not bool((ms.get("metrics") as Dictionary).get("loaded", false)):
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	var m: RefCounted = sc.get("monastery")
	viewer = m.call("to_world", Vector3(0.0, -7.5, 0.0))
	people_a = ms.get("people")
	for p: Dictionary in people_a:
		_mode0[p["id"]] = str(p["mode"])
		_stuck[p["id"]] = false
		_present[p["id"]] = 0
		_away_day[p["id"]] = false
	var deps: Dictionary = me.get("depots")
	var pn: Dictionary = ms.get("place_node")
	var np: PackedVector3Array = ms.get("node_pos")
	for id: String in deps:
		var d: Dictionary = deps[id]
		var mapped: Array = []
		for tbl: Dictionary in [MSim.HALL_STORE, MSim.LAY_MESS]:
			for pl: String in tbl:
				if str(tbl[pl]) == id and pn.has(pl):
					mapped.append(np[int(pn[pl])])
		# the default is where the sim's porters carry a hall's goods (_hall_target): its drawn store, else its place
		var first: Vector3 = d["pos"] if int(d.get("drawn", 0)) > 0 or mapped.is_empty() else mapped[0]
		var pts: Array = [first, d["pos"], d["bay"]]
		pts.append_array(mapped)
		_cand[id] = pts
	return true


func label() -> String:
	return "Longsong"


func walk_m_min() -> float:
	return float(MSim.WALK_M_MIN)


func now() -> float:
	return float(ms.get("now_min"))


static func _v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## the mode as the reference audit reads it: off the kora by the ring, the way in, is a walk like any other
static func _mode(p: Dictionary) -> String:
	var md := str(p["mode"])
	if md == "kora" and p.has("kora_exit"):
		return "walk"
	return md


## a minute on the sky's clock, as oidong.gd steps it each frame (and the reference audit each minute); then what the
## reference audit counts in the minute: presence, walking, stuck, sleepers off a berth
func step(_m: float) -> void:
	var t: int = int(ms.get("now_min")) + 1
	var day: int = int(floor(t / 1440.0))
	var hour: float = fposmod(t / 60.0, 24.0)
	var before := {}
	for p: Dictionary in people_a:
		before[p["id"]] = p["page_pos"]
		_mode0[p["id"]] = str(p["mode"])
	ms.call("step", 60.0, day, hour, viewer)
	_off_bed = 0
	for p2: Dictionary in people_a:
		var id: Variant = p2["id"]
		var md := _mode(p2)
		var pos: Vector3 = p2["page_pos"]
		if md != "away":
			_present[id] = int(_present[id]) + 1
			_lived += 1
			if md == "walk":
				_walking += 1
		var moved: float = pos.distance_to(before[id] as Vector3)
		_stuck[id] = (md == "walk" and moved < 0.5) or (md == "at" and pos.distance_to(p2["target_pos"] as Vector3) > ARRIVE_M)
		if str(p2["activity"]) in SLEEP_ACTS and md == "at" and str(p2["doing"]) in SLEEP_ACTS:
			if not bool(p2["has_bed"]) or pos.distance_to(p2["bed_pos"] as Vector3) > BED_M:
				_off_bed += 1
	if t % 1440 == 0:
		for p3: Dictionary in people_a:
			_away_day[p3["id"]] = int(_present[p3["id"]]) < PRESENT_MIN
			_present[p3["id"]] = 0


## H1, H2: how oidong.gd drives the layers, read as the reference audit reads them
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://oidong.gd")
	if src.find("monastery_sim.call(\"step\", dt, 0,") >= 0:
		off.call("H1 day fixed", "oidong.gd steps the people with day 0 always: the roles' weeks (the festival days) never come")
	var sf: Variant = me.get("staff_fn")
	if src.find("monastery_econ.call(\"step\", dt)") >= 0 or not (sf is Callable) or not (sf as Callable).is_valid():
		off.call("H2 two clocks", "the economy runs on its own clock, not the people's minute")


func people() -> Array:
	return people_a


## the econ's works a person counts at now (ov_monastery_sim.gd _count_staff), or ""
func _works_at(p: Dictionary) -> String:
	if str(p["mode"]) != "at":
		return ""
	for dep: String in MSim.STAFF:
		var s: Array = MSim.STAFF[dep]
		if str(p["place_id"]) in (s[0] as Array) and str(p["doing"]) in (s[1] as Array):
			return dep
	return ""


## C1: the away are in the valley, and the minute back from it is no jump; a rider goes at its cart's pace and a wheel
## keeper round the wheel at its turn. C6a: the reference audit's stuck (on its way and not moving, or at its place and
## off its spot) is shown as "walking"
func person(p: Dictionary) -> Dictionary:
	var md := _mode(p)
	var mm := 0.0
	if md == "ride":
		mm = float(Econ.CART_SPEED_M_MIN)
	elif md == "wheel":
		mm = MSim.WHEEL_R * 2.1
	return {"id": str(p["id"]), "role": str(p["role"]), "pos": _v2(p["page_pos"] as Vector3),
		"act": "%s at %s, %s" % [str(p.get("doing", "?")), str(p["place_id"]), md],
		"skip": md == "away" or str(_mode0[p["id"]]) == "away", "walking": bool(_stuck[p["id"]]), "m_min": mm,
		"work_place": _works_at(p), "meals": int(p["meals"]), "drinks": -1, "away_day": bool(_away_day[p["id"]])}


## the reference audit's C6a bound (an hour); the runner keeps its own floor
func stuck_bound() -> float:
	return 60.0


func route_failures() -> int:
	return int((ms.get("metrics") as Dictionary).get("path_fail", 0))


func off_bed() -> int:
	return _off_bed


## C8: a home houses no more than its berths: the residents past them
func homeless() -> int:
	var berths := {}
	for b: Array in (ms.get("beds") as Array):
		berths[str(b[6])] = int(berths.get(str(b[6]), 0)) + 1
	var residents := {}
	for p: Dictionary in people_a:
		if str(p["home"]) != "away":
			residents[str(p["home"])] = int(residents.get(str(p["home"]), 0)) + 1
	var n := 0
	for h: Variant in residents:
		n += maxi(0, int(residents[h]) - int(berths.get(h, 0)))
	return n


func walk_share() -> float:
	return float(_walking) / maxf(1.0, float(_lived))


## every holder: a depot's stock where its goods change hands now (the point nearest a porter or cart bound to it, else
## where the porters bring a hall's goods), a cart's cargo where it stands, a person's load where it walks
func holders() -> Variant:
	var actors := {}
	var carts: Array = me.get("carts")
	for p: Dictionary in people_a:
		var pt: Dictionary = p["port"]
		if not pt.is_empty():
			for k: String in [str(pt.get("src", "")), str(pt.get("dst", ""))]:
				if not actors.has(k):
					actors[k] = []
				(actors[k] as Array).append(p["page_pos"])
	for ct: Dictionary in carts:
		for k2: String in [str(ct.get("src", "")), str(ct.get("dst", "")), str(ct.get("at_place", ""))]:
			if not actors.has(k2):
				actors[k2] = []
			(actors[k2] as Array).append(ct["pos"])
	var out := {}
	var deps: Dictionary = me.get("depots")
	for id: String in deps:
		var stk: Dictionary = (deps[id] as Dictionary)["stock"]
		var g_out := {}
		for g: String in stk:
			if float(stk[g]) > EPS:
				g_out[g] = float(stk[g])
		var pts: Array = _cand[id]
		var at: Vector3 = pts[0]
		# (its goods change hands at its own store as well as where the nearest porter is bound: one sets a load down there
		# while the next is still on the way to its other door)
		var more := [_v2(d_pos(id))]
		if actors.has(id):
			var best := INF
			for c: Vector3 in pts:
				for a: Vector3 in (actors[id] as Array):
					if c.distance_to(a) < best:
						best = c.distance_to(a)
						at = c
		out["depot:" + id] = [_v2(at), g_out, more]
	for ct2: Dictionary in carts:
		out["cart:" + str(ct2["id"])] = [_v2(ct2["pos"] as Vector3), (ct2["cargo"] as Dictionary).duplicate()]
	for p2: Dictionary in people_a:
		var cg: Dictionary = p2["cargo"]
		for g2: String in cg:
			if float(cg[g2]) > EPS:
				out["cit:" + str(p2["id"])] = [_v2(p2["page_pos"] as Vector3), cg.duplicate()]
				break
	return out


func d_pos(id: String) -> Vector3:
	return ((me.get("depots") as Dictionary)[id] as Dictionary)["pos"]


## the econ's books are kept flow by good (ledger[flow][good]): the runner reads them good by flow
func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = me.get("ledger")
	for col: String in LED_COLS:
		var by_g: Dictionary = L.get(col, {})
		for g: String in by_g:
			if not out.has(g):
				out[g] = {}
			out[g][col] = float(by_g[g])
	return out


## I1 as the reference audit reads it (the goods' books); its money is read at the end (M1, kmoney.check)
func ledger_report() -> Variant:
	var rep: Dictionary = me.call("get_ledger_report")
	return {"max_abs_residual": float(rep["max_residual"]), "money_residual": null}


func holdings() -> Variant:
	return me.call("get_total_holdings")


func spoiled() -> float:
	var s := 0.0
	var sp: Dictionary = (me.get("ledger") as Dictionary)["spoiled"]
	for g: Variant in sp:
		s += float(sp[g])
	return s


## I4: each depot's goods in its containers (cap 0: none drawn)
func stores() -> Variant:
	var out: Array = []
	var deps: Dictionary = me.get("depots")
	for id: String in deps:
		var d: Dictionary = deps[id]
		var h: Vector2 = me.call("held", id)
		var ck := float(d.get("cap_kg", 0.0))
		out.append({"id": id, "kg": h.x, "m3": h.y, "cap_kg": ck if ck > 0.0 else -1.0, "cap_m3": float(d.get("cap_m3", 0.0)) if ck > 0.0 else -1.0})
	return out


## I5: each cart's bed by mass, and by volume as a second line (the reference audit reads both)
func carriers() -> Variant:
	var out: Array = []
	for ct: Dictionary in (me.get("carts") as Array):
		var kg := 0.0
		var m3 := 0.0
		for g: Variant in (ct["cargo"] as Dictionary):
			kg += float(ct["cargo"][g])
			m3 += float(ct["cargo"][g]) / float(Econ.KG_M3[g])
		if not ct.has("cap_kg"):
			out.append({"id": str(ct["id"]), "kg": kg, "cap_kg": -1.0})
			continue
		out.append({"id": str(ct["id"]), "kg": kg, "cap_kg": float(ct["cap_kg"])})
		out.append({"id": "%s's bed by volume (m3, not kg)" % str(ct["id"]), "kg": m3, "cap_kg": float(ct["cap_m3"])})
	return out


func assumed() -> Array:
	return []


## C10 as the reference audit reads it: each place's seats (KSeats audit), each sitter's seat its own, nobody eating
## standing at the refectory's tables
func seat_audit() -> Variant:
	var out: Array = []
	var t: int = int(ms.get("now_min"))
	var seats: Dictionary = ms.get("place_seats")
	for pid: String in seats:
		for line: Variant in ((seats[pid] as RefCounted).call("audit") as Array):
			out.append("%s: %s" % [pid, str(line)])
	for p: Dictionary in people_a:
		var sid := str(p["seat"])
		if sid != "" and seats.has(str(p["seat_pid"])):
			if str((seats[str(p["seat_pid"])] as RefCounted).call("seat_of", str(p["id"]))) != sid:
				out.append("%s thinks it holds %s, which is not its" % [p["id"], sid])
		if str(p["mode"]) == "at" and str(p["place_id"]) == "refectory" and seats.has("refectory") and str(p["doing"]) in ["EAT", "MEAL"] and int(p["meal_until"]) > t and sid == "":
			out.append("%s eats standing at %s at minute %d" % [p["id"], p["place_id"], t])
	return out


## C11 as the reference audit reads it: the spots (to 10 cm) where more than two stand at a place, unseated
func stacked() -> int:
	var stood := {}
	for p: Dictionary in people_a:
		if str(p["mode"]) != "at" or str(p["seat"]) != "" or str(p["goal_kind"]) != "place":
			continue
		var pos: Vector3 = p["page_pos"]
		var k := "%d|%d|%d" % [int(round(pos.x * 10.0)), int(round(pos.y * 10.0)), int(round(pos.z * 10.0))]
		stood[k] = int(stood.get(k, 0)) + 1
	var n := 0
	for k2: String in stood:
		if int(stood[k2]) > 2:
			n += 1
	return n


## those eating (fed this minute or the last), working, farming, trading or at prayer at their place now
func users() -> Array:
	var out: Array = []
	var t: int = int(ms.get("now_min"))
	for p: Dictionary in people_a:
		if str(p["mode"]) != "at":
			continue
		var doing := str(p["doing"])
		if t - int(p["fed_min"]) <= 1 or doing in MSim.WORK_ACTS or doing == "PRAY" or _works_at(p) != "":
			out.append(_v2(p["page_pos"] as Vector3))
	return out


## C7: each works with a crew (Econ.CREW) has someone at work there each day
func worked_places() -> Array:
	return Econ.CREW.keys()


func kmoney() -> Variant:
	return me.get("kmoney")


## T1 as the reference audit does it: the player buys two kilos of tsampa at the market through KTrade
func trade_once() -> Variant:
	var km: RefCounted = me.get("kmoney")
	if km == null:
		return null
	var shop: Dictionary = me.call("shop_record")
	var inv: RefCounted = me.call("get_player_inv")
	var good := "tsampa"
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		me.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = me.call("get_ledger_report")
	var have: float = float(inv.call("amount", "longsong_" + good))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_residual"]) > 1e-3:
		return {"ok": false, "why": "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), have, float(rep["max_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = ms.get("metrics")
	print("  people: %d housed on %d berths, %d live in the valley; %d meals (%d short); %d porter trips; %.2f Talents wages; %d paths (%d failed); %d skips" % [
		people_a.size() - int(mt["housed_out"]), int(mt["beds_total"]), int(mt["housed_out"]), int(mt["meals"]), int(mt["meals_short"]),
		int(mt["porter_trips"]), float(mt["wages_paid_t"]), int(mt["paths"]), int(mt["path_fail"]), int(mt["skips"])])
	var emt: Dictionary = me.get("metrics")
	print("  goods: %.0f meals served, %d caravan trades (%.0f kg unlanded), treasury %.2f T" % [float(emt["meals_served"]),
		int(emt["caravan_trades"]), float(emt.get("caravan_unlanded_kg", 0.0)), float((me.get("money") as Dictionary)["treasury"])])
