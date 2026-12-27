extends "res://tests/character/sitter_feet_test.gd"
# Someone sat on a low stool, a bench or a bar stool. The chair clips were made on a seat 48 cm high (KSeats.CLIP_SEAT) and the furniture's are 26 to
# 68: KSeats leaves the figure on the floor and says how high the seat is, and the figure (KCharFigure.seat_h) has its hips there and its feet on
# the floor. So on any seat it is to sit on it as on one of 48 cm, with both soles on the floor, or where that is too low for them the balls of the
# feet, and hanging on a bar stool; its thighs are to slope down no further, for the seat's edge is under them; and a hand that lies on a leg is
# to lie on it still. So too while it sits down and gets up; and in a town's crowd, near and far, and in a place of it that one who stands takes over.
# What it wears is to lie on its thighs or fall beside them, however high they come, and fall again at the knee. On a cushion, sat on cross-legged,
# it is up there with all it has, and gets up from it with its feet on the floor.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/seat_heights_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female); a body that is not there is skipped, and none at all fails. A body's name
# after "--" (male, female) has that one alone.
const SEATS := [36, 40, 44, 48, 52, 56, 66]        # cm
const CAME := 48                                   # the clips' own,
const REACH := 56                                  # and up to this one a foot comes down to the floor
const LOW := [26, 34]                              # cushions
const FOR := {"relax": [true, true], "social": [false, false], "eat": [true, false]}     # what one sits for, and which hands lie on the legs then
const STEEPER := 2.0                               # degrees: a thigh slopes no further down than on 48 cm, or than KCharFigure.SLOPES, by more than this
const HAND := 2.5                                  # cm: and such a hand is no further from a leg by more than this, nor nearer than where it lies on one
const BACK := 8.0                                  # cm: and so far may the hips come up again as one sits down, or sink, into its stance, once it is up
const INTO := 4.0                                  # cm: or go down into a cushion before they come to rest on it
# what it wears then: no strip of it is to come out under the middle of a thigh by more than LIES, nor to stand out past the knees by more than PAST (cm)
const WEARS := {"male": "xan_m_town_tunic", "female": "xan_f_pleasure_caftan"}
const LIES := 9.0
const PAST := 30.0
# from where a town's people are seen: [metres, what they are drawn as there, the most a sole may be off the floor (cm; there the legs are not solved
# at each step)]
const SEEN := [[5.0, "near", SOLE], [30.0, "further off", 1.5], [60.0, "far off", INF]]


var told := ""


func _put(fig: KCharFigure, fr: Dictionary) -> void:           # (as KPartySeats._pose does)
	fig.position = fr["pos"]
	fig.rotation.y = fr["yaw"]
	fig.seat_h = fr["seat_h"]
	if told != fr["clip"]:
		fig.play(fr["clip"])
	told = fr["clip"]


# sat down on the seat `id` and up again. On the way [how deep a sole is in the floor, how high the lower one is over it, how far the hips go in a frame];
# and sat, at each moment, the underside over the seat, both soles, how far down each thigh slopes, how far each palm is from the middle of a leg
func _on_seat(fig: KCharFigure, S: KSeats, id: String, purpose: String, skin: Array, soles: Array) -> Dictionary:
	var sk := fig.skeleton
	var at := func(b: String) -> Vector3: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b))).origin * 100.0
	var r := {"way": [0.0, 0.0, 0.0], "under": [], "soles": [], "slopes": [], "palms": []}
	fig.seat_h = NAN
	_into(fig, "idle_4")
	for up: bool in [false, true]:
		var was := _hips_at(fig)
		var t := 0.0
		var there := false
		while not there:
			var fr: Dictionary = S.rise(id, purpose, t) if up else S.frame(id, purpose, t)
			_put(fig, fr)
			fig._process(FRAME)
			var lows := _lows(fig, soles)
			r["way"] = [maxf(r["way"][0], -minf(lows[0], lows[1])), maxf(r["way"][1], minf(lows[0], lows[1])), maxf(r["way"][2], absf(_hips_at(fig) - was))]
			was = _hips_at(fig)
			t += FRAME
			there = fr["done"] if up else t > KSeats.DOWN_S + KSeats.SWAP_S + 0.3
		for m: float in ([] if up else MOMENTS):
			fig.player.seek(fig.player.get_animation(fig._clip).length * m, true)
			fig._process(0.0)
			r["under"].append(_sits_at(fig, skin) - S.height(id) * 100.0)
			r["soles"] += _lows(fig, soles)
			for side: String in ["Left", "Right"]:
				var hip: Vector3 = at.call(side + "UpLeg")
				var knee: Vector3 = at.call(side + "Leg")
				r["slopes"].append(rad_to_deg(asin((hip.y - knee.y) / hip.distance_to(knee))))
				var palm: Vector3 = (at.call(side + "Hand") as Vector3).lerp(at.call(side + "HandMiddle1"), 0.7)
				r["palms"].append([["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"]].map(func(b: Array) -> float:
					return palm.distance_to(Geometry3D.get_closest_point_to_segment(palm, at.call(b[0]), at.call(b[1])))).min())
	fig.seat_h = NAN
	_into(fig, "idle_4")
	r["stood"] = _lows(fig, soles)
	return r


