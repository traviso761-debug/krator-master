extends RefCounted
## INSIDE THE WALL (PLAN.md, section 5: "nobody who lives here uses the stairs"). In the tower's thickness runs a second stair, a side of the tower to a storey,
## against the hand like everything else: 1.3 m wide, tarred boards on the rooms' side and rough stone on the wind's, a felt runner so that nobody hears it. From each
## storey's lane a panel turns into its room, and a mask on the wall has holes for eyes.
## A storey's builder calls `build` once. Everything is worked out from bn_plan.gd: `lane` (its axes: one walks toward -z, the room on one's left hand at -x),
## `door` (where the panel stands in the room's own axes), `marks` (what the residents walk by).

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const DW := 0.95
const DH := 2.1
const HEAD := 2.36
const HW := 0.65
## how far along its lane each storey's panel is, where the flights begin, the tread's depth, and the steps before the landing half way (0: none)
const LANES := {
	2: {"door": 7.6, "from": 12.0, "run": 0.28, "first": 19},
	3: {"door": 3.4, "from": 11.8, "run": 0.28, "first": 17},
	4: {"door": 3.2, "from": 8.2, "run": 0.28, "first": 22},
	5: {"door": 6.2, "from": 10.0, "run": 0.28, "first": 17},
	6: {"door": 3.2, "from": 7.4, "run": 0.28, "first": 20},
	7: {"door": 2.8, "from": 3.3, "run": 0.27, "first": 24},
	8: {"door": -1.0, "from": 1.3, "run": 0.268, "first": 0, "end": 11.95, "under": [6.12, 8.62, 6.42]},
}
## (`under`: from here to there along the lane nothing of it may stand higher than this: over it goes the sill of the storey above. The Abbot's dawn window had sixty
## centimetres of this stair's boards standing in it, and from the stair one looked up into the window)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rise(n: int) -> float:
	return float(BnPlan.STOREYS[n + 1][0]) - float(BnPlan.STOREYS[n][0])


static func steps(n: int) -> int:
	return int(roundf(rise(n) / 0.1625))


## the lane's axes in the storey's: its origin in the corner it starts from, on the floor, in the middle of its width
static func axes(n: int) -> Transform3D:
	var h: PackedVector2Array = BnPlan.hollow(n)
	var a := (h[0] + h[1]) * 0.5
	var b := (h[2] + h[3]) * 0.5
	var d := (b - a).normalized()
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), W(a.x, 0, a.y))


static func length(n: int) -> float:
	var h: PackedVector2Array = BnPlan.hollow(n)
	return ((h[0] + h[1]) * 0.5).distance_to((h[2] + h[3]) * 0.5)


## its floor: [how far along, how high] at every place where it bends
static func bends(n: int) -> Array:
	var q: Dictionary = LANES[n]
	var m := steps(n)
	var r := rise(n) / m
	var run: float = q["run"]
	var u: float = q["from"]
	var out: Array = [V(0, 0), V(u, 0)]
	var a: int = q["first"]
	if a > 0:
		out.append(V(u + a * run, a * r))
		u += a * run + 1.25
		out.append(V(u, a * r))
	out.append(V(u + (m - a) * run, rise(n)))
	out.append(V(float(q.get("end", length(n))), rise(n)))
	return out


static func floor_at(b: Array, u: float) -> float:
	for i in b.size() - 1:
		var p: Vector2 = b[i]
		var q: Vector2 = b[i + 1]
		if u <= q.x or i == b.size() - 2:
			return lerpf(p.y, q.y, clampf((u - p.x) / maxf(q.x - p.x, 0.001), 0.0, 1.0))
	return 0.0


## the panel into storey n's room, in the room's axes: {p: its foot on the wall's face, yaw (it looks into the room), c: x or z along the wall, side}
static func door(n: int) -> Dictionary:
	if n == 8:      # (the white room's stands at the head of the flight below it: its own side is all paper)
		return {"side": "S", "c": 7.02, "yaw": PI, "p": W(7.02, 0, BnPlan.half_of(8))}
	var side: String = BnPlan.STOREYS[n][3]
	var a0 := float(BnPlan.STOREYS[n][2]) - BnPlan.SKIN
	var u: float = LANES[n]["door"]
	var h: float = BnPlan.half_of(n)
	match side:
		"W":
			return {"side": side, "c": u - a0, "yaw": PI * 0.5, "p": W(-h, 0, u - a0)}
		"S":
			return {"side": side, "c": u - a0, "yaw": PI, "p": W(u - a0, 0, h)}
		"E":
			return {"side": side, "c": a0 - u, "yaw": -PI * 0.5, "p": W(h, 0, a0 - u)}
	return {"side": side, "c": a0 - u, "yaw": 0.0, "p": W(a0 - u, 0, -h)}


