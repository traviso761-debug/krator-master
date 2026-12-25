extends SceneTree
## The Thunderdome's show as plain data (arena/arena_plan.gd), no scene: two sessions of the timetable run on a fast clock,
## and the scene's own director (thunderdome_arena.gd's bout and stage logic) for one session, headless. Checks:
##   the phases come in the order the show runs (fill, then each bout enter-fight-after-change, the last bout's after
##   followed by empty and the interval, then the next session's fill); the house fills, stays full and empties; every
##   spectator walks in and out off the sand; each card's stage comes in before its bout and goes after it, outside the
##   fighting circle, and the next card's set replaces it; a beast hunt brings rocks and brush, a duel clears the floor;
##   the crowd rises when a fighter falls. Each check has a fault it must catch (a piece put in the circle, a wall raised).
##   The gates' bars are up over every set and its hands, down in a bout, and in no seat's line to the fight, nor is the frame of the pit's
##   own gates. Every set piece on its sledge keeps between a gate's piers and the pit's own gateposts, and clear of the others, and the
##   crowd goes by beside them. Its hands walk every step of their way, to it, with it and home again, and round the pieces that stand; as
##   a set is struck no crew goes through a piece or another crew, and they hold back for the last of the fallen.
##   Whoever leaves the pit goes out between those posts, not through them; and in a bout nobody leaves it: its wall holds them all.
##   <godot> --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
## With '--' --scene it also loads thunderdome_arena.tscn headless and runs its director for a session (the stage pieces,
## the bouts on the combat engine, the crowd bound to its pool), and watches both gates every frame, as they are drawn: whoever and
## whatever goes through clears the piers, the lintel and the bars, and the pit's own gate before them, and while a bout is fought the
## bars are down and close the gateway, and everybody in it stays in the pit. It watches the hands' steps the same way, and looks at every kind of set piece and all the rest
## of the arena for collision meshes.

const Plan := preload("res://arena/arena_plan.gd")

var fails := 0
var passes := 0
var with_scene := false
var arena: Node3D = null
var f := 0
var scene_phases: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	with_scene = OS.get_cmdline_user_args().has("--scene")
	_plan_checks()
	if not with_scene:
		_done()
		return
	arena = (load("res://thunderdome_arena.tscn") as PackedScene).instantiate() as Node3D
	arena.set("show_pace", 0.25)
	arena.set("headless_test", true)
	root.add_child(arena)


