extends SceneTree
## The people of one town are somebody, in the town itself (person_test.gd tries the registry and the crowd without a town), headless:
##   & <godot> --headless --path godot --script res://tests/town_people_test.gd '--' --town=esper|battered_port|kautoa|valapo|loj_twenny|erewhon
##   - every citizen has a name by a rule of a people this town has, of the sex of the body, and the same one asked again from nothing;
##   - the eye stands in the thick of them while the town's clock runs: nobody drawn changes his figure for another while he is drawn
##     (negative: dealt by who is nearest, as before 2026-12-28, they do);
##   - whoever is drawn wears his own record.
const KPerson := preload("res://krator/sim/town/kperson.gd")
const CULTURES := {"esper": ["dasri", "izani"], "battered_port": ["eternian", "yonni"], "kautoa": ["islanders", "islanders_w"], "valapo": ["islanders", "islanders_w"],
	"loj_twenny": ["tungang"], "erewhon": ["xanadu"]}
var fails := 0
var town := "esper"


func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	fails += int(not c)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.substr(7)
	_run()


func _run() -> void:
	var ad: RefCounted = (load("res://tests/sim/adapters/%s.gd" % ("kautoa" if town == "valapo" else town)) as GDScript).new()
	var scene: Node = (load(str(ad.call("scene_path"))) as PackedScene).instantiate()
	root.add_child(scene)
	for i in 10:
		await process_frame
	if not bool(ad.call("bind", scene)):
		ok(false, "%s has a sim" % town)
		quit(1)
		return
	var sim: Node = ad.get("sim")
	var cits: Array = sim.get("citizens")

	# who they are
	var t0 := Time.get_ticks_usec()
	var first: Array = []
	var names := {}
	var cult := {}
	var bad: Array = []
	for i in range(cits.size()):
		var r: Dictionary = sim.call("person", i)
		first.append(JSON.stringify(r))
		names[r["name"]] = int(names.get(r["name"], 0)) + 1
		cult[r["culture"]] = int(cult.get(r["culture"], 0)) + 1
		var nm := str(r["name"])
		if nm.strip_edges() == "" or nm.contains("?") or nm.contains(".cit.") or not str(r["body"]).ends_with("female" if str(r["sex"]) == "f" else "_male") \
				or (str((cits[i] as Dictionary)["age"]) == "child") != (int(r["years"]) < 14) or str(r["people"]) == "" or str(r["tier"]) == "":
			bad.append("%s %s" % [(cits[i] as Dictionary)["id"], nm])
	print("  %d people in %.0f ms: %s" % [cits.size(), (Time.get_ticks_usec() - t0) / 1000.0, cult])
	print("  such as ", range(0, cits.size(), maxi(1, cits.size() / 9)).map(func(i: int) -> String: return "%s (%s)" % [(sim.call("person", i) as Dictionary)["name"], KPerson.line(sim.call("person", i))]))
	ok(bad.is_empty() and cits.size() > 50, "every citizen has a name, a people, a dress, and the sex and age the town gave (%d wrong %s)" % [bad.size(), bad.slice(0, 4)])
	ok(cult.keys().all(func(k: String) -> bool: return k in CULTURES[town]), "named by the rules of the peoples who live here")
	print("  %d different names among them, the commonest borne by %d" % [names.size(), names.values().max()])
	KPerson.forget()
	var same := 0
	for i in range(cits.size() - 1, -1, -1):
		same += int(JSON.stringify(sim.call("person", i)) == str(first[i]))
	ok(same == cits.size(), "asked again from nothing, in another order, all are the same people (%d of %d)" % [same, cits.size()])

	# where the most of them stand
	var crowd: Node = sim.get("crowd")
	if crowd == null:
		ok(false, "the town has a crowd to draw them with")
		_end()
		return
	var specs: int = (crowd.get("spawn_specs") as Array).size()
	while (crowd.get("npcs") as Array).size() < specs:
		crowd.call("_spawn_next_batch", 4)
	var out: Array = []
	var going: Array = []                # those on their way: where they pass each other is the place to look
	var eye := Vector3.ZERO
	for tries in range(24):
		var there: Array = cits.filter(func(c: Dictionary) -> bool: return not _where(sim, c).is_empty())
		out = there.map(func(c: Dictionary) -> Vector3: return _where(sim, c)[0])
		going = there.filter(func(c: Dictionary) -> bool: return bool((sim.call("citizen_pos", c) as Dictionary).get("moving", false))).map(func(c: Dictionary) -> Vector3: return _where(sim, c)[0])
		if out.size() >= 25 and going.size() >= 12:
			break
		ad.call("step", 30.0)
	var most := -1
	for k in range(0, out.size(), maxi(1, out.size() / 60)):
		var near := func(p: Vector3) -> bool: return p.distance_to(out[k]) < 45.0
		var n: int = mini(20, out.filter(near).size()) + 5 * going.filter(near).size()
		if n > most:
			most = n
			eye = out[k]
	print("  %d out of doors, %d of them on their way; the eye where most of those are (%d)" % [out.size(), going.size(), most])

	# the clock runs a second at a time, the figures dealt anew each time
	var held := {}
	var rank := {}
	var changed := 0
	var by_rank := 0
	var wrong := 0
	var seen := {}
	var drawn := 0
	var walk_t := Time.get_ticks_usec()
	var npcs: Array = crowd.get("npcs")
	for step in range(200):
		if sim.has_method("_update_embodiment"):
			ad.call("step", 0.1)
			sim.call("_update_embodiment", eye, 0.05, step % 2 == 0)
		else:                             # (Erehwon's clock and figures go together, dealt anew each 0.45 s)
			var m: float = float(sim.get("clock_min")) + 0.1
			sim.call("tick_frame", 0.25, floorf(m / 1440.0), fmod(m, 1440.0) / 60.0, eye)
		if eye.y == 0.0 and not (sim.get("_slot_to_cit") as Dictionary).is_empty():
			eye.y = ((npcs[(sim.get("_slot_to_cit") as Dictionary).keys()[0]] as Dictionary)["world_pos"] as Vector3).y + 1.7
		var now: Dictionary = (sim.get("_slot_to_cit") as Dictionary).duplicate()
		var at := {}
		var order: Array = []
		for s: int in now:
			at[now[s]] = s
			var w: Vector3 = (npcs[s] as Dictionary).get("world_pos", Vector3.ZERO)
			order.append([Vector2(w.x - eye.x, w.z - eye.z).length(), now[s]])
			if ((npcs[s] as Dictionary)["actor"] as Node3D).visible:
				drawn += 1
				seen[now[s]] = s
				wrong += int(str((npcs[s] as Dictionary).get("who", "")) != str(now[s]))
		for s: int in held:
			changed += int(at.has(held[s]) and at[held[s]] != s)
		order.sort()
		var r2 := {}
		for i in order.size():
			r2[order[i][1]] = i
		for id: String in r2:
			by_rank += int(rank.has(id) and rank[id] != r2[id])
		held = now
		rank = r2
	print("  200 looks, %.1f ms each with the town's clock; %d people drawn in all, %d figures at the last, %d dressed" % [(Time.get_ticks_usec() - walk_t) / 200000.0, seen.size(), held.size(), int(crowd.get("dressed_n"))])
	ok(drawn > 200 and wrong == 0, "whoever is drawn is dressed as himself (%d looks at a figure, %d wrong)" % [drawn, wrong])
	ok(changed == 0, "nobody changes his figure while he is drawn (%d)" % changed)
	ok(by_rank > 0, "  negative: dealt by who is nearest, they would have (%d times)" % by_rank)
	var other := 0
	var looked := 0
	for s: int in held:
		var e: Dictionary = npcs[s]
		if str(e.get("who", "")) != str(held[s]) or not (e["fig"] is KCharFigure):
			continue
		looked += 1
		var want: Dictionary = crowd.call("_record_of", sim.call("_look_of", held[s]), s, (e["fig"] as KCharFigure).kit)
		other += int(JSON.stringify(want, "", true) != JSON.stringify((e["fig"] as KCharFigure).record, "", true))
	ok(looked > 0 and other == 0, "and wears what his record says (%d looked at, %d otherwise)" % [looked, other])
	_end()


## [where he stands], or [] when he is not out to be seen
func _where(sim: Node, c: Dictionary) -> Array:
	if bool(c.get("dead", false)) or c.has("hero"):
		return []
	var cp: Dictionary = sim.call("citizen_pos", c)
	if cp.has("pos3"):
		return [cp["pos3"]] if bool(cp["drawn"]) else []
	return [Vector3((cp["pos"] as Vector2).x, 0.0, (cp["pos"] as Vector2).y)] if bool(cp.get("outdoor", false)) else []


func _end() -> void:
	print("town_people_test %s: %d failed" % [town, fails])
	quit(0 if fails == 0 else 1)
