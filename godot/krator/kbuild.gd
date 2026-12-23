extends RefCounted
## KBuild: the plateau kits' mesh and collision builder (biomes/ehighlands/PLAN-PLATEAU.md G2: godot/guari/gu_*.gd and
## godot/hill_talei/ht_*.gd draw through it). One builder a building: solids added in a frame stack (push a transform, add,
## pop), batched into one surface per material key, with volumetric collision (BoxShape3D, convex hulls: never one-sided
## trimesh; godot/CLAUDE.md rule 3). No UVs but on panels (friezes, plaques): the walls take world-metre triplanar PBR.
##
## WINDING (godot/CLAUDE.md rule 3; skill pitfalls 2): every triangle is checked against the face's outward normal and wound
## so ((b - a) x (c - a)) . n < 0, the front face in Godot's Vulkan convention; stats.inverted counts any the check had to
## turn (the tests assert the faces it emits come out right, not the order they were written in).
##
##   var B := KBuild.new()
##   B.push(Transform3D(Basis(Vector3.UP, yaw), pos))
##   B.box("drystone", Vector3(0, 1.3, 0), Vector3(7, 2.6, 0.55))
##   B.pop()
##   var node := B.commit(parent, mats, "House")      # MeshInstance3D per key + one StaticBody3D

var parts := {}          # key -> {"v": Array, "n": Array, "uv": Array}: packed at commit
var shapes: Array = []   # [Shape3D, Transform3D]
var _stack: Array = [Transform3D.IDENTITY]
var stats := {"tris": 0, "inverted": 0, "shapes": 0}
var _uv_fn: Callable = Callable()


func set_uv_fn(fn: Callable) -> void:
	_uv_fn = fn


func clear_uv_fn() -> void:
	_uv_fn = Callable()


func push(t: Transform3D) -> void:
	_stack.append((_stack[_stack.size() - 1] as Transform3D) * t)


func pop() -> void:
	if _stack.size() > 1:
		_stack.pop_back()


func xf() -> Transform3D:
	return _stack[_stack.size() - 1]


func _part(key: String) -> Dictionary:
	if not parts.has(key):
		parts[key] = {"v": [], "n": [], "uv": [], "uv2": []}   # Arrays (by reference): a cast packed array appends to a copy
	return parts[key]


## one triangle in the current frame, wound to face n (local); per-vertex normals optional (smooth shells)
func tri(key: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3, uva := Vector2.ZERO, uvb := Vector2.ZERO, uvc := Vector2.ZERO,
		na := Vector3.ZERO, nb := Vector3.ZERO, nc := Vector3.ZERO, u2a := Vector2.ZERO, u2b := Vector2.ZERO, u2c := Vector2.ZERO) -> void:
	var t := xf()
	var A := t * a
	var Bv := t * b
	var C := t * c
	var N := (t.basis * n).normalized()
	var NA := (t.basis * na).normalized() if na != Vector3.ZERO else N
	var NB := (t.basis * nb).normalized() if nb != Vector3.ZERO else N
	var NC := (t.basis * nc).normalized() if nc != Vector3.ZERO else N
	if (Bv - A).cross(C - A).length_squared() < 1e-12:
		return
	var P := _part(key)
	if (Bv - A).cross(C - A).dot(N) > 0.0:
		stats["inverted"] = int(stats["inverted"]) + 1
		(P["v"] as Array).append_array([A, C, Bv])
		(P["n"] as Array).append_array([NA, NC, NB])
		(P["uv"] as Array).append_array([uva, uvc, uvb])
		(P["uv2"] as Array).append_array([u2a, u2c, u2b])
	else:
		(P["v"] as Array).append_array([A, Bv, C])
		(P["n"] as Array).append_array([NA, NB, NC])
		(P["uv"] as Array).append_array([uva, uvb, uvc])
		(P["uv2"] as Array).append_array([u2a, u2b, u2c])
	if u2a != Vector2.ZERO or u2b != Vector2.ZERO or u2c != Vector2.ZERO:
		P["has_uv2"] = true
	stats["tris"] = int(stats["tris"]) + 1


## a solid handed over as triangles [a, b, c, na, nb, nc, uva, uvb, uvc] in the current frame, with a convex collider over
## col. core: its separating-axis record, for a checker that overrides this (krator/kmegalith_check.gd)
func hull(key: String, tris: Array, col: PackedVector3Array, collide := true, core := {}) -> void:
	for t: Array in tris:
		var n: Vector3 = ((t[3] as Vector3) + (t[4] as Vector3) + (t[5] as Vector3)).normalized()
		tri(key, t[0], t[1], t[2], n, t[6], t[7], t[8], t[3], t[4], t[5])
	if collide:
		var cs := ConvexPolygonShape3D.new()
		cs.points = col
		add_shape(cs, Transform3D.IDENTITY)


