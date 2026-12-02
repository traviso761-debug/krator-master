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


static func _ribbon_bezier(
	dst_rails: PackedFloat32Array, dst_beads: PackedFloat32Array, w: int, h: int,
	p0: Vector2, p1: Vector2, p2: Vector2, half_gap := 7.0, r_rail := 3.4, bead_step := 4
) -> void:
	var steps := 20
	var tan0 := (p1 - p0)
	if tan0.length() < 1e-4:
		tan0 = p2 - p0
	tan0 = tan0.normalized()
	var n0 := Vector2(-tan0.y, tan0.x) * half_gap
	var prev_a := p0 + n0
	var prev_b := p0 - n0
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var it := 1.0 - t
		var pt := p0 * (it * it) + p1 * (2.0 * it * t) + p2 * (t * t)
		var tv := 2.0 * it * (p1 - p0) + 2.0 * t * (p2 - p1)
		if tv.length() < 1e-4:
			tv = p2 - p0
		tv = tv.normalized()
		var nv := Vector2(-tv.y, tv.x) * half_gap
		var cur_a := pt + nv
		var cur_b := pt - nv
		_seg_tapered(dst_rails, w, h, prev_a.x, prev_a.y, cur_a.x, cur_a.y, r_rail, r_rail, 0.96)
		_seg_tapered(dst_rails, w, h, prev_b.x, prev_b.y, cur_b.x, cur_b.y, r_rail, r_rail, 0.96)
		if i > 1 and i < steps - 1 and (i % bead_step == 0):
			_disc(dst_beads, w, h, clampf(pt.x, 4.0, float(w) - 4.0), clampf(pt.y, 4.0, float(h) - 4.0), r_rail * 1.15, 0.95)
		prev_a = cur_a
		prev_b = cur_b


static func _scallop_fan(
	dst_a: PackedFloat32Array, dst_b: PackedFloat32Array, w: int, h: int,
	cx: float, cy: float, base_r: float, a_center: float, span: float,
	tiers := 3, step_r := 11.5, max_safe_r := 240.0
) -> void:
	var drawn_r := base_r
	for t in range(tiers):
		var rr := base_r + float(t) * step_r
		if rr > max_safe_r:
			break
		drawn_r = rr
		var sp := span * (1.0 - float(t) * 0.27)
		var dst := dst_a if t % 2 == 0 else dst_b
		var thick := lerpf(6.6, 4.6, float(t) / maxf(1.0, float(tiers - 1)))
		_arc_brush(dst, w, h, cx, cy, rr, a_center - sp * 0.5, a_center + sp * 0.5, thick, 0.97)
		if t == 0:
			for ea: float in [a_center - sp * 0.52, a_center + sp * 0.52]:
				var px := clampf(cx + cos(ea) * rr, 6.0, float(w) - 6.0)
				var py := clampf(cy + sin(ea) * rr, 6.0, float(h) - 6.0)
				_disc(dst_b, w, h, px, py, 4.4, 0.94)
	if drawn_r > base_r + 2.0 and drawn_r + 8.0 <= max_safe_r:
		var fx := clampf(cx + cos(a_center) * (drawn_r + 8.0), 6.0, float(w) - 6.0)
		var fy := clampf(cy + sin(a_center) * (drawn_r + 8.0), 6.0, float(h) - 6.0)
		_disc(dst_a, w, h, fx, fy, 4.8, 0.96)


static func _lauburu_heart(
	dst_col: PackedFloat32Array, dst_dark: PackedFloat32Array, w: int, h: int,
	cx: float, cy: float, rad: float, rot: float
) -> void:
	var ctr := Vector2(cx, cy)
	_disc(dst_dark, w, h, cx, cy, 5.6, 0.96)
	for k in range(4):
		var a := rot + float(k) * PI * 0.5
		var d := Vector2(cos(a), sin(a))
		var perp := Vector2(-d.y, d.x)
		var tip := ctr + d * (rad * 0.78) + perp * (rad * 0.14)
		var ctrl := ctr + d * (rad * 0.44) - perp * (rad * 0.42)
		var arm_dst := dst_col if k % 2 == 0 else dst_dark
		var head_dst := dst_dark if k % 2 == 0 else dst_col
		_bezier_brush(arm_dst, w, h, ctr, ctrl, tip, 5.4, 3.0, 0.98, 14)
		var head := ctr + d * (rad * 0.62) + perp * (rad * 0.24)
		_disc(head_dst, w, h, head.x, head.y, 7.0, 0.96)
		_arc_brush(head_dst, w, h, head.x, head.y, 10.5, a - 0.6, a + 2.8, 3.6, 0.95)


