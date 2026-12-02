extends RefCounted
## Procedural pre-Indo-European & Megalithic linear ornament painter for Hill Talei whitewashed stone buildings and Megaliths.
## Generates crisp tileable textures and multi-variant asymmetric Mural Texture2DArrays in pure GDScript.

const KRand := preload("res://tests/rand/krand.gd")

const SZ := 512
const HERO_SZ := 768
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


static func _ray_box_clear(origin: Vector2, mid_a: float, w: float, h: float, pad := 8.0) -> float:
	var best := 1e6
	for da: float in [-1.35, -0.68, 0.0, 0.68, 1.35]:
		var a := mid_a + da
		var dx := cos(a)
		var dy := sin(a)
		var tx := 1e6
		if dx > 1e-4:
			tx = (w - pad - origin.x) / dx
		elif dx < -1e-4:
			tx = (pad - origin.x) / dx
		var ty := 1e6
		if dy > 1e-4:
			ty = (h - pad - origin.y) / dy
		elif dy < -1e-4:
			ty = (pad - origin.y) / dy
		best = minf(best, maxf(0.0, minf(tx, ty)))
	return best


static func _sample_bezier_pts(dst: Array[Vector2], p0: Vector2, p1: Vector2, p2: Vector2, steps := 8) -> void:
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var it := 1.0 - t
		dst.append(p0 * (it * it) + p1 * (2.0 * it * t) + p2 * (t * t))


static func _disc_soft(buf: PackedFloat32Array, w: int, h: int, cx: float, cy: float, r_inner: float, r_outer: float) -> void:
	var pad := int(ceil(r_outer)) + 1
	var minx := maxi(0, int(floor(cx)) - pad)
	var maxx := mini(w - 1, int(ceil(cx)) + pad)
	var miny := maxi(0, int(floor(cy)) - pad)
	var maxy := mini(h - 1, int(ceil(cy)) + pad)
	var denom := maxf(r_outer - r_inner, 1.0)
	for y in range(miny, maxy + 1):
		var dy := float(y) - cy
		var row := y * w
		for x in range(minx, maxx + 1):
			var d := hypot(float(x) - cx, dy)
			if d < r_outer:
				var a := clampf((r_outer - d) / denom, 0.0, 1.0)
				var idx := row + x
				if a > buf[idx]:
					buf[idx] = a


