extends RefCounted
## THE COURT MINT AND THE TREASURER'S ROOM (2026-12-24), the rest of cd_z_mint.gd. The mint is black with soot to as high as a hand reaches, and whoever has
## worked in it has left a hand there; the strips the coins were bitten out of hang like lace before the fire, and the fire comes through them in dots; the
## press is a gilded face from its nose to its chin, and it has teeth. The Treasurer's room is papered, ceiling and all, with money that is worth nothing; the
## bed stands in a strong chest, and the shelves keep one of everything that ever was enough.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const WARM := Color(1.0, 0.76, 0.48)
const FIRE := Color(1.0, 0.46, 0.14)
const DAY := Color(1.0, 0.97, 0.90)
const SOOT := "pt.#17110e"
const HEARTHS := [Vector2(13.4, 9.6), Vector2(17.8, 9.6)]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the mint
static func press(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.04, "iron"]], "rev": "pt.#4a2a1e", "deep": 0.5, "open": true, "sill": "cu.sl"}
	var east: Array = []
	for x: float in [-2.475, 2.125]:
		east.append(pane.merged({"x": x, "y": 2.4, "w": 1.1, "h": 1.7, "lamp": [DAY, 0.42, 7.0, 1.0]}))
	var north: Array = []
	for x: float in [3.5, 8.1]:
		north.append(pane.merged({"x": x, "y": 2.4, "w": 1.1, "h": 1.7, "lamp": [DAY, 0.42, 7.0, 1.0]}))
	var r := Rooms.dress(z, "mint.press", {"floor": {"key": "bas", "border": [[0.45, "cu.bk"]]}, "bands": [[0.0, 2.40, SOOT], [2.40, 99.0, "pt.#dba53f"]],
		"door": {"o": {"head": "trap", "orders": [[0.20, -0.04, "iron"], [0.04, 0.03, "gilt.2"]], "rev": "cu.sl", "sill": "cu.sl"}},
		"ceil": {"k": "beams", "beam": "pt.#1d1512", "bracket": "pt.#1d1512", "gold": "iron", "gap": 1.57, "board": "pt.#a06a30", "h": 0.40, "w": 0.28}}, {"win": {1: east, 0: north}})
	_hands(k, r)
	for j in 2:
		_furnace(z, k, HEARTHS[j], j)
	_lace(z, k)
	_teeth(z, k)
	_work(z, k, r)
	for s: float in [-2.3, 2.3]:
		Sets.arm(z, r, 3, s, 1.75, 0.75, 6.5, {"key": "iron", "role": {}, "glow": "g.oil"})
	z.probe(Vector3(11.0, 2.8, 12.8), Vector3(22.2, 6.0, 10.6), {"interior": true, "box": true, "off": Vector3(-1.5, -0.8, 0)})
	z.thing({"id": "press.hands", "p": Vector3(11.0, 2.5, 17.8), "kind": "look", "reach": 4.0})


## the edge of the soot: a hand of everybody's who ever worked here, a grain of gold in its palm
static func _hands(k: Cd, r: Dictionary) -> void:
	var h := Craft.sign_of(k, 0, SOOT, 0.115, 0.004, "gilt.2")
	for w: Dictionary in r["walls"]:
		if w.is_empty():
			continue
		k.push(w["fr"])
		var n := floori(float(w["L"]) / 0.245)
		for i in n:
			var s := (i + 0.5) * float(w["L"]) / n
			var may := true
			for op: Dictionary in w["ops"]:
				if absf(s - float(op["s"])) < float(op["w"]) * 0.5 + 0.38 and float(op.get("y", 0.0)) < 2.75 and float(op.get("y", 0.0)) + float(op["h"]) > 2.1:
					may = false
			if may:
				k.put(h, Transform3D(Basis(Vector3.BACK, 0.22 * sin(i * 2.7)).scaled(Vector3.ONE * (0.92 + 0.14 * sin(i * 1.3 + 1.0))), Vector3(s, 2.475 + 0.035 * sin(i * 4.1), 0.001)))
		k.pop()


static func _furnace(z: Node3D, k: Cd, c: Vector2, j: int) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("brkr", PackedVector2Array([v2(1.04, 0.0), v2(1.04, 0.14), v2(0.94, 0.16), v2(0.90, 0.98), v2(0.99, 1.02), v2(0.99, 1.10), v2(0.60, 1.10)]), 12)
	k.lathe("iron", PackedVector2Array([v2(0.945, 0.50), v2(0.955, 0.51), v2(0.955, 0.57), v2(0.945, 0.58)]), 12)
	k.lathe(SOOT, PackedVector2Array([v2(0.60, 1.10), v2(0.55, 0.86)]), 24)
	k.lathe("g.ember", PackedVector2Array([v2(0.56, 0.87), v2(0.32, 0.95), v2(0.0, 0.93)]), 24)
	k.lathe("cu.bk", PackedVector2Array([v2(0.20, 0.90), v2(0.30, 1.02), v2(0.34, 1.26), v2(0.30, 1.26), v2(0.28, 1.14)]), 22)
	k.lathe("g.melt", PackedVector2Array([v2(0.285, 1.165), v2(0.0, 1.17)]), 22)
	for i in 11:      # tongues of it round the pot
		var a := TAU * i / 11.0 + j
		var o := Vector3(cos(a), 0, sin(a))
		var h := 0.24 + 0.14 * sin(i * 2.3 + j)
		k.tube("g.flame", PackedVector3Array([o * 0.44 + Vector3(0, 0.90, 0), o * 0.45 + Vector3(0.02 * sin(i), 0.98 + h * 0.4, 0), o * 0.40 + Vector3(0.03 * cos(i * 2.0), 1.0 + h, 0.02)]), [0.045, 0.034, 0.002], 5)
	# where it is fed, on the south
	k.bx("iron", -0.36, 0.20, 0.80, 0.36, 0.78, 0.96, 0.01)
	k.quad("g.ember", Vector3(-0.27, 0.27, 0.964), Vector3(0.27, 0.27, 0.964), Vector3(0.27, 0.70, 0.964), Vector3(-0.27, 0.70, 0.964), Vector3.BACK)
	for i in 4:
		k.tube("iron", PackedVector3Array([Vector3(-0.20 + 0.134 * i, 0.24, 0.985), Vector3(-0.20 + 0.134 * i, 0.73, 0.985)]), 0.012, 5)
	# the hood, on four irons
	k.lathe("copp", PackedVector2Array([v2(1.28, 2.44), v2(1.33, 2.46), v2(1.33, 2.54), v2(1.26, 2.60), v2(0.64, 4.90), v2(0.64, 6.05)]), 24)
	k.lathe("pt.#100b09", PackedVector2Array([v2(0.60, 6.0), v2(0.60, 4.88), v2(1.28, 2.44)]), 24)
	for y: float in [3.4, 4.2]:
		var w := lerpf(1.26, 0.64, (y - 2.60) / 2.30)
		k.lathe("iron", PackedVector2Array([v2(w + 0.012, y - 0.03), v2(w + 0.022, y - 0.03), v2(w + 0.014, y + 0.03), v2(w, y + 0.03)]), 24)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		k.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.18, 0.0, sin(a) * 1.18), Vector3(cos(a) * 1.18, 2.50, sin(a) * 1.18)]), 0.035, 8)
		k.sol_cyl(Vector3(cos(a) * 1.18, 0, sin(a) * 1.18), 0.06, 2.4)
	k.sol_cyl(Vector3.ZERO, 1.02, 1.3)
	# its lungs, on the far side
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.42, -1.0)))
	k.tube("iron", PackedVector3Array([Vector3(0, 0, -0.15), Vector3(0, 0, 0.16)]), 0.05, 8, true)
	k.pop()
	k.pop()
	z.omni(Vector3(c.x, 1.62, c.y), FIRE, 4.2, 11.0, {"flick": 1.0, "gi": 1.4, "fog": 1.2, "shadow": true, "cube": true, "size": 0.03, "att": 1.0, "name": "Fire%d" % j})
	z.omni(Vector3(c.x, 0.55, c.y + 1.35), FIRE, 0.9, 4.0, {"flick": 1.0, "gi": 0.6, "fog": 0.4, "name": "Stoke%d" % j})
	z.thing({"id": "press.furnace.%d" % (j + 1), "p": Vector3(c.x, 1.2, c.y + 0.9), "kind": "look", "reach": 3.0})


