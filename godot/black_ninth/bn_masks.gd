extends RefCounted
## THE NINE FACES, hung up (PLAN.md, section 5): the carving and its paint come from tools/make_masks.py (tex/masks/); what stands out of a face too far
## for a carving (horns, tusks, ears, a tongue, hair) is made here. In a face's own measure: x -1..1 across it, y -1.25 the chin .. 1.25 the crown, z out.
##   mask(k, mats, "master", 0.45)      a part: the face 0.9 m wide, its middle at the origin, looking to +z
##   o.iron   the same face cast in iron (the giants in the gorge wear them)      o.bare   without what is made here

const Kit := preload("res://sanctum/sn_kit.gd")
const DIR := "res://black_ninth/tex/masks/"
const NINE := ["unblinking", "reader", "creditor", "host", "flatterer", "sleeper", "master", "nurse"]
const HUE_OF := {"unblinking": "crimson", "reader": "saffron", "creditor": "gold", "host": "green", "flatterer": "turquoise", "sleeper": "blue", "master": "violet", "nurse": "white"}

static var _grid := {}
static var _tex := {}


static func grid(name: String) -> Array:
	if not _grid.has(name):
		var b := FileAccess.get_file_as_bytes(DIR + name + ".pos")
		if b.is_empty():
			push_error("bn_masks: no carving of " + name)
			return [PackedVector3Array([Vector3.ZERO, Vector3.RIGHT]), PackedVector3Array([Vector3.DOWN, Vector3(1, -1, 0)])]
		var hd := b.slice(0, 8).to_float32_array()
		var w := int(hd[0])
		var h := int(hd[1])
		var im := Image.create_from_data(w, h, false, Image.FORMAT_RGBH, b.slice(8))
		im.convert(Image.FORMAT_RGBF)
		var f := im.get_data().to_float32_array()
		var rows: Array = []
		var i := 0
		for r in h:
			var row := PackedVector3Array()
			row.resize(w)
			for c in w:
				row[c] = Vector3(f[i], f[i + 1], f[i + 2])
				i += 3
			rows.append(row)
		_grid[name] = rows
	return _grid[name]


static func tex(file: String) -> Texture2D:
	if not _tex.has(file):
		var im := Image.load_from_file(ProjectSettings.globalize_path(DIR + file + ".jpg"))
		if im == null:
			push_error("bn_masks: no picture " + file)
			return null
		im.generate_mipmaps()
		_tex[file] = ImageTexture.create_from_image(im)
	return _tex[file]


## stuff "clay": the face as the novices press it, small and grey (only its relief is left of the painted one)
static func material(m: RefCounted, name: String, iron := false, stuff := "") -> String:
	var key := ("mi." if iron else "m.") + name + ("." + stuff if stuff != "" else "")
	if (m.get("added") as Dictionary).has(key):
		var by: Dictionary = (m.get("gave") as Dictionary).get(key, {})      # (whoever asks for it again gives it as well: BnMats.again)
		if not by.is_empty() and not by.has(m.get("who")):
			by[m.get("who")] = by.values()[0]
		return key
	var s := StandardMaterial3D.new()
	s.normal_enabled = true
	s.normal_texture = tex(name + "_n")
	var orm := tex(name + "_o")
	if iron:
		s.albedo_texture = m.call("tex", "metal.iron.pitted", "albedo")
		s.albedo_color = Color(0.30, 0.27, 0.26)
		s.uv1_scale = Vector3(2.0, 2.5, 1.0)
		s.uv1_scale = Vector3.ONE
		s.metallic = 0.55
		s.roughness = 0.52
	elif stuff == "clay":
		s.albedo_color = Color(0.50, 0.45, 0.39)
		s.roughness = 0.92
	else:
		s.albedo_texture = tex(name + "_a")
		s.roughness_texture = orm
		s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		s.roughness = 1.0
		s.metallic = 1.0
		s.metallic_texture = orm
		s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		s.metallic_specular = 0.55
		s.clearcoat_enabled = true
		s.clearcoat = 0.35
		s.clearcoat_roughness = 0.22
	s.ao_enabled = true
	s.ao_texture = orm
	s.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	s.ao_light_affect = 0.35
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", key, {"mat": s, "gi": Color(0.10, 0.08, 0.08)})
	return key


