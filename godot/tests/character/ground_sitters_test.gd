extends "res://tests/character/seat_heights_test.gd"
# Someone who sits on the ground, the legs crossed, where there is no seat: at Skyroost's suppers, in a camp, in a cage, over Skywatch's books
# (character/kchar_ground.gd). In every one of those clips the thighs are to lie on the ground, not over it nor in it, no shin, foot or hand is to go
# into it nor a hand into a leg, both hips are to be equally high, the shins crossed in front, and the body is to face the way the figure does. So
# too on a short body and a tall one, a heavy one and a slight one, a child's and a giant's, and in a town's crowd, near and far, where what they
# wear is to go round the legs as those lie, and round the legs they get up on again. They are to go down there and get up, not to drop and shoot up.
# And no place without seats has anybody sit there as on a chair.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/ground_sitters_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female; mpfb_giant for the giant); a body that is not there is skipped, and none at
# all fails. A body's name after "--" (male, female) has that one alone.
const Captives := preload("res://krator/party/kcaptives.gd")
const KCharGround := preload("res://krator/character/kchar_ground.gd")
const THERE := ["sit_floor", "sit_crosslegged", "monk_chant_seated", "monk_debate_listen_seated", "sit_floor_talk", "sit_floor_drink", "sit_floor_read", "sit_floor_write",
	"sit_floor_weave", "sit_floor_doze"]
const BUILDS := {"neither short nor tall": {}, "short": {"height": -1.0}, "tall": {"height": 1.0}, "heavy": {"weight": 1.0}, "slight": {"weight": -1.0}}
# the skin of each limb by the bones it hangs on
const LIMBS := {"thigh": ["LeftUpLeg", "RightUpLeg"], "shin": ["LeftLeg", "RightLeg"], "foot": ["LeftFoot", "LeftToeBase", "RightFoot", "RightToeBase"], "hand": ["LeftHand", "RightHand"]}
# how low the lowest of it may be over the ground, and how high (cm)
const LOW_HIGH := {"thigh": [-2.0, 3.5], "shin": [-2.0, 4.5], "foot": [-2.0, 4.5], "hand": [5.0, INF]}
const LEVEL := 1.0                         # cm: from one hip to the other
const AHEAD := 8.0                         # degrees: the hips, and the chest, are turned aside no further than this
const PALM_OFF := 0.8                      # a palm is no nearer to the middle of a thigh or a shin than so much of how thick that is there
const LIKE := 2.0                          # cm: so near the joints of a child's legs, and a giant's, are to where the neutral body's are in its own measure
const DROPS := 6.0                         # cm: the hips go no further than this from one frame to the next, down or up
const DIPS := 3.0                          # cm: nor a sole deeper into the ground on its way
const PUSHES := 3.0                        # cm: so near a leg is the shape of it that keeps the clothes off it
const FRONT := PI / 3.0                    # what hangs down this near to straight ahead lies on the legs, not under the middle of one,
const SINKS := 5.0                         # cm: and no deeper in the ground than this (further off it is laid once, and goes with the breath)
const OUT := {"male": 95.0, "female": 80.0}   # and no strip of a coat lies further out from the hips than this, however long the coat is,
const LONG := {"male": "xan_m_sultan_robe", "female": "xan_f_sultan_robe"}
const STAYS := 5.0                         # seconds: for as long as they sit there