func _done() -> void:
	print("SUMMARY thunderdome_timetable passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _plan_checks() -> void:
	var P := Plan.new(5610, 0.2)
	var cen: Dictionary = P.census()
	print("CENSUS ", cen)
	var by_row := {}
	for plx: Dictionary in P.places:
		var kx := int(plx["row"])
		by_row[kx] = minf(float(by_row.get(kx, 1.0)), float(plx["see"]))
	print("SEE_MIN_BY_ROW ", by_row)
	ok("the stands have places", int(cen["places"]) > 200, str(cen["places"]))
	ok("a place that sees the floor is seated, best first", P.seated.size() > 100 and float(P.places[P.seated[0]]["see"]) + 0.05 >= float(P.places[P.seated[P.seated.size() - 1]]["see"]))
	ok("no blind place is seated", P.seated.all(func(i: int) -> bool: return float(P.places[i]["see"]) >= Plan.SEE_MIN))
	var body_all := 0
	var knee_min := 1.0
	for ply: Dictionary in P.places:
		var ey: Vector3 = (ply["pos"] as Vector3) + Vector3(0, Plan.EYE_SEATED, 0)
		if Plan.sight_body(ey) >= 1.0:
			body_all += 1
		knee_min = minf(knee_min, float(ply["see"]))
	ok("every place sees a fighter anywhere in the circle (knee or chest)", body_all == P.places.size(), "%d of %d" % [body_all, P.places.size()])
	ok("every place sees a fighter's knees over most of the circle (the hoop hides a slice from the upper tier)", knee_min >= 0.75, "%.2f" % knee_min)
	# the C-value: every row's eye-to-near-edge line clears the eyes of the row in front by C_VALUE (the cross-aisle skipped)
	var seat_rows: Array = P.rows.filter(func(r: Array) -> bool: return String(r[5]) == "bench")
	var c_bad := 0
	var steep := 0.0
	var hoop_bad := 0
	for ri in range(seat_rows.size()):
		var r1: Array = seat_rows[ri]
		var e1 := float(r1[4]) + Plan.BENCH_H - Plan.SEAT_UP + Plan.EYE_SEATED
		var x1 := float(r1[2]) + Plan.SEAT_IN
		if Plan.hoop_cuts(x1, e1):
			hoop_bad += 1
		if ri == 0:
			continue
		var r0: Array = seat_rows[ri - 1]
		var e0 := float(r0[4]) + Plan.BENCH_H - Plan.SEAT_UP + Plan.EYE_SEATED
		var x0 := float(r0[2]) + Plan.SEAT_IN
		var y_at := Plan.SIGHT_Y + (e1 - Plan.SIGHT_Y) * (x0 - Plan.FIGHT_R) / (x1 - Plan.FIGHT_R)
		if y_at < e0 + Plan.C_VALUE - 0.005:
			c_bad += 1
		if int(r1[0]) == int(r0[0]):
			steep = maxf(steep, rad_to_deg(atan2(float(r1[4]) - float(r0[4]), float(r1[2]) - float(r0[2]))))
	ok("every row sees over the heads in front (C-value)", c_bad == 0, "%d rows short" % c_bad)
	ok("no row's line to the floor's middle runs into the cage's hoop", hoop_bad == 0, "%d rows" % hoop_bad)
	# (the upper tier's C-value lines run to the circle's near edge, close under it: 37 degrees, a theatre's upper cavea,
	# steeper than a modern stand's 34; handrails up its aisles)
	ok("the rake is a stand's, not a ladder's (38 degrees or less)", steep <= 38.0, "%.1f deg" % steep)
	ok("a cross-aisle between the tiers", P.rows.any(func(r: Array) -> bool: return String(r[5]) == "walk"))
	ok("the back row is under the rear screen's top (10.5 m)", float(P.rows[P.rows.size() - 1][4]) < 10.5)
	ok("the box sees the floor itself at every sample, over the ring and its own parapet", P.box_places.size() == Plan.BOX_CHAIRS and P.box_places.all(func(b: Dictionary) -> bool: return float(b["see"]) >= 0.999), str(P.box_places.map(func(b: Dictionary) -> float: return float(b["see"]))))
	var box_c: Dictionary = P.box_places[0]
	var box_r := 99.0
	for bq: Dictionary in P.box_places:
		box_r = minf(box_r, Vector2((bq["pos"] as Vector3).x, (bq["pos"] as Vector3).z).length())
	var best_r := 99.0
	for pl2: Dictionary in P.places:
		best_r = minf(best_r, Vector2((pl2["pos"] as Vector3).x, (pl2["pos"] as Vector3).z).length())
	ok("the box is as near the floor as any seat in the stands", box_r <= best_r + 0.01, "box %.2f m, stands %.2f m" % [box_r, best_r])
	var box_mx := 0.0
	for bq2: Dictionary in P.box_places:
		box_mx += (bq2["pos"] as Vector3).x / float(P.box_places.size())
	ok("the box sits midway between the gates (on the N axis)", absf(box_mx) < 0.5 and (box_c["pos"] as Vector3).z < -12.0)
	# faults: the kit's old stands (tier 1 front row, deck 0.9 at r 13.66) are blind; an eye under the wall sees nothing
	ok("sight: the kit's old tier 1 front row is blind (fault caught)", Plan.sight(Vector3(13.66, 0.9 + 0.45 - 0.48 + 1.26, 0)) < Plan.SEE_MIN)
	ok("sight: a line through the cage's top ring is blocked (fault caught)", Plan.sight(Vector3(14.0, 11.5, 0)) < 1.0)
	ok("sight: a row sunk 1 m below its rake loses the near edge (fault caught)", Plan.sight(Vector3(14.45, float(P.rows[0][4]) - 1.0 + 1.23, 0)) < 1.0)
	ok("sight: an eye below the wall sees no floor (fault caught)", Plan.sight(Vector3(14, 2.0, 0)) == 0.0)
	ok("sight: an eye high over the stands sees it all", Plan.sight(Vector3(20, 30, 0)) == 1.0)
	ok("every quadrant has an aisle stair", P.stair_list.size() >= 4 * 20 and range(4).all(func(q: int) -> bool: return P.stair_list.any(func(s: Dictionary) -> bool: return int(s["quad"]) == q)))
	var bad_steps := 0
	for s0: Dictionary in P.stair_list:
		if float(s0["rise"]) > 0.231 or float(s0["rise"]) < 0.15 or float(s0["going"]) < 0.2:
			bad_steps += 1
	ok("every step a real stair's (rise 0.15-0.23 m, going 0.2 m or more)", bad_steps == 0, "%d bad" % bad_steps)
	# the crews: a set comes in (and is struck) with every hand back off stage inside half the change, and inside the fill
	var span_bad := 0
	var worst_span := 0.0
	for n2 in range(60):
		var c2: Dictionary = P.pick_card(n2)
		var sp2: Array = P.stage_spots(String(c2["stage"]), n2)
		var span := P.set_span(sp2) / P.pace
		worst_span = maxf(worst_span, span)
		if span > Plan.CHANGE_S * 0.5 or span > Plan.FILL_S or span > Plan.EMPTY_S or sp2.size() * 2 > 12:
			span_bad += 1
	ok("every set is in (or struck) with its crew off stage inside half a change", span_bad == 0, "worst %.1f s, %d bad" % [worst_span, span_bad])
	# nobody starts or ends a walk in view: no seat (nor the box) sees a standing head at either gate's off-stage point
	var seen_n := 0
	var eyes: Array = []
	for pl3: Dictionary in P.places + P.box_places:
		eyes.append((pl3["pos"] as Vector3) + Vector3(0, Plan.EYE_SEATED, 0))
	var ends: Array = [Vector3(16.0, 0, 30.0), Vector3(-16.0, 0, 30.0)]
	for g4: String in ["E", "W"]:
		# (the second of a crew comes from a step behind the first; and a pair goes on as far as the tiger trails behind them)
		var ins := Plan.road_in(g4)
		var outs := Plan.road_out(g4)
		ends += [0.0, Plan.IN_FILE_M].map(func(d: float) -> Vector3: return ins[0] + (ins[1] as Vector3).direction_to(ins[0]) * d)
		ends += [0.0, 2.0, 5.5].map(func(d: float) -> Vector3: return outs[-1] + (outs[-2] as Vector3).direction_to(outs[-1]) * d)
	for eye: Vector3 in eyes:
		for o4: Vector3 in ends:
			var face := Vector2(-eye.x, -eye.z).normalized()
			var to := Vector2(o4.x - eye.x, o4.z - eye.z).normalized()
			if face.dot(to) > cos(deg_to_rad(60.0)) and Plan.seen_outside(eye, o4 + Vector3(0, 1.8, 0)):
				seen_n += 1
	ok("off stage is out of sight of every seat watching the pit (people come and go unseen)", seen_n == 0, "%d sight lines" % seen_n)
	ok("seen_outside: a head on a gate's axis outside its opening is seen from the far stands (fault caught)",
		Plan.seen_outside(Vector3(-15.0, 4.6, 0.0), Vector3(27.0, 1.8, 0.0)))
	# the walk graph (krator/sim/town/ktown_walk.gd): every seated place and box chair is reached from off stage, and
	# every climb on the way is a stair's edge (nobody floats up a riser)
	var unreached := 0
	var float_up := 0
	var climbs := 0
	var by_gate: Array = []           # how far from the gates' axis the walks go by their piers
	var who: Array = []
	for i3: int in P.seated:
		who.append(P.places[i3])
	who.append_array(P.box_places)
	for pl4: Dictionary in who:
		var pts4: Array = P.box_path(pl4) if pl4.has("box") else P.path_to(pl4)
		var rid: PackedInt32Array = pl4.get("_ids", PackedInt32Array())
		if rid.size() < 3:
			unreached += 1
			continue
		by_gate.append_array(_beside(pts4))
		for j in range(1, rid.size()):
			var dyv: float = absf(P.walk.pos[rid[j]].y - P.walk.pos[rid[j - 1]].y)
			if dyv > 0.01:
				climbs += 1
				if P.walk.edge_kind(rid[j - 1], rid[j]) != "stair" or dyv > 0.5:
					float_up += 1
	ok("every seat and box chair is walked to on the walk graph", unreached == 0, "%d unreached of %d" % [unreached, who.size()])
	ok("every climb is up a stair, a tread at a time", float_up == 0 and climbs > 0, "%d bad of %d climbs" % [float_up, climbs])
	ok("the gates' roads reach the sand from off stage", P.gate_road("E").size() > 3 and P.gate_road("W").size() > 3)
	ok("the crowd goes by the gates on their north side, clear of the pier and of the corridor's wall", by_gate.size() > 50 and by_gate.all(_clear_by),
		"%.2f to %.2f m from the axis" % [-float(by_gate.max()), -float(by_gate.min())])
	ok("a way that brushes the pier or the wall is caught (fault)", not [-2.2, -2.5, 0.0].any(_clear_by))
	# stage spots: never in the fighting circle, for every card the show could draw
	var bad := 0
	var lane_bad := 0
	var hunt_kinds := {}
	for n in range(60):
		var c: Dictionary = P.pick_card(n)
		for s: Dictionary in P.stage_spots(String(c["stage"]), n):
			var sp: Vector3 = s["spot"]
			if Vector2(sp.x, sp.z).length() - float(s["half"]) < Plan.FIGHT_R - 0.01 or Vector2(sp.x, sp.z).length() + float(s["half"]) > Plan.PIT_R - 0.3:
				bad += 1
			# the long side's ends clear of the gates' lanes (E, S, W axes): 1.8 m each side of the axis is the lane
			var tang := Vector3(cos(float(s["yaw"])), 0, -sin(float(s["yaw"])))
			for e_sg: float in [-1.0, 1.0]:
				var end := sp + tang * float(s["len_half"]) * e_sg
				if (absf(end.z) < 2.3 and absf(end.x) > 4.0) or (end.z > 4.0 and absf(end.x) < 2.3):
					lane_bad += 1
			if String(c["stage"]) == "hunt":
				hunt_kinds[s["kind"]] = true
	ok("no stage piece in the fighting circle or in the wall, 60 cards", bad == 0, "%d bad" % bad)
	ok("no stage piece reaches into a gate's lane", lane_bad == 0, "%d ends" % lane_bad)
	ok("a beast hunt brings rocks and brush", hunt_kinds.has("boulder") and hunt_kinds.has("felled_tree"))
	ok("a duel clears the floor", P.stage_spots("clear", 3).is_empty())
	var card_keys := {}
	for n2 in range(200):
		card_keys[P.pick_card(n2)["key"]] = true
	ok("all eight cards are drawn", card_keys.size() == 8, str(card_keys.keys()))
	# the fault: a piece pushed into the circle is caught
	var Q := Plan.new(5610, 0.2)
	var base_in := Q.pieces_in_circle()
	Q.stage_now.append({"id": "fault", "kind": "boulder", "spot": Vector3(2, 0, 1), "yaw": 0.0, "gate": "E", "half": 1.4, "state": "in", "t0": 0.0})
	ok("a piece in the circle is caught (fault)", Q.pieces_in_circle() == base_in + 1 and base_in == 0)
	ok("every set fits its ring (no piece left out)", P.dropped == 0, "%d dropped" % P.dropped)

	# two sessions on a fast clock
	var dt := 0.05
	var on_sand := 0
	var met := 0                      # the set and its hands between a gate's piers, a count a step
	var hit := 0                      # ... the bars not right up
	var stuck := false                # (and seen, if the bars stay down)
	var fought_up := 0
	var lifts := 0
	var was := {"E": 0.0, "W": 0.0}
	var full_at_enter := true
	var empty_after := true
	var rose := false
	var stage_ok := true
	var piece_seen_in := false
	var pieces_before_bout := true
	var max_crowd := 0
	var prev_phase: String = P.phase
	var stage_by_bout: Array = []
	var rub := [0, 0]                 # the crowd by the set on its way and its hands
	var rubbed := 0                   # ... and one who stands in the middle of the corridor
	var step := 0
	while P.session < 2 and P.clock < 2000.0:
		P.step(dt)
		P.step_bars(dt)
		var acts: Array = P.crowd_actors()
		max_crowd = maxi(max_crowd, acts.size())
		step += 1
		if step % 4 == 0:
			var by_set := _by_the_set(P, acts.map(func(a: Dictionary) -> Vector3: return a["pos"]))
			rub = [rub[0] + by_set[0], rub[1] + by_set[1]]
			rubbed += int(_by_the_set(P, [Vector3(22.0, 0.0, 0.0)])[1])
		for a: Dictionary in acts:
			var p: Vector3 = a["pos"]
			if Vector2(p.x, p.z).length() < Plan.PIT_R + 0.9:
				on_sand += 1
		if P.phase != prev_phase:
			if P.phase == "enter":
				full_at_enter = full_at_enter and acts.size() == P.seated.size() + P.box_places.size() and acts.all(func(a: Dictionary) -> bool: return bool(a.get("seated", false)) or bool(a.get("standing", false)))
				# the card's set is on the floor (arrived) when its fighters come in
				var st: String = P.card["stage"]
				var want: int = (Plan.STAGES[st] as Array).size()
				var arrived := P.stage_now.filter(func(s: Dictionary) -> bool: return String(s["state"]) == "in" and not bool(P.piece_at(s)["moving"]) and bool(P.piece_at(s)["shown"]))
				pieces_before_bout = pieces_before_bout and arrived.size() == want
				stage_by_bout.append([P.card["key"], st, arrived.size()])
			if P.phase == "interval":
				empty_after = empty_after and acts.is_empty() and P.stage_now.is_empty()
			prev_phase = P.phase
		if P.phase == "after" and acts.any(func(a: Dictionary) -> bool: return bool(a.get("standing", false))):
			rose = true
		for s2: Dictionary in P.stage_now:
			var pa: Dictionary = P.piece_at(s2)
			if bool(pa["shown"]) and not bool(pa["moving"]) and String(s2["state"]) == "in":
				piece_seen_in = true
		if P.pieces_in_circle() > 0:
			stage_ok = false
		var now := _passing(P)
		met += int(now[0])
		hit += int(now[1])
		for g: String in P.bars:
			var u: float = P.bars[g]
			fought_up += int(P.phase == "fight" and u > 0.0)
			lifts += int(u > 0.0 and float(was[g]) == 0.0)
		was = P.bars.duplicate()
		if int(now[0]) > 0 and not stuck:
			P.bars = {"E": 0.0, "W": 0.0}
			stuck = _passing(P) == [now[0], now[0]]
			P.bars = was.duplicate()
	var phases: Array = P.history.map(func(e: Dictionary) -> String: return String(e["phase"]))
	print("PHASES ", phases)
	print("BOUTS ", stage_by_bout)
	var want_one := ["fill", "enter", "fight", "after", "change", "enter", "fight", "after", "change", "enter", "fight", "after", "empty", "interval"]
	ok("the timetable runs in order, two sessions", phases.slice(0, 28) == want_one + want_one, str(phases.slice(0, 28)))
	ok("the house is full and seated when the fighters come in", full_at_enter)
	ok("the house is empty and the floor struck in the interval", empty_after)
	ok("nobody of the crowd walks on the sand", on_sand == 0, "%d" % on_sand)
	ok("nor through a piece on its way in or out, or its hands", rub[0] > 50 and rub[1] == 0, "%d times in one, of %d within a metre" % [rub[1], rub[0]])
	ok("one who stands in the middle of the corridor is caught (fault)", rubbed > 0, "%d" % rubbed)
	ok("the crowd rises when a fighter falls", rose)
	ok("each card's set stands on the floor when its bout begins", pieces_before_bout, str(stage_by_bout))
	ok("pieces came in and stood", piece_seen_in)
	ok("no piece ever in the fighting circle", stage_ok)
	ok("the gates' bars are right up over every set and its hands between their piers", met > 0 and hit == 0, "%d of %d; %d lifts in two sessions" % [hit, met, lifts])
	ok("bars that stay down on them are caught (fault)", stuck)
	ok("the bars are down while a bout is fought", fought_up == 0, "%d" % fought_up)
	ok("a body's way to the piers is measured down its path: before them, between them, past them, and away from them",
		is_equal_approx(Plan.gate_ahead("E", Vector3(20, 0, 3), [Vector3(17, 0, 0), Vector3(11.4, 0, 0)], 0.3), 3.0 * sqrt(2.0) + 17.0 - 14.37)
		and Plan.gate_ahead("W", Vector3(-13.6, 0, 0), [], 0.3) == 0.0 and Plan.gate_ahead("W", Vector3(-12.9, 0, 0), [Vector3(0, 0, 0)], 0.3) == INF
		and Plan.gate_ahead("E", Vector3(-12.0, 0, 0), [Vector3(-20, 0, 0)], 0.3) == INF)
	# every piece of every set, on its sledge, hauled in and out
	var kinds := {}
	var haul := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for st2: String in Plan.STAGES:
		for n3 in range(3):
			for s3: Dictionary in Q.stage_spots(st2, n3):
				kinds[s3["kind"]] = true
				var h3 := _haul(Q, s3)
				for k3 in range(haul.size()):
					haul[k3] = maxf(haul[k3], h3[k3])
	ok("every set piece on its sledge keeps between a gate's piers and between the pit's own gateposts, in and out",
		kinds.size() == Plan.PIECES.size() and haul[0] < PIERS_IN and haul[1] < POSTS.z, "%d kinds; %.2f m to a side of %.2f, %.2f m of %.2f" % [kinds.size(), haul[0], PIERS_IN, haul[1], POSTS.z])
	ok("a long sledge that turns for its spot on the pit's edge is caught (fault)", _reach(_box(Vector3(11.0, 0, 0), 0.6, 2.85, 1.3), PIERS) > PIERS_IN)
	ok("none of them is hauled through the leaf of the pit's gate, laid back on the wall", haul[4] == 0.0, "%d times" % haul[4])
	ok("... or stands in it, and a sledge that comes round against the wall there is caught (fault)", _in_leaf(_box(Vector3(9.6, 0, 2.6), 0.6, 1.8, 0.9), "E") and not _in_leaf(_box(Vector3(9.6, 0, -2.6), -0.6, 1.8, 0.9), "E"))
	ok("no hand of the crews who haul them, or who come for them, walks into the pit's wall, a post of its gates or a leaf", haul[5] == 0.0, "%d times" % haul[5])
	ok("one who does is caught (fault)", _in_wall(Vector3(10.7, 0, 2.4), 0.3) and _in_wall(Vector3(-11.3, 0, -1.6), 0.3) and _in_wall(Vector3(0, 0, -10.6), 0.3)
		and not [Vector3(11.3, 0, 1.4), Vector3(-10.4, 0, -1.6), Vector3(0, 0, 10.5), Vector3(13, 0, 0)].any(func(v: Vector3) -> bool: return _in_wall(v, 0.3)))
	var hold := _at_the_wall(Plan.held)
	ok("the pit's wall holds whoever is carried to it or past it, a man or a beast, whichever way they lie, clear of its gates' leaves, and moves nobody else",
		hold[0] == 0 and hold[1] == 0, "%d not held, %d moved for nothing, of %d" % hold)
	var by_middle := _at_the_wall(func(at: Vector3, _yaw: float, _half: Vector2) -> Vector3: return at.limit_length(Plan.HELD_R))
	ok("one who is held by their middle, and has the rest in the wall, is caught (fault)", by_middle[0] > 0, "%d of %d" % [by_middle[0], by_middle[2]])
	var in_ring: float = BODIES.map(func(b: Vector2) -> float: return _far(Plan.in_circle(Vector3(14, 0, 0), b.y), PI / 2, b)).max()
	ok("whoever keeps to the fighting circle is clear of every set", in_ring < Plan.FIGHT_R + 0.3 and Plan.in_circle(Vector3(2, 0, -3), 1.4) == Vector3(2, 0, -3), "%.2f m" % in_ring)
	var cut := _corners_cut(P.way_out)
	ok("whoever walks or is dragged out, from anywhere in the pit, keeps between the pit's own gateposts and clear of its leaf", cut[0] == 0 and cut[1] > 1000, "%d of %d" % cut)
	var straight := _corners_cut(func(g: String, _from: Vector3, _reach: float) -> Array: return [Plan.gate_pos(g), Plan.offstage(g)])
	ok("one who makes straight for the gate's middle from beside it is caught (fault)", straight[0] > 0, "%d of %d" % straight)
	var as_a_man := _corners_cut(func(g: String, from: Vector3, _reach: float) -> Array: return P.way_out(g, from))
	ok("a tiger that comes round before the gate where a man does is caught (fault)", as_a_man[0] > 0, "%d of %d" % as_a_man)
	var back := [0, 0]
	for g: String in ["E", "W"]:
		for u in range(9, 24):
			var from := Plan.gate_pos(g, u) + Vector3(0, 0, 0.4)
			back[0] += int((P.way_out(g, from) as Array).any(func(p: Vector3) -> bool: return absf(p.x) < u))
			back[1] += int((P.gate_road(g) as Array).any(func(p: Vector3) -> bool: return absf(p.x) < u))
	ok("one who is in a gate or its corridor goes on out of it, not back into the pit first", back[0] == 0, "%d of 30" % back[0])
	ok("one who takes the whole road out from there is caught (fault)", back[1] > 10, "%d of 30" % back[1])
	# ... and the pieces of a set after one another
	var jam := [0, 0.0, INF, INF]
	var crews := [INF, INF]
	var loose := [INF, INF]
	var early := INF
	for st3: String in Plan.STAGES:
		for n4 in range(3):
			for way2: String in ["in", "out"]:
				var set2: Array = Q.stage_spots(st3, n4)
				var starts2: Array = Q.piece_starts(set2, way2 == "in")
				var now2 := _together(Q, set2, way2, starts2)
				jam = [jam[0] + now2[0], maxf(jam[1], now2[1]), minf(jam[2], now2[2]), minf(jam[3], now2[3])]
				if way2 == "out":
					crews = [minf(crews[0], now2[4]), minf(crews[1], now2[5])]
					for i4 in range(set2.size()):
						early = minf(early, float(starts2[i4]) + float(set2[i4]["ways"]["out"][0][0][0]))
					for s6: Dictionary in set2:
						s6["ways"]["out"] = Q.hand_ways(s6, false, set2)
					now2 = _together(Q, set2, way2, starts2)
					loose = [minf(loose[0], now2[4]), minf(loose[1], now2[5])]
	ok("the pieces of a set follow one another clear on the road, in and out, and none is hauled through one that stands", jam[0] == 0 and jam[1] < 0.6,
		"%d times; past one that stands a corner brushes it by %.2f m at the most" % jam.slice(0, 2))
	ok("no hand walks through his own piece, standing or on its sledge", jam[2] > 0.2, "%.2f m from it to the middle of him at the least" % jam[2])
	ok("... nor through another that stands", jam[3] > 0.2, "%.2f m" % jam[3])
	ok("when a set is struck none goes through one that another crew hauls, or through the hands of another crew", crews[0] > 0.2 and crews[1] > 0.0 and early > -0.01,
		"%.2f m from the piece to the middle of him at the least, %.2f m clear between two hands; the first sets out at %.1f s" % [crews[0], crews[1], early])
	ok("crews who come in each in its own time do (fault)", loose[0] < 0.0 and loose[1] < 0.0, "%.2f m, %.2f m" % loose)
	# ... which wait for the last of the fallen to be off the sand, but not so long that the next set would have to
	var gang: Array = Q.stage_spots("barricades", 1).filter(func(s: Dictionary) -> bool: return s["gate"] == "E")
	var gang_at: Array = Q.piece_starts(gang, false)
	var onto: float = range(gang.size()).map(func(i: int) -> float: return gang_at[i] + gang[i]["ways"]["out"][0][Plan.road_in("E").size() - 1][0]).min()
	var home: float = range(gang.size()).map(func(i: int) -> float: return gang_at[i] + gang[i]["ways"]["out"][0][-1][0]).max()
	var way_off: Array = [Vector3.ZERO] + Q.way_out("E", Vector3.ZERO)
	var held_back: Array = []
	Q.clock = 0.0
	for from5: float in [2.0, 9.0, 40.0]:
		Q.pairs = [{"gate": "E", "from": from5, "at": Vector3.ZERO, "road": way_off, "reach": 1.0}]
		held_back.append([Q.hold_back("E", gang), from5 + (Plan.PIT_GATE[0] + 1.0) / Plan.HAUL_MPS])
	Q.pairs = []
	ok("the crews hold back until the last of the fallen is off the sand, if he is not when they would come", held_back[0][0] == 0.0 and held_back[0][1] < onto
		and held_back[1][1] > onto and absf(held_back[1][0] + onto - held_back[1][1]) < 0.1, "they step onto it at %.1f s; he is off it at %.1f s: %.1f s; at %.1f s: %.1f s" % [onto, held_back[0][1], held_back[0][0], held_back[1][1], held_back[1][0]])
	ok("... but never so long that the set would be out late", held_back[2][0] > held_back[1][0] and held_back[2][0] + home < Plan.CHANGE_S * 0.5 + 0.01,
		"%.1f s at the most, and all of it is out at %.1f s" % [held_back[2][0], held_back[2][0] + home])
	var close: Array = Q.stage_spots("hunt", 0)
	var fault := _together(Q, close, "in", range(close.size()).map(func(i: int) -> float: return 2.5 * i))
	ok("pieces that start 2.5 s apart, in any order and however long they are, are caught (fault)", fault[0] > 0 and fault[1] > 0.6, str(fault))
	ok("a piece is hauled round by degrees, and set down and taken hold of the way round it stands", haul[2] < 30.0 and haul[3] < 3.0,
		"%.0f degrees a second at the most, %.0f in the frame it is set down or taken hold of" % [haul[2], haul[3]])
	# ... and its hands, frame by frame, for one piece of every kind
	var strides := [0, 0.0, 0.0, INF]
	var one := {}
	for st4: String in Plan.STAGES:
		for s4: Dictionary in Q.stage_spots(st4, 0) + Q.stage_spots(st4, 1) + Q.stage_spots(st4, 2):
			if one.has(s4["kind"]):
				continue
			one[s4["kind"]] = s4
			for way4: String in ["in", "out"]:
				var h4 := _hands(Q, s4, way4)
				strides = [strides[0] + h4[0], _worse(strides[1], h4[1]), _worse(strides[2], h4[2]), minf(strides[3], h4[3])]
	ok("no hand moves further in a frame than a walk allows: with his piece, as it is set down or taken hold of, or on his own",
		one.size() == Plan.PIECES.size() and strides[0] > 0 and strides[1] < WALK_STEP, "%d kinds, %d frames; the longest step %.3f m, a walk's is %.3f m" % [one.size(), strides[0], strides[1], Plan.WALK_MPS / 30.0])
	ok("... nor is he turned round in one", strides[2] < 15.0, "%.0f degrees at the most" % strides[2])
	ok("the hands come and go off stage, behind the screen", strides[3] > Plan.SCREEN_R, "%.1f m from the pit's middle at the least" % strides[3])
	var jump: Dictionary = one["wagon_wreck"].duplicate(true)
	var jumps := [[0.0, Vector3(27, 0, 0)], [30.0, Vector3(4, 0, 0)], [30.0, Vector3(6, 0, 4)], [50.0, Vector3(27, 0, 0)]]
	jump["ways"] = {"in": [jumps, jumps]}
	var caught := _hands(Q, jump, "in")
	ok("a hand who is put at his piece's middle as it is set down is caught (fault)", caught[1] > 4.0, "%.2f m" % caught[1])
	for pc: float in [0.25, 1.0, 2.0]:
		var in_road: Array = P.gate_road("E") + [Vector3(3.2, 0, 0)]
		var out_road: Array = P.gate_road("W")
		out_road.reverse()
		# (in at the show's pace; out at the fight engine's own run after the salute, from the far side and from right by the gate)
		var runs := [_runner(P, pc, "E", in_road, KFightBody.RUN / pc, 0.0), _runner(P, pc, "W", [Vector3(5, 0, -3)] + out_road, KFightBody.RUN, 3.0 * pc),
			_runner(P, pc, "W", [Vector3(-10.5, 0, 0)] + out_road, KFightBody.RUN, 3.0 * pc)]
		ok("at pace %.2f a runner finds the bars right up, in and out, and they are down again soon after" % pc, runs.all(func(r: Array) -> bool: return r[0] > 0 and r[1] == 0 and r[2] < 2.0 * pc), str(runs))
	P.bars = {"E": 0.0, "W": 1.0}
	var ran: Vector3 = P.barred(Vector3(13.4, 0, 0.4), 0.3, HEAD)
	ok("bars that are down stop a runner on the near side of them, and nobody beside them; bars that are up stop nobody",
		ran.x < PIERS.x - 0.3 and ran.x > PIERS.x - 0.4 and P.barred(Vector3(14.2, 0, 0), 0.3, HEAD).x > PIERS.y + 0.3
		and [Vector3(9, 0, 0), Vector3(13.4, 0, -2.34), Vector3(-13.4, 0, 0)].all(func(v: Vector3) -> bool: return P.barred(v, 0.3, HEAD) == v), str(ran))
	var rack := func(top: float) -> AABB: return AABB(Vector3(13.5, 0, -Plan.BARS_HALF), Vector3(0.35, top, Plan.BARS_HALF * 2.0))
	ok("no seat's line to the fighting circle passes through a gate's bars or their frame over its lintel", _cut_lines(P, [rack.call(Plan.BARS_TOP)]) == 0, "%d" % _cut_lines(P, [rack.call(Plan.BARS_TOP)]))
	ok("a frame 1 m taller is caught (fault)", _cut_lines(P, [rack.call(Plan.BARS_TOP + 1.0)]) > 0)
	var steps: Array = Plan.PIT_STEPS.map(func(st4: Array) -> AABB: return AABB(Vector3(st4[0], 0, -Plan.PIT_GATE_OUT), Vector3(Plan.PIT_GATE[1] - st4[0], st4[1], Plan.PIT_GATE_OUT * 2.0)))
	ok("nor through the frame of the pit's own gate", _cut_lines(P, steps) == 0, "%d" % _cut_lines(P, steps))
	var flush := AABB(steps[0].position, Vector3(steps[0].size.x, Plan.PIT_STEPS[2][1], steps[0].size.z))
	ok("the same frame as high at the wall's pit side as at its back is caught (fault)", _cut_lines(P, [flush]) > 0, "%d" % _cut_lines(P, [flush]))
	# the scene's own check on what stands in the road sees a lintel that is too low, and a leaf half open
	var beam := BoxMesh.new()
	beam.size = Vector3(0.6, 0.25, 3.74)
	var ajar := BoxMesh.new()
	ajar.size = Vector3(1.85, 2.5, 0.06)
	var low_beam := _parts_in(beam.get_faces(), Transform3D(Basis.IDENTITY, Vector3(11.1, 2.525, 0)), ROAD)
	ok("a lintel 2.4 m up and a leaf half open are caught in a gate's road (fault), a lintel 3.4 m up is not",
		int(low_beam[0]) > 0 and absf((low_beam[1] as AABB).position.y - 2.4) < 0.001 and int(_parts_in(ajar.get_faces(), Transform3D(Basis(Vector3.UP, 0.7), Vector3(12.1, 1.25, 1.25)), ROAD)[0]) > 0
		and int(_parts_in(beam.get_faces(), Transform3D(Basis.IDENTITY, Vector3(11.1, 3.525, 0)), ROAD)[0]) == 0, str(low_beam))
	# the scene's own check on the gates sees bars left down on a man, and bars left up in a bout
	ok("bars hanging lower than a head in the gateway are caught (fault)", _gate_faults(0.74, [HEAD, 0.6], "enter") == [1, 0] and _gate_faults(3.42, [HEAD], "enter") == [0, 0])
	ok("bars up while a bout is fought are caught (fault)", _gate_faults(3.42, [], "fight") == [0, 1] and _gate_faults(0.08, [], "fight") == [0, 0])
	ok("the whole pool came (and the box's guests)", max_crowd == P.seated.size() + P.box_places.size(), "%d of %d" % [max_crowd, P.seated.size() + P.box_places.size()])


func _process(_dt: float) -> bool:
	if arena == null:
		return false
	f += 1
	if f == 1:
		_look_at_props()
	_watch_gates()
	_watch_hands()
	var ph := String(arena.call("phase_name"))
	if ph == "fight" and arena.get("combat") != null and not tired:
		tired = true
		_tire_one()
	if scene_phases.is_empty() or scene_phases[scene_phases.size() - 1] != ph:
		scene_phases.append(ph)
	if ph == "interval" or f > 40000:
		var st: Dictionary = arena.call("report")
		print("SCENE ", st)
		print("SCENE_PHASES ", scene_phases)
		ok("scene: the arena building is drawn", int(st.get("arena_tris", 0)) > 10000, str(st.get("arena_tris", 0)))
		ok("scene: the cage's chain-link is cut into see-through mesh (not solid sheet)", int(st.get("chain_surfaces", 0)) >= 1, str(st.get("chain_surfaces", 0)))
		ok("scene: stage pieces were drawn and moved", int(st.get("pieces_drawn", 0)) > 0)
		ok("scene: a bout ran on the fight engine", int(st.get("bouts_engine", 0)) > 0, str(st.get("bouts", [])))
		ok("scene: the scene ran its session to the interval", ph == "interval", ph)
		ok("scene: the crowd pool took its places", int(st.get("crowd_max", 0)) > 50, str(st.get("crowd_max", 0)))
		_gate_checks()
		_hand_checks()
		ok("scene: nothing of the arena's is drawn that is there for the physics only", _solids(arena).is_empty(), str(_solids(arena)))
		_done()
	return false


# ---------------------------------------------------------------------------- the props, and the hands who haul them, as they are drawn

## the meshes drawn under a node that are there for the physics only: a pack names them *-convcolonly, and they are its props' boxes
static func _solids(under: Node) -> Array:
	return under.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool:
		return m.is_visible_in_tree() and (String(m.name) + (m.mesh.resource_name if m.mesh != null else "")).contains("colonly")).map(
		func(m: MeshInstance3D) -> String: return String(m.name))


