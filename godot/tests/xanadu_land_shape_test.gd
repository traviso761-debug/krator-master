extends SceneTree
## THE LAND'S MIDDLE SHAPES (krator/land_shape.gd: swells, knolls, gullies, washes between the bake's posts 16 m apart), on Greater Xanadu's
## drawn land and on the south-east tectonic basin's:
##   godot --headless --path godot --script res://tests/xanadu_land_shape_test.gd [-- --xanadu | --basin]
## Needs godot/data/xanadu-drawn (and godot/data/se-basins-drawn, or the basin is left out and said so). Nothing is drawn: the shapes as they
## look are for tests/xanadu_terrain_look.gd --states=flat,laid

const XaRegion := preload("res://krator/xa_region_ground.gd")
const SbRegion := preload("res://se_basins/sb_region_ground.gd")
const LandShape := preload("res://krator/land_shape.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const LandWays := preload("res://krator/land_ways.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const Grass := preload("res://krator/biome_testbed_grass.gd")
const CELL := [4.0, 8.0, 16.0]
const NB := 67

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
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	var bad: PackedStringArray = []
	for id: String in rules["biomes"]:
		var r: Variant = (rules["biomes"][id] as Dictionary).get("land")
		for k: String in LandShape.DEFAULT:
			if not r is Dictionary or not (r as Dictionary).has(k) or float(r[k]) < 0.0 or float(r[k]) > 2.0:
				bad.append("%s.%s" % [id, k])
	ok("every biome says how its land is shaped", bad.is_empty() and rules["biomes"].size() > 20, "%d biomes%s" % [rules["biomes"].size(), " " + ", ".join(bad)])
	ok("only with the biomes' soils", LandShape.wanted() == OS.get_cmdline_user_args().has("--soils"))
	var args := OS.get_cmdline_user_args()
	if not args.has("--basin"):
		_land("Greater Xanadu", XaRegion.new(), true, "xanadu-sphere", BiomeSoils.MAP)
	if args.has("--xanadu"):
		pass
	elif FileAccess.file_exists("res://data/se-basins-drawn/index.json"):
		_land("the south-east basin", SbRegion.new(), false, "se-basins", "res://data/se-basins/terrain_control")
	else:
		print("      the south-east basin is not here (godot/data/se-basins-drawn): left out")
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _land(name: String, g: RefCounted, drawn: bool, dir: String, map: String) -> void:
	print("-- ", name)
	var anchor := Node3D.new()
	root.add_child(anchor)
	g.set("anchor", anchor)
	if drawn:
		g.call("use_drawn")
	if not g.call("load_data"):
		ok(name + " is here", false)
		return
	var there := ProjectSettings.globalize_path("res://../openworld/%s/stands.json" % dir)
	ok("the game's list of what stands is the one the land was made round", FileAccess.get_md5("res://data/%s/stands.json" % dir) == FileAccess.get_md5(there),
		"else copy openworld/%s/stands.json to godot/data/%s/" % [dir, dir])
	# the trails are worn into the ground (krator/land_ways.gd): the shape lies beside them. (Its other half, the strips' wide berth: --old-trails)
	if not OS.get_cmdline_user_args().has("--old-trails"):
		g.set("land_ways", LandWays.make(g))
	var sh: RefCounted = LandShape.make(g, "res://data/%s/stands.json" % dir, map)
	ok("the shapes are worked out", sh != null, str(sh.get("stats")) if sh != null else "")
	if sh == null:
		return
	var off: Vector2 = g.get("off")
	var tiles: Array = ((g.get("idx") as Dictionary)["tile"] as Dictionary)["list"]
	var at := func() -> Vector2:      # a place anywhere on the land, in the scene's frame
		var t: Array = tiles[rng.randi() % tiles.size()]
		return Vector2((float(t[0]) + rng.randf_range(0.15, 0.85)) * 16000.0, (float(t[1]) + rng.randf_range(0.15, 0.85)) * 16000.0) - off

	# A CHUNK AND A PLACE: the ground as drawn, on each of its rings, is the ground a foot is set on
	var worst := [0.0, 0.0, 0.0]
	var most := 0.0
	var gone := 0
	var ms := [0.0, 0.0, 0.0]
	var us := 0.0
	var asked := 0
	var sum := 0.0
	var n := 0
	var rib := Vector2.ZERO     # how high the ground stands on ribs and in floors, beside the bake's
	var floor_ := Vector2.ZERO
	for q in 9:
		var p: Vector2 = at.call()
		for lv in 3:
			var cm: float = CELL[lv] * 64.0
			var x0 := floorf(p.x / cm) * cm - float(CELL[lv])
			var z0 := floorf(p.y / cm) * cm - float(CELL[lv])
			var H: PackedFloat32Array = g.call("_heights_fast", lv, x0 + float(CELL[lv]), z0 + float(CELL[lv]), {})
			if H.is_empty():
				gone += 1
				continue
			var W := PackedFloat32Array()
			W.resize(NB * NB * 2)
			var B := H.duplicate()
			H = sh.call("over", g, H, NB, CELL[lv], x0, z0, lv, {}, W)
			var t := Time.get_ticks_usec()
			sh.call("over", g, B.duplicate(), NB, CELL[lv], x0, z0, lv, {}, W.duplicate())
			ms[lv] += (Time.get_ticks_usec() - t) / 9000.0
			g.set("land_shape", sh)
			t = Time.get_ticks_usec()
			var P := PackedFloat32Array()
			for k in range(7, NB * NB, 97):
				P.append(g.call("_region_h", x0 + (k % NB) * float(CELL[lv]) + off.x, z0 + (k / NB) * float(CELL[lv]) + off.y, lv))
			us += Time.get_ticks_usec() - t
			asked += P.size()
			g.set("land_shape", null)
			for k in P.size():
				worst[lv] = maxf(worst[lv], absf(P[k] - H[7 + k * 97]))
			for k in H.size():
				var d := H[k] - B[k]
				most = maxf(most, absf(d))
				sum += d * d
				n += 1
				if W[k * 2] > 0.9:
					if W[k * 2 + 1] < 0.25 * W[k * 2]:
						rib += Vector2(d, 1.0)
					elif W[k * 2 + 1] > 0.75 * W[k * 2]:
						floor_ += Vector2(d, 1.0)
	ok("a chunk of each ring stands as high as a place asked by itself", maxf(maxf(worst[0], worst[1]), worst[2]) < 0.001 and gone < 6 and asked > 600,
		"apart %.5f, %.5f and %.5f m at 4, 8 and 16 m, %d places" % [worst[0], worst[1], worst[2], asked])
	ok("there is shape, and no more than hills have", sqrt(sum / n) > 0.4 and most > 4.0 and most < 26.0, "%.2f m by and large, %.1f m at most" % [sqrt(sum / n), most])
	ok("what the ground's shader takes for a gully's floor lies lower than what it takes for a rib", rib.y > 50.0 and floor_.y > 50.0 and rib.x / rib.y > floor_.x / floor_.y + 1.0,
		"ribs %+.1f m, floors %+.1f m" % [rib.x / maxf(rib.y, 1.0), floor_.x / maxf(floor_.y, 1.0)])
	print("      a chunk takes %.0f, %.0f and %.0f ms more at 4, 8 and 16 m, a place %.0f us in all" % [ms[0], ms[1], ms[2], us / asked])

	# EACH KIND DOES ITS PART, and none of them any with a biome that has none
	var rows: PackedFloat32Array = (sh.get("_rows") as PackedFloat32Array).duplicate()
	var part := PackedFloat32Array()
	var spots: Array[Vector2] = []
	for k in 900:
		spots.append(at.call())
	for kind in 5:
		var only := rows.duplicate()
		for i in only.size():
			if i % 4 != kind:
				only[i] = 0.0
		sh.set("_rows", only)
		(sh.get("_blocks") as Dictionary).clear()
		var s2 := 0.0
		for p in spots:
			var d: float = sh.call("at", g, p.x, p.y, 1.0e5, 0)
			s2 += d * d
		part.append(sqrt(s2 / spots.size()))
	sh.set("_rows", rows)
	(sh.get("_blocks") as Dictionary).clear()
	ok("swells, knolls, gullies and washes each move the ground, and a biome with none of them keeps its own", part[0] > 0.2 and part[1] > 0.1 and part[2] > 0.3 and part[3] > 0.02 and part[4] == 0.0,
		"%.2f, %.2f, %.2f, %.2f and %.2f m" % Array(part))

	# WHAT STANDS: not a hair's breadth under it, nor under the rivers and the trails
	var held: Array[Vector2] = []
	var bx: PackedFloat32Array = sh.get("_box")
	var dc: PackedFloat32Array = sh.get("_disc")
	var bw: PackedByteArray = sh.get("_box_w")
	var dw: PackedByteArray = sh.get("_disc_w")
	var sg: PackedFloat32Array = sh.get("_seg")
	for i in bx.size() / 4:
		for k in 4 if bw[i] & 2 else 0:
			held.append(Vector2(rng.randf_range(bx[i * 4], bx[i * 4 + 2]), rng.randf_range(bx[i * 4 + 1], bx[i * 4 + 3])))
	for i in dc.size() / 3:
		for k in 3 if dw[i] & 2 else 0:
			held.append(Vector2(dc[i * 3], dc[i * 3 + 1]) + Vector2.from_angle(rng.randf() * TAU) * dc[i * 3 + 2] * sqrt(rng.randf()))
	var beds := 0
	for s: Dictionary in g.get("region_streams"):
		var pts: Array = s["pts"]
		for k in 3:
			var q: int = rng.randi() % pts.size()
			var turn := Vector2.from_angle(rng.randf() * TAU) * (maxf(float(s.get("w", 0.0)) * 0.5, 4.0) + LandShape.RIVER_LOW - 0.5)
			held.append(Vector2(pts[q][0], pts[q][1]) + turn)
			beds += 1
	for i in range(0, sg.size(), 6):
		if sg[i + 5] > 0.0 and sg[i + 5] < LandShape.RIVER_LOW + 3.0 and rng.randf() < 0.1:      # (a trail's, or Abora's way)
			held.append(Vector2(sg[i], sg[i + 1]).lerp(Vector2(sg[i + 2], sg[i + 3]), rng.randf()) + Vector2.from_angle(rng.randf() * TAU) * sg[i + 5] * 0.99)
	var moved := 0
	for p in held:
		moved += int(sh.call("at", g, p.x, p.y, 1.0e5, 0) != 0.0)
	ok("nothing under what stands, on a trail, or on a river's bed and banks", moved == 0 and held.size() > 200, "%d of %d places moved, %d of them by a river" % [moved, held.size(), beds])
	var bins: Dictionary = sh.get("_bins")
	sh.set("_bins", {})
	(sh.get("_blocks") as Dictionary).clear()
	var loose := 0
	for p in held:
		loose += int(sh.call("at", g, p.x, p.y, 1.0e5, 0) != 0.0)
	ok("  negative: without the list most of them would be", loose > held.size() / 2, "%d of %d" % [loose, held.size()])
	sh.set("_bins", bins)
	(sh.get("_blocks") as Dictionary).clear()

	if g.get("land_ways") != null:
		_ways(g, sh)

	# THE STATIONS' SQUARES: humps and small knolls, and none of the high shapes
	var humps := [0, 0, 0.0, 0.0]
	for i in bx.size() / 4:
		for k in 6 if bw[i] == 1 else 0:
			var p := Vector2(rng.randf_range(bx[i * 4], bx[i * 4 + 2]), rng.randf_range(bx[i * 4 + 1], bx[i * 4 + 3]))
			var b: RefCounted = sh.call("_block", g, floori(p.x / LandShape.BLOCK), floori(p.y / LandShape.BLOCK))
			var v: Vector2 = Vector2.ZERO if b.get("none") else sh.call("_both", b, p.x, p.y, 0)
			humps[0] += 1
			humps[1] += int(absf(v.y) > 0.05)
			humps[2] = maxf(humps[2], absf(v.x))
			humps[3] = maxf(humps[3], absf(v.y))
	if (sh.get("_box_w") as PackedByteArray).has(1):
		ok("a station's square has the low humps and none of the high shapes", humps[1] > 0.35 * humps[0] and humps[2] == 0.0 and humps[3] < 4.0,
			"%d of %d places, %.1f m at most" % [humps[1], humps[0], humps[3]])

	# A STATION'S OWN GROUND, laid over the land's, has the low ones again; a town's cut has not
	if sh.get("open"):
		var best := Vector2.ZERO
		var high := 0.0
		for k in 600:
			var p: Vector2 = at.call()
			var v := absf(float(sh.call("low_at", g, p.x, p.y, 1.0e5, 0)))
			if v > high:
				high = v
				best = p
		var got := PackedFloat32Array()
		var its: Variant = g.get("land_shape")
		g.set("land_shape", sh)
		for id: String in ["station:a", "cut:a"]:
			var H := PackedFloat32Array()
			H.resize(81)
			H.fill(500.0)
			var W := PackedFloat32Array()
			W.resize(81)
			W.fill(1.0)
			g.call("add_shape", {"c": best, "ax": Vector2.RIGHT, "az": Vector2.DOWN, "gx0": -32.0, "gz0": -32.0, "cell": 8.0, "nx": 9, "nz": 9, "H": H, "W": W, "id": id})
			got.append(float(g.call("height_at", best.x, best.y)) - 500.0)
			(g.get("shapes") as Array).clear()
			g.call("height_at", best.x, best.y)      # (what lies near a place is looked up again as a list's size changes: in the game they only grow)
		g.set("land_shape", its)
		ok("the ground a station lays has the low humps, a town's cut has none", absf(got[0] - float(sh.call("low_at", g, best.x, best.y, 500.0, 0))) < 0.002 and absf(got[0]) > 0.4 and got[1] == 0.0,
			"%.2f and %.2f m" % [got[0], got[1]])

	# THE LAKES: no shore moves, and no ground beside one is cut down under its water
	var wet := _shores(g, sh, off, false)
	ok("no lake's shore is moved, and no dry ground by one goes under its level", wet.x == 0 and wet.y > 3000, "%d of %d places round the lakes changed" % [wet.x, wet.y])
	var lake: PackedFloat32Array = sh.get("_lake")
	sh.set("_lake", PackedFloat32Array())
	(sh.get("_blocks") as Dictionary).clear()
	for k: Vector2i in bins:
		(bins[k] as RefCounted).set("lake", PackedInt32Array())
	wet = _shores(g, sh, off, false)
	ok("  negative: it would be, but for their levels", wet.x > 20, "%d of %d" % [wet.x, wet.y])
	sh = LandShape.make(g, "res://data/%s/stands.json" % dir, map)

	# NO STEP where the squares it is worked out by meet, nor anywhere
	var step := 0.0
	var steep := 0.0
	var far := 0.0
	for k in 1500:
		var p: Vector2 = at.call()
		if k % 2 == 0:
			p.x = roundf(p.x / LandShape.BLOCK) * LandShape.BLOCK
		else:
			p.y = roundf(p.y / LandShape.BLOCK) * LandShape.BLOCK
		var side := Vector2(0.002, 0.0) if k % 2 == 0 else Vector2(0.0, 0.002)
		var a: float = sh.call("at", g, p.x - side.x, p.y - side.y, 1.0e5, 0)
		step = maxf(step, absf(a - float(sh.call("at", g, p.x + side.x, p.y + side.y, 1.0e5, 0))))
		far = maxf(far, absf(a - float(sh.call("at", g, p.x + 30.0, p.y + 30.0, 1.0e5, 0))))
	for k in 1500:
		var p: Vector2 = at.call()
		var way := Vector2.from_angle(rng.randf() * TAU) * 0.5
		steep = maxf(steep, absf(float(sh.call("at", g, p.x, p.y, 1.0e5, 0)) - float(sh.call("at", g, p.x + way.x, p.y + way.y, 1.0e5, 0))) / 0.5)
	ok("no step between the squares it is worked out by, and no wall anywhere", step < 0.02 and steep < 2.2 and far > 1.0,
		"%.4f m across a border (%.1f m within 42 m), %.2f the steepest" % [step, far, steep])
	if drawn:
		_blades(g, sh)
	g.set("land_shape", null)
	g.set("land_ways", null)


## THE MEADOW'S BLADES (krator/biome_testbed_grass.gd) take their feet off a lattice of 1 or 2 m, and a wash is a few metres across: where the lattice
## bends they are read off the land itself. Every cell of both rings round a place with washes
func _blades(g: RefCounted, sh: RefCounted) -> void:
	const HERE := Vector2(278.2, 2935.2)      # one of the sharpest washes of the land as it is baked now
	g.set("land_shape", sh)
	var smp: RefCounted = XaSampler.new(g, null)
	smp.set("lie", BiomeLie.make(g.get("off")))
	var ctx: Dictionary = Grass._make_ctx(smp)
	var got: Array = []
	for bent: bool in [true, false]:
		ctx["bent"] = bent and ctx["bent"]
		var n := 0
		var worst := 0.0
		var over := 0
		for li in 2:
			var C: float = Grass.L_CELL[li]
			var reach: float = [56.0, 124.0][li]
			for cz in range(floori((HERE.y - reach) / C), floori((HERE.y + reach) / C) + 1):
				for cx in range(floori((HERE.x - reach) / C), floori((HERE.x + reach) / C) + 1):
					var b: PackedFloat32Array = (Grass._build_cell(smp, ctx, li, cx, cz) as Dictionary).get(Grass.L_NAME[li], PackedFloat32Array())
					var at := Vector2(floorf(float(cx) * C / Grass.BLOCK), floorf(float(cz) * C / Grass.BLOCK)) * Grass.BLOCK
					for q in range(0, b.size(), 16):
						var miss := absf(b[q + 7] - float(g.call("height_at", b[q + 3] + at.x, b[q + 11] + at.y)))
						worst = maxf(worst, miss)
						over += int(miss > 0.3)
						n += 1
		got.append([n, worst, over])
	ok("the grass stands on the land at the washes' edges too (0.3 m)", got[0][0] > 40000 and got[0][2] == 0, "%d blades, the worst %.2f m" % [got[0][0], got[0][1]])
	ok("  negative: with every foot off the lattice some would not", got[1][2] > 5 and got[1][1] > 0.4, "%d of them, the worst %.2f m" % [got[1][2], got[1][1]])


## places round the lakes that are dry on the bake's ground and under water on the shaped one, or the other way round: x, of y looked at
func _shores(g: RefCounted, sh: RefCounted, off: Vector2, say: bool) -> Vector2i:
	var out := Vector2i.ZERO
	var lakes: Array = g.get("region_lakes")
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for q in 260:
		var L: Dictionary = lakes[r.randi() % lakes.size()]
		var b: Array = L["box"]
		var level := float(L["level"])
		for k in 24:
			var x := r.randf_range(float(b[0]) - 200.0, float(b[2]) + 200.0)
			var z := r.randf_range(float(b[1]) - 200.0, float(b[3]) + 200.0)
			g.set("land_shape", null)
			var h: float = g.call("_region_h", x + off.x, z + off.y, 0)
			if is_nan(h) or absf(h - level) > 30.0:
				continue
			g.set("land_shape", sh)
			var h2: float = g.call("_region_h", x + off.x, z + off.y, 0)
			out.y += 1
			if (h > level) != (h2 > level) or (h > level + LandShape.SHORE_LOW.x + 0.1 and h2 < level + LandShape.SHORE_LOW.x - 0.1):
				out.x += 1
				if say:
					print("      ", x, " ", z, " ", h - level, " ", h2 - level)
	g.set("land_shape", null)
	return out


# how steep the baked land is about a place (sphere metres): the least and the most of the four posts round it, as its block reads them
func _slope(b: RefCounted, q: Vector2) -> Vector2:
	var S: PackedVector2Array = b.get("g")
	var o := (floori(q.y / 16.0) - int(b.get("gj"))) * LandShape.NG + floori(q.x / 16.0) - int(b.get("gi"))
	var out := Vector2(INF, 0.0)
	for k: int in [o, o + 1, o + LandShape.NG, o + LandShape.NG + 1]:
		out = Vector2(minf(out.x, S[k].length()), maxf(out.y, S[k].length()))
	return out


# A TRAIL keeps the bake's own level; the ground beside it stands over it, more on the one hand here and on the other there, and none of it is a wall
func _ways(g: RefCounted, sh: RefCounted) -> void:
	var ways: RefCounted = g.get("land_ways")
	var lines: Array = ways.get("lines")
	var L: PackedVector2Array = lines[0]
	var on := 0
	var n := 0
	var over := PackedFloat32Array()      # where the land is gentle: the shoulders are whole under a slope of 0.12, three quarters of them left at 0.20
	var side_most := 0.0      # and where it is steep: gone over 0.36, the trail lies on a ledge there
	var side_n := 0
	var apart := 0
	var both := 0
	var steep := 0.0
	var no_way := 0.0
	for k in 5600:
		L = lines[k % lines.size()]
		var i := rng.randi() % (L.size() - 1)
		var p := L[i].lerp(L[i + 1], rng.randf())
		var d := (L[i + 1] - L[i]).normalized()
		var side := Vector2(-d.y, d.x)
		n += 1
		on += int(absf(float(sh.call("at", g, p.x, p.y, 1.0e5, 0))) > 0.10)      # (its mask's posts stand 4 m apart: a hand's breadth here and there)
		var hand := [0.0, 0.0]
		for s in 2:
			var q := p + side * (8.0 if s == 0 else -8.0)
			# (not where it bends back on itself, nor where a town's ground, a river or a house keeps the land as it was)
			if absf(absf(float(ways.call("near", q.x, q.y, 16.0))) - 8.0) < 0.5 and (sh.call("clear_of", q.x, q.y) as Vector2).y > LandShape.LOW.y + 4.0:
				var b: RefCounted = sh.call("_block", g, floori(q.x / LandShape.BLOCK), floori(q.y / LandShape.BLOCK))
				var S: PackedFloat32Array = b.get("s")
				hand[s] = float(sh.call("_mask_at", S, q.x - floorf(q.x / LandShape.BLOCK) * LandShape.BLOCK, q.y - floorf(q.y / LandShape.BLOCK) * LandShape.BLOCK)) if not S.is_empty() else 0.0
				var slope := _slope(b, q + (sh.get("_off") as Vector2))
				if slope.y < 0.20:
					over.append(hand[s])
				elif slope.x > 0.36:
					side_n += 1
					side_most = maxf(side_most, hand[s])
				var q2 := q - side * (0.5 if s == 0 else -0.5)
				steep = maxf(steep, absf(float(sh.call("at", g, q.x, q.y, 1.0e5, 0)) - float(sh.call("at", g, q2.x, q2.y, 1.0e5, 0))) / 0.5)
		both += int(hand[0] > 0.0 and hand[1] > 0.0)
		apart += int(hand[0] > 0.0 and hand[1] > 0.0 and absf(float(hand[0]) - float(hand[1])) > 0.12)
		var far := p + side * 400.0
		if absf(float(ways.call("near", far.x, far.y, 40.0))) >= 40.0:
			var b2: RefCounted = sh.call("_block", g, floori(far.x / LandShape.BLOCK), floori(far.y / LandShape.BLOCK))
			var S2: PackedFloat32Array = b2.get("s")
			if not S2.is_empty():
				no_way = maxf(no_way, absf(float(sh.call("_mask_at", S2, far.x - floorf(far.x / LandShape.BLOCK) * LandShape.BLOCK, far.y - floorf(far.y / LandShape.BLOCK) * LandShape.BLOCK))))
	over.sort()
	ok("a trail keeps its level", on == 0 and n > 1000, "%d of %d places on it moved" % [on, n])
	ok("on gentle land the ground eight metres beside it stands over it, now more and now less", over.size() > 900 and over[over.size() / 2] > 0.10 and over[-1] < 0.63 and over[over.size() * 9 / 10] > 1.6 * over[over.size() / 5],
		"%d places; %.2f m by and large, a fifth under %.2f, a tenth over %.2f, %.2f at most" % [over.size(), over[over.size() / 2], over[over.size() / 5], over[over.size() * 9 / 10], over[-1]] if over.size() > 0 else "")
	ok("on a steep side it does not: the trail has its ledge there", side_n > 300 and side_most == 0.0, "%.2f m at most at %d places" % [side_most, side_n])
	ok("and one hand's not as the other's", apart > both / 4 and both > 300, "%d of %d places differ by over 12 cm" % [apart, both])
	ok("no wall by it, and none of it far from it", steep < 0.9 and no_way == 0.0, "%.2f the steepest" % steep)
	g.set("land_ways", null)
	var old: RefCounted = LandShape.make(g, "res://data/xanadu-sphere/stands.json", BiomeSoils.MAP)
	g.set("land_ways", ways)
	var flat := 0
	var hump := 0
	var asked := 0
	while asked < 400:
		var i := rng.randi() % (L.size() - 1)
		var d := (L[i + 1] - L[i]).normalized()
		var q := L[i] + Vector2(-d.y, d.x) * 8.0
		if (sh.call("clear_of", q.x, q.y) as Vector2).y <= LandShape.LOW.y + 4.0:
			continue
		asked += 1
		flat += int(absf(float(old.call("at", g, q.x, q.y, 1.0e5, 0))) < 0.05)
		hump += int(absf(float(sh.call("at", g, q.x, q.y, 1.0e5, 0))) < 0.05)
	ok("  negative: with the strips the ground beside them is mostly level", flat > 2 * hump and flat > 150, "%d of 400 places flat, %d now" % [flat, hump])
