extends SceneTree
## Skywatch's people on its stairs and bridges (skywatch/sw_ways.gd, krator/character/kchar_climb.gd), headless:
##   <godot> --headless --path godot --script res://tests/skywatch_stairs_test.gd
## No step of the town's stairs is higher than one goes up at a walk. One who walks up or down a stair of the town puts its feet on the treads, at every range it is drawn at, and they stand as
## still there and as high over the stone as on the level; so does one who goes across a stair, or stops on it to talk. Two with
## a crate go up as two, the crate as steep as the stair. A way up the tower or over to a minaret goes by the stair and the
## bridge that are there, and none on the mesa goes through steps or a wall, or over an open stairwell. In the town's own frame (tick_frame). PASS or FAIL per check; any
## FAIL exits 1.
const TICK := 1.0 / 60.0
const KMover := preload("res://krator/kmover.gd")
static var SEC := KGamePace.game_min(1.0)      # the game's minutes in a second of the world, as the town runs them
const SLOW := 1.0 / 30.0                 # (a stair from end to end: a slow machine's frames)
const HOLDS := ["sw_mesa_optics_cellar", "sw_east_granary"]     # (two places lent to the walks: from the one, to the other)
# the stairs with steps, by the nodes of the walk graph at their foot and their top
const STAIRS := [
	["terrace_stair_bot", "terrace1_e", "the west stair by the dock"], ["eter_stair_bot", "eter1_w", "the east stair by the dock"],
	["terrace1_w", "terrace2_w", "the west terrace's middle stair"], ["terrace2_e", "terrace2_top", "the west terrace's upper stair"],
	["hearth_n", "stair_cleft_low", "the great stair's foot"], ["stair_cleft_mid", "mesa_torana", "the great stair's top"],
	["undercroft_ramp_bot", "undercroft_ramp_top", "the porters' stair"], ["undercroft_stair_bot", "undercroft_stair_top", "the cellar's stair"],
	["mesa_s", "orr_s", "the Orrery's steps"],
]
# the smooth ones: up the tower, and over to a minaret and up it
const SMOOTH := [["orr_porch", "st2_b"], ["st2_b", "st2_a"], ["st2_a", "mer_n"], ["mer_n", "st3_b"], ["st3_b", "st3_a"], ["st3_a", "sum_door"],
	["min_br_in_0", "min_br_out_0"], ["min_br_out_0", "min_top_0"]]
