extends SceneTree
## Skywatch's height_at is the height of the ground as it is drawn (skywatch/sw_terrain_flora.gd), headless:
##   godot --headless --path godot --script res://tests/skywatch_ground_test.gd
## Plants, props and people are stood on the ground with height_at. A 4 m cell is drawn as the triangles (a, d, b) and
## (b, d, c): a = corner (0,0), d = (1,0), b = (0,1), c = (1,1). They share the edge d-b, so the ground at the middle of a
## cell is the mean of its corners (1,0) and (0,1). Until 2026-12-24 height_at split the cell along the other diagonal and
## was up to 7.8 m off at the cliffs. Everything here is read from what the scene's own builder makes: the triangles from
## the meshes, the ground one walks on from their colliders. The negative is the old split on the same corners.
## The 3D grass stands on that ground too: its cells are built as the scene builds them and each tuft's foot is measured.
## (Until 2026-12-25 it had a ground of its own: 3 m under the drawn one round the town, overhead in the outskirts.)
const TerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")
const Celestial := preload("res://skywatch/sw_celestial.gd")
const Grass := preload("res://krator/biome_testbed_grass.gd")
const MM := 0.001
const SNAP := 0.0002               # Godot keeps a collider's corners to 0.1 mm

var terrain: RefCounted = null
var holder: Node3D = null
var tiles: Array[MeshInstance3D] = []
var ticks := 0
var fails := 0


## the ground needs one material, whichever it is
class Mats extends RefCounted:
	func get_mat(_key: String) -> Material:
		return StandardMaterial3D.new()


