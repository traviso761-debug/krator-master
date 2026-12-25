extends SceneTree
## The Thunderdome's show as plain data (arena/arena_plan.gd), no scene: two sessions of the timetable run on a fast clock,
## and the scene's own director (thunderdome_arena.gd's bout and stage logic) for one session, headless. Checks:
##   the phases come in the order the show runs (fill, then each bout enter-fight-after-change, the last bout's after
##   followed by empty and the interval, then the next session's fill); the house fills, stays full and empties; every
##   spectator walks in and out off the sand; each card's stage comes in before its bout and goes after it, outside the
##   fighting circle, and the next card's set replaces it; a beast hunt brings rocks and brush, a duel clears the floor;
##   the pit holds a man and a beast clear of its wall and of the set, and lets them out by an open gate; the floor waits for
##   whoever is still walking out, and the next step for the last of the hands;
##   the sets are hauled in and out by the gates' openings with nothing and nobody through anything else, and nobody jumps;
##   the crowd rises when a fighter falls. Each check has a fault it must catch (a piece put in the circle, a wall raised).
##   The gates' bars are up over every set, over the fallen and over those who haul them, down in a bout, and in no seat's line to the
##   fight, nor is the frame of the pit's own gates. Whatever is hauled or dragged keeps between a gate's piers and the pit's own
##   gateposts, and the crowd goes by beside them. Whoever leaves the pit goes out between those posts, not through them. The crowd's
##   ways in go by the doorways in the corridors' walls and before the ends of the S tunnel, through nothing that stands there.
##   <godot> --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
## With '--' --scene it also loads thunderdome_arena.tscn headless and runs its director for a session (the stage pieces,
## the bouts on the combat engine, the crowd bound to its pool), and watches both gates every frame, as they are drawn: whoever and
## whatever goes through clears the piers, the lintel and the bars, and the pit's own gate before them, and while a bout is fought the
## bars are down and close the gateway. And it walks every way in, to each row and to the box, through all that the scene draws.

const Plan := preload("res://arena/arena_plan.gd")