const SAME := 0.03                       # metres: a foot stands so near as high over the stone as on the level
const HIGH := 0.19                       # a step of a stair of this town is no higher, and one goes on no less than DEEP over it
const DEEP := 0.25
const STILL := 0.62                      # metres a second: and slides hardly more (on the level the clip's own does 0.5)
const HOP := 0.055                       # metres in a slow frame: a walk goes 4.4 cm in it
const DROP := 0.055                      # and the hips no more over the line the walker goes by
var sw: Node3D = null
var sim: Node3D = null
var crowd: Node3D = null
var cits: Array = []
var eye := Vector3.ZERO
var flights: Array = []                  # the treads as they are drawn: [the room of a flight, [[into a tread's own space, half its size] ...]]
var not_seen: Array[RID] = []            # what is no floor to be seen: the smooth ramps the flights are to one who walks into them
var f := 0
var fails := 0
var passes := 0
var done := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	done = true
	sw.set_process(false)
	sw.set_physics_process(false)
	sim = sw.get("sim_layer") as Node3D
	crowd = sim.get("sim_crowd") as Node3D
	cits = sim.get("citizens")
	_run()
	print("%s: %d passed, %d failed" % [(get_script() as Script).resource_path.get_file().get_basename(), passes, fails])
	sw.queue_free()
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	sim.call("jump_to_clock", 45.0, 11.0)
	(sim.get("caravaneer_actors") as Array).clear()
	crowd.call("flush_spawns")
	_treads()
	_steps()
	var slots := _slots()
	if slots.size() < 4:
		return ok("four people of the town are drawn as whole figures", false, "%d" % slots.size())
	# four at once: a man and a woman up, a man and a woman down
	var who := []
	for i in 4:
		who.append(_somebody(i, slots[i]))
	_hold(who)

	# on the level, to go by
	var level := Seen.new()
	level.flat = true
	for i in 4:
		_walk(who[i], "eter2_top", "mesa_se", 0.2 + 0.1 * i)
	_go(who, 4.0, 2.5, level)
	var far_level := Seen.new()
	far_level.flat = true
	for i in 4:
		_walk(who[i], "eter2_top", "mesa_se", 0.2 + 0.1 * i)
	_go(who, 55.0, 2.5, far_level, 1.0)
	print("      on the level: %s; nine frames in ten the stiller foot goes %.2f m/s or less, and from 55 m %.2f" % [_said(level), level.slides(0.9), far_level.slides(0.9)])
	ok("they are the ones the town draws", who.all(func(w: Dictionary) -> bool: return int(w["e"].get("bound_cit_idx", -1)) == int(w["c"]["idx"]) and w["e"]["actor"].visible))

	for st: Array in STAIRS:
		var whole := Seen.new()
		var takes := 0.0
		for i in 4:
			takes = _walk(who[i], st[i / 2], st[1 - i / 2], 0.0)
		_go(who, 6.0, takes - 0.7, whole, 0.5, SLOW)
		_judge("%s, from end to end, up and down" % st[2], whole, level)
		ok("... without a jump", whole.hop < HOP and whole.drop < DROP, "in a frame one goes %.1f cm at most, its hips %.1f cm up or down" % [whole.hop * 100.0, whole.drop * 100.0])
		if st in [STAIRS[0], STAIRS[5], STAIRS[6]]:
			for far: float in [25.0, 55.0]:
				_judge("... seen from %.0f m" % far, _part_way(who, st, far), far_level if far > 38.0 else level)
	# (a town that has its far people share their poses: each of these has its own steps)
	crowd.set("far_mesh_dist", 24.0)
	crowd.set("far_share_dist", 36.0)
	_judge("... and the first of them where far people share their poses", _part_way(who, STAIRS[0], 55.0), far_level)
	_go(who, 4.0, 0.0, Seen.new())           # (near again: whole figures)
	crowd.set("far_mesh_dist", 0.0)
	crowd.set("far_share_dist", 0.0)

	_stop(who, level)
	_across(who, level)

	var up := Seen.new()
	for i in 4:
		var way: Array = [SMOOTH[4], SMOOTH[1]][i % 2]
		_walk(who[i], way[i / 2], way[1 - i / 2], 0.3)
	_go(who, 6.0, 2.0, up)
	_judge("one who climbs the tower's winding stair, which has no steps", up, level)
	_smooth(who)
	_crown()
	_well(who[0])
	_crate(who[0], who[2], level)


## every stair as one finds it who goes up its middle: how high each step is, from the ground before it to the landing, and how
## far it is to the next
func _steps() -> void:
	for w: Dictionary in sw.get("citadel_builder").get("walkways"):
		if int(w["treads"]) == 0:
			continue
		var a: Vector3 = w["pts"][0]
		var b: Vector3 = w["pts"][1]
		var run := Vector2(b.x - a.x, b.z - a.z).length()
		var n := ceili(run / 0.01) + 60
		var was := NAN
		var from := NAN
		var most := 0.0
		var least := INF
		var steps := 0
		for k in range(-30, n):
			var s := k * 0.01
			var p := a.lerp(b, s / run)
			p.y = clampf(p.y, a.y, b.y)
			var y := _floor(p)
			if not is_nan(was) and absf(y - was) > 0.02:
				most = maxf(most, absf(y - was))
				if not is_nan(from) and steps > 1 and p.y < b.y:
					least = minf(least, s - from)
				from = s
				steps += 1
			was = y
		ok("the stair from (%.0f, %.0f, %.0f) up has steps to walk on" % [a.x, a.y, a.z], steps > 8 and most <= HIGH and least >= DEEP,
			"%d steps, the highest %.0f cm, the shortest %.0f cm deep" % [steps, most * 100.0, least * 100.0])


