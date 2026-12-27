## THE ROAD GRADE (2026-12-17): the ground levelled under a town's main ways, through the region ground's cut hook
## (krator/eh_region_ground.gd _carve_h, which every height the ground gives passes through: its chunks, its collision,
## height_at, so the buildings and the strips draped on it follow). Across each way the ground takes the level of the way's
## line; along it the line's own ground, smoothed over SMOOTH_M so a bump in the bake does not ride up the road; past the
## carriageway it eases back into the ground over `shoulder` m. Pure data, read on the chunk workers: nothing in a record
## changes once it is set.
##   var R := KRoadGrade.build(ways_scene, Callable(region, "height_at"), {skip = Callable(region, "river_in_bed")})
##   region.set_road_grade(R)
## The idea is godot-road-generator's Terrain3D connector, which flattens the terrain under its roads (MIT, (c) 2024 Moo-Ack!
## Productions; THIRD_PARTY_NOTICES.md). No code of it is here.
class_name KRoadGrade
extends RefCounted

const STEP_M := 4.0          # the line's stations
const SMOOTH_M := 12.0       # the level along the line averaged over this either side
const BIN := 32.0            # the lookup's bins (m)
const KEEP_EASE := 1.5       # m past a kept footprint over which the grade comes back in


## the record: {segs: [{a, b, ha, hb, hw}], bins: {Vector2i: [seg]}, box: Rect2, shoulder}. `ways` in the ground's frame
## ([{pts, w, cls}]); opts: classes (default avenue and main), shoulder (m, default 3), skip (Callable(x, z) -> bool: a station
## not to level, as a river's bed under a bridge; the way's grade is left alone within SMOOTH_M of one), floor (no station
## under this height is levelled: the lake's edge), keep ([{c, ax, az}]: footprints the grade leaves alone, a centre and
## two half-axes, as the buildings' lots: what stands there keeps the ground it was placed on; the grade eases back in over
## KEEP_EASE m round each)
static func build(ways: Array, height: Callable, opts: Dictionary = {}) -> Dictionary:
	var classes: Array = opts.get("classes", ["avenue", "main"])
	var shoulder := float(opts.get("shoulder", 3.0))
	var skip: Callable = opts.get("skip", Callable())
	var floor_h := float(opts.get("floor", -INF))
	var segs: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		if not classes.has(str(w.get("cls", ""))):
			continue
		var hw := float(w.get("w", 5.0)) * 0.5
		var pl := PackedVector2Array()
		for p_v: Variant in (w.get("pts", []) as Array):
			pl.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
		if pl.size() < 2:
			continue
		# the stations, every STEP_M along the line
		var st := PackedVector2Array([pl[0]])
		for k in range(1, pl.size()):
			var L := pl[k - 1].distance_to(pl[k])
			var n := maxi(1, int(ceil(L / STEP_M)))
			for q in range(1, n + 1):
				st.append(pl[k - 1].lerp(pl[k], float(q) / n))
		var h := PackedFloat32Array()
		var bad := PackedByteArray()
		h.resize(st.size())
		bad.resize(st.size())
		for i in st.size():
			h[i] = float(height.call(st[i].x, st[i].y))
			bad[i] = 1 if (h[i] < floor_h or (skip.is_valid() and bool(skip.call(st[i].x, st[i].y)))) else 0
		var r := int(ceil(SMOOTH_M / STEP_M))
		var hs := PackedFloat32Array()
		hs.resize(st.size())
		var near_bad := PackedByteArray()
		near_bad.resize(st.size())
		for i in st.size():
			var acc := 0.0
			var n2 := 0
			# the window stays centred, narrowing towards the line's ends: an end station keeps its own ground, so two ways
			# meeting there take one level (a one-sided window on a 30 % climb sat ~1.8 m off and left a step at the junction)
			var ri := mini(r, mini(i, st.size() - 1 - i))
			for j in range(i - ri, i + ri + 1):
				acc += h[j]
				n2 += 1
			hs[i] = acc / float(n2)
			for j in range(maxi(0, i - r), mini(st.size(), i + r + 1)):
				if bad[j]:
					near_bad[i] = 1
					break
		for i in range(1, st.size()):
			if near_bad[i - 1] or near_bad[i]:
				continue
			var a := st[i - 1]
			var b := st[i]
			segs.append({"a": a, "b": b, "ha": hs[i - 1], "hb": hs[i], "hw": hw})
	return record(segs, shoulder, opts.get("keep", []))