## a planar polygon (convex, points in order either way), facing n
func poly(key: String, pts: Array, n: Vector3) -> void:
	if _uv_fn.is_valid() and pts.size() >= 3:
		var ctr := Vector3.ZERO
		for p: Vector3 in pts:
			ctr += p
		ctr /= float(pts.size())
		# the function gives a Vector2 (UV) or a Vector4 (UV, then UV2: a code kept out of UV, whose float precision it
		# would eat: HtArch's mural once packed its codes into UV.x up to ~32,000 and its pattern crawled as the camera moved)
		var w0: Vector4 = _as_uv4(_uv_fn.call(key, pts[0], ctr, n))
		for i in range(1, pts.size() - 1):
			var w1: Vector4 = _as_uv4(_uv_fn.call(key, pts[i], ctr, n))
			var w2: Vector4 = _as_uv4(_uv_fn.call(key, pts[i + 1], ctr, n))
			tri(key, pts[0], pts[i], pts[i + 1], n, Vector2(w0.x, w0.y), Vector2(w1.x, w1.y), Vector2(w2.x, w2.y),
				Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector2(w0.z, w0.w), Vector2(w1.z, w1.w), Vector2(w2.z, w2.w))
		return
	for i in range(1, pts.size() - 1):
		tri(key, pts[0], pts[i], pts[i + 1], n)


static func _as_uv4(r: Variant) -> Vector4:
	if r is Vector4:
		return r
	var v: Vector2 = r
	return Vector4(v.x, v.y, 0.0, 0.0)


## a quad with UVs (a panel: a frieze band, a plaque): corners a b c d round the face, uv 0..1 across a -> b, top c d
func quad_uv(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, u0 := 0.0, u1 := 1.0) -> void:
	tri(key, a, b, c, n, Vector2(u0, 1.0), Vector2(u1, 1.0), Vector2(u1, 0.0))
	tri(key, a, c, d, n, Vector2(u0, 1.0), Vector2(u1, 0.0), Vector2(u0, 0.0))


func add_shape(s: Shape3D, local: Transform3D) -> void:
	shapes.append([s, xf() * local])
	stats["shapes"] = int(stats["shapes"]) + 1


## an axis box about centre c (local), turned by yaw about its centre; skip: faces to leave out ("top", "bottom", "-x"...)
func box(key: String, c: Vector3, s: Vector3, yaw := 0.0, collide := true, skip: Array = []) -> void:
	var b := Basis(Vector3.UP, yaw)
	var h := s * 0.5
	var corner := func(x: float, y: float, z: float) -> Vector3: return c + b * Vector3(x * h.x, y * h.y, z * h.z)
	var faces := {"+x": [Vector3.RIGHT, [[1, -1, -1], [1, -1, 1], [1, 1, 1], [1, 1, -1]]], "-x": [Vector3.LEFT, [[-1, -1, 1], [-1, -1, -1], [-1, 1, -1], [-1, 1, 1]]],
		"top": [Vector3.UP, [[-1, 1, -1], [1, 1, -1], [1, 1, 1], [-1, 1, 1]]], "bottom": [Vector3.DOWN, [[-1, -1, 1], [1, -1, 1], [1, -1, -1], [-1, -1, -1]]],
		"+z": [Vector3.BACK, [[1, -1, 1], [-1, -1, 1], [-1, 1, 1], [1, 1, 1]]], "-z": [Vector3.FORWARD, [[-1, -1, -1], [1, -1, -1], [1, 1, -1], [-1, 1, -1]]]}
	for f: String in faces.keys():
		if skip.has(f):
			continue
		var F: Array = faces[f]
		var pts: Array = []
		for q: Array in F[1]:
			pts.append(corner.call(float(q[0]), float(q[1]), float(q[2])))
		poly(key, pts, b * (F[0] as Vector3))
	if collide:
		var bs := BoxShape3D.new()
		bs.size = s
		add_shape(bs, Transform3D(b, c))


## a box between two points along local x/z at heights y0..y1 with thickness t (a wall run from a to b)
func wall(key: String, a: Vector2, b: Vector2, y0: float, y1: float, t: float, collide := true) -> void:
	var d := b - a
	var L := d.length()
	if L < 0.01 or y1 - y0 < 0.01:
		return
	var yaw := atan2(-d.y, d.x)
	box(key, Vector3((a.x + b.x) * 0.5, (y0 + y1) * 0.5, (a.y + b.y) * 0.5), Vector3(L, y1 - y0, t), yaw, collide)