## what was seen of them, against what is seen of them on the level from as far
func _judge(what: String, got: Seen, level: Seen, still := STILL) -> void:
	ok("%s: a foot stands on the stone all the way" % what, got.still.size() > 40 and got.low.x > level.low.x - SAME and got.low.y < level.low.y + SAME, _said(got))
	ok("... and does not slide on it", got.slides(0.9) < still, "nine frames in ten the stiller foot goes %.2f m/s or less" % got.slides(0.9))


func _part_way(who: Array, st: Array, far: float) -> Seen:
	var got := Seen.new()
	for i in 4:
		_walk(who[i], st[i / 2], st[1 - i / 2], 0.30 + 0.28 * (i % 2))
	_go(who, far, 1.6, got, 1.0)
	return got


## each stops somewhere on a stair to talk, turns to the one who talks to it, and goes on
func _stop(who: Array, level: Seen) -> void:
	for i in 4:
		_walk(who[i], STAIRS[0][i / 2], STAIRS[0][1 - i / 2], 0.33 + 0.041 * i)
	_go(who, 4.0, 0.1, Seen.new())
	for i in 4:
		who[i]["e"]["talking"] = true
		who[i]["e"]["talk_face_yaw"] = float(who[i]["e"]["yaw"]) + [0.0, 1.2, -1.2, PI][i]
	_go(who, 4.0, 0.1, Seen.new(), 1.5)
	var stands := Vector2(INF, -INF)
	for w: Dictionary in who:
		var now := _feet(w["e"]["fig"], NAN)
		for s in 2:
			stands = Vector2(minf(stands.x, now[s]), maxf(stands.y, now[s]))
	ok("one who stops on a stair to talk has both its feet on the stone", stands.x > level.low.x - SAME and stands.y < level.low.y + SAME, "%.0f to %.0f cm over it" % [stands.x * 100.0, stands.y * 100.0])
	for w: Dictionary in who:
		w["e"]["talking"] = false
	var on := Seen.new()
	_go(who, 4.0, 1.0, on)
	_judge("and goes on", on, level)


## from the great stair's upper flight over its treads to the terrace's bridge, and back
func _across(who: Array, level: Seen) -> void:
	var over := Seen.new()
	for i in 4:
		var c: Dictionary = who[i]["c"]
		var takes := _walk(who[i], ["stair_cleft_mid", "terrace1_e"][i / 2], ["terrace1_e", "stair_cleft_mid"][i / 2], 0.0) * SEC
		# (on to where it has just come to the middle of the stair, or is as far from there as the bridge is)
		var cum: PackedFloat32Array = c["path_cum"]
		var on: int = [(c["path_pts"] as Array).find(sim.get("nav_nodes")["stair_cleft_low"]["pos"]), (c["path_pts"] as Array).find(sim.get("nav_nodes")["terrace1_bridge"]["pos"])][i / 2]
		var gone: float = cum[on] / float(c["path_total_m"]) * takes + 0.1 * SEC
		c["travel_start_min"] = _now() - gone
		c["travel_end_min"] = _now() - gone + takes
		_set_down(c)
	_go(who, 6.0, 1.1, over)
	# (two of them have the inner side of the corner before it, and go slower than their clip there)
	_judge("one who goes across the great stair", over, level, 0.9)


## the smooth ways looked at every so often: where one who walks there is, against the floor
func _smooth(who: Array) -> void:
	for ab: Array in SMOOTH:
		var off := PackedFloat32Array()
		for k in 24:
			for i in 4:
				_walk(who[i], ab[0], ab[1], (4 * k + i + 0.5) / 96.0)
			sim.call("_evaluate_all_poses", _now())
			_go(who, 6.0, 0.0, Seen.new(), TICK)
			for w: Dictionary in who:
				var at := (w["e"]["actor"] as Node3D).global_position
				off.append(absf(at.y - _floor(at)))
		off.sort()
		ok("the way from %s to %s is on the stone that is there" % ab, off[86] < 0.07, "of 96 places nine in ten are within %.0f cm of it, the last %.0f off" % [off[86] * 100.0, off[95] * 100.0])