## where its boards have an opening: how far along the lane [the storey's own panel, the one at the head of the flight, the pillar's door]
static func doors(n: int) -> Array:
	var out: Array = []
	if n != 8:
		out.append(float(LANES[n]["door"]))
	if n == 7:
		out.append(-(axes(7).affine_inverse() * W(7.02, 0, 9.2)).z)
	if n == 8:
		out.append(-(axes(8).affine_inverse() * W(8.0, 0, -1.0)).z)
	if n == 2:
		out.append(-(axes(2).affine_inverse() * W(-11.6, 0, BnPlan.HOLLOW.y)).z)
	return out


## for the residents: [corner, before the panel, foot, landing, head, end], in the storey's axes
static func marks(n: int) -> Array:
	var x := axes(n)
	var out: Array = []
	var b := bends(n)
	var us: Array = [0.65]
	if n != 8:
		us.append(float(LANES[n]["door"]))
	for i in range(1, b.size() - 1):
		us.append((b[i] as Vector2).x)
	us.append((b[b.size() - 1] as Vector2).x - (0.5 if n == 8 else 0.0))
	for u: float in us:
		out.append(x * W(0, floor_at(b, u), -u))
	return out


## all of it. face: Callable(kit, side) for the panel (P.pivot); o: prompt, back, sub, name, when, no, then (P.pivot's), peep: Array of {u, eye, at, title, text} (a pair
## of holes at that place along the lane; eye and at in the room's axes), dress: Array of [what, u, side (-1 the room's, 1 the stone's)], lamps: Array of u, hue
## a lane is a metre and a third wide, and one goes with one's nose to its boards: they are a hand wide here, not two, and no two lengths of them have the same knots
static func _stuffs(z: Node3D) -> void:
	var m: RefCounted = z.get("mats")
	BnMats.variant(m, "n.tar", "n.tarw", {"tile": 0.74, "nscale": 0.65, "loose": true})
	BnMats.variant(m, "n.beam", "n.beamw", {"tile": 0.70, "nscale": 0.65, "loose": true})
	BnMats.variant(m, "g.oil", "g.peep", {"energy": 0.42})      # (what comes through a hole as wide as an eye, on the stone across the way)
	if (m.get("added") as Dictionary).has("f.hands"):
		BnMats.again(m, "f.hands")
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_tread.gdshader")
	for q: Array in [["kind", 0], ["col", Vector3(0.165, 0.097, 0.051)], ["k", 0.92], ["rough", 0.44]]:
		s.set_shader_parameter(q[0], q[1])
	m.call("add", "f.hands", {"mat": s, "cast": false, "gi": Color(0, 0, 0)})


