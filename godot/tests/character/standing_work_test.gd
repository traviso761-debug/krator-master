extends "res://tests/character/setting_off_test.gd"
# Who stands at his work keeps his feet where they are (krator/character/kchar_stand.gd, KratorSimCrowd.gait_of). The towns have people stand
# in clips made for somebody on his way: at a load, at a wheel, with a crate, a yoke or a spindle in their hands. Here somebody comes to such a
# work, by a town (KratorSimCrowd.step_external_pool) and on the crowd's own routes (step_crowd), stands there, and leaves it. Measured on the
# skeleton as posed: how far a foot moves as long as he stands, whether it is on the floor, whether his hands are where the walk has them against
# his chest, and that he is alive; and that he comes and goes step by step, as from any other work (setting_off_test.gd). The same for one who is
# on his way when his town's clock is held, near by and far off. And who is really moved goes, in whatever clip his town asks for.
#   python tools/harness.py lock --lane auto --stall 60 --desc "standing work" -- godot --headless --path godot --script res://tests/character/standing_work_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
const BandLiving := preload("res://krator/bands/band_living.gd")
const STAYS := 1.0                         # cm: how far a foot of somebody who stands may move all in all,
const ON := 1.5                            # and how far off the floor, or in it, the lowest of it may be
const AS_IT_GOES := 9.0                    # cm: how far his hands may be from where the walk has them on average, against his chest
const ALIVE := 0.4                         # cm: and so far his head goes at the least, as he breathes
# a walk, and what it is: the load, the wheel or the tool he has as he stands
const WORKS := {"ual_carry": "with a load in the arms", "walk_armful": "with goods on the hands", "ual_push": "at a wheel", "push": "at something heavy", "walk_carry": "with a crate", "walk_laden": "with a crate",
	"walk_sack": "with a sack", "walk_bucket": "with buckets", "walk_shoulder_basket": "with a basket on the shoulder", "walk_head_basket": "with a basket on the head",
	"walk_tumpline": "under a tumpline", "double_dark_ramp_procession": "under a litter", "pull_handcart": "between shafts", "walk_lead": "with a beast", "walk_lead_camel": "with a camel",
	"lead_llama_string": "with llamas", "walk_herd_goad": "with a goad", "walk_drop_spin": "spinning", "monk_kora_walk_wheel": "with a prayer wheel", "spear_walk": "with a spear",
	"bow_walk": "with a bow", "walk_shoot": "with a gun", "walk_shoot_high": "with a gun at the eye"}
# and with nothing in his hands he just stands, as he does when he is asked for that
const EMPTY := {"walk": "idle", "walk_formal": "idle", "walk_limp": "idle", "walk_injured": "idle", "walk_back": "idle", "run": "idle",
	"crouch_walk": "ual_crouch", "ual_crouch_walk": "ual_crouch"}