## the ways from node to node over the mesa's crown, but for those by a stair: what is in them in the lanes people walk in
func _crown() -> void:
	var nodes: Dictionary = sim.get("nav_nodes")
	var body := CylinderShape3D.new()
	body.radius = 0.2
	body.height = 1.2
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body
	q.exclude = not_seen + (crowd.get("_talk_hitbox_rids") as Array)
	var on_it := nodes.keys().filter(func(id: String) -> bool:
		var p: Vector3 = nodes[id]["pos"]
		return absf(p.y - 28.03) < 0.1 and Vector2(p.x, p.z).length() < 53.0)
	var ways := 0
	var worst := [0.0, "", 0]
	for a: String in on_it:
		for e: Dictionary in nodes[a]["edges"]:
			if a > str(e["to"]) or not str(e["to"]) in on_it:
				continue
			ways += 1
			var from: Vector3 = nodes[a]["pos"]
			var to: Vector3 = nodes[e["to"]]["pos"]
			var left := Vector3((to - from).z, 0.0, (from - to).x).normalized()
			var off := 0.0
			var solid := 0
			var n := ceili(from.distance_to(to) / 0.25)
			for k in n + 1:
				for lane: float in [-0.6, 0.0, 0.6]:
					var p := from.lerp(to, float(k) / n) + left * lane
					off = maxf(off, absf(maxf(_floor(p), p.y - 9.0) - p.y))
					q.transform = Transform3D(Basis(), p + Vector3(0.0, 0.95, 0.0))
					solid += 0 if root.world_3d.direct_space_state.intersect_shape(q, 1).is_empty() else 1
			if off > 0.2 or solid > 0:
				worst[2] += 1
			if off > worst[0] or worst[1] == "":
				worst = [off, "%s to %s, %d places in something solid" % [a, e["to"], solid], worst[2]]
	ok("on the mesa people walk by no steps, no wall and no hole", ways > 12 and worst[2] == 0, "%d of %d ways do; the most is %.0f cm off the floor: %s" % [worst[2], ways, worst[0] * 100.0, worst[1]])


## from the cellar's stair to the mesa's side: round its well
func _well(w: Dictionary) -> void:
	var deep := 0.0
	for k in 40:
		_walk(w, "undercroft_stair_top", "mesa_se", (k + 0.5) / 40.0)
		sim.call("_evaluate_all_poses", _now())
		_go([w], 6.0, 0.0, Seen.new(), TICK)
		var at := (w["e"]["actor"] as Node3D).global_position
		deep = maxf(deep, at.y - _floor(at))
	ok("nobody walks over the open well of the cellar's stair", deep < 0.15, "the floor is %.0f cm down at the most" % (deep * 100.0))