## a wall run from a to b with openings [[u0, u1, v0, v1], ...] (metres along the run from a, and up from y0): the solid
## pieces round each (below the sill, above the head, between the openings), each its own box
func wall_openings(key: String, a: Vector2, b: Vector2, y0: float, y1: float, t: float, openings: Array, collide := true) -> void:
	var d := b - a
	var L := d.length()
	if L < 0.01:
		return
	var dir := d / L
	var ops := openings.duplicate()
	ops.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
	var u := 0.0
	var at := func(uu: float) -> Vector2: return a + dir * uu
	for o: Array in ops:
		var u0 := clampf(float(o[0]), 0.0, L)
		var u1 := clampf(float(o[1]), 0.0, L)
		if u0 > u + 0.01:
			wall(key, at.call(u), at.call(u0), y0, y1, t, collide)
		if float(o[2]) > 0.01:
			wall(key, at.call(u0), at.call(u1), y0, y0 + float(o[2]), t, collide)
		if y0 + float(o[3]) < y1 - 0.01:
			wall(key, at.call(u0), at.call(u1), y0 + float(o[3]), y1, t, collide)
		u = u1
	if u < L - 0.01:
		wall(key, at.call(u), at.call(L), y0, y1, t, collide)


## a battered block: a rectangle w0 x d0 at y0 tapering to w1 x d1 at y1, centred on (cx, cz); top and bottom optional
func frustum(key: String, cx: float, cz: float, y0: float, y1: float, w0: float, d0: float, w1: float, d1: float, collide := true,
		top := true, bottom := false, top_key := "") -> void:
	var b0 := [Vector3(cx - w0 * 0.5, y0, cz - d0 * 0.5), Vector3(cx + w0 * 0.5, y0, cz - d0 * 0.5), Vector3(cx + w0 * 0.5, y0, cz + d0 * 0.5), Vector3(cx - w0 * 0.5, y0, cz + d0 * 0.5)]
	var b1 := [Vector3(cx - w1 * 0.5, y1, cz - d1 * 0.5), Vector3(cx + w1 * 0.5, y1, cz - d1 * 0.5), Vector3(cx + w1 * 0.5, y1, cz + d1 * 0.5), Vector3(cx - w1 * 0.5, y1, cz + d1 * 0.5)]
	var ctr := Vector3(cx, (y0 + y1) * 0.5, cz)
	for i in range(4):
		var j := (i + 1) % 4
		var mid := ((b0[i] as Vector3) + (b0[j] as Vector3) + (b1[i] as Vector3) + (b1[j] as Vector3)) * 0.25
		var n := ((b0[j] as Vector3) - (b0[i] as Vector3)).cross((b1[i] as Vector3) - (b0[i] as Vector3)).normalized()
		if n.dot(mid - ctr) < 0.0:
			n = -n
		poly(key, [b0[i], b0[j], b1[j], b1[i]], n)
	if top:
		poly(top_key if top_key != "" else key, b1, Vector3.UP)
	if bottom:
		poly(key, b0, Vector3.DOWN)
	if collide:
		var cs := ConvexPolygonShape3D.new()
		cs.points = PackedVector3Array(b0 + b1)
		add_shape(cs, Transform3D.IDENTITY)


