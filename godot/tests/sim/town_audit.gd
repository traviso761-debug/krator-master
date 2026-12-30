extends SceneTree
## One audit for every town's sim (godot/krator/sim/RECONCILE.md, step 1; the owner, 2026-12-14: "one sim that covers all
## cases, without drift or entropy"). The rules are the union of the three audits written so far (Esper's, Longsong's,
## Skywatch's), read the same way on every town through a small adapter (tests/sim/adapters/<town>.gd) that shows the
## runner a town's people, holders of goods, stores, carriers and money in one shape. The runner only reads, a minute at a
## time; T1 trades once at the end.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=esper --days=2
##
## A rule a town cannot be read on (no stores, no accounts, no ledger of meals) is MISS, not PASS: a town missing a whole
## system is a finding, not a free pass. Each line of the summary is "<town> PASS|FAIL|MISS <rule>". The run ends in the shared
## result (tests/kresult.gd): fail (1) when a rule is broken; couldn't check (77) when none is and some rule is MISS, when the
## town has no adapter here, or when its scene or sim never comes up; pass (0) only with every rule read.
##
## The adapter (RefCounted) answers:
##   scene_path(), bind(scene) -> bool (ready), label(), walk_m_min(), step(min), now() -> float, host_checks(off)
##   people() -> Array, person(rec) -> {id, role, pos: Vector2, act, skip, walking, work_place, meals, drinks; optional m_min:
##   the pace it moves at now when faster than a walk (a run, a ride), dead, away_day; stuck_min: how long its way may take now
##   where that is no walk of the town's everyday (who bears a litter)}
##   stuck_bound(), route_failures(), off_bed(), homeless(), walk_share()     (-1 where it cannot say)
##   holders() -> {key: [pos, {good: kg}]} or null, ledger_cols() -> {good: {made, imported, consumed, ...}} or null,
##   ledger_report() -> {max_abs_residual, money_residual} or null, holdings() -> {good: kg} or null, spoiled() -> float or -1
##   stores() -> [{id, kg, m3, cap_kg, cap_m3}] or null (cap -1: no containers), carriers() -> [{id, kg, cap_kg}] or null
##   assumed() -> [ids], seat_audit() -> [lines] or null, stacked() -> int or -1, users() -> [Vector2] (eating, drinking or
##   working now), worked_places() -> [ids] (places with posts and workers, for C7), kmoney() -> KMoney or null,
##   trade_once() -> {ok, why} or null, extra_report()
const KResult := preload("res://tests/kresult.gd")
const KGamePaceRef := preload("res://krator/game_pace.gd")
const ADAPTERS := {
	"sanctum": "res://tests/sim/adapters/sanctum.gd",
	"black_ninth": "res://tests/sim/adapters/black_ninth.gd",
	"citadel": "res://tests/sim/adapters/citadel.gd",
	"esper": "res://tests/sim/adapters/esper.gd",
	"longsong": "res://tests/sim/adapters/longsong.gd",
	"skywatch": "res://tests/sim/adapters/skywatch.gd",
	"battered_port": "res://tests/sim/adapters/battered_port.gd",
	"erewhon": "res://tests/sim/adapters/erewhon.gd",
	"erehwon_city": "res://tests/sim/adapters/erehwon_city.gd",
	"girder": "res://tests/sim/adapters/girder.gd",
	"mavs_refuge": "res://tests/sim/adapters/mavs_refuge.gd",
	"pinnacle_rock": "res://tests/sim/adapters/pinnacle_rock.gd",
	"loj_twenny": "res://tests/sim/adapters/loj_twenny.gd",
	"kautoa": "res://tests/sim/adapters/kautoa.gd",
	"valapo": "res://tests/sim/adapters/kautoa.gd",
	"gihon": "res://tests/sim/adapters/gihon.gd",
	"gihon_city": "res://tests/sim/adapters/gihon_city.gd",
	"qiblai": "res://tests/sim/adapters/qiblai.gd",
	"lightwall": "res://tests/sim/adapters/lightwall.gd",
	"laitwal": "res://tests/sim/adapters/lightwall.gd",
	"strongbow": "res://tests/sim/adapters/strongbow.gd",
	"strongbow_inside": "res://tests/sim/adapters/strongbow_inside.gd",
	"tuatara": "res://tests/sim/adapters/tuatara.gd",
	"komodo": "res://tests/sim/adapters/komodo.gd",
	"shel_hiru": "res://tests/sim/adapters/shel_hiru.gd",
	"shel-hirw": "res://tests/sim/adapters/shel_hiru.gd",
	"shah_istabal": "res://tests/sim/adapters/shah_istabal.gd",
	"shahi-istabal": "res://tests/sim/adapters/shah_istabal.gd",
	"krimsan_grobh": "res://tests/sim/adapters/krimsan_grobh.gd",
	"timbar": "res://tests/sim/adapters/krimsan_grobh.gd",
	"thalaba": "res://tests/sim/adapters/thalaba.gd",
	"thalaba_dalab": "res://tests/sim/adapters/thalaba.gd",
	"darling": "res://tests/sim/adapters/darling.gd",
	"kf-darling": "res://tests/sim/adapters/darling.gd",
	"guari": "res://tests/sim/adapters/guari.gd",
	"pher": "res://tests/sim/adapters/pher.gd",
	"sani_grinari": "res://tests/sim/adapters/sani_grinari.gd",
	"tea-terraces": "res://tests/sim/adapters/sani_grinari.gd",
	"gret_ail": "res://tests/sim/adapters/gret_ail.gd",
	"west_en": "res://tests/sim/adapters/west_en.gd",
	"great_isle_west": "res://tests/sim/adapters/west_en.gd",
	"pher_ring": "res://tests/sim/adapters/pher_ring.gd",
	"pher_farm_1": "res://tests/sim/adapters/pher_ring.gd",
}
const RULES := ["P1 pace", "H1 day fixed", "H2 two clocks", "C1 teleport", "C6a stuck walking", "C6b walking share", "C7 work",
	"C8 off bed", "C8 housed past beds", "C9 meals", "C10 seats", "C11 stacked", "I1 lost", "I2 teleport", "I3 used remote",
	"I4 over containers", "I4 no containers", "I4 holding assumed", "I5 cart over", "I5 no mass limit", "I7 conjured",
	"G1 ungoverned", "S1 no spoilage", "M1 money books", "T1 trade"]
