extends SceneTree
## Abora's trail (krator/xa_region_ground.gd abora_trail, set_trail; xanadu_open.gd), and the two long ones between the towns
## (krator/trail_bench.gd), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_trail_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - it runs from the shore on Erehwon's side to the rim's highest point, dry all the way (negative: the foot is far below
##     the summit, a straight line between them);
##   - a walker's grade on the drawn ground (negative: the straight line's grade);
##   - it winds: switchbacks, several times the straight distance (negative: the straight line turns none);
##   - its bench is level across the tread (negative: the ground without the bench is not);
##   - the drawn chunk on it is height_at's ground (negative: the unbenched ground misses it);
##   - it is one of the drawn world's trails, so the plants and the sward keep off it and no near bush stands on it (negative:
##     40 m off it is open ground);
##   - the two long trails lie on their ground from end to end but at their bridges, and are level across the tread (negative: with the benches
##     taken away, which the scene lays once every cut is made);
##   - the drawn chunks have those benches (negative: the ground without them), and no river's bed is moved (negative: the bench would fill it);
##   - a deck runs from bank to bank (negative: 10 m shorter at each end, its ends hang), level or in one arch (negative: over the bed's
##     shallow edges it would have to rise at both ends to clear them as it does the middle), and its boards join where the way turns
##     (negative: cut square, they leave a notch) and come down to the path at both ends (negative: a point further on they stand over it).
## Run it with --soils too: there the tread winds, and the benches and the decks lie on it.

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")
const TrailBench := preload("res://krator/trail_bench.gd")
const LAKE_Y := -520.0