## every kind of set piece, as the arena makes it (it lets go of them again in its next frame: no set has them)
func _look_at_props() -> void:
	var boxed: Array = []
	var off: Array = []
	for kind: String in Plan.PIECES:
		var rec: Dictionary = arena.call("_piece_node", {"id": "look." + kind, "kind": kind})
		boxed.append_array(_solids(rec["node"]))
		var big := _half(rec["prop"]) if rec["prop"] != null else Vector3.ZERO
		var a := big.x / float(Plan.PIECES[kind][2])
		var b := big.z / float(Plan.PIECES[kind][3])
		if minf(a, b) < 0.85 or maxf(a, b) > 1.02:
			off.append("%s %.2f x %.2f" % [kind, big.x, big.z])
	ok("scene: no set piece's collision mesh is drawn, all %d kinds" % Plan.PIECES.size(), boxed.is_empty(), "%d drawn %s" % [boxed.size(), boxed.slice(0, 3)])
	ok("scene: ... and the piece itself is, as big as the plan has it", off.is_empty(), str(off))
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file("res://data/props/" + String(Plan.PIECES["boulder"][0]), st)
	var raw := doc.generate_scene(st)
	root.add_child(raw)
	ok("scene: a pack drawn with all that is in its file is caught (fault)", not _solids(raw).is_empty(), "%d" % _solids(raw).size())
	raw.free()


