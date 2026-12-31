extends RefCounted
## GIHON FORBIDDEN CITY & IMPERIAL MINT GEOMETRY ADAPTER OVER sanctum/sn_kit.gd (2026-12-30).
## Strict Zero-P0 Craft Rules:
##   - cyl() is ALWAYS vertical Y-axis (never use cyl for horizontal pipes!).
##   - wall() always sets nosill=true and orders<=1 (prevents threshold & reveal Z-fighting!).
##   - stair_flight() lays visual treads over one smooth inclined sol_hull collider (WalkAudit clean!).
##   - slab_z() / slab_x() / slab_xz() split structural slabs cleanly across orthographic section cuts
##     (z=0.0 E-W cut and x=-32.0 N-S cut) with a non-coplanar backing seam strip for LookAudit holes=0!

var k: RefCounted = null

const CUT_Z := 0.0
const CUT_X := -32.0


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


## Split a horizontal slab cleanly across z = CUT_Z and/or x = CUT_X so BOTH orthographic
## section cuts render airtight opaque cross-sections with ZERO sky slits and ZERO coplanar faces.
## `seam_cap_dy` places a narrow non-coplanar backing strip (+dy for ceilings/roofs, -dy for floors)
## to seal the 2 cm cut gap against LookAudit ray leaks (pass 0.0 to omit).
func slab_cut(key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, solid := true, split_x := true, split_z := true, seam_cap_dy := 0.0) -> void:
	var xs: Array[Array] = []
	if split_x and x0 < CUT_X - 0.05 and x1 > CUT_X + 0.05:
		xs.append([x0, CUT_X - 0.001])
		xs.append([CUT_X + 0.001, x1])
	else:
		xs.append([x0, x1])
	var zs: Array[Array] = []
	if split_z and z0 < CUT_Z - 0.05 and z1 > CUT_Z + 0.05:
		zs.append([z0, CUT_Z - 0.001])
		zs.append([CUT_Z + 0.001, z1])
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
			bx(key, Vector3(CUT_X, cap_y, (z0 + z1) * 0.5), Vector3(0.32, cap_h, z1 - z0 - 0.04), false)
		if zs.size() == 2:
			var cap_y2 := cap_y + (0.04 if seam_cap_dy > 0.0 else -0.04)
			bx(key, Vector3((x0 + x1) * 0.5, cap_y2, CUT_Z), Vector3(x1 - x0 - 0.04, cap_h, 0.32), false)


## STRICTLY VERTICAL Y-AXIS CYLINDER! Never use cyl() for horizontal pipes.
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


func lathe_at(key: String, c: Vector2, prof: Array, segs := 20, base_y := 0.0) -> void:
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


## Centered double-sided wall with smooth openings (nosill:true & orders<=1 prevent Z-fighting!).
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
			op["head"] = "lancet"
			if not op.has("n"):
				op["n"] = 64
			op["even"] = true
			if not op.has("rise"):
				op["rise"] = minf(0.68, float(op.get("w", 2.0)) * 0.34)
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
