extends SceneTree
## The rocks in the Eastern Highlands' open world (ehighlands_open.gd _setup_rocks, krator/rocks): the planner on the region's
## own ground, with the scene's own options (ehighlands_open.gd rock_opts: the settlements' seat boxes, the cairns and
## megaliths, the region's trails through EhTrails.trail_near). Checks, each with its negative (the gate off finds the fault):
##   rocks are planned on the puna (every class the near and far tiers give)
##   none in a settlement's seat box or on a cairn or megalith (keep), none on a trail (trail)
## Without the licensed submodule it prints SKIP (the streamer is idle there; the scene runs without rocks).
##   godot --headless --path godot -s res://tests/third_party/ehighlands_rocks_test.gd

const KTP := preload("res://krator/kthirdparty.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const RegionGround := preload("res://krator/eh_region_ground.gd")
const EhTrails := preload("res://krator/ehighlands_trails.gd")

var fails: Array = []
var rep := {}


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func neg(fault_seen: bool, what: String) -> void:
	if not fault_seen:
		fails.append("NEGATIVE did not fail: " + what)


## the near cells round each probe point and the far cells over them
static func _cells(pts: Array) -> Array:
	var out: Array = []
	for p: Vector2 in pts:
		var ci := floori(p.x / 64.0)
		var cj := floori(p.y / 64.0)
		for j in range(cj - 3, cj + 4):
			for i in range(ci - 3, ci + 4):
				out.append(["near", i, j])
		var fi := floori(p.x / 256.0)
		var fj := floori(p.y / 256.0)
		for j in range(fj - 1, fj + 2):
			for i in range(fi - 1, fi + 2):
				out.append(["far", i, j])
	return out


func _plan(G: Object, cells: Array, ctx: Dictionary) -> Array:
	var out: Array = []
	for c: Array in cells:
		out.append_array(Scatter.plan_cell(G, c[0], c[1], c[2], ctx))
	return out


func _violations(recs: Array, ctx: Dictionary, trails: Object) -> Dictionary:
	var v := {"keep": 0, "trail": 0}
	for r: Dictionary in recs:
		var o: Vector3 = (r["xf"] as Transform3D).origin
		if Scatter.kept_out(o.x, o.z, 0.0, ctx):
			v["keep"] += 1
		if (trails.call("trail_near", o.x, o.z) as Vector2).x < Scatter.TRAIL_PAD:
			v["trail"] += 1
	return v


func _initialize() -> void:
	if not KTP.licensed_present():
		print("EHIGHLANDS ROCKS SKIP: the licensed submodule is not checked out")
		quit(0)
		return
	var G := RegionGround.new()
	G.set("data_dir", "res://data/guari/")
	if not bool(G.call("load_data")):
		print("EHIGHLANDS ROCKS FAIL: the region ground did not load")
		quit(1)
		return
	var trails := EhTrails.new()
	trails.call("build", null, G)
	# (loaded now: its weather names the Atmos autoload, and a script given with -s is compiled before the autoloads are there)
	var eh_open: GDScript = load("res://ehighlands_open.gd")
	var opts: Dictionary = eh_open.call("rock_opts", G, trails)
	rep["keep_rects"] = (opts["keep_rects"] as Array).size()
	rep["keep_discs"] = (opts["keep_discs"] as Array).size()
	check((opts["keep_rects"] as Array).size() >= 10, "the settlements' seat boxes: %d" % (opts["keep_rects"] as Array).size())
	check(opts.get("trail_near") is Callable, "the trails' distance is passed")
	# probe points: a settlement's seat edge (Guari's box), the middle of a trail far from the seats, a megalith
	var pts: Array = []
	var r0: Rect2 = (opts["keep_rects"] as Array)[0]
	pts.append(Vector2(r0.end.x, r0.get_center().y))
	var TT: Array = trails.get("trails")
	for T: Dictionary in TT:
		var P: Array = T["pts"]
		var m: Array = P[P.size() / 2]
		var mp := Vector2(float(m[0]), float(m[1]))
		if not Scatter.kept_out(mp.x, mp.y, 200.0, Scatter.make_ctx(1, opts)):
			pts.append(mp)
			if pts.size() >= 4:
				break
	var megas: Array = trails.get("mega_recs")
	if not megas.is_empty():
		pts.append((megas[0] as Dictionary)["c"])
	rep["probes"] = pts.size()
	var cells := _cells(pts)
	var ctx := Scatter.make_ctx(int(opts["seed"]), opts)
	var t0 := Time.get_ticks_msec()
	var recs := _plan(G, cells, ctx)
	rep["plan_ms"] = Time.get_ticks_msec() - t0
	rep["records"] = recs.size()
	var by := {}
	for r: Dictionary in recs:
		by[str(r["cls"])] = int(by.get(str(r["cls"]), 0)) + 1
	rep["by_class"] = by
	# a rock of each class, for a shot to frame (scene frame: the region's)
	var sample := {}
	for r: Dictionary in recs:
		if not sample.has(str(r["cls"])):
			var o: Vector3 = (r["xf"] as Transform3D).origin
			sample[str(r["cls"])] = [snappedf(o.x, 0.1), snappedf(o.y, 0.1), snappedf(o.z, 0.1)]
	rep["sample"] = sample
	check(recs.size() > 50, "rocks planned on the puna: %d" % recs.size())
	var v := _violations(recs, ctx, trails)
	rep["violations"] = v
	check(int(v["keep"]) == 0, "%d rocks in a seat box, on a cairn or a megalith" % v["keep"])
	check(int(v["trail"]) == 0, "%d rocks on a trail" % v["trail"])
	# negatives: the keep-outs and the trail gate off find rocks where the scene keeps them out
	var ctx_off := Scatter.make_ctx(int(opts["seed"]), opts.merged({"gates": {"keep": false, "trail": false}}, true))
	var v_off := _violations(_plan(G, cells, ctx_off), ctx, trails)
	rep["violations_gates_off"] = v_off
	neg(int(v_off["keep"]) > 0, "the keep-outs off put no rock in a seat box")
	neg(int(v_off["trail"]) > 0, "the trail gate off put no rock on a trail")
	print("EHIGHLANDS ROCKS ", JSON.stringify(rep))
	if fails.is_empty():
		print("EHIGHLANDS ROCKS PASS")
	else:
		for f: String in fails:
			print("  FAIL: ", f)
		print("EHIGHLANDS ROCKS FAIL (%d)" % fails.size())
	trails.free()
	quit(0 if fails.is_empty() else 1)
