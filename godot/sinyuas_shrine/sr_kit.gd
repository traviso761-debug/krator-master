extends RefCounted
## SINYUAS-RILZ MOVING REED SHRINE GEOMETRY ADAPTER OVER sanctum/sn_kit.gd (2026-12-30).
## Supports:
##   - Centered boxes (bx), vertical Y-axis cylinders (cyl — NEVER horizontal!), lathes (lathe_at)
##   - Smooth-collider stair flights (stair_flight) and inclined gangplank/entry ramps (sloped_ramp)
##   - Centered double-sided walls (wall, nosill:true -> 0 threshold Z-fighting)
##   - Oriented 3D tubes (tube) & bent parabolic Mudhif reed-bundle ribs (parabolic_rib)
##   - Double-sided parabolic reed-thatch vault sheets (parabolic_vault_bay) with optional skylight oculus!
## INVARIANT: cyl() is ALWAYS vertical Y-axis; horizontal or curved reed bundles use tube()!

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


## Vertical Y-axis closed cylinder (ALWAYS vertical; NEVER use for horizontal pipes/reed bundles!).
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


## Smooth oriented round bundle / beam / rope along arbitrary 3D points (works horizontally, diagonally, or arched!).
func tube(key: String, pts: PackedVector3Array, r: Variant, segs := 10, caps := true) -> void:
	if pts.size() < 2:
		return
	k.call("tube", key, pts, r, maxi(segs, 6), caps)


## Straight oriented cylinder/reed bundle from p0 to p1 (any 3D direction!).
func rod(key: String, p0: Vector3, p1: Vector3, r0: float, r1 := -1.0, segs := 10, caps := true) -> void:
	var rr1 := r0 if r1 < 0.0 else r1
	var mid := (p0 + p1) * 0.5
	var pts := PackedVector3Array([p0, mid, p1])
	var rads: Array = [r0, (r0 + rr1) * 0.5, rr1]
	k.call("tube", key, pts, rads, maxi(segs, 6), caps)


## Parabolic bent-reed Mudhif structural arch rib spanning [-half_span, +half_span] in X at z_pos!
## Smooth tapering bundled reed silhouette + concentric braided hemp-and-indigo collar lashings!
func parabolic_rib(key: String, lash_key: String, z_pos: float, base_y: float, half_span: float, apex_h: float, r_base := 0.42, r_apex := 0.24, segs := 22) -> void:
	var pts := PackedVector3Array()
	var rads: Array = []
	for i in segs + 1:
		var u := -1.0 + 2.0 * float(i) / float(segs)   # -1 .. +1
		var x := u * half_span
		var y := base_y + apex_h * (1.0 - u * u)
		pts.append(Vector3(x, y, z_pos))
		var r := lerpf(r_apex, r_base, u * u)
		rads.append(r)
	k.call("tube", key, pts, rads, 12, true)
	# Concentric braided hemp-and-indigo collar lashings every 2 steps along the parabolic arch!
	for li in range(2, segs, 2):
		var p_a := pts[maxi(li - 1, 0)]
		var p_m := pts[li]
		var p_b := pts[mini(li + 1, segs)]
		var tang := (p_b - p_a).normalized()
		var rr := float(rads[li]) + 0.032
		var lpts := PackedVector3Array([p_m - tang * 0.09, p_m, p_m + tang * 0.09])
		k.call("tube", lash_key, lpts, [rr * 0.94, rr, rr * 0.94], 12, true)


