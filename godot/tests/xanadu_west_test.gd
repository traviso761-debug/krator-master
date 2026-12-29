extends SceneTree
## GREATER XANADU'S WEST EXPANSION (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md): the Rift, the rift rim, the Labyrinth,
## the Copper Glacier and Firebliss on the drawn ground (tools/bake_west_expansion.py, merged into godot/data/xanadu-drawn),
## their stations built by their own builders (xanadu/xa_west_sites.gd), the regions' rocks (xanadu/xa_west_rocks.gd) and
## their wildflowers (xanadu/xa_west.gd, krator/wildflowers/wildflowers.gd). Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_west_test.gd '--' --drawn --no-grass --start=-22243,-6921
## Checks, each with a negative:
##   - the expansion is merged, the SE expansion is still there, and every west tile streams its 16 m ground
##   - the ground is one ground across the seams with the tiles that were there (Greater Xanadu's, the SE expansion's) and
##     between the new tiles; with --soils, no edge on one with the land's shapes on it either (seam_edges.gd)
##   - the Rift's floor lies under its rims
##   - one level a lake, every lake row over its bed
##   - every station is placed (28), none missing, each built something, and what each built stands by its ground
##   - the Labyrinth's pit: its wall climbs to the cliff it is dug into, its tarn is one water, the region's
##   - the regions' rocks: none floating, none on a face steeper than 34 deg, none in water or in a station's box
##   - the wildflowers: the Rift alien, the Labyrinth the meadow's, Firebliss red, orange and yellow only, the rim both,
##     the Copper Glacier and Greater Xanadu's own ground none from this expansion
##   - every pin of the plan lies on baked ground

const XaWest := preload("res://xanadu/xa_west.gd")
const KNOWN_EMPTY := ["firebliss:glass"]
const N_STATIONS := 28
const ELEMENT_TOL := 60.0            # metres: a built node's origin from the drawn ground under it (see _audit_stations)

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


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
	if frame < 3:
		return false
	var ws: Node = scene.get("west_sites")
	var region: RefCounted = scene.get("region")
	if (ws == null or (ws.get("records") as Array).is_empty()) and frame < 900:
		return false
	# the plants' library is read on a worker; the wildflower layer is made when it is adopted
	var fl0: Node = scene.get("flora")
	# (by the clock, not by frames: a headless frame is shorter than a millisecond, and the read took longer than 20,000 of them here)
	if fl0 != null and bool(fl0.call("loading")) and Time.get_ticks_msec() < 1500000:
		return false
	_audit(region, ws)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _sx(region: RefCounted, sx: float, sz: float) -> Vector2:
	return region.call("sphere_to_scene", sx, sz)


func _h_sphere(region: RefCounted, sx: float, sz: float) -> float:
	var p := _sx(region, sx, sz)
	return float(region.call("height_at", p.x, p.y))


## whether the ground at a drawn place is a river's cut, its bed or the bank it dug: what river_h leaves of a ground far above
func _dug(region: RefCounted, sx: float, sz: float) -> bool:
	var p := _sx(region, sx, sz)
	return float(region.call("river_h", p.x, p.y, 1.0e6)) <= float(region.call("height_at", p.x, p.y)) + 0.1


