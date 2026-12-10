extends SceneTree
## Abora's trail (krator/xa_region_ground.gd abora_trail, set_trail; xanadu_open.gd), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_trail_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - it runs from the shore on Erehwon's side to the rim's highest point, dry all the way (negative: the foot is far below
##     the summit, a straight line between them);
##   - a walker's grade on the drawn ground (negative: the straight line's grade);
##   - it winds: switchbacks, several times the straight distance (negative: the straight line turns none);
##   - its bench is level across the tread (negative: the ground without the bench is not);
##   - the drawn chunk on it is height_at's ground (negative: the unbenched ground misses it);
##   - it is one of the drawn world's trails, so the plants and the sward keep off it and no near bush stands on it (negative:
##     40 m off it is open ground).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")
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
	var smp: RefCounted = XaSampler.new(region, fl)
	var on_n := 0
	var off_n := 0
	for k in range(10, n - 10, 25):
		var t := (P[k + 1] - P[k]).normalized()
		if bool(smp.call("kept_out", P[k].x, P[k].y)):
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
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