var errors := preload("res://tests/arena/arena_errors.gd").new()
var fails := 0
var passes := 0
var with_scene := false
var arena: Node3D = null
var f := 0
var scene_phases: Array = []
var far := 0.0                    # the furthest from the middle that a fighter of the scene's has stood in a bout


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	OS.add_logger(errors)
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
	ok("nothing of the arena's own made a script error on the way", errors.seen.is_empty(), "; ".join(errors.seen.keys()))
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
	# (from the middle of a stand: at the E and the W an eye looks in through the open gate)
	var eye_at := func(r: float, y: float) -> Vector3: return Vector3(r * cos(0.8), y, r * sin(0.8))
	ok("sight: the kit's old tier 1 front row is blind (fault caught)", Plan.sight(eye_at.call(13.66, 0.9 + 0.45 - 0.48 + 1.26)) < Plan.SEE_MIN)
	ok("sight: a line through the cage's top ring is blocked (fault caught)", Plan.sight(eye_at.call(14.0, 11.5)) < 1.0)
	ok("sight: a row sunk 1 m below its rake loses the near edge (fault caught)", Plan.sight(eye_at.call(14.45, float(P.rows[0][4]) - 1.0 + 1.23)) < 1.0)
	ok("sight: an eye below the wall sees no floor (fault caught)", Plan.sight(eye_at.call(14.0, 2.0)) == 0.0)
	ok("sight: an eye high over the stands sees it all", Plan.sight(eye_at.call(20.0, 30.0)) == 1.0)
	ok("every quadrant has an aisle stair", P.stair_list.size() >= 4 * 20 and range(4).all(func(q: int) -> bool: return P.stair_list.any(func(s: Dictionary) -> bool: return int(s["quad"]) == q)))
	var bad_steps := 0
	for s0: Dictionary in P.stair_list:
		if float(s0["rise"]) > 0.231 or float(s0["rise"]) < 0.15 or float(s0["going"]) < 0.2:
			bad_steps += 1
	ok("every step a real stair's (rise 0.15-0.23 m, going 0.2 m or more)", bad_steps == 0, "%d bad" % bad_steps)
	# the crews: a set comes in (and is struck) with every hand back off stage inside the fill and the emptying of the house, by twelve hands
	var span_bad := 0
	var worst_span := 0.0
	for n2 in range(60):
		var c2: Dictionary = P.pick_card(n2)
		var sp2: Array = P.stage_spots(String(c2["stage"]), n2)
		var span := maxf(P.set_span(sp2), P.set_span(sp2, true)) / P.pace
		worst_span = maxf(worst_span, span)
		if span > minf(Plan.FILL_S, Plan.EMPTY_S) or sp2.size() * 2 > 12:
			span_bad += 1
	ok("every set is in (or struck) with its crew off stage while the house fills (or empties)", span_bad == 0,
		"worst %.1f s, %d bad" % [worst_span, span_bad])
	_haul_checks()
	# nobody starts or ends a walk in view: no seat (nor the box) sees a standing head where people come from or go to. Nor do more than a few, at
	# the very edge of their view of the pit, see a yard: a sledge as broad and as high as they come, down to its runners, and its hands before it
	var from_there: Array = [Vector3(16.0, 1.8, 30.0), Vector3(-16.0, 1.8, 30.0)]
	for g4: String in ["E", "W"]:
		var way4: Vector2 = Plan.HANDS_WAY[0]
		from_there.append_array([Plan.offstage(g4) + Vector3(0, 1.8, 0), Plan.offstage(g4, true) + Vector3(0, 1.8, 0),
			Vector3(way4.x if g4 == "E" else -way4.x, 1.8, way4.y)])
	var yard := func(z: float) -> Array:
		var of: Array = []
		for sg4: float in [-1.0, 1.0]:
			for y4: float in [0.1, 1.8, 3.5]:
				of.append(Vector3(Plan.YARD_X * sg4, minf(y4, 1.8), z))
				of.append_array([-1.5, 0.0, 1.5].map(func(u: float) -> Vector3: return Vector3((Plan.YARD_X + u) * sg4, y4, z + Plan.HANDS_OFF)))
		return of
	var eyes: Array = (P.places + P.box_places).map(func(pl3: Dictionary) -> Vector3: return (pl3["pos"] as Vector3) + Vector3(0, Plan.EYE_SEATED, 0))
	var seers := func(of: Array) -> int:
		return eyes.filter(func(eye: Vector3) -> bool: return of.any(func(o4: Vector3) -> bool:
			var face := Vector2(-eye.x, -eye.z).normalized()
			return face.dot(Vector2(o4.x - eye.x, o4.z - eye.z).normalized()) > cos(deg_to_rad(60.0)) and Plan.seen_outside(eye, o4))).size()
	var seen_n: int = seers.call(from_there)
	ok("off stage is out of sight of every seat watching the pit (people come and go unseen)", seen_n == 0, "%d of %d see it" % [seen_n, eyes.size()])
	var yard_n: int = seers.call(yard.call(Plan.YARD_Z))
	ok("... and so are the yards the sledges come from, but for one in a hundred", yard_n <= eyes.size() / 100, "%d of %d" % [yard_n, eyes.size()])
	var near_n: int = seers.call(yard.call(Plan.YARD_Z - 2.0))
	ok("... which would not do 2 m nearer to the gate's axis (fault)", near_n > eyes.size() / 20, "%d of %d" % [near_n, eyes.size()])
	# (the last to be seen of one who is dragged off there is his far end: a man's, a lizard's, a tiger's)
	var off4 := Plan.new()
	var last4: Array = []
	var short4: Array = []
	for k4 in range(24):
		var half4: float = [0.95, 1.3, 2.1][k4 % 3]
		var d4 := {"pos": off4.hold(Vector3(Plan.h01(k4, 1, 74) * 16.0 - 8.0, 0, Plan.h01(k4, 2, 74) * 16.0 - 8.0), half4),
			"yaw": Plan.h01(k4, 3, 74) * TAU, "half": half4, "wide": 0.6}
		off4.fallen = [d4]
		off4._fetch(d4, off4._floor(Plan.edge_of([])))
		var tail4: PackedVector2Array = d4["tail"]
		for to4: Array in [[last4, tail4.size() - 1], [short4, tail4.size() - 1 - int(Plan._train(d4) / Plan.WAY_DS)]]:
			(to4[0] as Array).append(seers.call([Vector3(tail4[to4[1]].x, 0.6, tail4[to4[1]].y)]))
	ok("... and so is whoever is dragged off there, to the last of him, before he is taken out of the show", last4.max() <= eyes.size() / 100,
		"%d of %d at the most" % [last4.max(), eyes.size()])
	ok("... which he would not be with those who drag him only just there (fault)", short4.max() > eyes.size() / 20,
		"%d of %d" % [short4.max(), eyes.size()])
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
	# and through nothing on the ground: the corridors' walls but for their doorways, the ends of the S tunnel, its gate and its arch
	var ways := _ways_in(P)
	var room := _room(ways)
	ok("the crowd's ways in go through the doorways and before the tunnel's ends, a body clear of all that stands there", ways.size() > 50 and room[0] >= TRUNK[0], "the least room %.2f m, at %s" % room)
	var off_door := ways.duplicate()
	off_door.append([[Vector3(14.6, 0, -2.345), Vector3(14.6, 0, -3.4), false]])
	ok("a way through the corridor's wall beside its doorway is caught (fault)", _room(off_door)[0] < TRUNK[0])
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
	# what holds a bout in: a man (0.35 m from his middle to what he stands before) and a beetle (1.38 m), in every card's set
	var through := 0
	var pushed := 0
	var caught := 0
	for n3 in range(40):
		var set3: Array = P.stage_spots(String(P.pick_card(n3)["stage"]), n3)
		P.edge = Plan.edge_of(set3)
		for half: float in [Plan.BODY_HALF, 1.38]:
			for i4 in range(72):
				var way := Vector3(cos(TAU * float(i4) / 72.0), 0, sin(TAU * float(i4) / 72.0))
				var at := P.hold(way * 30.0, half)
				through += int(at.length() > Plan.PIT_R - half + 0.01 or _in_set(at, set3) or _in_set(at + way * (half - 0.02), set3))
				pushed += int(not P.hold(way * (Plan.FIGHT_R - half), half).is_equal_approx(way * (Plan.FIGHT_R - half)))
				# from there he walks out by his gate, a step at a time, straight for its mouth and held in all the way
				var mouth := Plan.gate_pos("E" if n3 % 2 == 0 else "W")
				var strides := 0
				while at.distance_to(mouth) > 0.1 and strides < 800:
					at = P.hold(at.move_toward(mouth, 0.05), half, true)
					strides += 1
				caught += int(strides == 800)
	ok("the pit holds a man and a beast clear of its wall and of every piece, 40 cards", through == 0, "%d places" % through)
	ok("... leaves them the whole of the fighting circle", pushed == 0, "%d places" % pushed)
	ok("... and is never in the way of one who leaves by an open gate", caught == 0, "%d caught" % caught)
	ok("... whom a shut gate keeps in", P.hold(Plan.gate_pos("E")).length() < Plan.PIT_R)
	P.edge = Plan.edge_of([])
	var sees := {"id": "fault", "kind": "boulder", "spot": Vector3(0, 0, -8.0), "yaw": 0.0, "gate": "E", "half": 1.4}
	ok("a pit that does not know of a piece on its floor is caught (fault)", _in_set(P.hold(Vector3(0, 0, -8.0)), [sees]))
	P.edge = PackedFloat32Array()

	# the floor after a bout: changed in ten seconds, or as soon as whoever is up has walked out, or in the end whether he has or not
	var waits: Array = []
	for walks_s: float in [0.0, 20.0, INF]:
		var W := Plan.new()
		W._go("after")
		while W.phase == "after" and W.t < 100.0:
			W.leaving = W.t < walks_s
			W.step(0.05)
		waits.append(snappedf(W.clock, 0.1))
	ok("the floor waits for whoever is still walking out, but not for ever", absf(waits[0] - Plan.AFTER_S) < 0.15 and absf(waits[1] - 20.0) < 0.15
		and absf(waits[2] - Plan.AFTER_MAX_S) < 0.15, "changed after %s s" % str(waits))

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
	var held_ok := true
	var hands_off := true
	var lane := INF
	P.lying = func() -> Array: return _dead(P, P.n_bouts, 1 + P.n_bouts % 3)
	while P.session < 2 and P.clock < 2000.0:
		P.step(dt)
		P.step_bars(dt)
		var acts: Array = P.crowd_actors()
		max_crowd = maxi(max_crowd, acts.size())
		for a: Dictionary in acts:
			var p: Vector3 = a["pos"]
			if Vector2(p.x, p.z).length() < Plan.PIT_R + 0.9:
				on_sand += 1
		# (those of the crowd who walk by the gates, against the sledges and the hands on theirs)
		for s4: Dictionary in P.stage_now if P.phase in ["fill", "empty"] else []:
			var at4: Dictionary = P.piece_at(s4)
			if not at4["moving"] and (at4["hands"] as Array).is_empty():
				continue
			var their := [_rect(s4, at4)] if at4["moving"] else []
			their.append_array((at4["hands"] as Array).map(func(h: Dictionary) -> Array: return _man(h["pos"])))
			for a4: Dictionary in acts:
				var p4: Vector3 = a4["pos"]
				if p4.y < 0.5 and absf(p4.z) < 8.0:
					for one: Array in their:
						lane = minf(lane, -_deep(one, _man(p4)))
		if P.phase != prev_phase:
			if P.phase == "enter":
				full_at_enter = full_at_enter and acts.size() == P.seated.size() + P.box_places.size() and acts.all(func(a: Dictionary) -> bool: return bool(a.get("seated", false)) or bool(a.get("standing", false)))
				# the card's set is on the floor (arrived) when its fighters come in
				var st: String = P.card["stage"]
				var want: int = (Plan.STAGES[st] as Array).size()
				var arrived := P.stage_now.filter(func(s: Dictionary) -> bool: return String(s["state"]) == "in" and not bool(P.piece_at(s)["moving"]) and bool(P.piece_at(s)["shown"]))
				pieces_before_bout = pieces_before_bout and arrived.size() == want
				stage_by_bout.append([P.card["key"], st, arrived.size()])
			if P.phase in ["enter", "interval"]:
				hands_off = hands_off and P.stage_now.all(func(s: Dictionary) -> bool: return (P.piece_at(s)["hands"] as Array).is_empty()) \
					and P.fallen.all(func(d: Dictionary) -> bool: return P.drag_at(d)["gone"])
			if P.phase == "fight":
				held_ok = held_ok and P.stage_now.all(func(s: Dictionary) -> bool: return not _in_set(P.hold(s["spot"]), P.stage_now))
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
	ok("the crowd rises when a fighter falls", rose)
	ok("each card's set stands on the floor when its bout begins", pieces_before_bout, str(stage_by_bout))
	ok("... and holds its fighters off it", held_ok)
	ok("... and the hands who set it, who struck the last and who dragged the fallen off, are off the floor by then", hands_off)
	ok("the crowd goes by the gates clear of the sledges and their hands", lane > 0.0, "%.2f m between them at the least" % lane)
	ok("pieces came in and stood", piece_seen_in)
	ok("no piece ever in the fighting circle", stage_ok)
	ok("the gates' bars are right up over every set, over the fallen and over those who haul them, between their piers", met > 0 and hit == 0, "%d of %d; %d lifts in two sessions" % [hit, met, lifts])
	ok("bars that stay down on them are caught (fault)", stuck)
	ok("the bars are down while a bout is fought", fought_up == 0, "%d" % fought_up)
	ok("a body's way to the piers is measured down its path: before them, between them, past them, and away from them",
		is_equal_approx(Plan.gate_ahead("E", Vector3(20, 0, 3), [Vector3(17, 0, 0), Vector3(11.4, 0, 0)], 0.3), 3.0 * sqrt(2.0) + 17.0 - 14.37)
		and Plan.gate_ahead("W", Vector3(-13.6, 0, 0), [], 0.3) == 0.0 and Plan.gate_ahead("W", Vector3(-12.9, 0, 0), [Vector3(0, 0, 0)], 0.3) == INF
		and Plan.gate_ahead("E", Vector3(-12.0, 0, 0), [Vector3(-20, 0, 0)], 0.3) == INF)
	var cut := _corners_cut(P.way_out)
	ok("whoever walks out, from anywhere in the pit, keeps between the pit's own gateposts and clear of its leaf", cut[0] == 0 and cut[1] > 1000, "%d of %d" % cut)
	var straight := _corners_cut(func(g: String, _from: Vector3) -> Array: return [Plan.gate_pos(g), Plan.offstage(g)])
	ok("one who makes straight for the gate's middle from beside it is caught (fault)", straight[0] > 0, "%d of %d" % straight)
	for pc: float in [0.25, 1.0, 2.0]:
		var in_road: Array = P.gate_road("E") + [Vector3(3.2, 0, 0)]
		var out_road: Array = P.gate_road("W")
		out_road.reverse()
		# (in at a run, at the show's pace; out at a walk after the salute, from the far side and from right by the gate)
		var runs := [_runner(P, pc, "E", in_road, KFightBody.RUN / pc, 0.0), _runner(P, pc, "W", [Vector3(5, 0, -3)] + out_road, KFightBody.WALK, 3.0 * pc),
			_runner(P, pc, "W", [Vector3(-10.5, 0, 0)] + out_road, KFightBody.WALK, 3.0 * pc)]
		ok("at pace %.2f a fighter finds the bars right up, in and out, and they are down again soon after" % pc, runs.all(func(r: Array) -> bool: return r[0] > 0 and r[1] == 0 and r[2] < 2.0 * pc), str(runs))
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


