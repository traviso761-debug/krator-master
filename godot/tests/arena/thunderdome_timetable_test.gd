extends SceneTree
## The Thunderdome's show as plain data (arena/arena_plan.gd), no scene: two sessions of the timetable run on a fast clock,
## and the scene's own director (thunderdome_arena.gd's bout and stage logic) for one session, headless. Checks:
##   the phases come in the order the show runs (fill, then each bout enter-fight-after-change, the last bout's after
##   followed by empty and the interval, then the next session's fill); the house fills, stays full and empties; every
##   spectator walks in and out off the sand; each card's stage comes in before its bout and goes after it, outside the
##   fighting circle, and the next card's set replaces it; a beast hunt brings rocks and brush, a duel clears the floor;
##   the crowd rises when a fighter falls. Each check has a fault it must catch (a piece put in the circle, a wall raised).
##   The gates' bars are up over every set and its hands, down in a bout, and in no seat's line to the fight.
##   <godot> --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
## With '--' --scene it also loads thunderdome_arena.tscn headless and runs its director for a session (the stage pieces,
## the bouts on the combat engine, the crowd bound to its pool), and watches both gates every frame: nobody is in a gateway
## while the portcullis bars, as the rig draws them, are lower than their head, and the bars are down while a bout is fought.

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
	for eye: Vector3 in eyes:
		for o4: Vector3 in [Plan.offstage("E"), Plan.offstage("W"), Vector3(16.0, 0, 30.0), Vector3(-16.0, 0, 30.0)]:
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
	while P.session < 2 and P.clock < 2000.0:
		P.step(dt)
		P.step_bars(dt)
		var acts: Array = P.crowd_actors()
		max_crowd = maxi(max_crowd, acts.size())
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
	for pc: float in [0.25, 1.0, 2.0]:
		var in_road: Array = P.gate_road("E") + [Vector3(3.2, 0, 0)]
		var out_road: Array = P.gate_road("W")
		out_road.reverse()
		# (in at the show's pace; out at the fight engine's own run after the salute, from the far side and from right by the gate)
		var runs := [_runner(P, pc, "E", in_road, KFightBody.RUN / pc, 0.0), _runner(P, pc, "W", [Vector3(5, 0, -3)] + out_road, KFightBody.RUN, 3.0 * pc),
			_runner(P, pc, "W", [Vector3(-10.5, 0, 0)] + out_road, KFightBody.RUN, 3.0 * pc)]
		ok("at pace %.2f a runner finds the bars right up, in and out, and they are down again soon after" % pc, runs.all(func(r: Array) -> bool: return r[0] > 0 and r[1] == 0 and r[2] < 1.4 * pc), str(runs))
	P.bars = {"E": 0.0, "W": 1.0}
	var ran: Vector3 = P.barred(Vector3(13.4, 0, 0.4), 0.3, HEAD)
	ok("bars that are down stop a runner on the near side of them, and nobody beside them; bars that are up stop nobody",
		ran.x < PIERS.x - 0.3 and ran.x > PIERS.x - 0.4 and P.barred(Vector3(14.2, 0, 0), 0.3, HEAD).x > PIERS.y + 0.3
		and [Vector3(9, 0, 0), Vector3(13.4, 0, 2.2), Vector3(-13.4, 0, 0)].all(func(v: Vector3) -> bool: return P.barred(v, 0.3, HEAD) == v), str(ran))
	ok("no seat's line to the fighting circle passes through a gate's bars or their frame over its lintel", _cut_lines(P, Plan.BARS_TOP) == 0, "%d" % _cut_lines(P, Plan.BARS_TOP))
	ok("a frame 1 m taller is caught (fault)", _cut_lines(P, Plan.BARS_TOP + 1.0) > 0)
	# the scene's own check on the gates sees bars left down on a man, and bars left up in a bout
	ok("bars hanging lower than a head in the gateway are caught (fault)", _gate_faults(0.74, [HEAD, 0.6], "enter") == [1, 0] and _gate_faults(3.04, [HEAD], "enter") == [0, 0])
	ok("bars up while a bout is fought are caught (fault)", _gate_faults(3.04, [], "fight") == [0, 1] and _gate_faults(0.74, [], "fight") == [0, 0])
	ok("the whole pool came (and the box's guests)", max_crowd == P.seated.size() + P.box_places.size(), "%d of %d" % [max_crowd, P.seated.size() + P.box_places.size()])