## what is left of a strip when its coins have been bitten out of it: gold with holes in it, hung up until it is melted again
static func _strip(k: Cd, long: float) -> String:
	var nm := "scissel_%d" % roundi(long * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var w := 0.062
	var step := 0.112
	var R := 0.0475
	var n := roundi(long / step)
	for s in 2:
		var b := p.buf("gbeat")
		var N := Vector3.BACK if s == 0 else Vector3.FORWARD
		for i in n:
			var c := v2(0.0, -step * (i + 0.5))
			var base := b.v.size()
			for m in 17:
				var a := TAU * m / 16.0
				var d := v2(cos(a), sin(a))
				var q := minf(w / maxf(absf(d.x), 1e-5), step * 0.5 / maxf(absf(d.y), 1e-5))
				for e: float in [q, R]:
					var at := c + d * e
					b.v.append(Vector3(at.x, at.y, 0.0012 * (1.0 if s == 0 else -1.0)))
					b.n.append(N)
					b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0 if s == 0 else -1.0]))
					b.u.append(at)
			for m in 16:
				var o := base + m * 2
				if s == 0:
					b.i.append_array(PackedInt32Array([o, o + 1, o + 3, o, o + 3, o + 2]))
				else:
					b.i.append_array(PackedInt32Array([o, o + 3, o + 1, o, o + 2, o + 3]))
	return nm


