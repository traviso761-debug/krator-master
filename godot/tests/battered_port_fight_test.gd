extends SceneTree
## The Censorate's landings at Bè-tõ-pò (battered_port/bp_sim_layer.gd, bp_fight.gd), headless:
##   <godot> --headless --path godot --script res://tests/battered_port_fight_test.gd
## Part 1, the sim alone (no scene): a landing at the manifest shed comes in on its times (the gong, the boom, the
## boarders ashore), is struck in the sim's four words with the Ring's guards and hoist crews counted, the boarders who
## fall are bodies (es_dead.gd), what is seized is booked stolen and the books close; the turncoat's venture comes
## through the vault passage on foot. Part 2, the scene (battered_port.tscn on this sim, the player by the shed): the
## landing is fought for real, as esper_fight_test.gd checks Esper's raid; SKIP where the scene is not on this sim yet.
## PASS or FAIL per check; any FAIL exits 1.

const BpSim := preload("res://battered_port/bp_sim_layer.gd")

var fails := 0
var passes := 0
var struck: Array = []
var scene: Node3D = null
var sim: Node = null
var frame := 0
var phase := 0
var t_real := 0.0
var saw_fight := false
var saw_active := false
var guards := 0
var boarders := 0
var t_first := -1.0
var ended_early := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _on_struck(r: Dictionary) -> void:
	struck.append(r)


func _run_to_over(s: Node, r: Dictionary, cap_min: float = 600.0) -> Dictionary:
	var states := {}
	var t_end: float = float(s.get("clock_min")) + cap_min
	var boom_up := false
	var sallied := 0
	var crews := 0
	while float(s.get("clock_min")) < t_end:
		s.call("step_minutes", 1.0)
		var cur: Dictionary = s.get("raid")
		if cur.is_empty() or str(cur["id"]) != str(r["id"]):
			break
		states[str(cur["state"])] = true
		if not bool(s.get("gates_open")):
			boom_up = true
		if str(cur["state"]) == "alarm":
			var n1 := 0
			var n2 := 0
			for c_v: Variant in (s.get("citizens") as Array):
				var a := str((c_v as Dictionary)["act"])
				if a == "SALLY":
					n1 += 1
				elif a == "DEFEND":
					n2 += 1
			sallied = maxi(sallied, n1)
			crews = maxi(crews, n2)
	return {"states": states, "boom": boom_up, "sallied": sallied, "crews": crews}


