extends RefCounted
## EREWHON IZIZ EMBASSY GEOMETRY ADAPTER OVER sanctum/sn_kit.gd.
## Citadel & Black Ninth Craft Rules:
##   - cyl() is ALWAYS vertical Y-axis (never use cyl for horizontal pipes; use hrod/bx/beam!).
##   - wall() sets nosill=true, orders=0, and overlays proud dressed sandstone/orange jamb pilasters,
##     window sills, lintels & 10-segment smooth curved voussoir arches (ZERO coplanar, ZERO sky pinholes!).
##   - stair_flight() lays visual treads over one continuous inclined sol_hull ramp collider (WalkAudit clean!).
##   - slab_cut() splits every slab/terrain/water volume across BOTH orthographic section cuts
##     (E-W CUT_Z = -10.0 and N-S CUT_X = +32.0) with optional non-coplanar backing strips for LookAudit holes=0!
##   - glass_vitrine() ALWAYS builds 4 separate thin vertical glass panes + opaque stiles (ZERO alpha self-sorting!).

var k: RefCounted = null

const CUT_Z := -10.0
const CUT_X := 32.0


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


func bx_rot(key: String, center: Vector3, size: Vector3, rot_rad: Vector3, solid := false) -> void:
	var h := size * 0.5
	var xf := Transform3D(Basis.from_euler(rot_rad), center)
	k.call("push", xf)
	if solid:
		k.call("sb", key, -h.x, -h.y, -h.z, h.x, h.y, h.z)
	else:
		k.call("bx", key, -h.x, -h.y, -h.z, h.x, h.y, h.z)
	k.call("pop")


## Solid beam/rod between any two 3D points (safe for horizontal/diagonal pipes, crane cables, braces!).
func beam(key: String, p0: Vector3, p1: Vector3, w: float, h := -1.0, solid := false) -> void:
	var dv := p1 - p0
	var L := dv.length()
	if L < 0.005:
		return
	var hh := w if h < 0.0 else h
	var dir := dv / L
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.96 else Vector3.RIGHT
	var side := dir.cross(up).normalized()
	var real_up := dir.cross(side).normalized()
	var b := Basis(side, real_up, dir)
	var mid := (p0 + p1) * 0.5
	k.call("push", Transform3D(b, mid))
	if solid:
		k.call("sb", key, -w * 0.5, -hh * 0.5, -L * 0.5, w * 0.5, hh * 0.5, L * 0.5)
	else:
		k.call("bx", key, -w * 0.5, -hh * 0.5, -L * 0.5, w * 0.5, hh * 0.5, L * 0.5)
	k.call("pop")


## Split a horizontal slab cleanly across z = CUT_Z and/or x = CUT_X so BOTH orthographic
## section cuts render airtight opaque cross-sections with ZERO sky slits and ZERO coplanar faces.
func slab_cut(key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, solid := true, split_x := true, split_z := true, seam_cap_dy := 0.0) -> void:
	var xs: Array[Array] = []
	if split_x and x0 < CUT_X - 0.05 and x1 > CUT_X + 0.05:
		xs.append([x0, CUT_X - 0.002])
		xs.append([CUT_X + 0.002, x1])
	else:
		xs.append([x0, x1])
	var zs: Array[Array] = []
	if split_z and z0 < CUT_Z - 0.05 and z1 > CUT_Z + 0.05:
		zs.append([z0, CUT_Z - 0.002])
		zs.append([CUT_Z + 0.002, z1])
	else:
		zs.append([z0, z1])
	var cy := (y0 + y1) * 0.5
	var sy := y1 - y0
	for xr: Array in xs:
		for zr: Array in zs:
			var ax0 := float(xr[0]); var ax1 := float(xr[1])
			var az0 := float(zr[0]); var az1 := float(zr[1])
			bx(key, Vector3((ax0 + ax1) * 0.5, cy, (az0 + az1) * 0.5), Vector3(ax1 - ax0, sy, az1 - az0), solid)
	if absf(seam_cap_dy) > 0.005:
		var cap_h := 0.10
		var cap_y := (y1 + seam_cap_dy + cap_h * 0.5) if seam_cap_dy > 0.0 else (y0 + seam_cap_dy - cap_h * 0.5)
		if xs.size() == 2:
			bx(key, Vector3(CUT_X, cap_y, (z0 + z1) * 0.5), Vector3(0.32, cap_h, z1 - z0 - 0.06), false)
		if zs.size() == 2:
			var cap_y2 := cap_y + (0.04 if seam_cap_dy > 0.0 else -0.04)
			bx(key, Vector3((x0 + x1) * 0.5, cap_y2, CUT_Z), Vector3(x1 - x0 - 0.06, cap_h, 0.32), false)


## STRICTLY VERTICAL Y-AXIS CYLINDER (closed top & bottom; NEVER use for horizontal pipes!).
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