const FEW := ["ual_carry", "ual_push", "push", "walk_carry", "bow_walk", "walk_tumpline"]
var _plain := {}                           # clip -> how far a foot goes in one in which people just stand, cm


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
		_stands_there(who[0], who[1])
		_comes_and_goes(who[0], who[1])
		_at_work_on_a_route(who[0], who[1])
		_clock_held(who[0], who[1])
		_is_moved(who[0], who[1])
		_has_no_such_clip(who[0], who[1])
	_say_so()
	ok("a body was there to stand", walked > 0)
	print("standing_work_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


# he is watched for `secs`: how far a foot moves (`moves`, cm, its ankle all in all), how far the lowest of either is off the floor or in it (`off`,
# cm), how far his head goes against his feet (`head`, cm), and where his hands are against his chest on average (`hands`)
func _still(e: Dictionary, step: Callable, secs: float) -> Dictionary:
	var fig: KCharFigure = e["fig"]
	var actor: Node3D = e["actor"]
	var sk := fig.skeleton
	var soles := _soles(fig)
	var least := [Vector3.INF, Vector3.INF, Vector3.INF]
	var most := [-Vector3.INF, -Vector3.INF, -Vector3.INF]
	var off := 0.0
	var hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var n := int(secs / DT)
	for i in n:
		step.call()
		var onto := actor.transform * fig.transform * sk.transform
		for side in 2:
			var low := INF
			for p: Array in soles[side]:
				low = minf(low, (onto * (fig._gp(p[0]) * (p[1] as Vector3))).y)
			off = maxf(off, absf(low) * 100.0 / fig.size)
		var points: Array[Vector3] = []
		for b: String in ["LeftFoot", "RightFoot", "Head"]:
			points.append(onto * fig._gp(sk.find_bone(b)).origin)
		for k in 3:
			least[k] = (least[k] as Vector3).min(points[k])
			most[k] = (most[k] as Vector3).max(points[k])
		var chest := fig._gp(sk.find_bone("Spine2")).affine_inverse()
		for side in 2:
			hands[side] += chest * fig._gp(sk.find_bone(["LeftHand", "RightHand"][side])).origin / n
	var by := func(k: int) -> float: return ((most[k] as Vector3) - (least[k] as Vector3)).length() * 100.0
	return {"moves": maxf(by.call(0), by.call(1)), "off": off, "head": by.call(2), "hands": hands}


# held to it; `least`, how far a foot goes in the clip in which one just stands
func _feet_stay(what: String, r: Dictionary, least := 0.0) -> void:
	ok(what, r["moves"] <= STAYS + least and r["off"] <= ON and r["head"] >= ALIVE, "a foot moves %.1f cm%s, the lowest of either is %.1f cm off the floor or in it at the most; the head goes %.1f cm" % [
		r["moves"], " (and %.1f in the clip itself)" % least if least > 0.0 else "", r["off"], r["head"]])


# at each of these works, once he has come to it from a walk
func _stands_there(who: String, g: String) -> void:
	var crowd := _pool(g)
	var e: Dictionary = crowd.npcs[0]
	var fig: KCharFigure = e["fig"]
	var step := func() -> void: crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
	e["world_pos"] = Vector3.ZERO
	e["moving"] = false
	var out := []
	var away := []
	for clip: String in ["idle", "ual_crouch"]:
		e["idle_clip"] = clip
		for i in 120:
			step.call()
		_plain[clip] = _still(e, step, 7.6)["moves"]
	for clip: String in WORKS.keys() + EMPTY.keys():
		e["idle_clip"] = clip
		for i in 120:
			step.call()
		var r := _still(e, step, 7.6)
		var far := [0.0, 0.0]
		if clip in WORKS:
			# where the walk itself has his hands, stepped as it is
			var hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
			var walker := KratorSimCrowd.create_cached_figure("mpfb_" + g)
			root.add_child(walker)
			walker.apply(KChar.blank(walker.kit))
			walker.play(clip)
			var n := roundi(walker.player.current_animation_length / DT)
			for i in 40 + n:
				walker.step_crowd_lod(DT)
				if i >= 40:
					for side in 2:
						hands[side] += walker._gp(walker.skeleton.find_bone("Spine2")).affine_inverse() * walker._gp(walker.skeleton.find_bone(["LeftHand", "RightHand"][side])).origin / n
			walker.free()
			far = [(hands[0] - r["hands"][0]).length() * 100.0, (hands[1] - r["hands"][1]).length() * 100.0]
			away.append(maxf(far[0], far[1]))
			if away[-1] > AS_IT_GOES:
				out.append("%s: %.0f cm" % [clip, away[-1]])
		_feet_stay("%s of a town stands %s (asked for %s)" % [who, WORKS.get(clip, "there"), clip], r, _plain.get(EMPTY.get(clip, ""), 0.0))
	ok("%s of a town has the hands there as in the walk" % who, away.size() == WORKS.size() and out.is_empty(), "%.1f cm from it at the most%s" % [away.max(), "" if out.is_empty() else "; " + ", ".join(PackedStringArray(out))])
	crowd.queue_free()


# he comes to it out of any point of a stride, straight on or to face another way there, and leaves it again, step by step
func _comes_and_goes(who: String, g: String) -> void:
	for clip: String in FEW:
		var goes := "walk_carry" if clip == "walk_carry" else "walk"
		var got := {}
		for r: Array in [["", NAN], [", facing the way they came", PI], [", facing to the side", -1.3]]:
			got = {}
			for k in 6 if clip == "ual_push" else 3:       # (the widest stance of all)
				var crowd := _pool(g)
				var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", goes], [Vector3(0.0, 0.0, 2.6 + (0.2 if clip == "ual_push" else 0.4) * k), 1e6, r[1], clip, "walk"]], 1.1)
				var step := _sent(crowd, trip, 12.0)
				while (trip.stops[1][0] as Vector3).distance_to(trip.at) > 0.1:
					step.call()
				got = _worse(got, _seen(crowd.npcs[0], step, 3.2))
				crowd.queue_free()
			_smooth("%s of a town comes to stand %s%s" % [who, WORKS[clip], r[0]], got, COMES, DT, OVER_FEET)
		got = {}
		for stays: float in [1.3, 2.1]:
			var crowd := _pool(g)
			var step := _sent(crowd, Round.new([[Vector3.ZERO, stays, 0.0, clip, goes], [Vector3(0.0, 0.0, 60.0), 1e6, NAN, "idle", "walk"]], 1.1), 12.0)
			for i in int((stays - 0.1) / DT):
				step.call()
			got = _worse(got, _seen(crowd.npcs[0], step, 4.6, DT, false))
			crowd.queue_free()
		_smooth("%s of a town leaves it" % who, got, GOES_OFF)


# where the crowd itself walks people to and from such a work
func _at_work_on_a_route(who: String, g: String) -> void:
	for clip: String in ["ual_carry", "ual_push"]:
		var route := []
		for wp: Array in [[0.0, 9.5], [5.3, 2.0]]:
			route.append(KratorSimCrowd._wp(Vector3(0.0, 0.0, wp[0]), wp[1], "idle", false, Vector3(0.0, 0.0, 9.0)).merged({"clip": clip}))
		var specs: Array[Dictionary] = [_person(g, 4100, route)]
		specs[0]["walk_speed"] = 1.2
		var crowd := _crowd(specs)
		var e: Dictionary = crowd.npcs[0]
		var step := func() -> void: crowd.step_crowd(DT, 12.0, 0.0, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0))
		for i in 60:
			step.call()
		_feet_stay("%s on a route of the crowd's stands %s" % [who, WORKS[clip]], _still(e, step, 5.0))
		ok("%s on a route of the crowd's is at that work" % who, String(e["fig"]._clip).ends_with(clip), "in %s, asked for %s" % [e["fig"]._clip, clip])
		while not bool(e["moving"]):
			step.call()
		var seen := _seen(e, step, 12.0)
		seen["there"] = true
		_smooth("%s goes on from it and to the next" % who, seen, STRAYS)
		crowd.queue_free()