static func build(z: Node3D, k: Kit, n: int, face: Callable, o := {}) -> void:
	_stuffs(z)
	var x := axes(n)
	var b := bends(n)
	var L: float = (b[b.size() - 1] as Vector2).x
	var top := rise(n)
	k.push(x)
	_walls(k, n, b, L, top)
	_floors(k, n, b)
	_timber(k, n, b, L)
	_hands(k, n, b, L)
	_cord(k, b, L)
	for q: Array in o.get("dress", []):
		_dress(k, q[0], q[1], q[2], floor_at(b, q[1]))
	var host: Node = z.get("host")
	var us: Array = o.get("lamps", [])
	if us.is_empty():
		us = _lamps(L, o.get("dress", []))
	for u: float in us:
		var y := floor_at(b, u)
		k.push(k.at(W(HW - 0.02, y + 1.62, -u), -PI * 0.5))
		k.bx("n.iron", -0.10, -0.06, 0.0, 0.10, -0.045, 0.17, 0.003)
		k.bx("n.iron", -0.07, -0.045, 0.0, 0.07, 0.14, 0.008, 0.002, "n")
		k.pop()
		O.light_butter(k, W(HW - 0.12, y + 1.575, -u), 0.0, 1.0)
		var lamp: Light3D = z.call("omni", x * W(HW - 0.30, y + 1.86, -u), Color(1.0, 0.76, 0.48), 0.85, 4.6, {"shadow": false, "fog": 0.25, "spec": 0.35, "att": 1.0})
		# (what is at a lane's foot is the storey's below, its leaf and its frame, and is seen from here; and the last of all comes out at the Abbot's)
		if u == us[0]:
			z.call("lights_too", lamp, ["s%d" % (n - 1) if n > 2 else "kora"])
		if n >= 7 and u == us[us.size() - 1]:
			z.call("lights_too", lamp, ["s%d" % (n + 1)])
	# and between every two of them a wick on the floor at the stone's foot: it shows the next step, and what sort of stone it is
	for i in us.size() - 1:
		var q := _tread(n, b, _bay((float(us[i]) + float(us[i + 1])) * 0.5, L, (o.get("dress", []) as Array).filter(func(d: Array) -> bool: return float(d[2]) > 0.0)))
		O.light_butter(k, W(HW - 0.15, q.y, -q.x), 0.6 * i, 0.72)
		z.call("omni", x * W(HW - 0.24, q.y + 0.30, -q.x), Color(1.0, 0.72, 0.42), 0.42, 2.9, {"shadow": false, "fog": 0.15, "spec": 0.10, "att": 1.0, "nogi": true})
	for q: Dictionary in o.get("peep", []):
		_peep(z, k, x, n, q)
	k.pop()
	if n != 8 and n < 8:
		# where it goes on: a leaf in the next storey's colour, with a felt edge
		var nx: String = BnPlan.STOREYS[n + 1][4]
		P.gates(z, "Wall%d" % n, x * Transform3D(Basis.IDENTITY, W(0, top, -L + 0.05)), 2.0 * HW - 0.16, 2.12, {"hue": nx if nx != "black" else "none", "one": true, "near": 1.3, "sound": 0.25})
		k.push(x)
		for s: float in [-1.0, 1.0]:
			k.sb("n.beamw", minf(s * HW, s * (HW - 0.08)), top, -L - 0.02, maxf(s * HW, s * (HW - 0.08)), top + HEAD, -L + 0.12, 0.006, "b")
		k.bx("n.beamw", -HW, top + 2.13, -L - 0.02, HW, top + HEAD, -L + 0.12, 0.006)
		k.pop()
	if n != 8:
		panel(z, k, n, face, o)
	# the eye is used to the dark in there before the foot is on the second step: what no lamp reaches is grey and not black
	var h: PackedVector2Array = BnPlan.hollow(n)
	var r := Rect2(h[0], Vector2.ZERO)
	for p: Vector2 in h:
		r = r.expand(p)
	z.set_meta("lane", [{"box": AABB(W(r.position.x, -0.5, r.position.y), W(r.size.x, top + HEAD + 0.6, r.size.y)), "exp": 1.0, "eye": 1.15, "fog": 4.0, "gif": 0.12, "amb": 0.34, "ambc": Color(0.42, 0.50, 0.72), "sky": false, "pane": false}])
	if host == null:
		push_warning("wallway without a host")


## four small lamps a storey, each in the middle of a bay and never in a coat, so that from every one of them one sees the next. (There were three, eleven metres apart: whoever
## came up here without knowing the way stood in the dark between two of them)
static func _lamps(L: float, dress: Array) -> Array:
	var bays := int(floorf((L - 1.0 - 2.23) / 1.62))
	var hung := dress.filter(func(q: Array) -> bool: return float(q[2]) > 0.0 and str(q[0]) in ["cloaks", "ropes", "faces", "ladder"])
	return range(4).map(func(i: int) -> float: return _bay(2.23 + 1.62 * roundi(i * bays / 3.0), L, hung))


## the middle of the bay nearest to u in which nothing of `there` ([what, how far along, ..]) is in the way
static func _bay(u: float, L: float, there: Array) -> float:
	var bays := int(floorf((L - 1.0 - 2.23) / 1.62))
	var j := roundi((u - 2.23) / 1.62)
	for d: int in [0, -1, 1, -2, 2]:
		var v := 2.23 + 1.62 * clampi(j + d, 0, bays)
		if not there.any(func(q: Array) -> bool: return absf(float(q[1]) - v) < 0.78):
			return v
	return 2.23 + 1.62 * j


