extends SceneTree
## Longsong's sim audit, headless: Skywatch's audit rules (godot/skywatch/AUDIT-PLAN.md, tests/skywatch_sim_audit_test.gd)
## read on Longsong's own sim (oidong/ov_monastery_sim.gd: its people, on the one clock; oidong/ov_monastery_econ.gd: its
## goods, stores, carts and caravans, driven by the people's minute). The rule names are Skywatch's, so the two read side
## by side.
##   godot --headless --path godot --script res://tests/longsong_sim_audit_test.gd '--' --no-flora --no-villages --no-shrines --days=2
## The audit steps the people a sim minute at a time on the sky's clock (as oidong.gd does each frame) and only reads.

const Econ := preload("res://oidong/ov_monastery_econ.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const TELEPORT_M := 72.0 + 31.0                        # C1: a minute's walk (it was 72 m; at the drawn pace 3.25) and some
const WALK_SHARE_MAX := 0.15                           # C6b: the house's time on the way, at most
const ARRIVE_M := 3.0                                  # C6a
const STUCK_MIN := 60                                  # C6a: an hour on the way without moving, or set down that far from its spot
                                                       # (at the drawn pace an honest walk across the house takes over an hour:
                                                       # C6b and the walk lengths count those)
const BED_M := 1.5                                     # C8: asleep this near its berth
const MEALS_DAY := 2                                   # C9
const PRESENT_MIN := 16 * 60                           # C9: in the monastery this much of the day
const HAND_M := 12.0                                   # I2: a carrier's hand-over at the store it hands to or from
const RESIDUAL := 1e-3                                 # I1
const SLEEP_ACTS := ["SLEEP", "REST", "REST_W", "REST_C", "LODGE"]

var scene: Node3D = null
var ms: Node3D = null
var me: Node3D = null
var frame := 0
var days := 2
var viewer := Vector3.ZERO
var found: Dictionary = {}      # rule -> {n, lines: []}
var made_seen: Dictionary = {}
var fails := 0


func _off(rule: String, line: String, n: int = 1) -> void:
	if not found.has(rule):
		found[rule] = {"n": 0, "lines": []}
	found[rule]["n"] = int(found[rule]["n"]) + n
	if (found[rule]["lines"] as Array).size() < 6 and line != "":
		(found[rule]["lines"] as Array).append(line)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--days="):
			days = int(a.substr(7))
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 10:
		return false
	ms = scene.get("monastery_sim")
	me = scene.get("monastery_econ")
	if ms == null or me == null:
		print("FAIL  the monastery's sim or economy did not load")
		quit(1)
		return true
	_host_checks()
	scene.set_process(false)
	scene.set_physics_process(false)
	var m: RefCounted = scene.get("monastery")
	viewer = m.call("to_world", Vector3(0.0, -7.5, 0.0))
	var t0 := Time.get_ticks_msec()
	_run()
	print("  (ran %d sim days in %.1f s)" % [days, float(Time.get_ticks_msec() - t0) / 1000.0])
	_report()
	return true


## H: how the host drives the layers (oidong.gd _process)
func _host_checks() -> void:
	var src := FileAccess.get_file_as_string("res://oidong.gd")
	if src.find("monastery_sim.call(\"step\", dt, 0,") >= 0:
		_off("H1 day fixed", "oidong.gd steps the people with day 0 always: the roles' weeks (the festival days) never come")
	var sf: Variant = me.get("staff_fn")
	if src.find("monastery_econ.call(\"step\", dt)") >= 0 or not (sf is Callable) or not (sf as Callable).is_valid():
		_off("H2 two clocks", "the economy runs on its own clock, not the people's minute")


func _run() -> void:
	var people: Array = ms.get("people")
	var n := people.size()
	var t0: int = int(ms.get("now_min"))
	var prev_pos: Array = []
	var prev_mode: Array = []
	var far_since: Array = []
	var meals0: Array = []
	var present: Array = []
	var lived := 0
	var walking := 0
	var walk_day := {}      # day -> [minutes walked, minutes lived]
	var walk_by := {}
	var walk_role := {}
	var lived_role := {}
	var walk_rl := {}
	var run_len: Array = []
	var run_doing: Array = []
	var runs: Array = []   # [minutes, doing] of each walk that ended
	var port_state: Array = []
	for p: Dictionary in people:
		prev_pos.append(p["page_pos"])
		prev_mode.append(str(p["mode"]))
		far_since.append(-1)
		meals0.append(int(p["meals"]))
		present.append(0)
		run_len.append(0)
		run_doing.append("")
		port_state.append(str((p["port"] as Dictionary).get("state", "")))
	var stock_start: Dictionary = me.call("get_total_holdings")
	var stock_peak: Dictionary = stock_start.duplicate()
	var teleports := 0
	var tele_people: Dictionary = {}
	var off_bed: Dictionary = {}
	var meals_prev := int((ms.get("metrics") as Dictionary)["meals"])
	var used_prev := float((me.get("ledger") as Dictionary)["used"]["tsampa"])
	var staffed_day: Dictionary = {}
	var stuck_rec: Dictionary = {}
	for k: int in range(days * 1440):
		var t: int = t0 + k + 1
		var day: int = int(floor(t / 1440.0))
		var hour: float = fposmod(t / 60.0, 24.0)
		ms.call("step", 60.0, day, hour, viewer)
		for i: int in range(n):
			var p: Dictionary = people[i]
			var md := str(p["mode"])
			var pos: Vector3 = p["page_pos"]
			if md != "away":
				present[i] = int(present[i]) + 1
				lived += 1
				if not walk_day.has(day):
					walk_day[day] = [0, 0]
				walk_day[day][1] = int(walk_day[day][1]) + 1
				# (off the kora by the ring, the way in: a walk like any other)
				if md == "kora" and p.has("kora_exit"):
					md = "walk"
				if md == "walk":
					run_len[i] = int(run_len[i]) + 1
					run_doing[i] = str(p.get("doing", "?"))
				elif int(run_len[i]) > 0:
					runs.append([int(run_len[i]), str(run_doing[i])])
					run_len[i] = 0
				if md == "walk":
					walking += 1
					walk_day[day][0] = int(walk_day[day][0]) + 1
					walk_by[str(p.get("doing", "?"))] = int(walk_by.get(str(p.get("doing", "?")), 0)) + 1
					var rk := "%s %s" % [str(p["base_role"]), str(p.get("doing", "?"))]
					walk_role[rk] = int(walk_role.get(rk, 0)) + 1
				if md != "away":
					lived_role[str(p["base_role"])] = int(lived_role.get(str(p["base_role"]), 0)) + 1
				if md == "walk":
					walk_rl[str(p["base_role"])] = int(walk_rl.get(str(p["base_role"]), 0)) + 1
			# C1: a person moves at most a minute's walk (or its cart's drive); the away are in the valley
			if md != "away" and str(prev_mode[i]) != "away":
				var d: float = pos.distance_to(prev_pos[i] as Vector3)
				if d > TELEPORT_M:
					teleports += 1
					tele_people[i] = true
					if teleports <= 4:
						_off("C1 teleport", "%s (%s, %s) moved %.0f m in a minute at day %d %02d:%02d" % [p["id"], p["role"], md, d, day, int(hour), t % 60], 0)
			var moved: float = pos.distance_to(prev_pos[i] as Vector3)
			prev_pos[i] = pos
			prev_mode[i] = md
			# C6a: on its way an hour without moving, or at its place an hour and not at its spot
			if md == "walk" and moved < 0.5 or md == "at" and pos.distance_to(p["target_pos"] as Vector3) > ARRIVE_M:
				if int(far_since[i]) < 0:
					far_since[i] = t
				elif t - int(far_since[i]) > STUCK_MIN and not stuck_rec.has(i):
					stuck_rec[i] = "%s (%s): %.0f m from %s (%s, %s), still for an hour, day %d %02d:00" % [p["id"], p["role"], pos.distance_to(p["target_pos"] as Vector3), p["place_id"], p["doing"], md, day, int(hour)]
			else:
				far_since[i] = -1
			# C8: asleep only on its berth
			if str(p["activity"]) in SLEEP_ACTS and md == "at" and str(p["doing"]) in SLEEP_ACTS:
				if not bool(p["has_bed"]) or pos.distance_to(p["bed_pos"] as Vector3) > BED_M:
					if not off_bed.has(i):
						off_bed[i] = "%s (%s) asleep %.1f m from a berth at day %d %02d:00" % [p["id"], p["role"], pos.distance_to(p["bed_pos"] as Vector3) if bool(p["has_bed"]) else -1.0, day, int(hour)]
			# I2: a porter hands over at a store
			var ps := str((p["port"] as Dictionary).get("state", ""))
			if ps != str(port_state[i]):
				if str(port_state[i]) != "":
					_check_hand(p, str(port_state[i]))
				port_state[i] = ps
		_goods_minute(day, hour, t)
		# I3: every meal's tsampa eaten by an eater (the meals counted this minute, a meal's tsampa each)
		var meals_now := int((ms.get("metrics") as Dictionary)["meals"])
		var used_now := float((me.get("ledger") as Dictionary)["used"]["tsampa"])
		if absf((used_now - used_prev) - float(meals_now - meals_prev) * float(Econ.MEAL["tsampa"])) > 1e-6:
			_off("I3 used remote", "%.2f kg tsampa used, %d meals eaten at day %d %02d:%02d" % [used_now - used_prev, meals_now - meals_prev, day, int(hour), t % 60])
		meals_prev = meals_now
		used_prev = used_now
		# C7: each works with a crew has someone at work there each day
		for dep: Variant in Econ.CREW:
			if float(ms.call("staff_at", str(dep))) > 0.0:
				staffed_day["%d|%s" % [day, dep]] = true
		if t % 10 == 0:
			_seat_checks(people, t)
			_cart_checks(t)
		if t % 60 == 0:
			var hold: Dictionary = me.call("get_total_holdings")
			for g3: Variant in hold:
				stock_peak[g3] = maxf(float(stock_peak.get(g3, 0.0)), float(hold[g3]))
		if t % 1440 == 0:
			for i2: int in range(n):
				var p2: Dictionary = people[i2]
				var e: int = int(p2["meals"]) - int(meals0[i2])
				if int(present[i2]) >= PRESENT_MIN and e < MEALS_DAY:
					_off("C9 meals", "%s (%s) ate %d times on day %d" % [p2["id"], p2["role"], e, day - 1])
				meals0[i2] = int(p2["meals"])
				present[i2] = 0
			for dep2: Variant in Econ.CREW:
				if not staffed_day.has("%d|%s" % [day - 1, dep2]) and _timetabled(str(dep2), day - 1):
					_off("C7 work", "nobody worked at %s on day %d" % [dep2, day - 1])
	if teleports > 0:
		found["C1 teleport"]["n"] = teleports
		(found["C1 teleport"]["lines"] as Array).push_front("%d jumps by %d of %d people" % [teleports, tele_people.size(), n])
	for sr: Variant in stuck_rec:
		_off("C6a stuck walking", str(stuck_rec[sr]))
	# C6b: at the drawn walking pace (the owner, 2026-12-12) the plan keeps the house's walks short
	var ws: float = float(walking) / maxf(1.0, float(lived))
	var rl: Array = []
	for r_v: Variant in runs:
		rl.append(int((r_v as Array)[0]))
	rl.sort()
	if not rl.is_empty():
		print("  walks: %d ended; minutes p50 %d, p90 %d, max %d; %d still walking at the end" % [rl.size(), rl[rl.size() / 2], rl[int(rl.size() * 0.9)], rl[rl.size() - 1], _count_pos(run_len)])
		var by := {}
		for r_v: Variant in runs:
			var k := str((r_v as Array)[1])
			if not by.has(k):
				by[k] = []
			(by[k] as Array).append(int((r_v as Array)[0]))
		var bl := "  walk minutes by purpose (count, p50, p90):"
		for k: Variant in by:
			var a: Array = by[k]
			a.sort()
			if a.size() >= 50:
				bl += " %s %d/%d/%d" % [k, a.size(), a[a.size() / 2], a[int(a.size() * 0.9)]]
		print(bl)
	var wd := PackedStringArray()
	for d_w: int in walk_day:
		wd.append("day %d %.1f%%" % [d_w, 100.0 * float(walk_day[d_w][0]) / maxf(1.0, float(walk_day[d_w][1]))])
	print("  walking by day: %s" % ", ".join(wd))
	print("  walking: %.1f%% of the house's time on the way (%.2f m a game minute)" % [ws * 100.0, float(ms.get("WALK_M_MIN"))])
	var wl: Array = []
	for k: Variant in walk_by:
		wl.append([int(walk_by[k]), str(k)])
	wl.sort()
	wl.reverse()
	var wline := "  walking by purpose:"
	for e: Variant in wl.slice(0, 10):
		wline += " %s %.0f%%" % [(e as Array)[1], 100.0 * float((e as Array)[0]) / maxf(1.0, float(walking))]
	print(wline)
	var rl2: Array = []
	for k: Variant in walk_role:
		rl2.append([int(walk_role[k]), str(k)])
	rl2.sort()
	rl2.reverse()
	var rline := "  walking by role and purpose (share of all walking):"
	for e: Variant in rl2.slice(0, 12):
		rline += " %s %.0f%%" % [(e as Array)[1], 100.0 * float((e as Array)[0]) / maxf(1.0, float(walking))]
	print(rline)
	var sline := "  each role's own walking share:"
	for k: Variant in lived_role:
		sline += " %s %.0f%%" % [k, 100.0 * float(walk_rl.get(k, 0)) / maxf(1.0, float(lived_role[k]))]
	print(sline)
	if ws > WALK_SHARE_MAX:
		_off("C6b walking share", "%.1f%% of the house's time is spent walking (at most %.0f%%)" % [ws * 100.0, WALK_SHARE_MAX * 100.0])
	for ob: Variant in off_bed:
		_off("C8 off bed", str(off_bed[ob]))
	# C8: a home houses no more than its berths
	var berths: Dictionary = {}
	for b: Array in (ms.get("beds") as Array):
		berths[str(b[6])] = int(berths.get(str(b[6]), 0)) + 1
	var residents: Dictionary = {}
	for p4: Dictionary in people:
		if str(p4["home"]) != "away":
			residents[str(p4["home"])] = int(residents.get(str(p4["home"]), 0)) + 1
	for h: Variant in residents:
		if int(residents[h]) > int(berths.get(h, 0)):
			_off("C8 housed past beds", "%s: %d residents, %d berths" % [h, int(residents[h]), int(berths.get(h, 0))])
	var grew: Array = []
	for g4: Variant in stock_start:
		if float(stock_peak[g4]) > 3.0 * maxf(float(stock_start[g4]), 10.0):
			grew.append("%s %.0f to %.0f kg" % [g4, float(stock_start[g4]), float(stock_peak[g4])])
	if not grew.is_empty():
		_off("G1 ungoverned", "stocks piling up: " + ", ".join(grew), grew.size())
	var spoiled := 0.0
	var led_end: Dictionary = me.get("ledger")
	for g5: Variant in led_end["spoiled"]:
		spoiled += float(led_end["spoiled"][g5])
	if spoiled == 0.0:
		_off("S1 no spoilage", "nothing spoiled in %d days" % days)
	var km: RefCounted = me.get("kmoney")
	# T1: the player buys at the market (the trade screen's rules) and sells back: the goods' books and the money close
	var shop: Dictionary = me.call("shop_record")
	var inv: RefCounted = me.call("get_player_inv")
	var good := "tsampa"
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		me.call("book_player_trade", "buy", good, 2)
	var rep_t: Dictionary = me.call("get_ledger_report")
	if not bool(r1["ok"]) or float(inv.call("amount", "longsong_" + good)) < 2.0 - 1e-6 or float(rep_t["max_residual"]) > RESIDUAL:
		_off("T1 trade", "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), float(inv.call("amount", "longsong_" + good)), float(rep_t["max_residual"])])
	var bad: Array = km.call("check")
	if not bad.is_empty():
		_off("M1 money books", "the accounts' books do not close: %s" % str(bad.slice(0, 3)), bad.size())
	var mt: Dictionary = ms.get("metrics")
	print("  people: %d housed on %d berths, %d live in the valley; %d meals (%d short); %d porter trips; %.2f Talents wages; %d paths (%d failed); %d skips" % [
		n - int(mt["housed_out"]), int(mt["beds_total"]), int(mt["housed_out"]), int(mt["meals"]), int(mt["meals_short"]), int(mt["porter_trips"]),
		float(mt["wages_paid_t"]), int(mt["paths"]), int(mt["path_fail"]), int(mt["skips"])])
	print("  short meals by why: %s" % str(mt.get("short_at", {})))
	print("  short meals by day: %s" % str(mt.get("short_day", {})))
	var food := PackedStringArray()
	for dep_f: String in (me.get("depots") as Dictionary):
		var stk_f: Dictionary = ((me.get("depots") as Dictionary)[dep_f] as Dictionary)["stock"]
		if float(stk_f.get("tsampa", 0.0)) + float(stk_f.get("butter_tea", 0.0)) > 0.5:
			food.append("%s %.0f+%.0f" % [dep_f, float(stk_f.get("tsampa", 0.0)), float(stk_f.get("butter_tea", 0.0))])
	print("  tsampa+butter tea by store at the end: %s" % ", ".join(food))
	var emt: Dictionary = me.get("metrics")
	print("  goods: %.0f meals served, %d caravan trades (%.0f kg unlanded), treasury %.2f T" % [float(emt["meals_served"]), int(emt["caravan_trades"]),
		float(emt.get("caravan_unlanded_kg", 0.0)), float((me.get("money") as Dictionary)["treasury"])])
	for ln: String in KTownLines.report(emt["line_diag"], me.get("works_short")):
		print("  ", ln)
	print("  refused by the gate: %s" % str(emt.get("gate_refused", [])))
	var hold2: Dictionary = me.call("get_total_holdings")
	var parts: Array = []
	for g6: Variant in hold2:
		parts.append("%s %.0f>%.0f" % [g6, float(stock_start[g6]), float(hold2[g6])])
	print("  stocks (kg, start>end): " + ", ".join(parts))


func _check_hand(p: Dictionary, was: String) -> void:
	var deps: Dictionary = me.get("depots")
	var pos: Vector3 = p["page_pos"]
	# the hand-over stands at a store: a bay in the ward, or a hall's door on the rock
	var near := INF
	for dep: Variant in deps:
		near = minf(near, pos.distance_to((deps[dep] as Dictionary)["bay"] as Vector3))
		near = minf(near, pos.distance_to((deps[dep] as Dictionary)["pos"] as Vector3))
	var pn: Dictionary = ms.get("place_node")
	var np: PackedVector3Array = ms.get("node_pos")
	for pl: String in ["refectory", "assembly"]:
		near = minf(near, pos.distance_to(np[int(pn[pl])]))
	if near > HAND_M:
		_off("I2 teleport", "%s handed over (%s) %.0f m from any store" % [p["id"], was, near])


func _goods_minute(day: int, hour: float, t: int) -> void:
	var rep: Dictionary = me.call("get_ledger_report")
	if float(rep["max_residual"]) > RESIDUAL:
		_off("I1 lost", "residual %.4f at day %d %02d:%02d" % [float(rep["max_residual"]), day, int(hour), t % 60])
	var deps: Dictionary = me.get("depots")
	if t % 10 == 0:
		for id: Variant in deps:
			var d: Dictionary = deps[id]
			var h: Vector2 = me.call("held", str(id))
			if h.x > 1e-6 and float(d.get("cap_kg", 0.0)) <= 0.0:
				_off("I4 no containers", "%s holds %.0f kg with no containers" % [id, h.x])
			elif h.x > float(d.get("cap_kg", 0.0)) + 1e-3 or h.y > float(d.get("cap_m3", 0.0)) + 1e-5:
				_off("I4 over containers", "%s holds %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at day %d %02d:%02d" % [id, h.x, h.y, float(d["cap_kg"]), float(d["cap_m3"]), day, int(hour), t % 60])
	for ct: Dictionary in (me.get("carts") as Array):
		if not ct.has("cap_kg"):
			_off("I5 no mass limit", "%s has no kg limit" % ct["id"])
			continue
		var kg := 0.0
		var m3 := 0.0
		for g: Variant in (ct["cargo"] as Dictionary):
			kg += float(ct["cargo"][g])
			m3 += float(ct["cargo"][g]) / float(Econ.KG_M3[g])
		if kg > float(ct["cap_kg"]) + 1e-6 or m3 > float(ct["cap_m3"]) + 1e-6:
			_off("I5 cart over", "%s carries %.0f kg / %.2f m3 of %.0f / %.2f" % [ct["id"], kg, m3, float(ct["cap_kg"]), float(ct["cap_m3"])])
		var st := str(ct["state"])
		var was := str(ct.get("_audit_st", st))
		if st != was:
			var at_id := ""
			if was == "to_pickup":
				at_id = str(ct["src"])
			elif was == "to_deliver" or was == "to_return":
				at_id = str(ct["at_place"])
			if at_id != "" and deps.has(at_id):
				var gap: float = (ct["pos"] as Vector3).distance_to((deps[at_id] as Dictionary)["bay"] as Vector3)
				if gap > HAND_M:
					_off("I2 teleport", "%s loaded or unloaded at %s from %.0f m" % [ct["id"], at_id, gap])
			# a cart drives only with its carter aboard
			if was.begins_with("idle") and st == "to_pickup" and not bool(ms.call("carter_with", int(ct["idx"]))):
				_off("C2 cart hop", "%s set off with no carter" % ct["id"])
		ct["_audit_st"] = st
	# I7: a works makes goods only with its crew at work
	if t % 5 == 0:
		var made: Dictionary = me.get("ledger")["made"]
		var crew := {}
		for dep: Variant in Econ.CREW:
			var dd: Dictionary = deps[dep]
			var outs: Array = []
			for r: Variant in (dd.get("lines", []) as Array):
				outs.append_array((((r as Dictionary)["rc"] as Dictionary)["out"] as Dictionary).keys())
			for og: Variant in outs:
				crew[og] = float(crew.get(og, 0.0)) + float(ms.call("staff_at", str(dep)))
		for g2: Variant in crew:
			# (less what came out of its hold: books dry and fruit dries with nobody by)
			var worked := float(made[g2]) - float((me.get("metrics")["held_out"] as Dictionary).get(g2, 0.0))
			var was_m := float(made_seen.get(g2, worked))
			if worked > was_m + 1e-6 and float(crew[g2]) <= 0.0:
				_off("I7 conjured", "%s made at day %d %02d:%02d with nobody at its works" % [g2, day, int(hour), t % 60])
			made_seen[g2] = worked


## C10: each seat has one sitter, each sitter's seat is its own (krator/kseats.gd audit), nobody eats standing where
## the tables have seats; C11: no more than two people stood on one spot
func _seat_checks(people: Array, t: int) -> void:
	var seats: Dictionary = ms.get("place_seats")
	for pid: String in seats:
		for line: Variant in ((seats[pid] as RefCounted).call("audit") as Array):
			_off("C10 seats", "%s: %s" % [pid, str(line)])
	var stood := {}
	for p: Dictionary in people:
		var sid := str(p["seat"])
		if sid != "":
			var S: RefCounted = seats[str(p["seat_pid"])]
			if str(S.call("seat_of", str(p["id"]))) != sid:
				_off("C10 seats", "%s thinks it holds %s, which is not its" % [p["id"], sid])
		if str(p["mode"]) != "at":
			continue
		# (the refectory's meals are eaten at its tables; a tea house's may be taken standing at a stall)
		if str(p["place_id"]) == "refectory" and seats.has("refectory") and str(p["doing"]) in ["EAT", "MEAL"] and int(p["meal_until"]) > t and sid == "":
			_off("C10 seats", "%s eats standing at %s at minute %d" % [p["id"], p["place_id"], t])
		if sid == "" and str(p["goal_kind"]) == "place":
			var pos: Vector3 = p["page_pos"]
			var k := "%d|%d|%d" % [int(round(pos.x * 10.0)), int(round(pos.y * 10.0)), int(round(pos.z * 10.0))]
			stood[k] = int(stood.get(k, 0)) + 1
	for k2: String in stood:
		if int(stood[k2]) > 2:
			_off("C11 stacked", "%d people stand on one spot (%s) at minute %d" % [int(stood[k2]), k2, t])


## C12: no cart inside a building (they drove a straight line through a midpoint until 2026-12-11; now the ward's open
## ground; the audit reads it every ten minutes)
func _cart_checks(t: int) -> void:
	var mon: RefCounted = ms.get("monastery")
	for ct_v: Variant in (me.get("carts") as Array):
		var ct: Dictionary = ct_v
		if not (str(ct["state"]) in ["to_pickup", "to_deliver", "to_wait", "to_return"]):
			continue
		var pos: Vector3 = ct["pos"]
		var r: Dictionary = mon.call("room_at", mon.call("to_world", pos + Vector3(0.0, 0.6, 0.0)), 0.0)
		if not r.is_empty():
			_off("C12 cart indoors", "cart %d (%s) in %s at (%.1f, %.1f, %.1f), minute %d" % [int(ct["idx"]), str(ct["state"]), str(r["id"]), pos.x, pos.y, pos.z, t])


## anyone's timetable has this works' work on that day (on the feast nobody is sent to the fields)
func _timetabled(dep: String, d: int) -> bool:
	var staff: Dictionary = (ms.get_script() as Script).get_script_constant_map()["STAFF"]
	var acts: Array = (staff[dep] as Array)[1]
	for p: Dictionary in (ms.get("people") as Array):
		for h in range(24):
			if str(ms.call("_sched_act", p, d, h)) in acts:
				return true
	return false


func _report() -> void:
	print("==== Longsong sim audit: %d days, %d people ====" % [days, (ms.get("people") as Array).size()])
	var rules := ["H1 day fixed", "H2 two clocks", "C1 teleport", "C2 cart hop", "C6a stuck walking", "C6b walking share", "C7 work", "C8 off bed",
		"C8 housed past beds", "C9 meals", "I1 lost", "I2 teleport", "I3 used remote", "I4 over containers", "I4 no containers",
		"I5 cart over", "I5 no mass limit", "I7 conjured", "G1 ungoverned", "S1 no spoilage", "M1 money books", "T1 trade", "C10 seats", "C11 stacked", "C12 cart indoors"]
	for r: String in rules:
		if found.has(r):
			fails += 1
			print("FAIL  %s: %d" % [r, int(found[r]["n"])])
			for ln: Variant in found[r]["lines"]:
				print("        " + str(ln))
		else:
			print("PASS  %s" % r)
	print("longsong_sim_audit_test: %d passed, %d failed" % [rules.size() - fails, fails])
	quit(1 if fails > 0 else 0)


func _count_pos(a: Array) -> int:
	var n := 0
	for v: Variant in a:
		if int(v) > 0:
			n += 1
	return n
