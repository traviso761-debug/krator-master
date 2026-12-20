extends SceneTree
## The vine generator (krator/vines/kvines.gd, KVines). Checks, each with a negative:
##   closest_on_triangle gives the foot of the perpendicular inside a triangle and the nearest corner outside it
##   a strand hugging a trunk (TubeSurface) keeps its skin at the offset from the bark at every point, and climbs
##   a strand hugging a wall (MeshSurface on a box) keeps to the box's skin at every point
##   a festoon (hang_between) starts and ends on its anchors and sags below both; a drop (hang_drop) hangs below its top
##   every triangle of the bark and the leaves winds clockwise about its vertex normal (Godot's front face)
##   a filter that refuses a region ends the strand at its edge
##   with the licensed submodule, the materials carry the pack's maps
##   godot --headless --path godot -s res://tests/vines/kvines_test.gd

var fails: Array = []
var rep := {}


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func neg(fault_seen: bool, what: String) -> void:
	if not fault_seen:
		fails.append("NEGATIVE did not fail: " + what)


## the worst gap between the strand's skin and the surface, over every point
static func skin_err(surf: Variant, pts: Array, off: float) -> float:
	var worst := 0.0
	for p4: Vector4 in pts:
		var c := Vector3(p4.x, p4.y, p4.z)
		var h: Array = KVines._near(surf, c)
		var gap := c.distance_to(h[0]) - p4.w
		worst = maxf(worst, absf(gap - off))
	return worst


## triangles of a committed node whose winding does not run clockwise about their vertex normals
static func bad_winding(n: Node) -> Array:
	var bad := 0
	var total := 0
	for c: Node in n.get_children():
		var mi := c as MeshInstance3D
		if mi == null:
			continue
		var a: Array = mi.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var I := PackedInt32Array()
		if a[Mesh.ARRAY_INDEX] is PackedInt32Array:
			I = a[Mesh.ARRAY_INDEX]
		else:
			for k: int in range(V.size()):
				I.append(k)
		for t: int in range(0, I.size(), 3):
			var i0 := I[t]
			var i1 := I[t + 1]
			var i2 := I[t + 2]
			var fn := (V[i1] - V[i0]).cross(V[i2] - V[i0])
			if fn.length_squared() < 1e-14:
				continue
			total += 1
			if fn.dot(N[i0] + N[i1] + N[i2]) >= 0.0:
				bad += 1
	return [bad, total]


