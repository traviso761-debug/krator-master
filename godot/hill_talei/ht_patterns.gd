extends RefCounted
## Procedural pre-Indo-European & Megalithic linear ornament painter for Hill Talei whitewashed stone buildings and Megaliths.
## Generates crisp tileable textures and multi-variant asymmetric Mural Texture2DArrays in pure GDScript.

const KRand := preload("res://tests/rand/krand.gd")

const SZ := 512
static var _cache := {}


static func _seg_tapered(buf: PackedFloat32Array, w: int, h: int, x0: float, y0: float, x1: float, y1: float, r0: float, r1: float, val: float) -> void:
	var max_r := maxf(r0, r1)
	var pad := int(ceil(max_r)) + 2
	var minx := maxi(0, int(floor(minf(x0, x1))) - pad)
	var maxx := mini(w - 1, int(ceil(maxf(x0, x1))) + pad)
	var miny := maxi(0, int(floor(minf(y0, y1))) - pad)
	var maxy := mini(h - 1, int(ceil(maxf(y0, y1))) + pad)
	var dx := x1 - x0
	var dy := y1 - y0
	var l2 := maxf(dx * dx + dy * dy, 1e-6)
	for y in range(miny, maxy + 1):
		var fy := float(y)
		var row := y * w
		for x in range(minx, maxx + 1):
			var fx := float(x)
			var t := clampf(((fx - x0) * dx + (fy - y0) * dy) / l2, 0.0, 1.0)
			var rad := lerpf(r0, r1, t)
			var d := hypot(fx - (x0 + dx * t), fy - (y0 + dy * t))
			if d < rad + 1.2:
				var ir := 1.0 / maxf(1.1, rad * 0.42)
				var a := clampf((rad + 0.6 - d) * ir, 0.0, 1.0) * val
				var idx := row + x
				if a > buf[idx]:
					buf[idx] = a


static func _bezier_brush(buf: PackedFloat32Array, w: int, h: int, p0: Vector2, p1: Vector2, p2: Vector2, r_mid: float, r_end: float, val: float, steps := 26) -> void:
	var prev := p0
	var prev_r := r_end
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var it := 1.0 - t
		var pt := p0 * (it * it) + p1 * (2.0 * it * t) + p2 * (t * t)
		var rad := lerpf(r_end, r_mid, sin(t * PI))
		_seg_tapered(buf, w, h, prev.x, prev.y, pt.x, pt.y, prev_r, rad, val)
		prev = pt
		prev_r = rad


static func _spiral_brush(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, start_ang: float, max_r: float, turns: float, r_root: float, r_tip: float, dir: float, val: float) -> void:
	var steps := 44
	var px := cx
	var py := cy
	var pr := r_tip
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var a := start_ang + t * turns * TAU * dir
		var r := t * max_r
		var nx := cx + cos(a) * r
		var ny := cy + sin(a) * r
		var nr := lerpf(r_tip, r_root, t)
		_seg_tapered(buf, w, h, px, py, nx, ny, pr, nr, val)
		px = nx
		py = ny
		pr = nr


static func _arc_brush(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, radius: float, a0: float, a1: float, r_mid: float, val: float) -> void:
	var steps := 22
	var prev := Vector2(cx + cos(a0) * radius, cy + sin(a0) * radius)
	var prev_r := r_mid * 0.45
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var a := lerpf(a0, a1, t)
		var pt := Vector2(cx + cos(a) * radius, cy + sin(a) * radius)
		var rad := lerpf(r_mid * 0.45, r_mid, sin(t * PI))
		_seg_tapered(buf, w, h, prev.x, prev.y, pt.x, pt.y, prev_r, rad, val)
		prev = pt
		prev_r = rad


