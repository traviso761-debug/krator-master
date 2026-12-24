extends RefCounted
## THE ARMOURY (2026-12-24): *His flashing eyes, his floating hair.* The Biwēr have kept every blade the citadel ever owned and used none of them for a hundred and
## ninety years, and what is not used is jewellery. So the armoury is a jewel case, twenty metres long: its walls are velvet with a bed pressed for each piece, its lid is
## lined with buttoned satin and has a glass in it, and it stands propped open on two brass stays, because once it had been lifted nobody could be found to let it down
## *(p)*. All the light comes in under the lid. On the back wall they have laid out the Flashing Eye, of two hundred sabres; over it floats the hair, black horsetails in
## rows, with a wave going through them; and in the middle, on the works of a musical box, a suit of armour dances on the point of one foot. There is nobody in it.
## Three beds are empty. And in the far corner, behind a piece of sacking, are the muskets, twelve, greased, which are what the citadel is in fact defended with.
## Axes: the guard's own (cd_z_guard.gd). The lid's outside is cd_shell_guard.gd's.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const WARM := Color(1.0, 0.80, 0.54)
const DAY := Color(0.92, 0.96, 1.0)
const X0 := -3.6
const X1 := 17.0
const Z0 := -30.0
const Z1 := -16.0
const WALL := 5.3                                    # the case's own walls
const HINGE := Vector2(5.55, -31.2)                  # the lid's back edge: height, z
const RISE := 0.086                                  # and how it goes up from there toward the yard
const EYE := Vector2(2.2, 2.72)                      # the Flashing Eye, on the north wall: from the wall's middle, and its height
const STAGE := Vector3(8.9, 0.0, -22.4)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the height of the lid's rim at z
static func rim(z: float) -> float:
	return HINGE.x + (z - HINGE.y) * RISE


## and of the satin inside it, without its buttons
static func satin(z: float) -> float:
	var t := (z + 23.0) / 7.4
	return rim(z) + 0.42 + 0.80 * maxf(0.0, 1.0 - t * t)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var P := Cd.rect2(X0, Z0, X1, Z1)
	var r := Rooms.dress(z, "guard.arms", {
		"bands": [[0.0, 0.16, "cu.bk", 0.02], [0.16, 0.86, "lq.bk"], [0.86, 0.92, "brass", 0.02], [0.92, 99.0, "vt.cr"]], "wall_h": WALL,
		"door": {"o": {"w": 2.0, "h": 3.16, "head": "key", "n": 9, "orders": [[0.06, -0.05, "gilt"], [0.16, -0.025, "brass"]], "rev": "brass", "sill": "brass"}}}, {})
	k.flat("blk", P, 0.0, true)
	k.sol_floor(P, 0.0)
	for q: Array in [[0.42, 0.45], [0.55, 0.60]]:
		k.band("brass", Cd.inset(P, q[0]), Cd.inset(P, q[1]), 0.004)
	k.sweep("brass", P, PackedVector2Array([v2(0.0, -0.10), v2(0.03, -0.09), v2(0.045, -0.03), v2(0.09, 0.0), v2(0.08, 0.06), v2(-0.10, 0.07)]), WALL, {"closed": true, "flip": true})
	_keyhole(k)
	_lid(z, k)
	_eye(z, k, r)
	_hair(z, k)
	_stage(z, k)
	_trays(z, k, r)
	_tables(z, k)
	_crown(z, k)
	_corner(z, k)
	for q: Array in [[2.6, "cr"], [5.0, "gr"], [12.8, "bl"], [15.2, "vi"]]:
		k.put(Regalia.armour(k, q[1]), Transform3D(Basis(Vector3.UP, PI), Vector3(q[0], 0.0, -16.75)))
		k.sol_cyl(Vector3(q[0], 0, -16.75), 0.36, 1.9)
	# what light there is: a strip twenty metres long under the lid
	z.area(Vector3(6.7, 6.12, -15.72), Vector3(0, -0.16, -1), 19.6, 1.25, DAY, 2.2, 24.0, {"role": "day", "gi": 1.4, "fog": 0.5})
	for s: float in [-1.0, 1.0]:
		z.area(Vector3(6.7 + s * 10.0, 5.75, -19.6), Vector3(-s, -0.2, 0), 6.0, 0.7, DAY, 1.3, 12.0, {"role": "day", "gi": 1.0, "fog": 0.3})
	z.probe(Vector3(6.7, 2.9, -22.8), Vector3(21.0, 8.8, 14.6), {"interior": true, "box": true, "off": Vector3(-1.6, -0.7, 2.6)})
	z.thing({"id": "guard.arms.eye", "p": Vector3(6.7 + EYE.x, EYE.y, Z0 + 0.2), "kind": "look", "reach": 8.0})
	z.thing({"id": "guard.arms.hair", "p": Vector3(8.9, 5.6, -27.4), "kind": "look", "reach": 9.0})
	z.thing({"id": "guard.arms.lid", "p": Vector3(6.7, 6.6, -22.4), "kind": "look", "reach": 9.0})
	z.thing({"id": "guard.arms.armour", "p": Vector3(12.8, 1.4, -16.8), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the way in
## a keyhole one can walk through, a hundred times the size of the one that belongs to such a case; the shell draws its outer half with its scutcheon
static func _keyhole(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(8.9, 0, 0)))
	k.sol_floor(Cd.rect2(-1.2, -16.1, 1.2, -14.6), 0.0)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[[1.25, 0.0], [1.0, 0.0], [0.56, 1.66], [1.25, 1.66]], [[1.25, 1.66], [0.58, 1.66], [0.86, 2.3], [1.25, 2.3]], [[1.25, 2.3], [0.86, 2.3], [0.5, 3.0], [0.0, 3.17], [0.0, 3.4], [1.25, 3.4]]]:
			var pts := PackedVector3Array()
			for p: Array in q:
				pts.append(Vector3(s * float(p[0]), p[1], -14.62))
				pts.append(Vector3(s * float(p[0]), p[1], -16.02))
			k.sol_hull(pts)
	k.pop()


# ------------------------------------------------------------------ the lid from within
static func _lid(z: Node3D, k: Cd) -> void:
	# its rim, a board all round lined with satin
	var y0 := func(q: float) -> float: return rim(q)
	for s in 2:      # the ends
		var x := X0 - 0.05 if s == 0 else X1 + 0.05
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for i in 29:
			var q := lerpf(Z0 - 0.1, Z1 + 0.1, i / 28.0)
			A.append(Vector3(x, y0.call(q), q))
			B.append(Vector3(x, satin(q) + 0.12, q))
		k.rule("sk.wh", A, B, 1.0 if s == 0 else -1.0)
		var lip := PackedVector3Array()
		for p in A:
			lip.append(p + Vector3(0, 0.02, 0))
		k.tube("brass", lip, 0.045, 8, true)
	for s in 2:      # back and front
		var q := Z0 - 0.05 if s == 0 else Z1 + 0.05
		var n := Vector3(0, 0, 1.0 if s == 0 else -1.0)
		k.quad("sk.wh", Vector3(X0 - 0.1, y0.call(q), q), Vector3(X1 + 0.1, y0.call(q), q), Vector3(X1 + 0.1, satin(q) + 0.12, q), Vector3(X0 - 0.1, satin(q) + 0.12, q), n)
		k.tube("brass", PackedVector3Array([Vector3(X0 - 0.05, float(y0.call(q)) + 0.02, q), Vector3(X1 + 0.05, float(y0.call(q)) + 0.02, q)]), 0.045, 8, true)
	# the hinge: seven knuckles as long as a man's arm
	for j in 7:
		var x := lerpf(X0 + 1.6, X1 - 1.6, j / 6.0)
		k.tube("brass", PackedVector3Array([Vector3(x - 0.42, 5.42, Z0 + 0.03), Vector3(x + 0.42, 5.42, Z0 + 0.03)]), 0.075, 14, true)
		k.bx("brass", x - 0.36, 5.44, Z0 - 0.02, x + 0.36, 6.0, Z0 + 0.012, 0.005)
	# buttoned satin: cushions between buttons, set on the slant
	var a := 1.144
	var b := 1.0
	var n := 8
	var nx := 18 * n
	var nz := 14 * n
	var rows: Array = []
	for j in nz + 1:
		var q := Z0 + 14.0 * j / nz
		var row := PackedVector3Array()
		var base := satin(q)
		for i in nx + 1:
			var x := X0 + 20.6 * i / nx
			var u := (x - X0) / a + (q - Z0) / b
			var v := (x - X0) / a - (q - Z0) / b
			var f := absf(sin(PI * u * 0.5)) * absf(sin(PI * v * 0.5))
			row.append(Vector3(x, base + 0.10 - 0.24 * pow(f, 0.55), q))
		rows.append(row)
	k.sheet("sk.wh", rows, false, 1.0)
	for j in 15:
		for i in 19:
			if (i + j) % 2:
				continue
			var p := Vector3(X0 + a * i, 0, Z0 + b * j)
			if p.x < X0 + 0.2 or p.x > X1 - 0.2 or p.z < Z0 + 0.2 or p.z > Z1 - 0.2:
				continue
			k.put(_button(k), Transform3D(Basis.IDENTITY, Vector3(p.x, satin(p.z) + 0.085, p.z)))
	# the glass in the lid
	var c := Vector3(8.9, satin(-22.4) - 0.23, -22.4)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.5 * RISE), c))
	var oval := PackedVector2Array()
	for i in 64:
		oval.append(v2(cos(TAU * i / 64.0) * 2.55, sin(TAU * i / 64.0) * 1.65))
	k.flat("mi", oval, 0.0, false)
	var ring := PackedVector3Array()
	for i in 65:
		ring.append(Vector3(cos(TAU * i / 64.0) * 2.58, 0.02, sin(TAU * i / 64.0) * 1.68))
	k.tube("gilt", ring, 0.085, 9)
	for i in 40:
		var t := TAU * i / 40.0
		k.ball("gilt", Vector3(cos(t) * 2.71, 0.03, sin(t) * 1.81), 0.062, 8)
	k.pop()
	# the two stays, and the catches they have been resting on since
	for s: float in [-1.0, 1.0]:
		var x := 6.7 + s * 10.72
		k.tube("brass", PackedVector3Array([Vector3(x, 5.34, -19.4), Vector3(x, rim(-17.0) + 0.1, -17.0)]), 0.06, 12, true)
		for q: Vector3 in [Vector3(x, 5.36, -19.4), Vector3(x, rim(-17.0) + 0.08, -17.0)]:
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), q))
			k.lathe("brass", PackedVector2Array([v2(0.0, -0.10), v2(0.14, -0.10), v2(0.15, 0.0), v2(0.14, 0.10), v2(0.0, 0.10)]), 18)
			k.pop()
	# no sun comes through a lid
	(z.sh as Cd).quad("shade", Vector3(X0 - 0.9, rim(Z0 - 0.9) + 1.5, Z0 - 0.9), Vector3(X1 + 0.9, rim(Z0 - 0.9) + 1.5, Z0 - 0.9), Vector3(X1 + 0.9, rim(Z1 + 1.6) + 1.2, Z1 + 1.6), Vector3(X0 - 0.9, rim(Z1 + 1.6) + 1.2, Z1 + 1.6), Vector3.UP)


