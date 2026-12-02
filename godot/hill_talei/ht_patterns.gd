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


## Procedural Asymmetric Spiderweb Painter: Wang-tile continuous pre-IE / Hylian web (~20% ink) across all 4 borders.
static func paint_mural_image(seed_val: int, sz := SZ) -> Image:
	var h := KRand.hash_ints(7129, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var margin := 32.0
	var buf := PackedFloat32Array()
	var halo := PackedFloat32Array()
	buf.resize(sz * sz)
	halo.resize(sz * sz)

	# Canonical flip-invariant Wang edge ports (160 + 352 = 512, 144 / 368 match across L/R & T/B)
	var l0 := Vector2(-2.0, 144.0)
	var l1 := Vector2(-2.0, 368.0)
	var r0 := Vector2(fsz + 2.0, 144.0)
	var r1 := Vector2(fsz + 2.0, 368.0)
	var t0 := Vector2(160.0, -2.0)
	var t1 := Vector2(352.0, -2.0)
	var b0 := Vector2(160.0, fsz + 2.0)
	var b1 := Vector2(352.0, fsz + 2.0)

	# 3 strictly asymmetric interior web hubs with safe breathing room
	var flip_x := -1.0 if float(u.call(1)) > 0.5 else 1.0
	var place_pt := func(x0: float, x1: float, y0: float, y1: float, k: int) -> Vector2:
		var px := lerpf(x0, x1, float(u.call(k)))
		var py := lerpf(y0, y1, float(u.call(k + 1)))
		return Vector2(fsz - px if flip_x < 0.0 else px, py)

	var h0: Vector2 = place_pt.call(96.0, 210.0, 108.0, 224.0, 2)
	var h1: Vector2 = place_pt.call(292.0, 412.0, 128.0, 278.0, 4)
	var h2: Vector2 = place_pt.call(150.0, 340.0, 296.0, 412.0, 6)
	var hubs: Array = [h0, h1, h2]

	# Randomize which hub each port connects to (every port enters along a clean edge tangent at canonical 5.4 px)
	var variant := absi(KRand.mix32(h + 17)) % 3
	var port_links: Array = [
		[l0, hubs[0] if flip_x > 0.0 else hubs[1], Vector2(82.0, l0.y + lerpf(-22.0, 22.0, float(u.call(10)))), true],
		[l1, hubs[2] if variant != 1 else hubs[0], Vector2(96.0, l1.y + lerpf(-26.0, 26.0, float(u.call(11)))), true],
		[r0, hubs[1] if flip_x > 0.0 else hubs[0], Vector2(fsz - 82.0, r0.y + lerpf(-22.0, 22.0, float(u.call(12)))), true],
		[r1, hubs[2] if variant != 2 else hubs[1], Vector2(fsz - 96.0, r1.y + lerpf(-26.0, 26.0, float(u.call(13)))), true],
		[t0, hubs[0] if flip_x > 0.0 else hubs[1], Vector2(t0.x + lerpf(-24.0, 24.0, float(u.call(14))), 78.0), false],
		[t1, hubs[1] if flip_x > 0.0 else hubs[0], Vector2(t1.x + lerpf(-24.0, 24.0, float(u.call(15))), 86.0), false],
		[b0, hubs[2] if variant != 0 else hubs[0], Vector2(b0.x + lerpf(-24.0, 24.0, float(u.call(16))), fsz - 82.0), false],
		[b1, hubs[2] if variant != 2 else hubs[1], Vector2(b1.x + lerpf(-24.0, 24.0, float(u.call(17))), fsz - 82.0), false],
	]

	# Internal primary web bridges between hubs (all curved asymmetrically)
	var bridges: Array = []
	for pair: Array in [[0, 1, 20], [1, 2, 23], [2, 0, 26]]:
		var pa: Vector2 = hubs[int(pair[0])]
		var pb: Vector2 = hubs[int(pair[1])]
		var mid := (pa + pb) * 0.5
		var perp := Vector2(-(pb.y - pa.y), pb.x - pa.x).normalized()
		var bow := lerpf(-44.0, 44.0, float(u.call(int(pair[2]))))
		bridges.append([pa, mid + perp * bow, pb, lerpf(5.8, 7.2, float(u.call(int(pair[2]) + 1)))])

	# Spiderweb concentric silk cross-ribs bridging spokes around hubs
	var silk_ribs: Array = []
	var spoke_pts := [
		l0.lerp(h0, 0.56), t0.lerp(h0, 0.54), h0.lerp(h1, 0.45),
		t1.lerp(h1, 0.52), r0.lerp(h1, 0.56), h1.lerp(h2, 0.48),
		r1.lerp(h2, 0.55), b1.lerp(h2, 0.52), b0.lerp(h2, 0.52), l1.lerp(h2, 0.56),
	]
	for si in range(spoke_pts.size()):
		if float(u.call(40 + si)) > 0.25:
			var sa: Vector2 = spoke_pts[si]
			var sb: Vector2 = spoke_pts[(si + 1) % spoke_pts.size()]
			var ctr_h: Vector2 = h0 if si < 3 else (h1 if si < 6 else h2)
			var mid_s := (sa + sb) * 0.5
			var inward := (ctr_h - mid_s).normalized() * lerpf(14.0, 28.0, float(u.call(55 + si)))
			var cp := mid_s + inward
			cp.x = clampf(cp.x, margin, fsz - margin)
			cp.y = clampf(cp.y, margin, fsz - margin)
			silk_ribs.append([sa, cp, sb])

	# 2..3 tapered asymmetric pre-IE spirals tucked inside open web cells
	var spirals: Array = []
	for ki in range(3):
		var hb: Vector2 = hubs[ki]
		var ang: float = float(u.call(70 + ki)) * TAU
		var sdir := -1.0 if ki % 2 == 0 else 1.0
		var rad := lerpf(28.0, 54.0, float(u.call(75 + ki)))
		var off_d := rad * 0.85
		var sc := hb + Vector2(cos(ang), sin(ang)) * off_d
		sc.x = clampf(sc.x, margin + 22.0, fsz - margin - 22.0)
		sc.y = clampf(sc.y, margin + 22.0, fsz - margin - 22.0)
		var safe_r := minf(rad, minf(minf(sc.x - margin, fsz - margin - sc.x), minf(sc.y - margin, fsz - margin - sc.y)))
		if safe_r >= 22.0:
			spirals.append([hb, sc, safe_r, ang + 0.5, lerpf(1.25, 1.72, float(u.call(80 + ki))), sdir])

	var h0_arc_a: float = float(u.call(88)) * TAU
	var h1_arc_a: float = float(u.call(89)) * TAU

	for pass_spec: Array in [[buf, 0.0, 1.0], [halo, 3.0, 0.45]]:
		var dst: PackedFloat32Array = pass_spec[0]
		var ex: float = pass_spec[1]
		var mul: float = pass_spec[2]
		# Primary Wang-edge web cables (always exit/enter at exact 5.4 + ex so tile joins match cleanly)
		for pl_v: Variant in port_links:
			var pl: Array = pl_v
			_bezier_brush(dst, sz, sz, pl[0], pl[2], pl[1], 6.4 + ex, 5.4 + ex, 0.98 * mul, 24)
		# Primary hub-to-hub chords
		for br_v: Variant in bridges:
			var br: Array = br_v
			_bezier_brush(dst, sz, sz, br[0], br[1], br[2], float(br[3]) + ex, 5.0 + ex, 0.98 * mul, 22)
		# Curved spiderweb silk cross-ribs between spokes
		for sr_v: Variant in silk_ribs:
			var sr: Array = sr_v
			_bezier_brush(dst, sz, sz, sr[0], sr[1], sr[2], 4.2 + ex, 2.8 + ex * 0.6, 0.92 * mul, 18)
		# Hub focal knots (open off-axis celestial rings + asymmetric spiral accents)
		_arc_brush(dst, sz, sz, h0.x, h0.y, 18.0, h0_arc_a, h0_arc_a + 4.3, 4.6 + ex, 0.96 * mul)
		_disc(dst, sz, sz, h0.x, h0.y, 6.5 + ex, 0.95 * mul)
		_arc_brush(dst, sz, sz, h1.x, h1.y, 14.0, h1_arc_a, h1_arc_a + 3.4, 4.4 + ex, 0.95 * mul)
		_disc(dst, sz, sz, h2.x, h2.y, 5.6 + ex, 0.94 * mul)
		for sp_v: Variant in spirals:
			var sp: Array = sp_v
			var anch: Vector2 = sp[0]
			var ctr: Vector2 = sp[1]
			var mr: float = sp[2]
			var sa: float = sp[3]
			var trn: float = sp[4]
			var sdir: float = sp[5]
			var end_pt := ctr + Vector2(cos(sa + trn * TAU * sdir), sin(sa + trn * TAU * sdir)) * mr
			_seg_tapered(dst, sz, sz, anch.x, anch.y, end_pt.x, end_pt.y, 4.8 + ex, 4.0 + ex, 0.92 * mul)
			_spiral_brush(dst, sz, sz, ctr.x, ctr.y, sa, mr, trn, 4.8 + ex, 2.2 + ex * 0.5, sdir, 0.98 * mul)
		# Subtle micro-dots near web knots
		for di in range(3):
			var da: float = h0_arc_a + float(di) * 0.95
			var dp := h2 + Vector2(cos(da), sin(da)) * (16.0 + float(di) * 11.0)
			_disc(dst, sz, sz, clampf(dp.x, margin, fsz - margin), clampf(dp.y, margin, fsz - margin), 4.2 + ex * 0.5, 0.90 * mul)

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
	var key := "mural_web_array_" + str(variants)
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