func _initialize() -> void:
	# 1. closest point on a triangle
	var A := Vector3(0, 0, 0)
	var Bv := Vector3(2, 0, 0)
	var C := Vector3(0, 0, 2)
	check(KVines.closest_on_triangle(Vector3(0.5, 3.0, 0.5), A, Bv, C).distance_to(Vector3(0.5, 0, 0.5)) < 1e-5, "foot inside the triangle")
	check(KVines.closest_on_triangle(Vector3(-1, 1, -1), A, Bv, C).distance_to(A) < 1e-5, "nearest corner outside")
	neg(KVines.closest_on_triangle(Vector3(5, 1, 5), A, Bv, C).distance_to(Vector3(5, 0, 5)) > 0.5, "a point beyond the hypotenuse is not on the triangle's plane foot")

	# 2. hugging a trunk: a tapered column 3 m -> 2 m radius, 40 m tall
	var trunk := KVines.TubeSurface.new([Vector4(0, 0, 0, 3.0), Vector4(0, 20, 0, 2.6), Vector4(0, 40, 0, 2.0)])
	var B := KVines.Batch.new(7)
	var P := {"length": 25.0, "r0": 0.15, "r1": 0.03, "offset": 0.05, "climb": 0.6, "leaf_every": 0.6}
	var g: Dictionary = KVines.grow_hug(B, trunk, Vector3(3.5, 0.5, 0), Vector3.UP, P)
	var pts: Array = g["pts"]
	check(pts.size() > 20, "the trunk strand grew %d points" % pts.size())
	var e_trunk := skin_err(trunk, pts, 0.05)
	rep["trunk_skin_err"] = e_trunk
	check(e_trunk < 0.01, "the trunk strand's skin strays %.3f m from the offset" % e_trunk)
	var top_y: float = (pts[pts.size() - 1] as Vector4).y
	check(top_y > 8.0, "the trunk strand climbed to %.1f m" % top_y)
	# negative: the same points pushed out 0.4 m are caught
	var moved: Array = []
	for p4: Vector4 in pts:
		var c := Vector3(p4.x, p4.y, p4.z)
		var o := Vector3(c.x, 0, c.z).normalized()
		moved.append(Vector4(c.x + o.x * 0.4, c.y, c.z + o.z * 0.4, p4.w))
	neg(skin_err(trunk, moved, 0.05) > 0.3, "a strand lifted off the bark")

	# 3. hugging a wall: a 10 x 6 x 1 m box
	var box := BoxMesh.new()
	box.size = Vector3(10, 6, 1)
	var wall := KVines.MeshSurface.new(box, Transform3D(Basis.IDENTITY, Vector3(20, 3, 0)), 1.0)
	var g2: Dictionary = KVines.grow_hug(B, wall, Vector3(18, 0.3, 0.8), Vector3.UP, {"length": 12.0, "r0": 0.06, "offset": 0.03, "bark": "mossy"})
	var pts2: Array = g2["pts"]
	check(pts2.size() > 10, "the wall strand grew %d points" % pts2.size())
	var e_wall := skin_err(wall, pts2, 0.03)
	rep["wall_skin_err"] = e_wall
	if e_wall >= 0.01:
		for k: int in range(pts2.size()):
			var q4: Vector4 = pts2[k]
			var hq: Array = KVines._near(wall, Vector3(q4.x, q4.y, q4.z))
			var gq: float = Vector3(q4.x, q4.y, q4.z).distance_to(hq[0]) - q4.w
			if absf(gq - 0.03) >= 0.01:
				print("  wall stray ", k, "/", pts2.size(), " at ", q4, " nearest ", hq[0], " n ", hq[1], " gap ", gq)
				break
	check(e_wall < 0.01, "the wall strand's skin strays %.3f m" % e_wall)
	var outside := true
	for p4: Vector4 in pts2:
		var q := Vector3(p4.x, p4.y, p4.z) - Vector3(20, 3, 0)
		outside = outside and (absf(q.x) > 5.0 or absf(q.y) > 3.0 or absf(q.z) > 0.5)
	check(outside, "a wall strand point is inside the wall")

	# 4. a filter ends the strand at its edge
	var g3: Dictionary = KVines.grow_hug(B, trunk, Vector3(-3.5, 0.5, 0), Vector3.UP, P, func(p: Vector3) -> bool: return p.y < 5.0)
	var hi := 0.0
	for p4: Vector4 in g3["pts"]:
		hi = maxf(hi, p4.y)
	check(hi < 5.0, "the filtered strand passed its edge (%.1f)" % hi)
	neg(top_y >= 5.0, "the unfiltered strand stayed under the edge, so the filter proves nothing")

	# 5. hanging
	var a := Vector3(0, 30, 10)
	var b := Vector3(12, 32, 10)
	var fest: Array = KVines.hang_between(B, a, b, {"droop": 0.3, "r0": 0.1})
	var f0: Vector4 = fest[0]
	var f1: Vector4 = fest[fest.size() - 1]
	check(Vector3(f0.x, f0.y, f0.z).distance_to(a) < 1e-4 and Vector3(f1.x, f1.y, f1.z).distance_to(b) < 1e-4, "the festoon leaves its anchors")
	var lowest := INF
	for p4: Vector4 in fest:
		lowest = minf(lowest, p4.y)
	rep["festoon_sag"] = 30.0 - lowest
	check(lowest < 30.0 - 1.0, "the festoon sags %.2f m" % (30.0 - lowest))
	var drop: Array = KVines.hang_drop(B, Vector3(0, 30, -10), 15.0, {"r0": 0.1})
	var d_end: Vector4 = drop[drop.size() - 1]
	check(d_end.y < 30.0 - 8.0, "the drop hangs to %.1f m" % d_end.y)

	# 6. winding of everything drawn
	var node: Node3D = B.commit("TestVines")
	var w: Array = bad_winding(node)
	rep["tris_checked"] = w[1]
	rep["stats"] = B.stats()
	check(int(w[1]) > 500, "only %d triangles drawn" % int(w[1]))
	check(int(w[0]) == 0, "%d of %d triangles wind the wrong way" % [int(w[0]), int(w[1])])
	# negative: a mesh with its indices reversed is caught
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.add_vertex(Vector3(0, 0, 0))
	st.add_vertex(Vector3(1, 0, 0))
	st.add_vertex(Vector3(0, 0, 1))
	var ok_mi := MeshInstance3D.new()
	ok_mi.mesh = st.commit()
	var probe := Node3D.new()
	probe.add_child(ok_mi)
	check(int(bad_winding(probe)[0]) == 0, "a clockwise up-facing triangle was called wrong")
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	st2.set_normal(Vector3.UP)
	st2.add_vertex(Vector3(0, 0, 0))
	st2.add_vertex(Vector3(0, 0, 1))
	st2.add_vertex(Vector3(1, 0, 0))
	var bad_mi := MeshInstance3D.new()
	bad_mi.mesh = st2.commit()
	var probe2 := Node3D.new()
	probe2.add_child(bad_mi)
	neg(int(bad_winding(probe2)[0]) == 1, "a counter-clockwise triangle")
	probe.free()
	probe2.free()

	# 7. materials
	rep["available"] = KVines.available()
	if KVines.available():
		var M := KVines.materials()
		var lm: StandardMaterial3D = M.get("leaf")
		var bm: StandardMaterial3D = M.get("bark")
		check(lm != null and lm.albedo_texture != null and lm.normal_texture != null, "the leaf material has its maps")
		check(lm != null and lm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, "the leaves are cut out")
		check(bm != null and bm.albedo_texture != null and bm.normal_texture != null, "the bark material has its maps")
		var img: Image = lm.albedo_texture.get_image()
		check(img != null and img.detect_alpha() != Image.ALPHA_NONE, "the leaf atlas carries its opacity")
		var leaves_mi := node.get_node_or_null("VineLeaves") as MeshInstance3D
		check(leaves_mi != null and leaves_mi.material_override == lm, "the leaves are drawn in the leaf material")
	else:
		print("KVINES SKIP materials: the licensed submodule is not checked out")
	node.free()

	print("KVINES ", JSON.stringify(rep))
	if fails.is_empty():
		print("KVINES PASS")
	else:
		for f: String in fails:
			print("  FAIL: ", f)
		print("KVINES FAIL (%d)" % fails.size())
	quit(0 if fails.is_empty() else 1)