static func _button(k: Cd) -> String:
	var nm := "satin_button"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("gilt", PackedVector2Array([v2(0.0, -0.045), v2(0.030, -0.038), v2(0.050, -0.012), v2(0.045, 0.01)]), 10)
	return nm


# ------------------------------------------------------------------ the Flashing Eye
static func _lid_up(x: float) -> float:
	return 1.62 * pow(maxf(0.0, 1.0 - pow(absf(x) / 4.2, 2.1)), 0.75)


static func _lid_low(x: float) -> float:
	return -1.28 * pow(maxf(0.0, 1.0 - pow(absf(x) / 4.2, 1.9)), 0.85)


static func _eye(z: Node3D, k: Cd, r: Dictionary) -> void:
	var sword := Regalia.sword(k)
	var dagger := _dagger(k, "go")
	var blue := _leafblade(k)
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(EYE.x, EYE.y, 0.0)))
		var up := PackedVector2Array()
		var low := PackedVector2Array()
		for i in 49:
			var x := -4.2 + 8.4 * i / 48.0
			up.append(v2(x, _lid_up(x)))
			low.append(v2(x, _lid_low(x)))
		var all := low.duplicate()
		for i in range(47, 0, -1):
			all.append(up[i])
		k.plate("vt.#25040a", all, 0.012)
		for l: PackedVector2Array in [up, low]:
			var t := PackedVector3Array()
			for p in l:
				t.append(Vector3(p.x, p.y, 0.05))
			k.tube("brass", t, 0.052, 9, true)
		# the white of it: sabres, points out, two and three deep toward the corners
		var far := func(a: float) -> float:
			var d := v2(cos(a), sin(a))
			var q := 0.9
			while q < 4.3:
				var p := d * q
				if absf(p.x) >= 4.18 or p.y > _lid_up(p.x) or p.y < _lid_low(p.x):
					break
				q += 0.02
			return q
		for i in 88:
			var a := TAU * (i + 0.5) / 88.0
			var room: float = float(far.call(a)) - 0.09 - 1.24
			var d := v2(cos(a), sin(a))
			var turn := Basis(Vector3.BACK, a - PI * 0.5)
			if room < 0.62:
				if room > 0.14:
					k.put(dagger, Transform3D(turn.scaled(Vector3.ONE * room / 0.42), Vector3(d.x * 1.24, d.y * 1.24, 0.05 + 0.012 * (i % 2))))
				continue
			var n := maxi(1, roundi(room / 0.88))
			var s := room / n
			for j in n:
				var q := 1.24 + s * j
				k.put(sword, Transform3D(turn.scaled(Vector3.ONE * s / 0.92), Vector3(d.x * q, d.y * q, 0.045 + 0.014 * ((i + j) % 3))))
				if j > 0:      # (and one between, where they spread)
					var a2 := a + TAU / 176.0
					var room2: float = float(far.call(a2)) - 0.09 - q
					if room2 > 0.5:
						k.put(sword, Transform3D(Basis(Vector3.BACK, a2 - PI * 0.5).scaled(Vector3.ONE * minf(s, room2) / 0.92), Vector3(cos(a2) * q, sin(a2) * q, 0.040)))
		# the colour of it: blued spear blades, two rows of them
		for i in 40:
			var a := TAU * i / 40.0
			k.put(blue, Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3(cos(a) * 0.58, sin(a) * 0.58, 0.075)))
			var b := a + TAU / 80.0
			k.put(blue, Transform3D(Basis(Vector3.BACK, b - PI * 0.5).scaled(Vector3.ONE * 0.62), Vector3(cos(b) * 0.56, sin(b) * 0.56, 0.105)))
		for q: Array in [[1.21, 0.045], [0.56, 0.05]]:
			var ring := PackedVector3Array()
			for i in 65:
				ring.append(Vector3(cos(TAU * i / 64.0) * float(q[0]), sin(TAU * i / 64.0) * float(q[0]), 0.10))
			k.tube("brass", ring, q[1], 9)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.08)))      # and the dark in the middle, in which one sees oneself
		k.lathe("obs", PackedVector2Array([v2(0.54, 0.0), v2(0.50, 0.06), v2(0.36, 0.13), v2(0.18, 0.165), v2(0.0, 0.175)]), 48)
		k.pop()
		k.push(Transform3D(Basis(Vector3.UP, -0.35) * Basis(Vector3.RIGHT, -0.4), Vector3(-0.17, 0.20, 0.20)))
		k.lathe_z("mi", Vector3.ZERO, 0.085, 0.012, 24)
		k.pop()
		k.ball("gz.cr", Vector3(-4.02, -0.05, 0.05), 0.10, 16)
		# the lashes
		for i in 25:
			var x := lerpf(-3.75, 3.75, i / 24.0)
			var y := _lid_up(x)
			var slope := (_lid_up(x + 0.05) - _lid_up(x - 0.05)) / 0.1
			var nn := v2(-slope + x * 0.10, 1.0).normalized()
			var s := 0.70 + 0.16 * sin(i * 1.9) + 0.012 * absf(x) * absf(x)
			s = minf(s, (2.50 - y - 0.10) / maxf(0.2, nn.y))
			k.put(sword, Transform3D(Basis(Vector3.BACK, atan2(nn.y, nn.x) - PI * 0.5).scaled(Vector3.ONE * s / 0.92), Vector3(x + nn.x * 0.07, y + nn.y * 0.07, 0.055)))
		for i in 19:
			var x := lerpf(-3.4, 3.4, i / 18.0)
			var y := _lid_low(x)
			var slope := (_lid_low(x + 0.05) - _lid_low(x - 0.05)) / 0.1
			var nn := v2(slope + x * 0.05, -1.0).normalized()
			k.put(dagger, Transform3D(Basis(Vector3.BACK, atan2(nn.y, nn.x) - PI * 0.5).scaled(Vector3.ONE * 0.85), Vector3(x + nn.x * 0.07, y + nn.y * 0.07, 0.045)))
		k.pop())
	# a picture lamp for it, hid among the hair
	z.area(Vector3(8.9, 5.55, -27.7), Vector3(0, -0.62, -1), 6.0, 0.25, WARM, 2.6, 7.0, {"role": "eve", "by": 0.22, "gi": 0.6, "fog": 0.2})


## a spear blade 0.58 m long from its socket, flat to z, point at +y; blued, with a rib
static func _leafblade(k: Cd) -> String:
	var nm := "leafblade"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var l: Array = [[0.0, 0.022], [0.06, 0.020], [0.12, 0.052], [0.24, 0.060], [0.40, 0.040], [0.58, 0.0]]
	for i in l.size() - 1:
		var a: Array = l[i]
		var b: Array = l[i + 1]
		var t := 0.016
		for s: float in [-1.0, 1.0]:
			if float(b[1]) > 0.0:
				p.quad("gilt" if i == 0 else "blued", Vector3(0, a[0], t), Vector3(s * float(a[1]), a[0], 0), Vector3(s * float(b[1]), b[0], 0), Vector3(0, b[0], t * (0.8 if i > 2 else 1.0)), Vector3(s * 0.35, 0, 1))
			else:
				p.face("blued", PackedVector3Array([Vector3(0, a[0], t * 0.8), Vector3(s * float(a[1]), a[0], 0), Vector3(0, b[0], 0)]), Vector3(s * 0.35, 0, 1))
	return nm


