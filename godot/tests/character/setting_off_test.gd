extends "res://tests/character/turning_feet_test.gd"
# Nobody in a town jumps into his walk, or out of it (krator/character/kchar_turn.gd, KratorSimCrowd.change_clip). A town's sim has somebody
# stand, kneel or sit in one frame and go at a walker's speed in the next, and stand again in one frame wherever in his stride he is. Here he is
# sent off from all sorts of work, and made to stop at several points of a stride, by a town (KratorSimCrowd.step_external_pool) and on the
# crowd's own routes (step_crowd), and measured on the skeleton as posed: the farthest any point of a foot goes in one frame, the farthest any
# joint goes against his hips in one, how fast his hips come up or go down, how far the foot that bears slides, how far his hips get from over his
# feet as he comes to stand, how far he gets from the place the town has for him, and that he is back at it, and let go of: in the clip that the
# town has him in, not still on his way into it.
#   python tools/harness.py lock --lane auto --stall 60 --desc "setting off" -- godot --headless --path godot --script res://tests/character/setting_off_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
# cm in a sixtieth of a second: a foot of somebody who walks steadily goes 8 to 9 then, of one who walks briskly 11 to 14
const FOOT := 17.0
const JOINT := 28.0                        # cm in one as well (a hammer comes down no slower)
const RISES := 2.6                         # cm: and so far the hips go up or down in one
const OVER_FEET := 22.0                    # cm: how far his hips may get from over his feet as he comes to stand
const GOES_OFF := 0.55                     # metres: how far he may be behind the town's place for him as he sets off,
const GETS_UP := 0.85                      # if he first has to get up from his knees,
const COMES := 0.35                        # and from it as he comes to stand;
const PICKS := 14.0                        # cm: so far his toes slide as he settles down to a harvest, whose clip has them go to and fro by 9 under him
const DITHERS := 0.75                      # and if he is told now to go and now to stand
const CLOTHES := 30.0                      # cm in a sixtieth of a second: a point of a long coat or a gown, against his hips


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
		_sets_off(who[0], who[1])
		_comes_to_stand(who[0], who[1])
		_changes_his_mind(who[0], who[1])
		_on_a_route(who[0], who[1])
		_on_the_spot(who[0], who[1])
		_does_it_once(who[0], who[1])
		_walks_away(who[0], who[1])
		_appears(who[0], who[1])
		_in_long_clothes(who[0], who[1])
	ok("a body was there to set off", walked > 0)
	print("setting_off_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


# he is watched for `secs`, `step`ped a frame of `dt` at a time; or, if not once he is `under_way`, until he has got going
func _seen(e: Dictionary, step: Callable, secs: float, dt := DT, under_way := true) -> Dictionary:
	var fig: KCharFigure = e["fig"]
	var actor: Node3D = e["actor"]
	var sk := fig.skeleton
	var soles := _soles(fig)
	var idle := []                             # (the second arms, the paws and the tail that he has not got)
	for b in sk.get_bone_count():
		idle.append(sk.get_bone_name(b).contains("t2") or sk.get_bone_name(b).contains("Digi") or sk.get_bone_name(b).begins_with("Tail"))
	var out := {"foot": 0.0, "joint": 0.0, "which": "", "rises": 0.0, "slides": 0.0, "leans": -INF, "strays": 0.0, "there": false}
	var pose_was := []
	var was := [[], []]
	var on := [false, false]
	var sums := [Vector3.ZERO, Vector3.ZERO]
	for i in int(secs / dt) + 1:
		if i > 0:
			var goes: bool = e.get("turn") != null
			step.call()
			if goes and not under_way and e.get("turn") == null:
				out["there"] = true
				break
		var onto := actor.transform * fig.transform * sk.transform
		var pose := []
		for b in sk.get_bone_count():
			pose.append(fig._gp(b).origin)
		if i > 0:
			for b in pose.size():
				var by: float = ((pose[b] - pose[0]) - (pose_was[b] - pose_was[0])).length() * 100.0
				if by > out["joint"] and not idle[b]:
					out["joint"] = by
					out["which"] = sk.get_bone_name(b)
			out["rises"] = maxf(out["rises"], absf(pose[0].y - pose_was[0].y) * 100.0)
		pose_was = pose
		var front := -INF
		var hind := INF
		var ahead := Vector3(sin(actor.rotation.y), 0.0, cos(actor.rotation.y))
		for side in 2:
			var now := []
			var least := INF
			var low := 0
			for p: Array in soles[side]:
				now.append(onto * (fig._gp(p[0]) * (p[1] as Vector3)))
				front = maxf(front, (now[-1] as Vector3).dot(ahead))
				hind = minf(hind, (now[-1] as Vector3).dot(ahead))
				if (now[-1] as Vector3).y < least:
					least = (now[-1] as Vector3).y
					low = now.size() - 1
			var down := least < 0.012 * fig.size
			if i > 0:
				for k in now.size():
					out["foot"] = maxf(out["foot"], (now[k] as Vector3).distance_to(was[side][k]) * 100.0)
				if down and on[side] and e.get("turn") != null:
					var k: int = was[side][-1]
					sums[side] += ((now[k] as Vector3) - (was[side][k] as Vector3)) * Vector3(1, 0, 1)
					out["slides"] = maxf(out["slides"], (sums[side] as Vector3).length() * 100.0)
			if not down:
				sums[side] = Vector3.ZERO
			on[side] = down
			now.append(low)
			was[side] = now
		var hips: float = (onto * (pose[0] as Vector3)).dot(ahead)
		out["leans"] = maxf(out["leans"], maxf(hips - front, hind - hips) * 100.0)
		var away := Vector2(actor.position.x - (e["world_pos"] as Vector3).x, actor.position.z - (e["world_pos"] as Vector3).z).length()
		out["strays"] = maxf(out["strays"], away)
		out["there"] = away < BACK and e.get("turn") == null
	return out


static func _worse(a: Dictionary, b: Dictionary) -> Dictionary:
	if a.is_empty():
		return b
	for k: String in ["foot", "rises", "slides", "leans", "strays"]:
		a[k] = maxf(a[k], b[k])
	if b["joint"] > a["joint"]:
		a["joint"] = b["joint"]
		a["which"] = b["which"]
	a["there"] = a["there"] and b["there"]
	return a


func _smooth(what: String, r: Dictionary, strays: float, dt := DT, leans := INF, slides := ONE) -> void:
	var k := dt / DT
	ok(what, r["foot"] <= FOOT * k and r["joint"] <= JOINT * k and r["rises"] <= RISES * k and r["slides"] <= slides and r["strays"] <= strays and r["leans"] <= leans and r["there"],
		"in one frame a foot goes %.1f cm, %s %.1f against the hips, those %.1f up or down; the foot that bears slides %.1f%s; %.2f m from the place at the most%s" % [
			r["foot"], r["which"], r["joint"], r["rises"], r["slides"], ", the hips are %.0f cm from over the feet" % r["leans"] if leans < INF else "", r["strays"], "" if r["there"] else ", and not back at it"])


# straight on from where he stands, kneels or sits
func _sets_off(who: String, g: String) -> void:
	for r: Array in [["from standing about", "idle", "walk", 1.2, DT, 1, 12.0], ["from standing with a foot well ahead", "idle_5", "walk", 1.2, DT, 1, 12.0],
			["from mending something on the knees", "ual_repair", "walk", 1.2, DT, 1, 12.0], ["from prayers", "kneel_pray", "walk", 1.2, DT, 1, 12.0],
			["from the harvest", "harvest", "walk", 1.2, DT, 1, 12.0], ["from work with a load", "ual_carry", "walk", 1.2, DT, 1, 12.0], ["from an anvil", "hammer_anvil", "walk", 1.2, DT, 1, 12.0], ["from a talk", "ual_talk", "walk", 1.2, DT, 1, 12.0],
			["from a broom", "sweep", "walk", 1.2, DT, 1, 12.0], ["from a seat", "ual_sit", "walk", 1.2, DT, 1, 12.0], ["with a load", "idle", "walk_carry", 1.1, DT, 1, 12.0],
			["with a sack", "idle", "walk_sack", 1.1, DT, 1, 12.0], ["with goods on the hands", "idle", "walk_armful", 1.35, DT, 1, 12.0],
			["briskly", "idle", "walk", 1.6, DT, 1, 12.0], ["slowly", "idle", "walk", 0.8, DT, 1, 12.0],
			["near by", "idle", "walk", 1.2, DT, 1, 4.0], ["at thirty frames a second", "idle", "walk", 1.2, 2.0 * DT, 1, 12.0], ["moved ten times a second", "idle", "walk", 1.2, DT, 6, 12.0]]:
		var got := {}
		for stays: float in [1.3, 2.1]:        # (whatever his work has him do as he leaves it)
			var crowd := _pool(g)
			var trip := Round.new([[Vector3.ZERO, stays, 0.0, r[1], r[2]], [Vector3(0.0, 0.0, 60.0), 1e6, NAN, "idle", "walk"]], r[3])
			trip.hops = r[5]
			var step := _sent(crowd, trip, r[6], r[4])
			for i in int((stays - 0.1) / float(r[4])):
				step.call()
			# (one whose place goes on by hops goes on by them himself once he is under way)
			got = _worse(got, _seen(crowd.npcs[0], step, 4.6, r[4], int(r[5]) == 1))
			crowd.queue_free()
		_smooth("%s of a town sets off %s" % [who, r[0]], got, GETS_UP if r[1] in ["kneel_pray", "harvest"] else GOES_OFF, r[4])


# and at six points of a stride he is to stand, or kneel, there and then; or to face another way as he does, at the end of a round
func _comes_to_stand(who: String, g: String) -> void:
	for r: Array in [["to stand about", "idle", "walk", 1.2, DT], ["to mend something on the knees", "ual_repair", "walk", 1.2, DT], ["to pray", "kneel_pray", "walk", 1.2, DT],
			["to harvest", "harvest", "walk", 1.2, DT], ["to work with a load", "ual_carry", "walk", 1.2, DT], ["to an anvil", "hammer_anvil", "walk", 1.2, DT], ["to a talk", "ual_talk", "walk", 1.2, DT],
			["to stand with a load", "idle", "walk_carry", 1.1, DT], ["to stand with goods on the hands", "idle", "walk_armful", 1.35, DT],
			["to stand from a brisk walk", "idle", "walk", 1.6, DT], ["to stand from a slow one", "idle", "walk", 0.8, DT],
			["to stand at thirty frames a second", "idle", "walk", 1.2, 2.0 * DT], ["to stand facing the way they came", "idle", "walk", 1.1, DT, PI],
			["to stand facing to the side", "idle", "walk", 1.1, DT, -1.3], ["to dig facing the way they came", "dig", "walk", 1.1, DT, PI], ["to pray facing the way they came", "kneel_pray", "walk", 1.1, DT, PI],
			["to harvest facing the way they came", "harvest", "walk", 1.1, DT, PI], ["to harvest facing to the side", "harvest", "walk", 1.1, DT, -1.3]]:
		var got := {}
		for k in 6:
			var crowd := _pool(g)
			var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", r[2]], [Vector3(0.0, 0.0, 1.9 + 0.23 * k), 1e6, r[5] if r.size() > 5 else NAN, r[1], "walk"]], r[3])
			var step := _sent(crowd, trip, 12.0, r[4])
			while (trip.stops[1][0] as Vector3).distance_to(trip.at) > 0.1:
				step.call()
			got = _worse(got, _seen(crowd.npcs[0], step, 3.2, r[4]))
			crowd.queue_free()
		# (who kneels has his hips over his knees)
		_smooth("%s of a town comes %s" % [who, r[0]], got, COMES, r[4], INF if r[1] in ["kneel_pray", "harvest"] else OVER_FEET, PICKS if r[1] == "harvest" else ONE)


# he is sent on as he comes to stand, and told to stand as he sets off
func _changes_his_mind(who: String, g: String) -> void:
	for r: Array in [["stands for no longer than a third of a second", 1.1, 0.33], ["goes no farther than two feet at a time", 0.6, 0.7], ["goes a step at a time", 0.3, 0.4]]:
		var stops := []
		for i in 40:
			stops.append([Vector3(0.0, 0.0, float(r[1]) * i), r[2], NAN, "idle", "walk"])
		stops[-1][1] = 1e6
		var crowd := _pool(g)
		var step := _sent(crowd, Round.new(stops, 1.2), 12.0)
		step.call()                               # (a figure just built is in its clip from its first frame on: nobody has seen it before)
		var seen := _seen(crowd.npcs[0], step, 14.0)
		seen["there"] = true
		_smooth("%s of a town who %s" % [who, r[0]], seen, DITHERS)
		crowd.queue_free()


# where the crowd itself walks people to and from their work
func _on_a_route(who: String, g: String) -> void:
	for clip: String in ["idle", "hammer_anvil"]:
		var specs: Array[Dictionary] = [_person(g, 4100, [KratorSimCrowd._wp(Vector3.ZERO, 2.0, clip, false, Vector3(0.0, 0.0, 9.0)), KratorSimCrowd._wp(Vector3(0.0, 0.0, 5.3), 2.0, clip, false, Vector3(0.0, 0.0, 9.0))])]
		specs[0]["walk_speed"] = 1.2
		var crowd := _crowd(specs)
		var e: Dictionary = crowd.npcs[0]
		var step := func() -> void: crowd.step_crowd(DT, 12.0, 0.0, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0))
		for i in 60:
			step.call()
		var seen := _seen(e, step, 14.0)
		seen["there"] = true
		_smooth("%s on a route of the crowd's to and from %s" % [who, "an anvil" if clip != "idle" else "a place to stand"], seen, STRAYS)
		crowd.queue_free()


