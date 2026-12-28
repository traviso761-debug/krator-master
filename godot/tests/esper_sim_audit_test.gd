extends SceneTree
## Esper's sim audit, headless: Skywatch's audit rules (godot/skywatch/AUDIT-PLAN.md), as Longsong's audit reads them
## (tests/longsong_sim_audit_test.gd), read on Esper's own sim (esper/es_sim_layer.gd: its people, goods, stores, carriers,
## caravans and money on one clock). The rule names are Skywatch's, so the three read side by side.
##   & <godot> --headless --path godot --script res://tests/esper_sim_audit_test.gd '--' --no-desert --days=2
## The audit steps the sim a minute at a time (the game's regime at speed) and only reads; T1 trades once at the end.
##
## The goods are followed holder by holder each minute: a place's stock (at its door), a household's pantry (at its
## home's door), a citizen's carried load (where the citizen is), a caravan in the town (at the serai). A good leaving one
## holder and reaching another in the same minute is a hand-over, and the two must be within HAND_M (I2); a good
## appearing with no giver must be made there (I7); a good used up must be used where someone eats, drinks or works (I3).
const KTrade := preload("res://krator/items/ktrade.gd")
const TELEPORT_M := 72.0 * 1.25 + 3.0                   # C1: a minute's walk with a margin
const STUCK_MIN := 90                                  # C6a: the least bound; the run raises it to the longest planned commute + 15 (at the drawn pace a far field is 157 game min)
const WALK_SHARE_MAX := 0.15                           # C6b: the town's time on the way, at most (Loj Twenny's JS sim: 0.30)
const MEALS_DAY := 2                                   # C9
const DRINKS_DAY := 1
const HAND_M := 12.0                                   # I2
const RESIDUAL := 1e-3                                 # I1
const EPS := 1e-5