func _audit(region: RefCounted, ws: Node) -> void:
	ok("the open world is up on the drawn ground (run with '--' --drawn)", region != null)
	if region == null:
		return
	var idx: Dictionary = region.get("idx")
	var we: Dictionary = idx.get("west_expansion", {})
	ok("the expansion is merged into the drawn index (python openworld/xanadu-sphere/tools/bake_west_expansion.py)", not we.is_empty())
	if we.is_empty():
		return
	var tsz: float = float((idx["tile"] as Dictionary)["size"])
	var have := {}
	for t_v: Variant in (idx["tile"] as Dictionary)["list"]:
		have[Vector2i(int(t_v[0]), int(t_v[1]))] = true
	var mine := {}
	for t_v: Variant in (we["tiles"] as Array):
		mine[Vector2i(int(t_v[0]), int(t_v[1]))] = true
	var se: Dictionary = idx.get("se_expansion", {})
	var se_in := 0
	for t_v: Variant in (se.get("tiles", []) as Array):
		se_in += 1 if have.has(Vector2i(int(t_v[0]), int(t_v[1]))) and not mine.has(Vector2i(int(t_v[0]), int(t_v[1]))) else 0
	ok("the SE expansion is still merged beside it, none of its tiles taken", not se.is_empty() and se_in == (se.get("tiles", []) as Array).size(), "%d tiles" % se_in)

	# 1. every west tile streams
	var dark: Array = []
	for t: Vector2i in mine.keys():
		var c := _sx(region, (float(t.x) + 0.5) * tsz, (float(t.y) + 0.5) * tsz)
		var td: Dictionary = region.call("_tile", t.x, t.y)
		var hs := float(region.call("height_at", c.x, c.y)) if not td.is_empty() else NAN
		if not is_finite(hs):
			dark.append(str(t))
	ok("every west tile streams its 16 m ground", mine.size() >= 10 and dark.is_empty(), "%d tiles, without ground: %s" % [mine.size(), str(dark)])
	var far_t := Vector2i(int((idx["tile"] as Dictionary)["i"][0]) - 3, -5)
	ok("  negative: a tile 48 km west of the box is not baked", not have.has(far_t))

	# 2. the seams (the SE expansion's rule: tests/xanadu_bowl_se_test.gd)
	var worst := {"fixed": -INF, "new": -INF}
	var worst_at := {"fixed": "", "new": ""}
	var n_seam := {"fixed": 0, "new": 0}
	var n_dug := {"fixed": 0, "new": 0}
	var neg_gap := 0.0
	var seams: Array = []
	region.call("laying_out", true)          # (the bake's own ground: the land's shapes bank as steeply as this rule's steps anywhere)
	for t: Vector2i in mine.keys():
		for nb: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			var o := t + nb
			if not have.has(o):
				continue
			var kind := "new" if mine.has(o) else "fixed"
			for k: int in 32:
				var u := (float(k) + 0.5) / 32.0 * tsz
				var sx: float
				var sz: float
				var d := Vector2(nb)
				if nb.x != 0:
					sx = float(t.x + maxi(nb.x, 0)) * tsz
					sz = float(t.y) * tsz + u
				else:
					sx = float(t.x) * tsz + u
					sz = float(t.y + maxi(nb.y, 0)) * tsz
				seams.append([sx, sz, d])
				var a := _h_sphere(region, sx - d.x * 8.0, sz - d.y * 8.0)
				var b := _h_sphere(region, sx + d.x * 8.0, sz + d.y * 8.0)
				var a2 := _h_sphere(region, sx - d.x * 24.0, sz - d.y * 24.0)
				var b2 := _h_sphere(region, sx + d.x * 24.0, sz + d.y * 24.0)
				var beside := maxf(absf(a - a2), absf(b2 - b))
				var step := absf(b - a) - beside - 1.0 - (0.25 * beside if kind == "new" else 0.0)
				n_seam[kind] += 1
				# (a bed falls in steps of its own, on a seam as anywhere: there the step is the river's. Printed, and few)
				if step > 0.0 and (_dug(region, sx - d.x * 8.0, sz - d.y * 8.0) or _dug(region, sx + d.x * 8.0, sz + d.y * 8.0)):
					n_dug[kind] += 1
					print("  a river's bed on a seam at %.0f,%.0f: %.1f vs %.1f, beside %.1f" % [sx, sz, a, b, beside])
				elif step > float(worst[kind]):
					worst[kind] = step
					worst_at[kind] = "%s|%s at %.0f,%.0f: %.1f vs %.1f, beside %.1f" % [str(t), str(o), sx, sz, a, b, beside]
				neg_gap = maxf(neg_gap, absf(_h_sphere(region, sx + d.x * 1000.0, sz + d.y * 1000.0) - _h_sphere(region, sx - d.x * 1000.0, sz - d.y * 1000.0)))
	ok("the ground is one ground across the seams with the tiles that were there", int(n_seam["fixed"]) > 100 * int(n_dug["fixed"]) and float(worst["fixed"]) <= 0.0,
		"%d samples, worst excess %.2f m (%s)" % [n_seam["fixed"], worst["fixed"], worst_at["fixed"]])
	ok("the ground is one ground across the seams between the expansion's own tiles", int(n_seam["new"]) > 100 * int(n_dug["new"]) and float(worst["new"]) <= 0.0,
		"%d samples, worst excess %.2f m (%s)" % [n_seam["new"], worst["new"], worst_at["new"]])
	ok("  negative: points 2 km apart across the seams do differ", neg_gap > 5.0, "%.0f m" % neg_gap)
	region.call("laying_out", false)
	if region.get("land_shape") != null:
		var e: Dictionary = preload("res://tests/seam_edges.gd").look(seams, func(x: float, z: float) -> float: return _h_sphere(region, x, z))
		ok("nor is there an edge on a seam with the land's shapes on it", int(e["n"]) > 0 and float(e["worst"]) <= 0.0, "%d places, the worst %.2f m (%s)" % [e["n"], e["worst"], e["at"]])
		var some: float = (e["least"] as Array)[int(0.95 * int(e["n"]))]
		ok("  negative: with one side of every seam a metre higher or lower, 19 of 20 are caught", some < 1.0, "19 of 20 from %.2f m on" % some)

	# 3. the Rift's floor under its rims
	var pins: Dictionary = we.get("pins", {})
	var hp := func(id: String) -> float:
		var p: Dictionary = pins.get(id, {})
		if p.is_empty():
			return NAN
		return _h_sphere(region, float(p["drawn"][0]), float(p["drawn"][1]))
	var h_floor: float = hp.call("station:rift:floor")
	var h_ledge: float = hp.call("station:riftrim:escarpment")
	var h_lakes: float = hp.call("station:riftrim:lakes")
	var h_barr: float = hp.call("station:riftrim:barrens")
	var rim_lo := minf(h_ledge, minf(h_lakes, h_barr))
	ok("the Rift's floor lies 400 m and more (drawn) under its rims' stations", is_finite(h_floor) and is_finite(rim_lo) and rim_lo - h_floor > 400.0,
		"the floor %.0f, the escarpment %.0f, the lakes %.0f, the barrens %.0f m drawn" % [h_floor, h_ledge, h_lakes, h_barr])
	ok("  negative: the same test with the two swapped fails", not (h_floor - rim_lo > 400.0))

	# 4. one level a lake
	var rows: Array = []
	for L_v: Variant in (idx.get("lakes", []) as Array):
		if str((L_v as Dictionary).get("id", "")).begins_with("gxw."):
			rows.append(L_v)
	var n_lk := rows.size()
	var dry := 0
	for L: Dictionary in rows:
		if _h_sphere(region, float(L["x"]), float(L["z"])) > float(L["level"]) + 2.0:
			dry += 1
	var lv := PackedFloat32Array()
	for L: Dictionary in rows:
		lv.append(float(L["level"]))
	var groups := _water_groups(rows)
	var split := _level_splits(groups, rows, lv)
	var multi := 0
	var lifted_caught := 0
	for g: Array in groups:
		if g.size() < 2:
			continue
		multi += 1
		var lv2 := lv.duplicate()
		lv2[int(g[0])] += 5.0
		if not _level_splits([g], rows, lv2).is_empty():
			lifted_caught += 1
	ok("one level a lake: the touching rows of each water share one level", n_lk > 0 and split.is_empty(),
		"%d rows in %d waters (%d of more than one row), split: %s" % [n_lk, groups.size(), multi, str(split.slice(0, 6))])
	ok("  negative: one row of each water lifted 5 m is caught", multi > 0 and lifted_caught == multi, "%d of %d" % [lifted_caught, multi])
	ok("the expansion's lake rows stand over their beds", dry <= maxi(2, n_lk / 50), "%d of %d over dry ground at their centre" % [dry, n_lk])

	# 5. the stations
	ok("the west expansion's stations are mounted (xanadu/xa_west_sites.gd)", ws != null)
	if ws != null:
		_audit_stations(region, ws)
		_audit_pit(region, ws, idx)

	# 6. the rocks
	_audit_rocks(region, ws)

	# 7. the wildflowers
	_audit_flowers(region, pins)

	# 7b. the surface: ice, lava, the Rift's own plants, the stations' edges, the lakes' sheets, the far land
	_audit_surface(region, ws, idx, we)

	# 8. the pins
	var off: Array = []
	var n_pin := 0
	for pid: String in pins.keys():
		var p: Dictionary = pins[pid]
		var dr: Array = p["drawn"]
		var t := Vector2i(floori(float(dr[0]) / tsz), floori(float(dr[1]) / tsz))
		n_pin += 1
		if not have.has(t) or not is_finite(_h_sphere(region, float(dr[0]), float(dr[1]))):
			off.append(pid)
	ok("every pin of the plan lies on baked ground", n_pin >= 60 and off.is_empty(), "%d pins, off %s" % [n_pin, str(off)])
	if ws != null:
		for nt: Variant in ws.get("notes"):
			print("  note: ", nt)