## the tread that is there: [the middle of it along the lane, its top]
static func _tread(n: int, b: Array, u: float) -> Vector2:
	for i in b.size() - 1:
		var p: Vector2 = b[i]
		var q: Vector2 = b[i + 1]
		if u <= q.x:
			if absf(p.y - q.y) < 0.001:
				return V(u, p.y)
			var run: float = LANES[n]["run"]
			var j := floorf((u - p.x) / run)
			return V(p.x + run * (j + 0.5), p.y + rise(n) / steps(n) * (j + 1.0))
	return V(u, (b[b.size() - 1] as Vector2).y)


## the way from the lane into the room, and the panel in it
static func panel(z: Node3D, k: Kit, n: int, face: Callable, o := {}) -> void:
	_stuffs(z)
	var d := door(n)
	var g := Transform3D(Basis(Vector3.UP, float(d["yaw"])), d["p"])
	var q0 := axes(n).affine_inverse() * (d["p"] as Vector3)      # (how far the room's wall is from the middle of the lane, which leans: 1.06 m in one storey, 0.80 in the next)
	var deep: float = o.get("deep", absf(q0.x) - HW + 0.012)
	k.push(g)
	for s: float in [-1.0, 1.0]:      # (boards with a back to them: the lane leans, and past the end of this lining one saw the backs of its faces)
		k.bx("n.tarw", minf(s * DW * 0.5, s * (DW * 0.5 + 0.035)), 0.0, -deep, maxf(s * DW * 0.5, s * (DW * 0.5 + 0.035)), DH + 0.035, 0.0, 0.0, "bs")
		k.sol_box(minf(s * DW * 0.5, s * (DW * 0.5 + 0.3)), 0.0, -deep, maxf(s * DW * 0.5, s * (DW * 0.5 + 0.3)), DH, -0.02)
	k.bx("n.tarw", -DW * 0.5, DH, -deep, DW * 0.5, DH + 0.035, 0.0, 0.0, "ews")
	k.flat("f.boardk", PackedVector2Array([V(-DW * 0.5, -deep - 0.06), V(DW * 0.5, -deep - 0.06), V(DW * 0.5, 0.0), V(-DW * 0.5, 0.0)]), 0.004)
	k.sol_box(-DW * 0.5 - 0.3, -0.4, -deep - 0.2, DW * 0.5 + 0.3, 0.0, 0.05)
	k.pop()
	var w := {"t": 0.10, "prompt": "Push the wall", "back": "Push the panel", "name": "A panel that gives", "hidden": true, "stands": true}
	w.merge(o, true)
	P.pivot(z, "Panel%d" % n, g * Transform3D(Basis.IDENTITY, W(0, 0.004, -0.055)), DW - 0.01, DH - 0.012, face, w)