# ------------------------------------------------------------------ the floating hair
static func _hair(z: Node3D, k: Cd) -> void:
	var rows: Array = []
	for j in 8:
		var q := -29.35 + 0.62 * j
		var y := satin(q) - 0.36 - 0.10 * sin(j * 0.9)
		k.tube("brass", PackedVector3Array([Vector3(1.6, y + 0.05, q), Vector3(X1 - 0.3, y + 0.05, q)]), 0.016, 7, true)
		for i in 5:
			var x := lerpf(1.9, X1 - 0.6, i / 4.0)
			k.tube("brass", PackedVector3Array([Vector3(x, y + 0.05, q), Vector3(x, satin(q) + 0.05, q)]), 0.008, 5)
		var w := Cd.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = 40 + j
		var n := 29
		for i in n:
			var x := lerpf(1.8, X1 - 0.5, (i + 0.5 * (j % 2)) / n)
			var s := (0.80 + 0.34 * sin(x * 0.55 + j * 0.8) + rng.randf_range(-0.06, 0.06)) * (1.0 - 0.055 * j)
			w.put(_hank(w, "wh" if j == 3 and i == 17 else "bk"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, s, 1.0)), Vector3(x, 0, 0)))
		rows.append(z.mover("Hair%d" % j, w, Transform3D(Basis.IDENTITY, Vector3(0, y, q))))
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		var now := float(t[0])
		for j in rows.size():
			var h: Node3D = rows[j]
			h.rotation.x = 0.085 * sin(now * 0.9 - j * 0.78) + 0.03 * sin(now * 0.31 + j)
			h.position.x = 0.03 * sin(now * 0.53 - j * 0.6))


## a horsetail in its cup, 1.3 m, hanging from the origin
static func _hank(k: Cd, hue: String) -> String:
	var nm := "hank_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("gilt", PackedVector2Array([v2(0.026, -0.075), v2(0.040, -0.07), v2(0.036, -0.03), v2(0.018, 0.0), v2(0.008, 0.045), v2(0.0, 0.05)]), 10)
	var rows: Array = []
	for j in 10:
		var u := j / 9.0
		var w: float = [0.026, 0.044, 0.056, 0.060, 0.058, 0.052, 0.043, 0.031, 0.017, 0.002][j]
		var m := Vector3(0.05 * sin(u * 4.2), 0, 0.045 * sin(u * 3.1 + 0.8) - 0.032)
		var row := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			var q := w * (1.0 + 0.20 * cos(a * 4.0 + u * 2.0))
			row.append(Vector3(cos(a) * q, -0.05 - 1.25 * u, sin(a) * q) + m * u)
		rows.append(row)
	p.sheet("sk." + hue, rows, true, 1.0)
	return nm


# ------------------------------------------------------------------ the dancer
static func _stage(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, STAGE))
	k.lathe("lq.bk", PackedVector2Array([v2(1.62, 0.0), v2(1.62, 0.10), v2(1.50, 0.12), v2(1.42, 0.13)]), 64)
	# the works show through an arch in front
	var gap := 0.52
	k.lathe("lq.cr", PackedVector2Array([v2(1.40, 0.13), v2(1.40, 0.56)]), 56, PI * 0.5 + gap, PI * 0.5 + TAU - gap)
	k.lathe("lq.cr", PackedVector2Array([v2(1.40, 0.50), v2(1.40, 0.56)]), 12, PI * 0.5 - gap, PI * 0.5 + gap)
	k.lathe("vt.bk", PackedVector2Array([v2(0.66, 0.12), v2(0.66, 0.60)]), 40)
	k.flat("vt.bk", Cd.ring(40, 1.40), 0.125, true)
	for s: float in [-1.0, 1.0]:
		var a := PI * 0.5 + s * gap
		k.bx("brass", cos(a) * 1.40 - 0.035, 0.12, sin(a) * 1.40 - 0.035, cos(a) * 1.40 + 0.035, 0.56, sin(a) * 1.40 + 0.035, 0.008)
	k.lathe("brass", PackedVector2Array([v2(1.38, 0.55), v2(1.47, 0.56), v2(1.50, 0.60), v2(1.47, 0.645), v2(1.36, 0.65)]), 64)
	k.flat("mi", Cd.ring(64, 1.37), 0.645, true)
	for i in 36:
		var a := TAU * i / 36.0
		k.ball("pearl", Vector3(cos(a) * 1.505, 0.60, sin(a) * 1.505), 0.036, 10)
	k.sol_cyl(Vector3.ZERO, 1.50, 0.62)
	# the comb: forty teeth, the longest the lowest
	for i in 40:
		var x := -0.52 + 1.04 * i / 39.0
		k.bx("steel", x - 0.010, 0.335, 1.16 - 0.004 * i * 0.4, x + 0.010, 0.345, 1.30, 0.0)
	k.bx("brass", -0.56, 0.30, 1.27, 0.56, 0.36, 1.33, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx("brass", s * 0.60 - 0.025, 0.125, 0.84, s * 0.60 + 0.025, 0.42, 1.06, 0.006)
	k.pop()
	var roll := Cd.new()
	roll.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
	roll.lathe("brass", PackedVector2Array([v2(0.0, -0.57), v2(0.15, -0.57), v2(0.155, -0.56), v2(0.155, 0.56), v2(0.15, 0.57), v2(0.0, 0.57)]), 30)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 40:
		for j in 7:
			var a := TAU * (j / 7.0 + rng.randf() * 0.10 + 0.13 * sin(i * 0.7))
			roll.push(Transform3D(Basis(Vector3.UP, a), Vector3(0, -0.52 + 1.04 * i / 39.0, 0)))
			roll.bx("steel", 0.150, -0.004, -0.004, 0.172, 0.004, 0.004, 0.0)
			roll.pop()
	roll.pop()
	var drum: Node3D = z.mover("Roll", roll, Transform3D(Basis.IDENTITY, STAGE + Vector3(0, 0.33, 0.985)))
	var w := Cd.new()
	_dancer(w)
	var who: Node3D = z.mover("Dancer", w, Transform3D(Basis.IDENTITY, STAGE + Vector3(0, 0.65, 0)))
	var fl := _flecks(z)
	var st := {"a": 0.0, "v": 0.16, "wound": 0.0}
	z.tick(func(dt: float) -> void:
		st["wound"] = maxf(0.0, float(st["wound"]) - dt)
		var want := 0.16 + 1.15 * smoothstep(0.0, 6.0, float(st["wound"]))
		st["v"] = lerpf(float(st["v"]), want, 1.0 - exp(-dt * 0.8))
		st["a"] = fposmod(float(st["a"]) + float(st["v"]) * dt, TAU * 100.0)
		who.rotation.y = -float(st["a"])
		who.position.y = STAGE.y + 0.65 + 0.012 * sin(float(st["a"]) * 3.0)
		drum.rotation.x = float(st["a"]) * 0.5
		fl.set_shader_parameter("turn", float(st["a"]))
		fl.set_shader_parameter("energy", 0.13 + 0.33 * smoothstep(0.2, 1.1, float(st["v"]))))
	z.set_meta("dancer", st)
	z.use(STAGE + Vector3(0.0, 0.5, 1.45), "Wind it up", func() -> bool:
		st["wound"] = 40.0
		z.host.sound("musicbox", z.to_global(STAGE + Vector3(0, 0.6, 0)), 0.0)
		return true, {"reach": 3.0, "sub": "there is nobody in it"})
	z.thing({"id": "guard.arms.dancer", "p": STAGE + Vector3(0, 1.7, 0), "kind": "use", "reach": 4.0})


static func _flecks(z: Node3D) -> ShaderMaterial:
	var vs := PackedVector3Array()
	var cust := PackedFloat32Array()      # (a normal is packed as a direction and loses its length: the ray goes in a channel of its own)
	var uv := PackedVector2Array()
	var cs := PackedColorArray()
	var ix := PackedInt32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for j in 150:
		var a := rng.randf() * TAU
		var e := rng.randf_range(-0.34, 0.40)
		var big := rng.randf_range(0.007, 0.017)
		var hue: Color = [Color(1, 1, 1), Color(1.0, 0.86, 0.66), Color(1.0, 0.62, 0.74), Color(0.72, 0.84, 1.0)][j % 4 if j % 3 else 0]
		hue.a = rng.randf_range(0.45, 1.0)
		var n := vs.size()
		for c: Vector2 in [v2(0, 0), v2(1, 0), v2(1, 1), v2(0, 1)]:
			vs.append(STAGE + Vector3(0, 1.9, 0))
			cust.append_array([a, e, big, 0.0])
			uv.append(c)
			cs.append(hue)
		ix.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_COLOR] = cs
	arr[Mesh.ARRAY_INDEX] = ix
	arr[Mesh.ARRAY_CUSTOM0] = cust
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mesh.custom_aabb = AABB(Vector3(X0, 0, Z0), Vector3(X1 - X0, 8.0, Z1 - Z0))
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_fleck.gdshader")
	m.set_shader_parameter("eye", STAGE + Vector3(0, 1.9, 0))
	m.set_shader_parameter("mid", Vector3((X0 + X1) * 0.5, 3.2, (Z0 + Z1) * 0.5))
	m.set_shader_parameter("reach", Vector3((X1 - X0) * 0.5 - 0.10, 3.18, (Z1 - Z0) * 0.5 - 0.10))
	m.set_shader_parameter("energy", 0.13)
	m.render_priority = 2
	var mi := MeshInstance3D.new()
	mi.name = "Flecks"
	mi.mesh = mesh
	mi.material_override = m
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	return m


