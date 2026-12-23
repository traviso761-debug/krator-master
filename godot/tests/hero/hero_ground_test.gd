extends SceneTree
## The hero rim's ground (krator/hero/ground/hero_ground.gd), headless. Looks are not judged here: Forward+ shots are.
##   godot --headless --path godot --script res://tests/hero/hero_ground_test.gd
## Each check has a negative: a fault put in on purpose that the same check must catch.
##   - every baked file opens, and holds what the scene asks of it;
##   - height_at is the ground as drawn: the ring grid's own triangles, posts moved and stones raised as ground_rim.gdshader
##     does it, within 2 cm where a walker stands (negative: the land read 0.5 m off);
##   - the rings close: every ring's hole is the finer ring's edge, wherever the eye is (negative: a ring left behind);
##   - the path can be walked: no step over 0.35 m, no slope over 35 degrees, nothing standing in it (negative: a wall across);
##   - rocks, trees and small plants stand in the ground: none floats (negative: the same rocks lifted half a metre);
##   - triangles round a walker, pictures and files stay within the budget stated below.
const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")
const BUDGET := {"triangles about a walker, millions": 34.0, "pictures as RGBA with mips, MB": 1150.0, "files, MB": 130.0}
const FILES := {"maps.bin": ["core_h", "outer_h"], "wall.bin": [], "far.bin": [], "rocks.bin": ["at"], "plants.bin": ["at"], "sky.bin": ["shape", "detail", "weather"]}

var passes := 0
var fails := 0
var g: Node3D
var _mips := {}


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", name, "  (" + detail + ")" if detail != "" else "")


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	_files()
	g = HeroGround.new()
	root.add_child(g)
	var t := Time.get_ticks_msec()
	g.build()
	ok("it builds", g.built and g.path_points().size() > 400, "%d ms, a path of %d points" % [Time.get_ticks_msec() - t, g.path_points().size()])
	if g.built:
		_drawn_ground()
		_rings_close()
		_path()
		_seated()
		_budget()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails else 0)


# ------------------------------------------------------------------------------------------------------------ the files
func _opens(path: String, parts: Array) -> String:
	if not FileAccess.file_exists(path):
		return "missing"
	var f := FileAccess.open(path, FileAccess.READ)
	if f.get_buffer(4).get_string_from_ascii() != "KHG1":
		return "not a baked file"
	f = null
	var b := HeroGround.blob(path)
	for p: String in parts:
		if HeroGround.part(b, p).is_empty():
			return "no " + p
	return ""


func _files() -> void:
	var bad := []
	for k: String in FILES:
		var why := _opens(HeroGround.DIR + k, FILES[k])
		if why != "":
			bad.append("%s: %s" % [k, why])
	for q: Array in [[HeroGround.SOIL, ["c", "n"]], [HeroGround.ROCK, ["c", "n"]], [["scan_a0", "scan_a1", "scan_a2", "scan_b0", "scan_b1", "scan_b2", "scan_b3", "wood_0", "wood_1", "wood_2"], ["c", "n"]], [["rift"], ["n", "h", "w"]]]:
		for n: String in q[0]:
			for k: String in q[1]:
				var f := FileAccess.open(HeroGround.DIR + "tex/%s_%s.webp" % [n, k], FileAccess.READ)
				if f == null or f.get_length() < 1024 or f.get_buffer(4).get_string_from_ascii() != "RIFF":
					bad.append("tex/%s_%s.webp" % [n, k])
	ok("the baked files open", bad.is_empty(), ", ".join(bad) if not bad.is_empty() else "%d packs" % FILES.size())
	ok("  negative: a part that is not there is noticed", _opens(HeroGround.DIR + "maps.bin", ["no_such_part"]) != "")


# --------------------------------------------------------------------------------------------- the ground as it is drawn
# a picture's relief at a mip level, as textureLod reads it
func _alpha(name: String, u: float, v: float, lod: float) -> float:
	if not _mips.has(name):
		var L: Array[Image] = [HeroGround.pictures([name], "c")[0]]
		if L[0].is_compressed():
			L[0].decompress()
		L[0].clear_mipmaps()
		while L[-1].get_width() > 4:
			var s: Image = L[-1].duplicate()
			s.shrink_x2()
			L.append(s)
		_mips[name] = L
	var M: Array = _mips[name]
	var a := clampi(int(lod), 0, M.size() - 1); var b := mini(a + 1, M.size() - 1)
	return lerpf(HeroGround._wrap_a(M[a], u, v), HeroGround._wrap_a(M[b], u, v), clampf(lod - a, 0.0, 1.0))