static func _walls(k: Kit, n: int, b: Array, L: float, top: float) -> void:
	var y1 := top + HEAD + 0.1
	# the stone the wind is behind; the back of the corner
	var un: Array = LANES[n].get("under", [])
	_along(k, "n.rub", HW, 0.35, 0.0, L, b, [], {"at": V(0, -L * 0.5)}, un)
	k.wall("n.rub", V(-HW, 0.0), V(HW, 0.0), 0.35, -0.2, HEAD + 0.1 if n > 2 else HEAD + 0.1, [], {"at": V(0, -1.0)})
	# boards toward the room: from where the last lane came in
	var ops: Array = []
	var from := 1.3 if n > 2 else 0.0
	var u: float = LANES[n]["door"]
	if n != 8:
		ops.append({"s": u - from, "w": DW + 0.02, "h": DH + 0.01, "y": 0.0, "nosill": true})
	if n == 7:      # (the white room's own panel, at the head of this flight. A sill is counted from the kit's own floor, not from the wall's foot)
		var c := axes(7).affine_inverse() * W(7.02, 0, 9.2)
		ops.append({"s": -c.z - from, "w": DW + 0.04, "h": DH + 0.01, "y": top, "nosill": true})
	if n == 8:
		var c := axes(8).affine_inverse() * W(8.0, 0, -1.0)
		ops.append({"s": -c.z - from, "w": DW + 0.04, "h": DH + 0.01, "y": top, "nosill": true})
		k.wall("n.rub", V(-HW, -L), V(HW, -L), 0.3, top - 0.2, y1, [], {"at": V(0, 0)})
	if n == 2:      # it begins at the pillar's head: bn_z_kora.gd's upper door, which has its frame there
		var c := axes(2).affine_inverse() * W(-11.6, 0, BnPlan.HOLLOW.y)
		ops.append({"s": -c.z - from, "w": 1.10, "h": 2.20, "y": 0.0, "nosill": true})
	_along(k, "n.tarw", -HW, 0.12, from, L, b, ops, {"at": V(0, -L * 0.5), "revkey": "n.tarw"}, un)
	# over one's head: boards, a hand above the tallest hood
	for i in b.size() - 1:
		var p: Vector2 = b[i]
		var q: Vector2 = b[i + 1]
		if un.is_empty() or q.x <= float(un[0]) or p.x >= float(un[1]):
			k.quad("n.tarw", W(HW, p.y + HEAD, -p.x), W(-HW, p.y + HEAD, -p.x), W(-HW, q.y + HEAD, -q.x), W(HW, q.y + HEAD, -q.x), Vector3.DOWN)
			continue
		var cap: float = un[2]      # (up with the stair as far as the sill, level under it, and behind it up again at one step)
		var us: Array = [p.x, q.x]
		var m := inverse_lerp(p.y, q.y, cap - HEAD)
		for e: float in [float(un[0]), float(un[1]), lerpf(p.x, q.x, m)]:
			if e > p.x + 0.01 and e < q.x - 0.01:
				us.append(e)
		us.sort()
		for j in us.size() - 1:
			var u0: float = us[j]
			var u1: float = us[j + 1]
			var low := (u0 + u1) * 0.5 > float(un[0]) and (u0 + u1) * 0.5 < float(un[1])
			var h0 := floor_at(b, u0) + HEAD
			var h1 := floor_at(b, u1) + HEAD
			if low:
				h0 = minf(h0, cap)
				h1 = minf(h1, cap)
			k.quad("n.tarw", W(HW, h0, -u0), W(-HW, h0, -u0), W(-HW, h1, -u1), W(HW, h1, -u1), Vector3.DOWN)
		var over := floor_at(b, float(un[1])) + HEAD
		if over > cap + 0.01:
			k.quad("n.beamw", W(-HW, cap, -float(un[1])), W(HW, cap, -float(un[1])), W(HW, over, -float(un[1])), W(-HW, over, -float(un[1])), Vector3.FORWARD)


## one of its two walls, in lengths of two metres, each as high as the stair is there and no higher: over it lies the next storey, with doors and windows of its own
static func _along(k: Kit, key: String, x: float, t: float, from: float, L: float, b: Array, ops: Array, o: Dictionary, un := []) -> void:
	var u := from
	while u < L - 0.01:
		var v := u + 1.9
		var low := false
		if not un.is_empty():      # (a length begins and ends where the sill over it does)
			for e: float in [float(un[0]), float(un[1])]:
				if u < e - 0.01 and v > e - 0.3:
					v = e
			low = u > float(un[0]) - 0.02 and v < float(un[1]) + 0.02
		for q: Dictionary in ops:      # (never through a door)
			var m: float = from + float(q["s"])
			if absf(v - m) < float(q["w"]) * 0.5 + 0.25:
				v = m + float(q["w"]) * 0.5 + 0.25
		if L - v < 0.7:
			v = L
		var mine: Array = []
		var y := maxf(floor_at(b, u), floor_at(b, v)) + HEAD + 0.1
		for q: Dictionary in ops:
			var m: float = from + float(q["s"])
			if m > u and m < v:
				mine.append(q.merged({"s": m - u}, true))
				y = maxf(y, float(q["y"]) + float(q["h"]) + 0.2)
		if low:
			y = minf(y, float(un[2]) + 0.005)
		k.wall(key, V(x, -u), V(x, -v), t, -0.2, y, mine, o)
		u = v