func _seats(who: String, fig: KCharFigure, S: KSeats, ids: Dictionary) -> void:
	_of_height(fig, 0.0)
	var skin := _underside(fig)
	var soles := _soles(fig)
	var off := {"seat": [], "floor": [], "in it": [], "way": [], "thighs": [], "hands": [], "jumps": []}
	var most := {"seat": 0.0, "floor": 0.0, "thighs": 0.0, "hands": 0.0}
	for purpose: String in FOR:
		var own := _on_seat(fig, S, ids[CAME], purpose, skin, soles)
		for cm: int in SEATS:
			var r := own if cm == CAME else _on_seat(fig, S, ids[cm], purpose, skin, soles)
			var by := "%s on %d cm" % [KSeats.clip_for(purpose), cm]
			for u: float in r["under"]:
				most["seat"] = maxf(most["seat"], absf(u))
				if absf(u) > IN_IT:
					off["seat"].append("%s %+.1f" % [by, u])
			for s: float in r["soles"] + r["stood"]:
				if cm <= REACH:
					most["floor"] = maxf(most["floor"], absf(s))
				if s < -SOLE or (cm <= REACH and s > SOLE):
					off["in it" if s < 0.0 else "floor"].append("%s %+.1f" % [by, s])
			if r["way"][0] > DEEP_IN or (cm <= REACH and r["way"][1] > DEEP_IN):
				off["way"].append("%s %.1f in the floor, %.1f over it" % [by, r["way"][0], r["way"][1]])
			if r["way"][2] > maxf(own["way"][2] * LURCH, own["way"][2] + TWITCH):
				off["jumps"].append("%s %.1f cm in a frame" % [by, r["way"][2]])
			for i in (r["slopes"] as Array).size():
				var further: float = r["slopes"][i] - maxf(own["slopes"][i], KCharFigure.SLOPES)
				most["thighs"] = maxf(most["thighs"], further)
				if further > STEEPER:
					off["thighs"].append("%s by %.0f degrees" % [by, further])
				if FOR[purpose][i % 2]:
					var from: float = r["palms"][i] - minf(own["palms"][i], KCharTread.LIES_ON[0] * 100.0)
					most["hands"] = minf(most["hands"], from)
					if from < -HAND or r["palms"][i] > own["palms"][i] + HAND:
						off["hands"].append("%s %.1f from it, %.1f on %d" % [by, r["palms"][i], own["palms"][i], CAME])
	ok("%s on a seat of %d to %d cm: sits on it, neither in it nor over it" % [who, SEATS[0], SEATS[-1]], off["seat"].is_empty(), _list(off["seat"], "%.1f cm at the most" % most["seat"]))
	ok("... both feet on the floor where they reach it, up to %d cm" % REACH, off["floor"].is_empty(), _list(off["floor"], "%.1f cm off it at the most" % most["floor"]))
	ok("... and none in it", off["in it"].is_empty(), _list(off["in it"], ""))
	ok("... nor on the way down and up", off["way"].is_empty(), _list(off["way"], ""))
	ok("... which is no more of a jump than on %d cm" % CAME, off["jumps"].is_empty(), _list(off["jumps"], ""))
	ok("... the thighs no further down into the seat's edge", off["thighs"].is_empty(), _list(off["thighs"], "%.1f degrees at the most" % most["thighs"]))
	ok("... a hand that lies on a leg on it still", off["hands"].is_empty(), _list(off["hands"], "%.1f cm nearer at the most" % -most["hands"]))
	for h: float in [-1.0, 1.0]:
		_of_height(fig, h)
		skin = _underside(fig)
		soles = _soles(fig)
		var amiss := []
		for cm: int in [36, 40, 56]:
			var r := _on_seat(fig, S, ids[cm], "relax", skin, soles)
			for i in MOMENTS.size():
				if absf(r["under"][i]) > IN_IT + SEAT:
					amiss.append("%+.1f from the seat of %d cm" % [r["under"][i], cm])
				for s: float in r["soles"].slice(i * 2, i * 2 + 2):
					if s < -SOLE or (s > SOLE and (h > 0.0 or cm < CAME)):
						amiss.append("a sole at %+.1f on %d cm" % [s, cm])
			if r["way"][0] > DEEP_IN:
				amiss.append("a sole %.1f in the floor on the way to %d cm" % [r["way"][0], cm])
		ok("%s, height %+.1f: so too" % [who, h], amiss.is_empty(), _list(amiss, ""))


