extends SceneTree
## THE TRAILS AS WORN GROUND (krator/land_ways.gd; openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md, T6), on Greater Xanadu's drawn land:
##   godot --headless --path godot --script res://tests/xanadu_ways_test.gd -- --soils
## where they run, how near a place is to one, what a chunk and the near ground are told of them, and that all of these agree. Nothing is drawn:
## the trails as they look are for tests/xanadu_terrain_look.gd

const XaRegion := preload("res://krator/xa_region_ground.gd")
const LandWays := preload("res://krator/land_ways.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const NearGround := preload("res://krator/near_ground.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")

var fails := 0
var passes := 0
var rng := RandomNumberGenerator.new()


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	rng.seed = 20261225
	_lines()
	_decks()
	_shader()
	_land()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# the metres from a place to a line, and which hand it is on, worked out the plain way: over every piece of it
func _plain(L: PackedVector2Array, p: Vector2) -> Vector2:
	var best := INF
	var side := 0.0
	for i in L.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, L[i], L[i + 1])
		var e := L[i + 1] - L[i]
		var s := (p - L[i]).cross(e) / e.length()
		var d := p.distance_to(q)
		if d < best - 1.0e-4 or (d < best + 1.0e-4 and absf(s) > absf(side)):
			best = minf(best, d)
			side = s
	return Vector2(best, signf(side) if side != 0.0 else 1.0)


func _bends(n := 60, step := 5.0) -> PackedVector2Array:
	var p := PackedVector2Array([Vector2(20.0, 30.0)])
	var way := 0.3
	for i in n:
		way += rng.randf_range(-0.5, 0.5)
		p.append(p[-1] + Vector2.from_angle(way) * step)
	return p


