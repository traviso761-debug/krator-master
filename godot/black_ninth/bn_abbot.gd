extends RefCounted
## THE SHADOW ABBOT'S CLOTHES WITH NOBODY IN THEM: the nine who sit in the white room (two laths, a sack and a cord), and what hangs by his bed. Monk's robes, two of
## them, one over the other; a stole; over the shoulders and round the neck light armour, black plates laced with black silk; a broad wound turban with a veil down its
## back; the mask (bn_masks.gd, "abbot": broken once, and mended with gilt so that one should see it). The living one's are godot/tools/godot_native_garments/
## black_ninth_native.py, boss_shadow_abbot_bf11: the same clothes in thinner cloth.
## All of it stands on y 0 and looks to +z. Parts of the kit; "dusty" is the same with a year on it.

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")

const SHOULDER := 0.795        # where the lath goes across
const NECK := Vector3(0.0, 0.90, 0.0)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func materials(m: Object) -> void:
	# cloth that drinks the light: black against white paper, and still with folds in it
	# (".w", ".wd": the same in a white room, where the eye is stopped down and black cloth would be a hole in the picture)
	for q: Array in [["", 0.0, 1.0], [".dust", 0.10, 1.35], [".w", 0.0, 3.6], [".wd", 0.13, 3.9]]:
		BnMats.variant(m, "s.black", "ab.robe" + str(q[0]), {"tint": Vector3(0.0125, 0.0115, 0.014) * float(q[2]), "edge": Vector3(0.034, 0.031, 0.038) * float(q[2]), "rime": q[1], "sheen": 0.22, "tile": 0.42})
		BnMats.variant(m, "s.turban", "ab.silk" + str(q[0]), {"tint": Vector3(0.018, 0.015, 0.021) * float(q[2]), "edge": Vector3(0.060, 0.054, 0.068) * maxf(1.0, float(q[2]) * 0.6), "rime": float(q[1]) * 0.8, "sheen": 0.45, "tile": 0.36})


## a swept band of cloth: at[i] its middle, side[i] half its width as a vector, so many points across; it bellies by `sag` along up[i]
static func _band(k: Kit, key: String, at: PackedVector3Array, side: PackedVector3Array, belly: PackedVector3Array, n := 7, pleat := 0.0, seed := 0.0) -> void:
	var rows: Array = []
	for i in at.size():
		var row := PackedVector3Array()
		for c in n + 1:
			var u := c * 2.0 / n - 1.0
			row.append(at[i] + side[i] * u + belly[i] * (1.0 - u * u) + belly[i].normalized() * pleat * sin(u * 9.0 + seed + i * 0.25))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)


## how a thing is worn: false, true (a year's dust on it), or the ending of its stuffs' names
static func _worn(d: Variant) -> String:
	return d if d is String else (".dust" if d else "")