static func _lace(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var long: Array = [2.576, 2.24, 2.80]
	# one curtain across the room between the fire and the press, one along the south wall
	for q: Array in [[Vector3(10.55, 5.30, 8.2), Vector3(10.55, 5.30, 17.0), 0.150, 0.0], [Vector3(11.6, 5.30, 16.7), Vector3(21.0, 5.30, 16.7), 0.155, PI * 0.5]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var L := a.distance_to(b)
		k.tube("iron", PackedVector3Array([a, b]), 0.022, 8, true)
		for t: float in [0.06, 0.36, 0.66, 0.96]:
			var p := a.lerp(b, t)
			k.tube("iron", PackedVector3Array([p, Vector3(p.x, 5.9, p.z)]), 0.012, 5)
		var n := floori(L / float(q[2]))
		for i in n:
			var u := (i + 0.5) / n
			if sin(u * 21.0 + float(q[3])) > 0.62:      # (gaps one goes through, and sees the wall by)
				continue
			var p := a.lerp(b, u)
			var f := Transform3D(Basis(Vector3.UP, (PI * 0.5 if float(q[3]) == 0.0 else 0.0) + rng.randf_range(-0.22, 0.22)), p - Vector3(0, 0.03, 0))
			k.put(_strip(k, long[rng.randi_range(0, 2)]), f)
	z.thing({"id": "press.lace", "p": Vector3(10.55, 3.2, 12.4), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the Teeth
## the face from the nose down: how far it stands out at (x, y)
static func _rel(x: float, y: float) -> float:
	var ax := absf(x)
	var q := 1.20 * sqrt(maxf(1.0 - pow(x / 1.86, 2.0), 0.0))
	q += 0.20 * exp(-pow(x / 0.50, 2.0) - pow((y - 0.70) / 0.26, 2.0))
	q += 0.60 * exp(-pow(x / 0.25, 2.0)) * smoothstep(2.14, 2.40, y) * (1.0 - 0.30 * maxf(y - 2.35, 0.0))
	q += 0.20 * exp(-pow((ax - 0.31) / 0.13, 2.0) - pow((y - 2.42) / 0.15, 2.0))
	q += 0.11 * exp(-pow((ax - 1.08) / 0.34, 2.0) - pow((y - 2.05) / 0.36, 2.0))
	return q


## the line of a lip: s 1 the upper, -1 the lower
static func _lip(x: float, s: float) -> float:
	var c := sqrt(maxf(1.0 - pow(x / 1.22, 2.0), 0.0))
	return 1.46 + (0.47 * c - 0.05 * exp(-pow(x / 0.16, 2.0)) if s > 0.0 else -0.40 * c)


static func _tooth(k: Cd, key: String) -> String:
	var nm := "tooth_" + key.replace(".", "_").replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rows: Array = []
	for q: Array in [[0.90, 0.0], [1.0, 0.07], [1.02, 0.18], [0.97, 0.26], [0.84, 0.31], [0.55, 0.335], [0.02, 0.342]]:
		var row := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			var d := v2(cos(a), sin(a))
			var e := pow(pow(absf(d.x), 3.2) + pow(absf(d.y), 3.2), -1.0 / 3.2)
			row.append(Vector3(d.x * e * 0.108 * float(q[0]), q[1], d.y * e * 0.082 * float(q[0])))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	return nm


static func _teeth(z: Node3D, k: Cd) -> void:
	var F := Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(5.9, 0, 12.8))
	k.push(F)
	k.prism("cu.sl", Cd.rect2(-2.15, -1.25, 2.15, 1.95), 0.0, 0.17)
	k.prism("cu.gy", Cd.rect2(-1.95, -1.05, 1.95, 1.70), 0.17, 0.36)
	k.sol_box(-2.15, 0.0, -1.25, 2.15, 0.36, 1.95)
	k.sol_box(-1.9, 0.36, -0.8, 1.9, 3.4, 1.2)
	# the skin, beaten and gilt, above the mouth and below it; the same from behind
	for s: float in [1.0, -1.0]:
		var rows: Array = []
		for j in 15:
			var row := PackedVector3Array()
			for i in 57:
				var x := -1.83 + 3.66 * i / 56.0
				var y := lerpf(_lip(x, 1.0), 3.0, j / 14.0) if s > 0.0 else lerpf(0.36, _lip(x, -1.0), j / 14.0)
				row.append(Vector3(x, y, _rel(x, y)))
			rows.append(row)
		k.sheet("gilt", rows, false, 1.0)
		k.sheet("gbeat", rows, false, -1.0)
		# the lip
		var path := PackedVector3Array()
		var fat: Array = []
		for i in 41:
			var x := -1.25 + 2.5 * i / 40.0
			var y := _lip(x, s)
			path.append(Vector3(x, y + 0.02 * s, _rel(x, y) + 0.015))
			fat.append(0.035 + 0.105 * sqrt(maxf(1.0 - pow(x / 1.26, 2.0), 0.0)) * (1.0 if s < 0.0 else 0.82))
		k.tube("lq.cr", path, fat, 14, true)
	var cut := PackedVector2Array()
	for i in 57:
		var x := -1.83 + 3.66 * i / 56.0
		cut.append(v2(x, _rel(x, 3.0)))
	k.flat("gilt", cut + PackedVector2Array([v2(1.83, -0.5), v2(-1.83, -0.5)]), 3.0, true)
	for s: float in [-1.0, 1.0]:      # nostrils; the cheeks run back to the press's own posts
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(s * 0.16, 2.262, 1.66)))
		k.ball("pt.#120806", Vector3.ZERO, 0.085, 14, 0.5)
		k.pop()
		k.quad("gilt", Vector3(s * 1.83, 0.36, 0.215), Vector3(s * 1.83, 0.36, -0.85), Vector3(s * 1.83, 3.0, -0.85), Vector3(s * 1.83, 3.0, 0.215), Vector3(s, 0, 0))
		k.quad("gbeat", Vector3(s * 1.82, 0.36, 0.215), Vector3(s * 1.82, 0.36, -0.85), Vector3(s * 1.82, 3.0, -0.85), Vector3(s * 1.82, 3.0, 0.215), Vector3(-s, 0, 0))
		k.put(k.column("drum", 2.66, 0.17, {"key": "iron", "gold": "gilt.2", "base": "iron"}), Transform3D(Basis.IDENTITY, Vector3(s * 1.55, 0.36, -0.62)))
		for i in 9:
			for x: float in [0.12, -0.78]:
				k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 1.83, 0.55 + 0.29 * i, x)))
				k.lathe_z("iron", Vector3.ZERO, 0.028, 0.016, 8)
				k.pop()
	# the crosshead, with the nut of the screw in it: it wanted the room where the eyes would have been
	k.bx("iron", -2.0, 3.0, -0.92, 2.0, 3.46, 0.62, 0.03)
	for x: float in [-1.55, -0.55, 0.55, 1.55]:
		k.bx("gilt.2", x - 0.09, 2.985, -0.94, x + 0.09, 3.475, 0.64, 0.01)
	k.lathe_at("gilt.2", v2(0, -0.15), PackedVector2Array([v2(0.42, 3.46), v2(0.40, 3.54), v2(0.24, 3.60), v2(0.22, 3.64), v2(0.12, 3.64)]), 24)
	# gums, teeth, tongue: the lower ones stand still
	_gum(k, -1.0)
	for i in 10:
		k.put(_tooth(k, "gz.#f7f0dd"), _socket(i, -1.0))
	var tongue: Array = []
	for q: Array in [[0.0, 0.92, 0.40, 0.09], [0.45, 1.02, 0.40, 0.085], [0.95, 1.11, 0.36, 0.075], [1.32, 1.13, 0.31, 0.060], [1.56, 1.09, 0.24, 0.048], [1.70, 1.02, 0.14, 0.034], [1.76, 0.97, 0.02, 0.01]]:
		var ring := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			ring.append(Vector3(cos(a) * float(q[2]), float(q[1]) + sin(a) * float(q[3]) - (0.022 * exp(-pow(cos(a) * float(q[2]) / 0.05, 2.0)) if sin(a) > 0.0 else 0.0), q[0]))
		tongue.append(ring)
	k.sheet("lq.#c4283c", tongue, true, 1.0)
	k.lathe_at("iron", v2(0, 0.80), PackedVector2Array([v2(0.13, 1.14), v2(0.13, 1.20), v2(0.10, 1.215), v2(0.0, 1.215)]), 20)
	k.lathe_at("g.cool", v2(0, 0.80), PackedVector2Array([v2(0.046, 1.215), v2(0.046, 1.225), v2(0.0, 1.225)]), 16)
	k.lathe_at("gilt", v2(0.0, 1.52), PackedVector2Array([v2(0.046, 1.135), v2(0.046, 1.145), v2(0.0, 1.145)]), 16)      # (the last one bitten, on the tip of it)
	# what comes off the tongue
	k.lathe_at("copp", v2(0.0, 1.98), PackedVector2Array([v2(0.24, 0.0), v2(0.30, 0.42), v2(0.32, 0.43), v2(0.28, 0.43), v2(0.26, 0.34)]), 26)
	k.lathe_at("hoard", v2(0.0, 1.98), PackedVector2Array([v2(0.272, 0.36), v2(0.14, 0.43), v2(0.0, 0.46)]), 26)
	k.sol_cyl(Vector3(0, 0, 2.12), 0.30, 0.5)
	k.pop()
	# the upper jaw comes down
	var m := Cd.new()
	_gum(m, 1.0)
	for i in 10:
		m.put(_tooth(m, "gz.#f7f0dd" if i != 6 else "gilt"), _socket(i, 1.0))
	m.tube("iron", PackedVector3Array([Vector3(0, 1.84, 0.62), Vector3(0, 3.05, 0.20)]), 0.10, 10, true)
	m.lathe_at("iron", v2(0, 0.80), PackedVector2Array([v2(0.0, 1.455), v2(0.10, 1.455), v2(0.13, 1.47), v2(0.13, 1.90)]), 20)
	var jaw: Node3D = z.mover("Jaw", m, F)
	# the beam: a golden ball at each end, and ropes for four to swing it by
	var b := Cd.new()
	b.lathe("brass", _thread(3.40, 4.40, 0.13), 20)
	b.bx("iron", -2.62, 4.36, -0.07, 2.62, 4.50, 0.07, 0.02)
	b.lathe("gilt.2", PackedVector2Array([v2(0.22, 4.33), v2(0.24, 4.36), v2(0.24, 4.52), v2(0.16, 4.58), v2(0.07, 4.62), v2(0.09, 4.70), v2(0.0, 4.80)]), 20)
	for s: float in [-1.0, 1.0]:
		b.ball("gilt", Vector3(s * 2.62, 4.43, 0), 0.28, 28)
		b.ball("iron", Vector3(s * 2.29, 4.43, 0), 0.11, 14)
		for e: float in [-1.0, 1.0]:
			b.tube("rope", PackedVector3Array([Vector3(s * 2.50, 4.20, 0), Vector3(s * 2.50, 3.2, e * 0.30), Vector3(s * 2.50, 1.62, e * 0.46)]), 0.016, 6)
			b.tube("plank", PackedVector3Array([Vector3(s * 2.50 - 0.13, 1.60, e * 0.46), Vector3(s * 2.50 + 0.13, 1.60, e * 0.46)]), 0.018, 6, true)
	var rest := F * Transform3D(Basis(Vector3.UP, 0.42), Vector3(0, 0, -0.15))
	var beam: Node3D = z.mover("Beam", b, rest)
	var st := {"t": -1.0}
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		var t0 := float(st["t"])
		var t := t0 + dt
		st["t"] = t if t < 4.2 else -1.0
		var turn := -2.2 * pow(clampf(t / 1.0, 0.0, 1.0), 2.2) if t < 1.0 else -2.2 + 2.2 * smoothstep(1.35, 4.1, t)
		beam.transform = rest * Transform3D(Basis(Vector3.UP, turn), Vector3(0, 0.055 * turn / 2.2, 0))
		jaw.transform = F * Transform3D(Basis.IDENTITY, Vector3(0, -0.235 * (pow(clampf(t / 1.0, 0.0, 1.0), 5.0) if t < 1.0 else 1.0 - smoothstep(1.10, 1.9, t)), 0))
		if t0 < 1.0 and t >= 1.0 and z.host != null:
			z.host.call("sound", "door", F * Vector3(0, 1.4, 0.8), 1.0))
	z.use(F * Vector3(0.0, 1.35, 1.7), "Swing the beam", func() -> bool:
		if float(st["t"]) < 0.0:
			st["t"] = 0.0
		return true, {"reach": 3.4})
	# a little of the fire in its throat, two lamps for whoever lays the blanks
	z.omni(F * Vector3(0, 1.35, 0.05), FIRE, 1.1, 2.6, {"flick": 1.0, "gi": 0.5, "fog": 0.6})
	z.area(F * Vector3(0.0, 3.3, 4.6), Vector3(1.0, -0.42, 0.0), 2.2, 1.4, Color(1.0, 0.90, 0.74), 0.55, 6.5, {"gi": 0.5, "spec": 1.0, "fog": 0.0})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.stand_lamp(k, 1.7, "g.oil", "iron"), Transform3D(Basis.IDENTITY, F * Vector3(s * 2.75, 0, 2.3)))
		z.omni(F * Vector3(s * 2.75, 1.95, 2.35), WARM, 1.25, 6.0, {"gi": 1.0, "fog": 0.5, "flick": 0.6})
	z.thing({"id": "press.teeth", "p": F * Vector3(0, 1.6, 1.4), "kind": "look", "reach": 4.0})
	z.thing({"id": "press.beam", "p": F * Vector3(2.3, 1.6, 0.4), "kind": "use", "reach": 3.0, "act": "Swing the beam"})
	z.thing({"id": "press.coin", "p": F * Vector3(0, 0.45, 1.98), "kind": "take", "reach": 2.0})