const STUCK_MIN := 90
const WALK_SHARE_MAX := 0.15
const MEALS_DAY := 2
## C9 judges the run's first day only if the run began before this hour
const FIRST_DAY_BY_H := 7.0
const DRINKS_DAY := 1
const HAND_M := 12.0
const RESIDUAL := 1e-3
const EPS := 1e-5
const NEAR_USE_M := 40.0

var R: KResult = null
var town := "esper"
var days := 2
var max_lines := 6                 # --lines=N: example lines kept per rule
var ad: RefCounted = null
var scene: Node = null
var frame := 0
var found: Dictionary = {}
var missing: Dictionary = {}


func _off(rule: String, line: String, n: int = 1) -> void:
	if not found.has(rule):
		found[rule] = {"n": 0, "lines": []}
	found[rule]["n"] = int(found[rule]["n"]) + n
	if (found[rule]["lines"] as Array).size() < max_lines and line != "":
		(found[rule]["lines"] as Array).append(line)


func _miss(rule: String, why: String) -> void:
	if not missing.has(rule):
		missing[rule] = why


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--days="):
			days = int(a.substr(7))
		elif a.begins_with("--lines="):
			max_lines = int(a.substr(8))
		elif a.begins_with("--town="):
			town = a.substr(7)
	R = KResult.new("town_audit " + town)
	if not R.need(ADAPTERS.has(town), "no adapter is listed for town '%s' (have %s)" % [town, ", ".join(ADAPTERS.keys())]) \
			or not R.need_file(ADAPTERS[town], "the town's adapter is not in this checkout, so none of its rules can be read"):
		R.finish(self)
		return
	var gs := load(ADAPTERS[town]) as GDScript
	if not R.need(gs != null and gs.can_instantiate(), "%s does not compile" % ADAPTERS[town]):
		R.finish(self)
		return
	var a2: RefCounted = gs.new()
	var ps := load(str(a2.call("scene_path"))) as PackedScene
	if not R.need(ps != null, "the town's scene %s does not load" % str(a2.call("scene_path"))):
		R.finish(self)
		return
	ad = a2
	scene = ps.instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	if ad == null:
		return true
	frame += 1
	if frame > 20000:
		R.couldnt("%s's sim did not come up in 20000 frames" % town)
		R.finish(self)
		return true
	if frame < 10 or not bool(ad.call("bind", scene)):
		return false
	var t0 := Time.get_ticks_msec()
	ad.call("host_checks", Callable(self, "_off"))
	_pace()
	_run()
	print("  (ran %d sim days in %.1f s)" % [days, float(Time.get_ticks_msec() - t0) / 1000.0])
	_report()
	return true