## what stands by the ways out to the yards, measured off the scene: the screen's edges at either opening, the light pole's footing outside each,
## the beasts' cages by the E gate. Each a rectangle on the floor: [its middle, yaw, half its length, half its breadth]
const THINGS := [[Vector2(24.23, 3.2), 0.0, 0.1, 0.08], [Vector2(24.23, -3.2), 0.0, 0.1, 0.08], [Vector2(-24.23, 3.2), 0.0, 0.1, 0.08],
	[Vector2(-24.23, -3.2), 0.0, 0.1, 0.08], [Vector2(25.87, 3.93), 0.0, 0.4, 0.4], [Vector2(-26.27, -4.33), 0.0, 0.4, 0.4],
	[Vector2(15.95, 2.2), 0.0, 0.58, 0.3]]


## ... a piece as it stands, or on its sledge; and one of the people
func _rect(s: Dictionary, at: Dictionary) -> Array:
	var on: float = 1.0 if at["moving"] else 0.0
	var p: Vector3 = at["pos"]
	return [Vector2(p.x, p.z), float(at["yaw"]), float(Plan.PIECES[s["kind"]][2]) + 0.25 * on, float(Plan.PIECES[s["kind"]][3]) + 0.1 * on]


func _man(p: Vector3) -> Array:
	return [Vector2(p.x, p.z), 0.0, 0.2, 0.2]