## where tooth i stands: lower (s -1) or upper (s 1, hanging)
static func _socket(i: int, s: float) -> Transform3D:
	var x := (i - 4.5) * 0.226
	var w := _rel(x, 1.46) - 0.20
	var turn := atan2(-(_rel(x + 0.02, 1.46) - _rel(x - 0.02, 1.46)) / 0.04, 1.0)
	var y := 1.00 + 0.10 * pow(x / 1.05, 2.0) if s < 0.0 else 1.92 - 0.12 * pow(x / 1.05, 2.0)
	var q := 1.0 - 0.10 * pow(x / 1.05, 2.0)
	return Transform3D(Basis(Vector3.UP, turn) * (Basis(Vector3.BACK, PI) if s > 0.0 else Basis.IDENTITY) * Basis.from_scale(Vector3(q, q, q)), Vector3(x, y, w))


static func _gum(k: Cd, s: float) -> void:
	var rows: Array = []
	for q: Array in [[0.24, -0.02], [0.13, 0.02], [0.03, 0.01], [-0.055, -0.03], [-0.09, -0.10], [-0.07, -0.19]]:
		var row := PackedVector3Array()
		for i in 33:
			var x := -1.24 + 2.48 * i / 32.0
			var base := (1.00 + 0.10 * pow(x / 1.05, 2.0)) if s < 0.0 else (1.92 - 0.12 * pow(x / 1.05, 2.0))
			var scallop := 0.018 * cos((x / 0.226 + 0.5) * TAU)
			row.append(Vector3(x, base + s * (float(q[0]) + (scallop if float(q[0]) < 0.05 else 0.0)), _rel(x, 1.46) - 0.10 + float(q[1])))
		rows.append(row)
	k.sheet("lq.#8c1a2a", rows, false, s * -1.0, true)