func _process(_dt: float) -> bool:
	if arena == null:
		return false
	f += 1
	_watch_gates()
	var ph := String(arena.call("phase_name"))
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
		_done()
	return false


# ---------------------------------------------------------------------------- the gates' bars

const BARS_SHUT := 0.76           # the bars are down with their points no higher than this over the floor (the rig hangs them at 0.74)
const PIERS := Vector2(13.29, 14.07)   # the gateway: between the rig's piers, from their pit side to their back (|x|)
const PIERS_OUT := 1.3            # ... whose outer faces are this far from the gate's axis
const HEAD := 2.0                 # a man's head, helmet and all
var bars := {}                    # gate -> the rig's own meshes of its bars
var tops := {}                    # set piece -> how high its top is on its sledge
var gates := {"fighters in": 0, "fighters out": 0, "crew": 0, "pieces": 0, "fallen": 0}   # frames each was seen between a gate's piers
var under := 0                    # ... with the bars lower than its head
var least := INF                  # the least the bars have cleared a head by
var least_at := ""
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
		var at: Vector3 = Plan.along(road, minf(maxf(e, 0.0) * mps, L))[0]
		var left: Array = road.filter(func(p: Vector3) -> bool: return absf(p.x) > absf(at.x)) if wait > 0.0 else road.filter(func(p: Vector3) -> bool: return absf(p.x) < absf(at.x))
		P.step_bars(1.0 / 30.0, {g: maxf(0.0, -e) + Plan.gate_ahead(g, at, left, 0.3) / mps})
		if absf(at.x) > PIERS.x - 0.3 and absf(at.x) < PIERS.y + 0.3:
			n += 1
			low += int(float(P.bars[g]) < 1.0)
			since = e
	return [n, low, e - since]


## lines from a seated eye (every seat's, the box's) to the fighting circle that pass over a gate lower than `top`, where its bars rise
func _cut_lines(P: RefCounted, top: float) -> int:
	var n := 0
	for pl: Dictionary in P.places + P.box_places:
		var eye := (pl["pos"] as Vector3) + Vector3(0, Plan.EYE_SEATED, 0)
		for k in range(25):
			var s: Vector2 = Plan._sample(k)
			var to := Vector3(s.x, Plan.SIGHT_Y, s.y)
			for x: float in [-13.85, -13.5, 13.5, 13.85]:
				var t := (x - eye.x) / (to.x - eye.x)
				var p := eye.lerp(to, t)
				n += int(t > 0.0 and t < 1.0 and absf(p.z) < Plan.BARS_HALF and p.y < top)
	return n


## how high over the floor the points of a gate's bars are, read off what is drawn, whatever moves it
func _bars_low(g: String) -> float:
	if not bars.has(g):
		var slab := arena.find_child("Portcullis" + g, false, false).find_child("Pivot_BasaltSlab", true, false)
		bars[g] = slab.find_children("*", "MeshInstance3D", true, false) + ([slab] if slab is MeshInstance3D else [])
	var low := INF
	for m: MeshInstance3D in bars[g]:
		low = minf(low, (m.global_transform * m.get_aabb()).position.y)
	return low