## half the length and depth of what is drawn of a prop, about its own middle, and its top
static func _half(prop: Node3D) -> Vector3:
	var big := Vector3.ZERO
	for m: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false) + ([prop] if prop is MeshInstance3D else []):
		var b := prop.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		big = big.max(Vector3(maxf(-b.position.x, b.end.x), b.end.y, maxf(-b.position.z, b.end.z)))
	return big


var crew := {}                    # the hands who are out, by their place in the crew -> where each was drawn in the last frame
var walked := [0, 0.0, ""]        # the steps they took, the longest of them (metres), and whose it was

## every step of every hand, from where he was drawn in the last frame to where he is drawn now
func _watch_hands() -> void:
	var P := arena.get("plan") as KArenaPlan
	var npcs: Array = (arena.get("crowd") as Node).get("npcs")
	var first := P.seated.size() + P.box_places.size()
	# (the pool makes its figures a few a frame as the arena loads, and the arena has not placed one before its next frame)
	for h in range(clampi(npcs.size() - first, 0, int(arena.get("HAULERS")))):
		var actor := npcs[first + h]["actor"] as Node3D
		var at := actor.global_position
		if not actor.visible or not (arena.get("_slots") as Dictionary).has(first + h):
			crew.erase(h)
			continue
		if crew.has(h):
			walked[0] += 1
			var step := _worse(walked[1], at.distance_to(crew[h]))
			if step != float(walked[1]):
				walked[1] = step
				walked[2] = "hand %d in %s, %.1f s, at %.1f, %.1f" % [h, arena.call("phase_name"), P.clock, at.x, at.z]
		crew[h] = at


