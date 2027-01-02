extends RefCounted
## BLAKHED MEETING GROUNDS GEOMETRY ADAPTER OVER sanctum/sn_kit.gd (2027-01-02).
## Provides Citadel & Black Ninth structural primitives with ZERO coplanar faces & ZERO hollow lathes:
##   - bx(), cyl() (ALWAYS vertical Y-axis), lathe_at(), tube(), rod()
##   - stair_flight() (stepped stone/timber treads over smooth continuous sol_hull ramp)
##   - wall() (double-sided masonry wall with nosill:true & solid colliders)
##   - gable_turf_roof() (pitched mossy turf roof, inner timber soffit, A-frame trusses,
##     solid drystone gable tympana, ridge boulders & braided gale-cables anchored to deadmen!)
##   - corbeled_dome() (concentric stepped rim-slate corbeled dome converging to a zenith oculus!)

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


## Vertical Y-axis closed cylinder (ALWAYS vertical; NEVER use for horizontal cables/beams!).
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


func lathe_at(key: String, c: Vector2, prof: Array, segs := 18, base_y := 0.0, solid := false) -> void:
	var pva := PackedVector2Array()
	var max_r := 0.0
	var min_y := INF
	var max_y := -INF
	if not prof.is_empty():
		var first: Vector2 = prof[0]
		pva.append(Vector2(0.0, base_y + first.y))
		for pt_v: Variant in prof:
			var pt: Vector2 = pt_v
			var py := base_y + pt.y
			pva.append(Vector2(pt.x, py))
			max_r = maxf(max_r, pt.x)
			min_y = minf(min_y, py)
			max_y = maxf(max_y, py)
		var last: Vector2 = prof[prof.size() - 1]
		pva.append(Vector2(0.0, base_y + last.y))
	k.call("lathe_at", key, c, pva, maxi(segs, 6))
	if solid and max_r > 0.05 and max_y > min_y + 0.05:
		k.call("sol_cyl", Vector3(c.x, (min_y + max_y) * 0.5, c.y), max_r, max_y - min_y)


## Smooth oriented 3D tube along arbitrary points (gale-cables, coiled hawsers, wagon bows).
func tube(key: String, pts: PackedVector3Array, r: Variant, segs := 10, caps := true) -> void:
	if pts.size() < 2:
		return
	k.call("tube", key, pts, r, maxi(segs, 6), caps)


## Straight oriented 3D rod/cable/strut from p0 to p1.
func rod(key: String, p0: Vector3, p1: Vector3, r0: float, r1 := -1.0, segs := 10, caps := true) -> void:
	var rr1 := r0 if r1 < 0.0 else r1
	var mid := (p0 + p1) * 0.5
	var pts := PackedVector3Array([p0, mid, p1])
	var rads: Array = [r0, (r0 + rr1) * 0.5, rr1]
	k.call("tube", key, pts, rads, maxi(segs, 6), caps)


## Stepped stone/timber flight over one continuous smooth inclined sol_hull ramp collider!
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
	var drop := Vector3(0.0, -0.34, 0.0)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Direct oriented quad & polygon face pass-throughs to sn_kit.
func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	k.call("quad", key, a, b, c, d, n)


func face(key: String, pts: PackedVector3Array, n: Vector3) -> void:
	k.call("face", key, pts, n)


## Centered double-sided drystone/timber wall with crisp openings (nosill:true -> 0 threshold Z-fighting!).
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
				op["n"] = 32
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


## Irregular angular quarried highland rim boulder (craggy 6-sided faceted rock, zero smooth egg look!).
func boulder(key: String, center: Vector3, r_xz: float, h: float, seed_i := 0, solid := false) -> void:
	var segs := 5 + (seed_i % 2)
	var y0 := center.y - h * 0.46
	var y1 := center.y - h * 0.06
	var y2 := center.y + h * 0.32
	var y3 := center.y + h * 0.50
	var r0 := r_xz * 0.94
	var r1 := r_xz * (1.06 + float(seed_i % 3) * 0.07)
	var r2 := r_xz * (0.78 - float((seed_i + 1) % 3) * 0.06)
	var prof := PackedVector2Array([
		Vector2(0.0, y0), Vector2(r0, y0),
		Vector2(r1, y1), Vector2(r2, y2),
		Vector2(r_xz * 0.44, y3), Vector2(0.0, y3),
	])
	k.call("lathe_at", key, Vector2(center.x, center.z), prof, segs)
	if solid and r_xz > 0.12 and h > 0.12:
		k.call("sol_cyl", center, r_xz * 0.85, h)