static func _thread(y0: float, y1: float, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := roundi((y1 - y0) / 0.05)
	for i in n:
		out.append(v2(r - 0.018, y0 + 0.05 * i))
		out.append(v2(r, y0 + 0.05 * i + 0.025))
	return out


## the rest of it, from the furnaces to the door: strips cooling, blanks, scales
static func _work(z: Node3D, k: Cd, r: Dictionary) -> void:
	# strips as they come from the moulds, from white hot to cold
	k.sb("cu.sl", 14.2, 0.0, 13.6, 17.6, 0.84, 14.7, 0.02)
	k.bx("iron", 14.14, 0.84, 13.54, 17.66, 0.88, 14.76, 0.01)
	for i in 13:
		var x := 14.42 + 0.245 * i
		k.bx(["g.melt", "g.melt", "g.cool", "g.cool", "g.cool"][i] if i < 5 else "gbeat", x - 0.055, 0.885, 13.70, x + 0.055, 0.899, 14.60, 0.0, "b")
	z.omni(Vector3(14.9, 1.15, 14.15), FIRE, 0.7, 3.0, {"gi": 0.4, "fog": 0.2})
	# bars, as they arrive
	for i in 5:
		for j in 5 - i:
			for d in 2:
				k.push(Transform3D(Basis.IDENTITY, Vector3(20.5 + 0.22 * (j + 0.5 * i), 0.10 * i, 13.0 + 0.50 * d)))
				k.taper("gilt", Cd.rect2(-0.10, -0.23, 0.10, 0.23), 0.0, Cd.rect2(-0.075, -0.20, 0.075, 0.20), 0.095, {})
				k.pop()
	k.sol_box(20.35, 0.0, 12.7, 21.65, 0.55, 13.8)
	Rooms.furnish(z, r, [["xanadu_assay_charcoal_bin", 10.3, -4.2, -90.0], ["xanadu_assay_crucible_shelf", 10.6, -0.35, -90.0], ["xanadu_assay_cupel_mould_bench", 10.5, 4.0, -90.0], ["xanadu_assay_bone_ash_bin", 9.2, 4.6, 180.0],
		["xanadu_mint_blank_sorting_table", -2.6, 4.2, 180.0], ["xanadu_common_stool", -2.6, 3.2, 0.0], ["xanadu_common_press", 1.6, 1.3, 90.0], ["xanadu_trade_anvil", 0.6, -2.0, 30.0], ["xanadu_mint_die_chest", -10.4, -3.9, 90.0], ["xanadu_mint_pyx_cabinet", -10.65, -2.6, 90.0],
		["xanadu_works_weigh_scale", -10.3, 3.6, 90.0], ["xanadu_common_tool_rack", -4.4, -4.85, 0.0], ["xanadu_common_stool", -8.3, 1.75, 40.0], ["xanadu_common_tool_rack", -0.6, -4.85, 0.0]])
	for q: Array in [[0.9, 16.9, 0, 0.3], [1.5, 17.3, 1, 1.4], [0.85, 17.45, 2, 2.2]]:
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.26, 0.7)
	# what was dropped, and shines
	for i in 34:
		var a := i * 2.399
		var c := v2(11.0 + 10.2 * cos(a) * sqrt((i + 0.5) / 34.0), 12.9 + 4.7 * sin(a) * sqrt((i + 0.5) / 34.0))
		k.lathe_at("gilt", c, PackedVector2Array([v2(0.024, 0.001), v2(0.022, 0.006), v2(0.0, 0.006)]), 10)
	# the broom and the trough: the floor is swept for its gold each evening, and burnt for it once a year
	k.tube("bamb", PackedVector3Array([Vector3(21.7, 0.35, 16.2), Vector3(21.92, 1.75, 16.35)]), 0.016, 6, true)
	k.push(Transform3D(Basis(Vector3.BACK, -0.15), Vector3(21.66, 0.0, 16.18)))
	k.lathe("straw", PackedVector2Array([v2(0.15, 0.0), v2(0.10, 0.22), v2(0.03, 0.40), v2(0.0, 0.41)]), 12)
	k.pop()
	z.thing({"id": "press.strips", "p": Vector3(15.8, 1.0, 14.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "press.bars", "p": Vector3(21.0, 0.5, 13.2), "kind": "take", "reach": 2.4})
	z.thing({"id": "press.broom", "p": Vector3(21.8, 0.9, 16.2), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the Treasurer's room
static func office(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.14, -0.04, "maho"], [0.03, 0.02, "brass"]], "rev": "pi.flame", "deep": 0.5, "open": true, "sill": "maho"}
	var win := {}
	for q: Array in [[3, [4.2, 0.4, -3.4]], [1, [-4.2, -0.4, 3.4]], [0, [-6.6, -2.2, 2.2, 6.6]]]:
		var l: Array = []
		for x: float in q[1]:
			l.append(pane.merged({"x": x, "y": 2.1, "w": 1.1, "h": 1.7, "lamp": [DAY, 1.0, 9.0, 0.8]}))
		win[int(q[0])] = l
	var r := Rooms.dress(z, "mint.office", {"floor": {"key": "maho", "border": [[0.35, "beam"], [0.04, "brass"]]}, "bands": [[0.0, 0.16, "maho", 0.025], [0.16, 99.0, "pi.flame"]],
		"door": {"o": {"head": "trap", "orders": [[0.16, -0.04, "maho"], [0.03, 0.02, "brass"]], "rev": "pi.flame", "sill": "maho"}},
		"ceil": {"k": "beams", "beam": "maho", "bracket": "maho", "gold": "brass", "gap": 1.5, "board": "pi.note.o", "h": 0.30, "w": 0.22}}, {"win": win})
	_bed(z, k)
	_shelves(z, k, r)
	# a stone nobody could carry off, which is why it was money
	k.push(Transform3D(Basis(Vector3.BACK, 0.13) * Basis(Vector3.UP, -PI * 0.5), Vector3(-2.47, 1.205, -12.2)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("cu.gy", PackedVector2Array([v2(0.17, -0.11), v2(1.10, -0.10), v2(1.20, -0.04), v2(1.20, 0.04), v2(1.10, 0.10), v2(0.17, 0.11), v2(0.17, -0.11)]), 40)
	k.pop()
	k.tube("bamb", PackedVector3Array([Vector3(-0.12, -0.08, 0.85), Vector3(0.10, 0.10, -0.24)]), 0.045, 8, true)
	k.pop()
	k.sol_box(-2.75, 0.0, -13.3, -2.0, 2.3, -11.1)
	# the work: a desk by the west windows, the ledger, a chair of bundled notes
	Rooms.furnish(z, r, [["xanadu_common_desk", -7.4, 2.2, 90.0], ["xanadu_court_ledger_chest", -8.5, 5.1, 90.0], ["xanadu_book_lectern", -4.6, -3.6, 25.0], ["xanadu_common_robe_rack", 4.6, -5.8, 0.0], ["xanadu_court_strongbox", 8.3, 5.4, -90.0]])
	for q: Array in [[-17.4, -11.5, 0.1], [-9.7, -11.3, 0.4], [-11.4, -10.45, 0.2]]:
		_bundle(k, Vector3(q[0], 0.0, q[1]), q[2], 0.46)
	_armchair(k, Transform3D(Basis(Vector3.UP, 2.15), Vector3(-12.75, 0.0, -12.9)))
	# what is left of it: a corner stacked to the windows' sills and beyond. (The cat has a province to itself)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 5:
		for j in 2 if i > 2 else 3:
			for h in [6, 5, 5, 3, 1][i] - j:
				k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.06, 0.06)), Vector3(-2.36 - 0.50 * i, 0.426 * h, -19.70 + 0.42 * j)))
				_block(k, 0.46, i + j + h)
				k.pop()
	k.sol_box(-3.6, 0.0, -20.0, -2.0, 2.2, -18.9)
	k.sol_box(-4.7, 0.0, -20.0, -3.6, 0.9, -18.9)
	k.put(Street._cat(k, 1), Transform3D(Basis(Vector3.UP, 2.6), Vector3(-3.86, 1.286, -19.66)))
	k.put(Parts.rug(k, "rp.#7a1c2c", 3.2, 4.2, "rp.go"), Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.006, -12.2)))
	k.put(Parts.tray_table(k, 0.42, 0.44, "copp"), Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.012, -11.8)))
	k.put(Parts.cup(k, "gz.wh", 0.07), Transform3D(Basis.IDENTITY, Vector3(-11.15, 0.47, -11.75)))
	k.put(Parts.ewer(k, 0.26, "copp"), Transform3D(Basis.IDENTITY, Vector3(-10.85, 0.47, -11.9)))
	k.put(Parts.screen(k, "pi.note", 0.66, 1.95, 4, "maho"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(-15.0, 0.0, -17.7)))
	k.sol_box(-16.3, 0.0, -18.0, -13.8, 1.9, -17.3)
	for i in 21:      # they come off the walls when it is damp
		var a := i * 2.399
		var d := sqrt((i + 0.5) / 21.0)
		k.push(Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(-11.0 + 7.6 * cos(a) * d, 0.012 + 0.0006 * i, -12.9 + 4.6 * sin(a) * d)))
		_note(k, 0.33, i * 3 % 8, i * 5 % 15)
		k.pop()
	# the lamp: it is the only thing they were ever good for
	var at := Vector3(-11.0, 3.05, -12.2)
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe("gl.note", PackedVector2Array([v2(0.42, -0.55), v2(0.52, -0.40), v2(0.55, 0.0), v2(0.52, 0.40), v2(0.42, 0.55)]), 32)
	for y: float in [-0.55, 0.55]:
		k.lathe("maho", PackedVector2Array([v2(0.40, y - 0.025), v2(0.44, y - 0.025), v2(0.44, y + 0.025), v2(0.40, y + 0.025), v2(0.40, y - 0.025)]), 32)
	k.tube("rope", PackedVector3Array([Vector3(0, 0.55, 0), Vector3(0, 1.68, 0)]), 0.010, 5)
	for i in 4:
		var a := TAU * i / 4.0
		k.tube("rope", PackedVector3Array([Vector3(cos(a) * 0.42, 0.57, sin(a) * 0.42), Vector3(0, 0.95, 0)]), 0.006, 4)
	k.pop()
	z.omni(at + Vector3(0, -0.1, 0), WARM, 2.0, 9.0, {"gi": 1.2, "fog": 0.5, "role": "eve", "by": 0.12, "flick": 0.4})
	Sets.arm(z, r, 3, 2.3, 1.85, 0.8, 6.0, {"key": "brass"})
	Sets.arm(z, r, 1, 1.5, 1.85, 0.8, 6.0, {"key": "brass"})
	z.probe(Vector3(-11.0, 2.4, -13.7), Vector3(18.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "office.notes", "p": Vector3(-19.7, 1.7, -9.0), "kind": "read", "reach": 4.0})
	z.thing({"id": "office.stone", "p": Vector3(-2.6, 1.3, -12.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "office.seat", "p": Vector3(-12.7, 0.5, -12.6), "kind": "sit", "reach": 2.2})
	z.thing({"id": "office.note", "p": Vector3(-9.5, 0.1, -13.4), "kind": "take", "reach": 2.0})
	z.thing({"id": "office.lamp", "p": at, "kind": "look", "reach": 5.0})


## one note, the wallpaper's i-th by j-th, lying on the floor (or on anything level)
static func _note(k: Cd, w: float, i := 0, j := 0) -> void:
	var h := w * 0.533
	var b := k.buf("pi.flame")
	var base := b.v.size()
	var N := (k.xf.basis * Vector3.UP).normalized()
	var T := (k.xf.basis * Vector3.RIGHT).normalized()
	for q: Array in [[-0.5, 0.5], [0.5, 0.5], [0.5, -0.5], [-0.5, -0.5]]:
		b.v.append(k.xf * Vector3(float(q[0]) * w, 0.0, float(q[1]) * h))
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(v2(0.3375 * (i + 0.5 + float(q[0]) * 0.97), -0.18 * (j + 0.5 + float(q[1]) * 0.94)))
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var c := (b.v[base + int(tri[1])] - b.v[base + int(tri[0])]).cross(b.v[base + int(tri[2])] - b.v[base + int(tri[0])])
		if c.dot(N) < 0.0:
			b.i.append_array(PackedInt32Array([base + int(tri[0]), base + int(tri[1]), base + int(tri[2])]))
		else:
			b.i.append_array(PackedInt32Array([base + int(tri[0]), base + int(tri[2]), base + int(tri[1])]))


## a block of them tied up, as high as a stool: a province's worth, once
static func _block(k: Cd, s: float, j: int) -> void:
	k.bx("pp.cm", -s * 0.5, 0.0, -s * 0.42, s * 0.5, s * 0.92, s * 0.42, 0.004, "b")
	for i in 2:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, s * 0.92 + 0.002, s * (0.20 if i else -0.20))))
		_note(k, s * 0.70, j % 8, j % 15)
		k.pop()
	for e: float in [-0.22, 0.22]:
		k.bx("rope", s * e - 0.008, -0.002, -s * 0.42 - 0.006, s * e + 0.008, s * 0.92 + 0.008, s * 0.42 + 0.006, 0.0, "b")


