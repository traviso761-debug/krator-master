extends SceneTree
## THE SWARD KEEPS UP (xanadu/xa_sampler.gd's height lattice; the owner, 2026-12-08: "large chunks of xanadu biome lack grass
## as it spawns in very slowly"; 2026-12-13: "camera often can way outrun the pace of grass drawing"). Headless, on the drawn
## Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_sward_speed_test.gd '--' --drawn
## Checks, each with a negative:
##   - the lattice's heights are the ground's: within 6 cm where the sward grows (slope under its 0.42), at 400 points over
##     three places (negative: the same points read 1.5 m off are not)
##   - the sward in cells (krator/biome_testbed_grass.gd): a step of 11 m builds only the cells coming into range, under
##     0.6 s everywhere (the whole ring was 1.5-5 s); negative: the same step with every kept cell dropped first (the whole
##     ring again) builds over 3x as many cells
##   - a cell is the whole-ring build's lattice: cells tile the lattice with no index twice and none left out (negative: a
##     span one index short leaves a hole)
##   - with exact heights the same step takes over 3x as long as on the lattice (negative of the lattice's speed)
##   - the cells read in bulk (Grass._build_cell_fast) put their blades on the blade-at-a-time cells' lattice points at
##     their heights (within 6 cm), as many (within 12%), over 3x quicker (negative: the next cell's blades match none);
##     across lakes' shores no bulk blade stands in water (negative: those cells hold water)
##   - a cell the band's edge crosses draws its squares in the band only: every blade in each ring's band drawn, under half
##     as many past it (negative: whole cells draw more past it)

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const PLACES := [Vector2(300, 400), Vector2(15000, 9400), Vector2(-3000, 2500)]
const Grass := preload("res://krator/biome_testbed_grass.gd")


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
	if frame < 5:
		return false
	var g: Node = scene.get("grass")
	var smp: RefCounted = scene.get("sampler")
	var region: RefCounted = scene.get("region")
	if g == null or smp == null:
		ok("the scene made its sward", false)
		return _end()
	# 1. the heights
	var worst := 0.0
	var worst_off := INF
	var n := 0
	for pt: Vector2 in PLACES:
		for k in 400 / PLACES.size():
			var h := KRandLite.u(k, 11) * TAU
			var r := 20.0 + 150.0 * KRandLite.u(k, 12)
			var x := pt.x + cos(h) * r
			var z := pt.y + sin(h) * r
			smp.set("exact_heights", true)
			var sl := float(smp.call("slope", x, z))
			var ex := float(smp.call("terrain_h", x, z))
			var off := float(smp.call("terrain_h", x + 1.5, z))
			smp.set("exact_heights", false)
			if sl > 0.42 or (region.call("lake_at", x, z) as Dictionary).size() > 0:
				continue
			var la := float(smp.call("terrain_h", x, z))
			worst = maxf(worst, absf(la - ex))
			if absf(off - ex) > 0.06:
				worst_off = minf(worst_off, 0.0)
			n += 1
	ok("the lattice's heights are the ground's where the sward grows", worst < 0.06 and n > 200, "worst %.3f m over %d points" % [worst, n])
	ok("  negative: the same points read 1.5 m off are not", worst_off == 0.0)
	# 2. the cells tile the lattice
	var tiles := true
	var holey := true
	for li in 5:
		var C: float = Grass.L_CELL[li]
		var st: float = Grass.L_STEP[li]
		var seen := {}
		for c in range(-40, 40):
			var sp: Vector2i = Grass._cell_span(c, C, st)
			for i in range(sp.x, sp.y + 1):
				if seen.has(i) or floori(float(i) * st / C) != c:
					tiles = false
				seen[i] = true
		for i in range(ceili(-39.0 * C / st), floori(39.0 * C / st)):
			if not seen.has(i):
				tiles = false
		# the negative: cell 3's span one index short, and its last index is in no cell's span
		var last := Grass._cell_span(3, C, st).y
		for c in range(-40, 40):
			var sp: Vector2i = Grass._cell_span(c, C, st)
			if c == 3:
				sp.y -= 1
			if sp.x <= last and last <= sp.y:
				holey = false
	ok("the cells tile every ring's lattice: no index twice, none left out", tiles)
	ok("  negative: a span one index short leaves a hole", holey)
	# 3. an 11 m step builds only the new cells (warm: the lattice filled round the eye), against the whole ring again
	var times := []
	var times_all := []
	var times_exact := []
	var cells_step := []
	var cells_all := []
	var blades := 0
	for pt: Vector2 in PLACES:
		var gy := float(region.call("height_at", pt.x, pt.y))
		var p0 := Vector3(pt.x, gy + 2.0, pt.y)
		g.call("rebuild_now", p0)
		var p1 := _over(region, p0 + Vector3(11.0, 0.0, 0.0))
		g.call("pace_reset")
		var t0 := Time.get_ticks_usec()
		g.call("rebuild_now", p1)
		times.append((Time.get_ticks_usec() - t0) / 1e6)
		cells_step.append(int((g.call("pace_stats") as Dictionary)["cells_built"]))
		var lc: Dictionary = g.get("last_counts")
		blades += int(lc["near"]) + int(lc["mid"]) + int(lc["far"])
		g.call("invalidate_cells")
		g.call("pace_reset")
		var ta := Time.get_ticks_usec()
		g.call("rebuild_now", _over(region, p1 + Vector3(11.0, 0.0, 0.0)))
		times_all.append((Time.get_ticks_usec() - ta) / 1e6)
		cells_all.append(int((g.call("pace_stats") as Dictionary)["cells_built"]))
		smp.set("exact_heights", true)
		var t1 := Time.get_ticks_usec()
		g.call("rebuild_now", _over(region, p1 + Vector3(22.0, 0.0, 0.0)))
		times_exact.append((Time.get_ticks_usec() - t1) / 1e6)
		smp.set("exact_heights", false)
		g.call("invalidate_cells")
	var worst_t: float = times.max()
	ok("an 11 m step builds only the cells coming into range: under 0.6 s everywhere, blades drawn", worst_t < 0.6 and blades > 1000,
		"%s s; %d blades" % [str(times), blades])
	# the step builds a few cells; the whole ring again (every cell dropped) builds many times more (cells, not seconds: the
	# bulk cells made the whole ring itself quick, 0.2-0.8 s, and a step's time is mostly its new lattice tiles)
	var ratio_all := float(cells_all.min()) / maxf(1.0, float(cells_step.max()))
	ok("  negative: the whole ring again (every cell dropped) builds over 3x as many cells", ratio_all > 3.0, "step %s cells, whole ring %s cells (%s s), %.1fx" % [str(cells_step), str(cells_all), str(times_all), ratio_all])
	var ratio := float(times_exact.min()) / maxf(worst_t, 1e-3)
	ok("  and the lattice's heights over 3x quicker than exact heights (negative: exact heights)", ratio > 3.0, "%s s, %.1fx" % [str(times_exact), ratio])
	print("lattice tiles filled: %d; workers %d" % [int(smp.get("ht_fills")), int(g.get("workers_max"))])
	_bulk_checks(smp, region)
	_trim_checks(g, region)
	return _end()


