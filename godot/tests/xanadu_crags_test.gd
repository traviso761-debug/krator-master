extends SceneTree
## STANDING ROCK (krator/rocks/krock_crag.gd: the class "crag"): the repo's own scanned cliffs, faces and blocks let into the knolls the land
## has of its own (krator/land_shape.gd) and broken out of the held ground here and there, by the biomes' rules. Headless: the planner's records
## are read, and what the streamer makes of them; how they look is for tests/xanadu_terrain_look.gd. And the class "ledge": the rock that breaks out of
## a hillside, along its beds or in ribs down it. And "lone": strays half sunk in the turf.
##   godot --headless --path godot --script res://tests/xanadu_crags_test.gd [-- --no-crags | --no-ledges | --no-wide-ground]
## Needs godot/data/xanadu-drawn (openworld/xanadu-sphere/tools/bake_drawn_ground.py) and godot/data/hero/ground (git lfs pull).

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandShape := preload("res://krator/land_shape.gd")
const LandWays := preload("res://krator/land_ways.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Crag := preload("res://krator/rocks/krock_crag.gd")
const Stream := preload("res://krator/rocks/krock_stream.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const RockMeta := preload("res://tools/rock_meta.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
## the drawn world's own metres (as xanadu_field_stones_test has them)
const SPOTS := {"High Rift": Vector2(-155334.0, -59682.0), "Catch": Vector2(-212458.0, -81512.0), "Rift": Vector2(-240457.0, -59773.0), "Xanadu": Vector2(-236500.0, -61500.0)}
const N := 4                      # cells of 256 m either way

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run()


# both rings' crags on the same 2.3 km of ground
func _plan(region: RefCounted, at: Vector2, ctx: Dictionary, back := false) -> Array:
	var out := []
	for tier: String in ["far", "near"]:
		var k := 1 if tier == "far" else 4
		var c := Vector2i(floori(at.x / 256.0), floori(at.y / 256.0)) * k
		var cells := []
		for j in range(-N * k, (N + 1) * k):
			for i in range(-N * k, (N + 1) * k):
				cells.append(c + Vector2i(i, j))
		if back:
			cells.reverse()
		for q: Vector2i in cells:
			for r: Dictionary in Crag.plan_cell(region, tier, q.x, q.y, ctx):
				r["tier"] = tier
				out.append(r)
	return out


func _xz(r: Dictionary) -> Vector2:
	return Vector2((r["xf"] as Transform3D).origin.x, (r["xf"] as Transform3D).origin.z)


# what breaks out of the hillsides
func _ledges(region: RefCounted, lie: RefCounted, got: Dictionary) -> void:
	var per := {}
	for id: String in got:
		per[id] = (got[id] as Array).filter(func(r: Dictionary) -> bool: return r["cls"] == "ledge")
	if OS.get_cmdline_user_args().has("--no-ledges"):
		ok("--no-ledges: none breaks out", per.values().all(func(L: Array) -> bool: return L.is_empty()))
		return
	var slabs: Array = []
	for id: String in per:
		slabs += (per[id] as Array).filter(func(r: Dictionary) -> bool: return r["geo"] in ["cliff", "face1"])
	ok("rock breaks out of the hillsides", slabs.size() > 400, ", ".join(PackedStringArray(per.keys().map(func(id: String) -> String: return "%s %d" % [id, (per[id] as Array).size()]))))
	# (out of a slope and not out of a meadow; the crags are the other way about)
	var tilt := func(L: Array) -> float:
		var a := L.map(func(r: Dictionary) -> float: return rad_to_deg(acos(Scatter.normal_at(region, _xz(r).x, _xz(r).y, 8.0).y)))
		a.sort()
		return a[a.size() / 10]
	var crags: Array = (got["High Rift"] as Array).filter(func(r: Dictionary) -> bool: return r["cls"] == "crag")
	ok("  out of a slope", float(tilt.call(slabs)) > 15.0, "nine in ten where it is steeper than %.0f degrees" % tilt.call(slabs))
	ok("  negative: the crags of the knolls stand on the level too", float(tilt.call(crags)) < 12.0, "%.0f degrees" % tilt.call(crags))
	# in beds: a hard bed comes out at one height all round the hill
	var on_bed := func(o: Vector2) -> bool:
		var y := float(region.call("height_at", o.x, o.y)) + Crag.DIP.dot(o)
		var k := roundi(y / Crag.BEDS)
		for q in [k - 1, k, k + 1]:
			if absf(y - Crag.bed_height(preload("res://tests/rand/krand.gd").child(7, "rocks.crag"), q)) < 5.0:
				return true
		return false
	var bedded := slabs.filter(func(r: Dictionary) -> bool: return bool((lie.call("row_at", _xz(r).x, _xz(r).y) as RefCounted).get("beds")))
	var on := bedded.filter(func(r: Dictionary) -> bool: return on_bed.call(_xz(r))).size()
	var beside := bedded.filter(func(r: Dictionary) -> bool:
		var n: Vector3 = Scatter.normal_at(region, _xz(r).x, _xz(r).y, 8.0)
		return on_bed.call(_xz(r) + Vector2(n.x, n.z).normalized() * 34.0)).size()
	ok("  where the rock lies in beds, at a hard one's height", bedded.size() > 200 and on > 0.75 * bedded.size(), "%d of %d" % [on, bedded.size()])
	ok("  negative: thirty steps down the slope from them there is none", beside < 0.45 * bedded.size(), "%d of %d" % [beside, bedded.size()])


# strays in the turf: the class "lone"
func _lone(got: Dictionary, km2: float) -> void:
	var per := {}
	for id: String in got:
		per[id] = (got[id] as Array).filter(func(r: Dictionary) -> bool: return r["cls"] == "lone")
	var L: Array = per["High Rift"]
	ok("lone blocks lie in the turf, and more of them in a craggy country", L.size() > 40.0 * km2 and L.size() > 1.4 * (per["Catch"] as Array).size() and not (per["Catch"] as Array).is_empty(),
		"a square km has " + ", ".join(PackedStringArray(per.keys().map(func(id: String) -> String: return "%s %.0f" % [id, (per[id] as Array).size() / km2]))))
	var wide := L.map(func(r: Dictionary) -> float: return 2.0 * float(r["r"]))
	wide.sort()
	ok("  most of them small, and a few as tall as a man", wide[wide.size() / 2] < 2.0 and wide.back() > 2.4 and wide[0] > 0.5, "%.1f m corner to corner by and large, %.1f to %.1f" % [wide[wide.size() / 2], wide[0], wide.back()])
	# (in some squares of 128 m many, in others none: were they strewn evenly, all but one in a hundred would have some)
	var on := {}
	for r: Dictionary in L:
		on[Vector2i(floori(_xz(r).x / 128.0), floori(_xz(r).y / 128.0))] = true
	var squares := km2 / pow(0.128, 2.0)
	var even := 1.0 - exp(-L.size() / squares)
	ok("  here several and there none", on.size() < 0.88 * even * squares, "in %d of %.0f squares of 128 m; strewn evenly they would be in %.0f" % [on.size(), squares, even * squares])


# along the trails that are worn into the ground (krator/land_ways.gd): three kilometres of each, 48 m to either hand
func _wayside(region: RefCounted, ctx: Dictionary) -> void:
	var ways: RefCounted = LandWays.make(region)
	ok("the trails are here", ways != null and (ways.get("lines") as Array).size() >= 2)
	if ways == null:
		return
	var cells := {}
	var squares := {}      # of 100 m, that the trails pass through: a straight one more than a winding one
	var metres := 0.0
	for L: PackedVector2Array in (ways.get("lines") as Array).slice(0, 2):
		var m := 0.0
		for i in L.size() - 1:
			m += L[i].distance_to(L[i + 1])
			if m < 3000.0 or m > 6000.0:
				continue
			metres += L[i].distance_to(L[i + 1])
			squares[Vector2i(floori(L[i].x / 100.0), floori(L[i].y / 100.0))] = true
			var c := Vector2i(floori(L[i].x / 64.0), floori(L[i].y / 64.0))
			for k in 9:
				cells[c + Vector2i(k % 3 - 1, k / 3 - 1)] = true
	var plan := func() -> Array:
		var out := []
		for q: Vector2i in cells:
			out.append_array(Crag.plan_cell(region, "near", q.x, q.y, ctx))
		return out
	var without: Array = plan.call()
	region.set("land_ways", ways)
	var with: Array = plan.call()
	var t0 := Time.get_ticks_usec()
	with = plan.call()
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 / cells.size()
	region.set("land_ways", null)
	# (by the middle of its box: a scan's own zero may lie to one side)
	var far := func(r: Dictionary) -> float:
		var bb: Array = Crag._box(ctx, r["geo"])
		var mid := (r["xf"] as Transform3D) * (Vector3(bb[0], bb[1], bb[2]) + 0.5 * Vector3(bb[3], bb[4], bb[5]))
		return absf(float(ways.call("near", mid.x, mid.z, 60.0)))
	var faces := func(L: Array) -> Array: return L.filter(func(r: Dictionary) -> bool: return r["geo"] in ["face1", "face2"] and float(far.call(r)) < 20.0)
	var by: Array = faces.call(with)
	var were: int = (faces.call(without) as Array).size()
	var close := INF
	for r: Dictionary in with:
		close = minf(close, float(far.call(r)) - float(r["r"]))
	ok("rock stands by the wayside", by.size() > were + 1.2 * metres / 100.0 and by.size() < 9.0 * metres / 100.0, "%.1f faces in 100 m of trail, %.1f without" % [100.0 * by.size() / metres, 100.0 * were / metres])
	ok("  and none of it on the tread", close >= 1.05, "%.2f m from its middle at the nearest" % close)
	# (in stretches: here several, there none for a while)
	var hundred := {}
	for r: Dictionary in by:
		hundred[Vector2i(floori(_xz(r).x / 100.0), floori(_xz(r).y / 100.0))] = true
	ok("  in stretches, and not at even steps", hundred.size() > 0.15 * squares.size() and hundred.size() < 0.85 * squares.size(), "in %d of some %d squares of 100 m; %.1f ms a cell" % [hundred.size(), squares.size(), ms])


func _run() -> void:
	await process_frame
	var anchor := Node3D.new()
	root.add_child(anchor)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
	var land := Node3D.new()
	var water := Node3D.new()
	anchor.add_child(land)
	anchor.add_child(water)
	region.call("build", land, water)
	var off: Vector2 = region.get("off")
	var lie := BiomeLie.make(off)
	var at_hr: Vector2 = region.call("sphere_to_scene", (SPOTS["High Rift"] as Vector2).x, (SPOTS["High Rift"] as Vector2).y)
	var eye := Vector3(at_hr.x, float(region.call("height_at", at_hr.x, at_hr.y)) + 1.7, at_hr.y)
	if OS.get_cmdline_user_args().has("--no-crags"):
		var s0 := Stream.new()
		anchor.add_child(s0)
		s0.setup(region, {"slope_shift": 0.15, "lie": lie})
		s0.plan_now(eye, eye)
		ok("--no-crags: none stands, and the loose stones lie as they did", int((s0.stats["by_class"] as Dictionary).get("crag", 0)) == 0 and int((s0.stats["by_class"] as Dictionary).get("field", 0)) > 500, str(s0.stats["by_class"]))
		print("%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return
	var t := Time.get_ticks_msec()
	ok("the scanned cliff, faces and blocks are here and measured", Cat.crags() and (Cat.data()["meta"] as Dictionary).has("own/cliff"), "%d ms" % (Time.get_ticks_msec() - t))
	ok("and no loose stone is ever drawn from them", Cat.rocks_for(Cat.data(), "own", "").all(func(k: String) -> bool: return k.begins_with("own/stone")))
	var opt := {"slope_shift": 0.15, "lie": lie, "own": true, "packs": false}
	var ctx := Scatter.make_ctx(7, opt)
	var km2 := pow((2 * N + 1) * 0.256, 2.0)
	var got := {}
	for id: String in SPOTS:
		var at: Vector2 = region.call("sphere_to_scene", (SPOTS[id] as Vector2).x, (SPOTS[id] as Vector2).y)
		_plan(region, at, ctx)                          # (the land's own blocks worked out first: a chunk of ground needs them anyway)
		var t0 := Time.get_ticks_usec()
		got[id] = _plan(region, at, ctx)
		var n := {}
		var tall := []
		for r: Dictionary in got[id]:
			n[r["geo"]] = int(n.get(r["geo"], 0)) + 1
			if r["geo"] in ["cliff", "face1", "face2"] and r["h"] > 0.9:
				tall.append(r["h"])
		tall.sort()
		print("  %s: a square km has %s; walls %.1f m tall by and large, %.1f at most; %.1f ms a square of 256 m" % [id,
			", ".join(PackedStringArray(n.keys().map(func(k: String) -> String: return "%.0f %s" % [n[k] / km2, k]))), tall[tall.size() / 2] if tall else 0.0, tall.back() if tall else 0.0,
			(Time.get_ticks_usec() - t0) / 1000.0 / pow(2 * N + 1, 2)])
	var hr: Array = got["High Rift"]
	var walls := func(L: Array) -> int: return L.filter(func(r: Dictionary) -> bool: return r["geo"] == "cliff" and r["cls"] == "crag").size()
	ok("a craggy country has more of them than a vale", int(walls.call(hr)) > int(walls.call(got["Catch"])) and int(walls.call(hr)) > 40, "%d cliffs against %d" % [walls.call(hr), walls.call(got["Catch"])])
	ok("  negative: without the rules there is none", _plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"lie": null}, true))).is_empty())
	var sh: Variant = region.get("land_shape")
	region.set("land_shape", null)
	ok("  negative: nor where the land has no shape of its own", _plan(region, at_hr, ctx).is_empty())
	region.set("land_shape", sh)
	# the same cells the other way round, by a reader of the rules made anew
	var by := {}
	for r: Dictionary in hr:
		by[str(r["uid"]) + str(r["geo"])] = r
	(sh.get("_blocks") as Dictionary).clear()
	var again := _plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"lie": BiomeLie.make(off)}, true)), true)
	ok("the same rock whatever order the cells are planned in", again.size() == hr.size() and again.all(func(r: Dictionary) -> bool:
		var o: Variant = by.get(str(r["uid"]) + str(r["geo"]))
		return o != null and o["xf"] == r["xf"] and o["color"] == r["color"] and o["custom"] == r["custom"]), "%d pieces" % again.size())
	var other := _plan(region, at_hr, Scatter.make_ctx(8, opt))
	ok("  negative: another world's seed stands others", not other.is_empty() and other.filter(func(r: Dictionary) -> bool: return by.has(str(r["uid"]) + str(r["geo"]))).size() < 0.02 * other.size())
	# both rings speak of the same crags: what is broken off lies before a wall, though another ring may draw that
	var W := hr.filter(func(r: Dictionary) -> bool: return r["geo"] in ["cliff", "face1", "face2"] and r["h"] > 0.9)
	var lost := 0
	var lying := 0
	for r: Dictionary in hr:
		if r["geo"] in ["long", "tall", "block"] and r["cls"] != "lone":
			lying += 1
			var d := INF
			for w: Dictionary in W:
				d = minf(d, _xz(w).distance_to(_xz(r)) - float(w["r"]))
			lost += 1 if d > 25.0 else 0
	ok("what has broken off lies by a wall, whichever ring draws that", lying > 50 and lost <= 0.03 * lying, "%d of %d lie alone" % [lost, lying])
	ok("the far ring has the large ones, the near one the small", hr.all(func(r: Dictionary) -> bool: return r["cls"] == "ledge" or (r["geo"] == "cliff") == (r["tier"] == "far")))
	_ledges(region, lie, got)
	_lone(got, km2)

	# SEATED, by the scans' own points and not by the box the planner goes by
	var D: Dictionary = ctx["D"]
	var sup := {}
	for n: String in Crag.PIECES:
		sup[n] = (RockMeta.measure(Cat.variant("own/" + n, false)["mesh"])["sup"] as Array).map(func(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2]))
	var all := hr + (got["Xanadu"] as Array) + (got["Rift"] as Array) + (got["Catch"] as Array)
	var lift := func(r: Dictionary) -> float:
		var worst := -INF
		for q: Vector3 in Scatter.low_points((r["xf"] as Transform3D).basis, sup[r["geo"]], Scatter.AUDIT_BAND):
			var p := (r["xf"] as Transform3D).origin + q
			worst = maxf(worst, p.y - float(region.call("height_at", p.x, p.z)))
		return worst
	var over := func(r: Dictionary) -> float:
		var top := -INF
		for q: Vector3 in sup[r["geo"]]:
			var p := (r["xf"] as Transform3D) * q
			top = maxf(top, p.y - float(region.call("height_at", p.x, p.z)))
		return top
	var worst := -INF
	var up := []
	var steep := 1.0
	var wet := 0
	var trail := 0
	for r: Dictionary in all:
		worst = maxf(worst, lift.call(r))
		if r["geo"] == "cliff":
			up.append(over.call(r))
		var o := _xz(r)
		steep = minf(steep, Scatter.normal_at(region, o.x, o.y).y)
		wet += 1 if float(region.call("wet_at", o.x, o.y)) > 0.6 else 0
		trail += 1 if (region.call("trail_near", o.x, o.y) as Vector2).x < Scatter.TRAIL_PAD else 0
	up.sort()
	ok("every one is let into the ground: its low points are at the turf or under it", worst <= 0.05, "worst %.2f m over, %d pieces" % [worst, all.size()])
	var one: Dictionary = (W[0] as Dictionary).duplicate()
	one["xf"] = (one["xf"] as Transform3D).translated(Vector3.UP * float(one["h"]))
	ok("  negative: one lifted by its own height is not", float(lift.call(one)) > 0.5)
	# a scan taken from in front is cut off higher before than behind
	var fronts := 0
	var hang := 0
	var once := 0
	for r: Dictionary in all:
		var meta: Dictionary = (Cat.data()["meta"] as Dictionary)["own/" + str(r["geo"])]
		if (meta["rim"] as Array).is_empty():
			continue
		fronts += 1
		var xf: Transform3D = r["xf"]
		var gap := -INF
		for q: Vector3 in meta["rim"]:
			var p := xf * q
			gap = maxf(gap, p.y - float(region.call("height_at", p.x, p.z)))
		hang += 1 if gap > 0.10 else 0
		once += 1 if gap + float(Scatter.seat_y(region, xf.basis, meta["sup"], xf.origin.x, xf.origin.z)["y"]) - Crag.DEEP * float(r["h"]) - xf.origin.y > 0.10 else 0
	ok("so is the lower edge of its front: one does not see under it", fronts > 500 and hang < 0.01 * fronts, "%d of %d stand open" % [hang, fronts])
	ok("  negative: let in by their lowest points alone, more than twice as many as may would, and five times as many as do", once > 0.02 * fronts and once > 5 * hang, "%d of them" % once)
	ok("and stands out of it", not up.is_empty() and up[up.size() / 10] > 0.9 and up[up.size() / 2] > 2.0, "cliffs %.1f m over the turf in the middle, %.1f to %.1f" % [up[up.size() / 2] if up else 0.0, up[0] if up else 0.0, up.back() if up else 0.0])
	ok("none on a wall, in running water or on a trail", steep > cos(deg_to_rad(62.0)) and wet == 0 and trail == 0, "steepest %.0f degrees, %d in water, %d on a trail" % [rad_to_deg(acos(steep)), wet, trail])
	# a yard round one that stands
	var c := _xz(W[W.size() / 2])
	var yard := Rect2(c - Vector2(60.0, 60.0), Vector2(120.0, 120.0))
	var inside := func(L: Array) -> int: return L.filter(func(r: Dictionary) -> bool: return yard.grow(float(r["r"]) * 0.7).has_point(_xz(r))).size()
	ok("none in a yard it is kept out of, nor half in it", int(inside.call(_plan(region, at_hr, Scatter.make_ctx(7, opt.merged({"keep_rects": [yard]}, true))))) == 0)
	ok("  negative: without the yard some stand there", int(inside.call(hr)) > 0, "%d" % inside.call(hr))

	_wayside(region, ctx)

	# WHAT THE SHADER IS TOLD comes through a single float
	var far_off := 0.0
	for r: Dictionary in hr.slice(0, 200):
		var o := _xz(r)
		var f := PackedFloat32Array([(r["custom"] as Color).b, (r["custom"] as Color).a])
		var up_ := 1.0 / sqrt(1.0 + pow((r["custom"] as Color).r, 2.0) + pow((r["custom"] as Color).g, 2.0))
		var bb: Array = Crag._box(ctx, r["geo"])
		var mid := (r["xf"] as Transform3D) * (Vector3(bb[0], bb[1], bb[2]) + 0.5 * Vector3(bb[3], bb[4], bb[5]))
		var soil: Color = (lie.call("row_at", mid.x, mid.z) as RefCounted).call("soil_of", up_)
		for i in 3:
			var v := fmod(floorf(f[0] / pow(256.0, i)), 256.0) / 255.0
			if lie.call("row_at", mid.x, mid.z) == lie.call("row_at", o.x, o.y):
				far_off = maxf(far_off, absf(v - sqrt(soil[i])))
		if f[1] != floorf(f[1]) or f[1] < 0.0 or f[1] > 65535.0:
			far_off = 1.0
	ok("the soil's colour and the rock's number come through in one float each", far_off < 0.01, "%.4f off at most" % far_off)

	# the streamer with nothing but the repo's own
	var s := Stream.new()
	anchor.add_child(s)
	s.setup(region, {"slope_shift": 0.15, "lie": lie, "seed": 7})
	s.plan_now(eye, eye)
	var st: Dictionary = s.stats
	var nodes := [0, 0]
	var seen := 0
	var tris := 0
	for h: Node in s.get_children():
		for m: Node in h.get_children():
			if m is MultiMeshInstance3D and str(((m.get_meta("krator_records") as Array)[0] as Dictionary)["cls"]) in ["crag", "ledge"]:
				nodes[1 if h.name.begins_with("Rocks_f") else 0] += 1
				var box := AABB()      # (a headless renderer gives no MultiMesh its box)
				for r: Dictionary in m.get_meta("krator_records"):
					box = AABB(r["at"], Vector3.ZERO) if box == AABB() else box.expand(r["at"])
				seen += 1 if box.get_center().distance_to(eye) < (m as MultiMeshInstance3D).visibility_range_end else 0
				tris += (m as MultiMeshInstance3D).multimesh.instance_count * ((m as MultiMeshInstance3D).multimesh.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	var blocks: int = (s.get("_blocks") as Dictionary).keys().filter(func(k: String) -> bool: return k.begins_with("f|")).size()
	ok("the streamer stands them out to 2.2 km without a licensed pack", int((st["by_class"] as Dictionary).get("crag", 0)) > 100 and blocks > 60, "%d pieces, %d far blocks" % [(st["by_class"] as Dictionary).get("crag", 0), blocks])
	ok("in few nodes", nodes[0] < 220 and nodes[1] <= 3 * blocks and seen < 240, "%d near and %d far on %d blocks, %d of them near enough to be drawn; %d million triangles if every one were drawn whole" % [nodes[0], nodes[1], blocks, seen, tris / 1000000])
	# solid: the hull of the wall nearest the walker, once the walker is there
	var w0: Dictionary = W[W.size() / 2]
	var at_w := Vector3(_xz(w0).x, 0.0, _xz(w0).y)
	s.plan_now(at_w, at_w)
	var hit := false
	for b: Node in s.get_children():
		if b is StaticBody3D:
			for cs: Node in b.get_children():
				var box := AABB(((cs as CollisionShape3D).shape as ConvexPolygonShape3D).points[0], Vector3.ZERO)
				for p in ((cs as CollisionShape3D).shape as ConvexPolygonShape3D).points:
					box = box.expand(p)
				hit = hit or (box.size.length() > 0.8 * float(w0["h"]) and Vector2(box.get_center().x, box.get_center().z).distance_to(_xz(w0)) < 0.5 * float(w0["r"]) + 1.0)
	ok("the walls near the walker are solid", hit, "%d hulls" % s.stats["shapes"])
	# the sides no scan shows
	var mats: Array = Cat._crag_mats.values()
	var wall := func() -> Array: return mats.map(func(m: ShaderMaterial) -> int: return int(m.get_shader_parameter("wall_at")))
	var bare: Array = wall.call()
	BiomeSoils.switch_on(region.get("mat_ground"), off)
	Cat.crag_walls(region.get("mat_ground"))
	var pics := mats[0].get_shader_parameter("soil_n") as Texture2DArray
	var grain: int = mats[0].get_shader_parameter("grain_at")
	var soils: Array = BiomeSoils.read(BiomeSoils.PACK + "soils.json")["soils"]
	ok("near by they have the grain of a picture that is made to repeat", mats.all(func(m: ShaderMaterial) -> bool: return m.get_shader_parameter("grain_at") == grain)
		and grain >= 0 and soils[grain]["id"] == "granite" and mats[0].get_shader_parameter("soil_c") is Texture2DArray, "layer %d" % grain)
	if OS.get_cmdline_user_args().has("--no-wide-ground"):
		ok("--no-wide-ground: their blind sides keep that grain and no more", wall.call().all(func(n: int) -> bool: return n == -1))
	else:
		ok("their blind sides wear the land's own wall of scans", mats.size() == 6 and pics != null and wall.call().all(func(n: int) -> bool: return n >= 0 and n < pics.get_layers()), "layer %s of %d" % [wall.call(), pics.get_layers() if pics else 0])
		ok("  negative: not where the ground is not drawn by the biomes' soils", bare.all(func(n: int) -> bool: return n == -1), str(bare))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