## an inclined slab from p0 to p1 (its centre line on top), width w across, thickness t: a ramp; with side parapets of
## height ph (0 for none) in key_wall
func ramp(key: String, p0: Vector3, p1: Vector3, w: float, t: float, ph := 0.0, key_wall := "", collide := true) -> void:
	var d := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	var L := d.length()
	if L < 0.01:
		return
	var f := d / L
	var s := Vector3(-f.z, 0.0, f.x)
	var hw := w * 0.5
	var a0 := p0 - s * hw
	var a1 := p0 + s * hw
	var c0 := p1 - s * hw
	var c1 := p1 + s * hw
	var dn := Vector3(0, -t, 0)
	var up := (c0 - a0).cross(a1 - a0).normalized()
	if up.y < 0.0:
		up = -up
	poly(key, [a0, a1, c1, c0], up)
	poly(key, [a0 + dn, a1 + dn, c1 + dn, c0 + dn], -up)
	poly(key, [a0, c0, c0 + dn, a0 + dn], -s)
	poly(key, [a1, c1, c1 + dn, a1 + dn], s)
	poly(key, [a0, a1, a1 + dn, a0 + dn], -f)
	poly(key, [c0, c1, c1 + dn, c0 + dn], f)
	if collide:
		var cs := ConvexPolygonShape3D.new()
		cs.points = PackedVector3Array([a0, a1, c0, c1, a0 + dn, a1 + dn, c0 + dn, c1 + dn])
		add_shape(cs, Transform3D.IDENTITY)
	if ph > 0.0:
		var kw := key_wall if key_wall != "" else key
		for side: float in [-1.0, 1.0]:
			var q0 := p0 + s * (hw - 0.2) * side
			var q1 := p1 + s * (hw - 0.2) * side
			var top0 := q0 + Vector3(0, ph, 0)
			var top1 := q1 + Vector3(0, ph, 0)
			var o := s * 0.2
			# the parapet: a sloping wall 0.4 m thick standing on the ramp's edge
			var pts := [q0 - o, q1 - o, q1 + o, q0 + o, top0 - o, top1 - o, top1 + o, top0 + o]
			poly(kw, [pts[4], pts[5], pts[6], pts[7]], up)
			poly(kw, [pts[0], pts[1], pts[5], pts[4]], -s)
			poly(kw, [pts[3], pts[2], pts[6], pts[7]], s)
			poly(kw, [pts[0], pts[3], pts[7], pts[4]], -f)
			poly(kw, [pts[1], pts[2], pts[6], pts[5]], f)
			if collide:
				var cp := ConvexPolygonShape3D.new()
				cp.points = PackedVector3Array(pts)
				add_shape(cp, Transform3D.IDENTITY)


## a ramp that stands on its own fill (godot/CLAUDE.md rule 2: nothing floats): the inclined top from p0 to p1 (its centre
## line), width w, the body a solid wedge down to y_base; parapets of height ph along both sides (key_wall); collision a
## convex hull for the body and one for each parapet
## the walking surface of a ramp or a flight of steps as one convex wedge (no mesh): steps over 0.15 m stop a capsule, so a
## stair draws its treads without colliders and walks on this
func ramp_shape(p0: Vector3, p1: Vector3, w: float, y_base: float) -> void:
	var d := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	if d.length() < 0.01:
		return
	var s := Vector3(-d.z, 0.0, d.x).normalized() * (w * 0.5)
	var pts := PackedVector3Array([p0 - s, p0 + s, p1 - s, p1 + s])
	for q: Vector3 in [p0 - s, p0 + s, p1 - s, p1 + s]:
		pts.append(Vector3(q.x, y_base, q.z))
	var cs := ConvexPolygonShape3D.new()
	cs.points = pts
	add_shape(cs, Transform3D.IDENTITY)


## the way up to a door whose sill stands over the ground: a stone ramp from the sill at `face` (local x, z, at the floor's level
## 0) out along `f` (local, unit) to the ground (`ground` world (x, z) -> y; the record's x, z, yaw and the floor's world y place
## it), at most a 1:2.8 grade. Nothing when the ground there is within 0.12 m of the sill
func door_ramp(key: String, ground: Callable, rec: Dictionary, y: float, face: Vector2, f: Vector2, w: float) -> void:
	var b := Basis(Vector3.UP, float(rec.get("yaw", 0.0)))
	var org := Vector3(float(rec.get("x", 0.0)), 0.0, float(rec.get("z", 0.0)))
	var run := 1.0
	var g := 0.0
	for _i in range(3):
		var foot := face + f * run
		var wp := org + b * Vector3(foot.x, 0.0, foot.y)
		g = float(ground.call(wp.x, wp.z)) - y
		run = clampf(-g * 2.8, 0.6, 9.0)
	if g > -0.12:
		return
	var ft := face + f * run
	ramp_solid(key, Vector3(ft.x, g, ft.y), Vector3(face.x, 0.0, face.y), w, g - 0.5)