# every other point of the skin of each limb, as the sliders have it: limb -> [[bone, the point there, weight] ..] ..
func _limbs(fig: KCharFigure) -> Dictionary:
	var sk := fig.skeleton
	var out := {}
	for limb: String in LIMBS:
		out[limb] = []
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null or not mi.has_meta("part") or mi.get_meta("part")["role"] != "base":
			continue
		var bones := PackedInt32Array()
		var binds: Array[Transform3D] = []
		var of := PackedStringArray()
		for k in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(k) if mi.skin.get_bind_bone(k) >= 0 else sk.find_bone(mi.skin.get_bind_name(k))
			bones.append(b)
			binds.append(mi.skin.get_bind_pose(k))
			var nm := String(sk.get_bone_name(b))
			of.append("")
			for limb: String in LIMBS:
				if nm in LIMBS[limb] or (limb == "hand" and (nm.begins_with("LeftHand") or nm.begins_with("RightHand"))):
					of[-1] = limb
		var whole: bool = (mi.mesh as ArrayMesh).blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var B: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := B.size() / maxi(V.size(), 1)
			var shapes := []
			var made: Array = []
			if mi.mesh.get_blend_shape_count() > 0:
				made = mi.mesh.surface_get_blend_shape_arrays(s)
			for k in made.size():
				if absf(mi.get_blend_shape_value(k)) > 1e-5:
					shapes.append([mi.get_blend_shape_value(k), made[k][Mesh.ARRAY_VERTEX]])
			for i in range(0, V.size(), 2):
				var most := i * per
				var all := 0.0
				for q in range(i * per, i * per + per):
					most = q if W[q] > W[most] else most
					all += W[q]
				if of[B[most]] == "":
					continue
				var p := V[i]
				for sh: Array in shapes:
					var to: Vector3 = (sh[1] as PackedVector3Array)[i]
					p += (to - V[i] if whole else to) * float(sh[0])
				var on := []
				for q in range(i * per, i * per + per):
					if W[q] > 0.0:
						on.append([bones[B[q]], binds[B[q]] * p, W[q] / all])
				(out[of[B[most]]] as Array).append(on)
	return out


# the lowest of each over the ground (cm)
func _lowest(fig: KCharFigure, limbs: Dictionary) -> Dictionary:
	var sk := fig.skeleton
	var at: Array[Transform3D] = []
	for b in sk.get_bone_count():
		at.append(sk.global_transform * sk.get_bone_global_pose(b))
	var out := {}
	for limb: String in limbs:
		var least := INF
		for on: Array in limbs[limb]:
			var y := 0.0
			for o: Array in on:
				y += (at[o[0]] * (o[1] as Vector3)).y * float(o[2])
			least = minf(least, y)
		out[limb] = least * 100.0
	return out


func _joint(fig: KCharFigure, b: String) -> Vector3:
	return fig.global_transform.affine_inverse() * fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b)).origin * 100.0


# what is wrong with how it sits as it is now
func _wrong_with(fig: KCharFigure) -> Array:
	var out := []
	var hip := [_joint(fig, "LeftUpLeg"), _joint(fig, "RightUpLeg")]
	if absf(hip[0].y - hip[1].y) > LEVEL * fig.size:
		out.append("one hip %.1f cm over the other" % absf(hip[0].y - hip[1].y))
	for b: Array in [["hips", hip[0], hip[1]], ["chest", _joint(fig, "LeftArm"), _joint(fig, "RightArm")]]:
		var across: Vector3 = b[1] - b[2]
		var turned := rad_to_deg(atan2(-across.z, across.x))
		if absf(turned) > AHEAD * (2.0 if b[0] == "chest" else 1.0):        # (the shoulders go with what the arms do)
			out.append("the %s turned %.0f degrees" % [b[0], turned])
	if _joint(fig, "LeftFoot").x > 0.0 or _joint(fig, "RightFoot").x < 0.0:
		out.append("the shins are not crossed")
	for side: String in ["Left", "Right"]:
		var palm := _joint(fig, side + "Hand").lerp(_joint(fig, side + "HandMiddle1"), 0.7)
		for c: Dictionary in fig._caps:
			var from := String(fig.skeleton.get_bone_name(int(c["a"])))
			if not from in ["LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"]:
				continue
			var a := _joint(fig, from)
			var b := _joint(fig, String(fig.skeleton.get_bone_name(int(c["b"]))))
			var on := Geometry3D.get_closest_point_to_segment(palm, a, b)
			var thick: float = lerpf(float(c["ra"]), float(c["rb"]), a.distance_to(on) / a.distance_to(b)) * 100.0 * fig.size
			if palm.distance_to(on) < PALM_OFF * thick:
				out.append("the %s palm %.1f cm in the %s" % [side.to_lower(), thick - palm.distance_to(on), from])
	return out


