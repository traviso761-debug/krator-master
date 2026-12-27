extends RefCounted
## Stonework for Erehwon's own structures (er_golden_way.gd, er_palace_gate.gd, er_rill.gd): blocks, slopes, columns and
## balls gathered by material in one frame and drawn as one mesh a material, and their colliders, boxes and
## convex slabs only (godot/CLAUDE.md rule 3: volumes, never a one-sided trimesh). The stone is the Xanadu palette the terrace pavilions wear
## (xanadu/xa_pbr_materials.gd): world-metre triplanar, so nothing here carries UVs.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")


## the town's mesh builder (es_town.gd MeshBuild: every triangle wound clockwise seen from its normal) with round work
class Block extends "res://esper/es_town.gd".MeshBuild:
	## an upright round shaft from `foot`, `r0` at its foot and `r1` at its head, its normals smooth; `cap` closes its head
	func shaft(xf: Transform3D, foot: Vector3, h: float, r0: float, r1: float, n: int, cap: bool) -> void:
		var k := V.size()
		var lean := (r0 - r1) / maxf(h, 1e-4)
		for i in range(n + 1):
			var a := TAU * float(i) / float(n)
			var d := Vector3(cos(a), 0.0, sin(a))
			var nn := (xf.basis * Vector3(d.x, lean, d.z)).normalized()
			V.append_array([xf * (foot + d * r0), xf * (foot + Vector3(0.0, h, 0.0) + d * r1)])
			N.append_array([nn, nn])
		for i in range(n):
			var q := k + i * 2
			I.append_array([q, q + 2, q + 1, q + 2, q + 3, q + 1])
		if cap:
			var top := xf * (foot + Vector3(0.0, h, 0.0))
			for i in range(n):
				var a0 := TAU * float(i) / float(n)
				var a1 := TAU * float(i + 1) / float(n)
				tri(top, top + xf.basis * Vector3(cos(a0) * r1, 0.0, sin(a0) * r1), top + xf.basis * Vector3(cos(a1) * r1, 0.0, sin(a1) * r1), xf.basis.y)

	func ball(xf: Transform3D, c: Vector3, r: float, n: int) -> void:
		var k := V.size()
		var rows := maxi(3, n / 2)
		for j in range(rows + 1):
			var e := PI * (float(j) / float(rows) - 0.5)
			for i in range(n + 1):
				var a := TAU * float(i) / float(n)
				var d := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
				V.append(xf * (c + d * r))
				N.append((xf.basis * d).normalized())
		for j in range(rows):
			for i in range(n):
				var q := k + j * (n + 1) + i
				var u := q + n + 1
				I.append_array([q, q + 1, u, q + 1, u + 1, u])


var frame := Transform3D.IDENTITY
var parts := {}                 # material key -> Block
var extra := {}                 # a material of the builder's own: key -> Material


func _init(at := Transform3D.IDENTITY) -> void:
	frame = at


func block(mat: String) -> Block:
	if not parts.has(mat):
		parts[mat] = Block.new()
	return parts[mat]


## an upright box between two corners of the frame. `skip`: the faces left out where masonry stands against masonry, by
## their axis, small for the low side and capital for the high one ("xXyYzZ")
func box(mat: String, a: Vector3, b: Vector3, skip := "") -> void:
	var m := block(mat)
	var p := func(x: float, y: float, z: float) -> Vector3: return frame * Vector3(x, y, z)
	var bs := frame.basis
	if not skip.contains("X"):
		m.quad(p.call(b.x, a.y, a.z), p.call(b.x, b.y, a.z), p.call(b.x, b.y, b.z), p.call(b.x, a.y, b.z), bs.x)
	if not skip.contains("x"):
		m.quad(p.call(a.x, a.y, b.z), p.call(a.x, b.y, b.z), p.call(a.x, b.y, a.z), p.call(a.x, a.y, a.z), -bs.x)
	if not skip.contains("Y"):
		m.quad(p.call(a.x, b.y, a.z), p.call(a.x, b.y, b.z), p.call(b.x, b.y, b.z), p.call(b.x, b.y, a.z), bs.y)
	if not skip.contains("y"):
		m.quad(p.call(a.x, a.y, b.z), p.call(b.x, a.y, b.z), p.call(b.x, a.y, a.z), p.call(a.x, a.y, a.z), -bs.y)
	if not skip.contains("Z"):
		m.quad(p.call(a.x, a.y, b.z), p.call(a.x, b.y, b.z), p.call(b.x, b.y, b.z), p.call(b.x, a.y, b.z), bs.z)
	if not skip.contains("z"):
		m.quad(p.call(b.x, a.y, a.z), p.call(b.x, b.y, a.z), p.call(a.x, b.y, a.z), p.call(a.x, a.y, a.z), -bs.z)


