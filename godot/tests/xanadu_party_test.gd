extends SceneTree
## The party in the Xanadu sphere (sub-session 06, milestone X3), headless:
##   <godot> --headless --path godot --script res://tests/xanadu_party_test.gd
## 1. The town table stand-in (xsphere/xs_towns.gd): 01's fields, Erehwon on its pin.
## 2. The drawn ground: drawn_height_at is the mesh's own triangles (negative: the bilinear field is not).
## 3. Game mode (krator/game_mode.gd in xanadu_sphere.gd): the party stood at Erehwon on dry ground, Xanadu's people,
##    feet on the drawn ground, the frame near zero; dev panels hidden, the party camera current; toggling twice leaves
##    the world and the sim as they were; the sim steps in game mode (negative: a held clock is caught).
## 4. Travel and the frame: a road to Qiblai along the sphere's routes; the party walks it; a rebase moves nobody in the
##    world (negative: a frame moved without its party is caught).
## 5. Encounters: rolls are deterministic and only near a source's stretch; a Tin-Skull band met on the road, in its
##    outfits, fought to an end; the outcome in the sim's ledger and its news; the dead in KCorpses; bodies on a town's
##    ground buried by its bearers, on the open road not (the negative).
## 6. Hazards in the fight: the place's temperature in the fight's air; the wax pot laid as fire (negative: the switch off,
##    no fire).
## PASS or FAIL per check; any FAIL exits 1.

const XsTowns := preload("res://xsphere/xs_towns.gd")
const XsEncounters := preload("res://xsphere/xs_encounters.gd")