func _sits(fig: KCharFigure, clip: String, by: Callable, t: float) -> void:
	fig.play(clip)
	fig.looping = clip
	for i in int(45.0 * maxf(fig.size, 1.0)):              # (until it is all there; a giant takes its time)
		by.call(FRAME)
	fig.player.seek(fig.player.get_animation(clip).length * t, true)
	by.call(0.001)


# in each of the clips, at `moments` of it: [what is amiss, limb -> [the lowest it comes, the highest its lowest is]]
func _in_all(fig: KCharFigure, by: Callable, moments: Array, clips := THERE) -> Array:
	var limbs := _limbs(fig)
	var off := []
	var range_of := {}
	for limb: String in LIMBS:
		range_of[limb] = [INF, -INF]
	for clip: String in clips:
		if not fig.player.has_animation(clip):
			off.append("no " + clip)
			continue
		for t: float in moments:
			_sits(fig, clip, by, t)
			var low := _lowest(fig, limbs)
			for limb: String in LIMBS:
				range_of[limb] = [minf(range_of[limb][0], low[limb]), maxf(range_of[limb][1], low[limb])]
				if low[limb] < LOW_HIGH[limb][0] or low[limb] > LOW_HIGH[limb][1]:
					off.append("%s: a %s at %.1f cm" % [clip, limb, low[limb]])
			for w: String in _wrong_with(fig):
				off.append("%s: %s" % [clip, w])
	return [off, range_of]


func _said_of(got: Array) -> String:
	return _list(got[0], ", ".join(PackedStringArray(LIMBS.keys().map(func(limb: String) -> String: return "%s %.1f to %.1f" % [limb, got[1][limb][0], got[1][limb][1]]))))


func _legs(fig: KCharFigure) -> Array:
	return ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"].map(func(b: String) -> Vector3: return _joint(fig, b))


# from clip to clip: [the furthest the hips go in a frame, the deepest a sole gets]
func _goes(fig: KCharFigure, by: Callable, from: String, to: String) -> Array:
	var soles := _soles(fig)
	_into(fig, from)
	for i in 60:
		by.call(FRAME)
	fig.play(to)
	fig.looping = to
	var was := _hips_at(fig)
	var most := 0.0
	var deep := 0.0
	for i in 60:
		by.call(FRAME)
		most = maxf(most, absf(_hips_at(fig) - was))
		was = _hips_at(fig)
		if fig._clip == to and i < 40:
			deep = maxf(deep, -minf(_lows(fig, soles)[0], _lows(fig, soles)[1]))
	return [most, deep]


func _down_and_up(who: String, fig: KCharFigure, by: Callable) -> void:
	var off := []
	var told_of := []
	for way: Array in [["idle_4", "sit_floor"], ["sit_floor", "idle_4"], ["walk", "sit_floor_drink"], ["sit_crosslegged", "walk"]]:
		if not fig.player.has_animation(way[0]) or not fig.player.has_animation(way[1]):
			off.append("no %s or no %s" % way)
			continue
		var go := _goes(fig, by, way[0], way[1])
		told_of.append("%s to %s %.1f cm a frame, a sole %.1f in the ground" % [way[0], way[1], go[0], go[1]])
		if go[0] > DROPS or go[1] > DIPS:
			off.append(told_of[-1])
	ok("... %s goes down there and gets up, and does not drop or shoot up" % who, off.is_empty(), _list(off, "; ".join(PackedStringArray(told_of))))


func _of(fig: KCharFigure, morph: Dictionary) -> void:
	var rec := KChar.blank(fig.kit)
	for k: String in morph:
		rec["morph"][k] = morph[k]
	fig.apply(rec)


