extends SceneTree
## Travel in the Xanadu sphere (D12, the owner 2026-12-03: "'fast travel' = speeding up the game clock +/- hitching a
## ride on a ship or other transport"; "player can set clock with multiple levels of speed, like kenshi"; "there is no
## instant teleport travel except maybe a high level relic"), headless, two spheres side by side:
##   the clock sped up walks the same world as a plain walk, only in fewer frames (the sim's state and the party's equal;
##   negative: a speed-up that skips the sim's steps is caught); an encounter drops the clock back (or pauses it), a fight
##   is capped; the lake ferry (xsphere/xs_ride.gd on KRide) is boarded only where it calls (negatives: a town with no
##   quay, a world with no transport, a stop it does not make), ridden on the water and left at its stop on dry land;
##   aboard, only the water's encounters (negative: the road's bands are not met on the lake), fought on the deck as it
##   sails; the relic's teleport is a hook that refuses (off, not a relic, not built).
##   <godot> --headless --path godot -s res://tests/xanadu_travel_test.gd

const XsTowns := preload("res://xsphere/xs_towns.gd")
const XsEncounters := preload("res://xsphere/xs_encounters.gd")
const KMember := preload("res://krator/party/kparty_member.gd")

var passes := 0
var fails := 0
var A: Node3D = null
var B: Node3D = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _sphere() -> Node3D:
	var s := (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(s)
	return s


func _run() -> void:
	A = _sphere()
	B = _sphere()
	await process_frame
	await process_frame
	for s: Node3D in [A, B]:
		s.set_process(false)
		(s.get("game_mode") as KGameMode).set_game(true)
	_speed_up()
	_pace()
	_drop_back()
	_ride()
	_relic()
	_origin()
	print("xanadu_travel_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _xp(s: Node3D) -> Node3D:
	return s.get("xs_party") as Node3D


func _sim(s: Node3D) -> Node:
	return s.get("world_sim") as Node


func _clock(s: Node3D) -> KGameClock:
	return s.get("game_clock") as KGameClock


func _digest(s: Node3D) -> int:
	return KGameMode.digest({"party": _xp(s).call("state"), "sim": _sim(s).call("state")})


func _frames(s: Node3D, n: int, dt: float = 0.05) -> void:
	for i in n:
		_clock(s).advance(dt, Callable(s, "step_world"))


# ------------------------------------------------------------------------------------------------------- the speed-up
func _speed_up() -> void:
	var ca := _clock(A)
	var cb := _clock(B)
	ok("the sphere has the shared clock control, in its KGameMode", ca != null and (A.get("game_mode") as KGameMode).clock == ca)
	ca.max_sub = 0.05
	cb.max_sub = 0.05
	var qib := XsTowns.find(A.get("towns"), "Qiblai")
	_xp(A).call("travel_to", qib)
	_xp(B).call("travel_to", XsTowns.find(B.get("towns"), "Qiblai"))
	ok("two spheres, the same party on the same road", _digest(A) == _digest(B))
	cb.set_level(cb.levels.find(5.0))
	_frames(A, 400)
	_frames(B, 80)
	var wa := float(_sim(A).get("clock_min"))
	ok("5x: the walk 1x takes 400 frames for, in 80; the sim's state and the party's the same (only the travel time apart)",
		_digest(A) == _digest(B), "clock %.3f vs %.3f min; leader %s vs %s" % [wa, float(_sim(B).get("clock_min")),
		str(_xp(A).call("leader_world")), str(_xp(B).call("leader_world"))])
	var walked := (_xp(A).call("leader_world") as Vector3).distance_to(_xp(A).get("origin") as Vector3)
	ok("... and they did walk (20 s of the road)", float(ca.world_t) > 19.9 and absf(float(ca.world_t) - float(cb.world_t)) < 1e-6, "%.2f s" % ca.world_t)
	# negative: a speed-up that steps the party but not the sim is caught
	_frames(A, 100)
	for i in 20:
		cb.advance(0.05, func(d: float) -> void: _xp(B).call("step", d))
	ok("negative: a speed-up that skips the sim's steps is caught (the digests part)", _digest(A) != _digest(B))
	ok("the game's time is the world's at KGamePace's rate (a day in %.0f real minutes)" % KGamePace.DAY_REAL_MIN, absf(float(_sim(A).get("clock_min")) - (8.0 * 60.0 + float(ca.world_t) * KGamePace.game_min_per_s())) < 1e-6,
		"%.4f min" % float(_sim(A).get("clock_min")))
	(_xp(A).get("march") as Array).clear()
	_xp(A).set("march_to", {})


# ------------------------------------------------------------------------------------------------------- the pace
## KGamePace, the one place: the base clock, the steps, the overland run (in a town and at close range, a walk)
func _pace() -> void:
	ok("KGamePace: a game day in 72 real minutes is 1/3 game minute a world second (the owner, 2026-12-13)", absf(KGamePace.game_min_per_s() - 1.0 / 3.0) < 1e-9 and KGamePace.DAY_REAL_MIN == 72.0)
	ok("KGamePace: the steps pause / 1x / 2x / 5x, and the clock takes them", KGamePace.LEVELS == [0.0, 1.0, 2.0, 5.0] and _clock(B).levels == KGamePace.LEVELS)
	var RB := float(KGamePace.RUN["base"])
	var RS := float(KGamePace.RUN["athletics_span"])
	var RX := float(KGamePace.RUN["max"])
	ok("the overland run (travel.run_ms): base x (1 - span) at athletics 0, base at 50, at most max at 100 (%.2f / %.2f / %.2f m/s)" % [KGamePace.overland_mps(0.0), KGamePace.overland_mps(50.0), KGamePace.overland_mps(100.0)],
		is_equal_approx(KGamePace.overland_mps(0.0), RB * (1.0 - RS)) and is_equal_approx(KGamePace.overland_mps(50.0), RB) and is_equal_approx(KGamePace.overland_mps(100.0), minf(RB * (1.0 + RS), RX)))
	ok("... a full load takes load_k off, never past max", is_equal_approx(KGamePace.overland_mps(50.0, 1.0), maxf(RB * (1.0 - float(KGamePace.RUN["load_k"])), float(KGamePace.RUN["min"]))) and KGamePace.overland_mps(100.0, -1.0) <= RX)
	ok("one pace: a body in a scene walks and runs what the party does overland (KPartyMember, KFightBody)", KMember.WALK == KGamePace.WALK_MPS and KMember.RUN == RB and KFightBody.RUN == RB and KFightBody.WALK == KGamePace.WALK_MPS and KMember.RUN_OVER == KGamePace.RUN_OVER_M)
	ok("under the run's floor (athletics 0, fully laden) it trudges (travel.trudge_ms)", KGamePace.overland_mps(0.0, 1.0) == KGamePace.TRUDGE_MPS, str(KGamePace.overland_mps(0.0, 1.0)))
	ok("past its limit a party trudges: slow, below the walk, but moving", KGamePace.overland_mps(50.0, 1.2) == KGamePace.TRUDGE_MPS and KGamePace.TRUDGE_MPS < KGamePace.WALK_MPS and KGamePace.TRUDGE_MPS > 0.0, str(KGamePace.overland_mps(50.0, 1.2)))
	ok("negative: at its limit, not past it, no trudge", KGamePace.overland_mps(50.0, 1.0) > KGamePace.WALK_MPS)
	ok("the stand-in's odds are encounter.standin_per_h (0.12)", float(XsEncounters.tin_skulls()["per_hour"]) == KGamePace.ROAD_PER_H and (KGamePace.from_registry() or KGamePace.ROAD_PER_H == 0.12), "registry %s" % str(KGamePace.from_registry()))
	var xp := _xp(A)
	var ca := _clock(A)
	ca.set_level(1)
	ca.max_sub = 0.05
	var qib := XsTowns.find(A.get("towns"), "Qiblai")
	var lead: Node3D = (xp.get("party") as Node3D).call("leader")
	var inv: RefCounted = lead.get("inv")
	# the owner, 2026-12-04: "Yes run by default": in a town too
	var ere: Dictionary = XsTowns.find(A.get("towns"), "Erehwon")
	_stand_at(xp, ere["pin"])
	xp.call("travel_to", qib)
	var lw0: Vector3 = xp.call("leader_world")
	var in_town := not XsTowns.at(A.get("towns"), Vector2(lw0.x, lw0.z)).is_empty()
	var want := KGamePace.overland_mps(float(lead.get("athletics")), float(inv.call("burden")))
	var v_run := _speed(A, xp)
	ok("run by default, in a town too, at the registry's run", in_town and absf(v_run - want) < 0.35, "%.2f m/s, KGamePace %.2f, in town %s" % [v_run, want, str(in_town)])
	# negative: the switch off, the member's own pace
	xp.set("overland", false)
	var v_off := _speed(A, xp)
	ok("negative: overland off, the pace factor is the member's own (1): one pace, so its own run is the registry's base too (KPartyMember.RUN %.1f)" % KMember.RUN,
		float(lead.get("pace")) == 1.0 and v_off > KMember.WALK, "%.2f m/s" % v_off)
	xp.set("overland", true)
	# the player's toggle: the whole party walks (the HUD button), then runs again
	xp.call("toggle_walk", true)
	var v_walk := _speed(A, xp)
	ok("the toggle (HUD): the whole party walks, at the registry's walk", absf(v_walk - KGamePace.WALK_MPS) < 0.2 and bool(xp.call("is_walking", lead)), "%.2f m/s" % v_walk)
	xp.call("toggle_walk", true)
	ok("... and runs again", absf(_speed(A, xp) - want) < 0.35 and not bool(xp.call("is_walking", lead)))
	# per character (R on the selected): the leader walks, the others run
	var ms: Array = (xp.get("party") as Node3D).get("members")
	(xp.get("party") as Node3D).set("selected", [lead])
	xp.call("toggle_walk", false)
	var other: Node3D = ms[1] if ms[0] == lead else ms[0]
	ok("R: the selected walks, the rest run", float(xp.call("travel_mps", lead)) == KGamePace.WALK_MPS and float(xp.call("travel_mps", other)) > KGamePace.WALK_MPS,
		"%.2f / %.2f" % [float(xp.call("travel_mps", lead)), float(xp.call("travel_mps", other))])
	xp.call("toggle_walk", false)
	ok("negative: R again, the selected runs again", float(xp.call("travel_mps", lead)) > KGamePace.WALK_MPS)
	(xp.get("party") as Node3D).set("selected", [])
	# overload: a trudge whatever the toggle says
	while float(inv.call("burden")) < 1.2:
		inv.call("add_bulk", "ration", 50.0)
	xp.call("travel_to", qib)
	var trudge_run := float(xp.call("travel_mps", lead))
	xp.call("toggle_walk", true)
	var trudge_walk := float(xp.call("travel_mps", lead))
	var v_tr := _speed(A, xp)
	ok("past its limit it trudges, running or walking (below the walk, still moving)", float(inv.call("burden")) > 1.0 and trudge_run == KGamePace.TRUDGE_MPS and trudge_walk == KGamePace.TRUDGE_MPS and v_tr > 0.0 and v_tr < KGamePace.WALK_MPS,
		"burden %.2f, %.2f m/s" % [float(inv.call("burden")), v_tr])
	xp.call("toggle_walk", true)
	inv.call("remove_bulk", "ration")
	ok("negative: unloaded, it runs again", absf(float(xp.call("travel_mps", lead)) - want) < 0.1, "%.2f" % float(xp.call("travel_mps", lead)))
	# in a fight the combat code's own speeds
	xp.set("fight", {"id": "test"})
	ok("negative: in a fight, no travel pace (the combat code's speeds)", float(xp.call("travel_mps", lead)) < 0.0)
	xp.set("fight", {})
	(xp.get("march") as Array).clear()
	xp.set("march_to", {})


## the leader's ground speed over 2 s at 1x (after half a second to settle into the pace)
func _speed(s: Node3D, xp: Node3D) -> float:
	_frames(s, 10)
	var p0: Vector3 = xp.call("leader_world")
	_frames(s, 40)
	var d := ((xp.call("leader_world") as Vector3) - p0) * Vector3(1, 0, 1)
	return d.length() / 2.0

# ------------------------------------------------------------------------------------------------------- the drop-back
func _drop_back() -> void:
	var cb := _clock(B)
	var xp := _xp(B)
	var enc: RefCounted = _sim(B).get("encounters")
	cb.set_level(cb.levels.size() - 1)
	var lw: Vector3 = xp.call("leader_world")
	var rec: Dictionary = enc.call("make", enc.call("source", "bf07_tin_skulls"), Vector2(lw.x, lw.z), int(_sim(B).call("hour")))
	rec["n"] = 2
	xp.call("begin_fight", rec)
	ok("an encounter at the top speed drops the clock back to normal", cb.scale() == 1.0 and str((cb.drops[-1] as Dictionary)["why"]) == "encounter",
		str(cb.drops[-1]))
	cb.set_level(cb.levels.size() - 1)
	ok("a fight on: the clock no faster than its cap", cb.scale() == cb.fight_cap, str(cb.scale()))
	cb.on_event = "pause"
	cb.set_level(3)
	xp.call("_event", "arrived")
	ok("the player's option: an event pauses the clock instead", cb.is_paused())
	var c0 := float(_sim(B).get("clock_min"))
	_frames(B, 10)
	ok("paused: the world does not move", float(_sim(B).get("clock_min")) == c0)
	cb.on_event = "normal"


# ------------------------------------------------------------------------------------------------------- the ferry
func _ride() -> void:
	var xp := _xp(A)
	var ca := _clock(A)
	ca.max_sub = 1.0
	var towns: Array = A.get("towns")
	var R: XsRide = xp.get("ride")
	ok("the lake ferry is there (a ride source in KRide's shape)", R != null and R.S.has("timeline") and R.stops.size() >= 2,
		"%d stops" % (R.stops.size() if R != null else 0))
	if R == null:
		return
	var L := float(R.S["track"]["len"])
	var worst := -1e9
	for k in 400:
		var p := KSim.at(R.S["track"], L * float(k) / 400.0)
		worst = maxf(worst, float(A.call("coast_c_at", float(p["x"]), float(p["z"]))))
	ok("its route keeps to the lake's water", worst < 0.0, "%.0f km, the driest point %.0f m of coast field" % [L / 1000.0, worst])
	var P := R.pose(1234.0)
	ok("posed by KRide.car_pose on the drawn water", absf(float(P["y"]) - float(A.call("water_y_at", float(P["x"]), float(P["z"])))) < 0.5,
		"%.2f vs %.2f" % [float(P["y"]), float(A.call("water_y_at", float(P["x"]), float(P["z"])))])
	# ... and that is the water as DRAWN: a ray onto the water mesh's own triangles, in its scaled frame (the ferry once
	# floated at the unscaled level, 218 m over the lake, terrain_root's vertical exaggeration left out)
	var wm: MeshInstance3D = A.get("water_mesh")
	if wm != null and wm.mesh != null:
		var xf: Transform3D = (A as Node3D).global_transform.affine_inverse() * wm.global_transform
		var inv := xf.affine_inverse()
		var o := inv * Vector3(float(P["x"]), 1e5, float(P["z"]))
		var dn := (inv.basis * Vector3.DOWN).normalized()
		var f := wm.mesh.get_faces()
		var hit_y := NAN
		for i in range(0, f.size(), 3):
			if absf(f[i].x - o.x) > 4000.0 or absf(f[i].z - o.z) > 4000.0:
				continue
			var h: Variant = Geometry3D.ray_intersects_triangle(o, dn, f[i], f[i + 1], f[i + 2])
			if h != null:
				hit_y = (xf * (h as Vector3)).y
				break
		ok("the ship floats on the water mesh as drawn (scaled with the terrain)", not is_nan(hit_y) and absf(float(P["y"]) - hit_y) < 0.5,
			"ship %.2f, drawn water %.2f" % [float(P["y"]), hit_y])
		ok("negative: the unscaled level is not the drawn water (where the ferry flew)", not is_nan(hit_y) and absf(float(A.call("_water_level_at", float(P["x"]), float(P["z"]))) - hit_y) > 1.0)
		ok("the drawn water is above the drawn ground under the ship", not is_nan(hit_y) and hit_y > float(A.call("drawn_height_at", float(P["x"]), float(P["z"]))))
	# the drive: the owner's pick (2026-12-04) is the stern sweep
	ok("the ferry is the long-tail with the stern sweep (the owner's pick)", XsRide.HULL == "xanadu_longtail_ferry_sweep" and str(R.S["cars"][0]["hull"]) == XsRide.HULL
		and str((RideCars.WATERCRAFT_SPECS[XsRide.HULL] as Dictionary).get("variant", "")) == "sweep")
	ok("negative: not the engine build", str((RideCars.WATERCRAFT_SPECS["xanadu_longtail_ferry"] as Dictionary).get("variant", "")) == "engine" and XsRide.HULL != "xanadu_longtail_ferry")
	# the Sim master (2026-12-04): a ride at its vessel's own speed (hull_speed on), SPEED_MPS only the fallback
	var hv := float((RideCars.WATERCRAFT_SPECS[XsRide.HULL] as Dictionary)["speed_mps"])
	ok("hull_speed is on: the ride at the sweep's own %.1f m/s" % hv, XsRide.hull_speed and XsRide.speed_mps() == hv and hv < XsRide.SPEED_MPS)
	XsRide.hull_speed = false
	var R_hs := XsRide.lake_ferry(A, towns)
	XsRide.hull_speed = true
	ok("negative: switched off, the engine's SPEED_MPS makes the round shorter (%.0f s vs %.0f s)" % [R_hs.period if R_hs != null else 0.0, R.period],
		R_hs != null and R_hs.period * 1.2 < R.period)
	# the registry (the Sim master 8574789a3): travel.ride's fallback, and a passenger near rest (travel.labour.ride)
	ok("the fallback speed is travel.ride.fallback_ms (%.1f m/s)" % XsRide.SPEED_MPS, XsRide.SPEED_MPS == float(KGamePace.RIDE["fallback_ms"]))
	var nc := XsRide.needs_ctx()
	ok("aboard, the needs advance at labour travel.labour.ride (%.2f)" % float(nc["labour"]), is_equal_approx(float(nc["labour"]), KGamePace.RIDE_LABOUR) and KGamePace.RIDE_LABOUR <= 0.1 + 1e-9)
	var st_ride := KCombatStats.new()
	var st_run := KCombatStats.new()
	var n_ride: Dictionary = KCombatNeeds.advance(st_ride, 6.0, nc)
	var n_run: Dictionary = KCombatNeeds.advance(st_run, 6.0, {"act": "ROAD", "labour": 0.6})
	ok("negative: six hours aboard bring less thirst than six at the run's labour 0.6", n_ride != null and n_run != null and KCombatNeeds.meter(st_ride, "drink") < KCombatNeeds.meter(st_run, "drink"),
		"%.1f vs %.1f" % [KCombatNeeds.meter(st_ride, "drink"), KCombatNeeds.meter(st_run, "drink")])
	# the foot's rule (the coordinator and the Sim master, 2026-12-04): a ride leg and a foot leg of the same world length
	# at the same speed take the same real and game time. Both cover the DRAWN ground at their speed in real seconds; on
	# 01's 1:30 ground the drawn length is the world's over 30
	var v_r := XsRide.speed_mps()
	var legs: Array = []
	var cur := {"d": 0.0, "t": 0.0}
	for sg: Dictionary in R.S["timeline"]["segments"]:
		if str(sg["name"]) == "run":
			cur["d"] = float(cur["d"]) + float(sg["to"]) - float(sg["from"])
			cur["t"] = float(cur["t"]) + float(sg["dur"])
		elif float(cur["d"]) > 0.0:
			legs.append(cur)
			cur = {"d": 0.0, "t": 0.0}
	if float(cur["d"]) > 0.0:
		legs.append(cur)
	var worst_leg := 0.0
	for lg: Dictionary in legs:
		worst_leg = maxf(worst_leg, absf(float(lg["t"]) - XsRide.leg_s(float(lg["d"]), v_r)))
	ok("each of the ferry's %d legs takes its drawn length at the hull's speed (XsRide.leg_s)" % legs.size(), legs.size() >= 2 and worst_leg < 0.01, "worst %.3f s" % worst_leg)
	var W := 55000.0
	for k_c: float in [1.0, 30.0]:
		var foot_s := (W / k_c) / v_r
		var ride_s := XsRide.leg_s(W / k_c, v_r) - XsRide.ACCEL_S
		ok("at 1:%d a 55 km world leg at %.1f m/s: ride %.0f s, foot %.0f s, the same real and game time (%.0f game min)" % [int(k_c), v_r, ride_s, foot_s, foot_s * KGamePace.game_min_per_s()],
			is_equal_approx(ride_s, foot_s) and is_equal_approx(ride_s * KGamePace.game_min_per_s(), foot_s * KGamePace.game_min_per_s()))
	var foot30 := (W / 30.0) / v_r
	ok("negative: the world length at the hull's speed (the inverted rule, 7b8bad095) reads 30 times too slow at 1:30", absf(W / v_r / foot30 - 30.0) < 1e-6 and absf(XsRide.leg_s(W / 30.0, v_r) - XsRide.ACCEL_S - W / v_r) > 1000.0)
	var round30 := 0.0   # (on the sphere's drawn ground: travel.compress far, 1:20 since 2026-12-09)
	var kf := float((KGamePace.read("travel.compress", {"far": 20.0}) as Dictionary)["far"])
	for lg: Dictionary in legs:
		round30 += XsRide.leg_s(float(lg["d"]) / kf, v_r)
	round30 += R.period - float(legs.reduce(func(acc: float, lg: Dictionary) -> float: return acc + float(lg["t"]), 0.0))
	print("      the round on 01's 1:%.0f ground: %.0f real s = %.1f real min at 1x (%.1f at 5x), %.1f game h; on the 1:1 dev sphere %.1f real h" % [kf, round30, round30 / 60.0, round30 / 300.0, round30 * KGamePace.game_min_per_s() / 60.0, R.period / 3600.0])
	# the gangway opens at every stop (fixed door seconds once outlasted a shorter dwell: the ship stood shut)
	var opened := 0
	for g in R.stops.size() * 2:
		var d0 := R.dwell_at(float(R.next_call(str((R.stops[g % R.stops.size()] as Dictionary)["id"]), R.period * float(g / R.stops.size()))) + 1.0)
		var mid := (float(d0.get("o0", 0.0)) + float(d0.get("o1", 0.0))) * 0.5
		opened += 1 if bool(R.dwell_at(mid).get("open", false)) else 0
	ok("the ship opens its gangway at every stop", opened == R.stops.size() * 2, "%d of %d" % [opened, R.stops.size() * 2])
	var shut := (R.S as Dictionary).duplicate(true)
	shut["doorLag"] = 600.0
	shut["doorClose"] = 600.0
	var d_shut := KRide.dwell_at(shut, R.next_call(str((R.stops[0] as Dictionary)["id"]), 0.0) + 1.0)
	ok("negative: door seconds longer than the dwell never open", not d_shut.is_empty() and not bool(KRide.dwell_at(shut, (float(d_shut["t0"]) + float(d_shut["t1"])) * 0.5).get("open", true)))
	var ere := XsTowns.find(towns, "Erehwon")
	var qib := XsTowns.find(towns, "Qiblai")
	ok("Erehwon has a quay, Qiblai none", R.stop_of(ere) != "" and R.stop_of(qib) == "")
	# negatives: no quay here, no transport at all, a stop the ship does not make
	_stand_at(xp, qib["pin"])
	var r0: Dictionary = xp.call("ride_board")
	ok("negative: at Qiblai (no quay) the ride cannot be boarded", not bool(r0["ok"]) and str(r0["why"]) == "no quay here", str(r0))
	_stand_at(xp, ere["pin"])
	xp.set("ride", null)
	var r1: Dictionary = xp.call("ride_board")
	ok("negative: in a world with no transport, nothing to board", not bool(r1["ok"]) and str(r1["why"]) == "no transport in this world")
	xp.set("ride", R)
	var r2: Dictionary = xp.call("ride_board", qib)
	ok("negative: a stop the ship does not make is refused", not bool(r2["ok"]) and str(r2["why"]) == "not a stop")
	# boarding at Erehwon, bound for its next stop
	var r3: Dictionary = xp.call("ride_board")
	ok("at Erehwon: down to the quay for the ferry", bool(r3["ok"]) and str((xp.get("riding") as Dictionary)["phase"]) == "to_quay", str(r3))
	var to_id := str(r3["to"])
	var c0 := float(_sim(A).get("clock_min"))
	var w0 := float(_sim(A).get("world_s"))
	var n := 0
	ca.levels.append(600.0)   # (TEST STAGING: a step past the player's top, so the wait and the crossing run in minutes)
	ca.set_level(ca.levels.size() - 1)
	ca.max_sub = 3.0          # (a test's economy: the wait at the quay and the crossing in longer sub-steps)
	while str((xp.get("riding") as Dictionary).get("phase", "")) != "aboard" and n < 30000:
		if ca.scale() < float(ca.levels[-1]) and str((xp.get("riding") as Dictionary).get("phase", "")) != "aboard":
			ca.set_level(ca.levels.size() - 1)       # (the arrival at the quay drops it: the player speeds up again)
		_frames(A, 1)
		n += 1
	ok("waited at the quay and went aboard when the ship stood in", str((xp.get("riding") as Dictionary).get("phase", "")) == "aboard",
		"%d frames, %.1f game hours" % [n, (float(_sim(A).get("clock_min")) - c0) / 60.0])
	var whys: Array = ca.drops.map(func(d: Dictionary) -> String: return str(d["why"]))
	ok("boarding leaves the clock at normal (an event of note: dropped by it, or by the arrival at the quay the same moment)", ca.scale() == 1.0 and (whys.has("aboard") or whys[-1] == "arrived"), str(whys))
	_check_deck(xp, "on the deck as the ship stands at the quay")
	# under way: on the deck as it sails
	ca.set_level(ca.levels.size() - 1)
	var guard := 0
	while not R.dwell_at(float(_sim(A).get("world_s"))).is_empty() and guard < 4000:
		_frames(A, 1)
		guard += 1
	ca.set_level(ca.levels.find(5.0))
	_frames(A, 100)   # (25 world s at 5x: past the ship's ACCEL_S, so the deck fight below sails at full way whatever the 600x wait overshot the dwell by; 40 frames left it mid-acceleration on a 60-minute day)
	var ship := xp.get("ship") as Node3D
	ok("under way (the ship has left the quay)", ship != null and str(R.dwell_at(float(_sim(A).get("world_s"))).get("stop", "")) == "")
	_check_deck(xp, "on the deck under way")
	# aboard, the water's encounters only
	var enc: RefCounted = _sim(A).get("encounters")
	var lake_src := {"id": "test_lake_raiders", "kind": "raiders", "band": "test_lake", "label": "Lake raiders", "people": "bandits",
		"tiers": ["bf07_tin_skull_mimic"], "gender": "male", "medium": "water", "along": [[806.0, 1480.0], [888.0, 1518.0]],
		"reach_m": 80000.0, "per_hour": 1.0, "size": [2, 2], "skill": 0.45}
	enc.call("add_source", lake_src)
	var at := Vector2(float(xp.call("leader_world").x), float(xp.call("leader_world").z))
	var road_n := 0
	var water_road := 0
	var tin: Dictionary = enc.call("source", "bf07_tin_skulls")
	var on_road: Vector2 = A.call("px_to_world", 930.0, 1598.0)
	for h in range(900, 1000):
		var e2 := XsEncounters.new()
		e2.set("px_to_world", Callable(A, "px_to_world"))
		e2.call("add_source", tin)
		e2.call("add_source", lake_src)
		road_n += 0 if (e2.call("roll", on_road, h, "road") as Dictionary).is_empty() else 1
		water_road += 0 if (e2.call("roll", on_road, h, "water") as Dictionary).is_empty() else 1
	ok("negative: a party aboard is not met by the road's bands (only the water's)", road_n > 0 and water_road == 0,
		"on the Qiblai road: %d by road, %d of the road's by water" % [road_n, water_road])
	var e3 := XsEncounters.new()
	e3.set("px_to_world", Callable(A, "px_to_world"))
	e3.call("add_source", lake_src)
	ok("negative: and the water's are not met on the road", (e3.call("roll", at, 5, "road") as Dictionary).is_empty() and not (e3.call("roll", at, 5, "water") as Dictionary).is_empty())
	ca.set_level(ca.levels.size() - 1)
	xp.call("_roll_here", int(_sim(A).call("hour")) + 1)
	(enc.get("sources") as Array).erase(lake_src)          # (once is enough: it would be met every hour)
	var fight: Dictionary = xp.get("fight")
	ok("aboard: the lake's raiders met (the ship's own risk)", str(fight.get("source", "")) == "test_lake_raiders" and str(fight.get("medium", "")) == "water")
	ok("... the clock dropped back", ca.scale() <= 1.0 and str((ca.drops[-1] as Dictionary)["why"]) == "encounter")
	ca.max_sub = 0.25
	var combat: Node = xp.get("combat")
	var worst_off := 0.0
	var t_f := 0.0
	var moved := 0.0
	var s0 := (ship.global_position)
	while not (xp.get("fight") as Dictionary).is_empty() and t_f < 400.0:
		_frames(A, 1)
		t_f += 0.05
		worst_off = maxf(worst_off, _off_deck(xp, (combat.call("standing", "foe") as Array) + (xp.get("party").get("members") as Array)))
	moved = ship.global_position.distance_to(s0)
	ok("the fight aboard is fought on the deck as the ship sails (nobody off it)", worst_off < 0.05 and moved > 5.0,
		"%.2f m off at worst; the ship went %.0f m; %.0f s" % [worst_off, moved, t_f])
	ok("... and comes to an end", (xp.get("fight") as Dictionary).is_empty())
	# on to the stop, and ashore
	ca.max_sub = 3.0
	n = 0
	while not (xp.get("riding") as Dictionary).is_empty() and n < 30000:
		if ca.scale() < float(ca.levels[-1]):
			ca.set_level(ca.levels.size() - 1)
		_frames(A, 1)
		n += 1
	var st := R.stop(to_id)
	var lw: Vector3 = xp.call("leader_world")
	ok("ashore at the stop it was bound for", (xp.get("riding") as Dictionary).is_empty() and Vector2(lw.x, lw.z).distance_to(st["pier"] as Vector2) < 12000.0,
		"%.1f km from %s's quay" % [Vector2(lw.x, lw.z).distance_to(st["pier"] as Vector2) / 1000.0, str(st["name"])])
	ok("on dry land, feet on the drawn ground", float(A.call("coast_c_at", lw.x, lw.z)) > 200.0 and absf(lw.y - float(A.call("drawn_height_at", lw.x, lw.z))) < 0.1,
		"coast %.0f, feet %.2f" % [float(A.call("coast_c_at", lw.x, lw.z)), lw.y - float(A.call("drawn_height_at", lw.x, lw.z))])
	whys = ca.drops.map(func(d: Dictionary) -> String: return str(d["why"]))
	ok("going ashore drops the clock back", whys[-1] == "ashore", str(whys))
	var hours := (float(_sim(A).get("clock_min")) - c0) / 60.0
	var w_h := (float(_sim(A).get("world_s")) - w0) * KGamePace.game_min_per_s() / 60.0
	ok("the crossing took the ship's time, in game time (no jump: the sim's clock ran through it)", hours > 1.0 and absf(hours - w_h) < 1e-3, "%.1f game hours (%.2f h of the world's time)" % [hours, (float(_sim(A).get("world_s")) - w0) / 3600.0])


func _stand_at(xp: Node3D, pin: Vector2) -> void:
	var at: Vector2 = xp.call("dry_near", pin)
	xp.call("rebase", at.x, at.y)
	xp.call("_set_party_at", Vector2.ZERO)
	for m_v: Variant in (xp.get("party") as Node3D).get("members") as Array:
		var m: Node3D = m_v
		m.position.y = float(xp.call("ground_local", m.position.x, m.position.z))


func _off_deck(xp: Node3D, nodes: Array) -> float:
	var t: Transform3D = xp.get("_ship_t")
	var inv := t.affine_inverse()
	var worst := 0.0
	for n_v: Variant in nodes:
		var l := inv * (n_v as Node3D).position
		worst = maxf(worst, maxf(absf(l.x) - float(XsRide.DECK["x"]), absf(l.z) - float(XsRide.DECK["z"])))
		worst = maxf(worst, absf(l.y - float(XsRide.DECK["y"])))
	return worst


func _check_deck(xp: Node3D, what: String) -> void:
	var off := _off_deck(xp, (xp.get("party") as Node3D).get("members") as Array)
	ok(what, off < 0.05, "%.3f m off the deck at worst" % off)


# ------------------------------------------------------------------------------------------------------- the relic
func _relic() -> void:
	var xp := _xp(A)
	var before: Vector3 = xp.call("leader_world")
	var qib := XsTowns.find(A.get("towns"), "Qiblai")
	var r0: Dictionary = xp.call("relic_teleport", {"id": "relic.test", "relic_teleport": true}, qib)
	ok("no teleport: the relic's hook is off by default", not bool(r0["ok"]) and str(r0["why"]) == "off")
	xp.set("relic_teleport_on", true)
	var r1: Dictionary = xp.call("relic_teleport", {"id": "bread"}, qib)
	ok("negative: only an item that is a relic may call it", not bool(r1["ok"]) and str(r1["why"]) == "not a relic")
	var r2: Dictionary = xp.call("relic_teleport", {"id": "relic.test", "relic_teleport": true}, qib)
	ok("and even then it is not built (04's relic, the Sim master's cost): nobody moved", not bool(r2["ok"]) and (xp.call("leader_world") as Vector3).distance_to(before) < 0.01, str(r2))
	xp.set("relic_teleport_on", false)


# ------------------------------------------------------------------------------------------------------- one origin
## 01's floating origin (krator/xa_region_ground.gd) in miniature: origin in its scene frame, snapped to 64 m,
## rebase_to and the rebased signal. The party follows it (one call: follow_origin) and keeps its place in the world
class FakeGround extends RefCounted:
	signal rebased(delta: Vector3)
	var origin := Vector2.ZERO

	func rebase_to(x: float, z: float) -> Vector3:
		var old := origin
		origin = Vector2(roundf(x / 64.0) * 64.0, roundf(z / 64.0) * 64.0)
		var d := Vector3(origin.x - old.x, 0.0, origin.y - old.y)
		if d.length() > 0.0:
			rebased.emit(d)
		return d


func _origin() -> void:
	var xp := _xp(A)
	var shift := Vector2(432000.0, 536000.0)    # (01's scene zero in the coarse sphere's frame: pins minus 01's x, z)
	var g := FakeGround.new()
	var before: Vector3 = xp.call("leader_world")
	xp.call("follow_origin", g, shift)
	var after: Vector3 = xp.call("leader_world")
	var o := xp.get("origin") as Vector3
	ok("following 01's origin: the party's origin is 01's plus the shift, the frame node at zero", Vector2(o.x, o.z).is_equal_approx(g.origin + shift) and (xp.get("frame") as Node3D).position == Vector3.ZERO,
		"%s" % str(o))
	ok("... and the party has not moved in the world", before.distance_to(after) < 0.01, "%.3f m" % before.distance_to(after))
	var target: Vector2 = Vector2(before.x, before.z) + Vector2(5000.0, -3000.0)
	xp.call("rebase", target.x, target.y)
	var o2 := xp.get("origin") as Vector3
	ok("a rebase of the party's own asks 01's origin (snapped to its 64 m)", Vector2(o2.x, o2.z).is_equal_approx(g.origin + shift) and Vector2(o2.x, o2.z).distance_to(target) <= 46.0,
		"%.1f m from the point asked" % Vector2(o2.x, o2.z).distance_to(target))
	ok("... the party still where it stood in the world", (xp.call("leader_world") as Vector3).distance_to(before) < 0.01)
	# negative: a ground the party does not follow moves nothing of the party's
	var h := FakeGround.new()
	var o3 := xp.get("origin") as Vector3
	h.rebase_to(1000.0, 1000.0)
	ok("negative: an origin it does not follow changes nothing", (xp.get("origin") as Vector3) == o3)
