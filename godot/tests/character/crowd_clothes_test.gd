extends SceneTree
## The clothes of a crowd's people past its near pose (KCharFigure._follow_legs, _chains_hang), headless:
##   python tools/harness.py lock --desc "crowd clothes" --lane auto --stall 60 -- <godot> --headless --path godot -s res://tests/character/crowd_clothes_test.gd
## Twelve people in coats, trousers and boots, stepped as the figures of a crowd none of whom gets the near pose
## (near_ik_max 0). Standing, their coats hang straight down from the waist; sat down, their garments are told where the
## legs now are, the coat lies over the lap and falls again at the knee; on one knee it lies over the other leg's thigh; up and
## down in a field no strip of it jumps from one place to another, nor a runner's in the near pose; asleep, it lies along the
## body; walking, no more
## than TOLD_A_ROUND of them are told in a frame, and whoever waits has boots and trousers left to the joints, not drawn in
## to where the legs were; further off they are told less often (TOLD_GAP), and not all posed in the same frame; drawn as
## the far mesh, they are told nothing. A hand that takes something up (hold) leaves the coat
## hanging as it did, and stepped in full again it hangs as those of people who never left the full step. What was wrong
## before is worked out from the same figures as each measure's negative.
## SKIP where the character pieces are not in this checkout (git-ignored), and the coats' part where none has cloth chains.
const SETS := [["beast_riders", "peasant"], ["beast_riders", "trade"], ["beast_riders", "noble"], ["dasri", "peasant"], ["dasri", "town"], ["dasri", "aquifer_warden"]]
const TOLD_OK := 0.05                   # metres a leg may be from where the garments were told it is (TOLD_M, and a joint's sway)
const DOWN_OK := 3.0                    # degrees more than it is cut to flare a coat's strip may hang from straight down

var crowd: Node3D
var npcs: Array
var figs: Array[KCharFigure] = []
var coats := []                         # [figure, chain] of every strip that hangs from the hips or the waist
var x := 0.0
var away := 9.0                         # how far off the camera is, metres
var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func people(n: int, full: bool) -> Node3D:
	var c := KratorSimCrowd.new()
	c.set("external_sim_driven", true)
	c.set("cloth_hero_dist", 1000.0 if full else 0.0)
	c.set("near_ik_max", 0)
	var specs: Array[Dictionary] = []
	for i in n:
		var s: Array = SETS[i / 2]
		specs.append({"id": "%s%d" % ["f" if full else "c", i], "people": s[0], "tier": s[1], "body": "mpfb_male" if i % 2 == 0 else "mpfb_female", "seed": 9000 + i * 71,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3(i * 1.2, 0, 0), 5.0)]}})
	c.set("spawn_specs", specs)
	root.add_child(c)
	return c


## the crowd (or `who`) stepped `frames` frames, its first `n` in `clip`, going `speed` m/s along +x. `each`: called after
## every frame
func step(clip: String, frames: int, speed := 0.0, n := 99, each := Callable(), who := [crowd]) -> void:
	for k in frames:
		x += speed / 60.0
		for c: Node3D in who:
			var all: Array = c.get("npcs")
			var slots := {}
			for i in mini(n, all.size()):
				var e: Dictionary = all[i]
				e["world_pos"] = Vector3(x + i * 1.2, 0, 0)
				e["yaw"] = PI * 0.5
				e["moving"] = false
				e["idle_clip"] = clip
				e["exact_y"] = true
				slots[i] = "c%d" % i
			c.call("step_external_pool", 1.0 / 60.0, Vector3(x + 6.6, 1.5, away), slots)
		if each.is_valid():
			each.call()


func told(fig: KCharFigure) -> Array:
	return (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcA")


func legs(fig: KCharFigure) -> PackedVector3Array:
	var out := PackedVector3Array()
	for n: String in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]:
		out.append(fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(n)).origin)
	return out


