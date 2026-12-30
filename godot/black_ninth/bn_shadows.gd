extends RefCounted
## THE EIGHT GREETINGS (for black_ninth/bn_z_dojo.gd): men of black hide, cut and pierced as they are for the shadow play, a forearm high from the knee to the
## turban, each in front of a lamp on the floor; and what they throw is as tall as the wall. Each is a list of outlines, in the metres of a man who stands on
## y 0 and looks to +x; the gaps between the outlines (at the cuffs, down the breast, between the folds of the skirt) are the lines of light in the shadow.
##   form(id) -> {still, arm, piv, a0, a1, mov}: what stands still; the limb that strikes, about which point, from where, to where it is withheld
##   cut(kit, shapes, key, z)                    lays them into a kit, flat on the plane z
##   reach(shapes) -> Rect2                      how much room they take
## The ninth (form 8) is an old man with a broom. There is no hide of him: bn_z_dojo.gd draws only his shadow.

const Kit := preload("res://sanctum/sn_kit.gd")

## what each is called in the house, in the order they stand in along the wall
const NAMES := ["Good evening", "Your servant", "Somebody has dropped something", "He who speaks", "He who listens", "After you", "I was just leaving", "There is nobody here", ""]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ outlines. A shape is [upper edge, lower edge] (a ribbon) or [outline]
static func _smooth(pts: Array, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	if pts.size() < 3:
		for j in n + 1:
			out.append((pts[0] as Vector2).lerp(pts[pts.size() - 1], float(j) / n))
		return out
	for i in pts.size() - 1:
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, pts.size() - 1)]
		for j in n:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(j) / n))
	out.append(pts[pts.size() - 1])
	return out


static func _at(tab: Array, t: float) -> float:
	if t <= float(tab[0][0]):
		return tab[0][1]
	for j in range(1, tab.size()):
		if t <= float(tab[j][0]):
			return lerpf(tab[j - 1][1], tab[j][1], (t - float(tab[j - 1][0])) / maxf(float(tab[j][0]) - float(tab[j - 1][0]), 1e-6))
	return tab[tab.size() - 1][1]


## a ribbon along points, as wide at t as `tab` says; o: t0, t1 (only this stretch of it), c0, c1 (its ends are round), other (the lower side's own table)
static func _rib(out: Array, pts: Array, tab: Array, o := {}) -> void:
	var m := _smooth(pts)
	var L := PackedFloat32Array([0.0])
	for j in range(1, m.size()):
		L.append(L[j - 1] + m[j].distance_to(m[j - 1]))
	var T := L[L.size() - 1]
	var t0: float = o.get("t0", 0.0)
	var t1: float = o.get("t1", 1.0)
	var other: Array = o.get("other", tab)
	var n := maxi(2, int(ceilf((t1 - t0) * m.size())) + 1)
	var up := PackedVector2Array()
	var dn := PackedVector2Array()
	for i in n:
		var t := lerpf(t0, t1, float(i) / (n - 1))
		var s := t * T
		var j := 0
		while j < L.size() - 2 and L[j + 1] < s:
			j += 1
		var p := m[j].lerp(m[j + 1], clampf((s - L[j]) / maxf(L[j + 1] - L[j], 1e-9), 0.0, 1.0))
		var d := (m[mini(j + 2, m.size() - 1)] - m[maxi(j - 1, 0)]).normalized()
		var nn := V(-d.y, d.x)
		var w := _at(tab, t)
		var w2 := _at(other, t)
		if i == 0 and o.get("c0", false):
			for q in range(4, 0, -1):
				var a := PI * 0.5 * q / 4.0
				up.append(p - d * sin(a) * w + nn * cos(a) * w)
				dn.append(p - d * sin(a) * w2 - nn * cos(a) * w2)
		up.append(p + nn * w)
		dn.append(p - nn * w2)
		if i == n - 1 and o.get("c1", false):
			for q in range(1, 5):
				var a := PI * 0.5 * q / 4.0
				up.append(p + d * sin(a) * w + nn * cos(a) * w)
				dn.append(p + d * sin(a) * w2 - nn * cos(a) * w2)
	out.append([up, dn])


static func _poly(out: Array, pts: Array) -> void:
	out.append([PackedVector2Array(pts)])


