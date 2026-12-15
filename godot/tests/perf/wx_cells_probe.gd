extends SceneTree
## THE WEATHER CELLS' COST (krator/atmos_cells.gd, as Greater Xanadu runs them: xanadu_open.gd _setup_life's preset, seed and
## axes). For a run of clock times: the eye's sample (weather_at) on this thread without the memo and with it (the host's
## way: one memo kept from frame to frame), the coverage map (cover_map) as it was (_cover_ref) and as it is, and that neither
## change moves a number (each sample and map compared exactly; any difference fails the run). Headless:
##   godot --headless --path godot --script res://tests/perf/wx_cells_probe.gd
const Cells := preload("res://krator/atmos_cells.gd")
const WX_AXES := {"warmth": 0.62, "aridity": 0.28, "pressure": 1.7}


func _initialize() -> void:
	var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atmos/wxcells.json"))
	var C: RefCounted = Cells.new(D["preset"], D.get("wind_base", [0.8, 0.35]))
	var S: Dictionary = C.system({"seed": 841 * 10000 + 1507, "climate": {"cold": false}, "axes": WX_AXES})
	var M: Dictionary = (D["preset"] as Dictionary)["map"]
	var n := int(M["n"])
	var span := float(M["span"])
	var memo := {}
	var map_memo := {}
	var diffs := 0
	var samples := 0
	var sum_a := 0.0
	var sum_b := 0.0
	print("t s | eye, no memo ms | eye, memo ms | map as it was ms | map now ms")
	for t in range(0, 6000, 250):
		var tt := float(t)
		# a 160 m/s flight's frames: 30 samples 2.7 m and 1/60 s apart
		var x0 := 2900.0 + t * 1.7
		var z0 := 780.0 - t * 0.9
		var A: Array = []
		var u0 := Time.get_ticks_usec()
		for k in 30:
			A.append(C.call("weather_at", x0 + k * 2.7, z0, tt + k / 60.0, S))
		var ea := (Time.get_ticks_usec() - u0) / 30000.0
		var B: Array = []
		u0 = Time.get_ticks_usec()
		for k in 30:
			B.append(C.call("weather_at", x0 + k * 2.7, z0, tt + k / 60.0, S, memo))
		var eb := (Time.get_ticks_usec() - u0) / 30000.0
		for k in 30:
			samples += 1
			if not _same(A[k], B[k]):
				diffs += 1
				if diffs < 4:
					print("DIFF at t %d sample %d: %s | %s" % [t, k, str(A[k]), str(B[k])])
		# and the cells themselves, wide (the map's reach), each field as cell() gives it
		var ca: Array = C.call("cells", S, x0, z0, tt, span * 0.7072)
		var cb: Array = C.call("cells", S, x0, z0, tt, span * 0.7072, memo)
		samples += 1
		var cells_same := ca.size() == cb.size()
		for k in mini(ca.size(), cb.size()):
			cells_same = cells_same and _same(ca[k], cb[k])
		if not cells_same:
			diffs += 1
			print("DIFF in the cells at t %d (%d against %d)" % [t, ca.size(), cb.size()])
		u0 = Time.get_ticks_usec()
		var ma: PackedFloat64Array = _cover_ref(C, S, tt, x0, z0, n, span)
		var mpa := (Time.get_ticks_usec() - u0) / 1000.0
		u0 = Time.get_ticks_usec()
		var mb: PackedFloat64Array = C.call("cover_map", S, tt, x0, z0, n, span, map_memo)
		var mpb := (Time.get_ticks_usec() - u0) / 1000.0
		samples += 1
		if ma != mb:
			diffs += 1
			print("DIFF in the map at t %d" % t)
		sum_a += ea
		sum_b += eb
		print("%5d | %7.2f | %7.3f | %8.1f | %8.1f" % [t, ea, eb, mpa, mpb])
	print("wx_cells_probe: eye mean %.2f ms without the memo, %.3f ms with; %d of %d samples and maps differ" % [sum_a / 24.0, sum_b / 24.0, diffs, samples])
	quit(1 if diffs > 0 else 0)


## cover_map as it was before its loops went onto locals (2026-12-14), the reference the new one must equal bit for bit
static func _cover_ref(C: RefCounted, S: Dictionary, t: float, cx: float, cz: float, n: int, sp: float) -> PackedFloat64Array:
	var P: Dictionary = C.get("P")
	var N := n * n
	var out := PackedFloat64Array()
	out.resize(N * 4)
	var q := PackedFloat64Array()
	q.resize(N * 6)
	q.fill(1.0)
	var cov := PackedFloat64Array()
	cov.resize(N)
	cov.fill(1.0)
	var dk := PackedFloat64Array()
	dk.resize(N)
	dk.fill(1.0)
	var px := sp / n
	for c: Dictionary in C.call("cells", S, cx, cz, t, sp * 0.7072):
		var e: float = c["r"] * c["el"]
		var i0 := maxi(0, floori((c["x"] - e - cx) / px + n / 2.0))
		var i1 := mini(n - 1, floori((c["x"] + e - cx) / px + n / 2.0))
		var j0 := maxi(0, floori((c["z"] - e - cz) / px + n / 2.0))
		var j1 := mini(n - 1, floori((c["z"] + e - cz) / px + n / 2.0))
		var kk: Dictionary = P["kinds"][c["kind"]]
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var v: float = C.call("cell_at", S, c, cx + ((i + 0.5) / n - 0.5) * sp, cz + ((j + 0.5) / n - 0.5) * sp)
				if v <= 0.0:
					continue
				var p := j * n + i
				q[p * 6 + c["ki"]] = q[p * 6 + c["ki"]] * (1.0 - v)
				cov[p] = cov[p] * (1.0 - v * float(kk["cover"]))
				dk[p] = dk[p] * (1.0 - v * float(kk["dark"]))
	for p in N:
		var ch := {}
		for i in 6:
			ch[Cells.KINDS[i]] = 1.0 - q[p * 6 + i]
		out[p * 4] = 1.0 - cov[p]
		out[p * 4 + 1] = 1.0 - dk[p]
		out[p * 4 + 2] = maxf(C.call("_field", ch, "rain"), maxf(C.call("_field", ch, "snow"), C.call("_field", ch, "ash")))
		out[p * 4 + 3] = C.call("_field", ch, "fog")
	return out

## every key's value equal exactly (floats compared as numbers, not as printed)
static func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k: Variant in a.keys():
		if not b.has(k) or typeof(a[k]) != typeof(b[k]) or a[k] != b[k]:
			return false
	return true