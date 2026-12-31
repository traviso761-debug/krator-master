extends RefCounted
## SEKRIḌ CRIMSON MONASTERY GEOMETRY ADAPTER OVER sanctum/sn_kit.gd (2026-12-30).
## Translates centered boxes, vertical Y-axis cylinders, lathes, smooth-collider stair flights,
## pointed-arch colonnades, and centered double-sided walls directly into sn_kit buffers.
## INVARIANT: cyl() is ALWAYS vertical Y-axis (never used for horizontal bars/pipes!).

var k: RefCounted = null


func _init(sn_kit: RefCounted) -> void:
	k = sn_kit


func bx(key: String, center: Vector3, size: Vector3, solid := false) -> void:
	var h := size * 0.5
	var x0 := center.x - h.x; var y0 := center.y - h.y; var z0 := center.z - h.z
	var x1 := center.x + h.x; var y1 := center.y + h.y; var z1 := center.z + h.z
	if solid:
		k.call("sb", key, x0, y0, z0, x1, y1, z1)
	else:
		k.call("bx", key, x0, y0, z0, x1, y1, z1)


## Vertical Y-axis closed cylinder (ALWAYS vertical; NEVER use for horizontal pipes!).
func cyl(key: String, center: Vector3, r: float, h: float, segs := 14, solid := false) -> void:
	var y0 := center.y - h * 0.5
	var y1 := center.y + h * 0.5
	var prof := PackedVector2Array([
		Vector2(0.0, y0), Vector2(r, y0), Vector2(r, y0),
		Vector2(r, y1), Vector2(r, y1), Vector2(0.0, y1),
	])
	k.call("lathe_at", key, Vector2(center.x, center.z), prof, maxi(segs, 6))
	if solid:
		k.call("sol_cyl", center, r, h)


func lathe_at(key: String, c: Vector2, prof: Array, segs := 18, base_y := 0.0) -> void:
	var pva := PackedVector2Array()
	if not prof.is_empty():
		var first: Vector2 = prof[0]
		pva.append(Vector2(0.0, base_y + first.y))
		for pt_v: Variant in prof:
			var pt: Vector2 = pt_v
			pva.append(Vector2(pt.x, base_y + pt.y))
		var last: Vector2 = prof[prof.size() - 1]
		pva.append(Vector2(0.0, base_y + last.y))
	k.call("lathe_at", key, c, pva, maxi(segs, 6))


## Visual stepped flight over one continuous smooth inclined sol_hull ramp collider!
## Guarantees smooth walking for CharacterBody3D AND WalkAudit (_goes every 6 cm <= FLAT).
func stair_flight(key: String, p_start: Vector3, p_end: Vector3, width: float, risers: int) -> void:
	var dv := p_end - p_start
	var horiz := Vector2(dv.x, dv.z)
	var L := horiz.length()
	if L < 0.05 or risers < 1:
		return
	var dir2 := horiz / L
	var side2 := Vector2(-dir2.y, dir2.x) * (width * 0.5)
	var step_len := L / float(risers)
	var step_h := dv.y / float(risers)
	var along_x := absf(dir2.x) >= absf(dir2.y)
	for i in risers:
		var t := (float(i) + 0.5) / float(risers)
		var px := lerpf(p_start.x, p_end.x, t)
		var pz := lerpf(p_start.z, p_end.z, t)
		var top_y := p_start.y + step_h * float(i + 1)
		var tread_th := maxf(0.18, absf(step_h) + 0.06)
		var sz := Vector3(step_len + 0.04, tread_th, width) if along_x else Vector3(width, tread_th, step_len + 0.04)
		bx(key, Vector3(px, top_y - tread_th * 0.5, pz), sz, false)
	var p0_l := Vector3(p_start.x - side2.x, p_start.y, p_start.z - side2.y)
	var p0_r := Vector3(p_start.x + side2.x, p_start.y, p_start.z + side2.y)
	var p1_l := Vector3(p_end.x - side2.x,   p_end.y,   p_end.z - side2.y)
	var p1_r := Vector3(p_end.x + side2.x,   p_end.y,   p_end.z + side2.y)
	var drop := Vector3(0.0, -0.32, 0.0)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Centered double-sided wall with crisp smooth arch voussoirs, jambs & sills (ZERO pinhole leaks, ZERO stair-stepped intrados!).