## THE ROBES, sitting (part): 1.0 m wide at the knees, the shoulders at SHOULDER. hollow: 0 as over somebody, 1 as over a lath
static func robes(k: Kit, dusty: Variant = false) -> String:
	var d := _worn(dusty)
	var nm := "ab_robes" + d
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var robe := "ab.robe" + d
	var silk := "ab.silk" + d
	# [height, half width, half depth, forward]: a mountain with a flat top
	var prof: Array = [[0.0, 0.70, 0.60, 0.06], [0.035, 0.685, 0.59, 0.06], [0.10, 0.63, 0.555, 0.065], [0.18, 0.545, 0.485, 0.06], [0.26, 0.44, 0.375, 0.035], [0.34, 0.335, 0.26, 0.010], [0.43, 0.285, 0.20, -0.005], [0.53, 0.295, 0.185, -0.010], [0.63, 0.335, 0.175, -0.012], [0.71, 0.375, 0.155, -0.012], [0.765, 0.385, 0.125, -0.012], [0.795, 0.335, 0.105, -0.012], [0.815, 0.22, 0.100, -0.010], [0.845, 0.125, 0.105, 0.0], [0.90, 0.100, 0.100, 0.004]]
	var n := 96
	var rows: Array = []
	for q: Array in prof:
		var y: float = q[0]
		var t := y / 0.90
		var row := PackedVector3Array()
		for c in n + 1:
			var a := TAU * c / n
			var low := pow(clampf(1.0 - y / 0.42, 0.0, 1.0), 0.75)
			var f := 0.036 * low * sin(17.0 * a + 1.8 * sin(3.0 * a + 0.7) + y * 3.0) + 0.012 * low * sin(39.0 * a)
			f += 0.007 * (1.0 - low) * sin(11.0 * a + y * 21.0) * smoothstep(0.90, 0.72, y)
			var kn := 0.060 * exp(-pow((y - 0.13) / 0.085, 2.0)) * (exp(-pow(wrapf(a - 0.95, -PI, PI) / 0.40, 2.0)) + exp(-pow(wrapf(a + 0.95, -PI, PI) / 0.40, 2.0)))
			# (a rounder square than an ellipse: the lath's ends)
			var s := sin(a)
			var co := cos(a)
			var e := lerpf(1.0, 0.72, smoothstep(0.55, 0.76, y) * smoothstep(0.84, 0.80, y))
			row.append(W(signf(s) * pow(absf(s), e) * (float(q[1]) + f + kn), y + 0.006 * low * sin(17.0 * a), signf(co) * pow(absf(co), e) * (float(q[2]) + f + kn * 0.8) + float(q[3])))
		rows.append(row)
	p.sheet(robe, rows, true, 1.0, true)
	# the over-robe, wrapped left over right: its edge runs from the neck down to the lap and round
	for q: Array in [[1.0, 0.0, silk], [-1.0, -0.006, robe]]:
		var s: float = q[0]
		var at := PackedVector3Array()
		var side := PackedVector3Array()
		var bel := PackedVector3Array()
		for i in 15:
			var t := i / 14.0
			var y := lerpf(0.885, 0.30, t)
			var x := s * lerpf(0.105, -0.135, pow(t, 0.9))
			var zz := lerpf(0.125, 0.225, smoothstep(0.0, 0.45, t)) + 0.05 * smoothstep(0.75, 1.0, t)
			at.append(W(x, y, zz + float(q[1])))
			side.append(W(0.046, 0.012 * s, -0.012 * s))
			bel.append(W(0, 0.004, 0.018))
		_band(p, q[2], at, side, bel, 5)
	# the sleeves: long, square, and empty; they lie one on the other in the lap
	for s: float in [-1.0, 1.0]:
		var spine := PackedVector3Array([W(s * 0.335, 0.775, -0.01), W(s * 0.405, 0.66, 0.0), W(s * 0.455, 0.52, 0.045), W(s * 0.430, 0.405, 0.135), W(s * 0.325, 0.33, 0.255), W(s * 0.185, 0.295, 0.330), W(s * 0.045, 0.285 + (0.028 if s > 0.0 else 0.0), 0.355)])
		var hh := [0.070, 0.115, 0.150, 0.175, 0.190, 0.200, 0.205]      # half the sleeve's height
		var th := [0.085, 0.085, 0.080, 0.070, 0.058, 0.050, 0.050]
		var c1 := Curve3D.new()
		for i in spine.size():
			var tg := (spine[mini(i + 1, 6)] - spine[maxi(i - 1, 0)]) * 0.17
			c1.add_point(spine[i], -tg, tg)
		var m := 21
		var tube: Array = []
		for i in m:
			var t := i / (m - 1.0)
			var at := c1.sample_baked(t * c1.get_baked_length(), true)
			var fw := (c1.sample_baked(minf(t + 0.02, 1.0) * c1.get_baked_length(), true) - c1.sample_baked(maxf(t - 0.02, 0.0) * c1.get_baked_length(), true)).normalized()
			var up := (Vector3.UP - fw * Vector3.UP.dot(fw)).normalized() if absf(fw.y) < 0.92 else (Vector3.BACK - fw * fw.z).normalized()
			var out := fw.cross(up).normalized()
			var g := t * 6.0
			var i0 := mini(int(g), 5)
			var h: float = lerpf(hh[i0], hh[i0 + 1], g - i0)
			var w: float = lerpf(th[i0], th[i0 + 1], g - i0)
			var row := PackedVector3Array()
			for c in 25:
				var a := TAU * c / 24.0
				var sn := sin(a)
				var cs := cos(a)
				var hang := 0.62 if sn > 0.0 else 1.0      # it hangs from the arm that is not in it
				var pl := 0.014 * sin(t * 26.0 + cs * 3.0) * clampf(-sn, 0.0, 1.0) + 0.009 * sin(t * 47.0 + a * 2.0)
				var v := at + up * (sn * h * hang) + out * (cs * w + pl)
				v.y = maxf(v.y, 0.135 + 0.10 * smoothstep(0.35, 0.0, absf(v.x)) + 0.03 * (v.z - 0.2) + (0.018 if s > 0.0 else 0.0))
				row.append(v)
			tube.append(row)
		p.sheet(robe, tube, true, -s, true)
		# the cuff's band, a finger wide
		var cuff := PackedVector3Array()
		for v: Vector3 in tube[m - 1]:
			cuff.append(v)
		p.tube(silk, cuff, 0.011, 5)
	# the stole: over the left shoulder, down the front to the lap; at the back to the seat
	var at := PackedVector3Array()
	var side := PackedVector3Array()
	var bel := PackedVector3Array()
	for q: Array in [[0.205, 0.10, -0.36, 0.0], [0.215, 0.24, -0.315, 0.0], [0.215, 0.42, -0.235, 0.0], [0.205, 0.62, -0.215, 0.0], [0.19, 0.76, -0.17, 0.3], [0.18, 0.845, -0.06, 1.2], [0.175, 0.850, 0.05, 1.9], [0.17, 0.775, 0.155, 2.6], [0.16, 0.62, 0.215, 3.0], [0.145, 0.46, 0.245, 3.1], [0.13, 0.35, 0.335, 2.7], [0.12, 0.325, 0.44, 2.2], [0.115, 0.24, 0.535, 2.9], [0.115, 0.10, 0.60, 3.1], [0.115, 0.022, 0.64, 2.4]]:
		at.append(W(q[0], q[1], q[2]))
		side.append(W(0.082, 0.004, 0.0))
		bel.append(W(0, -cos(float(q[3])) * 0.0 + sin(float(q[3])) * 0.010, -cos(float(q[3])) * 0.010))
	_band(p, silk, at, side, bel, 6, 0.003)
	for s: float in [-1.0, 1.0]:
		var line := PackedVector3Array()
		for i in at.size():
			line.append(at[i] + side[i] * s * 0.90 + bel[i].normalized() * 0.006)
		p.tube("n.iron2", line, 0.0032, 4)
	_plates(p, dusty)
	return nm


