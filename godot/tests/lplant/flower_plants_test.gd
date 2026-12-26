extends SceneTree
## THE WILDFLOWERS AS PLANTS (krator/wildflowers, 2026-12-25), what can be told without drawing them:
##   godot --headless --path godot --script res://tests/lplant/flower_plants_test.gd
const WF := preload("res://krator/wildflowers/wildflowers.gd")
const Plants := preload("res://krator/wildflowers/flower_plants.gd")

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_meshes()
	_rims()
	_slope()
	_sheet()
	_round()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _layer(opts := {}, r := 60.0, h := Callable()) -> Node3D:
	var w: Node3D = WF.new()
	w.call("setup", 7, Vector2.ZERO, r, h if h.is_valid() else func(_x: float, _z: float) -> float: return 0.0)
	w.call("configure", {"layout": "clusters", "coverage": 0.14, "cluster_m": 44.0, "scatter_k": 0.28}.merged(opts, true))
	return w


func _meshes() -> void:
	var bad := PackedStringArray()
	var said := PackedStringArray()
	for form in 4:
		for full: bool in [true, false]:
			var m: ArrayMesh = Plants.near(form) if full else Plants.card(form)
			var A := m.surface_get_arrays(0)
			var C: PackedColorArray = A[Mesh.ARRAY_COLOR]
			var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
			var tris := C.size() / 3
			said.append("%s%d %d" % ["near" if full else "card", form, tris])
			if tris > (3200 if full else 60):
				bad.append("form %d has %d triangles" % [form, tris])
			for i in C.size():
				var part := C[i].r * 4.0
				if absf(part - roundf(part)) > 0.02 or C[i].b * 8.0 > Plants.STEMS + 1.0 or absf(N[i].length() - 1.0) > 0.02:
					bad.append("form %d vertex %d: part %.2f, number %.2f, normal %.2f" % [form, i, part, C[i].b * 8.0, N[i].length()])
					break
	ok("a plant's meshes: every vertex says its part and its stem, and there are few enough of them", bad.is_empty(), ", ".join(bad) if not bad.is_empty() else ", ".join(said) + " triangles")


## how many metres a drift takes to thin out: the mean of many rims, laid one on another where the carpets' field crosses its threshold, from nine
## tenths of its heart's thickness to one
func _rims() -> void:
	var w := _layer()
	var F: Object = w.call("_fields")
	var sum := [PackedFloat32Array(), PackedFloat32Array()]
	for q: PackedFloat32Array in sum:
		q.resize(121)
	var many := 0
	for a in 90:
		var d := Vector2.from_angle(a * 2.4)
		var o := Vector2(a * 37.0, a * -53.0)
		var was := -1.0
		for s in 1200:
			var p := o + d * s * 0.25
			var nb: float = (F.big as FastNoiseLite).get_noise_2d(p.x, p.y) - F.thr
			if was > 0.0 and nb <= 0.0:
				many += 1
				for k in 121:
					var q := p + d * (k - 60) * 0.25
					sum[0][k] += (w.call("_thick", F, q.x, q.y, false) as Vector3).x
					sum[1][k] += smoothstep(F.thr, F.thr + 0.07, (F.big as FastNoiseLite).get_noise_2d(q.x, q.y))      # (as they were laid before)
			was = nb
	var wide := []
	for q: PackedFloat32Array in sum:
		var top := 0.0
		for k in 40:
			top = maxf(top, q[k])
		var low := q[120]
		for k in range(60, 121):
			low = minf(low, q[k])
		var from := -1
		var to := -1
		for k in 121:
			if q[k] > low + 0.9 * (top - low):
				from = k
			elif to < 0 and from >= 0 and q[k] < low + 0.1 * (top - low):
				to = k
		wide.append((to - from) * 0.25)
	ok("a drift thins out over several metres", many > 40 and float(wide[0]) >= 4.0, "%.1f m, the mean of %d rims" % [wide[0], many])
	ok("  negative: before, over a step", float(wide[1]) < 0.4 * float(wide[0]), "%.1f m" % wide[1])
	w.free()


## up a slope that grows steeper they grow fewer by and by, where they stopped at a line
func _slope() -> void:
	var hill := func(x: float, _z: float) -> float: return maxf(x + 60.0, 0.0) * maxf(x + 60.0, 0.0) * 0.0022       # (its slope: 0 at -60 m, 0.53 at 60)
	var by := {}
	for soft: bool in [true, false]:
		var many := PackedFloat32Array()
		many.resize(30)
		for seed_ in 6:
			var w := _layer({"seed": 7 + seed_ * 31, "coverage": 0.9} , 60.0, hill)
			if soft:
				w.set("grow_fn", func(_x: float, _z: float, _y: float, steep: float) -> float: return 1.0 - smoothstep(0.20, 0.44, steep))
			else:
				w.set("water_fn", func(x: float, _z: float) -> bool: return 0.0044 * (x + 60.0) > 0.38)
			var R: Dictionary = w.call("_compute", Vector2.ZERO, false)
			for k: String in ["heads", "spikes"]:
				var b: PackedFloat32Array = R[k]
				for i in range(0, b.size(), 16):
					if absf(b[i + 11]) < 25.0 and absf(b[i + 3]) < 54.0:
						many[clampi(int((b[i + 3] + 60.0) / 4.0), 0, 29)] += 1.0
			w.free()
		var top := 0.0
		for i in range(2, 14):
			top += many[i] / 12.0
		var step := 0.0
		for i in range(3, 28):
			step = maxf(step, (many[i - 1] - many[i]) / maxf(top, 1.0))
		by[soft] = step
	ok("up a steepening slope they thin out", by[true] < 0.34, "at most %.0f%% of them gone from one 4 m strip to the next" % (by[true] * 100.0))
	ok("  negative: with a limit alone they end at a line", by[false] > 0.6, "%.0f%%" % (by[false] * 100.0))