func _audit_stations(region: RefCounted, ws: Node) -> void:
	var placed: Dictionary = ws.get("placed")
	ok("every station is placed (%d) and none missing" % N_STATIONS, int(placed.get("stations", 0)) == N_STATIONS and (ws.get("missing") as Array).is_empty(),
		"%s, missing %s" % [str(placed), str(ws.get("missing"))])
	var looks: Dictionary = ws.get("looks")
	var frames: Dictionary = ws.get("frames")
	var empty: Array = []
	var under_water: Array = []
	for key: String in looks.keys():
		var look: Node3D = looks[key]
		var n_mesh := look.find_children("*", "MeshInstance3D", true, false).size() + look.find_children("*", "MultiMeshInstance3D", true, false).size()
		# Firebliss's glass flow has nothing of mvg_region_look.gd's but its trees, which stand only under
		# KRATOR_LPLANT_FIREBLISS (PLAN-WEST-EXPANSION.md section 3): its look is rightly empty
		if n_mesh < 3 and not KNOWN_EMPTY.has(key):
			empty.append("%s (%d)" % [key, n_mesh])
		# the station's own point is dry (a pin in a lake: the SE basins' finding), unless its page's point is in its own tarn
		var dp: Vector2 = (frames[key] as Dictionary)["drawn_point"]
		var L: Dictionary = region.call("lake_at", dp.x, dp.y)
		if not L.is_empty() and not str(L["id"]).begins_with("gxw.tarn."):
			under_water.append(key)
	ok("every station's builder built something", not looks.is_empty() and empty.is_empty(), "%d looks, empty: %s" % [looks.size(), str(empty)])
	ok("no station's pin stands in a lake", under_water.is_empty(), str(under_water))
	# what each builder put down: every placed node (a transform of its own, not at its look's zero) within ELEMENT_TOL of
	# the drawn ground under it. The builders seat by their sampler, which is the drawn ground less the look's lift, so a
	# node far off the ground is one a builder set at a page height the drawn ground does not have
	var els: Array = ws.call("elements")
	var n_el := 0
	var bad: Array = []
	var caught := 0
	var offs := PackedFloat32Array()
	for e: Array in els:
		var nd: Node3D = e[2]
		if nd == null or not is_instance_valid(nd) or nd.position == Vector3.ZERO:
			continue
		var q: Vector3 = (ws as Node3D).to_local(nd.global_position)
		var g := float(region.call("height_at", q.x, q.z))
		if not is_finite(g):
			continue
		n_el += 1
		offs.append(q.y - g)
		if absf(q.y - g) > ELEMENT_TOL:
			bad.append("%s/%s %+.0f" % [e[0], e[1], q.y - g])
		if absf(q.y + 4.0 * ELEMENT_TOL - g) > ELEMENT_TOL:
			caught += 1
	offs.sort()
	var note := "min %+.1f, median %+.1f, max %+.1f m" % [offs[0], offs[offs.size() / 2], offs[-1]] if not offs.is_empty() else "-"
	ok("what the stations' builders placed stands by the drawn ground", n_el > 40 and bad.size() <= n_el / 50, "%d nodes (%s), off: %d %s" % [n_el, note, bad.size(), str(bad.slice(0, 14))])
	ok("  negative: each lifted %d m is caught" % int(4.0 * ELEMENT_TOL), caught == n_el, "%d of %d" % [caught, n_el])
	# each look's lift is the drawn ground less its page's ground: its page reference point reads the page height back
	var lift_bad: Array = []
	for key: String in frames.keys():
		var F: Dictionary = frames[key]
		if not F.has("ref") or not bool(F.get("ref_inside", false)) or key == "labyrinth:pits":
			continue
		var rp: Vector2 = F["ref"]
		var back := float(ws.call("ground_local", key, rp.x, rp.y))
		var cut := float(F["ref_page_h"]) - back
		var ro: Vector2 = F["origin"]
		# (the rivers' beds are dug after the looks are lifted: a view that stands in one reads its bed)
		if cut > 0.5 and cut < 4.0 and bool(region.call("in_river", rp.x + ro.x, rp.y + ro.y, 2.0)):
			print("  %s: its view's point is in a river's bed, %.1f m down" % [key, cut])
			continue
		if absf(back - float(F["ref_page_h"])) > 0.5:
			lift_bad.append("%s %.1f vs %.1f" % [key, back, float(F["ref_page_h"])])
	ok("each look is lifted so its page's ground at its hero view is the drawn ground there", lift_bad.is_empty(), str(lift_bad))