## P1: the town walks at the drawn pace of the one clock (KGamePace: a 72-minute day, 1.43 m/s, 4.29 m a game minute)
func _pace() -> void:
	var want: float = KGamePaceRef.town_m_per_min()
	var have: float = float(ad.call("walk_m_min"))
	if absf(have - want) > 0.05 * want:
		_off("P1 pace", "walks at %.2f m a game minute; the one clock's pace is %.2f (KGamePace.town_m_per_min)" % [have, want])


func _run() -> void:
	var recs: Array = ad.call("people")
	var n := recs.size()
	var teleport_m: float = float(ad.call("walk_m_min")) * 1.25 + 3.0
	var prev_pos: Array = []
	var far_since: Array = []
	var meals0: Array = []
	var drinks0: Array = []
	for r: Variant in recs:
		var pv: Dictionary = ad.call("person", r)
		prev_pos.append(pv["pos"])
		far_since.append(-1)
		meals0.append(int(pv["meals"]))
		drinks0.append(int(pv["drinks"]))
	var teleports := 0
	var tele_people := {}
	var stuck_rec := {}
	var stuck_max: float = maxf(float(STUCK_MIN), float(ad.call("stuck_bound")))
	print("  %s: %d people; walks at %.2f m a game minute; stuck bound %.0f game min" % [ad.call("label"), n, float(ad.call("walk_m_min")), stuck_max])
	var off_bed_n := 0
	var off_bed_known := true
	var worked_day := {}
	var h0: Variant = ad.call("holders")
	var led0: Variant = ad.call("ledger_cols")
	if h0 == null:
		for r2: String in ["I2 teleport", "I3 used remote", "I7 conjured"]:
			_miss(r2, "the town's goods cannot be followed holder by holder")
	var tot0: Variant = ad.call("holdings")
	var peak: Dictionary = (tot0 as Dictionary).duplicate() if tot0 != null else {}
	var routes0 := int(ad.call("route_failures"))
	var t_start: float = float(ad.call("now"))
	var day0 := int(floor(t_start / 1440.0))
	var c9_tally := {}
	var c9_roles := {}
	var t_day := Time.get_ticks_msec()
	for k: int in range(days * 1440):
		if k > 0 and k % 720 == 0:          # (a long town's audit is alive: the lane's watchdog kills a silent one)
			print("  .. %.1f of %d days, %.0f s" % [float(k) / 1440.0, days, float(Time.get_ticks_msec() - t_day) / 1000.0])
		ad.call("step", 1.0)
		var t: float = float(ad.call("now"))
		var day: int = int(floor(t / 1440.0))
		var hour: float = fposmod(t / 60.0, 24.0)
		var stamp := "day %d %02d:%02d" % [day, int(hour), int(t) % 60]
		for i: int in range(n):
			var pv: Dictionary = ad.call("person", recs[i])
			if bool(pv["skip"]):
				prev_pos[i] = pv["pos"]
				far_since[i] = -1
				continue
			var d: float = (pv["pos"] as Vector2).distance_to(prev_pos[i] as Vector2)
			if d > maxf(teleport_m, float(pv.get("m_min", 0.0)) * 1.25 + 3.0):
				teleports += 1
				tele_people[i] = true
				if teleports <= 4:
					_off("C1 teleport", "%s (%s, %s) moved %.0f m in a minute at %s" % [pv["id"], pv["role"], pv["act"], d, stamp], 0)
			prev_pos[i] = pv["pos"]
			if bool(pv["walking"]):
				if int(far_since[i]) < 0:
					far_since[i] = int(t)
				elif int(t) - int(far_since[i]) > int(maxf(stuck_max, float(pv.get("stuck_min", 0.0)))) and not stuck_rec.has(i):
					stuck_rec[i] = "%s (%s) on its way (%s) for %d min, %s" % [pv["id"], pv["role"], pv["act"], int(maxf(stuck_max, float(pv.get("stuck_min", 0.0)))), stamp]
			else:
				far_since[i] = -1
			if str(pv["work_place"]) != "":
				worked_day["%d|%s" % [day, pv["work_place"]]] = true
		var ob: int = int(ad.call("off_bed"))
		if ob < 0:
			off_bed_known = false
		else:
			off_bed_n += ob
		if h0 != null:
			var h1: Dictionary = ad.call("holders")
			var led1: Dictionary = ad.call("ledger_cols")
			_goods_minute(h0, h1, led0, led1, stamp)
			h0 = h1
			led0 = led1
		if int(t) % 10 == 0:
			_ten_minute(stamp)
		if int(t) % 60 == 0 and tot0 != null:
			var tot: Dictionary = ad.call("holdings")
			for g: Variant in tot:
				peak[g] = maxf(float(peak.get(g, 0.0)), float(tot[g]))
		if int(t) % 1440 == 0 and day > day0:
			for i2: int in range(n):
				var pv2: Dictionary = ad.call("person", recs[i2])
				if bool(pv2.get("dead", false)) or bool(pv2.get("away_day", false)):
					meals0[i2] = int(pv2["meals"])
					drinks0[i2] = int(pv2["drinks"])
					continue
				# a day is judged for meals only if the run saw it from before breakfast: the first day of a run begun at
				# 11:00 has half its meals behind it (every town's day 30 failed on it)
				var whole_day: bool = day - 1 > day0 or fposmod(t_start / 60.0, 24.0) < FIRST_DAY_BY_H
				if int(pv2["meals"]) >= 0 and whole_day:
					var e: int = int(pv2["meals"]) - int(meals0[i2])
					if e < MEALS_DAY:
						_off("C9 meals", "%s (%s) ate %d times on day %d" % [pv2["id"], pv2["role"], e, day - 1])
						c9_tally["ate|%d" % (day - 1)] = int(c9_tally.get("ate|%d" % (day - 1), 0)) + 1
						c9_roles[str(pv2["role"])] = int(c9_roles.get(str(pv2["role"]), 0)) + 1
				if int(pv2["drinks"]) >= 0 and whole_day:
					var dr: int = int(pv2["drinks"]) - int(drinks0[i2])
					if dr < DRINKS_DAY:
						_off("C9 meals", "%s (%s) drank %d times on day %d" % [pv2["id"], pv2["role"], dr, day - 1])
						c9_tally["drank|%d" % (day - 1)] = int(c9_tally.get("drank|%d" % (day - 1), 0)) + 1
				meals0[i2] = int(pv2["meals"])
				drinks0[i2] = int(pv2["drinks"])
			for pid: Variant in (ad.call("worked_places") as Array):
				if not worked_day.has("%d|%s" % [day - 1, str(pid)]):
					_off("C7 work", "nobody worked at %s on day %d" % [str(pid), day - 1])
	if not c9_tally.is_empty():
		var keys_t: Array = c9_tally.keys()
		keys_t.sort()
		var parts_t := PackedStringArray()
		for k_t: Variant in keys_t:
			var kp: PackedStringArray = str(k_t).split("|")
			parts_t.append("%d %s too little on day %s" % [int(c9_tally[k_t]), kp[0], kp[1]])
		var roles_t: Array = c9_roles.keys()
		roles_t.sort_custom(func(x: Variant, y: Variant) -> bool: return int(c9_roles[x]) > int(c9_roles[y]))
		var by_role := PackedStringArray()
		for r_t: Variant in roles_t.slice(0, 6):
			by_role.append("%s %d" % [str(r_t), int(c9_roles[r_t])])
		(found["C9 meals"]["lines"] as Array).push_front(", ".join(parts_t) + (" (day %d began at the run's start)" % day0) + ("; by role: " + ", ".join(by_role) if not by_role.is_empty() else ""))
	if fposmod(t_start / 60.0, 24.0) >= FIRST_DAY_BY_H:
		print("      (C9: day %d not judged for meals: the run began at %02d:%02d, after breakfast)" % [day0, int(fposmod(t_start / 60.0, 24.0)), int(t_start) % 60])
	if n > 0 and int(ad.call("person", recs[0])["meals"]) < 0:
		_miss("C9 meals", "the town keeps no count of meals")
	if teleports > 0:
		found["C1 teleport"]["n"] = teleports
		(found["C1 teleport"]["lines"] as Array).push_front("%d jumps by %d of %d people" % [teleports, tele_people.size(), n])
	for sr: Variant in stuck_rec:
		_off("C6a stuck walking", str(stuck_rec[sr]))
	var routes := int(ad.call("route_failures"))
	if routes >= 0 and routes - routes0 > 0:
		_off("C6a stuck walking", "%d walks found no route" % (routes - routes0))
	if not off_bed_known:
		_miss("C8 off bed", "the town cannot say who sleeps off a bed")
	elif off_bed_n > 0:
		_off("C8 off bed", "%d sleeper-minutes away from a bed" % off_bed_n, off_bed_n)
	var hl: int = int(ad.call("homeless"))
	if hl < 0:
		_miss("C8 housed past beds", "the town cannot say who has no bed")
	elif hl > 0:
		_off("C8 housed past beds", "%d people have no bed of their own" % hl)
	var ws: float = float(ad.call("walk_share"))
	if ws < 0.0:
		_miss("C6b walking share", "the town does not count its time on the way")
	else:
		print("  walking: %.1f%% of the town's time on the way" % (ws * 100.0))
		if ws > WALK_SHARE_MAX:
			_off("C6b walking share", "%.1f%% of the town's time is spent walking (at most %.0f%%)" % [ws * 100.0, WALK_SHARE_MAX * 100.0])
	if tot0 == null:
		_miss("G1 ungoverned", "the town cannot total its goods")
	else:
		var grew: Array = []
		for g4: Variant in tot0:
			if float(peak.get(g4, 0.0)) > 3.0 * maxf(float(tot0[g4]), 40.0):
				grew.append("%s %.0f to %.0f kg" % [g4, float(tot0[g4]), float(peak[g4])])
		if not grew.is_empty():
			_off("G1 ungoverned", "stocks piling up: " + ", ".join(grew), grew.size())
	var sp: float = float(ad.call("spoiled"))
	if sp < 0.0:
		_miss("S1 no spoilage", "the town keeps no spoilage")
	elif sp <= 0.0:
		_off("S1 no spoilage", "nothing spoiled in %d days" % days)
	var asm: Array = ad.call("assumed")
	if not asm.is_empty():
		_off("I4 holding assumed", "held by a share of their box (no cargo rule, no container spec): " + ", ".join(asm.slice(0, 8)), asm.size())
	_money_and_trade()
	ad.call("extra_report")