# who changes his posture where he is, or is held where he is put (at a load that others carry with him) and goes from one clip into another
func _on_the_spot(who: String, g: String) -> void:
	for r: Array in [["gets down on the knees and up again", ["idle", "axe_chop"], false], ["sits down and gets up again", ["idle", "ual_sit"], false], ["turns from work to a talk", ["hammer_anvil", "ual_talk"], false],
			["walks and stands at a load that others carry too", ["idle", "walk"], true]]:
		var crowd := _pool(g)
		var e: Dictionary = crowd.npcs[0]
		e["goes_with"] = r[2]
		e["world_pos"] = Vector3.ZERO
		e["yaw"] = 0.0
		var f := [0]
		var step := func() -> void:
			var clip: String = r[1][(f[0] / 100) % 2]
			f[0] += 1
			e["moving"] = clip == "walk"
			e["idle_clip"] = clip
			e["move_clip"] = clip
			if clip == "walk":
				e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, 1.2 * DT)
			crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
		for i in 90:
			step.call()
		var seen := _seen(e, step, 7.0)
		ok("%s who %s does it in no single frame" % [who, r[0]], seen["joint"] <= JOINT and seen["rises"] <= RISES, "%s %.1f cm against the hips in one, those %.1f up or down" % [seen["which"], seen["joint"], seen["rises"]])
		crowd.queue_free()