# ground_rim.gdshader vertex(): where a ring's post is drawn. off: the fault
func _post(o: Vector2, i: Vector2, cell: float, eye: Vector2, off: float) -> Vector3:
	var h := HeroGround.CELLS * 0.5
	var d := (o + i * cell - eye).abs() / cell
	var m := clampf((maxf(d.x, d.y) / h - 0.8125) / 0.156, 0.0, 1.0)
	var q := i - Vector2(fposmod(i.x * 0.5, 1.0), fposmod(i.y * 0.5, 1.0)) * 2.0 * m
	var p := o + q * cell
	var y: float = g.base_at(p.x + off, p.y)
	if cell < 0.2:
		y += _raise(p, cell) * (1.0 - smoothstep(9.0, 14.0, p.distance_to(eye)))
	return Vector3(p.x, y, p.y)


# its relief()
func _raise(p: Vector2, cell: float) -> float:
	var path: float = g.cover_at("path", p.x, p.y); var stone: float = g.cover_at("stone", p.x, p.y); var bare: float = g.cover_at("bare", p.x, p.y); var slab: float = g.cover_at("slab", p.x, p.y)
	var lod := maxf(log(cell * 950.0) / log(2.0) - 0.4, 0.0)
	var a := _alpha("path", (p.x + 6.2) / 2.15, (p.y + 6.2) / 2.15, lod); var b := _alpha("gravel", (p.x + 9.3) / 1.7, (p.y + 9.3) / 1.7, lod)
	var r := _alpha("crag", p.x / HeroGround.CRAG, p.y / HeroGround.CRAG, 2.0)
	return ((a - 0.40) * 0.030 * maxf(path, bare * 0.8) + (b - 0.45) * 0.045 * stone * (1.0 - path * 0.6)) * (1.0 - slab) + (r - 0.5) * 0.16 * slab


# the height of the triangle drawn at p for an eye there; NAN where no ring draws one
func _drawn(p: Vector2, eye: Vector2, off := 0.0) -> float:
	for i in HeroGround.RINGS:
		var c := HeroGround.FINEST * pow(2.0, i)
		var o := (eye / (2.0 * c)).floor() * 2.0 * c
		var u := (p - o) / c
		if maxf(absf(u.x), absf(u.y)) >= HeroGround.CELLS / 2:
			continue
		var at := u.floor()
		for dj in [0, -1, 1]:
			for di in [0, -1, 1]:                       # a moved post may bring a neighbour's triangle here
				var q := at + Vector2(di, dj)
				var P := [_post(o, q, c, eye, off), _post(o, q + Vector2(1, 0), c, eye, off), _post(o, q + Vector2(1, 1), c, eye, off), _post(o, q + Vector2(0, 1), c, eye, off)]
				for t: Array in [[0, 1, 2], [0, 2, 3]]:
					var y := _in(p, P[t[0]], P[t[1]], P[t[2]])
					if not is_nan(y):
						return y
	return NAN


