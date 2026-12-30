extends RefCounted
## THE ROOM FOR VOTH (zone "envoys", in its own axes: x 8.2..18, z 8.4..21.0, 5 m high). They have a King at home who is the son of the sun, and does not grow old. The ambassador has
## brought a sun: a dish of gilt on the far wall, with one small lamp before it, and that lights the room. And before it, on a rail, hangs a black disc of glass from the volcano, ground flat.
## Every evening he draws it over, and every morning he takes it off again, before anybody is up. Over the middle of the room the ceiling does the same with the day: a black lid, and round
## it a ring of light. The walls are hung with black silk. One thing in here is violet

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")

const M := Vector2(13.1, 14.6)           # under the ring: the black block, and the white stone on it
const SUN := 2.55                        # so high the middle of the dish
const R := 1.86
const LID := 1.79                        # (a little smaller than it: something always remains)
const FAR := 2.98                        # so far it goes to the side
const EYE := 2.36                        # the hole in the ceiling
const SILK := "sk.#1b161d"
const LACQ := "lacq.k"
const DAY := Color(0.95, 0.97, 1.0)
const FIRE := Color(1.0, 0.76, 0.44)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where he has it at this hour, as a share of the way: 1 beside the sun, 0 before it. He is up at six
static func drawn(h: float) -> float:
	if h < 6.0:
		return 0.0
	if h < 6.25:
		return smoothstep(6.0, 6.25, h)
	return 1.0 - smoothstep(9.0, 21.5, h)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.voth", {"floor": {"key": "trav.f", "border": [[0.42, "porph"], [0.035, "gbeat"]]}, "bands": [[0.0, 1.04, "porph", 0.03], [1.04, 1.10, "gbeat", 0.034], [1.10, 99.0, "ta.#0f0c12"]],
		"door": {"g": {"head": "flat", "orders": [[0.20, -0.05, "porph"]], "rev": "porph"}}, "ceil": {"k": "none"}})
	_ring(z, k, r)
	# silk from the ceiling down to the stone, in folds as they come: he says that at Voth one does not look at a wall
	for j in 4:
		var w: Dictionary = r["walls"][j]
		Sets.on(z, r, j, func(L: float) -> void:
			var x := -L * 0.5
			for run: Vector2 in Rooms.clear_of(L, w["ops"], 1.10, 4.86, 0.06):
				folds(k, SILK, x + run.x, x + run.y, 1.115, 4.86)
			for op: Dictionary in w["ops"]:      # and over his door as well
				var up := float(op.get("y", 0.0)) + float(op["h"]) + 0.30
				if up < 4.4:
					folds(k, SILK, x + float(op["s"]) - Rooms.half(op) - 0.06, x + float(op["s"]) + Rooms.half(op) + 0.06, up, 4.86)
			k.tube("gbeat", PackedVector3Array([Vector3(x + 0.05, 4.885, 0.10), Vector3(-x - 0.05, 4.885, 0.10)]), 0.017, 9))
	Sets.on(z, r, 2, func(_L: float) -> void: _sun(z, k))
	_beds(z, k)
	# between them a black block; on it the one white thing
	k.bx("blk", M.x - 0.75, 0.0, M.y - 0.70, M.x + 0.75, 0.34, M.y + 0.70, 0.012, "b")
	k.sol_box(M.x - 0.75, 0, M.y - 0.70, M.x + 0.75, 0.34, M.y + 0.70)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(M.x, 0.34, M.y)))
	k.loft("cal", [[Cd.ring(4, 0.001), 0.0], [Cd.ring(4, 0.105), 0.15], [Cd.ring(4, 0.001), 0.30]], false)
	k.pop()
	z.probe(Vector3(13.1, 2.4, 14.7), Vector3(10.0, 5.2, 12.8), {"interior": true, "box": true, "off": Vector3(0, -0.8, -2.0)})
	z.thing({"id": "envoys.voth.sun", "p": Vector3(13.1, 2.5, 20.6), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.voth.stone", "p": Vector3(M.x, 0.5, M.y), "kind": "look", "reach": 2.4})
	z.thing({"id": "envoys.voth.ring", "p": Vector3(M.x, 4.2, M.y), "kind": "look", "reach": 4.4})


## silk that hangs as it was gathered: narrow folds and wide ones, sharp where they meet and round where they come out, and all of them deeper toward the foot
static func folds(k: Cd, key: String, x0: float, x1: float, y0: float, y1: float) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = hash([key, snappedf(x0, 0.01), snappedf(x1, 0.01), "folds"])
	var xs := PackedFloat32Array()
	var ds := PackedFloat32Array()
	var sl := PackedFloat32Array()
	var x := x0
	while x < x1 - 0.02:
		var p := g.randf_range(0.10, 0.20) if g.randf() < 0.55 else g.randf_range(0.20, 0.42)
		if x1 - x - p < 0.10:
			p = x1 - x
		var d := (0.045 + 0.24 * p) * g.randf_range(0.8, 1.2)
		var lean := g.randf_range(-0.35, 0.35)
		for i in 7:
			var t := i / 7.0
			xs.append(x + p * t)
			ds.append(d * pow(sin(PI * clampf(t + lean * t * (1.0 - t), 0.0, 1.0)), 0.8))
			sl.append(g.randf_range(-0.004, 0.004))
		x += p
	xs.append(x1)
	ds.append(0.0)
	sl.append(0.0)
	var rows: Array = []
	for j in 7:
		var v := j / 6.0      # (0 at the foot)
		var row := PackedVector3Array()
		for i in xs.size():
			var wide := lerpf(1.0, 0.42, pow(v, 0.7))
			row.append(Vector3(clampf(xs[i] + 0.05 * sin(v * 2.6 + xs[i] * 3.1) * ds[i] * 8.0 * (1.0 - v), x0, x1), lerpf(y0, y1, v), 0.018 + ds[i] * wide + sl[i]))
		rows.append(row)
	k.sheet(key, rows, false, 1.0)


## the day: over the ceiling a drum, as white as lime makes it, and glass round its top; and in the hole a black lid that does not quite fill it
static func _ring(z: Node3D, k: Cd, r: Dictionary) -> void:
	for q: PackedVector2Array in Rooms.cut(r["poly"], [Cd.ring(72, EYE, M)]):
		k.flat(LACQ, q, 5.0, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(M.x, 0.0, M.y)))
	k.lathe("gbeat", PackedVector2Array([v2(EYE + 0.05, 4.996), v2(EYE + 0.045, 4.975), v2(EYE, 4.970), v2(EYE - 0.012, 4.985), v2(EYE, 5.02)]), 96, 0.0, TAU, true)
	k.lathe("lime.w", PackedVector2Array([v2(EYE, 5.0), v2(EYE, 5.12)]), 96, 0.0, TAU, true)
	k.lathe("gl.frost", PackedVector2Array([v2(EYE, 5.12), v2(EYE, 6.35)]), 96, 0.0, TAU, true)
	k.flat("lime.w", Cd.ring(48, EYE + 0.02), 6.35, false)
	for i in 24:
		var a := TAU * (i + 0.5) / 24.0
		k.tube("iron", PackedVector3Array([Vector3(cos(a) * (EYE - 0.02), 5.10, sin(a) * (EYE - 0.02)), Vector3(cos(a) * (EYE - 0.02), 6.35, sin(a) * (EYE - 0.02))]), 0.013, 5)
	k.lathe("obs.k", PackedVector2Array([v2(1.90, 5.29), v2(1.985, 5.33), v2(2.0, 5.38), v2(1.96, 5.43), v2(0.0, 5.44)]), 96, 0.0, TAU, true)      # (rounded at its edge, as a lens is)
	k.flat("obs.k", Cd.ring(96, 1.90), 5.29, false)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		k.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.7, 5.42, sin(a) * 1.7), Vector3(cos(a) * 1.7, 6.35, sin(a) * 1.7)]), 0.014, 6)
	k.pop()
	Rooms.shade_top(z, r["poly"], 6.5)
	(z.sh as Cd).lathe_at("shade", M, PackedVector2Array([v2(EYE + 0.12, 4.98), v2(EYE + 0.12, 6.5)]), 48)      # (what comes through the glass comes as light, not as sun)
	z.area(Vector3(M.x, 5.22, M.y), Vector3.DOWN, 3.9, 3.9, DAY, 0.20, 10.0, {"role": "day", "gi": 1.5, "fog": 0.0, "spec": 0.0, "shadow": true, "name": "Ring"})
	for i in 4:      # (round the edge it comes down brighter)
		var a := PI * 0.5 * i
		z.spot(Vector3(M.x + cos(a) * 2.18, 6.2, M.y + sin(a) * 2.18), Vector3(M.x + cos(a) * 2.5, 0.0, M.y + sin(a) * 2.5), DAY, 0.6, 9.0, 34.0, {"role": "day", "edge": 1.6, "spec": 0.0, "fog": 0.8, "gi": 0.5})