static func _disc(out: Array, c: Vector2, r: float, n := 12) -> void:
	var p := PackedVector2Array()
	for j in n:
		p.append(c + Vector2.from_angle(TAU * j / n) * r)
	out.append([p])


static func _ring(out: Array, c: Vector2, r0: float, r1: float, a0: float, a1: float, n := 6) -> void:
	var up := PackedVector2Array()
	var dn := PackedVector2Array()
	for j in n + 1:
		var a := lerpf(a0, a1, float(j) / n)
		up.append(c + Vector2.from_angle(a) * r1)
		dn.append(c + Vector2.from_angle(a) * r0)
	out.append([up, dn])


# ------------------------------------------------------------------ a man, piece by piece
static func _head(out: Array, neck: Vector2, c: Vector2, tilt: float, tail := true) -> void:
	_rib(out, [neck + (c - neck) * 0.18, c + (c - neck) * 0.2], [[0.0, 0.052], [1.0, 0.044]])
	var one: Array = []
	_poly(one, [V(0.075, 0.035), V(0.088, 0.012), V(0.106, -0.012), V(0.086, -0.024), V(0.088, -0.044), V(0.080, -0.058), V(0.074, -0.082), V(0.030, -0.096), V(-0.020, -0.088), V(-0.050, -0.040), V(-0.058, 0.035)])
	for b: Array in [[V(-0.098, 0.030), V(-0.035, 0.052), V(0.045, 0.040), V(0.100, 0.024)], [V(-0.112, 0.062), V(-0.035, 0.092), V(0.050, 0.078), V(0.108, 0.052)],
			[V(-0.098, 0.102), V(-0.030, 0.130), V(0.045, 0.114), V(0.094, 0.082)], [V(-0.060, 0.138), V(-0.010, 0.156), V(0.040, 0.140), V(0.066, 0.112)]]:
		_rib(one, b, [[0.0, 0.010], [0.25, 0.0178], [0.75, 0.0178], [1.0, 0.008]], {"c0": true, "c1": true})
	if tail:
		_rib(one, [V(-0.10, 0.035), V(-0.18, 0.0), V(-0.23, -0.09), V(-0.33, -0.14)], [[0.0, 0.010], [0.3, 0.026], [0.8, 0.034], [1.0, 0.002]])
		_rib(one, [V(-0.10, 0.050), V(-0.21, 0.055), V(-0.30, 0.0), V(-0.42, -0.02)], [[0.0, 0.008], [0.4, 0.020], [0.8, 0.026], [1.0, 0.002]])
	for s: Array in one:
		var q: Array = []
		for e: PackedVector2Array in s:
			var r := PackedVector2Array()
			for p in e:
				r.append(c + p.rotated(tilt))
			q.append(r)
		out.append(q)


static func _arm(out: Array, s: Vector2, e: Vector2, h: Vector2, w := 1.0) -> void:
	_rib(out, [s, e, h], [[0.0, 0.068 * w], [0.25, 0.074 * w], [0.5, 0.064 * w], [0.75, 0.058 * w], [1.0, 0.050 * w]], {"t1": 0.80, "c0": true})
	_rib(out, [s, e, h], [[0.0, 0.05], [0.80, 0.062 * w], [1.0, 0.050 * w]], {"t0": 0.825, "t1": 0.93})
	_disc(out, h, 0.047, 10)


static func _hand(out: Array, h: Vector2, a: float) -> void:
	for q: Array in [[-0.55, 0.085], [-0.12, 0.115], [0.14, 0.118], [0.38, 0.105]]:
		_rib(out, [h, h + Vector2.from_angle(a + float(q[0])) * float(q[1])], [[0.0, 0.017], [0.8, 0.013], [1.0, 0.008]], {"c1": true})
	_disc(out, h, 0.040, 10)