## a curve through a few points, r along it; `rings` swells it so many times
static func horn(p: Kit, key: String, pts: Array, r0: float, r1: float, o := {}) -> void:
	var n: int = o.get("n", 26)
	var seg: int = o.get("seg", 10)
	var c := Curve3D.new()
	for j in pts.size():
		var a: Vector3 = pts[maxi(j - 1, 0)]
		var b: Vector3 = pts[mini(j + 1, pts.size() - 1)]
		var t := (b - a) * 0.18
		c.add_point(pts[j], -t, t)
	var L := c.get_baked_length()
	var P := PackedVector3Array()
	var R := PackedFloat32Array()
	var rings: float = o.get("rings", 0.0)
	for j in n + 1:
		var t := float(j) / n
		P.append(c.sample_baked(L * t, true))
		var r := lerpf(r0, r1, pow(t, float(o.get("pow", 0.85))))
		if rings > 0.0:
			r *= 1.0 + 0.10 * (0.5 + 0.5 * sin(t * rings * TAU)) * (1.0 - t)
		R.append(r)
	p.tube(key, P, R, seg, o.get("caps", false))


static func _ring(p: Kit, key: String, c: Vector3, axis: Vector3, r: float, t: float) -> void:
	var u := axis.cross(Vector3.FORWARD if absf(axis.normalized().z) < 0.9 else Vector3.UP).normalized()
	var v := axis.normalized().cross(u)
	var pts := PackedVector3Array()
	for j in 17:
		var a := TAU * j / 16.0
		pts.append(c + u * cos(a) * r + v * sin(a) * r)
	p.tube(key, pts, t, 6)


## hair as thick tufts that start on a curve and fall: from, to: arrays of points; n of them
static func mane(p: Kit, key: String, roots: Array, dirs: Array, n: int, l: float, r: float, seed := 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var c := Curve3D.new()
	for q: Vector3 in roots:
		c.add_point(q)
	var L := c.get_baked_length()
	for j in n:
		var t := (j + 0.5) / n
		var a := c.sample_baked(L * t)
		var f := t * (dirs.size() - 1)
		var i := mini(int(f), dirs.size() - 2)
		var d := ((dirs[i] as Vector3).lerp(dirs[i + 1], f - i) + Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(-0.10, 0.10), rng.randf_range(-0.16, 0.16))).normalized()
		var ll := l * rng.randf_range(0.7, 1.15)
		var P := PackedVector3Array()
		var R := PackedFloat32Array()
		var x := a
		for s in 8:
			P.append(x)
			R.append(r * rng.randf_range(0.8, 1.1) * (1.0 - pow(s / 7.0, 1.7)) + 0.002)
			d = (d + Vector3(0, -0.34, 0.02)).normalized()
			x += d * ll / 7.0
		p.tube(key, P, R, 5)


## the part. mats: the table (it lays the paint in there the first time)
static func mask(k: Kit, m: RefCounted, name: String, s := 0.45, o := {}) -> String:
	var iron: bool = o.get("iron", false)
	var bare: bool = o.get("bare", false)
	var lod: int = o.get("lod", 1)      # (every so-manieth point of the carving: a small one, or one far off, does with a quarter or a ninth of them)
	var stuff: String = o.get("stuff", "")
	var curls: String = o.get("ram", "") if name == "sleeper" else ""      # (what a ram's horns are to be made of)
	var nm := "mask_%s_%d%s%s%s%s" % [name, roundi(s * 1000.0), "_iron" if iron else "", "_bare" if bare else "", "_l%d" % lod if lod > 1 else "", stuff] + ("_ram." + curls if curls != "" else "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, o.get("far", 0.0))
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3.ZERO))
	(load("res://black_ninth/bn_orn.gd") as Script).call("cloth", p, material(m, name, iron, stuff), _thin(grid(name), lod))
	# (its back, seen in no niche, is a board: a head one can walk round has it closed)
	if not bare and curls != "":
		ram(p, "n.iron2" if iron else curls, "n.iron2" if iron else "n.gilt2")
	elif not bare:
		trim(p, name, iron)
	p.pop()
	return nm