static func _bundle(k: Cd, c: Vector3, turn: float, s: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn), c))
	_block(k, s, roundi(c.x * 3.0) + 60)
	k.pop()
	k.sol_box(c.x - s * 0.45, 0.0, c.z - s * 0.45, c.x + s * 0.45, s * 0.9, c.z + s * 0.45)


## twelve of them make an armchair
static func _armchair(k: Cd, xf: Transform3D) -> void:
	k.push(xf)
	var s := 0.46
	for q: Array in [[-0.232, 0.0, 0.0], [0.232, 0.0, 0.0], [-0.232, 0.0, -0.392], [0.232, 0.0, -0.392], [-0.232, 0.426, -0.402], [0.232, 0.426, -0.402], [-0.225, 0.852, -0.425], [0.225, 0.852, -0.425], [-0.700, 0.0, -0.05], [0.700, 0.0, -0.05], [-0.700, 0.426, -0.10], [0.700, 0.426, -0.10]]:
		k.push(Transform3D(Basis(Vector3.UP, 0.03 * sin(float(q[0]) * 9.0 + float(q[1]) * 5.0)), Vector3(q[0], q[1], q[2])))
		_block(k, s, roundi(float(q[0]) * 10.0 + float(q[1]) * 7.0) + 40)
		k.pop()
	k.put(Parts.cushion(k, "vt.cr", 0.90, 0.40, 0.13, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0.425, 0.0)))
	k.put(Parts.cushion(k, "vt.cr", 0.66, 0.42, 0.14, "gilt"), Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.22), Vector3(0, 0.80, -0.16)))
	k.pop()
	k.sol_cyl(xf.origin, 0.72, 0.86)