## two take a crate up the porters' stair
func _crate(lead: Dictionary, mate: Dictionary, level: Seen) -> void:
	var a: Dictionary = lead["c"]
	var b: Dictionary = mate["c"]
	var now := _now()
	for c: Dictionary in [a, b]:
		c["place_id"] = "sw_mesa_cliff_vault"
		c["pos"] = sim.get("places")["sw_mesa_cliff_vault"]["spots"][0]
		_set_down(c)
		c["moving"] = false
		c["travel_end_min"] = now - 1.0
	var wait: float = sim.call("_start_team", a, int(b["idx"]), "bronze_ingots", 4.0, "sw_mesa_optics_cellar")
	sim.call("_assign_task", a, {"act": "WORK", "place_id": "sw_mesa_optics_cellar", "dur": 60.0, "errand_kind": "", "errand_good": "", "depart_delay": wait}, now, false)
	var th: Dictionary = (sim.get("team_hauls") as Array)[-1]
	sim.call("_evaluate_all_poses", now + wait + 0.01)
	# (on to where the lead is some way up the stair)
	var foot: int = (a["path_pts"] as Array).find(sim.get("nav_nodes")["undercroft_ramp_bot"]["pos"])
	var there: float = (a["path_cum"] as PackedFloat32Array)[foot] + 9.0
	var by: float = float(a["travel_start_min"]) + there / float(a["path_total_m"]) * (float(a["travel_end_min"]) - float(a["travel_start_min"])) - now
	for c: Dictionary in [a, b]:
		for key: String in ["travel_start_min", "travel_end_min", "task_end_min"]:
			c[key] = float(c[key]) - by
	for key: String in ["t_start", "depart"]:
		th[key] = float(th[key]) - by
	var got := Seen.new()
	_go([lead, mate], 4.0, 1.6, got, 0.8)
	var pitch: float = sim.call("_team_pose", th).get("pitch", 0.0)
	var hands := 0.0
	for w: Dictionary in [lead, mate]:
		var fig: KCharFigure = w["e"]["fig"]
		for h: String in ["L", "R"]:
			var at: Vector3 = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("LeftHand" if h == "L" else "RightHand")).origin
			hands = maxf(hands, at.distance_to(fig.hands_on.get(h, Vector3.INF)))
	_judge("two with a crate who go up the porters' stair", got, level)
	ok("... the crate as steep as the stair, their hands on its ends", absf(pitch - atan(0.353 / 0.679)) < 0.04 and hands < 0.12,
		"it rises %.0f degrees, the stair %.0f; a hand is %.0f cm off at the most" % [rad_to_deg(pitch), rad_to_deg(atan(0.353 / 0.679)), hands * 100.0])


# ---- who walks, and where

## the pool's figures that can walk: a man's, a woman's, a man's, a woman's
func _slots() -> Array:
	var pool: Array = crowd.get("npcs")
	var by := {"mpfb_male": [], "mpfb_female": []}
	for i in range(3, pool.size()):
		var fig: Variant = pool[i]["fig"]
		if fig is KCharFigure and by.has((fig as KCharFigure).body) and is_equal_approx((fig as KCharFigure).size, 1.0):
			by[(fig as KCharFigure).body].append(i)
	var m: Array = by["mpfb_male"]
	var w: Array = by["mpfb_female"]
	return [m[0], w[0], m[1], w[1]] if m.size() > 1 and w.size() > 1 else []


## a townsperson with nothing to carry, drawn by a slot of the pool; each keeps to another side of the way, the first two farthest out
func _somebody(n: int, slot: int) -> Dictionary:
	for c: Dictionary in cits:
		if int(c["idx"]) >= 300 + 40 * n and int(c["idx"]) % 5 == [0, 4, 1, 3][n] and str(c.get("team_role", "")) == "" \
				and str(c["people"]) != "sasquatch" and not bool(c.get("is_hero", false)):
			return {"c": c, "slot": slot, "e": (crowd.get("npcs") as Array)[slot]}
	return {"c": cits[300 + n], "slot": slot, "e": (crowd.get("npcs") as Array)[slot]}


## these are the ones the town draws, and no others
func _hold(who: Array) -> void:
	sim.set("_last_pool_size", (crowd.get("npcs") as Array).size())
	var to: Dictionary = sim.get("_citizen_to_slot")
	var from: Dictionary = sim.get("_slot_to_citizen")
	to.clear()
	from.clear()
	for w: Dictionary in who:
		to[int(w["c"]["idx"])] = w["slot"]
		from[w["slot"]] = int(w["c"]["idx"])


## it walks from a node of the graph to the next one, and has gone so much of the way -> the seconds all of it takes
func _walk(w: Dictionary, a: String, b: String, gone: float) -> float:
	var c: Dictionary = w["c"]
	var nodes: Dictionary = sim.get("nav_nodes")
	var places: Dictionary = sim.get("places")
	var were := [places[HOLDS[0]]["nav_id"], places[HOLDS[1]]["nav_id"]]
	places[HOLDS[0]]["nav_id"] = a
	places[HOLDS[1]]["nav_id"] = b
	c["place_id"] = HOLDS[0]
	c["pos"] = nodes[a]["pos"]
	var now := _now()
	sim.call("_assign_task", c, {"act": "RELAX", "place_id": HOLDS[1], "dur": 600.0, "custom_spot": nodes[b]["pos"], "exact_spot": true, "errand_kind": "", "errand_good": ""}, now, false)
	for i in 2:
		places[HOLDS[i]]["nav_id"] = were[i]
	var takes: float = c["travel_end_min"] - c["travel_start_min"]
	c["travel_start_min"] = now - takes * gone
	c["travel_end_min"] = now + takes * (1.0 - gone)
	_set_down(c)
	return takes / SEC


