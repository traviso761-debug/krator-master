extends RefCounted
## THE SHADOW ABBOT'S CLOTHES WITH NOBODY IN THEM: the nine who sit in the white room (two laths, a sack and a cord), and what hangs by his bed. Monk's robes, two of
## them, one over the other; a stole; over the shoulders and round the neck light armour, black plates laced with black silk; a broad wound turban with a veil down its
## back; the mask, broken once, and mended with gilt so that one should see it. The living one's are godot/tools/godot_native_garments/
## black_ninth_native.py, boss_shadow_abbot_bf11: the same clothes in thinner cloth; and what is on the head IS his: the mask, the nine turns, the ninth spoke
## (tools/take_abbot.py takes them off him).
## All of it stands on y 0 and looks to +z. Parts of the kit; "dusty" is the same with a year on it.

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")

const SHOULDER := 0.795        # where the lath goes across
const NECK := Vector3(0.0, 0.90, 0.0)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static var _atlas := {}


## the tailor's atlas: a colour, n normal, o occlusion, roughness, metal
static func _tex(f: String) -> Texture2D:
	if not _atlas.has(f):
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://black_ninth/tex/abbot/%s.jpg" % f))
		im.generate_mipmaps(f == "n")
		_atlas[f] = ImageTexture.create_from_image(im)
	return _atlas[f]


## what is on his head: "ab.lac" the mask (lacquer over lacquer), "ab.wool" the rest; k: how many times brighter than it is (see below)
static func _worn_stuff(m: Object, key: String, k: float, dust: float, lac: bool) -> void:
	if (m.get("added") as Dictionary).has(key):
		BnMats.again(m, key)
		return
	var s := StandardMaterial3D.new()
	s.albedo_texture = _tex("a")
	s.albedo_color = Color(k + dust * 0.6, k + dust * 0.56, k + dust * 0.5)
	s.normal_enabled = true
	s.normal_texture = _tex("n")
	s.normal_scale = 0.92
	s.roughness_texture = _tex("o")
	s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	s.roughness = 1.0
	s.metallic = 1.0
	s.metallic_texture = _tex("o")
	s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	s.ao_enabled = true
	s.ao_texture = _tex("o")
	s.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	s.ao_light_affect = 0.4
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	if lac:
		s.clearcoat_enabled = true
		s.clearcoat = 0.8 - dust * 2.0
		s.clearcoat_roughness = 0.12 + dust * 2.0
	if key.ends_with(".w") or key.ends_with(".wd"):
		s.metallic_specular = 0.16
		s.clearcoat = 0.30
	m.call("add", key, {"mat": s, "gi": Color(0.03, 0.03, 0.035)})


const DUST := Vector3(0.56, 0.54, 0.50)      # (it is not snow)


static func materials(m: Object) -> void:
	BnMats.variant(m, "n.plate", "ab.plate.wd", {"tint": "b6b1a8", "metal": 0.22, "rough_add": 0.30, "spec": 0.2})      # the plates over the shoulders look up, and are not wiped either
	# (in a white room lacquer is as white as what it mirrors: there it is painted no brighter, and shines less)
	for q: Array in [["", 1.0, 0.0], [".dust", 1.3, 0.12], [".w", 0.9, 0.0], [".wd", 0.9, 0.05]]:
		_worn_stuff(m, "ab.lac" + str(q[0]), q[1], q[2], true)
		_worn_stuff(m, "ab.wool" + str(q[0]), float(q[1]) * 1.2, q[2], false)
	# cloth that drinks the light: black against white paper, and still with folds in it
	# (".w", ".wd": the same in a white room, where the eye is stopped down and black cloth would be a hole in the picture)
	for q: Array in [["", 0.0, 1.0], [".dust", 0.10, 1.35], [".w", 0.0, 3.6], [".wd", 0.40, 3.8]]:
		BnMats.variant(m, "s.black", "ab.robe" + str(q[0]), {"tint": Vector3(0.0125, 0.0115, 0.014) * float(q[2]), "edge": Vector3(0.034, 0.031, 0.038) * float(q[2]), "rime": q[1], "rime_c": DUST, "sheen": 0.22, "tile": 0.42, "fine_k": 0.10})
		BnMats.variant(m, "s.turban", "ab.silk" + str(q[0]), {"tint": Vector3(0.018, 0.015, 0.021) * float(q[2]), "edge": Vector3(0.060, 0.054, 0.068) * maxf(1.0, float(q[2]) * 0.6), "rime": float(q[1]) * 0.8, "rime_c": DUST, "sheen": 0.45, "tile": 0.36, "fine_k": 0.10})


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
	var skin: Array = [rows]      # (what the plates lie on)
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
		skin.append(tube)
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
	_carve(p, [robe, silk], skin, 0)
	_plates(p, skin, "ab.plate.wd" if d == ".wd" else "n.plate")
	return nm