## a suit of white and rose lacquer on the point of one foot, arms over its head, its skirt of plates standing straight out; a key in its back. Its face is the dark inside a cap
static func _dancer(w: Cd) -> void:
	var white := Regalia._plate(w, "lq.wh")
	var rose := Regalia._plate(w, "lq.#e9899f")
	var gold := Regalia._plate(w, "gilt")
	w.push(Transform3D(Basis(Vector3.BACK, 0.035), Vector3.ZERO))
	var limb := func(key: String, a: Vector3, b: Vector3, r0: float, r1: float, r2: float) -> void:
		var pts := PackedVector3Array()
		var rr: Array = []
		for i in 7:
			var t := i / 6.0
			pts.append(a.lerp(b, t))
			rr.append(lerpf(r0, r2, t) + (r1 - (r0 + r2) * 0.5) * sin(t * PI))
		w.tube(key, pts, rr, 14, true)
	# the leg it stands on
	w.lathe("sk.pk", PackedVector2Array([v2(0.0, 0.0), v2(0.016, 0.002), v2(0.026, 0.03), v2(0.036, 0.09), v2(0.044, 0.15), v2(0.040, 0.20)]), 16)
	for s: float in [-1.0, 1.0]:      # (its ribbons)
		var bow := PackedVector3Array()
		for i in 15:
			var t := i / 14.0
			bow.append(Vector3(sin(t * TAU * 1.5 * s) * (0.044 + 0.008 * t), 0.16 + 0.17 * t, cos(t * TAU * 1.5 * s) * (0.044 + 0.008 * t)))
		w.tube("sk.pk", bow, 0.006, 5)
	limb.call("lq.wh", Vector3(0, 0.19, 0), Vector3(0.004, 0.56, 0.01), 0.040, 0.064, 0.050)
	w.bx("gilt", -0.006, 0.24, 0.05, 0.014, 0.50, 0.068, 0.004)
	w.ball("gilt", Vector3(0.004, 0.595, 0.016), 0.060, 16)
	limb.call("lq.wh", Vector3(0.004, 0.63, 0.01), Vector3(0.05, 1.04, 0), 0.056, 0.080, 0.082)
	# and the one it does not
	limb.call("lq.wh", Vector3(-0.06, 1.02, 0), Vector3(-0.40, 0.82, 0.10), 0.080, 0.078, 0.056)
	w.ball("gilt", Vector3(-0.425, 0.805, 0.108), 0.060, 16)
	limb.call("lq.wh", Vector3(-0.41, 0.775, 0.10), Vector3(-0.115, 0.625, 0.055), 0.048, 0.058, 0.038)
	limb.call("sk.pk", Vector3(-0.125, 0.63, 0.055), Vector3(0.045, 0.56, 0.055), 0.040, 0.038, 0.014)
	# the skirt: two storeys of plates, on edge to the world
	for q: Array in [[1.045, 0.10, 0, 4], [1.085, 0.02, 1, 3]]:
		for j in int(q[3]):
			var rad := 0.19 + 0.115 * j
			var n := roundi(TAU * rad / 0.095)
			var fall: float = float(q[1]) + 0.035 * j
			for i in n:
				var a := TAU * (i + 0.5 * (j % 2)) / n
				var out := Vector3(cos(a), 0, sin(a))
				var y := -(out * cos(fall) - Vector3.UP * sin(fall)).normalized()
				var side := y.cross(Vector3.UP).normalized()
				var nn := side.cross(y).normalized()
				var key := gold if j == int(q[3]) - 1 else (rose if (j + int(q[2])) % 2 == 0 else white)
				w.put(key, Transform3D(Basis(side, y, nn).scaled_local(Vector3(2.35, 2.35, 1.6)), out * rad + Vector3(0, float(q[0]) - 0.03 * j - 0.006 * (i % 2), 0)))
	# the coat
	w.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.72)), Vector3.ZERO))
	w.lathe("vt.bk", PackedVector2Array([v2(0.16, 0.98), v2(0.135, 1.07), v2(0.112, 1.14), v2(0.135, 1.26), v2(0.165, 1.37), v2(0.155, 1.46), v2(0.08, 1.51), v2(0.050, 1.53), v2(0.050, 1.60)]), 26)
	w.lathe("gilt", PackedVector2Array([v2(0.150, 1.05), v2(0.165, 1.06), v2(0.150, 1.11), v2(0.125, 1.12)]), 26)
	w.pop()
	for j in 6:
		var y := 1.185 + 0.050 * j
		var rx: float = [0.122, 0.138, 0.154, 0.166, 0.172, 0.170][j]
		var n := roundi(TAU * rx * 0.87 / 0.041)
		for i in n:
			var a := TAU * (i + 0.5 * (j % 2)) / n
			var o := Vector3(cos(a) * 0.72, 0, sin(a)).normalized()
			w.put(white if j != 5 else rose, Transform3D(Basis(Vector3.UP.cross(o).normalized(), Vector3.UP, o), Vector3(cos(a) * rx, y, sin(a) * rx * 0.72)))
	w.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.345, 0.128)))
	w.lathe_z("gilt", Vector3.ZERO, 0.070, 0.014, 28)
	w.lathe_z("mi", Vector3(0, 0, 0.010), 0.058, 0.010, 28)
	w.pop()
	# the arms, in a ring overhead
	for s: float in [-1.0, 1.0]:
		var sh := Vector3(s * 0.175, 1.455, 0)
		var el := Vector3(s * 0.345, 1.76, 0.05)
		var wr := Vector3(s * 0.155, 2.045, 0.085)
		w.push(Transform3D(Basis(Vector3.BACK, -s * 0.5), sh))
		w.lathe("lq.#e9899f", PackedVector2Array([v2(0.105, -0.045), v2(0.100, 0.01), v2(0.075, 0.055), v2(0.035, 0.080), v2(0.0, 0.085)]), 18)
		w.lathe("gilt", PackedVector2Array([v2(0.100, -0.055), v2(0.112, -0.045), v2(0.104, -0.030)]), 18)
		w.pop()
		limb.call("vt.bk", sh, el, 0.046, 0.046, 0.038)
		w.ball("gilt", el, 0.045, 12)
		limb.call("lq.wh", el, wr, 0.040, 0.044, 0.028)
		limb.call("mu.wh", wr, Vector3(s * 0.045, 2.105, 0.095), 0.024, 0.026, 0.010)
	# the head
	w.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 1.665, 0.01)))
	w.ball("obs", Vector3(0, -0.02, 0.005), 0.080, 16, 1.2)
	w.lathe("steel", PackedVector2Array([v2(0.106, 0.0), v2(0.108, 0.04), v2(0.094, 0.10), v2(0.058, 0.145), v2(0.022, 0.172), v2(0.010, 0.20), v2(0.0, 0.205)]), 24)
	w.lathe("gilt", PackedVector2Array([v2(0.106, -0.010), v2(0.116, 0.0), v2(0.116, 0.022), v2(0.107, 0.030)]), 24)
	w.lathe("mail", PackedVector2Array([v2(0.100, -0.004), v2(0.108, -0.06), v2(0.122, -0.115)]), 24, PI * 0.5 + 0.75, PI * 2.5 - 0.75)
	w.pop()
	var tail := PackedVector3Array()      # its plume streams, for it has been turning a long time
	for i in 10:
		var t := i / 9.0
		tail.append(Vector3(-0.02 - 0.52 * t, 1.875 - 0.10 * t + 0.05 * sin(t * 4.0), 0.01 + 0.24 * sin(t * 1.6)))
	w.tube("sk.wh", tail, [0.010, 0.024, 0.034, 0.040, 0.042, 0.040, 0.034, 0.026, 0.015, 0.002], 10, true)
	# the key
	w.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.30, -0.11)))
	w.tube("brass", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -0.17)]), 0.016, 10, true)
	for s: float in [-1.0, 1.0]:
		var loop := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			loop.append(Vector3(s * (0.078 + 0.062 * cos(a)), 0.052 * sin(a), -0.17))
		w.tube("brass", loop, 0.013, 8)
	w.pop()
	w.pop()


# ------------------------------------------------------------------ the beds
static func _ccw(l: PackedVector2Array) -> PackedVector2Array:
	var a := 0.0
	for i in l.size():
		a += l[i].cross(l[(i + 1) % l.size()])
	if a < 0.0:
		var m := l.duplicate()
		m.reverse()
		return m
	return l


static func _pl(q: Array) -> PackedVector2Array:
	var l := PackedVector2Array()
	for p: Array in q:
		l.append(v2(p[0], p[1]))
	return l