## somebody is where the test puts them: the town's mover has them there at once and does not walk them there from where they were
func _set_down(c: Dictionary) -> void:
	KMover.warp(c, "test")


func _now() -> float:
	return float(sim.get("sim_minute")) + float(sim.get("_accum_min"))


# ---- the town's frames, and what is seen in them

class Seen:
	var flat := false                    # (on the level: the ground is as high as the line they go by)
	var low := Vector2(INF, -INF)        # how high over the stone the lower foot is: the least and the most
	var still := PackedFloat32Array()    # how fast the stiller of its feet goes
	var hop := 0.0                       # the furthest a figure goes in a frame, seen from above
	var drop := 0.0                      # and its hips up or down, over its own place
	func slides(part: float) -> float:
		if still.is_empty():
			return INF
		var s := still.duplicate()
		s.sort()
		return s[mini(s.size() - 1, int(part * s.size()))]


func _said(s: Seen) -> String:
	if s.still.is_empty():
		return "they were not seen"
	return "the lower foot %.0f to %.0f cm over it" % [s.low.x * 100.0, s.low.y * 100.0]


func _frame(tick: float) -> void:
	sim.set("_pool_reassign_acc", 0.0)
	sim.set("_last_sky_abs_min", 45.0 * 1440.0 + 660.0)
	sim.call("tick_frame", tick, 45.0, 11.0, KGamePace.one_x(), eye)