## the bed: in a strong chest, its lid thrown up against the wall. The inside of the lid is the night sky
static func _bed(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(-11.0, 0, -17.25)))
	var W := 1.34
	var D := 1.62
	for q: Array in [[-W, -D, W, -D + 0.12], [-W, D - 0.12, W, D], [-W, -D + 0.12, -W + 0.12, D - 0.12], [W - 0.12, -D + 0.12, W, D - 0.12]]:
		k.bx("maho", q[0], 0.08, q[1], q[2], 0.82, q[3], 0.012)
	k.bx("maho", -W + 0.1, 0.10, -D + 0.1, W - 0.1, 0.16, D - 0.1, 0.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.ball("iron", Vector3(sx * (W - 0.10), 0.07, sz * (D - 0.10)), 0.10, 14, 0.8)
			k.bx("iron", minf(sx * W * 1.006, sx * (W - 0.20)), 0.09, minf(sz * D * 1.005, sz * (D - 0.20)), maxf(sx * W * 1.006, sx * (W - 0.20)), 0.835, maxf(sz * D * 1.005, sz * (D - 0.20)), 0.006)
	for x: float in [-0.62, 0.62]:
		k.bx("iron", x - 0.06, 0.09, D - 0.02, x + 0.06, 0.835, D + 0.014, 0.004)
		for y: float in [0.18, 0.40, 0.62, 0.77]:
			k.lathe_z("brass", Vector3(x, y, D + 0.014), 0.022, 0.012, 8)
	for x: float in [-0.94, 0.94]:      # holes to breathe by, in the shape of the wheel. Somebody insisted
		for i in 8:
			var a := TAU * i / 8.0
			if i != 1:
				k.lathe_z("blk", Vector3(x + cos(a) * 0.12, 0.45 + sin(a) * 0.12, D + 0.001), 0.024, 0.002, 10)
	k.plate("brass", Cd.moved(Cd.outline("ogee", 0.40, 0.52, 8), v2(0, 0.20)), D + 0.012, {})
	k.lathe_z("blk", Vector3(0, 0.42, D + 0.013), 0.032, 0.002, 12)
	k.quad("blk", Vector3(-0.014, 0.33, D + 0.0155), Vector3(0.014, 0.33, D + 0.0155), Vector3(0.010, 0.45, D + 0.0155), Vector3(-0.010, 0.45, D + 0.0155), Vector3.BACK)
	# what one lies on
	k.put(Parts.cushion(k, "mu.cm", 2.36, 2.92, 0.34, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0.20, 0)))
	k.put(Parts.cushion(k, "da.cr", 2.34, 2.05, 0.10, "da.go"), Transform3D(Basis.IDENTITY, Vector3(0, 0.52, 0.42)))
	for x: float in [-0.58, 0.58]:
		k.put(Parts.cushion(k, "sk.cm", 0.86, 0.52, 0.20, "gilt"), Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3(x, 0.56, -1.14)))
	k.put(Parts.bolster(k, "da.go", 0.15, 2.1, "da.cr"), Transform3D(Basis.IDENTITY, Vector3(0, 0.70, -1.38)))
	# the lid
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 0.84, -D + 0.02)))
	var H := 3.02
	k.bx("maho", -W, 0.0, -0.20, W, H, -0.10, 0.01)
	for q: Array in [[-W, 0.0, -W + 0.10, H], [W - 0.10, 0.0, W, H], [-W + 0.10, H - 0.10, W - 0.10, H], [-W + 0.10, 0.0, W - 0.10, 0.10]]:
		k.bx("maho", q[0], q[1], -0.10, q[2], q[3], 0.10, 0.008)
	for y: float in [0.05, H - 0.05]:
		for sx: float in [-1.0, 1.0]:
			k.bx("iron", minf(sx * W * 1.005, sx * (W - 0.24)), clampf(y - 0.16, -0.004, H), 0.05, maxf(sx * W * 1.005, sx * (W - 0.24)), clampf(y + 0.16, 0.0, H + 0.004), 0.108, 0.004)
	k.plate("vt.nv", PackedVector2Array([v2(-W + 0.10, 0.10), v2(-W + 0.10, H - 0.10), v2(W - 0.10, H - 0.10), v2(W - 0.10, 0.10)]), -0.095, {})
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for i in 84:
		var p := v2(rng.randf_range(-1.16, 1.16), rng.randf_range(0.20, 2.84))
		if p.distance_to(v2(0.52, 2.05)) < 0.50:
			continue
		var s := 0.012 + 0.040 * pow(rng.randf(), 3.0)
		var star := PackedVector2Array()
		for j in 8:
			star.append(p + v2(sin(j * PI * 0.25), cos(j * PI * 0.25)) * s * (1.0 if j % 2 == 0 else 0.34))
		k.plate("gilt", star, -0.091, {})
	k.lathe_z("pearl", Vector3(0.52, 2.05, -0.094), 0.40, 0.008, 40)      # the giant, as large as it is
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.52, 2.05, -0.084)))
	for y: float in [-0.22, -0.08, 0.05, 0.19]:
		var w := sqrt(0.16 - y * y) - 0.01
		k.quad("sk.bl", Vector3(-w, y - 0.022, 0.0), Vector3(w, y - 0.022, 0.0), Vector3(w, y + 0.022, 0.0), Vector3(-w, y + 0.022, 0.0), Vector3.BACK)
	k.pop()
	k.pop()
	for sx: float in [-1.0, 1.0]:      # its chains
		var a := Vector3(sx * (W - 0.05), 0.80, 0.10)
		var b := Vector3(sx * (W - 0.05), 2.46, -D - 0.10)
		var p := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			p.append(a.lerp(b, t) - Vector3(0, 0.34 * sin(PI * t), 0))
		k.tube("brass", p, 0.016, 5)
	k.bx("maho", -0.62, 0.0, D + 0.06, 0.62, 0.30, D + 0.44, 0.012, "b")
	k.put(Parts.rug(k, "rp.cr", 1.14, 0.32, "rp.go"), Transform3D(Basis.IDENTITY, Vector3(0, 0.302, D + 0.25)))
	k.sol_box(-W, 0.0, -D - 0.5, W, 0.86, D)
	k.sol_box(-W, 0.0, -D - 0.65, W, 3.8, -D + 0.1)
	k.sol_box(-0.62, 0.0, D, 0.62, 0.30, D + 0.44)
	k.pop()
	z.thing({"id": "office.bed", "p": Vector3(-11.0, 0.9, -16.0), "kind": "sit", "reach": 3.0})
	z.thing({"id": "office.lid", "p": Vector3(-11.0, 2.6, -18.9), "kind": "look", "reach": 5.0})


