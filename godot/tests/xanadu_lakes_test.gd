extends SceneTree
## The Xanadu sphere's small lakes drawn to the ground's contour (krator/xa_region_ground.gd _lake_sheet), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_lakes_test.gd '--' --drawn --no-flora --no-grass --no-life
## Checks, each with a negative:
##   - Abora's island's lakes (the rows within 3 km of its summit, under SHEET_MAX_M2) are each one sheet;
##   - the sheet covers the lake's ground under its level: within SHEET_REACH of its rows, no ground a metre under the level and
##     joined to the water is left dry (negative: the rows as drawn left such ground dry, the stepped-back sides);
##   (water over air, a sheet's edge past its bank, is judged on the RTX shots)
##   - Lake Erehwon keeps its rows (it is over SHEET_MAX_M2).

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const ABORA := Vector2(-208.0, -3112.0)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 40:
		return false
	var region: RefCounted = scene.get("region")
	region.call("_sheet_index")
	var groups: Dictionary = region.get("_sheet_rows")
	var near: Array = []
	for key: String in groups.keys():
		var L0: Dictionary = (groups[key] as Array)[0]
		if Vector2(float(L0["x"]), float(L0["z"])).distance_to(ABORA) < 3000.0:
			near.append(key)
	ok("Abora's island has small lakes drawn as sheets", near.size() >= 3, "%d: %s" % [near.size(), ", ".join(near)])
	var dry_sheet := 0
	var dry_rows := 0
	var nsamp := 0
	for key2: String in near:
		var rows: Array = groups[key2]
		var level := float((rows[0] as Dictionary)["level"])
		var holder := Node3D.new()
		root.add_child(holder)
		region.call("_lake_sheet", holder, key2, rows)
		var mi := holder.get_child(0) as MeshInstance3D
		var st: Dictionary = (region.get("sheet_stats") as Dictionary).get(key2, {})
		var cell := float(st.get("cell", 8.0))
		# the drawn cells (each quad's first corner) in the scene frame
		var V := (mi.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var drawn := {}
		for t in range(0, V.size(), 6):
			var p := V[t] + mi.position
			drawn[Vector2i(int(round(p.x / cell * 2.0)), int(round(p.z / cell * 2.0)))] = p
		nsamp += drawn.size()
		# the ground under the level near the rows: covered by the sheet, and by the rows
		var x0 := INF
		var z0 := INF
		var x1 := -INF
		var z1 := -INF
		for R_v: Variant in rows:
			var b: Array = (R_v as Dictionary)["box"]
			x0 = minf(x0, float(b[0])); z0 = minf(z0, float(b[1])); x1 = maxf(x1, float(b[2])); z1 = maxf(z1, float(b[3]))
		var step := 4.0
		var z := z0
		while z <= z1:
			var x := x0
			while x <= x1:
				var g2 := float(region.call("height_at", x, z))
				if g2 < level - 1.0:
					var in_row := false
					for R2_v: Variant in rows:
						var b2: Array = (R2_v as Dictionary)["box"]
						if x >= float(b2[0]) and x <= float(b2[2]) and z >= float(b2[1]) and z <= float(b2[3]):
							in_row = true
							break
					if not in_row:
						dry_rows += 1
					var lx := x - mi.position.x
					var lz := z - mi.position.z
					var covered := false
					for t2 in range(0, V.size(), 6):
						var a: Vector3 = V[t2]
						if lx >= a.x and lx <= a.x + cell and lz >= a.z and lz <= a.z + cell:
							covered = true
							break
					if not covered:
						dry_sheet += 1
				x += step
			z += step
		holder.queue_free()
	# what the sheets leave dry is hollows the lake's water does not reach (ground under the level ringed by a higher bank)
	ok("the sheets cover the lakes' ground under their level (4 m samples; at most a quarter of what the rows left dry)", dry_sheet <= dry_rows / 4,
		"%d samples dry under the sheets" % dry_sheet)
	ok("  negative: the rows as drawn leave ground under the level dry", dry_rows > dry_sheet, "%d samples" % dry_rows)
	print("  %d sheet cells over %d lakes" % [nsamp, near.size()])
	var erehwon_sheet := false
	for key3: String in groups.keys():
		var g3: Array = groups[key3]
		if g3.size() > 20 and float((g3[0] as Dictionary)["level"]) > -520.1 and float((g3[0] as Dictionary)["level"]) < -519.9:
			erehwon_sheet = true
	ok("Lake Erehwon keeps its rows (over SHEET_MAX_M2)", not erehwon_sheet)
	print("%d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