## `seconds` of the town, seen from so far off; what is seen of them goes into `into` once they have walked for `first`
func _go(who: Array, far: float, seconds: float, into: Seen, first := 0.5, tick := TICK) -> void:
	var was := {}
	var cam := root.get_camera_3d()
	for w: Dictionary in who:
		w["e"]["pose_acc"] = 0.0
	for k in maxi(1, roundi((first + seconds) / tick)):
		var mid := Vector3.ZERO
		for w: Dictionary in who:
			mid += (w["c"]["pos"] as Vector3) / who.size()
		eye = mid + Vector3(far, 1.6, 0.0)
		if cam != null:
			cam.global_transform = Transform3D(Basis.looking_at(Vector3(-1.0, 0.0, 0.0)), eye + Vector3(20.0, 0.0, 0.0))
		_frame(tick)
		if k * tick < first:
			continue
		for i in who.size():
			var e: Dictionary = who[i]["e"]
			var fig: KCharFigure = e["fig"]
			var at := (e["actor"] as Node3D).global_position
			var hips: float = (fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Hips")).origin).y - at.y
			if was.has(i):
				into.hop = maxf(into.hop, Vector2(at.x - was[i][0].x, at.z - was[i][0].z).length())
				if float(e["pose_acc"]) > 0.0:   # (its pose is of an earlier frame)
					was[i][0] = at
			if float(e["pose_acc"]) > 0.0:
				continue
			var now := _feet(fig, at.y if into.flat else NAN)
			into.low = Vector2(minf(into.low.x, minf(now[0], now[1])), maxf(into.low.y, minf(now[0], now[1])))
			if was.has(i):
				into.drop = maxf(into.drop, absf(hips - was[i][2]))
				into.still.append(minf((now[2] - was[i][1][2]).length(), (now[3] - was[i][1][3]).length()) / ((k - was[i][3]) * tick))
			was[i] = [at, now, hips, k]


## [left, right: how high its sole is over the stone, at the least: its heel, its ball and its tip, each over what is under that
## (or over the level, at `flat`); the balls of both]
func _feet(fig: KCharFigure, flat: float) -> Array:
	var sk := fig.skeleton
	var out := [INF, INF, Vector3.ZERO, Vector3.ZERO]
	for s in 2:
		var side: String = ["Left", "Right"][s]
		var foot := sk.find_bone(side + "Foot")
		var toe := sk.find_bone(side + "ToeBase")
		var f0 := sk.get_bone_global_rest(foot)
		var t0 := sk.get_bone_global_rest(toe)
		for p: Array in [[foot, f0, Vector3(f0.origin.x, 0.0, f0.origin.z - 0.05)], [foot, f0, Vector3(t0.origin.x, 0.0, t0.origin.z)], [toe, t0, Vector3(t0.origin.x, 0.0, t0.origin.z + 0.075)]]:
			var at := sk.global_transform * (sk.get_bone_global_pose(p[0]) * ((p[1] as Transform3D).affine_inverse() * (p[2] as Vector3)))
			out[s] = minf(out[s], at.y - (_floor(at) if is_nan(flat) else flat))
		out[2 + s] = sk.global_transform * sk.get_bone_global_pose(toe).origin
	return out


## the stone there, as it is seen: what a ray meets, or the tread of a stair
func _floor(at: Vector3) -> float:
	var out := _ray(at, 0.5, 1.5)[0] as float
	for fl: Array in flights:
		if (fl[0] as AABB).has_point(at):
			for tr: Array in fl[1]:
				var p: Vector3 = (tr[0] as Transform3D) * at
				if absf(p.x) <= tr[1].x and absf(p.z) <= tr[1].z and p.y > tr[1].y - 0.5:
					out = maxf(out, at.y - p.y + tr[1].y)
	return out


## [how high what a ray meets there is, -INF: nothing; whose it is], looking past the people's own colliders
func _ray(at: Vector3, over: float, under: float) -> Array:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0.0, over, 0.0), at - Vector3(0.0, under, 0.0))
	q.exclude = not_seen + (crowd.get("_talk_hitbox_rids") as Array)
	q.hit_back_faces = false
	var hit := root.world_3d.direct_space_state.intersect_ray(q)
	return [(hit["position"] as Vector3).y, hit["rid"]] if not hit.is_empty() else [-INF, RID()]


## the treads of the stairs as they are drawn. The town's own are batched, and cannot be read back without a screen: so its
## builder draws each flight once more, for its boxes
func _treads() -> void:
	not_seen = [(sw.get("walker") as CharacterBody3D).get_rid()]
	var builder: RefCounted = sw.get("citadel_builder")
	var again: RefCounted = (builder.get_script() as GDScript).new()
	again.set("mat_lib", builder.get("mat_lib"))
	for w: Dictionary in builder.get("walkways"):
		if int(w["treads"]) == 0:
			continue
		var a: Vector3 = w["pts"][0]
		var b: Vector3 = w["pts"][1]
		var room := AABB(a, Vector3.ZERO).expand(b).grow(float(w["width"]))
		var boxes := []
		var to := Node3D.new()
		again.call("_build_straight_stair_flight", to, a, b, w["width"], w["treads"])
		for box: Node in to.get_children():
			if box is MeshInstance3D and (box as MeshInstance3D).mesh is BoxMesh and is_equal_approx(((box as MeshInstance3D).mesh as BoxMesh).size.x, float(w["width"])):
				boxes.append([(box as Node3D).transform.affine_inverse(), ((box as MeshInstance3D).mesh as BoxMesh).size * 0.5])
		to.free()
		flights.append([room, boxes])
		var ramp := _ray(a.lerp(b, 0.5), 0.3, 0.3)
		if absf(float(ramp[0]) - a.lerp(b, 0.5).y) < 0.01:
			not_seen.append(ramp[1])
	print("      %d flights of steps, %d treads; %d smooth ramps looked past" % [flights.size(), flights.reduce(func(n: int, fl: Array) -> int: return n + (fl[1] as Array).size(), 0), not_seen.size() - 1])