## something that was money once, for some people, somewhere
static func _money(k: Cd, j: int) -> String:
	var nm := "money_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	match j:
		0:      # shells, in a bowl and on a string
			p.lathe("gz.tq", PackedVector2Array([v2(0.05, 0.0), v2(0.06, 0.02), v2(0.15, 0.09), v2(0.14, 0.09), v2(0.05, 0.04), v2(0.0, 0.04)]), 18)
			for i in 26:
				var a := i * 2.399
				var d := 0.115 * sqrt((i + 0.5) / 26.0)
				p.ball("gz.#f3ead2", Vector3(cos(a) * d, 0.10 + 0.05 * (1.0 - d / 0.115), sin(a) * d), 0.024, 7, 0.65)
		1:      # salt, in cones, wrapped in straw
			for q: Array in [[-0.14, 0.0], [0.0, 0.03], [0.14, -0.01]]:
				p.lathe_at("cal", v2(q[0], q[1]), PackedVector2Array([v2(0.066, 0.0), v2(0.062, 0.10), v2(0.030, 0.26), v2(0.0, 0.30)]), 14)
				p.lathe_at("straw", v2(q[0], q[1]), PackedVector2Array([v2(0.070, 0.0), v2(0.070, 0.08), v2(0.062, 0.09)]), 14)
		2:      # tea, pressed into bricks
			for i in 7:
				p.push(Transform3D(Basis(Vector3.UP, 0.06 * sin(i * 2.0)), Vector3(-0.10 if i < 4 else 0.12, 0.046 * (i % 4), 0.0)))
				p.bx("pt.#33301c", -0.095, 0.0, -0.062, 0.095, 0.044, 0.062, 0.006)
				p.pop()
			p.lathe_at("gilt.2", v2(-0.10, 0.0), PackedVector2Array([v2(0.03, 0.184), v2(0.03, 0.187), v2(0.0, 0.187)]), 12)
		3:      # a rope of red feathers, nine arms long
			for i in 4:
				var ring := PackedVector3Array()
				for m in 25:
					var a := TAU * m / 24.0
					ring.append(Vector3(cos(a) * (0.15 - 0.012 * i), 0.034 + 0.050 * i, sin(a) * (0.105 - 0.008 * i)))
				p.tube("vt.cr", ring, 0.034, 8)
		4:      # iron spits, a handful of them
			for i in 13:
				var a := TAU * i / 13.0
				var d := v2(cos(a), sin(a)) * (0.030 if i % 2 else 0.016)
				p.tube("iron", PackedVector3Array([Vector3(-0.24, 0.045 + d.x, d.y), Vector3(0.25 + 0.02 * sin(i * 3.0), 0.045 + d.x * 1.3, d.y * 1.3)]), 0.0065, 5, true)
			p.tube("rope", PackedVector3Array([Vector3(0, 0.005, 0.0), Vector3(0, 0.045, 0.05), Vector3(0, 0.088, 0.0), Vector3(0, 0.045, -0.05), Vector3(0, 0.005, 0.0)]), 0.007, 4)
		5:      # glass beads on strings
			for i in 5:
				var hue: String = ["gz.bl", "gz.cr", "gz.tq", "gz.go", "gz.wh"][i]
				for m in 9:
					p.ball(hue, Vector3(-0.19 + 0.095 * i + 0.010 * sin(m * 0.8), 0.022, -0.10 + 0.026 * m), 0.0135, 7)
		6:      # beans for a drink nobody may have twice a day
			p.lathe("gz.or", PackedVector2Array([v2(0.07, 0.0), v2(0.12, 0.06), v2(0.13, 0.14), v2(0.09, 0.22), v2(0.10, 0.25), v2(0.08, 0.25), v2(0.07, 0.21), v2(0.0, 0.21)]), 20)
			for i in 12:
				var a := i * 2.399
				p.ball("pt.#4a2615", Vector3(cos(a) * 0.05 * sqrt(i / 12.0), 0.222 + 0.006 * (i % 3), sin(a) * 0.05 * sqrt(i / 12.0)), 0.014, 6, 0.6)
			for i in 7:
				p.ball("pt.#4a2615", Vector3(0.15 + 0.018 * (i % 3), 0.008, 0.02 * i - 0.05), 0.014, 6, 0.6)
		7:      # cloth, by the arm
			for i in 5:
				p.push(Transform3D(Basis.IDENTITY, Vector3(-0.09 + 0.09 * (i % 3) + (0.045 if i > 2 else 0.0), 0.046 + (0.078 if i > 2 else 0.0), 0.0)))
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
				p.lathe(["wo.#8c2f2a", "da.go", "wo.#2f5a6a", "da.cr", "wo.#d8c9a0"][i], PackedVector2Array([v2(0.0, -0.13), v2(0.044, -0.13), v2(0.044, 0.13), v2(0.0, 0.13)]), 12)
				p.pop()
				p.pop()
		8:      # axes too thin to cut with
			for i in 4:
				p.push(Transform3D(Basis(Vector3.UP, 0.12 * (i - 1.5)) * Basis(Vector3.RIGHT, -0.16), Vector3(-0.17 + 0.115 * i, 0.0, -0.02 + 0.02 * i)))
				var o := PackedVector2Array([v2(-0.012, 0.0), v2(-0.014, 0.17), v2(-0.055, 0.215), v2(-0.050, 0.245), v2(0.0, 0.255), v2(0.050, 0.245), v2(0.055, 0.215), v2(0.014, 0.17), v2(0.012, 0.0)])
				Parts.raised(p, "copp", o, 0.0, 0.007)
				p.plate("copp", o, 0.0, {"back": true})
				p.pop()
		9:      # knives of bronze, with a ring to string them by
			for i in 5:
				var x := -0.17 + 0.082 * i
				p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.06 * (i - 2)), Vector3(x, 0.004, 0.11)))
				Parts.raised(p, "verd", PackedVector2Array([v2(-0.008, 0.04), v2(-0.020, 0.10), v2(-0.024, 0.20), v2(0.004, 0.235), v2(0.016, 0.20), v2(0.010, 0.10), v2(0.008, 0.04)]), 0.0, 0.006)
				var ring := PackedVector3Array()
				for m in 13:
					ring.append(Vector3(cos(TAU * m / 12.0) * 0.022, 0.020 + sin(TAU * m / 12.0) * 0.022, 0.004))
				p.tube("verd", ring, 0.005, 5)
				p.pop()
		10:      # opals. They still are
			p.bx("vt.nv", -0.17, 0.0, -0.09, 0.17, 0.035, 0.09, 0.010)
			for q: Array in [[-0.10, 0.032], [0.0, 0.042], [0.10, 0.028]]:
				p.ball("opal", Vector3(q[0], 0.035 + float(q[1]) * 0.7, 0.0), q[1], 16, 0.85)
		11:      # the bulb of a flower. One of these was a house
			p.lathe("gz.wh", PackedVector2Array([v2(0.055, 0.0), v2(0.085, 0.13), v2(0.095, 0.14), v2(0.080, 0.14), v2(0.075, 0.12), v2(0.0, 0.12)]), 18)
			p.lathe("pt.#9a6432", PackedVector2Array([v2(0.030, 0.12), v2(0.052, 0.15), v2(0.040, 0.19), v2(0.012, 0.215), v2(0.0, 0.22)]), 14)
			p.tube("pt.#7fa04a", PackedVector3Array([Vector3(0, 0.20, 0), Vector3(0.004, 0.27, 0.0)]), [0.012, 0.002], 6)
		12:      # the tooth of something out of the sea
			p.tube("cal.o", PackedVector3Array([Vector3(-0.20, 0.05, 0.0), Vector3(-0.08, 0.05, 0.03), Vector3(0.06, 0.08, 0.03), Vector3(0.16, 0.16, 0.0)]), [0.045, 0.040, 0.026, 0.003], 10, true)
			p.bx("maho", -0.14, 0.0, -0.03, 0.02, 0.02, 0.07, 0.004)
		_:      # paper
			for i in 3:
				p.bx("pp.cm", -0.17, 0.052 * i, -0.09, 0.17, 0.052 * i + 0.047, 0.09, 0.002)
				p.bx("pt.cr", -0.025, 0.052 * i - 0.001, -0.0915, 0.025, 0.052 * i + 0.049, 0.0915, 0.0)
	return nm


static func _shelves(z: Node3D, k: Cd, r: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	Sets.on(z, r, 2, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			var x0 := 1.55 if s > 0.0 else -8.75
			for i in 9:
				var x := x0 + 0.90 * i
				k.bx("maho", x - 0.022, 0.0, 0.0, x + 0.022, 3.30, 0.36, 0.004, "b")
			for m in 6:
				var y := 0.30 + 0.575 * m
				k.bx("maho", x0, y - 0.03, 0.0, x0 + 7.2, y, 0.36, 0.004)
				if m == 5:
					continue
				for i in 8:
					var x := x0 + 0.45 + 0.90 * i
					var j := (i * 5 + m * 3 + (7 if s > 0.0 else 0)) % 14
					k.put(_money(k, j), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), Vector3(x + rng.randf_range(-0.06, 0.06), y, 0.19)))
					k.bx("cal.o", x - 0.040, y - 0.026, 0.36, x + 0.040, y - 0.004, 0.363, 0.0)      # (what one of it bought, in pips)
					for n in 1 + (i * 3 + m) % 5:
						k.lathe_z("pt.bk", Vector3(x - 0.028 + 0.014 * n, y - 0.015, 0.363), 0.0045, 0.0008, 5)
			k.bx("maho", x0, 0.0, 0.0, x0 + 7.2, 0.27, 0.34, 0.0, "b")
			k.mould("brass", PackedVector2Array([v2(x0 - 0.02, 3.34), v2(x0 + 7.22, 3.34)]), Cd.prof_flat(0.0, 0.10, 0.40, 0.02), false)
			k.sol_box(x0, 0.0, 0.0, x0 + 7.2, 3.3, 0.38))
	k.put(Craft.ladder(k, 2.4), Transform3D(Basis(Vector3.UP, PI), Vector3(-4.6, 0.0, -8.65)))
	z.thing({"id": "office.shelves", "p": Vector3(-15.8, 1.6, -7.8), "kind": "look", "reach": 3.4})
	z.thing({"id": "office.shelves2", "p": Vector3(-6.2, 1.6, -7.8), "kind": "look", "reach": 3.4})
	z.thing({"id": "office.bulb", "p": Vector3(-8.0, 1.2, -7.8), "kind": "look", "reach": 2.0})
