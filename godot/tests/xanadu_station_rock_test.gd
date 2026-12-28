extends SceneTree
## A STATION'S PLAIN BOULDERS AS THE LAND'S SCANNED ROCK (krator/rocks/krock_asks.gd; krock_crag.gd _asked; krock_stream.gd ask). The builders' lumps
## are read back out of their meshes, their nodes hidden, and a scan of that size laid in each one's place; what in the same mesh is no lump
## stays drawn, and what has another name is not touched. Headless, on the drawn world's own ground, with the builders' own ball
## (rf_alien_flora.gd _add_ellipsoid); how it looks is for tests/xanadu_terrain_look.gd.
##   godot --headless --path godot --script res://tests/xanadu_station_rock_test.gd [-- --old-station-stone | --no-crags]
## Needs godot/data/xanadu-drawn (openworld/xanadu-sphere/tools/bake_drawn_ground.py) and godot/data/hero/ground (git lfs pull).

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandShape := preload("res://krator/land_shape.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Stream := preload("res://krator/rocks/krock_stream.gd")
const Crag := preload("res://krator/rocks/krock_crag.gd")
const Asks := preload("res://krator/rocks/krock_asks.gd")
const Balls := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")
const AT := Vector2(-240457.0, -59773.0)      # the Rift's photo spot, the drawn world's metres
const O := Vector2(130.0, -90.0)              # where the station's own middle lies from there

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run()


func _mi(look: Node3D, name_: String, mesh: Mesh) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_
	mi.mesh = mesh
	mi.material_override = StandardMaterial3D.new()
	look.add_child(mi)
	return mi


func _run() -> void:
	await process_frame
	var region: RefCounted = Region.new()
	var anchor := Node3D.new()
	root.add_child(anchor)
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
	var land := Node3D.new()
	var water := Node3D.new()
	anchor.add_child(land)
	anchor.add_child(water)
	region.call("build", land, water)
	var off: Vector2 = region.get("off")
	var lie := BiomeLie.make(off)
	var mid: Vector2 = (region.call("sphere_to_scene", AT.x, AT.y) as Vector2) + O
	var dy := 40.0

	# a station as its builder leaves it, in its own frame: balls of many sizes in one mesh with two basalt columns, moss caps cut to them, a strewn
	# field, and a rib of ore
	var look := Node3D.new()
	look.name = "Station"
	look.position = Vector3(mid.x, dy, mid.y)
	anchor.add_child(look)
	var sub := Node3D.new()
	look.add_child(sub)
	var rng := KRand.Stream.new(4711)
	var want: Array = []
	var B: Dictionary = Balls._new_buf()
	var M: Dictionary = Balls._new_buf()
	for i in 24:
		var p := Vector2(rng.next() - 0.5, rng.next() - 0.5) * 300.0
		var g := float(region.call("height_at", mid.x + p.x, mid.y + p.y)) - dy
		var r := 0.7 + 3.6 * rng.next()
		var tall := r * (0.55 + 0.4 * rng.next())
		Balls._add_ellipsoid(B, Vector3(p.x, g + tall * 0.38, p.y), Vector3(r, tall, r * 0.78), Color.GRAY, Color.GRAY, 12, 7, 1.0, 0.0, 7, 0.12)
		Balls._add_ellipsoid(M, Vector3(p.x, g + tall * 0.88, p.y), Vector3(r * 0.84, tall * 0.28, r * 0.66), Color.GREEN, Color.GREEN, 10, 5)
		want.append([mid + p, 2.0 * r, g + dy + tall * 1.38])
	var balls := (B["idx"] as PackedInt32Array).size()
	for i in 2:
		var g := float(region.call("height_at", mid.x + 9.0 * i, mid.y)) - dy
		Balls._add_tube(B, [Vector3(9.0 * i, g - 0.9, 0.0), Vector3(9.0 * i, g + 4.0, 0.0)], [0.78, 0.68], [Color.BLACK, Color.BLACK], 6, 1.0, 0.5, 1.0, 1.0, 0.0)
	var posts := (B["idx"] as PackedInt32Array).size() - balls
	var crags := _mi(sub, "HorstSkyIslandCrags", Balls._commit_mesh(B, false))
	var moss := _mi(sub, "HorstCragMossCaps", Balls._commit_mesh(M, false))
	var rib := _mi(sub, "PolishedAzuriteSkarnRibs", crags.mesh)
	var one: Dictionary = Balls._new_buf()
	Balls._add_ellipsoid(one, Vector3.ZERO, Vector3(1.0, 0.7, 1.0), Color.GRAY, Color.GRAY, 12, 7)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Balls._commit_mesh(one, false)
	mm.instance_count = 30
	var xfs: Array = []
	for i in 30:
		var p := Vector2(rng.next() - 0.5, rng.next() - 0.5) * 260.0
		var g := float(region.call("height_at", mid.x + p.x, mid.y + p.y)) - dy
		var s := 0.75 + pow(rng.next(), 1.7) * 2.8
		xfs.append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(s, s * 0.8, s * 0.9)), Vector3(p.x, g + s * 0.2, p.y)))
		mm.set_instance_transform(i, xfs[i])
		want.append([mid + p, 2.0 * s, g + dy + s * 0.76])
	var strewn := MultiMeshInstance3D.new()
	strewn.name = "FelsenmeerMM_0"
	strewn.multimesh = mm
	strewn.set_meta("xforms", xfs)
	sub.add_child(strewn)

	var rows := Asks.take(look, anchor)
	if OS.get_cmdline_user_args().has("--old-station-stone"):
		ok("--old-station-stone: nothing asked for, nothing hidden", rows.is_empty() and crags.visible and moss.visible and strewn.visible)
		_done()
		return
	ok("each of the station's boulders is asked for, once", rows.size() == want.size(), "%d of %d" % [rows.size(), want.size()])
	var off_by := Vector3.ZERO      # metres from its middle; its length, as a share; its top, metres
	for w: Array in want:
		var best: Array = []
		for r: Array in rows:
			if best.is_empty() or Vector2(r[0], r[1]).distance_to(w[0]) < Vector2(best[0], best[1]).distance_to(w[0]):
				best = r
		off_by.x = maxf(off_by.x, Vector2(best[0], best[1]).distance_to(w[0]))
		off_by.y = maxf(off_by.y, absf(2.0 * float(best[2]) / float(w[1]) - 1.0))
		off_by.z = maxf(off_by.z, absf(float(best[4]) - float(w[2])))
	ok("where it lay, as long and as high", off_by.x < 0.35 and off_by.y < 0.16 and off_by.z < 0.05, "at the worst %.2f m aside, %d %% of its length, %.2f m of its top" % [off_by.x, roundi(off_by.y * 100.0), off_by.z])
	ok("the lumps, their moss and the strewn ones are drawn no more", not crags.visible and not moss.visible and not strewn.visible)
	var rest := sub.get_node_or_null("HorstSkyIslandCragsRest") as MeshInstance3D
	ok("the basalt columns in the same mesh are, and nothing else of it", rest != null and rest.visible and rest.material_override == crags.material_override
		and (rest.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() == posts,
		"%d corners of %d" % [(rest.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if rest != null else 0, balls + posts])
	ok("what goes by another name is not touched, whatever it is made of", rib.visible)

	# laid by the streamer
	var kept := Rect2(mid - Vector2(200.0, 200.0), Vector2(400.0, 400.0))
	var eye := Vector3(mid.x, 0.0, mid.y)
	var st: Node3D = Stream.new()
	anchor.add_child(st)
	st.call("setup", region, {"lie": lie, "squares": [kept]})
	if OS.get_cmdline_user_args().has("--no-crags"):
		ok("--no-crags: the station keeps its own", not bool(st.call("takes_asks")))
		_done()
		return
	ok("the scans may stand here", bool(st.call("takes_asks")))
	st.call("plan_now", eye)
	ok("before a station asks, no standing rock in its square", _in(st, kept, "asked").is_empty() and _in(st, kept, "crag").is_empty())
	st.call("ask", rows)
	st.call("plan_now", eye)
	var got := _in(st, kept.grow(5.0), "asked")
	var laid := 0
	var worst := Vector3(0.0, 1.0, 1.0)      # metres aside; the shortest and the longest, of the lump's length
	var over := PackedFloat32Array()         # its top over the lump's, of the lump's height over the turf
	var float_most := -INF
	for w: Array in want:
		var best := {}
		for r: Dictionary in got:
			if best.is_empty() or _mid(r).distance_to(w[0]) < _mid(best).distance_to(w[0]):
				best = r
		if best.is_empty() or _mid(best).distance_to(w[0]) > 0.3 * float(w[1]) + 0.2:
			continue
		laid += 1
		var b := _box(best)
		var long := maxf(b[1].x, b[1].y) / float(w[1])
		worst = Vector3(maxf(worst.x, _mid(best).distance_to(w[0])), minf(worst.y, long), maxf(worst.z, long))
		var g := float(region.call("height_at", (w[0] as Vector2).x, (w[0] as Vector2).y))
		over.append((float(b[2]) - g) / (float(w[2]) - g))
	for r: Dictionary in got:
		float_most = maxf(float_most, _gap(region, r))
	ok("and then a scan stands where each of them lay", laid >= want.size() * 9 / 10, "%d of %d" % [laid, want.size()])
	ok("about as long", worst.y > 0.6 and worst.z < 1.5, "%.2f to %.2f of its length" % [worst.y, worst.z])
	over.sort()
	ok("and about as high over the turf", over.size() > 10 and over[over.size() / 2] > 0.7 and over[over.size() / 2] < 1.35, "by the median %.2f of it; %.2f to %.2f" % [over[over.size() / 2], over[0], over[-1]])
	ok("none floats: its lowest edge is in the ground", float_most < 0.02, "the highest %.2f m over it" % float_most)
	var loose := _in(st, kept.grow(5.0), "lone").size()
	ok("a stone or two broken off lie by the great ones", loose > 5, "%d" % loose)

	# the same whatever way it comes to be asked: with the first plan, as well as after
	var s2: Node3D = Stream.new()
	anchor.add_child(s2)
	s2.call("setup", region, {"lie": lie, "squares": [kept]})
	var back := rows.duplicate()
	back.reverse()
	s2.call("ask", back)
	s2.call("plan_now", eye)
	ok("the same rocks whether it asks before the first plan or after, in whatever order", _names(got) == _names(_in(s2, kept.grow(5.0), "asked")) and not got.is_empty())
	# and by the frames' own way: a worker plans, a few blocks at a time
	var s3: Node3D = Stream.new()
	anchor.add_child(s3)
	s3.call("setup", region, {"lie": lie, "squares": [kept]})
	s3.call("plan_now", eye)
	s3.call("ask", rows)
	for i in 600:
		s3.call("update", eye)
		OS.delay_msec(2)
		if i > 5 and (s3.get("_queue") as Array).is_empty() and int(s3.get("_task")) < 0 and (s3.get("_results") as Array).is_empty():
			break
	ok("and as the frames go by", _names(got) == _names(_in(s3, kept.grow(5.0), "asked")), "%d" % _in(s3, kept.grow(5.0), "asked").size())
	_done()


func _done() -> void:
	print("== %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _in(st: Node3D, area: Rect2, cls: String) -> Array:
	var out: Array = []
	var blocks: Dictionary = st.get("_blocks")
	for bk: String in blocks:
		for r: Dictionary in blocks[bk]["recs"]:
			if r["cls"] == cls and area.has_point(_mid(r)):
				out.append(r)
	return out


func _names(L: Array) -> Array:
	var out := L.map(func(r: Dictionary) -> String: return "%d %s %s" % [r["uid"], r["key"], r["xf"]])
	out.sort()
	return out


func _corners(r: Dictionary) -> Array:
	var bb: Array = (Scatter.Cat.data()["meta"] as Dictionary)[r["key"]]["sup"]
	return bb.map(func(q: Vector3) -> Vector3: return (r["xf"] as Transform3D) * q)


# its box: the middle, how wide along its own two sides, its top
func _box(r: Dictionary) -> Array:
	var b: Array = (Scatter.Cat.data()["meta"] as Dictionary)[r["key"]]["aabb"]
	var xf: Transform3D = r["xf"]
	var c := xf * (Vector3(b[0], b[1], b[2]) + 0.5 * Vector3(b[3], b[4], b[5]))
	var top := -INF
	for v: Vector3 in _corners(r):
		top = maxf(top, v.y)
	return [Vector2(c.x, c.z), Vector2(float(b[3]) * xf.basis.x.length(), float(b[5]) * xf.basis.z.length()), top]


func _mid(r: Dictionary) -> Vector2:
	return _box(r)[0]


# how far over the ground its lowest points stand
func _gap(region: RefCounted, r: Dictionary) -> float:
	var low := INF
	for v: Vector3 in _corners(r):
		low = minf(low, v.y - float(region.call("height_at", v.x, v.z)))
	return low
