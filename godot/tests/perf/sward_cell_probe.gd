extends SceneTree
## WHERE A SWARD CELL'S TIME GOES (krator/biome_testbed_grass.gd's cells on xanadu/xa_sampler.gd). Headless, on the drawn
## Xanadu sphere: builds the near, mid, far, plume and underfoot cells round three places (the meadow, the east, the carved
## west), each ring's ms a cell and a lattice point, then times each sampler call the build makes on the same points:
##   & <godot> --headless --path <abs godot> --script res://tests/perf/sward_cell_probe.gd '--' --drawn
## A probe, not a gate: it prints and exits 0.

const Grass := preload("res://krator/biome_testbed_grass.gd")
const PLACES := [Vector2(2897.8, 776.5), Vector2(15000, 9400), Vector2(-3000, 2500)]

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var smp: RefCounted = scene.get("sampler")
	var region: RefCounted = scene.get("region")
	if smp == null:
		print("no sampler")
		quit(1)
		return true
	var ctx: Dictionary = Grass._make_ctx(smp)
	var ctx_x: Dictionary = ctx.duplicate()
	ctx_x["fast"] = false
	print("ctx %s; sites %d" % [str(ctx), (region.get("sites") as Array).size()])
	# the workers' scaling: 30 near cells each on 1, 3 and 5 threads (a fresh strip each, its height lattice warmed first,
	# so the run measures the build and not the tile fills). Linear scaling is 1x, 3x, 5x the cells a second
	var row := 0
	for W: int in [1, 3, 5, -1, -3, -5]:
		row += 1
		var cx_w: Dictionary = ctx if W > 0 else ctx_x
		var Wn := absi(W)
		var keys: Array = []
		for k in 30:
			keys.append(Vector2i(floori(2897.8 / 16.0) + (k % 10), floori(776.5 / 16.0) + 6 * row + k / 10))
		for kk: Vector2i in keys:
			for z in range(0, 17, 1):
				for x in range(0, 17, 1):
					smp.call(&"terrain_h", float(kk.x * 16 + x), float(kk.y * 16 + z))
		var tw := Time.get_ticks_usec()
		var gid := WorkerThreadPool.add_group_task(func(idx: int) -> void:
			var kk: Vector2i = keys[idx]
			Grass._build_cell(smp, cx_w, 0, kk.x, kk.y), keys.size(), Wn, true)
		WorkerThreadPool.wait_for_group_task_completion(gid)
		var s := (Time.get_ticks_usec() - tw) / 1e6
		print("  scaling (%s): %d threads, %d near cells in %.2f s: %.1f cells a second" % ["fast" if W > 0 else "exact", Wn, keys.size(), s, keys.size() / s])
	for P: Vector2 in PLACES:
		print("== place %s" % str(P))
		# warm the height lattice round the place
		for li in 5:
			var C: float = Grass.L_CELL[li]
			Grass._build_cell(smp, ctx, li, floori(P.x / C), floori(P.y / C))
		for q in 10:
			var pass_i := q / 5
			var li := q % 5
			var C: float = Grass.L_CELL[li]
			var st: float = Grass.L_STEP[li]
			var cx_p: Dictionary = ctx if pass_i == 0 else ctx_x
			var t0 := Time.get_ticks_usec()
			var n := 0
			var pts := 0
			for k in 4:
				var cx := floori(P.x / C) + 1 + k
				var cz := floori(P.y / C) + 2
				var cell: Dictionary = Grass._build_cell(smp, cx_p, li, cx, cz)
				for o: String in cell.keys():
					n += (cell[o] as PackedFloat32Array).size() / 16
				var si: Vector2i = Grass._cell_span(cx, C, st)
				var sj: Vector2i = Grass._cell_span(cz, C, st)
				pts += (si.y - si.x + 1) * (sj.y - sj.x + 1)
			var us := Time.get_ticks_usec() - t0
			print("  %s %-5s %5.1f ms a cell (%d m), %5.1f us a lattice point, %4d instances a cell" % ["fast " if pass_i == 0 else "exact", Grass.L_NAME[li], us / 4000.0, int(C), float(us) / maxf(1.0, pts), n / 4])
		# the calls, each on 2000 points of the place
		var xs := PackedFloat32Array()
		var zs := PackedFloat32Array()
		for k in 2000:
			xs.append(P.x + 40.0 + fmod(float(k) * 0.731, 48.0))
			zs.append(P.y + 40.0 + fmod(float(k) * 0.377, 48.0))
		var calls := {
			"suitability": func(x: float, z: float) -> void: Grass._eval_grass_suitability(smp, x, z),
			"terrain_h": func(x: float, z: float) -> void: smp.call("terrain_h", x, z),
			"water_h": func(x: float, z: float) -> void: smp.call("water_h", x, z),
			"slope": func(x: float, z: float) -> void: smp.call("slope", x, z),
			"terrain_normal": func(x: float, z: float) -> void: smp.call("terrain_normal", x, z, 1.5),
			"shore_moisture": func(x: float, z: float) -> void: smp.call("shore_moisture", x, z),
			"ground_color": func(x: float, z: float) -> void: smp.call("ground_color_linear", x, z),
			"kept_out": func(x: float, z: float) -> void: smp.call("kept_out", x, z),
			"lake_at": func(x: float, z: float) -> void: region.call("lake_at", x, z),
			"wet_at": func(x: float, z: float) -> void: region.call("wet_at", x, z),
			"clim_at": func(x: float, z: float) -> void: region.call("clim_at", x, z),
			"height_at": func(x: float, z: float) -> void: region.call("height_at", x, z),
			"near_ctb": func(x: float, z: float) -> void: Grass.LandformsScript._near_ctb_landmark("oidong", "valley", x, z),
		}
		var line := "  calls (us each):"
		for nm: String in calls.keys():
			var f: Callable = calls[nm]
			var t1 := Time.get_ticks_usec()
			for k in 2000:
				f.call(xs[k], zs[k])
			line += " %s %.1f," % [nm, (Time.get_ticks_usec() - t1) / 2000.0]
		print(line)
		# the near bushes (xanadu/xa_bushes.gd): their rebuild round the place, on the main thread every 24 m
		var bushes: Node = scene.get("bushes")
		if bushes != null:
			bushes.call("rebuild", P)
			var tb := Time.get_ticks_usec()
			bushes.call("rebuild", P + Vector2(24.0, 0.0))
			print("  bushes: rebuild %.1f ms (%d bushes)" % [(Time.get_ticks_usec() - tb) / 1000.0, int(bushes.get("count"))])
	quit(0)
	return true
