extends SceneTree
## Loj Twenny's sim audit, headless: Skywatch's audit rules (godot/skywatch/AUDIT-PLAN.md) as Esper's audit reads them
## (tests/esper_sim_audit_test.gd, copied and kept rule for rule), read on Loj Twenny's own sim (loj_twenny/lt_sim_layer.gd).
##   & <godot> --headless --path godot --script res://tests/loj_twenny_sim_audit_test.gd '--' --no-crowd --days=4
## The audit steps the sim a minute at a time and only reads; T1 trades once at the end.
##
## Where it differs from Esper's, and why:
## - C1 reads the sim's own walk (KGamePace's 1x, the drawn pace: some 3.25 m a game minute; sim-integration skill
##   section 3), not Esper's 72 m: a minute's walk with the same margin (x 1.25 + 3 m).
## - C6a allows the plan's own longest walk between two places plus 10 minutes, not 90: at the drawn pace the vein to the
##   loj hall is 498 m (some 156 game minutes), and the meetings call the hold to the hall.
## - A caravan's goods are held at its own door (the train at the stop, the Travellers at the shaft's foot), not one serai.
## - I5 also bounds the trolleys (kg and m3), and I4 the households' pantries by the pieces they are kept in.
## - The share of the people's time spent walking is reported (the skill's checklist).
## - The hold's own features are reported: the turns' bell, the meetings and their hands, the unrest, the stewards.
## - C7 and C9 judge only the days watched whole (the scene opens at noon: day 0 is half a day). Run 4 days plus.
const KTrade := preload("res://krator/items/ktrade.gd")
var STUCK_MIN := 150
const HAND_M := 12.0
const RESIDUAL := 1e-3
const EPS := 1e-5