## Double-sided woven reed-thatch barrel bay arching cleanly between z0 and z1 outside the Mudhif ribs!
## Leaves optional open skylight oculus slot along the crest (u_open > 0) for sunlit shafts down into the nave!
func parabolic_vault_bay(key: String, z0: float, z1: float, base_y: float, half_span: float, apex_h: float, u_open := 0.0, segs := 20) -> void:
	if u_open <= 0.01:
		var row0 := PackedVector3Array()
		var row1 := PackedVector3Array()
		for i in segs + 1:
			var u := -1.0 + 2.0 * float(i) / float(segs)
			var x := u * half_span
			var y := base_y + apex_h * (1.0 - u * u)
			row0.append(Vector3(x, y, z0))
			row1.append(Vector3(x, y, z1))
		k.call("sheet", key, [row0, row1], false, 1.0, false)
		# Inner lining offset inward by 10 cm (0 coplanar risk, true vaulted thickness!)
		var in0 := PackedVector3Array()
		var in1 := PackedVector3Array()
		for i in segs + 1:
			var u := -1.0 + 2.0 * float(i) / float(segs)
			var x := u * (half_span - 0.12)
			var y := base_y + (apex_h - 0.12) * (1.0 - u * u)
			in0.append(Vector3(x, y, z0))
			in1.append(Vector3(x, y, z1))
		k.call("sheet", key, [in0, in1], false, -1.0, false)
	else:
		# Split into West & East vaulted flanks leaving a true open-sky reed-oculus slit at the crown!
		var half_s := maxi(segs / 2, 6)
		for side: float in [-1.0, 1.0]:
			var row0 := PackedVector3Array()
			var row1 := PackedVector3Array()
			var in0 := PackedVector3Array()
			var in1 := PackedVector3Array()
			var u_start := -1.0 if side < 0.0 else u_open
			var u_end := -u_open if side < 0.0 else 1.0
			for i in half_s + 1:
				var u := lerpf(u_start, u_end, float(i) / float(half_s))
				row0.append(Vector3(u * half_span, base_y + apex_h * (1.0 - u * u), z0))
				row1.append(Vector3(u * half_span, base_y + apex_h * (1.0 - u * u), z1))
				in0.append(Vector3(u * (half_span - 0.12), base_y + (apex_h - 0.12) * (1.0 - u * u), z0))
				in1.append(Vector3(u * (half_span - 0.12), base_y + (apex_h - 0.12) * (1.0 - u * u), z1))
			k.call("sheet", key, [row0, row1], false, 1.0, false)
			k.call("sheet", key, [in0, in1], false, -1.0, false)