# down onto a cushion and up from it again
func _cushions(who: String, fig: KCharFigure, S: KSeats, ids: Dictionary) -> void:
	_of_height(fig, 0.0)
	var soles := _soles(fig)
	var off := []
	for cm: int in LOW:
		fig.seat_h = NAN
		_into(fig, "idle_4")
		var hips := []
		var deep := 0.0
		for i in int(2.0 / FRAME):
			_put(fig, S.frame(ids[cm], "relax", i * FRAME))
			fig._process(FRAME)
			hips.append(_hips_at(fig))
			deep = maxf(deep, -minf(_lows(fig, soles)[0], _lows(fig, soles)[1]))
		var into: float = hips[-1] - hips.min()
		if into > INTO:
			off.append("%.0f cm into that of %d cm" % [into, cm])
		var t := 0.0
		var over := 0.0
		var top := 0.0
		var sinks := 0.0
		while not S.rise(ids[cm], "relax", t)["done"]:
			_put(fig, S.rise(ids[cm], "relax", t))
			fig._process(FRAME)
			var low := minf(_lows(fig, soles)[0], _lows(fig, soles)[1])
			deep = maxf(deep, -low)
			if t > KSeats.LOW_SWAP_S:
				over = maxf(over, low)
			top = maxf(top, _hips_at(fig))
			sinks = maxf(sinks, top - _hips_at(fig))
			t += FRAME
		if over > SOLE or sinks > BACK:
			off.append("up from %d cm its feet %.0f cm over the floor, the hips %.0f down again" % [cm, over, sinks])
		if deep > DEEP_IN:
			off.append("a sole %.1f in the floor by that of %d cm" % [deep, cm])
	ok("%s sits down on a cushion of %s cm, not into it, and gets up with both feet on the floor" % [who, " or ".join(LOW)], off.is_empty(), _list(off, ""))


# how its clothes lie, cm: [how far a strip of them comes out under the middle of a thigh (along the far three quarters of it, where none begins), how far one's
# end is out past the knees]; [] with none. `straight`: as if they were left to hang straight down
func _hangs(fig: KCharFigure, straight := false) -> Array:
	var sk := fig.skeleton
	var at := func(b: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(b)).origin
	var flat := func(v: Vector3) -> Vector2: return Vector2(v.x, v.z)
	var hip: Vector2 = flat.call(at.call("Hips"))
	var thighs := [[(at.call("LeftUpLeg") as Vector3).lerp(at.call("LeftLeg"), 0.25), at.call("LeftLeg")], [(at.call("RightUpLeg") as Vector3).lerp(at.call("RightLeg"), 0.25), at.call("RightLeg")]]
	var knee := maxf(hip.distance_to(flat.call(thighs[0][1])), hip.distance_to(flat.call(thighs[1][1])))
	var out := []
	for key: String in fig._cloth:
		for ch: Dictionary in (fig._cloth[key]["chains"] if fig._cloth[key]["on"] else []):
			if not sk.get_bone_name(ch["parent"]) in ["Hips", "Spine"]:
				continue
			var bones: Array = ch["bones"]
			var keep := bones.map(func(b: int) -> Quaternion: return sk.get_bone_pose_rotation(b))
			var turns: Variant = ch["turns"].duplicate() if ch.has("turns") else null
			if straight:
				fig._chain_rest(ch)
			var strip := bones.map(func(b: int) -> Vector3: return sk.get_bone_global_pose(b).origin)
			strip.append(sk.get_bone_global_pose(bones[-1]) * ((ch["p"][-1] as Vector3) - (ch["p"][-2] as Vector3)))
			if straight:
				for k in bones.size():
					sk.set_bone_pose_rotation(bones[k], keep[k])
				if turns != null:
					ch["turns"] = turns
					ch["bent"] = true
			if out.is_empty():
				out = [0.0, 0.0]
			out[1] = maxf(out[1], (hip.distance_to(flat.call(strip[-1])) - knee) * 100.0)
			for t: Array in thighs:
				var way: Vector2 = flat.call(t[1]) - flat.call(t[0])
				for k in strip.size() - 1:
					for q in 5:
						var p: Vector3 = (strip[k] as Vector3).lerp(strip[k + 1], q / 4.0)
						var along: float = (flat.call(p) - flat.call(t[0])).dot(way) / way.length_squared()
						var on: Vector3 = (t[0] as Vector3).lerp(t[1], along)
						if along > 0.0 and along < 1.0 and (flat.call(p) as Vector2).distance_to(flat.call(on)) < 0.05:
							out[0] = maxf(out[0], (on.y - p.y) * 100.0)
	return out