func _on_the_ground(who: String, fig: KCharFigure) -> void:
	var step := func(dt: float) -> void: fig._process(dt)
	for build: String in BUILDS:
		_of(fig, BUILDS[build])
		var got := _in_all(fig, step, [0.15, 0.65] if build == BUILDS.keys()[0] else [0.4])
		ok("%s, %s, sits on the ground in all %d clips" % [who, build, THERE.size()], got[0].is_empty(), _said_of(got))
	_of(fig, {})
	_sits(fig, "sit_crosslegged", step, 0.3)
	var was := _legs(fig)
	var rec := KChar.blank(fig.kit)
	rec["age"] = 7.0
	fig.apply(rec)
	_sits(fig, "sit_crosslegged", step, 0.3)
	var now := _legs(fig)
	var worst := 0.0
	for i in was.size():
		worst = maxf(worst, absf(now[i].y - was[i].y * fig.legs_k * fig.size))
	ok("%s of seven sits there as well" % ("a boy" if who == "a man" else "a girl"), worst < LIKE, "the joints of the legs within %.1f cm of it" % worst)
	_of(fig, {})
	_down_and_up(who, fig, step)


# what the captives' keeper needs of a party, and of one it holds
class Yard extends Node3D:
	var ground_y := func(_x: float, _z: float) -> float: return 0.0
	var things := {}


class Taken extends Node3D:
	var fig: KCharFigure = null
	var slaved := false
	var yaw := 0.0
	var pose_by := Callable()


# how high what is drawn of a cage or a cell comes under `at` (cm): its floor, or the bench there
func _top_under(made: Node3D, at: Vector3) -> float:
	var top := 0.0
	for mi: MeshInstance3D in made.find_children("*", "MeshInstance3D", true, false):
		if not mi.mesh is BoxMesh or mi.get_parent() != made or (mi.mesh as BoxMesh).size.z < 0.1:              # (nor the straw)
			continue
		var box := (mi.transform * mi.mesh.get_aabb()).grow(0.02)              # (there is a gap from plank to plank)
		if at.x > box.position.x and at.x < box.end.x and at.z > box.position.z and at.z < box.end.z and box.end.y < at.y:
			top = maxf(top, box.end.y - 0.02)
	return top * 100.0


