extends "res://tests/captive_out_cold_test.gd"
## A captive in the cage or the cell sits on what is there (krator/party/kcaptives.gd, krator/character/kchar_sit.gd),
## headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "captive seat test" -- \
##     godot --headless --path godot --script res://tests/captive_seat_test.gd [-- cage | cell]
## Measured on the skin as it is drawn, against the boxes the restraint is built of (the cage's planks; the cell's floor,
## its bench): its seat is on something, no leg and no hand is in it, off the bench its feet are flat on the floor, and
## nothing of it goes through the bars, a wall or the roof. Out cold, and awake through the whole of its clip; both bodies
## in both, other builds, and where the ground slopes. Coming to, no joint jumps; let go, it stands as one never held. A
## long coat lies round the one in the cage, over the planks, and its hands on the coat. PASS or FAIL per check; a piece that is git-ignored and not
## in the checkout is skipped.
const SEAT := [-0.05, 0.03]      # metres the seat may be over what it is sat on (flesh gives),
const LEG := [-0.04, 0.05]       # a leg over what is under it, its lowest point (the floor, the bench)
const HAND := -0.04              # and how far a hand may be in it
const FLAT := 0.02               # off the bench, heel and ball of a foot may be so far over the floor
const ROUND := 70.0              # degrees there may be round the hips between two strands' ends of a coat laid out
const FINGER := [-0.02, 0.06]    # how far over a coat (flat between its strands, drawn rounder) the lowest joint of a hand on it may be
const COAT := {"mpfb_male": "brn_m_noble_deel", "mpfb_female": "brn_f_noble_deel"}
const SLOW := 0.05               # the step it is taken through its slow loop in
const BUTTOCK := 0.17            # so near the hip joint a thigh's skin is sat on
const FOOT := 0.12               # ... and so near the ankle a leg's is the heel's, so near the ball of the foot that one's
const SAME := 0.005              # let go, a joint of the trunk and the legs is where it is on one never held
const ROOM := {"cage": [Vector3(-0.77, 0.0, -0.77), Vector3(0.77, 1.7, 0.77)], "cell": [Vector3(-1.49, 0.0, -1.1), Vector3(1.49, 2.2, 1.07)]}     # between its bars or walls

var boxes: Array = []            # of the restraint: [the world -> its own space, half its size, its top]
var node: Node3D = null


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if f > 3:
		ok("the test runs to its end", false, "a script error above")
		return _end()
	KratorSimCrowd._ensure_peoples()
	party = KParty.new()
	root.add_child(party)
	party.set_process(false)
	cap = KCaptives.new()
	root.add_child(cap)
	cap.call("setup", party, null)
	var kinds: Array = OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else ["cage", "cell"]
	for body: String in BODIES:
		for kind: String in kinds:
			_sits("%s, %s" % [body, kind], kind, body, true, {})
	for kind: String in kinds:
		party.set("ground_y", func(x: float, z: float) -> float: return 0.1 * (x - at.x) - 0.06 * (z - at.z))
		_sits("a man on a slope, " + kind, kind, "mpfb_male", true, {})
		party.set("ground_y", func(_x: float, _z: float) -> float: return 0.0)
	for one: Array in [["a tall man", "mpfb_male", false, {"morph": {"height": 1.0}}], ["a short woman", "mpfb_female", false, {"morph": {"height": -1.0}}],
			["a heavy man", "mpfb_male", false, {"morph": {"weight": 1.0, "muscle": 0.3}}], ["a heavy woman", "mpfb_female", false, {"morph": {"weight": 1.0}}],
			["a thin man", "mpfb_male", false, {"morph": {"weight": -1.0, "muscle": -0.6}}], ["a giant", "mpfb_giant", true, {}],
			["a man with four arms", "mpfb_male", true, {"mods": ["mod_arms_flesh"]}], ["a man with a tail", "mpfb_male", true, {"mods": ["mod_tail"]}],
			["a man with a coyote's legs", "mpfb_male", true, {"mods": ["mod_legs_coyote"]}],
			["a woman with a frog's legs", "mpfb_female", true, {"mods": ["mod_legs_frog"]}]]:
		var mods: Array = (one[3] as Dictionary).get("mods", [])
		var piece: String = "base" if mods.is_empty() else mods[0]
		if not FileAccess.file_exists("res://data/characters/pieces/%s/%s.glb" % [one[1], piece]):
			print("SKIP  ", one[0], ": the piece is not in this checkout")
			continue
		for kind: String in kinds:
			_sits("%s, %s" % [one[0], kind], kind, one[1], one[2], one[3])
	for body: String in BODIES:
		_moved(body)
		if kinds.has("cage"):
			_coat(body, false)
			_coat(body, true)
	return _end()


