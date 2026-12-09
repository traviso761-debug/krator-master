extends RefCounted
## The megaliths' inlay patterns, one layer each of a texture array, and the code that tells kmegalith.gdshader which
## pattern, size, layout and metal a megalith wears. R of a layer is the metal inlay, G the channels that can glow.

const HtPatterns := preload("res://hill_talei/ht_patterns.gd")
const KRandI := preload("res://tests/rand/krand.gd")

const NAMES := ["spirals", "rings", "fret", "traces", "chevrons", "tallies", "lozenges", "bare"]
const SIZES := [1.0, 0.65, 1.6]
const LAYOUTS := ["full", "registers", "panels"]
const TONES := ["bronze", "copper", "pewter"]
const SZ := 512

static var _array: Texture2DArray = null


## the number kmega_solids.emit carries in UV.y; a record's inlay, inlay_size, inlay_layout and inlay_tone override the roll
static func code_of(dna: Dictionary, rec: Dictionary = {}) -> int:
	var pattern := _pick(NAMES, rec.get("inlay"), int(dna.get("inlay", 0)))
	var size := int(dna.get("inlay_size", 0))
	if rec.has("inlay_size"):
		for i in range(SIZES.size()):
			if absf(float(rec["inlay_size"]) - float(SIZES[i])) < absf(float(rec["inlay_size"]) - float(SIZES[size])):
				size = i
	var layout := _pick(LAYOUTS, rec.get("inlay_layout"), int(dna.get("inlay_layout", 0)))
	var tone := _pick(TONES, rec.get("inlay_tone"), int(dna.get("inlay_tone", 0)))
	return pattern + 8 * size + 24 * layout + 72 * tone


static func _pick(names: Array, asked: Variant, rolled: int) -> int:
	var i := names.find(str(asked)) if asked != null else -1
	return i if i >= 0 else rolled


static func textures() -> Texture2DArray:
	if _array != null:
		return _array
	var images: Array[Image] = [HtPatterns.megalith_inlay_image()]
	for k in range(1, NAMES.size()):
		var r := PackedFloat32Array()
		var g := PackedFloat32Array()
		r.resize(SZ * SZ)
		g.resize(SZ * SZ)
		match str(NAMES[k]):
			"rings":
				_rings(r, g)
			"fret":
				_fret(r, g)
			"traces":
				_traces(r, g)
			"chevrons":
				_chevrons(r, g)
			"tallies":
				_tallies(r, g)
			"lozenges":
				_lozenges(r, g)
			"bare":
				_bare(r, g)
		images.append(_image(r, g))
	_array = Texture2DArray.new()
	_array.create_from_images(images)
	return _array