## going up one has the rooms on one's left hand, and there, at the height of the hip, a hundred left hands have rubbed the tar off the boards in forty years: a pale line from
## the foot of the stair to its head, which is what one follows where the lamps leave off
static func _hands(k: Kit, n: int, b: Array, L: float) -> void:
	var cuts: Array = doors(n).map(func(c: float) -> Vector2: return V(c - 0.66, c + 0.66))
	cuts.append(V(L - 0.12, L + 1.0))
	cuts.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	var u0 := 1.42 if n > 2 else 0.12
	for c: Vector2 in cuts:
		var u1 := minf(c.x, L - 0.12)
		if u1 - u0 > 0.5:
			var us: Array = b.map(func(p: Vector2) -> float: return p.x).filter(func(u: float) -> bool: return u > u0 + 0.05 and u < u1 - 0.05)
			for j in int(ceil((u1 - u0) / 0.4)) + 1:
				us.append(minf(u0 + 0.4 * j, u1))
			us.sort()
			var q := k.buf("f.hands")
			var i0 := q.v.size()
			for u: float in us:
				for e: float in [-1.0, 1.0]:
					q.v.append(k.xf * W(-HW + 0.0035, floor_at(b, u) + 1.03 + 0.105 * e, -u))
					q.n.append((k.xf.basis * Vector3.RIGHT).normalized())
					q.t.append_array(PackedFloat32Array([0.0, 0.0, 1.0, 1.0]))
					q.u.append(V(e, minf(u - u0, u1 - u)))
			for j in us.size() - 1:
				var i := i0 + j * 2
				q.i.append_array(PackedInt32Array([i, i + 3, i + 2, i, i + 1, i + 3]))
		u0 = maxf(u0, c.y)


static func _floors(k: Kit, n: int, b: Array) -> void:
	var m := steps(n)
	var r := rise(n) / m
	var run: float = LANES[n]["run"]
	var a: int = LANES[n]["first"]
	for i in b.size() - 1:
		var p: Vector2 = b[i]
		var q: Vector2 = b[i + 1]
		if absf(p.y - q.y) < 0.001:
			var poly := PackedVector2Array([V(-HW, -q.x), V(HW, -q.x), V(HW, -p.x), V(-HW, -p.x)])
			k.flat("f.boardk", poly, p.y)
			k.sol_floor(poly, p.y, 0.3)
			k.bx("n.felt", -0.34, p.y, -q.x, 0.34, p.y + 0.012, -p.x, 0.004, "b")
			if i == 0 and n > 2:      # (the corner reaches under the lane that comes in from the side)
				k.sol_floor(PackedVector2Array([V(-HW - 0.2, -1.3), V(-HW, -1.3), V(-HW, 0), V(-HW - 0.2, 0)]), 0.0, 0.3)
		else:
			var s := a if i == 1 and a > 0 else m - a
			k.stair("n.beamw", 0.0, p.y, -p.x, 2.0 * HW, r, run, s, {"nose": "n.bone"})      # (a rib of bone along every edge: it takes what light there is)
			for j in s:
				k.bx("n.felt", -0.34, p.y + r * (j + 1), -p.x - run * (j + 1) + 0.01, 0.34, p.y + r * (j + 1) + 0.010, -p.x - run * j + 0.012, 0.004, "b")


## frames of squared timber, a pace and a half apart, that hold the boards off the stone
static func _timber(k: Kit, n: int, b: Array, L: float) -> void:
	var u := 1.42
	var j := 0
	var free := doors(n)
	var un: Array = LANES[n].get("under", [])
	while u < L - 0.4:
		var y := floor_at(b, u)
		var yb := minf(y, floor_at(b, u - 0.1)) - 0.05
		var top := y + HEAD
		var sill := not un.is_empty() and u > float(un[0]) - 0.06 and u < float(un[1]) + 0.06
		if sill:
			top = minf(top, float(un[2]))
		for s: float in [-1.0, 1.0]:      # (never a post in a doorway: every one of the seven panels had one before it, a hand from its middle)
			if s < 0.0 and free.any(func(d: float) -> bool: return absf(d - u) < DW * 0.5 + 0.12):
				continue
			k.bx("n.beamw", minf(s * HW, s * (HW - 0.075)), yb, -u - 0.055, maxf(s * HW, s * (HW - 0.075)), top, -u + 0.055, 0.008, "b")
		if sill and top < y + HEAD - 0.02:      # (under the sill there is no room for a beam as well)
			u += 1.62
			j += 1
			continue
		k.bx("n.beamw", -HW, y + HEAD - 0.16, -u - 0.055, HW, y + HEAD + (0.0 if sill else 0.06), -u + 0.055, 0.008, "t")
		for s: float in [-1.0, 1.0]:      # a brace in each corner
			k.push(Transform3D(Basis(Vector3.BACK, s * 0.78), W(s * (HW - 0.18), y + HEAD - 0.24, -u)))
			k.bx("n.beamw", -0.14, -0.03, -0.035, 0.14, 0.03, 0.035, 0.004)
			k.pop()
		u += 1.62
		j += 1