func _hand_checks() -> void:
	var a_walk := Plan.WALK_MPS / 30.0 / (arena.get("plan") as KArenaPlan).pace
	ok("scene: no hand moves further in a frame than a walk allows", walked[0] > 0 and walked[1] < a_walk + 0.0005, "%d steps; the longest %.3f m (%s), a walk's is %.3f m" % [walked[0], walked[1], walked[2], a_walk])


var tired := false

## a fighter whose poise is gone still stands (the bars hold him, and he walks out himself); one who is out of the fight does not
func _tire_one() -> void:
	var node: Node3D = arena.get("fighters")[0]["node"]
	var combat := arena.get("combat") as Node
	var rec: Dictionary = (combat.get("by_member") as Dictionary)[node]
	var poise: float = rec["stats"].poise
	rec["stats"].poise = 0.0
	var word := String(combat.call("condition", node))
	var stands := not bool(arena.call("_is_down", node))
	rec["stats"].poise = poise
	rec["ai"].out = true
	var falls := bool(arena.call("_is_down", node))
	rec["ai"].out = false
	ok("scene: a fighter who is worn out is not taken for a fallen one, and a fallen one is", stands and falls, word)


# ---------------------------------------------------------------------------- the gates' bars

const PIERS := Vector2(13.29, 14.07)   # the gateway: between a gate's piers, from their pit side to their back (|x|)
const PIERS_IN := 1.53            # ... from its axis to what is on their inner faces (|z|)
const PIERS_OUT := 2.0            # ... and to their outer ones
const WALLS := 2.69               # ... and to the corridor's walls
const POSTS := Vector3(10.78, 11.86, 1.79)   # the pit's own gateposts, in its wall: |x| from and to, |z| to their inner faces
const POSTS_OUT := 2.13           # ... and to their outer ones
const ROAD := AABB(Vector3(7.2, 0.15, -1.53), Vector3(12.8, 3.19, 3.06))   # the E gate's road, from the sand to the corridor's end: as wide as between its piers, as high as the tallest set piece
const BARS_SHUT := 0.1            # the bars are down with their points no higher than this over the floor
const GAP := 0.3                  # ... and leave no gap as wide as this
const HEAD := 2.0                 # a man's head, helmet and all
var bars := {}                    # gate -> its own meshes of its bars
var opening := {}                 # gate -> its opening as it is drawn, the bars up (_opening)
var gaps := {}                    # gate -> the widest gap in it as it is drawn, the bars down (_gap)
var sledges := {}                 # set piece -> it and its sledge as drawn: half the length, half the width, the top
var gates := {"fighters in": 0, "fighters out": 0, "crew": 0, "pieces": 0, "fallen": 0}   # frames each was seen between a gate's piers
var out_most := 0.0               # the farthest anything of a fighter was from the pit's middle in a bout, as they are drawn
var out_most_at := ""
var in_road := {}                 # gate -> what the building has standing in its road, as it is drawn (_building_in)
var pit_open := {}                # gate -> the opening of the pit's own gate, as it is drawn (_pit_opening)
var pit_seen := {"fighters in": 0, "fighters out": 0, "crew": 0, "pieces": 0, "fallen": 0}   # frames each was seen in the pit's own gates
var pit_tight := INF              # the least anybody or anything has cleared their posts and lintels by
var pit_tight_at := ""
var in_leaf := 0                  # how often one coming in, or the set or its hands, was in the leaf of one
var under := 0                    # ... with the bars lower than its head
var least := INF                  # the least the bars have cleared a head by
var least_at := ""
var tight := INF                  # the least anybody or anything has cleared a pier by
var tight_at := ""
var fight_frames := 0
var up_in_fight := 0


## the plan's set and its hands between a gate's piers now, and how many of them with its bars less than right up
func _passing(P: RefCounted) -> Array:
	var n := 0
	var low := 0
	for s: Dictionary in P.stage_now:
		var at: Dictionary = P.piece_at(s)
		var us: Array = (at["hands"] as Array).map(func(h: Dictionary) -> Vector2: return Vector2((h["pos"] as Vector3).x, 0.3))
		if bool(at["shown"]) and bool(at["moving"]):
			us.append(Vector2((at["pos"] as Vector3).x, float(Plan.PIECES[s["kind"]][2])))
		for u: Vector2 in us:
			if absf(u.x) + u.y > PIERS.x and absf(u.x) - u.y < PIERS.y:
				n += 1
				low += int(float(P.bars[s["gate"]]) < 1.0)
	return [n, low]