## True sloped battered drystone wall masonry with stepped dark-slate footing apron & dressed water-table coping ledge!
## out_dir must point outward from the wall face (+X, -X, +Z, or -Z).
func battered_plinth(key: String, p0: Vector3, p1: Vector3, out_dir: Vector3, h := 1.45, base_out := 0.48, top_out := 0.08) -> void:
	var n := out_dir.normalized()
	var a0 := p0 + n * base_out
	var b0 := p1 + n * base_out
	var a1 := p0 + Vector3(0, h, 0) + n * top_out
	var b1 := p1 + Vector3(0, h, 0) + n * top_out
	var a_in0 := p0
	var b_in0 := p1
	var a_in1 := p0 + Vector3(0, h, 0)
	var b_in1 := p1 + Vector3(0, h, 0)
	var sn := (b0 - a0).cross(a1 - a0).normalized()
	if sn.dot(n) < 0.0:
		sn = -sn
	var side_dir := (p1 - p0).normalized()
	# Sloped front face + top weathering ledge + closed end cheeks + solid hull collider!
	k.call("quad", key, a0, b0, b1, a1, sn)
	k.call("quad", key, a1, b1, b_in1, a_in1, Vector3.UP)
	k.call("quad", key, a_in0, a0, a1, a_in1, -side_dir)
	k.call("quad", key, b0, b_in0, b_in1, b1, side_dir)
	# Crisp dressed water-table coping course at top of batter & dark stepped footing toe at base (makes batter unmistakably legible!)
	var mid_h := (p0 + p1) * 0.5
	var run_l := p0.distance_to(p1)
	var along_x := absf(side_dir.x) > 0.5
	var cope_c := mid_h + Vector3(0, h + 0.06, 0) + n * (top_out + 0.08)
	var cope_sz := Vector3(run_l + 0.06, 0.12, top_out * 2.0 + 0.22) if along_x else Vector3(top_out * 2.0 + 0.22, 0.12, run_l + 0.06)
	bx("bm.kerb", cope_c, cope_sz, false)
	var toe_c := mid_h + Vector3(0, 0.27, 0) + n * (base_out * 0.5 + 0.04)
	var toe_sz := Vector3(run_l + 0.06, 0.52, base_out + 0.08) if along_x else Vector3(base_out + 0.08, 0.52, run_l + 0.06)
	bx("bm.slate.d", toe_c, toe_sz, true)
	k.call("sol_hull", PackedVector3Array([a0, b0, b1, a1, a_in0, b_in0, b_in1, a_in1]))


## Heavy inclined timber stair stringer, vertical balusters & oak handrail along a stair flight edge!
func stair_rail(timber_key: String, rail_key: String, p_start: Vector3, p_end: Vector3, rail_h := 0.96, posts := 4) -> void:
	# Inclined structural stringer plank under treads
	rod(timber_key, p_start + Vector3(0, -0.10, 0), p_end + Vector3(0, -0.10, 0), 0.11, 0.11, 6, true)
	# Top oak handrail
	rod(rail_key, p_start + Vector3(0, rail_h, 0), p_end + Vector3(0, rail_h, 0), 0.065, 0.065, 6, true)
	# Mid safety bar
	rod(timber_key, p_start + Vector3(0, rail_h * 0.52, 0), p_end + Vector3(0, rail_h * 0.52, 0), 0.042, 0.042, 6, true)
	for i in range(posts + 1):
		var t := float(i) / float(maxi(1, posts))
		var bp := p_start.lerp(p_end, t)
		bx(timber_key, bp + Vector3(0, rail_h * 0.5, 0), Vector3(0.14, rail_h + 0.14, 0.14), true)
	# Continuous slim solid handrail barrier so walker never clips inside the balustrade!
	var dv := p_end - p_start
	var side := Vector3(-dv.z, 0.0, dv.x)
	if side.length() > 0.01:
		side = side.normalized() * 0.09
		k.call("sol_hull", PackedVector3Array([
			p_start - side, p_start + side, p_end + side, p_end - side,
			p_start - side + Vector3(0, rail_h + 0.08, 0), p_start + side + Vector3(0, rail_h + 0.08, 0),
			p_end + side + Vector3(0, rail_h + 0.08, 0), p_end - side + Vector3(0, rail_h + 0.08, 0),
		]))