# some things are done once: he comes, hands something over, and then he stands there. His figure goes back to its last loop then, which must not be
# the walk he came in
func _does_it_once(who: String, g: String) -> void:
	for clip: String in ["take", "ual_pickup_table"]:
		var crowd := _pool(g)
		var fig: KCharFigure = crowd.npcs[0]["fig"]
		var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 0.0, 2.3), 1e6, NAN, clip, "walk"]], 1.2)
		var step := _sent(crowd, trip, 12.0)
		while trip.moving:
			step.call()
		var seen := _seen(crowd.npcs[0], step, fig.player.get_animation(clip).length + 2.5)
		seen["there"] = seen["there"] and fig._clip == "idle"
		_smooth("%s of a town who comes to do something once (%s) stands there after it" % [who, clip], seen, COMES)
		crowd.queue_free()
	# nor anything else that he was at before, or that somebody else was at whose figure this was till now. (Shoppers paid and then knelt down to pray,
	# sat on the air or worked a loom that was not there; a guard lay down at his post.) If he stood about or talked he goes on with that
	for r: Array in [["hands something over after a bed", "sleep", "give", "idle"], ["hands something over after a seat", "ual_sit", "give", "idle"],
			["hands something over after prayers", "kneel_pray", "give", "idle"], ["hands something over after an anvil", "hammer_anvil", "give", "idle"],
			["drinks after setting a load down", "ual_carry", "drink", "idle"], ["agrees in a talk", "talk_open", "agree", "talk_open"], ["nods while waiting", "idle_5", "nod", "idle_5"],
			["gets up from a seat", "ual_sit", "ual_sit_up", "idle"], ["sits down", "idle", "ual_sit_down", "ual_sit"]]:
		var crowd := _pool(g)
		var e: Dictionary = crowd.npcs[0]
		var fig: KCharFigure = e["fig"]
		e["world_pos"] = Vector3.ZERO
		for clip: String in [r[1], r[2]]:
			e["idle_clip"] = clip
			for i in int(((1.0 if clip == r[1] else fig.player.get_animation(clip).length / float(e.get("cadence_jitter", 1.0))) + 0.6) / DT):
				crowd.step_external_pool(DT, Vector3(12.0, 0.0, 0.0), {0: "one"})
		ok("%s who %s %s then" % [who, r[0], {"idle": "stands there", "ual_sit": "sits"}.get(r[3], "goes on with it")], fig._clip == r[3], "in %s, the hips %.2f m up" % [fig._clip, fig.hips_now()])
		crowd.queue_free()