## the furthest a thigh or a shin is from `at` (what the garments were told), metres
func off(fig: KCharFigure, at: Array) -> float:
	var d := 0.0
	var now := legs(fig)
	for i in 4:
		var t: Vector4 = at[i]
		d = maxf(d, now[i].distance_to(Vector3(t.x, t.y, t.z)) * fig.size)
	return d


func worst_off() -> float:
	var d := 0.0
	for fig in figs:
		d = maxf(d, off(fig, told(fig)))
	return d


## a strip's points as it now hangs: its joints and its end, in the skeleton's space
func strip(fig: KCharFigure, ch: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var bones: Array = ch["bones"]
	var P: Array = ch["p"]
	for b: int in bones:
		out.append(fig.skeleton.get_bone_global_pose(b).origin)
	out.append(fig.skeleton.get_bone_global_pose(bones[bones.size() - 1]) * ((P[P.size() - 1] as Vector3) - (P[P.size() - 2] as Vector3)))
	return out


func from_down(way: Vector3) -> float:
	return rad_to_deg(way.angle_to(Vector3.DOWN))


## how much further from straight down than it is cut to flare a strip hangs, degrees: the most
func flare() -> float:
	var most := 0.0
	for c: Array in coats:
		var s := strip(c[0], c[1])
		most = maxf(most, from_down(s[s.size() - 1] - s[0]) - from_down(c[1]["made"][0]))
	return most


## how far a strip's joints are from where the garment was made to have them, metres: the most
func unmade() -> float:
	var d := 0.0
	for c: Array in coats:
		var P: Array = c[1]["p"]
		for k in range(1, (c[1]["bones"] as Array).size()):
			d = maxf(d, (c[0] as KCharFigure).skeleton.get_bone_pose_position(c[1]["bones"][k]).distance_to((P[k] as Vector3) - (P[k - 1] as Vector3)))
	return d


## how far a strip comes out below a raised thigh it has gone through (metres under the bone, within a hand's half of it;
## along the thigh's far three quarters, where no strip begins): 0 where it lies over the thigh or falls beside it. (Cloth in
## the flesh is the shader's to lift onto it: kc_push)
func through(fig: KCharFigure, s: PackedVector3Array) -> float:
	var deep := 0.0
	var lg := legs(fig)
	for side in 2:
		var a := lg[side].lerp(lg[side + 2], 0.25)
		var b := lg[side + 2]
		var ab := Vector2(b.x - a.x, b.z - a.z)
		if (lg[side + 2] - lg[side]).normalized().y < -0.5:
			continue
		for k in s.size() - 1:
			for q in 5:
				var p := s[k].lerp(s[k + 1], q / 4.0)
				var t := Vector2(p.x - a.x, p.z - a.z).dot(ab) / ab.length_squared()
				if t > 0.0 and t < 1.0:
					var c := a.lerp(b, t)
					if Vector2(p.x - c.x, p.z - c.z).length() < 0.05:
						deep = maxf(deep, c.y - p.y)
	return deep


## and how far it would, left to hang straight down
func straight(fig: KCharFigure, ch: Dictionary) -> float:
	var keep := []
	for b: int in ch["bones"]:
		keep.append(fig.skeleton.get_bone_pose_rotation(b))
	var turns: PackedFloat32Array = (ch["turns"] as PackedFloat32Array).duplicate()
	fig._chain_rest(ch)
	var deep := through(fig, strip(fig, ch))
	for k in keep.size():
		fig.skeleton.set_bone_pose_rotation(ch["bones"][k], keep[k])
	ch["turns"] = turns
	ch["bent"] = true
	return deep


func squeezes(fig: KCharFigure) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	for pm: ShaderMaterial in fig._push_mats:
		var v: Variant = pm.get_shader_parameter("kcS")
		if v != null and float(v) > 0.0:
			out.append(float(v))
	return out


func _run() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		quit(0)
		return
	crowd = people(12, false)
	await process_frame
	crowd.call("flush_spawns")
	npcs = crowd.get("npcs")
	step("idle", 60)
	for e: Dictionary in npcs:
		var fig := e.get("fig") as KCharFigure
		if fig == null or fig._push_mats.is_empty():
			continue
		figs.append(fig)
		for key in fig._cloth:
			if fig._cloth[key]["on"]:
				for ch: Dictionary in fig._cloth[key]["chains"]:
					if fig.skeleton.get_bone_name(ch["parent"]) in ["Hips", "Spine"]:
						coats.append([fig, ch])
	if figs.size() < 12:
		print("SKIP  only %d of 12 people have their clothes in this checkout" % figs.size())
		quit(0)
		return
	if coats.is_empty():
		print("SKIP  nobody's coat has cloth chains here: the coats' part is not checked")
	_standing()
	_taking_up()
	_seated()
	_one_knee()
	_in_a_field()
	_asleep()
	_walking()
	_further()
	_no_cloth()
	_far_mesh()
	_full_again()
	print("crowd_clothes_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)


func _standing() -> void:
	ok("standing, their garments are told the legs where they are (%.3f m off at most)" % worst_off(), worst_off() < TOLD_OK)
	if coats.is_empty():
		return
	var lean := 0.0
	for c: Array in coats:
		# as it hung before: in the shape the body's own posture gives it, held to a waist without that posture
		var R: Array = c[1]["r"]
		var M: Transform3D = (c[0] as KCharFigure).skeleton.get_bone_global_pose(c[1]["parent"]) * (c[1]["pbind"] as Transform3D)
		lean = maxf(lean, from_down(M.basis * ((R[R.size() - 1] as Vector3) - (R[0] as Vector3))) - from_down(c[1]["made"][0]))
	ok("and every strip of their coats hangs down as it is cut (%d strips, %.1f degrees more at most)" % [coats.size(), flare()], flare() < DOWN_OK)
	ok("negative: in the body's posture, which only the full step gives it, one stands %.0f degrees out" % lean, lean > 20.0)


## the figure takes something up, or puts it down: that sets it in a still pose for the moment, the coat as the full step's
func _taking_up() -> void:
	if coats.is_empty():
		return
	crowd.set("cloth_hero_dist", 1000.0)          # (near once: the full step has set the coats for the body's posture)
	step("idle", 2)
	crowd.set("cloth_hero_dist", 0.0)
	step("idle", 20)
	for fig in figs:
		fig.hold({})
	var was := unmade()
	step("idle", 20)
	ok("a hand takes something up, and the coats hang on as they did (%.1f degrees more, %.3f m off at most)" % [flare(), unmade()], flare() < DOWN_OK and unmade() < 0.001)
	ok("negative: that set one's joints %.2f m from where a crowd's belong" % was, was > 0.02)


func _seated() -> void:
	var stood := []
	for fig in figs:
		stood.append(told(fig).duplicate())
	step("sit", 100)
	ok("sat down, their garments are told the legs where they are now (%.3f m off at most)" % worst_off(), worst_off() < TOLD_OK)
	var least := INF
	for i in figs.size():
		least = minf(least, off(figs[i], stood[i]))
	ok("negative: where they were told standing is %.2f m off and more" % least, least > 0.3)
	if coats.is_empty():
		return
	var deep := 0.0
	var hung := 0.0
	var past := 0.0
	var board := 0.0
	for c: Array in coats:
		var fig: KCharFigure = c[0]
		var s := strip(fig, c[1])
		deep = maxf(deep, through(fig, s))
		# how far its hem is out past the knees, level, and how far it would be held out level all its length
		var hip := fig.skeleton.get_bone_global_pose(fig._hips).origin
		var lg := legs(fig)
		var knee := 0.0
		for k in [2, 3]:
			knee = maxf(knee, Vector2(lg[k].x - hip.x, lg[k].z - hip.z).length())
		var end := s[s.size() - 1]
		past = maxf(past, Vector2(end.x - hip.x, end.z - hip.z).length() - knee)
		board = maxf(board, Vector2(s[0].x - hip.x, s[0].z - hip.z).length() + float(c[1]["made"][1]) - knee)
		hung = maxf(hung, straight(fig, c[1]))
	ok("their coats lie over the thighs or fall beside them (%.3f m through one at most)" % deep, deep < 0.09)
	ok("negative: left to hang straight down they come out %.2f m below them" % hung, hung > 0.2)
	ok("and fall again at the knee: no hem more than %.2f m out past it" % past, past < 0.3)
	ok("negative: held out all its length one would be %.2f m past it" % board, board > 0.5)


## one knee down and the other up, and at work: behind, the coat falls straight as far as the shin that lies under it, and
## hung so all round it let the other leg's thigh out through its front
func _one_knee() -> void:
	if coats.is_empty():
		return
	var most := [0.0, 0.0]
	step("ual_repair", 60)
	step("ual_repair", 150, 0.0, 99, func() -> void:
		for c: Array in coats:
			most[0] = maxf(most[0], through(c[0], strip(c[0], c[1]))))
	for c: Array in coats:
		most[1] = maxf(most[1], straight(c[0], c[1]))
	ok("on one knee, at work, their coats lie over the other thigh (%.3f m through one at most)" % most[0], most[0] < 0.09)
	ok("negative: left to hang straight down they come out %.2f m below it" % most[1], most[1] > 0.2)


## how far a strip's end goes in a frame past what its top does, metres: the most over `frames` of `clip`. `at_once`: with
## every strip hung straight where it belongs, not on its way there. `legs_only`: hung again when a leg has moved, however far
## the waist has turned
func jump(clip: String, frames: int, at_once: bool, speed := 0.0, legs_only := false) -> float:
	var most := [0.0]
	var was := {}
	step(clip, 45, speed)
	step(clip, frames, speed, 99, func() -> void:
		for i in coats.size():
			var s := strip(coats[i][0], coats[i][1])
			var end := s[s.size() - 1]
			if was.has(i):
				most[0] = maxf(most[0], end.distance_to(was[i][1]) - s[0].distance_to(was[i][0]))
			was[i] = [s[0], end]
			if at_once:
				(coats[i][0] as KCharFigure)._chain_since = INF
		for fig in (figs if legs_only else []):
			if not fig._told.is_empty():
				var way := fig._waist_way()
				fig._told[8] = way[0]
				fig._told[9] = way[1])
	return most[0]


## up and down in a field, a thigh half raised and hanging by turns; or on one knee and turning at the waist, the legs still:
## their coats go from one place to the next, no jumps
func _in_a_field() -> void:
	if coats.is_empty():
		return
	step("idle", 60)
	for at: Array in [["ual_harvest", "harvesting"], ["ual_repair", "mending"], ["ual_push", "pushing"]]:
		var d := jump(at[0], 300, false)
		step("idle", 60)
		ok("%s, no strip's end goes more than %.2f m in a frame" % [at[1], d], d < 0.2)
	var at_once := jump("ual_push", 300, true)
	step("idle", 60)
	ok("negative: hung at once where it belongs one goes %.2f m, pushing" % at_once, at_once > 0.3)
	var late := jump("ual_repair", 300, false, 0.0, true)
	ok("negative: hung again only when a leg has moved one goes %.2f m, mending" % late, late > 0.3)
	# and in the near pose, where it is also kept clear of the shin a runner kicks up behind (hung every other frame there,
	# CHAIN_HZ: two frames' way at a time)
	crowd.set("near_ik_max", -1)
	var d := jump("run", 150, false, 3.0)
	at_once = jump("run", 150, true, 3.0)
	crowd.set("near_ik_max", 0)
	step("idle", 60)
	ok("running near the camera, no strip's end goes more than %.2f m in one" % d, d < 0.3)
	ok("negative: hung at once one goes %.2f m" % at_once, at_once > 0.4)


func _asleep() -> void:
	if coats.is_empty():
		return
	step("sleep", 100)
	var most := 0.0
	var down := 180.0
	for c: Array in coats:
		var fig: KCharFigure = c[0]
		var lg := legs(fig)
		var along := (lg[2] + lg[3]) - (lg[0] + lg[1])
		var s := strip(fig, c[1])
		most = maxf(most, rad_to_deg((s[s.size() - 1] - s[0]).angle_to(along)))
		down = minf(down, rad_to_deg(Vector3.DOWN.angle_to(along)))
	ok("asleep, their coats lie along their legs (%.0f degrees off at most)" % most, most < 35.0)
	ok("negative: straight down is %.0f degrees off and more" % down, down > 60.0)


func _walking() -> void:
	var most := [0, 0.0, 0, 0]                    # told in a frame; a leg off, of those not waiting; who waits; how long
	var watch := func() -> void:
		most[0] = maxi(most[0], KCharFigure._told_n)
		for fig in figs:
			most[3] = maxi(most[3], fig._told_ask)
			if fig._slack:
				most[2] += 1
			else:
				most[1] = maxf(most[1], off(fig, told(fig)))
	step("walk", 90, 1.3, 99, watch)
	ok("of twelve walkers no more than %d are told in a frame (%d)" % [KCharFigure.TOLD_A_ROUND, most[0]], most[0] <= KCharFigure.TOLD_A_ROUND and most[0] > 0)
	ok("and none waits for its turn more than three (%d)" % most[3], most[3] <= 3)
	ok("whoever waits has boots and trousers left to the joints (%d times), nobody else's legs are off (%.3f m)" % [most[2], most[1]], most[2] > 0 and most[1] < TOLD_OK)
	var wide := 0
	var close := 0
	for fig in figs:
		for v in squeezes(fig):
			if v > KCharFigure.SLACK * 0.5:
				wide += 1
			else:
				close += 1
	step("idle", 80)
	var left := 0
	var n := 0
	for fig in figs:
		for v in squeezes(fig):
			n += 1
			if v > KCharFigure.SLACK * 0.5:
				left += 1
	ok("stopped, they are all drawn in to the legs again (%d pieces; %d were not, walking)" % [n, wide], left == 0 and wide > 0 and n == wide + close)
	ok("which are where they were told (%.3f m off at most)" % worst_off(), worst_off() < TOLD_OK)
	# few enough to be told every frame: nobody waits
	var some := [0.0, 0]
	step("walk", 60, 1.3, 6, func() -> void:
		for i in 6:
			some[0] = maxf(some[0], off(figs[i], told(figs[i])))
			some[1] += 1 if figs[i]._slack else 0)
	ok("six walkers are told every frame (%.3f m off at most) and none waits" % some[0], some[0] < TOLD_OK and some[1] == 0)


func _further() -> void:
	for d: float in [25.0, 45.0]:
		away = d
		step("idle", 40)
		step("walk", 30, 1.3)
		var n := [0, 0, 0]                        # told; posed, and the most in one frame
		var was := figs.map(func(f: KCharFigure) -> float: return f._pose_fade)
		step("walk", 120, 1.3, 99, func() -> void:
			if KCharFigure._told_round == KCharFigure.crowd_rounds + Engine.get_process_frames():
				n[0] += KCharFigure._told_n
			var posed := 0
			for i in figs.size():
				posed += 1 if figs[i]._pose_fade != was[i] else 0
				was[i] = figs[i]._pose_fade
			n[1] += posed
			n[2] = maxi(n[2], posed))
		var told_s: float = n[0] / 2.0 / figs.size()
		var posed_s: float = n[1] / 2.0 / figs.size()
		if d < 38.0:
			ok("%d m off a walker's garments are told %.0f times a second, of %.0f poses" % [int(d), told_s, posed_s], told_s > 10.0 and told_s < 25.0 and posed_s > 55.0)
		else:
			ok("%d m off %.1f times a second, of %.0f poses" % [int(d), told_s, posed_s], told_s > 1.0 and told_s < 2.6 and posed_s > 8.0)
			ok("and they are not all posed in the same frame (%d of %d at most)" % [n[2], figs.size()], n[2] <= figs.size() / 2)
	step("sit", 180)
	var slack := 0
	for fig in figs:
		slack += 1 if fig._slack else 0
	ok("sat down there, they are told where their legs came to rest (%.3f m off at most), and their boots drawn in" % worst_off(), worst_off() < 2.0 * TOLD_OK and slack == 0)
	away = 9.0


## someone whose clothes have no cloth joints comes to rest like anyone else (never told to hang a coat, they were told
## every step)
func _no_cloth() -> void:
	var fig := figs[0]
	var cloth: Dictionary = fig._cloth
	fig._cloth = {}
	fig._chain_fresh = true                       # (as a new outfit leaves it)
	step("idle", 40)
	var n := [0]
	step("idle", 60, 0.0, 99, func() -> void: n[0] += 1 if fig._told_age == 0.0 else 0)
	ok("with no cloth joints to hang, someone standing is told %d times in 60 steps" % n[0], n[0] < 20)
	fig._cloth = cloth
	fig._chain_fresh = true
	step("idle", 40)


func _far_mesh() -> void:
	var fig := figs[0]
	step("idle", 40)
	fig.far_drawn = true
	step("sit", 1)                              # (a clip's first step is told to everyone)
	var was: Array = told(fig)
	var turn := Quaternion()
	for c: Array in coats:
		if c[0] == fig:
			turn = fig.skeleton.get_bone_pose_rotation(c[1]["bones"][0])
			break
	step("sit", 100)
	ok("drawn as the far mesh a figure's own garments are told nothing (its legs have gone %.2f m)" % off(fig, was), told(fig) == was and off(fig, was) > 0.2)
	for c: Array in coats:
		if c[0] == fig:
			ok("nor is its coat hung (the far mesh has it on the legs: far_mesh_test.gd)", turn.is_equal_approx(fig.skeleton.get_bone_pose_rotation(c[1]["bones"][0])))
			break
	fig.far_drawn = false
	step("sit", 2)
	ok("and near again it is told at once (%.3f m off)" % off(fig, told(fig)), off(fig, told(fig)) < TOLD_OK)


## the strips of the first `n` against those of the same people in `full`, the furthest apart, metres
func apart(full: Node3D, n: int) -> float:
	var d := 0.0
	for i in n:
		var a := figs[i]
		var b := ((full.get("npcs") as Array)[i] as Dictionary)["fig"] as KCharFigure
		for key in a._cloth:
			if not a._cloth[key]["on"] or not b._cloth.has(key):
				continue
			for q in (a._cloth[key]["chains"] as Array).size():
				var sa := strip(a, a._cloth[key]["chains"][q])
				var sb := strip(b, b._cloth[key]["chains"][q])
				for k in sa.size():
					d = maxf(d, sa[k].distance_to(sb[k]))
	return d


func _full_again() -> void:
	if coats.is_empty():
		return
	const N := 3
	var full := people(N, true)
	full.call("flush_spawns")
	step("walk", 40, 1.3, N, Callable(), [crowd, full])
	var walking := apart(full, N)
	crowd.set("cloth_hero_dist", 1000.0)
	step("idle", 90, 0.0, N, Callable(), [crowd, full])
	var d := apart(full, N)
	ok("stepped in full again, their coats hang as those of people who never left it (%.3f m apart at most; %.2f m as a crowd's)" % [d, walking], d < 0.03 and walking > d)
	var slack := 0
	for fig in figs.slice(0, N):
		slack += 1 if fig._slack else 0
	ok("and nobody's boots are left undrawn", slack == 0)
	# a still pose, from the crowd's step and from the full one
	crowd.set("cloth_hero_dist", 0.0)
	step("walk", 20, 1.3, N, Callable(), [crowd, full])
	for i in N:
		figs[i].rest_pose()
		(((full.get("npcs") as Array)[i] as Dictionary)["fig"] as KCharFigure).rest_pose()
	d = apart(full, N)
	ok("and in a still pose the same (%.3f m apart at most)" % d, d < 0.005)
	full.queue_free()