func ramp_solid(key: String, p0: Vector3, p1: Vector3, w: float, y_base: float, ph := 0.0, key_wall := "", collide := true, sides: Array = [-1.0, 1.0]) -> void:
	var d := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	var L := d.length()
	if L < 0.01:
		return
	var f := d / L
	var s := Vector3(-f.z, 0.0, f.x)
	var hw := w * 0.5
	var a0 := p0 - s * hw
	var a1 := p0 + s * hw
	var c0 := p1 - s * hw
	var c1 := p1 + s * hw
	var A0 := Vector3(a0.x, y_base, a0.z)
	var A1 := Vector3(a1.x, y_base, a1.z)
	var C0 := Vector3(c0.x, y_base, c0.z)
	var C1 := Vector3(c1.x, y_base, c1.z)
	var up := (c0 - a0).cross(a1 - a0).normalized()
	if up.y < 0.0:
		up = -up
	poly(key, [a0, a1, c1, c0], up)
	poly(key, [A0, C0, c0, a0], -s)
	poly(key, [A1, C1, c1, a1], s)
	poly(key, [A0, A1, a1, a0], -f)
	poly(key, [C0, C1, c1, c0], f)
	if collide:
		var cs := ConvexPolygonShape3D.new()
		cs.points = PackedVector3Array([a0, a1, c0, c1, A0, A1, C0, C1])
		add_shape(cs, Transform3D.IDENTITY)
	if ph > 0.0:
		var kw := key_wall if key_wall != "" else key
		for side: float in sides:
			var q0 := p0 + s * (hw - 0.2) * side
			var q1 := p1 + s * (hw - 0.2) * side
			var o := s * 0.2
			var t0 := Vector3(0, ph, 0)
			var pts := [q0 - o, q1 - o, q1 + o, q0 + o, q0 - o + t0, q1 - o + t0, q1 + o + t0, q0 + o + t0]
			poly(kw, [pts[4], pts[5], pts[6], pts[7]], up)
			poly(kw, [pts[0], pts[1], pts[5], pts[4]], -s)
			poly(kw, [pts[3], pts[2], pts[6], pts[7]], s)
			poly(kw, [pts[0], pts[3], pts[7], pts[4]], -f)
			poly(kw, [pts[1], pts[2], pts[6], pts[5]], f)
			if collide:
				var cp := ConvexPolygonShape3D.new()
				cp.points = PackedVector3Array(pts)
				add_shape(cp, Transform3D.IDENTITY)


## a gable roof over a rectangle: ridge along local x, length L (with overhang oh at the gable ends), span W (eaves oh out),
## rise from the wall top y to the ridge; slabs t thick in key_roof; the two gable triangles in key_gable (inset 0.02 m so they
## never fight the walls), collision a convex prism; returns the ridge's y
func gable_roof(key_roof: String, key_gable: String, cx: float, cz: float, y: float, L: float, W: float, rise: float, oh: float, t: float,
		gable := true, collide := true) -> float:
	var hx := L * 0.5 + oh
	var hw := W * 0.5
	var slope := rise / hw
	var ez := hw + oh                     # the eave's run out from the ridge line
	var ey := y + rise - slope * ez       # the eave's height (below the wall top by the overhang's drop)
	var ry := y + rise
	for side: float in [-1.0, 1.0]:
		var r0 := Vector3(cx - hx, ry, cz)
		var r1 := Vector3(cx + hx, ry, cz)
		var e0 := Vector3(cx - hx, ey, cz + side * ez)
		var e1 := Vector3(cx + hx, ey, cz + side * ez)
		var n := Vector3(0.0, hw, side * rise).normalized()
		var dn := -n * t
		poly(key_roof, [r0, r1, e1, e0], n)
		poly(key_roof, [r0 + dn, r1 + dn, e1 + dn, e0 + dn], -n)
		poly(key_roof, [e0, e1, e1 + dn, e0 + dn], Vector3(0, -0.2, side).normalized())
		poly(key_roof, [r0, e0, e0 + dn, r0 + dn], Vector3.LEFT)
		poly(key_roof, [r1, e1, e1 + dn, r1 + dn], Vector3.RIGHT)
	if gable:
		for end: float in [-1.0, 1.0]:
			var x := cx + end * (L * 0.5 - 0.02)
			poly(key_gable, [Vector3(x, y, cz - hw), Vector3(x, y, cz + hw), Vector3(x, ry - t, cz)], Vector3(end, 0, 0))
			poly(key_gable, [Vector3(x - end * 0.5, y, cz - hw), Vector3(x - end * 0.5, y, cz + hw), Vector3(x - end * 0.5, ry - t, cz)], Vector3(-end, 0, 0))
	if collide:
		var cs := ConvexPolygonShape3D.new()
		cs.points = PackedVector3Array([Vector3(cx - hx, ry, cz), Vector3(cx + hx, ry, cz), Vector3(cx - hx, ey, cz - ez), Vector3(cx + hx, ey, cz - ez),
			Vector3(cx - hx, ey, cz + ez), Vector3(cx + hx, ey, cz + ez)])
		add_shape(cs, Transform3D.IDENTITY)
	return ry