func _end() -> bool:
	print("captive_seat_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _sits(who: String, kind: String, body: String, crowd: bool, more: Dictionary) -> void:
	var fig := _figure(body, crowd, more)
	var m := _bind(fig, kind)
	node = ((cap.get("restraints") as Dictionary).values().back() as Dictionary)["node"]
	_read_boxes()
	_run(1)
	var fits := body != "mpfb_giant"     # (one 3.5 m tall has no room in either: only how it sits is looked at)
	_rests(who + ", out cold", _on_it(fig, ROOM[kind]), fig.size, fits)
	# it comes to, and goes through its clip
	(cap.get("fallen") as Dictionary)[m]["wake_at"] = 0.0
	var was := _joints(fig)
	var most := 0.0
	for k in 60:
		_run(1)
		var now := _joints(fig)
		most = maxf(most, _apart(was, now))
		was = now
	var all := {}
	var long := fig.player.current_animation_length
	for k in 8:
		for step in ceili(long / 8.0 / SLOW):
			cap.call("step", SLOW)
		var g := _on_it(fig, ROOM[kind])
		for part: String in g:
			all[part] = Vector2(minf(all.get(part, Vector2(INF, 0.0)).x, g[part].x), maxf(all.get(part, Vector2(0.0, -INF)).y, g[part].y))
	_rests(who + ", awake", all, fig.size, fits)
	# it is let go
	cap.call("release", m)
	_run(5)
	var free := _figure(body, crowd, more)
	for n in 5:                          # (four arms stand with the legs wider, and ease into it)
		_stand(fig, true)
		_stand(free, true)
	var off := 0.0
	for joint: String in ["Hips", "Spine2", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
		off = maxf(off, (fig.global_transform.affine_inverse() * _at(fig, joint)).distance_to(free.global_transform.affine_inverse() * _at(free, joint)))
	ok(who + ": coming to, nothing jumps; let go, it stands as one never held", most <= START and off <= SAME,
		"a joint goes %.0f mm at most in a step; standing, one is %.0f mm off" % [most * 1000.0, off * 1000.0])
	free.free()
	_gone(m)


## one who has sat in the cage: put at the pole he kneels as one who never sat; up for a moment and down again, he sits as before
func _moved(body: String) -> void:
	var fig := _figure(body, true, {})
	var m := _bind(fig, "cage")
	_run(5)
	var sat := fig.global_transform.affine_inverse() * _joints(fig)
	var clip := fig._clip
	for one: Array in [["idle", 6], [clip, 90]]:
		fig.play(one[0])
		for k in one[1]:
			fig._process(DT)
	fig.hold_out_cold(clip, 0.35)
	var again := _apart(sat, fig.global_transform.affine_inverse() * _joints(fig))
	var other := _figure(body, true, {})
	for fg: KCharFigure in [fig, other]:
		fg.rest_joints()
		fg.hold_out_cold(KCaptives.KNEEL_CLIP, 0.35)
		for k in 30:
			fg._process(DT)
	var off := _apart(fig.global_transform.affine_inverse() * _joints(fig), other.global_transform.affine_inverse() * _joints(other))
	ok(body + ": up and down again, it sits as before; at the pole, it kneels as one who never sat", again <= SAME and off <= SAME,
		"%.0f and %.0f mm off" % [again * 1000.0, off * 1000.0])
	other.free()
	_gone(m)


## a long coat on one in the cage, worn from the start or put on as it sits: its strands lie to all sides of the hips, none
## of them under the planks, and stay so; the hands lie on it
func _coat(body: String, late: bool) -> void:
	if not FileAccess.file_exists("res://data/characters/pieces/%s/%s.glb" % [body, COAT[body]]):
		print("SKIP  a coat on ", body, ": the piece is not in this checkout")
		return
	var fig := _figure(body, true, {"armour": {"torso": null if late else COAT[body]}})
	fig.cloth = true
	var m := _bind(fig, "cage")
	node = ((cap.get("restraints") as Dictionary).values().back() as Dictionary)["node"]
	_read_boxes()
	_run(30)
	if late:
		fig.record["armour"]["torso"] = COAT[body]
		fig.apply(fig.record)
		_run(30)
	var were := _strands(fig, COAT[body])
	_run(30)
	var are := _strands(fig, COAT[body])
	var ways := PackedFloat32Array()
	var low := INF
	var stir := 0.0
	for k in are.size():
		var strand: PackedVector3Array = are[k]
		var way := strand[-1] - _at(fig, "Hips")
		ways.append(rad_to_deg(atan2(way.x, way.z)))
		stir = maxf(stir, _apart(were[k], strand))
		for p in strand:
			low = minf(low, p.y - _under(p))
	ways.sort()
	var gap := 360.0
	for k in ways.size():
		gap = ways[0] + 360.0 - ways[-1] if k == 0 else maxf(gap, ways[k] - ways[k - 1])
	var who := "%s, cage%s" % [body, ", put on as it sits" if late else ""]
	ok(who + ": a long coat lies round it, over the planks", ways.size() > 6 and gap <= ROUND and low >= 0.0 and stir <= 0.001,
		"%d strands, %.0f degrees between two at most, the lowest %.0f mm over them; %.1f mm in half a second" % [ways.size(), gap, low * 1000.0, stir * 1000.0])
	var over := PackedFloat32Array()
	for side: String in ["Left", "Right"]:
		var least := INF
		for finger: String in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
			for n in [1, 2, 3]:
				var p := _at(fig, "%sHand%s%d" % [side, finger, n])
				least = minf(least, p.y - _cloth_at(fig, COAT[body], p))
		over.append(least)
	ok(who + ": its hands lie on the coat", minf(over[0], over[1]) >= FINGER[0] and maxf(over[0], over[1]) <= FINGER[1],
		"their lowest joints %.0f and %.0f mm over it" % [over[0] * 1000.0, over[1] * 1000.0])
	_gone(m)


## how high the cloth between a garment's strands is at p's place, from the waist to the hem
func _cloth_at(fig: KCharFigure, piece: String, p: Vector3) -> float:
	var top := -INF
	var from := Vector3(p.x, 10.0, p.z)
	var home := fig.skeleton.global_transform
	for key: String in fig._cloth:
		if not key.contains(piece):
			continue
		for r: Array in fig._cloth[key]["ring"]:
			var a: Array = r[0]["x"]
			var b: Array = r[1]["x"]
			var k: int = r[2]
			for c: Array in [[a[k - 1], b[k - 1], b[k]], [a[k - 1], b[k], a[k]]]:
				var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, home * (c[0] as Vector3), home * (c[1] as Vector3), home * (c[2] as Vector3))
				if hit != null:
					top = maxf(top, (hit as Vector3).y)
	return top


## the joints of each strand of a garment that reaches the legs, but the first: that is in its waist, and may be sat on
func _strands(fig: KCharFigure, piece: String) -> Array:
	var out := []
	var hips := (fig._binds[fig._hips] as Transform3D).affine_inverse().origin.y
	for key: String in fig._cloth:
		if not key.contains(piece):
			continue
		for ch: Dictionary in fig._cloth[key]["chains"]:
			if (ch["p"][-1] as Vector3).y < hips - 0.25:
				var at_them := PackedVector3Array()
				for b: int in (ch["bones"] as Array).slice(1):
					at_them.append(fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(b).origin)
				out.append(at_them)
	return out


func _rests(who: String, g: Dictionary, size: float, fits: bool) -> void:
	var good: bool = g["seat"].x >= SEAT[0] * size and g["seat"].y <= SEAT[1] * size
	for leg: String in ["left leg", "right leg"]:
		good = good and g[leg].x >= LEG[0] * size and g[leg].y <= LEG[1] * size
	var feet := 0.0
	for part: String in g:
		if part.ends_with("heel") or part.ends_with("ball"):
			feet = maxf(feet, g[part].y)
	good = good and feet <= FLAT * size
	if fits:
		good = good and g["left arm"].x >= HAND and g["right arm"].x >= HAND and g["out"].y <= 0.0
	var said := PackedStringArray()
	for part: String in ["seat", "left leg", "right leg", "left arm", "right arm"]:
		said.append(part + (" %.0f" % (g[part].x * 1000.0) if g[part].y - g[part].x < 0.002 else " %.0f to %.0f" % [g[part].x * 1000.0, g[part].y * 1000.0]))
	ok(who + ": it sits on what is there", good, ", ".join(said) + (", a heel or ball %.0f" % (feet * 1000.0) if g.has("left heel") else "") +
		" mm over it; %.0f mm %s" % [absf(g["out"].y) * 1000.0, "through the bars" if g["out"].y > 0.0 else "from the bars"])


## what its skin is over, by part: how far its lowest point is over what is right under that (twice, for the least and the
## most); "seat": the trunk with the buttocks; "out": how far it is out of its room, through the bars; in the cell heels
## and balls of the feet too, but a beast's
func _on_it(fig: KCharFigure, room: Array) -> Dictionary:
	if not _skins.has(fig):
		_skins[fig] = _sampled(fig)
	var sk := fig.skeleton
	sk.force_update_all_bone_transforms()
	var hip := [_at(fig, "LeftUpLeg"), _at(fig, "RightUpLeg")]
	var home := node.global_transform.affine_inverse()
	var foot := {}
	if room == ROOM["cell"] and fig._dg.is_empty():
		foot = {"left leg": [_at(fig, "LeftFoot"), _at(fig, "LeftToeBase")], "right leg": [_at(fig, "RightFoot"), _at(fig, "RightToeBase")]}
	var low := {}
	var out := -INF
	for s: Array in _skins[fig]:
		var mi: MeshInstance3D = s[0]
		var M: Array[Transform3D] = []
		for k in mi.skin.get_bind_count():
			M.append(sk.global_transform * sk.get_bone_global_pose(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
		var verts: PackedVector3Array = s[1]
		var bones: PackedInt32Array = s[2]
		var weights: PackedFloat32Array = s[3]
		var parts: PackedStringArray = s[4]
		var per := bones.size() / verts.size()
		for i in verts.size():
			var p := Vector3.ZERO
			for q in range(i * per, i * per + per):
				if weights[q] > 0.0:
					p += weights[q] * (M[bones[q]] * verts[i])
			var over := p.y - _under(p)
			var part := parts[i].trim_prefix("second ")
			low[part] = minf(low.get(part, INF), over)
			if part == "trunk" or part.ends_with("leg") and minf(p.distance_to(hip[0]), p.distance_to(hip[1])) < BUTTOCK * fig.size:
				low["seat"] = minf(low.get("seat", INF), over)
			if foot.has(part) and minf(p.distance_to(foot[part][0]), p.distance_to(foot[part][1])) < FOOT * fig.size:
				var of := part.trim_suffix("leg") + ("heel" if p.distance_to(foot[part][0]) < p.distance_to(foot[part][1]) else "ball")
				low[of] = minf(low.get(of, INF), over)
			var l := home * p
			var past := (l - (room[1] as Vector3)).max((room[0] as Vector3) - l)
			out = maxf(out, maxf(past.x, maxf(past.y, past.z)))
	low["out"] = out
	for part: String in low:
		low[part] = Vector2.ONE * float(low[part])
	return low


func _at(fig: KCharFigure, joint: String) -> Vector3:
	return fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(joint)).origin


## the top of the highest thing the restraint has at p's place that is not all over it (its roof), or the ground
func _under(p: Vector3) -> float:
	var top := 0.0
	for b: Array in boxes:
		var l: Vector3 = (b[0] as Transform3D) * p
		var h: Vector3 = b[1]
		if absf(l.x) <= h.x and absf(l.z) <= h.z and l.y > -h.y - 0.02:
			top = maxf(top, b[2])
	return top


func _read_boxes() -> void:
	boxes.clear()
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh is BoxMesh:
			var h := (mi.mesh as BoxMesh).size * 0.5
			boxes.append([mi.global_transform.affine_inverse(), h, mi.global_position.y + h.y])