## The stuffs of the robes ask where a fold is high and where it is deep, as the sculptor's do (bn_sculpt.gdshader: UV.x how much of the sky is seen, UV.y a
## hollow or an edge). A sheet's own coordinates are metres: they are written over here, out of the folds themselves.
## `body`: which of the sheets sits on the ground with the sleeves before it (-1: none)
static func _carve(p: Kit, keys: Array, sheets: Array, body := -1) -> void:
	var said := {}
	for at in sheets.size():
		var g: Array = sheets[at]
		for i in g.size():
			var row: PackedVector3Array = g[i]
			var n := row.size() - 1      # (the last is the first again)
			var c := Vector3.ZERO
			for j in n:
				c += row[j] / n
			for j in n + 1:
				var d := row[j].distance_to(c)
				for o: int in [-3, -2, 2, 3]:
					d -= row[posmod(j + o, n)].distance_to(c) * 0.25
				var v := row[j]
				var sky := lerpf(0.42, 0.95, smoothstep(0.0, 0.30, v.y)) if at == body else 0.92
				if at == body and v.z > 0.0:      # behind the sleeves, in the lap
					sky *= lerpf(1.0, 0.45, smoothstep(0.24, 0.34, v.y) * smoothstep(0.78, 0.62, v.y) * smoothstep(0.42, 0.26, absf(v.x)))
				said[v.snappedf(0.0001)] = Vector2(clampf(sky + d * 7.0, 0.12, 1.0), clampf(0.56 + d * 9.0, 0.0, 1.0))
	for key: String in keys:
		var b: Variant = p.buf(key)
		var u: PackedVector2Array = b.u
		var v: PackedVector3Array = b.v
		for i in v.size():
			u[i] = said.get(v[i].snappedf(0.0001), Vector2(0.9, 0.62))
		b.u = u


## Where the shoulders' plates lie: on the robe and the sleeve as they were really laid, in seven lanes from the collar over the end of the lath and down the arm.
## [side][lane][row] = [head of the plate, foot of it, which way is out]
static var _wings: Array = []


static func _lanes(skin: Array) -> Array:
	var all: Array = []
	for s: float in [-1.0, 1.0]:
		var c := W(s * 0.285, 0.650, -0.005)
		var f := PackedVector3Array()
		for g: Array in skin:
			for i in g.size() - 1:
				var a: PackedVector3Array = g[i]
				var b: PackedVector3Array = g[i + 1]
				for j in a.size() - 1:
					if a[j].x * s > 0.13 and a[j].y > 0.36:
						f.append_array([a[j], a[j + 1], b[j + 1], a[j], b[j + 1], b[j]])
		var side: Array = []
		for j in 7:
			var fi := (j - 3) / 3.0 * 1.02
			var line := PackedVector3Array()
			for i in 34:
				var th := deg_to_rad(lerpf(118.0, -40.0, i / 33.0))
				var d := W(s * cos(th) * cos(fi), sin(th) * cos(fi), sin(fi))
				var far := 0.0
				for q in range(0, f.size(), 3):
					var hit: Variant = Geometry3D.ray_intersects_triangle(c, d, f[q], f[q + 1], f[q + 2])
					if hit != null:
						far = maxf(far, c.distance_to(hit))
				if far > 0.0:
					line.append(c + d * far)
			# (feet of cloth between the folds are bridged: a plate is stiff)
			for _n in 3:
				var m := line.duplicate()
				for i in range(1, line.size() - 1):
					var mid := (line[i - 1] + line[i + 1]) * 0.5
					if mid.distance_to(c) > line[i].distance_to(c):
						m[i] = mid
				line = m
			var lane: Array = []
			var at := PackedVector3Array([line[0]])
			for i in range(1, line.size()):
				var a := line[i - 1]
				while a.distance_to(line[i]) + 0.0 >= 0.050 - (at[at.size() - 1].distance_to(a)) and at.size() < 8:
					var need := 0.050 - at[at.size() - 1].distance_to(a)
					a = a.move_toward(line[i], maxf(need, 0.0005))
					at.append(a)
			for i in at.size() - 1:
				lane.append([at[i], at[i + 1], (((at[i] + at[i + 1]) * 0.5) - c).normalized()])
			side.append(lane)
		all.append(side)
	return all


## the light armour: a collar of three rows round the neck, and on either shoulder a wing of six; plates as long as a finger, black, laced
static func _plates(p: Kit, skin: Array, plate := "n.plate") -> void:
	var one := func(at: Vector3, x: Vector3, y: Vector3, w: float, h: float) -> void:
		var nn := x.cross(y).normalized()
		p.push(Transform3D(Basis(x.normalized(), y.normalized(), nn), at))
		p.bx(plate, -w * 0.5, -h, 0.0, w * 0.5, 0.0, 0.0045, 0.0018, "n")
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
	if _wings.is_empty():
		_wings = _lanes(skin)
	for side: Array in _wings:
		var hem := PackedVector3Array()
		for j in side.size():
			var lane: Array = side[j]
			for r in lane.size():
				var q: Array = lane[r]
				var a: Vector3 = q[0]
				var b: Vector3 = q[1]
				var l: Array = side[maxi(j - 1, 0)]
				var h: Array = side[mini(j + 1, side.size() - 1)]
				if r >= l.size() or r >= h.size():
					continue
				var x: Vector3 = ((h[r][0] as Vector3) - (l[r][0] as Vector3)).normalized()
				var nn := x.cross(a - b).normalized()
				if nn.dot(q[2]) < 0.0:
					nn = -nn
					x = -x
				# (shingles: the foot of each lies over the head of the next)
				var head := a + nn * 0.007
				var dn := (b + nn * 0.016 - head).normalized()
				one.call(head, (x - dn * x.dot(dn)).normalized(), -dn, clampf((h[r][0] as Vector3).distance_to(l[r][0]) / (2.0 if j > 0 and j < side.size() - 1 else 1.0) - 0.004, 0.028, 0.050), 0.064)
				if r == lane.size() - 1:
					hem.append(b + nn * 0.021)
		if hem.size() > 2:
			p.tube("n.iron2", hem, 0.0055, 6)