## every ten minutes: the books (I1, M1), seats and standing (C10, C11), containers and carriers (I4, I5)
func _ten_minute(stamp: String) -> void:
	var rep: Variant = ad.call("ledger_report")
	if rep == null:
		_miss("I1 lost", "the town keeps no goods ledger")
	else:
		if float(rep["max_abs_residual"]) > RESIDUAL:
			_off("I1 lost", "goods residual %.4f at %s" % [float(rep["max_abs_residual"]), stamp])
		if rep.get("money_residual") != null and absf(float(rep["money_residual"])) > 0.01:
			_off("M1 money books", "money residual %.4f at %s" % [float(rep["money_residual"]), stamp])
	var sa: Variant = ad.call("seat_audit")
	if sa == null:
		_miss("C10 seats", "the town seats nobody")
	else:
		for line: Variant in (sa as Array):
			_off("C10 seats", str(line))
	var st: int = int(ad.call("stacked"))
	if st < 0:
		_miss("C11 stacked", "the town cannot say who stands on whom")
	elif st > 0:
		_off("C11 stacked", "%d pairs stood within 0.6 m outdoors at %s" % [st, stamp], st)
	var stores: Variant = ad.call("stores")
	if stores == null:
		_miss("I4 over containers", "the town's stores are not bounded by containers")
		_miss("I4 no containers", "the town's stores are not bounded by containers")
	else:
		for s: Dictionary in stores:
			if float(s["kg"]) <= EPS:
				continue
			if float(s["cap_kg"]) < 0.0:
				_off("I4 no containers", "%s holds %.0f kg with no containers" % [s["id"], float(s["kg"])])
			elif float(s["kg"]) > float(s["cap_kg"]) + 0.01 or (float(s.get("cap_m3", -1.0)) >= 0.0 and float(s["m3"]) > float(s["cap_m3"]) + 0.001):
				_off("I4 over containers", "%s holds %.0f kg / %.2f m3 of %.0f kg / %.2f m3 at %s" % [s["id"], float(s["kg"]), float(s["m3"]),
					float(s["cap_kg"]), float(s.get("cap_m3", -1.0)), stamp])
	var cars: Variant = ad.call("carriers")
	if cars == null:
		_miss("I5 cart over", "the town has no carriers with loads")
		_miss("I5 no mass limit", "the town has no carriers with loads")
	else:
		for c: Dictionary in cars:
			if float(c["cap_kg"]) < 0.0:
				_off("I5 no mass limit", "%s has no load limit" % c["id"])
			elif float(c["kg"]) > float(c["cap_kg"]) + 0.01:
				_off("I5 cart over", "%s carries %.1f kg of %.0f at %s" % [c["id"], float(c["kg"]), float(c["cap_kg"]), stamp])


