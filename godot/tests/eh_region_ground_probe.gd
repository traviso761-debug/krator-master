extends SceneTree
## The Eastern Highlands' streamed ground (krator/eh_region_ground.gd), headless: it loads, its rings build round an eye, the
## settlements' bakes agree with it at their seats, and it costs what it costs.
##   <godot> --headless --path godot --script res://tests/eh_region_ground_probe.gd

const RG := preload("res://krator/eh_region_ground.gd")
const EG := preload("res://esper/es_ground.gd")

var g: RefCounted
var holder: Node3D
var t0 := 0
var f := 0
var stage := 0
var eye := Vector3(0.0, 3600.0, 60.0)


func _initialize() -> void:
	t0 = Time.get_ticks_msec()
	g = RG.new()
	g.set("data_dir", "res://data/guari/")
	var ok: bool = g.call("load_data")
	print("load_data: %s in %d ms (tiles %d, lagunas %d, streams %d)" % [ok, Time.get_ticks_msec() - t0, int(g.stats.get("region_tiles", 0)),
		int(g.stats.get("region_lakes", 0)), int(g.stats.get("region_streams", 0))])
	holder = Node3D.new()
	root.add_child(holder)
	var tr := Node3D.new()
	var wr := Node3D.new()
	holder.add_child(tr)
	holder.add_child(wr)
	g.call("build", tr, wr)
	t0 = Time.get_ticks_msec()


func _process(_dt: float) -> bool:
	f += 1
	g.call("update", eye)
	if stage == 0 and bool(g.call("is_settled")):
		var ms := Time.get_ticks_msec() - t0
		print("rings settled round the seat in %d ms over %d frames: %d chunks, %d tris, %d tiles read, sites %d; worker time %.0f ms" % [ms, f,
			int(g.stats.get("ground_chunks", 0)), int(g.stats.get("ground_tris", 0)), int(g.stats.get("tiles_loaded", 0)), int(g.stats.get("sites_loaded", 0)),
			int(g.stats.get("chunk_us", 0)) / 1000.0])
		var gu: RefCounted = EG.new()
		gu.set("data_dir", "res://data/guari/")
		gu.call("load_data")
		for p: Vector2 in [Vector2(0, 0), Vector2(1200, -800), Vector2(5000, 3000), Vector2(9000, 0), Vector2(12000, 0), Vector2(30000, -20000)]:
			print("  at %s: region %.2f m, Guari's own %.2f m, wet %.2f, clim %s" % [p, float(g.call("height_at", p.x, p.y)),
				float(gu.call("height_at", p.x, p.y)), float(g.call("wet_at", p.x, p.y)), g.call("clim_at", p.x, p.y)])
		# the cost of one level-0 chunk on this thread: in a settlement's blend (Guari's seat) and on open ground (60 km off)
		for cc: Vector2i in [Vector2i(2, 2), Vector2i(234, -234)]:
			var tc := Time.get_ticks_usec()
			var arr: Array = g.call("_chunk_arrays", 0, cc.x, cc.y)
			print("  one level-0 chunk at %s on the main thread: %.1f ms (%d verts)" % [cc, (Time.get_ticks_usec() - tc) / 1000.0, (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()])
			tc = Time.get_ticks_usec()
			arr = g.call("_chunk_arrays", 2, cc.x / 4, cc.y / 4)
			print("  one level-2 chunk near it: %.1f ms" % [(Time.get_ticks_usec() - tc) / 1000.0])
		# far from any settlement: 60 km east, the blocks with no site in reach
		eye = Vector3(100000.0, 4500.0, -60000.0)
		g.stats["chunk_us"] = 0
		t0 = Time.get_ticks_msec()
		f = 0
		stage = 1
	elif stage == 1 and f > 3 and bool(g.call("is_settled")):
		print("rings settled 100 km east in %d ms over %d frames: %d chunks; worker time %.0f ms" % [Time.get_ticks_msec() - t0, f, int(g.stats.get("ground_chunks", 0)), int(g.stats.get("chunk_us", 0)) / 1000.0])
		var h0: float = g.call("height_at", 100000.0, -60000.0)
		var rough := 0.0
		for k in range(100):
			rough = maxf(rough, absf(float(g.call("height_at", 100000.0 + k * 4.0, -60000.0)) - h0))
		print("  ground at 100 km east %.1f m; within 400 m it ranges %.1f m" % [h0, rough])
		quit(0)
		return true
	if f > 6000:
		print("FAIL never settled (stage %d, queue %d, tasks %d)" % [stage, (g.get("_queue") as Array).size(), int(g.get("_tasks"))])
		quit(1)
		return true
	return false