## THE HEAD (part; its pivot, the foot of the neck, at the origin): the hood, nine turns of black over it, the iron pin run through them, and a veil down the back.
## The mask is put on by `mask_on`. All of it in his own measure times HEAD, for the robes are cut for somebody larger than he is; hood: false when it hangs on a knob (the nine turns and the pin only)
const HEAD := 1.16
static func turban(k: Kit, dusty: Variant = false, hood := true) -> String:
	var d := _worn(dusty)
	var nm := "ab_turban" + d + ("" if hood else "_off")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var what := {"wrap": "ab.wool" + d, "pin": "ab.wool" + d}
	if hood:
		what["cowl"] = "ab.wool" + d
	S.lay(p, "head", what, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * HEAD), Vector3.ZERO))
	if not hood:
		return nm
	# the veil: from under the turban down the back and over the shoulder's plates, yak hair and silk
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var y := 0.262 - 0.765 * t
		var row := PackedVector3Array()
		for c in 33:
			var u := c / 32.0 * 2.0 - 1.0
			var a := PI + u * lerpf(1.42, 1.30, t)
			var R := lerpf(0.128, 0.265, smoothstep(0.06, 0.58, t)) + 0.05 * smoothstep(0.55, 1.0, t)
			var f := 0.017 * smoothstep(0.05, 0.5, t) * sin(u * 21.0 + 1.4 * sin(u * 5.0) + t * 1.2)
			row.append(W(sin(a) * (R * 1.06 + f), y - 0.10 * t * (1.0 - absf(u)), cos(a) * (R * 1.0 + f) - 0.016))
		rows.append(row)
	p.sheet("ab.silk" + d, rows, false, 1.0, true)
	_carve(p, ["ab.silk" + d], [rows])
	return nm


## what the copies wear for a plume (part; same axes as the turban): nine twigs out of nine brooms, the middle one the longest, and a wheel to hide the string
static func crest(k: Kit) -> String:
	if not k.has_part("ab_crest"):
		var p := k.part("ab_crest", 0.0)
		for j in 9:
			var a := lerpf(-0.62, 0.62, j / 8.0)
			var l := 0.36 - 0.17 * absf(a) + (0.05 if j == 4 else 0.0)
			var foot := W(0.020 * a, 0.425, 0.190)
			p.tube("n.twigk", PackedVector3Array([foot, foot + W(sin(a) * l * 0.5, cos(a) * l * 0.55, -0.02), foot + W(sin(a) * l, cos(a) * l, -0.075)]), PackedFloat32Array([0.0062, 0.0050, 0.0018]), 6, true)
			for e in 3:      # (what is left of the brush)
				var b := a + 0.16 * (e - 1)
				var t := foot + W(sin(a) * l * 0.86, cos(a) * l * 0.86, -0.058)
				p.tube("n.twigk", PackedVector3Array([t, t + W(sin(b) * 0.075, cos(b) * 0.075, -0.02)]), PackedFloat32Array([0.0024, 0.0008]), 4)
		p.push(Transform3D(Basis(Vector3.RIGHT, -0.12), W(0, 0.425, 0.211)))
		p.lathe_z("n.gilt", Vector3.ZERO, 0.046, 0.012, 24)
		p.lathe_z("n.lac", W(0, 0, 0.010), 0.034, 0.005, 24)
		for j in 8:
			var a := TAU * j / 8.0
			p.push(Transform3D(Basis(Vector3.BACK, a), W(0, 0, 0.014)))
			p.bx("n.gilt", 0.004, -0.0022, 0.0, 0.040, 0.0022, 0.004, 0.0, "n")
			p.pop()
		p.pop()
	return "ab_crest"


## the mask (part): in his own measure, the foot of his neck at the origin; d: as `_worn` has it
static func mask(k: Kit, d := "") -> String:
	return S.part(k, "head", {"mask": "ab.lac" + d}, 0.0, "_mask" + d)


## the mask on the turban's block
static func mask_on(k: Kit, d := "") -> void:
	k.put(mask(k, d), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * HEAD), Vector3.ZERO))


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
	mask_on(k, _worn(dusty))
	k.pop()
