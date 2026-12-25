extends SceneTree
## The Sanctum's residents (sanctum/sn_sim_layer.gd) by the rules every town's sim answers to, and by the house's own:
## KMover alone writes where a person is drawn, at the pace of KGamePace, stepped as a game steps it (a frame at a time); the
## two peoples never meet; the Stillness; the shared pool of dressed bodies (KratorSimCrowd), each body one resident's for good, through a
## stand-in, since the character pieces are not in a plain checkout (with them: tests/sanctum_people_test.gd). The shared audit is tests/sim/town_audit.gd -- --town=sanctum.
##   godot --headless --path godot --script res://tests/sanctum_sim_test.gd          (about half a minute)
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")
const SimLayer := preload("res://sanctum/sn_sim_layer.gd")
const KMover := preload("res://krator/kmover.gd")


## what the layer needs of KratorSimCrowd in its external mode: its specs, one entry a spec, and the step it is given
class PoolStub:
	extends Node3D
	var spawn_specs: Array[Dictionary] = []
	var external_sim_driven := false
	var spawn_batch_per_frame := 0
	var npcs: Array = []
	var bound := {}
	var steps := 0

	func fill() -> void:
		for s: Dictionary in spawn_specs:
			npcs.append({"spec": s, "body": s["body"], "world_pos": Vector3.INF, "yaw": 0.0, "moving": false, "idle_clip": ""})

	func step_external_pool(_dt: float, _cam: Vector3, slots: Dictionary) -> void:
		bound = slots.duplicate()
		steps += 1


var passed := 0
var failed := 0
var done := false


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	_run()
	print("sanctum_sim: %d passed, %d failed" % [passed, failed])
	print("KTEST-END code=%d" % (1 if failed > 0 else 0))
	quit(1 if failed > 0 else 0)
	return true


## who is somewhere else in the middle of a stretch of work, though he has the time to be there and back: {role: how many}
func _stayed(sim: Node3D) -> Dictionary:
	var out := {}
	var t: float = sim.get("clock_min")
	for c: Dictionary in sim.get("citizens"):
		var b: Array = sim.call("_block_at", c, t)
		var S: Array = c["sched"]
		if str(S[b[0]][1]) != "WORK" or str(c["act"]) in ["WORK", "FETCH", "DELIVER", "SIT", "LEAN", "SOCIALIZE"]:
			continue
		var on: String = sim.call("_dest_for", c, str(S[(int(b[0]) + 1) % S.size()][1]))
		if t < float(b[2]) - float(sim.call("walk_min", str(c["work"]), on)) - 2.0:
			var k := "%s: %s" % [c["role"], c["act"]]
			out[k] = int(out.get(k, 0)) + 1
	return out


