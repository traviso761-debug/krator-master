extends SceneTree
## Abora's gullies cut into the ground (krator/xa_region_ground.gd gully_cut, set_carve; xanadu_open.gd), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_gully_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - the cut's shape: none in the crater or past the flank's reach, gullies metres deep at mid-flank, cross-slope relief
##     (negative: no reach, no cut);
##   - a level too coarse to hold a set of gullies leaves it out (negative: the finest level holds every set);
##   - the drawn chunk on the flank is the ground height_at gives, vertex by vertex, so whatever stands on it follows the cut
##     (negative: the uncut ground misses by the cut);
##   - the plain past the reach is untouched (negative: the flank is moved).

const XaRegion := preload("res://krator/xa_region_ground.gd")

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
	var c: Vector2 = region.get("carve_c")
	var r: float = region.get("carve_r")
	ok("Abora's gullies are set (centre %s, reach %.0f m)" % [c, r], r > 1000.0 and c.x != INF)
	# the cut's shape
	var deep := 0.0
	var lo := INF
	var hi := -INF
	for k in range(360):
		var a := TAU * k / 360.0
		var cut := XaRegion.gully_cut(cos(a) * 1000.0, sin(a) * 1000.0, r, 4.0)
		deep = maxf(deep, cut)
		lo = minf(lo, cut)
		hi = maxf(hi, cut)
	ok("gullies at mid-flank: the deepest %.1f m, the spurs %.1f m (round 1 km from the centre)" % [deep, lo], deep > 4.0 and deep < 24.0 and lo < 1.0)
	ok("  negative: no reach, no cut", XaRegion.gully_cut(1000.0, 0.0, 0.0, 4.0) == 0.0)
	ok("none in the crater, none past the reach", XaRegion.gully_cut(40.0, 30.0, r, 4.0) == 0.0 and XaRegion.gully_cut(r * 1.4, 0.0, r, 4.0) == 0.0)
	# the levels
	var fine := 0.0
	var coarse := 0.0
	for k in range(360):
		var a := TAU * k / 360.0
		fine = maxf(fine, absf(XaRegion.gully_cut(cos(a) * 600.0, sin(a) * 600.0, r, 4.0) - XaRegion.gully_cut(cos(a) * 600.0, sin(a) * 600.0, r, 64.0)))
		coarse = maxf(coarse, XaRegion.gully_cut(cos(a) * 600.0, sin(a) * 600.0, r, 1024.0))
	ok("a 1 km level holds no gully (%.2f m)" % coarse, coarse == 0.0)
	ok("  negative: the 4 m level holds sets the 64 m one leaves out (%.1f m between them)" % fine, fine > 0.5)
	# the drawn chunk against height_at: a level 0 chunk on the south flank, about 1 km out
	var p := c + Vector2(0.0, 1000.0)
	var cm: float = XaRegion.chunk_m(0)
	var ci := floori(p.x / cm)
	var cj := floori(p.y / cm)
	var arr: Array = region.call("_chunk_arrays", 0, ci, cj)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nx: int = XaRegion.CN + 1
	var worst := 0.0
	var worst_raw := 0.0
	var cut_seen := 0.0
	for k in range(nx * nx):
		var x := ci * cm + V[k].x
		var z := cj * cm + V[k].z
		var h: float = region.call("height_at", x, z)
		var cut := XaRegion.gully_cut(x - c.x, z - c.y, r, 4.0)
		worst = maxf(worst, absf(V[k].y - h))
		worst_raw = maxf(worst_raw, absf(V[k].y - (h + cut)))
		cut_seen = maxf(cut_seen, cut)
	ok("the flank's drawn chunk is height_at's ground (worst %.3f m over %d vertices)" % [worst, nx * nx], worst < 0.05 and cut_seen > 1.0)
	ok("  negative: the uncut ground misses it by the cut (%.1f m)" % worst_raw, worst_raw > 1.0)
	# the plain past the reach
	var q := c + Vector2(r * 1.5, 0.0)
	ok("the plain past the reach is uncut", XaRegion.gully_cut(q.x - c.x, q.y - c.y, r, 4.0) == 0.0)
	ok("  negative: the flank is cut somewhere round it", cut_seen > 1.0)
	# the shader's copy (es_ground.gdshader gully()) in step with gully_cut: its constants, its profile, its seeds
	var code := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	var D: Array[float] = XaRegion.GULLY_D
	var Nn: Array[float] = XaRegion.GULLY_N
	var L: Array[float] = XaRegion.GULLY_LEN
	var want := [
		"float gd = oc == 0 ? %.1f : (oc == 1 ? %.1f : %.1f);" % [D[0], D[1], D[2]],
		"float nn = oc == 0 ? %.1f : (oc == 1 ? %.1f : %.1f);" % [Nn[0], Nn[1], Nn[2]],
		"float gl = oc == 0 ? %.1f : (oc == 1 ? %.1f : %.1f);" % [L[0], L[1], L[2]],
		"float prof = 1.0 - smoothstep(0.0, 0.62, v);",
		"* rd / (2.0 * nn) * %s)" % str(XaRegion.GULLY_STEEP),
		"%d + 40 + oc" % XaRegion.SEED, "%d + 50 + oc" % XaRegion.SEED]
	var missing := []
	for wv: Variant in want:
		if not code.contains(str(wv)):
			missing.append(wv)
	ok("the shader's gullies are gully_cut's (constants, profile, seeds)", missing.is_empty(), str(missing))
	ok("  negative: a changed depth is caught", not code.contains("float gd = oc == 0 ? %.1f :" % (D[0] + 1.0)))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
