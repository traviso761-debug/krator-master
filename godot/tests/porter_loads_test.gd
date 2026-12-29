extends SceneTree
## What the porters of Girder and of Mav's Refuge carry is drawn on them, headless: the good that the town's sim says each of them has, by its
## kilograms (KratorSimCrowd.loads_from, krator/character/kchar_load.gd), and nothing on who has none. And nobody goes with his arms round a load that
## is not there.
##   python tools/harness.py lock --lane auto --stall 60 --desc "porters' loads" -- godot --headless --path godot --script res://tests/porter_loads_test.gd -- girder
##   ... -- mavs_refuge
## Forty minutes of the town's clock at its own pace, from when somebody is about to set a load down; the viewer goes from one porter to the next,
## and in between to whoever is there first.

const PORTERS := {"girder": "town_porters", "mavs_refuge": "canopy_porters"}
const DT := 0.1                  # seconds a frame
const FRAMES := 1200
const LOOKS := 20                # frames with one porter
const LATE := 2                  # frames that somebody may be behind the sim: past 60 m the crowd looks at him in every third one
const NEAR := Vector2(10.0, 7.0) # metres: how far the first has to go on his path in Mav's Refuge, and each after him farther
const SOON := 40.0               # metres: so far from where he sets it down somebody is as it begins
const CARRIES := ["walk_carry", "walk_laden", "walk_sack", "walk_armful", "walk_pack", "ual_carry"]      # (and what one stands in who is asked for these)

var fails := 0


func ok(what: String, good: bool) -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  ") + what)


func _initialize() -> void:
	_run.call_deferred()


# the porter who has the least of his way before him
static func _next_there(porters: Array) -> Dictionary:
	var next: Dictionary = porters[0]
	for one: Dictionary in porters:
		if _to_go(one) < _to_go(next):
			next = one
	return next


static func _to_go(one: Dictionary) -> float:
	if one.has("bag"):          # (Girder's: a load at a time, by the town's ways)
		return (one["pos"] as Vector3).distance_to(one["goal_pos"]) if str(one["phase"]) == "go" else INF
	if not (one.get("leg", {}) as Dictionary).is_empty():          # (Mav's: from the end of his path on to a stall or a hold)
		return (one["pos"] as Vector3).distance_to(one["leg"]["to"])
	return float(one["len"]) - float(one["s"]) if float(one["dir"]) > 0.0 else float(one["s"])


# what the sim says a porter has, of several goods the heaviest (it is the one drawn): [good, kg]
static func _has(who: Dictionary) -> Array:
	var bag: Dictionary = who["cr"]["load"] if who.has("cr") else who.get("bag", {})
	var most := ["", 0.0]
	for good: String in bag:
		if float(bag[good]) > maxf(0.01, most[1]):
			most = [good, float(bag[good])]
	return most