## the cord with the bells: from the kitchen to the last floor, along the boards at the height of a hand
static func _cord(k: Kit, b: Array, L: float) -> void:
	var pts := PackedVector3Array()
	var u := 1.42
	while u < L:
		var y := floor_at(b, u) + 1.92
		pts.append(W(-HW + 0.10, y, -u))
		if u + 0.81 < L:
			pts.append(W(-HW + 0.10, floor_at(b, u + 0.81) + 1.885, -u - 0.81))
		u += 1.62
	if pts.size() > 1:
		k.tube("n.ropek", pts, 0.006, 5)
	for i in range(1, pts.size() - 1, 6):
		k.push(k.at(pts[i]))
		k.lathe("n.brz", PackedVector2Array([V(0.0, -0.040), V(0.030, -0.080), V(0.036, -0.082), V(0.028, -0.075), V(0.018, -0.045), V(0.012, -0.024), V(0.0, -0.022)]), 12)
		k.ball("n.iron", W(0, -0.078, 0), 0.008, 6)
		k.pop()


static func _peep(z: Node3D, k: Kit, x: Transform3D, n: int, q: Dictionary) -> void:
	var u: float = q["u"]
	var y := floor_at(bends(n), u) + 1.52
	k.push(k.at(W(-HW + 0.001, y, -u), PI * 0.5))
	O.slab(k, "n.lac", PackedVector2Array([V(-0.17, -0.13), V(0.17, -0.13), V(0.17, 0.10), V(-0.17, 0.10)]), 0.0, 0.028)
	for s: float in [-1.0, 1.0]:
		k.lathe_z("n.iron", W(s * 0.042, 0, 0.029), 0.021, 0.012, 14)
		k.lathe_z(str(q.get("light", "g.oil")), W(s * 0.042, 0, 0.0365), 0.012, 0.006, 12)
	k.bx("n.hide", -0.15, 0.055, 0.027, 0.15, 0.085, 0.052, 0.008, "n")
	k.pop()
	# the room's light comes in through them, two threads of it across the way, and on the stone it is two coins. One walks through them
	for s: float in [-1.0, 1.0]:
		_ray(z, x * W(-HW + 0.04, y, -u - s * 0.042), x * W(HW - 0.004, y - 0.012, -u - s * 0.047), int(n * 2 + s))
		k.push(k.at(W(HW - 0.003, y - 0.012, -u - s * 0.047), -PI * 0.5))
		k.lathe_z("g.peep", W(0, 0, 0.0), 0.017, 0.002, 14)
		k.pop()
	var bx := x * AABB(W(-HW - 0.05, y - 0.15, -u - 0.19), W(0.14, 0.27, 0.38))
	z.call("lean", x * W(-HW + 0.06, y, -u), q["eye"], q["at"], "Put your eyes to the holes", str(q.get("sub", "The leather is worn, and warm")), q["title"], q["text"], {"reach": 1.6, "box": [bx.position.x, bx.position.y, bx.position.z, bx.end.x, bx.end.y, bx.end.z]})


## a thread of light in dusty air, from a to b (the zone's axes)
static func _ray(z: Node3D, a: Vector3, b: Vector3, own: int) -> void:
	if not KFxSwitch.on("sn_shafts"):
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([W(-1, 0, 0), W(1, 0, 0), W(1, 1, 0), W(-1, 1, 0)])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_ray.gdshader")
	for q: Array in [["hue", Vector3(0.24, 0.135, 0.055)], ["own", float(own)], ["wide", 0.030], ["core", 0.0042]]:
		m.set_shader_parameter(q[0], q[1])
	var mi := MeshInstance3D.new()
	mi.name = "PeepRay%d" % own
	mi.mesh = am
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.visibility_range_end = 30.0
	var d := b - a
	mi.transform = Transform3D(Basis(d.normalized().cross(Vector3.UP).normalized() * 0.05, d, Vector3.UP * 0.05), a)
	z.add_child(mi)


