extends SceneTree
## RIVERS AS WIDE AS THEIR WATER (krator/xa_region_ground.gd river_widths; the owner, 2026-12-15). Loads the Xanadu sphere's
## drawn world (xanadu_open.tscn) and checks:
##   1. every drawn river has a width a knot, within W_MIN..W_MAX (or its RIVER_PROFILE floor);
##   2. the channel above each knot never shrinks downstream, and each river's mouth is wider than its source;
##   3. each width follows the law (W_K x sqrt of the channel above, times the fall's factor), on nearly every knot;
##   4. a tributary's channel is counted in the river it joins;
##   5. the carved bed is as wide as the water (flat across 0.85 of the half-width where the bed is carved);
##   6. the sward keeps out of the wider water (the sampler's channel binned after the widening);
##   7. ribbons built along widening rivers carry the knots' widths (their rows not all one width);
##   8. the flora's lattice round a wide reach stands nothing in the water (negative: it does without the keep-out);
##   negative: the same checks on every width set to the drawn 6 m fail (2 and 3).
##   godot --headless --path godot --script res://tests/water/river_widths_test.gd -- --drawn
const XaRegion := preload("res://krator/xa_region_ground.gd")

var scene: Node3D
var region: RefCounted
var t0 := 0
var fails := 0
var passes := 0
var done := false
var frames_after := 0