# from so far off nobody sees what his feet do, and they are the clip's again; but not in the middle of a step
func _walks_away(who: String, g: String) -> void:
	var got := {}
	for far: float in [17.3, 17.5, 17.7, 17.9]:
		var crowd := _pool(g)
		var e: Dictionary = crowd.npcs[0]
		var trip := Round.new([[Vector3.ZERO, 1.3, 0.0, "idle", "walk"], [Vector3(0.0, 0.0, 60.0), 1e6, NAN, "idle", "walk"]], 1.2)
		var step := func() -> void:
			trip.step(DT)
			trip.hand(e)
			crowd.step_external_pool(DT, Vector3(0.0, 0.0, -far), {0: "one"})
		for i in int(1.2 / DT):
			step.call()
		got = _worse(got, _seen(e, step, 4.6))
		crowd.queue_free()
	_smooth("%s of a town sets off where nobody sees much of the feet" % who, got, GOES_OFF)


# but who has just come into being there, or was put somewhere else, does what he does from the first frame on
func _appears(who: String, g: String) -> void:
	var crowd := _pool(g)
	var e: Dictionary = crowd.npcs[0]
	var fig: KCharFigure = e["fig"]
	var step := func() -> void: crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
	var hips := func() -> float: return fig._gp(fig.skeleton.find_bone("Hips")).origin.y
	step.call()
	crowd.step_external_pool(DT, Vector3.ZERO, {})          # (nobody has this figure)
	e["idle_clip"] = "axe_chop"
	step.call()
	var first: float = hips.call()
	for i in 90:
		step.call()
	var kneels: float = hips.call()
	e["idle_clip"] = "idle"
	for i in 90:
		step.call()
	var stands: float = hips.call()
	e["idle_clip"] = "axe_chop"
	e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(9.0, 0.0, 0.0)
	step.call()
	ok("%s who appears kneeling, or is put somewhere to kneel, kneels there at once" % who, stands - kneels > 0.25 and absf(first - kneels) < 0.04 and absf(float(hips.call()) - kneels) < 0.04,
		"the hips %.2f and %.2f m up, for %.2f (standing %.2f)" % [first, hips.call(), kneels, stands])
	crowd.queue_free()