## a dish as wide as two men are long, beaten out of one sheet; before it one lamp; and the disc
static func _sun(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, SUN, 0.40)))
	var b: Cd.Buf = k.buf("gsun")
	var was := b.v.size()
	k.lathe("gsun", PackedVector2Array([v2(R, 0.0), v2(1.70, -0.055), v2(1.40, -0.105), v2(1.0, -0.145), v2(0.5, -0.168), v2(0.0, -0.175)]), 96)      # (no deeper: behind it hangs the silk)
	for i in range(was, b.v.size()):      # (one sheet: no seam and no star in the middle)
		b.u[i] = v2(b.v[i].x, -b.v[i].y)
	k.lathe("gbeat", PackedVector2Array([v2(R, 0.0), v2(1.89, 0.012), v2(1.905, 0.0), v2(1.89, -0.02), v2(1.72, -0.085)]), 96)
	k.pop()
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		k.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.7, SUN + sin(a) * 1.7, 0.27), Vector3(cos(a) * 1.7, SUN + sin(a) * 1.7, 0.0)]), 0.02, 6)
	k.lathe_at("blk", v2(0, 2.1), PackedVector2Array([v2(0.0, 0.0), v2(0.26, 0.0), v2(0.27, 0.03), v2(0.08, 0.10), v2(0.045, 0.30), v2(0.045, 0.62), v2(0.16, 0.70), v2(0.17, 0.74), v2(0.0, 0.72)]), 24)
	k.lathe_at("g.flame", v2(0, 2.1), PackedVector2Array([v2(0.0, 0.72), v2(0.045, 0.75), v2(0.05, 0.80), v2(0.02, 0.88), v2(0.0, 0.92)]), 12)
	k.sol_cyl(Vector3(0, 0, 2.1), 0.22, 0.9)
	# the rail, on three brackets, with a stop at either end
	const RY := 4.66
	const OUT := 0.60
	k.tube("fe", PackedVector3Array([Vector3(-FAR - 1.05, RY, OUT), Vector3(FAR + 1.05, RY, OUT)]), 0.024, 10, true)
	for x: float in [-FAR - 0.95, -0.02, FAR + 0.95]:
		k.tube("fe", PackedVector3Array([Vector3(x, RY + 0.14, 0.0), Vector3(x, RY + 0.12, OUT - 0.10), Vector3(x, RY + 0.02, OUT)]), 0.014, 7)
	for s: float in [-1.0, 1.0]:
		k.ball("fe", Vector3(s * (FAR + 1.06), RY, OUT), 0.042, 12)
	var lid := Cd.new()
	lid.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	lid.lathe("obs.k", PackedVector2Array([v2(LID - 0.03, -0.022), v2(LID, -0.008), v2(LID, 0.008), v2(LID - 0.03, 0.022)]), 96)
	lid.flat("obs.k", Cd.ring(96, LID - 0.03), 0.022, true)
	lid.flat("obs.k", Cd.ring(96, LID - 0.03), -0.022, false)
	lid.pop()
	for s: float in [-1.0, 1.0]:      # it hangs by two hooks that run on wheels
		var top := sqrt(LID * LID - 0.64) - 0.05
		lid.tube("fe", PackedVector3Array([Vector3(s * 0.8, top, 0.0), Vector3(s * 0.8, RY - SUN - 0.03, 0.0)]), 0.011, 7)
		lid.bx("fe", s * 0.8 - 0.045, top - 0.09, -0.030, s * 0.8 + 0.045, top + 0.03, 0.030, 0.006)
		lid.lathe_z("fe", Vector3(s * 0.8, RY - SUN + 0.045, 0.0), 0.052, 0.020, 18)
	var node: Node3D = z.mover("Eclipse", lid, k.xf * Transform3D(Basis.IDENTITY, Vector3(FAR, SUN, OUT)), false)
	var base := node.position
	var along := (k.xf as Transform3D).basis.x
	# what light there is comes off the gilt that is not covered
	var S: Vector3 = (k.xf as Transform3D) * Vector3(0, 0.95, 2.1)
	var glow: Light3D = z.area((k.xf as Transform3D) * Vector3(0, SUN, 0.75), Vector3(0, 0, -1), 2.9, 2.9, Color(1.0, 0.72, 0.36), 1.45, 14.0, {"gi": 1.8, "fog": 0.5, "spec": 0.0, "name": "Dish"})
	z.spot(S, (k.xf as Transform3D) * Vector3(0, 2.7, 0), FIRE, 6.0, 5.0, 50.0, {"gi": 0.6, "fog": 0.0, "spec": 0.5, "flick": 0.4})
	z.omni(S + Vector3(0, 0.15, 0), Color(1.0, 0.70, 0.36), 0.55, 4.0, {"gi": 0.5, "fog": 0.2, "shadow": true, "flick": 0.4})
	var st := {"at": -1.0, "hand": -1.0, "until": 0.0, "t": 0.0, "e": glow.light_energy, "mid": glow.position}
	z.tick(func(dt: float) -> void:
		if z.host == null:
			return
		st["t"] += dt
		var want := drawn(float(z.host.sim_hour))
		if float(st["until"]) > float(st["t"]):
			want = float(st["hand"])
		var is_: float = st["at"]
		var now := want if is_ < 0.0 else move_toward(is_, want, dt * 0.22)
		if absf(now - is_) < 0.00004:
			return
		st["at"] = now
		var x := FAR * now
		node.position = base + along * (x - FAR)
		var bare := 1.0 - covered(x)
		glow.light_energy = float(st["e"]) * maxf(0.05, bare)
		glow.position = (st["mid"] as Vector3) - along * R * 0.75 * (1.0 - bare) * (1.0 if now > 0.02 else 0.0))
	z.thing({"id": "envoys.voth.lid", "p": (k.xf as Transform3D) * Vector3(FAR * 0.55, 1.55, OUT), "kind": "use", "reach": 2.9, "nodes": [node], "act": func() -> void:
		var is_: float = maxf(0.0, st["at"])
		st["hand"] = 0.0 if is_ > 0.5 else 1.0
		st["until"] = float(st["t"]) + 45.0})