static func _thin(rows: Array, by: int) -> Array:
	if by <= 1:
		return rows
	var out: Array = []
	var r := 0
	while r < rows.size():
		var row: PackedVector3Array = rows[r]
		var q := PackedVector3Array()
		var c := 0
		while c < row.size():
			q.append(row[c])
			c = c + by if c + by < row.size() or c == row.size() - 1 else row.size() - 1
		out.append(q)
		r = r + by if r + by < rows.size() or r == rows.size() - 1 else rows.size() - 1
	return out


## the Sleeper's horns as a ram has them (o.ram of mask()): out of the crown, back, down beside the cheek and forward again, their tips turned out and gilt; so many ridges,
## each cut under on the side of the tip. (Those trim() gives him are rings: over a door they are horns, but from the front, in a room of his own, they were a bear's ears)
const RAM := [[0.34, 0.84, 0.34], [0.62, 1.20, 0.30], [0.98, 1.35, 0.20], [1.34, 1.22, 0.12], [1.56, 0.84, 0.12], [1.55, 0.38, 0.22], [1.33, 0.05, 0.40], [1.05, 0.06, 0.60], [0.95, 0.34, 0.76], [1.12, 0.60, 0.88], [1.40, 0.62, 0.98], [1.68, 0.46, 1.06]]
static func ram(p: Kit, key: String, gilt: String) -> void:
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for q: Array in RAM:
			pts.append(Vector3(s * float(q[0]), q[1], q[2]))
		var c := Curve3D.new()
		for j in pts.size():
			var t := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]) * 0.18
			c.add_point(pts[j], -t, t)
		var L := c.get_baked_length()
		var e := Vector3.BACK
		var rows: Array = []
		var bands: Array = []      # (the same, a finger further out: for what is put round it)
		var n := 26 * 6
		for j in n + 1:
			var u := float(j) / n
			var a := c.sample_baked(L * u, true)
			var d := (c.sample_baked(minf(L, L * u + 0.03), true) - c.sample_baked(maxf(0.0, L * u - 0.03), true)).normalized()
			e = (e - d * e.dot(d)).normalized()
			var f := d.cross(e)
			var r := lerpf(0.245, 0.030, pow(u, 0.88))
			var ridge := 1.0 + 0.16 * (1.0 - 0.7 * u) * pow(fposmod(u * 26.0, 1.0), 1.6)
			var row := PackedVector3Array()
			var band := PackedVector3Array()
			for i in 13:
				var h := TAU * (i % 12) / 12.0
				var o := e * cos(h) + f * sin(h) * 0.86
				row.append(a + o * (r * ridge if j < n else 0.003))
				band.append(a + o * (r * 1.17 + 0.012))
			rows.append(row)
			bands.append(band)
		var cut := n - 24
		p.sheet(key, rows.slice(0, cut + 1), true)
		p.sheet(gilt, rows.slice(cut), true)
		for q: Array in [[17, 22], [25, 27], [cut - 2, cut + 1]]:      # two hoops where it leaves the head, and one that the tip is set in
			p.sheet(gilt, [rows[q[0]], bands[q[0]]], true)
			p.sheet(gilt, bands.slice(q[0], int(q[1]) + 1), true)
			p.sheet(gilt, [bands[q[1]], rows[q[1]]], true)


