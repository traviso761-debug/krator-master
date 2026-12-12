extends RefCounted
## THE WARD'S CART RAMPS (the owner, 2026-12-11: "draw some ramps"). The lower ward stands in three terraces (40-ls-plan.js
## P.WARD: y -7.5 to z -130, -4.5 to z -60, -1.5 beyond), and the only way between them was the avenue's flight of steps,
## which the carts climbed. A riser is a retaining wall with a parapet 0.6 m over the terrace above, from |x| 13 out
## (godot/tests/longsong_ramps_test.gd probed it): only beside the avenue's steps, inside the avenue's flank walls, does
## the ground slope up to the terrace with no wall. So each ramp runs up an avenue flank (x 8.8 to 12.4 from the middle,
## between the flank wall's kerb and the steps), rising along z at 1:8 to a landing that ends where the ground has
## reached the terrace above; a kerb runs along each side. Drawn in the
## case's own wall and paving materials (its buckets `longsong:wall` and `longsong:paving`), solid (a convex wedge, the
## landing and the kerb boxes), in the case's page frame (a child of the case's node).
## `points(r)` gives a ramp's way for the walk graph (ov_monastery_sim.gd adds it to the people's and the carts' graphs,
## and the carts leave the steps).

const W := 3.6           # the ramp's width (m), across x
const KERB_H := 0.45
const KERB_T := 0.25
## [id, x0, x1 (its sides), z at its foot (low), z at its top, z where its landing ends, y low, y top]
const RAMPS := [
	["ramp-130w", -12.4, -8.8, -155.0, -131.0, -128.2, -7.5, -4.5],
	["ramp-60e", 8.8, 12.4, -85.0, -61.0, -58.2, -4.5, -1.5],
]

var stats := {}


static func frame(r: Array) -> Dictionary:
	return {"x0": float(r[1]), "x1": float(r[2]), "xc": (float(r[1]) + float(r[2])) * 0.5, "z0": float(r[3]), "z1": float(r[4]),
		"z2": float(r[5]), "y0": float(r[6]), "y1": float(r[7])}


## the ramp's way, page frame: its foot on the lower terrace, up its middle every ~4 m, the landing, the terrace above
static func points(r: Array) -> Array:
	var f := frame(r)
	var out: Array = [Vector3(f["xc"], f["y0"], f["z0"] - 2.0)]
	var n := int(ceil((float(f["z1"]) - float(f["z0"])) / 4.0))
	for k in range(n + 1):
		var t := float(k) / float(n)
		out.append(Vector3(f["xc"], lerpf(f["y0"], f["y1"], t), lerpf(f["z0"], f["z1"], t)))
	out.append(Vector3(f["xc"], f["y1"], f["z2"] - 0.6))
	out.append(Vector3(f["xc"], f["y1"], f["z2"] + 2.0))
	return out


## the deck's height at page z (the slope, then the landing)
static func deck_y(r: Array, z: float) -> float:
	var f := frame(r)
	return lerpf(f["y0"], f["y1"], clampf((z - float(f["z0"])) / (float(f["z1"]) - float(f["z0"])), 0.0, 1.0))


func build(case_node: Node3D) -> int:
	var wall_mat := _bucket_material(case_node, "longsong:wall")
	var pave_mat := _bucket_material(case_node, "longsong:paving")
	var holder := Node3D.new()
	holder.name = "CartRamps"
	case_node.add_child(holder)
	var n := 0
	for r: Array in RAMPS:
		holder.add_child(_ramp(r, wall_mat, pave_mat))
		n += 1
	stats = {"ramps": n, "wall_mat": wall_mat != null, "pave_mat": pave_mat != null}
	return n


static func _bucket_material(case_node: Node3D, label: String) -> Material:
	var b := case_node.get_node_or_null("Buckets")
	if b == null:
		return null
	for c in b.get_children():
		var k: Variant = c.get_meta("krator", {})
		if k is Dictionary and str((k as Dictionary).get("label", "")) == label and c is MeshInstance3D:
			var mi := c as MeshInstance3D
			return mi.material_override if mi.material_override != null else mi.get_active_material(0)
	return null