## I2, I3, I7: each minute's changes, holder by holder (a good leaving one holder and reaching another is a hand-over and
## must be within HAND_M; a good appearing with no giver must be made or landed; a good used up must be used where
## someone eats, drinks or works)
func _goods_minute(h0: Dictionary, h1: Dictionary, led0: Dictionary, led1: Dictionary, stamp: String) -> void:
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
				(rises[g] as Array).append([k, dq, _hold_pts(b)])
			elif dq < -EPS:
				if not falls.has(g):
					falls[g] = []
				(falls[g] as Array).append([k, -dq, _hold_pts(a)])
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
				var dd: float = _pts_gap(f[2], r[2])
				if dd < best:
					best = dd
					from = str(f[0])
			if best > HAND_M and made <= EPS and _through_store(h0, h1, g, from, str(r[0]), fl, r):
				continue
			if best > HAND_M and made <= EPS:
				_off("I2 teleport", "%.2f kg %s from %s to %s, %.0f m apart, %s" % [float(r[1]), g, from, r[0], best, stamp])
	var users: Array = []
	var users_read := false
	for g2: String in falls:
		var used: float = _col_delta(led0, led1, g2, "consumed") + _col_delta(led0, led1, g2, "used")
		# (a minute the good rotted in the stores, KTownSpoil's nightly sweep: its falls are the rot, booked as spoiled)
		if used <= EPS or rises.has(g2) or _col_delta(led0, led1, g2, "spoiled") > EPS:
			continue
		# (step 7c, Kautoa's own audit's rule: a hull or cart casting off takes its load out of the holders in the minute
		# it is booked exported; falls the minute's exports and uses cover are those, not a remote use)
		var exported: float = _col_delta(led0, led1, g2, "exported")
		if exported > EPS:
			var fallen := 0.0
			for f3: Array in falls[g2]:
				fallen += float(f3[1])
			if fallen <= exported + used + EPS:
				continue
		if not users_read:
			users = ad.call("users")
			users_read = true
		for f2: Array in falls[g2]:
			if str(f2[0]).begins_with("cit:"):
				continue
			var near := INF
			for u: Vector2 in users:
				near = minf(near, _pts_gap([u], f2[2]))
				if near < NEAR_USE_M:
					break
			if near >= NEAR_USE_M:
				_off("I3 used remote", "%.2f kg %s used from %s with nobody eating or working there (the nearest %.0f m off), %s" % [float(f2[1]), g2, f2[0], near, stamp])


