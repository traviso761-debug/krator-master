extends "res://tests/character/walker_feet_test.gd"
# A town's people turn round step by step (krator/character/kchar_turn.gd). A town's sim faces its people another way from one frame to the
# next: about at the end of a round, round a corner, off to somewhere from their work, or to their work as they come to it. Here somebody is sent
# on such rounds, by a town (KratorSimCrowd.step_external_pool) and on the crowd's own routes (step_crowd), and measured on the skeleton as posed:
# how far the foot that bears moves over the ground in any of its steps, how fast his body comes round, how far he gets from the place the
# town has for him, and that he comes back to it. Those who must not turn so (two with a load between them, one who sits down, one who is
# put somewhere else) are where they are told to be at once. And he keeps to the ground, and moves on without a jump, where a town has him go
# slantwise to the way he faces.
#   python tools/harness.py lock --lane auto --stall 60 --desc "turning feet" -- godot --headless --path godot --script res://tests/character/turning_feet_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
const BODIES := [["a man", "male"], ["a woman", "female"]]
const SPUN := 260.0                        # degrees a second: faster than this nobody comes round on his feet (at a walker's speed)
const ONE := 11.0                          # cm: how far the foot that bears may move in the worst of its steps (the mean is held to HELD)
const STRAYS := 1.75                       # metres: and how far he may get from the place the town has for him
const BACK := 0.02                         # metres: near enough to that place


# somebody whom a town sends round: from stop to stop at `speed`, there at once and faced the new way at once, as every town's sim has it
class Round:
	var stops: Array                       # [place, seconds he stays, yaw there (NAN: as he came), what he does there, how he goes from there]
	var speed := 1.1
	var hops := 1                          # moved only in every so many frames
	var at: Vector3
	var yaw := 0.0
	var moving := false
	var clip := "idle"
	var goes := "walk"
	var next := 0
	var stays := 0.0
	var _drawn: Vector3
	var _frame := 0

	func _init(p_stops: Array, p_speed: float) -> void:
		stops = p_stops
		speed = p_speed
		at = stops[0][0]
		_drawn = at
		_arrive(0)

	func _arrive(i: int) -> void:
		var s: Array = stops[i]
		stays = float(s[1])
		moving = stays <= 0.0
		if not is_nan(float(s[2])):
			yaw = float(s[2])
		clip = s[3]
		goes = s[4]
		next = (i + 1) % stops.size()

	func step(dt: float) -> void:
		_frame += 1
		if stays > 0.0:
			stays -= dt
			if stays > 0.0:
				return
			moving = true
		var left := speed * dt
		while left > 0.0 and moving:
			var to: Vector3 = stops[next][0] - at
			if to.length() <= left:
				left -= to.length()
				at = stops[next][0]
				_arrive(next)
			else:
				at += to.normalized() * left
				yaw = atan2(to.x, to.z)
				left = 0.0

	func hand(e: Dictionary) -> void:
		if e.get("talking", false):              # (no town tells somebody who is spoken to where to be)
			return
		if _frame % hops == 0:
			_drawn = at
		e["world_pos"] = _drawn
		e["yaw"] = yaw
		e["moving"] = moving
		e["idle_clip"] = clip
		e["move_clip"] = goes