# his town's clock is held while he is on his way: it goes on saying that he goes, but moves him no farther. He comes to stand, and goes on when it does
func _clock_held(who: String, g: String) -> void:
	for clip: String in ["walk", "walk_carry"]:
		for off: float in [12.0, 30.0]:
			var crowd := _pool(g)
			var e: Dictionary = crowd.npcs[0]
			var held := [false]
			var step := func() -> void:
				if not held[0]:
					e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, 1.2 * DT)
				crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(off, 0.0, 0.0), {0: "one"})
			e["world_pos"] = Vector3.ZERO
			e["moving"] = true
			e["move_clip"] = clip
			for i in 170:
				step.call()
			held[0] = true
			var stops := _seen(e, step, 2.6)
			var r := _still(e, step, 5.0)
			held[0] = false
			var sets_off := _seen(e, step, 4.6, DT, false)
			var what := "%s of a town on the way in %s, %d m off, whose clock is held," % [who, clip, off]
			_feet_stay("%s stands there" % what, r, _plain["idle"] if clip == "walk" else 0.0)
			if off < 20.0:
				_smooth("%s comes to stand" % what, stops, COMES, DT, OVER_FEET)
				_smooth("%s goes on when it does" % what, sets_off, GOES_OFF)
			crowd.queue_free()
	# and drawn as far meshes, in a pose of their own and in one that many share
	var crowd := _pool(g)
	crowd.far_mesh_dist = 24.0
	crowd.far_share_dist = 36.0
	crowd.far_build_ms = 1.0e6
	var e: Dictionary = crowd.npcs[0]
	e["moving"] = true
	for far: float in [30.0, 50.0, 90.0]:
		var held := [false]
		var step := func() -> void:
			if not held[0]:
				e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, 1.2 * DT)
			crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(far, 0.0, 0.0), {0: "one"})
		for i in 120:
			step.call()
		var went: String = e["playing_clip"]
		held[0] = true
		for i in 90:
			step.call()
		var player: AnimationPlayer = e["far_pose_ref"]["player"] if str(e.get("far_pose_key", "")) != "" else e["fig"].player
		var stands: String = e["playing_clip"]
		var plays := String(player.current_animation).get_file()
		held[0] = false
		for i in 90:
			step.call()
		ok("%s of a town as a far mesh, %d m off, stands as long as the clock is held" % [who, far], went == "walk" and not stands.contains("walk") and not plays.contains("walk") and e["playing_clip"] == "walk",
			"goes in %s, then is in %s (%s), then in %s" % [went, stands, plays, e["playing_clip"]])
	crowd.queue_free()