func _in(p: Vector2, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e := Vector2(b.x - a.x, b.z - a.z); var f := Vector2(c.x - a.x, c.z - a.z); var d := p - Vector2(a.x, a.z)
	var k := e.cross(f)
	if absf(k) < 1e-9:
		return NAN
	var s := d.cross(f) / k; var t := e.cross(d) / k
	return a.y + (b.y - a.y) * s + (c.y - a.y) * t if s > -1e-4 and t > -1e-4 and s + t < 1.0001 else NAN


func _off_by(step: int, off: float) -> Array:
	var P: PackedVector3Array = g.path_points()
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var worst := 0.0; var sum := 0.0; var n := 0; var holes := 0; var over := 0
	for i in range(6, P.size() - 6, step):
		var eye := Vector2(P[i - 4].x + 0.4, P[i - 4].z)            # the camera, some 3.6 m behind
		for j in 4:
			var p := Vector2(P[i].x + rng.randf_range(-0.8, 0.8), P[i].z + rng.randf_range(-0.8, 0.8))
			if g.cover_at("lip", p.x, p.y) < 0.55:
				continue
			var y := _drawn(p, eye, off)
			if is_nan(y):
				holes += 1
				continue
			var e := absf(y - g.height_at(p.x, p.y))
			worst = maxf(worst, e); sum += e; n += 1
			over += int(e > 0.02)
	return [worst, sum / maxi(n, 1), n, holes, over]


func _drawn_ground() -> void:
	var r := _off_by(11, 0.0)
	ok("height_at is the ground as drawn where a walker stands", r[0] < 0.03 and r[4] <= r[2] / 50 and r[3] == 0 and r[2] > 100, "%d points: %.1f mm on average, %.1f mm at worst, %d over 20 mm, %d holes" % [r[2], r[1] * 1000, r[0] * 1000, r[4], r[3]])
	var w := _off_by(44, 0.5)
	ok("  negative: the land read half a metre off", w[0] >= 0.03, "%.0f mm at worst" % (w[0] * 1000))


# ------------------------------------------------------------------------------------------------------------- the rings
func _gaps(late: int) -> int:
	var bad := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for m in 60:
		var e := Vector3(rng.randf_range(-60, 60), 40, rng.randf_range(-400, 100))
		g.follow(e)
		for q: Dictionary in g._rings:
			var R: Array = q["rings"]
			if late >= 0:
				R[late].position.x += 2.0 * float(q["finest"]) * pow(2.0, late)
			for i in range(1, R.size()):
				var a: MeshInstance3D = R[i]; var b: MeshInstance3D = R[i - 1]
				var c := a.scale.x
				var k: int = (q["meshes"] as Array).find(a.mesh) - 1
				var cells: float = float(b.get_instance_shader_parameter("half_")) * 2.0
				var hole := Vector2(a.position.x, a.position.z) + Vector2((k % 2) - cells / 4, (k / 2) - cells / 4) * c
				var edge := Vector2(b.position.x, b.position.z) - Vector2.ONE * cells * 0.5 * b.scale.x
				bad += int(k < 0 or hole.distance_to(edge) > 1e-3)
	return bad


func _rings_close() -> void:
	ok("every ring's hole is the finer ring's edge", _gaps(-1) == 0, "60 places")
	ok("  negative: one ring left a step behind", _gaps(3) > 0)


# -------------------------------------------------------------------------------------------------------------- the path
# [the highest step in 0.25 m, the steepest slope over 0.6 m in degrees, along and across], with a wall put across it
func _walk(wall: float) -> Array:
	var P: PackedVector3Array = g.path_points()
	var step := 0.0; var slope := 0.0; var cross_ := 0.0
	var at := func(p: Vector3) -> float: return g.height_at(p.x, p.z) + (wall if absf(p.z + 10.0) < 0.4 else 0.0)
	for i in range(1, P.size() - 1):
		var d := ((P[i + 1] - P[i - 1]) * Vector3(1, 0, 1)).normalized()
		for j in 4:
			var p := P[i].lerp(P[i + 1], j * 0.25)
			step = maxf(step, absf(at.call(p + d * 0.25) - at.call(p)))
			slope = maxf(slope, rad_to_deg(atan(absf(at.call(p + d * 0.3) - at.call(p - d * 0.3)) / 0.6)))
			var s := Vector3(-d.z, 0, d.x) * 0.3
			cross_ = maxf(cross_, rad_to_deg(atan(absf(at.call(p + s) - at.call(p - s)) / 0.6)))
	return [step, slope, cross_]


func _path() -> void:
	var r := _walk(0.0)
	ok("the path can be walked", r[0] < 0.35 and r[1] < 35.0 and r[2] < 35.0, "highest step %.2f m, steepest %.0f degrees along and %.0f across" % r)
	ok("  negative: a wall across it", _walk(1.0)[0] >= 0.35)


# ------------------------------------------------------------------------------------------------------ what stands on it
# every rock on the turf: how far its lowest point is above the ground (the worst), and what stands in the path
func _rocks(lift: float) -> Dictionary:
	var b := HeroGround.blob(HeroGround.DIR + "rocks.bin")
	var ms := HeroGround.meshes(b)
	var at := HeroGround.part(b, "at").to_float32_array()
	var V := {}
	var grid := {}
	for p: Vector3 in g.path_points():
		for a in [-1, 0, 1]:
			for c in [-1, 0, 1]:
				grid[Vector2i(floori(p.x) + a, floori(p.z) + c)] = p
	var out := {"n": 0, "float": 0, "worst": -INF, "blocks": 0, "in the path": 0, "deep": 0}
	for q: Array in b["head"]["groups"]:
		var k := int(q[0])
		if not V.has(k):
			var all: PackedVector3Array = ms[k].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var few := PackedVector3Array()
			for i in range(0, all.size(), maxi(1, all.size() / 260)):
				few.append(all[i])
			V[k] = few
		for i in range(int(q[1]), int(q[1]) + int(q[2])):
			var o := i * 16
			if at[o + 14] > 0.5:                              # let into the wall
				continue
			var t := Transform3D(Vector3(at[o], at[o + 4], at[o + 8]), Vector3(at[o + 1], at[o + 5], at[o + 9]), Vector3(at[o + 2], at[o + 6], at[o + 10]), Vector3(at[o + 3] + float(q[3]), at[o + 7] + float(q[4]) + lift, at[o + 11] + float(q[5])))
			if g.cover_at("lip", t.origin.x, t.origin.z) < 0.56:      # half over the edge: the wall carries it
				continue
			out["n"] += 1
			var low := INF; var stands := false; var under := 0
			for v: Vector3 in V[k]:
				var w := t * v
				var h: float = w.y - g.base_at(w.x, w.z)
				low = minf(low, h)
				under += int(h < 0.0)
				if h > 0.35 and not stands and grid.has(Vector2i(floori(w.x), floori(w.z))):
					var P: PackedVector3Array = g.path_points()
					for p: Vector3 in P:
						if Vector2(p.x - w.x, p.z - w.z).length_squared() < 0.16:
							stands = true
							break
			out["worst"] = maxf(out["worst"], low)
			out["float"] += int(low > 0.0)
			out["deep"] += int(under == V[k].size())
			out["blocks"] += int(stands)
	return out


func _seated() -> void:
	var r := _rocks(0.0)
	ok("every rock stands in the ground", r["n"] > 3000 and r["float"] == 0, "%d of them, the highest foot %.2f m under it; %d quite buried" % [r["n"], -float(r["worst"]), r["deep"]])
	ok("no rock stands in the path", r["blocks"] == 0, "%d over 0.35 m within 0.4 m of its middle" % r["blocks"])
	ok("  negative: the same rocks lifted half a metre", _rocks(0.5)["float"] > 100)
	var b := HeroGround.blob(HeroGround.DIR + "plants.bin")
	var ms := HeroGround.meshes(b)
	var by := {}
	for i in ms.size():
		by[b["head"]["surfaces"][i]["name"]] = ms[i]
	var worst := -INF; var n := 0
	for q: Array in b["head"]["trees"]:
		var t := Transform3D((Basis(Vector3(0, 0, 1), -deg_to_rad(float(q[6]))) * Basis(Vector3.UP, deg_to_rad(float(q[4])))).scaled(Vector3.ONE * float(q[5])), Vector3(q[1], q[2], q[3]))
		var low := INF
		for v: Vector3 in (by[q[0]] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if v.y < 0.5:
				var w := t * v
				low = minf(low, w.y - g.base_at(w.x, w.z))
		worst = maxf(worst, low)
		n += 1
	ok("every tree is rooted", worst < 0.0, "%d of them, the highest foot %.2f m under the ground" % [n, -worst])
	var at := HeroGround.part(b, "at").to_float32_array()
	var hi := -INF; var lo := INF; var m := 0
	for q: Array in b["head"]["groups"]:
		for i in range(int(q[1]), int(q[1]) + int(q[2])):
			var p := Vector3(at[i * 16 + 3] + float(q[3]), at[i * 16 + 7] + float(q[4]), at[i * 16 + 11] + float(q[5]))
			var d: float = p.y - g.base_at(p.x, p.z)
			hi = maxf(hi, d); lo = minf(lo, d); m += 1
	ok("every small plant stands on the ground", hi < 0.05 and lo > -0.30, "%d of them, %.2f to %.2f m" % [m, lo, hi])


# ------------------------------------------------------------------------------------------------------------ the budget
func _budget() -> void:
	var P: PackedVector3Array = g.path_points()
	g.follow(P[178] + Vector3(0.4, 2, 3.6))
	var tris := 0
	for q: Dictionary in g._grass:
		for t: MultiMeshInstance3D in q["tiles"]:
			if t.visible:
				tris += t.multimesh.instance_count * (t.multimesh.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	for k in ["Ground", "Ground shade", "Wall", "Far"]:
		tris += int(g.counts[k]["triangles"])
	var mb := 0.0
	for f: String in DirAccess.get_files_at(HeroGround.DIR + "tex"):
		if f.ends_with(".webp"):
			var im := Image.load_from_file(HeroGround.DIR + "tex/" + f)
			mb += im.get_width() * im.get_height() * 4 * 1.3333 / 1048576.0
	var disk := 0.0
	for d: String in [HeroGround.DIR, HeroGround.DIR + "tex/"]:
		for f: String in DirAccess.get_files_at(d):
			disk += FileAccess.open(d + f, FileAccess.READ).get_length() / 1048576.0
	var is_ := {"triangles about a walker, millions": tris / 1e6, "pictures as RGBA with mips, MB": mb, "files, MB": disk}
	for k: String in BUDGET:
		ok("within budget: " + k, is_[k] <= BUDGET[k], "%.1f of %.1f" % [is_[k], BUDGET[k]])
	print("counts ", JSON.stringify(g.counts))