var scene: Node3D = null
var sim: Node3D = null
var frame := 0
var days := 2
const RAID_ACTS := ["SHELTER", "DEFEND", "SALLY", "MUSTER"]
const SALLY_LINE_MIN := 7.0   # half the lancers' line (24 abreast at 2.4 m) walked at the town's pace: the route is from its middle
var hides0 := -1.0   # --hides=N
var found: Dictionary = {}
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
		if a.begins_with("--hides="):
			hides0 = float(a.substr(8))
	scene = (load("res://esper.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 10:
		return false
	sim = scene.get("sim")
	if sim == null:
		print("FAIL  Esper's sim did not load")
		quit(1)
		return true
	_host_checks()
	scene.set_process(false)
	scene.set_physics_process(false)
	var t0 := Time.get_ticks_msec()
	_run()
	print("  (ran %d sim days in %.1f s)" % [days, float(Time.get_ticks_msec() - t0) / 1000.0])
	_report()
	return true


## H: the host drives one clock (esper.gd ticks the sim with the sky's day and hour; the goods run inside the sim's
## minute, not on a clock of their own)
func _host_checks() -> void:
	var src := FileAccess.get_file_as_string("res://esper.gd")
	if src.find("tick_frame(") < 0:
		_off("H1 day fixed", "esper.gd does not tick the sim with the sky's day")
	var ss := FileAccess.get_file_as_string("res://esper/es_sim_layer.gd")
	if ss.find("_produce_hour()") < 0 or ss.find("func _slice(") < 0:
		_off("H2 two clocks", "the economy is not stepped by the people's minute")


func _pos(c: Dictionary) -> Vector2:
	return (sim.call("citizen_pos", c) as Dictionary)["pos"]


## every holder's goods now: key -> [pos, {good: q}]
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
	var serai: Dictionary = sim.call("_serai")
	for cv: Dictionary in (sim.get("caravans") as Array):
		if str(cv["state"]) == "here":
			out["cv:" + str(cv["id"])] = [serai.get("door", Vector2.ZERO), (cv["cargo"] as Dictionary).duplicate()]
	for ct: Dictionary in (sim.get("carts") as Array if sim.get("carts") != null else []):
		out["cart:" + str(ct["id"])] = [ct["pos"], (ct["load"] as Dictionary).duplicate()]
	return out


func _ledger_cols() -> Dictionary:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


func _run() -> void:
	if hides0 >= 0.0:   # (--hides=N: the town opens with N kg of hides in its stores, to see it buy a train's)
		var left0 := hides0
		for pid0: String in (sim.get("places") as Dictionary):
			var st0: Dictionary = ((sim.get("places") as Dictionary)[pid0] as Dictionary)["stock"]
			if st0.has("hides"):
				st0["hides"] = minf(left0, float(st0["hides"]))
				left0 -= float(st0["hides"])
		sim.call("reset_ledger")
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
	var legs := {}   # citizen index -> the legs walked since it was last standing (C6a's report)
	# C6a's bound: the longest walk the plan makes (home to work, at the drawn pace) and a margin; past it a walk is lost
	# a lancer walking home from a raid: no commute is as long, so that one walk is held to its own route from the raid's
	# line, plus the same 15 (run esper-14d-2: 24 lancers, one 274-minute walk each)
	var sallied := {}   # citizen index -> true from the sally until she next stands anywhere else
	var walk_when := {}   # "HH FROM>TO" -> citizen-minutes on the way (C6b's report: what the walk left, what for, and when)
	var stood_act := {}   # citizen index -> the act she last stood at, home or away
	var was_belled := {}   # citizen index -> whether her act a minute ago was a raid's
	var stuck_max := float(STUCK_MIN)
	for c_v: Variant in cits:
		var cw: Dictionary = c_v
		if str(cw.get("work", "")) != "":
			stuck_max = maxf(stuck_max, float(sim.call("_walk_min", str(cw["home"]), str(cw["work"]))) + 15.0)
	print("  stuck bound: %.0f game min (the longest planned commute + 15)" % stuck_max)
	var off_bed_n := 0
	var worked_day := {}
	var h0: Dictionary = _holders()
	var led0: Dictionary = _ledger_cols()
	var tot0: Dictionary = sim.call("_holdings")
	var peak: Dictionary = tot0.duplicate()
	var t_start: float = float(sim.get("clock_min"))
	var places: Dictionary = sim.get("places")
	var routes0 := int((sim.get("metrics") as Dictionary).get("route_failures", 0))
	for k: int in range(days * 1440):
		sim.call("step_minutes", 1.0)
		var t: float = float(sim.get("clock_min"))
		var day: int = int(floor(t / 1440.0))
		var hour: float = fposmod(t / 60.0, 24.0)
		var stamp := "day %d %02d:%02d" % [day, int(hour), int(t) % 60]
		for i: int in range(n):
			var c: Dictionary = cits[i]
			if bool(c.get("dead", false)) or str(c["act"]) in ["ESCORT", "DEAD"]:
				prev_pos[i] = _pos(c)
				continue
			var pos: Vector2 = _pos(c)
			var d: float = pos.distance_to(prev_pos[i] as Vector2)
			if d > TELEPORT_M:
				teleports += 1
				tele_people[i] = true
				if teleports <= 4:
					_off("C1 teleport", "%s (%s, %s at %s) moved %.0f m in a minute at %s" % [c["id"], c["role"], c["act"], c["place"], d, stamp], 0)
			prev_pos[i] = pos
			# C6a: on the way past its walk's end
			if str(c["act"]) == "SALLY":
				sallied[i] = true
			# (the bell, or its all clear, turned her on the way: what follows is a walk of its own)
			var belled: bool = str(c["act"]) in RAID_ACTS
			if was_belled.has(i) and bool(was_belled[i]) != belled:
				far_since[i] = -1
			was_belled[i] = belled
			if t < float(c["t1"]):
				var wkey := "%02dh %s > %s %s%s" % [int(hour), stood_act.get(i, "?"), c["act"], "home" if str(c["place"]) == str(c["home"]) else "out",
					" (far)" if bool(sim.call("_far", c)) else ""]
				walk_when[wkey] = int(walk_when.get(wkey, 0)) + 1
				var bound := stuck_max
				if sallied.has(i) and str(c["act"]) != "SALLY":
					bound = maxf(stuck_max, float(sim.call("_route_m", "es.raid.target", str(c["place"]))) / KGamePace.town_m_per_min() + 15.0 + SALLY_LINE_MIN)
				var leg := "%s to %s %.0f-%.0f" % [c["act"], c["place"], fposmod(float(c["t0"]), 1440.0), fposmod(float(c["t1"]), 1440.0)]
				if int(far_since[i]) < 0:
					far_since[i] = int(t)
					legs[i] = [leg]
				elif str((legs[i] as Array)[-1]) != leg:
					(legs[i] as Array).append(leg)
				elif int(t) - int(far_since[i]) > int(bound) and not stuck_rec.has(i):
					stuck_rec[i] = "%s (%s) on its way to %s (%s) for %d min, %s; legs %s" % [c["id"], c["role"], c["place"], c["act"], int(bound), stamp, str(legs[i])]
			else:
				far_since[i] = -1
				stood_act[i] = str(c["act"]) + (" home" if str(c["place"]) == str(c["home"]) else " out")
				if str(c["act"]) != "SALLY":
					sallied.erase(i)
			# C9: a meal or a drink is the need met (eat and drink set back to full)
			var ne: float = float((c["needs"] as Dictionary)["eat"])
			var nd: float = float((c["needs"] as Dictionary)["drink"])
			if ne > float(prev_eat[i]) + 0.2:
				ate[i] = int(ate[i]) + 1
			if nd > float(prev_drink[i]) + 0.2:
				drank[i] = int(drank[i]) + 1
			prev_eat[i] = ne
			prev_drink[i] = nd
			# C7: at its work and arrived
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
				_off("C11 stacked", "%d pairs stood within 0.6 m outdoors at %s: %s" % [st, stamp, _who_stacked()], st)
			_container_checks(stamp)
		if int(t) % 60 == 0:
			var tot: Dictionary = sim.call("_holdings")
			for g: Variant in tot:
				peak[g] = maxf(float(peak.get(g, 0.0)), float(tot[g]))
			if int(t) % 180 == 0:
				print("  %s: %s" % [stamp, _where_line(["grain", "flour"])])
			if int(t) % 720 == 0:
				print("  %s: held grain %.0f fodder %.0f bread %.0f flour %.0f; undelivered %.0f" % [stamp, float(tot["grain"]), float(tot["fodder"]),
					float(tot["bread"]), float(tot["flour"]), float((sim.get("metrics") as Dictionary).get("undelivered_kg", 0.0))])
				var on_hand := {"hides": 0.0, "fuelwood": 0.0}   # (in the town's places: not a train's cargo)
				for pid: Variant in (sim.get("places") as Dictionary):
					var st: Dictionary = ((sim.get("places") as Dictionary)[pid] as Dictionary).get("stock", {})
					for g3: String in on_hand:
						on_hand[g3] = float(on_hand[g3]) + float(st.get(g3, 0.0))
				print("  %s: treasury %.0f; in the places hides %.0f fuelwood %.0f" % [stamp, float(sim.call("treasury_t")),
					float(on_hand["hides"]), float(on_hand["fuelwood"])])
		if int(t) % 1440 == 0:
			for i2: int in range(n):
				var c2: Dictionary = cits[i2]
				if bool(c2.get("dead", false)):
					continue
				if int(ate[i2]) < MEALS_DAY:
					var hh2: Dictionary = sim.call("_hh", c2)
					_off("C9 meals", "%s (%s, %s) ate %d times on day %d (%s at %s; house %s purse %.1f larder %s)" % [c2["id"], c2["role"], c2["age"], int(ate[i2]), day - 1,
						str(c2["act"]), str(c2["place"]), str(hh2.get("id", "")), float(sim.call("_bal", "hh:" + str(hh2.get("id", "")))), str(hh2.get("pantry", {}))])
				if int(drank[i2]) < DRINKS_DAY:
					_off("C9 meals", "%s (%s) drank %d times on day %d" % [c2["id"], c2["role"], int(drank[i2]), day - 1])
				ate[i2] = 0
				drank[i2] = 0
			for id: String in places:
				var p: Dictionary = places[id]
				if int(p["posts"]) > 0 and not (p["workers"] as Array).is_empty() and not bool(p.get("burnt", false)) and not worked_day.has("%d|%s" % [day - 1, id]):
					_off("C7 work", "nobody worked at %s (%s) on day %d" % [id, p["key"] if str(p["key"]) != "" else p["kind"], day - 1])
	if teleports > 0:
		found["C1 teleport"]["n"] = teleports
		(found["C1 teleport"]["lines"] as Array).push_front("%d jumps by %d of %d people" % [teleports, tele_people.size(), n])
	for sr2: Variant in stuck_rec:
		_off("C6a stuck walking", str(stuck_rec[sr2]))
	var rm: Dictionary = sim.get("metrics")
	print("  raids: bells %d, broken %d, passed %d, tolled %d, mauled %d; escorted trains %d" % [int(rm.get("bells", 0)), int(rm.get("raids_broken", 0)),
		int(rm.get("raids_passed", 0)), int(rm.get("raids_tolled", 0)), int(rm.get("raids_mauled", 0)), int(rm.get("escorted_trains", 0))])
	for rd_v: Variant in (sim.get("raids") as Array):
		var rd: Dictionary = rd_v
		var clear_t := float(rd["t_clear"])
		print("    %s on the %s: %s, all clear day %d %02d:%02d, %.0f m from the square" % [rd["id"], rd["target"], rd["outcome"], int(clear_t / 1440.0),
			int(fposmod(clear_t / 60.0, 24.0)), int(clear_t) % 60, (rd["target_pt"] as Vector2).distance_to(((sim.get("places") as Dictionary)["es.square"] as Dictionary)["door"] as Vector2)])
	if off_bed_n > 0:
		_off("C8 off bed", "%d sleeper-minutes away from a bed" % off_bed_n, off_bed_n)
	var routes := int((sim.get("metrics") as Dictionary).get("route_failures", 0)) - routes0
	if routes > 0:
		_off("C6a stuck walking", "%d walks found no route" % routes)
	# C6b: at the drawn walking pace the plan keeps the town's walks short (the owner, 2026-12-12)
	var ws: float = float(sim.call("walk_share"))
	print("  walking: %.1f%% of the town's time on the way (%.0f m a game minute); %d meals eaten from a packed bag" % [ws * 100.0,
		KGamePace.town_m_per_min(), int((sim.get("metrics") as Dictionary).get("meals_packed", 0))])
	var wba: Dictionary = sim.get("walk_by_act")
	var wtot := 0.0
	for k: Variant in wba:
		wtot += float(wba[k])
	var wparts: Array = []
	for k: Variant in wba:
		wparts.append([float(wba[k]), str(k)])
	wparts.sort()
	wparts.reverse()
	var line := "  walking by purpose:"
	for pr: Variant in wparts.slice(0, 10):
		line += " %s %.0f%%" % [(pr as Array)[1], 100.0 * float((pr as Array)[0]) / maxf(wtot, 1.0)]
	print(line)
	var whens: Array = walk_when.keys()
	whens.sort_custom(func(a: String, b: String) -> bool: return int(walk_when[a]) > int(walk_when[b]))
	for wk_v: Variant in whens.slice(0, 30):
		print("    walk %s: %.2f%% of the town's time" % [wk_v, 100.0 * float(walk_when[wk_v]) / (float(n) * 1440.0 * float(days))])
	if ws > WALK_SHARE_MAX:
		_off("C6b walking share", "%.1f%% of the town's time is spent walking (at most %.0f%%)" % [ws * 100.0, WALK_SHARE_MAX * 100.0])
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
	print("  people: %d citizens, %d households, %d meals, %d drinks, %d purchases, %d doles, %d hungry; %d route failures" % [n,
		(sim.get("households") as Array).size(), int(mt["meals"]), int(mt["drinks"]), int(mt["purchases"]), int(mt.get("doles", 0)), int(mt.get("hungry", 0)), routes])
	print("  goods: %d caravan trades, %d carried loads (%.0f kg), %d porter trips; days %.1f" % [int(mt["caravan_trades"]), int(mt.get("carried_loads", 0)),
		float(mt.get("carried_kg", 0.0)), int(mt.get("porter_trips", 0)), (float(sim.get("clock_min")) - t_start) / 1440.0])
	var tot2: Dictionary = sim.call("_holdings")
	var parts: Array = []
	for g6: Variant in tot2:
		parts.append("%s %.0f>%.0f" % [g6, float(tot0.get(g6, 0.0)), float(tot2[g6])])
	print("  stocks (kg, start>end): " + ", ".join(parts))
	# the registry's works (RECONCILE.md "Esper on the registry"): each good made, used and brought in over the run, and
	# each recipe's batches
	var led: Dictionary = sim.get("ledger")
	var mu: Array = []
	for g7: Variant in led:
		var L7: Dictionary = led[g7]
		if str(g7) != "water":
			mu.append("%s +%.0f -%.0f in %.0f out %.0f" % [g7, float(L7.get("made", 0.0)), float(L7.get("consumed", 0.0)), float(L7.get("imported", 0.0)), float(L7.get("exported", 0.0))])
	print("  made, used, imported, exported (kg): " + ", ".join(mu))
	var bt: Dictionary = (sim.get("metrics") as Dictionary).get("batches", {})
	var bl: Array = []
	for r7: Variant in bt:
		bl.append("%s %.1f" % [r7, float(bt[r7])])
	var dg: Dictionary = (sim.get("metrics") as Dictionary).get("line_diag", {})
	var dgl: Array = []
	for r8: Variant in dg:
		var d8: Array = dg[r8]
		if not str(r8).ends_with("_field") and str(r8) != "dates_grove":
			dgl.append("%s: %.0f hand-h over %.0f h, gov %.2f, hands allow %.0f, inputs %.0f, room %.0f" % [r8, float(d8[0]), float(d8[2]),
				float(d8[1]) / maxf(1.0, float(d8[2])), float(d8[3]), float(d8[4]), float(d8[5])])
	print("  what bounds each works: " + "; ".join(dgl))
	print("  treasury %.1f; short %s" % [float(sim.call("treasury_t")), str(sim.get("short"))])
	# where the piled goods lie at the end (the biggest holders by kind and place, the larders summed)
	var pl: Dictionary = sim.get("places")
	for gw: String in ["grain", "fodder", "flour", "bread"]:
		var rows: Array = []
		var by_kind := {}
		for pid_v: Variant in pl.keys():
			var pq: Dictionary = pl[pid_v]
			var q: float = float((pq["stock"] as Dictionary).get(gw, 0.0))
			if q > 0.5:
				rows.append([q, str(pid_v)])
				by_kind[str(pq["kind"])] = float(by_kind.get(str(pq["kind"]), 0.0)) + q
		rows.sort()
		rows.reverse()
		var lar := 0.0
		for hh_v: Variant in (sim.get("households") as Array):
			lar += float(((hh_v as Dictionary)["pantry"] as Dictionary).get(gw, 0.0))
		print("  %s lies: larders %.0f; by kind %s; top %s" % [gw, lar, str(by_kind), str(rows.slice(0, 5))])
		# and in hands (by role and act) and on the trains standing in town
		var hands := {}
		for cb_v: Variant in (sim.get("citizens") as Array):
			var cb: Dictionary = cb_v
			var qb: float = float((cb.get("bag", {}) as Dictionary).get(gw, 0.0))
			if qb > 0.01:
				var hk: String = "%s %s" % [cb["role"], cb["act"]]
				var hv: Array = hands.get(hk, [0, 0.0])
				hands[hk] = [int(hv[0]) + 1, snappedf(float(hv[1]) + qb, 0.1)]
		var trains := 0.0
		for tr_v: Variant in (sim.get("caravans") as Array):
			if str((tr_v as Dictionary)["state"]) == "here":
				trains += float(((tr_v as Dictionary)["cargo"] as Dictionary).get(gw, 0.0))
		print("    in hands %s; on the trains here %.0f" % [str(hands), trains])
	print("  batches by recipe: %s; refused by the gate: %s; waiting in holds: %s" % [", ".join(bl), str((sim.get("metrics") as Dictionary).get("gate_refused", [])), str(_holds_waiting())])
	# the containers each kind of place was given, and what it holds at the end
	var by_kind := {}
	var pls: Dictionary = sim.get("places")
	for id: String in pls:
		var p: Dictionary = pls[id]
		if not p.has("cap_kg"):
			continue
		var k: String = str(p.get("key", p["kind"])) if str(p["kind"]) != "field" else "field"
		if not by_kind.has(k):
			by_kind[k] = [0, 0.0, 1e9, 0.0, 0]
		var r: Array = by_kind[k]
		r[0] += 1
		r[1] += float(p["cap_kg"])
		r[2] = minf(float(r[2]), float(p["cap_kg"]))
		r[3] += (sim.call("held", id) as Vector2).x
		r[4] += (p.get("containers", []) as Array).size()
	var kl: Array = []
	for k2: String in by_kind:
		var r2: Array = by_kind[k2]
		kl.append("%s x%d: %d pieces, cap %.0f kg (least %.0f), holds %.0f" % [k2, r2[0], r2[4], r2[1], r2[2], r2[3]])
	print("  containers: " + "; ".join(kl))
	# I4: what a container holds is recorded (cargo_amounts.json or the catalog's container spec, CARGO.md), not guessed
	var assumed: Array = (sim.get("metrics") as Dictionary).get("store_pieces_assumed", [])
	if not assumed.is_empty():
		_off("I4 holding assumed", "held by a share of their box (no cargo rule, no container spec): " + ", ".join(assumed), assumed.size())
	var porters := {}
	for c_v: Variant in (sim.get("citizens") as Array):
		if str((c_v as Dictionary)["role"]) == "porter":
			var ak: String = str((c_v as Dictionary)["act"]) + "@" + str((c_v as Dictionary)["work"])
			porters[ak] = int(porters.get(ak, 0)) + 1
	var js: Array = []
	for j_v: Variant in (sim.get("jobs") as Array).slice(0, 6):
		var j: Dictionary = j_v
		js.append("%s %.0f kg %s>%s by %s" % [j["g"], float(j["kg"]), j["from"], j["to"], j["by"]])
	var where := {}
	for id3: String in pls:
		var p3: Dictionary = pls[id3]
		for g3: String in ["grain", "dates", "bread"]:
			var q3: float = float((p3["stock"] as Dictionary).get(g3, 0.0))
			if q3 > 0.5:
				var wk: String = g3 + ":" + str(p3["kind"])
				where[wk] = int(where.get(wk, 0)) + int(q3)
	var pan := {}
	for hh_v: Variant in (sim.get("households") as Array):
		for g4: String in ["grain", "dates", "bread"]:
			pan[g4] = int(pan.get(g4, 0)) + int(float(((hh_v as Dictionary)["pantry"] as Dictionary).get(g4, 0.0)))
	var lr: Dictionary = (sim.call("get_ledger_report") as Dictionary)["goods"]
	var fl: Array = []
	for g5: String in ["grain", "dates", "bread", "fodder"]:
		if lr.has(g5):
			var r5: Dictionary = lr[g5]
			fl.append("%s made %.0f used %.0f in %.0f out %.0f rot %.0f" % [g5, float(r5["made"]), float(r5["consumed"]), float(r5["imported"]), float(r5["exported"]), float(r5["spoiled"])])
	print("  food books: " + "; ".join(fl))
	var km2: RefCounted = sim.get("kmoney")
	var mk := {}
	for ac_v: Variant in km2.call("accounts"):
		var ac: Dictionary = ac_v
		var kk: String = str(ac.get("kind", "?"))
		mk[kk] = snappedf(float(mk.get(kk, 0.0)) + float(km2.call("balance", str(ac["id"]))) / 100.0, 0.1)
	var cur2: Dictionary = ((km2.call("report") as Dictionary)["currencies"] as Dictionary).get("talent", {})
	print("  money by kind: %s; wage %.2f; paid %s; minted %s; burned %s" % [str(mk), float(sim.get("metrics").get("wage", 0.0)), str(cur2.get("paid", {})),
		str(cur2.get("minted", {})), str(cur2.get("burned", {}))])
	print("  food held: %s; larders %s; governor %s" % [str(where), str(pan), str(sim.get("gov_k"))])
	print("  porters: %s; jobs %d: %s" % [str(porters), (sim.get("jobs") as Array).size(), ", ".join(js)])
	print("  metrics: hungry %d, no food shop %d, undelivered %.0f kg, player trades %d" % [int(sim.get("metrics").get("hungry", 0)),
		int(sim.get("metrics").get("no_food_shop", 0)), float(sim.get("metrics").get("undelivered_kg", 0.0)), int(sim.get("metrics").get("player_trades", 0))])


## I2, I3, I7: each minute's changes, holder by holder
func _goods_minute(h0: Dictionary, h1: Dictionary, led0: Dictionary, led1: Dictionary, stamp: String, cits: Array) -> void:
	var rises := {}   # good -> [[key, q, pos]]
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
		var rot: float = float((sim.get_script().get_script_constant_map()["SPOIL"] as Dictionary).get(g2, 0.0)) if _col_delta(led0, led1, g2, "spoiled") > EPS else 0.0
		for f2: Array in falls[g2]:
			# (the night's rot falls in the same minute as a meal somewhere: a holder that lost its rot's share and no more used nothing)
			if rot > 0.0 and float(f2[1]) <= rot * float(((h0[f2[0]] as Array)[1] as Dictionary).get(g2, 0.0)) + EPS:
				continue
			# used up: someone eating, drinking or at work within reach of the holder, or the holder a person
			if str(f2[0]).begins_with("cit:"):
				continue
			var near := false
			for c: Dictionary in cits:
				if str(c["act"]) in ["EAT", "DRINK", "WORK"] and float(sim.get("clock_min")) >= float(c["t1"]) and _pos(c).distance_to(f2[2] as Vector2) < 40.0:
					near = true
					break
				# a task done this minute (the meal eaten as it ends): the eater has her next task already, from where she ate
				var ld: Array = c.get("last_done", [])
				if not ld.is_empty() and str(ld[0]) in ["EAT", "DRINK", "WORK"] and float(sim.get("clock_min")) - float(ld[2]) < 1.5 \
						and _pos(c).distance_to(f2[2] as Vector2) < 40.0:
					near = true
					break
			if not near:
				_off("I3 used remote", "%.2f kg %s used from %s with nobody eating or working there, %s" % [float(f2[1]), g2, f2[0], stamp])


## the output waiting out its hold_h in the works' vats and ovens, kg by good
func _holds_waiting() -> Dictionary:
	var out := {}
	var pls: Dictionary = sim.get("places")
	for id: String in pls:
		for b_v: Variant in ((pls[id] as Dictionary).get("hold", []) as Array):
			var o: Dictionary = (b_v as Dictionary)["out"]
			for g: Variant in o:
				out[str(g)] = snappedf(float(out.get(str(g), 0.0)) + float(o[g]), 0.1)
	return out


func _col_delta(l0: Dictionary, l1: Dictionary, g: String, col: String) -> float:
	return float((l1.get(g, {}) as Dictionary).get(col, 0.0)) - float((l0.get(g, {}) as Dictionary).get(col, 0.0))


## I4: every holder of goods has containers and holds no more than they do; I5: a carrier holds no more than it can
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
	for c: Dictionary in (sim.get("citizens") as Array):
		var bag: Dictionary = c.get("bag", {})
		var kg2 := 0.0
		for g2: String in bag:
			kg2 += float(bag[g2])
		if kg2 > float(c.get("carry_kg", 30.0)) + 0.01:
			_off("I5 cart over", "%s carries %.1f kg of %.0f at %s" % [c["id"], kg2, float(c.get("carry_kg", 30.0)), stamp])
	for cv: Dictionary in (sim.get("caravans") as Array):
		var kg3 := 0.0
		for g3: String in (cv["cargo"] as Dictionary):
			kg3 += float((cv["cargo"] as Dictionary)[g3])
		if not cv.has("cap_kg"):
			_off("I5 no mass limit", "caravan %s (%d camels) has no load limit" % [cv["id"], int(cv["camels"])])
		elif kg3 > float(cv["cap_kg"]) + 0.01:
			_off("I5 cart over", "caravan %s carries %.0f kg of %.0f at %s" % [cv["id"], kg3, float(cv["cap_kg"]), stamp])


## M1: the money on accounts whose books close; T1: the player buys at the market and the books still close
func _money_and_trade() -> void:
	var km: RefCounted = sim.get("kmoney") if "kmoney" in sim else null
	if km == null:
		_off("M1 money books", "no accounts: the town's money is loose numbers (purses, tills, the treasury), not krator/items/kmoney.gd")
	else:
		var bad: Array = km.call("check")
		if not bad.is_empty():
			_off("M1 money books", "the accounts' books do not close: %s" % str(bad.slice(0, 3)), bad.size())
	if not sim.has_method("shop_record") or km == null:
		_off("T1 trade", "no trade screen: the player cannot buy at the market (no shop record, no accounts)")
		return
	var shop: Dictionary = sim.call("shop_record")
	var inv: RefCounted = sim.call("get_player_inv")
	# a food the market has on its shelves (dates first): what is sold out is no fault of the trade screen
	var good := "dates"
	for g: String in ["dates", "grain", "bread", "salt", "tea"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and (shop["prices"] as Dictionary).has(g):
			good = g
			break
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = sim.call("get_ledger_report")
	if not bool(r1["ok"]) or float(inv.call("amount", "esper_" + good)) < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > RESIDUAL:
		_off("T1 trade", "the player's purchase at the market: %s, in the bag %.1f kg, residual %.4f" % [str(r1.get("why", "")), float(inv.call("amount", "esper_" + good)), float(rep["max_abs_residual"])])


func _report() -> void:
	print("==== Esper sim audit: %d days, %d people ====" % [days, (sim.get("citizens") as Array).size()])
	var rules := ["H1 day fixed", "H2 two clocks", "C1 teleport", "C6a stuck walking", "C6b walking share", "C7 work", "C8 off bed",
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
	print("esper_sim_audit_test: %d passed, %d failed" % [rules.size() - fails, fails])
	quit(1 if fails > 0 else 0)


## who stands too close: the first pairs' tasks and places (for the C11 line)
func _who_stacked() -> String:
	var out: Array = []
	var seen: Array = []
	for c_v: Variant in (sim.get("citizens") as Array):
		var cp: Dictionary = sim.call("citizen_pos", c_v)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		var cc: Dictionary = c_v
		var tag: String = "%s@%s slot %s hand %s seat %s rise %s t0-t %.1f spot-pos %.2f" % [str(cc["act"]), str(cc["place"]), str(cc.get("slot", "-")),
			str(cc.get("hand", "-")), str(cc.get("seat", "-")), str(not (cc.get("rise", {}) as Dictionary).is_empty()), float(cc["t0"]) - float(sim.get("clock_min")),
			(cc["spot"] as Vector2).distance_to(cp["pos"] as Vector2)]
		for o: Array in seen:
			if (o[0] as Vector2).distance_to(cp["pos"] as Vector2) < 0.6:
				out.append("[%s] / [%s]" % [tag, o[1]])
		seen.append([cp["pos"], tag])
		if out.size() >= 4:
			break
	return ", ".join(out)


## where the mill's and the ovens' goods lie, one line: kg by kind of place (a works by its key), larders, hands, trains, the
## jobs asked and claimed, and each works' unmet draws
func _where_line(goods: Array) -> String:
	var parts: Array = []
	for g: String in goods:
		var by := {}
		for p_v: Variant in (sim.get("places") as Dictionary).values():
			var p: Dictionary = p_v
			var k: String = str(p["key"]) if str(p["kind"]) == "works" else str(p["kind"])
			by[k] = snappedf(float(by.get(k, 0.0)) + float((p["stock"] as Dictionary).get(g, 0.0)), 1.0)
		for hh_v: Variant in sim.get("households"):
			by["larders"] = float(by.get("larders", 0.0)) + float(((hh_v as Dictionary)["pantry"] as Dictionary).get(g, 0.0))
		for c_v: Variant in sim.get("citizens"):
			by["hands"] = float(by.get("hands", 0.0)) + float(((c_v as Dictionary)["bag"] as Dictionary).get(g, 0.0))
		for cv_v: Variant in sim.get("caravans"):
			if str((cv_v as Dictionary)["state"]) == "here":
				by["trains"] = float(by.get("trains", 0.0)) + float(((cv_v as Dictionary)["cargo"] as Dictionary).get(g, 0.0))
		var out := ""
		for k2: String in by:
			if float(by[k2]) >= 1.0:
				out += " %s %.0f" % [k2, float(by[k2])]
		var asked := 0.0
		var open_kg := 0.0
		for w_v: Variant in sim.get("jobs"):
			if str((w_v as Dictionary)["g"]) == g:
				asked += float((w_v as Dictionary)["kg"])
				if str((w_v as Dictionary)["by"]) == "":
					open_kg += float((w_v as Dictionary)["kg"])
		var v: Dictionary = ((sim.get("governor") as Object).get("view") as Dictionary).get(g, {})
		parts.append("%s:%s; jobs %.0f (unclaimed %.0f), short %.0f, rate %.2f of cap %.0f" % [g, out, asked, open_kg,
			float((sim.get("short") as Dictionary).get(g, 0.0)), float(v.get("mult", 0.0)), float(v.get("cap", 0.0))])
	return " | ".join(PackedStringArray(parts))