func _initialize() -> void:
	# ---------------------------------------------------------------- part 1: the sim alone
	var s: Node3D = BpSim.new()
	root.add_child(s)
	s.call("setup_simulation", null, null, 0.0, 8.0, null)
	s.set("landings_enabled", false)
	s.connect("raid_struck", _on_struck)
	s.set("raid", {})
	s.call("step_minutes", 120.0)
	ok("no live fight without a crowd drawn", not bool(s.call("_fight_ready")))
	var now: float = float(s.get("clock_min"))
	var r: Dictionary = s.call("make_raid", "fields", now + 40.0)
	ok("a landing at the Kettle quay is laid", not r.is_empty() and str(r["target"]) == "quay" and (r["plots"] as Array).size() >= 1, str(r.get("plots", [])))
	if r.is_empty():
		_end()
		return
	ok("its times in order (seen, boom, ashore, contact)", float(r["t_ride"]) <= float(r["t_spot"]) and float(r["t_spot"]) < float(r["t_shut"])
		and float(r["t_shut"]) <= float(r["t_dismount"]) + 3.0 and float(r["t_dismount"]) <= float(r["t_contact"]),
		"ride %.0f spot %.0f shut %.0f ashore %.0f contact %.0f" % [float(r["t_ride"]), float(r["t_spot"]), float(r["t_shut"]), float(r["t_dismount"]), float(r["t_contact"])])
	var seen := _run_to_over(s, r)
	ok("the gong, the contact and the all-clear", (seen["states"] as Dictionary).has("alarm") and (seen["states"] as Dictionary).has("contact") and (seen["states"] as Dictionary).has("over"), str((seen["states"] as Dictionary).keys()))
	ok("the boom winched up behind her", bool(seen["boom"]))
	ok("the Ring's guards sally and the hoist crews hold the line", int(seen["sallied"]) > 0 and int(seen["crews"]) > 0, "%d guards, %d crew" % [int(seen["sallied"]), int(seen["crews"])])
	ok("struck in the sim's four words", str(r["outcome"]) in ["broken", "passed", "tolled", "mauled"], "%s at ratio %.2f" % [str(r["outcome"]), float(r.get("ratio", 0.0))])
	ok("raid_struck emitted", struck.size() == 1)
	ok("the boom down again at the all-clear", bool(s.get("gates_open")))
	var L: Dictionary = s.call("get_ledger_report")
	ok("the books close", bool(L["ok"]), "goods %.5f, money %.5f" % [float(L["max_abs_residual"]), float(L["money_residual"])])
	# forced: broken (bodies, the band's loss, the bounty) and mauled (the take, the shed fired)
	s.call("step_minutes", 600.0)
	var riders0: int = int((s.get("band") as Dictionary)["riders_now"])
	var tre0: float = float((s.get("money") as Dictionary)["treasury"])
	var dead0: int = int(((s.get("dead_layer") as Node).call("report") as Dictionary).get("records", {}).get("lying", 0)) if s.get("dead_layer") != null else 0
	var rb: Dictionary = s.call("make_raid", "fields", float(s.get("clock_min")) + 40.0)
	rb["force_outcome"] = "broken"
	_run_to_over(s, rb)
	var rep: Dictionary = (s.get("dead_layer") as Node).call("report")
	ok("broken: the boarders who fell are the band's loss and the Council's bounty", int((s.get("band") as Dictionary)["riders_now"]) < riders0 and float(rb.get("bounty", 0.0)) > 0.0,
		"%d -> %d boarders, killed %d, bounty %.0f (treasury %.0f before)" % [riders0, int((s.get("band") as Dictionary)["riders_now"]), int(rb.get("killed", 0)), float(rb.get("bounty", 0.0)), tre0])
	ok("... and lie as bodies (es_dead)", str(rep.get("records", {})) != "{}", str(rep.get("records", {})))
	s.call("step_minutes", 600.0)
	var rm: Dictionary = s.call("make_raid", "fields", float(s.get("clock_min")) + 40.0)
	rm["force_outcome"] = "mauled"
	_run_to_over(s, rm)
	var stolen := 0.0
	var L2: Dictionary = s.call("get_ledger_report")
	for g: String in (L2["goods"] as Dictionary):
		stolen += float(((L2["goods"] as Dictionary)[g] as Dictionary)["stolen"])
	ok("mauled: the ledgers taken, the shed fired, the seizure booked stolen", bool(rm.get("ledgers", false)) and not (rm["burnt"] as Array).is_empty() and stolen > 0.0,
		"take %s" % str(rm["take"]))
	ok("the books close after it", bool(L2["ok"]), "goods %.5f, money %.5f" % [float(L2["max_abs_residual"]), float(L2["money_residual"])])
	# the turncoat's venture: on foot from the vault's wharf through the passage
	s.call("step_minutes", 600.0)
	var rc: Vector2 = s.get("raid_camp")
	var rl: Dictionary = s.call("make_raid", "fields", float(s.get("clock_min")) + 20.0, rc)
	var through := false
	for p_v: Variant in (rl.get("route", []) as Array):
		var p: Vector2 = p_v
		if p.distance_to(Vector2(-245.0, -5.0)) < 60.0 or p.distance_to(Vector2(-135.0, -125.0)) < 30.0:
			through = true
	ok("the turncoat's men come by land, through the vault passage", bool(rl.get("by_land", false)) and through, "%d route points" % (rl.get("route", []) as Array).size())
	var on_foot := 0
	s.call("step_minutes", maxf(0.0, float(rl["t_dismount"]) - float(s.get("clock_min")) + 1.0))
	for a_v: Variant in (s.call("raider_actors") as Array):
		if not bool((a_v as Dictionary).get("mounted", true)):
			on_foot += 1
	ok("... on foot", on_foot > 0, "%d on foot" % on_foot)
	_run_to_over(s, rl)
	ok("... and struck", str(rl["outcome"]) != "", str(rl["outcome"]))
	var L3: Dictionary = s.call("get_ledger_report")
	ok("the books close at the end", bool(L3["ok"]), "goods %.5f, money %.5f" % [float(L3["max_abs_residual"]), float(L3["money_residual"])])
	s.queue_free()
	# ---------------------------------------------------------------- part 2: the scene
	var ps: PackedScene = load("res://battered_port.tscn") if ResourceLoader.exists("res://battered_port.tscn") else null
	if ps == null or not ResourceLoader.exists("res://battered_port.gd"):
		print("SKIP  part 2: battered_port.tscn / battered_port.gd not in this checkout yet")
		_end()
		return
	scene = ps.instantiate() as Node3D
	root.add_child(scene)
	phase = 1