static func _leg(out: Array, hip: Vector2, knee: Vector2, foot: Vector2, tilt := 0.0, way := 1.0) -> void:
	_rib(out, [hip, knee, foot], [[0.0, 0.10], [0.2, 0.135], [0.45, 0.120], [0.62, 0.085], [0.76, 0.055]], {"t1": 0.735, "c0": true})
	for i in 3:      # puttees
		var t := 0.75 + 0.072 * i
		_rib(out, [hip, knee, foot], [[0.0, 0.05], [0.75, 0.052], [1.0, 0.044]], {"t0": t, "t1": t + 0.055})
	var b := PackedVector2Array()      # a boot whose toe curls
	for p: Vector2 in [V(-0.055, 0.035), V(-0.060, -0.050), V(-0.058, -0.088), V(0.10, -0.088), V(0.165, -0.080), V(0.215, -0.050), V(0.226, -0.010), V(0.205, -0.018), V(0.185, -0.045), V(0.130, -0.036), V(0.060, -0.010), V(0.045, 0.035)]:
		b.append(foot + V(p.x * way, p.y).rotated(tilt))
	out.append([b])


## the breast in two halves with a lapel of light between them, and a sash in three turns; way -1: it looks the other way
static func _body(out: Array, hip: Vector2, neck: Vector2, way := 1.0) -> void:
	var d := neck - hip
	var L := d.length()
	var a := d.angle() - PI * 0.5
	var T := func(x: float, y: float) -> Vector2: return hip + V(x * way, y).rotated(a)
	_poly(out, [T.call(-0.155, 0.13), T.call(-0.185, L * 0.55), T.call(-0.165, L * 0.93), T.call(-0.075, L + 0.035), T.call(-0.005, L + 0.020), T.call(0.075, 0.13)])
	_poly(out, [T.call(0.100, 0.13), T.call(0.022, L + 0.012), T.call(0.070, L + 0.020), T.call(0.150, L * 0.88), T.call(0.165, L * 0.58), T.call(0.140, 0.13)])
	for i in 3:
		var y := 0.105 - 0.044 * i
		_poly(out, [T.call(-0.150, y), T.call(0.138, y + 0.012), T.call(0.138, y - 0.022), T.call(-0.150, y - 0.032)])


## the skirt of the coat, five folds; sp: how wide it flies, sw: which way it is blown
static func _skirt(out: Array, hip: Vector2, a: float, L: float, sp: float, sw := 0.0, w := 0.145) -> void:
	var A := func(u: float, r: float) -> Vector2:
		return hip + V(u * w * (1.0 - r) + sin(u * sp + sw * r) * L * r + u * w * r * 0.5, -0.02 - L * r * cos(u * sp + sw * r)).rotated(a)
	for i in 5:
		var u0 := (i / 5.0 - 0.5) * 2.0
		var u1 := ((i + 1) / 5.0 - 0.5) * 2.0
		_poly(out, [A.call(u0 + 0.018, 0.0), A.call(u0 + 0.030, 0.3), A.call(u0 + 0.030, 0.6), A.call(u0 + 0.030, 0.85), A.call(u0 + 0.05, 0.96), A.call((u0 + u1) * 0.5, 1.08),
			A.call(u1 - 0.05, 0.96), A.call(u1 - 0.030, 0.85), A.call(u1 - 0.030, 0.6), A.call(u1 - 0.030, 0.3), A.call(u1 - 0.018, 0.0)])


static func _sash(out: Array, p: Vector2, pts: Array) -> void:
	var q: Array = []
	for v: Vector2 in pts:
		q.append(p + v)
	_rib(out, q, [[0.0, 0.014], [0.3, 0.030], [0.85, 0.036], [1.0, 0.0315]])


static func _sabre(out: Array, h: Vector2, a: float, L := 0.92, flip := 1.0) -> void:
	var m: Array = []
	for j in 5:
		var t := j / 4.0
		m.append(h + V(0.05 + t * L, flip * (-0.03 * sin(t * PI) + 0.24 * t * t)).rotated(a))
	_rib(out, m, [[0.0, 0.016], [0.55, 0.021], [0.72, 0.026], [0.9, 0.016], [1.0, 0.001]])
	_rib(out, [h + V(0.035, -0.085).rotated(a), h + V(0.035, 0.085).rotated(a)], [[0.0, 0.012], [0.5, 0.010], [1.0, 0.012]])
	_rib(out, [h + V(-0.03, 0.0).rotated(a), h + V(-0.085, -0.01 * flip).rotated(a), h + V(-0.115, -0.05 * flip).rotated(a)], [[0.0, 0.017], [0.6, 0.019], [1.0, 0.016]], {"c1": true})