## a box on the floor at `at`, half as long as `l` and half as wide as `w`, its length along the +x that `yaw` turns: its corners, |x| and z
static func _box(at: Vector3, yaw: float, l: float, w: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := at + Basis(Vector3.UP, yaw) * Vector3(l * k.x, 0, w * k.y)
		out.append(Vector2(absf(p.x), p.z))
	return out


## how far to a side of the gates' axis such a box reaches where |x| is in `span`; -1 if none of it is there
static func _reach(box: PackedVector2Array, span: Vector2) -> float:
	var out := -1.0
	for part: PackedVector2Array in Geometry2D.intersect_polygons(box, PackedVector2Array([Vector2(span.x, -9), Vector2(span.y, -9), Vector2(span.y, 9), Vector2(span.x, 9)])):
		for v: Vector2 in part:
			out = maxf(out, absf(v.y))
	return out


## is such a box in the leaf of pit gate g, as the plan lays it back on the wall (it is 6 cm thick)?
static func _in_leaf(box: PackedVector2Array, g: String) -> bool:
	var a: Vector2 = Plan.PIT_LEAF[0]
	var b: Vector2 = Plan.PIT_LEAF[1]
	var thick := (b - a).orthogonal().normalized() * 0.03
	var leaf := PackedVector2Array([a + thick, b + thick, b - thick, a - thick].map(func(p: Vector2) -> Vector2: return p if g == "E" else Vector2(p.x, -p.y)))
	return not Geometry2D.intersect_polygons(box, leaf).is_empty()


const BODIES := [Vector2(0.3, 0.3), Vector2(0.49, 2.4), Vector2(1.2, 1.85)]   # half as wide and as long as a man, the tiger and the beetle

## how far from the pit's middle a body reaches that is turned `yaw`, `half` as wide and as long
static func _far(at: Vector3, yaw: float, half: Vector2) -> float:
	return Array(_box(at, yaw - PI / 2, half.y, half.x)).map(func(v: Vector2) -> float: return v.length()).max()


## bodies of every size put down all over the pit and past its wall, turned every way, and held by `hold` (a place, how it is turned, half
## its size: the place it is held at): [how many are in the wall or a leaf after it, how many it moved that were clear, how many there were]
static func _at_the_wall(hold: Callable) -> Array:
	var out := [0, 0, 0]
	for half: Vector2 in BODIES:
		for i in range(60 * 12 * 12):
			var yaw := TAU * float(i % 12) / 12.0
			var from := Vector3(1.2 * float(i / 12 % 12), 0, 0).rotated(Vector3.UP, TAU * float(i / 144) / 60.0)
			var at: Vector3 = hold.call(from, yaw, half)
			out[0] += int(_far(at, yaw, half) > Plan.WALL_IN or _in_leaf(_box(at, yaw - PI / 2, half.y, half.x), "E" if at.x > 0.0 else "W"))
			out[1] += int(at != from and _far(from, yaw, half) < Plan.WALL_IN - 0.2)
			out[2] += 1
	return out


## is one who stands there, half as wide as `half`, in the pit's wall or a post of its gates?
static func _in_wall(at: Vector3, half: float) -> bool:
	var r := Vector2(at.x, at.z).length()
	return r + half > Plan.WALL_IN and r - half < POSTS.y and absf(at.z) + half > POSTS.z


## a man, a man dragged, the tiger and the beetle on their way out by `way` (of a gate, a place, and how long they are either way: the points
## from there), a man from all over the pit, a beast from wherever a bout leaves it: [how many of them are in a post of the pit's own gate or
## its leaf on the way, how many went]
static func _corners_cut(way: Callable) -> Array:
	var out := [0, 0]
	for g: String in ["E", "W"]:
		for who: Vector2 in [Vector2(0.3, 0.3), Vector2(0.9, 0.3), Vector2(2.4, 0.49), Vector2(1.85, 1.2)]:
			for k in range(24 * 10):
				var from := Vector3(minf(Plan.PIT_R - 0.35 - who.y, Plan.FIGHT_R + 2.0 if who.x > 1.0 else INF), 0, 0).rotated(Vector3.UP, TAU * float(k % 24) / 24.0) * float(k / 24 + 1) / 10.0
				var road: Array = [from] + way.call(g, from, who.x)
				var bad := false
				var d := 0.0
				while d < 40.0 and not bad:
					var at: Array = Plan.along(road, d)
					var u: float = absf((at[0] as Vector3).x)
					if u > POSTS.y + who.x and signf((at[0] as Vector3).x) == signf(Plan.gate_pos(g).x):
						break
					# (as it lies the way it goes; the first metre it is still coming round)
					if u > 8.0 and d > 1.0:
						var box := _box(at[0], float(at[1]) - PI / 2, who.x, who.y)
						bad = _reach(box, Vector2(POSTS.x, POSTS.y)) >= POSTS.z or _in_leaf(box, g)
					d += 0.1
				out[0] += int(bad)
				out[1] += 1
	return out


## a set piece hauled in and out again: [how far to a side its sledge reaches between a gate's piers, and between the pit's own gateposts;
## the fastest it is turned there and on the sand, degrees a second; how far it is turned, in the one frame, as it is set down or taken
## hold of, degrees: 180 for one that comes in back to front; how many times (every 0.2 s) it is in the leaf of the pit's gate; and how
## many times one of its hands is in the pit's wall, a post or that leaf]
func _haul(Q: RefCounted, s: Dictionary) -> Array:
	Q.pace = 1.0
	s["t0"] = 0.0
	var pc: Array = Plan.PIECES[s["kind"]]
	var out := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for way: String in ["in", "out"]:
		s["state"] = way
		var tt: Array = Q.piece_times(s)
		var was := INF
		var lay := INF               # the way it lay on its sledge next to where it stands
		Q.clock = 0.0
		for i in range(int((float(tt[0]) + maxf(tt[1], tt[-1])) / 0.2)):
			Q.clock += 0.2
			var at: Dictionary = Q.piece_at(s)
			for h: Dictionary in at["hands"]:
				out[5] += float(_in_wall(h["pos"], 0.3) or _in_leaf(_box(h["pos"], 0.0, 0.3, 0.3), String(s["gate"])))
			if not bool(at["moving"]) or absf((at["pos"] as Vector3).x) > 17.0:
				was = INF
				continue
			# (its runners are 0.25 m longer than it is at either end, its deck 0.1 m wider)
			var box := _box(at["pos"], at["yaw"], float(pc[2]) + 0.25, float(pc[3]) + 0.1)
			out[0] = maxf(out[0], _reach(box, PIERS))
			out[1] = maxf(out[1], _reach(box, Vector2(POSTS.x, POSTS.y)))
			out[4] += float(_in_leaf(box, String(s["gate"])))
			if was != INF:
				out[2] = maxf(out[2], rad_to_deg(absf(wrapf(float(at["yaw"]) - was, -PI, PI))) / 0.2)
			was = at["yaw"]
			if way == "in" or lay == INF:
				lay = was
		out[3] = maxf(out[3], rad_to_deg(absf(angle_difference(lay, float(s["yaw"])))))
	return out


const WALK_STEP := Plan.WALK_MPS / 30.0 + 0.0005      # as far as a walk goes in a frame, 30 to the second (and half a millimetre)


## the greater of two, and one that is no number the greatest of all
static func _worse(a: float, b: float) -> float:
	return INF if is_nan(a) or is_nan(b) else maxf(a, b)


## a set piece's hands from the frame they come to the frame they are gone: [the frames, the longest step of any, the most he turns in
## one (degrees), the nearest to the pit's middle that any of them comes from or goes to]
func _hands(Q: RefCounted, s: Dictionary, way: String) -> Array:
	Q.pace = 1.0
	Q.clock = minf(0.0, s["ways"][way][0][0][0]) - 0.1          # (those who come in for a piece may set out before its own time begins)
	s["state"] = way
	s["t0"] = 0.0
	var out := [0, 0.0, 0.0, INF]
	var was: Array = []
	while Q.clock < 100.0:
		var now: Array = Q.piece_at(s)["hands"]
		if was.is_empty() != now.is_empty():
			for h: Dictionary in was + now:
				out[3] = minf(out[3], Vector2((h["pos"] as Vector3).x, (h["pos"] as Vector3).z).length())
			if now.is_empty():
				break
		for k in range(mini(was.size(), now.size())):
			out[0] += 1
			out[1] = _worse(out[1], (now[k]["pos"] as Vector3).distance_to(was[k]["pos"]))
			out[2] = _worse(out[2], rad_to_deg(absf(angle_difference(float(was[k]["yaw"]), float(now[k]["yaw"])))))
		was = now
		Q.clock += 1.0 / 30.0
	return out


## a set hauled `way`, its pieces started at `starts`, this side of the screen: [how many times (every 0.2 s) two on the move are in one
## another, how deep one on the move goes into one that stands, the nearest a hand's middle comes to his own piece, to another that stands and
## to another that is hauled, and what is clear between the hands of two pieces (metres; less than none inside it)]
func _together(Q: RefCounted, spots: Array, way: String, starts: Array) -> Array:
	Q.pace = 1.0
	var out := [0, 0.0, INF, INF, INF, INF]
	var until := 0.0
	for i in range(spots.size()):
		spots[i]["state"] = way
		spots[i]["t0"] = starts[i]
		var tt: Array = Q.piece_times(spots[i])
		until = maxf(until, float(starts[i]) + float(tt[0]) + float(tt[-1] if way == "in" else tt[1]))
	Q.clock = 0.0
	while Q.clock < until:
		Q.clock += 0.2
		var lies := {}
		var goes := {}
		var hands := {}
		var from := {}                # a piece -> what turns a place on the floor into its own space, and its half-size
		for i in range(spots.size()):
			var at: Dictionary = Q.piece_at(spots[i])
			hands[i] = at["hands"]
			if not bool(at["shown"]) or absf((at["pos"] as Vector3).x) > Plan.SCREEN_R:
				continue
			goes[i] = bool(at["moving"])
			var pc: Array = Plan.PIECES[spots[i]["kind"]]
			# (on the move it is on its sledge)
			var half := Vector2(float(pc[2]), float(pc[3])) + (Vector2(0.25, 0.1) if goes[i] else Vector2.ZERO)
			lies[i] = PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)].map(func(k: Vector2) -> Vector2:
				var p: Vector3 = at["pos"] + Basis(Vector3.UP, at["yaw"]) * Vector3(half.x * k.x, 0, half.y * k.y)
				return Vector2(p.x, p.z)))
			from[i] = [Transform3D(Basis(Vector3.UP, at["yaw"]), at["pos"]).affine_inverse(), half]
		for i: int in lies:
			for j: int in lies:
				if j >= i or not (goes[i] or goes[j]):
					continue
				for both: PackedVector2Array in Geometry2D.intersect_polygons(lies[i], lies[j]):
					if goes[i] and goes[j]:
						out[0] += 1
						continue
					var lo := Vector2(INF, INF)
					var hi := -lo
					for v: Vector2 in both:
						lo = lo.min(v)
						hi = hi.max(v)
					out[1] = maxf(out[1], minf(hi.x - lo.x, hi.y - lo.y))
		for i: int in hands:
			for h: Dictionary in hands[i]:
				if absf((h["pos"] as Vector3).x) > Plan.SCREEN_R:
					continue
				for j: int in from:
					var p: Vector3 = (from[j][0] as Transform3D) * (h["pos"] as Vector3)
					var by := Vector2(absf(p.x), absf(p.z)) - (from[j][1] as Vector2)
					var k := 2 if i == j else (4 if goes[j] else 3)
					out[k] = minf(out[k], by.max(Vector2.ZERO).length() + minf(0.0, maxf(by.x, by.y)))
				for j: int in hands:
					if j > i:
						for h2: Dictionary in hands[j]:
							out[5] = minf(out[5], (h["pos"] as Vector3).distance_to(h2["pos"]) - 0.5)
	return out


## how far from the gates' axis (z) a walk is where it goes by a gate's piers
static func _beside(road: Array) -> Array:
	var out: Array = []
	for i in range(1, road.size()):
		var a: Vector3 = road[i - 1]
		var b: Vector3 = road[i]
		for x: float in [PIERS.x, PIERS.y]:
			if (absf(a.x) - x) * (absf(b.x) - x) < 0.0:
				var z := lerpf(a.z, b.z, (x - absf(a.x)) / (absf(b.x) - absf(a.x)))
				if absf(z) < WALLS:
					out.append(z)
	return out


## room for a man's shoulders there, between the pier on the north side and the corridor's wall
static func _clear_by(z: float) -> bool:
	return -z > PIERS_OUT + 0.25 and -z < WALLS - 0.25


## people (where each of them is) by the set on its way and its hands, within the screen: [how many are within a metre of one, how many in it]
static func _by_the_set(P: RefCounted, people: Array) -> Array:
	var out := [0, 0]
	var near_by: Array = people.filter(func(p: Vector3) -> bool: return p.y < 0.5 and absf(p.z) < 5.0 and Vector2(p.x, p.z).length() < Plan.SCREEN_R)
	for s: Dictionary in P.stage_now if not near_by.is_empty() else []:
		var at: Dictionary = P.piece_at(s)
		var half := Vector2(float(Plan.PIECES[s["kind"]][2]) + 0.25, float(Plan.PIECES[s["kind"]][3]) + 0.1)
		for p: Vector3 in near_by:
			var m := INF
			for h: Dictionary in at["hands"]:
				m = minf(m, (h["pos"] as Vector3).distance_to(p) - 0.5)
			if at["shown"] and at["moving"]:
				var q := (p - (at["pos"] as Vector3)).rotated(Vector3.UP, -float(at["yaw"])).abs()
				var by := Vector2(q.x, q.z) - half
				m = minf(m, by.max(Vector2.ZERO).length() + minf(0.0, maxf(by.x, by.y)) - 0.25)
			out = [out[0] + int(m < 1.0), out[1] + int(m < 0.0)]
	return out


## a runner down `road` at `mps` after `wait` seconds, on a floor with no set: [steps spent between gate g's piers, how many of them with
## the bars less than right up, the seconds from the last of them until the bars are down]
func _runner(P: RefCounted, pace: float, g: String, road: Array, mps: float, wait: float) -> Array:
	P.pace = pace
	P.phase = "after"
	P.stage_now = []
	P.bars = {"E": 0.0, "W": 0.0}
	var L := Plan.path_len(road)
	var n := 0
	var low := 0
	var since := 0.0
	var e := -wait
	while e < 120.0 and (n == 0 or float(P.bars[g]) > 0.0):
		e += 1.0 / 30.0
		var d := minf(maxf(e, 0.0) * mps, L)
		var at: Vector3 = Plan.along(road, d)[0]
		var left: Array = range(1, road.size()).filter(func(i: int) -> bool: return Plan.path_len(road.slice(0, i + 1)) > d).map(func(i: int) -> Vector3: return road[i])
		P.step_bars(1.0 / 30.0, {g: maxf(0.0, -e) + Plan.gate_ahead(g, at, left, 0.3) / mps})
		if absf(at.x) > PIERS.x - 0.3 and absf(at.x) < PIERS.y + 0.3:
			n += 1
			low += int(float(P.bars[g]) < 1.0)
			since = e
	return [n, low, e - since]


## lines from a seated eye (every seat's, the box's) to the fighting circle that pass through one of these boxes (at the E gate, or as they
## are turned round to the W)
func _cut_lines(P: RefCounted, boxes: Array) -> int:
	var n := 0
	for pl: Dictionary in P.places + P.box_places:
		var eye := (pl["pos"] as Vector3) + Vector3(0, Plan.EYE_SEATED, 0)
		for k in range(25):
			var s: Vector2 = Plan._sample(k)
			var to := Vector3(s.x, Plan.SIGHT_Y, s.y)
			for turn: Basis in [Basis.IDENTITY, Basis(Vector3.UP, PI)]:
				n += int(boxes.any(func(b: AABB) -> bool: return b.intersects_segment(turn * eye, turn * to) != null))
	return n