var scene: Node3D = null
var fails := 0
var passes := 0
var frame := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	if not FileAccess.file_exists("res://data/xanadu-drawn/index.json"):
		ok("the drawn bake is present", false)
		quit(1)
		return
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 20:
		return false
	var region: RefCounted = scene.get("region")
	var P: PackedVector2Array = region.get("trail_pts")
	var n := P.size()
	ok("the trail is laid (%d points)" % n, n > 200)
	if n <= 200:
		print("%d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var H := PackedFloat32Array()
	for q in P:
		H.append(float(region.call("height_at", q.x, q.y)))
	var c: Vector2 = region.get("carve_c")
	# the ends: the shore, the summit (the rim's highest point)
	var top := -INF
	for k in range(360):
		var a := TAU * k / 360.0
		for rq in range(15, 90):
			top = maxf(top, float(region.call("level_h", c.x + cos(a) * rq * 10.0, c.y + sin(a) * rq * 10.0, 0)))
	var dry := 0
	for k in range(0, n, 4):
		if not (region.call("lake_at", P[k].x, P[k].y) as Dictionary).is_empty() or H[k] < LAKE_Y + 0.5:
			dry += 1
	ok("from the shore (%.0f m, the lake %.0f) to the summit (%.0f m of the rim's %.0f), dry all the way (%d wet)" % [H[0], LAKE_Y, H[n - 1], top, dry],
		H[0] < LAKE_Y + 20.0 and H[0] > LAKE_Y and absf(H[n - 1] - top) < 12.0 and dry == 0)
	var straight := P[0].distance_to(P[n - 1])
	var sgrade := (H[n - 1] - H[0]) / straight
	ok("  negative: straight from the foot to the summit is %.0f m at a grade of %.2f" % [straight, sgrade], straight > 1000.0 and sgrade > 0.3)
	# the grade on the drawn ground
	var G: Array[float] = []
	var L := 0.0
	for k in range(n - 1):
		var dl := P[k].distance_to(P[k + 1])
		L += dl
		G.append(absf(H[k + 1] - H[k]) / maxf(dl, 0.1))
	G.sort()
	var p95 := G[int(G.size() * 0.95)]
	ok("a walker's grade: p95 %.3f, steepest %.3f (the crest under the summit)" % [p95, G[G.size() - 1]], p95 < 0.16 and G[G.size() - 1] < 0.32)
	ok("  negative: the straight line's grade (%.2f) is past it" % sgrade, sgrade > 0.32)
	# it winds: the leg's heading round the mountain reverses at each switchback
	var turns := 0
	var was := 0.0
	for k in range(0, n - 10, 10):
		var r := P[k] - c
		var t := Vector2(-r.y, r.x).normalized().dot((P[k + 10] - P[k]).normalized())
		var sg := signf(t) if absf(t) > 0.5 else 0.0
		if sg != 0.0 and was != 0.0 and sg != was:
			turns += 1
		if sg != 0.0:
			was = sg
	ok("it winds: %d switchbacks, %.1f km for %.1f km straight" % [turns, L / 1000.0, straight / 1000.0], turns >= 6 and L > straight * 3.0)
	var st_turns := 0
	ok("  negative: the straight line has %d" % st_turns, st_turns < 6)
	# the bench, and the ground without it (the bake's with the gullies cut)
	var off: Vector2 = region.get("off")
	var across := 0.0
	var raw_across := 0.0
	var r_c: float = region.get("carve_r")
	for k in range(8, n - 8, 9):
		var t := (P[k + 1] - P[k]).normalized()
		var nrm := Vector2(-t.y, t.x)
		var rc := float(region.call("_region_h", P[k].x + off.x, P[k].y + off.y, 0, null)) - XaRegion.gully_cut(P[k].x - c.x, P[k].y - c.y, r_c, 4.0)
		for sgn: float in [-1.4, 1.4]:
			var q := P[k] + nrm * sgn
			across = maxf(across, absf(float(region.call("height_at", q.x, q.y)) - H[k]))
			var rq := float(region.call("_region_h", q.x + off.x, q.y + off.y, 0, null)) - XaRegion.gully_cut(q.x - c.x, q.y - c.y, r_c, 4.0)
			raw_across = maxf(raw_across, absf(rq - rc))
	ok("its bench is level across the tread (worst %.2f m edge to centre)" % across, across < 0.35)
	ok("  negative: without the bench the ground falls %.2f m across it" % raw_across, raw_across > 1.0)
	# the drawn chunk under the trail's middle
	var mid := P[n / 2]
	var cm: float = XaRegion.chunk_m(0)
	var ci := floori(mid.x / cm)
	var cj := floori(mid.y / cm)
	var arr: Array = region.call("_chunk_arrays", 0, ci, cj)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nx: int = XaRegion.CN + 1
	var worst := 0.0
	var worst_raw := 0.0
	for k in range(nx * nx):
		var x := ci * cm + V[k].x
		var z := cj * cm + V[k].z
		var tn: Vector2 = region.call("trail_near", x, z)
		if tn.x > 6.5:
			continue
		worst = maxf(worst, absf(V[k].y - float(region.call("height_at", x, z))))
		var rq := float(region.call("_region_h", x + off.x, z + off.y, 0, null)) - XaRegion.gully_cut(x - c.x, z - c.y, r_c, 4.0)
		worst_raw = maxf(worst_raw, absf(V[k].y - rq))
	ok("the drawn chunk on the trail is height_at's ground (worst %.3f m)" % worst, worst < 0.05)
	ok("  negative: the unbenched ground misses it by %.2f m" % worst_raw, worst_raw > 0.3)
	# one of the drawn world's trails: the plants' keep-outs, the sward's and the near bushes'
	var found := false
	for tr_v: Variant in ((region.get("idx") as Dictionary).get("trails", []) as Array):
		found = found or str((tr_v as Dictionary).get("id", "")) == "xd.trail.abora"
	var fl: Node = XaFlora.new()
	fl.set("region", region)
	fl.call("_keep_outs")
	var ways: RefCounted = region.get("land_ways")
	# (as xanadu_open.gd makes it: the ways worn into the ground, by the metre, with --soils)
	var smp: RefCounted = XaSampler.new(region, fl, {} if ways == null else (fl.get("way_bins") as Dictionary))
	var on_n := 0
	var off_n := 0
	for k in range(10, n - 10, 25):
		var t := (P[k + 1] - P[k]).normalized()
		var at: Vector2 = P[k] if ways == null else ways.call("on", P[k].x, P[k].y)      # (the tread winds)
		if bool(smp.call("kept_out", at.x, at.y)):
			on_n += 1
		var q := P[k] + Vector2(-t.y, t.x) * 40.0
		if (region.call("trail_near", q.x, q.y) as Vector2).x > 30.0 and bool(smp.call("kept_out", q.x, q.y)):
			off_n += 1
	var b: Node3D = XaBushes.new()
	b.set("sampler", smp)
	root.add_child(b)
	var on_bush := 0
	for k in range(n / 4, n, n / 4):
		b.call("rebuild", P[k])
		for tf: Transform3D in (b.get("placed") as Array[Transform3D]):
			if (region.call("trail_near", tf.origin.x, tf.origin.z) as Vector2).x < 1.5:
				on_bush += 1
	var samples := (n - 20) / 25 + 1
	ok("one of the drawn world's trails; the sward keeps off it (%d of %d points), no near bush on its tread (%d)" % [on_n, samples, on_bush],
		found and on_n >= samples - 1 and on_bush == 0)
	ok("  negative: 40 m off it the ground is open (%d kept out)" % off_n, off_n == 0)
	fl.free()
	_long(region)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the scene's ground without the long trails' benches: a region of its own that shares all else with it. (They are not taken out of the scene's
## own for the negatives: the workers that build its chunks are reading it)
func _bare(region: RefCounted) -> RefCounted:
	var g: RefCounted = XaRegion.new()
	for p: Dictionary in region.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			g.set(p["name"], region.get(p["name"]))
	g.set("trail_bench", {})
	return g


## the two long trails, as the scene has graded them (xanadu_open.gd _bench_trails, _decks_of)
func _long(region: RefCounted) -> void:
	var cs: Dictionary = scene.get_script().get_script_constant_map()
	var end_: float = cs["BRIDGE_END"]
	var half: float = cs["TRAIL_HALF"]
	var ways: RefCounted = region.get("land_ways")
	var bench: Dictionary = region.get("trail_bench")
	var without := _bare(region)
	var ground := func(p: Vector2) -> float: return region.call("height_at", p.x, p.y)
	var bare := func(p: Vector2) -> float: return without.call("height_at", p.x, p.y)
	var near := _near_river(region)
	var decks := 0
	var loose := 0      # ends that hang
	var short_ := 0      # ... were each deck 10 m shorter at each end
	var high := 0.0      # how far up the boards stand
	var dip := 0.0      # how deep one sags between two humps
	var steep := 0.0      # how steep one is
	var carried := 0      # the points of the trails that lie on one
	var ends: Array[Vector2] = []      # those at its two ends, and those next to them
	var next: Array[Vector2] = []
	var notch := 0.0      # and how wide a gap its boards would have in their outer edge, cut square to each stretch
	var edge := 0.0      # and how far it would have to rise to clear all of the bed as it does the middle
	var off := [0.0, 0.0]      # how far a point off the decks lies from its ground, with the benches and without
	var hang := [0, 0]      # the metres of trail that lie more than one off it
	var lean := [[], []]      # and how far the tread's edges lie from level with one another (without the benches: where one was laid)
	var worst := [Vector2.ZERO, Vector2.ZERO]      # where the first is most, and the second, with the benches
	var most := 0.0
	var places: Array[Vector2] = []      # where the benches did most, for the chunks
	var did: Array[float] = []
	for tr: Dictionary in (region.get("idx") as Dictionary).get("trails", []):
		if str(tr.get("id", "")) == "xd.trail.abora":
			continue
		var P := PackedVector3Array()
		for p: Array in tr["pts"]:
			var s: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			if ways != null:      # (--soils: the tread winds, and the decks with it)
				s = ways.call("on", s.x, s.y)
			P.append(Vector3(s.x, float(p[2]), s.y))
		var D: PackedByteArray = scene.call("_decks_of", P, near)
		var up := PackedFloat32Array()
		for q in P:
			up.append(q.y - float(ground.call(Vector2(q.x, q.z))))
		var a := -1
		for k in D.size() + 1:
			if k < D.size() and D[k] == 1:
				a = k if a < 0 else a
				high = maxf(high, maxf(up[k], up[k + 1]))
			elif a >= 0:      # a deck from point a to point k
				decks += 1
				loose += int(up[a] > end_) + int(up[k] > end_)
				short_ += int(up[mini(a + 2, k)] > end_) + int(up[maxi(k - 2, a)] > end_)
				carried += k - a + 1
				for j: int in [a, k]:
					ends.append(Vector2(P[j].x, P[j].z))
				for j: int in [a + 1, k - 1]:
					next.append(Vector2(P[j].x, P[j].z))
				for j in range(a + 1, k):
					var turn := Vector2(P[j].x - P[j - 1].x, P[j].z - P[j - 1].z).angle_to(Vector2(P[j + 1].x - P[j].x, P[j + 1].z - P[j].z))
					notch = maxf(notch, 2.0 * half * sin(0.5 * absf(turn)))
				var tops: Array = range(a, k + 1).map(func(j: int) -> float: return P[j].y)
				for j in tops.size():
					dip = maxf(dip, minf(tops.slice(0, j + 1).max(), tops.slice(j).max()) - tops[j])
					if j > 0:
						steep = maxf(steep, absf(tops[j] - tops[j - 1]) / maxf(Vector2(P[a + j].x - P[a + j - 1].x, P[a + j].z - P[a + j - 1].z).length(), 0.01))
					if bool(region.call("river_in_bed", P[a + j].x, P[a + j].z)):
						edge = maxf(edge, TrailBench.CLEAR - up[a + j])
				a = -1
		for which in 2:
			var land: Callable = [ground, bare][which]
			for k in P.size():
				var a_ := maxi(k - 1, 0)
				var b_ := mini(k + 1, P.size() - 1)
				if D[a_] == 1 or D[b_ - 1] == 1:
					continue
				var at := Vector2(P[k].x, P[k].z)
				var u := absf(P[k].y - float(land.call(at)))
				if which == 0 and u > off[0]:
					worst[0] = at
				off[which] = maxf(off[which], u)
				hang[which] += int(5.0 * float(u > 1.0))
				var t := Vector2(P[b_].x - P[a_].x, P[b_].z - P[a_].z).normalized().orthogonal() * half
				var by := absf(float(land.call(at + t)) - float(land.call(at - t)))
				if which == 0 and by > most:
					most = by
					worst[1] = at
				if which == 0 or KRoadGrade.eval(bench, at.x, at.y, 0.0).x >= 1.0:
					(lean[which] as Array).append(by)
				if which == 1 and k % 20 == 0:
					places.append(at)
					did.append(u)
	ok("the two long trails lie on their ground from end to end but at their bridges: %.2f m off it at most" % off[0], off[0] < 1.0 and not bench.is_empty(), "at %s" % worst[0])
	ok("  negative: without their benches they lie up to %.1f m off it, and %d m of them more than one" % [off[1], hang[1]], off[1] > 1.5 and hang[1] > 100)
	var ro: Vector2 = region.get("off")
	var was := 0.0
	for k in 60:
		var at := Vector2(9457.0, 1328.0).lerp(Vector2(9600.0, 2600.0), k / 59.0)
		was = maxf(was, float(region.call("_region_h", at.x + ro.x, at.y + ro.y, 0, null)) - float(ground.call(at)))
	ok("  negative: in the dam's gorge, where the second of them ran, the baked land lies up to %.0f m over the ground" % was, was > 50.0)
	for l: Array in lean:
		l.sort()
	var at99 := func(l: Array) -> float: return l[int(l.size() * 0.99)]
	ok("and level across the tread: %.2f m from edge to edge at 99 of 100 points, %.2f at most" % [at99.call(lean[0]), lean[0][-1]], at99.call(lean[0]) < 0.35 and lean[0][-1] < 1.0, "at %s" % worst[1])
	ok("  negative: without them it leans %.2f m, and %.2f at most" % [at99.call(lean[1]), lean[1][-1]], at99.call(lean[1]) > 0.7)
	_long_chunks(region, without, places, did)
	_long_beds(region, without)
	ok("%d decks on the two trails, each from bank to bank (%d ends in mid-air) and at most %.1f m up" % [decks, loose, high], decks >= 5 and loose == 0 and high < 12.0)
	ok("  negative: 10 m shorter at each end, %d ends hang" % short_, short_ > 0)
	ok("  level or in one arch: none sags more than %.2f m between two humps, or is steeper than %.2f" % [dip, steep], dip < 0.3 and steep < TrailBench.CAP + 0.01)
	ok("  negative: to clear all of the bed as they do its middle they would rise %.2f m more" % edge, edge > 0.5)
	# the boards themselves: each begins where the last one ends, two corners to a point of the trail
	var A: Array = ((scene.find_child("TrailBridges", true, false) as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)
	var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
	var apart := {}
	for i in V.size():
		if N[i].y > 0.9:
			apart[Vector3i((V[i] * 100.0).round())] = true
	ok("  their boards join: %d corners at the %d points of the trails they carry" % [apart.size(), carried], apart.size() == 2 * carried)
	ok("  negative: cut square to each stretch they would leave a notch %.2f m wide" % notch, notch > 0.1)
	# they come down to the path at both ends (it is drawn TRAIL_LIFT over the ground where it is not worn into it)
	var step := [0.0, 0.0]      # there, and at the points next to them
	for which in 2:
		for q: Vector2 in ends if which == 0 else next:
			var y: float = ground.call(q) + (float(cs["TRAIL_LIFT"]) if ways == null else 0.0)
			for i in V.size():
				if N[i].y > 0.9 and Vector2(V[i].x, V[i].z).distance_to(q) < 1.2 * half:
					step[which] = maxf(step[which], absf(V[i].y - y))
	ok("  and come down to the path at both ends of a bridge, within %.2f m" % step[0], step[0] < 0.1)
	ok("  negative: at the next point of the trail they stand up to %.2f m over the ground" % step[1], step[1] > 0.5)
	if ways == null:
		return
	# and both their edges lie half a deck's width from the middle of the tread
	var corners := 0
	var side := [0.0, 0.0]      # as they lie, and were they laid a metre aside
	for i in V.size():
		if N[i].y > 0.9:
			corners += 1
			for by: Vector2 in [Vector2.ZERO, Vector2(1.0, 0.0), Vector2(0.0, 1.0)]:
				var c := Vector2(V[i].x, V[i].z) + by
				var m: Vector2 = ways.call("on", c.x, c.y)
				side[int(by != Vector2.ZERO)] = maxf(side[int(by != Vector2.ZERO)], absf(m.distance_to(c) - half))
	ok("the boards follow the tread: at their %d corners its middle is half their width away, within %.2f m" % [corners, side[0]], corners > 100 and side[0] < 0.25)
	ok("  negative: laid a metre aside they would be %.2f m off it" % side[1], side[1] > 0.7)


## the drawn chunks at the four places where the benches moved the ground most: their posts lie on height_at's ground
func _long_chunks(region: RefCounted, without: RefCounted, places: Array[Vector2], did: Array[float]) -> void:
	var bench: Dictionary = region.get("trail_bench")
	var order := range(places.size())
	order.sort_custom(func(i: int, j: int) -> bool: return did[i] > did[j])
	var cm: float = XaRegion.chunk_m(0)
	var worst := [0.0, 0.0]
	var posts := 0
	for o: int in order.slice(0, 4):
		var ci := floori(places[o].x / cm)
		var cj := floori(places[o].y / cm)
		var V: PackedVector3Array = (region.call("_chunk_arrays", 0, ci, cj) as Array)[Mesh.ARRAY_VERTEX]
		for which in 2:
			var land: RefCounted = [region, without][which]
			for k in (XaRegion.CN + 1) * (XaRegion.CN + 1):
				var x := ci * cm + V[k].x
				var z := cj * cm + V[k].z
				if KRoadGrade.eval(bench, x, z, 0.0).x >= 1.0:
					posts += 1 - which
					worst[which] = maxf(worst[which], absf(V[k].y - float(land.call("height_at", x, z))))
	ok("the drawn chunks have the benches: %d posts on them, within %.3f m of height_at's ground" % [posts, worst[0]], posts > 200 and worst[0] < 0.05)
	ok("  negative: the ground without them misses the posts by up to %.2f m" % worst[1], worst[1] > 1.0)


## no river's bed has moved: along the lines of the rivers, 0 and 8 m to either hand, wherever a bench reaches
func _long_beds(region: RefCounted, without: RefCounted) -> void:
	var bench: Dictionary = region.get("trail_bench")
	var moved := 0.0
	var would := 0.0
	var n := 0
	for rp: PackedVector2Array in _rivers(region):
		for q in rp.size() - 1:
			var a := rp[q]
			var b := rp[q + 1]
			if not KRoadGrade.hits(bench, minf(a.x, b.x) - 20.0, minf(a.y, b.y) - 20.0, maxf(a.x, b.x) + 20.0, maxf(a.y, b.y) + 20.0):
				continue
			var m := maxi(1, int(a.distance_to(b) / 4.0))
			for f in m:
				for side: float in [-8.0, 0.0, 8.0]:
					var at := a.lerp(b, float(f) / m) + (b - a).normalized().orthogonal() * side
					if not bool(region.call("river_in_bed", at.x, at.y)):
						continue
					var with_: float = region.call("height_at", at.x, at.y)
					var bare: float = without.call("height_at", at.x, at.y)
					var e := KRoadGrade.eval(bench, at.x, at.y, bare)
					moved = maxf(moved, absf(with_ - bare))
					would = maxf(would, e.x * absf(e.y - bare))
					n += int(e.x > 0.0)
	ok("no river's bed has moved: %.3f m at %d places where a bench reaches one" % [moved, n], moved < 0.001 and n > 0)
	ok("  negative: the benches would move them up to %.2f m" % would, would > 0.05)


## the rivers' lines as the world has cut them (they meander off the index's)
func _rivers(region: RefCounted) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for r: Dictionary in region.get("region_streams"):
		if str(r["id"]).begins_with("xd.river."):
			out.append(PackedVector2Array((r["pts"] as Array).map(func(p: Variant) -> Vector2: return Vector2(p[0], p[1]))))
	return out


## whether a place lies within 45 m of a river's line, for _decks_of
func _near_river(region: RefCounted) -> Callable:
	# the rivers' lines, every 8 m, in 48 m bins
	var bins := {}
	for rp: PackedVector2Array in _rivers(region):
		for q in rp.size() - 1:
			var a := rp[q]
			var b := rp[q + 1]
			var m := maxi(1, int(a.distance_to(b) / 8.0))
			for f in m + 1:
				var at := a.lerp(b, float(f) / m)
				var key := Vector2i(floori(at.x / 48.0), floori(at.y / 48.0))
				if not bins.has(key):
					bins[key] = []
				(bins[key] as Array).append(at)
	return func(x: float, z: float) -> bool:
		var c := Vector2i(floori(x / 48.0), floori(z / 48.0))
		for dj in range(-1, 2):
			for di in range(-1, 2):
				for q: Vector2 in bins.get(c + Vector2i(di, dj), []):
					if q.distance_to(Vector2(x, z)) < 45.0:
						return true
		return false
