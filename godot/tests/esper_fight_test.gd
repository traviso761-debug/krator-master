extends SceneTree
## A raid on Esper fought for real (esper/es_fight.gd), headless:
##   <godot> --headless --path godot --script res://tests/esper_fight_test.gd
## The whole scene, the player stood by the outer gardens, the Bani Qaht sent at them. The lancers who sally and the
## raiders on foot are handed to the fight; what happens between them is the raid's outcome, and the sim's books take
## it as they take a roll. PASS or FAIL per check; any FAIL exits 1.
var scene: Node3D = null
var sim: Node = null
var frame := 0
var fails := 0
var passes := 0
var phase := 0
var t_real := 0.0
var saw_fight := false
var saw_active := false
var cap_seen := INF
var lancers := 0
var raiders := 0
var styles := {}
var riders_before := 0
var treasury_before := 0.0
var max_exchanges := 0
var fight: Node = null
var done_at := -1.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _finish() -> void:
	print("esper_fight_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _process(dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	t_real += dt
	if phase == 0:
		sim = scene.get("sim")
		if sim == null or scene.get("crowd") == null:
			print("SKIP  no sim or no crowd in this checkout")
			quit(0)
			return true
		# the roll, where nobody is there to see: the player far off
		var now: float = float(sim.get("clock_min"))
		var r: Dictionary = sim.call("make_raid", "fields", now + 34.0)
		ok("a raid on the outer gardens is laid", not r.is_empty() and (r["plots"] as Array).size() >= 3)
		if r.is_empty():
			_finish()
			return true
		var tp: Vector2 = r["target_pt"]
		sim.set("_viewer", Vector3(tp.x + 900.0, 0.0, tp.y))
		sim.set("_in_frame", true)
		ok("far from the player it would be rolled, not fought", not bool(sim.call("_fight_ready")))
		sim.set("_viewer", Vector3(tp.x, 0.0, tp.y))
		ok("... by the gardens it would be fought", bool(sim.call("_fight_ready")))
		sim.set("_in_frame", false)
		ok("... but not when the sim is only stepped, with no frame drawn", not bool(sim.call("_fight_ready")))
		# the player by the gardens, on the town's side of them where the lancers form up
		var town_side := (Vector2(0.0, -20.0) - tp).normalized()
		var stand := tp + town_side * 44.0
		scene.call("_place_walker", stand.x, stand.y)
		riders_before = int((sim.get("band") as Dictionary)["riders_now"])
		treasury_before = float((sim.get("money") as Dictionary)["treasury"])
		scene.set("clock_rate", 240.0)
		phase = 1
		return false
	var raid: Dictionary = sim.get("raid")
	if raid.is_empty():
		ok("the raid was fought before it was gone", false, "gone at phase %d" % phase)
		_finish()
		return true
	var st := str(raid["state"])
	fight = sim.get("fight")
	if phase == 1:
		if st == "fight":
			saw_fight = true
		if fight != null and bool(fight.get("active")):
			saw_active = true
			cap_seen = minf(cap_seen, float(sim.call("clock_cap")))
			lancers = maxi(lancers, int(fight.get("enlisted_lancers")))
			raiders = maxi(raiders, int(fight.get("enlisted_raiders")))
			var combat: Node = fight.get("combat")
			if combat != null:
				max_exchanges = maxi(max_exchanges, int(combat.get("exchanges")))
				for f_v: Variant in combat.get("fighters") as Array:
					var f: Dictionary = f_v
					styles[str(f["side"])] = (f["ai"] as KCombatAI).style
		if st == "contact" or st == "over":
			phase = 2
			done_at = t_real
		elif t_real > 520.0:
			ok("the raid comes to its fight and through it within seven minutes", false, "state %s, fight seen %s, active seen %s" % [st, str(saw_fight), str(saw_active)])
			_finish()
			return true
		return false
	if phase == 2:
		ok("with the player by the gardens the raid is not rolled: it goes to a fight", saw_fight)
		ok("lancers and raiders are handed to it", saw_active and lancers >= 1 and raiders >= 1, "%d lancers, %d raiders" % [lancers, raiders])
		ok("the lancers fight with their spears, the raiders with swords", str(styles.get("party", "")) == "polearm" and str(styles.get("foe", "")) == "sword", str(styles))
		ok("while it is fought the clock runs at 1x", is_equal_approx(cap_seen, KGamePace.game_min_per_s() * 60.0), "cap %.2f" % cap_seen)
		ok("blows are traded", max_exchanges >= 2, "%d exchanges" % max_exchanges)
		var outcome := str(raid["outcome"])
		ok("the fight's end is the raid's outcome, in the sim's words", bool(raid.get("live", false)) and outcome in ["broken", "tolled", "mauled"],
			"%s; %s" % [outcome, str((fight.get("log") as Array).back()) if fight != null and not (fight.get("log") as Array).is_empty() else "-"])
		var band: Dictionary = sim.get("band")
		var killed := int(raid.get("live_killed", 0))
		if outcome == "broken":
			ok("broken: the raiders who fell are the band's loss and the town's bounty", int(raid.get("killed", 0)) == maxi(1, killed)
				and int(band["riders_now"]) == maxi(6, riders_before - maxi(1, killed)) and float((sim.get("money") as Dictionary)["treasury"]) > treasury_before,
				"%d fell; the band %d -> %d" % [killed, riders_before, int(band["riders_now"])])
		else:
			ok("not broken: something was taken", not (raid["take"] as Dictionary).is_empty() or not (raid["burnt"] as Array).is_empty(), "take %s, burnt %d" % [str(raid["take"]), (raid["burnt"] as Array).size()])
		var rep: Dictionary = sim.call("ledger_report") if sim.has_method("ledger_report") else {"ok": true}
		ok("the town's books still close", bool(rep.get("ok", true)))
		# who stood is the sim's again; who fell lies where he fell, his slot his own
		var npcs: Array = (scene.get("crowd") as Node).get("npcs")
		var flagged := 0
		for e_v: Variant in npcs:
			if bool((e_v as Dictionary).get("fight", false)):
				flagged += 1
		var lying: Dictionary = fight.get("lying")
		ok("after it, only the fallen are still the fight's", flagged == lying.size() and (fight.get("pinned") as Dictionary).size() == lying.size() and (fight.get("bodies") as Dictionary).is_empty(),
			"%d still held, %d lying" % [flagged, lying.size()])
		var high := 0
		var heads := PackedStringArray()
		for s_v: Variant in lying.values():
			var le: Dictionary = npcs[int(s_v)]
			var lsk := (le["fig"] as KCharFigure).skeleton
			var hy := (lsk.global_transform * lsk.get_bone_global_pose(lsk.find_bone("Head")).origin).y - (le["actor"] as Node3D).global_position.y
			if hy > 0.75:
				high += 1
				# (what it is doing instead of lying: its clip, the clip it returns to, how far through)
				var lf := le["fig"] as KCharFigure
				heads.append("%.1f [%s -> %s, %.2f of %.2f s%s]" % [hy, lf._clip, lf.looping, lf.player.current_animation_position if lf.player.current_animation != "" else -1.0,
					lf.player.current_animation_length if lf.player.current_animation != "" else -1.0, ", playing" if lf.player.is_playing() else ""])
			else:
				heads.append("%.1f" % hy)
		# (the dead are the dead layer's bodies now, es_dead.gd: posed as they fell; only the wounded are still the fight's)
		var dead_figs := 0
		var dl: Node = sim.get("dead_layer")
		if dl != null:
			for b_v: Variant in (dl.get("bodies") as Dictionary).values():
				var bd: Node3D = b_v
				var bf: KCharFigure = bd.get("fig")
				if bf == null or bf.skeleton == null:
					continue
				dead_figs += 1
				var bsk := bf.skeleton
				var by := (bsk.global_transform * bsk.get_bone_global_pose(bsk.find_bone("Head")).origin).y - bd.global_position.y
				if by > 0.75:
					high += 1
				heads.append("%.1f (dead)" % by)
		ok("the fallen lie on the ground (no head higher than a knee), and are in sight", high == 0 and (lying.size() + dead_figs) > 0, "heads at %s m" % ", ".join(heads))
		var down: Dictionary = raid.get("down", {})
		var still := 0
		for a_v: Variant in sim.call("raider_actors") as Array:
			var a: Dictionary = a_v
			if str(a.get("group", "")) == "raider" and down.has(int(str(a["id"]).get_slice(".", 4))):
				still += 1
		ok("a raider who fell does not run back to his camel", still == 0, "%d down" % down.size())
		ok("the clock is let go again", is_inf(float(sim.call("clock_cap"))))
		phase = 3
		scene.set("clock_rate", 960.0)
		return false
	# the all-clear: the lancers who fell are up again, and the town goes back to its day
	if st == "over" or t_real > done_at + 120.0:
		var left := 0
		for id_v: Variant in (fight.get("lying") as Dictionary).keys():
			if str(id_v).begins_with("es.cit."):
				left += 1
		ok("at the all-clear no lancer is left lying", st == "over" and left == 0, "state %s, %d lying" % [st, left])
		_finish()
		return true
	return false