# the party's captives, as party/kcaptives.gd holds them: on the floor of the cage as it is drawn and on the bench of the cell, awake and out cold.
# One out cold has the head down on the chest, there and at the pole, and what he wears round his legs; and all are as tall as they were
func _held(who: String, fig: KCharFigure, body: String) -> void:
	var rec := KChar.blank(fig.kit)
	rec["armour"]["torso"] = WEARS[body]
	rec["morph"]["height"] = -0.6
	fig.apply(rec)
	var limbs := _limbs(fig)
	var m := Taken.new()
	var cap: Node = Captives.new()
	cap.party = Yard.new()
	root.add_child(cap.party)
	root.add_child(m)
	m.fig = fig
	fig.reparent(m)
	for kind: String in Captives.KINDS:
		var spec: Dictionary = Captives.KINDS[kind]
		var made: Node3D = Captives.make_restraint(kind)
		var off := []
		var told_of := []
		cap.restraints["there"] = {"id": "there", "kind": kind, "at": Vector3.ZERO, "yaw": 0.0, "held": []}
		for i in (spec["places"] as Array).size():
			for awake: bool in [false, true]:
				if not awake:
					_into(fig, "walk")
				cap.captives[m] = {"m": m, "restraint": "there", "place": i, "awake": awake}
				cap._hold_pose(cap.captives[m])
				for n in 60:
					cap._pose_captive(m, Vector3.ZERO, FRAME)
				var how := "awake" if awake else "out cold"
				var wrong := []
				var head := fig.skeleton.find_bone("Head")
				var crown := fig.skeleton.get_bone_global_pose(head).basis * fig.skeleton.get_bone_global_rest(head).basis.inverse() * Vector3.UP
				var nods := rad_to_deg(atan2(crown.z, crown.y))
				if nods < (-25.0 if awake else 35.0) or nods > (60.0 if awake else 110.0):
					wrong.append("the head %.0f degrees forward" % nods)
				var longer := 0.0
				for b: String in ["LeftForeArm", "LeftHand", "RightLeg", "RightFoot"]:
					var k := fig.skeleton.find_bone(b)
					longer = maxf(longer, fig.skeleton.get_bone_pose_position(k).distance_to(fig.morph["t"][k]) * 100.0)
				if longer > 0.1:
					wrong.append("a bone %.1f cm longer or shorter than his own" % longer)
				if spec["hold"] != "kneel":
					var low := _lowest(fig, limbs)
					var on := _top_under(made, fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig._hips).origin)
					var floor_at := _top_under(made, Vector3(spec["places"][i].x, 0.3, 0.0))
					var bench := on > floor_at + 20.0
					told_of.append("%s the thighs %.1f cm over %s, the feet %.1f over the floor" % [how, low["thigh"] - on, "the bench" if bench else "the floor", low["foot"] - floor_at])
					if low["thigh"] - on < LOW_HIGH["thigh"][0] or low["thigh"] - on > LOW_HIGH["thigh"][1] or low["foot"] - floor_at < LOW_HIGH["foot"][0] or low["foot"] - floor_at > LOW_HIGH["foot"][1]:
						wrong.append(told_of[-1])
					if not bench:
						wrong.append_array(_wrong_with(fig))
					var d := _shapes_off(fig)
					if d > PUSHES or is_nan(d):
						wrong.append("what he wears goes round legs %.0f cm away" % d)
				for w: String in wrong:
					off.append("%s: %s" % [how, w])
		made.free()
		ok("%s held in a %s%s" % [who, spec["label"], ": there on what is drawn" if spec["hold"] != "kneel" else ""], off.is_empty(), _list(off, "; ".join(PackedStringArray(told_of))))
	fig.reparent(root)
	fig.transform = Transform3D.IDENTITY
	fig.seat_h = NAN
	cap.party.free()
	cap.free()
	m.free()


# how far the shapes that keep its clothes off its legs are from those (cm)
func _shapes_off(fig: KCharFigure) -> float:
	if fig._push_mats.is_empty():
		return NAN
	var pm: ShaderMaterial = fig._push_mats[0]
	var from: Array = pm.get_shader_parameter("kcA")
	var to: Array = pm.get_shader_parameter("kcB")
	var worst := 0.0
	var legs := [["LeftUpLeg", "LeftLeg"], ["RightUpLeg", "RightLeg"], ["LeftLeg", "LeftFoot"], ["RightLeg", "RightFoot"]]
	for i in legs.size():
		for k in 2:
			var end: Vector4 = [from, to][k][i]
			var is_at := fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(legs[i][k])).origin
			worst = maxf(worst, Vector3(end.x, end.y, end.z).distance_to(is_at) * 100.0)
	return worst


