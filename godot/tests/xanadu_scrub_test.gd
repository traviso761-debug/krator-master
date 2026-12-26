extends SceneTree
## THE SHRUBS OF THE OPEN COUNTRY (xanadu/xa_bushes.gd), near and far, on the drawn world's own land and nothing else (xanadu_bushes_test.gd reads them in
## the whole scene): each stands on the one the ground paints, as the tile the shader reads has it (esper/cells/ground_cells.res); the far ones are the
## near ones' own places further out, on the ground, none in water or on a trail, and they give way to the near.
##   godot --headless --path godot --script res://tests/xanadu_scrub_test.gd -- --soils

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandShape := preload("res://krator/land_shape.gd")
const LandWays := preload("res://krator/land_ways.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")

var passes := 0
var fails := 0


func ok(what: String, good: bool, more := "") -> void:
	print("%s  %s%s" % ["PASS" if good else "FAIL", what, "" if more == "" else ": " + more])
	if good:
		passes += 1
	else:
		fails += 1


func _initialize() -> void:
	_run()


func triangles(m: Mesh) -> int:
	var n := 0
	for q in m.get_surface_count():
		n += (m.surface_get_arrays(q)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return n


## how many of the bushes of a square of cells stand in the middle of a painted one, and how many there are; and the other way round, how many cells are painted
## with one and have none: x, y, z. off: cells to shift the tile by (a negative)
func on_the_paint(img: Image, from: Vector2i, n: int, thick: bool, off := 0) -> Vector3i:
	var out := Vector3i.ZERO
	for j in range(from.y, from.y + n):
		for i in range(from.x, from.x + n):
			var b: Array = XaBushes.bush_of(i, j, thick)
			# the cell's own draw, where its bush would sit
			var ti := float(posmod(i, 128))
			var tj := float(posmod(j, 128))
			var o := Vector2(XaBushes.hsh(ti + 5.0, tj + 74.0), XaBushes.hsh(ti + 83.0, tj + 9.0)) * 0.7 + Vector2.ONE * 0.15
			if not b.is_empty():
				out.y += 1
				o = Vector2(b[0], b[1]) / XaBushes.CELL + XaBushes.OFF - Vector2(i, j)
			var t := Vector2i(((Vector2(posmod(i + off, 128), posmod(j, 128)) + o) * 8.0).floor()).clampi(0, 1023)
			var c := img.get_pixelv(t)
			var q := (Vector2(i, j) + o - XaBushes.OFF) * 8.0
			var bden := 0.04 + 0.18 * smoothstep(0.45, 0.85, XaBushes.vn(q.x * 0.006 + 7.0, q.y * 0.006 + 3.0))
			if thick:
				var s := Vector2(0.8 * q.x - 0.6 * q.y, 0.6 * q.x + 0.8 * q.y)
				bden = 0.012 + 0.20 * smoothstep(0.50, 0.72, XaBushes.vn(s.x * 0.0055 + 7.0, s.y * 0.0085 + 3.0))
				bden += 0.55 * smoothstep(0.70, 0.80, XaBushes.vn(s.x * 0.031 + 19.0, s.y * 0.031 + 43.0))
			var painted := c.a * 2.0 < 0.62 and c.b <= bden
			if not b.is_empty() and painted:
				out.x += 1
			elif b.is_empty() and painted and c.a * 2.0 < 0.3:
				out.z += 1
	return out


func _run() -> void:
	await process_frame
	# ---- a shrub and its paint
	var cells: Image = (load("res://esper/cells/ground_cells.res") as Image).get_region(Rect2i(0, 1024, 1024, 1024))
	var a := on_the_paint(cells, Vector2i(-300, 411), 90, false)
	ok("each shrub stands on the one the ground paints there, a kilometre and more from where the tile began too", a.y > 500 and a.x == a.y, "%d of %d" % [a.x, a.y])
	ok("and none is painted that has no shrub", a.z == 0, str(a.z))
	var c := on_the_paint(cells, Vector2i(-300, 411), 90, true)
	ok("so it is with the thickets the biomes' ground has", c.y > 1.2 * a.y and c.x == c.y and c.z == 0, "%d of %d" % [c.x, c.y])
	var w := on_the_paint(cells, Vector2i(-300, 411), 90, false, 5)
	ok("  negative: against the tile five cells on few would", w.x < 0.3 * w.y, "%d of %d" % [w.x, w.y])
	var code := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	ok("the ground asks for as much grass under one as the shrub itself does", code.contains("step(0.12 + 0.60 * fract(floor(ch * 255.0 + 0.5) * 0.618034), grass * green)")
		and code.contains("vec2 aslant = vec2(0.8 * sq.x - 0.6 * sq.y, 0.6 * sq.x + 0.8 * sq.y);")
		and code.contains("float bden = 0.012 + 0.20 * smoothstep(0.50, 0.72, vn(aslant * vec2(0.0055, 0.0085) + vec2(7.0, 3.0)));")
		and code.contains("bden += 0.55 * smoothstep(0.70, 0.80, vn(aslant * 0.031 + vec2(19.0, 43.0)));"))
	# ---- the land
	var anchor := Node3D.new()
	root.add_child(anchor)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("SKIP  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1 if fails > 0 else 0)
		return
	region.set("land_ways", LandWays.make(region))
	region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
	var smp: RefCounted = XaSampler.new(region, null)
	smp.set("lie", BiomeLie.make(region.get("off")))
	var b: Node3D = XaBushes.new()
	b.set("sampler", smp)
	anchor.add_child(b)
	await process_frame
	var e: Vector2 = region.call("sphere_to_scene", -228650.0, -61230.0)      # (the trail from Theodiga to Qiblai, in a valley of the woods)
	var k := Vector2i(((e / XaBushes.CELL + XaBushes.OFF) / XaBushes.FC).floor())
	var mid := (Vector2(k) * XaBushes.FC + Vector2.ONE * (0.5 * XaBushes.FC) - XaBushes.OFF) * XaBushes.CELL
	# ---- a far block's are the near ones' own
	var t0 := Time.get_ticks_usec()
	var buf: PackedFloat32Array = b.call("_far_plan", k)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	var n := buf.size() / 20
	var near := {}
	for t: Transform3D in (b.call("_place", mid) as Array)[0]:
		near[Vector2i((Vector2(t.origin.x, t.origin.z) * 10.0).round())] = t
	var same := 0
	var most := 0
	var float_off := 0.0
	var wet := 0
	for q in n:
		var x := buf[q * 20 + 3] + mid.x
		var y := buf[q * 20 + 7]
		var z := buf[q * 20 + 11] + mid.y
		float_off = maxf(float_off, absf(y + 0.25 - float(region.call("height_at", x, z))))
		if bool(smp.call("kept_out", x, z)) or absf(float((region.get("land_ways") as Object).call("near", x, z, 3.0))) < 1.3 or float(smp.call("water_h", x, z)) > y:
			wet += 1
		if Vector2(x, z).distance_to(mid) < XaBushes.NEAR - 0.5:
			most += 1
			var t: Variant = near.get(Vector2i((Vector2(x, z) * 10.0).round()))
			if t != null and (t as Transform3D).origin.distance_to(Vector3(x, y, z)) < 0.35:
				same += 1
	ok("the far ones are the near ones' own places and heights", most > 15 and same >= most - 1, "%d of %d, a block of %d in %.0f ms" % [same, most, n, ms])
	ok("they stand on the ground, off the water and the trail", n > 20 and float_off < 0.02 and wet == 0, "%.3f m, %d" % [float_off, wet])
	var up := 0.0
	for q in n:
		up = maxf(up, absf(buf[q * 20 + 7] + 1.25 - float(region.call("height_at", buf[q * 20 + 3] + mid.x, buf[q * 20 + 11] + mid.y))))
	ok("  negative: a metre up they would not", up > 0.9)
	# ---- they come and go with the eye
	b.call("rebuild", e)
	b.call("rebuild_far", e)
	var there: Dictionary = b.get("_far")
	var far_block := Vector2i(((e + Vector2(900.0, 0.0)) / XaBushes.CELL + XaBushes.OFF) / XaBushes.FC)
	ok("they stand to a kilometre and more round the eye", int(b.get("far_count")) > 800 and there.size() > 50, "%d in %d blocks" % [b.get("far_count"), there.size()])
	var hole: Vector3 = (b.get("_far_mat") as ShaderMaterial).get_shader_parameter("hole")
	ok("and give way to the near ones where these stand", Vector2(hole.x, hole.y).distance_to(e) < 1.0 and is_equal_approx(hole.z, XaBushes.NEAR), str(hole))
	var had := there.keys()
	b.call("rebuild_far", e + Vector2(3000.0, 0.0))
	var left := 0
	for q: Vector2i in had:
		left += int(there.has(q))
	ok("three kilometres on they are others", left == 0 and there.size() > 50, "%d of the old ones, %d blocks" % [left, there.size()])
	# ---- the near ones: all the boughs of a shrub within FULL, one in three past it and for the shadow of every one
	var kinds := XaBushes.SHAPES.size()
	var mms: Array = b.get("_mms")
	var stands := [0, 0, 0]
	var share := 0.0
	for q in mms.size():
		stands[q / kinds] += (mms[q] as MultiMesh).instance_count
	for q in kinds:
		share = maxf(share, float(triangles(XaBushes.scrub_mesh(q, true))) / triangles(XaBushes.scrub_mesh(q)))
	if OS.get_cmdline_user_args().has("--old-scrub"):
		ok("the old shrubs are one mesh a shape, near and far, and cast their own shadows", mms.size() == kinds and stands[0] > 0, str(stands))
	else:
		ok("past 60 m, and in the shadow maps, a shrub has under half the triangles", share < 0.5 and mms.size() == 3 * kinds, "%.2f" % share)
		ok("each one near by has its shadow, and there are others past it", stands[0] > 0 and stands[2] == stands[0] and stands[1] > 0, str(stands))
		ok("  negative: one with all its boughs in its place is caught", not float(triangles(XaBushes.scrub_mesh(0, false))) / triangles(XaBushes.scrub_mesh(0)) < 0.5)
	# ---- a mesh for each stage, its faces outward
	var m: ArrayMesh = XaBushes.far_mesh()
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var inward := 0
	for q in range(0, idx.size(), 3):
		inward += int((v[idx[q + 1]] - v[idx[q]]).cross(v[idx[q + 2]] - v[idx[q]]).dot(v[idx[q]] + v[idx[q + 1]] + v[idx[q + 2]]) >= 0.0)
	ok("six lumps of 18 triangles, every face outward", idx.size() / 3 == 108 and inward == 0, "%d triangles, %d inward" % [idx.size() / 3, inward])
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