func ok(what: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	print(("PASS  " if cond else "FAIL  "), what, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var celestial: RefCounted = Celestial.new()
	celestial.call("setup", null)
	terrain = TerrainFlora.new()
	terrain.call("configure_spurs", celestial.call("get_minaret_blueprint_specs"))
	holder = Node3D.new()
	root.add_child(holder)
	terrain.call("_build_near_and_far_terrain", holder, Mats.new())
	for n: Node in holder.get_children():
		if n.name.begins_with("CanyonTile_"):
			tiles.append(n as MeshInstance3D)


## height_at's split before 2026-12-24: along the diagonal (0,0)-(1,1)
static func old_split(fx: float, fz: float, h00: float, h10: float, h01: float, h11: float) -> float:
	if fx <= fz:
		return h00 + fz * (h01 - h00) + fx * (h11 - h01)
	return h00 + fx * (h10 - h00) + fz * (h11 - h10)


## how far each value is from the drawn height: the count over 1 mm, 0.1 m and 0.5 m, and the worst with its place
class Off extends RefCounted:
	var n := 0
	var over := [0, 0, 0]
	var worst := 0.0
	var at := Vector2.ZERO

	func add(got: float, want: float, x: float, z: float) -> void:
		var e := absf(got - want)
		if is_nan(e):               # (no ground there)
			e = INF
		n += 1
		over[0] += 1 if e > MM else 0
		over[1] += 1 if e > 0.1 else 0
		over[2] += 1 if e > 0.5 else 0
		if e > worst:
			worst = e
			at = Vector2(x, z)

	func note() -> String:
		return "%d of %d over 1 mm, %d over 0.1 m, %d over 0.5 m; the worst %.4f m at (%.1f, %.1f)" % [over[0], n, over[1], over[2], worst, at.x, at.y]


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if ticks < 3:                   # the colliders are in the space from the first step on
		return false
	var step: float = terrain.get("_near_step")
	var half: float = terrain.get("_near_half")
	var cols: int = terrain.get("_near_nx")
	var rows: int = terrain.get("_near_nz")

	# 1. the ground as it is drawn: the corners' heights, and each triangle
	var H := PackedFloat32Array()
	H.resize((cols + 1) * (rows + 1))
	H.fill(NAN)
	var drawn := PackedByteArray()
	drawn.resize(cols * rows)
	var other_edge := 0
	var other_faces := 0
	var by_triangle := Off.new()
	for t: MeshInstance3D in tiles:
		var arr: Array = t.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for v: Vector3 in V:
			H[roundi((v.z + half) / step) * (cols + 1) + roundi((v.x + half) / step)] = v.y
		var shape := (t.get_node("GroundCol").get_child(0) as CollisionShape3D).shape as ConcavePolygonShape3D
		var F: PackedVector3Array = shape.get_faces()
		if F.size() != I.size():
			other_faces += absi(F.size() - I.size())
		for k in range(0, I.size(), 3):
			var p := V[I[k]]
			var q := V[I[k + 1]]
			var r := V[I[k + 2]]
			var mid := (p + q + r) / 3.0
			by_triangle.add(float(terrain.call("height_at", mid.x, mid.z)), mid.y, mid.x, mid.z)
			if k < F.size() and (F[k].distance_to(p) > SNAP or F[k + 1].distance_to(q) > SNAP or F[k + 2].distance_to(r) > SNAP):
				other_faces += 1
			# the triangle's long edge is the one its cell is split along: it has to run from (1,0) to (0,1)
			var ci := floori((mid.x + half) / step)
			var cj := floori((mid.z + half) / step)
			drawn[cj * cols + ci] += 1
			var on_edge := 0
			for w: Vector3 in [p, q, r]:
				var i := roundi((w.x + half) / step) - ci
				var j := roundi((w.z + half) / step) - cj
				if i + j == 1:
					on_edge += 1
			if on_edge != 2:
				other_edge += 1
	var portals := 0
	var broken := 0
	for c in range(cols * rows):
		var x := -half + (float(c % cols) + 0.5) * step
		var z := -half + (floorf(float(c) / float(cols)) + 0.5) * step
		var portal := TerrainFlora.is_mesa_basement_portal_quad(x, z)
		portals += 1 if portal else 0
		broken += 1 if drawn[c] != (0 if portal else 2) else 0
	var bare := 0
	for h: float in H:
		bare += 1 if is_nan(h) else 0
	ok("the ground is drawn as two triangles a cell that share the edge (1,0)-(0,1)", other_edge == 0 and broken == 0 and bare == 0,
		"%d cells in %d tiles, %d of them left open for the portals; %d triangles on another edge, %d cells without two, %d corners without a height" % [
		cols * rows, tiles.size(), portals, other_edge, broken, bare])
	ok("the ground's collider is made of the same triangles", other_faces == 0, "%d of %d differ" % [other_faces, by_triangle.n])

	# 2. height_at at the middle of every cell, against the mean of the two corners its triangles share
	var now := Off.new()
	var before := Off.new()
	for j in range(rows):
		var z := -half + (float(j) + 0.5) * step
		for i in range(cols):
			var x := -half + (float(i) + 0.5) * step
			var k := j * (cols + 1) + i
			var h10 := H[k + 1]
			var h01 := H[k + cols + 1]
			var want := (h10 + h01) * 0.5
			now.add(float(terrain.call("height_at", x, z)), want, x, z)
			before.add(old_split(0.5, 0.5, H[k], h10, h01, H[k + cols + 2]), want, x, z)
	ok("height_at at the middle of every cell is the mean of the corners (1,0) and (0,1), within 1 mm", now.n == cols * rows and now.over[0] == 0, now.note())
	ok("NEG the old split, along (0,0)-(1,1), is not", before.over[0] > 0 and before.worst > 1.0, before.note())
	ok("height_at at the middle of every drawn triangle is the triangle's own height, within 1 mm", by_triangle.over[0] == 0, by_triangle.note())

	# 3. and it is what one stands on: a ray down through the middle of every drawn cell
	var space := root.world_3d.direct_space_state
	var ray := PhysicsRayQueryParameters3D.new()
	var stood := Off.new()
	for j in range(rows):
		for i in range(cols):
			if drawn[j * cols + i] == 0:
				continue
			var x := -half + (float(i) + 0.5) * step
			var z := -half + (float(j) + 0.5) * step
			var h := float(terrain.call("height_at", x, z))
			ray.from = Vector3(x, h + 20.0, z)
			ray.to = Vector3(x, h - 20.0, z)
			var hit := space.intersect_ray(ray)
			stood.add(h, (hit["position"] as Vector3).y if not hit.is_empty() else NAN, x, z)
	ok("a ray down onto the collider meets the ground at height_at, within 1 mm", stood.over[0] == 0, stood.note())

	# 4. the 3D grass: every tuft of the cells round seven places, one of them past the edge of the 4 m ground
	var smp: RefCounted = terrain.call("make_grass_sampler")
	var ctx: Dictionary = Grass._make_ctx(smp)
	var tufts := Off.new()
	var past := 0
	var kept := 0
	var open := 0
	for e: Vector2 in [Vector2(80, 120), Vector2(120, -60), Vector2(0, 140), Vector2(-150, 157), Vector2(0, -40), Vector2(-276, 72), Vector2(500, 0)]:
		for li in 3:
			var size: float = Grass.L_CELL[li]
			for cz in range(floori(e.y / size) - 2, floori(e.y / size) + 3):
				for cx in range(floori(e.x / size) - 2, floori(e.x / size) + 3):
					var buf: PackedFloat32Array = Grass._build_cell(smp, ctx, li, cx, cz)[Grass.L_NAME[li]]
					var ox := floorf(float(cx) * size / Grass.BLOCK) * Grass.BLOCK
					var oz := floorf(float(cz) * size / Grass.BLOCK) * Grass.BLOCK
					for k in range(0, buf.size(), 16):
						var x := buf[k + 3] + ox
						var z := buf[k + 11] + oz
						if absf(x) >= half or absf(z) >= half:
							past += 1
							continue
						tufts.add(buf[k + 7], float(terrain.call("height_at", x, z)), x, z)
						open += 1 if TerrainFlora.is_mesa_basement_portal_quad((floorf(x / step) + 0.5) * step, (floorf(z / step) + 0.5) * step) else 0
						for r: Rect2 in smp.get("BUILT"):
							kept += 1 if r.grow(-1.5).has_point(Vector2(x, z)) else 0
	# (a buffer is translated to its 1 km block, so a tuft's place comes back to within 0.1 mm: up to 1 mm of height on a cliff)
	ok("every tuft of grass stands on the drawn ground, within 5 mm", tufts.n > 50000 and tufts.worst < 0.005, tufts.note())
	ok("no grass past the ground drawn in 4 m cells, over a portal's open cell, nor through what is built on it", past + open + kept == 0,
		"%d past it, %d over a portal, %d in the keep-outs" % [past, open, kept])
	var stale := Off.new()          # the summit dome alone, which the grass's own ground was made from
	for i in range(0, 72900, 97):
		var x := -half + (float(i % 270) + 0.5) * step
		var z := -half + (floorf(i / 270.0) + 0.5) * step
		stale.add(TerrainFlora.scale_model_rel_y(x, z), float(terrain.call("height_at", x, z)), x, z)
	ok("NEG the scale model's dome, which the grass stood on, is not that ground", stale.over[2] > stale.n / 2, stale.note())
	print("%s: %d failed" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
	return true