## how deep two of them lie in each other (less than nothing: how far from each other, the way that separates them best)
func _deep(a: Array, b: Array) -> float:
	var least := INF
	for r: Array in [a, b]:
		for ax: Vector2 in [Vector2(cos(r[1]), -sin(r[1])), Vector2(sin(r[1]), cos(r[1]))]:
			var reach := 0.0
			for q: Array in [a, b]:
				reach += absf(Vector2(cos(q[1]), -sin(q[1])).dot(ax)) * float(q[2]) + absf(Vector2(sin(q[1]), cos(q[1])).dot(ax)) * float(q[3])
			least = minf(least, reach - absf(((b[0] as Vector2) - (a[0] as Vector2)).dot(ax)))
	return least


## a plan whose attendants pay no heed to where the others of the fallen lie, for a fault
class Heedless extends "res://arena/arena_plan.gd":
	func _on_others(_d: Dictionary, _p: Vector2) -> float:
		return 0.0


## so many who lie on the sand after the n-th bout: of two the first is a beast; each lies in his own third of the pit, or half of it. SIDE:
## a beast and a man who fell side by side, as they mostly do; MOUTH: one who fell in the mouth of a gate, where everybody comes in by him
const SIDE := -2
const MOUTH := -1
func _dead(P: Plan, n: int, many: int) -> Array:
	if many == MOUTH:
		var at := Vector3((8.4 + 1.2 * Plan.h01(n, 1, 86)) * [1, -1][n % 2], 0, 1.6 * Plan.h01(n, 2, 86) - 0.8)
		return [{"pos": P.hold(at, 0.9), "yaw": Plan.h01(n, 3, 86) * TAU, "half": 0.9, "wide": 0.6}]
	if many == SIDE:
		var mid := Vector2.from_angle(Plan.h01(n, 1, 81) * TAU) * 7.0 * sqrt(Plan.h01(n, 2, 82))
		return range(2).map(func(k: int) -> Dictionary:
			var way := mid + Vector2.from_angle((Plan.h01(n, 0, 83) + k) * PI) * (0.5 + 0.4 * Plan.h01(n, k, 84))
			var half: float = [1.3, 0.8][k]
			return {"pos": P.hold(Vector3(way.x, 0, way.y), half), "yaw": Plan.h01(n, k, 85) * TAU, "half": half, "wide": [0.65, 0.45][k]})
	return range(many).map(func(k: int) -> Dictionary:
		var beast := many == 2 and k == 0
		var way := Vector2.from_angle((Plan.h01(n, k, 71) + k) * TAU / many) * 8.0 * sqrt(Plan.h01(n, k, 72))
		var half := 2.1 if beast else 0.9
		return {"pos": P.hold(Vector3(way.x, 0, way.y), half), "yaw": Plan.h01(n, k, 73) * TAU, "half": half, "wide": 0.85 if beast else 0.6})


## a set of a stage's hauled in, or out past so many who lie on the sand: {piece, hand, body: the deepest that one of these goes into anything, over
## what it stands or lies in from the first or in the end; near: how far what is hauled or dragged comes over the room between a gate's piers
## and between the pit's own gateposts; shut: how often it is in the leaf of the pit's gate, or one of the hands is there or in the wall or a
## post; fast, turn: the most that anyone or anything goes and turns in a second; swing: ... and that a piece turns; askew: how far from the
## way it stands a piece is set down, radians; long: how long the floor is struck}, each with where it was. `spoil`: what is done to the
## plan's own order, for a fault
func _hauled(P: Plan, stage: String, n: int, out: bool, dead: int, spoil := Callable()) -> Dictionary:
	var got := {"piece": [0.0, ""], "hand": [0.0, ""], "body": [0.0, ""], "near": [-INF, ""], "shut": [0.0, ""], "fast": [0.0, ""],
		"turn": [0.0, ""], "swing": [0.0, ""], "askew": [0.0, ""], "long": [0.0, ""]}
	var note := func(what: String, much: float, who: String) -> void:
		if much > float(got[what][0]):
			got[what] = [much, "%s in %s %d at %.1f s" % [who, stage, n, P.clock]]
	P.clock = 0.0
	P.n_bouts = n
	P.stage_now = []
	P.fallen = []
	P._set_stage({"stage": stage}, 0.0)
	var end := P.busy
	if out:
		P.clock = end
		P.edge = Plan.edge_of(P.stage_now)
		P.lying = func() -> Array: return _dead(P, n, dead)
		P._strike_stage(end)
		P.lying = Callable()
		end = P.busy
		note.call("long", end - P.clock, "%d lying" % P.fallen.size())
	var spots: Array = P.stage_now
	if spoil.is_valid():
		spoil.call(P)
	var stood := {}                  # two of them -> how deep they are in each other where they stand (the one still on its sledge) or lie
	var there := func(s: Dictionary, moving: bool) -> Array: return _rect(s, {"pos": s["spot"], "yaw": s["yaw"], "moving": moving})
	for i in spots.size():
		var set_down := absf(angle_difference((spots[i]["way"]["yaw"] as PackedFloat32Array)[0 if out else -1], spots[i]["yaw"]))
		note.call("askew", minf(set_down, PI - set_down), "piece%d" % i)
		for j in spots.size():
			for key: String in ["piece%d piece%d" % [i, j], "piece%d piece%d" % [j, i]]:
				stood[key] = maxf(stood.get(key, 0.0), _deep(there.call(spots[i], true), there.call(spots[j], false)))
	var last := {}
	var dt := 0.25
	while P.clock <= end + dt:
		var all: Array = []          # [who, what, its rectangle, does it move, where, yaw]
		for i in THINGS.size():
			all.append(["thing%d" % i, "thing", THINGS[i], false, Vector3.ZERO, 0.0])
		for i in spots.size():
			var at: Dictionary = P.piece_at(spots[i])
			if at["shown"]:
				all.append(["piece%d" % i, "piece", _rect(spots[i], at), at["moving"], at["pos"], at["yaw"]])
			for k in (at["hands"] as Array).size():
				var h: Dictionary = at["hands"][k]
				all.append(["piece%d.%d" % [i, k], "hand", _man(h["pos"]), true, h["pos"], h["yaw"]])
		for j in P.fallen.size():
			var d: Dictionary = P.fallen[j]
			var at: Dictionary = P.drag_at(d)
			if not at["gone"]:
				var p: Vector3 = at["pos"]
				all.append(["body%d" % j, "body", [Vector2(p.x, p.z), float(at["yaw"]) + PI / 2, d["half"], d["wide"]], P.clock > float(d["t1"]), p, at["yaw"]])
			for k in (at["hands"] as Array).size():
				var h: Dictionary = at["hands"][k]
				all.append(["body%d.%d" % [j, k], "hand", _man(h["pos"]), true, h["pos"], h["yaw"]])
		for a in all.size():
			var one: Array = all[a]
			var at: Vector3 = one[4]
			if last.has(one[0]):
				note.call("fast", at.distance_to(last[one[0]][4]) / dt, one[0])
				note.call("turn", absf(angle_difference(one[5], last[one[0]][5])) / dt, one[0])
				if one[1] == "piece":
					note.call("swing", absf(angle_difference(one[5], last[one[0]][5])) / dt, one[0])
			# (a body starts from where the bout left it, by a post or the leaf or not)
			if one[1] in ["piece", "body"] and one[3]:
				var box := _box(at, one[2][1], one[2][2], one[2][3])
				note.call("near", maxf(_reach(box, PIERS) - PIERS_IN, _reach(box, Vector2(POSTS.x, POSTS.y)) - POSTS.z), one[0])
				note.call("shut", float(_in_leaf(box, "E" if at.x > 0.0 else "W")), one[0])
			elif one[1] == "hand":
				note.call("shut", float(_in_wall(at, 0.3) or _in_leaf(_box(at, 0.0, 0.3, 0.3), "E" if at.x > 0.0 else "W")), one[0])
			for b in a:
				var two: Array = all[b]
				if not (one[3] or two[3]) or String(one[0]).get_slice(".", 0) == String(two[0]).get_slice(".", 0):
					continue
				var key := "%s %s" % [one[0], two[0]]
				var kind := "body" if "body" in [one[1], two[1]] else ("hand" if "hand" in [one[1], two[1]] else "piece")
				var deep := _deep(one[2], two[2])
				if deep > 0.0:
					note.call(kind, deep - float(stood.get(key, 0.0)), key)
		if last.is_empty() and out:
			for a in all.size():
				for b in a:
					var key := "%s %s" % [all[a][0], all[b][0]]
					stood[key] = maxf(stood.get(key, 0.0), _deep(all[a][2], all[b][2]))
		last = {}
		for one: Array in all:
			last[one[0]] = one
		P.clock += dt
	return got


