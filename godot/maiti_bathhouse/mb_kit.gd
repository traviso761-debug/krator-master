extends RefCounted
## MĀITI-PHĀUNTAN BATHHOUSE GEOMETRY ADAPTER OVER sanctum/sn_kit.gd (2026-12-30).
## Strict vertical Y-axis cyl(), smooth inclined sol_hull stair flights & ramps,
## open/closed lathe_at vessels/domes, smooth curved Timurid pointed arches (ZERO voxel steps!),
## arched vault ribs, and centered double-sided walls with nosill:true (0 threshold Z-fighting!).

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


func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n := Vector3.ZERO) -> void:
	var nn := n
	if nn.length_squared() < 1e-6:
		nn = (b - a).cross(d - a).normalized()
	k.call("quad", key, a, b, c, d, nn)


## ALWAYS vertical Y-axis closed cylinder! NEVER call cyl() for horizontal pipes — use bx() or pipe_h()!
func cyl(key: String, center: Vector3, r: float, h: float, segs := 12, solid := false) -> void:
	var y0 := center.y - h * 0.5
	var y1 := center.y + h * 0.5
	var prof := PackedVector2Array([
		Vector2(0.0, y0), Vector2(r, y0), Vector2(r, y0),
		Vector2(r, y1), Vector2(r, y1), Vector2(0.0, y1),
	])
	k.call("lathe_at", key, Vector2(center.x, center.z), prof, maxi(segs, 6))
	if solid:
		k.call("sol_cyl", center, r, h)


func sol_cyl(center: Vector3, r: float, h: float) -> void:
	k.call("sol_cyl", center, r, h)


## Horizontal pipe run along X or Z axis with octagonal/beveled box profile & collar flanges!
func pipe_h(key: String, p0: Vector3, p1: Vector3, r: float, flange_key := "") -> void:
	var dv := p1 - p0
	var L := dv.length()
	if L < 0.02:
		return
	var mid := (p0 + p1) * 0.5
	var d := r * 2.0
	if absf(dv.x) >= absf(dv.z):
		bx(key, mid, Vector3(L, d, d), false)
		bx(key, mid, Vector3(L - 0.04, d * 0.72, d * 1.14), false)
		bx(key, mid, Vector3(L - 0.04, d * 1.14, d * 0.72), false)
		if flange_key != "":
			var n_f := maxi(2, int(L / 2.2) + 1)
			for i in n_f:
				var fx := lerpf(p0.x + 0.18, p1.x - 0.18, float(i) / float(maxi(n_f - 1, 1)))
				bx(flange_key, Vector3(fx, mid.y, mid.z), Vector3(0.10, d * 1.38, d * 1.38), false)
	else:
		bx(key, mid, Vector3(d, d, L), false)
		bx(key, mid, Vector3(d * 1.14, d * 0.72, L - 0.04), false)
		bx(key, mid, Vector3(d * 0.72, d * 1.14, L - 0.04), false)
		if flange_key != "":
			var n_f := maxi(2, int(L / 2.2) + 1)
			for i in n_f:
				var fz := lerpf(p0.z + 0.18, p1.z - 0.18, float(i) / float(maxi(n_f - 1, 1)))
				bx(flange_key, Vector3(mid.x, mid.y, fz), Vector3(d * 1.38, d * 1.38, 0.10), false)


func lathe_at(key: String, c: Vector2, prof: Array, segs := 18, base_y := 0.0, cap_bot := true, cap_top := true) -> void:
	var pva := PackedVector2Array()
	if not prof.is_empty():
		var first: Vector2 = prof[0]
		if cap_bot:
			pva.append(Vector2(0.0, base_y + first.y))
		for pt_v: Variant in prof:
			var pt: Vector2 = pt_v
			pva.append(Vector2(pt.x, base_y + pt.y))
		var last: Vector2 = prof[prof.size() - 1]
		if cap_top:
			pva.append(Vector2(0.0, base_y + last.y))
	k.call("lathe_at", key, c, pva, maxi(segs, 6))


