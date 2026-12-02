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


static func _open_clearance(
	pt: Vector2, occupied: Array[Vector2], other_hc: Vector2, other_r: float,
	own_hc: Vector2, own_r: float, fsz: float, pad := 10.0
) -> float:
	var d := minf(minf(pt.x - pad, fsz - pad - pt.x), minf(pt.y - pad, fsz - pad - pt.y))
	d = minf(d, pt.distance_to(other_hc) - (other_r + 22.0))
	d = minf(d, pt.distance_to(own_hc) - (own_r + 8.0))
	for op: Vector2 in occupied:
		d = minf(d, pt.distance_to(op) - 14.0)
	return d


static func _probe_ray_reach(
	start: Vector2, dir: Vector2, occupied: Array[Vector2], other_hc: Vector2, other_r: float,
	own_hc: Vector2, own_r: float, fsz: float, max_dist := 132.0, min_clear := 11.0
) -> float:
	var best := 0.0
	var dist := 10.0
	while dist <= max_dist:
		if _open_clearance(start + dir * dist, occupied, other_hc, other_r, own_hc, own_r, fsz, 10.0) < min_clear:
			break
		best = dist
		dist += 6.0
	return best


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


static func _pre_ie_branch_out(
	dst_third: PackedFloat32Array, dst_alt: PackedFloat32Array, dst_dark: PackedFloat32Array,
	w: int, h: int, crown: Vector2, mid_a: float, hc: Vector2, r_outer: float,
	other_hc: Vector2, other_r: float, occupied: Array[Vector2], style: int, u_val: float
) -> bool:
	var fw := float(w)
	var fh := float(h)
	var s_a := mid_a
	var reach := 0.0
	var best_score := -1.0
	for da: float in [-0.16, 0.0, 0.16]:
		var ca := mid_a + da
		var cdir := Vector2(cos(ca), sin(ca))
		var cr := _probe_ray_reach(crown, cdir, occupied, other_hc, other_r, hc, r_outer, fw, 132.0, 11.0)
		var sc := cr + (6.0 if da == 0.0 else 0.0)
		if cr > 0.0 and sc > best_score:
			best_score = sc
			s_a = ca
			reach = cr
	if reach < 24.0:
		return false

	var s_dir := Vector2(cos(s_a), sin(s_a))
	var s_perp := Vector2(-s_dir.y, s_dir.x)
	var stem_len := minf(reach * 0.68, 86.0)
	var tip := crown + s_dir * stem_len
	var ctrl := crown + s_dir * (stem_len * 0.5) + s_perp * ((u_val - 0.5) * 14.0)
	_bezier_brush(dst_third, w, h, crown, ctrl, tip, 4.6, 2.8, 0.97, 16)
	_disc(dst_dark, w, h, clampf(crown.x, 6.0, fw - 6.0), clampf(crown.y, 6.0, fh - 6.0), 4.6, 0.96)
	var mid_pt := crown * 0.25 + ctrl * 0.5 + tip * 0.25
	_disc(dst_dark, w, h, clampf(mid_pt.x, 6.0, fw - 6.0), clampf(mid_pt.y, 6.0, fh - 6.0), 3.8, 0.95)
	for st_t: float in [0.25, 0.5, 0.75, 1.0]:
		var it := 1.0 - st_t
		occupied.append(crown * (it * it) + ctrl * (2.0 * it * st_t) + tip * (st_t * st_t))

	var fork_ts: Array[float] = [0.42]
	if reach >= 74.0:
		fork_ts = [0.34, 0.68]
	for fi in range(fork_ts.size()):
		var ft := fork_ts[fi]
		var it := 1.0 - ft
		var fp := crown * (it * it) + ctrl * (2.0 * it * ft) + tip * (ft * ft)
		for sgn: float in [-1.0, 1.0]:
			var ba := s_a + sgn * (0.88 if fi == 0 else 0.72)
			var b_dir := Vector2(cos(ba), sin(ba))
			var b_raw := _probe_ray_reach(fp + b_dir * 8.0, b_dir, occupied, other_hc, other_r, hc, r_outer, fw, 64.0, 9.0)
			var b_reach := (b_raw + 8.0) if b_raw > 0.0 else 0.0
			if b_reach >= 18.0:
				var b_len := minf(b_reach * 0.62, 44.0)
				var b_end := fp + b_dir * b_len
				var b_ctrl := fp + b_dir * (b_len * 0.52) - s_dir * (b_len * 0.14)
				var b_dst := dst_alt if fi == 0 else dst_third
				_bezier_brush(b_dst, w, h, fp, b_ctrl, b_end, 4.0, 2.4, 0.96, 12)
				var sp_clear := _open_clearance(b_end, occupied, other_hc, other_r, hc, r_outer, fw, 10.0)
				if sp_clear >= 10.0:
					var sp_r := clampf(sp_clear * 0.78, 11.0, 21.0)
					var sp_dst := dst_third if fi == 0 else dst_alt
					_spiral_brush(sp_dst, w, h, b_end.x, b_end.y, ba + PI * 0.5 * sgn, sp_r, 1.22, 1.8, 3.6, sgn, 0.96)
					_disc(dst_dark, w, h, clampf(b_end.x, 6.0, fw - 6.0), clampf(b_end.y, 6.0, fh - 6.0), 3.4, 0.95)
				occupied.append(b_end)
				occupied.append(b_ctrl)

	var tip_clear := _open_clearance(tip, occupied, other_hc, other_r, hc, r_outer, fw, 10.0)
	var st := posmod(style, 3)
	if st == 0:
		if tip_clear >= 14.0:
			var sp_r := clampf(tip_clear * 0.55, 11.0, 20.0)
			for sgn: float in [-1.0, 1.0]:
				var sa := s_a + sgn * 0.75
				var sp_c := tip + Vector2(cos(sa), sin(sa)) * (sp_r * 0.72)
				_seg_tapered(dst_third, w, h, tip.x, tip.y, sp_c.x, sp_c.y, 3.6, 2.8, 0.95)
				_spiral_brush(dst_third, w, h, sp_c.x, sp_c.y, sa + PI, sp_r, 1.25, 1.8, 3.6, sgn, 0.97)
			_disc(dst_dark, w, h, clampf(tip.x, 6.0, fw - 6.0), clampf(tip.y, 6.0, fh - 6.0), 4.6, 0.96)
		else:
			_disc(dst_third, w, h, clampf(tip.x, 6.0, fw - 6.0), clampf(tip.y, 6.0, fh - 6.0), 4.8, 0.96)
			for oa: float in [s_a - 0.5, s_a + 0.5]:
				var op := tip + Vector2(cos(oa), sin(oa)) * 7.5
				_disc(dst_alt, w, h, clampf(op.x, 6.0, fw - 6.0), clampf(op.y, 6.0, fh - 6.0), 3.6, 0.95)
	elif st == 1:
		if tip_clear >= 13.0:
			var r_m := clampf(tip_clear * 0.70, 13.0, 22.0)
			_ring_clamped(dst_third, w, h, tip.x, tip.y, r_m, 4.2, 0.97)
			_ring_clamped(dst_alt, w, h, tip.x, tip.y, r_m * 0.55, 3.0, 0.96)
			_disc(dst_third, w, h, clampf(tip.x, 6.0, fw - 6.0), clampf(tip.y, 6.0, fh - 6.0), 4.6, 0.96)
			if tip_clear >= r_m + 6.0:
				for pa: float in [s_a - 0.85, s_a, s_a + 0.85]:
					var pp := tip + Vector2(cos(pa), sin(pa)) * (r_m + 5.5)
					_disc(dst_dark, w, h, clampf(pp.x, 6.0, fw - 6.0), clampf(pp.y, 6.0, fh - 6.0), 3.6, 0.95)
	else:
		if tip_clear >= 14.0:
			var r1 := clampf(tip_clear * 0.48, 9.0, 15.0)
			var r2 := clampf(tip_clear * 0.82, 15.0, 25.0)
			_arc_brush(dst_alt, w, h, tip.x, tip.y, r1, s_a - 1.35, s_a + 1.35, 4.2, 0.97)
			_arc_brush(dst_third, w, h, tip.x, tip.y, r2, s_a - 1.35, s_a + 1.35, 5.0, 0.97)
			for fa: float in [s_a - 1.35, s_a + 1.35]:
				var fp := tip + Vector2(cos(fa), sin(fa)) * r2
				_disc(dst_dark, w, h, clampf(fp.x, 6.0, fw - 6.0), clampf(fp.y, 6.0, fh - 6.0), 3.6, 0.95)
			var cp := tip + s_dir * (r2 + 5.5)
			_disc(dst_dark, w, h, clampf(cp.x, 6.0, fw - 6.0), clampf(cp.y, 6.0, fh - 6.0), 4.8, 0.96)

	occupied.append(tip)
	return true