## 5. a cell the band's edge crosses draws its squares in the band only: round the eye, every ring's blades in its band are
## all drawn (as many as with whole cells) and those past it fewer than half as many (negative: whole cells, sub_cells off)
func _trim_checks(g: Node, region: RefCounted) -> void:
	var pt: Vector2 = PLACES[0]
	var p := _over(region, Vector3(pt.x + 37.0, 0.0, pt.y + 23.0))
	var trim := _band_counts(g, p, true)
	var whole := _band_counts(g, p, false)
	g.set("sub_cells", true)
	var in_same := true
	for li in 3:
		in_same = in_same and trim[li].x == whole[li].x
	var out_t: int = trim[0].y + trim[1].y + trim[2].y
	var out_w: int = whole[0].y + whole[1].y + whole[2].y
	ok("crossed cells draw their squares in the band: every blade in the band drawn, those past it under half", in_same and out_w > 0 and float(out_t) < 0.5 * float(out_w),
		"in band %s against %s; past it %d against %d" % [str(trim.map(func(v: Vector2i) -> int: return v.x)), str(whole.map(func(v: Vector2i) -> int: return v.x)), out_t, out_w])
	ok("  negative: whole cells draw blades past the band", out_w > out_t)


## per ring (near, mid, far): Vector2i(blades in the shader's band round p, blades past it), drawn with sub_cells on or off
func _band_counts(g: Node, p: Vector3, sub: bool) -> Array:
	g.set("sub_cells", sub)
	g.call("rebuild_now", p)
	var r: Array = []
	for li in 3:
		var nm: String = Grass.L_NAME[li]
		var lo: float = Grass.L_VIS0[li]
		var hi: float = Grass.L_VIS1[li]
		var v := Vector2i.ZERO
		for mmi_v: Variant in (g.call("out_mmis", nm) as Array):
			var mmi: MultiMeshInstance3D = mmi_v
			var buf: PackedFloat32Array = mmi.multimesh.buffer
			for q in range(0, mmi.multimesh.instance_count * 16, 16):
				var d := Vector2(mmi.position.x + buf[q + 3] - p.x, mmi.position.z + buf[q + 11] - p.z).length()
				if d >= lo and d <= hi:
					v.x += 1
				else:
					v.y += 1
		r.append(v)
	return r