func _run() -> void:
	var pool := PoolStub.new()
	root.add_child(pool)
	var sim: Node3D = SimLayer.new()
	root.add_child(sim)
	sim.call("setup_simulation", SimPlan.make(), 277.0, 10.0, pool)
	pool.fill()
	var cits: Array = sim.get("citizens")
	var mt: Dictionary = sim.get("metrics")
	# ------------------------------------------------------------------ who they are
	ok("a few hundred live here", cits.size() > 300, str(cits.size()))
	ok("a bed each", int(mt["homeless"]) == 0, "%d without" % int(mt["homeless"]))
	var named := 0
	var names := {}
	for c: Dictionary in cits:
		if str(c.get("person_name", "")).length() > 2:
			named += 1
			names[c["person_name"]] = true
	ok("every one has a name of his people", named == cits.size() and names.size() > cits.size() * 0.6, "%d named, %d different" % [named, names.size()])
	ok("and is found by it", not (sim.call("find_actors_by_name", str(cits[7]["person_name"])) as Array).is_empty())
	ok("whoever works at this hour is at it", _stayed(sim).is_empty(), str(_stayed(sim)))
	# ------------------------------------------------------------------ the mover, a frame at a time at the game's own pace
	sim.set("side_seen", "far")
	var eye := Vector3(55.0, 136.6, -90.0)
	var dt := 1.0 / 60.0
	var h := 10.0
	var was := {}
	var fast := 0
	var worst := 0.0
	var walked := 0
	var skipped := {}
	var whose := {}            # a body's number -> the resident it was last
	var changed := 0
	for f in 1200:
		h += dt * KGamePace.game_min_per_s() / 60.0
		sim.call("tick_frame", dt, 277.0, h, eye + Vector3(f * 0.05, 0, 0))
		for i: int in pool.bound:
			changed += 1 if str(whose.get(i, pool.bound[i])) != str(pool.bound[i]) else 0
			whose[i] = pool.bound[i]
		for c: Dictionary in cits:
			if str(c["side"]) != "far" or not (c.get("mv_at") is Vector3):
				continue
			var at: Vector3 = c["mv_at"]
			var frames := int(skipped.get(c["id"], 0)) + 1
			if was.has(c["id"]):
				var d := at.distance_to(was[c["id"]])
				if d < 1e-6 and frames < 5:
					skipped[c["id"]] = frames
					continue
				var may: float = KMover.m_min("walk") * dt * KGamePace.game_min_per_s() * frames * KMover.REACH_K + KMover.SLACK_M
				walked += 1 if d > 0.001 else 0
				if d > may:
					fast += 1
					worst = maxf(worst, d)
			was[c["id"]] = at
			skipped[c["id"]] = 0
	ok("they walk while one looks", walked > 2000, "%d steps" % walked)
	ok("nobody is drawn faster than a walk", fast == 0, "%d times, %.1f m the longest" % [fast, worst])
	sim.call("_pose_pass", true)
	var mv: Dictionary = mt["mover"]
	ok("the mover had nobody to catch up", int(mv["catchups"]) == 0, str(mv))
	ok("and set each down once", int((mv["warps"] as Dictionary).get("setup", 0)) == cits.size() and (mv["warps"] as Dictionary).size() == 1, str(mv["warps"]))
	# ------------------------------------------------------------------ the shared pool of dressed bodies
	ok("the pool is given its people", pool.spawn_specs.size() > 0 and pool.external_sim_driven and str((pool.spawn_specs[0] as Dictionary)["people"]) == "eternian")
	ok("and is stepped each frame", pool.steps == 1200, str(pool.steps))
	var wrong := 0
	var owners := {}
	for c: Dictionary in cits:
		if c.has("dressed"):
			var sp: Dictionary = pool.spawn_specs[int(c["dressed"])]
			wrong += 0 if str(sp["tier"]) == str(sim.call("worn_tier", c)) and str(sp["body"]) == str(c["body"]) and str(c["age"]) == "adult" else 1
			var k := "%d %s" % [c["dressed"], c["side"]]
			owners[k] = int(owners.get(k, 0)) + 1
	ok("a body is of its resident's rank and sex", wrong == 0 and owners.size() >= pool.spawn_specs.size(), "%d are not" % wrong)
	ok("and serves one of a side at the most (%d bodies, %d residents)" % [pool.spawn_specs.size(), owners.size()], owners.values().max() == 1)
	# whoever has come to ask is from anywhere in the State: sixty-four in one and the same outfit stood at the gate on 2026-12-25
	var walks := {}
	var asking := 0
	for c: Dictionary in cits:
		if str(c["role"]) == "asker" and c.has("dressed"):
			walks[str(c["tier"])] = int(walks.get(str(c["tier"]), 0)) + 1
			asking += 1
	ok("the petitioners are of many walks of life", walks.size() >= 7 and int(walks.values().max()) * 2 < asking, "%d of them: %s" % [asking, walks])
	var other := 0
	var off := 0
	for i: int in pool.bound:
		var c: Dictionary = sim.call("_cit", str(pool.bound[i]))
		var cp: Dictionary = sim.call("citizen_pos", c)
		other += 0 if str(c["side"]) == "far" else 1
		# (nearer than a seat is deep: where the mover has him, or on the seat he has there)
		var want: Vector3 = (sim.get("seats") as RefCounted).call("frame", str(cp["seat"]), str(cp["purpose"]), 9.0)["pos"] if cp.has("seat") else cp["pos3"]
		off += 0 if (pool.npcs[i]["world_pos"] as Vector3).distance_to(want) < 1.0 else 1
	ok("those of the side one sees are in theirs", pool.bound.size() > 40 and other == 0, "%d bound, %d of the other side" % [pool.bound.size(), other])
	ok("where the mover has them", off == 0, "%d elsewhere" % off)
	ok("and nobody changed into another in twenty seconds", changed == 0 and whose.size() > 40, "%d times" % changed)
	ok("nobody is drawn twice", (sim.call("in_pool") as Dictionary).size() == pool.bound.size())
	sim.set("side_seen", "near")
	sim.call("tick_frame", dt, 277.0, h, Vector3(0, 1.6, 300))
	other = 0
	for i: int in pool.bound:
		other += 0 if str((sim.call("_cit", str(pool.bound[i])) as Dictionary)["side"]) == "near" else 1
	ok("on the near side it is the near side's people", pool.bound.size() > 40 and other == 0, "%d bound, %d of the other side" % [pool.bound.size(), other])
	# ------------------------------------------------------------------ the Stillness
	sim.call("jump_to", 277.0, 11.9)
	var going := 0
	while float(sim.get("clock_min")) < 277.0 * 1440.0 + 722.0:
		sim.call("step_minutes", 0.25)
	for c: Dictionary in cits:
		going += 1 if bool((sim.call("citizen_pos", c) as Dictionary)["moving"]) else 0
	ok("at noon everyone stops where he is", bool(sim.call("is_still")) and going == 0, "%d still walking" % going)
	var pts: Array[Vector3] = []
	var close := 0
	for c: Dictionary in cits:
		var cp: Dictionary = sim.call("citizen_pos", c)
		if bool(cp["drawn"]) and bool(cp["outdoor"]) and not cp.has("seat"):
			for q: Vector3 in pts:
				close += 1 if q.distance_to(cp["pos3"]) < 0.5 else 0
			pts.append(cp["pos3"])
	ok("and nobody inside another", close <= 1, "%d pairs" % close)
	sim.call("step_minutes", 6.0)
	ok("then they go on", not bool(sim.call("is_still")))
	# ------------------------------------------------------------------ one gives way
	sim.set("side_seen", "far")
	var walker := {}
	for m in 40:
		sim.call("step_minutes", 0.5)
		for c: Dictionary in cits:
			var path: Array = c["path"]
			if str(c["side"]) == "far" and bool((sim.call("citizen_pos", c) as Dictionary)["moving"]) and not bool(c.get("hid", false)) and float(c["t1"]) - float(sim.get("clock_min")) > 4.0 and path.size() >= 2:
				walker = c
				break
		if not walker.is_empty():
			break
	if walker.is_empty():
		ok("somebody was on his way", false)
	else:
		var at: Vector3 = walker["mv_at"]
		var y := float(walker["ry"])
		var stand := at + Vector3(sin(y), 0, cos(y)) * 0.9
		for k in 20:
			sim.call("set_viewer", stand)
			sim.call("step_minutes", 0.02)
		ok("a walker waits for one in his way", (walker["mv_at"] as Vector3).distance_to(stand) > 0.4 and float(walker.get("gave", 0.0)) > 0.0, "%.2f m" % (walker["mv_at"] as Vector3).distance_to(stand))
		sim.call("set_viewer", Vector3.INF)
	# ------------------------------------------------------------------ a day and a night
	var crossed := {}
	var hungry0 := int(mt["hungry"])
	var hungry_from := float(sim.get("clock_min"))
	var bed_off := -1
	var undrawn := PackedStringArray()      # (what lies on a dock and has no piece there to be seen as)
	var most := {"near.dock": 0, "far.dock": 0}
	var left := -1.0
	for q in 30 * 4:
		sim.call("step_minutes", 15.0)
		var hr := fposmod(float(sim.get("clock_min")) / 60.0, 24.0)
		if absf(hr - 2.0) < 0.13:
			bed_off = int(sim.call("off_bed_sleepers"))
		for pid: String in most:
			var lies: Dictionary = sim.call("_stock_at", pid)
			var kg := 0.0
			var n := 0
			for g: String in lies:
				kg += float(lies[g])
				n += 0 if float(lies[g]) < 1e-3 or SimPlan.BOX.has(g) else 1
			for e: Dictionary in ((sim.get("places") as Dictionary)[pid]["containers"] as Array):
				var here := int(sim.call("pieces_at", pid, str(e["prop"])))
				most[pid] = int(most[pid]) + here
				n += maxi(0, here - int(e["n"]))
			if n > 0:
				undrawn.append("%s at %.1f h: %s" % [pid, hr, lies])
			if pid == "near.dock" and absf(hr - 11.0) < 0.13:
				left = kg
		for c: Dictionary in cits:
			var p: Vector3 = (sim.call("citizen_pos", c) as Dictionary)["pos3"]
			if (str(c["side"]) == "near") != (p.z > 40.0):
				crossed[c["id"]] = p
	ok("at two in the morning every sleeper is in his bed", bed_off == 0, str(bed_off))
	ok("nobody of one people is ever on the other's side", crossed.is_empty(), str(crossed).left(200))
	ok("what is set down on a dock is drawn there, to the last sack", undrawn.is_empty() and int(most["near.dock"]) > 0 and int(most["far.dock"]) > 0, "%s %s" % [most, "; ".join(undrawn).left(300)])
	ok("and by eleven it has been carried in", left >= 0.0 and left < 1e-3, "%.1f kg left on the porters' stone" % left)
	var who := PackedStringArray()
	for c: Dictionary in cits:
		if float(c.get("went_hungry", -1.0)) > hungry_from and who.size() < 4:
			var hh: Dictionary = (sim.get("households") as Array)[int(((sim.get("places") as Dictionary)[str(c["home"])] as Dictionary)["hh"])]
			who.append("%s (%s) at %.2f h, his %s holds %s" % [c["id"], c["role"], fposmod(float(c["went_hungry"]) / 60.0, 24.0), c["home"], hh["pantry"]])
	ok("nobody goes hungry", int(mt["hungry"]) == hungry0, "%d: %s" % [int(mt["hungry"]) - hungry0, "; ".join(who)])
	var rep: Dictionary = sim.call("get_ledger_report")
	ok("the books close: goods", float(rep["max_abs_residual"]) < 1e-4, str(rep["max_abs_residual"]))
	ok("the books close: money", absf(float(rep["money_residual"])) < 1e-4, str(rep["money_residual"]))
	ok("the mover still had nobody to catch up", int((mt["mover"] as Dictionary)["catchups"]) == 0, str(mt["mover"]))
	# ------------------------------------------------------------------ a clock set by hand
	sim.call("jump_to", 278.0, 21.0)
	sim.call("tick_frame", dt, 278.0, 21.0, eye)
	sim.call("_pose_pass", true)
	ok("a clock set by hand is a warp, not a chase", int(((mt["mover"] as Dictionary)["warps"] as Dictionary).get("jump", 0)) >= cits.size() and int((mt["mover"] as Dictionary)["catchups"]) == 0, str(mt["mover"]))
	# ------------------------------------------------------------------ one writer
	var src := FileAccess.get_file_as_string("res://sanctum/sn_sim_layer.gd") + FileAccess.get_file_as_string("res://sanctum/sn_folk.gd") + FileAccess.get_file_as_string("res://sanctum.gd")
	ok("KMover is the only one who writes where they are", src.count("\"mv_at\"] =") == 0 and src.count("KMover.follow(") == 1, "%d writes, %d follows" % [src.count("\"mv_at\"] ="), src.count("KMover.follow(")])
