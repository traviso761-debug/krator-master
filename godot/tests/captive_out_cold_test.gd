extends "res://tests/character/lying_test.gd"
## One out cold, bound or locked in (krator/party/kcaptives.gd), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "captive out cold test" -- \
##     godot --headless --path godot --script res://tests/captive_out_cold_test.gd
## At the pole, in the cage and in the cell, both bodies, each a town's (KFightBody): the head hangs on the chest, as far
## down as a neck lets it (its angles to the chest, its skin against the chest's) and the eyes are shut, at once, and so it
## stays. Coming to, it lifts the head and opens the eyes, and no joint jumps. Untied out cold still, it lies on the ground
## there and gets up from there; carried off and put down, it lies where it was put. The heads of other builds and kinds
## hang so too, and each keeps its own joints, bound and let go. PASS or FAIL per check; a mod whose git-ignored piece is not
## in the checkout is skipped.
const KParty := preload("res://krator/party/kparty.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const DOWN := [45.0, 65.0]       # degrees the head is let down from its rest on the chest, at least and at most
const TURNED := 20.0             # ... and turned or tilted aside at most
const ON := 0.045                # metres of air there may be between the head and the chest under it,
const MUZZLE := 0.08             # ... or the chest and a muzzle or a beak, which stands before it,
const SUNK := 0.02               # and that the chin may be in it (flesh gives)
const THERE := 0.02              # metres its hips lie from the spot it is laid on at most
const OWN := 0.001               # ... and a joint may be off where its build has it on its parent
const UP := 35.0                 # degrees the head of one awake is down on its neck at most,
const NOSE := 10.0               # ... and its face up from level
const START := 0.04              # metres a joint may go in a step as one comes to
const CELL := 0.02               # the chest is felt for in squares of this

var party: Node3D = null
var cap: Node = null
var at := Vector3.ZERO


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
	for body: String in BODIES:
		for kind: String in ["pole", "cage", "cell"]:
			_held(body, kind)
		_untied(body)
		_put_down(body)
	for one: Array in [["a heavy man", "mpfb_male", false, {"morph": {"weight": 1.0, "muscle": 0.3}}],
			["a thin man", "mpfb_male", false, {"morph": {"weight": -1.0, "muscle": -0.6}}],
			["a short woman", "mpfb_female", false, {"morph": {"height": -1.0}}], ["a tall woman", "mpfb_female", false, {"morph": {"height": 1.0}}],
			["a giant", "mpfb_giant", true, {}],
			["a man with a coyote's head", "mpfb_male", true, {"mods": ["mod_head_coyote"]}],
			["a woman with a bird's head", "mpfb_female", true, {"mods": ["mod_head_bird"]}]]:
		var mods: Array = (one[3] as Dictionary).get("mods", [])
		var piece: String = "base" if mods.is_empty() else mods[0]
		if not FileAccess.file_exists("res://data/characters/pieces/%s/%s.glb" % [one[1], piece]):
			print("SKIP  ", one[0], ": the piece is not in this checkout")
			continue
		var fig := _figure(one[1], one[2], one[3])
		var built := _places(fig)
		var m := _bind(fig, "pole")
		_run(5)
		_hangs(one[0] + " at the pole", fig, ON if mods.is_empty() else MUZZLE)
		var bound := _off(built, _places(fig))
		(cap.get("fallen") as Dictionary)[m]["wake_at"] = 0.0
		_run(5)
		cap.call("release", m)
		_run(5)
		var free := _off(built, _places(fig))
		ok(one[0] + ": keeps its own joints", maxf(bound, free) <= OWN, "bound, one is %.0f mm off where its build has it, let go %.0f" % [bound * 1000.0, free * 1000.0])
		_gone(m)
	return _end()


func _end() -> bool:
	print("captive_out_cold_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


# ---- the checks

func _held(body: String, kind: String) -> void:
	var who := "%s, %s" % [body, kind]
	var fig := _figure(body, true)
	var m := _bind(fig, kind)
	_run(1)
	_hangs(who + ", out cold", fig)
	var was := _joints(fig)
	_run(60)
	var crept := _apart(was, _joints(fig))
	ok(who + ": its eyes are shut and it stays as it is", crept <= STILL and fig.blink_open > 0.95, "%.1f mm in a second, the lids %.2f shut" % [crept * 1000.0, fig.blink_open])
	# it comes to
	(cap.get("fallen") as Dictionary)[m]["wake_at"] = 0.0
	was = _joints(fig)
	var most := 0.0
	var lids := 1.0
	for k in 120:
		_run(1)
		var now := _joints(fig)
		most = maxf(most, _apart(was, now))
		was = now
		if k >= 90:
			lids = minf(lids, fig.blink_open)
	var a := _nod(fig)
	var face := fig.global_basis * fig.face_forward()
	var rise := rad_to_deg(asin(face.normalized().y))
	ok(who + ": it comes to, lifts its head and opens its eyes, and nothing jumps", most <= START and a.x <= UP and rise <= NOSE and lids < 0.1,
		"a joint goes %.0f mm at most in a step; two seconds on the head is %.0f degrees down on the neck, the face %.0f %s, the lids %.2f shut" % [
			most * 1000.0, a.x, absf(rise), "up" if rise > 0.0 else "down", lids])
	_gone(m)


## untied while it is out cold: it lies on the ground, and gets up from there with its head where it lay
func _untied(body: String) -> void:
	var fig := _figure(body, true)
	var m := _bind(fig, "cell")
	_run(30)
	var spot := m.global_position
	cap.call("release", m)
	_ground(body + ": untied out cold, it lies on the ground", fig, IN, ROUGH)
	_lies_at(body + ": there, where it was held", fig, spot)
	var was := _joints(fig)
	var first := 0.0
	var most := 0.0
	for k in 90:
		_run(1)
		var now := _joints(fig)
		if k == 0:
			first = _apart(was, now)
		most = maxf(most, was[0].distance_to(now[0]))
		was = now
	ok(body + ": and gets up from there", first <= JUMP and most <= RISE and was[0].y - m.global_position.y > 1.0,
		"a joint goes %.0f mm at most in the first step, the head %.0f in a later one; it is %.2f m up after them" % [first * 1000.0, most * 1000.0, was[0].y - m.global_position.y])
	_gone(m)


## fallen, taken up, carried off and put down: it lies there, as it lay
func _put_down(body: String) -> void:
	var fig := _figure(body, true)
	var m := _fighter(fig)
	_stand(fig, true)
	_fall(fig, "knock_down")
	for k in 150:
		_step(fig, true)
	var carry := {"m": m, "proxy": Node3D.new()}
	cap.call("_lift", m, carry)
	(carry["proxy"] as Node3D).free()
	var spot := at + Vector3(3.0, 0.0, -4.0)
	m.global_transform = Transform3D(Basis(Vector3.RIGHT, 1.7), spot + Vector3(0.0, 1.5, 0.0))      # (over a shoulder)
	_run(1)
	cap.call("_lay", m, spot, 1.0)
	_ground(body + ": carried off and put down, it lies on the ground", fig, IN, ROUGH)
	_lies_at(body + ": there, where it was put", fig, spot)
	_gone(m)


func _lies_at(who: String, fig: KCharFigure, spot: Vector3) -> void:
	var off := _joints(fig)[1] - spot
	_run(1)
	var later := _joints(fig)[1] - spot
	ok(who, Vector2(off.x, off.z).length() <= THERE and off.distance_to(later) <= JUMP, "its hips %.2f m from the spot, and %.2f m a step later" % [Vector2(off.x, off.z).length(), Vector2(later.x, later.z).length()])


## the head on the chest, with at most `air` between them
func _hangs(who: String, fig: KCharFigure, air := ON) -> void:
	var a := _nod(fig)
	var s := _skins_apart(fig)
	ok(who + ": the head hangs on the chest", a.x >= DOWN[0] and a.x <= DOWN[1] and maxf(absf(a.y), absf(a.z)) <= TURNED and s.x <= air and s.y <= SUNK,
		"%.0f degrees down, turned %.0f, tilted %.0f; %s, %.0f mm in it at the deepest" % [a.x, a.y, a.z,
			"nowhere over it" if is_inf(s.x) else "%.0f mm from it at the nearest" % (s.x * 1000.0), s.y * 1000.0])


# ---- figures and steps

## a town's fighter, out cold
func _fighter(fig: KCharFigure) -> Node3D:
	var holder := Node3D.new()
	root.add_child(holder)
	fig.reparent(holder, false)
	at += Vector3(6.0, 0.0, 0.0)
	holder.position = at + Vector3(0.0, 0.0, 2.0)
	var m: Node3D = KFightBody.new().take(holder, fig, "one", func(_x: float, _z: float) -> float: return 0.0)
	root.add_child(m)
	(cap.get("fallen") as Dictionary)[m] = {"m": m, "as": "out", "t_down": 0.0, "wake_at": INF, "thing": "", "lying": {}}
	return m


func _bind(fig: KCharFigure, kind: String) -> Node3D:
	var m := _fighter(fig)
	cap.call("bind", m, cap.call("add_restraint", kind, at, 0.7))
	return m


func _run(steps: int) -> void:
	for k in steps:
		cap.call("step", DT)


func _gone(m: Node3D) -> void:
	_skins.erase(m.get("fig"))
	(cap.get("walkers") as Array).clear()
	(m.get("holder") as Node3D).free()
	m.free()
	cap.call("_purge")


# ---- measures

func _off(a: Dictionary, b: Dictionary) -> float:
	var most := 0.0
	for n: String in a:
		most = maxf(most, (a[n] as Vector3).distance_to(b[n]))
	return most


## how the head stands to the chest, from their rest: degrees down, turned and tilted
func _nod(fig: KCharFigure) -> Vector3:
	var sk := fig.skeleton
	var turn := func(n: String) -> Basis:
		var b := sk.find_bone(n)
		return sk.get_bone_global_pose(b).basis.orthonormalized() * sk.get_bone_global_rest(b).basis.orthonormalized().inverse()
	var e := ((turn.call("Spine2") as Basis).inverse() * (turn.call("Head") as Basis)).get_euler()
	return Vector3(rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))


## the head's skin against the trunk's, felt for from the front: x the least air before the chest where the head is over it
## (INF: it is nowhere over it), y the deepest the head is in the trunk. Metres of a figure of size 1
func _skins_apart(fig: KCharFigure) -> Vector2:
	var sk := fig.skeleton
	var ch := sk.find_bone("Spine2")
	var C := Transform3D(sk.get_bone_global_pose(ch).basis.orthonormalized() * sk.get_bone_global_rest(ch).basis.orthonormalized().inverse(), sk.get_bone_global_pose(ch).origin).affine_inverse()
	var head := PackedVector3Array()
	var chest := {}
	for s: Array in _sampled(fig):
		var mi: MeshInstance3D = s[0]
		var M: Array[Transform3D] = []
		var of := PackedInt32Array()                # what carries it: 2 the head, 1 the neck, 0 the rest
		for k in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(k)
			M.append(C * sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(k))
			var o := 0
			while b >= 0 and o == 0:
				o = 2 if sk.get_bone_name(b) == "Head" else (1 if sk.get_bone_name(b) == "Neck" else 0)
				b = sk.get_bone_parent(b)
			of.append(o)
		var verts: PackedVector3Array = s[1]
		var bones: PackedInt32Array = s[2]
		var weights: PackedFloat32Array = s[3]
		var per := bones.size() / verts.size()
		for i in verts.size():
			var p := Vector3.ZERO
			var w := [0.0, 0.0, 0.0]
			for q in range(i * per, i * per + per):
				if weights[q] > 0.0:
					p += weights[q] * (M[bones[q]] * verts[i])
					w[of[bones[q]]] += weights[q]
			if w[2] > 0.9:
				head.append(p)
			elif w[0] > 0.98 and s[4][i] == "trunk" and absf(p.x) < 0.12:
				var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
				var z: Vector2 = chest.get(key, Vector2(-INF, INF))
				chest[key] = Vector2(maxf(z.x, p.z), minf(z.y, p.z))
	var out := Vector2(INF, 0.0)
	for p in head:
		var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
		if chest.has(key):
			var z: Vector2 = chest[key]
			if p.z > z.x - SUNK:
				out.x = minf(out.x, p.z - z.x)
			out.y = maxf(out.y, minf(z.x - p.z, p.z - z.y))
	return out
