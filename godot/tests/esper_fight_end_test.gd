extends SceneTree
## How a raid fought for real ends (esper/es_fight.gd; es_sim_layer.gd _tick_raid, fight_result, fight_abort), headless:
##   <godot> --headless --path godot --script res://tests/esper_fight_end_test.gd
## A raid nobody sees is over 20 game minutes after contact, which at the 1x clock is one real minute; one being fought
## goes on to its own end. Two raids, the player by the target:
##   1. a fight that outlasts the raid's planned end and its planned all-clear, and ends by itself, its fallen counted:
##      here at the fight's own time limit (battered_port_fight_end_test.gd, the same on the other town: the raiders beaten);
##   2. a fight given up halfway (the sim stepped with no frame drawn): nobody is held, the clock is free, those who were
##      down are counted and laid out, the rest walk again.
## Nobody falls but those this test fells, so how long a fight lasts is the test's to say and not the blows'. The scene runs
## at SPEED times life. PASS or FAIL per check; any FAIL exits 1; SKIP without the character pieces.

const SPEED := 4.0
const RAID_ACTS := ["SHELTER", "DEFEND", "SALLY", "MUSTER"]

var town := "esper"
var cit := "es.cit."
var to_limit := true             # the long fight is left to its own time limit; else the raiders are beaten in it