## Smooth curved parabolic Mudhif end-wall tympanum conforming tightly INSIDE the parabolic arch
## with a clean central doorway opening (ZERO stepped rectangular blocks or protruding square ears!).
func parabolic_gable(key: String, z_pos: float, base_y: float, half_span: float, apex_h: float, thick := 0.30, door_w := 3.40, door_h := 2.65, segs := 28) -> void:
	var zf := z_pos + thick * 0.5
	var zb := z_pos - thick * 0.5
	var seg_w := (2.0 * half_span) / float(segs)
	var half_n := maxi(1, int(round((door_w * 0.5) / seg_w)))
	var hw := float(half_n) * seg_w
	for i in segs:
		var u0 := -1.0 + 2.0 * float(i) / float(segs)
		var u1 := -1.0 + 2.0 * float(i + 1) / float(segs)
		var x0 := u0 * half_span
		var x1 := u1 * half_span
		var y_top0 := base_y + apex_h * (1.0 - u0 * u0)
		var y_top1 := base_y + apex_h * (1.0 - u1 * u1)
		var xm := (x0 + x1) * 0.5
		var in_door := absf(xm) < hw - 0.001
		var y_bot := base_y + door_h if in_door else base_y
		if y_top0 <= y_bot + 0.04 and y_top1 <= y_bot + 0.04:
			continue
		var yt0 := maxf(y_top0, y_bot + 0.02)
		var yt1 := maxf(y_top1, y_bot + 0.02)
		# Front (+Z) & Back (-Z) double-sided vertical strips following exact parabolic profile!
		k.call("quad", key, Vector3(x0, y_bot, zf), Vector3(x1, y_bot, zf), Vector3(x1, yt1, zf), Vector3(x0, yt0, zf), Vector3(0.0, 0.0, 1.0))
		k.call("quad", key, Vector3(x1, y_bot, zb), Vector3(x0, y_bot, zb), Vector3(x0, yt0, zb), Vector3(x1, yt1, zb), Vector3(0.0, 0.0, -1.0))
		# Doorway soffit underside over the central opening!
		if in_door:
			k.call("quad", key, Vector3(x0, y_bot, zb), Vector3(x1, y_bot, zb), Vector3(x1, y_bot, zf), Vector3(x0, y_bot, zf), Vector3(0.0, -1.0, 0.0))
	# Flush doorway jamb returns & solid carved cedar door-posts sealing x = ±hw cleanly!
	k.call("quad", key, Vector3(-hw, base_y, zb), Vector3(-hw, base_y, zf), Vector3(-hw, base_y + door_h, zf), Vector3(-hw, base_y + door_h, zb), Vector3(1.0, 0.0, 0.0))
	k.call("quad", key, Vector3( hw, base_y, zf), Vector3( hw, base_y, zb), Vector3( hw, base_y + door_h, zb), Vector3( hw, base_y + door_h, zf), Vector3(-1.0, 0.0, 0.0))
	bx("sr.cedar.carv", Vector3(-hw, base_y + door_h * 0.5, z_pos), Vector3(0.16, door_h + 0.04, thick + 0.08), false)
	bx("sr.cedar.carv", Vector3( hw, base_y + door_h * 0.5, z_pos), Vector3(0.16, door_h + 0.04, thick + 0.08), false)
	k.call("sol_box", -half_span, base_y, zb - 0.04, -hw, base_y + 3.2, zf + 0.04)
	k.call("sol_box",  hw, base_y, zb - 0.04,  half_span, base_y + 3.2, zf + 0.04)
	# Criss-cross indigo-lashed reed lattice & golden Wave-Wheel sunburst rose framing the parabolic gable!
	var cy := base_y + 5.75
	for li in 5:
		var ang := -0.95 + float(li) * 0.475
		var rx := sin(ang) * 1.38
		var ry := cos(ang) * 1.38
		rod("sr.gilt" if li % 2 == 0 else "sr.lacq.teal", Vector3(-rx, cy - ry, zf + 0.06), Vector3(rx, cy + ry, zf + 0.06), 0.055, 0.055, 8, true)
	for ri in 16:
		var a0 := float(ri) * TAU / 16.0
		var a1 := float(ri + 1) * TAU / 16.0
		rod("sr.lacq.teal", Vector3(cos(a0) * 1.44, cy + sin(a0) * 1.44, zf + 0.06), Vector3(cos(a1) * 1.44, cy + sin(a1) * 1.44, zf + 0.06), 0.09, 0.09, 8, true)
		rod("sr.gilt",      Vector3(cos(a0) * 0.62, cy + sin(a0) * 0.62, zf + 0.09), Vector3(cos(a1) * 0.62, cy + sin(a1) * 0.62, zf + 0.09), 0.06, 0.06, 8, true)
	# Braided arched doorway trim following the entrance head
	rod("sr.lash.ind", Vector3(-hw - 0.14, base_y + door_h + 0.08, zf + 0.06), Vector3(hw + 0.14, base_y + door_h + 0.08, zf + 0.06), 0.09, 0.09, 8, true)


