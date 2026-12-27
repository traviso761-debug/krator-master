extends SceneTree
## Esper's running water lies in its beds (channels.json: settlements/esper/tools/bake_water.py; esper/es_ground.gd "the beds of
## running water"):  godot --headless --path godot --script res://tests/esper_water_test.gd     (on a lane: godot/README.md)
## The ground module alone, no town. Every 60 m of the river and 20 m of the leat, against what is really drawn and stood on:
## the collision under a ray, and the ribbons' own vertices.

const KResult := preload("res://tests/kresult.gd")
const EsGround := preload("res://esper/es_ground.gd")
var R := KResult.new("esper_water")
var ground: RefCounted = null
var world: Node3D = null
var water: Node3D = null
var frame := 0


func _initialize() -> void:
	var there := true
	for f: String in ["ground.json", "near.bin", "mid.bin", "channels.json", "channels.bin"]:
		there = R.need_file("res://data/esper/" + f) and there
	if not there:
		R.finish(self)
		return
	world = Node3D.new()
	water = Node3D.new()
	root.add_child(world)
	root.add_child(water)
	ground = EsGround.new()
	R.ok("the ground loads", ground.load_data())
	var t0 := Time.get_ticks_msec()
	ground.build(world, water)
	print("ground and water built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(ground.stats)])


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3 and ground != null:
		_check("river", "BrukCedra", 8, 11.0)
		_check("leat", "Leat", 4, 2.9)
		_seams()
		R.finish(self)
	return false


func _hit(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1400.0, z), Vector3(x, 300.0, z))
	var h := world.get_world_3d().direct_space_state.intersect_ray(q)
	return (h["position"] as Vector3).y if not h.is_empty() else -INF


func _check(key: String, node: String, stride: int, bank: float) -> void:
	var mi := water.get_node_or_null(node) as MeshInstance3D
	R.ok("the %s is drawn" % key, mi != null)
	if mi == null:
		return
	var V: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var CU: PackedFloat32Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM1]
	var line: Array = ground.get(key)
	var cols := V.size() / line.size()
	R.ok("one row of water a point of the %s's line" % key, V.size() == cols * line.size(), "%d vertices, %d points" % [V.size(), line.size()])
	var worst := {"shallow": INF, "deep": -INF, "bank": INF, "apart": 0.0, "rise": -INF}
	var at := {}
	var n := 0
	for i in range(4, line.size() - 4, stride):
		var a := V[i * cols]
		var b := V[i * cols + cols - 1]
		var c := (a + b) * 0.5
		var u := Vector2(b.x - a.x, b.z - a.z).normalized()
		var bed := _hit(c.x, c.z)
		var got := {"shallow": c.y - bed, "deep": c.y - bed, "rise": c.y - V[(i - 4) * cols].y,
			"bank": minf(_hit(c.x + u.x * bank, c.z + u.y * bank), _hit(c.x - u.x * bank, c.z - u.y * bank)) - c.y}
		var far := maxf(absf(c.x), absf(c.z))
		# height_at is the grids' own height: the mid ring is drawn 0.30 and stood on 0.35 under it
		got["apart"] = absf(bed - float(ground.height_at(c.x, c.z)) + (0.35 if far > 1200.0 else 0.0))
		n += 1
		for k: String in got:
			# (the leat leaves by the river's own bank)
			if k == "bank" and key == "leat" and i < 12:
				continue
			if (got[k] < worst[k]) if k in ["shallow", "bank"] else (got[k] > worst[k]):
				worst[k] = got[k]
				at[k] = Vector2(c.x, c.z)
	var say := func(k: String) -> String: return "%.2f m at %s, %d places" % [worst[k], str(at.get(k)), n]
	R.ok("the %s has water over its bed everywhere" % key, worst["shallow"] > 0.15, say.call("shallow"))
	R.ok("the %s never hangs over its bed" % key, worst["deep"] < 1.7, say.call("deep"))
	R.ok("the %s stays under its banks" % key, worst["bank"] > -0.06, say.call("bank"))
	R.ok("the %s never rises" % key, worst["rise"] < 0.001, say.call("rise"))
	R.ok("the player stands on the %s's bed as height_at gives it" % key, worst["apart"] < 0.06, say.call("apart"))
	var last := line.size() - 1
	R.ok("the %s's ends thin out to nothing" % key, CU[0] < 0.001 and CU[last * cols * 4] < 0.001 and CU[(last / 2) * cols * 4] > 0.99)


## no hole and no wall where a bed's cells meet the ring's: the collision against height_at on a grid across both
func _seams() -> void:
	var worst := 0.0
	var at := Vector2.ZERO
	var holes := 0
	for key: String in ["river", "leat"]:
		var line: Array = ground.get(key)
		for i in range(4, line.size() - 4, 24):
			for k in range(-6, 7):
				var x := float(line[i][0]) + k * 9.7
				var z := float(line[i][1]) + k * 6.3
				var far := maxf(absf(x), absf(z))
				if far > 6300.0 or absf(far - 1200.0) < 40.0:
					continue
				var h := _hit(x, z)
				if h == -INF:
					holes += 1
					continue
				var d := absf(h - float(ground.height_at(x, z)) + (0.35 if far > 1200.0 else 0.0))
				if d > worst:
					worst = d
					at = Vector2(x, z)
	R.ok("no hole in the ground beside the water", holes == 0, "%d" % holes)
	# (a bilinear height against two flat triangles of a 32 m cell: they part by a hand or two in a cell's middle)
	R.ok("the ground beside the water is where height_at says", worst < 1.0, "%.2f m at %s" % [worst, str(at)])