static func _paint_mandel_bulb(
	buf_col: PackedFloat32Array, buf_third: PackedFloat32Array, buf_dark: PackedFloat32Array, buf_mask: PackedFloat32Array,
	w: int, h: int, cx: float, cy: float, r: float, rot: float, scheme: int, depth: int, kind: int
) -> void:
	var fw := float(w)
	var fh := float(h)
	if buf_mask.size() == w * h:
		_disc_soft(buf_mask, w, h, cx, cy, r + 5.0, r + 13.0)
	var d0 := buf_col if _ring_is_col(scheme, 0) else buf_dark
	var d1 := buf_col if _ring_is_col(scheme, 1) else buf_dark
	var kd := posmod(kind, 3)
	if r >= 40.0:
		_ring_clamped(d0, w, h, cx, cy, r, 4.4, 0.98)
		_ring_clamped(d1, w, h, cx, cy, r * 0.76, 3.2, 0.97)
		for rk in range(12):
			var ra := rot + float(rk) * (TAU / 12.0)
			var r_dst := d1 if rk % 2 == 0 else buf_third
			_seg_tapered(r_dst, w, h,
				cx + cos(ra) * (r * 0.76), cy + sin(ra) * (r * 0.76),
				cx + cos(ra) * (r * 0.99), cy + sin(ra) * (r * 0.99),
				2.4, 2.6, 0.95)
		_ring_clamped(buf_third, w, h, cx, cy, r * 0.50, 2.8, 0.97)
		if kd == 0:
			_spiral_brush(d1, w, h, cx, cy, rot, r * 0.44, 1.35, 3.6, 1.8, 1.0 if depth % 2 == 0 else -1.0, 0.97)
		elif kd == 1:
			_disc(buf_third, w, h, clampf(cx, 6.0, fw - 6.0), clampf(cy, 6.0, fh - 6.0), r * 0.16, 0.97)
			for sr in range(6):
				var sa := rot + float(sr) * (TAU / 6.0)
				_seg_tapered(d0 if sr % 2 == 0 else buf_third, w, h,
					cx + cos(sa) * (r * 0.19), cy + sin(sa) * (r * 0.19),
					cx + cos(sa) * (r * 0.45), cy + sin(sa) * (r * 0.45), 2.8, 1.8, 0.96)
		else:
			_triskelion_heart(buf_col, buf_dark, w, h, cx, cy, r * 0.45, rot)
	elif r >= 18.0:
		_ring_clamped(buf_third if depth % 2 == 1 else d0, w, h, cx, cy, r, 3.8, 0.98)
		_ring_clamped(d1 if depth % 2 == 1 else buf_third, w, h, cx, cy, r * 0.56, 2.8, 0.97)
		for tk in range(6):
			var ta := rot + float(tk) * (TAU / 6.0)
			_seg_tapered(buf_dark, w, h,
				cx + cos(ta) * (r * 0.58), cy + sin(ta) * (r * 0.58),
				cx + cos(ta) * (r * 0.96), cy + sin(ta) * (r * 0.96), 2.0, 2.2, 0.94)
		_disc(d0 if depth % 2 == 1 else buf_third, w, h, clampf(cx, 6.0, fw - 6.0), clampf(cy, 6.0, fh - 6.0), clampf(r * 0.22, 3.6, 7.0), 0.96)
	elif r >= 9.0:
		_ring_clamped(buf_third if kind % 2 == 0 else d0, w, h, cx, cy, r, 3.0, 0.97)
		_disc(buf_dark if kind % 2 == 0 else buf_third, w, h, clampf(cx, 6.0, fw - 6.0), clampf(cy, 6.0, fh - 6.0), clampf(r * 0.40, 3.2, 5.6), 0.96)
	else:
		_disc(buf_third if kind % 2 == 0 else buf_dark, w, h, clampf(cx, 4.0, fw - 4.0), clampf(cy, 4.0, fh - 4.0), clampf(r, 3.4, 7.5), 0.96)


static func _kiss_cusp_accents(
	buf_third: PackedFloat32Array, buf_dark: PackedFloat32Array, w: int, h: int,
	parent_c: Vector2, parent_r: float, ang: float, child_r: float
) -> void:
	var dir := Vector2(cos(ang), sin(ang))
	var perp := Vector2(-dir.y, dir.x)
	var kiss := parent_c + dir * parent_r
	var off := clampf(child_r * 0.52, 5.5, 16.0)
	var prad := clampf(child_r * 0.14, 2.8, 4.6)
	var fw := float(w)
	var fh := float(h)
	for sgn: float in [-1.0, 1.0]:
		var kp := kiss + perp * (sgn * off) + dir * 2.5
		_disc(buf_dark, w, h, clampf(kp.x, 5.0, fw - 5.0), clampf(kp.y, 5.0, fh - 5.0), prad, 0.95)
		if child_r >= 20.0:
			var a_start := ang + sgn * 0.40
			var a_end := ang + sgn * 2.05
			_arc_brush(buf_third, w, h, kp.x, kp.y, prad + 4.2, minf(a_start, a_end), maxf(a_start, a_end), 2.8, 0.94)


static func _mandel_fits(
	c: Vector2, r: float, circles: Array[Vector3], skip_idx: int, occupied: Array[Vector2],
	fsz: float, pad: float, max_y_dist := -1.0, ref_y := 0.0
) -> bool:
	if c.x - r < pad or c.x + r > fsz - pad or c.y - r < pad or c.y + r > fsz - pad:
		return false
	if max_y_dist > 0.0 and absf(c.y - ref_y) + r > max_y_dist:
		return false
	for ci in range(circles.size()):
		if ci == skip_idx:
			continue
		var other: Vector3 = circles[ci]
		if c.distance_to(Vector2(other.x, other.y)) < r + other.z + 2.5:
			return false
	for op: Vector2 in occupied:
		if c.distance_to(op) < r + 12.0:
			return false
	return true


