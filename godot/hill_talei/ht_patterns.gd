extends RefCounted
## Procedural pre-Indo-European & Megalithic linear ornament textures for Hill Talei stone buildings and Ancient Megaliths.
## Generates crisp tileable textures using tight bounding-box AA stamps in pure GDScript (<50 ms, statically cached).

const SZ := 512
static var _cache := {}


static func wall_tracery_tex() -> ImageTexture:
	if _cache.has("wall_tracery"):
		return _cache["wall_tracery"]
	var buf := PackedFloat32Array()
	buf.resize(SZ * SZ)
	# Vertical circuit rails (tile cleanly on x & y)
	for x0: float in [28.0, 44.0, 256.0, 468.0, 484.0]:
		_seg_wrap(buf, SZ, SZ, x0, 0.0, x0, float(SZ), 5.2, 1.0)
	# Horizontal tie-bands & stepped key frets
	_seg_wrap(buf, SZ, SZ, 0.0, 28.0, float(SZ), 28.0, 5.0, 1.0)
	_seg_wrap(buf, SZ, SZ, 0.0, 256.0, 110.0, 256.0, 5.0, 1.0)
	_seg_wrap(buf, SZ, SZ, 402.0, 256.0, float(SZ), 256.0, 5.0, 1.0)
	_stepped_circuit(buf, SZ, SZ, 44.0, 128.0, 138.0, 128.0, 4.8, 1.0)
	_stepped_circuit(buf, SZ, SZ, 374.0, 128.0, 468.0, 128.0, 4.8, 1.0)
	_stepped_circuit(buf, SZ, SZ, 44.0, 392.0, 124.0, 392.0, 4.8, 1.0)
	_stepped_circuit(buf, SZ, SZ, 388.0, 392.0, 468.0, 392.0, 4.8, 1.0)
	# Vertical stepped circuit links between registers
	_stepped_circuit(buf, SZ, SZ, 152.0, 28.0, 152.0, 92.0, 4.4, 0.95)
	_stepped_circuit(buf, SZ, SZ, 360.0, 28.0, 360.0, 92.0, 4.4, 0.95)
	_stepped_circuit(buf, SZ, SZ, 256.0, 180.0, 256.0, 315.0, 4.6, 0.98)
	# Pre-Indo-European & Hylian double/triple spirals + sun rings
	_spiral(buf, SZ, SZ, 152.0, 148.0, 56.0, 2.5, 5.2, 1.0, 1.0)
	_spiral(buf, SZ, SZ, 360.0, 148.0, 56.0, 2.5, 5.2, -1.0, 1.0)
	_spiral(buf, SZ, SZ, 136.0, 382.0, 52.0, 2.4, 5.0, -1.0, 1.0)
	_spiral(buf, SZ, SZ, 376.0, 382.0, 52.0, 2.4, 5.0, 1.0, 1.0)
	# Central diamond & concentric sun-disc
	_ring(buf, SZ, SZ, 256.0, 256.0, 52.0, 5.4, 1.0)
	_ring(buf, SZ, SZ, 256.0, 256.0, 32.0, 4.6, 1.0)
	_disc(buf, SZ, SZ, 256.0, 256.0, 11.5, 1.0)
	for k in range(8):
		var a := TAU * float(k) / 8.0
		_seg_wrap(buf, SZ, SZ, 256.0 + cos(a) * 54.0, 256.0 + sin(a) * 54.0, 256.0 + cos(a) * 78.0, 256.0 + sin(a) * 78.0, 4.4, 1.0)
	# Diamond frame around central sun
	_seg_wrap(buf, SZ, SZ, 256.0, 156.0, 344.0, 256.0, 4.6, 0.95)
	_seg_wrap(buf, SZ, SZ, 344.0, 256.0, 256.0, 356.0, 4.6, 0.95)
	_seg_wrap(buf, SZ, SZ, 256.0, 356.0, 168.0, 256.0, 4.6, 0.95)
	_seg_wrap(buf, SZ, SZ, 168.0, 256.0, 256.0, 156.0, 4.6, 0.95)
	# Small terminal circles
	for p: Array in [[92.0, 88.0], [420.0, 88.0], [92.0, 444.0], [420.0, 444.0], [256.0, 82.0], [256.0, 442.0]]:
		_ring(buf, SZ, SZ, float(p[0]), float(p[1]), 14.0, 4.0, 1.0)
		_disc(buf, SZ, SZ, float(p[0]), float(p[1]), 5.5, 1.0)

	var bytes := PackedByteArray()
	bytes.resize(SZ * SZ * 4)
	for i in range(SZ * SZ):
		var v := clampi(int(round(clampf(buf[i], 0.0, 1.0) * 255.0)), 0, 255)
		var off := i * 4
		bytes[off] = v
		bytes[off + 1] = v
		bytes[off + 2] = v
		bytes[off + 3] = 255
	var img := Image.create_from_data(SZ, SZ, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["wall_tracery"] = tex
	return tex


static func frieze_band_tex(fg: Color, stone_bg := Color(0.28, 0.25, 0.22)) -> ImageTexture:
	var key := "frieze_%s_%s" % [fg.to_html(false), stone_bg.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var w := 512
	var h := 128
	var buf := PackedFloat32Array()
	buf.resize(w * h)
	# Top and bottom crisp double borders
	for y0: float in [10.0, 20.0, 108.0, 118.0]:
		_seg_wrap(buf, w, h, 0.0, y0, float(w), y0, 3.0, 1.0)
	# Repeating interlocking S-spirals and key frets (4 bays of 128 px)
	for b in range(4):
		var bx := float(b) * 128.0
		_spiral(buf, w, h, bx + 38.0, 64.0, 26.0, 2.1, 3.1, 1.0, 1.0)
		_spiral(buf, w, h, bx + 90.0, 64.0, 26.0, 2.1, 3.1, -1.0, 1.0)
		_seg_wrap(buf, w, h, bx + 38.0, 38.0, bx + 90.0, 90.0, 2.8, 0.95)
		_ring(buf, w, h, bx + 64.0, 28.0, 6.0, 2.4, 0.9)
		_ring(buf, w, h, bx + 64.0, 100.0, 6.0, 2.4, 0.9)
		_seg_wrap(buf, w, h, bx + 128.0, 22.0, bx + 128.0, 106.0, 2.6, 0.85)
	var bytes := PackedByteArray()
	bytes.resize(w * h * 4)
	for y in range(h):
		for x in range(w):
			var idx := y * w + x
			var m := clampf(buf[idx], 0.0, 1.0)
			# Subtle stone grain modulation on background so the painted band belongs to the masonry
			var n := float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var bg := Color(
				stone_bg.r * (0.86 + 0.24 * n),
				stone_bg.g * (0.86 + 0.24 * n),
				stone_bg.b * (0.86 + 0.24 * n)
			)
			var col := bg.lerp(fg, m * 0.92)
			var off := idx * 4
			bytes[off] = clampi(int(col.r * 255.0), 0, 255)
			bytes[off + 1] = clampi(int(col.g * 255.0), 0, 255)
			bytes[off + 2] = clampi(int(col.b * 255.0), 0, 255)
			bytes[off + 3] = 255
	var img := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Ancient Megalith relief + trace texture:
##   R = bronze/verdigris metal inlay relief (spirals, circuit ribs, fluted channels)
##   G = recessed central glowing trace channels & nodes
static func megalith_inlay_tex() -> ImageTexture:
	if _cache.has("megalith_inlay"):
		return _cache["megalith_inlay"]
	var rbuf := PackedFloat32Array()
	var gbuf := PackedFloat32Array()
	rbuf.resize(SZ * SZ)
	gbuf.resize(SZ * SZ)
	# Heavy structural metal ribs (vertical & stepped horizontal circuit channels)
	for x0: float in [24.0, 48.0, 240.0, 272.0, 464.0, 488.0]:
		_seg_wrap(rbuf, SZ, SZ, x0, 0.0, x0, float(SZ), 5.2, 1.0)
	_seg_wrap(gbuf, SZ, SZ, 36.0, 0.0, 36.0, float(SZ), 1.8, 1.0)
	_seg_wrap(gbuf, SZ, SZ, 256.0, 0.0, 256.0, float(SZ), 2.0, 1.0)
	_seg_wrap(gbuf, SZ, SZ, 476.0, 0.0, 476.0, float(SZ), 1.8, 1.0)
	# Stepped horizontal bronze bars + glow filaments
	for y0: float in [36.0, 256.0, 468.0]:
		_seg_wrap(rbuf, SZ, SZ, 0.0, y0, float(SZ), y0, 4.8, 0.95)
		_seg_wrap(gbuf, SZ, SZ, 48.0, y0, 464.0, y0, 1.7, 0.9)
	# Interlocking carved spirals (bronze relief) + glowing core nodes/traces
	var spirals := [
		[144.0, 144.0, 68.0, 2.8, 1.0],
		[368.0, 144.0, 68.0, 2.8, -1.0],
		[144.0, 368.0, 68.0, 2.8, -1.0],
		[368.0, 368.0, 68.0, 2.8, 1.0],
	]
	for sp: Array in spirals:
		var sx: float = sp[0]
		var sy: float = sp[1]
		var sr: float = sp[2]
		var turns: float = sp[3]
		var sgn: float = sp[4]
		_spiral(rbuf, SZ, SZ, sx, sy, sr, turns, 5.4, sgn, 1.0)
		_spiral(gbuf, SZ, SZ, sx, sy, sr * 0.72, 1.8, 1.8, sgn, 0.85)
		_ring(rbuf, SZ, SZ, sx, sy, sr + 10.0, 3.6, 0.9)
		_disc(gbuf, SZ, SZ, sx, sy, 6.0, 1.0)
	# Fine diagonal Zonai/circuit spurs into corners & nodes
	for link: Array in [[48.0, 144.0, 76.0, 144.0], [212.0, 144.0, 256.0, 188.0], [300.0, 144.0, 256.0, 188.0],
			[464.0, 368.0, 436.0, 368.0], [212.0, 368.0, 256.0, 324.0], [300.0, 368.0, 256.0, 324.0]]:
		_seg_wrap(rbuf, SZ, SZ, link[0], link[1], link[2], link[3], 4.5, 0.95)
		_seg_wrap(gbuf, SZ, SZ, link[0], link[1], link[2], link[3], 1.7, 0.9)
	_disc(gbuf, SZ, SZ, 256.0, 188.0, 5.5, 1.0)
	_disc(gbuf, SZ, SZ, 256.0, 324.0, 5.5, 1.0)

	var bytes := PackedByteArray()
	bytes.resize(SZ * SZ * 4)
	for i in range(SZ * SZ):
		var rv := clampi(int(round(clampf(rbuf[i], 0.0, 1.0) * 255.0)), 0, 255)
		var gv := clampi(int(round(clampf(gbuf[i], 0.0, 1.0) * 255.0)), 0, 255)
		var off := i * 4
		bytes[off] = rv
		bytes[off + 1] = gv
		bytes[off + 2] = rv
		bytes[off + 3] = 255
	var img := Image.create_from_data(SZ, SZ, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["megalith_inlay"] = tex
	return tex


static func _seg_wrap(buf: PackedFloat32Array, w: int, h: int, x0: float, y0: float, x1: float, y1: float, rad: float, val: float) -> void:
	var pad := int(ceil(rad)) + 2
	var minx := int(floor(minf(x0, x1))) - pad
	var maxx := int(ceil(maxf(x0, x1))) + pad
	var miny := int(floor(minf(y0, y1))) - pad
	var maxy := int(ceil(maxf(y0, y1))) + pad
	var dx := x1 - x0
	var dy := y1 - y0
	var l2 := maxf(dx * dx + dy * dy, 1e-6)
	var ir := 1.0 / maxf(1.2, rad * 0.45)
	for y in range(miny, maxy + 1):
		var wy := posmod(y, h)
		var fy := float(y)
		for x in range(minx, maxx + 1):
			var fx := float(x)
			var t := clampf(((fx - x0) * dx + (fy - y0) * dy) / l2, 0.0, 1.0)
			var d := hypot(fx - (x0 + dx * t), fy - (y0 + dy * t))
			if d < rad + 1.2:
				var a := clampf((rad + 0.6 - d) * ir, 0.0, 1.0) * val
				var idx := wy * w + posmod(x, w)
				if a > buf[idx]:
					buf[idx] = a


static func _ring(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, radius: float, stroke: float, val: float) -> void:
	var pad := int(ceil(radius + stroke)) + 2
	for y in range(int(cy) - pad, int(cy) + pad + 1):
		var wy := posmod(y, h)
		var dy := float(y) - cy
		for x in range(int(cx) - pad, int(cx) + pad + 1):
			var d := absf(hypot(float(x) - cx, dy) - radius)
			if d < stroke + 1.0:
				var a := clampf(stroke + 0.5 - d, 0.0, 1.0) * val
				var idx := wy * w + posmod(x, w)
				if a > buf[idx]:
					buf[idx] = a


static func _disc(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, radius: float, val: float) -> void:
	var pad := int(ceil(radius)) + 2
	for y in range(int(cy) - pad, int(cy) + pad + 1):
		var wy := posmod(y, h)
		var dy := float(y) - cy
		for x in range(int(cx) - pad, int(cx) + pad + 1):
			var d := hypot(float(x) - cx, dy)
			if d < radius + 1.0:
				var a := clampf(radius + 0.5 - d, 0.0, 1.0) * val
				var idx := wy * w + posmod(x, w)
				if a > buf[idx]:
					buf[idx] = a


static func _spiral(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, max_r: float, turns: float, stroke: float, dir: float, val: float) -> void:
	var steps := 54
	var px := cx
	var py := cy
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var a := t * turns * TAU * dir
		var r := t * max_r
		var nx := cx + cos(a) * r
		var ny := cy + sin(a) * r
		_seg_wrap(buf, w, h, px, py, nx, ny, stroke, val)
		px = nx
		py = ny


static func _stepped_circuit(buf: PackedFloat32Array, w: int, h: int, x0: float, y0: float, x1: float, y1: float, stroke: float, val: float) -> void:
	var mx := (x0 + x1) * 0.5
	var my := (y0 + y1) * 0.5
	var j := 18.0
	if absf(x1 - x0) >= absf(y1 - y0):
		_seg_wrap(buf, w, h, x0, y0, mx - j * 0.5, y0, stroke, val)
		_seg_wrap(buf, w, h, mx - j * 0.5, y0, mx + j * 0.5, y0 + j, stroke, val)
		_seg_wrap(buf, w, h, mx + j * 0.5, y0 + j, x1, y0 + j, stroke, val)
	else:
		_seg_wrap(buf, w, h, x0, y0, x0, my - j * 0.5, stroke, val)
		_seg_wrap(buf, w, h, x0, my - j * 0.5, x0 + j, my + j * 0.5, stroke, val)
		_seg_wrap(buf, w, h, x0 + j, my + j * 0.5, x0 + j, y1, stroke, val)


static func hypot(x: float, y: float) -> float:
	return sqrt(x * x + y * y)