## Horizontal cylinder along X or Z (built via pushed vertical lathe -> clean closed ends & normals!).
func hcyl(key: String, center: Vector3, r: float, length: float, axis := "x", segs := 14, solid := false) -> void:
	var b := Basis(Vector3.UP, -Vector3.RIGHT, Vector3.BACK) if axis == "x" else Basis(Vector3.RIGHT, Vector3.BACK, -Vector3.UP)
	k.call("push", Transform3D(b, center))
	cyl(key, Vector3.ZERO, r, length, segs, false)
	k.call("pop")
	if solid:
		var sz := Vector3(length, r * 2.0, r * 2.0) if axis == "x" else Vector3(r * 2.0, r * 2.0, length)
		k.call("sol_box", center.x - sz.x * 0.5, center.y - sz.y * 0.5, center.z - sz.z * 0.5,
			center.x + sz.x * 0.5, center.y + sz.y * 0.5, center.z + sz.z * 0.5)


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


## Battered Art-Deco Iziz masonry pier with stepped plinth, fluted shaft & gilt/orange collar capital.
func battered_pier(body_k: String, trim_k: String, base_pos: Vector3, w_bot: float, w_top: float, h: float, solid := true) -> void:
	var plinth_h := minf(0.45, h * 0.12)
	var cap_h := minf(0.32, h * 0.09)
	bx(trim_k, base_pos + Vector3(0.0, plinth_h * 0.5, 0.0), Vector3(w_bot + 0.14, plinth_h, w_bot + 0.14), solid)
	var tiers := 3
	var shaft_h := h - plinth_h - cap_h
	var th := shaft_h / float(tiers)
	var f_w := maxf(0.08, w_top * 0.14)
	for ti in tiers:
		var u := float(ti) / float(tiers)
		var ww := lerpf(w_bot, w_top, u)
		var cy := base_pos.y + plinth_h + (float(ti) + 0.5) * th
		bx(body_k, Vector3(base_pos.x, cy, base_pos.z), Vector3(ww, th - 0.01, ww), solid)
		# Art Deco vertical flute strictly proud of THIS tier's width (ZERO coplanar overlap!)
		for s: float in [-1.0, 1.0]:
			bx(trim_k, Vector3(base_pos.x + s * (ww * 0.5 + 0.03), cy, base_pos.z), Vector3(0.04, th - 0.04, f_w), false)
			bx(trim_k, Vector3(base_pos.x, cy, base_pos.z + s * (ww * 0.5 + 0.03)), Vector3(f_w, th - 0.04, 0.04), false)
	bx(trim_k, base_pos + Vector3(0.0, h - cap_h * 0.5, 0.0), Vector3(w_top + 0.18, cap_h, w_top + 0.18), false)


## Carved oiled-hardwood jettied corbel bracket supporting overhanging upper galleries.
func jettied_corbel(wood_k: String, base_pos: Vector3, dir_xz: Vector2, reach: float, drop: float, width := 0.24) -> void:
	var d := dir_xz.normalized()
	var n := Vector2(d.y, -d.x)
	var b := Basis(Vector3(n.x, 0.0, n.y), Vector3.UP, Vector3(d.x, 0.0, d.y))
	k.call("push", Transform3D(b, base_pos))
	for i in 3:
		var t := float(i + 1) / 3.0
		var r_i := reach * t
		var y_i := -drop * (1.0 - t) - (drop / 6.0)
		k.call("bx", wood_k, -width * 0.5, y_i - drop / 6.0, 0.0, width * 0.5, y_i + drop / 6.0, r_i)
	k.call("pop")


## Four-pane glass display vitrine (4 SEPARATE thin vertical panes + opaque wood/brass stiles -> ZERO self-sorting!).
func glass_vitrine(base_k: String, frame_k: String, glass_k: String, base_pos: Vector3, w: float, d: float, ped_h: float, case_h: float, solid := true) -> void:
	bx(base_k, base_pos + Vector3(0.0, ped_h * 0.5, 0.0), Vector3(w, ped_h, d), solid)
	bx(frame_k, base_pos + Vector3(0.0, ped_h + 0.03, 0.0), Vector3(w + 0.06, 0.06, d + 0.06), false)
	var y_mid := base_pos.y + ped_h + 0.06 + case_h * 0.5
	var stile := 0.045
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			bx(frame_k, Vector3(base_pos.x + sx * (w * 0.5 - 0.02), y_mid, base_pos.z + sz * (d * 0.5 - 0.02)), Vector3(stile, case_h, stile), false)
	bx(frame_k, Vector3(base_pos.x, base_pos.y + ped_h + 0.09 + case_h, base_pos.z), Vector3(w + 0.06, 0.06, d + 0.06), false)
	# Four separate thin vertical glass panes recessed cleanly inside stiles!
	var gw := w - 0.10; var gd := d - 0.10; var gh := case_h - 0.06
	bx(glass_k, Vector3(base_pos.x, y_mid, base_pos.z + d * 0.5 - 0.025), Vector3(gw, gh, 0.014), false)
	bx(glass_k, Vector3(base_pos.x, y_mid, base_pos.z - d * 0.5 + 0.025), Vector3(gw, gh, 0.014), false)
	bx(glass_k, Vector3(base_pos.x + w * 0.5 - 0.025, y_mid, base_pos.z), Vector3(0.014, gh, gd), false)
	bx(glass_k, Vector3(base_pos.x - w * 0.5 + 0.025, y_mid, base_pos.z), Vector3(0.014, gh, gd), false)
	if solid:
		k.call("sol_box", base_pos.x - w * 0.5, base_pos.y + ped_h, base_pos.z - d * 0.5,
			base_pos.x + w * 0.5, base_pos.y + ped_h + case_h + 0.12, base_pos.z + d * 0.5)