func _ramp(r: Array, wall_mat: Material, pave_mat: Material) -> Node3D:
	var f := frame(r)
	var node := Node3D.new()
	node.name = str(r[0])
	var xa: float = f["x0"]
	var xb: float = f["x1"]
	var z0: float = f["z0"]
	var z1: float = f["z1"]
	var z2: float = f["z2"]
	var y0: float = f["y0"]
	var y1: float = f["y1"]
	var yb := y0 - 0.3
	# the deck: the slope and the landing, paving
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var slope_len := Vector2(z1 - z0, y1 - y0).length()
	_quad(top, Vector3(xa, y0, z0), Vector3(xb, y0, z0), Vector3(xb, y1, z1), Vector3(xa, y1, z1), Vector3.UP, Vector2.ZERO, Vector2(W, slope_len))
	_quad(top, Vector3(xa, y1, z1), Vector3(xb, y1, z1), Vector3(xb, y1, z2), Vector3(xa, y1, z2), Vector3.UP, Vector2(0, slope_len), Vector2(W, z2 - z1))
	top.generate_normals()
	top.generate_tangents()
	var top_mi := MeshInstance3D.new()
	top_mi.name = "Deck"
	top_mi.mesh = top.commit()
	if pave_mat != null:
		top_mi.material_override = pave_mat
	node.add_child(top_mi)
	# the sides down to the flank's ground, the landing's end, and a kerb along each side
	var sd := SurfaceTool.new()
	sd.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: Array in [[xa, -1.0], [xb, 1.0]]:
		var x: float = side[0]
		var o := Vector3(float(side[1]), 0, 0)
		_quad(sd, Vector3(x, yb, z0), Vector3(x, y0, z0), Vector3(x, y1, z1), Vector3(x, yb, z1), o, Vector2.ZERO, Vector2(z1 - z0, y1 - yb))
		_quad(sd, Vector3(x, yb, z1), Vector3(x, y1, z1), Vector3(x, y1, z2), Vector3(x, yb, z2), o, Vector2.ZERO, Vector2(z2 - z1, y1 - yb))
		var inw := -float(side[1]) * KERB_T
		_kerb(sd, Vector3(x, y0, z0), Vector3(x, y1, z1), inw, KERB_H)
		_kerb(sd, Vector3(x, y1, z1), Vector3(x, y1, z2), inw, KERB_H)
	_quad(sd, Vector3(xa, y1 - 0.5, z2), Vector3(xa, y1, z2), Vector3(xb, y1, z2), Vector3(xb, y1 - 0.5, z2), Vector3(0, 0, 1), Vector2.ZERO, Vector2(W, 0.5))
	sd.generate_normals()
	sd.generate_tangents()
	var sd_mi := MeshInstance3D.new()
	sd_mi.name = "Sides"
	sd_mi.mesh = sd.commit()
	if wall_mat != null:
		sd_mi.material_override = wall_mat
	node.add_child(sd_mi)
	# solids: the wedge under the slope, the landing's block, the two kerbs
	var body := StaticBody3D.new()
	body.name = "RampCollider"
	_convex(body, [Vector3(xa, yb, z0), Vector3(xb, yb, z0), Vector3(xa, yb, z1), Vector3(xb, yb, z1),
		Vector3(xa, y0, z0), Vector3(xb, y0, z0), Vector3(xa, y1, z1), Vector3(xb, y1, z1)])
	_convex(body, [Vector3(xa, yb, z1), Vector3(xb, yb, z1), Vector3(xa, yb, z2), Vector3(xb, yb, z2),
		Vector3(xa, y1, z1), Vector3(xb, y1, z1), Vector3(xa, y1, z2), Vector3(xb, y1, z2)])
	for side2: Array in [[xa, 1.0], [xb, -1.0]]:
		var x2: float = side2[0]
		var x3: float = x2 + float(side2[1]) * KERB_T
		_convex(body, [Vector3(x2, y0, z0), Vector3(x3, y0, z0), Vector3(x2, y0 + KERB_H, z0), Vector3(x3, y0 + KERB_H, z0),
			Vector3(x2, y1, z1), Vector3(x3, y1, z1), Vector3(x2, y1 + KERB_H, z1), Vector3(x3, y1 + KERB_H, z1),
			Vector3(x2, y1, z2), Vector3(x3, y1, z2), Vector3(x2, y1 + KERB_H, z2), Vector3(x3, y1 + KERB_H, z2)])
	node.add_child(body)
	node.set_meta("ramp", {"id": r[0]})
	return node


static func _convex(body: StaticBody3D, pts: Array) -> void:
	var sh := ConvexPolygonShape3D.new()
	sh.points = PackedVector3Array(pts)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


## a quad a b c d (corners in order round it), its outside `out`: wound so its front faces out (Godot 4's front faces wind
## clockwise: ((v1 - v0) x (v2 - v0)) . out < 0); uv in metres over a 2.4 m tile
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, uv0: Vector2, size: Vector2) -> void:
	var uvs := [uv0, uv0 + Vector2(size.x, 0), uv0 + size, uv0 + Vector2(0, size.y)]
	var vs := [a, b, c, d]
	var order := [0, 1, 2, 0, 2, 3] if (b - a).cross(c - a).dot(out) < 0.0 else [0, 2, 1, 0, 3, 2]
	for i: int in order:
		st.set_uv(uvs[i] / 2.4)
		st.add_vertex(vs[i])


## a kerb along a b (a sloped or level line on the ramp's side): `inw` its thickness toward the deck (signed, along x),
## `h` its height: its top, its outer face and its inner face
static func _kerb(st: SurfaceTool, a: Vector3, b: Vector3, inw: float, h: float) -> void:
	var up := Vector3(0, h, 0)
	var iv := Vector3(inw, 0, 0)
	var L := a.distance_to(b)
	var outside := Vector3(-signf(inw), 0, 0)
	_quad(st, a + up, b + up, b + up + iv, a + up + iv, Vector3.UP, Vector2.ZERO, Vector2(L, absf(inw)))
	_quad(st, a, a + up, b + up, b, outside, Vector2.ZERO, Vector2(L, h))
	_quad(st, a + iv, b + iv, b + up + iv, a + up + iv, -outside, Vector2.ZERO, Vector2(L, h))
	# (its ends)
	_quad(st, a, a + iv, a + iv + up, a + up, Vector3(0, 0, -1), Vector2.ZERO, Vector2(absf(inw), h))
	_quad(st, b, b + iv, b + iv + up, b + up, Vector3(0, 0, 1), Vector2.ZERO, Vector2(absf(inw), h))