# as a crowd has it. Further off the legs are brought to the floor once and then held, and what it wears follows them there: not as they were on the seat before
func _in_a_crowd(who: String, body: String) -> void:
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_" + body)
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(fig)
	var rec := KChar.blank(fig.kit)
	rec["armour"]["torso"] = WEARS[body]
	fig.apply(rec)
	var soles := _soles(fig)
	var off := []
	var hangs := {}
	for near: bool in [true, false]:
		for go: Array in [["ual_sit", CAME], ["ual_sit", 40], ["ual_sit", REACH], ["walk", 0], ["ual_sit", REACH], ["walk", 0], ["ual_sit", 36], ["ual_sit_talk", 36]]:
			fig.seat_h = NAN if go[1] == 0 else go[1] * 0.01
			fig.play(go[0])
			for i in 40:
				KCharFigure.crowd_rounds += 1          # (as a crowd's step does: no waiting for its turn within one frame)
				fig.step_crowd_lod(FRAME, near)
			if go[1] == 0:
				continue
			var lows := _lows(fig, soles)
			var worst: float = maxf(absf(lows[0]), absf(lows[1]))
			if worst > (SOLE if near else SEEN[1][2]):
				off.append("%s%s on %d cm %.1f" % ["" if near else "further off, ", go[0], go[1], worst])
			hangs["%d cm%s" % [go[1], "" if near else ", further off"]] = _hangs(fig)
	var down := _hangs(fig, true)
	fig.queue_free()
	ok("%s in a crowd goes from seat to seat, both feet on the floor" % who, off.is_empty(), _list(off, ""))
	if down.is_empty():
		print("     %s: %s is not in this checkout" % [who, WEARS[body]])
		return
	for what: Array in [["lies on its thighs, or falls beside them", 0, LIES, "%.0f cm under the middle of one"], ["falls again at the knee", 1, PAST, "%.0f cm out past it"]]:
		var bad := hangs.keys().filter(func(on: String) -> bool: return hangs[on][what[1]] > what[2])
		ok("... and what it wears %s" % what[0], bad.is_empty(), _list(bad.map(func(on: String) -> String: return ("on %s " % on) + what[3] % hangs[on][what[1]]),
			what[3] % hangs.values().map(func(h: Array) -> float: return h[what[1]]).max() + " at the most"))
	ok("negative: left to hang straight down, it would not lie on them", down[0] > 2.0 * LIES, "%.0f cm under the middle of one" % down[0])