func _lines() -> void:
	var w: RefCounted = LandWays.new()
	var raw := _bends()
	w.call("add", raw, [], 0.0)
	var L: PackedVector2Array = (w.get("lines") as Array)[0]
	var off := 0.0
	var turn := 0.0
	for i in L.size():
		off = maxf(off, _plain(raw, L[i]).x)
	var len_ := 0.0
	for i in range(1, L.size()):
		len_ = maxf(len_, L[i].distance_to(L[i - 1]))
	for i in range(1, L.size() - 1):
		turn = maxf(turn, absf((L[i] - L[i - 1]).angle_to(L[i + 1] - L[i])))
	var raw_turn := 0.0
	for i in range(1, raw.size() - 1):
		raw_turn = maxf(raw_turn, absf((raw[i] - raw[i - 1]).angle_to(raw[i + 1] - raw[i])))
	ok("a way is its trail's line with the corners rounded: no further off than half a step's corner, both ends where they were",
		off < 0.6 and L[0].is_equal_approx(raw[0]) and L[-1].is_equal_approx(raw[-1]) and turn < 0.7 * raw_turn and len_ <= 25.0,
		"%.2f m off at most, corners of %.0f degrees at most for %.0f, the longest piece %.0f m" % [off, rad_to_deg(turn), rad_to_deg(raw_turn), len_])
	var worst := 0.0
	var hands := 0
	var asked := 0
	for k in 3000:
		var p := L[rng.randi() % L.size()] + Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 15.0
		var a: float = w.call("near", p.x, p.y, 16.0)
		var b := _plain(L, p)
		if b.x < 15.9:
			asked += 1
			worst = maxf(worst, absf(absf(a) - b.x))
			hands += int(b.x > 0.01 and signf(a) != b.y)
	ok("the metres to it, and the hand, are what every piece asked one by one says", worst < 0.002 and hands == 0 and asked > 2500, "%.4f m at most, the other hand %d times of %d" % [worst, hands, asked])
	var G: PackedFloat32Array = w.call("grid", 41, 3.0, 0.0, -40.0, 12.0)
	worst = 0.0
	for j in 41:
		for i in 41:
			worst = maxf(worst, absf(G[j * 41 + i] - float(w.call("near", i * 3.0, -40.0 + j * 3.0, 12.0))))
	ok("a grid of places is told the same as each by itself", worst < 0.002, "%.4f m at most" % worst)
	var U := PackedVector2Array()
	U.resize(25)
	U.fill(Vector2(0.5, 0.0))
	var far: PackedVector2Array = w.call("mark", U.duplicate(), 5, 4.0, 9000.0, 9000.0)
	var nigh: PackedVector2Array = w.call("mark", U.duplicate(), 5, 4.0, L[4].x - 8.0, L[4].y - 8.0)
	var got := true
	for a in 25:
		var q := Vector2(L[4].x - 8.0 + (a % 5) * 4.0, L[4].y - 8.0 + (a / 5) * 4.0)
		got = got and nigh[a].x == 0.5 and absf(nigh[a].y - LandWays.ZERO - float(w.call("near", q.x, q.y, LandWays.FAR_CELLS * 4.0))) < 0.002
	ok("a chunk far from every way is not touched, and one by a way has the metres to it", far == U and got)
	# a way that strays, and one that must not: where a deck carries it over a river it keeps to its line
	var straight := PackedVector2Array()
	for i in 200:
		straight.append(Vector2(i * 5.0, 0.0))
	var s: RefCounted = LandWays.new()
	s.call("add", straight, [{"pts": [[500.0, -40.0, 0.0], [500.0, -10.0, 0.0], [500.0, 10.0, 0.0], [500.0, 40.0, 0.0]]}])
	var by := 0.0
	var most := 0.0
	for q: Vector2 in (s.get("lines") as Array)[0]:
		most = maxf(most, absf(q.y))
		if absf(q.x - 500.0) < 20.0:
			by = maxf(by, absf(q.y))
	# (in long bends since 2026-12-26: well inside the 12 m its bench reaches to either hand)
	var bends := 0.0
	var S: PackedVector2Array = (s.get("lines") as Array)[0]
	for i in S.size():
		for j in range(i + 1, S.size()):
			if S[j].x - S[i].x > 60.0:
				for q: Vector2 in S.slice(i, j):
					bends = maxf(bends, absf(q.y - lerpf(S[i].y, S[j].y, (q.x - S[i].x) / (S[j].x - S[i].x))))
				break
	ok("a way strays from its trail's line as feet do, and not by a river", most > 1.5 and most < 5.5 and by < 0.06, "%.2f m at most, %.2f by the river" % [most, by])
	ok("and it winds: somewhere in 60 m it leaves the straight by its own width", bends > 1.1, "%.2f m" % bends)
	# beside a river it winds as it would without one (until 2026-12-26 it was held straight wherever a river ran within 44 m)
	var free_: RefCounted = LandWays.new()
	free_.call("add", straight)
	var beside: RefCounted = LandWays.new()
	beside.call("add", straight, [{"pts": [[-100.0, 30.0, 0.0], [1100.0, 30.0, 0.0]]}])
	var crossed: PackedVector2Array = (s.get("lines") as Array)[0]
	ok("a trail beside a river winds as it would without one", (beside.get("lines") as Array)[0] == (free_.get("lines") as Array)[0] and (free_.get("lines") as Array)[0] != crossed)
	# a deck's points come onto the tread
	var off_ := 0.0
	var moved := 0.0
	for i in range(4, 190, 7):
		var q: Vector2 = beside.call("on", straight[i].x, straight[i].y)
		off_ = maxf(off_, absf(float(beside.call("near", q.x, q.y))))
		moved = maxf(moved, q.distance_to(straight[i]))
	ok("a deck's points come onto the tread, and a place far from any way stays", off_ < 0.002 and moved > 1.0 and beside.call("on", 500.0, 40.0) == Vector2(500.0, 40.0), "%.4f m off it, moved by %.2f at most" % [off_, moved])
	var narrow: RefCounted = LandWays.new()
	narrow.call("add", straight, [], 0.4)
	most = 0.0
	for q: Vector2 in (narrow.get("lines") as Array)[0]:
		most = maxf(most, absf(q.y))
	ok("one on a narrow bench keeps to it", most > 0.1 and most < 0.7, "%.2f m at most" % most)