## the shape each piece leaves in the velvet, in its own frame
static func _print(what: String) -> PackedVector2Array:
	match what:
		"sword":
			return _pl([[-0.032, -0.02], [0.034, -0.02], [0.030, 0.135], [0.092, 0.140], [0.092, 0.195], [0.036, 0.200], [0.036, 0.50], [0.044, 0.74], [0.052, 0.955], [0.020, 0.945], [-0.026, 0.80], [-0.044, 0.50], [-0.040, 0.200], [-0.092, 0.195], [-0.092, 0.140], [-0.030, 0.135]])
		"straight":
			return _pl([[-0.036, -0.03], [0.036, -0.03], [0.030, 0.17], [0.145, 0.175], [0.145, 0.225], [0.040, 0.230], [0.036, 1.02], [0.0, 1.14], [-0.036, 1.02], [-0.040, 0.230], [-0.145, 0.225], [-0.145, 0.175], [-0.030, 0.17]])
		"dagger":
			return _pl([[-0.030, -0.02], [0.030, -0.02], [0.026, 0.12], [0.052, 0.125], [0.052, 0.165], [0.040, 0.26], [0.062, 0.435], [0.030, 0.425], [-0.022, 0.29], [-0.040, 0.165], [-0.052, 0.165], [-0.052, 0.125], [-0.026, 0.12]])
		"axe":
			return _pl([[-0.034, -0.02], [0.034, -0.02], [0.034, 0.80], [0.115, 0.76], [0.250, 0.695], [0.300, 0.90], [0.250, 1.105], [0.115, 1.04], [0.034, 1.00], [0.024, 1.20], [-0.024, 1.20], [-0.034, 1.00], [-0.090, 0.96], [-0.090, 0.84], [-0.034, 0.80]])
		"mace":
			return _pl([[-0.030, -0.02], [0.030, -0.02], [0.028, 0.60], [0.085, 0.63], [0.108, 0.72], [0.085, 0.81], [0.024, 0.86], [-0.024, 0.86], [-0.085, 0.81], [-0.108, 0.72], [-0.085, 0.63], [-0.028, 0.60]])
		"bow":
			var l := PackedVector2Array()
			for i in 25:
				l.append(_bowline(i / 24.0) + v2(0.055, 0))
			for i in range(24, -1, -1):
				l.append(v2(_bowline(i / 24.0).x * (1.0 if i < 3 or i > 21 else 0.0) - 0.045 * (1.0 if i < 3 or i > 21 else 1.0), _bowline(i / 24.0).y))
			return l
		"quiver":
			return _pl([[-0.075, -0.02], [0.075, -0.02], [0.105, 0.52], [0.135, 0.86], [-0.135, 0.86], [-0.105, 0.52]])
		"helm":
			return _pl([[-0.165, -0.17], [0.165, -0.17], [0.155, 0.04], [0.120, 0.13], [0.050, 0.21], [0.030, 0.30], [-0.030, 0.30], [-0.050, 0.21], [-0.120, 0.13], [-0.155, 0.04]])
	var o := PackedVector2Array()      # "round<radius in cm>"
	var R := float(what.trim_prefix("round")) * 0.01
	for i in 40:
		o.append(v2(cos(TAU * i / 40.0), sin(TAU * i / 40.0)) * R)
	return o


static func _bowline(t: float) -> Vector2:
	var y := lerpf(-0.66, 0.66, t)
	var u := absf(y) / 0.66
	return v2(0.20 * (1.0 - pow(u, 1.6)) - 0.03 + 0.10 * pow(maxf(0.0, u - 0.80) / 0.20, 1.5) + 0.03 * cos(u * 6.0) * (1.0 - u), y)


## a tray: velvet standing a hand's breadth off the wall with a bed cut in it for each piece. what: [[print, part or "", place, turn, size]…], the frame on the wall,
## the origin at the tray's lower middle
static func _tray(k: Cd, w: float, h: float, what: Array, key := "vt.#b3142a") -> void:
	var d := 0.085
	var holes: Array = []
	for q: Array in what:
		var l := PackedVector2Array()
		for p in _ccw(_print(q[0])):
			l.append((q[2] as Vector2) + (p * float(q[4])).rotated(q[3]))
		holes.append(l)
	if OS.is_debug_build():      # (a bed that runs into another, or over the edge, is a drawing fault)
		var room := PackedVector2Array([v2(-w * 0.5 + 0.03, 0.03), v2(w * 0.5 - 0.03, 0.03), v2(w * 0.5 - 0.03, h - 0.03), v2(-w * 0.5 + 0.03, h - 0.03)])
		for i in holes.size():
			if not Geometry2D.clip_polygons(holes[i], room).is_empty():
				push_warning("armoury: the bed of %s leaves its tray (%.2f by %.2f) at %s" % [what[i][0], w, h, what[i][2]])
			for j in i:
				if not Geometry2D.intersect_polygons(holes[i], holes[j]).is_empty():
					push_warning("armoury: the beds of %s at %s and %s at %s run into each other" % [what[i][0], what[i][2], what[j][0], what[j][2]])
	k.skin(key, -w * 0.5, w * 0.5, 0.0, h, holes, d)
	k.plate("vt.#4d0813", PackedVector2Array([v2(-w * 0.5 + 0.02, 0.02), v2(w * 0.5 - 0.02, 0.02), v2(w * 0.5 - 0.02, h - 0.02), v2(-w * 0.5 + 0.02, h - 0.02)]), 0.012)
	for l: PackedVector2Array in holes:
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var e := PackedVector3Array()
		for p in l:
			A.append(Vector3(p.x, p.y, d))
			B.append(Vector3(p.x, p.y, 0.012))
			e.append(Vector3(p.x, p.y, d - 0.003))
		e.append(e[0])
		k.rule("vt.#7d0f1f", A, B, 1.0, true)
		k.tube("sk.#8e1424", e, 0.007, 5)
	# its edge, rolled, and a brass bar round that
	var c := PackedVector3Array([Vector3(-w * 0.5, 0, d * 0.55), Vector3(w * 0.5, 0, d * 0.55), Vector3(w * 0.5, h, d * 0.55), Vector3(-w * 0.5, h, d * 0.55), Vector3(-w * 0.5, 0, d * 0.55)])
	k.tube(key, c, 0.052, 10)
	for j in 4:
		var a := c[j]
		var b := c[j + 1]
		var m := (a + b) * 0.5
		var long := absf(a.x - b.x) + absf(a.y - b.y)
		var flat := absf(a.y - b.y) < 1e-3
		var o := 0.075 * (1.0 if (m.y > h * 0.5 if flat else m.x > 0.0) else -1.0)
		if flat:
			k.bx("brass", m.x - long * 0.5 - 0.09, m.y + o - 0.014, 0.0, m.x + long * 0.5 + 0.09, m.y + o + 0.014, 0.05, 0.004)
		else:
			k.bx("brass", m.x + o - 0.014, m.y - long * 0.5 - 0.09, 0.0, m.x + o + 0.014, m.y + long * 0.5 + 0.09, 0.05, 0.004)
	for q: Array in what:
		if str(q[1]) != "":
			var p: Vector2 = q[2]
			k.put(q[1], Transform3D(Basis(Vector3.BACK, q[3]).scaled(Vector3.ONE * float(q[4])), Vector3(p.x, p.y, 0.050)))