# what it wears that hangs down, strip by strip: [how deep the deepest is in the ground, how far one in front is under the middle of a leg it crosses, how far
# out from the hips one lies, and how far it would, as long as it is and laid straight out from its top] (cm)
func _lap(fig: KCharFigure) -> Array:
	var at := func(b: int) -> Vector3: return fig.skeleton.get_bone_global_pose(b).origin
	var legs := []
	for side: String in ["Left", "Right"]:
		var knee: Vector3 = at.call(fig.skeleton.find_bone(side + "Leg"))
		var ankle: Vector3 = at.call(fig.skeleton.find_bone(side + "Foot"))
		legs += [knee, knee.lerp(ankle, 0.5), ankle]
	var hip: Vector3 = at.call(fig._hips)
	var deep := -INF
	var under := -INF
	var wide := 0.0
	var flat := 0.0
	for key: String in fig._cloth:
		for ch: Dictionary in (fig._cloth[key]["chains"] if fig._cloth[key]["on"] else []):
			var bones: Array = ch["bones"]
			if bones.size() < 2 or not fig.skeleton.get_bone_name(ch["parent"]) in ["Hips", "Spine"]:
				continue
			var strip := bones.map(func(b: int) -> Vector3: return at.call(b))
			strip.append(fig.skeleton.get_bone_global_pose(bones[-1]) * ((ch["p"][-1] as Vector3) - (ch["p"][-2] as Vector3)))
			var top: Vector3 = strip[0]
			var o := (top - hip) * Vector3(1.0, 0.0, 1.0)
			var front := absf(atan2(o.x, o.z)) <= FRONT
			var laid := o.length() * 100.0
			o = o.normalized()
			for k in range(1, strip.size()):
				var a: Vector3 = strip[k - 1]
				var b: Vector3 = strip[k]
				deep = maxf(deep, -(b.y + fig.skeleton.position.y) * 100.0)
				wide = maxf(wide, Vector2(b.x - hip.x, b.z - hip.z).length() * 100.0)
				laid += a.distance_to(b) * 100.0
			flat = maxf(flat, laid)
			for k in range(1, strip.size()):
				var a: Vector3 = strip[k - 1]
				var b: Vector3 = strip[k]
				for p: Vector3 in (legs if front else []):
					var out := (p - top).dot(o)
					if absf((p - top).dot(o.cross(Vector3.UP))) < 0.04 and out > (a - top).dot(o) and out <= (b - top).dot(o):
						under = maxf(under, (p.y - lerpf(a.y, b.y, (out - (a - top).dot(o)) / maxf((b - a).dot(o), 1e-4))) * 100.0)
	return [deep, under, wide, flat]


func _in_a_town(who: String, body: String) -> void:
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_" + body)
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(fig)
	var rec := KChar.blank(fig.kit)
	rec["armour"]["torso"] = WEARS[body]
	fig.apply(rec)
	for near: bool in [true, false]:
		var by := func(dt: float) -> void:
			fig.step_crowd_lod(dt, near)
		var got := _in_all(fig, by, [0.4])
		ok("%s in a crowd%s sits on the ground too" % [who, "" if near else ", further off,"], got[0].is_empty(), _said_of(got))
		for wears: String in [LONG[body], WEARS[body]]:
			rec["armour"]["torso"] = wears
			fig.apply(rec)
			_sits(fig, "sit_crosslegged", by, 0.4)
			var lap := [-INF, -INF, 0.0, 0.0]
			for i in roundi(STAYS / FRAME):
				by.call(FRAME)
				var now := _lap(fig)
				for k in lap.size():
					lap[k] = maxf(lap[k], now[k])
			if lap[0] == -INF:
				print("     %s: %s is not in this checkout" % [who, wears])
				continue
			ok("... and %s lies over the legs in front, and on the ground all round" % wears, lap[0] < SINKS and lap[1] < 0.0, "%.1f cm in the ground, %.1f under the middle of a leg" % lap.slice(0, 2))
			ok("... gathered round %s, not over whoever sits next" % ("him" if body == "male" else "her"), lap[2] < OUT[body], "%.0f cm out from the hips at the most" % lap[2])
			if wears == LONG[body]:
				ok("negative: laid straight out, it would be", lap[3] > OUT[body], "%.0f cm out" % lap[3])
		if near:
			_down_and_up(who, fig, by)
		var off := []
		var worst := 0.0
		for clip: String in ["sit_floor", "idle_4", "sit_crosslegged", "walk"]:
			fig.play(clip)
			fig.looping = clip
			for i in 60:
				by.call(FRAME)
			if clip == "walk" and not near:                # (there a walker's clothes are not pushed off each leg as it goes)
				continue
			var d := _shapes_off(fig)
			worst = maxf(worst, d)
			if d > PUSHES or is_nan(d):
				off.append("in %s %.0f cm off" % [clip, d])
		ok("... and what %s wears goes round the legs as they lie, and as they stand again" % ("he" if body == "male" else "she"), off.is_empty(), _list(off, "%.1f cm off at the most" % worst))
	fig.queue_free()