static func trim(p: Kit, name: String, iron: bool) -> void:
	var bone := "n.iron2" if iron else "n.tooth"
	var gilt := "n.iron2" if iron else "n.gilt2"
	var black := "n.iron2" if iron else "n.lac2"
	match name:
		"unblinking":
			for s: float in [-1.0, 1.0]:
				horn(p, bone, [Vector3(s * 0.50, 0.92, 0.42), Vector3(s * 0.74, 1.28, 0.58), Vector3(s * 0.80, 1.78, 0.52), Vector3(s * 0.56, 2.28, 0.34)], 0.155, 0.012, {"rings": 7.0})
				_ring(p, gilt, Vector3(s * 0.52, 0.96, 0.43), Vector3(s * 0.5, 0.9, 0.35), 0.165, 0.030)
				_ring(p, gilt, Vector3(s * 0.785, 1.50, 0.57), Vector3(s * 0.1, 1.0, -0.1), 0.118, 0.018)
		"reader":
			mane(p, "c.fur" if not iron else black, [Vector3(-0.72, 0.60, 0.30), Vector3(-0.62, 1.02, 0.34), Vector3(0, 1.22, 0.42), Vector3(0.62, 1.02, 0.34), Vector3(0.72, 0.60, 0.30)], [Vector3(-1, 0.1, 0.1), Vector3(-0.7, 0.9, 0.1), Vector3(0, 1, 0.3), Vector3(0.7, 0.9, 0.1), Vector3(1, 0.1, 0.1)], 26, 0.72, 0.050, 3)
			for j in 9:      # slips of what it read, tied to its chin
				var x := (j - 4) * 0.085
				var l := 0.55 + 0.22 * sin(j * 2.3)
				p.push(p.at(Vector3(x, -1.02 + absf(x) * 0.5, 0.52 - absf(x) * 0.5), x * 1.2))
				p.panel("page.b" if not iron else black, Vector3(-0.036, -l, 0.03), Vector3(0.036, -l, 0.03), Vector3(0.036, 0, 0), Vector3(-0.036, 0, 0), Vector3.BACK)
				p.panel("page.b" if not iron else black, Vector3(0.036, -l, 0.029), Vector3(-0.036, -l, 0.029), Vector3(-0.036, 0, -0.001), Vector3(0.036, 0, -0.001), Vector3.FORWARD)
				p.pop()
		"creditor":      # a balance for horns
			horn(p, gilt, [Vector3(-1.10, 1.34, 0.40), Vector3(-0.60, 1.50, 0.44), Vector3(0, 1.38, 0.46), Vector3(0.60, 1.50, 0.44), Vector3(1.10, 1.34, 0.40)], 0.050, 0.050, {"n": 30, "caps": true, "seg": 8})
			horn(p, gilt, [Vector3(0, 1.05, 0.44), Vector3(0, 1.38, 0.46), Vector3(0, 1.72, 0.44)], 0.09, 0.02, {"n": 10})
			for s: float in [-1.0, 1.0]:
				var q := Vector3(s * 1.10, 1.34, 0.40)
				p.ball(gilt, q, 0.075, 10)
				for a in 3:
					var an := TAU * a / 3.0
					p.tube(gilt, PackedVector3Array([q, q + Vector3(cos(an) * 0.20, -0.62, sin(an) * 0.20)]), 0.008, 4)
				p.push(p.at(q + Vector3(0, -0.72, 0)))
				p.lathe(gilt, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 0.012), Vector2(0.20, 0.06), Vector2(0.235, 0.105), Vector2(0.235, 0.105), Vector2(0.215, 0.105), Vector2(0.18, 0.065), Vector2(0.0, 0.025)]), 18)
				if s > 0.0:
					for c in 5:
						p.lathe_at(gilt, Vector2(cos(c * 1.9) * 0.08, sin(c * 1.9) * 0.08), PackedVector2Array([Vector2(0.055, 0.04 + 0.018 * c), Vector2(0.055, 0.056 + 0.018 * c), Vector2(0.0, 0.058 + 0.018 * c)]), 10)
				p.pop()
			for s: float in [-1.0, 1.0]:
				_ear(p, "m.creditor" if not iron else black, s, Vector3(s * 0.98, 0.10, 0.10), 0.36, 0.0)
		"host":
			horn(p, "l.crimson" if not iron else black, [Vector3(0, -0.92, 0.80), Vector3(0, -1.12, 1.10), Vector3(0, -1.52, 1.22), Vector3(0, -1.90, 1.36), Vector3(0, -2.02, 1.66)], 0.150, 0.090, {"n": 24, "seg": 12, "pow": 0.6})
			p.push(p.at(Vector3(0, -2.06, 1.84)))      # ... and the ladle it ends in, with something in it
			p.lathe(gilt, PackedVector2Array([Vector2(0.0, -0.14), Vector2(0.15, -0.115), Vector2(0.25, -0.02), Vector2(0.275, 0.09), Vector2(0.275, 0.09), Vector2(0.255, 0.09), Vector2(0.23, -0.01), Vector2(0.13, -0.09), Vector2(0.0, -0.11)]), 20)
			p.lathe("t.green" if not iron else black, PackedVector2Array([Vector2(0.245, 0.045), Vector2(0.0, 0.05)]), 16)
			p.pop()
			for s: float in [-1.0, 1.0]:
				_ear(p, "m.host" if not iron else black, s, Vector3(s * 0.96, 0.16, 0.12), 0.62, 0.5)
				_ring(p, gilt, Vector3(s * 1.18, -0.42, 0.14), Vector3(0.2, 0, 1), 0.13, 0.020)
				horn(p, bone, [Vector3(s * 0.42, -0.84, 0.52), Vector3(s * 0.60, -0.62, 0.94), Vector3(s * 0.66, -0.24, 0.98)], 0.078, 0.008, {"n": 12, "seg": 8})
			mane(p, "c.green" if not iron else black, [Vector3(-0.62, 0.92, 0.32), Vector3(0, 1.20, 0.40), Vector3(0.62, 0.92, 0.32)], [Vector3(-0.8, 0.8, 0.2), Vector3(0, 1, 0.4), Vector3(0.8, 0.8, 0.2)], 15, 0.55, 0.052, 8)
		"flatterer":
			horn(p, bone, [Vector3(0.48, 0.94, 0.40), Vector3(0.78, 1.26, 0.50), Vector3(0.78, 1.70, 0.36), Vector3(0.54, 1.96, 0.16)], 0.12, 0.010, {"rings": 6.0})
			# the calm side has had its hair done
			for j in 11:
				var a := j / 10.0
				horn(p, "n.lac2" if not iron else black, [Vector3(0.10 - 0.02 * j, 1.18 - 0.012 * j * j * 0.5, 0.52 - 0.02 * j), Vector3(-0.42 - 0.03 * j, 1.20 - 0.055 * j, 0.46 - 0.034 * j), Vector3(-0.90 - 0.012 * j, 0.60 - 0.05 * j, 0.10 - 0.02 * j), Vector3(-0.92, -0.30 - 0.04 * j, 0.0)], 0.066, 0.040, {"n": 14, "seg": 6})
			horn(p, gilt, [Vector3(-1.35, 1.02, 0.52), Vector3(-0.62, 1.10, 0.52), Vector3(-0.1, 1.42, 0.50)], 0.022, 0.012, {"n": 8, "seg": 6})
			p.ball("l.turquoise" if not iron else black, Vector3(-1.35, 1.02, 0.52), 0.080, 10)
		"sleeper":
			for s: float in [-1.0, 1.0]:      # a ram's
				var pts: Array = []
				for j in 15:
					var a := 2.75 - j * 0.50
					var r := 0.50 - 0.022 * j
					pts.append(Vector3(s * (0.94 + cos(a) * r * 0.90), 0.66 + sin(a) * r, 0.16 + 0.028 * j))
				horn(p, black, pts, 0.165, 0.020, {"rings": 15.0, "n": 56, "pow": 1.0})
				p.ball(gilt, pts[14], 0.045, 8)
		"master":
			var h := [Vector3(-0.50, 0.92, 0.42), Vector3(-0.78, 1.24, 0.62), Vector3(-0.98, 1.74, 0.62), Vector3(-0.84, 2.26, 0.36)]
			horn(p, bone, h, 0.185, 0.012, {"rings": 8.0})
			horn(p, bone, [Vector3(0.50, 0.92, 0.42), Vector3(0.68, 1.12, 0.54), Vector3(0.78, 1.32, 0.60)], 0.185, 0.145, {"rings": 3.0, "n": 12})
			p.lathe_z(gilt, Vector3(0, 0, 0), 0.0001, 0.0001, 3)
			_stump(p, gilt, Vector3(0.78, 1.32, 0.60), Vector3(0.5, 0.95, 0.25).normalized(), 0.146)
			for s: float in [-1.0, 1.0]:
				_ring(p, gilt, Vector3(s * 0.52, 0.95, 0.44), Vector3(s * 0.5, 0.7, 0.45), 0.195, 0.034)
				horn(p, bone, [Vector3(s * 0.40, -0.36, 0.66), Vector3(s * 0.46, -0.62, 0.99), Vector3(s * 0.46, -0.92, 0.98)], 0.070, 0.006, {"n": 12, "seg": 8})
				horn(p, bone, [Vector3(s * 0.48, -0.90, 0.50), Vector3(s * 0.68, -0.72, 0.88), Vector3(s * 0.74, -0.26, 0.96)], 0.084, 0.006, {"n": 14, "seg": 8})
			mane(p, "c.fur" if not iron else black, [Vector3(-0.92, 0.0, 0.05), Vector3(-0.84, 0.62, 0.22), Vector3(-0.30, 1.14, 0.38), Vector3(0.30, 1.14, 0.38), Vector3(0.84, 0.62, 0.22), Vector3(0.92, 0.0, 0.05)], [Vector3(-1, -0.2, 0), Vector3(-1, 0.5, 0.1), Vector3(-0.3, 1, 0.2), Vector3(0.3, 1, 0.2), Vector3(1, 0.5, 0.1), Vector3(1, -0.2, 0)], 46, 1.05, 0.062, 5)
		"nurse":
			for s: float in [-1.0, 1.0]:
				var c := Vector3(s * 0.58, 0.86, 0.34)
				var tip := Vector3(s * 0.84, 1.86, 0.30)
				var rows: Array = []
				var rin: Array = []
				for j in 9:
					var t := j / 8.0
					var w := 0.30 * pow(1.0 - t, 0.75) + 0.006
					var mid := c.lerp(tip, t) + Vector3(-s * 0.10 * sin(t * PI), 0, 0.02 * sin(t * PI))
					var r1 := PackedVector3Array()
					var r2 := PackedVector3Array()
					for q in 9:
						var a := (q / 8.0 - 0.5) * PI
						r1.append(mid + Vector3(sin(a) * w, 0, -cos(a) * w * 0.42))
						r2.append(mid + Vector3(sin(a) * w * 0.86, -0.02, -cos(a) * w * 0.26 + 0.004))
					rows.append(r1)
					rin.append(r2)
				p.sheet("m.nurse.e" if false else ("n.white" if not iron else black), rows, false, 1.0, true)
				p.sheet("l.crimson" if not iron else black, rin, false, 1.0, true)
			horn(p, "l.crimson" if not iron else black, [Vector3(-0.74, 0.10, -0.10), Vector3(-0.70, -0.75, 0.22), Vector3(0, -1.38, 0.62), Vector3(0.70, -0.75, 0.22), Vector3(0.74, 0.10, -0.10)], 0.030, 0.030, {"n": 26, "seg": 6})
			p.push(p.at(Vector3(0, -1.52, 0.66)))
			p.lathe(gilt, PackedVector2Array([Vector2(0.0, -0.13), Vector2(0.09, -0.12), Vector2(0.13, -0.03), Vector2(0.11, 0.07), Vector2(0.04, 0.12), Vector2(0.0, 0.13)]), 14)
			p.pop()
		"abbot":
			for s: float in [-1.0, 1.0]:
				horn(p, black, [Vector3(s * 0.40, 0.98, 0.46), Vector3(s * 0.50, 1.22, 0.62), Vector3(s * 0.46, 1.50, 0.66)], 0.105, 0.010, {"n": 14, "rings": 3.0})
				_ring(p, gilt, Vector3(s * 0.405, 1.00, 0.47), Vector3(s * 0.3, 0.8, 0.5), 0.110, 0.016)
		"mouth":
			for s: float in [-1.0, 1.0]:
				horn(p, gilt, [Vector3(s * 0.40, 0.94, 0.44), Vector3(s * 0.62, 1.20, 0.62), Vector3(s * 0.66, 1.52, 0.60), Vector3(s * 0.52, 1.78, 0.44)], 0.150, 0.012, {"rings": 6.0, "n": 30, "seg": 14})
				horn(p, bone, [Vector3(s * 0.58, -0.22, 0.56), Vector3(s * 0.70, -0.42, 0.90), Vector3(s * 0.70, -0.74, 0.92)], 0.072, 0.006, {"n": 12, "seg": 9})
				_ear(p, "m.mouth" if not iron else black, s, Vector3(s * 0.99, 0.20, 0.06), 0.50, 0.4)