func _haul_checks() -> void:
	var P := Plan.new()
	var most := {}                   # lot -> the worst of nine sets, or twelve: one at each gate, and one farther out at each
	var kinds := {}
	for lot: Array in [["in", false, 0], ["out", true, 0], ["out past a beast and a man", true, 2], ["out past three men", true, 3],
			["out past six", true, 6], ["out past two who fell side by side", true, SIDE], ["out past one in a gate's mouth", true, MOUTH]]:
		var worst := {}
		for stage: String in ["hunt", "barricades", "posts"]:
			for n in range(4 if lot[2] == MOUTH else 3):
				var got := _hauled(P, stage, n, lot[1], lot[2])
				for s: Dictionary in P.stage_now:
					kinds[s["kind"]] = true
				for k: String in got:
					if not worst.has(k) or float(got[k][0]) > float(worst[k][0]):
						worst[k] = got[k]
		most[lot[0]] = worst
	var worst_of := func(lots: Array, of: Array) -> Array:
		var all: Array = []
		for l: String in lots:
			for k: String in of:
				all.append([most[l][k][0], "%s, %s" % [l, most[l][k][1]]])
		all.sort()
		return all[-1]
	var clash: Array = worst_of.call(["in", "out"], ["piece", "hand"])
	ok("a set is hauled in, and out, with no piece and nobody through anything else", clash[0] < 0.05 and kinds.size() == Plan.PIECES.size(),
		"%d kinds; %.2f m at the most (%s)" % ([kinds.size()] + clash))
	var brush: Array = worst_of.call(["out past a beast and a man", "out past three men", "out past six"], ["piece", "hand", "body"])
	ok("... and out past those who lie on the sand, who are dragged off first, with no more than a brush", brush[0] < 0.45,
		"%.2f m at the most (%s)" % brush)
	var long: Array = worst_of.call(most.keys(), ["long"])
	ok("... and nobody has to come twice: the floor is struck in 100 s, however many fell", long[0] < 100.0 and Plan.CARDS.all(func(c: Dictionary) -> bool:
		return c["a"].size() + c["b"].size() <= Plan.DRAG_PAIRS), "%.0f s at the most (%s)" % long)
	var mouth: Array = worst_of.call(["out past one in a gate's mouth"], ["piece", "hand"])
	ok("... nor when one lies in a gate's mouth: they come in over him if they must, and through nobody and nothing else", mouth[0] < 0.15,
		"%.2f m at the most (%s)" % mouth)
	var beside: Array = worst_of.call(["out past two who fell side by side"], ["piece", "hand", "body"])
	ok("... nor when two fell side by side: whoever comes for the one does not stand in the other", beside[0] < 0.15, "%.2f m at the most (%s)" % beside)
	var heedless: float = _hauled(Heedless.new(), "barricades", 3, true, SIDE)["body"][0]
	ok("... as he does when he pays the others no heed (fault)", heedless > 0.45, "%.2f m" % heedless)
	var near: Array = worst_of.call(most.keys(), ["near"])
	ok("... every one of them between a gate's piers and between the pit's own gateposts", near[0] < 0.0, "%.2f m to spare at the least (%s)" % [-near[0], near[1]])
	ok("a long sledge that turns for its spot on the pit's edge is caught (fault)", _reach(_box(Vector3(11.0, 0, 0), 0.6, 2.85, 1.3), PIERS) > PIERS_IN)
	var shut: Array = worst_of.call(most.keys(), ["shut"])
	ok("... none through the leaf of the pit's gate, laid back on the wall, and no hand through that, the wall or a post", shut[0] == 0.0, shut[1] if shut[0] > 0.0 else "")
	ok("... or stands in it, and a sledge that comes round against the wall there is caught (fault)", _in_leaf(_box(Vector3(9.6, 0, 2.6), 0.6, 1.8, 0.9), "E") and not _in_leaf(_box(Vector3(9.6, 0, -2.6), -0.6, 1.8, 0.9), "E"))
	ok("a hand in the wall, a post or the corner between them is caught (fault)", [Vector3(10.7, 0, 2.4), Vector3(-11.3, 0, -1.6), Vector3(0, 0, -10.6), Vector3(-10.55, 0, 1.6)].all(func(v: Vector3) -> bool: return _in_wall(v, 0.3))
		and not [Vector3(11.3, 0, 1.4), Vector3(-10.4, 0, -1.6), Vector3(0, 0, 10.5), Vector3(13, 0, 0), Vector3(-10.48, 0, 1.49)].any(func(v: Vector3) -> bool: return _in_wall(v, 0.3)))
	var fast: Array = worst_of.call(most.keys(), ["fast"])
	var turn: Array = worst_of.call(most.keys(), ["turn"])
	ok("... and nobody and nothing jumps or spins on the way", fast[0] < 2.5 and turn[0] < 5.5,
		"%.1f m/s at the most (%s), %.1f radians a second (%s)" % (fast + turn))
	var swing: Array = worst_of.call(most.keys(), ["swing"])
	var askew: Array = worst_of.call(most.keys(), ["askew"])
	ok("a piece is hauled round by degrees and set down as it stands", rad_to_deg(swing[0]) < 40.0 and rad_to_deg(askew[0]) < 1.0,
		"%.0f degrees a second at the most (%s), %.1f at the end" % [rad_to_deg(swing[0]), swing[1], rad_to_deg(askew[0])])
	var at_once := _hauled(P, "hunt", 0, false, 0, func(p: Plan) -> void:
		for s: Dictionary in p.stage_now:
			s["t0"] = 0.0)
	ok("sledges that all set off at once are caught (fault)", float(at_once["piece"][0]) > 0.5, "%.2f m into each other" % at_once["piece"][0])
	var no_way := _hauled(P, "posts", 2, true, 2, func(p: Plan) -> void:
		for s: Dictionary in p.stage_now:
			s["t1"] = float(s["t1"]) - 15.0)
	var into := maxf(no_way["body"][0], no_way["hand"][0])
	ok("... and pieces hauled off before the fallen are out of the way (fault)", into > 0.45, "%.2f m into them" % into)