## the Labyrinth's pit (xa_west_sites.gd TARNS): dug into the foot of a cliff, beside a lake the bake drew over the beck that feeds it
func _audit_pit(region: RefCounted, ws: Node, idx: Dictionary) -> void:
	var pits: Array = (region.get("basins") as Array).filter(func(b: Dictionary) -> bool: return b.has("wall"))
	ok("the Labyrinth's pit is dug with a wall", pits.size() == 1, "%d" % pits.size())
	if pits.size() != 1:
		return
	var B: Dictionary = pits[0]
	var c: Vector2 = B["c"]
	var off: Vector2 = region.get("off")
	var plain := B.duplicate()
	plain.erase("wall")
	plain["out"] = B["held"]
	var steep := 0.0
	var drop := 0.0
	for k in 96:
		var u := Vector2.from_angle(TAU * float(k) / 96.0)
		var h0 := float(region.call("height_at", c.x + u.x * float(B["r"]), c.y + u.y * float(B["r"])))
		for d in range(int(B["r"]) + 2, int(B["out"]) + 40, 2):
			var h := float(region.call("height_at", c.x + u.x * float(d), c.y + u.y * float(d)))
			steep = maxf(steep, absf(h - h0) * 0.5)
			h0 = h
		var e := c + u * (float(B["held"]) - 0.1)
		drop = maxf(drop, float(region.call("_region_h", e.x + off.x, e.y + off.y, 0)) - float((region.get_script() as GDScript).call("basin_h", plain, e.x, e.y)))
	ok("its wall climbs until it meets the ground, nowhere plumb", steep < 6.0, "at the steepest %.1f m a metre" % steep)
	ok("  negative: its plain bank ends under a plumb drop", drop > 60.0, "%.0f m" % drop)
	var tarn: Dictionary = region.call("lake_at", c.x, c.y)
	var level := float(tarn.get("level", INF))
	var low := 0
	var beck := 0
	var over: Array = []
	for j in range(-14, 15):
		for i in range(-14, 15):
			var q := c + Vector2(float(i), float(j)) * 16.0
			# (the beck's bed at its mouth does: it runs in there, on the bake's own cells, two either side of its line)
			if q.distance_to(c) > float(B["r"]) + 1.0 and float(region.call("height_at", q.x, q.y)) < level:
				if _by_river(idx, q + off, 32.0):
					beck += 1
				else:
					low += 1
	for R: Dictionary in region.get("region_lakes"):
		var b: Array = R["box"]
		if float(R["level"]) > level + 1.0 and Vector2(clampf(c.x, b[0], b[2]), clampf(c.y, b[1], b[3])).distance_to(c) < float(B["out"]) + 32.0:
			over.append(R["id"])
	ok("its tarn is the region's water, held by its bank", str(tarn.get("id", "")) == "gxw.tarn.pits" and low == 0, "level %.1f, %d points under it past its shore, and %d in the beck's mouth" % [level, low, beck])
	ok("no other water stands over it, as far as the dig goes", over.is_empty(), str(over))
	var baked := 0
	# (this land's own index, as it was read. bake_natural_land.py dries the lake where the pit's ground is held; its far strips, 413 m off and
	# more, are left at the edge of the dig, and nobody saw them while the game and this check looked within the tarn's own shore: 2026-12-25)
	for R2: Dictionary in idx["lakes"]:
		var b2: Array = R2["box"]
		if float(R2["level"]) > level + 1.0 and Vector2(clampf(c.x + off.x, b2[0], b2[2]), clampf(c.y + off.y, b2[1], b2[3])).distance_to(c + off) < float(B["out"]) + 32.0:
			baked += 1
	ok("  negative: the bake's lake does", baked > 0, "%d rows" % baked)
	var look: Node3D = (ws.get("looks") as Dictionary).get("labyrinth:pits")
	var sheet := look.find_child("PitTarnGroundedWater", true, false) as Node3D if look != null else null
	ok("the look's own sheet lies at that level, not drawn twice", sheet != null and not sheet.visible
		and absf(level - float(((ws.get("frames") as Dictionary)["labyrinth:pits"] as Dictionary)["dy"]) - float(sheet.get_meta("krator")["level"])) < 0.01)