# a long coat or a gown goes down with him and comes up again (KCharFigure._cloth_step, _rigid). With both thighs out it was laid on a bench that is
# not there, half a metre up in a frame
func _in_long_clothes(who: String, g: String) -> void:
	var piece := "xan_%s_town_tunic" % g[0]
	if not FileAccess.file_exists("%s/pieces/mpfb_%s/%s.glb" % [DIR, g, piece]):
		print("     %s: the long clothes are not in this checkout" % who)
		return
	for clip: String in ["kneel_pray", "ual_repair"]:
		var crowd := _pool(g)
		var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", "walk"], [Vector3(0.0, 0.0, 1.2), 2.6, NAN, clip, "walk"], [Vector3(0.0, 0.0, 60.0), 1e6, NAN, "idle", "walk"]], 1.2)
		var step := _sent(crowd, trip, 6.0)
		step.call()
		var fig: KCharFigure = crowd.npcs[0]["fig"]
		fig.record["armour"] = {"torso": piece, "legs": "xan_%s_town_trousers" % g[0], "feet": "xan_%s_town_boots" % g[0]}
		fig.apply(fig.record)
		for i in 50:
			step.call()
		var was := {}
		var most := 0.0
		for i in 60 * 5:
			step.call()
			var hips: Vector3 = fig._gp(0).origin
			for part: Variant in fig._cloth:
				if not fig._cloth[part]["on"]:
					continue
				for c in (fig._cloth[part]["chains"] as Array).size():
					var points: Array = fig._cloth[part]["chains"][c]["x"]
					for k in points.size():
						var now: Vector3 = (points[k] as Vector3) - hips
						most = maxf(most, now.distance_to(was.get([part, c, k], now)) * 100.0)
						was[[part, c, k]] = now
		ok("%s in long clothes kneels down (%s) and gets up, and they go with it" % [who, clip], not was.is_empty() and most <= CLOTHES,
			"%d points of them, the one that jumps the most by %.0f cm in a frame" % [was.size(), most])
		crowd.queue_free()