# where people are who have no seat: [the place, the clips it may have them in]
func _places() -> Array:
	var sw: GDScript = load("res://skywatch/sw_sim_layer.gd")
	var roles := ["Hill Porter", "Night Watcher", "Heliographer", "Sight-Keeper", "Astronomer", "Observer", "Weaver", "Tailor", "Outfitter", "Clerk", "Ephemerist", "Factor", "Tally Keeper",
		"Folio-Binder", "Priest", "Baker", "Cook", "Smith", "Farmer", "Warden", "Wayfarer"]
	var seen := {}
	for role: String in roles:
		for act: String in ["WORK", "EAT", "DRINK", "BUY", "CONTEMPLATE", "SOCIALIZE", "RELAX"]:
			for k in 30:
				for state: String in ["", "rest"]:
					seen[sw.call("_clip_for_citizen_activity", {"act": act, "role": role, "seed": k, "idx": k, "porter_state": state, "place_id": "sw_ephemeris_library"})] = true
					seen[sw.call("_clip_for_citizen_activity", {"act": act, "role": role, "seed": k, "idx": k, "hero_kind": ["ambro", "barista", "phil"][k % 3], "place_id": "sw_ephemeris_library"})] = true
	for clip: String in sw.get_script_constant_map()["GROUND_SITS"]:      # (a chair's, sat on the ground by the crowd: KratorSimCrowd's on_ground)
		if seen.erase(clip):
			seen[clip if clip in THERE else KCharGround.of_chair(clip)] = true
	var out := [["Skywatch", seen.keys()]]
	var roost := {}
	for r: Dictionary in (load("res://skyroost/sk_town.gd") as GDScript).get_script_constant_map()["ROLES"]:
		for clip: String in r["clips"]:
			roost[clip] = true
	out.append(["Skyroost's work and council", roost.keys()])
	out.append(["the cages", [Captives.FLOOR_CLIP]])
	var idles: Array = (load("res://krator/player_avatar.gd") as GDScript).get_script_constant_map()["ALLOWED_IDLE_CLIPS"]
	out.append(["the player standing about", idles.map(func(c: Dictionary) -> String: return c["id"])])
	var rigs: Dictionary = (load("res://krator/hero_station_rig.gd") as GDScript).get_script_constant_map()["STATION_SPECS"]
	out.append(["the work stations", rigs.values().map(func(r: Dictionary) -> String: return str(r.get("npc_clip", "idle")))])
	return out


func _no_chairs(fig: KCharFigure) -> void:
	for place: Array in _places():
		var off := {}
		for clip: String in place[1]:
			if clip in THERE and not fig.player.has_animation(clip):
				off["no " + clip] = true
			elif fig.player.has_animation(clip) and fig.player.get_animation(clip).has_meta(KCharTread.SEAT):
				off[clip] = true
		ok("%s: nobody sits as on a chair, for there is none" % place[0], off.is_empty(), _list(off.keys(), "%d clips" % place[1].size()))


func _run() -> void:
	await process_frame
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
		_on_the_ground(who, fig)
		_held(who, fig, body)
		_in_a_town(who, body)
		if walked == 1:
			_no_chairs(fig)
		if body == "male" and FileAccess.file_exists(DIR + "/pieces/mpfb_giant/base.glb"):
			_of(fig, {})
			var step := func(dt: float) -> void: fig._process(dt)
			_sits(fig, "sit_crosslegged", step, 0.3)
			var was := _legs(fig)
			var giant := _giant()
			root.add_child(giant)
			_sits(giant, "sit_crosslegged", func(dt: float) -> void: giant._process(dt), 0.3)
			var worst := 0.0
			for i in was.size():
				worst = maxf(worst, absf(_legs(giant)[i].y / giant.size - was[i].y))
			ok("a giant sits there as well", worst < LIKE, "the joints of the legs within %.1f cm of it, for a man's size" % worst)
			giant.queue_free()
		fig.queue_free()
	ok("a body was there to sit", walked > 0)
	print("ground_sitters_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