static func _attach_midpoint_crests(
	angles: Array[float], hc: Vector2, r_outer: float, other_hc: Vector2, other_r: float,
	dst_third: PackedFloat32Array, dst_alt: PackedFloat32Array, dst_dark: PackedFloat32Array,
	sz: int, fsz: float, target_lo: float, target_hi: float, scheme: int, u: Callable,
	occupied: Array[Vector2]
) -> void:
	for bi in range(angles.size()):
		var a0: float = angles[bi]
		var a1: float = angles[bi + 1] if bi + 1 < angles.size() else angles[0] + TAU
		var gap: float = a1 - a0
		if gap < 0.24:
			continue
		var mid_a: float = a0 + gap * 0.5
		var mid_dir := Vector2(cos(mid_a), sin(mid_a))
		var root: Vector2 = hc + mid_dir * r_outer
		var chord_to_strand: float = 2.0 * r_outer * sin(minf(gap * 0.25, PI * 0.45))
		var strand_clear: float = chord_to_strand - 14.0
		var box_clear: float = _ray_box_clear(root, mid_a, fsz, fsz, 8.0)
		var other_clear: float = root.distance_to(other_hc) - other_r - 10.0
		var target_r: float = lerpf(target_lo, target_hi, float(u.call(105 + bi * 3)))
		var max_r: float = minf(target_r, minf(strand_clear, minf(box_clear - 6.0, other_clear)))
		if max_r >= 13.0:
			var crown := root + mid_dir * max_r
			var branched := _pre_ie_branch_out(
				dst_third, dst_alt, dst_dark, sz, sz, crown, mid_a,
				hc, r_outer, other_hc, other_r, occupied, (bi + scheme) % 3, float(u.call(120 + bi))
			)
			_pre_ie_node_crest(dst_third, dst_alt, dst_dark, sz, sz, hc, r_outer, mid_a, max_r, box_clear, (bi + scheme) % 3, branched)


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
	var r0_outer := minf(lerpf(106.0, 118.0, float(u.call(82))), r0_edge)
	var r1_outer := minf(minf(lerpf(52.0, 64.0, float(u.call(83))), r1_edge), maxf(34.0, h0.distance_to(h1) - r0_outer - 22.0))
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

	# 4) Prominent Pre-IE crescent crests branching deep into open spaces between nodes and web strands
	_attach_midpoint_crests(h0_angles, h0, r0_outer, h1, r1_outer, buf_third, d0, buf_dark, sz, fsz, 36.0, 46.0, scheme, u, occupied)
	_attach_midpoint_crests(h1_angles, h1, r1_outer, h0, r0_outer, buf_third, d1, buf_dark, sz, fsz, 28.0, 38.0, scheme + 1, u, occupied)
	return _pack_mural_image(buf_col, buf_third, buf_dark, sz)