## a solid of revolution: a frustum r0 at y0 to r1 at y1 about (cx, cz), n sides, smooth sides; caps optional
func cone(key: String, cx: float, cz: float, y0: float, y1: float, r0: float, r1: float, n: int, top := true, bottom := false, collide := true) -> void:
	var slope_n := (r0 - r1) / maxf(y1 - y0, 0.001)
	for i in range(n):
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var n0 := Vector3(d0.x, slope_n, d0.z).normalized()
		var n1 := Vector3(d1.x, slope_n, d1.z).normalized()
		var p00 := Vector3(cx, y0, cz) + d0 * r0
		var p01 := Vector3(cx, y0, cz) + d1 * r0
		var p10 := Vector3(cx, y1, cz) + d0 * r1
		var p11 := Vector3(cx, y1, cz) + d1 * r1
		var fn := (n0 + n1).normalized()
		tri(key, p00, p01, p11, fn, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, n0, n1, n1)
		if r1 > 0.001:
			tri(key, p00, p11, p10, fn, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, n0, n1, n0)
		if top and r1 > 0.001:
			tri(key, Vector3(cx, y1, cz), p10, p11, Vector3.UP)
		if bottom:
			tri(key, Vector3(cx, y0, cz), p00, p01, Vector3.DOWN)
	if collide:
		var cs := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for i in range(12):
			var a := TAU * float(i) / 12.0
			pts.append(Vector3(cx + cos(a) * r0, y0, cz + sin(a) * r0))
			pts.append(Vector3(cx + cos(a) * maxf(r1, 0.01), y1, cz + sin(a) * maxf(r1, 0.01)))
		cs.points = pts
		add_shape(cs, Transform3D.IDENTITY)


## a round wall (a shell of revolution): outer r_o0 -> r_o1 and inner r_i0 -> r_i1 from y0 to y1, n sides, a top ring; the
## segments whose middle falls inside gap (centre angle ga, half-width gw, radians; gw 0 for none) left open, with jambs.
## Inner faces face the axis (a room). Collision: a box a segment (volumetric, the wall's own thickness)
func shell(key: String, cx: float, cz: float, y0: float, y1: float, r_o0: float, r_o1: float, r_i0: float, r_i1: float, n: int,
		ga := 0.0, gw := 0.0, collide := true, top := true) -> void:
	var C0 := Vector3(cx, y0, cz)
	var C1 := Vector3(cx, y1, cz)
	var so := (r_o0 - r_o1) / maxf(y1 - y0, 0.001)
	var si := (r_i0 - r_i1) / maxf(y1 - y0, 0.001)
	for i in range(n):
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var am := (a0 + a1) * 0.5
		var off := absf(wrapf(am - ga, -PI, PI))
		var open := gw > 0.0 and off < gw
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		if open:
			# the jambs where the gap begins or ends
			var prev_open := absf(wrapf(am - TAU / n - ga, -PI, PI)) < gw
			var next_open := absf(wrapf(am + TAU / n - ga, -PI, PI)) < gw
			if not prev_open:
				poly(key, [C0 + d0 * r_i0, C0 + d0 * r_o0, C1 + d0 * r_o1, C1 + d0 * r_i1], Vector3(-d0.z, 0, d0.x))
			if not next_open:
				poly(key, [C0 + d1 * r_i0, C0 + d1 * r_o0, C1 + d1 * r_o1, C1 + d1 * r_i1], Vector3(d1.z, 0, -d1.x))
			continue
		var no0 := Vector3(d0.x, so, d0.z).normalized()
		var no1 := Vector3(d1.x, so, d1.z).normalized()
		var fo := (no0 + no1).normalized()
		tri(key, C0 + d0 * r_o0, C0 + d1 * r_o0, C1 + d1 * r_o1, fo, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, no0, no1, no1)
		tri(key, C0 + d0 * r_o0, C1 + d1 * r_o1, C1 + d0 * r_o1, fo, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, no0, no1, no0)
		var ni0 := -Vector3(d0.x, si, d0.z).normalized()
		var ni1 := -Vector3(d1.x, si, d1.z).normalized()
		var fi := (ni0 + ni1).normalized()
		tri(key, C0 + d0 * r_i0, C0 + d1 * r_i0, C1 + d1 * r_i1, fi, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ni0, ni1, ni1)
		tri(key, C0 + d0 * r_i0, C1 + d1 * r_i1, C1 + d0 * r_i1, fi, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, ni0, ni1, ni0)
		if top:
			poly(key, [C1 + d0 * r_i1, C1 + d1 * r_i1, C1 + d1 * r_o1, C1 + d0 * r_o1], Vector3.UP)
		if collide:
			# the segment's own wedge (its chords, as drawn): a box at the mean radius overhangs a thick wall's inner face and
			# leaves slots between segments at its outer face
			var cs := ConvexPolygonShape3D.new()
			cs.points = PackedVector3Array([C0 + d0 * r_i0, C0 + d1 * r_i0, C0 + d0 * r_o0, C0 + d1 * r_o0,
				C1 + d0 * r_i1, C1 + d1 * r_i1, C1 + d0 * r_o1, C1 + d1 * r_o1])
			add_shape(cs, Transform3D.IDENTITY)