## one face from its corners in order round it, turned to the side `toward` points to
func face(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> void:
	var p := [frame * a, frame * b, frame * c, frame * d]
	var n: Vector3 = ((p[2] as Vector3) - (p[0] as Vector3)).cross((p[3] as Vector3) - (p[1] as Vector3))
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	block(mat).quad(p[0], p[1], p[2], p[3], n if n.dot(frame.basis * toward) >= 0.0 else -n)


## a block from its four top corners (in order round it) to the four under them, each face's normal out of the block.
## `skip`: "t" the top, "b" the bed, "0" to "3" the side from corner k to the next
func hexa(mat: String, top: Array, bot: Array, skip := "") -> void:
	var m := block(mat)
	var t: Array[Vector3] = []
	var b: Array[Vector3] = []
	var c := Vector3.ZERO
	for i in range(4):
		t.append(frame * (top[i] as Vector3))
		b.append(frame * (bot[i] as Vector3))
		c += (t[i] + b[i]) * 0.125
	var faces := [["t", t[0], t[1], t[2], t[3]], ["b", b[0], b[1], b[2], b[3]]]
	for i in range(4):
		faces.append([str(i), t[i], t[(i + 1) % 4], b[(i + 1) % 4], b[i]])
	for f: Array in faces:
		if skip.contains(str(f[0])):
			continue
		var n: Vector3 = ((f[3] as Vector3) - (f[1] as Vector3)).cross((f[4] as Vector3) - (f[2] as Vector3))
		if n.length_squared() < 1e-10:
			continue
		n = n.normalized()
		if n.dot(((f[1] as Vector3) + (f[3] as Vector3)) * 0.5 - c) < 0.0:
			n = -n
		m.quad(f[1], f[2], f[3], f[4], n)


## a wall along x whose top and foot slope from (x0, y0) to (x1, y1): `h` over the line and `under` below it
func slope_wall(mat: String, x0: float, y0: float, x1: float, y1: float, z0: float, z1: float, h: float, under: float, skip := "") -> void:
	hexa(mat, [Vector3(x0, y0 + h, z0), Vector3(x1, y1 + h, z0), Vector3(x1, y1 + h, z1), Vector3(x0, y0 + h, z1)],
		[Vector3(x0, y0 - under, z0), Vector3(x1, y1 - under, z0), Vector3(x1, y1 - under, z1), Vector3(x0, y0 - under, z1)], skip)


func shaft(mat: String, foot: Vector3, h: float, r0: float, r1: float, n := 14, cap := false) -> void:
	block(mat).shaft(frame, foot, h, r0, r1, n, cap)


func ball(mat: String, c: Vector3, r: float, n := 12) -> void:
	block(mat).ball(frame, c, r, n)


## the gathered stone, a mesh a material, under one node
func emit(parent: Node3D, node_name: String, shadow := true) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	parent.add_child(root)
	var pal: Dictionary = XaPbrMaterials.get_palette()
	var keys: Array = parts.keys()
	keys.sort()
	for k: String in keys:
		var m: Material = extra.get(k, pal.get(k, null))
		var mesh: ArrayMesh = (parts[k] as Block).mesh(m)
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = k
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root


# ------------------------------------------------------------------------------------------------------------ colliders
## an upright box between two corners of the frame `xf`
static func solid(body: StaticBody3D, xf: Transform3D, a: Vector3, b: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = (b - a).abs()
	cs.shape = bs
	cs.transform = xf * Transform3D(Basis.IDENTITY, (a + b) * 0.5)
	body.add_child(cs)


## a block under four top corners (world metres, in order round it), `t` thick: a convex solid, for a surface no box fits
static func slab(body: StaticBody3D, top: Array, t: float) -> void:
	var c := Vector3.ZERO
	for q: Vector3 in top:
		c += q * 0.25
	var pts := PackedVector3Array()
	for q: Vector3 in top:
		pts.append(q - c)
		pts.append(q - c - Vector3(0.0, t, 0.0))
	var cs := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	shape.points = pts
	cs.shape = shape
	cs.position = c
	body.add_child(cs)


## a slab `t` thick whose top runs from p0 to p1 (the middles of its two ends), level across, `half_w` either side: a stair's
## flight, a path on a slope, a rail
static func ramp(body: StaticBody3D, xf: Transform3D, p0: Vector3, p1: Vector3, half_w: float, t: float) -> void:
	var d := p1 - p0
	var l := d.length()
	if l < 0.01:
		return
	var ex := d / l
	var ez := Vector3(-d.z, 0.0, d.x).normalized()
	var ey := ez.cross(ex)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(l, t, half_w * 2.0)
	cs.shape = bs
	cs.transform = xf * Transform3D(Basis(ex, ey, ez), (p0 + p1) * 0.5 - ey * (t * 0.5))
	body.add_child(cs)