static func _pack_mural_image(buf_col: PackedFloat32Array, buf_third: PackedFloat32Array, buf_dark: PackedFloat32Array, sz: int) -> Image:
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


static func _ring_is_col(scheme: int, slot: int) -> bool:
	if scheme == 0:
		return slot % 2 == 0
	if scheme == 1:
		return slot == 1 or slot == 2 or slot == 4
	return slot == 0 or slot == 1 or slot == 3


## Paint one monumental stand-alone hero Megalith circle (~2x diameter of regular mural nodes).
## Channel packing matches paint_mural_image: R = primary pigment, G = 3rd color, B = dark accent ink.
static func paint_hero_medallion_image(seed_val: int, sz := SZ) -> Image:
	var h := KRand.hash_ints(8821, [seed_val])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 149))
	var fsz := float(sz)
	var buf_col := PackedFloat32Array()
	var buf_third := PackedFloat32Array()
	var buf_dark := PackedFloat32Array()
	buf_col.resize(sz * sz)
	buf_third.resize(sz * sz)
	buf_dark.resize(sz * sz)

	var hc := Vector2(fsz * 0.5, fsz * 0.5)
	var r_rim := 174.0
	var scheme := absi(seed_val) % 3
	var heart_kind := absi(seed_val) % 4
	var rot := float(u.call(2)) * TAU

	var d0 := buf_col if _ring_is_col(scheme, 0) else buf_dark
	var d1 := buf_col if _ring_is_col(scheme, 1) else buf_dark
	var d2 := buf_col if _ring_is_col(scheme, 2) else buf_dark
	var d3 := buf_col if _ring_is_col(scheme, 3) else buf_dark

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

	# 4) Monumental outer Pre-IE scallop crown (8 rim-flush crests) + 8 web-socket stubs
	for k in range(8):
		var ang := float(k) * (TAU / 8.0)
		_pre_ie_node_crest(buf_third, d0, buf_dark, sz, sz, hc, r_rim, ang, 46.0, 74.0, (k + scheme) % 3, false)
		var sa := (float(k) + 0.5) * (TAU / 8.0)
		var sdir := Vector2(cos(sa), sin(sa))
		var p0 := hc + sdir * (r_rim - 1.0)
		var p2 := hc + sdir * (r_rim + 34.0)
		var s_rails := buf_dark if k % 2 == 0 else buf_col
		_ribbon_bezier(s_rails, buf_third, sz, sz, p0, (p0 + p2) * 0.5, p2, 6.5, 3.2, 4)

	return _pack_mural_image(buf_col, buf_third, buf_dark, sz)


static func hero_medallion_array_tex(variants := 4) -> Texture2DArray:
	var key := "hero_medallion_array_" + str(variants)
	if _cache.has(key):
		return _cache[key]
	var imgs: Array[Image] = []
	for i in range(variants):
		imgs.append(paint_hero_medallion_image(i, SZ))
	var arr := Texture2DArray.new()
	arr.create_from_images(imgs)
	_cache[key] = arr
	return arr


static func mural_array_tex(variants := 8) -> Texture2DArray:
	var key := "mural_branching_v2_" + str(variants)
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