static func _pole(out: Array, a: Vector2, b: Vector2, r := 0.013, head := false) -> void:
	_rib(out, [a, b], [[0.0, r], [1.0, r]])
	if not head:
		return
	var an := (b - a).angle()
	var pts: Array = []
	for p: Vector2 in [V(0.02, 0.012), V(0.07, 0.045), V(0.13, 0.030), V(0.30, 0.0), V(0.13, -0.030), V(0.07, -0.045), V(0.02, -0.012)]:
		pts.append(b + p.rotated(an))
	_poly(out, pts)
	for d: float in [-0.5, 0.0, 0.5]:      # its collar of hair
		_rib(out, [b + V(-0.02, 0.0).rotated(an), b + V(-0.13, 0.10 * d - 0.02).rotated(an), b + V(-0.22, 0.18 * d - 0.07).rotated(an)], [[0.0, 0.012], [0.5, 0.018], [1.0, 0.002]])


# ------------------------------------------------------------------ the greetings
static func form(id: int) -> Dictionary:
	var s: Array = []
	var a: Array = []
	var f := {"still": s, "arm": a, "piv": Vector2.ZERO, "a0": 0.0, "a1": 0.0, "mov": Vector2.ZERO}
	match id:
		0:      # good evening: the sabre over the head, the other hand held out
			_leg(s, V(-0.05, 0.86), V(-0.34, 0.52), V(-0.70, 0.10), 0.25)
			_leg(s, V(0.05, 0.86), V(0.42, 0.60), V(0.40, 0.09))
			_skirt(s, V(0, 0.86), -0.05, 0.44, 0.62, -0.12)
			_sash(s, V(-0.12, 0.94), [V(0, 0), V(-0.16, -0.06), V(-0.30, -0.20), V(-0.50, -0.22)])
			_body(s, V(0, 0.86), V(0.06, 1.40))
			_head(s, V(0.06, 1.40), V(0.10, 1.545), -0.05)
			_arm(s, V(0.14, 1.33), V(0.42, 1.28), V(0.68, 1.38))
			_hand(s, V(0.70, 1.39), 0.75)
			_arm(a, V(-0.02, 1.36), V(-0.20, 1.62), V(0.02, 1.86))
			_sabre(a, V(0.02, 1.86), 2.62, 0.92, -1.0)
			f.merge({"piv": V(-0.02, 1.36), "a0": 0.0, "a1": -2.1}, true)
		1:      # your servant: a bow, and at the end of the arm a katar
			_leg(s, V(-0.05, 0.62), V(-0.44, 0.36), V(-0.86, 0.10), 0.35)
			_leg(s, V(0.05, 0.62), V(0.50, 0.58), V(0.47, 0.09))
			_skirt(s, V(0, 0.62), -0.55, 0.40, 0.62, -0.25)
			_sash(s, V(-0.10, 0.70), [V(0, 0), V(-0.18, 0.02), V(-0.34, -0.10), V(-0.52, -0.06)])
			_body(s, V(0, 0.62), V(0.36, 1.02))
			_head(s, V(0.36, 1.02), V(0.49, 1.12), -0.30)
			_arm(s, V(0.22, 0.98), V(-0.04, 1.20), V(-0.30, 1.36))
			_hand(s, V(-0.32, 1.37), 2.6)
			_arm(a, V(0.36, 0.95), V(0.62, 0.86), V(0.86, 0.90))
			_poly(a, [V(0.89, 0.955), V(0.92, 0.955), V(0.94, 0.94), V(1.34, 0.905), V(0.94, 0.865), V(0.92, 0.85), V(0.89, 0.85)])
			_rib(a, [V(0.76, 0.952), V(0.92, 0.952)], [[0.0, 0.008], [1.0, 0.008]])
			_rib(a, [V(0.76, 0.852), V(0.92, 0.852)], [[0.0, 0.008], [1.0, 0.008]])
			f.merge({"mov": V(-0.26, 0.05)}, true)
		2:      # somebody has dropped something: low, and a staff round the ankles
			_leg(s, V(-0.08, 0.50), V(-0.46, 0.62), V(-0.30, 0.09))
			_leg(s, V(0.02, 0.48), V(0.48, 0.33), V(0.92, 0.11), 0.35)
			_skirt(s, V(-0.03, 0.52), -0.10, 0.36, 0.95)
			_sash(s, V(-0.12, 0.60), [V(0, 0), V(-0.14, -0.10), V(-0.32, -0.16), V(-0.46, -0.34)])
			_body(s, V(-0.03, 0.52), V(0.10, 1.04))
			_head(s, V(0.10, 1.04), V(0.17, 1.18), -0.22)
			_pole(a, V(-0.56, 1.07), V(1.30, 0.17), 0.015)
			_arm(a, V(0.02, 0.98), V(-0.20, 0.80), V(-0.02, 0.81))
			_arm(a, V(0.17, 0.96), V(0.44, 0.80), V(0.58, 0.52))
			f.merge({"piv": V(0.08, 0.90), "a0": 0.52, "a1": -0.03}, true)
		3:      # he who speaks: a shield, and a sabre behind it
			_leg(s, V(-0.05, 0.80), V(-0.36, 0.50), V(-0.62, 0.09), 0.12)
			_leg(s, V(0.05, 0.80), V(0.38, 0.56), V(0.46, 0.09))
			_skirt(s, V(0, 0.80), 0.04, 0.44, 0.60, -0.10)
			_sash(s, V(-0.12, 0.88), [V(0, 0), V(-0.18, -0.08), V(-0.26, -0.26), V(-0.44, -0.32)])
			_body(s, V(0, 0.80), V(-0.04, 1.34))
			_head(s, V(-0.04, 1.34), V(-0.02, 1.49), 0.05)
			_arm(s, V(0.06, 1.27), V(0.30, 1.08), V(0.50, 1.16))
			var c := V(0.60, 1.16)
			_disc(s, c, 0.058, 16)
			for i in 8:
				_ring(s, c, 0.076, 0.205, TAU * i / 8.0 + 0.055, TAU * (i + 1) / 8.0 - 0.055, 3)
			_ring(s, c, 0.228, 0.290, 0.0, TAU, 32)
			_arm(a, V(-0.14, 1.29), V(-0.44, 1.18), V(-0.52, 1.46))
			_sabre(a, V(-0.52, 1.46), 1.05, 0.95, 1.0)
			f.merge({"piv": V(-0.14, 1.29), "a0": 0.0, "a1": -1.45}, true)
		4:      # he who listens: on one leg, a spear over his head
			_leg(s, V(-0.02, 0.92), V(-0.03, 0.52), V(-0.08, 0.09))
			_leg(s, V(0.05, 0.94), V(0.42, 1.02), V(0.24, 0.60), -0.5)
			_skirt(s, V(0, 0.92), 0.05, 0.42, 0.66, -0.15)
			_sash(s, V(-0.12, 1.0), [V(0, 0), V(-0.15, -0.10), V(-0.20, -0.30), V(-0.36, -0.44)])
			_body(s, V(0, 0.92), V(-0.05, 1.46))
			_head(s, V(-0.05, 1.46), V(-0.02, 1.61), -0.02)
			_pole(a, V(-0.80, 2.09), V(0.90, 1.28), 0.0135, true)
			_arm(a, V(-0.13, 1.41), V(-0.40, 1.62), V(-0.36, 1.88))
			_arm(a, V(0.05, 1.40), V(0.32, 1.42), V(0.42, 1.51))
			f.merge({"mov": V(-0.24, 0.115)}, true)
		5:      # after you: he has drawn, and waits
			_leg(s, V(-0.05, 0.88), V(-0.24, 0.50), V(-0.42, 0.09))
			_leg(s, V(0.05, 0.88), V(0.26, 0.50), V(0.38, 0.09))
			_skirt(s, V(0, 0.88), 0.0, 0.46, 0.50, -0.06)
			_sash(s, V(-0.12, 0.96), [V(0, 0), V(-0.14, -0.12), V(-0.18, -0.32), V(-0.32, -0.46)])
			_body(s, V(0, 0.88), V(0.0, 1.42))
			_head(s, V(0.0, 1.42), V(0.05, 1.57), 0.0)
			_rib(a, [V(0.40, 2.06), V(0.52, 1.98), V(0.56, 1.84), V(0.70, 1.62), V(0.735, 1.42), V(0.70, 1.22), V(0.56, 1.00), V(0.52, 0.86), V(0.40, 0.78)],
				[[0.0, 0.010], [0.15, 0.012], [0.3, 0.020], [0.5, 0.014], [0.7, 0.020], [0.85, 0.012], [1.0, 0.010]])
			_rib(a, [V(0.44, 2.04), V(-0.05, 1.455)], [[0.0, 0.0045], [1.0, 0.0045]])
			_rib(a, [V(0.44, 0.80), V(-0.05, 1.455)], [[0.0, 0.0045], [1.0, 0.0045]])
			_pole(a, V(-0.07, 1.455), V(0.93, 1.43), 0.0065)
			_poly(a, [V(0.92, 1.448), V(1.05, 1.427), V(0.92, 1.410)])
			_arm(a, V(-0.10, 1.36), V(-0.46, 1.48), V(-0.06, 1.455))
			_arm(a, V(0.12, 1.35), V(0.42, 1.38), V(0.71, 1.42))
			f.merge({"piv": V(0.0, 1.38), "a0": -0.42, "a1": 0.06}, true)
		6:      # I was just leaving: one hand waves, the other has stayed behind
			_leg(s, V(0.03, 0.88), V(0.14, 0.50), V(0.42, 0.17), -0.75, -1.0)
			_leg(s, V(-0.05, 0.88), V(-0.34, 0.58), V(-0.52, 0.10), 0.0, -1.0)
			_skirt(s, V(0, 0.88), 0.06, 0.48, 0.60, 0.18)
			_body(s, V(0, 0.88), V(-0.08, 1.42), -1.0)
			_head(s, V(-0.08, 1.42), V(-0.07, 1.57), -0.02)
			_arm(s, V(-0.20, 1.36), V(-0.46, 1.18), V(-0.58, 1.44))
			_hand(s, V(-0.585, 1.46), 1.75)
			var cl := [V(0.02, 1.40), V(0.26, 1.30), V(0.40, 0.86), V(0.74, 0.58)]
			_rib(s, cl, [[0.0, 0.03], [0.35, 0.085], [0.8, 0.13], [1.0, 0.09]], {"t1": 0.62})
			_rib(s, cl, [[0.0, 0.03], [0.35, 0.085], [0.8, 0.13], [1.0, 0.09]], {"t0": 0.64})
			_arm(a, V(0.02, 1.35), V(0.24, 1.14), V(0.52, 1.06))
			_rib(a, [V(0.44, 1.10), V(0.60, 1.02)], [[0.0, 0.016], [1.0, 0.016]], {"c0": true})
			_rib(a, [V(0.60, 1.02), V(0.74, 0.97), V(0.92, 0.98)], [[0.0, 0.026], [0.5, 0.018], [1.0, 0.001]])
			f.merge({"piv": V(0.02, 1.35), "a0": -0.80, "a1": 0.12}, true)
		7:      # there is nobody here: under a cloak, on one hand, and the climbing irons on the other
			_leg(s, V(-0.18, 0.46), V(-0.62, 0.48), V(-0.84, 0.10), 0.2)
			_leg(s, V(-0.08, 0.46), V(0.32, 0.66), V(0.28, 0.09))
			_body(s, V(-0.13, 0.46), V(0.24, 0.82))
			_head(s, V(0.24, 0.82), V(0.38, 0.90), -0.25)
			_arm(s, V(0.28, 0.76), V(0.58, 0.52), V(0.70, 0.13))
			_hand(s, V(0.71, 0.11), -0.1)
			var ck := [V(0.20, 0.92), V(-0.14, 0.96), V(-0.52, 0.74), V(-0.84, 0.66), V(-1.08, 0.36)]
			for q: Array in [[0.0, 0.30], [0.315, 0.58], [0.595, 0.80], [0.815, 1.0]]:
				_rib(s, ck, [[0.0, 0.03], [0.3, 0.10], [0.7, 0.16], [1.0, 0.02]], {"t0": q[0], "t1": q[1]})
			_arm(a, V(0.12, 0.84), V(-0.10, 1.16), V(0.12, 1.40))
			for d: float in [-0.36, -0.12, 0.12, 0.36]:
				_rib(a, [V(0.12, 1.42), V(0.12, 1.42) + Vector2.from_angle(0.7 + d) * 0.14, V(0.12, 1.42) + Vector2.from_angle(0.45 + d) * 0.25], [[0.0, 0.013], [0.6, 0.011], [1.0, 0.001]])
			f.merge({"piv": V(0.12, 0.84), "a0": 0.55, "a1": -0.90}, true)
		_:      # and an old man who sweeps
			var spine := [V(0.02, 1.32), V(0.00, 0.95), V(-0.05, 0.55), V(-0.08, 0.03)]
			var w0 := [[0.0, 0.10], [0.2, 0.165], [0.5, 0.185], [0.8, 0.25], [1.0, 0.30]]
			var w1 := [[0.0, 0.12], [0.2, 0.16], [0.5, 0.17], [0.8, 0.20], [1.0, 0.24]]
			_rib(s, spine, w0, {"t1": 0.42, "other": w1})
			_rib(s, spine, [[0.0, 0.19], [1.0, 0.19]], {"t0": 0.428, "t1": 0.448})
			_rib(s, spine, w0, {"t0": 0.456, "other": w1})
			_rib(s, [V(-0.12, 1.20), V(-0.20, 0.95), V(-0.18, 0.60)], [[0.0, 0.02], [0.5, 0.034], [1.0, 0.040]])
			_head(s, V(0.04, 1.32), V(0.14, 1.455), -0.32, false)
			_arm(a, V(0.02, 1.22), V(0.18, 1.02), V(0.40, 1.04), 1.25)
			_arm(a, V(0.08, 1.22), V(0.34, 1.12), V(0.50, 0.80), 1.25)
			_pole(a, V(0.30, 1.36), V(0.72, 0.28), 0.0125)
			for d in 7:
				var u := (d - 3) / 3.0
				_rib(a, [V(0.71, 0.31), V(0.77 + 0.05 * u, 0.18), V(0.84 + 0.17 * u, 0.03)], [[0.0, 0.010], [0.5, 0.018], [1.0, 0.020]])
			_rib(a, [V(0.66, 0.235), V(0.80, 0.285)], [[0.0, 0.010], [1.0, 0.010]])
			f.merge({"piv": V(0.05, 1.22), "a0": -0.10, "a1": 0.15}, true)
	return f