## the far sheet lies where the plants stand
func _sheet() -> void:
	var w := _layer({"far_r": 400.0})
	var R: Dictionary = w.call("_compute", Vector2.ZERO)
	var S: Dictionary = R["sheet"]
	var stand := {}
	for k: String in ["heads", "spikes"]:
		var b: PackedFloat32Array = R[k]
		for i in range(0, b.size(), 16):
			var c := Vector2i(roundi(b[i + 3] / 3.0), roundi(b[i + 11] / 3.0))
			stand[c] = float(stand.get(c, 0.0)) + 1.0
	var lies := {}
	var V: PackedVector3Array = S["verts"]
	for i in V.size():
		lies[Vector2i(roundi(V[i].x / 3.0), roundi(V[i].z / 3.0))] = (S["cols"] as PackedColorArray)[i].a
	var like := func(turn: bool) -> float:
		var n := 0.0
		var sx := 0.0
		var sy := 0.0
		var xx := 0.0
		var yy := 0.0
		var xy := 0.0
		for j in range(-18, 19):
			for i in range(-18, 19):
				if i * i + j * j > 330:
					continue
				var x := float(stand.get(Vector2i(i, j), 0.0))
				var y := float(lies.get(Vector2i(-j, i) if turn else Vector2i(i, j), 0.0))
				n += 1.0
				sx += x
				sy += y
				xx += x * x
				yy += y * y
				xy += x * y
		return (n * xy - sx * sy) / sqrt(maxf((n * xx - sx * sx) * (n * yy - sy * sy), 1.0e-9))
	ok("the far drifts lie where the plants stand", like.call(false) > 0.6, "their likeness %.2f; %d points, %d ms" % [like.call(false), V.size(), R["stats"]["far_ms"]])
	ok("  negative: turned by a quarter they do not", like.call(true) < 0.35, "%.2f" % like.call(true))
	var idx: PackedInt32Array = S["idx"]
	var worst := 0.0
	var seen := {}
	var twice := 0
	for i in range(0, idx.size(), 3):
		var a := V[idx[i]]
		var b2 := V[idx[i + 1]]
		var c2 := V[idx[i + 2]]
		worst = maxf(worst, maxf(a.distance_to(b2), maxf(b2.distance_to(c2), c2.distance_to(a))))
		var mid := (a + b2 + c2) / 3.0
		var key := Vector2i(roundi(mid.x * 2.0), roundi(mid.z * 2.0))
		twice += int(seen.has(key))
		seen[key] = true
	ok("  one sheet: no triangle wider than a cell, none laid twice", worst < 13.0 and twice == 0, "%d triangles, the longest side %.1f m, %d twice" % [idx.size() / 3, worst, twice])
	var none := _layer()
	ok("  negative: no sheet unless far_r is set", (none.call("_compute", Vector2.ZERO)["sheet"] as Dictionary).is_empty())
	none.free()
	w.free()


## those drawn in the round are all that stand within ROUND of the eye, whichever way it came
func _round() -> void:
	var w := _layer()
	root.add_child(w)
	var R: Dictionary = w.call("_compute", Vector2.ZERO)
	w.call("_apply", R)
	var pts: PackedVector2Array = w.get("cluster_points")
	var e := pts[0] if not pts.is_empty() else Vector2(5.0, 9.0)
	w.call("_lay_near", e)
	var want := 0
	for k: String in ["heads", "spikes"]:
		var b: PackedFloat32Array = R[k]
		for i in range(0, b.size(), 16):
			want += int(Vector2(b[i + 3], b[i + 11]).distance_to(e) < WF.ROUND * 1.08)
	var got := 0
	var shade := 0
	for m: MultiMeshInstance3D in w.get("_rounds"):
		got += m.multimesh.instance_count if m != null and m.visible else 0
	for m: MultiMeshInstance3D in w.get("_shades"):
		shade += m.multimesh.instance_count if m != null and m.visible else 0
	var all := 0
	for m: MultiMeshInstance3D in w.get("_cards"):
		all += m.multimesh.instance_count if m != null and m.visible else 0
	var n := int(R["stats"]["heads"]) + int(R["stats"]["spikes"])
	ok("round the eye they are drawn in the round, every one of them", want > 40 and got >= want and got < 6 * want and shade == got, "%d stand within the round's reach, %d drawn, %d shadows" % [want, got, shade])
	ok("  and the whole ring as cards", all == n, "%d of %d" % [all, n])
	w.queue_free()