static func _stump(p: Kit, key: String, c: Vector3, axis: Vector3, r: float) -> void:
	var u := axis.cross(Vector3.FORWARD).normalized()
	p.push(Transform3D(Basis(u, axis, u.cross(axis)), c))
	p.lathe(key, PackedVector2Array([Vector2(r * 1.05, -0.02), Vector2(r * 1.05, 0.0), Vector2(r * 0.8, 0.05), Vector2(r * 0.45, 0.015), Vector2(0.0, 0.06)]), 12)
	p.pop()


## an ear, pointed as one likes, on the side s
static func _ear(p: Kit, key: String, s: float, c: Vector3, h: float, point: float) -> void:
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		var y := (t - 0.42) * h * (1.0 + point * 0.8 * t)
		var w := 0.36 * h * sqrt(maxf(0.0, sin(PI * pow(t, 0.72)))) * (1.0 - point * 0.45 * t) + 0.01
		var lean := s * (0.10 + point * 0.42 * t * t) * h
		var row := PackedVector3Array()
		for q in 9:
			var u := q / 8.0
			var dish := 0.16 * h * sin(u * PI) - 0.05 * h * sin(u * PI * 3.0)
			row.append(c + Vector3(lean + s * w * u * 1.25, y, -w * 0.45 * u - dish * 0.5 + 0.03))
		rows.append(row)
	p.sheet("l.gold" if key == "m.creditor" else ("l.green" if key == "m.host" else ("n.white" if key == "m.mouth" else key)), rows, false, 1.0, true)


## the turntable's: all of them in a row
static func board(k: Kit, a := 0, b := 5, iron := false) -> void:
	var m: RefCounted = Engine.get_meta("bn_mats") if Engine.has_meta("bn_mats") else null
	var all := NINE + ["mouth", "abbot"]
	for j in range(a, mini(b, all.size())):
		k.put(mask(k, m, all[j], 0.45, {"iron": iron}), k.at(Vector3((j - a) * 1.55, 1.6, 0)))