static func _triskelion_heart(
	dst_col: PackedFloat32Array, dst_dark: PackedFloat32Array, w: int, h: int,
	cx: float, cy: float, rad: float, rot: float
) -> void:
	var ctr := Vector2(cx, cy)
	_disc(dst_col, w, h, cx, cy, 6.0, 0.96)
	for k in range(3):
		var a := rot + float(k) * (TAU / 3.0)
		var sc := ctr + Vector2(cos(a), sin(a)) * (rad * 0.50)
		var dst := dst_col if k % 2 == 0 else dst_dark
		_seg_tapered(dst, w, h, cx, cy, sc.x + cos(a + 0.4) * (rad * 0.36), sc.y + sin(a + 0.4) * (rad * 0.36), 4.6, 3.6, 0.96)
		_spiral_brush(dst, w, h, sc.x, sc.y, a + 0.4, rad * 0.38, 1.32, 4.4, 2.2, 1.0, 0.97)


## Procedural Cultural Pre-Indo-European & Megalithic Pattern Painter (Wang-tile continuous across all 4 borders).
## Channel packing: R = primary mineral pigment, G = 3rd-color scalloped outer fans, B = dark charcoal/iron accent ink.
static func paint_mural_image(seed_val: int, sz := SZ) -> Image:
	var h := KRand.hash_ints(7129, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var margin := 42.0
	var buf_col := PackedFloat32Array()
	var buf_third := PackedFloat32Array()
	var buf_dark := PackedFloat32Array()
	buf_col.resize(sz * sz)
	buf_third.resize(sz * sz)
	buf_dark.resize(sz * sz)

	# Canonical flip-invariant Wang edge ports (double-rail ribbons keep +-7.0 px symmetry on X/Y borders):
	# L0/R0 (y=144), T0/T1 (x=160/352), B0/B1 (x=160/352) -> dark accent rails; L1/R1 (y=368) -> primary color rails
	var l0 := Vector2(-2.0, 144.0)
	var l1 := Vector2(-2.0, 368.0)
	var r0 := Vector2(fsz + 2.0, 144.0)
	var r1 := Vector2(fsz + 2.0, 368.0)
	var t0 := Vector2(160.0, -2.0)
	var t1 := Vector2(352.0, -2.0)
	var b0 := Vector2(160.0, fsz + 2.0)
	var b1 := Vector2(352.0, fsz + 2.0)

	# Place 2 monumental asymmetric Megalith medallions with room for 3-tier nested outer scallop arc-fans
	var flip_x := -1.0 if float(u.call(1)) > 0.5 else 1.0
	var place_pt := func(x0: float, x1: float, y0: float, y1: float, k: int) -> Vector2:
		var px := lerpf(x0, x1, float(u.call(k)))
		var py := lerpf(y0, y1, float(u.call(k + 1)))
		return Vector2(fsz - px if flip_x < 0.0 else px, py)

	var h0: Vector2 = place_pt.call(186.0, 236.0, 186.0, 246.0, 2)
	var h1: Vector2 = place_pt.call(378.0, 422.0, 358.0, 412.0, 4)
	var hubs: Array = [h0, h1]

	var safe_edge := func(c: Vector2) -> float:
		return minf(minf(c.x - margin, fsz - margin - c.x), minf(c.y - margin, fsz - margin - c.y))
	var r0_edge := float(safe_edge.call(h0))
	var r1_edge := float(safe_edge.call(h1))
	var r0_outer := minf(lerpf(134.0, 152.0, float(u.call(82))), r0_edge)
	var r1_outer := minf(minf(lerpf(56.0, 74.0, float(u.call(83))), r1_edge), maxf(34.0, h0.distance_to(h1) - r0_outer - 18.0))
	var hub_radii := [r0_outer, r1_outer]

	# Link all 8 Wang edge ports with double-rail beaded ribbons onto medallion rims (0=h0, 1=h1, is_col=bool)
	var raw_links := [
		[l0, 0, Vector2(46.0, l0.y + lerpf(-16.0, 16.0, float(u.call(10)))), false],
		[l1, 0 if flip_x > 0.0 else 1, Vector2(62.0, l1.y + lerpf(-18.0, 18.0, float(u.call(11)))), true],
		[r0, 0, Vector2(fsz - 46.0, r0.y + lerpf(-16.0, 16.0, float(u.call(12)))), false],
		[r1, 1 if flip_x > 0.0 else 0, Vector2(fsz - 62.0, r1.y + lerpf(-18.0, 18.0, float(u.call(13)))), true],
		[t0, 0, Vector2(t0.x + lerpf(-18.0, 18.0, float(u.call(14))), 42.0), false],
		[t1, 0, Vector2(t1.x + lerpf(-18.0, 18.0, float(u.call(15))), 46.0), false],
		[b0, 0 if flip_x > 0.0 else 1, Vector2(b0.x + lerpf(-18.0, 18.0, float(u.call(16))), fsz - 46.0), false],
		[b1, 1 if flip_x > 0.0 else 0, Vector2(b1.x + lerpf(-18.0, 18.0, float(u.call(17))), fsz - 46.0), false],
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

	var bridge_dir: Vector2 = (h1 - h0).normalized()
	var br_mid := (h0 + h1) * 0.5 + Vector2(-bridge_dir.y, bridge_dir.x) * lerpf(-26.0, 26.0, float(u.call(20)))
	var h0_br: Vector2 = h0 + (br_mid - h0).normalized() * r0_outer
	var h1_br: Vector2 = h1 + (br_mid - h1).normalized() * r1_outer

	var sp_corner: Vector2 = place_pt.call(390.0, 428.0, 82.0, 124.0, 70)
	var sp_rad := minf(lerpf(32.0, 46.0, float(u.call(72))), float(safe_edge.call(sp_corner)) + 16.0)
	var has_spiral: bool = sp_rad >= 24.0 and sp_corner.distance_to(h0) > r0_outer + sp_rad + 14.0
	var sp_rim: Vector2 = h0 + (sp_corner - h0).normalized() * r0_outer
	var sp_ang: float = float(u.call(73)) * TAU

	var scheme := absi(KRand.mix32(h + 91)) % 3
	var heart_kind := absi(KRand.mix32(h + 131)) % 3
	var h0_arc_a: float = float(u.call(88)) * TAU
	var h1_arc_a: float = float(u.call(89)) * TAU

	var ring_is_col := func(slot: int) -> bool:
		if scheme == 0:
			return slot % 2 == 0
		if scheme == 1:
			return slot == 1 or slot == 2 or slot == 4
		return slot == 0 or slot == 1 or slot == 3

	var d0 := buf_col if bool(ring_is_col.call(0)) else buf_dark
	var d1 := buf_col if bool(ring_is_col.call(1)) else buf_dark
	var d2 := buf_col if bool(ring_is_col.call(2)) else buf_dark
	var d3 := buf_col if bool(ring_is_col.call(3)) else buf_dark

	# 1) Paired double-rail beaded Wang-edge web ribbons + inter-medallion bridge
	for pl_v: Variant in port_links:
		var pl: Array = pl_v
		var is_c := bool(pl[3])
		var rails_dst := buf_col if is_c else buf_dark
		var beads_dst := buf_dark if is_c else (buf_third if scheme == 0 else buf_col)
		_ribbon_bezier(rails_dst, beads_dst, sz, sz, pl[0], pl[2], pl[1], 6.8, 3.4, 4)

	_ribbon_bezier(d0, buf_third, sz, sz, h0_br, br_mid, h1_br, 6.2, 3.2, 4)

	# 2) Monumental banded Megalith medallion at h0 with rhythmic perimeter ladder-rungs + cultural centerpiece
	_ring_clamped(d0, sz, sz, h0.x, h0.y, r0_outer, 6.0, 0.98)
	_ring_clamped(d1, sz, sz, h0.x, h0.y, r0_outer * 0.84, 4.2, 0.97)
	var rung_n := 16
	for rk in range(rung_n):
		var ra := h0_arc_a + float(rk) * (TAU / float(rung_n))
		var r_dst := d1 if rk % 2 == 0 else buf_third
		_seg_tapered(r_dst, sz, sz,
			h0.x + cos(ra) * (r0_outer * 0.84), h0.y + sin(ra) * (r0_outer * 0.84),
			h0.x + cos(ra) * (r0_outer * 0.99), h0.y + sin(ra) * (r0_outer * 0.99),
			3.0, 3.2, 0.95)
	_arc_brush(d2, sz, sz, h0.x, h0.y, r0_outer * 0.66, h0_arc_a, h0_arc_a + 5.25, 4.8, 0.97)
	_ring_clamped(d3, sz, sz, h0.x, h0.y, r0_outer * 0.50, 3.8, 0.96)

	var heart_r := r0_outer * 0.44
	if heart_kind == 0:
		_lauburu_heart(buf_col, buf_dark, sz, sz, h0.x, h0.y, heart_r, h0_arc_a)
	elif heart_kind == 1:
		_triskelion_heart(buf_col, buf_dark, sz, sz, h0.x, h0.y, heart_r, h0_arc_a)
	else:
		# Solar Eye: nested bullseye + 8 alternating rays + dot collar
		_ring_clamped(d1, sz, sz, h0.x, h0.y, heart_r * 0.46, 3.8, 0.97)
		_disc(buf_third, sz, sz, h0.x, h0.y, 10.5, 0.97)
		for sr in range(8):
			var sa := h0_arc_a + float(sr) * (TAU / 8.0)
			var sr_len := heart_r * (0.94 if sr % 2 == 0 else 0.72)
			_seg_tapered(d0 if sr % 2 == 0 else buf_third, sz, sz,
				h0.x + cos(sa) * (heart_r * 0.50), h0.y + sin(sa) * (heart_r * 0.50),
				h0.x + cos(sa) * sr_len, h0.y + sin(sa) * sr_len, 4.2, 2.0, 0.96)

	# 3) Secondary banded Megalith medallion at h1 with mini spiral heart
	_ring_clamped(d1, sz, sz, h1.x, h1.y, r1_outer, 5.2, 0.98)
	_ring_clamped(d0, sz, sz, h1.x, h1.y, r1_outer * 0.72, 3.6, 0.97)
	for rk2 in range(8):
		var ra2 := h1_arc_a + float(rk2) * (TAU / 8.0)
		_seg_tapered(d1 if rk2 % 2 == 0 else buf_third, sz, sz,
			h1.x + cos(ra2) * (r1_outer * 0.72), h1.y + sin(ra2) * (r1_outer * 0.72),
			h1.x + cos(ra2) * (r1_outer * 0.98), h1.y + sin(ra2) * (r1_outer * 0.98), 2.8, 3.0, 0.94)
	_spiral_brush(d1, sz, sz, h1.x, h1.y, h1_arc_a, r1_outer * 0.56, 1.5, 4.0, 2.0, -1.0, 0.97)

	# 4) Rich 3-tier Gavrinis / Cucuteni nested scallop arc-fans in 3rd color around outer rims of h0 and h1
	var r0_max_safe := minf(h0.x - 8.0, minf(fsz - 8.0 - h0.x, minf(h0.y - 8.0, fsz - 8.0 - h0.y)))
	var fan0_cnt := 3 + (absi(KRand.mix32(h + 97)) % 2)
	var fan0_base: float = float(u.call(101)) * TAU
	for fi in range(fan0_cnt):
		var fa: float = fan0_base + float(fi) * (TAU / float(fan0_cnt)) + (float(u.call(105 + fi)) - 0.5) * 0.28
		var f_span: float = lerpf(0.74, 1.02, float(u.call(110 + fi)))
		_scallop_fan(buf_third, d0, sz, sz, h0.x, h0.y, r0_outer + 11.0, fa, f_span, 3, 11.5, r0_max_safe)

	var r1_max_safe := minf(h1.x - 8.0, minf(fsz - 8.0 - h1.x, minf(h1.y - 8.0, fsz - 8.0 - h1.y)))
	var away_ang := atan2(h1.y - h0.y, h1.x - h0.x)
	_scallop_fan(buf_third, d1, sz, sz, h1.x, h1.y, r1_outer + 10.0, away_ang - 0.45, 0.85, 2, 10.5, r1_max_safe)
	_scallop_fan(buf_third, d1, sz, sz, h1.x, h1.y, r1_outer + 10.0, away_ang + 0.72, 0.78, 2, 10.5, r1_max_safe)

	# 5) Curling pre-IE corner spiral volute anchored to h0
	if has_spiral:
		var sp_dst := buf_col if scheme != 2 else buf_third
		var end_pt: Vector2 = sp_corner + Vector2(cos(sp_ang + 1.55 * TAU), sin(sp_ang + 1.55 * TAU)) * sp_rad
		_seg_tapered(sp_dst, sz, sz, sp_rim.x, sp_rim.y, end_pt.x, end_pt.y, 4.4, 3.8, 0.94)
		_spiral_brush(sp_dst, sz, sz, sp_corner.x, sp_corner.y, sp_ang, sp_rad, 1.55, 4.6, 2.2, 1.0, 0.97)
		_disc(buf_dark, sz, sz, sp_corner.x, sp_corner.y, 5.2, 0.95)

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
	var key := "mural_cultural_web_" + str(variants)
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


static func frieze_band_tex(fg: Color, wash_bg := Color(0.84, 0.81, 0.75), dark_accent := Color(0.035, 0.038, 0.045), third_col := Color(0.68, 0.38, 0.045)) -> ImageTexture:
	var key := "frieze_v6_%s_%s_%s_%s" % [fg.to_html(false), wash_bg.to_html(false), dark_accent.to_html(false), third_col.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var w := 512
	var h := 128
	var buf_c := PackedFloat32Array()
	var buf_d := PackedFloat32Array()
	var buf_t := PackedFloat32Array()
	buf_c.resize(w * h)
	buf_d.resize(w * h)
	buf_t.resize(w * h)
	# Double-rail pre-IE wave-scroll, running spirals, and nested scallop fans in 3 mineral colors
	for y0: float in [12.0, 114.0]:
		_seg_wrap(buf_d, w, h, 0.0, y0, float(w), y0, 3.2, 0.96)
	_seg_wrap(buf_c, w, h, 0.0, 22.0, float(w), 22.0, 2.4, 0.92)
	var prev := Vector2(0.0, 70.0)
	for i in range(1, 49):
		var t := float(i) / 48.0
		var nx := t * float(w)
		var ny := 66.0 + 18.0 * sin(t * TAU * 2.0)
		_seg_wrap(buf_c, w, h, prev.x, prev.y, nx, ny, 4.0, 0.96)
		_seg_wrap(buf_d, w, h, prev.x, prev.y - 9.0, nx, ny - 9.0, 2.4, 0.92)
		prev = Vector2(nx, ny)
	for sp: Array in [[64.0, 56.0, 24.0, 1.45, 1.0], [192.0, 74.0, 24.0, 1.45, -1.0], [320.0, 56.0, 24.0, 1.45, 1.0], [448.0, 74.0, 24.0, 1.45, -1.0]]:
		_spiral_brush(buf_c, w, h, sp[0], sp[1], 0.4, sp[2], sp[3], 4.4, 2.0, sp[4], 0.96)
		_disc(buf_d, w, h, sp[0], sp[1], 4.0, 0.95)
	for fx: float in [128.0, 256.0, 384.0]:
		_arc_brush(buf_t, w, h, fx, 112.0, 30.0, PI + 0.35, TAU - 0.35, 4.4, 0.96)
		_arc_brush(buf_t, w, h, fx, 112.0, 18.0, PI + 0.55, TAU - 0.55, 3.6, 0.94)
		_disc(buf_d, w, h, fx, 34.0, 4.0, 0.94)
	var bytes := PackedByteArray()
	bytes.resize(w * h * 4)
	for y in range(h):
		for x in range(w):
			var idx := y * w + x
			var mc := clampf(buf_c[idx], 0.0, 1.0)
			var mt := clampf(buf_t[idx], 0.0, 1.0)
			var md := clampf(buf_d[idx], 0.0, 1.0)
			var n := float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var bg := Color(
				wash_bg.r * (0.93 + 0.09 * n),
				wash_bg.g * (0.93 + 0.09 * n),
				wash_bg.b * (0.93 + 0.09 * n)
			)
			var col := bg.lerp(fg, mc * 0.95).lerp(third_col, mt * 0.95).lerp(dark_accent, md * 0.96)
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