## is this place inside a piece of the set (its box on the floor)?
func _in_set(at: Vector3, pieces: Array) -> bool:
	return pieces.any(func(s: Dictionary) -> bool:
		var o := (at - (s["spot"] as Vector3)).rotated(Vector3.UP, -float(s["yaw"]))
		return absf(o.x) < float(Plan.PIECES[s["kind"]][2]) - 0.01 and absf(o.z) < float(Plan.PIECES[s["kind"]][3]) - 0.01)


func _process(_dt: float) -> bool:
	if arena == null:
		return false
	f += 1
	if f == 1:
		_way_checks()
	_watch_gates()
	var ph := String(arena.call("phase_name"))
	if scene_phases.is_empty() or scene_phases[scene_phases.size() - 1] != ph:
		scene_phases.append(ph)
	if ph == "fight":
		for g: Dictionary in arena.get("fighters"):
			if is_instance_valid(g["node"]):
				var at := (g["node"] as Node3D).position
				far = maxf(far, Vector2(at.x, at.z).length())
	if ph == "interval" or f > 40000:
		var st: Dictionary = arena.call("report")
		print("SCENE ", st)
		print("SCENE_PHASES ", scene_phases)
		ok("scene: the arena building is drawn", int(st.get("arena_tris", 0)) > 10000, str(st.get("arena_tris", 0)))
		ok("scene: the cage's chain-link is cut into see-through mesh (not solid sheet)", int(st.get("chain_surfaces", 0)) >= 1, str(st.get("chain_surfaces", 0)))
		ok("scene: stage pieces were drawn and moved", int(st.get("pieces_drawn", 0)) > 0)
		# (the props' models carry their collision boxes as meshes, which whoever reads them at run time has to drop)
		for k: String in Plan.PIECES:
			arena.call("_piece_node", {"id": "one of each " + k, "kind": k})
		var boxes := arena.find_children("*colonly*", "MeshInstance3D", true, false).map(func(m: Node) -> String: return String(m.name))
		ok("scene: every set piece is drawn as it is, not in its collision boxes", boxes.is_empty(), "%d kinds, %d boxes drawn %s" % [Plan.PIECES.size(), boxes.size(), boxes.slice(0, 3)])
		ok("scene: a bout ran on the fight engine", int(st.get("bouts_engine", 0)) > 0, str(st.get("bouts", [])))
		ok("scene: its fighters stayed in the pit", far > 0.0 and far <= Plan.PIT_R, "%.1f m from the middle at the most; the wall is at %.1f m" % [far, Plan.PIT_R])
		ok("scene: the scene ran its session to the interval", ph == "interval", ph)
		ok("scene: the crowd pool took its places", int(st.get("crowd_max", 0)) > 50, str(st.get("crowd_max", 0)))
		_gate_checks()
		_done()
	return false


# ---------------------------------------------------------------------------- the gates' bars

const PIERS := Vector2(13.29, 14.07)   # the gateway: between a gate's piers, from their pit side to their back (|x|)
const PIERS_IN := 1.53            # ... from its axis to what is on their inner faces (|z|)
const PIERS_OUT := 2.0            # ... and to their outer ones
const WALLS := 2.69               # ... and to the corridor's walls
const POSTS := Vector3(10.78, 11.86, 1.79)   # the pit's own gateposts, in its wall: |x| from and to, |z| to their inner faces
const POSTS_OUT := 2.13           # ... and to their outer ones
const ROAD := AABB(Vector3(7.2, 0.15, -1.53), Vector3(12.8, 3.21, 3.06))   # the E gate's road, from the sand to the corridor's end: as wide as between its piers, as high as the tallest set piece on the corridor's paving
const BARS_SHUT := 0.1            # the bars are down with their points no higher than this over the floor
const GAP := 0.3                  # ... and leave no gap as wide as this
const HEAD := 2.0                 # a man's head, helmet and all
var bars := {}                    # gate -> its own meshes of its bars
var opening := {}                 # gate -> its opening as it is drawn, the bars up (_opening)
var gaps := {}                    # gate -> the widest gap in it as it is drawn, the bars down (_gap)
var sledges := {}                 # set piece -> it and its sledge as drawn: half the length, half the width, the top
var gates := {"fighters in": 0, "fighters out": 0, "crew": 0, "pieces": 0, "fallen": 0}   # frames each was seen between a gate's piers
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


## the plan's set, its fallen and those who haul them between a gate's piers now, and how many of them with its bars less than right up
func _passing(P: RefCounted) -> Array:
	var n := 0
	var low := 0
	for s: Dictionary in P.stage_now + P.fallen:
		var at: Dictionary = P.piece_at(s) if s.has("kind") else P.drag_at(s)
		var us: Array = (at["hands"] as Array).map(func(h: Dictionary) -> Vector2: return Vector2((h["pos"] as Vector3).x, 0.3))
		if at["shown"] and at["moving"] if s.has("kind") else not at["gone"]:
			us.append(Vector2((at["pos"] as Vector3).x, Plan.PIECES[s["kind"]][2] if s.has("kind") else s["half"]))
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