## the light armour: a collar of three rows round the neck, and on either shoulder a wing of five; plates as long as a finger, black, laced
static func _plates(p: Kit, _dusty: Variant) -> void:
	var one := func(at: Vector3, x: Vector3, y: Vector3, w: float, h: float) -> void:
		var nn := x.cross(y).normalized()
		p.push(Transform3D(Basis(x.normalized(), y.normalized(), nn), at))
		p.bx("n.plate", -w * 0.5, -h, 0.0, w * 0.5, 0.0, 0.0045, 0.0018, "n")
		p.bx("c.black", -w * 0.13, -h * 0.72, 0.0045, w * 0.13, -h * 0.30, 0.0068, 0.0, "n")
		p.pop()
	# the collar
	for r in 3:
		var n := 22 + 5 * r
		for c in n:
			var a := TAU * (c + 0.5 * (r % 2)) / n
			var ro := V(0.118 + 0.044 * r, 0.112 + 0.036 * r)
			var y := 0.868 - 0.028 * r
			var at := W(sin(a) * ro.x, y - 0.03 * maxf(0.0, cos(a)) * r, cos(a) * ro.y + 0.004)
			var x := W(cos(a) * ro.x, 0, -sin(a) * ro.y).normalized()
			var down := (W(sin(a), 0, cos(a)) * (0.95 + 0.1 * r) + W(0, -0.85, 0)).normalized()
			one.call(at + down.cross(x).normalized() * -0.006, x, -down, 0.036, 0.062)
	# the shoulders
	for s: float in [-1.0, 1.0]:
		for r in 5:
			var n := 7
			for c in n:
				var u := (c + 0.5) / n * 2.0 - 1.0
				var t := r / 4.0
				# down over the lath's end, standing off from the sleeve
				var x0 := s * (0.300 + 0.150 * sin(minf(1.0, t * 1.15 + 0.12) * PI * 0.5) + 0.010)
				var y0 := 0.838 - 0.215 * t * t - 0.055 * t - 0.012 * u * u
				var at := W(x0, y0, u * (0.128 + 0.018 * t) - 0.008)
				var dn := W(s * cos(minf(1.0, t * 1.15 + 0.12) * PI * 0.5) * 0.9, -0.35 - 0.85 * t, 0).normalized()
				one.call(at, W(0, 0, -s), -dn, 0.044, 0.066)
		p.tube("n.iron2", PackedVector3Array([W(s * 0.462, 0.545, -0.155), W(s * 0.472, 0.538, 0.0), W(s * 0.462, 0.545, 0.142)]), 0.007, 6)