static func _grow_mandel_cascade(
	buf_col: PackedFloat32Array, buf_third: PackedFloat32Array, buf_dark: PackedFloat32Array, buf_mask: PackedFloat32Array,
	w: int, h: int, parent_idx: int, ang: float, target_r: float, depth: int, max_depth: int,
	scheme: int, seed_k: int, circles: Array[Vector3], occupied: Array[Vector2],
	pad: float, max_y_dist := -1.0, ref_y := 0.0
) -> bool:
	var parent: Vector3 = circles[parent_idx]
	var pc := Vector2(parent.x, parent.y)
	var pr: float = parent.z
	var dir := Vector2(cos(ang), sin(ang))
	var fw := float(w)
	var r := target_r
	var cc := pc + dir * (pr + r - 1.5)
	if r < 5.5 or not _mandel_fits(cc, r, circles, parent_idx, occupied, fw, pad, max_y_dist, ref_y):
		r = target_r * 0.78
		cc = pc + dir * (pr + r - 1.5)
		if r < 5.5 or not _mandel_fits(cc, r, circles, parent_idx, occupied, fw, pad, max_y_dist, ref_y):
			return false
	var my_idx := circles.size()
	circles.append(Vector3(cc.x, cc.y, r))
	_paint_mandel_bulb(buf_col, buf_third, buf_dark, buf_mask, w, h, cc.x, cc.y, r, ang, scheme, depth, seed_k + depth)
	_kiss_cusp_accents(buf_third, buf_dark, w, h, pc, pr, ang, r)
	if depth < max_depth and r >= 11.5:
		_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, w, h, my_idx, ang, r * 0.46, depth + 1, max_depth, scheme, seed_k + 1, circles, occupied, pad, max_y_dist, ref_y)
		for sgn: float in [-1.0, 1.0]:
			_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, w, h, my_idx, ang + sgn * 1.02, r * 0.34, depth + 1, max_depth, scheme, seed_k + 2, circles, occupied, pad, max_y_dist, ref_y)
		if r >= 52.0:
			for sgn: float in [-1.0, 1.0]:
				_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, w, h, my_idx, ang + sgn * 1.54, r * 0.22, depth + 1, max_depth, scheme, seed_k + 3, circles, occupied, pad, max_y_dist, ref_y)
	return true