## a gate's triangles as they are drawn now, in its own space: x across the road, y up; each one's box
func _drawn(gate: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	var inv := gate.global_transform.affine_inverse()
	for m: MeshInstance3D in gate.find_children("*", "MeshInstance3D", true, false):
		var xf := inv * m.global_transform
		var v := m.mesh.get_faces()
		for i in range(0, v.size(), 3):
			out.append(AABB(xf * v[i], Vector3.ZERO).expand(xf * v[i + 1]).expand(xf * v[i + 2]))
	return out


## the parts of these triangles that are inside a box: [how many reach into it, the box round what of them is in there, those parts]
static func _parts_in(v: PackedVector3Array, xf: Transform3D, box: AABB) -> Array:
	var n := 0
	var all := AABB()
	var parts: Array = []
	var sides: Array[Plane] = [Plane(Vector3.RIGHT, box.end.x), Plane(Vector3.LEFT, -box.position.x), Plane(Vector3.UP, box.end.y),
		Plane(Vector3.DOWN, -box.position.y), Plane(Vector3.BACK, box.end.z), Plane(Vector3.FORWARD, -box.position.z)]
	for i in range(0, v.size(), 3):
		var part := PackedVector3Array([xf * v[i], xf * v[i + 1], xf * v[i + 2]])
		if not AABB(part[0], Vector3.ZERO).expand(part[1]).expand(part[2]).intersects(box):
			continue
		for side: Plane in sides:
			if not part.is_empty():
				part = Geometry3D.clip_polygon(part, side)
		if part.is_empty():
			continue
		if n == 0:
			all = AABB(part[0], Vector3.ZERO)
		for p: Vector3 in part:
			all = all.expand(p)
		parts.append(part)
		n += 1
	return [n, all, parts]


## what the building has inside a box by gate g, as it is drawn now: node -> the box round what of it is in there. (The box is the E
## gate's; it is turned round to the W.) The crowd, the set and the portcullises are left out. `parts` is given the triangles too
func _building_in(g: String, box: AABB, parts: Array = []) -> Dictionary:
	var out := {}
	var turn := Transform3D(Basis(Vector3.UP, 0.0 if g == "E" else PI), Vector3.ZERO)
	for c: Node in arena.get_children():
		if c == arena.get("crowd") or String(c.name).begins_with("Portcullis") or String(c.name).begins_with("Piece_"):
			continue
		for n: Node in [c] + c.find_children("*", "GeometryInstance3D", true, false):
			var mesh: Mesh = null
			var at: Array = []
			if n is MeshInstance3D:
				mesh = (n as MeshInstance3D).mesh
				at = [(n as Node3D).global_transform]
			elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
				var mm := (n as MultiMeshInstance3D).multimesh
				mesh = mm.mesh
				at = range(mm.instance_count).map(func(i: int) -> Transform3D: return (n as Node3D).global_transform * mm.get_instance_transform(i))
			if mesh == null or not (n as Node3D).is_visible_in_tree():
				continue
			for xf: Transform3D in at:
				var got := _parts_in(mesh.get_faces(), turn * xf, box) if (turn * xf * mesh.get_aabb()).intersects(box) else [0]
				if int(got[0]) > 0:
					out[String(n.name)] = got[1]
					parts.append_array(got[2])
	return out


## how near what stands there (`parts`) comes to the middle of a way on the ground, from above
static func _room_along(way: Array, parts: Array) -> float:
	var flat := func(v: Vector3) -> Vector2: return Vector2(v.x, v.z)
	var out := INF
	for i in range(1, way.size()):
		for part: PackedVector3Array in parts:
			for k in range(part.size()):
				var near := Geometry2D.get_closest_points_between_segments(flat.call(way[i - 1]), flat.call(way[i]), flat.call(part[k]), flat.call(part[(k + 1) % part.size()]))
				out = minf(out, near[0].distance_to(near[1]))
	return out


## the opening of the pit's own gate g, as it is drawn: [from its axis to the nearer of what stands beside it, from the floor to what is
## over it]
func _pit_opening(g: String) -> Array:
	var deep := Vector2(Plan.PIT_STEPS[0][0], POSTS.y)
	var out := [INF, INF]
	for part: AABB in _building_in(g, AABB(Vector3(deep.x, 0.2, 0.0), Vector3(deep.y - deep.x, 1.8, 2.3))).values():
		out[0] = minf(out[0], part.position.z)
	for part: AABB in _building_in(g, AABB(Vector3(deep.x, 0.2, -2.3), Vector3(deep.y - deep.x, 1.8, 2.3))).values():
		out[0] = minf(out[0], -part.end.z)
	for part: AABB in _building_in(g, AABB(Vector3(deep.x, 0.2, -1.0), Vector3(deep.y - deep.x, 4.0, 2.0))).values():
		out[1] = minf(out[1], part.position.y)
	return out


## the leaf of pit gate g as it is drawn: [how far any corner of it is from where the plan has it (its line on the floor), how far the
## nearest is from either end of that line, how far the furthest is from the pit's middle, how high it stands, from and to]
func _leaf(g: String) -> Array:
	var node := arena.find_child("PitGate" + g, true, false)
	node = node.find_child("Leaf", true, false) if node != null else null
	var out := [INF, INF, INF, INF, INF]
	if node == null:
		return out
	var a: Vector2 = Plan.PIT_LEAF[0]
	var b: Vector2 = Plan.PIT_LEAF[1]
	out = [0.0, INF, 0.0, INF, -INF]
	var ends := [INF, INF]
	for m: MeshInstance3D in ([node] if node is MeshInstance3D else []) + node.find_children("*", "MeshInstance3D", true, false):
		for v: Vector3 in m.mesh.get_faces():
			var p := m.global_transform * v
			var q := Vector2(absf(p.x), p.z if g == "E" else -p.z)
			out[0] = maxf(out[0], q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)))
			ends = [minf(ends[0], q.distance_to(a)), minf(ends[1], q.distance_to(b))]
			out[2] = maxf(out[2], q.length())
			out[3] = minf(out[3], p.y)
			out[4] = maxf(out[4], p.y)
	out[1] = maxf(ends[0], ends[1])
	return out


## how far pit gate g as it is drawn stands up out of the plan's steps (and, before the first of them, over the cage's ring)
func _over_steps(g: String) -> float:
	var node := arena.find_child("PitGate" + g, true, false)
	var out := -INF if node != null else INF
	for t: AABB in (_drawn(node) if node != null else []):
		var top := Plan.WALL_TOP
		for st: Array in Plan.PIT_STEPS:
			top = st[1] if minf(absf(t.position.x), absf(t.end.x)) > float(st[0]) - 0.05 else top
		out = maxf(out, t.end.y - top)
	return out


## a gate's opening with its bars as they hang now: [from its axis to the nearer of its piers, from the floor to what is over it, how high
## the whole of it stands, how far from the axis what stands over 4 m reaches]
func _opening(gate: Node3D) -> Array:
	var out := [INF, INF, 0.0, 0.0]
	for t: AABB in _drawn(gate):
		var near := 0.0 if t.position.x * t.end.x <= 0.0 else minf(absf(t.position.x), absf(t.end.x))
		if near > 0.0 and t.position.y < 2.0 and t.end.y > 0.2:
			out[0] = minf(out[0], near)
		if near < 0.7 and t.end.y > 0.2:
			out[1] = minf(out[1], t.position.y)
		out[2] = maxf(out[2], t.end.y)
		if t.end.y > 4.0:
			out[3] = maxf(out[3], maxf(absf(t.position.x), absf(t.end.x)))
	return out


## the widest gap from side to side in a gate as it stands now, from the floor to `high`
func _gap(gate: Node3D, high: float) -> float:
	var all := _drawn(gate)
	var worst := 0.0
	var y := 0.15
	while y < high:
		var at := all.filter(func(t: AABB) -> bool: return t.position.y <= y and t.end.y >= y)
		at.sort_custom(func(a: AABB, b: AABB) -> bool: return a.position.x < b.position.x)
		var to: float = (at[0] as AABB).end.x
		for t: AABB in at:
			worst = maxf(worst, t.position.x - to)
			to = maxf(to, t.end.x)
		y += 0.1
	return worst


func _gate(g: String) -> Node3D:
	return arena.find_child("Portcullis" + g, false, false) as Node3D


## how high over the floor the points of a gate's bars are, read off what is drawn, whatever moves it
func _bars_low(g: String) -> float:
	if not bars.has(g):
		var slab := _gate(g).find_child("Pivot_BasaltSlab", true, false)
		bars[g] = slab.find_children("*", "MeshInstance3D", true, false) + ([slab] if slab is MeshInstance3D else [])
	var low := INF
	for m: MeshInstance3D in bars[g]:
		low = minf(low, (m.global_transform * m.get_aabb()).position.y)
	return low


## everyone in the arena who is on the move, and every set piece: [what, who, by which gate, the box it takes on the floor (_box), how high
## its head is]
func _movers(ph: String) -> Array:
	var out: Array = []
	var add := func(what: String, who: String, at: Vector3, yaw: float, size: Vector3) -> void:
		out.append([what, who, "E" if at.x > 0.0 else "W", _box(at, yaw, size.x, size.y), size.z])
	var bout := ph == "fight" or ph == "after" and not bool(arena.get("_after_walk"))
	for fd: Dictionary in arena.get("fighters"):
		var node: Node3D = fd["node"] if is_instance_valid(fd["node"]) else null
		if node == null:
			continue
		var big: Vector3 = (node as KCombatCreature).drawn_box().size if node is KCombatCreature else Vector3(0.6, HEAD, 0.6)
		if bout:
			var drawn: Node3D = node.get("holder") if node is KFightBody else node
			var far := _far(drawn.global_position, drawn.global_rotation.y, Vector2(big.x, big.z) * 0.5)
			if far > out_most:
				out_most = far
				out_most_at = "%s in %s" % [fd["kind"], (arena.get("plan") as KArenaPlan).card.get("key", "")]
		if bool(fd.get("down", false)) and node is KCombatCreature:
			# (on its side, all of it to one side of its feet)
			var lies: AABB = (node as KCombatCreature).pose.transform * (node as KCombatCreature).drawn_box()
			add.call("fallen", fd["kind"], node.global_transform * lies.get_center(), node.rotation.y - PI / 2, Vector3(lies.size.z * 0.5, lies.size.x * 0.5, lies.end.y))
		elif bool(fd.get("down", false)):
			add.call("fallen", fd["kind"], node.global_position, node.rotation.y - PI / 2, Vector3(0.9, 0.3, 0.6))
		else:
			add.call("fighters in" if ph in ["enter", "fight"] else "fighters out", fd["kind"], node.global_position, 0.0, Vector3(big.z * 0.5, big.x * 0.5, big.y))
	var P := arena.get("plan") as KArenaPlan
	var attendants: Dictionary = arena.get("drag_hands")
	for i: int in attendants:
		add.call("crew", "attendant", attendants[i]["pos"], 0.0, Vector3(0.3, 0.3, HEAD))
	for s: Dictionary in P.stage_now:
		var at: Dictionary = P.piece_at(s)
		for h2: Dictionary in at["hands"]:
			add.call("crew", "hand", h2["pos"], 0.0, Vector3(0.3, 0.3, HEAD))
		if bool(at["shown"]) and bool(at["moving"]):
			add.call("pieces", s["kind"], at["pos"], at["yaw"], _sledge(s))
	return out


