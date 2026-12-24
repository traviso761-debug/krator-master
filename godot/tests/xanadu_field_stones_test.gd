extends SceneTree
## THE FIELD STONES (krator/rocks: the class "field"): the repo's own scanned stones, laid over the drawn world by the biomes' rules wherever
## the soil is stony, with or without the licensed packs. Headless: the planner's records are read, and what the streamer makes of them.
##   godot --headless --path godot --script res://tests/xanadu_field_stones_test.gd
## Needs godot/data/xanadu-drawn (openworld/xanadu-sphere/tools/bake_drawn_ground.py) and godot/data/hero/ground (git lfs pull).

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Stream := preload("res://krator/rocks/krock_stream.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
## the drawn world's own metres: the High Rift's cobbled floor, the Catch's gravel and dunes, a grassed vale of Xanadu
const SPOTS := {"High Rift": Vector2(-155334.0, -59682.0), "Catch": Vector2(-212458.0, -81512.0), "Rift": Vector2(-240457.0, -59773.0), "Xanadu": Vector2(-236500.0, -61500.0)}
const N := 5                      # cells of 64 m either way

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


func _plan(region: RefCounted, at: Vector2, ctx: Dictionary, back := false) -> Array:
	var out := []
	var c := Vector2i(floori(at.x / 64.0), floori(at.y / 64.0))
	var cells := []
	for j in range(-N, N + 1):
		for i in range(-N, N + 1):
			cells.append(c + Vector2i(i, j))
	if back:
		cells.reverse()
	for q: Vector2i in cells:
		out.append_array(Scatter.plan_cell(region, "near", q.x, q.y, ctx))
	return out


func _run() -> void:
	await process_frame
	var anchor := Node3D.new()
	root.add_child(anchor)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	var land := Node3D.new()
	var water := Node3D.new()
	anchor.add_child(land)
	anchor.add_child(water)
	region.call("build", land, water)
	var lie := BiomeLie.make(region.get("off"))
	ok("the repo's own stones are here and measured", Cat.own() and (Cat.data()["meta"] as Dictionary).has("own/stone3"), "%d of them" % Cat.rocks_for(Cat.data(), "own", "").size())
	var opt := {"slope_shift": 0.15, "lie": lie, "own": true, "packs": false}
	var ctx := Scatter.make_ctx(7, opt)
	var D: Dictionary = ctx["D"]
	var ha := pow((2 * N + 1) * 64.0, 2.0) / 10000.0
	var got := {}
	for id: String in SPOTS:
		var at: Vector2 = region.call("sphere_to_scene", (SPOTS[id] as Vector2).x, (SPOTS[id] as Vector2).y)
		var t0 := Time.get_ticks_usec()
		got[id] = _plan(region, at, ctx)
		var L: Array = got[id]
		var big := 0
		for r: Dictionary in L:
			big += 1 if float(r["r"]) > 0.7 else 0
		print("  %s: %.0f stones a hectare, %.0f of them over 1.4 m across, %.1f ms a cell" % [id, L.size() / ha, big / ha, (Time.get_ticks_usec() - t0) / 1000.0 / pow(2 * N + 1, 2)])
	var hr: Array = got["High Rift"]
	var xa: Array = got["Xanadu"]
	ok("they lie where the soil is stony: the High Rift's cobbles have five times Xanadu's grass at the least", hr.size() > 5 * xa.size() and hr.size() > 20.0 * ha, "%d against %d" % [hr.size(), xa.size()])
	var at_hr: Vector2 = region.call("sphere_to_scene", (SPOTS["High Rift"] as Vector2).x, (SPOTS["High Rift"] as Vector2).y)
	ok("  negative: without the rules there is none", _plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"lie": null}, true))).is_empty())
	# the same cells the other way round, by a reader of the rules made anew
	var again := _plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"lie": BiomeLie.make(region.get("off"))}, true)), true)
	var by := {}
	for r: Dictionary in hr:
		by[r["uid"]] = r
	var same := again.size() == hr.size() and again.all(func(r: Dictionary) -> bool: return by.has(r["uid"]) and (by[r["uid"]]["xf"] as Transform3D) == r["xf"] and by[r["uid"]]["color"] == r["color"])
	ok("the same stones whatever order the cells are planned in", same, "%d" % again.size())
	var other := _plan(region, at_hr, Scatter.make_ctx(8, opt))
	ok("  negative: another world's seed lays others", other.all(func(r: Dictionary) -> bool: return not by.has(r["uid"])) and not other.is_empty())
	# seated, and where a stone can lie
	var all := hr + (got["Catch"] as Array) + xa
	var worst := -INF
	var steep := 1.0
	var wet := 0
	for r: Dictionary in all:
		worst = maxf(worst, Scatter.seat_error(region, r, D))
		var o := (r["xf"] as Transform3D).origin
		steep = minf(steep, Scatter.normal_at(region, o.x, o.z).y)
		wet += 1 if float(region.call("wet_at", o.x, o.z)) > 0.6 else 0
	ok("every one is seated: its low points at the ground or under it", worst <= 0.03, "worst %.3f m over" % worst)
	var up: Dictionary = (hr[0] as Dictionary).duplicate()
	up["xf"] = (up["xf"] as Transform3D).translated(Vector3.UP)
	ok("  negative: one lifted a metre is not", Scatter.seat_error(region, up, D) > 0.3)
	ok("none on a slope a stone rolls off, none in running water", steep > cos(deg_to_rad(48.0)) and wet == 0, "steepest %.0f degrees, %d in water" % [rad_to_deg(acos(steep)), wet])
	# a yard of 100 m
	var yard := Rect2(at_hr - Vector2(50.0, 50.0), Vector2(100.0, 100.0))
	var inside := func(L: Array) -> int:
		return L.filter(func(r: Dictionary) -> bool: return yard.has_point(Vector2((r["xf"] as Transform3D).origin.x, (r["xf"] as Transform3D).origin.z))).size()
	var kept: int = inside.call(_plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"keep_rects": [yard]}, true))))
	var open: int = inside.call(hr)
	ok("none in a yard it is kept out of", kept == 0)
	ok("  negative: without the yard some lie there", open > 5, "%d" % open)
	# the biome's own colours: a stone's is its scree's or one of its beds', the soil's its floor's or its slopes'
	var row: RefCounted = lie.call("row_at", at_hr.x, at_hr.y)
	var off := 0.0
	for r: Dictionary in _plan(region, at_hr, ctx).filter(func(r: Dictionary) -> bool: return lie.call("row_at", (r["xf"] as Transform3D).origin.x, (r["xf"] as Transform3D).origin.z) == row):
		var c := r["color"] as Color
		var near := INF
		for k in 21:
			var q: Color = (row.get("rubble") as PackedColorArray)[0].lerp((row.get("rubble") as PackedColorArray)[1], k / 20.0)
			near = minf(near, Vector3(c.r - q.r, c.g - q.g, c.b - q.b).length())
		for k in range(2, (row.get("rubble") as PackedColorArray).size()):
			var q: Color = (row.get("rubble") as PackedColorArray)[k]
			near = minf(near, Vector3(c.r - q.r, c.g - q.g, c.b - q.b).length())
		off = maxf(off, near)
	ok("each in the colour of its biome's scree or of one of its beds", off < 0.02, "worst %.3f" % off)
	# the streamer with nothing but these
	var s := Stream.new()
	anchor.add_child(s)
	s.setup(region, {"slope_shift": 0.15, "lie": lie})
	var eye := Vector3(at_hr.x, float(region.call("height_at", at_hr.x, at_hr.y)) + 1.7, at_hr.y)
	var big: Dictionary = {}
	for r: Dictionary in hr:
		if float(r["r"]) > 0.8 and (big.is_empty() or (r["xf"] as Transform3D).origin.distance_to(eye) < (big["xf"] as Transform3D).origin.distance_to(eye)):
			big = r
	s.plan_now(eye, eye)
	var st: Dictionary = s.stats
	var mine := {}
	for b: String in s.get("_blocks"):
		var n := {}
		for r: Dictionary in ((s.get("_blocks") as Dictionary)[b] as Dictionary)["recs"]:
			if r["cls"] == "field":
				n[r["key"]] = true
		mine[b] = n.size()
	ok("the streamer lays them out to 420 m, a few nodes a block", int((st["by_class"] as Dictionary).get("field", 0)) > 500 and (mine.values().max() as int) <= 6, "%s, at most %d shapes a block" % [st, mine.values().max()])
	ok("the large ones near the walker are solid", int(st["shapes"]) > 0, "%d hulls" % st["shapes"])
	var none := Stream.new()
	anchor.add_child(none)
	none.setup(region, {"slope_shift": 0.15})
	ok("  negative: without the rules only the licensed packs are laid", not (none.get("ctx") as Dictionary).get("own", false) and (none.get("G") == null) != Cat.KTP.licensed_present(), str(none.stats.get("off", "packs")))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