static func _trays(z: Node3D, k: Cd, r: Dictionary) -> void:
	var W := 2.36
	var H := 3.55
	var fan: Array = [["round42", _shield(k, "bk"), v2(0, 1.27), 0.0, 1.0]]
	for i in 5:
		var a := (i - 2) * 0.29
		fan.append(["sword", Regalia.sword(k), v2(0, 1.27) + v2(-sin(a), cos(a)) * 0.68, a, 1.25])
	for i in 4:
		fan.append(["dagger", _dagger(k, "cr"), v2(-0.84 + 0.56 * i, 0.09), 0.0, 1.0])
	var star: Array = [["round42", _shield(k, "gr"), v2(0, 1.78), 0.0, 1.0]]
	for i in 12:
		var a := TAU * i / 12.0
		star.append(["dagger", _dagger(k, ["go", "tq", "cr"][i % 3]), v2(0, 1.78) + v2(-sin(a), cos(a)) * 0.50, a, 1.30])
	for i in 2:
		star.append(["round16", _ring_bracer(k), v2(-0.82 + 1.64 * i, 3.08), 0.0, 1.0])
		star.append(["round16", _ring_bracer(k), v2(-0.82 + 1.64 * i, 0.44), 0.0, 1.0])
	var axes: Array = [["helm", _helm(k, "gr"), v2(0, 2.78), 0.0, 1.25], ["helm", _helm(k, "cr"), v2(0, 1.72), 0.0, 1.25], ["helm", _helm(k, "bl"), v2(0, 0.66), 0.0, 1.25]]
	for i in 2:
		axes.append(["axe", _axe(k), v2(0.60, 0.22 + 1.62 * i), 0.0, 1.22])
		axes.append(["axe", _axe(k), v2(-0.98, 0.22 + 1.62 * i), 0.0, 1.22])
	var maces: Array = []
	for i in 5:
		var s := [1.15, 1.55, 1.95, 1.55, 1.15][i] as float
		maces.append(["mace", _mace(k), v2(-0.90 + 0.45 * i, 1.74 - 0.43 * s), 0.0, s])
	for i in 3:
		maces.append(["round24", _shield(k, ["cr", "bk", "bl"][i]), v2(-0.72 + 0.72 * i, 3.12), 0.0, 0.565])
	var bows: Array = [["bow", _bow(k), v2(-0.72, 1.78), 0.0, 2.05], ["quiver", _quiver(k), v2(0.02, 1.86), 0.0, 1.25], ["quiver", _quiver(k), v2(0.62, 1.86), 0.0, 1.25], ["quiver", _quiver(k), v2(0.02, 0.42), 0.0, 1.25], ["quiver", _quiver(k), v2(0.62, 0.42), 0.0, 1.25]]
	Sets.on(z, r, 3, func(_L: float) -> void:
		var set_: Array = [fan, maces, bows, axes, star]
		for i in 5:
			k.push(Transform3D(Basis.IDENTITY, Vector3(-5.36 + 2.68 * i, 1.22, 0)))
			_tray(k, W, H, set_[i])
			k.pop())
	# on the other side three beds lie empty: three straight swords, which are lent
	var lent: Array = []
	for i in 3:
		lent.append(["straight", "", v2(-0.62 + 0.62 * i, 1.02), 0.0, 1.62])
	Sets.on(z, r, 1, func(_L: float) -> void:
		var set_: Array = [axes, lent, star, fan]
		for i in 4:
			k.push(Transform3D(Basis.IDENTITY, Vector3(5.36 - 2.68 * i, 1.22, 0)))
			_tray(k, W, H, set_[i])
			k.pop()
		# (a tag on a red thread: three strokes, and the house of six flags they went to)
		k.push(Transform3D(Basis(Vector3.BACK, 0.05), Vector3(2.68, 2.02, 0.10)))
		k.bx("pp.wh", -0.17, -0.12, 0.0, 0.17, 0.08, 0.004, 0.0)
		k.tube("wo.cr", PackedVector3Array([Vector3(0, 0.07, 0.006), Vector3(0.03, 0.16, 0.0), Vector3(-0.02, 0.24, -0.004)]), 0.004, 5)
		for i in 3:
			k.bx("pt.bk", -0.12 + 0.045 * i, -0.08, 0.004, -0.108 + 0.045 * i, 0.02, 0.006, 0.0)
		for i in 6:
			k.bx("pt." + str(["cr", "go", "sf", "gr", "vi", "tq"][i]), 0.02 + 0.021 * i, -0.02 + 0.006 * (i % 2), 0.004, 0.036 + 0.021 * i, 0.03 + 0.006 * (i % 2), 0.006, 0.0)
		k.bx("pt.bk", 0.02, -0.085, 0.004, 0.144, -0.03, 0.006, 0.0)
		k.pop())
	z.thing({"id": "guard.arms.empty", "p": Vector3(X1 - 0.1, 2.0, -25.68), "kind": "read", "reach": 3.0})
	z.thing({"id": "guard.arms.beds", "p": Vector3(X0 + 0.1, 2.4, -23.0), "kind": "look", "reach": 3.5})


# the pieces, each 0.05 off the back of its bed, facing +z
static func _dagger(k: Cd, hue: String) -> String:
	var nm := "dagger_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var e: Array = [[-0.026, 0.15], [-0.022, 0.24], [0.006, 0.34], [0.045, 0.42], [0.034, 0.32], [0.026, 0.22], [0.026, 0.15]]
	for s: float in [-1.0, 1.0]:
		var m0 := Vector3(0, 0.15, s * 0.006)
		var m1 := Vector3(0.004, 0.25, s * 0.005)
		var m2 := Vector3(0.022, 0.34, s * 0.003)
		var c := func(j: int) -> Vector3: return Vector3(e[j][0], e[j][1], 0)
		p.face("steel", PackedVector3Array([c.call(0), c.call(1), m1, m0]), Vector3(-0.3, 0, s))
		p.face("steel", PackedVector3Array([c.call(1), c.call(2), m2, m1]), Vector3(-0.3, 0, s))
		p.face("steel", PackedVector3Array([c.call(2), c.call(3), m2]), Vector3(-0.3, 0, s))
		p.face("steel", PackedVector3Array([c.call(3), c.call(4), m2]), Vector3(0.3, 0, s))
		p.face("steel", PackedVector3Array([c.call(4), c.call(5), m1, m2]), Vector3(0.3, 0, s))
		p.face("steel", PackedVector3Array([c.call(5), c.call(6), m0, m1]), Vector3(0.3, 0, s))
	p.tube("gilt", PackedVector3Array([Vector3(-0.040, 0.148, 0), Vector3(0.040, 0.148, 0)]), 0.009, 7, true)
	p.tube("gz." + hue, PackedVector3Array([Vector3(0, 0.145, 0), Vector3(0.006, 0.09, 0), Vector3(-0.004, 0.02, 0)]), [0.012, 0.015, 0.017], 9, true)
	p.ball("gilt", Vector3(-0.005, 0.010, 0), 0.018, 9)
	return nm


static func _axe(k: Cd) -> String:
	var nm := "axe"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	p.tube("lq.cr", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.05, 0)]), 0.016, 9, true)
	for y: float in [0.03, 0.30, 0.55]:
		p.lathe("gilt", PackedVector2Array([v2(0.016, y - 0.02), v2(0.021, y - 0.012), v2(0.021, y + 0.012), v2(0.016, y + 0.02)]), 10)
	var n := 11
	for s: float in [-1.0, 1.0]:
		for i in n - 1:
			var a := lerpf(-0.86, 0.86, float(i) / (n - 1))
			var b := lerpf(-0.86, 0.86, float(i + 1) / (n - 1))
			var A := Vector3(0.05 + cos(a) * 0.225, 0.90 + sin(a) * 0.235, 0)
			var B := Vector3(0.05 + cos(b) * 0.225, 0.90 + sin(b) * 0.235, 0)
			var A1 := Vector3(0.05 + cos(a) * 0.190, 0.90 + sin(a) * 0.200, s * 0.008)
			var B1 := Vector3(0.05 + cos(b) * 0.190, 0.90 + sin(b) * 0.200, s * 0.008)
			var ya := lerpf(0.84, 0.96, float(i) / (n - 1))
			var yb := lerpf(0.84, 0.96, float(i + 1) / (n - 1))
			p.quad("steel", A1, A, B, B1, Vector3(0.4, 0, s))
			p.quad("blued", Vector3(0.012, ya, s * 0.014), A1, B1, Vector3(0.012, yb, s * 0.014), Vector3(0, 0, s))
		p.push(Transform3D(Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), Vector3(0.13, 0.90, s * 0.010)))
		p.lathe_z("gilt", Vector3.ZERO, 0.038, 0.004, 16)
		p.pop()
	p.bx("steel", -0.072, 0.862, -0.016, 0.0, 0.938, 0.016, 0.006)
	p.lathe("gilt", PackedVector2Array([v2(0.024, 0.80), v2(0.026, 0.82), v2(0.026, 0.98), v2(0.022, 1.00)]), 12)
	p.lathe("steel", PackedVector2Array([v2(0.017, 1.03), v2(0.020, 1.05), v2(0.010, 1.10), v2(0.0, 1.17)]), 8)
	return nm


static func _mace(k: Cd) -> String:
	var nm := "mace"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	p.tube("steel", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.62, 0)]), 0.013, 9, true)
	p.tube("le.cr", PackedVector3Array([Vector3(0, 0.03, 0), Vector3(0, 0.18, 0)]), 0.018, 9, true)
	p.ball("gilt", Vector3(0, 0.01, 0), 0.022, 10)
	p.ball("gilt", Vector3(0, 0.72, 0), 0.050, 14)
	for i in 8:
		p.push(Transform3D(Basis(Vector3.UP, TAU * i / 8.0), Vector3(0, 0.72, 0)))
		var l := PackedVector2Array([v2(0.030, -0.085), v2(0.068, -0.055), v2(0.088, 0.0), v2(0.068, 0.055), v2(0.030, 0.085)])
		p.plate("gilt", l, 0.005)
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		var m := PackedVector2Array()
		for q in l:
			m.append(v2(-q.x, q.y))
		m.reverse()
		p.plate("gilt", m, 0.005)
		p.pop()
		p.pop()
	p.ball("gz.cr", Vector3(0, 0.815, 0), 0.022, 10)
	return nm


static func _shield(k: Cd, hue: String) -> String:
	var nm := "shield_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("lq." + hue, PackedVector2Array([v2(0.385, 0.004), v2(0.33, 0.030), v2(0.22, 0.066), v2(0.10, 0.085), v2(0.0, 0.088)]), 44)
	p.lathe("gilt", PackedVector2Array([v2(0.405, 0.0), v2(0.405, 0.018), v2(0.385, 0.022), v2(0.370, 0.012)]), 44)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		p.lathe_at("gilt", v2(cos(a) * 0.165, sin(a) * 0.165), PackedVector2Array([v2(0.036, 0.070), v2(0.034, 0.090), v2(0.016, 0.104), v2(0.0, 0.106)]), 14)
	p.pop()
	for i in 16:      # a sun on it, in gold leaf
		var a := TAU * i / 16.0
		var q := 0.350
		p.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		p.face("gilt.2", PackedVector3Array([Vector3(-0.022, 0.255, 0.0585), Vector3(0.022, 0.255, 0.0585), Vector3(0.0, q, 0.0262)]), Vector3(0, 0.33, 1))
		p.pop()
	return nm