## a set piece and its sledge as they are drawn: half its length, half its width, its top
func _sledge(s: Dictionary) -> Vector3:
	if not sledges.has(s["kind"]):
		var rec: Dictionary = (arena.get("piece_nodes") as Dictionary).get(s["id"], {})
		if rec.is_empty():
			return Vector3.ZERO
		var big := Vector3.ZERO
		var node := rec["node"] as Node3D
		for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			var b := node.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
			big = big.max(Vector3(maxf(-b.position.x, b.end.x), maxf(-b.position.z, b.end.z), b.end.y))
		sledges[s["kind"]] = big
	return sledges[s["kind"]]


## what is wrong at a gate with its bars' points `low` over the floor and these heads between its piers: how many heads the bars are
## lower than (by more than a centimetre), and 1 if they are not down while a bout is fought
static func _gate_faults(low: float, heads: Array, ph: String) -> Array:
	return [heads.filter(func(h: float) -> bool: return low < h - 0.01).size(), int(ph == "fight" and low > BARS_SHUT)]


func _watch_gates() -> void:
	var ph := String(arena.call("phase_name"))
	var P := arena.get("plan") as KArenaPlan
	var all := _movers(ph)
	fight_frames += int(ph == "fight")
	for g: String in ["E", "W"]:
		var low := _bars_low(g)
		if not opening.has(g) and float(P.bars[g]) == 1.0:
			opening[g] = _opening(_gate(g))
		if not gaps.has(g) and ph == "fight" and opening.has(g):
			gaps[g] = _gap(_gate(g), opening[g][1])
		var heads: Array = []
		for a: Array in all:
			var box: PackedVector2Array = a[3]
			var reach := _reach(box, PIERS) if a[2] == g else -1.0
			# (one whose middle is past a pier is beside the gate)
			if reach < 0.0 or absf(box[0].y + box[2].y) * 0.5 > PIERS_OUT:
				continue
			var where := "%s (%s) at the %s gate in %s, %.1f s" % [a[0], a[1], g, ph, P.clock]
			heads.append(a[4])
			gates[a[0]] = int(gates[a[0]]) + 1
			if low - float(a[4]) < least:
				least = low - float(a[4])
				least_at = "%s: bars %.2f m, head %.2f m" % [where, low, a[4]]
			if opening.has(g) and float(opening[g][0]) - reach < tight:
				tight = float(opening[g][0]) - reach
				tight_at = "%s: pier %.2f m, reaches %.2f m" % [where, opening[g][0], reach]
		var bad := _gate_faults(low, heads, ph)
		under += int(bad[0])
		up_in_fight += int(bad[1])
	_watch_pit_gates(all, "%s, %.1f s" % [ph, P.clock])


## the pit's own gates, as the building draws them, and whoever and whatever goes through them now
func _watch_pit_gates(all: Array, now: String) -> void:
	for g: String in ["E", "W"]:
		if not in_road.has(g):
			in_road[g] = _building_in(g, ROAD)
			pit_open[g] = _pit_opening(g)
	for a: Array in all:
		var box: PackedVector2Array = a[3]
		# (who walks or is dragged out starts where the bout left it, by the leaf or not: _corners_cut has their ways)
		in_leaf += int(a[0] in ["fighters in", "pieces"] and _in_leaf(box, a[2]) or a[1] == "hand" and _in_leaf(box, a[2]))
		var reach := _reach(box, Vector2(POSTS.x, POSTS.y))
		if reach < 0.0 or absf(box[0].y + box[2].y) * 0.5 > POSTS_OUT:
			continue
		pit_seen[a[0]] = int(pit_seen[a[0]]) + 1
		var room := minf(float(pit_open[a[2]][0]) - reach, float(pit_open[a[2]][1]) - float(a[4]))
		if room < pit_tight:
			pit_tight = room
			pit_tight_at = "%s (%s) at the %s gate in %s: reaches %.2f m, head %.2f m" % [a[0], a[1], a[2], now, reach, a[4]]


func _gate_checks() -> void:
	print("GATES ", gates, " under=", under, " fight_frames=", fight_frames, " up_in_fight=", up_in_fight, " openings=", opening, " gaps=", gaps)
	# (who walks out and who is dragged out is the fight's dice; a bout may end with neither)
	ok("scene: fighters, crews and set pieces went through the gates", int(gates["fighters in"]) > 0 and int(gates["crew"]) > 0 and int(gates["pieces"]) > 0, str(gates))
	ok("scene: nobody is in a gateway while its bars are lower than their head", under == 0, "%d times; the least room: %s" % [under, least_at])
	ok("scene: nobody and nothing that goes through a gate brushes its piers", tight >= 0.0, "the least room %.2f m: %s" % [tight, tight_at])
	ok("scene: in a bout nobody is in the pit's wall, past it or in its gates", out_most > 1.0 and out_most <= Plan.WALL_IN, "at most %.1f m from the middle: %s" % [out_most, out_most_at])
	ok("scene: the bars are down while a bout is fought", fight_frames > 0 and up_in_fight == 0, "up %d times in %d frames of fighting" % [up_in_fight, fight_frames])
	ok("scene: ... and close the gateway from the floor to the lintel", gaps.size() == 2 and gaps.values().all(func(w: float) -> bool: return w < GAP), str(gaps))
	ok("scene: a gate with its bars up stands under every seat's line to the fighting circle", opening.size() == 2 and opening.values().all(func(o: Array) -> bool: return o[2] <= Plan.BARS_TOP and o[3] <= Plan.BARS_HALF), str(opening))
	print("PIT_GATES ", pit_seen, " open=", pit_open, " in_road=", in_road, " in_leaf=", in_leaf, " leaf E=", _leaf("E"), " W=", _leaf("W"))
	ok("scene: nothing of the building stands in a gate's road, from the sand to the corridor's end, as high as the tallest set piece",
		in_road.size() == 2 and in_road.values().all(func(d: Dictionary) -> bool: return d.is_empty()), str(in_road))
	ok("scene: fighters, crews and set pieces go through the pit's own gates and brush neither their posts nor their lintels",
		int(pit_seen["fighters in"]) > 0 and int(pit_seen["crew"]) > 0 and int(pit_seen["pieces"]) > 0 and pit_tight >= 0.0,
		"%s; the least room %.2f m: %s" % [pit_seen, pit_tight, pit_tight_at])
	# the ways of those on foot, from the portcullis out to the plaza: in by the side, out by the middle (dragged too), and the crowd's
	var P := arena.get("plan") as KArenaPlan
	var room := {}
	var cut := INF
	for g: String in ["E", "W"]:
		var parts: Array = []
		_building_in(g, AABB(Vector3(13.0, 0.1, -12.0), Vector3(18.0, 1.9, 24.0)), parts)
		var ways := {"in": Plan.road_in(g), "out": Plan.road_out(g)}
		for pl: Dictionary in P.places:
			var pts: Array = P.path_to(pl)
			if not ways.has("crowd") and (pts[0] as Vector3).distance_to(Plan.offstage(g)) < 0.1:
				ways["crowd"] = pts.slice(0, range(pts.size()).find_custom(func(i: int) -> bool: return absf((pts[i] as Vector3).x) < 13.2))      # (not up into the stands)
		for w: String in ways:
			var way: Array = (ways[w] as Array).filter(func(v: Vector3) -> bool: return absf(v.x) > 13.2).map(func(v: Vector3) -> Vector3: return v if g == "E" else Vector3(-v.x, v.y, -v.z))
			room[g + " " + w] = snappedf(_room_along(way, parts), 0.01)
		cut = minf(cut, _room_along([Vector3(24.2, 0, 1.3), Vector3(25.8, 0, 3.0), Vector3(27, 0, 9)], parts))
	ok("scene: nothing of the building stands in the ways on foot between the gates and the plaza, with room for the widest beast on the way out",
		room.size() == 6 and room.keys().all(func(k: String) -> bool: return room[k] >= {"in": 0.3, "out": 1.25, "crowd": 0.25}[k.get_slice(" ", 1)]), str(room))
	ok("scene: a way out that turns off sooner goes through a light pole, and is caught (fault)", cut < 0.3, "%.2f m" % cut)
	for g: String in ["E", "W"]:
		var lf := _leaf(g)
		ok("scene: the leaf of the pit's %s gate is laid back on the wall, where the plan has it" % g, lf[0] < 0.08 and lf[1] < 0.08 and lf[2] < Plan.WALL_IN + 0.06 and lf[3] < 0.1 and lf[4] > 2.0, str(lf))
	ok("scene: and nobody who comes in, no set piece and no hand of the crews goes through it", in_leaf == 0, "%d times" % in_leaf)
	ok("scene: what is drawn of the pit's gates stands no higher than the steps the seats' lines are checked against", maxf(_over_steps("E"), _over_steps("W")) < 0.01, "%.3f m, %.3f m" % [_over_steps("E"), _over_steps("W")])
	# (the arena cuts its gates out of the Cauldron's rig, and leaves the rig as it is for The Drum)
	var rig := KratorHeroStationRig.make("drum_cauldron_arena_portcullis_rig")
	root.add_child(rig)
	var own: AABB = _drawn(rig).reduce(func(a: AABB, b: AABB) -> AABB: return a.merge(b))
	ok("scene: the rig itself keeps its size, 3.24 m across and 3.36 m high", absf(own.size.x - 3.24) < 0.02 and absf(own.end.y - 3.36) < 0.02, str(own))
	rig.free()