func _end() -> void:
	print("battered_port_fight_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _process(dt: float) -> bool:
	if phase == 0:
		return false
	frame += 1
	if frame < 6:
		return false
	t_real += dt
	if phase == 1:
		sim = scene.get("sim")
		if sim == null or scene.get("crowd") == null or (sim.get_script() as Script).resource_path != "res://battered_port/bp_sim_layer.gd":
			print("SKIP  part 2: the scene has no crowd, or is not on bp_sim_layer.gd yet")
			_end()
			return true
		sim.set("raid", {})
		var r: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + 30.0)
		if r.is_empty():
			ok("a landing laid in the scene", false)
			_end()
			return true
		var tp: Vector2 = r["target_pt"]
		if scene.has_method("_place_walker"):
			scene.call("_place_walker", tp.x, tp.y - 30.0)
		sim.set("_viewer", Vector3(tp.x, 0.0, tp.y - 30.0))
		scene.set("clock_rate", 240.0)
		phase = 2
		return false
	var raid: Dictionary = sim.get("raid")
	var fight: Node = sim.get("fight")
	if phase == 2:
		if not raid.is_empty() and str(raid["state"]) == "fight":
			saw_fight = true
		if fight != null and bool(fight.get("active")):
			saw_active = true
			if t_first < 0.0:
				t_first = float(raid["t_end"])
			ended_early = ended_early or float(sim.get("clock_min")) >= float(raid["t_end"])
			guards = maxi(guards, int(fight.get("enlisted_lancers")))
			boarders = maxi(boarders, int(fight.get("enlisted_raiders")))
		if raid.is_empty() or str(raid["state"]) in ["contact", "over"]:
			ok("by the shed the landing goes to a fight", saw_fight)
			ok("the Ring's guards and crews and the boarders are handed to it", saw_active and guards >= 1 and boarders >= 1, "%d guards/crew, %d boarders" % [guards, boarders])
			ok("the fight's end is the landing's outcome", not raid.is_empty() and bool(raid.get("live", false)), str(raid.get("outcome", "")))
			var rep: Dictionary = sim.call("get_ledger_report")
			ok("the town's books still close", bool(rep["ok"]))
			ok("the clock is let go again", is_inf(float(sim.call("clock_cap"))))
			ok("nobody is held by the fight any more", fight != null and not bool(fight.get("active")) and (fight.get("bodies") as Dictionary).is_empty())
			ok("the raid's end stayed ahead of the clock while it was fought", saw_active and not ended_early,
				"its first end %.1f, the fight's %.1f" % [t_first, float(sim.get("clock_min"))])
			_end()
			return true
		if t_real > 520.0:
			ok("the landing comes to its fight within seven minutes", false, "state %s" % str(raid.get("state", "-")))
			_end()
			return true
	return false