## 4. the cells read in bulk (Grass._build_cell_fast) are the blade-at-a-time cells: the same lattice points (a blade at the
## same x, z), on the same heights (within 6 cm), as many of them (within 12%), quicker; no bulk blade stands in water
func _bulk_checks(smp: RefCounted, region: RefCounted) -> void:
	var ctx: Dictionary = Grass._make_ctx(smp)
	var ctx_x: Dictionary = ctx.duplicate()
	ctx_x["fast"] = false
	ok("the Xanadu sward's cells are read in bulk", bool(ctx.get("fast", false)))
	var n_f := 0
	var n_x := 0
	var matched := 0
	var matched_neg := 0
	var worst_dy := 0.0
	var us_f := 0
	var us_x := 0
	for pt: Vector2 in PLACES:
		for li in 5:
			var C: float = Grass.L_CELL[li]
			for k in 3:
				var cx := floori(pt.x / C) + 2 + k
				var cz := floori(pt.y / C) - 1
				var ta := Time.get_ticks_usec()
				var bx := _instances(Grass._build_cell(smp, ctx_x, li, cx, cz))
				us_x += Time.get_ticks_usec() - ta
				var tb := Time.get_ticks_usec()
				var bf := _instances(Grass._build_cell(smp, ctx, li, cx, cz))
				us_f += Time.get_ticks_usec() - tb
				var bn := _instances(Grass._build_cell(smp, ctx_x, li, cx + 1, cz))
				n_f += bf.size()
				n_x += bx.size()
				for key: Vector2i in bf.keys():
					if bx.has(key):
						matched += 1
						worst_dy = maxf(worst_dy, absf(float(bf[key]) - float(bx[key])))
					if bn.has(key):
						matched_neg += 1
	var share := float(matched) / maxf(1.0, float(mini(n_f, n_x)))
	ok("bulk cells stand their blades on the exact cells' lattice points, at their heights", share > 0.85 and worst_dy < 0.06,
		"%d bulk, %d exact, %.0f%% matched, worst dy %.3f m" % [n_f, n_x, share * 100.0, worst_dy])
	ok("  negative: against the next cell's blades nothing matches", matched_neg == 0, "%d" % matched_neg)
	var cr := float(n_f) / maxf(1.0, float(n_x))
	ok("bulk cells hold as many blades as the exact cells (within 12%)", absf(cr - 1.0) < 0.12, "%.3f" % cr)
	var speed := float(us_x) / maxf(1.0, float(us_f))
	ok("bulk cells build over 3x quicker than blade at a time", speed > 3.0, "%.1f ms against %.1f ms, %.1fx" % [us_f / 1000.0, us_x / 1000.0, speed])
	# the water: cells across a lake's shore, built in bulk; no blade stands where water_h is over the ground
	var lakes: Array = region.get("region_lakes")
	var wet := 0
	var wet_pts := 0
	var shore_blades := 0
	var tried := 0
	for L_v: Variant in lakes:
		if tried >= 3:
			break
		var b: Array = (L_v as Dictionary)["box"]
		if float(b[2]) - float(b[0]) > 900.0:
			continue
		tried += 1
		var cxm := (float(b[0]) + float(b[2])) * 0.5
		var czm := (float(b[1]) + float(b[3])) * 0.5
		for k in 6:
			var cx := floori((float(b[0]) + (cxm - float(b[0])) * float(k) / 5.0) / 16.0)
			var cz := floori(czm / 16.0)
			var cell: Dictionary = Grass._build_cell(smp, ctx, 0, cx, cz)
			var buf: PackedFloat32Array = cell.get("near", PackedFloat32Array())
			var ox := floorf(float(cx) * 16.0 / Grass.BLOCK) * Grass.BLOCK
			var oz := floorf(float(cz) * 16.0 / Grass.BLOCK) * Grass.BLOCK
			for q in range(0, buf.size(), 16):
				var x := buf[q + 3] + ox
				var z := buf[q + 11] + oz
				shore_blades += 1
				if float(smp.call("water_h", x, z)) > float(smp.call("terrain_h", x, z)) - 0.05:
					wet += 1
			for j in 16:
				for i in 16:
					var x := float(cx) * 16.0 + float(i) + 0.5
					var z := float(cz) * 16.0 + float(j) + 0.5
					if float(smp.call("water_h", x, z)) > float(smp.call("terrain_h", x, z)) - 0.05:
						wet_pts += 1
	ok("no bulk blade stands in a lake (cells across %d lakes' shores)" % tried, tried > 0 and wet == 0 and shore_blades > 0, "%d of %d blades wet" % [wet, shore_blades])
	ok("  negative: those cells hold water the rule must keep clear", wet_pts > 50, "%d wet metre points" % wet_pts)


## the eye 2 m over the ground at p's x, z (the sward draws nothing for an eye under the ground or 145 m over it)
func _over(region: RefCounted, p: Vector3) -> Vector3:
	return Vector3(p.x, float(region.call("height_at", p.x, p.z)) + 2.0, p.z)


## a cell's instances: Vector2i(x, z in cm, block frame) -> the height
func _instances(cell: Dictionary) -> Dictionary:
	var out := {}
	for o: String in cell.keys():
		var buf: PackedFloat32Array = cell[o]
		for q in range(0, buf.size(), 16):
			out[Vector2i(roundi(buf[q + 3] * 100.0), roundi(buf[q + 11] * 100.0))] = buf[q + 7]
	return out


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a little hash in [0, 1)
class KRandLite:
	static func u(i: int, salt: int) -> float:
		var h := (i * 73856093) ^ (salt * 19349663)
		h = (h ^ (h >> 13)) * 1274126177
		return float((h ^ (h >> 16)) & 0xFFFFFF) / 16777216.0