# but who is really moved goes, whatever the clip he is asked to go in, and holds the ground
func _is_moved(who: String, g: String) -> void:
	for clip: String in ["ual_carry", "ual_push", "walk_tumpline"]:
		for hops: int in [1, 6]:
			var crowd := _pool(g)
			var fig: KCharFigure = crowd.npcs[0]["fig"]
			var trip := Round.new([[Vector3.ZERO, 0.0, NAN, "", clip], [Vector3(0.0, 0.0, 90.0), 0.0, NAN, "", clip]], 0.5)
			trip.hops = hops
			var step := _sent(crowd, trip, 12.0)
			for i in 120:
				step.call()
			var r := _walk(fig, step, 7.5)                    # (two whole steps, wherever in his stride he is as it begins)
			ok("%s of a town moved %s in %s goes, and the foot that bears holds" % [who, "all the time" if hops == 1 else "ten times a second", clip],
				r["steps"] >= 2 and r["clips"] == [clip] and r["down"].x <= HELD, "%.2f m/s, %d steps, %.1f cm a step; %s" % [r["speed"], r["steps"], r["down"].x, r["clips"]])
			crowd.queue_free()


# whose body has not got the clip he is asked for stands, if he is to stand, and does not walk
func _has_no_such_clip(who: String, g: String) -> void:
	var crowd := _pool(g)
	var e: Dictionary = crowd.npcs[0]
	e["idle_clip"] = "no_such_clip"
	var step := func() -> void: crowd.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
	for i in 120:
		step.call()
	ok("%s of a town asked to stand in a clip there is not just stands" % who, e["fig"]._clip == "idle", e["fig"]._clip)
	crowd.queue_free()


# a band says of its people who are moved that they are (the children who bring in fuel, all afternoon)
func _say_so() -> void:
	var bands: Node3D = BandLiving.new()
	var b := {"i": 3, "living": {"fuel": {"window": [14.0, 17.5], "gatherers": 6}}}
	var c := {"hearth": {"x": 100.0, "z": -40.0}}
	var moved := 0
	var untold := 0
	var carry := 0
	for i in 2100:
		var m := 14.0 * 60.0 + 0.1 * i
		var now: Array = bands.fuel_walkers(b, c, m, 200)
		var then: Array = bands.fuel_walkers(b, c, m + 0.001, 200)
		for k in mini(now.size(), then.size()):
			if (now[k]["pos"] as Vector2).distance_to(then[k]["pos"]) > 0.01:
				moved += 1
				untold += 0 if now[k]["moving"] else 1
				carry += 1 if now[k].get("clip", "") == "walk_carry" else 0
	ok("a band says of whoever fetches its fuel when they go", moved > 1000 and carry > 100 and untold == 0, "%d of %d times it does not; %d times they carry" % [untold, moved, carry])
	bands.free()