func _run() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	for who: Array in BODIES:
		if not only.is_empty() and not who[1] in only:
			continue
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			print("     %s: the body's pieces are not in this checkout" % who[0])
			continue
		walked += 1
		_rounds(who[0], who[1])
		_work(who[0], who[1])
		_talks(who[0], who[1])
		_routes(who[0], who[1])
		_by_the_minute(who[0], who[1])
		_up_and_down(who[0], who[1])
		_at_once(who[0], who[1])
	ok("a body was there to turn", walked > 0)
	print("turning_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


func _crowd(specs: Array[Dictionary]) -> KratorSimCrowd:
	var c := KratorSimCrowd.new()
	c.external_sim_driven = true
	c.spawn_specs = specs
	root.add_child(c)
	c.flush_spawns()
	return c


func _person(g: String, seed_v: int, route: Array) -> Dictionary:
	return {"id": "w%d" % seed_v, "people": "dasri", "tier": "peasant", "body": "mpfb_" + g, "seed": seed_v, "schedules": {"day": route}, "exact_start": true}


# he is watched for `secs`, `step`ped a frame of `dt` at a time: `spun`, the fastest his body comes round, degrees a second (over 50 ms: a frame
# is short); `drift` and `one`, how far the foot that bears moves as he goes round, in the middle of all steps in which he does and in the worst, cm
# (what a clip does with the feet of one who stands is its own affair, and what a walk does walker_feet_test's); `strays`, the farthest he gets from
# where the town has him, metres; `off`, how long he is anywhere else than there or faces another way than it says, all in all, seconds; `turned`,
# how far he came round, degrees; and whether he is there at the end
func _watch(e: Dictionary, step: Callable, secs: float, dt := DT, feet := true) -> Dictionary:
	var fig: KCharFigure = e["fig"]
	var actor: Node3D = e["actor"]
	var sk := fig.skeleton
	var soles := _soles(fig)
	var sums := [Vector3.ZERO, Vector3.ZERO]
	var on := [false, false]
	var whole := [false, false]
	var goes := [false, false]
	var steps := []
	var was := [[], []]
	var yaws := PackedFloat64Array()
	var strays := 0.0
	var off := 0.0
	var turned := 0.0
	var jump := 0.0
	var stood := actor.position
	var there := false
	for i in int(secs / dt):
		var faced := actor.rotation.y
		step.call()
		var round_now := e.get("turn") != null or absf(angle_difference(faced, actor.rotation.y)) > 0.01
		var away := Vector2(actor.position.x - (e["world_pos"] as Vector3).x, actor.position.z - (e["world_pos"] as Vector3).z).length()
		strays = maxf(strays, away)
		jump = maxf(jump, actor.position.distance_to(stood))
		stood = actor.position
		there = away < BACK and absf(angle_difference(actor.rotation.y, float(e["yaw"]))) < 0.02
		if not there:
			off += dt
		if not yaws.is_empty():
			turned += absf(angle_difference(yaws[-1], actor.rotation.y))
		yaws.append(actor.rotation.y)
		if not feet:
			continue
		for side in 2:
			var now := []
			var least := INF
			var low := 0
			for p: Array in soles[side]:
				now.append(actor.transform * fig.transform * sk.transform * (fig._gp(p[0]) * (p[1] as Vector3)))
				if (now[-1] as Vector3).y < least:
					least = (now[-1] as Vector3).y
					low = now.size() - 1
			var down := least < ON_FLOOR * fig.size
			if down and on[side]:
				if round_now:
					var k: int = was[side][3]
					sums[side] += ((now[k] as Vector3) - (was[side][k] as Vector3)) * Vector3(1, 0, 1)
					goes[side] = true
			elif on[side] and not down:
				if whole[side] and goes[side]:
					steps.append((sums[side] as Vector3).length() * 100.0)
				whole[side] = true               # (a step already begun when the count did is left out)
			if not on[side] or not down:
				sums[side] = Vector3.ZERO
				goes[side] = false
			on[side] = down
			now.append(low)
			was[side] = now
	for side in 2:
		if on[side] and whole[side] and goes[side]:
			steps.append((sums[side] as Vector3).length() * 100.0)
	var spun := 0.0
	var n := maxi(1, roundi(0.05 / dt))
	for i in range(n, yaws.size()):
		var by := 0.0
		for k in range(i - n, i):
			by += angle_difference(yaws[k], yaws[k + 1])
		spun = maxf(spun, absf(rad_to_deg(by)) / (n * dt))
	steps.sort()
	return {"spun": spun, "drift": steps[steps.size() / 2] if not steps.is_empty() else 0.0, "one": steps[-1] if not steps.is_empty() else 0.0, "steps": steps.size(),
		"strays": strays, "off": off, "turned": rad_to_deg(turned), "there": there, "jump": jump}


func _told(r: Dictionary) -> String:
	return "%.0f degrees a second at the most, %.0f in all; the bearing foot moves %.1f cm in the middle of %d steps, %.1f in the worst; %.2f m from his place at the most, %.1f s away from it" % [
		r["spun"], r["turned"], r["drift"], r["steps"], r["one"], r["strays"], r["off"]]


# held to what somebody on his feet can do; `hurry`, how much faster than a walker's the clock has him go
func _steps(what: String, r: Dictionary, least: float, hurry := 1.0, feet := true) -> void:
	ok("%s: goes round step by step" % what, r["turned"] >= least and r["spun"] <= SPUN * hurry and r["strays"] <= STRAYS and r["there"]
		and (not feet or (r["steps"] >= 4 and r["drift"] <= HELD and r["one"] <= ONE)), _told(r))


# ---- people whom a town's simulation moves

func _pool(g: String, seed_v := 4100) -> KratorSimCrowd:
	var specs: Array[Dictionary] = [_person(g, seed_v, [KratorSimCrowd._wp(Vector3.ZERO, 5.0)])]
	var c := _crowd(specs)
	(c.npcs[0] as Dictionary)["exact_y"] = true
	return c


func _sent(c: KratorSimCrowd, trip: Round, off: float, dt := DT) -> Callable:
	var e: Dictionary = c.npcs[0]
	trip.hand(e)
	return func() -> void:
		trip.step(dt)
		trip.hand(e)
		c.step_external_pool(dt, (e["world_pos"] as Vector3) + Vector3(off, 0.0, 0.0), {0: "one"})


# to and fro, and round corners, without a stop
func _rounds(who: String, g: String) -> void:
	var a := Vector3.ZERO
	var b := Vector3(0.0, 0.0, 5.3)
	var c := Vector3(3.7, 0.0, 5.3)
	var d := Vector3(3.7, 0.0, 0.0)
	var bend := Vector3(2.4, 0.0, 8.0)
	for r: Array in [
			["about at the end of a round", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.43, 12.0, 1.0, 1, DT, 700.0],
			["about with a sack put down there", [[a, 0.0, NAN, "", "walk_sack"], [b, 0.0, NAN, "", "walk"]], 1.1, 12.0, 1.0, 1, DT, 500.0],
			["about with a load from there", [[a, 0.0, NAN, "", "walk_carry"], [b, 0.0, NAN, "", "walk"]], 1.1, 12.0, 1.0, 1, DT, 500.0],
			["about, near by", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.1, 4.0, 1.0, 1, DT, 500.0],
			["about at thirty frames a second", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.1, 12.0, 1.0, 1, 2.0 * DT, 500.0],
			["about, moved ten times a second", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.1, 12.0, 1.0, 6, DT, 500.0],
			["about, the clock at twice", [[a, 0.0, NAN, "", "walk"], [b * 2.0, 0.0, NAN, "", "walk"]], 2.2, 12.0, 1.5, 1, DT, 500.0],
			["about, the clock at five times", [[a, 0.0, NAN, "", "walk"], [b * 5.0, 0.0, NAN, "", "walk"]], 5.5, 12.0, 3.7, 1, DT, 500.0],
			["round four corners", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"], [c, 0.0, NAN, "", "walk"], [d, 0.0, NAN, "", "walk"]], 1.43, 12.0, 1.0, 1, DT, 300.0],
			["where his way bends", [[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"], [bend, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.43, 12.0, 1.0, 1, DT, 300.0]]:
		var crowd := _pool(g)
		var trip := Round.new(r[1], r[2])
		trip.hops = r[5]
		var step := _sent(crowd, trip, r[3], r[6])
		for i in 60:
			step.call()
		var far := (r[1][1][0] as Vector3).length() / float(r[2])
		var got := _watch(crowd.npcs[0], step, 4.0 * far, r[6])
		# (and then straight on, to see him come back to where he should be)
		trip.stops = [[a, 0.0, NAN, "", "walk"], [trip.at + Vector3(sin(trip.yaw), 0.0, cos(trip.yaw)) * 60.0, 0.0, NAN, "", trip.goes]]
		trip.next = 1
		var end := _watch(crowd.npcs[0], step, 7.0, r[6])
		got["there"] = end["there"] or (int(r[5]) > 1 and end["strays"] < 0.15)
		_steps("%s of a town %s" % [who, r[0]], got, r[7], r[4])
		crowd.queue_free()
	# farther off his feet are not looked at, but he turns all the same
	for off: float in [30.0, 50.0]:
		var crowd := _pool(g)
		var step := _sent(crowd, Round.new([[a, 0.0, NAN, "", "walk"], [b, 0.0, NAN, "", "walk"]], 1.1), off)
		var got := _watch(crowd.npcs[0], step, 9.0, DT, false)
		got["there"] = true
		_steps("%s of a town %d m off" % [who, off], got, 170.0, 1.0, false)
		crowd.queue_free()


# from his work the other way, and to it, facing it as he comes there
func _work(who: String, g: String) -> void:
	var a := Vector3.ZERO
	var b := Vector3(0.0, 0.0, 4.4)
	for r: Array in [["from standing about", "idle", PI, PI, 350.0], ["to stand about", "idle", 1.75, NAN, 180.0], ["to and from an anvil", "hammer_anvil", 1.75, -1.2, 350.0],
			["to and from a talk", "ual_talk", -2.4, 0.6, 350.0], ["from his knees", "ual_repair", NAN, NAN, 170.0]]:
		var crowd := _pool(g)
		var trip := Round.new([[a, 3.4, r[3], r[1], "walk"], [b, 3.4, r[2], r[1], "walk"]], 1.2)
		var step := _sent(crowd, trip, 12.0)
		for i in 60:
			step.call()
		var got := _watch(crowd.npcs[0], step, 2.0 * (3.4 + 4.4 / 1.2) + 1.0)
		var clip: String = crowd.npcs[0]["playing_clip"]
		_steps("%s of a town %s" % [who, r[0]], got, r[4])
		ok("%s of a town %s does there what he should" % [who, r[0]], clip == r[1], clip)
		crowd.queue_free()


# to the player who speaks to him
func _talks(who: String, g: String) -> void:
	for to: float in [2.2, -0.9]:
		var crowd := _pool(g)
		var e: Dictionary = crowd.npcs[0]
		var step := _sent(crowd, Round.new([[Vector3.ZERO, 1e6, 0.0, "idle", "walk"]], 1.0), 3.0)
		for i in 60:
			step.call()
		e["talk_face_yaw"] = to
		e["talking"] = true
		var got := _watch(e, step, 3.0)
		got["steps"] = 4                       # (as many as it takes)
		got["there"] = absf(angle_difference((e["actor"] as Node3D).rotation.y, to)) < 0.03
		_steps("%s of a town who is spoken to from %d degrees" % [who, rad_to_deg(to)], got, rad_to_deg(absf(to)) - 3.0)
		crowd.queue_free()


# ---- people whom the crowd walks along its own routes

func _routes(who: String, g: String) -> void:
	var a := Vector3.ZERO
	var b := Vector3(0.0, 0.0, 5.0)
	var c := Vector3(4.0, 0.0, 5.0)
	for r: Array in [["to and fro", [KratorSimCrowd._wp(a, 0.0), KratorSimCrowd._wp(b, 0.0)], 0.0],
			["round corners, with a stay at one", [KratorSimCrowd._wp(a, 0.0), KratorSimCrowd._wp(b, 0.0), KratorSimCrowd._wp(c, 3.0, "idle", false, Vector3(20.0, 0.0, 0.0))], 0.0],
			["to and fro, the clock at 20", [KratorSimCrowd._wp(a, 0.0), KratorSimCrowd._wp(b, 0.0)], 20.0]]:
		var specs: Array[Dictionary] = [_person(g, 4100, r[1])]
		specs[0]["walk_speed"] = 1.3
		var crowd := _crowd(specs)
		var e: Dictionary = crowd.npcs[0]
		var step := func() -> void: crowd.step_crowd(DT, 12.0, float(r[2]), (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0))
		for i in 60:
			step.call()
		var got := _watch(e, step, 16.0)
		got["there"] = true
		_steps("%s on a route of the crowd's %s" % [who, r[0]], got, 300.0, 1.0 if r[2] < 1.0 else 2.4)
		crowd.queue_free()


# ---- people whom a town has go otherwise than they face, and up and down

# a town that reckons by the minute (Longsong's monastery): it has him go straight from where he was at one minute to where he is at the next,
# whatever corners lie between, and face as he does at the end of it
func _by_the_minute(who: String, g: String) -> void:
	var way := [Vector3.ZERO, Vector3(0.0, 0.0, 6.0), Vector3(5.0, 0.0, 6.0), Vector3(5.0, 0.0, 0.0)]
	var on_his_way := func(m: int) -> Array:
		var left := fmod(4.29 * m, 22.0)
		var i := 0
		while left > ((way[(i + 1) % 4] as Vector3) - way[i]).length():
			left -= ((way[(i + 1) % 4] as Vector3) - way[i]).length()
			i += 1
		var by: Vector3 = (way[(i + 1) % 4] as Vector3) - way[i]
		return [way[i] + by.normalized() * left, atan2(by.x, by.z)]
	var on_a_ring := func(m: int) -> Array: return [Vector3(cos(2.1 * m), 0.0, sin(2.1 * m)) * 10.6, -2.1 * m]
	for r: Array in [["who cuts the corners", on_his_way, 1.43], ["who is hurried round a ring", on_a_ring, 6.2]]:
		var crowd := _pool(g)
		var e: Dictionary = crowd.npcs[0]
		var frame := [0]
		var step := func() -> void:
			frame[0] += 1
			var t: float = frame[0] * DT / 3.0
			var to: Array = (r[1] as Callable).call(int(t) + 1)
			e["world_pos"] = ((r[1] as Callable).call(int(t))[0] as Vector3).lerp(to[0], fmod(t, 1.0))
			e["yaw"] = wrapf(to[1], -PI, PI)
			e["moving"] = true
			e["move_clip"] = "walk"
			crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
		for i in 60:
			step.call()
		var got := _watch(e, step, 24.0, DT, false)
		ok("%s of a town of minutes %s: comes round and goes on without a jump" % [who, r[0]], got["spun"] <= SPUN * maxf(1.0, r[2] / 1.5) and got["strays"] <= STRAYS
			and got["jump"] <= 2.0 * r[2] * DT, "%s; %.2f m in the longest frame, the town %.2f" % [_told(got), got["jump"], r[2] * DT])
		crowd.queue_free()


# on a slope he is as high as the ground is where he goes, not as where the town has him by then; and on a lift as high as that has him
func _up_and_down(who: String, g: String) -> void:
	var crowd := _pool(g)
	var e: Dictionary = crowd.npcs[0]
	var actor: Node3D = e["actor"]
	var step := _sent(crowd, Round.new([[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 3.0, 6.0), 0.0, NAN, "", "walk"]], 1.43), 12.0)
	var off := 0.0
	var strays := 0.0
	for i in 900:
		step.call()
		if i > 60:
			off = maxf(off, absf(actor.position.y - clampf(0.5 * actor.position.z, 0.0, 3.0)))      # (level at either end)
			strays = maxf(strays, actor.position.distance_to(e["world_pos"]))
	ok("%s of a town about on a slope keeps to the ground" % who, off < 0.05 and strays > 0.3, "%.1f cm over or under it at the most, up to %.2f m from where the town has him" % [off * 100.0, strays])
	crowd.queue_free()
	crowd = _pool(g)
	e = crowd.npcs[0]
	actor = e["actor"]
	var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 0.0, 4.0), 0.0, NAN, "", "walk"], [Vector3(1.0, 0.0, 4.0), 0.0, NAN, "", "walk"],
		[Vector3(1.0, 9.0, 4.0), 0.0, NAN, "", "walk"], [Vector3(1.0, 9.0, 40.0), 0.0, NAN, "", "walk"]], 1.2)
	step = _sent(crowd, trip, 12.0)
	off = 0.0
	for i in 660:
		var rides := trip.next == 3
		var faced := trip.yaw
		step.call()
		if rides:
			trip.yaw = faced                       # (it does not turn him for going up)
		if rides and trip.at.y > 0.2:
			off = maxf(off, absf(actor.position.y - trip.at.y))
	ok("%s of a town who has just turned on to a lift goes up with it" % who, off < 0.05, "%.1f cm over or under it at the most" % (off * 100.0))
	crowd.queue_free()


# ---- who does not turn so

func _at_once(who: String, g: String) -> void:
	var there := func(crowd: KratorSimCrowd) -> bool:
		var e: Dictionary = crowd.npcs[0]
		return (e["actor"] as Node3D).position.distance_to(e["world_pos"]) < 1e-4 and absf(angle_difference((e["actor"] as Node3D).rotation.y, float(e["yaw"]))) < 1e-4
	var walks := [[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 0.0, 400.0), 0.0, NAN, "", "walk"]]
	# put somewhere else, or somebody else in his place
	var crowd := _pool(g)
	var trip := Round.new(walks, 1.2)
	var step := _sent(crowd, trip, 12.0)
	for i in 60:
		step.call()
	trip.at += Vector3(7.0, 0.0, 0.0)
	trip.yaw = PI
	trip.stops[1][0] = trip.at - Vector3(0.0, 0.0, 400.0)
	step.call()
	ok("%s who is put somewhere else is there, and faces as he is told, at once" % who, there.call(crowd))
	# he turns there like anybody, and is put somewhere else in the middle of it
	step.call()
	trip.stops[1][0] = trip.at + Vector3(0.0, 0.0, 400.0)
	for i in 20:
		step.call()
	var amid: bool = there.call(crowd)
	trip.at += Vector3(0.0, 0.0, 9.0)
	step.call()
	ok("%s who is put somewhere else as he turns is there at once" % who, not amid and there.call(crowd))
	# the game itself faces him to a speaker (KratorNpcTalk, snap_turn)
	trip.stops[1][0] = trip.at - Vector3(0.0, 0.0, 400.0)
	for i in 20:
		step.call()
	amid = there.call(crowd)
	var spoken: Dictionary = crowd.npcs[0]
	spoken["talk_face_yaw"] = 1.1
	spoken["talking"] = true
	spoken["yaw"] = 1.1
	(spoken["actor"] as Node3D).rotation.y = 1.1
	step.call()
	ok("%s who is faced to a speaker as he turns faces that way at once" % who, not amid and there.call(crowd))
	spoken["talking"] = false
	for i in 200:
		step.call()
	# with a load that another carries as well: his hands are laid on it where it is
	(crowd.npcs[0]["fig"] as KCharFigure).hands_on = {"R": trip.at + Vector3(-0.3, 1.0, 0.4), "L": trip.at + Vector3(0.3, 1.0, 0.4)}
	trip.stops[1][0] = trip.at - Vector3(0.0, 0.0, 400.0)
	step.call()
	step.call()
	ok("%s with his hands on a load that others carry too goes round with it" % who, there.call(crowd))
	(crowd.npcs[0]["fig"] as KCharFigure).hands_on = {}
	for i in 200:
		step.call()
	# and beside something that his town draws where it has it: a cart, a litter
	trip.stops[1][0] = trip.at + Vector3(0.0, 0.0, 400.0)
	for i in 20:
		step.call()
	amid = there.call(crowd)
	crowd.npcs[0]["goes_with"] = true
	step.call()
	var beside: bool = there.call(crowd)
	trip.stops[1][0] = trip.at - Vector3(0.0, 0.0, 400.0)
	step.call()
	step.call()
	ok("%s who goes with a cart stays beside it" % who, not amid and beside and there.call(crowd))
	crowd.queue_free()
	# and one who sits: the seat has him
	crowd = _pool(g)
	trip = Round.new([[Vector3.ZERO, 1.0, 0.0, "ual_sit", "walk"], [Vector3.ZERO, 5.0, 2.0, "ual_sit", "walk"]], 1.2)
	step = _sent(crowd, trip, 12.0)
	for i in 63:
		step.call()
	ok("%s who sits is turned with his seat" % who, there.call(crowd) and absf(trip.yaw - 2.0) < 1e-6)
	crowd.queue_free()
	# nothing is kept of a turn that is over
	crowd = _pool(g)
	trip = Round.new([[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 0.0, 1.2), 0.0, NAN, "", "walk"], [Vector3(-400.0, 0.0, 1.2), 0.0, NAN, "", "walk"]], 1.2)
	step = _sent(crowd, trip, 12.0)
	for i in 80:
		step.call()
	var held: bool = crowd.npcs[0].get("turn") != null
	for i in 480:
		step.call()
	ok("%s who has turned is done with it" % who, held and crowd.npcs[0].get("turn") == null and there.call(crowd))
	crowd.queue_free()