static func _helm(k: Cd, hue: String) -> String:
	var nm := "helm_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.62)), Vector3.ZERO))
	p.lathe("steel", PackedVector2Array([v2(0.128, 0.0), v2(0.131, 0.05), v2(0.114, 0.11), v2(0.071, 0.165), v2(0.026, 0.20), v2(0.012, 0.25), v2(0.0, 0.28)]), 28)
	p.lathe("gilt", PackedVector2Array([v2(0.129, -0.012), v2(0.140, 0.0), v2(0.140, 0.028), v2(0.130, 0.038)]), 28)
	for j in 10:
		var a := TAU * j / 10.0
		p.tube("lq." + hue, PackedVector3Array([Vector3(cos(a) * 0.131, 0.038, sin(a) * 0.131), Vector3(cos(a) * 0.117, 0.105, sin(a) * 0.117), Vector3(cos(a) * 0.074, 0.164, sin(a) * 0.074), Vector3(cos(a) * 0.028, 0.200, sin(a) * 0.028)]), 0.008, 6)
	p.lathe("mail", PackedVector2Array([v2(0.120, -0.005), v2(0.134, -0.07), v2(0.148, -0.145)]), 28)
	p.pop()
	return nm


static func _ring_bracer(k: Cd) -> String:
	var nm := "bracer"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("gilt", PackedVector2Array([v2(0.105, 0.0), v2(0.135, 0.01), v2(0.140, 0.035), v2(0.120, 0.05), v2(0.100, 0.035), v2(0.105, 0.0)]), 30)
	for i in 8:
		var a := TAU * i / 8.0
		p.ball(["gz.tq", "gz.cr"][i % 2], Vector3(cos(a) * 0.122, 0.048, sin(a) * 0.122), 0.012, 8)
	p.pop()
	return nm


static func _bow(k: Cd) -> String:
	var nm := "bow"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var pts := PackedVector3Array()
	var rr: Array = []
	for i in 25:
		var q := _bowline(i / 24.0)
		pts.append(Vector3(q.x, q.y, 0))
		rr.append(0.009 + 0.011 * sin(PI * i / 24.0) + (0.004 if i in [11, 12, 13] else 0.0))
	p.tube("lq.go", pts, rr, 9, true)
	p.tube("le.cr", PackedVector3Array([pts[11], pts[12], pts[13]]), 0.024, 9, true)
	for i: int in [4, 8, 16, 20]:
		p.tube("lq.bk", PackedVector3Array([pts[i], pts[i + 1] if i < 12 else pts[i - 1]]), 0.021, 9, true)
	p.tube("sk.wh", PackedVector3Array([pts[1], Vector3(-0.045, -0.50, 0.0), Vector3(-0.045, 0.50, 0.0), pts[23]]), 0.0022, 5)
	return nm


static func _quiver(k: Cd) -> String:
	var nm := "quiver"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.45)), Vector3.ZERO))
	p.lathe("le.cr", PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.062, 0.02), v2(0.088, 0.50), v2(0.082, 0.51)]), 20)
	for y: float in [0.06, 0.26, 0.47]:
		var w := lerpf(0.062, 0.088, y / 0.5)
		p.lathe("gilt", PackedVector2Array([v2(w - 0.004, y - 0.022), v2(w + 0.006, y - 0.018), v2(w + 0.006, y + 0.018), v2(w - 0.002, y + 0.022)]), 20)
	p.pop()
	for i in 9:
		var a := (i - 4) * 0.075
		var q := Vector3(sin(a) * 0.30, 0.47, 0.012 * ((i % 3) - 1))
		var d := Vector3(sin(a), cos(a), 0)
		p.tube("wood", PackedVector3Array([q, q + d * 0.34]), 0.0045, 5)
		for s: float in [-1.0, 1.0]:
			var side := Vector3(cos(a), -sin(a), 0)
			for f: float in [-1.0, 1.0]:
				p.quad(["sk.wh", "sk.cr", "sk.go"][i % 3], q + d * 0.17, q + d * 0.34, q + d * 0.33 + side * s * 0.020, q + d * 0.20 + side * s * 0.020, Vector3(0, 0, f))
	return nm


# ------------------------------------------------------------------ what lies in the drawers
static func _tables(z: Node3D, k: Cd) -> void:
	# the archers' rings, in satin rolls, as rings are kept
	for q: Array in [[0.9, 0], [14.9, 1]]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(q[0], 0.0, -22.2)))
		var W := 1.75
		var D := 0.62
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis.IDENTITY, Vector3(sx * (W - 0.12), 0, sz * (D - 0.12))))
				k.lathe("lq.bk", PackedVector2Array([v2(0.0, 0.0), v2(0.045, 0.0), v2(0.035, 0.05), v2(0.055, 0.30), v2(0.040, 0.62), v2(0.060, 0.74)]), 14)
				k.lathe("brass", PackedVector2Array([v2(0.046, -0.001), v2(0.048, 0.03), v2(0.034, 0.05)]), 14)
				k.pop()
		k.bx("lq.bk", -W, 0.72, -D, W, 0.98, D, 0.02)
		k.bx("brass", -W - 0.02, 0.96, -D - 0.02, W + 0.02, 1.00, D + 0.02, 0.01)
		k.bx("vt.cr", -W + 0.06, 0.985, -D + 0.06, W - 0.06, 1.012, D - 0.06, 0.0)
		k.sol_box(-W, 0.0, -D, W, 1.0, D)
		for i in 5:
			k.lathe_z("brass", Vector3(-1.4 + 0.7 * i, 0.85, D), 0.022, 0.02, 12)
		if int(q[1]) == 0:
			for j in 5:
				var zz := -0.40 + 0.20 * j
				var roll := PackedVector3Array()
				for i in 9:
					roll.append(Vector3(lerpf(-W + 0.12, W - 0.12, i / 8.0), 1.012, zz))
				k.tube("sk.wh", roll, 0.085, 14, true)
				for i in 13:
					if i == 6 and j == 2:      # (this one was given back, and is a plain one)
						k.put(_ring(k, "steel"), Transform3D(Basis.IDENTITY, Vector3(-1.44 + 0.24 * i, 1.088, zz)))
						continue
					k.put(_ring(k, ["gz.gr", "opal", "gz.cr", "laz", "cal", "gz.sf", "gz.vi", "relic"][(i * 3 + j) % 8]), Transform3D(Basis(Vector3.UP, 0.25 * sin(i * 2.0 + j)), Vector3(-1.44 + 0.24 * i, 1.088, zz)))
		else:      # the Order of the Near Miss, in three classes
			for j in 4:
				for i in 12:
					var cl := 0 if j == 0 else (1 if j < 3 else 2)
					k.put(_medal(k, cl), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.05 * sin(i * 2.3 + j)), Vector3(-1.48 + 0.269 * i, 1.018, -0.32 + 0.235 * j)))
		k.pop()
	z.thing({"id": "guard.arms.rings", "p": Vector3(0.9, 1.05, -22.2), "kind": "take", "reach": 2.4})
	z.thing({"id": "guard.arms.medals", "p": Vector3(14.9, 1.05, -22.2), "kind": "read", "reach": 2.4})


static func _ring(k: Cd, key: String) -> String:
	var nm := "thumb_ring_" + key.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.RIGHT, 0.0), Vector3(0, 0.012, 0)))
	p.lathe(key, PackedVector2Array([v2(0.020, -0.016), v2(0.026, -0.014), v2(0.028, 0.0), v2(0.026, 0.014), v2(0.020, 0.016), v2(0.019, 0.0), v2(0.020, -0.016)]), 18)
	p.pop()
	return nm


## a decoration, its face up (+z), the ribbon toward +y
static func _medal(k: Cd, cl: int) -> String:
	var nm := "near_miss_%d" % cl
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var m: String = ["gilt", "silv", "copp"][cl]
	p.lathe_z(m, Vector3(0, -0.035, 0.0), 0.040, 0.006, 24)
	p.lathe_z("lq.wh", Vector3(0, -0.035, 0.006), 0.028, 0.002, 20)
	p.lathe_z("lq.cr", Vector3(0, -0.035, 0.008), 0.010, 0.0015, 12)
	p.tube("pt.bk", PackedVector3Array([Vector3(0.022, -0.052, 0.011), Vector3(0.050, -0.066, 0.011)]), 0.0016, 4)      # (the arrow, beside it)
	for i in 3:
		p.bx(["sk.pk", "sk.nv", "sk.pk"][i], -0.021 + 0.014 * i, 0.006, 0.0, -0.007 + 0.014 * i, 0.078, 0.003, 0.0)
	p.bx(m, -0.026, 0.074, 0.0, 0.026, 0.084, 0.005, 0.0)
	return nm