static func _pre_ie_node_crest(
	dst_third: PackedFloat32Array, dst_alt: PackedFloat32Array, dst_dark: PackedFloat32Array,
	w: int, h: int, hc: Vector2, r_outer: float, mid_a: float, max_r: float,
	box_clear: float, style: int, has_branch := false
) -> void:
	var dir := Vector2(cos(mid_a), sin(mid_a))
	var root := hc + dir * r_outer
	var fw := float(w)
	var fh := float(h)
	var root_dst := dst_alt if max_r >= 24.0 else dst_third
	_disc(root_dst, w, h, clampf(root.x, 6.0, fw - 6.0), clampf(root.y, 6.0, fh - 6.0), clampf(max_r * 0.18, 4.6, 7.0), 0.97)
	var tiers := 3 if max_r >= 24.0 else 2
	for t in range(tiers):
		var rr: float = max_r * (lerpf(0.38, 1.0, float(t) / float(tiers - 1)) if tiers == 3 else (0.48 if t == 0 else 1.0))
		var theta_foot: float = acos(clampf(-rr / (2.0 * maxf(r_outer, 1.0)), -0.82, 0.0))
		var dst := dst_third
		var thick := 5.8
		if tiers == 3:
			if t == 1:
				dst = dst_alt
				thick = 4.6
			elif t == 2:
				dst = dst_third
				thick = 6.4
		else:
			if t == 0:
				dst = dst_alt
				thick = 4.8
			else:
				dst = dst_third
				thick = 6.2
		_arc_brush(dst, w, h, root.x, root.y, rr, mid_a - theta_foot, mid_a + theta_foot, thick, 0.98)
		if t == tiers - 1:
			for sa: float in [mid_a - theta_foot, mid_a + theta_foot]:
				var fx := clampf(root.x + cos(sa) * rr, 6.0, fw - 6.0)
				var fy := clampf(root.y + sin(sa) * rr, 6.0, fh - 6.0)
				_disc(dst_dark, w, h, fx, fy, 4.0, 0.95)
	var st := posmod(style, 3)
	if st == 0:
		if tiers == 3:
			for hi in range(5):
				var ha := lerpf(mid_a - 0.96, mid_a + 0.96, float(hi) * 0.25)
				var hx0 := root.x + cos(ha) * (max_r * 0.69)
				var hy0 := root.y + sin(ha) * (max_r * 0.69)
				var hx1 := root.x + cos(ha) * (max_r * 0.98)
				var hy1 := root.y + sin(ha) * (max_r * 0.98)
				_seg_tapered(dst_dark, w, h, hx0, hy0, hx1, hy1, 2.6, 2.8, 0.95)
		if not has_branch and box_clear >= max_r + 10.0:
			var cp := root + dir * (max_r + 8.5)
			_disc(dst_third, w, h, clampf(cp.x, 6.0, fw - 6.0), clampf(cp.y, 6.0, fh - 6.0), 5.4, 0.97)
			for fa: float in [mid_a - 0.34, mid_a + 0.34]:
				var fp := root + Vector2(cos(fa), sin(fa)) * (max_r + 6.5)
				_disc(dst_alt, w, h, clampf(fp.x, 6.0, fw - 6.0), clampf(fp.y, 6.0, fh - 6.0), 3.8, 0.95)
	elif st == 1:
		if not has_branch:
			if box_clear >= max_r + 13.0:
				for sgn: float in [-1.0, 1.0]:
					var ha := mid_a + sgn * 0.28
					var hc_pt := root + Vector2(cos(ha), sin(ha)) * (max_r + 7.0)
					var a_start := mid_a - sgn * 0.35
					var a_end := mid_a + sgn * 2.55
					_arc_brush(dst_third, w, h, hc_pt.x, hc_pt.y, 7.5, minf(a_start, a_end), maxf(a_start, a_end), 3.8, 0.97)
				var jp := root + dir * (max_r + 5.5)
				_disc(dst_dark, w, h, clampf(jp.x, 6.0, fw - 6.0), clampf(jp.y, 6.0, fh - 6.0), 4.6, 0.96)
			else:
				var sp := root + dir * (max_r + 4.5)
				_disc(dst_third, w, h, clampf(sp.x, 6.0, fw - 6.0), clampf(sp.y, 6.0, fh - 6.0), 5.0, 0.96)
	else:
		var spoke_end := root + dir * (max_r * 0.36)
		_seg_tapered(dst_dark, w, h, root.x, root.y, spoke_end.x, spoke_end.y, 3.2, 2.8, 0.95)
		if not has_branch and box_clear >= max_r + 9.0:
			var offsets: Array[float] = [-0.56, 0.0, 0.56]
			var radii: Array[float] = [4.0, 5.4, 4.0]
			for pi in range(3):
				var pa := mid_a + offsets[pi]
				var pp := root + Vector2(cos(pa), sin(pa)) * (max_r + 7.5)
				var p_dst := dst_third if pi == 1 else dst_alt
				_disc(p_dst, w, h, clampf(pp.x, 6.0, fw - 6.0), clampf(pp.y, 6.0, fh - 6.0), radii[pi], 0.96)