func _run() -> void:
	var town := "girder"
	for arg: String in OS.get_cmdline_user_args():
		town = arg
	var scene := (load("res://%s.tscn" % town) as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	var sim: Node3D = scene.get("sim_layer")
	var crowd: KratorSimCrowd = sim.get("crowd")
	crowd.flush_spawns()
	var porters: Array = sim.get(PORTERS[town])
	if not porters[0].has("bag"):
		for i in porters.size():
			var to_go := minf(NEAR.x + NEAR.y * i, float(porters[i]["len"]))
			porters[i]["s"] = float(porters[i]["len"]) - to_go if float(porters[i]["dir"]) > 0.0 else to_go
	for five in 48:
		if porters.any(func(one: Dictionary) -> bool: return _has(one)[1] > 0.0 and (one.has("bag") or one.has("leg")) and _to_go(one) < SOON):
			break
		sim.call("step_minutes", 5.0)
	var looks := {"with a load": 0, "with none": 0}
	var goods := {}                    # good -> how many looks at one who has it
	var wrong: Array[String] = []      # what a porter is drawn with that he has not, or the other way round
	var empty: Array[String] = []      # who goes or stands as if he carried, and has nothing
	var over := 0                      # loads that do not go into what is drawn
	var tools: Array[String] = []      # who has something else in his hands as well
	var changes := {"put down": 0, "taken up": 0}
	var had := {}                      # porter -> whether he was drawn with a load in the frame before,
	var late := {}                     # and in how many frames in a row what is drawn on him was not what he has
	var with := {}
	for f in FRAMES:
		if f % LOOKS == 0:
			with = porters[(f / LOOKS / 2) % porters.size()] if f % (LOOKS * 2) == 0 else _next_there(porters)
		sim.call("step_frame", DT, float(sim.get("clock_min")) + KGamePace.game_min(DT), (with["pos"] as Vector3) + Vector3(5.0, 1.6, 5.0))
		var bound: Dictionary = sim.get("_slot_bindings")
		var seen := {}
		for slot: int in bound:
			var e: Dictionary = crowd.npcs[slot]
			var fig := e.get("fig") as KCharFigure
			if fig == null:
				continue
			var who: Dictionary = (bound[slot] as Dictionary).get("src", bound[slot])
			var drawn := (e["actor"] as Node3D).get_children().filter(func(n: Node) -> bool: return n.has_meta("krator_good") and not n.is_queued_for_deletion())
			var carries := CARRIES.any(func(clip: String) -> bool: return fig._clip in [clip, "stand_" + clip])
			if carries and drawn.is_empty():
				empty.append("%s in %s" % [who["id"], fig._clip])
			var has: Array = _has(who) if bool((bound[slot] as Dictionary).get("porter", false)) else ["", 0.0]
			var kg: float = has[1]
			var good := str(sim.call("_vis_good", has[0])) if kg > 0.0 else ""
			var was_late: int = late.get(who["id"], 0)
			late[who["id"]] = 0
			if kg <= 0.0 and drawn.is_empty():
				looks["with none"] += int(bool((bound[slot] as Dictionary).get("porter", false)))
			elif kg > 0.0 and drawn.size() == 1 and str(drawn[0].get_meta("krator_good")) == good and is_equal_approx(float(drawn[0].get_meta("cargo_kg")), kg) and carries:
				looks["with a load"] += 1
				goods[good] = int(goods.get(good, 0)) + 1
				over += int(float(drawn[0].get_meta("cargo_overflow_kg", 0.0)) > 0.0 or drawn[0].has_meta("cargo_error"))
				if fig.held["R"] != null or fig.held["L"] != null:
					tools.append("%s has %s and %s in his hands" % [who["id"], fig.held["R"], fig.held["L"]])
			else:
				late[who["id"]] = was_late + 1
			if late[who["id"]] > LATE:
				wrong.append("%s has %.1f kg of %s and is drawn with %s, in %s" % [who["id"], kg, good if good != "" else "nothing", drawn, fig._clip])
			if bool((bound[slot] as Dictionary).get("porter", false)):
				seen[who["id"]] = not drawn.is_empty()
				if had.has(who["id"]) and had[who["id"]] != seen[who["id"]]:
					changes["taken up" if seen[who["id"]] else "put down"] += 1
		had = seen
	ok("%s: who has goods in the sim is drawn with them, and who has none with none (%d looks at a load of %s, %d at a porter with none; %d wrong%s)" % [town,
		looks["with a load"], ", ".join(goods.keys()), looks["with none"], wrong.size(), ": " + "; ".join(wrong.slice(0, 3)) if not wrong.is_empty() else ""],
		wrong.is_empty() and looks["with a load"] > 0 and looks["with none"] > 0 and goods.size() > 3)
	ok("%s: nobody goes or stands with his arms round nothing (%d looks%s)" % [town, empty.size(), ": " + "; ".join(empty.slice(0, 3)) if not empty.is_empty() else ""],
		empty.is_empty())
	ok("%s: who has a load has nothing else in his hands (%d looks%s)" % [town, tools.size(), ": " + "; ".join(tools.slice(0, 3)) if not tools.is_empty() else ""],
		tools.is_empty())
	ok("%s: what they have goes into what is drawn of it (%d looks at too much)" % [town, over], over == 0)
	ok("%s: they put it down at the end of their way, and take up more (%d and %d times before the viewer)" % [town, changes["put down"], changes["taken up"]],
		changes["put down"] > 0 and changes["taken up"] > 0)
	print("porter_loads_test %s: %s" % [town, "PASS" if fails == 0 else "FAIL %d" % fails])
	quit(1 if fails > 0 else 0)