## everyone the director has on the move, and every set piece: [what, where, half its length along the road, how high its head is]
func _movers(ph: String) -> Array:
	var out: Array = []
	for fd: Dictionary in arena.get("fighters"):
		var node: Node3D = fd["node"] if is_instance_valid(fd["node"]) else null
		if node == null:
			continue
		var size: Vector3 = (node as KCombatCreature).spec["size"] if node is KCombatCreature else Vector3(0.6, HEAD, 0.6)
		if bool(fd.get("down", false)):
			out.append(["fallen", node.global_position, maxf(size.z, 1.8) * 0.5, minf(size.x, size.y)])
		else:
			out.append(["fighters in" if ph in ["enter", "fight"] else "fighters out", node.global_position, size.z * 0.5, size.y])
	for h: Dictionary in (arena.get("drag_hands") as Dictionary).values():
		out.append(["crew", h["pos"], 0.3, HEAD])
	var P := arena.get("plan") as KArenaPlan
	for s: Dictionary in P.stage_now:
		var at: Dictionary = P.piece_at(s)
		for h2: Dictionary in at["hands"]:
			out.append(["crew", h2["pos"], 0.3, HEAD])
		if bool(at["shown"]) and bool(at["moving"]):
			out.append(["pieces", at["pos"], float(Plan.PIECES[s["kind"]][2]), _top(s)])
	return out


## a set piece's top on its sledge, off its own mesh; no higher than the rig's lintel (3.04 m), over which no bars can help it
func _top(s: Dictionary) -> float:
	if not tops.has(s["kind"]):
		var top := 0.0
		var rec: Dictionary = (arena.get("piece_nodes") as Dictionary).get(s["id"], {})
		if rec.get("prop") == null:
			return 0.0
		for m: MeshInstance3D in (rec["prop"] as Node3D).find_children("*", "MeshInstance3D", true, false):
			top = maxf(top, (m.global_transform * m.get_aabb()).end.y)
		tops[s["kind"]] = minf(top, 3.04)
	return tops[s["kind"]]


## what is wrong at a gate with its bars' points `low` over the floor and these heads between its piers: how many heads the bars are
## lower than (by more than a centimetre), and 1 if they are not down while a bout is fought
static func _gate_faults(low: float, heads: Array, ph: String) -> Array:
	return [heads.filter(func(h: float) -> bool: return low < h - 0.01).size(), int(ph == "fight" and low > BARS_SHUT)]


func _watch_gates() -> void:
	var ph := String(arena.call("phase_name"))
	var all := _movers(ph)
	fight_frames += int(ph == "fight")
	for g: String in ["E", "W"]:
		var low := _bars_low(g)
		var heads: Array = []
		for a: Array in all:
			var p: Vector3 = a[1]
			var u := p.x if g == "E" else -p.x
			if u + float(a[2]) < PIERS.x or u - float(a[2]) > PIERS.y or absf(p.z) > PIERS_OUT:
				continue
			heads.append(a[3])
			gates[a[0]] = int(gates[a[0]]) + 1
			if low - float(a[3]) < least:
				least = low - float(a[3])
				least_at = "%s at the %s gate in %s, %.1f s: bars %.2f m, head %.2f m" % [a[0], g, ph, float((arena.get("plan") as KArenaPlan).clock), low, a[3]]
		var bad := _gate_faults(low, heads, ph)
		under += int(bad[0])
		up_in_fight += int(bad[1])


func _gate_checks() -> void:
	print("GATES ", gates, " under=", under, " fight_frames=", fight_frames, " up_in_fight=", up_in_fight)
	# (who walks out and who is dragged out is the fight's dice; a bout may end with neither)
	ok("scene: fighters, crews and set pieces went through the gates", int(gates["fighters in"]) > 0 and int(gates["crew"]) > 0 and int(gates["pieces"]) > 0, str(gates))
	ok("scene: nobody is in a gateway while its bars are lower than their head", under == 0, "%d times; the least room: %s" % [under, least_at])
	ok("scene: the bars are down while a bout is fought", fight_frames > 0 and up_in_fight == 0, "up %d times in %d frames of fighting" % [up_in_fight, fight_frames])