static func _attach_midpoint_crests(
	angles: Array[float], hc: Vector2, r_outer: float, other_hc: Vector2, other_r: float,
	buf_col: PackedFloat32Array, buf_third: PackedFloat32Array, dst_alt: PackedFloat32Array, buf_dark: PackedFloat32Array,
	sz: int, fsz: float, target_lo: float, target_hi: float, scheme: int, u: Callable,
	occupied: Array[Vector2], tile_circles: Array[Vector3], parent_idx: int
) -> void:
	var empty_mask := PackedFloat32Array()
	for bi in range(angles.size()):
		var a0: float = angles[bi]
		var a1: float = angles[bi + 1] if bi + 1 < angles.size() else angles[0] + TAU
		var gap: float = a1 - a0
		if gap < 0.24:
			continue
		var mid_a: float = a0 + gap * 0.5
		var mid_dir := Vector2(cos(mid_a), sin(mid_a))
		var chord_to_strand: float = 2.0 * r_outer * sin(minf(gap * 0.25, PI * 0.45))
		var r1_target: float = minf(lerpf(target_lo, target_hi, float(u.call(105 + bi * 3))), chord_to_strand - 12.0)
		var grew := _grow_mandel_cascade(buf_col, buf_third, buf_dark, empty_mask, sz, sz, parent_idx, mid_a, r1_target, 1, 3, scheme, bi + scheme, tile_circles, occupied, 8.0)
		if not grew:
			var root: Vector2 = hc + mid_dir * r_outer
			var strand_clear: float = chord_to_strand - 14.0
			var box_clear: float = _ray_box_clear(root, mid_a, fsz, fsz, 8.0)
			var other_clear: float = root.distance_to(other_hc) - other_r - 10.0
			var max_r: float = minf(lerpf(target_lo, target_hi, float(u.call(105 + bi * 3))), minf(strand_clear, minf(box_clear - 6.0, other_clear)))
			if max_r >= 13.0:
				_pre_ie_node_crest(buf_third, dst_alt, buf_dark, sz, sz, hc, r_outer, mid_a, max_r, box_clear, (bi + scheme) % 3, false)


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
	var margin := 54.0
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

	# Place 2 monumental asymmetric Megalith medallions with generous rim clearance for midpoint crests
	var flip_x := -1.0 if float(u.call(1)) > 0.5 else 1.0
	var place_pt := func(x0: float, x1: float, y0: float, y1: float, k: int) -> Vector2:
		var px := lerpf(x0, x1, float(u.call(k)))
		var py := lerpf(y0, y1, float(u.call(k + 1)))
		return Vector2(fsz - px if flip_x < 0.0 else px, py)

	var h0: Vector2 = place_pt.call(196.0, 238.0, 196.0, 246.0, 2)
	var h1: Vector2 = place_pt.call(378.0, 412.0, 366.0, 404.0, 4)
	var hubs: Array = [h0, h1]

	var safe_edge := func(c: Vector2) -> float:
		return minf(minf(c.x - margin, fsz - margin - c.x), minf(c.y - margin, fsz - margin - c.y))
	var r0_edge := float(safe_edge.call(h0))
	var r1_edge := float(safe_edge.call(h1))
	var r0_outer := minf(lerpf(104.0, 114.0, float(u.call(82))), r0_edge)
	var r1_outer := minf(minf(lerpf(50.0, 60.0, float(u.call(83))), r1_edge), maxf(34.0, h0.distance_to(h1) - r0_outer - 22.0))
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
	var h0_angles: Array[float] = []
	var h1_angles: Array[float] = []
	for rl: Array in raw_links:
		var ep: Vector2 = rl[0]
		var hi: int = rl[1]
		var cp: Vector2 = rl[2]
		var hc: Vector2 = hubs[hi]
		var hr: float = float(hub_radii[hi])
		var rim_dir: Vector2 = (cp - hc).normalized()
		var rim_pt: Vector2 = hc + rim_dir * hr
		var ang: float = fposmod(atan2(rim_dir.y, rim_dir.x), TAU)
		if hi == 0:
			h0_angles.append(ang)
		else:
			h1_angles.append(ang)
		port_links.append([ep, rim_pt, cp, bool(rl[3])])

	var bridge_dir: Vector2 = (h1 - h0).normalized()
	var br_mid := (h0 + h1) * 0.5 + Vector2(-bridge_dir.y, bridge_dir.x) * lerpf(-26.0, 26.0, float(u.call(20)))
	var h0_br: Vector2 = h0 + (br_mid - h0).normalized() * r0_outer
	var h1_br: Vector2 = h1 + (br_mid - h1).normalized() * r1_outer
	h0_angles.append(fposmod(atan2((br_mid - h0).y, (br_mid - h0).x), TAU))
	h1_angles.append(fposmod(atan2((br_mid - h1).y, (br_mid - h1).x), TAU))
	h0_angles.sort()
	h1_angles.sort()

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

	# 1) Paired double-rail beaded Wang-edge web ribbons + inter-medallion bridge (sampling points for branch clearance)
	var occupied: Array[Vector2] = []
	for pl_v: Variant in port_links:
		var pl: Array = pl_v
		var is_c := bool(pl[3])
		var rails_dst := buf_col if is_c else buf_dark
		var beads_dst := buf_dark if is_c else (buf_third if scheme == 0 else buf_col)
		_ribbon_bezier(rails_dst, beads_dst, sz, sz, pl[0], pl[2], pl[1], 6.8, 3.4, 4)
		_sample_bezier_pts(occupied, pl[0], pl[2], pl[1], 8)

	_ribbon_bezier(d0, buf_third, sz, sz, h0_br, br_mid, h1_br, 6.2, 3.2, 4)
	_sample_bezier_pts(occupied, h0_br, br_mid, h1_br, 8)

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

	# 4) Mandelbrot-style tangent Pre-IE circle cascades budding off outer rims at every consecutive strand midpoint
	var tile_circles: Array[Vector3] = [Vector3(h0.x, h0.y, r0_outer), Vector3(h1.x, h1.y, r1_outer)]
	_attach_midpoint_crests(h0_angles, h0, r0_outer, h1, r1_outer, buf_col, buf_third, d0, buf_dark, sz, fsz, 26.0, 36.0, scheme, u, occupied, tile_circles, 0)
	_attach_midpoint_crests(h1_angles, h1, r1_outer, h0, r0_outer, buf_col, buf_third, d1, buf_dark, sz, fsz, 20.0, 28.0, scheme + 1, u, occupied, tile_circles, 1)
	return _pack_mural_image(buf_col, buf_third, buf_dark, sz)