## Procedural Asymmetric Pattern Painter: composes a unique, strictly off-balance pre-IE / Hylian linear mural (~16% ink).
static func paint_mural_image(seed_val: int, sz := SZ) -> Image:
	var h := KRand.hash_ints(7129, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var margin := 28.0
	var buf := PackedFloat32Array()
	var halo := PackedFloat32Array()
	buf.resize(sz * sz)
	halo.resize(sz * sz)

	# Choose asymmetric backbone gesture (diagonal rise, tilted crest-arch, or off-axis S-sweep)
	var style := absi(KRand.mix32(h + 11)) % 3
	var flip_x := -1.0 if float(u.call(1)) > 0.5 else 1.0
	var flip_pt := func(p: Vector2) -> Vector2:
		return Vector2(fsz - p.x if flip_x < 0.0 else p.x, p.y)

	var p0: Vector2
	var p1: Vector2
	var p2: Vector2
	var p3: Vector2 = Vector2.ZERO
	var p4: Vector2 = Vector2.ZERO
	var has_second_ribbon: bool = float(u.call(2)) > 0.42
	if style == 0:
		# Rising diagonal sweep across lower-left toward upper-right quadrant
		p0 = flip_pt.call(Vector2(lerpf(42.0, 96.0, float(u.call(3))), lerpf(360.0, 440.0, float(u.call(4)))))
		p1 = flip_pt.call(Vector2(lerpf(180.0, 260.0, float(u.call(5))), lerpf(210.0, 310.0, float(u.call(6)))))
		p2 = flip_pt.call(Vector2(lerpf(350.0, 456.0, float(u.call(7))), lerpf(72.0, 165.0, float(u.call(8)))))
		p3 = flip_pt.call(Vector2(lerpf(62.0, 140.0, float(u.call(9))), lerpf(90.0, 160.0, float(u.call(10)))))
		p4 = flip_pt.call(Vector2(lerpf(210.0, 320.0, float(u.call(11))), lerpf(320.0, 420.0, float(u.call(12)))))
	elif style == 1:
		# Offset sweeping arch weighted toward one side of the bay
		p0 = flip_pt.call(Vector2(lerpf(48.0, 110.0, float(u.call(3))), lerpf(370.0, 448.0, float(u.call(4)))))
		p1 = flip_pt.call(Vector2(lerpf(130.0, 220.0, float(u.call(5))), lerpf(64.0, 140.0, float(u.call(6)))))
		p2 = flip_pt.call(Vector2(lerpf(370.0, 458.0, float(u.call(7))), lerpf(230.0, 340.0, float(u.call(8)))))
		p3 = flip_pt.call(Vector2(lerpf(240.0, 310.0, float(u.call(9))), lerpf(420.0, 458.0, float(u.call(10)))))
		p4 = flip_pt.call(Vector2(lerpf(380.0, 448.0, float(u.call(11))), lerpf(96.0, 175.0, float(u.call(12)))))
	else:
		# Graceful off-center horizontal wave with stepped spur
		p0 = flip_pt.call(Vector2(lerpf(38.0, 74.0, float(u.call(3))), lerpf(185.0, 295.0, float(u.call(4)))))
		p1 = flip_pt.call(Vector2(lerpf(220.0, 310.0, float(u.call(5))), lerpf(70.0, 160.0, float(u.call(6)))))
		p2 = flip_pt.call(Vector2(lerpf(410.0, 464.0, float(u.call(7))), lerpf(295.0, 395.0, float(u.call(8)))))
		p3 = flip_pt.call(Vector2(lerpf(80.0, 170.0, float(u.call(9))), lerpf(410.0, 455.0, float(u.call(10)))))
		p4 = flip_pt.call(Vector2(lerpf(260.0, 360.0, float(u.call(11))), lerpf(190.0, 260.0, float(u.call(12)))))

	# Pre-roll 3..4 uneven organic spirals & off-center accent parameters
	var sp_count := 3 + (absi(KRand.mix32(h + 23)) % 2)
	var spirals: Array = []
	for si in range(sp_count):
		var bt := clampf((0.18 + float(si) * (0.64 / maxf(1.0, float(sp_count - 1)))) + (float(u.call(20 + si)) - 0.5) * 0.08, 0.14, 0.88)
		var it := 1.0 - bt
		var anchor := p0 * (it * it) + p1 * (2.0 * it * bt) + p2 * (bt * bt)
		var tan_v := (2.0 * it * (p1 - p0) + 2.0 * bt * (p2 - p1)).normalized()
		var side := -1.0 if si % 2 == 0 else 1.0
		var nrm_v := Vector2(-tan_v.y, tan_v.x) * side
		var rad := lerpf(36.0, 76.0, float(u.call(30 + si)))
		var sc := anchor + nrm_v * (rad * 0.78)
		sc.x = clampf(sc.x, margin + 26.0, fsz - margin - 26.0)
		sc.y = clampf(sc.y, margin + 26.0, fsz - margin - 26.0)
		var safe_r := minf(rad, minf(minf(sc.x - margin, fsz - margin - sc.x), minf(sc.y - margin, fsz - margin - sc.y)))
		if safe_r >= 24.0:
			spirals.append([anchor, sc, safe_r, float(u.call(40 + si)) * TAU, lerpf(1.28, 1.85, float(u.call(50 + si))), side * (1.0 if si % 2 == 0 else -1.0)])

	var focal: Vector2 = flip_pt.call(Vector2(lerpf(120.0, 390.0, float(u.call(60))), lerpf(110.0, 400.0, float(u.call(61)))))
	var focal_r := clampf(lerpf(22.0, 40.0, float(u.call(62))), 18.0, minf(minf(focal.x - margin, fsz - margin - focal.x), minf(focal.y - margin, fsz - margin - focal.y)))
	var focal_kind := absi(KRand.mix32(h + 67)) % 3
	var fa0: float = float(u.call(63)) * TAU
	var fa1: float = fa0 + lerpf(2.8, 4.9, float(u.call(64)))

	for pass_spec: Array in [[buf, 0.0, 1.0], [halo, 3.0, 0.50]]:
		var dst: PackedFloat32Array = pass_spec[0]
		var ex: float = pass_spec[1]
		var mul: float = pass_spec[2]
		_bezier_brush(dst, sz, sz, p0, p1, p2, 8.2 + ex, 2.8 + ex * 0.6, 0.98 * mul, 28)
		if has_second_ribbon:
			var mid2 := (p3 + p4) * 0.5 + Vector2(lerpf(-45.0, 45.0, float(u.call(13))), lerpf(-55.0, 55.0, float(u.call(14))))
			mid2.x = clampf(mid2.x, margin + 12.0, fsz - margin - 12.0)
			mid2.y = clampf(mid2.y, margin + 12.0, fsz - margin - 12.0)
			_bezier_brush(dst, sz, sz, p3, mid2, p4, 6.4 + ex, 2.4 + ex * 0.6, 0.94 * mul, 22)
		for sp_v: Variant in spirals:
			var sp: Array = sp_v
			var anch: Vector2 = sp[0]
			var ctr: Vector2 = sp[1]
			var mr: float = sp[2]
			var sa: float = sp[3]
			var trn: float = sp[4]
			var sdir: float = sp[5]
			var end_pt := ctr + Vector2(cos(sa + trn * TAU * sdir), sin(sa + trn * TAU * sdir)) * mr
			_seg_tapered(dst, sz, sz, anch.x, anch.y, end_pt.x, end_pt.y, 6.2 + ex, 4.8 + ex, 0.95 * mul)
			_spiral_brush(dst, sz, sz, ctr.x, ctr.y, sa, mr, trn, 5.4 + ex, 2.4 + ex * 0.6, sdir, 1.0 * mul)
		if focal_kind == 0:
			# Off-center open celestial ring + inner sun-dot
			_arc_brush(dst, sz, sz, focal.x, focal.y, focal_r, fa0, fa1, 5.4 + ex, 0.96 * mul)
			_disc(dst, sz, sz, focal.x, focal.y, 7.2 + ex, 0.95 * mul)
		elif focal_kind == 1:
			# Crescent moon-horn + small satellite dot
			_arc_brush(dst, sz, sz, focal.x, focal.y, focal_r, fa0, fa0 + 2.9, 6.2 + ex, 0.96 * mul)
			_disc(dst, sz, sz, focal.x + cos(fa0 + 1.45) * (focal_r * 0.42), focal.y + sin(fa0 + 1.45) * (focal_r * 0.42), 5.0 + ex, 0.92 * mul)
		else:
			# Stepped asymmetric Hylian circuit elbow
			var sx0 := clampf(focal.x - 36.0, margin, fsz - margin - 40.0)
			var sy0 := clampf(focal.y, margin + 20.0, fsz - margin - 20.0)
			_seg_tapered(dst, sz, sz, sx0, sy0, sx0 + 24.0, sy0, 4.8 + ex, 4.6 + ex, 0.92 * mul)
			_seg_tapered(dst, sz, sz, sx0 + 24.0, sy0, sx0 + 38.0, sy0 - 22.0, 4.6 + ex, 4.4 + ex, 0.92 * mul)
			_seg_tapered(dst, sz, sz, sx0 + 38.0, sy0 - 22.0, sx0 + 66.0, sy0 - 22.0, 4.4 + ex, 2.6 + ex, 0.90 * mul)
		# Hand-painted open chevron + 3 micro dots
		var ch_p: Vector2 = flip_pt.call(Vector2(lerpf(90.0, 400.0, float(u.call(70))), lerpf(90.0, 410.0, float(u.call(71)))))
		var ca: float = float(u.call(72)) * TAU
		var d1: Vector2 = ch_p + Vector2(cos(ca - 0.55), sin(ca - 0.55)) * 22.0
		var d2: Vector2 = ch_p + Vector2(cos(ca + 0.55), sin(ca + 0.55)) * 22.0
		_seg_tapered(dst, sz, sz, ch_p.x, ch_p.y, d1.x, d1.y, 4.8 + ex, 2.4 + ex * 0.5, 0.90 * mul)
		_seg_tapered(dst, sz, sz, ch_p.x, ch_p.y, d2.x, d2.y, 4.8 + ex, 2.4 + ex * 0.5, 0.90 * mul)
		for di in range(3):
			var dp := p1.lerp(focal, 0.35) + Vector2(cos(ca + float(di) * 0.8), sin(ca + float(di) * 0.8)) * (14.0 + float(di) * 14.0)
			_disc(dst, sz, sz, clampf(dp.x, margin, fsz - margin), clampf(dp.y, margin, fsz - margin), 4.6 + ex * 0.6, 0.92 * mul)

	var bytes := PackedByteArray()
	bytes.resize(sz * sz * 4)
	for y in range(sz):
		for x in range(sz):
			var i := y * sz + x
			var grain := 0.90 + 0.10 * float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var v := clampi(int(round(clampf(buf[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var hv := clampi(int(round(clampf(halo[i], 0.0, 1.0) * 255.0)), 0, 255)
			var off := i * 4
			bytes[off] = v
			bytes[off + 1] = hv
			bytes[off + 2] = v
			bytes[off + 3] = 255
	var img := Image.create_from_data(sz, sz, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	return img


static func mural_array_tex(variants := 8) -> Texture2DArray:
	var key := "mural_array_" + str(variants)
	if _cache.has(key):
		return _cache[key]
	var imgs: Array[Image] = []
	for i in range(variants):
		imgs.append(paint_mural_image(1301 + i * 97, SZ))
	var arr := Texture2DArray.new()
	arr.create_from_images(imgs)
	_cache[key] = arr
	return arr


static func wall_tracery_tex() -> ImageTexture:
	if _cache.has("wall_tracery"):
		return _cache["wall_tracery"]
	var tex := ImageTexture.create_from_image(paint_mural_image(1301, SZ))
	_cache["wall_tracery"] = tex
	return tex


static func frieze_band_tex(fg: Color, wash_bg := Color(0.84, 0.81, 0.75)) -> ImageTexture:
	var key := "frieze_v4_%s_%s" % [fg.to_html(false), wash_bg.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var w := 512
	var h := 128
	var buf := PackedFloat32Array()
	buf.resize(w * h)
	# Hand-painted undulating wave-scroll & uneven sprouting spirals on warm lime whitewash
	var prev := Vector2(0.0, 74.0)
	for i in range(1, 49):
		var t := float(i) / 48.0
		var nx := t * float(w)
		var ny := 64.0 + 18.0 * sin(t * TAU * 2.0) + 7.0 * cos(t * TAU * 4.0 + 0.6)
		_seg_wrap(buf, w, h, prev.x, prev.y, nx, ny, 4.4, 0.96)
		prev = Vector2(nx, ny)
	for sp: Array in [[88.0, 56.0, 26.0, 1.45, 1.0], [232.0, 72.0, 22.0, 1.35, -1.0], [368.0, 52.0, 28.0, 1.50, 1.0], [456.0, 78.0, 18.0, 1.25, -1.0]]:
		_spiral_brush(buf, w, h, sp[0], sp[1], 0.4, sp[2], sp[3], 4.6, 2.2, sp[4], 0.96)
	_seg_wrap(buf, w, h, 0.0, 110.0, float(w), 110.0, 3.4, 0.92)
	for dx: float in [164.0, 304.0, 412.0]:
		_disc(buf, w, h, dx, 30.0, 4.2, 0.90)
	var bytes := PackedByteArray()
	bytes.resize(w * h * 4)
	for y in range(h):
		for x in range(w):
			var idx := y * w + x
			var m := clampf(buf[idx], 0.0, 1.0)
			# Warm lime-plaster mottling so the frieze matches whitewashed walls seamlessly
			var n := float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var bg := Color(
				wash_bg.r * (0.93 + 0.09 * n),
				wash_bg.g * (0.93 + 0.09 * n),
				wash_bg.b * (0.93 + 0.09 * n)
			)
			var col := bg.lerp(fg, m * 0.95)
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