## whether a river of the drawn index runs within r of a drawn place
static func _by_river(idx: Dictionary, p: Vector2, r: float) -> bool:
	for R: Dictionary in idx["rivers"]:
		var P: Array = R["pts"]
		for i in range(1, P.size()):
			var a := Vector2(P[i - 1][0], P[i - 1][1])
			if absf(a.x - p.x) < 400.0 and absf(a.y - p.y) < 400.0 and Geometry2D.get_closest_point_to_segment(p, a, Vector2(P[i][0], P[i][1])).distance_to(p) < r:
				return true
	return false


func _audit_rocks(region: RefCounted, ws: Node) -> void:
	var wr: Node3D = scene.get("west_rocks")
	ok("the west expansion's rocks are mounted (xanadu/xa_west_rocks.gd)", wr != null)
	if wr == null or ws == null:
		return
	# a ring of cells laid at a point 900 m off one station of each kit (outside its box)
	var frames: Dictionary = ws.get("frames")
	var n_rock := 0
	var floating: Array = []
	var steep: Array = []
	var wet: Array = []
	var boxed: Array = []
	var lifted := 0
	var by_code := {}
	var keeps: Array = wr.get("keep_rects")
	for key: String in ["rift:floor", "riftrim:gorge", "labyrinth:paddocks", "copperglacier:icefield", "firebliss:glen"]:
		if not frames.has(key):
			continue
		var dp: Vector2 = (frames[key] as Dictionary)["drawn_point"]
		wr.call("settle_at", dp + Vector2(900.0, 300.0))
	for mmi_n: Node in wr.find_children("WestRockMM_*", "MultiMeshInstance3D", true, false):
		var mmi := mmi_n as MultiMeshInstance3D
		var ab := mmi.multimesh.mesh.get_aabb()
		var xfs: Array = mmi.get_meta("xforms", [])
		for i: int in xfs.size():
			var xf := xfs[i] as Transform3D
			var q := xf.origin
			var sc := xf.basis.get_scale()
			var bottom := q.y + ab.position.y * sc.y
			var r := maxf(sc.x, sc.z) * 0.5
			var lo := float(region.call("height_at", q.x, q.z))
			for co: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
				lo = minf(lo, float(region.call("height_at", q.x + co.x, q.z + co.y)))
			n_rock += 1
			if bottom > lo + 0.10:
				floating.append("%.0f,%.0f %+.2f" % [q.x, q.z, bottom - lo])
			if bottom + sc.y * ab.size.y > lo + 0.10:
				lifted += 1
			var e := 3.0
			var gx := (float(region.call("height_at", q.x + e, q.z)) - float(region.call("height_at", q.x - e, q.z))) / (2.0 * e)
			var gz := (float(region.call("height_at", q.x, q.z + e)) - float(region.call("height_at", q.x, q.z - e))) / (2.0 * e)
			var sl := rad_to_deg(atan(sqrt(gx * gx + gz * gz)))
			if sl > 34.5:
				steep.append("%.0f,%.0f %.0f deg" % [q.x, q.z, sl])
			if not (region.call("lake_at", q.x, q.z) as Dictionary).is_empty():
				wet.append("%.0f,%.0f" % [q.x, q.z])
			for rc_v: Variant in keeps:
				if (rc_v as Rect2).has_point(Vector2(q.x, q.z)):
					boxed.append("%.0f,%.0f" % [q.x, q.z])
			var sp: Vector2 = region.call("scene_to_sphere", q.x, q.z)
			var cd := XaWest.code_at(sp.x, sp.y)
			by_code[cd] = int(by_code.get(cd, 0)) + 1
	var st: Dictionary = wr.get("stats")
	ok("the regions' rocks sit in the drawn ground (none floating)", n_rock > 200 and floating.is_empty(), "%d rocks by region %s, floating %d: %s" % [n_rock, str(by_code), floating.size(), str(floating.slice(0, 6))])
	ok("  negative: each rock lifted by its own height is caught", lifted == n_rock, "%d of %d" % [lifted, n_rock])
	ok("no rock rests on a face steeper than 34 deg", steep.is_empty(), "%d: %s" % [steep.size(), str(steep.slice(0, 6))])
	ok("  negative: candidates on steeper faces were met and turned away", int(st.get("rejected_steep", 0)) > 0, "%d turned away" % int(st.get("rejected_steep", 0)))
	ok("no rock stands in a lake or in a station's box", wet.is_empty() and boxed.is_empty(), "wet %s, boxed %s" % [str(wet.slice(0, 4)), str(boxed.slice(0, 4))])
	ok("rocks stand in three and more of the five regions round the sampled stations", by_code.size() >= 3, str(by_code))