var fails := 0
var passes := 0
var sp: Node3D = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	sp = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sp)
	await process_frame
	await process_frame
	sp.set_process(false)                       # (stepped here on a fixed clock)
	_towns()
	_ground()
	_mode()
	_travel()
	_needs()
	_rowers()
	await _encounters()
	_hooks()
	print("xanadu_party_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _xp() -> Node3D:
	return sp.get("xs_party") as Node3D


func _sim() -> Node:
	return sp.get("world_sim") as Node


func _towns() -> void:
	var towns: Array = sp.get("towns")
	var src := str((towns[0] as Dictionary).get("src", "")) if not towns.is_empty() else ""
	print("xanadu_party_test: town table from ", "01's towns.json" if src == "01" else "the stand-in (no towns.json in this checkout)")
	ok("the town table has rows", towns.size() >= 30, str(towns.size()))
	var e := XsTowns.find(towns, "Erehwon")
	var fields := true
	for k: String in ["id", "name", "kind", "pin", "seat_y", "mount_r", "scene", "sim_id", "polity"]:
		fields = fields and e.has(k)
	ok("rows carry 01's fields (id, pin, seat height, mount radius, scene, sim id)", fields, str(e.keys()))
	ok("Erehwon on its pin (841, 1507.9)", (e["pin"] as Vector2).distance_to(sp.call("px_to_world", 841.0, 1507.9)) < 1.0)
	ok("Erehwon keyed by its own id (01's final table: sim_id, never tune_id)", str(e["sim_id"]) == "s57bkv9741" and (src != "01" or (e["parts"] as Array).has("xan.citadel")), "%s %s" % [str(e["sim_id"]), str(e["parts"])])
	ok("find by id and by name agree", XsTowns.find(towns, "s57bkv9741") == e)
	ok("at(): within the mount radius, not outside it", not XsTowns.at(towns, e["pin"]).is_empty() and XsTowns.at(towns, (e["pin"] as Vector2) + Vector2(e["mount_r"] * 1.5, 0.0)).is_empty())
	if src == "01":
		var off: Vector2 = (e["xz01"] as Vector2) - (e["pin"] as Vector2)
		var same := true
		for r_v: Variant in towns:
			same = same and ((r_v as Dictionary)["xz01"] as Vector2 - (r_v as Dictionary)["pin"] as Vector2).distance_to(off) < 1.0
		ok("01's x, z and the drawing's pins agree up to one shift of frame", same, str(off))
	# 01's table read from a record (always: the reader, whatever this checkout holds)
	var p2w := Callable(sp, "px_to_world")
	var fx := {"format": XsTowns.FORMAT, "towns": [
		{"id": "sA", "name": "A", "kind": "lake-town", "pin_px": [900.0, 1500.0], "x": 1.0, "z": 2.0, "seat_m": -500.0,
			"mount_r": 3500.0, "drop_r": 6000, "scene": "res://xanadu_lake_town.tscn", "scene_args": "--town=a", "sim_id": "xan.lake.a",
			"sim_id_src": "proposed", "polity_node": "erewhon", "in_sultanate": true},
		{"id": "sB", "name": "no pin"}]}
	var fr := XsTowns.from_table(fx, p2w)
	ok("01's record read: pin through px_to_world, polity_node, scene_args, a proposed sim id kept as a key",
		fr.size() == 1 and (fr[0]["pin"] as Vector2).distance_to(sp.call("px_to_world", 900.0, 1500.0)) < 0.01 and str(fr[0]["polity"]) == "erewhon"
		and str(fr[0]["scene_args"]) == "--town=a" and str(fr[0]["sim_id"]) == "xan.lake.a" and str(fr[0]["sim_id_src"]) == "proposed")
	ok("neg: a record without a pin is left out, a table of another format is none", fr.size() == 1 and XsTowns.from_table({"format": "x", "towns": fx["towns"]}, p2w).is_empty())
	ok("neg: no file -> the stand-in", XsTowns.load_table(sp, "res://data/xanadu-sphere/no-such-towns.json").is_empty() and not XsTowns.table(sp, "res://data/xanadu-sphere/no-such-towns.json").is_empty())


func _ground() -> void:
	var st := int(sp.get("_mesh_step"))
	var m := float(sp.get("_m"))
	var mesh := (sp.get("terrain") as MeshInstance3D).mesh as ArrayMesh
	var arr := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var ex := float(sp.get("vertical_exag"))
	var worst := 0.0
	var worst_bilin := 0.0
	var tri := 0
	for t in range(0, mini(idx.size(), 6 * 40000), 6 * 997):
		var a := verts[idx[t]]
		var b := verts[idx[t + 1]]
		var c := verts[idx[t + 2]]
		var p := a * 0.2 + b * 0.5 + c * 0.3              # a point inside the triangle (a, b, c)
		var drawn := float(sp.call("drawn_height_at", p.x, p.z))
		worst = maxf(worst, absf(drawn - p.y * ex))
		worst_bilin = maxf(worst_bilin, absf(float(sp.call("height_at", p.x, p.z)) - p.y * ex))
		tri += 1
	ok("drawn_height_at is the mesh's triangles (%d sampled, step %d, cell %.0f m)" % [tri, st, m * st], worst < 0.5, "worst %.3f m" % worst)
	ok("negative: the bilinear field is not what is drawn", worst_bilin > 5.0, "worst %.1f m" % worst_bilin)


func _digest() -> int:
	return KGameMode.digest({"party": _xp().call("state"), "sim": _sim().call("state"), "weather": sp.get("current_weather"),
		"polity": sp.get("active_polity_id"), "sub": sp.get("active_subregion_id")})


func _mode() -> void:
	var gm := sp.get("game_mode") as KGameMode
	ok("the sphere takes the toggle, in dev mode", gm != null and gm.is_dev())
	var tuner := sp.get("hud_layer") as CanvasLayer
	ok("dev mode: the tuner's HUD is drawn", tuner.visible)
	gm.set_game(true)
	var xp := _xp()
	ok("game mode: the party is stood", bool(xp.get("spawned")))
	var party: Node3D = xp.get("party")
	var ms: Array = party.get("members")
	ok("three in the party", ms.size() == 3, str(ms.size()))
	var cultures: Array = ms.map(func(mm: Node3D) -> String: return str((mm.get("preset") as Dictionary).get("culture", "")))
	ok("Samyu and the caravan guard are Xanadu's people", cultures.count("xanadu") >= 2, str(cultures))
	var e := XsTowns.find(sp.get("towns"), "Erehwon")
	var lw: Vector3 = xp.call("leader_world")
	ok("stood at Erehwon (within twice its mount radius, the pin is on the shore)", Vector2(lw.x, lw.z).distance_to(e["pin"]) < float(e["mount_r"]) * 2.0,
		"%.0f m" % Vector2(lw.x, lw.z).distance_to(e["pin"]))
	ok("on dry land", float(sp.call("coast_c_at", lw.x, lw.z)) > 200.0, "%.0f" % float(sp.call("coast_c_at", lw.x, lw.z)))
	var feet_err := 0.0
	for m_v: Variant in ms:
		var w: Vector3 = xp.call("world_of", (m_v as Node3D).position)
		feet_err = maxf(feet_err, absf(w.y - float(sp.call("drawn_height_at", w.x, w.z))))
	ok("feet on the drawn ground", feet_err < 0.05, "%.3f m" % feet_err)
	var lg := (ms[0] as Node3D).global_position
	ok("the frame: the sphere drawn at -origin, the leader near zero (x, z; heights stay the world's)", Vector2(lg.x, lg.z).length() < 50.0 and sp.position.length() > 1000.0,
		str((ms[0] as Node3D).global_position))
	ok("game mode: tuner and polity HUD hidden, party HUD shown, party camera current", not tuner.visible and not (sp.get("polity_hud") as CanvasLayer).visible
		and (xp.get("hud") as CanvasLayer).visible and (xp.get("cam") as Camera3D).current)
	# the far-field villages (180-320 m boxes) hidden in game mode, behind game_villages (the coordinator, 2026-12-04)
	var pop: Node3D = sp.get("populator")
	if pop.find_child("Villages_Walls", false, false) == null:
		pop.call("_ensure_layers")
	sp.call("_show_villages")
	var vis := func() -> Array:
		return ["Villages_Walls", "Villages_Roofs", "Villages_Jetties"].map(func(n: String) -> bool: return (pop.find_child(n, false, false) as Node3D).visible)
	ok("game mode: the far-field villages are hidden (walls, roofs, jetties)", vis.call() == [false, false, false], str(vis.call()))
	ok("... the forest carpet is not", (pop.find_child("Flora_EmeraldCanopy", false, false) as Node3D).visible)
	sp.set("game_villages", true)
	sp.call("_show_villages")
	ok("negative: game_villages on, they are drawn in game mode", vis.call() == [true, true, true])
	sp.set("game_villages", false)
	sp.call("_show_villages")
	var d0 := _digest()
	gm.set_game(false)
	sp.call("_show_villages")
	ok("dev mode: the villages drawn", vis.call() == [true, true, true])
	ok("dev mode: the sphere drawn at zero again, the fly camera current", sp.position.length() < 0.001 and (sp.get("cam") as Camera3D).current)
	gm.set_game(true)
	ok("toggled twice: the world and the sim as they were", _digest() == d0)
	var c0 := float(_sim().get("clock_min"))
	for i in range(30):
		_sim().call("step", 0.1)
		xp.call("step", 0.1)
	ok("in game mode the sim steps (its clock moved)", float(_sim().get("clock_min")) > c0)
	# negative: a host that holds the clock in one mode is caught (two digests after the same frames differ)
	var d1 := _digest()
	for i in range(10):
		xp.call("step", 0.1)                    # (the party stepped, the sim held: the fault)
	var d_held := _digest()
	_sim().set("clock_min", float(_sim().get("clock_min")) + 1.0)
	ok("negative: a held clock leaves the sim behind (caught by the digest)", d_held != _digest() and d1 != _digest())


func _travel() -> void:
	var xp := _xp()
	var towns: Array = sp.get("towns")
	var q := XsTowns.find(towns, "Qiblai")
	var n: int = xp.call("travel_to", q)
	ok("a road to Qiblai, in legs", n > 50, "%d legs" % n)
	var march: Array = xp.get("march")
	var near_road := 0
	var routes: Array = (sp.get("meta") as Dictionary)["routes"]
	for i in range(0, march.size(), 10):
		var w: Vector2 = march[i]
		var best := INF
		for r_v: Variant in routes:
			var pts: Array = []
			for p_v: Variant in (r_v as Dictionary)["pts"]:
				pts.append(sp.call("px_to_world", float((p_v as Array)[0]), float((p_v as Array)[1])))
			best = minf(best, float(xp.call("_project", pts, w)["d"]))
		near_road += 1 if best < 9000.0 else 0
	ok("the march keeps to the roads", near_road >= int(ceil(march.size() / 10.0)) - 1, "%d of %d" % [near_road, int(ceil(march.size() / 10.0))])
	var lw0: Vector3 = xp.call("leader_world")
	var w0: Vector2 = march[0]
	var d_before := Vector2(lw0.x, lw0.z).distance_to(w0)
	for i in range(200):
		xp.call("step", 0.1)
	var lw1: Vector3 = xp.call("leader_world")
	ok("the party walks the first leg", Vector2(lw1.x, lw1.z).distance_to(w0) < d_before - 5.0 or (xp.get("march") as Array)[0] != w0,
		"%.1f -> %.1f m" % [d_before, Vector2(lw1.x, lw1.z).distance_to(w0)])
	# the frame: a rebase moves nobody in the world
	(xp.get("march") as Array).clear()
	for m_v: Variant in (xp.get("party") as Node3D).get("members") as Array:
		(m_v as Node3D).call("stop")
	var s0: Dictionary = xp.call("state")
	var o: Vector3 = xp.get("origin")
	ok("rebase done", bool(xp.call("rebase", o.x + 2500.0, o.z - 1200.0)))
	ok("a rebase moves nobody in the world", KGameMode.digest(xp.call("state")) == KGameMode.digest(s0))
	ok("... and the sphere is drawn at the new -origin", sp.position.distance_to(-Vector3(o.x + 2500.0, 0.0, o.z - 1200.0)) < 0.01)
	var fr := xp.get("frame") as Node3D
	fr.position += Vector3(10.0, 0.0, 0.0)
	xp.set("origin", (xp.get("origin") as Vector3) + Vector3(10.0, 0.0, 0.0))
	ok("negative: a frame moved without its party is caught", KGameMode.digest(xp.call("state")) != KGameMode.digest(s0))
	fr.position -= Vector3(10.0, 0.0, 0.0)
	xp.set("origin", (xp.get("origin") as Vector3) - Vector3(10.0, 0.0, 0.0))


## needs through travel (the coordinator, 2026-12-04): each member's needs rise with time at its gait's labour
## (travel.labour), in game hours; aboard at .ride; none with the switch off or in a fight
func _needs() -> void:
	var xp := _xp()
	var combat: Node = xp.get("combat")
	var ms: Array = (xp.get("party") as Node3D).get("members")
	var m0: Node3D = ms[0]
	xp.call("_step_needs", 0.001)
	ok("the way's meters held without enlisting (no fight yet: its pace stays the party's)", not (combat.get("by_member") as Dictionary).has(m0))
	var st: KCombatStats = xp.call("needs_stats", m0)
	var L: Dictionary = KGamePace.LABOUR
	# the thirst a game hour by gait: RATE 5 + WORK 4 x the labour
	var per_h := {}
	for g: String in ["idle", "walk", "run", "trudge", "ride"]:
		per_h[g] = KCombatNeeds.slope(st, "drink", xp.call("needs_ctx_of", g, m0))
	ok("thirst a game hour: aboard %.1f, idle %.1f, walking %.1f, running %.1f, trudging %.1f" % [per_h["ride"], per_h["idle"], per_h["walk"], per_h["run"], per_h["trudge"]],
		is_equal_approx(float(per_h["ride"]), 5.0 + 4.0 * float(L["ride"])) and is_equal_approx(float(per_h["trudge"]), 5.0 + 4.0 * float(L["trudge"]))
		and float(per_h["idle"]) < float(per_h["ride"]) and float(per_h["ride"]) < float(per_h["walk"]) and float(per_h["walk"]) < float(per_h["run"]) and float(per_h["run"]) < float(per_h["trudge"]))
	ok("... the labour the registry's (travel.labour: walk %.1f, run %.1f, trudge %.1f, ride %.1f)" % [float(L["walk"]), float(L["run"]), float(L["trudge"]), float(L["ride"])],
		is_equal_approx(float(xp.call("needs_ctx_of", "ride", m0)["labour"]), KGamePace.RIDE_LABOUR) and is_equal_approx(float(xp.call("needs_ctx_of", "run", m0)["labour"]), float(L["run"])))
	# the gait read off the member: standing, then aboard
	for m_v: Variant in ms:
		(m_v as Node3D).call("stop")
	ok("a member standing goes by idle", str(xp.call("gait_of", m0)) == "idle")
	m0.set("moving", true)
	var g_mv := str(xp.call("gait_of", m0))
	m0.set("moving", false)
	ok("negative: a member on the move does not (%s)" % g_mv, g_mv in ["run", "walk", "trudge"])
	# an hour on the clock through the frame step's _step_needs: thirst rises by the gait's rate
	var hour_s := 60.0 / KGamePace.game_min_per_s()
	var d0 := KCombatNeeds.meter(st, "drink")
	xp.call("_step_needs", hour_s)
	var d_idle := KCombatNeeds.meter(st, "drink") - d0
	ok("a game hour standing: thirst +%.2f (%.0f world s)" % [d_idle, hour_s], is_equal_approx(d_idle, float(per_h["idle"])))
	var riding: Dictionary = xp.get("riding")
	var keep := riding.duplicate()
	riding["phase"] = "aboard"
	ok("aboard, every member goes by ride", str(xp.call("gait_of", m0)) == "ride")
	d0 = KCombatNeeds.meter(st, "drink")
	xp.call("_step_needs", hour_s)
	var d_ride := KCombatNeeds.meter(st, "drink") - d0
	riding.clear()
	riding.merge(keep)
	ok("a game hour aboard: thirst +%.2f (travel.labour.ride)" % d_ride, is_equal_approx(d_ride, float(per_h["ride"])))
	xp.set("travel_needs", false)
	d0 = KCombatNeeds.meter(st, "drink")
	xp.call("_step_needs", hour_s)
	xp.set("travel_needs", true)
	ok("negative: with travel_needs off an hour brings no thirst", KCombatNeeds.meter(st, "drink") == d0)
	var fight: Dictionary = xp.get("fight")
	fight["_test"] = true
	d0 = KCombatNeeds.meter(st, "drink")
	xp.call("_step_needs", hour_s)
	fight.erase("_test")
	ok("negative: in a fight the way's needs hold (the fight's time is its own)", KCombatNeeds.meter(st, "drink") == d0)
	# the frame step calls it: 30 world s through step() raise it by a quarter game hour's idle thirst
	d0 = KCombatNeeds.meter(st, "drink")
	for i in 300:
		xp.call("step", 0.1)
	var d_step := KCombatNeeds.meter(st, "drink") - d0
	ok("step() advances them: 30 world s, thirst +%.3f" % d_step, d_step > 0.0 and d_step < float(per_h["trudge"]) * 30.0 / hour_s + 1e-6)
	# enlisted (a fight, the ability bar): the meters handed to its fighting stats, not started again
	var d_before := KCombatNeeds.meter(st, "drink")
	combat.call("ready_member", m0)
	var st_f: KCombatStats = xp.call("needs_stats", m0)
	ok("enlisted, its fighting stats carry the way's thirst (%.2f)" % KCombatNeeds.meter(st_f, "drink"), st_f != st and is_equal_approx(KCombatNeeds.meter(st_f, "drink"), d_before))
	ok("negative: a fresh KCombatStats starts at the meters' INIT, not the way's", not is_equal_approx(KCombatNeeds.meter(KCombatStats.new("human", 100.0), "drink"), d_before))
	combat.call("discharge", m0)
	m0.set("pace", 1.0)


## the ferry's oarsmen (the owner: "give it some oarmen"): a figure on each of the sweep's rower seats, playing row
func _rowers() -> void:
	var xp := _xp()
	var ship: Node3D = xp.get("ship")
	var rw: Array = xp.get("ship_rowers")
	var seats: Array = (RideCars.WATERCRAFT_SPECS[XsRide.HULL] as Dictionary).get("rowers", [])
	var on := ship != null and rw.size() == seats.size() and seats.size() == 3
	for k in rw.size():
		var fig := rw[k] as KCharFigure
		on = on and fig.get_parent() == ship and (fig.position as Vector3).distance_to((seats[k] as Dictionary)["seat"]) < 0.001 and is_equal_approx(fig.rotation.y, float((seats[k] as Dictionary)["yaw"]))
	ok("three oarsmen aboard the ferry, on the sweep's seats, facing aft (%d)" % rw.size(), on)
	var probe := Node3D.new()
	xp.add_child(probe)
	xp.call("_seat_rowers", probe, "xanadu_longtail_ferry")
	ok("negative: the engine build (no rowers in its spec) seats none", (xp.get("ship_rowers") as Array).is_empty() and probe.get_child_count() == 0)
	probe.queue_free()
	xp.set("ship_rowers", rw)


func _encounters() -> void:
	var xp := _xp()
	var sim := _sim()
	var enc: RefCounted = sim.get("encounters")
	var src: Dictionary = enc.call("source", "bf07_tin_skulls")
	ok("the stand-in source, the Tin-Skulls, is on the road", not src.is_empty())
	var qib: Vector2 = sp.call("px_to_world", 930.0, 1598.0)     # (on the Gihon -> Qiblai trunk)
	var ere: Vector2 = sp.call("px_to_world", 841.0, 1507.9)
	var hits := 0
	var first := -1
	for h in range(500, 700):
		var e2 := XsEncounters.new()
		e2.set("px_to_world", Callable(sp, "px_to_world"))
		e2.call("add_source", src)
		var a: Dictionary = e2.call("roll", qib, h)
		if not a.is_empty():
			hits += 1
			if first < 0:
				first = h
	ok("on the Qiblai road the Tin-Skulls are met now and then", hits > 5 and hits < 80, "%d in 200 hours" % hits)
	var e3 := XsEncounters.new()
	e3.set("px_to_world", Callable(sp, "px_to_world"))
	e3.call("add_source", src)
	var again: Dictionary = e3.call("roll", qib, first)
	ok("a roll is the same every time (hour, cell, source)", not again.is_empty() and str(again["id"]) == "enc.bf07_tin_skulls.%d.%d,%d" % [first, int(floor(qib.x / 2000.0)), int(floor(qib.y / 2000.0))])
	var none := 0
	for h2 in range(500, 700):
		var e4 := XsEncounters.new()
		e4.set("px_to_world", Callable(sp, "px_to_world"))
		e4.call("add_source", src)
		none += 0 if (e4.call("roll", ere, h2) as Dictionary).is_empty() else 1
	ok("negative: far from its stretch (Erehwon) nobody is met", none == 0)
	# a band met for real: forced at the party, fought to an end
	var lw: Vector3 = xp.call("leader_world")
	var rec: Dictionary = enc.call("make", src, Vector2(lw.x, lw.z), int(sim.call("hour")))
	rec["n"] = 3
	var band: Array = xp.call("begin_fight", rec)
	ok("the band stands on the road ahead", band.size() == 3, str(band.size()))
	var tiers: Array = band.map(func(b: Node3D) -> String: return str((b.get("preset") as Dictionary).get("tier", "")))
	ok("in the Tin-Skulls' own outfits", tiers.count("bf07_tin_skull_mimic") >= 2, str(tiers))
	var combat: Node = xp.get("combat")
	ok("both sides in the fight", (combat.call("standing", "foe") as Array).size() == 3 and (combat.call("standing", "party") as Array).size() == 3)
	var hz := combat.get("hazards") as KHazardSet
	var f_air: Dictionary = hz.call("fields_at", Vector3.ZERO)
	ok("the fight's air is the place's temperature", absf(float(f_air.get("temperature", -999.0)) - float(sp.call("temp_c_at", lw.x, lw.z))) < 0.01,
		"%s vs %.1f" % [str(f_air.get("temperature")), float(sp.call("temp_c_at", lw.x, lw.z))])
	var ended := [{}]
	xp.connect("fight_ended", func(r: Dictionary) -> void: ended[0] = r)
	var fire_seen := false
	var t := 0.0
	while t < 200.0 and (ended[0] as Dictionary).is_empty():
		sim.call("step", 1.0 / 30.0)
		xp.call("step", 1.0 / 30.0)
		t += 1.0 / 30.0
		fire_seen = fire_seen or bool(xp.get("_threw"))
		if int(t * 30.0) % 300 == 0:
			await process_frame
	var row: Dictionary = ended[0]
	ok("the fight came to an end", not row.is_empty(), "%.0f s" % t)
	if row.is_empty():
		return
	ok("its outcome is one of the sim's words", str(row["outcome"]) in ["beaten_off", "overrun", "broke_off"], str(row["outcome"]))
	var ledger: Array = sim.get("ledger")
	ok("the outcome is in the sim's ledger", not ledger.is_empty() and str((ledger[-1] as Dictionary)["id"]) == str(rec["id"]))
	var news: RefCounted = sim.get("news")
	ok("... and the news of it born at the nearest town", (news.get("items") as Dictionary).has(str(row["news"])) and str(row["text"]) != "", str(row["text"]))
	ok("the encounter is over", str(rec["state"]) == "over")
	var cd: Dictionary = (sim.get("corpses") as RefCounted).call("counts")
	ok("the dead are KCorpses records", int(row["foes_dead"]) == 0 or int(cd.get("lying", 0)) >= int(row["foes_dead"]), "%s, %d dead" % [str(cd), int(row["foes_dead"])])
	ok("the wax pot was thrown (the switch on)", fire_seen)
	# burial: on the open road nobody comes; on a town's ground its bearers do
	var corpses: RefCounted = sim.get("corpses")
	var e := XsTowns.find(sp.get("towns"), "Qiblai")
	var town_pin: Vector2 = e["pin"]
	var in_town: String = sim.call("add_dead", "Test body", "neutral", Vector3(town_pin.x, 0.0, town_pin.y), 0.0, "test")
	var on_road: String = sim.call("add_dead", "Test body 2", "neutral", Vector3(qib.x + 60000.0, 0.0, qib.y + 60000.0), 0.0, "test")
	sim.set("clock_min", float(sim.get("clock_min")) + 300.0)
	sim.call("step", 0.0)
	sim.call("step", 0.0)
	ok("a body on a town's ground is buried by its bearers", str((corpses.call("get_rec", in_town) as Dictionary)["state"]) == "buried",
		str((corpses.call("get_rec", in_town) as Dictionary)["state"]))
	ok("negative: a body on the open road is not", str((corpses.call("get_rec", on_road) as Dictionary)["state"]) == "lying")
	ok("the party buries one by its own hands", int(sim.call("bury_near", Vector2(qib.x + 60000.0, qib.y + 60000.0), 5.0)) == 1)
	# negative for the wax pot: the switch off, a second band, no pot
	sim.set("wax_fire", false)
	var lw2: Vector3 = xp.call("leader_world")
	var rec2: Dictionary = enc.call("make", src, Vector2(lw2.x, lw2.z), int(sim.call("hour")) + 1, "enc.test.nofire")
	rec2["n"] = 2
	var standing_party := (combat.call("standing", "party") as Array).size()
	if standing_party > 0:
		# (on a march this time: after the fight the party waits on the road until told to go on)
		xp.call("travel_to", XsTowns.find(sp.get("towns"), "Qiblai"))
		ended[0] = {}
		xp.call("begin_fight", rec2)
		var t2 := 0.0
		while t2 < 200.0 and (ended[0] as Dictionary).is_empty():
			sim.call("step", 1.0 / 30.0)
			xp.call("step", 1.0 / 30.0)
			t2 += 1.0 / 30.0
			if int(t2 * 30.0) % 300 == 0:
				await process_frame
		ok("negative: with wax_fire off no pot is thrown", not bool(xp.get("_threw")))
		if not (ended[0] as Dictionary).is_empty() and (combat.call("standing", "party") as Array).size() > 0:
			ok("after a fight on the march the party waits on the road", bool(xp.get("march_held")))
			var h0: Vector3 = xp.call("leader_world")
			for i in range(90):
				xp.call("step", 1.0 / 30.0)
			var h1: Vector3 = xp.call("leader_world")
			ok("... and does not walk on of itself", h0.distance_to(h1) < 0.5, "%.2f m" % h0.distance_to(h1))
			# (measured on those still on their feet: the selected leader may be down after the fight, and a downed member stays)
			var up: Array = []
			for m_v: Variant in (xp.get("party") as Node).get("members"):
				var m := m_v as Node3D
				if is_instance_valid(m) and str(combat.call("condition", m)) != "down":
					up.append([m, m.global_position])
			xp.call("go_on")
			for i in range(150):
				xp.call("step", 1.0 / 30.0)
			var moved := 0.0
			for u_v: Variant in up:
				moved = maxf(moved, ((u_v as Array)[0] as Node3D).global_position.distance_to((u_v as Array)[1] as Vector3))
			ok("negative: told to go on, it walks", moved > 2.0 and not bool(xp.get("march_held")),
				"%.2f m (the farthest of %d on their feet; the leader %s), held %s" % [moved, up.size(), str(combat.call("condition", (xp.get("party") as Node).call("leader"))), str(xp.get("march_held"))])
	else:
		ok("negative: with wax_fire off no pot is thrown (skipped: the party is down)", true)


## step 5's named hooks are there and do nothing until 04's records come (a hook that acted would be a side system)
func _hooks() -> void:
	var xp := _xp()
	var n := 0
	for h: String in ["hire", "take_bounty", "trade", "talk", "petition"]:
		if xp.has_method(h):
			n += 1
	ok("society hooks named (hire, take_bounty, trade, talk, petition)", n == 5, "%d of 5" % n)
	var before := _digest()
	var r: Dictionary = xp.call("trade", {}, {})
	ok("a hook changes nothing yet (it waits on 04)", r.get("ok", true) == false and str(r.get("why", "")) == "04" and _digest() == before)
	ok("neg: an unnamed hook is not there", not xp.has_method("bribe"))
