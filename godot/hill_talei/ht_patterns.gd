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


static func _ring_clamped(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, radius: float, stroke: float, val: float) -> void:
	var pad := int(ceil(radius + stroke)) + 2
	var miny := maxi(0, int(cy) - pad)
	var maxy := mini(h - 1, int(cy) + pad)
	var minx := maxi(0, int(cx) - pad)
	var maxx := mini(w - 1, int(cx) + pad)
	var ir := 1.0 / maxf(1.0, stroke * 0.36)
	for y in range(miny, maxy + 1):
		var dy := float(y) - cy
		var row := y * w
		for x in range(minx, maxx + 1):
			var d := absf(hypot(float(x) - cx, dy) - radius)
			if d < stroke + 1.0:
				var a := clampf((stroke + 0.5 - d) * ir, 0.0, 1.0) * val
				var idx := row + x
				if a > buf[idx]:
					buf[idx] = a


## Procedural Asymmetric Three-Tone Concentric Megalith & Spiderweb Painter (Wang-tile continuous across all 4 borders).
## Channel packing: R = primary mineral pigment, G = 3rd-color outer pre-IE arcs, B = dark charcoal/iron accent ink.
static func paint_mural_image(seed_val: int, sz := SZ) -> Image:
	var h := KRand.hash_ints(7129, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var margin := 22.0
	var buf_col := PackedFloat32Array()
	var buf_third := PackedFloat32Array()
	var buf_dark := PackedFloat32Array()
	buf_col.resize(sz * sz)
	buf_third.resize(sz * sz)
	buf_dark.resize(sz * sz)

	# Canonical flip-invariant Wang edge ports & flip-invariant channels:
	# L0/R0 (y=144), T0/T1 (x=160/352), B0/B1 (x=160/352) -> dark accent; L1/R1 (y=368) -> primary color
	var l0 := Vector2(-2.0, 144.0)
	var l1 := Vector2(-2.0, 368.0)
	var r0 := Vector2(fsz + 2.0, 144.0)
	var r1 := Vector2(fsz + 2.0, 368.0)
	var t0 := Vector2(160.0, -2.0)
	var t1 := Vector2(352.0, -2.0)
	var b0 := Vector2(160.0, fsz + 2.0)
	var b1 := Vector2(352.0, fsz + 2.0)

	# Place 2 monumental asymmetric Megalith medallions (~3x scale: r0 ~ 146..176 px, r1 ~ 62..86 px)
	var flip_x := -1.0 if float(u.call(1)) > 0.5 else 1.0
	var place_pt := func(x0: float, x1: float, y0: float, y1: float, k: int) -> Vector2:
		var px := lerpf(x0, x1, float(u.call(k)))
		var py := lerpf(y0, y1, float(u.call(k + 1)))
		return Vector2(fsz - px if flip_x < 0.0 else px, py)

	var h0: Vector2 = place_pt.call(186.0, 248.0, 184.0, 256.0, 2)
	var h1: Vector2 = place_pt.call(378.0, 426.0, 358.0, 420.0, 4)
	var hubs: Array = [h0, h1]

	var safe_edge := func(c: Vector2) -> float:
		return minf(minf(c.x - margin, fsz - margin - c.x), minf(c.y - margin, fsz - margin - c.y))
	var r0_edge := float(safe_edge.call(h0))
	var r1_edge := float(safe_edge.call(h1))
	var r0_outer := minf(lerpf(146.0, 176.0, float(u.call(82))), r0_edge)
	var r1_outer := minf(minf(lerpf(62.0, 86.0, float(u.call(83))), r1_edge), maxf(38.0, h0.distance_to(h1) - r0_outer - 16.0))
	var hub_radii := [r0_outer, r1_outer]

	# Link all 8 Wang edge ports cleanly onto the outer medallion rims on their side (0=h0, 1=h1, is_col=bool)
	var raw_links := [
		[l0, 0, Vector2(46.0, l0.y + lerpf(-18.0, 18.0, float(u.call(10)))), false],
		[l1, 0 if flip_x > 0.0 else 1, Vector2(62.0, l1.y + lerpf(-22.0, 22.0, float(u.call(11)))), true],
		[r0, 0, Vector2(fsz - 46.0, r0.y + lerpf(-18.0, 18.0, float(u.call(12)))), false],
		[r1, 1 if flip_x > 0.0 else 0, Vector2(fsz - 62.0, r1.y + lerpf(-22.0, 22.0, float(u.call(13)))), true],
		[t0, 0, Vector2(t0.x + lerpf(-20.0, 20.0, float(u.call(14))), 42.0), false],
		[t1, 0, Vector2(t1.x + lerpf(-20.0, 20.0, float(u.call(15))), 46.0), false],
		[b0, 0 if flip_x > 0.0 else 1, Vector2(b0.x + lerpf(-20.0, 20.0, float(u.call(16))), fsz - 46.0), false],
		[b1, 1 if flip_x > 0.0 else 0, Vector2(b1.x + lerpf(-20.0, 20.0, float(u.call(17))), fsz - 46.0), false],
	]
	var port_links: Array = []
	for rl: Array in raw_links:
		var ep: Vector2 = rl[0]
		var hi: int = rl[1]
		var cp: Vector2 = rl[2]
		var hc: Vector2 = hubs[hi]
		var hr: float = float(hub_radii[hi])
		var rim_pt: Vector2 = hc + (cp - hc).normalized() * hr
		port_links.append([ep, rim_pt, cp, bool(rl[3])])

	# Asymmetric spiderweb bridge between giant primary & secondary medallions + outer silk ribs
	var bridge_dir: Vector2 = (h1 - h0).normalized()
	var br_mid := (h0 + h1) * 0.5 + Vector2(-bridge_dir.y, bridge_dir.x) * lerpf(-28.0, 28.0, float(u.call(20)))
	var h0_br: Vector2 = h0 + (br_mid - h0).normalized() * r0_outer
	var h1_br: Vector2 = h1 + (br_mid - h1).normalized() * r1_outer

	var silk_ribs: Array = []
	var spoke_pts := [
		l0.lerp(h0 + Vector2(-r0_outer, 0.0), 0.55),
		t0.lerp(h0 + Vector2(0.0, -r0_outer), 0.55),
		t1.lerp(h0 + Vector2(0.0, -r0_outer), 0.55),
		r0.lerp(h0 + Vector2(r0_outer, 0.0), 0.55),
		r1.lerp(h1, 0.52),
		b1.lerp(h1, 0.52),
		b0.lerp(h0 + Vector2(0.0, r0_outer), 0.55),
		l1.lerp(h0 + Vector2(-r0_outer, 0.0), 0.55),
	]
	for si in range(spoke_pts.size()):
		if float(u.call(40 + si)) > 0.38:
			var sa: Vector2 = spoke_pts[si]
			var sb: Vector2 = spoke_pts[(si + 1) % spoke_pts.size()]
			if sa.distance_to(h0) > r0_outer + 6.0 and sb.distance_to(h0) > r0_outer + 6.0:
				var ctr_h: Vector2 = h1 if (si == 4 or si == 5) else h0
				var mid_s := (sa + sb) * 0.5
				var cp := mid_s + (ctr_h - mid_s).normalized() * lerpf(10.0, 22.0, float(u.call(55 + si)))
				cp.x = clampf(cp.x, margin, fsz - margin)
				cp.y = clampf(cp.y, margin, fsz - margin)
				silk_ribs.append([sa, cp, sb, si % 2 == 0])

	# One asymmetric pre-IE spiral tucked into open corner opposite h1
	var sp_corner: Vector2 = place_pt.call(388.0, 424.0, 82.0, 126.0, 70)
	var sp_rad := minf(lerpf(30.0, 44.0, float(u.call(72))), float(safe_edge.call(sp_corner)))
	var has_spiral: bool = sp_rad >= 24.0 and sp_corner.distance_to(h0) > r0_outer + sp_rad + 10.0
	var sp_rim: Vector2 = h0 + (sp_corner - h0).normalized() * r0_outer
	var sp_ang: float = float(u.call(73)) * TAU

	var scheme := absi(KRand.mix32(h + 91)) % 3
	var h0_arc_a: float = float(u.call(88)) * TAU
	var h1_arc_a: float = float(u.call(89)) * TAU

	# Mix & match color/dark ring channel selection per variant
	var ring_is_col := func(slot: int) -> bool:
		if scheme == 0:
			return slot % 2 == 0
		if scheme == 1:
			return slot == 1 or slot == 2 or slot == 4
		return slot == 0 or slot == 1 or slot == 3

	# Wang-edge web cables (L0/R0/T0/T1/B0/B1 -> dark accent, L1/R1 -> primary color)
	for pl_v: Variant in port_links:
		var pl: Array = pl_v
		var is_c := bool(pl[3])
		var dst := buf_col if is_c else buf_dark
		var ew := 6.0 if is_c else 5.6
		_bezier_brush(dst, sz, sz, pl[0], pl[2], pl[1], 6.4, ew, 0.98, 22)

	# Inter-medallion bridge & curved outer silk cross-ribs
	var dst_br := buf_col if scheme != 1 else buf_dark
	_bezier_brush(dst_br, sz, sz, h0_br, br_mid, h1_br, 6.4, 5.2, 0.98, 20)
	for sr_v: Variant in silk_ribs:
		var sr: Array = sr_v
		var dst_sr := buf_col if bool(sr[3]) else buf_dark
		_bezier_brush(dst_sr, sz, sz, sr[0], sr[1], sr[2], 4.2, 2.8, 0.90, 16)

	# Primary 5-layer monumental Megalith medallion at h0 (r0_outer ~ 146..176 px)
	var d0 := buf_col if bool(ring_is_col.call(0)) else buf_dark
	var d1 := buf_col if bool(ring_is_col.call(1)) else buf_dark
	var d2 := buf_col if bool(ring_is_col.call(2)) else buf_dark
	var d3 := buf_col if bool(ring_is_col.call(3)) else buf_dark
	var d4 := buf_col if bool(ring_is_col.call(4)) else buf_dark

	_ring_clamped(d0, sz, sz, h0.x, h0.y, r0_outer, 7.6, 0.98)
	_arc_brush(d1, sz, sz, h0.x, h0.y, r0_outer * 0.80, h0_arc_a, h0_arc_a + 5.15, 5.8, 0.97)
	_ring_clamped(d2, sz, sz, h0.x, h0.y, r0_outer * 0.60, 6.4, 0.98)
	_arc_brush(d3, sz, sz, h0.x, h0.y, r0_outer * 0.39, h0_arc_a + 1.8, h0_arc_a + 6.4, 5.0, 0.96)
	_ring_clamped(d4, sz, sz, h0.x, h0.y, r0_outer * 0.20, 4.4, 0.96)
	_disc(d1, sz, sz, h0.x, h0.y, 12.5, 0.96)
	for tk in range(5):
		var ta := h0_arc_a + float(tk) * 1.18 + 0.25
		var dst_tk := d1 if tk % 2 == 0 else d2
		var f_in := 0.39 if tk % 2 == 0 else 0.60
		var f_out := 0.80 if tk % 2 == 0 else 0.99
		_seg_tapered(dst_tk, sz, sz,
			h0.x + cos(ta) * (r0_outer * f_in), h0.y + sin(ta) * (r0_outer * f_in),
			h0.x + cos(ta) * (r0_outer * f_out), h0.y + sin(ta) * (r0_outer * f_out),
			4.4, 4.8, 0.94)

	# Secondary 3-layer Megalith concentric medallion at h1 (contrasting primary/dark pairing)
	_arc_brush(d1, sz, sz, h1.x, h1.y, r1_outer, h1_arc_a, h1_arc_a + 5.35, 6.2, 0.98)
	_ring_clamped(d0, sz, sz, h1.x, h1.y, r1_outer * 0.56, 4.8, 0.97)
	_disc(d1, sz, sz, h1.x, h1.y, 8.5, 0.96)
	for tk2 in range(3):
		var ta2 := h1_arc_a + float(tk2) * 1.95 + 0.4
		_seg_tapered(d0, sz, sz,
			h1.x + cos(ta2) * (r1_outer * 0.56), h1.y + sin(ta2) * (r1_outer * 0.56),
			h1.x + cos(ta2) * (r1_outer * 0.98), h1.y + sin(ta2) * (r1_outer * 0.98),
			3.8, 4.2, 0.92)

	if has_spiral:
		var sp_dst := buf_col if scheme != 2 else buf_dark
		var end_pt: Vector2 = sp_corner + Vector2(cos(sp_ang + 1.45 * TAU), sin(sp_ang + 1.45 * TAU)) * sp_rad
		_seg_tapered(sp_dst, sz, sz, sp_rim.x, sp_rim.y, end_pt.x, end_pt.y, 4.6, 4.0, 0.92)
		_spiral_brush(sp_dst, sz, sz, sp_corner.x, sp_corner.y, sp_ang, sp_rad, 1.45, 4.6, 2.2, 1.0, 0.96)

	# Sparse rounded concentric pre-IE 3rd-color arcs hugging the outer edges of h0 and h1
	var r0_max_safe := minf(h0.x - 10.0, minf(fsz - 10.0 - h0.x, minf(h0.y - 10.0, fsz - 10.0 - h0.y)))
	var r0_arc1 := minf(r0_outer + 15.0, r0_max_safe)
	var arc0_cnt := 2 + (absi(KRand.mix32(h + 97)) % 2)
	var arc0_base: float = float(u.call(101)) * TAU
	if r0_arc1 >= r0_outer + 9.0:
		for ai in range(arc0_cnt):
			var a_start: float = arc0_base + float(ai) * (TAU / float(arc0_cnt)) + (float(u.call(105 + ai)) - 0.5) * 0.42
			var a_span: float = lerpf(0.72, 1.30, float(u.call(110 + ai)))
			var r_thick: float = lerpf(7.4, 8.8, float(u.call(115 + ai)))
			_arc_brush(buf_third, sz, sz, h0.x, h0.y, r0_arc1, a_start, a_start + a_span, r_thick, 0.98)
			if ai == 0 and r0_arc1 + 14.0 <= r0_max_safe:
				var amid: float = a_start + a_span * 0.5
				var sub_span: float = a_span * 0.48
				_arc_brush(buf_third, sz, sz, h0.x, h0.y, r0_arc1 + 13.0, amid - sub_span * 0.5, amid + sub_span * 0.5, 5.4, 0.95)
				for end_a: float in [a_start - 0.08, a_start + a_span + 0.08]:
					var dp := h0 + Vector2(cos(end_a), sin(end_a)) * r0_arc1
					_disc(buf_third, sz, sz, clampf(dp.x, 8.0, fsz - 8.0), clampf(dp.y, 8.0, fsz - 8.0), 4.6, 0.94)

	var r1_max_safe := minf(h1.x - 8.0, minf(fsz - 8.0 - h1.x, minf(h1.y - 8.0, fsz - 8.0 - h1.y)))
	var r1_arc := minf(r1_outer + 13.0, r1_max_safe)
	if r1_arc >= r1_outer + 8.0:
		var away_ang := atan2(h1.y - h0.y, h1.x - h0.x)
		var b_start: float = away_ang - lerpf(0.42, 0.72, float(u.call(120)))
		var b_span: float = lerpf(0.85, 1.45, float(u.call(121)))
		_arc_brush(buf_third, sz, sz, h1.x, h1.y, r1_arc, b_start, b_start + b_span, 6.4, 0.97)
		if float(u.call(122)) > 0.35:
			var b2_start: float = away_ang + 2.15 + float(u.call(123)) * 0.45
			_arc_brush(buf_third, sz, sz, h1.x, h1.y, r1_arc, b2_start, b2_start + 0.78, 5.8, 0.95)
		for end_b: float in [b_start - 0.10, b_start + b_span + 0.10]:
			var dp1 := h1 + Vector2(cos(end_b), sin(end_b)) * r1_arc
			_disc(buf_third, sz, sz, clampf(dp1.x, 8.0, fsz - 8.0), clampf(dp1.y, 8.0, fsz - 8.0), 4.0, 0.92)

	var bytes := PackedByteArray()
	bytes.resize(sz * sz * 4)
	for y in range(sz):
		for x in range(sz):
			var i := y * sz + x
			var grain := 0.90 + 0.10 * float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var vc := clampi(int(round(clampf(buf_col[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var vt := clampi(int(round(clampf(buf_third[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var vd := clampi(int(round(clampf(buf_dark[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var off := i * 4
			bytes[off] = vc
			bytes[off + 1] = vt
			bytes[off + 2] = vd
			bytes[off + 3] = 255
	var img := Image.create_from_data(sz, sz, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	return img


static func mural_array_tex(variants := 8) -> Texture2DArray:
	var key := "mural_web_triad_" + str(variants)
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


static func frieze_band_tex(fg: Color, wash_bg := Color(0.84, 0.81, 0.75), dark_accent := Color(0.035, 0.038, 0.045)) -> ImageTexture:
	var key := "frieze_v5_%s_%s_%s" % [fg.to_html(false), wash_bg.to_html(false), dark_accent.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var w := 512
	var h := 128
	var buf_c := PackedFloat32Array()
	var buf_d := PackedFloat32Array()
	buf_c.resize(w * h)
	buf_d.resize(w * h)
	# Hand-painted undulating wave-scroll & spirals (fg) accented with dark charcoal hairline & dot knots
	var prev := Vector2(0.0, 74.0)
	for i in range(1, 49):
		var t := float(i) / 48.0
		var nx := t * float(w)
		var ny := 64.0 + 18.0 * sin(t * TAU * 2.0) + 7.0 * cos(t * TAU * 4.0 + 0.6)
		_seg_wrap(buf_c, w, h, prev.x, prev.y, nx, ny, 4.4, 0.96)
		prev = Vector2(nx, ny)
	for sp: Array in [[88.0, 56.0, 26.0, 1.45, 1.0], [232.0, 72.0, 22.0, 1.35, -1.0], [368.0, 52.0, 28.0, 1.50, 1.0], [456.0, 78.0, 18.0, 1.25, -1.0]]:
		_spiral_brush(buf_c, w, h, sp[0], sp[1], 0.4, sp[2], sp[3], 4.6, 2.2, sp[4], 0.96)
		_disc(buf_d, w, h, sp[0], sp[1], 4.2, 0.95)
	_seg_wrap(buf_d, w, h, 0.0, 110.0, float(w), 110.0, 3.6, 0.96)
	for dx: float in [164.0, 304.0, 412.0]:
		_ring(buf_d, w, h, dx, 30.0, 8.5, 2.8, 0.92)
		_disc(buf_c, w, h, dx, 30.0, 3.8, 0.95)
	var bytes := PackedByteArray()
	bytes.resize(w * h * 4)
	for y in range(h):
		for x in range(w):
			var idx := y * w + x
			var mc := clampf(buf_c[idx], 0.0, 1.0)
			var md := clampf(buf_d[idx], 0.0, 1.0)
			var n := float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var bg := Color(
				wash_bg.r * (0.93 + 0.09 * n),
				wash_bg.g * (0.93 + 0.09 * n),
				wash_bg.b * (0.93 + 0.09 * n)
			)
			var col := bg.lerp(fg, mc * 0.95).lerp(dark_accent, md * 0.96)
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
