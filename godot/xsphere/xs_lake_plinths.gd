extends RefCounted
## The lake towns' plinths (2026-12-08, the owner: "try the steepest case first to see if we can get something that will look good
## at all elevations"). A lake town packed onto the drawn world's steep shore (settlements/xanadu-lake layout.own: Weaver first)
## stands each house at its footprint's highest corner (core/city KCITY.stance 'high'), so on a slope its downhill side would
## hang in the air: here every such house gets a plinth of coursed stone under its whole footprint (and PAD m round it, a ledge
## to walk), from its floor down to SINK m under the lowest ground at its edge. The town's terraces are these plinths, stacked
## up the hill as Atitlan's houses stand on theirs. One mesh a town (world-metre triplanar stone: no UVs to stretch), and a
## BoxShape3D each, so the walker climbs them as it climbs a house's steps.
##   build(lots, h, mat) -> {mesh: MeshInstance3D or null, body: StaticBody3D or null, n, max_drop}
## `lots` in the frame `h` reads (h: Callable (x, z) -> ground y), each {x, z, y, w, d, ry} (water and ruins skipped).

const PAD := 0.35            # the ledge round the house (m)
const SINK := 0.6            # under the lowest ground at the plinth's edge (m)
const MIN_DROP := 0.25       # a drop under this needs no plinth (the house's own base covers it)
const SAMPLES := 4           # the edge sampled SAMPLES + 1 points a side
const STRIPS := 3            # the podium in strips across its depth, each down to its own ground
const BATTER := 0.06         # a regular house's podium faces lean in by this share of their height


## the lowest ground under a footprint of w x d turned by ry about (x, z), PAD round
static func ground_min(h: Callable, x: float, z: float, w: float, d: float, ry: float) -> float:
	var c := cos(ry)
	var s := sin(ry)
	var hw := w * 0.5 + PAD
	var hd := d * 0.5 + PAD
	var lo := INF
	for i in range(SAMPLES + 1):
		for j in range(SAMPLES + 1):
			var lx := -hw + 2.0 * hw * float(i) / SAMPLES
			var lz := -hd + 2.0 * hd * float(j) / SAMPLES
			lo = minf(lo, float(h.call(x + lx * c + lz * s, z - lx * s + lz * c)))
	return lo


static func build(lots: Array, h: Callable, mat: Material) -> Dictionary:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "PlinthColliders"
	var n := 0
	var max_drop := 0.0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)):
			continue
		var x := float(L["x"])
		var z := float(L["z"])
		# an Atitlan house (kits/xanadu/ATITLAN.md) steps down its lot in its own walls to its base: the plinth only below that,
		# flush with its walls (its row's houses abut: a pad would overlap the next one's)
		var y := float(L.get("base", L["y"]))
		var pad := 0.0 if L.has("base") else PAD
		var w := float(L["w"])
		var d := float(L["d"])
		var ry := float(L.get("ry", 0.0))
		var g := ground_min(h, x, z, w, d, ry)
		var drop := y - g
		if drop < MIN_DROP:
			continue
		var top := y - 0.04                       # a hair under the house's floor: its own base hides the seam
		# the podium stepped down the slope in STRIPS across its depth, each strip down to the ground under it (the uphill part,
		# buried, is not drawn as a wall face), and a regular house's battered (BATTER of its height in, each outer face: a
		# Tibetan stone base, not a box; Weaver's GPU shots, 2026-12-09). An Atitlan house's stays flush and plumb: its row abuts
		# a house in a terrace run ("pw", "pdu": settlements/xanadu-lake 89zq xlTerraceLots; the owner, 2026-12-09, "terrace them"): its
		# podium widened to meet its neighbours' (no pad and no batter across its width, so the run's podiums abut in one stepped wall)
		var run := L.has("pw")
		var pw := float(L["pw"]) if run else w + 2.0 * pad
		var pdu := float(L.get("pdu", 0.0))
		var batter := 0.0 if (L.has("base") or run) else BATTER
		var bas := Basis(Vector3.UP, ry)
		var sd := (d + 2.0 * pad) / float(STRIPS)
		for k in range(STRIPS):
			var zc := -(d * 0.5 + pad) + sd * (float(k) + 0.5)
			var cx := x + bas.z.x * zc + bas.x.x * pdu
			var cz := z + bas.z.z * zc + bas.x.z * pdu
			var gk := ground_min_strip(h, cx, cz, pw - 2.0 * PAD, sd, ry)
			if y - gk < MIN_DROP:
				continue
			var bot := gk - SINK
			var xf := Transform3D(bas, Vector3(cx, (top + bot) * 0.5, cz))
			_frustum(st, xf, Vector3(pw, top - bot, sd), batter, k == 0, k == STRIPS - 1)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(pw, top - bot, sd)
			cs.shape = bs
			cs.transform = xf
			body.add_child(cs)
		n += 1
		max_drop = maxf(max_drop, drop)
	if n == 0:
		body.free()
		return {"mesh": null, "body": null, "n": 0, "max_drop": 0.0}
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "Plinths"
	mi.mesh = st.commit()
	mi.material_override = mat
	return {"mesh": mi, "body": body, "n": n, "max_drop": max_drop}