## Pitched double-sloped woven-thatch roof with overhanging cedar ridge & gable fascia (for shore sheds!).
func pitched_thatch_roof(thatch_key: String, trim_key: String, center: Vector3, span_x: float, span_z: float, ridge_h := 1.85, ridge_along_x := true) -> void:
	var hx := span_x * 0.5
	var hz := span_z * 0.5
	var y0 := center.y
	var y1 := center.y + ridge_h
	if ridge_along_x:
		var p_sw := Vector3(center.x - hx, y0, center.z + hz)
		var p_se := Vector3(center.x + hx, y0, center.z + hz)
		var p_nw := Vector3(center.x - hx, y0, center.z - hz)
		var p_ne := Vector3(center.x + hx, y0, center.z - hz)
		var r_w  := Vector3(center.x - hx, y1, center.z)
		var r_e  := Vector3(center.x + hx, y1, center.z)
		var ns := (p_se - p_sw).cross(r_w - p_sw).normalized()
		if ns.y < 0.0: ns = -ns
		var nn := (p_nw - p_ne).cross(r_e - p_ne).normalized()
		if nn.y < 0.0: nn = -nn
		k.call("quad", thatch_key, p_sw, p_se, r_e, r_w, ns)
		k.call("quad", thatch_key, p_ne, p_nw, r_w, r_e, nn)
		# Closed gable end triangles (West & East)
		k.call("quad", trim_key, p_nw, p_sw, r_w, r_w, Vector3(-1, 0, 0))
		k.call("quad", trim_key, p_se, p_ne, r_e, r_e, Vector3( 1, 0, 0))
		rod(trim_key, r_w + Vector3(-0.25, 0.04, 0.0), r_e + Vector3(0.25, 0.04, 0.0), 0.14, 0.14, 8, true)
	else:
		var p_sw := Vector3(center.x - hx, y0, center.z + hz)
		var p_se := Vector3(center.x + hx, y0, center.z + hz)
		var p_nw := Vector3(center.x - hx, y0, center.z - hz)
		var p_ne := Vector3(center.x + hx, y0, center.z - hz)
		var r_s  := Vector3(center.x, y1, center.z + hz)
		var r_n  := Vector3(center.x, y1, center.z - hz)
		var nw := (p_sw - p_nw).cross(r_n - p_nw).normalized()
		if nw.y < 0.0: nw = -nw
		var ne := (p_ne - p_se).cross(r_s - p_se).normalized()
		if ne.y < 0.0: ne = -ne
		k.call("quad", thatch_key, p_nw, p_sw, r_s, r_n, nw)
		k.call("quad", thatch_key, p_se, p_ne, r_n, r_s, ne)
		k.call("quad", trim_key, p_sw, p_se, r_s, r_s, Vector3(0, 0,  1))
		k.call("quad", trim_key, p_ne, p_nw, r_n, r_n, Vector3(0, 0, -1))
		rod(trim_key, r_n + Vector3(0.0, 0.04, -0.25), r_s + Vector3(0.0, 0.04, 0.25), 0.14, 0.14, 8, true)


## Open nautical post-and-rail cedar waterfront pier balustrade (solid collider -> leaks=0, open view to boats & water!).
func pier_rail(p0: Vector3, p1: Vector3, height := 1.02) -> void:
	var dv := p1 - p0
	var L := Vector2(dv.x, dv.z).length()
	if L < 0.2:
		return
	var posts := maxi(2, int(round(L / 2.8)) + 1)
	for i in posts:
		var t := float(i) / float(posts - 1)
		var pp := p0.lerp(p1, t)
		cyl("sr.cedar", pp + Vector3(0.0, height * 0.5, 0.0), 0.085, height, 8, false)
		bx("sr.cedar.carv", pp + Vector3(0.0, height + 0.04, 0.0), Vector3(0.20, 0.08, 0.20), false)
	# Crisp horizontal top cedar rail + mid indigo-lashed rope rail + low timber toe-curb!
	rod("sr.cedar",    p0 + Vector3(0.0, height - 0.04, 0.0), p1 + Vector3(0.0, height - 0.04, 0.0), 0.068, 0.068, 8, true)
	rod("sr.lash.ind", p0 + Vector3(0.0, height * 0.54, 0.0), p1 + Vector3(0.0, height * 0.54, 0.0), 0.036, 0.036, 8, true)
	rod("sr.cedar",    p0 + Vector3(0.0, 0.12, 0.0),          p1 + Vector3(0.0, 0.12, 0.0),          0.065, 0.065, 8, true)
	# Continuous invisible collider matching rail footprint so WalkAudit stays 100% leak-free!
	var min_x := minf(p0.x, p1.x) - 0.12
	var max_x := maxf(p0.x, p1.x) + 0.12
	var min_z := minf(p0.z, p1.z) - 0.12
	var max_z := maxf(p0.z, p1.z) + 0.12
	k.call("sol_box", min_x, p0.y, min_z, max_x, p0.y + height + 0.04, max_z)