# a town's own people, a man and a woman (KratorSimCrowd.step_external_pool), told where to be as es_sim_layer.gd tells them
func _town(S: KSeats, ids: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	crowd.external_sim_driven = true
	crowd.cloth_hero_dist = 0.0
	crowd.far_mesh_dist = 40.0
	crowd.far_share_dist = 45.0
	crowd.far_build_ms = 60000.0
	var specs: Array[Dictionary] = []
	for body: String in ["mpfb_male", "mpfb_female"]:
		specs.append({"id": body, "people": "dasri", "tier": "town", "body": body, "seed": 4100 + specs.size(), "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	var tell := func(secs: float, from: float, purpose := "", id := "", up := false) -> float:       # (and by how much the hips turn back on their way, cm)
		cam.position = Vector3(0.0, 1.6, from)
		var t := 0.0
		var back := 0.0
		var got := [INF, INF]
		while t < secs:
			for e: Dictionary in crowd.npcs:
				e["moving"] = false
				e["exact_y"] = true
				e.erase("seat_h")
				e["world_pos"] = Vector3.ZERO
				e["idle_clip"] = "idle"
				if id != "":
					var fr: Dictionary = S.rise(id, purpose, t) if up else S.frame(id, purpose, t)
					e["world_pos"] = fr["pos"]
					e["yaw"] = fr["yaw"]
					e["seat_h"] = fr["seat_h"]
					e["idle_clip"] = fr["clip"]
			crowd.step_external_pool(FRAME, cam.position, {0: "a", 1: "b"})
			for i in (2 if t > 0.3 else 0):        # (whatever stance it goes from)
				var hips := _hips_at(crowd.npcs[i]["fig"]) * (-1.0 if up else 1.0)
				back = maxf(back, hips - got[i])
				got[i] = minf(got[i], hips)
			t += FRAME
		return back
	for seen: Array in SEEN:
		var off := []
		var after := []
		var backs := []
		var shared := 0
		for cm: int in [36, 42, 52]:
			for purpose: String in ["relax", "eat"]:
				var back: float = tell.call(3.0, seen[0], purpose, ids[cm])
				for e: Dictionary in crowd.npcs:
					var fig: KCharFigure = e["fig"]
					var by := "%s, %s on %d cm:" % ["he" if e["body"] == "mpfb_male" else "she", KSeats.clip_for(purpose), cm]
					var pose: Dictionary = e["far_pose_ref"] if str(e.get("far_pose_key", "")) != "" else {}
					var hips := _hips_at(fig)
					if not pose.is_empty():
						shared += 1
						hips = ((pose["sk"] as Skeleton3D).get_bone_global_pose(pose["hips"]).origin.y * fig.size + (e["actor"] as Node3D).position.y) * 100.0
					if absf(hips - cm - KSeats.HIP_OVER * 100.0) > SEAT:
						off.append("%s the hips %+.1f over it" % [by, hips - cm])
					var lows := _lows(fig, _soles(fig))
					if pose.is_empty() and maxf(absf(lows[0]), absf(lows[1])) > seen[2]:
						off.append("%s soles at %.1f and %.1f" % [by, lows[0], lows[1]])
				back = maxf(back, tell.call(KSeats.UP_S + KSeats.SWAP_S * 0.5, seen[0], purpose, ids[cm], true))
				if back > BACK and seen[2] < INF:
					backs.append("%.0f cm on a seat of %d" % [back, cm])
				tell.call(0.6, seen[0])
				for e: Dictionary in crowd.npcs:
					if not is_nan((e["fig"] as KCharFigure).seat_h) or absf((e["actor"] as Node3D).position.y) > 0.001:
						after.append("after %d cm %.3f m up" % [cm, (e["actor"] as Node3D).position.y])
		ok("a town's man and woman seen from %.0f m, %s: on the seat, the feet on the floor" % [seen[0], seen[1]], off.is_empty(), _list(off, "%d of them on a pose they share" % shared if shared > 0 else ""))
		ok("... they sit down and get up in one go", backs.is_empty(), _list(backs, ""))
		ok("... and who stands there after them stands on the floor", after.is_empty(), _list(after, ""))
	ok("... far off on poses they share", crowd._far_poses.size() > 0)
	crowd.queue_free()
	cam.queue_free()


func _run() -> void:
	await process_frame
	var S := KSeats.new()
	var ids := {}
	for cm: int in SEATS + LOW + [42, 30]:
		S.add_piece("stool", Vector3.ZERO, 0.0, Vector3(0.5, cm * 0.01, 0.5), "", cm * 0.01)
		ids[cm] = S.seats[-1]["id"]
	var low := S.frame(ids[30], "relax", 9.0)
	ok("cross-legged on a cushion of 30 cm all of the figure is up on it", low["clip"] == KSeats.CROSS_CLIP and is_nan(low["seat_h"])
		and absf((low["pos"] as Vector3).y - 0.30) < 0.001, "its origin %.2f m up" % (low["pos"] as Vector3).y)
	var asked := OS.get_cmdline_user_args()
	for body: String in ["male", "female"]:
		if not asked.is_empty() and not body in asked:
			continue
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, body]):
			print("     %s: the body's pieces are not in this checkout" % body)
			continue
		walked += 1
		var fig := KCharFigure.new()
		fig.load_body(DIR, "mpfb_" + body)
		fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
		root.add_child(fig)
		var who := "a man" if body == "male" else "a woman"
		_seats(who, fig, S, ids)
		_cushions(who, fig, S, ids)
		fig.queue_free()
		_in_a_crowd(who, body)
	if walked == 2:
		_town(S, ids)
	ok("a body was there to sit", walked > 0)
	print("seat_heights_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