## the lowest ground under a strip w wide (PAD each side) and sd deep about (x, z), turned by ry
static func ground_min_strip(h: Callable, x: float, z: float, w: float, sd: float, ry: float) -> float:
	var c := cos(ry)
	var s := sin(ry)
	var hw := w * 0.5 + PAD
	var hd := sd * 0.5
	var lo := INF
	for i in range(SAMPLES + 1):
		for j in range(3):
			var lx := -hw + 2.0 * hw * float(i) / SAMPLES
			var lz := -hd + hd * float(j)
			lo = minf(lo, float(h.call(x + lx * c + lz * s, z - lx * s + lz * c)))
	return lo


## a box of size sz under xf, its bottom grown out by batter x its height on the x faces and on the z faces marked outer (lo: -z,
## hi: +z): the top flat, the side faces leaning in. Wound clockwise outward; normals from the faces themselves
static func _frustum(st: SurfaceTool, xf: Transform3D, sz: Vector3, batter: float, lo_outer: bool, hi_outer: bool) -> void:
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var hz := sz.z * 0.5
	var bx := hx + batter * sz.y
	var bzl := hz + (batter * sz.y if lo_outer else 0.0)
	var bzh := hz + (batter * sz.y if hi_outer else 0.0)
	var T := [Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz)]
	var B := [Vector3(-bx, -hy, -bzl), Vector3(bx, -hy, -bzl), Vector3(bx, -hy, bzh), Vector3(-bx, -hy, bzh)]
	var quads := [[T[0], T[1], T[2], T[3], Vector3.UP]]
	for i in range(4):
		var j := (i + 1) % 4
		var mid: Vector3 = (T[i] + T[j]) * 0.5
		quads.append([B[i], B[j], T[j], T[i], Vector3(mid.x, 0.0, mid.z).normalized()])
	for q_v: Variant in quads:
		var q: Array = q_v
		var out: Vector3 = q[4]
		var p0: Vector3 = q[0]
		var p1: Vector3 = q[1]
		var p2: Vector3 = q[2]
		var nn := (p1 - p0).cross(p2 - p0).normalized()
		if nn.dot(out) > 0.0:
			nn = -nn
		# clockwise from outside: the face normal from the winding points in, so the shading normal is its opposite
		var nw := (xf.basis * (-nn)).normalized()
		var order := [[0, 1, 2], [0, 2, 3]] if (p1 - p0).cross(p2 - p0).dot(out) < 0.0 else [[0, 2, 1], [0, 3, 2]]
		var du := (p1 - p0).length()
		var dv := ((q[3] as Vector3) - p0).length()
		var uv := [Vector2(0, 0), Vector2(du, 0), Vector2(du, dv), Vector2(0, dv)]
		for t_v: Variant in order:
			for k_v: Variant in (t_v as Array):
				var k := int(k_v)
				st.set_normal(nw)
				st.set_uv(uv[k])
				st.add_vertex(xf * (q[k] as Vector3))


## a box of size sz under xf: its five visible faces (the bottom is under the ground), wound clockwise outward (Godot's front),
## the UVs in metres (the material is world triplanar; the UVs only seed the tangents)
static func _box(st: SurfaceTool, xf: Transform3D, sz: Vector3) -> void:
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var hz := sz.z * 0.5
	# each face: its outward normal, and two axes (u, v) with u x v = -n (so the quad's corners in order wind clockwise from outside)
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0), hx, hz, hy],
		[Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0), hx, hz, hy],
		[Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 1, 0), hz, hx, hy],
		[Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0), hz, hx, hy],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), hy, hx, hz],
	]
	for f_v: Variant in faces:
		var f: Array = f_v
		var nn: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var dn: float = f[3]
		var du: float = f[4]
		var dv: float = f[5]
		var c0 := nn * dn
		var q := [c0 - u * du - v * dv, c0 + u * du - v * dv, c0 + u * du + v * dv, c0 - u * du + v * dv]
		var uv := [Vector2(0, 0), Vector2(2.0 * du, 0), Vector2(2.0 * du, 2.0 * dv), Vector2(0, 2.0 * dv)]
		var nw := (xf.basis * nn).normalized()
		# two triangles; flipped if their winding is not clockwise seen from outside
		var tri := [[0, 1, 2], [0, 2, 3]]
		var p0: Vector3 = q[0]
		var p1: Vector3 = q[1]
		var p2: Vector3 = q[2]
		var cw := ((p1 - p0).cross(p2 - p0)).dot(nn) < 0.0
		for t_v: Variant in tri:
			var t: Array = t_v
			var order: Array = t if cw else [t[0], t[2], t[1]]
			for k_v: Variant in order:
				var k := int(k_v)
				st.set_normal(nw)
				st.set_uv(uv[k])
				st.add_vertex(xf * (q[k] as Vector3))