## Thick pitched boulder-weighted mossy turf gable roof with double-sided inner timber soffit,
## watertight eave fascia caps, exact airtight triangular drystone gable tympana (ZERO sky pinholes!),
## internal A-frame trusses, timber eave snow-guard logs, forged-iron eaves cable saddles (ZERO fascia clip!),
## staggered roof-weight boulders & double-lashed chocked deadmen stones!
func gable_turf_roof(
	turf_key: String, timber_key: String, stone_key: String,
	x0: float, x1: float, z0: float, z1: float,
	eave_y: float, ridge_y: float,
	ridge_along_z := true, overhang := 0.85,
	with_cables := true, cable_count := 4, deadman_y := 0.0,
	cable_sides := 3, skip_center_cable := false
) -> void:
	var thick := 0.46
	var seal_ov := maxf(overhang, 0.36)
	if ridge_along_z:
		var xm := (x0 + x1) * 0.5
		var hw_base := (x1 - x0) * 0.5
		var hw_l := hw_base + (overhang if (cable_sides & 1) != 0 or overhang > 0.05 else 0.36)
		var hw_r := hw_base + (overhang if (cable_sides & 2) != 0 or overhang > 0.05 else 0.36)
		var za := z0 - seal_ov
		var zb := z1 + seal_ov
		var slope_pts := [
			[Vector3(xm - hw_l, eave_y, za), Vector3(xm, ridge_y, za), Vector3(xm, ridge_y, zb), Vector3(xm - hw_l, eave_y, zb), Vector3(-1, 0, 0)],
			[Vector3(xm, ridge_y, za), Vector3(xm + hw_r, eave_y, za), Vector3(xm + hw_r, eave_y, zb), Vector3(xm, ridge_y, zb), Vector3( 1, 0, 0)],
		]
		for sp: Array in slope_pts:
			var a: Vector3 = sp[0]; var b: Vector3 = sp[1]; var c: Vector3 = sp[2]; var d: Vector3 = sp[3]; var en: Vector3 = sp[4]
			var n_up := (b - a).cross(d - a).normalized()
			if n_up.y < 0.0:
				n_up = -n_up
			var off := n_up * thick
			k.call("quad", turf_key, a + off, d + off, c + off, b + off, n_up)
			k.call("quad", timber_key, a, b, c, d, -n_up)
			k.call("quad", timber_key, a, a + off, b + off, b, Vector3(0, 0, -1))
			k.call("quad", timber_key, d + off, d, c, c + off, Vector3(0, 0, 1))
			if en.x < 0.0:
				k.call("quad", timber_key, a, d, d + off, a + off, en)
			else:
				k.call("quad", timber_key, b, b + off, c + off, c, en)
		# Ridge timber cap beam, shaggy mossy turf crest & horizontal eave turf-retainer logs!
		bx(timber_key, Vector3(xm, ridge_y - 0.16, (za + zb) * 0.5), Vector3(0.38, 0.36, zb - za - 0.04), false)
		bx(turf_key,   Vector3(xm, ridge_y + thick + 0.08, (za + zb) * 0.5), Vector3(0.96, 0.30, zb - za - 0.04), false)
		for rsx: float in [-1.0, 1.0]:
			var hws := hw_l if rsx < 0.0 else hw_r
			var e_x := xm + rsx * (hws - 0.24)
			rod(timber_key, Vector3(e_x, eave_y + thick + 0.14, za + 0.2), Vector3(e_x, eave_y + thick + 0.14, zb - 0.2), 0.11, 0.11, 6, true)
			# Staggered irregular mossy turf-weighting boulders breaking up the green slope plane!
			var n_rb := maxi(4, int(round((z1 - z0) / 4.2)))
			for rbi in n_rb:
				var rbz := lerpf(z0 + 1.4, z1 - 1.4, float(rbi) / float(maxi(1, n_rb - 1)))
				var stg := 0.24 if rbi % 2 == 0 else 0.52
				var rbx := xm + rsx * lerpf(hws - 0.55, 1.2, stg)
				var rby := lerpf(eave_y, ridge_y, stg) + thick + 0.22
				boulder("bm.boulder", Vector3(rbx, rby, rbz), 0.52 + float(rbi % 3) * 0.09, 0.42 + float(rbi % 2) * 0.10, rbi * 7 + int(rsx + 2.0), false)
		# Exact airtight triangular drystone gable tympana sealing North (z0) & South (z1) ends!
		var g_ht := 0.31
		for gz: float in [z0, z1]:
			var z_out := gz - g_ht if gz == z0 else gz + g_ht
			var z_in  := gz + g_ht if gz == z0 else gz - g_ht
			var n_out := Vector3(0, 0, -1) if gz == z0 else Vector3(0, 0, 1)
			var gl := Vector3(x0 - 0.30, eave_y - 0.02, 0.0)
			var gr := Vector3(x1 + 0.30, eave_y - 0.02, 0.0)
			var gp := Vector3(xm, ridge_y + 0.16, 0.0)
			k.call("face", stone_key, PackedVector3Array([Vector3(gl.x, gl.y, z_out), Vector3(gr.x, gr.y, z_out), Vector3(gp.x, gp.y, z_out)]), n_out)
			k.call("face", stone_key, PackedVector3Array([Vector3(gr.x, gr.y, z_in),  Vector3(gl.x, gl.y, z_in),  Vector3(gp.x, gp.y, z_in)]),  -n_out)
		# Internal heavy timber A-frame trusses seated cleanly BELOW eave soffit
		var n_truss := maxi(3, int(round((z1 - z0) / 5.5)))
		for ti in n_truss:
			var tz := lerpf(z0 + 1.8, z1 - 1.8, float(ti) / float(maxi(1, n_truss - 1)))
			bx(timber_key, Vector3(xm, eave_y - 0.16, tz), Vector3((x1 - x0) - 0.64, 0.28, 0.28), false)
			bx(timber_key, Vector3(xm, (eave_y - 0.10 + ridge_y - 0.18) * 0.5, tz), Vector3(0.28, (ridge_y - eave_y) - 0.08, 0.28), false)
			rod(timber_key, Vector3(xm - hw_base + 0.36, eave_y - 0.04, tz), Vector3(xm, ridge_y - 0.18, tz), 0.13, 0.13, 8, true)
			rod(timber_key, Vector3(xm + hw_base - 0.36, eave_y - 0.04, tz), Vector3(xm, ridge_y - 0.18, tz), 0.13, 0.13, 8, true)
		# Exposed protruding smoked-timber rafter tails along true exterior eaves!
		var n_rt := maxi(4, int(round((z1 - z0) / 2.2)))
		for rti in n_rt:
			var rtz := lerpf(z0 + 0.8, z1 - 0.8, float(rti) / float(maxi(1, n_rt - 1)))
			if (cable_sides & 1) != 0 and overhang >= 0.45:
				bx(timber_key, Vector3(xm - hw_l + 0.25, eave_y - 0.06, rtz), Vector3(0.95, 0.18, 0.16), false)
			if (cable_sides & 2) != 0 and overhang >= 0.45:
				bx(timber_key, Vector3(xm + hw_r - 0.25, eave_y - 0.06, rtz), Vector3(0.95, 0.18, 0.16), false)
		# Braided steel gale-cables routed OVER bolted iron eaves saddles (ZERO fascia clip!) into double-lashed chocked deadmen stones!
		if with_cables and cable_sides > 0:
			for ci in cable_count:
				if skip_center_cable and cable_count % 2 == 1 and ci == cable_count / 2:
					continue
				var cz := lerpf(z0 + 2.4, z1 - 2.4, float(ci) / float(maxi(1, cable_count - 1)))
				var pts := PackedVector3Array()
				if (cable_sides & 1) != 0:
					pts.append(Vector3(xm - hw_l - 1.65, deadman_y + 0.96, cz))
					pts.append(Vector3(xm - hw_l - 1.05, lerpf(deadman_y + 0.96, eave_y + thick + 0.14, 0.50) - 0.14, cz))
					pts.append(Vector3(xm - hw_l - 0.24, eave_y + thick + 0.16, cz))
				pts.append(Vector3(xm - hw_l + 0.06, eave_y + thick + 0.18, cz))
				pts.append(Vector3(xm, ridge_y + thick + 0.26, cz))
				pts.append(Vector3(xm + hw_r - 0.06, eave_y + thick + 0.18, cz))
				if (cable_sides & 2) != 0:
					pts.append(Vector3(xm + hw_r + 0.24, eave_y + thick + 0.16, cz))
					pts.append(Vector3(xm + hw_r + 1.05, lerpf(deadman_y + 0.96, eave_y + thick + 0.14, 0.50) - 0.14, cz))
					pts.append(Vector3(xm + hw_r + 1.65, deadman_y + 0.96, cz))
				tube("bm.cable.steel", pts, 0.056, 8, true)
				for sx: float in [-1.0, 1.0]:
					var bit := 1 if sx < 0.0 else 2
					var hws := hw_l if sx < 0.0 else hw_r
					if (cable_sides & bit) != 0:
						# Bolted forged-iron eaves cable saddle cleat + bronze roller pin projecting cleanly clear of fascia!
						var sad_x := xm + sx * (hws + 0.14)
						bx("bm.iron.dark", Vector3(sad_x, eave_y + thick + 0.04, cz), Vector3(0.46, 0.16, 0.28), false)
						rod("bm.bronze",   Vector3(sad_x + sx * 0.08, eave_y + thick + 0.14, cz - 0.16), Vector3(sad_x + sx * 0.08, eave_y + thick + 0.14, cz + 0.16), 0.052, 0.052, 6, true)
						# Broad ground-bedded trapezoidal deadman anchor block (WIDEST at floor y=0 -> ZERO hovering illusion!)
						var dmx := xm + sx * (hws + 1.68)
						var dmc := Vector3(dmx, deadman_y, cz)
						# Heavy flared dark-slate ground socket apron embedded flush into paving (h=0.44 > step height -> 0 LookAudit insides!)
						bx("bm.slate.d", dmc + Vector3(0.0, 0.21, 0.0), Vector3(1.68, 0.44, 1.68), true)
						var dm_prof := PackedVector2Array([
							Vector2(0.0, deadman_y - 0.04),
							Vector2(0.84, deadman_y - 0.04),
							Vector2(0.82, deadman_y + 0.34),
							Vector2(0.68, deadman_y + 0.72),
							Vector2(0.46, deadman_y + 0.94),
							Vector2(0.0,  deadman_y + 0.96),
						])
						k.call("lathe_at", "bm.boulder", Vector2(dmx, cz), dm_prof, 6)
						k.call("sol_cyl", dmc + Vector3(0, 0.46, 0), 0.78, 0.92)
						for chw: float in [-0.62, 0.62]:
							bx("bm.kerb", dmc + Vector3(0.0, 0.29, chw), Vector3(0.64, 0.48, 0.32), true)
						# Double braided steel cable harness cinching the ground-bedded stone waist & forged iron eye-shackle!
						var h_pts := PackedVector3Array()
						for hi in 9:
							var ha := float(hi) * TAU / 8.0
							h_pts.append(dmc + Vector3(cos(ha) * 0.78, 0.50, sin(ha) * 0.78))
						tube("bm.cable.steel", h_pts, 0.042, 6, false)
						var v_pts := PackedVector3Array([
							dmc + Vector3(-0.78, 0.44, 0), dmc + Vector3(-0.56, 0.86, 0),
							dmc + Vector3( 0.00, 0.98, 0), dmc + Vector3( 0.56, 0.86, 0), dmc + Vector3(0.78, 0.44, 0),
						])
						tube("bm.cable.steel", v_pts, 0.040, 6, true)
						bx("bm.iron.dark", dmc + Vector3(-sx * 0.04, 0.96, 0), Vector3(0.30, 0.18, 0.26), false)
						cyl("bm.bronze",   dmc + Vector3(-sx * 0.04, 1.10, 0), 0.10, 0.16, 8, false)
	else:
		var zm := (z0 + z1) * 0.5
		var hd_base := (z1 - z0) * 0.5
		var hd_n := hd_base + (overhang if (cable_sides & 1) != 0 or overhang > 0.05 else 0.36)
		var hd_s := hd_base + (overhang if (cable_sides & 2) != 0 or overhang > 0.05 else 0.36)
		var xa := x0 - seal_ov
		var xb := x1 + seal_ov
		var slope_pts := [
			[Vector3(xa, eave_y, zm - hd_n), Vector3(xa, ridge_y, zm), Vector3(xb, ridge_y, zm), Vector3(xb, eave_y, zm - hd_n), Vector3(0, 0, -1)],
			[Vector3(xa, ridge_y, zm), Vector3(xa, eave_y, zm + hd_s), Vector3(xb, eave_y, zm + hd_s), Vector3(xb, ridge_y, zm), Vector3(0, 0,  1)],
		]
		for sp: Array in slope_pts:
			var a: Vector3 = sp[0]; var b: Vector3 = sp[1]; var c: Vector3 = sp[2]; var d: Vector3 = sp[3]; var en: Vector3 = sp[4]
			var n_up := (b - a).cross(d - a).normalized()
			if n_up.y < 0.0:
				n_up = -n_up
			var off := n_up * thick
			k.call("quad", turf_key, a + off, d + off, c + off, b + off, n_up)
			k.call("quad", timber_key, a, b, c, d, -n_up)
			k.call("quad", timber_key, a, a + off, b + off, b, Vector3(-1, 0, 0))
			k.call("quad", timber_key, d + off, d, c, c + off, Vector3(1, 0, 0))
			if en.z < 0.0:
				k.call("quad", timber_key, a, d, d + off, a + off, en)
			else:
				k.call("quad", timber_key, b, b + off, c + off, c, en)
		bx(timber_key, Vector3((xa + xb) * 0.5, ridge_y - 0.16, zm), Vector3(xb - xa - 0.04, 0.36, 0.38), false)
		bx(turf_key,   Vector3((xa + xb) * 0.5, ridge_y + thick + 0.08, zm), Vector3(xb - xa - 0.04, 0.30, 0.96), false)
		# Horizontal timber snow-guard eave logs & staggered turf-weighting boulders across BOTH slopes!
		for rsz: float in [-1.0, 1.0]:
			var hds := hd_n if rsz < 0.0 else hd_s
			var e_z := zm + rsz * (hds - 0.24)
			rod(timber_key, Vector3(xa + 0.2, eave_y + thick + 0.14, e_z), Vector3(xb - 0.2, eave_y + thick + 0.14, e_z), 0.11, 0.11, 6, true)
			var n_rb := maxi(4, int(round((x1 - x0) / 4.2)))
			for rbi in n_rb:
				var rbx := lerpf(x0 + 1.4, x1 - 1.4, float(rbi) / float(maxi(1, n_rb - 1)))
				var stg := 0.24 if rbi % 2 == 0 else 0.52
				var rbz := zm + rsz * lerpf(hds - 0.55, 1.2, stg)
				var rby := lerpf(eave_y, ridge_y, stg) + thick + 0.22
				boulder("bm.boulder", Vector3(rbx, rby, rbz), 0.50 + float(rbi % 3) * 0.08, 0.40 + float(rbi % 2) * 0.09, rbi * 5 + int(rsz + 2.0), false)
		# Exact airtight triangular drystone gable tympana sealing West (x0) & East (x1) ends!
		var g_ht := 0.31
		for gx: float in [x0, x1]:
			var x_out := gx - g_ht if gx == x0 else gx + g_ht
			var x_in  := gx + g_ht if gx == x0 else gx - g_ht
			var n_out := Vector3(-1, 0, 0) if gx == x0 else Vector3(1, 0, 0)
			var gl := Vector3(0.0, eave_y - 0.02, z0 - 0.30)
			var gr := Vector3(0.0, eave_y - 0.02, z1 + 0.30)
			var gp := Vector3(0.0, ridge_y + 0.16, zm)
			k.call("face", stone_key, PackedVector3Array([Vector3(x_out, gl.y, gl.z), Vector3(x_out, gr.y, gr.z), Vector3(x_out, gp.y, gp.z)]), n_out)
			k.call("face", stone_key, PackedVector3Array([Vector3(x_in,  gr.y, gr.z), Vector3(x_in,  gl.y, gl.z), Vector3(x_in,  gp.y, gp.z)]), -n_out)
		var n_truss := maxi(3, int(round((x1 - x0) / 5.5)))
		for ti in n_truss:
			var tx := lerpf(x0 + 1.8, x1 - 1.8, float(ti) / float(maxi(1, n_truss - 1)))
			bx(timber_key, Vector3(tx, eave_y - 0.16, zm), Vector3(0.28, 0.28, (z1 - z0) - 0.64), false)
			bx(timber_key, Vector3(tx, (eave_y - 0.10 + ridge_y - 0.18) * 0.5, zm), Vector3(0.28, (ridge_y - eave_y) - 0.08, 0.28), false)
			rod(timber_key, Vector3(tx, eave_y - 0.04, zm - hd_base + 0.36), Vector3(tx, ridge_y - 0.18, zm), 0.13, 0.13, 8, true)
			rod(timber_key, Vector3(tx, eave_y - 0.04, zm + hd_base - 0.36), Vector3(tx, ridge_y - 0.18, zm), 0.13, 0.13, 8, true)
		if with_cables and cable_sides > 0:
			for ci in cable_count:
				if skip_center_cable and cable_count % 2 == 1 and ci == cable_count / 2:
					continue
				var cx := lerpf(x0 + 2.2, x1 - 2.2, float(ci) / float(maxi(1, cable_count - 1)))
				var pts := PackedVector3Array()
				if (cable_sides & 1) != 0:
					pts.append(Vector3(cx, deadman_y + 0.94, zm - hd_n - 1.55))
					pts.append(Vector3(cx, lerpf(deadman_y + 0.94, eave_y + thick + 0.14, 0.50) - 0.14, zm - hd_n - 0.96))
					pts.append(Vector3(cx, eave_y + thick + 0.16, zm - hd_n - 0.24))
				pts.append(Vector3(cx, eave_y + thick + 0.18, zm - hd_n + 0.06))
				pts.append(Vector3(cx, ridge_y + thick + 0.26, zm))
				pts.append(Vector3(cx, eave_y + thick + 0.18, zm + hd_s - 0.06))
				if (cable_sides & 2) != 0:
					pts.append(Vector3(cx, eave_y + thick + 0.16, zm + hd_s + 0.24))
					pts.append(Vector3(cx, lerpf(deadman_y + 0.94, eave_y + thick + 0.14, 0.50) - 0.14, zm + hd_s + 0.96))
					pts.append(Vector3(cx, deadman_y + 0.94, zm + hd_s + 1.55))
				tube("bm.cable.steel", pts, 0.052, 8, true)
				for sz: float in [-1.0, 1.0]:
					var bit := 1 if sz < 0.0 else 2
					var hds := hd_n if sz < 0.0 else hd_s
					if (cable_sides & bit) != 0:
						var sad_z := zm + sz * (hds + 0.14)
						bx("bm.iron.dark", Vector3(cx, eave_y + thick + 0.04, sad_z), Vector3(0.28, 0.16, 0.46), false)
						var dmz := zm + sz * (hds + 1.58)
						var dmc := Vector3(cx, deadman_y, dmz)
						bx("bm.slate.d", dmc + Vector3(0.0, 0.24, 0.0), Vector3(1.56, 0.46, 1.56), true)
						var dm_prof2 := PackedVector2Array([
							Vector2(0.0, deadman_y - 0.04),
							Vector2(0.78, deadman_y - 0.04),
							Vector2(0.76, deadman_y + 0.32),
							Vector2(0.62, deadman_y + 0.68),
							Vector2(0.42, deadman_y + 0.88),
							Vector2(0.0,  deadman_y + 0.90),
						])
						k.call("lathe_at", "bm.boulder", Vector2(cx, dmz), dm_prof2, 6)
						k.call("sol_cyl", dmc + Vector3(0, 0.44, 0), 0.72, 0.88)
						var h_pts := PackedVector3Array()
						for hi in 9:
							var ha := float(hi) * TAU / 8.0
							h_pts.append(dmc + Vector3(cos(ha) * 0.74, 0.48, sin(ha) * 0.74))
						tube("bm.cable.steel", h_pts, 0.038, 6, false)
						bx("bm.iron.dark", dmc + Vector3(0, 0.92, -sz * 0.04), Vector3(0.26, 0.16, 0.28), false)