static func _pack_mural_image(buf_col: PackedFloat32Array, buf_third: PackedFloat32Array, buf_dark: PackedFloat32Array, sz: int, buf_mask := PackedFloat32Array()) -> Image:
	var bytes := PackedByteArray()
	bytes.resize(sz * sz * 4)
	var has_mask := buf_mask.size() == sz * sz
	for y in range(sz):
		for x in range(sz):
			var i := y * sz + x
			var grain := 0.90 + 0.10 * float(((x * 73856093) ^ (y * 19349663)) & 255) / 255.0
			var vc := clampi(int(round(clampf(buf_col[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var vt := clampi(int(round(clampf(buf_third[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var vd := clampi(int(round(clampf(buf_dark[i] * grain, 0.0, 1.0) * 255.0)), 0, 255)
			var va := clampi(int(round(clampf(buf_mask[i], 0.0, 1.0) * 255.0)), 0, 255) if has_mask else 255
			var off := i * 4
			bytes[off] = vc
			bytes[off + 1] = vt
			bytes[off + 2] = vd
			bytes[off + 3] = va
	var img := Image.create_from_data(sz, sz, false, Image.FORMAT_RGBA8, bytes)
	img.generate_mipmaps()
	return img


static func _ring_is_col(scheme: int, slot: int) -> bool:
	if scheme == 0:
		return slot % 2 == 0
	if scheme == 1:
		return slot == 1 or slot == 2 or slot == 4
	return slot == 0 or slot == 1 or slot == 3


## Paint one monumental hero Megalith circle (~2x regular diameter) with a Mandelbrot-style cascade of kissing concentric bulbs.
## Channel packing: R = primary pigment, G = 3rd color, B = dark accent ink, A = silhouette knockout mask.
static func paint_hero_medallion_image(seed_val: int, sz := HERO_SZ) -> Image:
	var h := KRand.hash_ints(8821, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var buf_col := PackedFloat32Array()
	var buf_third := PackedFloat32Array()
	var buf_dark := PackedFloat32Array()
	var buf_mask := PackedFloat32Array()
	buf_col.resize(sz * sz)
	buf_third.resize(sz * sz)
	buf_dark.resize(sz * sz)
	buf_mask.resize(sz * sz)

	var hc := Vector2(fsz * 0.5, fsz * 0.5)
	var r_rim := 168.0
	var scheme := absi(seed_val) % 3
	var heart_kind := absi(seed_val) % 4
	var rot := float(u.call(2)) * TAU

	var d0 := buf_col if _ring_is_col(scheme, 0) else buf_dark
	var d1 := buf_col if _ring_is_col(scheme, 1) else buf_dark
	var d2 := buf_col if _ring_is_col(scheme, 2) else buf_dark
	var d3 := buf_col if _ring_is_col(scheme, 3) else buf_dark

	_disc_soft(buf_mask, sz, sz, hc.x, hc.y, r_rim + 8.0, r_rim + 20.0)

	# 1) Outer banded Megalith rim with 24 radial ladder rungs + alternating pearl dots
	_ring_clamped(d0, sz, sz, hc.x, hc.y, r_rim, 5.4, 0.98)
	_ring_clamped(d1, sz, sz, hc.x, hc.y, r_rim * 0.85, 4.0, 0.97)
	var rung_n := 24
	for rk in range(rung_n):
		var ra := rot + float(rk) * (TAU / float(rung_n))
		var r_dst := d1 if rk % 2 == 0 else buf_third
		_seg_tapered(r_dst, sz, sz,
			hc.x + cos(ra) * (r_rim * 0.85), hc.y + sin(ra) * (r_rim * 0.85),
			hc.x + cos(ra) * (r_rim * 0.99), hc.y + sin(ra) * (r_rim * 0.99),
			2.8, 3.0, 0.96)
		if rk % 2 == 1:
			var pa := ra + TAU / 48.0
			_disc(d0, sz, sz, hc.x + cos(pa) * (r_rim * 0.925), hc.y + sin(pa) * (r_rim * 0.925), 3.4, 0.94)

	# 2) Middle gallery: broken concentric arc, 8 alternating spiral curls / pearl rosettes, inner sanctuary ring
	_arc_brush(d2, sz, sz, hc.x, hc.y, r_rim * 0.72, rot, rot + 5.35, 4.4, 0.97)
	for gk in range(8):
		var ga := rot + float(gk) * (TAU / 8.0)
		var gp := hc + Vector2(cos(ga), sin(ga)) * (r_rim * 0.69)
		if gk % 2 == 0:
			var sp_d := buf_third if gk % 4 == 0 else d1
			_spiral_brush(sp_d, sz, sz, gp.x, gp.y, ga + 0.5, 12.0, 1.2, 2.6, 1.6, 1.0 if gk % 4 == 0 else -1.0, 0.96)
		else:
			_ring_clamped(d0, sz, sz, gp.x, gp.y, 9.0, 2.4, 0.95)
			_disc(buf_third, sz, sz, gp.x, gp.y, 4.2, 0.96)
	_ring_clamped(d3, sz, sz, hc.x, hc.y, r_rim * 0.55, 4.0, 0.97)

	# 3) Monumental cultural centerpiece (4 distinct variants)
	var heart_r := r_rim * 0.50
	if heart_kind == 0:
		_lauburu_heart(buf_col, buf_dark, sz, sz, hc.x, hc.y, heart_r, rot)
		for ck in range(4):
			var ca := rot + (float(ck) + 0.5) * PI * 0.5
			_arc_brush(buf_third, sz, sz, hc.x, hc.y, heart_r * 0.62, ca - 0.29, ca + 0.29, 3.8, 0.96)
	elif heart_kind == 1:
		_triskelion_heart(buf_col, buf_dark, sz, sz, hc.x, hc.y, heart_r, rot)
		for tk in range(3):
			var ta := rot + (float(tk) + 0.5) * (TAU / 3.0)
			_disc(buf_third, sz, sz, hc.x + cos(ta) * (heart_r * 0.66), hc.y + sin(ta) * (heart_r * 0.66), 5.2, 0.97)
	elif heart_kind == 2:
		_ring_clamped(d1, sz, sz, hc.x, hc.y, heart_r * 0.48, 3.8, 0.97)
		_ring_clamped(d0, sz, sz, hc.x, hc.y, heart_r * 0.24, 3.2, 0.97)
		_disc(buf_third, sz, sz, hc.x, hc.y, 10.0, 0.98)
		for sr in range(12):
			var sa := rot + float(sr) * (TAU / 12.0)
			var sr_len := heart_r * (0.96 if sr % 2 == 0 else 0.72)
			_seg_tapered(d0 if sr % 2 == 0 else buf_third, sz, sz,
				hc.x + cos(sa) * (heart_r * 0.49), hc.y + sin(sa) * (heart_r * 0.49),
				hc.x + cos(sa) * sr_len, hc.y + sin(sa) * sr_len, 4.2, 2.0, 0.97)
			if sr % 2 == 1:
				_disc(buf_dark, sz, sz, hc.x + cos(sa) * (heart_r * 0.90), hc.y + sin(sa) * (heart_r * 0.90), 3.6, 0.95)
	else:
		_ring_clamped(d1, sz, sz, hc.x, hc.y, 12.0, 3.4, 0.97)
		_disc(buf_third, sz, sz, hc.x, hc.y, 5.5, 0.97)
		for sk in range(4):
			var sa := rot + float(sk) * PI * 0.5
			var s_dst := buf_col if sk % 2 == 0 else buf_dark
			var sc := hc + Vector2(cos(sa), sin(sa)) * (heart_r * 0.52)
			_seg_tapered(s_dst, sz, sz, hc.x, hc.y, sc.x, sc.y, 4.2, 3.2, 0.96)
			_spiral_brush(s_dst, sz, sz, sc.x, sc.y, sa + 0.35, heart_r * 0.42, 1.45, 2.0, 4.0, 1.0, 0.97)
			var pa := sa + PI * 0.25
			_disc(buf_third, sz, sz, hc.x + cos(pa) * (heart_r * 0.66), hc.y + sin(pa) * (heart_r * 0.66), 4.6, 0.96)

	# 4) Mandelbrot-style tangent bulb hierarchy budding off main cardioid R0
	var circles: Array[Vector3] = [Vector3(hc.x, hc.y, r_rim)]
	var empty_occ: Array[Vector2] = []
	var max_y_dist := r_rim * 1.24
	var tilt := (float(u.call(5)) - 0.5) * 0.14
	var major_angs: Array[float] = [tilt, PI + tilt]
	for mi in range(major_angs.size()):
		_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, sz, sz, 0, major_angs[mi], 68.0, 1, 3, scheme, seed_val + mi, circles, empty_occ, 14.0, max_y_dist, hc.y)
	var diag_angs: Array[float] = [tilt - 0.66, tilt + 0.66, PI + tilt - 0.66, PI + tilt + 0.66]
	for di in range(diag_angs.size()):
		_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, sz, sz, 0, diag_angs[di], 42.0, 1, 3, scheme, seed_val + di + 2, circles, empty_occ, 14.0, max_y_dist, hc.y)
	var crown_angs: Array[float] = [PI * 0.5 + tilt * 0.5, -PI * 0.5 + tilt * 0.5]
	for ci in range(crown_angs.size()):
		_grow_mandel_cascade(buf_col, buf_third, buf_dark, buf_mask, sz, sz, 0, crown_angs[ci], 22.0, 1, 3, scheme, seed_val + ci + 6, circles, empty_occ, 14.0, max_y_dist, hc.y)
	var valley_angs: Array[float] = [tilt - 0.34, tilt + 0.34, PI + tilt - 0.34, PI + tilt + 0.34]
	for vi in range(valley_angs.size()):
		var va := valley_angs[vi]
		var vroot := hc + Vector2(cos(va), sin(va)) * r_rim
		_disc_soft(buf_mask, sz, sz, vroot.x, vroot.y, 16.0, 24.0)
		_pre_ie_node_crest(buf_third, d0, buf_dark, sz, sz, hc, r_rim, va, 15.0, 28.0, (vi + scheme) % 3, false)

	return _pack_mural_image(buf_col, buf_third, buf_dark, sz, buf_mask)


static func hero_medallion_array_tex(variants := 4) -> Texture2DArray:
	var key := "hero_mandel_array_" + str(variants)
	if _cache.has(key):
		return _cache[key]
	var imgs: Array[Image] = []
	for i in range(variants):
		imgs.append(paint_hero_medallion_image(i, HERO_SZ))
	var arr := Texture2DArray.new()
	arr.create_from_images(imgs)
	_cache[key] = arr
	return arr


static func mural_array_tex(variants := 8) -> Texture2DArray:
	var key := "mural_mandel_web_" + str(variants)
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