func wall(key: String, p0: Vector3, p1: Vector3, h: float, thick: float, ops: Array = [], under := false) -> void:
	var a2 := Vector2(p0.x, p0.z)
	var b2 := Vector2(p1.x, p1.z)
	var dv := b2 - a2
	var L := dv.length()
	if L < 0.01:
		return
	var d := dv / L
	var nn := Vector2(-d.y, d.x)
	var mid := (a2 + b2) * 0.5
	var a_off := a2 + nn * (thick * 0.5)
	var b_off := b2 + nn * (thick * 0.5)
	var at_pt := mid + nn * (thick + 4.0)
	var y0 := p0.y
	var y1 := p0.y + h
	var fixed_ops: Array = []
	for op_v: Variant in ops:
		var op: Dictionary = (op_v as Dictionary).duplicate()
		if op.has("u") and not op.has("s"):
			op["s"] = float(op["u"])
		var rel_y := float(op.get("y", 0.0))
		op["y"] = y0 + rel_y
		op["nosill"] = true
		if str(op.get("head", "flat")) == "point":
			if not op.has("rise"):
				op["rise"] = minf(0.55, float(op.get("w", 2.0)) * 0.28)
			op["head"] = "lancet"
			op["n"] = 10
			op["even"] = true
		fixed_ops.append(op)
	var opt := {
		"at": at_pt,
		"back": true,
		"solid": true,
		"orders": 0,
	}
	k.call("wall", key, a_off, b_off, thick, y0, y1, fixed_ops, opt)
	var n3 := Vector3(nn.x, 0.0, nn.y)
	var d3 := Vector3(d.x, 0.0, d.y)
	var p_a0 := Vector3(a_off.x, y1, a_off.y)
	var p_b0 := Vector3(b_off.x, y1, b_off.y)
	var p_b1 := p_b0 - n3 * thick
	var p_a1 := p_a0 - n3 * thick
	k.call("quad", key, p_a0, p_b0, p_b1, p_a1, Vector3.UP)
	# Underside cap only when asked (opt "under": true, a wall hung over a stairwell). A cap on a wall standing
	# on a floor is coplanar with every plinth and crossing wall there, and across a doorway it shows as a back face.
	if bool(under):
		# Split round floor-level doorways, where the cap would be seen from the floor above as a back face.
		var gaps: Array = []
		for op_v: Variant in fixed_ops:
			var opd: Dictionary = op_v
			if float(opd["y"]) - y0 <= 0.05:
				gaps.append(Vector2(float(opd["s"]) - float(opd["w"]) * 0.5, float(opd["s"]) + float(opd["w"]) * 0.5))
		gaps.sort_custom(func(ga: Vector2, gb: Vector2) -> bool: return ga.x < gb.x)
		var spans: Array = []
		var cur := 0.0
		for g_v: Variant in gaps:
			var g: Vector2 = g_v
			if g.x > cur + 0.01:
				spans.append(Vector2(cur, minf(g.x, L)))
			cur = maxf(cur, g.y)
		if cur < L - 0.01:
			spans.append(Vector2(cur, L))
		for sp_v: Variant in spans:
			var sp2: Vector2 = sp_v
			var ca := a_off + d * sp2.x
			var cb := a_off + d * sp2.y
			var b_a0 := Vector3(ca.x, y0, ca.y)
			var b_b0 := Vector3(cb.x, y0, cb.y)
			var b_b1 := b_b0 - n3 * thick
			var b_a1 := b_a0 - n3 * thick
			k.call("quad", key, b_a1, b_b1, b_b0, b_a0, Vector3.DOWN)

	# Architectural stone/masonry architraves, sills & smooth overlapping 10-voussoir curved arch rings
	# (Protrudes 4 cm proud of both wall faces -> ZERO coplanar faces, ZERO sky pinhole leaks, smooth intrados!)
	var trim_k := "sk.basalt.d" if key.begins_with("sk.basalt") else "sk.sand"
	var wall_basis := Basis(d3, Vector3.UP, n3)
	var td := thick + 0.08
	for op_i in fixed_ops.size():
		var op: Dictionary = fixed_ops[op_i]
		var su := float(op["s"])
		var ow := float(op["w"])
		var oh := float(op["h"])
		var oy := float(op["y"])
		var is_win := (oy - y0) > 0.25
		var is_arch := str(op.get("head", "flat")) != "flat"
		var rise := float(op.get("rise", 0.0)) if is_arch else 0.0
		var spring_y := oy + oh - rise
		var j_bot := maxf(y0 + 0.03, oy)
		var j_h := maxf(0.20, spring_y - j_bot)
		var c_base := Vector3(a2.x, 0.0, a2.y) + d3 * su
		# Left & right dressed stone jamb pilasters
		for sx: float in [-1.0, 1.0]:
			var jp := c_base + d3 * (sx * (ow * 0.5 + 0.07)) + Vector3(0.0, j_bot + j_h * 0.5, 0.0)
			k.call("push", Transform3D(wall_basis, jp))
			k.call("bx", trim_k, -0.09, -j_h * 0.5, -td * 0.5, 0.09, j_h * 0.5, td * 0.5)
			k.call("pop")
		# Projecting stone sill under every window
		if is_win:
			var sp := c_base + Vector3(0.0, oy - 0.03, 0.0)
			k.call("push", Transform3D(wall_basis, sp))
			k.call("bx", trim_k, -(ow * 0.5 + 0.20), -0.06, -(td * 0.5 + 0.03), ow * 0.5 + 0.20, 0.05, td * 0.5 + 0.03)
			k.call("pop")
		if not is_arch:
			var lp := c_base + Vector3(0.0, oy + oh + 0.06, 0.0)
			k.call("push", Transform3D(wall_basis, lp))
			k.call("bx", trim_k, -(ow * 0.5 + 0.20), -0.09, -(td * 0.5 + 0.01), ow * 0.5 + 0.20, 0.09, td * 0.5 + 0.01)
			k.call("pop")
		else:
			# Smooth 10-segment pointed-arch voussoir collar overlapping the lancet cutout cleanly!
			var hw := ow * 0.5
			for side: float in [-1.0, 1.0]:
				var segs := 5
				for si in segs:
					var t0 := float(si) / float(segs)
					var t1 := float(si + 1) / float(segs)
					var f0 := 1.0 - pow(t0, 1.7)
					var f1 := 1.0 - pow(t1, 1.7)
					var q0 := Vector2(side * hw * f0, spring_y + rise * t0)
					var q1 := Vector2(side * hw * f1, spring_y + rise * t1)
					var qm := (q0 + q1) * 0.5
					var seg_v := q1 - q0
					var seg_l := seg_v.length() + 0.09
					var ang := atan2(seg_v.y, seg_v.x)
					# Outward radial normal away from arch center (shifts voussoir into spandrel, overlapping steps cleanly!)
					var out_v := Vector2(side * absf(seg_v.y), absf(seg_v.x)).normalized()
					var v_pos := c_base + d3 * (qm.x + out_v.x * 0.08) + Vector3(0.0, qm.y + out_v.y * 0.08, 0.0)
					var v_basis := wall_basis * Basis(Vector3.BACK, ang)
					var v_td := td + 0.014 + float(si % 2) * 0.012 # proud of jambs & staggered -> ZERO coplanar pairs!
					k.call("push", Transform3D(v_basis, v_pos))
					k.call("bx", trim_k, -seg_l * 0.5, -0.12, -v_td * 0.5, seg_l * 0.5, 0.12, v_td * 0.5)
					k.call("pop")
			# Dressed keystone capping the pointed apex cleanly
			var kp := c_base + Vector3(0.0, oy + oh + 0.08, 0.0)
			k.call("push", Transform3D(wall_basis, kp))
			k.call("bx", trim_k, -0.13, -0.12, -(td * 0.5 + 0.022), 0.13, 0.14, td * 0.5 + 0.022)
			k.call("pop")

