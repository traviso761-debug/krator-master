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
##   <godot> --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
## With '--' --scene it also loads thunderdome_arena.tscn headless and runs its director for a session (the stage pieces,
## the bouts on the combat engine, the crowd bound to its pool).

const Plan := preload("res://arena/arena_plan.gd")

var fails := 0
var passes := 0
var with_scene := false
var arena: Node3D = null
var f := 0
var scene_phases: Array = []
var far := 0.0                    # the furthest from the middle that a fighter of the scene's has stood in a bout
var grates := {}                  # gate -> how high its grate has been drawn up over where it hung first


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
		for j in range(1, rid.size()):
			var dyv: float = absf(P.walk.pos[rid[j]].y - P.walk.pos[rid[j - 1]].y)
			if dyv > 0.01:
				climbs += 1
				if P.walk.edge_kind(rid[j - 1], rid[j]) != "stair" or dyv > 0.5:
					float_up += 1
	ok("every seat and box chair is walked to on the walk graph", unreached == 0, "%d unreached of %d" % [unreached, who.size()])
	ok("every climb is up a stair, a tread at a time", float_up == 0 and climbs > 0, "%d bad of %d climbs" % [float_up, climbs])
	ok("the gates' roads reach the sand from off stage", P.gate_road("E").size() > 3 and P.gate_road("W").size() > 3)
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
	while P.session < 2 and P.clock < 2000.0:
		P.step(dt)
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
			var their := [_box(s4, at4)] if at4["moving"] else []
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
				hands_off = hands_off and P.stage_now.all(func(s: Dictionary) -> bool: return (P.piece_at(s)["hands"] as Array).is_empty())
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
	ok("... and the hands who set it, and who struck the last, are off the floor by then", hands_off)
	ok("the crowd goes by the gates clear of the sledges and their hands", lane > 0.0, "%.2f m between them at the least" % lane)
	ok("pieces came in and stood", piece_seen_in)
	ok("no piece ever in the fighting circle", stage_ok)
	ok("the whole pool came (and the box's guests)", max_crowd == P.seated.size() + P.box_places.size(), "%d of %d" % [max_crowd, P.seated.size() + P.box_places.size()])


## what stands by the ways out to the yards, measured off the scene: the screen's edges at either opening, the light pole's footing outside each,
## the beasts' cages by the E gate. Each a rectangle on the floor: [its middle, yaw, half its length, half its breadth]
const THINGS := [[Vector2(24.23, 3.2), 0.0, 0.1, 0.08], [Vector2(24.23, -3.2), 0.0, 0.1, 0.08], [Vector2(-24.23, 3.2), 0.0, 0.1, 0.08],
	[Vector2(-24.23, -3.2), 0.0, 0.1, 0.08], [Vector2(25.87, 3.93), 0.0, 0.4, 0.4], [Vector2(-26.27, -4.33), 0.0, 0.4, 0.4],
	[Vector2(15.95, 2.2), 0.0, 0.58, 0.3]]


## ... a piece as it stands, or on its sledge; and one of the people
func _box(s: Dictionary, at: Dictionary) -> Array:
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