func _audit_flowers(region: RefCounted, pins: Dictionary) -> void:
	ok("the region mask is read (xanadu/xa_west.gd)", XaWest.load_mask(region.get("idx")))
	# by region: every mask cell's palette
	var want := {XaWest.RIFT: ["alien"], XaWest.LABYRINTH: ["meadow"], XaWest.FIREBLISS: ["fire"], XaWest.RIM: ["alien", "meadow"], XaWest.COPPER: [""]}
	var seen := {}
	var wrong := 0
	var bx := XaWest.box()
	var n := 0
	for j in range(0, int(bx.size.y / 256.0), 3):
		for i in range(0, int(bx.size.x / 256.0), 3):
			var sx := bx.position.x + (float(i) + 0.5) * 256.0
			var sz := bx.position.y + (float(j) + 0.5) * 256.0
			var cd := XaWest.code_at(sx, sz)
			if cd == XaWest.NONE:
				continue
			for v: float in [0.2, 0.8]:
				var pal := XaWest.palette_at(sx, sz, v)
				n += 1
				if not (want[cd] as Array).has(pal):
					wrong += 1
				if not seen.has(cd):
					seen[cd] = {}
				(seen[cd] as Dictionary)[pal] = true
	ok("the flowers by region: the Rift alien, the Labyrinth the meadow's, Firebliss fire, the rim both, the Copper Glacier none",
		n > 500 and wrong == 0 and seen.size() == 5 and (seen.get(XaWest.RIM, {}) as Dictionary).size() == 2, "%d samples, %d wrong, seen %s" % [n, wrong, str(seen)])
	var erehwon: Vector2 = region.call("scene_to_sphere", 0.0, 0.0)
	ok("  negative: Erehwon's own ground takes no palette from this expansion", XaWest.palette_at(erehwon.x, erehwon.y, 0.2) == "")
	# the palettes themselves: laid on flat ground, every fire flower red, orange or yellow; no alien flower in those hues or green
	var WF: Script = load("res://krator/wildflowers/wildflowers.gd")
	var hues := {}
	for pal: String in ["fire", "alien", "meadow"]:
		var w: Node3D = WF.new()
		var pname := pal
		w.call("configure", {"layout": "clusters", "coverage": 0.14, "palette_fn": func(_x: float, _z: float) -> String: return pname})
		w.call("setup", 7, Vector2.ZERO, 40.0, func(_x: float, _z: float) -> float: return 0.0)
		var R: Dictionary = w.call("_compute", Vector2.ZERO)
		var hs := PackedFloat32Array()
		for buf_k: String in ["heads", "spikes"]:
			var b: PackedFloat32Array = R[buf_k]
			for q in range(0, b.size(), 16):
				var c := Color(b[q + 12], b[q + 13], b[q + 14]).linear_to_srgb()
				if c.s > 0.25:
					hs.append(c.h)
		hues[pal] = hs
		w.free()
	var fire_bad := 0
	for h: float in hues["fire"]:
		if h > 0.16 and h < 0.97:
			fire_bad += 1
	var alien_bad := 0
	for h: float in hues["alien"]:
		if h < 0.44 or h > 0.86:
			alien_bad += 1
	var meadow_fire := 0
	for h: float in hues["meadow"]:
		if h > 0.16 and h < 0.97:
			meadow_fire += 1
	ok("Firebliss's flowers are red, orange and yellow only", (hues["fire"] as PackedFloat32Array).size() > 300 and fire_bad == 0, "%d flowers, %d of another hue" % [(hues["fire"] as PackedFloat32Array).size(), fire_bad])
	ok("the Rift's flowers are none of the meadow's hues (teal to violet only, no green)", (hues["alien"] as PackedFloat32Array).size() > 300 and alien_bad == 0, "%d flowers, %d of another hue" % [(hues["alien"] as PackedFloat32Array).size(), alien_bad])
	ok("  negative: the meadow's own palette does hold other hues (its magenta spikes)", meadow_fire > 0, "%d" % meadow_fire)
	var fl: Node = scene.get("flora")
	if fl != null:
		# the plants' library is read on a worker and the wildflower layer made when it is adopted: wait for it
		fl.call("settle")
	ok("the open world's wildflower layer is up for the west regions", fl != null and fl.get("wildflowers") != null)