## a holder's points: [pos, goods] is at one point; [pos, goods, [more points]] is a place with several where it hands
## goods over (a depot's bays: the town's own audit takes any of them)
func _hold_pts(h: Array) -> Array:
	var out: Array = [h[0]]
	if h.size() > 2:
		out.append_array(h[2] as Array)
	return out


## two carriers' hand-over through a store in one minute (one sets the goods down at its door, the other takes them
## up): the store's count does not move (it may hold none of it before or after), so the runner sees one carrier's fall
## and the other's rise. Passed when a place (a store the adapter reports, empty or not) stands within reach of both
func _through_store(h0: Dictionary, h1: Dictionary, g: String, from: String, to: String, fl: Array, r: Array) -> bool:
	# (a hoist's cradle is a carrier too: landed and unloaded at the hoist's foot in the one minute)
	for who: String in [from, to]:
		if not who.begins_with("cit:") and not who.begins_with("hoist:"):
			return false
	var pf: Array = []
	for f: Array in fl:
		if str(f[0]) == from:
			pf = f[2]
	for k: String in h1:
		if k.begins_with("cit:") or k.begins_with("hoist:"):
			continue
		var b: Array = h1[k]
		var pk := _hold_pts(b)
		if _pts_gap(pk, pf) <= HAND_M and _pts_gap(pk, r[2]) <= HAND_M:
			return true
	return false