## THE HEAD (part; its pivot, the top of the neck, at the origin): the turban and its veil. The mask is put on by `mask_on`
static func turban(k: Kit, dusty: Variant = false) -> String:
	var d := _worn(dusty)
	var nm := "ab_turban" + d
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var silk := "ab.silk" + d
	var robe := "ab.robe" + d
	# what the mask is tied to: a block, wound in black
	p.lathe(robe, PackedVector2Array([V(0.0, -0.05), V(0.085, -0.045), V(0.100, 0.02), V(0.112, 0.10), V(0.112, 0.17), V(0.10, 0.22)]), 24)
	# eleven turns, no two lying alike: broad and flat, wider than the shoulders of the mask
	for j in 11:
		var t := j / 10.0
		var y := 0.176 + 0.150 * t
		var R := 0.128 + 0.070 * sin(pow(t, 0.8) * PI * 0.80 + 0.35)
		var tilt := 0.30 * sin(j * 2.39 + 0.6) * (1.0 - 0.4 * t)
		var az := j * 2.39
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for c in 41:
			var a := TAU * c / 40.0
			var x := sin(a) * R * 1.06
			var zz := cos(a) * R * 0.98 - 0.004
			pts.append(W(x, y + tilt * 0.34 * (cos(a - az)) * R * 1.4 + 0.006 * sin(a * 5.0 + j), zz))
			rad.append((0.030 + 0.007 * sin(a * 3.0 + j * 1.7) + 0.002 * sin(a * 23.0 + j)) * (1.0 - 0.15 * t))
		p.tube(silk, pts, rad, 9)
	# across the front, the two ends that hold it, crossed; and a crown of cloth drawn through the middle
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for c in 13:
			var t := c / 12.0
			var a := lerpf(-1.25, 1.25, t) * s
			var R := 0.205 + 0.016 * sin(t * PI)
			pts.append(W(sin(a) * R, 0.172 + 0.145 * t, cos(a) * R * 0.95))
			rad.append(0.022 + 0.010 * sin(t * PI))
		p.tube(silk, pts, rad, 8)
	p.lathe(robe, PackedVector2Array([V(0.165, 0.318), V(0.135, 0.352), V(0.085, 0.372), V(0.035, 0.384), V(0.0, 0.388)]), 30)
	# the wheel, no larger than a coin, where the ends cross: iron
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), W(0, 0.248, 0.232)))
	p.lathe_z("n.iron2", Vector3.ZERO, 0.026, 0.010, 20)
	for j in 8:
		var a := TAU * j / 8.0
		p.bx("n.blade2", cos(a) * 0.012 - 0.0014, sin(a) * 0.012 - 0.0014, 0.0045, cos(a) * 0.020 + 0.0014, sin(a) * 0.020 + 0.0014, 0.0075)
	p.bx("n.blade2", -0.0022, -0.050, 0.005, 0.0022, 0.030, 0.009)
	p.pop()
	# the veil: from under the turban down the back and over the shoulder's plates, yak hair and silk
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var y := 0.215 - 0.72 * t
		var row := PackedVector3Array()
		for c in 33:
			var u := c / 32.0 * 2.0 - 1.0
			var a := PI + u * lerpf(1.60, 1.30, t)
			var R := lerpf(0.150, 0.265, smoothstep(0.10, 0.55, t)) + 0.05 * smoothstep(0.55, 1.0, t)
			var f := 0.017 * smoothstep(0.05, 0.5, t) * sin(u * 21.0 + 1.4 * sin(u * 5.0) + t * 1.2)
			row.append(W(sin(a) * (R * 1.10 + f), y - 0.10 * t * (1.0 - absf(u)), cos(a) * (R * 0.92 + f) - 0.010))
		rows.append(row)
	p.sheet(silk, rows, false, 1.0, true)
	return nm