## a polygon (Vector2 x/z, in order) extruded from y0 to y1: sides and top (an ox-hide altar, a fitted slab)
func prism(key: String, pts: Array, y0: float, y1: float, collide := true, top_key := "") -> void:
	var n := pts.size()
	var ctr := Vector2.ZERO
	for p: Vector2 in pts:
		ctr += p
	ctr /= float(n)
	var area := 0.0
	for i in range(n):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		area += a.x * b.y - b.x * a.y
	var ccw := area > 0.0
	for i in range(n):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var e := b - a
		var out := Vector3(e.y, 0, -e.x) if ccw else Vector3(-e.y, 0, e.x)
		poly(key, [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], out.normalized())
	# the top as a fan from the centroid (the shapes it is used for are star-shaped about it)
	for i in range(n):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		tri(top_key if top_key != "" else key, Vector3(ctr.x, y1, ctr.y), Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3.UP)
	if collide:
		var cs := ConvexPolygonShape3D.new()
		var P := PackedVector3Array()
		for p: Vector2 in pts:
			P.append(Vector3(p.x, y0, p.y))
			P.append(Vector3(p.x, y1, p.y))
		cs.points = P
		add_shape(cs, Transform3D.IDENTITY)


## the ground under a rotated footprint (half extents hx, hz about x, z; a 5 x 5 lattice): Vector2(lowest, highest). A builder
## sets its floor on the highest and its footing down past the lowest, so nothing floats and nothing is buried
static func ground_span(ground: Callable, x: float, z: float, yaw: float, hx: float, hz: float) -> Vector2:
	var b := Basis(Vector3.UP, yaw)
	var lo := INF
	var hi := -INF
	for i in range(-2, 3):
		for j in range(-2, 3):
			var p := b * Vector3(hx * i * 0.5, 0.0, hz * j * 0.5)
			var h := float(ground.call(x + p.x, z + p.z))
			lo = minf(lo, h)
			hi = maxf(hi, h)
	return Vector2(lo, hi)