## the least distance between two holders' points
func _pts_gap(pa: Array, pb: Array) -> float:
	var best := INF
	for p: Variant in pa:
		for q: Variant in pb:
			best = minf(best, (p as Vector2).distance_to(q as Vector2))
	return best


func _col_delta(l0: Dictionary, l1: Dictionary, g: String, col: String) -> float:
	return float((l1.get(g, {}) as Dictionary).get(col, 0.0)) - float((l0.get(g, {}) as Dictionary).get(col, 0.0))


## M1: the money on accounts whose books close; T1: the player buys at a market and the books still close
func _money_and_trade() -> void:
	var km: Variant = ad.call("kmoney")
	if km == null:
		_off("M1 money books", "no accounts: the town's money is loose numbers, not krator/items/kmoney.gd")
	else:
		var bad: Array = (km as RefCounted).call("check")
		if not bad.is_empty():
			_off("M1 money books", "the accounts' books do not close: %s" % str(bad.slice(0, 3)), bad.size())
		# a town that keeps its old money fields as mirrors of the accounts: a field written past the accounts
		if ad.has_method("money_mirror_off"):
			for ln: Variant in (ad.call("money_mirror_off") as Array):
				_off("M1 money books", "a field off its account: %s" % str(ln))
	var tr: Variant = ad.call("trade_once")
	if tr == null:
		_off("T1 trade", "no trade screen: the player cannot buy at a market through KTrade")
	elif not bool((tr as Dictionary)["ok"]):
		_off("T1 trade", str((tr as Dictionary)["why"]))


func _report() -> void:
	print("==== town sim audit: %s, %d days ====" % [town, days])
	var fails := 0
	var misses := 0
	for r: String in RULES:
		if found.has(r):
			fails += 1
			R.ok(r, false, str(int(found[r]["n"])))
			for ln: Variant in found[r]["lines"]:
				print("        " + str(ln))
		elif missing.has(r):
			misses += 1
			print("MISS  %s: %s" % [r, missing[r]])
			R.couldnt("%s: %s" % [r, missing[r]])
		else:
			R.ok(r, true)
	var line := "TOWN %s:" % town
	for r2: String in RULES:
		line += " %s=%s" % [r2.split(" ")[0], "F" if found.has(r2) else ("M" if missing.has(r2) else "P")]
	print(line)
	print("town_audit %s: %d passed, %d failed, %d missing" % [town, RULES.size() - fails - misses, fails, misses])
	R.finish(self)