## which share of the dish the disc hides when their middles are x apart
static func covered(x: float) -> float:
	if x >= R + LID:
		return 0.0
	if x <= R - LID:
		return LID * LID / (R * R)
	var a := acos(clampf((x * x + R * R - LID * LID) / (2.0 * x * R), -1.0, 1.0))
	var b := acos(clampf((x * x + LID * LID - R * R) / (2.0 * x * LID), -1.0, 1.0))
	return (R * R * (a - sin(2.0 * a) * 0.5) + LID * LID * (b - sin(2.0 * b) * 0.5)) / (PI * R * R)


## two beds, low, black, and their feet to the sun. On his lies the violet that at home is worn by one man, and lent by him
static func _beds(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(M.x + s * 3.30, 0.0, 14.1)))      # (its head to the north, at -z)
		k.bx(LACQ, -0.72, 0.0, -1.18, 0.72, 0.10, 1.18, 0.0, "b")
		k.bx(LACQ, -0.80, 0.10, -1.26, 0.80, 0.24, 1.26, 0.010)
		k.bx("gbeat", -0.803, 0.158, -1.263, 0.803, 0.170, 1.263, 0.0, "tb")
		for i in 3:      # the head goes up in steps, as everything does there
			k.bx(LACQ, -0.80 + 0.17 * i, 0.24 + 0.15 * i, -1.26, 0.80 - 0.17 * i, 0.39 + 0.15 * i, -1.14, 0.006)
			k.bx("gbeat", -0.80 + 0.17 * i, 0.384 + 0.15 * i, -1.263, 0.80 - 0.17 * i, 0.391 + 0.15 * i, -1.137, 0.0, "b")
		k.bx("wo.#1a171c", -0.66, 0.24, -1.12, 0.66, 0.40, 1.16, 0.045, "b")
		k.put(Parts.bolster(k, "sk.#2b2129", 0.095, 1.06, "gbeat"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.40, -0.94)))
		if s < 0.0:      # (his)
			_cover(k, "br.voth")
			k.bx("gbeat", 0.94, 0.0, -0.98, 1.20, 0.012, -0.72, 0.004, "b")      # a gilt tray on the floor: a cup, and what was eaten with it
			k.lathe_at("obs", v2(1.03, -0.86), PackedVector2Array([v2(0.026, 0.012), v2(0.040, 0.018), v2(0.043, 0.075), v2(0.039, 0.075), v2(0.034, 0.024), v2(0.0, 0.022)]), 18)
			k.lathe_at("food.date", v2(1.03, -0.86), PackedVector2Array([v2(0.036, 0.052), v2(0.0, 0.052)]), 14)
			k.push(Transform3D(Basis.IDENTITY, Vector3(1.13, 0.0, -0.82)))
			k.lathe("food.crust", PackedVector2Array([v2(0.045, 0.013), v2(0.052, 0.018), v2(0.038, 0.024), v2(0.0, 0.026)]), 16, 0.4, 4.6)
			k.pop()
		else:
			_cover(k, "wo.#231d22")
		for e: float in [-0.11, 0.11]:      # his boots, side by side
			var q := v2(s * -1.02 + e, 0.86 + 0.02 * e)
			k.taper("le.#1f1a1a", Cd.moved(Cd.rect2(-0.042, -0.12, 0.042, 0.13), q), 0.012, Cd.moved(Cd.rect2(-0.036, -0.10, 0.036, 0.02), q), 0.085, {})
			k.lathe_at("le.#1f1a1a", q + v2(0.0, -0.055), PackedVector2Array([v2(0.045, 0.07), v2(0.047, 0.20), v2(0.056, 0.33), v2(0.051, 0.33), v2(0.042, 0.20)]), 14)
		z.bed(Vector3(0, 0.41, 0.08), Vector3.BACK)
		k.sol_box(-0.80, 0.0, -1.26, 0.80, 0.42, 1.26)
		k.pop()
	z.thing({"id": "envoys.voth.bed", "p": Vector3(M.x - 3.30, 0.6, 14.3), "kind": "sit", "reach": 2.0})


## thrown back over the lower half of it, and it hangs down at the sides
static func _cover(k: Cd, key: String) -> void:
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for i in 25:
			var u := i / 24.0 * 2.0 - 1.0
			var a := absf(u) * 0.98
			var x := minf(a, 0.69) * signf(u)
			var y := 0.414 - maxf(0.0, a - 0.69) * 0.95 + 0.010 * sin(t * 9.0 + u * 5.0) + 0.016 * exp(-t * 7.0) * (1.0 + sin(u * 11.0))
			if a > 0.69:
				x += signf(u) * (0.012 + 0.022 * absf(sin(t * 12.0)))
			row.append(Vector3(x, y, lerpf(-0.10, 1.20, t) + 0.05 * sin(u * 2.6) * (1.0 - t)))
		rows.append(row)
	k.sheet(key, rows, false, -1.0, true)