# ------------------------------------------------------------------ the crown
static func _crown(z: Node3D, k: Cd) -> void:
	var y := 4.55
	var c := STAGE + Vector3(0, y, 0)
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe("brass", PackedVector2Array([v2(0.90, -0.07), v2(0.97, -0.05), v2(0.99, 0.03), v2(0.95, 0.08), v2(0.88, 0.07), v2(0.88, -0.05), v2(0.90, -0.07)]), 56)
	k.lathe("brass", PackedVector2Array([v2(0.0, -0.44), v2(0.05, -0.42), v2(0.03, -0.36), v2(0.14, -0.30), v2(0.20, -0.22), v2(0.19, -0.18), v2(0.0, -0.17)]), 24)
	var sword := Regalia.sword(k)
	for i in 20:
		var a := TAU * i / 20.0
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var lean := 0.36
		var up := Vector3.UP * cos(lean) + out * sin(lean)
		k.put(sword, Transform3D(Basis(up.cross(out).normalized(), up, up.cross(out).normalized().cross(up)).scaled(Vector3.ONE * 1.12), out * 0.94 + Vector3(0, -0.02, 0)))
		k.ball(["gz.cr", "gz.bl"][i % 2], out * 1.0 + side * 0.147, 0.030, 10)
		if i % 2 == 0:
			var q := out * 0.80
			k.push(Transform3D(Basis.IDENTITY, q))
			k.lathe("gz.cr", PackedVector2Array([v2(0.0, -0.05), v2(0.03, -0.045), v2(0.052, 0.0), v2(0.058, 0.05), v2(0.050, 0.05), v2(0.044, 0.01), v2(0.0, 0.005)]), 14)
			k.lathe("g.flame", PackedVector2Array([v2(0.008, 0.02), v2(0.020, 0.055), v2(0.012, 0.10), v2(0.0, 0.135)]), 10)
			k.pop()
			k.tube("brass", PackedVector3Array([out * 0.19 + Vector3(0, -0.2, 0), out * 0.55 + Vector3(0, -0.20, 0), out * 0.80 + Vector3(0, -0.05, 0)]), 0.011, 6)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(cos(a) * 0.90, 0.05, sin(a) * 0.90)
		var top := Vector3(cos(a) * 0.30, satin(STAGE.z) - y - 0.24, sin(a) * 0.30)
		k.tube("brass", PackedVector3Array([p, top]), 0.009, 6)
	k.pop()
	z.omni(c + Vector3(0, 0.25, 0), WARM, 2.6, 13.0, {"role": "eve", "by": 0.16, "gi": 1.3, "fog": 0.6, "flick": 0.25})
	z.thing({"id": "guard.arms.crown", "p": c, "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ behind the sacking
static func _corner(z: Node3D, k: Cd) -> void:
	var y := 2.72
	k.tube("rope", PackedVector3Array([Vector3(13.7, y, Z0 + 0.02), Vector3(13.7, y - 0.03, -27.0), Vector3(X1 - 0.02, y, -27.0)]), 0.014, 7)
	k.tube("wood", PackedVector3Array([Vector3(13.7, 0, -27.0), Vector3(13.7, y + 0.12, -27.0)]), 0.035, 9, true)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(13.7, 0, Z0)))
	Parts.cloth(k, "bu.#a8946c", 2.95, 2.55, 34, 12, func(u: float, v: float) -> Vector3:
		return Vector3(0.03 + 2.95 * u, y - 0.03 * sin(u * PI) - v * 2.55, 0.055 * sin(u * 31.0) * (0.5 + 0.7 * v)), true, true)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(13.7, 0, -27.0)))
	Parts.cloth(k, "bu.#b19d74", 1.75, 2.55, 22, 12, func(u: float, v: float) -> Vector3:
		return Vector3(0.05 + 1.62 * u + 0.05 * v * u, y - 0.03 * sin(u * PI) - v * 2.55, 0.06 * sin(u * 24.0) * (0.5 + 0.7 * v)), true, true)
	k.pop()
	k.sol_box(13.64, 0.0, Z0, 13.76, 2.5, -27.0)
	k.sol_box(13.7, 0.0, -27.06, 15.35, 2.5, -26.94)
	# twelve muskets in a deal rack
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.02, 0, -28.45)))
	k.sb("plank", -1.35, 0.0, 0.0, 1.35, 0.10, 0.36, 0.006)
	k.bx("plank", -1.35, 0.98, 0.0, 1.35, 1.08, 0.16, 0.006)
	k.sol_box(-1.35, 0.1, 0.0, 1.35, 1.5, 0.30)
	for i in 12:
		k.put(_musket(k), Transform3D(Basis(Vector3.RIGHT, -0.13) * Basis(Vector3.UP, 0.05 * sin(i * 2.1)), Vector3(-1.21 + 0.22 * i, 0.10, 0.27)))
	k.pop()
	for q: Array in [[14.4, -29.62, 0.95, 0.46, 0.62, 0.0], [14.45, -29.58, 0.80, 0.40, 0.50, 0.46], [15.55, -29.6, 0.86, 0.50, 0.62, 0.0]]:
		k.push(Transform3D(Basis(Vector3.UP, 0.06 * sin(float(q[0]) * 9.0)), Vector3(q[0], q[5], q[1])))
		k.sb("plank", -float(q[2]) * 0.5, 0.0, -float(q[4]) * 0.5, float(q[2]) * 0.5, q[3], float(q[4]) * 0.5, 0.008)
		for s: float in [-1.0, 1.0]:
			k.bx("wood", s * float(q[2]) * 0.36 - 0.04, 0.0, float(q[4]) * 0.5, s * float(q[2]) * 0.36 + 0.04, q[3], float(q[4]) * 0.5 + 0.018, 0.003)
		k.pop()
	# the twelve hired men's own score: one stroke a morning, crossed off by the week
	k.push(Transform3D(Basis.IDENTITY, Vector3(14.5, 1.62, Z0 + 0.012)))
	k.bx("wood", -0.55, -0.32, 0.0, 0.95, 0.38, 0.016, 0.004)
	for i in 84:
		var c := i % 21
		var q := v2(-0.47 + 0.060 * c + 0.035 * (c / 7), 0.24 - 0.155 * (i / 21))
		k.bx("pt.wh", q.x - 0.0045, q.y - 0.045, 0.016, q.x + 0.0045, q.y + 0.045, 0.018, 0.0)
	k.pop()
	z.prop("xanadu_common_stool", Vector3(15.6, 0, -28.4), 0.5)
	k.put(Shed.bucket(k, "wood"), Transform3D(Basis.IDENTITY, Vector3(14.15, 0, -28.6)))
	k.put(Parts.jar(k, 0.34, "ad.#6e4a30", "ad.#6e4a30"), Transform3D(Basis.IDENTITY, Vector3(16.1, 0.0, -29.5)))
	k.bx("mu.#c9c0a8", 15.45, 0.46, -28.52, 15.72, 0.475, -28.28, 0.0)
	k.tube("iron", PackedVector3Array([Vector3(15.0, 2.95, -28.3), Vector3(15.0, 2.45, -28.3)]), 0.004, 5)
	k.tube("wood", PackedVector3Array([Vector3(13.7, 2.95, -28.3), Vector3(X1, 2.95, -28.3)]), 0.03, 8, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(15.0, 2.22, -28.3)))
	for q: Array in [[-0.07, -0.07], [0.07, -0.07], [-0.07, 0.07], [0.07, 0.07]]:
		k.tube("iron", PackedVector3Array([Vector3(q[0], 0.0, q[1]), Vector3(q[0], 0.17, q[1])]), 0.006, 5)
	k.bx("iron", -0.085, -0.02, -0.085, 0.085, 0.0, 0.085, 0.003)
	k.taper("iron", Cd.rect2(-0.085, -0.085, 0.085, 0.085), 0.17, Cd.rect2(-0.02, -0.02, 0.02, 0.02), 0.23, {"bot": true})
	k.lathe("g.flame", PackedVector2Array([v2(0.010, 0.02), v2(0.022, 0.055), v2(0.012, 0.09), v2(0.0, 0.12)]), 8)
	k.pop()
	z.omni(Vector3(15.0, 2.16, -28.3), Color(1.0, 0.74, 0.44), 0.62, 4.6, {"gi": 1.0, "fog": 0.3, "flick": 0.4})
	z.thing({"id": "guard.arms.muskets", "p": Vector3(X1 - 0.2, 1.2, -28.45), "kind": "look", "reach": 2.4})
	z.thing({"id": "guard.arms.crates", "p": Vector3(14.5, 0.8, -29.6), "kind": "open", "reach": 2.2})
	z.thing({"id": "guard.arms.score", "p": Vector3(14.7, 1.65, Z0 + 0.05), "kind": "read", "reach": 2.2})


## a musket standing on its butt, 1.42 m: iron, walnut, grease
static func _musket(k: Cd) -> String:
	var nm := "musket"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.46, 0.012), Vector3(0, 1.42, 0.0)]), [0.016, 0.011], 9, true)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.40, -0.012), Vector3(0, 0.75, -0.012), Vector3(0, 1.16, -0.014)]), [0.022, 0.018, 0.013], 8, true)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.0, -0.055), Vector3(0, 0.12, -0.050), Vector3(0, 0.30, -0.030), Vector3(0, 0.42, -0.012)]), [0.034, 0.033, 0.021, 0.022], 9, true)
	p.bx("iron", -0.004, 0.0, -0.092, 0.004, 0.012, -0.018, 0.0)
	p.bx("iron", 0.014, 0.40, -0.020, 0.024, 0.52, 0.014, 0.003)
	p.tube("iron", PackedVector3Array([Vector3(0.022, 0.43, 0.006), Vector3(0.026, 0.46, 0.040), Vector3(0.024, 0.50, 0.044)]), 0.005, 6, true)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.36, -0.030), Vector3(0, 0.365, -0.070), Vector3(0, 0.44, -0.066), Vector3(0, 0.45, -0.034)]), 0.003, 5)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.62, -0.034), Vector3(0, 1.36, -0.022)]), 0.004, 5)
	for y: float in [0.70, 0.98, 1.15]:
		p.bx("iron", -0.018, y, -0.030, 0.018, y + 0.014, 0.018, 0.0)
	return nm