# ------------------------------------------------------------------ out of hide
## lay shapes into a kit on the plane z (each a hair before the last, so that no two lie in one another); s: their size; at: what is subtracted first (a limb
## is cut about its own shoulder)
static func cut(k: Kit, shapes: Array, key: String, z := 0.0, s := 1.0, at := Vector2.ZERO) -> void:
	var j := 0
	for q: Array in shapes:
		var zz := z + 0.00045 * j
		j += 1
		if q.size() == 2:
			var rows: Array = []
			for e: PackedVector2Array in q:
				var row := PackedVector3Array()
				for p in e:
					row.append(Vector3((p.x - at.x) * s, (p.y - at.y) * s, zz))
				rows.append(row)
			k.sheet(key, rows)
		else:
			var poly := PackedVector2Array()
			for p: Vector2 in q[0]:
				poly.append(Vector2((p.x - at.x) * s, -(p.y - at.y) * s))
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			k.flat(key, poly, zz)
			k.pop()


static func reach(shapes: Array) -> Rect2:
	var r := Rect2(shapes[0][0][0], Vector2.ZERO)
	for q: Array in shapes:
		for e: PackedVector2Array in q:
			for p in e:
				r = r.expand(p)
	return r


## how near a point comes to the shapes (0: it lies in one of them)
static func near(shapes: Array, p: Vector2) -> float:
	var d := INF
	for q: Array in shapes:
		var ring := PackedVector2Array(q[0])
		if q.size() == 2:
			var back: PackedVector2Array = (q[1] as PackedVector2Array).duplicate()
			back.reverse()
			ring.append_array(back)
		if Geometry2D.is_point_in_polygon(p, ring):
			return 0.0
		for j in ring.size():
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[j], ring[(j + 1) % ring.size()])))
	return d


## all nine side by side, for the turntable
static func board(k: Kit) -> void:
	for j in 9:
		var f := form(j)
		k.push(k.at(Vector3((j % 5 - 2) * 2.3 + (1.15 if j > 4 else 0.0), 2.4 if j < 5 else 0.0, 0.0)))
		cut(k, f["still"], "n.hide", 0.0)
		cut(k, f["arm"], "n.hide", 0.05)
		k.pop()