## Smooth inclined cedar plank ramp with continuous sol_hull collider (for gangplanks & doorway transitions!).
func sloped_ramp(key: String, p_start: Vector3, p_end: Vector3, width: float, thick := 0.18, planks := 8) -> void:
	var dv := p_end - p_start
	var horiz := Vector2(dv.x, dv.z)
	var L := horiz.length()
	if L < 0.05:
		return
	var dir2 := horiz / L
	var side2 := Vector2(-dir2.y, dir2.x) * (width * 0.5)
	var p0_l := Vector3(p_start.x - side2.x, p_start.y, p_start.z - side2.y)
	var p0_r := Vector3(p_start.x + side2.x, p_start.y, p_start.z + side2.y)
	var p1_l := Vector3(p_end.x - side2.x,   p_end.y,   p_end.z - side2.y)
	var p1_r := Vector3(p_end.x + side2.x,   p_end.y,   p_end.z + side2.y)
	var drop := Vector3(0.0, -thick, 0.0)
	var n_up := (p1_l - p0_l).cross(p0_r - p0_l).normalized()
	if n_up.y < 0.0:
		n_up = -n_up
	# Top, bottom, and side faces of the sloped ramp deck
	k.call("quad", key, p0_l, p0_r, p1_r, p1_l, n_up)
	k.call("quad", key, p0_l + drop, p1_l + drop, p1_r + drop, p0_r + drop, -n_up)
	k.call("quad", key, p0_l + drop, p0_l, p1_l, p1_l + drop, Vector3(-side2.x, 0.0, -side2.y).normalized())
	k.call("quad", key, p0_r, p0_r + drop, p1_r + drop, p1_r, Vector3(side2.x, 0.0, side2.y).normalized())
	k.call("quad", key, p0_l + drop, p0_r + drop, p0_r, p0_l, Vector3(-dir2.x, 0.0, -dir2.y))
	k.call("quad", key, p1_r + drop, p1_l + drop, p1_l, p1_r, Vector3(dir2.x, 0.0, dir2.y))
	# Cross-cleat battens raised 1.2 cm cleanly above the inclined top deck for non-slip footing!
	for pi in range(1, planks):
		var t := float(pi) / float(planks)
		var c := p_start.lerp(p_end, t) + n_up * 0.018
		var along_x := absf(dir2.x) >= absf(dir2.y)
		var bsz := Vector3(0.07, 0.024, width - 0.14) if along_x else Vector3(width - 0.14, 0.024, 0.07)
		bx(key, c, bsz, false)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Visual stepped flight over one continuous smooth inclined sol_hull ramp collider!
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


## Centered double-sided wall with crisp openings (nosill:true prevents threshold Z-fighting!).
func wall(key: String, p0: Vector3, p1: Vector3, h: float, thick: float, ops: Array = []) -> void:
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
	var max_orders := 0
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
			if not op.has("n"):
				op["n"] = 36
			op["even"] = true
		max_orders = maxi(max_orders, int(op.get("orders", 0)))
		fixed_ops.append(op)
	var opt := {
		"at": at_pt,
		"back": true,
		"solid": true,
		"orders": mini(max_orders, 1),
		"od": minf(0.14, thick * 0.25),
		"os": 0.12,
	}
	k.call("wall", key, a_off, b_off, thick, y0, y1, fixed_ops, opt)
	var n3 := Vector3(nn.x, 0.0, nn.y)
	var p_a0 := Vector3(a_off.x, y1, a_off.y)
	var p_b0 := Vector3(b_off.x, y1, b_off.y)
	var p_b1 := p_b0 - n3 * thick
	var p_a1 := p_a0 - n3 * thick
	k.call("quad", key, p_a0, p_b0, p_b1, p_a1, Vector3.UP)