func _decks() -> void:
	var w: RefCounted = LandWays.new()
	var L := PackedVector2Array()
	for i in 40:
		L.append(Vector2(i * 5.0, sin(i * 0.4) * 3.0))
	w.call("add", L, [], 0.0)
	var a := Vector2(80.0, 0.0)
	var b := Vector2(95.0, 0.0)
	w.call("bridge", a, b)
	var under := 0
	var left := 0
	var n := 0
	var m := 0
	for p: Vector2 in _along((w.get("lines") as Array)[0], 0.5):
		var d: float = absf(w.call("near", p.x, p.y, 4.0, LandWays.TROD))
		var on := p.x > a.x and p.x < b.x and absf(p.y) < LandWays.DECK
		if on and p.x > a.x + 0.6 and p.x < b.x - 0.6 and absf(p.y) < LandWays.DECK - 0.6:
			n += 1
			under += int(d < 0.01)
		elif p.x < a.x - 0.6 or p.x > b.x + 0.6 or absf(p.y) > LandWays.DECK + 0.6:
			m += 1
			left += int(d < 0.01)
	ok("nothing is trodden under a deck, and all of it beside one", under == 0 and n > 5 and left == m and m > 100, "%d of %d places under it, %d of %d beside" % [under, n, left, m])
	ok("  the land's shape still knows the whole of it", absf(float(w.call("near", 87.5, sin(17.5 * 0.4) * 3.0, 4.0, LandWays.SHAPED))) < 0.5)