## what the copies wear for a plume (part; same axes as the turban): nine twigs out of nine brooms, the middle one the longest, and a wheel to hide the string
static func crest(k: Kit) -> String:
	if not k.has_part("ab_crest"):
		var p := k.part("ab_crest", 0.0)
		for j in 9:
			var a := lerpf(-0.62, 0.62, j / 8.0)
			var l := 0.36 - 0.17 * absf(a) + (0.05 if j == 4 else 0.0)
			var foot := W(0.020 * a, 0.300, 0.215)
			p.tube("n.twigk", PackedVector3Array([foot, foot + W(sin(a) * l * 0.5, cos(a) * l * 0.55, -0.02), foot + W(sin(a) * l, cos(a) * l, -0.075)]), PackedFloat32Array([0.0062, 0.0050, 0.0018]), 6, true)
			for e in 3:      # (what is left of the brush)
				var b := a + 0.16 * (e - 1)
				var t := foot + W(sin(a) * l * 0.86, cos(a) * l * 0.86, -0.058)
				p.tube("n.twigk", PackedVector3Array([t, t + W(sin(b) * 0.075, cos(b) * 0.075, -0.02)]), PackedFloat32Array([0.0024, 0.0008]), 4)
		p.push(Transform3D(Basis(Vector3.RIGHT, -0.12), W(0, 0.300, 0.236)))
		p.lathe_z("n.gilt", Vector3.ZERO, 0.046, 0.012, 24)
		p.lathe_z("n.lac", W(0, 0, 0.010), 0.034, 0.005, 24)
		for j in 8:
			var a := TAU * j / 8.0
			p.push(Transform3D(Basis(Vector3.BACK, a), W(0, 0, 0.014)))
			p.bx("n.gilt", 0.004, -0.0022, 0.0, 0.040, 0.0022, 0.004, 0.0, "n")
			p.pop()
		p.pop()
	return "ab_crest"


## the mask on the turban's block: s its half width
static func mask_on(k: Kit, m: RefCounted, lod := 2) -> void:
	k.put(Masks.mask(k, m, "abbot", 0.162, {"lod": lod}), Transform3D(Basis(Vector3.RIGHT, 0.04), W(0, 0.040, 0.118)))


## what holds one of the nine together, for whoever goes behind it: a lath up, a lath across, a sack, a cord (part)
static func bones(k: Kit) -> String:
	if not k.has_part("ab_bones"):
		var p := k.part("ab_bones", 14.0)
		p.bx("n.pale", -0.022, 0.0, -0.13, 0.022, 0.93, -0.095, 0.002)
		p.bx("n.pale", -0.36, 0.765, -0.10, 0.36, 0.800, -0.07, 0.002)
	return "ab_bones"


## all of it, for the turntable
static func sample(k: Kit, dusty: Variant = false) -> void:
	k.put(robes(k, dusty), Transform3D.IDENTITY)
	k.push(Transform3D(Basis.IDENTITY, NECK))
	k.put(turban(k, dusty), Transform3D.IDENTITY)
	mask_on(k, Engine.get_meta("bn_mats"))
	k.pop()