## is one who stands there, half as wide as `half`, in the pit's wall or a post of its gates? (He is round: where the wall ends at a gate it
## is its corner that he must keep clear of, and not both its faces)
static func _in_wall(at: Vector3, half: float) -> bool:
	var p := Vector2(absf(at.x), absf(at.z))
	var r := p.length()
	if r + half <= Plan.WALL_IN or r - half >= POSTS.y or p.y + half <= POSTS.z:
		return false
	return r > Plan.WALL_IN or p.y > POSTS.z or p.distance_to(Vector2(sqrt(Plan.WALL_IN ** 2 - POSTS.z ** 2), POSTS.z)) < half


## a man, a man dragged and the beetle on their way out by `way` (of a gate and a place: the points from there) from all over the pit:
## [how many of them are in a post of the pit's own gate or its leaf on the way, how many went]
static func _corners_cut(way: Callable) -> Array:
	var out := [0, 0]
	for g: String in ["E", "W"]:
		for who: Vector2 in [Vector2(0.3, 0.3), Vector2(0.9, 0.3), Vector2(1.38, 0.76)]:
			var far_out := Plan.PIT_R - (who.x if who.y > 0.5 else Plan.BODY_HALF)      # (as far as the pit lets a beast or a man)
			for k in range(24 * 10):
				var from := Vector3(far_out, 0, 0).rotated(Vector3.UP, TAU * float(k % 24) / 24.0) * float(k / 24 + 1) / 10.0
				var road: Array = [from] + way.call(g, from)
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


## the parts of these triangles that are inside a box: [how many reach into it, the box round what of them is in there]
static func _parts_in(v: PackedVector3Array, xf: Transform3D, box: AABB) -> Array:
	var n := 0
	var all := AABB()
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
		n += 1
	return [n, all]


## what the building has inside a box by gate g, as it is drawn now: node -> the box round what of it is in there. (The box is the E
## gate's; it is turned round to the W.) The crowd, the set and the portcullises are left out
func _building_in(g: String, box: AABB) -> Dictionary:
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


## everyone the director has on the move, and every set piece: [what, who, by which gate, the box it takes on the floor (_box), how high
## its head is (the corridors' paving lies a step higher than the floor), whether the director leads it (in a bout the fight engine does)]
func _movers(ph: String) -> Array:
	var out: Array = []
	var add := func(what: String, who: String, at: Vector3, yaw: float, size: Vector3, led: bool = true) -> void:
		out.append([what, who, "E" if at.x > 0.0 else "W", _box(at, yaw, size.x, size.y), size.z + float(arena.call("_ground", at.x, at.z)), led])
	var P := arena.get("plan") as KArenaPlan
	var bout := ph == "fight" or ph == "after" and P.t <= float(arena.get("SALUTE_S")) * P.pace
	for fd: Dictionary in arena.get("fighters"):
		var node: Node3D = fd["node"] if is_instance_valid(fd["node"]) else null
		if node == null:
			continue
		var big: Vector3 = (node as KCombatCreature).spec["size"] if node is KCombatCreature else Vector3(0.6, HEAD, 0.6)
		if bool(fd.get("down", false)):
			var d: Dictionary = (arena.get("drags") as Array).filter(func(o: Dictionary) -> bool: return is_same(o["node"], node))[0]
			var now: Dictionary = P.drag_at(d)
			add.call("fallen", fd["kind"], now["pos"], float(now["yaw"]) - PI / 2, Vector3(d["half"], d["wide"], minf(big.x, big.y)), not bout)
		else:
			add.call("fighters in" if ph in ["enter", "fight"] else "fighters out", fd["kind"], node.global_position, 0.0, Vector3(big.z * 0.5, big.x * 0.5, big.y), not bout)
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


## the pit's own gates, as the building draws them, and whoever and whatever the director leads through them now
func _watch_pit_gates(all: Array, now: String) -> void:
	for g: String in ["E", "W"]:
		if not in_road.has(g):
			in_road[g] = _building_in(g, ROAD)
			pit_open[g] = _pit_opening(g)
	for a: Array in all:
		if not bool(a[5]):
			continue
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
	ok("scene: nobody and nothing that goes through a gate brushes its piers", tight >= 0.0,
		"the least room %.2f m: %s" % [tight, tight_at])
	ok("scene: the bars are down while a bout is fought", fight_frames > 0 and up_in_fight == 0, "up %d times in %d frames of fighting" % [up_in_fight, fight_frames])
	ok("scene: ... and close the gateway from the floor to the lintel", gaps.size() == 2 and gaps.values().all(func(w: float) -> bool: return w < GAP), str(gaps))
	ok("scene: a gate with its bars up stands under every seat's line to the fighting circle", opening.size() == 2 and opening.values().all(func(o: Array) -> bool: return o[2] <= Plan.BARS_TOP and o[3] <= Plan.BARS_HALF), str(opening))
	print("PIT_GATES ", pit_seen, " open=", pit_open, " in_road=", in_road, " in_leaf=", in_leaf, " leaf E=", _leaf("E"), " W=", _leaf("W"))
	ok("scene: nothing of the building stands in a gate's road, from the sand to the corridor's end, as high as the tallest set piece",
		in_road.size() == 2 and in_road.values().all(func(d: Dictionary) -> bool: return d.is_empty()), str(in_road))
	ok("scene: fighters, crews and set pieces go through the pit's own gates and brush neither their posts nor their lintels",
		int(pit_seen["fighters in"]) > 0 and int(pit_seen["crew"]) > 0 and int(pit_seen["pieces"]) > 0 and pit_tight >= 0.0,
		"%s; the least room %.2f m: %s" % [pit_seen, pit_tight, pit_tight_at])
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


# ---------------------------------------------------------------------------- the crowd's ways in

const TRUNK := [0.24, 0.8, 1.7]   # one of the crowd: the trunk's half width, and from how high over the feet to how high ...
const LEGS := [0.15, 0.3, 0.8]    # ... and the legs'
const EDGEWAYS := 0.13            # ... and half of one from front to back: along a row they edge past the bench
const CELL := 0.5
const STANDS_THERE := [           # what stands on the ground by the crowd's ways, on both sides (|x| from and to, z from and to)
	[11.0, 11.98, -2.81, -2.69], [13.14, 20.0, -2.81, -2.69],         # the N walls of the E and W corridors, either side of their doorways
	[11.0, 20.0, 2.69, 2.81],                                         # ... and the S walls, which have none
	[1.23, 3.67, 13.2, 25.4],                                         # the containers of the S tunnel
	[0.0, 1.9, 11.4, 11.8],                                           # its gate, shut
	[4.15, 4.45, 11.95, 12.25],                                       # the posts of its arch
]
const TYRES := 12.08              # ... and the tyres on the pit's wall, all the way round (r)