func _along(L: PackedVector2Array, step: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in L.size() - 1:
		var n := maxi(1, ceili(L[i].distance_to(L[i + 1]) / step))
		for k in n:
			o.append(L[i].lerp(L[i + 1], float(k) / n))
	return o


# the shaders and the script say the same of a way
func _shader() -> void:
	var nums := func(path: String, name: String) -> PackedFloat32Array:
		var re := RegEx.create_from_string("(?m)^\\s*(?:#define|const \\w+)\\s+%s\\s*=?\\s*([^\\n/]*)" % name)
		var out := PackedFloat32Array()
		for m in re.search_all(FileAccess.get_file_as_string(path)):
			out.append(m.get_string(1).strip_edges().trim_suffix(";").to_float())
		return out
	var at: PackedFloat32Array = nums.call("res://shaders/lib/near_ground_at.gdshaderinc", "NG_WAYS")
	var lie: PackedFloat32Array = nums.call("res://shaders/near/near_lie.gdshader", "NG_WAYS")
	ok("the shaders hold as many pieces as they are given", at.size() == 1 and lie.size() == 1 and int(at[0]) == NearGround.WAYS and int(lie[0]) == NearGround.WAYS, "%s, %s; %d" % [at, lie, NearGround.WAYS])
	var worn: PackedFloat32Array = nums.call("res://shaders/lib/biome_soils.gdshaderinc", "BS_WAY")
	ok("what keeps off the tread keeps off where it is trodden", worn.size() == 1 and worn[0] > 0.8 and worn[0] < XaFlora.WAY_CLEAR and worn[0] < 1.4, "trodden to %s m" % str(worn))


func _land() -> void:
	var g: RefCounted = XaRegion.new()
	var anchor := Node3D.new()
	root.add_child(anchor)
	g.set("anchor", anchor)
	g.call("use_drawn")
	if not g.call("load_data"):
		ok("Greater Xanadu's drawn land is here", false)
		return
	ok("only with the biomes' soils", LandWays.wanted() == (OS.get_cmdline_user_args().has("--soils") and not OS.get_cmdline_user_args().has("--old-trails")))
	var t0 := Time.get_ticks_usec()
	var w: RefCounted = LandWays.make(g)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	if w == null:
		ok("the drawn world's trails are its ways", false)
		return
	var trails: Array = (g.get("idx") as Dictionary)["trails"]
	var laid := 0.0
	for t: Dictionary in trails:
		var L: PackedVector2Array = LandWays._of(g, t["pts"], 0)
		for i in L.size() - 1:
			laid += L[i].distance_to(L[i + 1])
	var long_ := float((w.get("stats") as Dictionary)["metres"]) / laid      # (they wind about the lines they were laid on)
	ok("the drawn world's trails are its ways", (w.get("lines") as Array).size() == trails.size() and long_ > 0.98 and long_ < 1.1, "%s, %.3f times the lines they were laid on, worked out in %.0f ms" % [w.get("stats"), long_, ms])
	var off := 0.0
	var mean := 0.0
	var n := 0
	for q in (w.get("lines") as Array).size():
		var raw: PackedVector2Array = LandWays._of(g, (trails[q] as Dictionary)["pts"], 0)
		for k in 500:
			var i := rng.randi() % (raw.size() - 1)
			var p := raw[i].lerp(raw[i + 1], rng.randf())
			var d := absf(float(w.call("near", p.x, p.y, 16.0)))
			off = maxf(off, d)
			mean += d
			n += 1
	mean /= maxi(n, 1)
	# (its hairpins turn by up to 174 degrees within 5 m: rounded, the line passes inside them; and it winds about it, on a bench 12 m to either hand)
	ok("they run where the trails do", mean > 0.08 and mean < 2.0 and off < 6.5, "%.2f m off by and large, %.2f at most" % [mean, off])
	# the most pieces the near ground's windows ever have to hold
	var most := [0, 0]
	var over := 0
	var stops := 0
	var short_ := INF      # and where there are more, how near the first of them lies that is left out
	for L: PackedVector2Array in w.get("lines"):
		for p: Vector2 in _along(L, 20.0):
			stops += 1
			for s in 2:
				var half: float = [NearGround.WAYS_R, 73.0][s]
				var ks: PackedInt32Array = w.call("within", Rect2(p - Vector2.ONE * half, Vector2.ONE * 2.0 * half), LandWays.TROD)
				most[s] = maxi(most[s], ks.size())
				if ks.size() > NearGround.WAYS:
					over += 1 - s
					var by := []
					for k in ks:
						by.append((w.call("_off", k, p.x, p.y) as Vector2).x)
					by.sort()
					short_ = minf(short_, sqrt(by[NearGround.WAYS]))
	ok("no more pieces about a walker than the shaders hold, or only the furthest left out", over < stops / 10 and short_ > 55.0, "%d and %d of %d at most; more at %d of %d stops, the nearest left out %.0f m off" % [
		most[0], most[1], NearGround.WAYS, over, stops, short_])
	# what comes later: a new trail, and new points at an old one's end. Trodden, and not in the land's shape
	var end: Array = (trails[-1] as Dictionary)["pts"]
	var e: Array = end[-1]
	for k in 12:
		end.append([float(e[0]) + 6.0 * (k + 1), float(e[1]) + 3.0 * (k + 1), float(e[2])])
	var s: Vector2 = g.call("sphere_to_scene", float(e[0]) + 40.0, float(e[1]) + 20.0)
	var before := absf(float(w.call("near", s.x, s.y, 16.0)))
	w.call("add_late", g)
	var after := absf(float(w.call("near", s.x, s.y, 16.0, LandWays.TROD)))
	var shaped := absf(float(w.call("near", s.x, s.y, 16.0, LandWays.SHAPED)))
	ok("what a town adds to a trail's end is trodden too, and the land's shape is not told", before > 10.0 and after < 0.8 and shaped > 10.0, "%.1f m to it before, %.2f after, %.1f for the shape" % [before, after, shaped])
	var again: int = (w.get("lines") as Array).size()
	w.call("add_late", g)
	ok("  and only once", (w.get("lines") as Array).size() == again)
	# a chunk's own numbers, and its cached copy knows of them
	var L0: PackedVector2Array = (w.get("lines") as Array)[0]
	var mid := L0[L0.size() / 2]
	g.set("land_ways", w)
	var KBuildCache: GDScript = load("res://krator/kbuild_cache.gd")
	var h1: Variant = KBuildCache.call("state_hash", g, g.call("_cache_skip"), g.get("CACHE_SKIP_PREFIX"))
	(w.call("bridge", mid + Vector2(-3.0, 0.0), mid + Vector2(3.0, 0.0)))
	var h2: Variant = KBuildCache.call("state_hash", g, g.call("_cache_skip"), g.get("CACHE_SKIP_PREFIX"))
	g.set("land_ways", null)
	var h3: Variant = KBuildCache.call("state_hash", g, g.call("_cache_skip"), g.get("CACHE_SKIP_PREFIX"))
	ok("a cached chunk knows which ways it was made with", h1 != h2 and h2 != h3 and h1 != h3)