## what hangs and stands along it
static func _dress(k: Kit, what: String, u: float, s: float, y: float) -> void:
	k.push(k.at(W(s * (HW - 0.005), y, -u), -s * PI * 0.5))
	match what:
		"cloaks":      # black coats on pegs, each with its hood over the peg
			k.bx("n.beamw", -0.62, 1.70, 0.0, 0.62, 1.78, 0.030, 0.004, "n")
			for j in 4:
				var xx := -0.45 + 0.30 * j
				k.bx("n.iron", xx - 0.006, 1.72, 0.03, xx + 0.006, 1.735, 0.10, 0.002)
				var rows: Array = []
				for r in 9:
					var t := r / 8.0
					var row := PackedVector3Array()
					for c in 13:
						var a := lerpf(-1.75, 1.75, c / 12.0)
						var w := lerpf(0.035, 0.125, smoothstep(0.0, 0.5, t))
						row.append(W(xx + sin(a) * (w + 0.010 * sin(c * 2.1 + j)), 1.755 - (1.18 + 0.05 * (j % 3)) * t, 0.035 + 0.085 * smoothstep(0.0, 0.3, t) * maxf(0.0, cos(a)) + 0.012 * sin(c * 1.7 + j * 2.0) * t))
					rows.append(row)
				k.sheet("c.wool" if j % 3 else "c.black", rows, false, -1.0, true)
		"ropes":
			for j in 3:
				k.put(P.rope(k, 0.17 + 0.015 * j), k.at(W(-0.44 + 0.44 * j, 1.62, 0.01)))
		"faces":      # blank faces on a shelf, for whoever goes out by the gate
			k.bx("n.beamw", -0.62, 1.30, 0.0, 0.62, 1.325, 0.15, 0.003, "n")
			for j in 4:
				k.put(S.part(k, "face", {"skin": "s.porc", "tie": "s.black"}, 14.0), Transform3D(Basis(Vector3.UP, 0.25 * (P.h1(j, 5) - 0.5)) * Basis(Vector3.RIGHT, -0.22), W(-0.45 + 0.30 * j, 1.325 + 0.115, 0.085)))
		"shoes":      # felt soles, in pairs
			for r in 2:
				k.bx("n.beamw", -0.55, 0.16 + 0.24 * r, 0.0, 0.55, 0.18 + 0.24 * r, 0.16, 0.003, "n")
				for j in 5:
					k.push(k.at(W(-0.44 + 0.215 * j, 0.18 + 0.24 * r, 0.02), 0.1 * (P.h1(j, r) - 0.5)))
					for t: float in [-0.042, 0.042]:
						k.bx("n.felt", t - 0.036, 0.0, 0.0, t + 0.036, 0.042, 0.135, 0.016, "b")
					k.pop()
		"brooms":
			for j in 2:
				k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.13) * Basis(Vector3.BACK, 0.06 - 0.12 * j), W(-0.14 + 0.30 * j, 0.0, 0.23)))
		"chest":
			k.put(P.chest(k, 0.72, 0.30, 0.34, "n.lac"), k.at(W(0, 0, 0.17)))
		"marks":      # how tall the novices were, year by year: a knife's cuts in the post, and a name to each
			for j in 14:
				var yy := 0.92 + 0.055 * j + 0.02 * P.h1(j, 2)
				k.bx("n.pale", -0.07, yy, 0.0, -0.07 + 0.05 + 0.03 * P.h1(j, 7), yy + 0.0035, 0.004, 0.0, "n")
				k.bx("n.pale", 0.02, yy - 0.004, 0.0, 0.05 + 0.03 * P.h1(j, 8), yy + 0.004, 0.0035, 0.0, "n")
		"ladder":
			for q: float in [-0.16, 0.16]:
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.07), W(q, 0.0, 0.17)))
				k.bx("n.pale", -0.018, 0.0, -0.022, 0.018, 2.2, 0.022, 0.004)
				k.pop()
			for j in 7:
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.07), W(0, 0, 0.17)))
				k.bx("n.pale", -0.15, 0.25 + 0.29 * j, -0.014, 0.15, 0.285 + 0.29 * j, 0.014, 0.003)
				k.pop()
	k.pop()