## a set of a stage's hauled in, or out past so many who lie on the sand: {piece, hand, body: the deepest that one of these goes into anything, over
## what it stands or lies in from the first or in the end; near: how much too near its sides a piece comes in the gates; fast, turn: the most
## that anyone or anything goes and turns in a second}, each with where it was. `spoil`: what is done to the plan's own order, for a fault
func _hauled(P: Plan, stage: String, n: int, out: bool, dead: int, spoil := Callable()) -> Dictionary:
	var got := {"piece": [0.0, ""], "hand": [0.0, ""], "body": [0.0, ""], "near": [-INF, ""], "fast": [0.0, ""], "turn": [0.0, ""]}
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
		P.lying = func() -> Array: return range(dead).map(func(k: int) -> Dictionary:
			# (of two, the first is a beast; each lies in his own third of the pit, or half of it)
			var beast := dead == 2 and k == 0
			var way := Vector2.from_angle((Plan.h01(n, k, 71) + k) * TAU / dead) * 8.0 * sqrt(Plan.h01(n, k, 72))
			var half := 2.1 if beast else 0.9
			return {"pos": P.hold(Vector3(way.x, 0, way.y), half), "yaw": Plan.h01(n, k, 73) * TAU, "half": half, "wide": 0.85 if beast else 0.6})
		P._strike_stage(end)
		P.lying = Callable()
		end = P.busy
	var spots: Array = P.stage_now
	if spoil.is_valid():
		spoil.call(P)
	var stood := {}                  # two of them -> how deep they are in each other where they stand (the one still on its sledge) or lie
	var there := func(s: Dictionary, moving: bool) -> Array: return _box(s, {"pos": s["spot"], "yaw": s["yaw"], "moving": moving})
	for i in spots.size():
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
				all.append(["piece%d" % i, "piece", _box(spots[i], at), at["moving"], at["pos"], at["yaw"]])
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
			if last.has(one[0]):
				note.call("fast", (one[4] as Vector3).distance_to(last[one[0]][4]) / dt, one[0])
				note.call("turn", absf(angle_difference(one[5], last[one[0]][5])) / dt, one[0])
			if one[1] == "piece" and one[3]:
				# (both gates' openings: the pit wall's, and the one with the grate)
				for gate: Array in [[11.1, Plan.GATEWAY, 0.0], [Plan.GATE_X, Plan.GATE_WIDE * 0.5, Plan.GATE_Z]]:
					if absf(absf((one[4] as Vector3).x) - float(gate[0])) < float(one[2][2]):
						note.call("near", absf((one[4] as Vector3).z - float(gate[2])) + float(one[2][3]) - float(gate[1]), one[0])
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
	var most := {}                   # lot -> the worst of nine sets
	for lot: Array in [["in", false, 0], ["out", true, 0], ["out past a beast and a man", true, 2], ["out past three men", true, 3]]:
		var worst := {}
		for stage: String in ["hunt", "barricades", "posts"]:
			for n in range(3):
				var got := _hauled(P, stage, n, lot[1], lot[2])
				for k: String in got:
					if not worst.has(k) or float(got[k][0]) > float(worst[k][0]):
						worst[k] = got[k]
		most[lot[0]] = worst
	var worst_of := func(lots: Array, kinds: Array) -> Array:
		var all: Array = []
		for l: String in lots:
			for k: String in kinds:
				all.append([most[l][k][0], "%s, %s" % [l, most[l][k][1]]])
		all.sort()
		return all[-1]
	var clash: Array = worst_of.call(["in", "out"], ["piece", "hand"])
	ok("a set is hauled in, and out, with no piece and nobody through anything else", clash[0] < 0.02, "%.2f m at the most (%s)" % clash)
	var brush: Array = worst_of.call(["out past a beast and a man", "out past three men"], ["piece", "hand", "body"])
	ok("... and out past those who lie on the sand, who are dragged off first, with no more than a brush", brush[0] < 0.45,
		"%.2f m at the most (%s)" % brush)
	var near: Array = worst_of.call(most.keys(), ["near"])
	ok("... with a hand's breadth on each side of it in both openings of a gate", near[0] < -0.08, "%.2f m at the least (%s)" % [-near[0], near[1]])
	var fast: Array = worst_of.call(most.keys(), ["fast"])
	var turn: Array = worst_of.call(most.keys(), ["turn"])
	ok("... and nobody and nothing jumps or spins on the way", fast[0] < 2.5 and turn[0] < 5.5,
		"%.1f m/s at the most (%s), %.1f radians a second (%s)" % (fast + turn))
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
	var ph := String(arena.call("phase_name"))
	if scene_phases.is_empty() or scene_phases[scene_phases.size() - 1] != ph:
		scene_phases.append(ph)
	if ph == "fight":
		for g: Dictionary in arena.get("fighters"):
			if is_instance_valid(g["node"]):
				var at := (g["node"] as Node3D).position
				far = maxf(far, Vector2(at.x, at.z).length())
	for g: String in ["E", "W"]:
		var y := (arena.get_node("Portcullis" + g).find_child("Pivot_BasaltSlab", true, false) as Node3D).position.y
		grates[g] = [grates[g][0], maxf(grates[g][1], y - float(grates[g][0]))] if grates.has(g) else [y, 0.0]
	if ph == "interval" or f > 40000:
		var st: Dictionary = arena.call("report")
		print("SCENE ", st)
		print("SCENE_PHASES ", scene_phases)
		ok("scene: the arena building is drawn", int(st.get("arena_tris", 0)) > 10000, str(st.get("arena_tris", 0)))
		ok("scene: the cage's chain-link is cut into see-through mesh (not solid sheet)", int(st.get("chain_surfaces", 0)) >= 1, str(st.get("chain_surfaces", 0)))
		ok("scene: stage pieces were drawn and moved", int(st.get("pieces_drawn", 0)) > 0)
		ok("scene: a bout ran on the fight engine", int(st.get("bouts_engine", 0)) > 0, str(st.get("bouts", [])))
		ok("scene: its fighters stayed in the pit", far > 0.0 and far <= Plan.PIT_R, "%.1f m from the middle at the most; the wall is at %.1f m" % [far, Plan.PIT_R])
		ok("scene: the gates' grates were drawn up out of the way", grates["E"][1] > 2.0 and grates["W"][1] > 2.0,
			"E %.2f m, W %.2f m" % [grates["E"][1], grates["W"][1]])
		ok("scene: the scene ran its session to the interval", ph == "interval", ph)
		ok("scene: the crowd pool took its places", int(st.get("crowd_max", 0)) > 50, str(st.get("crowd_max", 0)))
		_done()
	return false
