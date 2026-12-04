extends SceneTree
## The Xanadu sphere's shores (xanadu_sphere.gd, the shore cells): where the coast data says land the drawn ground never
## sinks under the drawn lake. Samples every shore cell (any step-2 cell the water mesh is drawn over) on a 250 m grid;
## a pit is a point the coast data puts 100-800 m inland (beyond the water shader's +-80 m edge noise, near enough the
## shore for the sheet's edge to hang over it) whose drawn ground is over 0.5 m under the drawn water sheet. The negative counts the same on the plain step-2 triangles.
## Also: the refined mesh and drawn_height_at agree (a ray onto the mesh's triangles), and the triangle cost.
## Run: godot --headless --path godot --script res://tests/xanadu_sphere_shore_test.gd

var passed := 0
var failed := 0


func _check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  PASS: " + msg)
	else:
		failed += 1
		printerr("  FAIL: " + msg)


func _pits(host: Node, plain: bool) -> Array:
	var nx: int = host.get("_nx")
	var nz: int = host.get("_nz")
	var m: float = host.get("_m")
	var ex: float = host.get("vertical_exag")
	var heights: PackedFloat32Array = host.get("_heights")
	var n := 0
	var pts := 0
	var worst := 0.0
	var at := Vector2.ZERO
	var coast: PackedFloat32Array = host.get("_coast_c")
	# every step-2 cell with land in it and the water sheet drawn over it (a corner within 2.8 km of water)
	for cz: int in range(0, nz - 2, 2):
		for cx: int in range(0, nx - 2, 2):
			var c00 := coast[cz * nx + cx]
			var c10 := coast[cz * nx + cx + 2]
			var c01 := coast[(cz + 2) * nx + cx]
			var c11 := coast[(cz + 2) * nx + cx + 2]
			if maxf(maxf(c00, c10), maxf(c01, c11)) <= 0.0 or minf(minf(c00, c10), minf(c01, c11)) > 2800.0:
				continue
			for j: int in range(16):
				for i: int in range(16):
					var x := (float(cx) + (float(i) + 0.5) / 8.0) * m
					var z := (float(cz) + (float(j) + 0.5) / 8.0) * m
					var w := float(host.call("drawn_water_at", x, z))
					if w < -1e9:
						continue
					var c := float(host.call("coast_c_at", x, z))
					if c <= 100.0 or c > 800.0:
						continue
					pts += 1
					var g := float(host.call("_drawn_tri", heights, x, z)) if plain else float(host.call("drawn_height_at", x, z))
					if g < w - 0.5:
						n += 1
						if w - g > worst:
							worst = w - g
							at = Vector2(x, z)
	return [n, pts, worst, at]


func _initialize() -> void:
	print("=== Xanadu sphere shores ===")
	var host := (load("res://xanadu_sphere.tscn") as PackedScene).instantiate()
	root.add_child(host)
	await process_frame
	await process_frame
	print("  shore cells: %d with a possible pit, %d refined (with the ring), %dx%d sub-cells each" % [
		int(host.get("shore_cells_pit")), int(host.get("shore_cells_refined")), int(host.get("SHORE_SUB")), int(host.get("SHORE_SUB"))])
	var t0 := Time.get_ticks_msec()
	var now := _pits(host, false)
	var was := _pits(host, true)
	print("  pits along every shore (250 m grid, %d land points): refined %d (worst %.1f m), plain step-2 %d (worst %.0f m at %s); %d ms" % [
		int(now[1]), int(now[0]), float(now[2]), int(was[0]), float(was[2]), str(was[3]), Time.get_ticks_msec() - t0])
	_check(int(now[0]) == 0, "no pit cell along any shore (%d)" % int(now[0]))
	_check(int(was[0]) > 50, "NEG: the plain step-2 triangles have pits the test finds (%d)" % int(was[0]))
	var exag := float(host.get("vertical_exag"))
	host.set("vertical_exag", 2.2)
	var now2 := _pits(host, false)
	_check(int(now2[0]) == 0, "no pit at vertical_exag 2.2 either (%d)" % int(now2[0]))
	host.set("vertical_exag", exag)

	# the drawn mesh and drawn_height_at agree: ray-cast the terrain mesh's own triangles at shore points
	var terrain: MeshInstance3D = host.get("terrain") as MeshInstance3D
	var tm := TriangleMesh.new()
	var faces := terrain.mesh.get_faces()
	for i: int in range(faces.size()):
		faces[i] = Vector3(faces[i].x, faces[i].y * exag, faces[i].z)
	tm.create_from_faces(faces)
	var worst := 0.0
	var probes := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var nx: int = host.get("_nx")
	var nz: int = host.get("_nz")
	var m: float = host.get("_m")
	while probes < 300:
		var q := Vector2(rng.randf() * float(nx - 1) * m, rng.randf() * float(nz - 1) * m)
		var c := float(host.call("coast_c_at", q.x, q.y))
		if c < -2000.0 or c > 3000.0:
			continue
		var hit: Dictionary = tm.intersect_ray(Vector3(q.x, 20000.0, q.y), Vector3.DOWN)
		if hit.is_empty():
			continue
		probes += 1
		worst = maxf(worst, absf((hit["position"] as Vector3).y - float(host.call("drawn_height_at", q.x, q.y))))
	_check(worst < 0.05, "drawn_height_at matches the drawn mesh at 300 shore points (worst %.3f m)" % worst)
	var tris: int = terrain.mesh.surface_get_array_index_len(0) / 3
	print("  terrain triangles: %d" % tris)

	print("xanadu_sphere_shore_test: %d passed, %d failed" % [passed, failed])
	host.queue_free()
	await process_frame
	quit(0 if failed == 0 else 1)