## the record of `segs` ([{a, b, ha, hb, hw}], one with `ka` and `kb` laid only so far at its ends, 0..1: krator/trail_bench.gd), looked up by bins; keep: as build()'s
static func record(segs: Array, shoulder: float, keep: Array = []) -> Dictionary:
	var box := Rect2()
	var bins := {}
	for s in segs.size():
		var S: Dictionary = segs[s]
		var sb := Rect2(S["a"] as Vector2, Vector2.ZERO).expand(S["b"] as Vector2).grow(float(S["hw"]) + shoulder)
		box = sb if s == 0 else box.merge(sb)
		for bj in range(floori(sb.position.y / BIN), floori(sb.end.y / BIN) + 1):
			for bi in range(floori(sb.position.x / BIN), floori(sb.end.x / BIN) + 1):
				(bins.get_or_add(Vector2i(bi, bj), []) as Array).append(s)
	var keeps: Array = []
	var kbins := {}
	for k_v: Variant in keep:
		var K: Dictionary = k_v
		var c: Vector2 = K["c"]
		var ax: Vector2 = K["ax"]
		var az: Vector2 = K["az"]
		var ext := Vector2(absf(ax.x) + absf(az.x), absf(ax.y) + absf(az.y)) + Vector2.ONE * KEEP_EASE
		var kb := Rect2(c - ext, ext * 2.0)
		if not kb.intersects(box):
			continue
		var ki := keeps.size()
		var by := false      # (whether the grade runs near it at all)
		for bj in range(floori(kb.position.y / BIN), floori(kb.end.y / BIN) + 1):
			for bi in range(floori(kb.position.x / BIN), floori(kb.end.x / BIN) + 1):
				if bins.has(Vector2i(bi, bj)):
					(kbins.get_or_add(Vector2i(bi, bj), []) as Array).append(ki)
					by = true
		if by:
			keeps.append({"c": c, "ux": ax.normalized(), "uz": az.normalized(), "hx": ax.length(), "hz": az.length()})
	return {"segs": segs, "bins": bins, "box": box, "shoulder": shoulder, "keeps": keeps, "kbins": kbins}


## the ground at (x, z) with the grade laid in, given its height h there
static func apply(R: Dictionary, x: float, z: float, h: float) -> float:
	var e := eval(R, x, z, h)
	return lerpf(h, e.y, e.x) if e.x > 0.0 else h


## (how much of the grade is laid at x, z (0..1), the grade's level there)
static func eval(R: Dictionary, x: float, z: float, h: float) -> Vector2:
	if R.is_empty() or not (R["box"] as Rect2).has_point(Vector2(x, z)):
		return Vector2(0.0, h)
	var bi := Vector2i(floori(x / BIN), floori(z / BIN))
	var bl: Variant = (R["bins"] as Dictionary).get(bi)
	if bl == null:
		return Vector2(0.0, h)
	var p := Vector2(x, z)
	var sh := float(R["shoulder"])
	var best_k := 0.0
	var best_y := h
	var best_d := INF
	var best_e := 1.0
	var segs: Array = R["segs"]
	for s_v: Variant in (bl as Array):
		var S: Dictionary = segs[int(s_v)]
		var a: Vector2 = S["a"]
		var b: Vector2 = S["b"]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		var hw := float(S["hw"])
		# the nearest segment sets the level (a neighbour's end stands within the width too: on the line it would take that
		# station's height)
		if d >= hw + sh or d >= best_d:
			continue
		var k := 1.0 - smoothstep(hw, hw + sh, d)
		if k > 0.0:
			best_d = d
			best_k = k
			best_y = lerpf(float(S["ha"]), float(S["hb"]), t)
			best_e = lerpf(S["ka"], S["kb"], t) if S.has("ka") else 1.0
	best_k *= best_e
	if best_k > 0.0:
		var kl: Variant = (R.get("kbins", {}) as Dictionary).get(bi)
		if kl != null:
			var keeps: Array = R["keeps"]
			for ki_v: Variant in (kl as Array):
				var K: Dictionary = keeps[int(ki_v)]
				var q := p - (K["c"] as Vector2)
				var du := maxf(0.0, absf(q.dot(K["ux"] as Vector2)) - float(K["hx"]))
				var dv := maxf(0.0, absf(q.dot(K["uz"] as Vector2)) - float(K["hz"]))
				best_k *= smoothstep(0.0, KEEP_EASE, Vector2(du, dv).length())
				if best_k <= 0.0:
					break
	return Vector2(best_k, best_y)


## whether a box meets the grade (a chunk it misses skips the per-vertex call)
static func hits(R: Dictionary, x0: float, z0: float, x1: float, z1: float) -> bool:
	if R.is_empty():
		return false
	var bx: Rect2 = R["box"]
	if not (x1 > bx.position.x and x0 < bx.end.x and z1 > bx.position.y and z0 < bx.end.y):
		return false
	var bins: Dictionary = R["bins"]
	# (only as far as the grade reaches: a far ring's chunk is 64 km across)
	for bj in range(floori(maxf(z0, bx.position.y) / BIN), floori(minf(z1, bx.end.y) / BIN) + 1):
		for bi in range(floori(maxf(x0, bx.position.x) / BIN), floori(minf(x1, bx.end.x) / BIN) + 1):
			if bins.has(Vector2i(bi, bj)):
				return true
	return false
