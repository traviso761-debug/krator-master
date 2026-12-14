extends SceneTree
## Loj Twenny's unrest paths, in the hold (not only in the module test): over five calm days nothing calls them, so this
## test makes the bedsmen angry and walks the three answers the hold can give a demand.
##   1. A demand for a new ruler: granted. A steward's meeting is summoned for the next evening, and the steward is chosen
##      there by show of hands.
##   2. A demand for goods the gap station has none of: refused, so the bedsmen strike and the beds make less.
##   3. A demand for goods it has: granted, and the goods ride on the next train south of the hold.
## The test sets the unrest's smoothing to 1 and a demand's interval to a day, so the paths run in days, not weeks.
##   & <godot> --headless --path godot --script res://tests/loj_twenny_unrest_test.gd '--' --no-crowd

var scene: Node3D = null
var frame := 0
var fails := 0
var sim: Node3D = null


func _ok(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func _initialize() -> void:
	scene = (load("res://loj_twenny.tscn") as PackedScene).instantiate()
	root.add_child(scene)


## step to `m` minutes before the next midnight, set the day's shortfalls, then on past the midnight
func _midnight(short: Dictionary) -> Array:
	var t := float(sim.get("clock_min"))
	var mid := (floorf(t / 1440.0) + 1.0) * 1440.0
	sim.call("step_minutes", mid - 10.0 - t)
	sim.set("_short_day", short.duplicate())
	var n0: int = (sim.get("events") as Array).size()
	sim.call("step_minutes", 20.0)
	var out: Array = []
	var ev: Array = sim.get("events")
	for i in range(n0, ev.size()):
		var e: Dictionary = ev[i]
		if str(e["kind"]).begins_with("unrest"):
			out.append(e["e"])
	print("  day %d: %s" % [int(mid / 1440.0), str(out)])
	return out


func _has(evs: Array, kind: String, key := "", val: Variant = null) -> Dictionary:
	for e_v: Variant in evs:
		var e: Dictionary = e_v
		if str(e["kind"]) == kind and (key == "" or e.get(key) == val):
			return e
	return {}


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	if frame > 5:
		return true
	sim = scene.get("sim")
	if sim == null:
		_ok(false, "the sim is up")
		quit(1)
		return true
	scene.set_process(false)
	sim.call("step_minutes", 600.0)
	var unrest: RefCounted = sim.get("unrest")
	var cfg: Dictionary = (unrest.get("cfg") as Dictionary).duplicate(true)
	cfg["smooth"] = 1.0
	(cfg["demand"] as Dictionary)["every"] = 1
	unrest.set("cfg", cfg)
	# the bedsmen angered (their wage cut, say): +65 on every bedsman's unhappiness for a month
	var needs: RefCounted = sim.get("needs")
	var n_beds := 0
	for c_v: Variant in (sim.get("citizens") as Array):
		var c: Dictionary = c_v
		if str(c.get("cls", "")) == "beds":
			needs.call("add_mod", c, 65.0, 30.0, "the beds' wage cut", float(sim.get("clock_min")))
			n_beds += 1
	_ok(n_beds >= 30, "the bedsmen angered: %d" % n_beds)
	# 1. no shortfalls: the demand is for a ruler
	var e1 := _midnight({})
	var dm1 := _has(e1, "demand")
	_ok(not dm1.is_empty() and str(dm1["what"]) == "ruler" and (dm1["keys"] as Array).has("beds"),
		"the bedsmen at %s demand a new ruler (%s)" % [str((unrest.get("stage") as Dictionary).get("beds", "?")), str(dm1)])
	# its answer at the next midnight, and a demand for what the gap station lacks (water: it sends none)
	var e2 := _midnight({"water": 30.0})
	var an1 := _has(e2, "answer", "id", dm1.get("id"))
	_ok(not an1.is_empty() and bool(an1["granted"]), "the loj grants it: %s" % str(an1))
	var st: Array = sim.call("steward_hands")
	_ok(st.size() == 1, "a steward's meeting summoned: %s" % str(st))
	var dm2 := _has(e2, "demand")
	_ok(not dm2.is_empty() and str(dm2["what"]) == "goods" and (dm2["goods"] as Dictionary).has("water"), "then a demand for water: %s" % str(dm2))
	# the steward's meeting sits the next evening (18:00 to 20:00): the hands counted there
	var t := float(sim.get("clock_min"))
	var meet: float = float((st[0] as Dictionary)["meeting"])
	sim.call("step_minutes", meet + 100.0 - t)
	var sit: Dictionary = (sim.get("meetings") as RefCounted).call("sitting", float(sim.get("clock_min")))
	_ok(str(sit.get("id", "")) == "steward", "the steward's meeting sits at %.0f (%s)" % [meet, str(sit.get("name", "none"))])
	sim.call("step_minutes", 30.0)
	st = sim.call("steward_hands")
	_ok(int((st[0] as Dictionary)["hands"]) >= 20, "the steward chosen by show of hands: %d" % int((st[0] as Dictionary)["hands"]))
	# 2. the water demand refused: the bedsmen strike, and the beds make half
	var e3 := _midnight({"grain": 40.0})
	var an2 := _has(e3, "answer", "id", dm2.get("id"))
	_ok(not an2.is_empty() and not bool(an2["granted"]), "the water demand refused (the gap station has none): %s" % str(an2))
	var stk := _has(e3, "strike", "key", "beds")
	_ok(not stk.is_empty(), "the bedsmen strike: %s" % str(stk))
	var strikes: Dictionary = sim.get("strikes")
	_ok(strikes.has("beds") and float((strikes["beds"] as Dictionary)["until"]) > float(sim.get("clock_min")), "the strike runs: %s" % str(strikes))
	var dm3 := _has(e3, "demand")
	_ok(not dm3.is_empty() and (dm3["goods"] as Dictionary).has("grain"), "then a demand for grain: %s" % str(dm3))
	# 3. the grain demand granted: the gap station sends it on the next train
	var e4 := _midnight({})
	var an3 := _has(e4, "answer", "id", dm3.get("id"))
	var tr: Dictionary = (sim.get("caravans") as Array)[0]
	var extra := float((tr.get("extra", {}) as Dictionary).get("grain", 0.0))
	var sent := float((an3.get("sent", {}) as Dictionary).get("grain", 0.0))
	_ok(not an3.is_empty() and bool(an3["granted"]) and (extra > 0.0 or sent > 0.0), "the grain demand granted: %.0f kg on the next train (%s)" % [sent, str(an3)])
	var rep: Dictionary = sim.call("get_ledger_report")
	_ok(float(rep["max_abs_residual"]) < 1e-3 and absf(float(rep["money_residual"])) < 0.01, "the books still close (goods %.5f, money %.4f)" % [float(rep["max_abs_residual"]), float(rep["money_residual"])])
	print("loj_twenny_unrest_test: %d failed" % fails)
	quit(1 if fails > 0 else 0)
	return true
