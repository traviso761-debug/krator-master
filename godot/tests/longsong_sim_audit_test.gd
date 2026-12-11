extends SceneTree
## Longsong's sim audit, headless: Skywatch's audit rules (godot/skywatch/AUDIT-PLAN.md, tests/skywatch_sim_audit_test.gd)
## read on Longsong's own sim (oidong/ov_monastery_sim.gd: its people; oidong/ov_monastery_econ.gd: its goods, carts and
## caravans). The rule names are Skywatch's, so the two read side by side; a rule Longsong has nothing for says so.
##   godot --headless --path godot --script res://tests/longsong_sim_audit_test.gd '--' --no-flora --no-villages --no-shrines --days=2
## The audit drives both layers itself, a sim minute at a time, on one clock (the host's own drive is checked apart:
## H1, H2). It only reads them otherwise.

const WALK_M_PER_MIN := 80.0
const TELEPORT_M := 1.25 * WALK_M_PER_MIN + 3.0        # C1
const ARRIVE_M := 3.0                                  # C6a: at its place within this
const STUCK_MIN := 60.0                                # C6a: an hour and not there
const MEALS_DAY := 2                                   # C9
const HAND_M := 25.0                                   # I2: a cart's bay to its store
const RESIDUAL := 1e-3                                 # I1
const SLEEP_ACTS := ["SLEEP", "REST", "REST_W", "REST_C", "LODGE"]
## the sim's places where a depot's work is done (its people at work there)
const WORKS_AT := {"gardens": ["gardens"], "orchard": ["orchard"], "printing_house": ["workshops"], "restoration_halls": ["workshops"],
	"refectory": ["refectory"], "market": ["market"], "assembly": ["assembly"], "caravanserai": ["caravanserai"]}

var scene: Node3D = null
var ms: Node3D = null
var me: Node3D = null
var frame := 0
var days := 2
var viewer := Vector3.ZERO
var found: Dictionary = {}      # rule -> {n, lines: []}
var fails := 0


func _off(rule: String, line: String, n: int = 1) -> void:
	if not found.has(rule):
		found[rule] = {"n": 0, "lines": []}
	found[rule]["n"] = int(found[rule]["n"]) + n
	if (found[rule]["lines"] as Array).size() < 6:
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
	_run()
	return true


## H: how the host drives the layers (oidong.gd _process)
func _host_checks() -> void:
	var src := FileAccess.get_file_as_string("res://oidong.gd")
	if src.find("monastery_sim.call(\"step\", dt, 0,") >= 0:
		_off("H1 day fixed", "oidong.gd steps the people with day 0 always: the roles' weeks (the festival days) never come")
	if src.find("monastery_econ.call(\"step\", dt)") >= 0:
		_off("H2 two clocks", "the people follow the sky's hour, the economy its own clock (0.5 sim minutes a second): the two drift apart")


func _people_pos() -> Array:
	var out: Array = []
	for p: Dictionary in (ms.get("people") as Array):
		out.append(p["page_pos"])
	return out


func _depot_stocks() -> Dictionary:
	var out: Dictionary = {}
	var deps: Dictionary = me.get("depots")
	for id: Variant in deps:
		out[id] = ((deps[id] as Dictionary)["stock"] as Dictionary).duplicate()
	return out