## Closed reed end-screen for a parabolic vault (y = base_y + apex_h * (1 - (x/half_span)^2)): strips drawn from a cut
## height up to the vault line, with y_mid for |x| < x_mid and y_side outside it (leaving a loft or doorway open below).
## Front, back, underside and the step returns are all drawn, with lashed reed battens on both faces.
func vault_end_screen(key: String, batten_key: String, z_pos: float, base_y: float, half_span: float, apex_h: float,
		x_mid: float, y_mid: float, y_side: float, thick := 0.24, segs := 32) -> void:
	var zf := z_pos + thick * 0.5
	var zb := z_pos - thick * 0.5
	var top := func(x: float) -> float:
		var u := x / half_span
		return base_y + apex_h * (1.0 - u * u)
	for i in segs:
		var x0 := -half_span + 2.0 * half_span * float(i) / float(segs)
		var x1 := -half_span + 2.0 * half_span * float(i + 1) / float(segs)
		# split segments at +-x_mid so each strip has one cut height
		var cuts: Array = [x0]
		for xm: float in [-x_mid, x_mid]:
			if xm > x0 + 0.001 and xm < x1 - 0.001:
				cuts.append(xm)
		cuts.append(x1)
		for ci in cuts.size() - 1:
			var a: float = cuts[ci]
			var b: float = cuts[ci + 1]
			var yc := y_mid if absf((a + b) * 0.5) < x_mid else y_side
			var ta: float = top.call(a)
			var tb: float = top.call(b)
			if ta <= yc + 0.02 and tb <= yc + 0.02:
				continue
			ta = maxf(ta, yc + 0.02)
			tb = maxf(tb, yc + 0.02)
			k.call("quad", key, Vector3(a, yc, zf), Vector3(b, yc, zf), Vector3(b, tb, zf), Vector3(a, ta, zf), Vector3(0.0, 0.0, 1.0))
			k.call("quad", key, Vector3(b, yc, zb), Vector3(a, yc, zb), Vector3(a, ta, zb), Vector3(b, tb, zb), Vector3(0.0, 0.0, -1.0))
			k.call("quad", key, Vector3(a, yc, zb), Vector3(b, yc, zb), Vector3(b, yc, zf), Vector3(a, yc, zf), Vector3(0.0, -1.0, 0.0))
	# step returns at +-x_mid between the two cut heights (face outward, toward the lower side)
	var lo := minf(y_mid, y_side)
	var hi := minf(maxf(y_mid, y_side), top.call(x_mid))
	if hi > lo + 0.02:
		# (drawn for y_mid > y_side: the side panels' inner edges face the middle, as the gable's jambs)
		k.call("quad", key, Vector3(-x_mid, lo, zb), Vector3(-x_mid, lo, zf), Vector3(-x_mid, hi, zf), Vector3(-x_mid, hi, zb), Vector3(1.0, 0.0, 0.0))
		k.call("quad", key, Vector3(x_mid, lo, zf), Vector3(x_mid, lo, zb), Vector3(x_mid, hi, zb), Vector3(x_mid, hi, zf), Vector3(-1.0, 0.0, 0.0))
	# vertical lashed reed battens on both faces, and a braided sill along each cut edge
	var nb := 9
	for bi in nb:
		var x := -half_span * 0.86 + 2.0 * half_span * 0.86 * float(bi) / float(nb - 1)
		var yc2 := y_mid if absf(x) < x_mid else y_side
		var t2: float = top.call(x) - 0.12
		if t2 <= yc2 + 0.25:
			continue
		for zz: float in [zf + 0.05, zb - 0.05]:
			rod(batten_key, Vector3(x, yc2 + 0.04, zz), Vector3(x, t2, zz), 0.045, 0.045, 6, true)
	for zz: float in [zf + 0.06, zb - 0.06]:
		rod("sr.lash.ind", Vector3(-minf(x_mid, sqrt(maxf(0.0, 1.0 - (y_mid - base_y) / apex_h)) * half_span) + 0.05, y_mid + 0.05, zz),
			Vector3(minf(x_mid, sqrt(maxf(0.0, 1.0 - (y_mid - base_y) / apex_h)) * half_span) - 0.05, y_mid + 0.05, zz), 0.06, 0.06, 8, true)