func ok(what: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  %s  %s" % [what, detail])
	else:
		fails += 1
		print("FAIL  %s  %s" % [what, detail])


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--drawn"):
		print("river_widths_test: run with -- --drawn (the drawn world carves its rivers)")
		quit(2)
		return
	t0 = Time.get_ticks_msec()
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	if done:
		return true
	if Time.get_ticks_msec() - t0 > 600000:
		ok("the drawn world carved its rivers within 10 min", false)
		_finish()
		return true
	region = scene.get("region")
	if region == null or not bool(region.get("riv_on")):
		return false
	frames_after += 1
	if frames_after < 240:
		return false
	# the flora's library is read on a worker: its lattice is empty until it is in (check 8)
	var fl: Object = scene.get("flora")
	if fl != null and (not bool(fl.get("lib_ok")) or bool(fl.call("stale"))):
		return false
	_checks()
	_finish()
	return true


func _finish() -> void:
	done = true
	print("river_widths_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## every river with a bed: the drawn land's own (xd.river) and those of the expansions (gxse, gxw), which lie in beds since 2026-12-23
func _rivers() -> Array:
	var out: Array = []
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		if XaRegion.has_bed(str(S["id"])) and (S["pts"] as Array).size() >= 2:
			out.append(S)
	return out


## (law share, grows share) of the knots for the widths W (the negative passes 6 m everywhere)
func _law(S: Dictionary, W: PackedFloat32Array) -> Vector2:
	var U: PackedFloat32Array = S["up_km"]
	var floor_w := float((XaRegion.RIVER_PROFILE.get(str(S["id"]), {}) as Dictionary).get("w", 0.0))
	var n_ok := 0
	for k in W.size():
		var law := clampf(XaRegion.W_K * sqrt(U[k] + 0.3), XaRegion.W_MIN, XaRegion.W_MAX)
		var lo := maxf(minf(law * XaRegion.W_SLOPE_LO * 0.9, law - 1.0), XaRegion.W_MIN - 0.01)
		var hi := maxf(law * XaRegion.W_SLOPE_HI * 1.1, floor_w + 0.01)
		if W[k] >= lo and W[k] <= hi:
			n_ok += 1
	var grows := 1.0 if W[W.size() - 1] > W[0] + 0.5 else 0.0
	return Vector2(float(n_ok) / float(W.size()), grows)


func _checks() -> void:
	var R := _rivers()
	var flow: Dictionary = region.get("riv_flow")
	ok("the drawn rivers were widened", R.size() >= 15 and flow.size() == R.size(), "%d rivers, %d with a flow record" % [R.size(), flow.size()])
	# 1, 2, 3
	var bad_range: Array = []
	var shrink: Array = []
	var narrow_mouth: Array = []
	var off_law: Array = []
	var neg_fail := 0
	var w_lo := INF
	var w_hi := 0.0
	for S: Dictionary in R:
		var W: PackedFloat32Array = S.get("wq", PackedFloat32Array())
		var U: PackedFloat32Array = S.get("up_km", PackedFloat32Array())
		var n := (S["pts"] as Array).size()
		if W.size() != n or U.size() != n:
			bad_range.append("%s: %d widths for %d knots" % [S["id"], W.size(), n])
			continue
		var floor_w := float((XaRegion.RIVER_PROFILE.get(str(S["id"]), {}) as Dictionary).get("w", 0.0))
		for k in n:
			w_lo = minf(w_lo, W[k])
			w_hi = maxf(w_hi, W[k])
			if W[k] < XaRegion.W_MIN - 0.01 or W[k] > maxf(XaRegion.W_MAX, floor_w) + 0.01:
				bad_range.append("%s knot %d: %.1f m" % [S["id"], k, W[k]])
				break
		for k in range(1, n):
			if U[k] < U[k - 1] - 1e-4:
				shrink.append("%s knot %d" % [S["id"], k])
				break
		var lw := _law(S, W)
		if U[n - 1] > 1.0 and lw.y < 0.5 and floor_w <= 0.0:
			narrow_mouth.append("%s (%.1f -> %.1f m)" % [S["id"], W[0], W[n - 1]])
		if lw.x < 0.95:
			off_law.append("%s (%.0f%%)" % [S["id"], lw.x * 100.0])
		# the negative: the drawn 6 m everywhere
		var W6 := PackedFloat32Array()
		W6.resize(n)
		W6.fill(6.0)
		var l6 := _law(S, W6)
		if (U[n - 1] > 1.0 and l6.y < 0.5) or l6.x < 0.95:
			neg_fail += 1
	ok("every knot's width lies within %.0f..%.0f m (or its river's floor)" % [XaRegion.W_MIN, XaRegion.W_MAX], bad_range.is_empty(),
		"widths %.1f..%.1f m %s" % [w_lo, w_hi, str(bad_range.slice(0, 4))])
	ok("the channel above a knot never shrinks downstream", shrink.is_empty(), str(shrink.slice(0, 4)))
	ok("every river over 1 km of channel is wider at its mouth than at its source", narrow_mouth.is_empty(), str(narrow_mouth.slice(0, 4)))
	ok("each width follows the law (W_K sqrt(channel km), the fall's factor) on 95% of its knots", off_law.is_empty(), str(off_law.slice(0, 4)))
	ok("negative: the drawn 6 m everywhere fails the growth or the law", neg_fail >= R.size() / 2, "%d of %d rivers fail" % [neg_fail, R.size()])
	# 4: a tributary's channel is in the river it joins
	var joins := 0
	var lost: Array = []
	for id_v: Variant in flow.keys():
		var f: Dictionary = flow[id_v]
		var into := str(f["into"])
		if flow.has(into):
			joins += 1
			if float((flow[into] as Dictionary)["up_km"]) < float(f["up_km"]) - 0.05:
				lost.append("%s into %s" % [id_v, into])
	ok("a tributary's channel is counted in the river it joins", joins >= 3 and lost.is_empty(), "%d junctions %s" % [joins, str(lost.slice(0, 3))])
	# 5: the bed as wide as the water (where the bed is carved: not at a site, a lake, the dam)
	var carved := 0
	var flat := 0
	var worst := ""
	for S: Dictionary in R:
		var W: PackedFloat32Array = S["wq"]
		var P: Array = S["pts"]
		for k in range(2, P.size() - 2, 7):
			var p := Vector2(float(P[k][0]), float(P[k][1]))
			if not (region.call("lake_at", p.x, p.y) as Dictionary).is_empty() or not (region.call("_site_at", p.x, p.y) as Array).is_empty():
				continue
			var d := (Vector2(float(P[k + 2][0]), float(P[k + 2][1])) - Vector2(float(P[k - 2][0]), float(P[k - 2][1]))).normalized()
			var nrm := Vector2(-d.y, d.x)
			# the carve's own profile: river_h over a ground far above every bed is the beds' cones alone
			var hc: float = region.call("river_h", p.x, p.y, 1.0e6)
			if hc > 1.0e5:
				continue
			carved += 1
			var hw := W[k] * 0.5 * 0.85
			var hl: float = region.call("river_h", p.x + nrm.x * hw, p.y + nrm.y * hw, 1.0e6)
			var hr: float = region.call("river_h", p.x - nrm.x * hw, p.y - nrm.y * hw, 1.0e6)
			if maxf(hl, hr) - hc < 0.6:
				flat += 1
			elif worst == "":
				worst = "%s knot %d: %.1f m up at %.1f m out (w %.1f)" % [S["id"], k, maxf(hl, hr) - hc, hw, W[k]]
	ok("the carved bed is as wide as the water (within 0.6 m across 0.85 of the half-width) at 90% of the carved knots",
		carved > 50 and float(flat) >= 0.9 * float(carved), "%d of %d %s" % [flat, carved, worst])
	# 6: the sward keeps out
	var sampler: RefCounted = scene.get("sampler")
	if sampler != null and sampler.has_method("in_stream"):
		var tried := 0
		var kept := 0
		for S: Dictionary in R:
			var W: PackedFloat32Array = S["wq"]
			var P: Array = S["pts"]
			for k in range(2, P.size() - 2, 23):
				if W[k] < 10.0:
					continue
				var p := Vector2(float(P[k][0]), float(P[k][1]))
				var d := (Vector2(float(P[k + 2][0]), float(P[k + 2][1])) - Vector2(float(P[k - 2][0]), float(P[k - 2][1]))).normalized()
				var q := p + Vector2(-d.y, d.x) * (W[k] * 0.5 - 0.5)
				tried += 1
				if bool(sampler.call("in_stream", q.x, q.y)):
					kept += 1
		ok("the sward keeps out of the widened water (a point 0.5 m in from a wide river's edge is in its channel)", tried > 10 and kept == tried,
			"%d of %d" % [kept, tried])
	else:
		ok("the sward's sampler is there to check", false)
	# 7: ribbons built along three widening rivers (the eye's own streams may all be out of its reach) carry their knots' widths
	var ribbons := 0
	var varied := 0
	var holder := Node3D.new()
	scene.add_child(holder)
	var built := 0
	for S: Dictionary in R:
		var W: PackedFloat32Array = S["wq"]
		var P: Array = S["pts"]
		if built >= 3 or P.size() < 24 or W[P.size() - 1] - W[0] < 4.0:
			continue
		built += 1
		var line := []
		for k in P.size():
			var x := float(P[k][0])
			var z := float(P[k][1])
			line.append([x, z, float(region.call("height_at", x, z)), W[k]])
		region.call("_ribbon", holder, "t." + str(S["id"]), line, float(S["w"]), 0.24, Color(0.10, 0.20, 0.20), Color(0.02, 0.06, 0.07), S)
	for mi in (holder.find_children("*", "MeshInstance3D", true, false) as Array):
		var m: Mesh = (mi as MeshInstance3D).mesh
		if m == null or m.get_surface_count() == 0:
			continue
		var arr := m.surface_get_arrays(0)
		var C0: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0] if arr[Mesh.ARRAY_CUSTOM0] != null else PackedFloat32Array()
		if C0.size() < 64:
			continue
		ribbons += 1
		# a row's bank distance peaks mid-channel at half its width: the peaks (where it turns down) are the rows' half-widths
		var bmin := INF
		var bmax := 0.0
		var prev := -INF
		var rising := true
		for v in C0.size() / 4:
			var bd := C0[v * 4 + 3]
			if bd < prev - 0.001 and rising:
				bmin = minf(bmin, prev)
				bmax = maxf(bmax, prev)
				rising = false
			elif bd > prev + 0.001:
				rising = true
			prev = bd
		if bmin != INF and bmax * 2.0 - bmin * 2.0 > 1.0:
			varied += 1
	holder.queue_free()
	ok("the ribbons built along widening rivers carry their knots' widths (some rows narrower than others)", ribbons >= 3 and varied == ribbons,
		"%d of %d ribbons with rows of different widths" % [varied, ribbons])
	# 8: the flora keeps out of the widened water (its lattice reads the wet field's 32 m grid, which knows no widths)
	var fl: Object = scene.get("flora")
	if fl != null and fl.has_method("_drop_in_river"):
		var at := 0
		var raw_in := 0
		var kept_in := 0
		var kept_n := 0
		var dropped := 0
		for S: Dictionary in R:
			var W: PackedFloat32Array = S["wq"]
			var P: Array = S["pts"]
			var k := int(P.size() * 0.6)
			if at >= 3 or P.size() < 24 or W[k] < 12.0:
				continue
			at += 1
			var Rl: Dictionary = fl.call("_compute_staged_lattice", Vector2(float(P[k][0]), float(P[k][1])))
			var pools: Dictionary = Rl["pools"]
			raw_in += _count_flora(pools, true)
			dropped += int(fl.call("_drop_in_river", pools))
			kept_in += _count_flora(pools, true)
			kept_n += _count_flora(pools, false)
		ok("the flora keeps out of the widened water (none of the lattice round three wide reaches stands in it)",
			at >= 3 and kept_in == 0 and kept_n > 1000, "%d reaches: %d dropped, %d in the water after, %d plants kept" % [at, dropped, kept_in, kept_n])
		ok("  negative: without the keep-out the lattice stands plants in the water", raw_in > 0, "%d" % raw_in)
	else:
		ok("the flora is there to check", false)
	var tops: Array = []
	for id_v: Variant in flow.keys():
		tops.append([float((flow[id_v] as Dictionary)["up_km"]), str(id_v), (flow[id_v] as Dictionary)["w"], str((flow[id_v] as Dictionary)["into"])])
	tops.sort()
	tops.reverse()
	for t: Array in tops.slice(0, 8):
		print("   %s: %.1f km of channel at its mouth, %s m source to mouth, into %s" % [t[1], t[0], str(t[2]), t[3]])


## the lattice's instances (lotus pads aside: they float on the lakes), only those standing in a river's water when `wet`
func _count_flora(pools: Dictionary, wet: bool) -> int:
	var n := 0
	for pkey: String in pools.keys():
		if pkey.contains("lotus") or pkey.contains("oppad"):
			continue
		var buf: PackedFloat32Array = pools[pkey]
		for k in int(buf.size() / 12):
			if not wet or bool(region.call("in_river", buf[k * 12 + 3], buf[k * 12 + 11], 0.0)):
				n += 1
	return n