static func _image(r: PackedFloat32Array, g: PackedFloat32Array) -> Image:
	var bytes := PackedByteArray()
	bytes.resize(SZ * SZ * 4)
	for i in range(SZ * SZ):
		var rv := clampi(int(round(clampf(r[i], 0.0, 1.0) * 255.0)), 0, 255)
		var off := i * 4
		bytes[off] = rv
		bytes[off + 1] = clampi(int(round(clampf(g[i], 0.0, 1.0) * 255.0)), 0, 255)
		bytes[off + 2] = rv
		bytes[off + 3] = 255
	var img := Image.create_from_data(SZ, SZ, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	return img


static func _line(buf: PackedFloat32Array, pts: Array, rad: float, val := 1.0) -> void:
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		HtPatterns._seg_wrap(buf, SZ, SZ, a.x, a.y, b.x, b.y, rad, val)


# target circles, large and small by turns, joined by bars
static func _rings(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for c: Vector2 in [Vector2(128, 128), Vector2(384, 384)]:
		for ring: Array in [[108.0, 7.0], [76.0, 5.0], [44.0, 4.0]]:
			HtPatterns._ring(r, SZ, SZ, c.x, c.y, ring[0], ring[1], 1.0)
		HtPatterns._ring(g, SZ, SZ, c.x, c.y, 108.0, 3.2, 1.0)
		HtPatterns._ring(g, SZ, SZ, c.x, c.y, 60.0, 3.2, 1.0)
		HtPatterns._disc(r, SZ, SZ, c.x, c.y, 17.0, 1.0)
		HtPatterns._disc(g, SZ, SZ, c.x, c.y, 8.0, 1.0)
	for c: Vector2 in [Vector2(384, 128), Vector2(128, 384)]:
		HtPatterns._ring(r, SZ, SZ, c.x, c.y, 54.0, 6.0, 1.0)
		HtPatterns._ring(g, SZ, SZ, c.x, c.y, 30.0, 3.2, 1.0)
		HtPatterns._disc(r, SZ, SZ, c.x, c.y, 15.0, 1.0)
		_line(r, [Vector2(c.x - 148, c.y), Vector2(c.x - 54, c.y)], 4.0)
		_line(r, [Vector2(c.x + 54, c.y), Vector2(c.x + 148, c.y)], 4.0)
		_line(g, [Vector2(c.x - 148, c.y), Vector2(c.x - 54, c.y)], 2.8)


# square spirals in two running bands
static func _fret(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	var key := [Vector2(8, 60), Vector2(8, -60), Vector2(108, -60), Vector2(108, 36), Vector2(40, 36), Vector2(40, -26),
		Vector2(76, -26), Vector2(76, 8)]
	for row: Array in [[128.0, 0.0, 1.0], [384.0, 64.0, -1.0]]:
		for i in range(4):
			var pts: Array = []
			for p: Vector2 in key:
				pts.append(Vector2(float(row[1]) + 128.0 * i + p.x, float(row[0]) + p.y * float(row[2])))
			_line(r, pts, 6.5)
			if float(row[2]) > 0.0 or i % 2 == 0:
				_line(g, pts, 2.8)
	for y: float in [34.0, 222.0, 290.0, 478.0]:
		_line(r, [Vector2(0, y), Vector2(SZ, y)], 5.0)
	for y: float in [0.0, 256.0]:
		_line(g, [Vector2(0, y), Vector2(SZ, y)], 3.0)
		_line(r, [Vector2(0, y), Vector2(SZ, y)], 3.0, 0.7)


# runs of conduit between pads
static func _traces(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for i in range(24):
		var h := KRandI.hash_ints(7331, [i])
		var u := func(k: int) -> float: return KRandI.unit(KRandI.mix32(h + k * 97))
		var a := Vector2(float(i % 6) * 85.0 + 20.0 + 40.0 * float(u.call(1)), float(i / 6) * 128.0 + 20.0 + 80.0 * float(u.call(2)))
		a = (a / 24.0).round() * 24.0
		var b := a + Vector2(24.0 * (2 + int(float(u.call(3)) * 5.0)), 0.0)
		var c := b + Vector2(0.0, 24.0 * (1 + int(float(u.call(4)) * 4.0)) * (-1.0 if float(u.call(5)) < 0.5 else 1.0))
		var d := c + Vector2(24.0 * (1 + int(float(u.call(6)) * 3.0)), 0.0)
		var path := [a, b, c, d]
		_line(r, path, 4.2)
		if i % 2 == 0:
			_line(g, path, 2.6)
			HtPatterns._disc(g, SZ, SZ, d.x, d.y, 6.0, 1.0)
		HtPatterns._ring(r, SZ, SZ, d.x, d.y, 11.0, 4.0, 1.0)
		HtPatterns._disc(r, SZ, SZ, a.x, a.y, 8.0, 1.0)


# zigzags, some doubled, with studs in the hollows
static func _chevrons(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for row in range(4):
		var y := 64.0 + 128.0 * row
		var pts: Array = []
		for i in range(9):
			pts.append(Vector2(64.0 * i, y + (30.0 if i % 2 == 0 else -30.0)))
		_line(r, pts, 8.0)
		if row % 2 == 1:
			var low: Array = []
			for p: Vector2 in pts:
				low.append(p + Vector2(0.0, 26.0))
			_line(r, low, 3.0)
		if row % 2 == 0:
			_line(g, pts, 3.0)
		if row % 2 == 0:
			for i in range(4):
				HtPatterns._disc(r, SZ, SZ, 128.0 * i + 64.0, y + 34.0, 9.0, 1.0)
				HtPatterns._disc(g, SZ, SZ, 128.0 * i + 64.0, y + 34.0, 5.0, 1.0)


# knotted cords hung from a bar
static func _tallies(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for y: float in [20.0, 44.0]:
		_line(r, [Vector2(0, y), Vector2(SZ, y)], 5.0)
	for k in range(9):
		var x := 28.0 + 56.0 * k
		_line(r, [Vector2(x, 44), Vector2(x, 492)], 3.4)
		if k % 2 == 0:
			_line(g, [Vector2(x, 44), Vector2(x, 492)], 2.6)
		var y := 80.0
		var n := 0
		while y < 452.0:
			var h := KRandI.hash_ints(5113, [k, n])
			var knots := 1 + int(KRandI.unit(h) * 4.0)
			var wide := 11.0 + 9.0 * KRandI.unit(KRandI.mix32(h + 3))
			if KRandI.unit(KRandI.mix32(h + 9)) < 0.25:
				HtPatterns._disc(r, SZ, SZ, x, y, 11.0, 1.0)
			else:
				for j in range(knots):
					_line(r, [Vector2(x - wide, y + 13.0 * j), Vector2(x + wide, y + 13.0 * j)], 3.6)
			y += 13.0 * knots + 24.0 + 40.0 * KRandI.unit(KRandI.mix32(h + 5))
			n += 1


# diamonds within diamonds
static func _lozenges(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for c: Vector2 in [Vector2(128, 128), Vector2(384, 128), Vector2(128, 384), Vector2(384, 384)]:
		for ring: Array in [[126.0, 6.0], [84.0, 4.6], [42.0, 4.0]]:
			var s: float = ring[0]
			var pts := [c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0), c + Vector2(0, -s)]
			_line(r, pts, ring[1])
			if s == 84.0:
				_line(g, pts, 3.0)
		HtPatterns._disc(r, SZ, SZ, c.x, c.y, 12.0, 1.0)
		HtPatterns._disc(g, SZ, SZ, c.x, c.y, 7.0, 1.0)


# almost nothing: one notched channel, far apart
static func _bare(r: PackedFloat32Array, g: PackedFloat32Array) -> void:
	for y: float in [238.0, 274.0]:
		_line(r, [Vector2(0, y), Vector2(SZ, y)], 4.5)
	for i in range(4):
		var x := 64.0 + 128.0 * i
		_line(r, [Vector2(x, 238), Vector2(x, 274)], 5.0)
	_line(g, [Vector2(0, 256), Vector2(SZ, 256)], 4.0)