func _audit_surface(region: RefCounted, ws: Node, idx: Dictionary, we: Dictionary) -> void:
	XaWest.load_mask(idx)
	ok("the surface and lava masks are read", XaWest.surf != null and XaWest.lava != null)
	if XaWest.surf == null or XaWest.lava == null:
		return
	var m: ShaderMaterial = region.get("mat_ground")
	ok("the ground's shader has them (es_ground.gdshader west_*)", m != null and float(m.get_shader_parameter("west_on")) == 1.0 and m.get_shader_parameter("west_mask") is Texture2D)
	# nothing grows on ice or lava
	var fl: Node = scene.get("flora")
	var ice_pts: Array = []
	var open_pts: Array = []
	var bx := XaWest.box()
	for j in range(0, int(bx.size.y / 512.0), 2):
		for i in range(0, int(bx.size.x / 512.0), 2):
			var p := bx.position + (Vector2(i, j) + Vector2(0.5, 0.5)) * 512.0
			var cd := XaWest.code_at(p.x, p.y)
			var ic := XaWest.surface_at(p.x, p.y).g
			if ic > 0.6:
				ice_pts.append(p)
			elif cd == XaWest.RIFT and ic < 0.01:
				open_pts.append(p)
	var on_ice := 0
	for p: Vector2 in ice_pts:
		var q := _sx(region, p.x, p.y)
		if not bool(fl.call("_west_barren", q.x, q.y)) or str(fl.call("_west_tree", q.x, q.y, 0.0, 0.3, {"sl": 0.05, "temp": 12.0})) != "" \
				or str(fl.call("_west_cluster", q.x, q.y, 0.0, 0.3, {"sl": 0.05, "temp": 12.0})) != "":
			on_ice += 1
	ok("no tree, bush or flower is let on the ice", ice_pts.size() > 20 and on_ice == 0, "%d points on ice, %d let" % [ice_pts.size(), on_ice])
	var lx: Array = we["lava"]["line"]
	var lm: Array = lx[lx.size() / 2]
	ok("  nor on the lava", XaWest.barren(float(lm[0]), float(lm[1])))
	var off_ice := 0
	for p: Vector2 in open_pts:
		off_ice += 0 if XaWest.barren(p.x, p.y) else 1
	ok("  negative: the Rift's open ground is not barren", open_pts.size() > 20 and off_ice == open_pts.size(), "%d of %d" % [off_ice, open_pts.size()])
	# the Rift grows the Rift's own
	if not (fl.get("_rift_lend") as Dictionary).is_empty():
		fl.call("_merge_rift")
	var rs: Dictionary = fl.get("rift_stats")
	ok("the Rift's stations lent the open country their plants", int(rs.get("protos", 0)) > 20, str(rs))
	var own: Array = (fl.get("RIFT_FLOOR") as Array) + (fl.get("RIFT_CLOUD") as Array)
	var kinds := {}
	var strange := 0
	var inner := 0
	for p: Vector2 in open_pts:
		# the plants' border wavers by up to 200 m each way (xa_flora._rift_w): only points with the Rift all round them count
		var inside := true
		for dj in range(-2, 3):
			for di in range(-2, 3):
				inside = inside and XaWest.code_at(p.x + di * 100.0, p.y + dj * 100.0) == XaWest.RIFT
		if not inside:
			continue
		inner += 1
		var q := _sx(region, p.x, p.y)
		for t: float in [10.0, 28.0]:
			for u2: float in [0.1, 0.8]:
				var sp := str(fl.call("_west_tree", q.x, q.y, 0.0, u2, {"sl": 0.05, "temp": t, "rain": 900.0}))
				kinds[sp] = true
				if not own.has(sp):
					strange += 1
				var cl := str(fl.call("_west_cluster", q.x, q.y, 0.0, u2, {"sl": 0.05, "temp": t, "rain": 900.0}))
				if not cl.begins_with("rf_"):
					strange += 1
	ok("the Rift's open country grows the Rift's own trees and undergrowth only", inner > open_pts.size() / 2 and kinds.size() >= 6 and strange == 0, "%s, %d strange, %d of %d points inside its border" % [str(kinds.keys()), strange, inner, open_pts.size()])
	ok("  negative: Erehwon's country is left to its climate", str(fl.call("_west_tree", 0.0, 0.0, 0.0, 0.3, {"sl": 0.05, "temp": 20.0})) == "?")
	# the lava's meshes
	var wl: Node3D = scene.get("west_lava")
	var st: Dictionary = wl.get("stats") if wl != null else {}
	ok("the vent's lake and flow are built", int(st.get("lake_cells", 0)) > 100 and int(st.get("flow_cells", 0)) > 300, str(st))
	if wl != null and wl.get("flow") != null:
		var V: PackedVector3Array = ((wl.get("flow") as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var bad := 0
		var caught := 0
		var in_crater := 0
		for v: Vector3 in V:
			in_crater += 1 if Vector2(v.x, v.z).length() < 300.0 else 0
			var g := float(region.call("height_at", v.x + wl.position.x, v.z + wl.position.z))
			bad += 1 if v.y - g < 0.0 or v.y - g > 4.0 else 0
			caught += 1 if v.y + 5.0 - g > 4.0 else 0
		ok("the flow lies on the drawn ground", bad == 0, "%d of %d nodes off" % [bad, V.size()])
		ok("no flow is drawn inside the crater (the lake's soft edge once was, as a ring)", in_crater == 0, "%d nodes" % in_crater)
		ok("  negative: lifted 5 m it is caught", caught == V.size())
		var N: PackedVector3Array = ((wl.get("lake") as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		ok("the crater lake faces up and lies under its rim's spill", N[0].y > 0.99 and float(st["level"]) < float(we["lava"]["spill"]))
		# its shore is round, not the coarse floor's square on its corner, and stands over the ground within its rampart
		var LV: PackedVector3Array = ((wl.get("lake") as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var rn := int(wl.get("RAYS"))
		var r_lo := INF
		var r_hi := 0.0
		var sunk := 0
		for a: int in rn:
			var sv := LV[1 + 4 * rn + a]
			var rr := Vector2(sv.x - LV[0].x, sv.z - LV[0].z).length()
			r_lo = minf(r_lo, rr)
			r_hi = maxf(r_hi, rr)
			sunk += 1 if sv.y < float(region.call("height_at", sv.x + wl.position.x, sv.z + wl.position.z)) - 0.5 else 0
		ok("the crater lake is round and its shore stands clear of the ground", r_lo > 50.0 and r_hi / r_lo < 1.3 and sunk <= rn / 12, "%.0f to %.0f m, %d of %d sunk" % [r_lo, r_hi, sunk, rn])
		var vt: Array = we["lava"]["vent"]
		ok("no ice and no plant on the open vent's cone", XaWest.surface_at(float(vt[0]), float(vt[1])).g == 0.0 and XaWest.barren(float(vt[0]) + 300.0, float(vt[1])))
	# the stations' plants thin out at their edges
	if ws != null:
		ok("the stations' scatters are thinned at their pages' edges", int(ws.get("feathered")) > 500, "%d instances" % int(ws.get("feathered")))
		var b := Vector4(-400, -400, 400, 400)
		ok("  whole in the middle, none in a corner", float(ws.call("edge_keep", b, 0.0, 0.0)) == 1.0 and float(ws.call("edge_keep", b, 398.0, 398.0)) == 0.0)
	# the lakes drawn as sheets
	var sheets := {"gxw": 0, "gxse": 0, "xd": 0}
	for k_v: Variant in (region.get("_sheet_rows") as Dictionary).keys():
		var pre := str(k_v).split(".")[0]
		sheets[pre] = int(sheets.get(pre, 0)) + 1
	var fam := {}
	for L_v: Variant in (idx["lakes"] as Array):
		var a := str((L_v as Dictionary)["id"]).split(".")
		if a[0] == "gxw":
			fam[".".join(a.slice(0, 3))] = true
	ok("the west's lakes are drawn as sheets that follow the shore", int(sheets["gxw"]) > fam.size() / 2, "%s; %d west waters" % [str(sheets), fam.size()])
	ok("the far land reaches past the west tiles", float((idx["wide"]["box"] as Array)[0]) < bx.position.x)


## the waters: rows (lake strips, box [x0, z0, x1, z1]) that touch (their boxes overlap or meet within 1 m) are one water
func _water_groups(rows: Array) -> Array:
	var par := PackedInt32Array()
	par.resize(rows.size())
	for i: int in rows.size():
		par[i] = i
	var order: Array = range(rows.size())
	order.sort_custom(func(a: int, b: int) -> bool: return float(rows[a]["box"][1]) < float(rows[b]["box"][1]))
	for ii: int in order.size():
		var i: int = order[ii]
		var A: Array = rows[i]["box"]
		for kk: int in range(ii + 1, order.size()):
			var k: int = order[kk]
			var B: Array = rows[k]["box"]
			if float(B[1]) > float(A[3]) + 1.0:
				break
			if float(B[0]) <= float(A[2]) + 1.0 and float(A[0]) <= float(B[2]) + 1.0:
				var ra := _root(par, i)
				var rb := _root(par, k)
				if ra != rb:
					par[ra] = rb
	var g := {}
	for i: int in rows.size():
		var r := _root(par, i)
		if not g.has(r):
			g[r] = []
		(g[r] as Array).append(i)
	return g.values()


func _root(par: PackedInt32Array, x: int) -> int:
	while par[x] != x:
		x = par[x]
	return x


func _level_splits(groups: Array, rows: Array, lv: PackedFloat32Array) -> Array:
	var out: Array = []
	for g: Array in groups:
		var lo := INF
		var hi := -INF
		for i: int in g:
			lo = minf(lo, lv[i])
			hi = maxf(hi, lv[i])
		if hi - lo > 0.5:
			out.append("%s +%.1f m" % [rows[int(g[0])]["id"], hi - lo])
	return out