## a geometrically chamfered axis box about centre c (local), 45-degree 8-sided horizontal + top/bottom edge bevels of width bev
func box_bevel(key: String, c: Vector3, s: Vector3, bev := 0.08, yaw := 0.0, collide := true, skip_bottom := false) -> void:
	var b := clampf(bev, 0.001, minf(s.x, minf(s.y, s.z)) * 0.42)
	var rot := Basis(Vector3.UP, yaw)
	var hx := s.x * 0.5
	var hy := s.y * 0.5
	var hz := s.z * 0.5
	var ix := hx - b
	var iy := hy - b
	var iz := hz - b
	var xf_pt := func(x: float, y: float, z: float) -> Vector3: return c + rot * Vector3(x, y, z)
	# 6 main inset faces
	poly(key, [xf_pt.call(hx, -iy, -iz), xf_pt.call(hx, -iy, iz), xf_pt.call(hx, iy, iz), xf_pt.call(hx, iy, -iz)], rot * Vector3.RIGHT)
	poly(key, [xf_pt.call(-hx, -iy, iz), xf_pt.call(-hx, -iy, -iz), xf_pt.call(-hx, iy, -iz), xf_pt.call(-hx, iy, iz)], rot * Vector3.LEFT)
	poly(key, [xf_pt.call(ix, -iy, hz), xf_pt.call(-ix, -iy, hz), xf_pt.call(-ix, iy, hz), xf_pt.call(ix, iy, hz)], rot * Vector3.BACK)
	poly(key, [xf_pt.call(-ix, -iy, -hz), xf_pt.call(ix, -iy, -hz), xf_pt.call(ix, iy, -hz), xf_pt.call(-ix, iy, -hz)], rot * Vector3.FORWARD)
	poly(key, [xf_pt.call(-ix, hy, -iz), xf_pt.call(ix, hy, -iz), xf_pt.call(ix, hy, iz), xf_pt.call(-ix, hy, iz)], rot * Vector3.UP)
	if not skip_bottom:
		poly(key, [xf_pt.call(-ix, -hy, iz), xf_pt.call(ix, -hy, iz), xf_pt.call(ix, -hy, -iz), xf_pt.call(-ix, -hy, -iz)], rot * Vector3.DOWN)
	# 4 vertical corner chamfers
	for sx_i: int in [-1, 1]:
		for sz_i: int in [-1, 1]:
			var sx := float(sx_i)
			var sz := float(sz_i)
			var n_c := rot * Vector3(sx, 0.0, sz).normalized()
			var p0: Vector3 = c + rot * Vector3(sx * hx, -iy, sz * iz)
			var p1: Vector3 = c + rot * Vector3(sx * ix, -iy, sz * hz)
			var p2: Vector3 = c + rot * Vector3(sx * ix, iy, sz * hz)
			var p3: Vector3 = c + rot * Vector3(sx * hx, iy, sz * iz)
			poly(key, [p0, p1, p2, p3], n_c)
			# Top corner triangles
			tri(key, c + rot * Vector3(sx * ix, hy, sz * iz), p3, p2, rot * Vector3(sx, 1.0, sz).normalized())
			if not skip_bottom:
				tri(key, c + rot * Vector3(sx * ix, -hy, sz * iz), p0, p1, rot * Vector3(sx, -1.0, sz).normalized())
	# 4 top & 4 bottom horizontal edge chamfers
	for sx_i: int in [-1, 1]:
		var sx := float(sx_i)
		poly(key, [xf_pt.call(sx * ix, hy, -iz), xf_pt.call(sx * hx, iy, -iz), xf_pt.call(sx * hx, iy, iz), xf_pt.call(sx * ix, hy, iz)], rot * Vector3(sx, 1.0, 0.0).normalized())
		if not skip_bottom:
			poly(key, [xf_pt.call(sx * ix, -hy, iz), xf_pt.call(sx * hx, -iy, iz), xf_pt.call(sx * hx, -iy, -iz), xf_pt.call(sx * ix, -hy, -iz)], rot * Vector3(sx, -1.0, 0.0).normalized())
	for sz_i: int in [-1, 1]:
		var sz := float(sz_i)
		poly(key, [xf_pt.call(-ix, hy, sz * iz), xf_pt.call(-ix, iy, sz * hz), xf_pt.call(ix, iy, sz * hz), xf_pt.call(ix, hy, sz * iz)], rot * Vector3(0.0, 1.0, sz).normalized())
		if not skip_bottom:
			poly(key, [xf_pt.call(ix, -hy, sz * iz), xf_pt.call(ix, -iy, sz * hz), xf_pt.call(-ix, -iy, sz * hz), xf_pt.call(-ix, -hy, sz * iz)], rot * Vector3(0.0, -1.0, sz).normalized())
	if collide:
		var bs := BoxShape3D.new()
		bs.size = s
		add_shape(bs, Transform3D(rot, c))


## commit and place: the root at the record's (x, y, z) turned by its yaw, with meta keep_out [cx, cz, hx, hz, yaw] (the ground
## the flora and the sward leave clear), kind and stats
func place(parent: Node3D, mats: Dictionary, name: String, rec: Dictionary, y: float, hx: float, hz: float) -> Node3D:
	var n := commit(parent, mats, name)
	n.position = Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0)))
	n.rotation.y = float(rec.get("yaw", 0.0))
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), hx, hz, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", name)
	n.set_meta("stats", stats.duplicate())
	return n


## the meshes (one a material key) and the body, under a new Node3D named `name`; mats: key -> Material
func commit(parent: Node3D, mats: Dictionary, name: String, cast := true, bevel_m := 0.045) -> Node3D:
	var root := Node3D.new()
	root.name = name
	parent.add_child(root)
	for key: String in parts.keys():
		var P: Dictionary = parts[key]
		if (P["v"] as Array).is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array(P["v"])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array(P["n"])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array(P["uv"])
		var baked_crease := false
		if P.get("has_uv2", false):
			arr[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(P["uv2"])
		elif bevel_m > 0.0 and key != "water":
			baked_crease = KratorKmat.bake_crease_uv2(arr, 300000)
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.name = key
		mi.mesh = m
		var mat: Variant = mats.get(key)
		if mat is Material:
			mi.material_override = KratorKmat.beveled(mat as Material, bevel_m) if baked_crease else (mat as Material)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if cast and key != "water" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	if not shapes.is_empty():
		var body := StaticBody3D.new()
		body.name = "Body"
		root.add_child(body)
		for s: Array in shapes:
			var cs := CollisionShape3D.new()
			cs.shape = s[0]
			cs.transform = s[1]
			body.add_child(cs)
	return root