var scene: Node3D = null
var sim: Node = null
var fight: Node = null
var frame := 0
var fails := 0
var passes := 0
var stage := "load"
var t := 0.0                     # seconds in this stage (the scene's, not the wall's)
var plan := {}                   # the raid's times as it was laid
var run_in := false
var felled := false
var down := {"raiders": [], "town": [], "up": []}      # who was down in the fight, and who on their feet, when last looked at
var bodies_before := 0
var at_raid: Array = []          # the citizens who were at the raid's tasks when the fight began
var past_end := false
var past_clear := false
var strayed := -1
var shut := false
var stood := {}                  # raider's id -> where he stood when the fight was given up
var went := {}                   # ... and how far he has gone from there since


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _done() -> bool:
	print("%s_fight_end_test: %d passed, %d failed" % [town, passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _initialize() -> void:
	Engine.time_scale = SPEED
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate() as Node3D
	scene.set("_cli_no_desert", true)
	root.add_child(scene)


func _go(p_stage: String) -> void:
	stage = p_stage
	t = 0.0


func _process(dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	t += dt
	match stage:
		"load":
			sim = scene.get("sim")
			if sim == null or scene.get("crowd") == null:
				print("SKIP  no sim or no character pieces in this checkout")
				quit(0)
				return true
			return _lay_raid("long: they come", 60.0)
		"long: they come", "given up: they come":
			return _come(stage.get_slice(":", 0))
		"long":
			return _long()
		"all-clear":
			var raid: Dictionary = sim.get("raid")
			if not raid.is_empty() and str(raid["state"]) != "over" and t < 60.0:
				return false
			return _lay_raid("given up: they come", 180.0)
		"given up":
			return _given_up()
		"after":
			return _after()
	return false


# ---------------------------------------------------------------------------------------------- a raid laid and joined
## a raid so many minutes off, the player by its target: an hour for all who sally to be at the line, more for a town that
## has the last raid to come home from. One already planned gives way to it, and the riders' way home is not waited for
func _lay_raid(next: String, ahead: float) -> bool:
	sim.set("raid", {})
	var r: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + ahead)
	if r.is_empty():
		ok("a raid is laid", false)
		return _done()
	plan = {"id": r["id"], "contact": float(r["t_contact"]), "end": float(r["t_end"]), "clear": float(r["t_clear"])}
	var at := _stand(r["target_pt"])
	scene.call("_place_walker", at.x, at.y)
	scene.set("clock_rate", 0.0)
	run_in = false
	felled = false
	_go(next)
	return false


func _stand(tp: Vector2) -> Vector2:
	return tp + (Vector2(0.0, -20.0) - tp).normalized() * 44.0


func _come(which: String) -> bool:
	if t < 2.0:
		return false                                  # (the eye comes to its place before the clock runs)
	scene.set("clock_rate", 240.0 if float(sim.get("clock_min")) > float(plan["contact"]) - 65.0 else 1200.0)
	var raid: Dictionary = sim.get("raid")
	if str(raid.get("state", "")) == "fight" and not run_in:
		# (the run in on foot is a minute at the 1x clock and the same in every raid: passed over)
		run_in = true
		var c: float = float(plan["contact"]) - 0.3
		if c > float(sim.get("clock_min")):
			var sky: Object = scene.get("sky")
			sky.set("day", floorf(c / 1440.0))
			sky.set("hour", fposmod(c / 60.0, 24.0))
	fight = sim.get("fight")
	if fight != null and bool(fight.get("active")):
		at_raid = _citizens_at_raid()
		bodies_before = _bodies()
		_go(which)
	elif t > 240.0:
		ok("the raid comes to its fight", false, "state %s" % str(raid.get("state", "gone")))
		return _done()
	return false


# ---------------------------------------------------------------------------------------------- the fight, held in hand
func _is_out(id: String) -> bool:
	var f: Dictionary = (fight.get("combat") as Node).call("fighter", (fight.get("bodies") as Dictionary)[id])
	return not f.is_empty() and (f["ai"] as KCombatAI).out


## who is down and who is up now; those up are kept from harm: every blow is spent on a shield, and no heart is lost
func _look() -> void:
	down = {"raiders": [], "town": [], "up": []}
	for id: String in (fight.get("bodies") as Dictionary):
		if _is_out(id):
			(down["raiders" if id.contains(".rider.") else "town"] as Array).append(id)
		else:
			(down["up"] as Array).append(id)
	for f_v: Variant in (fight.get("combat") as Node).get("fighters") as Array:
		var st := (f_v as Dictionary)["stats"] as KCombatStats
		if not bool((f_v as Dictionary).get("felled", false)):
			st.shield_max = 1e9
			st.shield = 1e9
			st.fearless = true


## the first n of them on their feet are struck down: raiders, or the town's
func _fell(raiders: int, town_n: int) -> void:
	var left := {true: raiders, false: town_n}
	for id: String in down["up"]:
		var r := id.contains(".rider.")
		if int(left[r]) <= 0:
			continue
		left[r] = int(left[r]) - 1
		var f: Dictionary = (fight.get("combat") as Node).call("fighter", (fight.get("bodies") as Dictionary)[id])
		if f.is_empty():
			continue
		f["felled"] = true
		var st := f["stats"] as KCombatStats
		st.shield = 0.0
		st.shield_max = 0.0
		st.limbs["chest"]["hp"] = -1.0


func _citizens_at_raid() -> Array:
	return (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return str(c["act"]) in RAID_ACTS)


func _bodies() -> int:
	return int(((sim.get("dead_layer") as Node).call("report") as Dictionary)["fell"])


func _dead_of_town() -> Array:
	return (down["town"] as Array).filter(func(id: String) -> bool: return bool((sim.call("_cit", id) as Dictionary).get("dead", false)))


## the crowd's figures the fight still has its hand on
func _flagged() -> int:
	return ((scene.get("crowd") as Node).get("npcs") as Array).filter(func(e: Dictionary) -> bool: return bool(e.get("fight", false))).size()


## the real seconds since contact, on the 1x clock a fight holds the sim to
func _since_contact() -> float:
	return (float(sim.get("clock_min")) - float(plan["contact"])) / KGamePace.game_min_per_s()


# ---------------------------------------------------------------------------------------------- 1: the long fight
func _long() -> bool:
	var raid: Dictionary = sim.get("raid")
	if str(raid.get("state", "gone")) == "fight":
		var now: float = float(sim.get("clock_min"))
		_look()
		if not felled and t > 5.0:
			felled = true
			_fell(2, 2)
		if not past_end and now > float(plan["end"]) + 0.5:
			past_end = true
		if not past_clear and now > float(plan["clear"]) + 1.0:
			past_clear = true
			strayed = at_raid.filter(func(c: Dictionary) -> bool: return not str(c["act"]) in RAID_ACTS and not bool(c.get("dead", false))).size()
			shut = bool(sim.get("alarm")) and not bool(sim.get("gates_open"))
			if not to_limit:
				_fell(99, 0)
		if t < 300.0:
			return false
	var s := "%.0f s after contact, the raid %s (%s)" % [_since_contact(), str(raid.get("state", "gone")), str(raid.get("outcome", ""))]
	ok("a fight still on at the raid's planned end, a minute after contact, goes on", past_end, s)
	ok("... and past its planned all-clear, the town still at the raid (gates shut, nobody back to the day)", past_clear and strayed == 0 and shut,
		"%d of %d strayed" % [strayed, at_raid.size()] if past_clear else s)
	var live: bool = bool(raid.get("live", false)) and str(raid.get("outcome", "")) in ["broken", "tolled", "mauled"]
	if to_limit:
		ok("it ends at its own time limit, called as it stands", live and t > float(fight.get("TIMEOUT_S")) and t < float(fight.get("TIMEOUT_S")) + 10.0, "%.0f s of fighting; %s" % [t, s])
	else:
		ok("it ends with the raiders beaten: broken", live and str(raid["outcome"]) == "broken" and t < float(fight.get("TIMEOUT_S")), "%.0f s of fighting; %s" % [t, s])
	_count_ok(raid)
	var lying: Dictionary = fight.get("lying")
	ok("nobody on his feet is held after it, and the clock is let go", not bool(fight.get("active")) and _flagged() == lying.size() and (fight.get("pinned") as Dictionary).size() == lying.size()
		and (fight.get("bodies") as Dictionary).is_empty() and is_inf(float(sim.call("clock_cap"))), "%d figures held, %d lie wounded, the clock's cap %.0f" % [_flagged(), lying.size(), float(sim.call("clock_cap"))])
	scene.set("clock_rate", 3000.0)
	_go("all-clear")
	return false


## those who were down when it ended are the raid's fallen, no more and no fewer, and the dead among them lie as bodies
func _count_ok(raid: Dictionary) -> void:
	var r: Array = down["raiders"]
	var c: Array = down["town"]
	var in_books: Dictionary = raid.get("down", {})
	ok("its fallen are counted", not r.is_empty() and not c.is_empty() and int(raid.get("live_killed", 0)) == r.size() and int(raid.get("lancers_down", 0)) == c.size()
		and in_books.size() == r.size() and r.all(func(id: String) -> bool: return in_books.has(int(id.get_slice(".", 4)))),
		"%d raiders and %d of the town down; the raid's count %d and %d" % [r.size(), c.size(), int(raid.get("live_killed", 0)), int(raid.get("lancers_down", 0))])
	ok("... and their dead left as bodies", _bodies() - bodies_before == r.size() + _dead_of_town().size(),
		"%d bodies; %d of the town's %d died" % [_bodies() - bodies_before, _dead_of_town().size(), c.size()])


# ---------------------------------------------------------------------------------------------- 2: one given up halfway
func _given_up() -> bool:
	_look()
	if not felled and t > 3.0:
		felled = true
		_fell(3, 3)
	if t < 7.0:
		return false
	var npcs: Array = (scene.get("crowd") as Node).get("npcs")
	var pinned: Dictionary = fight.get("pinned")
	stood = {}
	for slot: Variant in pinned:
		if str(pinned[slot]) in (down["up"] as Array) and str(pinned[slot]).contains(".rider."):
			stood[str(pinned[slot])] = ((npcs[int(slot)] as Dictionary)["actor"] as Node3D).global_position
	sim.call("step_minutes", 0.05)                     # nobody is watching any more: the sim goes on, no frame with it
	var raid: Dictionary = sim.get("raid")
	ok("given up in mid-fight (%d down, %d on their feet) the raid is settled" % [(down["raiders"] as Array).size() + (down["town"] as Array).size(), (down["up"] as Array).size()],
		str(raid.get("state", "")) != "fight" and str(raid.get("outcome", "")) != "", "%s, %s" % [str(raid.get("state", "gone")), str(raid.get("outcome", ""))])
	ok("nobody is held", _flagged() == 0 and (fight.get("pinned") as Dictionary).is_empty() and (fight.get("bodies") as Dictionary).is_empty(),
		"%d figures" % _flagged())
	ok("the clock is free", not bool(fight.get("active")) and not bool(fight.get("forming")) and is_inf(float(sim.call("clock_cap"))), "cap %.0f" % float(sim.call("clock_cap")))
	_count_ok(raid)
	var home := (down["town"] as Array).filter(func(id: String) -> bool:
		var c: Dictionary = sim.call("_cit", id)
		return bool(c.get("dead", false)) or not bool((sim.call("citizen_pos", c) as Dictionary)["outdoor"]))
	ok("... and the town's wounded are not on their feet at the line", home.size() == (down["town"] as Array).size(), "%d of %d brought in" % [home.size() - _dead_of_town().size(), (down["town"] as Array).size() - _dead_of_town().size()])
	scene.set("clock_rate", KGamePace.game_min_per_s() * 60.0)
	_go("after")
	return false


## the raiders who were on their feet run for their camels, or their cutter (aboard it they are no longer drawn as men on foot:
## so each is followed from the start)
func _after() -> bool:
	var npcs: Array = (scene.get("crowd") as Node).get("npcs")
	var slots: Dictionary = sim.get("_slot_to_cit")
	for slot: Variant in slots:
		var id := str(slots[slot])
		if stood.has(id):
			went[id] = maxf(float(went.get(id, 0.0)), ((npcs[int(slot)] as Dictionary)["actor"] as Node3D).global_position.distance_to(stood[id]))
	if t < 5.0:
		return false
	var least: float = went.values().min() if not went.is_empty() else 0.0
	ok("the raiders on their feet walk again", not stood.is_empty() and went.size() == stood.size() and least > 0.5,
		"%d of %d followed for 5 s; the least of them went %.2f m" % [went.size(), stood.size(), least])
	return _done()