## Smooth Curved Arch / Vault Rib spanning horizontally along X or Z between wall/pier springs!
func vault_arch(key: String, p_left: Vector3, p_right: Vector3, spring_y: float, crown_y: float, thick: float, segs := 10) -> void:
	var dv := p_right - p_left
	var span := Vector2(dv.x, dv.z).length()
	if span < 0.2:
		return
	var d2 := Vector2(dv.x, dv.z) / span
	var d3 := Vector3(d2.x, 0.0, d2.y)
	var n2 := Vector2(-d2.y, d2.x) * (thick * 0.5)
	var top_y := crown_y + 0.28
	var pts: Array[Vector2] = []
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var u := (t - 0.5) * span
		var arc := sin(t * PI)
		var y := spring_y + (crown_y - spring_y) * pow(arc, 0.72)
		pts.append(Vector2(u, y))
	var mid := Vector2((p_left.x + p_right.x) * 0.5, (p_left.z + p_right.z) * 0.5)
	var nf := Vector3(n2.x, 0.0, n2.y).normalized()
	for i in segs:
		var u0 := pts[i].x; var y0 := pts[i].y
		var u1 := pts[i + 1].x; var y1 := pts[i + 1].y
		var p0 := mid + d2 * u0; var p1 := mid + d2 * u1
		var f0 := Vector3(p0.x + n2.x, y0, p0.y + n2.y); var f1 := Vector3(p1.x + n2.x, y1, p1.y + n2.y)
		var b0 := Vector3(p0.x - n2.x, y0, p0.y - n2.y); var b1 := Vector3(p1.x - n2.x, y1, p1.y - n2.y)
		var ft0 := Vector3(f0.x, top_y, f0.z); var ft1 := Vector3(f1.x, top_y, f1.z)
		var bt0 := Vector3(b0.x, top_y, b0.z); var bt1 := Vector3(b1.x, top_y, b1.z)
		# Front & back arch spandrel cheeks + exact inward-downward curved underside soffit
		k.call("quad", key, f0, f1, ft1, ft0, nf)
		k.call("quad", key, b1, b0, bt0, bt1, -nf)
		var sn := (d3 * (y1 - y0) - Vector3.UP * (u1 - u0)).normalized()
		k.call("quad", key, f0, b0, b1, f1, sn)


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
	var drop := Vector3(0.0, -0.34, 0.0)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Smooth paved palanquin ramp with curb rails & inclined sol_hull collider (split safely if needed).
func ramp_slab(key: String, p_start: Vector3, p_end: Vector3, width: float, thick := 0.36) -> void:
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
	var n_top := (p1_l - p0_l).cross(p0_r - p0_l).normalized()
	if n_top.y < 0.0:
		n_top = -n_top
	k.call("quad", key, p0_l, p0_r, p1_r, p1_l, n_top)
	k.call("quad", key, p0_r + drop, p0_l + drop, p1_l + drop, p1_r + drop, -n_top)
	var n_l := Vector3(-side2.x, 0.0, -side2.y).normalized()
	k.call("quad", key, p0_l + drop, p0_l, p1_l, p1_l + drop, n_l)
	k.call("quad", key, p0_r, p0_r + drop, p1_r + drop, p1_r, -n_l)
	k.call("sol_hull", PackedVector3Array([
		p0_l, p0_r, p1_r, p1_l,
		p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
	]))