func _run() -> void:
	var people: Array = ms.get("people")
	var n := people.size()
	var prev_pos: Array = _people_pos()
	var far_since: Array = []
	far_since.resize(n)
	far_since.fill(-1.0)
	var eats: Array = []
	eats.resize(n)
	var last_act: Array = []
	last_act.resize(n)
	var slept_off_bed: Dictionary = {}
	var t0 := 13 * 60
	var led0: Dictionary = (me.get("ledger") as Dictionary).duplicate(true)
	var stock_start: Dictionary = me.call("get_total_holdings")
	var stock_peak: Dictionary = stock_start.duplicate()
	var prev_stocks: Dictionary = _depot_stocks()
	var cart_state: Array = []
	var cart_ends: Array = []
	for ct: Dictionary in (me.get("carts") as Array):
		cart_state.append(str(ct["state"]))
		cart_ends.append([str(ct["src"]), str(ct["dst"])])
	var teleports := 0
	var tele_people: Dictionary = {}
	for k: int in range(days * 1440):
		var t: int = t0 + k
		var day: int = int(t / 1440)
		var hour: float = fposmod(t / 60.0, 24.0)
		ms.call("step", 60.0, day, hour, viewer)
		me.call("step", 2.0, 0.5)
		var pos: Array = _people_pos()
		for i: int in range(n):
			var p: Dictionary = people[i]
			var act := str(p["activity"])
			if act == "AWAY":
				prev_pos[i] = pos[i]
				continue
			var d: float = (pos[i] as Vector3).distance_to(prev_pos[i] as Vector3)
			if d > TELEPORT_M and k > 0:
				teleports += 1
				tele_people[i] = true
				if teleports <= 4:
					_off("C1 teleport", "%s (%s) moved %.0f m in a minute at day %d %02d:%02d" % [p["id"], p["role"], d, day, int(hour), int(fposmod(t, 60))], 0)
			var dt: float = (pos[i] as Vector3).distance_to(p["target_pos"] as Vector3)
			if dt > ARRIVE_M:
				if float(far_since[i]) < 0.0:
					far_since[i] = float(t)
			else:
				far_since[i] = -1.0
			if act != str(last_act[i]):
				if act == "EAT":
					eats[i] = int(eats[i] if eats[i] != null else 0) + 1
				last_act[i] = act
			if act == "SLEEP" and not bool(p["has_bed"]):
				slept_off_bed[i] = true
		prev_pos = pos
		# goods: the books hold every minute, carts load and unload at their bays, no store over its capacity
		var rep: Dictionary = me.call("get_ledger_report")
		if float(rep["max_residual"]) > RESIDUAL:
			_off("I1 lost", "residual %.4f at day %d %02d:00" % [float(rep["max_residual"]), day, int(hour)])
		var carts: Array = me.get("carts")
		var deps: Dictionary = me.get("depots")
		for ci: int in range(carts.size()):
			var ct: Dictionary = carts[ci]
			var st := str(ct["state"])
			if st != str(cart_state[ci]):
				var at_id := ""
				if str(cart_state[ci]) == "to_pickup":
					at_id = str(cart_ends[ci][0])
				elif str(cart_state[ci]) == "to_deliver":
					at_id = str(cart_ends[ci][1])
				if at_id != "" and deps.has(at_id):
					var gap: float = (ct["pos"] as Vector3).distance_to((deps[at_id] as Dictionary)["bay"] as Vector3)
					if gap > HAND_M:
						_off("I2 teleport", "%s loaded or unloaded at %s from %.0f m" % [ct["id"], at_id, gap])
				cart_state[ci] = st
			cart_ends[ci] = [str(ct["src"]), str(ct["dst"])]
			var cg := 0.0
			for g: Variant in (ct["cargo"] as Dictionary):
				cg += float(ct["cargo"][g])
			if cg > float(ct["cap"]) + 1e-6:
				_off("I5 cart over", "%s carries %.1f of %.0f" % [ct["id"], cg, float(ct["cap"])])
		var now_st: Dictionary = _depot_stocks()
		for id: Variant in deps:
			var cap: float = float((deps[id] as Dictionary).get("cap", 0.0))
			var tot := 0.0
			for g: Variant in now_st[id]:
				tot += float(now_st[id][g])
			if cap > 0.0 and tot > cap + 1e-6 and k % 60 == 0:
				_off("I4 over containers", "%s holds %.0f units over its %.0f at day %d %02d:00" % [id, tot, cap, day, int(hour)])
			# made at a depot with nobody at work there (a harvest or a recipe run by no one)
			if WORKS_AT.has(id) and k % 60 == 0:
				# only what the depot itself makes (its harvest, its recipes' outputs): what carts and caravans bring is not made
				var dd: Dictionary = deps[id]
				var outs: Dictionary = (dd.get("harvest", {}) as Dictionary).duplicate()
				for r_v: Variant in (dd.get("recipes", []) as Array):
					for og: Variant in ((r_v as Dictionary)["out"] as Dictionary):
						outs[og] = true
				var gained := false
				for g2: Variant in outs:
					if float(now_st[id].get(g2, 0.0)) > float((prev_stocks[id] as Dictionary).get(g2, 0.0)) + 1e-6:
						gained = true
				if gained and not _anyone_at(WORKS_AT[id]):
					_off("I7 conjured", "%s gained goods at day %d %02d:00 with nobody at %s" % [id, day, int(hour), str(WORKS_AT[id])])
		if k % 60 == 0:
			prev_stocks = now_st
			# eaten with nobody eating: the refectory's food used in an hour nobody is at table
			if not _anyone_doing("EAT"):
				var led: Dictionary = me.get("ledger")
				var used: float = float(led["consumed"]["tsampa"]) - float(led0["consumed"]["tsampa"])
				if used > float(found.get("_ts", 0.0)) + 1e-6:
					_off("I3 used remote", "tsampa eaten at day %d %02d:00 with nobody at table" % [day, int(hour)])
				found["_ts"] = used
			else:
				found["_ts"] = float(me.get("ledger")["consumed"]["tsampa"]) - float(led0["consumed"]["tsampa"])
			var hold: Dictionary = me.call("get_total_holdings")
			for g3: Variant in hold:
				stock_peak[g3] = maxf(float(stock_peak.get(g3, 0.0)), float(hold[g3]))
		if k % 1440 == 1439:
			for i2: int in range(n):
				var e: int = int(eats[i2]) if eats[i2] != null else 0
				if str((people[i2] as Dictionary)["activity"]) != "AWAY" and e < MEALS_DAY:
					_off("C9 meals", "%s ate %d times on day %d" % [(people[i2] as Dictionary)["id"], e, day])
				eats[i2] = 0
	found.erase("_ts")
	if teleports > 0:
		found["C1 teleport"]["n"] = teleports
		(found["C1 teleport"]["lines"] as Array).push_front("%d jumps by %d of %d people" % [teleports, tele_people.size(), n])
	var stuck := 0
	for i3: int in range(n):
		if float(far_since[i3]) >= 0.0 and (t0 + days * 1440) - float(far_since[i3]) > STUCK_MIN:
			stuck += 1
			if stuck <= 3:
				var p3: Dictionary = people[i3]
				_off("C6a stuck walking", "%s (%s): %.0f m from its place (%s, %s) for %.0f min" % [p3["id"], p3["role"], (p3["page_pos"] as Vector3).distance_to(p3["target_pos"] as Vector3), p3["place_id"], p3["activity"], (t0 + days * 1440) - float(far_since[i3])], 0)
	if stuck > 0:
		found["C6a stuck walking"]["n"] = stuck
	var mt: Dictionary = ms.get("metrics")
	if not slept_off_bed.is_empty():
		_off("C8 off bed", "%d people slept with no bed (%d beds for %d people; %d on mats by the sim's count)" % [slept_off_bed.size(), int(mt["beds_total"]), n, int(mt["mat_sleepers"])], slept_off_bed.size())
	for id2: Variant in (me.get("depots") as Dictionary):
		pass
	var no_mass := 0
	for ct2: Dictionary in (me.get("carts") as Array):
		if not ct2.has("cap_kg"):
			no_mass += 1
	if no_mass > 0:
		_off("I5 no mass limit", "%d carts hold a count of units, with no kg or m3 limit (CARGO.md)" % no_mass, no_mass)
	var deps2: Dictionary = me.get("depots")
	var unbound := 0
	for id3: Variant in deps2:
		if not (deps2[id3] as Dictionary).has("containers"):
			unbound += 1
	_off("I4 no containers", "%d depots keep a count with no containers drawn for it (a unit cap that is never checked)" % unbound, unbound)
	var grew: Array = []
	for g4: Variant in stock_start:
		if float(stock_peak[g4]) > 3.0 * maxf(float(stock_start[g4]), 10.0):
			grew.append("%s %.0f to %.0f" % [g4, float(stock_start[g4]), float(stock_peak[g4])])
	if not grew.is_empty():
		_off("G1 ungoverned", "stocks piling up: " + ", ".join(grew), grew.size())
	var led_end: Dictionary = me.get("ledger")
	var spoiled := 0.0
	for g5: Variant in led_end["spoiled"]:
		spoiled += float(led_end["spoiled"][g5])
	if spoiled == 0.0:
		_off("S1 no spoilage", "nothing spoiled in %d days (tsampa, butter, butter tea and barley never rot)" % days)
	_report()


func _anyone_at(pids: Array) -> bool:
	for p: Dictionary in (ms.get("people") as Array):
		if pids.has(str(p["place_id"])) and not (str(p["activity"]) in SLEEP_ACTS):
			return true
	return false


func _anyone_doing(act: String) -> bool:
	for p: Dictionary in (ms.get("people") as Array):
		if str(p["activity"]) == act:
			return true
	return false


func _report() -> void:
	print("==== Longsong sim audit: %d days, %d people ====" % [days, (ms.get("people") as Array).size()])
	var rules := ["H1 day fixed", "H2 two clocks", "C1 teleport", "C6a stuck walking", "C8 off bed", "C9 meals", "I1 lost", "I2 teleport",
		"I3 used remote", "I4 over containers", "I4 no containers", "I5 cart over", "I5 no mass limit", "I7 conjured", "G1 ungoverned", "S1 no spoilage"]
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