var scene: Node3D = null
var sim: Node3D = null
var frame := 0
var days := 4
var found: Dictionary = {}
var fails := 0
var teleport_m := 7.0
var trace: Array = []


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
		elif a.begins_with("--trace="):
			trace = Array(a.substr(8).split(","))
	scene = (load("res://loj_twenny.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	sim = scene.get("sim")
	if sim == null:
		print("FAIL  Loj Twenny's sim did not load")
		quit(1)
		return true
	teleport_m = float(sim.get("walk_m_min")) * 1.25 + 3.0
	STUCK_MIN = int(ceil(float(sim.call("longest_walk")))) + 10
	print("  C6a: the plan's longest walk between two places is %d game minutes at the drawn pace; stuck past %d" % [STUCK_MIN - 10, STUCK_MIN])
	_host_checks()
	scene.set_process(false)
	scene.set_physics_process(false)
	var t0 := Time.get_ticks_msec()
	_run()
	print("  (ran %d sim days in %.1f s)" % [days, float(Time.get_ticks_msec() - t0) / 1000.0])
	_report()
	return true


func _host_checks() -> void:
	var src := FileAccess.get_file_as_string("res://loj_twenny.gd")
	if src.find("tick_frame(") < 0:
		_off("H1 day fixed", "loj_twenny.gd does not tick the sim with the host's day")
	var ss := FileAccess.get_file_as_string("res://loj_twenny/lt_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		_off("H2 two clocks", "the economy is not stepped by the people's minute")


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


func _holders() -> Dictionary:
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
	for c: Dictionary in (sim.get("citizens") as Array):
		var bag: Dictionary = c.get("bag", {})
		var any := false
		for g: String in bag:
			if float(bag[g]) > EPS:
				any = true
		if any:
			out["cit:" + str(c["id"])] = [_pos(c), bag.duplicate()]
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [cv.get("door", Vector2.ZERO), (cv["cargo"] as Dictionary).duplicate()]
	for ct: Dictionary in (sim.get("carts") as Array):
		out["cart:" + str(ct["id"])] = [ct["pos"], (ct["load"] as Dictionary).duplicate()]
	return out


func _ledger_cols() -> Dictionary:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


func _run() -> void:
	var cits: Array = sim.get("citizens")
	var n := cits.size()
	var prev_pos: Array = []
	var far_since: Array = []
	var ate: Array = []
	var drank: Array = []
	var prev_eat: Array = []
	var prev_drink: Array = []
	for c: Dictionary in cits:
		prev_pos.append(_pos(c))
		far_since.append(-1)
		ate.append(0)
		drank.append(0)
		prev_eat.append(float((c["needs"] as Dictionary)["eat"]))
		prev_drink.append(float((c["needs"] as Dictionary)["drink"]))
	var teleports := 0
	var tele_people := {}
	var stuck_rec := {}
	var off_bed_n := 0
	var worked_day := {}
	var h0: Dictionary = _holders()
	var led0: Dictionary = _ledger_cols()
	var tot0: Dictionary = sim.call("_holdings")
	var peak: Dictionary = tot0.duplicate()
	var t_start: float = float(sim.get("clock_min"))
	var places: Dictionary = sim.get("places")
	var routes0 := int((sim.get("metrics") as Dictionary).get("route_failures", 0))
	var walk0 := float((sim.get("metrics") as Dictionary)["walk_min"])
	var pm0 := float((sim.get("metrics") as Dictionary)["person_min"])
	var longest := 0.0
	for k: int in range(days * 1440):
		sim.call("step_minutes", 1.0)
		var t: float = float(sim.get("clock_min"))
		var day: int = int(floor(t / 1440.0))
		var hour: float = fposmod(t / 60.0, 24.0)
		var stamp := "day %d %02d:%02d" % [day, int(hour), int(t) % 60]
		if not trace.is_empty() and int(t) % 15 == 0:
			for c_t: Dictionary in cits:
				if trace.has(str(c_t["id"])):
					print("  TRACE %s %s %s@%s walking %s eat %.2f drink %.2f pantry %s" % [stamp, c_t["id"], c_t["act"], c_t["place"],
						str(t < float(c_t["t1"])), float(c_t["needs"]["eat"]), float(c_t["needs"]["drink"]), str((sim.get("households") as Array)[int(c_t["hh"])]["pantry"])])
		for i: int in range(n):
			var c: Dictionary = cits[i]
			var pos: Vector2 = _pos(c)
			var d: float = pos.distance_to(prev_pos[i] as Vector2)
			if d > teleport_m:
				teleports += 1
				tele_people[i] = true
				if teleports <= 4:
					_off("C1 teleport", "%s (%s, %s at %s) moved %.1f m in a minute at %s" % [c["id"], c["role"], c["act"], c["place"], d, stamp], 0)
			prev_pos[i] = pos
			if t < float(c["t1"]):
				if int(far_since[i]) < 0:
					far_since[i] = int(t)
				elif int(t) - int(far_since[i]) > STUCK_MIN and not stuck_rec.has(i):
					stuck_rec[i] = "%s (%s) on its way to %s (%s) for %d min, %s" % [c["id"], c["role"], c["place"], c["act"], STUCK_MIN, stamp]
			else:
				if int(far_since[i]) >= 0:
					longest = maxf(longest, t - float(far_since[i]))
				far_since[i] = -1
			var ne: float = float((c["needs"] as Dictionary)["eat"])
			var nd: float = float((c["needs"] as Dictionary)["drink"])
			if ne > float(prev_eat[i]) + 0.2:
				ate[i] = int(ate[i]) + 1
			if nd > float(prev_drink[i]) + 0.2:
				drank[i] = int(drank[i]) + 1
			prev_eat[i] = ne
			prev_drink[i] = nd
			if str(c["act"]) == "WORK" and t >= float(c["t1"]):
				worked_day["%d|%s" % [day, c["place"]]] = true
		off_bed_n += int(sim.call("off_bed_sleepers"))
		var h1: Dictionary = _holders()
		var led1: Dictionary = _ledger_cols()
		_goods_minute(h0, h1, led0, led1, stamp, cits)
		h0 = h1
		led0 = led1
		if int(t) % 10 == 0:
			var rep: Dictionary = sim.call("get_ledger_report")
			if float(rep["max_abs_residual"]) > RESIDUAL:
				_off("I1 lost", "goods residual %.4f at %s" % [float(rep["max_abs_residual"]), stamp])
			if absf(float(rep["money_residual"])) > 0.01:
				_off("M1 money books", "money residual %.4f at %s" % [float(rep["money_residual"]), stamp])
			var sr: Dictionary = sim.call("seat_report")
			for line: Variant in (sr.get("audit", []) as Array):
				_off("C10 seats", str(line))
			for w: Variant in (sr.get("wrong", []) as Array):
				_off("C10 seats", "%s thinks it holds a seat that is not its" % str(w))
			var st: int = int(sim.call("stacked_pairs"))
			if st > 0:
				_off("C11 stacked", "%d pairs stood within 0.6 m on the ways at %s: %s" % [st, stamp, _who_stacked()], st)
			_container_checks(stamp)
		if int(t) % 60 == 0:
			var tot: Dictionary = sim.call("_holdings")
			for g: Variant in tot:
				peak[g] = maxf(float(peak.get(g, 0.0)), float(tot[g]))
		if int(t) % 1440 == 0:
			# (a day is judged only when it was watched whole: the scene opens at noon, day 0 is half a day)
			var whole := float(day - 1) * 1440.0 >= t_start - 0.5
			for i2: int in range(n):
				if not whole:
					ate[i2] = 0
					drank[i2] = 0
					continue
				var c2: Dictionary = cits[i2]
				if int(ate[i2]) < 2:
					_off("C9 meals", "%s (%s, %s) ate %d times on day %d" % [c2["id"], c2["role"], c2["age"], int(ate[i2]), day - 1])
				if int(drank[i2]) < 1:
					_off("C9 meals", "%s (%s) drank %d times on day %d" % [c2["id"], c2["role"], int(drank[i2]), day - 1])
				ate[i2] = 0
				drank[i2] = 0
			for id: String in places:
				var p: Dictionary = places[id]
				if whole and int(p["posts"]) > 0 and not (p["workers"] as Array).is_empty() and not worked_day.has("%d|%s" % [day - 1, id]):
					_off("C7 work", "nobody worked at %s (%s) on day %d" % [id, p["key"] if str(p["key"]) != "" else p["kind"], day - 1])
	if teleports > 0:
		found["C1 teleport"]["n"] = teleports
		(found["C1 teleport"]["lines"] as Array).push_front("%d jumps by %d of %d people" % [teleports, tele_people.size(), n])
	for sr2: Variant in stuck_rec:
		_off("C6a stuck walking", str(stuck_rec[sr2]))
	if off_bed_n > 0:
		_off("C8 off bed", "%d sleeper-minutes away from a bed" % off_bed_n, off_bed_n)
	var routes := int((sim.get("metrics") as Dictionary).get("route_failures", 0)) - routes0
	if routes > 0:
		_off("C6a stuck walking", "%d walks found no route" % routes)
	var mt: Dictionary = sim.get("metrics")
	if int(mt.get("homeless", 0)) > 0:
		_off("C8 housed past beds", "%d people have no bed of their own" % int(mt["homeless"]))
	var grew: Array = []
	for g4: Variant in tot0:
		if float(peak.get(g4, 0.0)) > 3.0 * maxf(float(tot0[g4]), 40.0):
			grew.append("%s %.0f to %.0f kg" % [g4, float(tot0[g4]), float(peak[g4])])
	if not grew.is_empty():
		_off("G1 ungoverned", "stocks piling up: " + ", ".join(grew), grew.size())
	var spoiled := 0.0
	for g5: Variant in (sim.get("ledger") as Dictionary):
		spoiled += float(((sim.get("ledger") as Dictionary)[g5] as Dictionary).get("spoiled", 0.0))
	if spoiled <= 0.0:
		_off("S1 no spoilage", "nothing spoiled in %d days" % days)
	_money_and_trade()
	var walk_share := 100.0 * (float(mt["walk_min"]) - walk0) / maxf(1.0, float(mt["person_min"]) - pm0)
	print("  people: %d citizens, %d households, %d meals, %d pails, %d drinks, %d purchases, %d hungry; %d route failures" % [n,
		(sim.get("households") as Array).size(), int(mt["meals"]), int(mt["pails"]), int(mt["drinks"]), int(mt["purchases"]), int(mt.get("hungry", 0)), routes])
	print("  walking: %.1f%% of the people's time on the way (the drawn pace, %.2f m a game minute); the longest walk %.0f min" % [walk_share,
		float(sim.get("walk_m_min")), longest])
	print("  goods: %d caravan trades, %d trolley loads (%.0f kg); days %.1f" % [int(mt["caravan_trades"]), int(mt.get("carried_loads", 0)),
		float(mt.get("carried_kg", 0.0)), (float(sim.get("clock_min")) - t_start) / 1440.0])
	var tot2: Dictionary = sim.call("_holdings")
	var parts: Array = []
	for g6: Variant in tot2:
		parts.append("%s %.0f>%.0f" % [g6, float(tot0.get(g6, 0.0)), float(tot2[g6])])
	print("  stocks (kg, start>end): " + ", ".join(parts))
	var kl: Array = []
	var pls: Dictionary = sim.get("places")
	for id: String in pls:
		var p: Dictionary = pls[id]
		if p.has("cap_kg"):
			kl.append("%s %d pieces cap %.0f holds %.0f" % [id, (p["containers"] as Array).size(), float(p["cap_kg"]), (sim.call("held", id) as Vector2).x])
	print("  containers: " + "; ".join(kl))
	var assumed: Array = mt.get("store_pieces_assumed", [])
	if not assumed.is_empty():
		_off("I4 holding assumed", "store pieces with no cargo rule: " + ", ".join(assumed), assumed.size())
	var lr: Dictionary = (sim.call("get_ledger_report") as Dictionary)["goods"]
	var fl: Array = []
	for g7: String in ["fungus", "grain", "water", "wax", "plate", "ore", "ice"]:
		if lr.has(g7):
			var r7: Dictionary = lr[g7]
			fl.append("%s made %.0f used %.0f in %.0f out %.0f rot %.0f" % [g7, float(r7["made"]), float(r7["consumed"]), float(r7["imported"]), float(r7["exported"]), float(r7["spoiled"])])
	print("  books: " + "; ".join(fl))
	var km2: RefCounted = sim.get("kmoney")
	var mk := {}
	for ac_v: Variant in km2.call("accounts"):
		var ac: Dictionary = ac_v
		var kk: String = str(ac.get("kind", "?"))
		mk[kk] = snappedf(float(mk.get(kk, 0.0)) + float(km2.call("balance", str(ac["id"]))) / 100.0, 0.1)
	print("  money by kind (chits): %s; wage %.2f" % [str(mk), float(mt.get("wage", 0.0))])
	print("  governor %s; shortfalls %s; jobs %d" % [str(sim.get("gov_k")), str(sim.get("short")), (sim.get("jobs") as Array).size()])
	var ur: Dictionary = (sim.get("unrest") as RefCounted).call("report")
	print("  the hold: bells %d; meetings %s; unrest %s; stewards %s; strikes %s" % [int(mt.get("bells", 0)), str((sim.get("meetings") as RefCounted).call("report")),
		str(ur["stage"]), str(sim.call("steward_hands")), str(ur["strikes"])])


func _goods_minute(h0: Dictionary, h1: Dictionary, led0: Dictionary, led1: Dictionary, stamp: String, cits: Array) -> void:
	var rises := {}
	var falls := {}
	var keys := {}
	for k: String in h0:
		keys[k] = true
	for k: String in h1:
		keys[k] = true
	for k: String in keys:
		var a: Array = h0.get(k, [Vector2.ZERO, {}])
		var b: Array = h1.get(k, [a[0], {}])
		var ga: Dictionary = a[1]
		var gb: Dictionary = b[1]
		var gs := {}
		for g: String in ga:
			gs[g] = true
		for g: String in gb:
			gs[g] = true
		for g: String in gs:
			var dq: float = float(gb.get(g, 0.0)) - float(ga.get(g, 0.0))
			if dq > EPS:
				if not rises.has(g):
					rises[g] = []
				(rises[g] as Array).append([k, dq, b[0]])
			elif dq < -EPS:
				if not falls.has(g):
					falls[g] = []
				(falls[g] as Array).append([k, -dq, a[0]])
	for g: String in rises:
		var made: float = _col_delta(led0, led1, g, "made") + _col_delta(led0, led1, g, "imported")
		for r: Array in rises[g]:
			var fl: Array = falls.get(g, [])
			if fl.is_empty():
				if made <= EPS:
					_off("I7 conjured", "%.2f kg %s appeared at %s with no giver and nothing made, %s" % [float(r[1]), g, r[0], stamp])
				continue
			var best := INF
			var from := ""
			for f: Array in fl:
				var dd: float = (f[2] as Vector2).distance_to(r[2] as Vector2)
				if dd < best:
					best = dd
					from = str(f[0])
			if best > HAND_M and made <= EPS:
				_off("I2 teleport", "%.2f kg %s from %s to %s, %.0f m apart, %s" % [float(r[1]), g, from, r[0], best, stamp])
	for g2: String in falls:
		var used: float = _col_delta(led0, led1, g2, "consumed")
		if used <= EPS or rises.has(g2):
			continue
		for f2: Array in falls[g2]:
			if str(f2[0]).begins_with("cit:"):
				continue
			var near := false
			for c: Dictionary in cits:
				if str(c["act"]) in ["EAT", "PAIL", "WORK"] and float(sim.get("clock_min")) >= float(c["t1"]) and _pos(c).distance_to(f2[2] as Vector2) < 40.0:
					near = true
					break
				var ld: Array = c.get("last_done", [])
				if not ld.is_empty() and str(ld[0]) in ["EAT", "PAIL", "WORK"] and float(sim.get("clock_min")) - float(ld[2]) < 1.5 \
						and _pos(c).distance_to(f2[2] as Vector2) < 40.0:
					near = true
					break
			if not near:
				_off("I3 used remote", "%.2f kg %s used from %s with nobody eating or working there, %s" % [float(f2[1]), g2, f2[0], stamp])


func _col_delta(l0: Dictionary, l1: Dictionary, g: String, col: String) -> float:
	return float((l1.get(g, {}) as Dictionary).get(col, 0.0)) - float((l0.get(g, {}) as Dictionary).get(col, 0.0))


static func _kg_m3(st: Dictionary) -> Vector2:
	var LtGoods: Script = load("res://loj_twenny/lt_goods.gd")
	var kg := 0.0
	var m3 := 0.0
	for g: String in st:
		kg += maxf(0.0, float(st[g]))
		m3 += maxf(0.0, float(st[g])) / float(LtGoods.call("kg_m3", g))
	return Vector2(kg, m3)


func _container_checks(stamp: String) -> void:
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var kg := 0.0
		for g: String in (p["stock"] as Dictionary):
			kg += maxf(0.0, float((p["stock"] as Dictionary)[g]))
		if kg <= EPS:
			continue
		if not p.has("cap_kg"):
			_off("I4 no containers", "%s (%s) holds %.0f kg with no containers" % [id, p["key"] if str(p["key"]) != "" else p["kind"], kg])
			continue
		var hm: Vector2 = sim.call("held", id)
		if hm.x > float(p["cap_kg"]) + 0.01 or hm.y > float(p["cap_m3"]) + 0.001:
			_off("I4 over containers", "%s holds %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at %s" % [id, hm.x, hm.y, float(p["cap_kg"]), float(p["cap_m3"]), stamp])
	for hh: Dictionary in (sim.get("households") as Array):
		var hp := _kg_m3(hh["pantry"])
		if hp.x > float(hh["cap_kg"]) + 0.01 or hp.y > float(hh["cap_m3"]) + 0.001:
			_off("I4 over containers", "the pantry of %s holds %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at %s" % [hh["id"], hp.x, hp.y, float(hh["cap_kg"]), float(hh["cap_m3"]), stamp])
	for c: Dictionary in (sim.get("citizens") as Array):
		var kg2 := 0.0
		for g2: String in (c["bag"] as Dictionary):
			kg2 += float((c["bag"] as Dictionary)[g2])
		if kg2 > float(c.get("carry_kg", 30.0)) + 0.01:
			_off("I5 cart over", "%s carries %.1f kg of %.0f at %s" % [c["id"], kg2, float(c.get("carry_kg", 30.0)), stamp])
	for cv: Dictionary in (sim.get("caravans") as Array):
		var cm := _kg_m3(cv["cargo"])
		if not cv.has("cap_kg"):
			_off("I5 no mass limit", "caravan %s has no load limit" % cv["id"])
		elif cm.x > float(cv["cap_kg"]) + 0.01 or cm.y > float(cv["cap_m3"]) + 0.001:
			_off("I5 cart over", "%s carries %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at %s" % [cv["id"], cm.x, cm.y, float(cv["cap_kg"]), float(cv["cap_m3"]), stamp])
	for ct: Dictionary in (sim.get("carts") as Array):
		var tm := _kg_m3(ct["load"])
		if tm.x > float(ct["cap_kg"]) + 0.01 or tm.y > float(ct["cap_m3"]) + 0.001:
			_off("I5 cart over", "%s carries %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at %s" % [ct["id"], tm.x, tm.y, float(ct["cap_kg"]), float(ct["cap_m3"]), stamp])


func _money_and_trade() -> void:
	var km: RefCounted = sim.get("kmoney")
	if km == null:
		_off("M1 money books", "no accounts")
	else:
		var bad: Array = km.call("check")
		if not bad.is_empty():
			_off("M1 money books", "the accounts' books do not close: %s" % str(bad.slice(0, 3)), bad.size())
	if not sim.has_method("shop_record") or km == null:
		_off("T1 trade", "no trade screen")
		return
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
	if not bool(r1["ok"]) or float(inv.call("amount", "loj_" + good)) < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > RESIDUAL:
		_off("T1 trade", "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), float(inv.call("amount", "loj_" + good)), float(rep["max_abs_residual"])])


func _report() -> void:
	print("==== Loj Twenny sim audit: %d days, %d people ====" % [days, (sim.get("citizens") as Array).size()])
	var rules := ["H1 day fixed", "H2 two clocks", "C1 teleport", "C6a stuck walking", "C7 work", "C8 off bed",
		"C8 housed past beds", "C9 meals", "I1 lost", "I2 teleport", "I3 used remote", "I4 over containers", "I4 no containers", "I4 holding assumed",
		"I5 cart over", "I5 no mass limit", "I7 conjured", "G1 ungoverned", "S1 no spoilage", "M1 money books", "T1 trade", "C10 seats", "C11 stacked"]
	for r: String in rules:
		if found.has(r):
			fails += 1
			print("FAIL  %s: %d" % [r, int(found[r]["n"])])
			for ln: Variant in found[r]["lines"]:
				print("        " + str(ln))
		else:
			print("PASS  %s" % r)
	print("loj_twenny_sim_audit_test: %d passed, %d failed" % [rules.size() - fails, fails])
	quit(1 if fails > 0 else 0)


func _who_stacked() -> String:
	var out: Array = []
	var seen: Array = []
	for c_v: Variant in (sim.get("citizens") as Array):
		var cp: Dictionary = sim.call("citizen_pos", c_v)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		var cc: Dictionary = c_v
		var tag: String = "%s %s@%s" % [str(cc["id"]), str(cc["act"]), str(cc["place"])]
		for o: Array in seen:
			if (o[0] as Vector3).distance_to(cp["pos3"] as Vector3) < 0.6:
				out.append("[%s] / [%s]" % [tag, o[1]])
		seen.append([cp["pos3"], tag])
		if out.size() >= 4:
			break
	return ", ".join(out)