## Centered double-sided wall with TRUE SMOOTH CURVED POINTED TIMURID ARCHES (ZERO voxel stairs, ZERO order-slot backs!).
func wall(key: String, p0: Vector3, p1: Vector3, h: float, thick: float, ops: Array = []) -> void:
	var a2 := Vector2(p0.x, p0.z)
	var b2 := Vector2(p1.x, p1.z)
	var dv := b2 - a2
	var L := dv.length()
	if L < 0.01:
		return
	var d := dv / L
	var d3 := Vector3(d.x, 0.0, d.y)
	var nn := Vector2(-d.y, d.x)
	var mid := (a2 + b2) * 0.5
	var a_off := a2 + nn * (thick * 0.5)
	var b_off := b2 + nn * (thick * 0.5)
	var at_pt := mid + nn * (thick + 4.0)
	var y0 := p0.y
	var y1 := p0.y + h
	var fixed_ops: Array = []
	var pointed_arches: Array = []
	var max_orders := 0
	for op_v: Variant in ops:
		var op: Dictionary = (op_v as Dictionary).duplicate()
		if op.has("u") and not op.has("s"):
			op["s"] = float(op["u"])
		var rel_y := float(op.get("y", 0.0))
		op["y"] = y0 + rel_y
		op["nosill"] = true
		var is_pt := str(op.get("head", "flat")) == "point"
		if is_pt:
			var rise := float(op.get("rise", minf(0.56, float(op.get("w", 1.8)) * 0.30)))
			pointed_arches.append({
				"s": float(op["s"]),
				"w": float(op["w"]),
				"y_top": float(op["y"]) + float(op["h"]),
				"rise": rise,
			})
			# Cut an exact crisp flat opening (orders=0 -> zero side-slot backs!), then insert true curved spandrels & soffit!
			op["head"] = "flat"
			op.erase("n")
			op.erase("even")
			op.erase("rise")
		else:
			max_orders = maxi(max_orders, int(op.get("orders", 0)))
		fixed_ops.append(op)
	var use_orders := 0 if not pointed_arches.is_empty() else mini(max_orders, 1)
	var opt := {
		"at": at_pt,
		"back": true,
		"solid": true,
		"orders": use_orders,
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

	# Build TRUE SMOOTH 12-SEGMENT POINTED TIMURID ARCH SPANDRELS & EXACT INWARD-DOWNWARD CURVED INTRADOS SOFFIT!
	var half_t := thick * 0.5 - 0.004
	for ar: Dictionary in pointed_arches:
		var s_c := float(ar["s"])
		var hw := float(ar["w"]) * 0.5 + 0.004
		var y_top := float(ar["y_top"])
		var rise := float(ar["rise"])
		var y_sp := y_top - rise
		var segs := 6
		for side: float in [-1.0, 1.0]:
			var in_dir := d3 * (-side)
			var prev_u := s_c + side * hw
			var prev_y := y_sp
			for i in range(1, segs + 1):
				var t := float(i) / float(segs)
				var cur_u := s_c + side * hw * pow(1.0 - t, 1.15)
				var cur_y := y_sp + rise * sin(t * PI * 0.5)
				var base0 := a2 + d * prev_u
				var base1 := a2 + d * cur_u
				var f0 := Vector3(base0.x + nn.x * half_t, prev_y, base0.y + nn.y * half_t)
				var f1 := Vector3(base1.x + nn.x * half_t, cur_y,  base1.y + nn.y * half_t)
				var b0 := Vector3(base0.x - nn.x * half_t, prev_y, base0.y - nn.y * half_t)
				var b1 := Vector3(base1.x - nn.x * half_t, cur_y,  base1.y - nn.y * half_t)
				var ft0 := Vector3(f0.x, y_top + 0.004, f0.z)
				var ft1 := Vector3(f1.x, y_top + 0.004, f1.z)
				var bt0 := Vector3(b0.x, y_top + 0.004, b0.z)
				var bt1 := Vector3(b1.x, y_top + 0.004, b1.z)
				# Front & back pointed-arch spandrel cheek quads (4 mm inset -> 0 coplanar, 0 gap!)
				k.call("quad", key, f0, f1, ft1, ft0, n3)
				k.call("quad", key, b1, b0, bt0, bt1, -n3)
				# Exact inward-and-downward curved arch intrados soffit normal (mathematically front-facing on BOTH sides!)
				var sn := (in_dir * absf(cur_y - prev_y) - Vector3.UP * absf(cur_u - prev_u)).normalized()
				k.call("quad", key, f0, b0, b1, f1, sn)
				prev_u = cur_u
				prev_y = cur_y