## the least room these ways leave to what stands on the ground beside them, and where: [m, the spot]
static func _room(ways: Array) -> Array:
	var least := [INF, Vector3.ZERO]
	for way: Array in ways:
		for leg: Array in way:
			if maxf(leg[0].y, leg[1].y) > 0.3 or minf(Vector2(leg[0].x, leg[0].z).length(), Vector2(leg[1].x, leg[1].z).length()) > 27.0:
				continue
			for q in range(11):
				var at: Vector3 = (leg[0] as Vector3).lerp(leg[1], float(q) / 10.0)
				var r := INF if absf(at.z) < 2.69 else Vector2(at.x, at.z).length() - TYRES
				for b: Array in STANDS_THERE:
					r = minf(r, Vector2(maxf(maxf(b[0] - absf(at.x), absf(at.x) - b[1]), 0.0), maxf(maxf(b[2] - at.z, at.z - b[3]), 0.0)).length())
				if r < least[0]:
					least = [r, at.snapped(Vector3(0.01, 0.01, 0.01))]
	return least


## every way in there is, the crowd's to their rows and the box guests' to their chairs, as its legs on the walk graph: [from, to, whether it
## is along a row]. (The last step, down onto the seat, is not among them: whoever sits there touches it)
static func _ways_in(P: RefCounted) -> Array:
	var out: Array = []
	for i: int in P.seated:
		P.path_to(P.places[i])
	for guest: Dictionary in P.box_places:
		P.box_path(guest)
	for of: Dictionary in P.seated.map(func(i: int) -> Dictionary: return P.places[i]) + P.box_places:
		var ids: PackedInt32Array = of["_ids"]
		out.append(range(1, ids.size()).map(func(k: int) -> Array:
			return [P.walk.pos[ids[k - 1]], P.walk.pos[ids[k]], String(P.walk.tag[ids[k]]).begins_with("row:")]))
	return out


## what these ways go through of all that is drawn in `place`, somebody of the crowd's size walking them: [how many of them meet anything,
## where (each half metre of it once): what]
static func _walled(place: Array, ways: Array) -> Array:
	# the ways' own legs, each once, in a grid by plan
	var legs := {}
	for i in range(ways.size()):
		for leg: Array in ways[i]:
			(legs.get_or_add(leg, []) as Array).append(i)
	var spots := {}
	for leg: Array in legs:
		var n := maxi(1, int(ceil((leg[0] as Vector3).distance_to(leg[1]) / 0.1)))
		for q in range(n + 1):
			var at: Vector3 = (leg[0] as Vector3).lerp(leg[1], float(q) / float(n))
			(spots.get_or_add(Vector2i(floori(at.x / CELL), floori(at.z / CELL)), []) as Array).append([at, leg])
	# what is drawn near them
	var near := {}
	for of: Node in place:
		for n: Node in [of] + of.find_children("*", "GeometryInstance3D", true, false):
			if not (n is Node3D and (n as Node3D).is_visible_in_tree()):
				continue
			var mesh: Mesh = null
			var at: Array = [(n as Node3D).global_transform]
			if n is MeshInstance3D:
				mesh = (n as MeshInstance3D).mesh
			elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
				var mm := (n as MultiMeshInstance3D).multimesh
				mesh = mm.mesh
				at = range(mm.instance_count).map(func(i: int) -> Transform3D: return (n as Node3D).global_transform * mm.get_instance_transform(i))
			if mesh == null:
				continue
			var v := mesh.get_faces()
			for xf: Transform3D in at:
				var w: PackedVector3Array = xf * v
				for i in range(0, w.size(), 3):
					var box := AABB(w[i], Vector3.ZERO).expand(w[i + 1]).expand(w[i + 2])
					if box.end.y < 0.3 or box.position.y > 9.0:
						continue
					box = box.grow(TRUNK[0])
					var tri := [w.slice(i, i + 3), String(n.name)]
					for x in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
						for z in range(floori(box.position.z / CELL), floori(box.end.z / CELL) + 1):
							if spots.has(Vector2i(x, z)):
								(near.get_or_add(Vector2i(x, z), []) as Array).append(tri)
	var met := {}
	var where := {}
	for cell: Vector2i in spots:
		for spot: Array in spots[cell]:
			for tri: Array in near.get(cell, []):
				if _meets(spot[0], tri[0], spot[1][2]):
					for i: int in legs[spot[1]]:
						met[i] = true
					where[(spot[0] as Vector3).snapped(Vector3(0.5, 0.5, 0.5))] = tri[1]
					break
	return [met.size(), where]


## does a triangle reach into somebody of the crowd standing at `at`?
static func _meets(at: Vector3, tri: PackedVector3Array, edgeways: bool = false) -> bool:
	for part: Array in [TRUNK, LEGS]:
		var half := minf(part[0], EDGEWAYS) if edgeways else float(part[0])
		var cut := Geometry3D.clip_polygon(tri, Plane(Vector3.DOWN, -(at.y + part[1])))
		if not cut.is_empty():
			cut = Geometry3D.clip_polygon(cut, Plane(Vector3.UP, at.y + part[2]))
		if cut.is_empty():
			continue
		var flat := PackedVector2Array()
		for p: Vector3 in cut:
			flat.append(Vector2(p.x - at.x, p.z - at.z))
		for i in range(flat.size()):
			if Geometry2D.get_closest_point_to_segment(Vector2.ZERO, flat[i], flat[(i + 1) % flat.size()]).length() < half:
				return true
		if Geometry2D.is_point_in_polygon(Vector2.ZERO, flat):
			return true
	return false


## the scene as it stands before anybody comes in: every way in walked through all of it
func _way_checks() -> void:
	var ways := _ways_in(arena.get("plan"))
	var stands := arena.get_children().filter(func(c: Node) -> bool:
		return not c in [arena.get("crowd"), arena.get("sky"), arena.get("spawner")] and not String(c.name).begins_with("Piece_"))
	var got := _walled(stands, ways)
	ok("scene: nobody walks through anything on the way to a row or to the box", ways.size() > 50 and got[0] == 0, "%d of %d ways do; where: %s" % [got[0], ways.size(), got[1]])
	var by := _walled(stands, [[[Vector3(14.4, 0, -2.345), Vector3(14.4, 0, -3.2), false]]])
	ok("scene: a way through the corridor's wall is caught (fault)", by[0] == 1, str(by[1]))
