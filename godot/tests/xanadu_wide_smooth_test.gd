extends SceneTree
## THE WIDE LAYER READ SMOOTHLY (krator/eh_region_ground.gd _wide; the owner, 2026-12-24: "linear and square artifact on high rift"):
## no crease along its cells, no square of one climate cell on finer ground, the chunk builder and the single reading one height, and
## the ground's own hills kept:
##   godot --headless --path godot --script res://tests/xanadu_wide_smooth_test.gd
## Needs godot/data/xanadu-drawn (tools/bake_drawn_ground.py). --at=<x>,<z> the middle of the ground read (region frame)

const Ground := preload("res://krator/eh_region_ground.gd")
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


## the share of a line's bending that lies on the layer's own cells, over their share of the line: 1 where it knows nothing of them
func _crease(g: RefCounted, at: Vector2, flat: bool) -> float:
	g.set("wide_smooth", not flat)
	var cell: float = g.get("w_cell")
	var x0: float = g.get("w_x0") + roundf((at.x - float(g.get("w_x0"))) / cell) * cell
	var on := 0.0
	var all := 0.0
	var n := 0
	var m := 0
	for j in 24:
		var z := at.y + j * 211.0
		var h: Array[float] = []
		for i in 402:
			h.append(g.call("_wide", x0 + (i - 1) * 16.0, z))
		for i in range(1, 401):
			var b := absf(h[i + 1] - 2.0 * h[i] + h[i - 1])
			all += b
			n += 1
			if (i - 1) % 8 == 0:
				on += b
				m += 1
	return (on / m) / maxf(all / n, 1e-9)


func _initialize() -> void:
	var g: RefCounted = Ground.new()
	g.set("idx_dir", "res://data/xanadu-drawn/")
	if not bool(g.call("load_data")) or (g.get("wide_h") as PackedByteArray).is_empty():
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	var at := Vector2(-156000.0, -80000.0)       # the Slabfields: walls and chasms with no tile
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--at="):
			var q := a.substr(5).split_floats(",")
			at = Vector2(q[0], q[1])
	var c := _crease(g, at, false)
	var c0 := _crease(g, at, true)
	ok("the ground bends no more on the layer's lines than beside them", c < 1.3, "%.2f times their share" % c)
	ok("  negative: read straight between the posts nearly all its bending is on them", c0 > 4.0, "%.2f" % c0)
	g.set("wide_smooth", true)

	# the chunk builder's heights and the single reading's: one number, or the rings' quads split apart where they morph
	var worst := 0.0
	var off: Vector2 = g.get("off")
	var r32 := PackedFloat32Array([0.0])
	for lv in [0, 3, 5, 8]:
		var cell: float = Ground.LEVEL_CELLS[lv]
		var x0 := floorf((at.x - off.x) / (cell * 64.0)) * cell * 64.0
		var z0 := floorf((at.y - off.y) / (cell * 64.0)) * cell * 64.0
		var H: PackedFloat32Array = g.call("_heights_wide", cell, x0, z0)
		for q in range(0, H.size(), 7):
			r32[0] = g.call("_wide", x0 + off.x + (q % 67 - 1) * cell, z0 + off.y + (q / 67 - 1) * cell)
			worst = maxf(worst, absf(H[q] - r32[0]))
	ok("a chunk's heights are the single reading's, to the bit", worst == 0.0, "%.6f m" % worst)

	# the hills stay: the smooth reading moves the ground by metres, not by what makes it that ground
	var mv: Array[float] = []
	for j in 60:
		for i in 60:
			var p := at + Vector2(i, j) * 131.0
			mv.append(absf(float(g.call("_wide", p.x, p.y)) - float(g.call("_wide_flat", p.x, p.y))))
	mv.sort()
	ok("it keeps the land's height", mv[mv.size() / 2] < 3.0, "moved %.1f m on the median, %.0f m at one place in twenty" % [mv[mv.size() / 2], mv[mv.size() * 19 / 20]])

	# the climate: a chunk of 16 m cells off the tiles, its rain as drawn, no vertex row alike across a cell of 256 m
	var steps := [0, 0]
	for smooth_v: bool in [true, false]:
		g.set("wide_smooth", smooth_v)
		var lv := 2
		var ci := floori((at.x - off.x) / (Ground.LEVEL_CELLS[lv] * 64.0))
		var cj := floori((at.y - off.y) / (Ground.LEVEL_CELLS[lv] * 64.0))
		var arr: Array = g.call("_chunk_arrays", lv, ci, cj)
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		var seen := {}
		for q in 65 * 65:
			seen[Vector2i(roundi(uv[q].x * 1e6), roundi(uv[q].y * 1e6))] = true
		steps[0 if smooth_v else 1] = seen.size()
	ok("the climate passes from cell to cell", steps[0] > 400, "%d values on a chunk of 4,225 corners" % steps[0])
	ok("  negative: the nearest cell's makes squares", steps[1] < 60, "%d values" % steps[1])

	# what it costs a worker: a chunk of the first wide ring
	g.set("wide_smooth", true)
	var t0 := Time.get_ticks_usec()
	for q in 8:
		g.call("_heights_wide", 128.0, at.x - off.x + q * 8192.0, at.y - off.y)
	print("a wide chunk's heights: %.1f ms" % ((Time.get_ticks_usec() - t0) / 8000.0))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