## Visual stepped flight over one continuous smooth inclined sol_hull ramp collider!
func stair_flight(key: String, p_start: Vector3, p_end: Vector3, width: float, risers: int, nosing_k := "") -> void:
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
		if i == risers - 1:
			top_y -= (0.012 if step_h < 0.0 else 0.008)
		var tread_th := maxf(0.18, absf(step_h) + 0.06)
		var sz := Vector3(step_len + 0.02, tread_th, width) if along_x else Vector3(width, tread_th, step_len + 0.02)
		bx(key, Vector3(px, top_y - tread_th * 0.5, pz), sz, false)
		if nosing_k != "" and not (step_h < 0.0 and i == risers - 1):
			var lead_t := float(i) / float(risers)
			var nx := lerpf(p_start.x, p_end.x, lead_t)
			var nz := lerpf(p_start.z, p_end.z, lead_t)
			var nsz := Vector3(0.035, 0.024, width - 0.04) if along_x else Vector3(width - 0.04, 0.024, 0.035)
			bx(nosing_k, Vector3(nx, top_y + 0.006, nz), nsz, false)
	var p0_l := Vector3(p_start.x - side2.x, p_start.y, p_start.z - side2.y)
	var p0_r := Vector3(p_start.x + side2.x, p_start.y, p_start.z + side2.y)
	var p1_l := Vector3(p_end.x - side2.x,   p_end.y,   p_end.z - side2.y)
	var p1_r := Vector3(p_end.x + side2.x,   p_end.y,   p_end.z + side2.y)
	var drop := Vector3(0.0, -0.32, 0.0)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Centered double-sided wall with dressed stone/orange architraves, sills & smooth 10-voussoir curved arches!
## Pass `under = true` ONLY for an upper wall standing over a stairwell/void; leave false on walls resting on floors.
func wall(key: String, p0: Vector3, p1: Vector3, h: float, thick: float, ops: Array = [], under := false, trim_override := "") -> void:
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
				op["rise"] = minf(0.58, float(op.get("w", 2.0)) * 0.28)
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
	if bool(under):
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

	# Dressed architectural jambs, sills, lintels & smooth overlapping 10-voussoir curved arch rings
	var trim_k := trim_override if trim_override != "" else ("iz.ashlar.d" if key == "iz.vault.stone" else ("iz.orange.d" if key == "iz.sand" else "iz.trav"))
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
		for sx: float in [-1.0, 1.0]:
			var jp := c_base + d3 * (sx * (ow * 0.5 + 0.07)) + Vector3(0.0, j_bot + j_h * 0.5, 0.0)
			k.call("push", Transform3D(wall_basis, jp))
			k.call("bx", trim_k, -0.09, -j_h * 0.5, -td * 0.5, 0.09, j_h * 0.5, td * 0.5)
			k.call("pop")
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
					var out_v := Vector2(side * absf(seg_v.y), absf(seg_v.x)).normalized()
					var v_pos := c_base + d3 * (qm.x + out_v.x * 0.08) + Vector3(0.0, qm.y + out_v.y * 0.08, 0.0)
					var v_basis := wall_basis * Basis(Vector3.BACK, ang)
					var v_td := td + 0.014 + float(si % 2) * 0.012
					k.call("push", Transform3D(v_basis, v_pos))
					k.call("bx", trim_k, -seg_l * 0.5, -0.12, -v_td * 0.5, seg_l * 0.5, 0.12, v_td * 0.5)
					k.call("pop")
			var kp := c_base + Vector3(0.0, oy + oh + 0.08, 0.0)
			k.call("push", Transform3D(wall_basis, kp))
			k.call("bx", "iz.orange" if trim_k != "iz.orange" else "iz.gilt.m", -0.14, -0.13, -(td * 0.5 + 0.026), 0.14, 0.15, td * 0.5 + 0.026)
			k.call("pop")