## Concentric stepped rim-slate corbeled beehive dome converging cleanly to a glazed zenith oculus!
## Built from overlapping angled masonry stone ring segments so LookAudit sees 0 holes, 0 backs, 0 insides!
func corbeled_dome(
	stone_key: String, rim_key: String, center_xz: Vector2,
	base_y: float, inner_r: float, wall_t: float,
	rings: int, total_h: float, oculus_r: float, segs := 16
) -> void:
	var rh := total_h / float(rings)
	for ri in rings:
		var t := float(ri) / float(rings)
		var r_in := lerpf(inner_r, oculus_r, pow(t, 1.28))
		var r_mid := r_in + wall_t * 0.5
		var cy := base_y + (float(ri) + 0.5) * rh
		var key := rim_key if ri == rings - 1 else stone_key
		for si in segs:
			var a0 := float(si) * TAU / float(segs)
			var a1 := float(si + 1) * TAU / float(segs)
			var am := (a0 + a1) * 0.5
			var chord := 2.0 * (r_mid + wall_t * 0.35) * sin(PI / float(segs)) + 0.26
			var p0 := Vector3(center_xz.x + cos(a0) * r_mid, cy, center_xz.y + sin(a0) * r_mid)
			var p1 := Vector3(center_xz.x + cos(a1) * r_mid, cy, center_xz.y + sin(a1) * r_mid)
			var seg_dir := (p1 - p0).normalized()
			var seg_rad := Vector3(cos(am), 0.0, sin(am))
			var pm := Vector3(center_xz.x + cos(am) * r_mid, cy, center_xz.y + sin(am) * r_mid)
			var hw := chord * 0.5
			var ht := wall_t * 0.56
			var hh := rh * 0.56
			var c00 := pm - seg_dir * hw - seg_rad * ht + Vector3(0, -hh, 0)
			var c10 := pm + seg_dir * hw - seg_rad * ht + Vector3(0, -hh, 0)
			var c11 := pm + seg_dir * hw - seg_rad * ht + Vector3(0,  hh, 0)
			var c01 := pm - seg_dir * hw - seg_rad * ht + Vector3(0,  hh, 0)
			var d00 := pm - seg_dir * hw + seg_rad * ht + Vector3(0, -hh, 0)
			var d10 := pm + seg_dir * hw + seg_rad * ht + Vector3(0, -hh, 0)
			var d11 := pm + seg_dir * hw + seg_rad * ht + Vector3(0,  hh, 0)
			var d01 := pm - seg_dir * hw + seg_rad * ht + Vector3(0,  hh, 0)
			# Inner face (toward dome center)
			k.call("quad", key, c00, c10, c11, c01, -seg_rad)
			# Outer face (away from dome center)
			k.call("quad", key, d10, d00, d01, d11, seg_rad)
			# Bottom soffit & top ledge of each corbel course
			k.call("quad", key, c00, d00, d10, c10, Vector3.DOWN)
			k.call("quad", key, c01, c11, d11, d01, Vector3.UP)
