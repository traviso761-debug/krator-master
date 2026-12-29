extends SceneTree
## GREATER XANADU'S SE EXPANSION (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md): the Bowl, the SE outer wall and the Stalker
## range and gate on the drawn ground (tools/bake_se_expansion.py, merged into godot/data/xanadu-drawn), and their seventeen
## stations built by their own builder (xanadu/xa_bowl_se_sites.gd). Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_bowl_se_test.gd '--' --drawn --no-grass --start=31125,-39588
## Checks, each with a negative:
##   - the expansion is merged and every one of its tiles streams (negative: a tile 48 km past the box is not baked)
##   - the ground is one ground across the seams with Greater Xanadu's own tiles (each step across a seam no more than the
##     ground's own step beside it, plus 1 m) (negative: two points 2 km apart across the same seam differ more); with --soils, no
##     edge on one with the land's shapes on it either (seam_edges.gd)
##   - the Bowl is a basin: its floor at Mantis's green pocket and Solta under the SE outer wall's crest by a kilometre and more
##     (drawn) (negative: the wall's own crest is not under itself)
##   - one level a lake: the touching rows of each water share one level, and every row stands over its bed at its centre
##     (negative: one row of each water lifted 5 m is caught)
##   - every station is placed (17), none missing, no mid or far massif left (negative: a planted massif is counted), and every
##     set piece, compound, cargo stage and hero rig stands on the drawn ground (negative: each lifted 4 m is caught)
##   - every near boulder of the stations (the felsenmeer) sits in the drawn ground, none floating (negative: each lifted 2 m)
##   - and whatever else a station stands up (terraces, plates, plumes, falls) lies on that ground too: Lake Vapora's shore hung 1.8 km
##     over it, at the height of its own page's lake, and the tarns' falls on mountains that are not there (negative: each lifted)
##   - every settlement, camp and trail-station pin of the plan lies on baked ground

const KRand := preload("res://tests/rand/krand.gd")
const CARAVAN_TOL := 1.6                    # a caravan's track is laid on the ground every 6 m: so far from it in between
const SEAT_TOL := 1.6
const N_STATIONS := 17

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
	var bs: Node = scene.get("bowl_se_sites")
	var region: RefCounted = scene.get("region")
	if (bs == null or (bs.get("records") as Array).is_empty()) and frame < 900:
		return false
	_audit(region, bs)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _sx(region: RefCounted, sx: float, sz: float) -> Vector2:
	return region.call("sphere_to_scene", sx, sz)


func _h_sphere(region: RefCounted, sx: float, sz: float) -> float:
	var p := _sx(region, sx, sz)
	return float(region.call("height_at", p.x, p.y))


func _audit(region: RefCounted, bs: Node) -> void:
	ok("the open world is up on the drawn ground (run with '--' --drawn)", region != null)
	if region == null:
		return
	var idx: Dictionary = region.get("idx")
	var se: Dictionary = idx.get("se_expansion", {})
	ok("the expansion is merged into the drawn index (python openworld/xanadu-sphere/tools/bake_se_expansion.py)", not se.is_empty())
	if se.is_empty():
		return
	var tsz: float = float((idx["tile"] as Dictionary)["size"])
	var have := {}
	for t_v: Variant in (idx["tile"] as Dictionary)["list"]:
		have[Vector2i(int(t_v[0]), int(t_v[1]))] = true

	# 1. every expansion tile streams: its centre has baked ground (the region's 16 m tile, not the wide layer)
	var dark: Array = []
	for t_v: Variant in (se["tiles"] as Array):
		var t := Vector2i(int(t_v[0]), int(t_v[1]))
		var c := _sx(region, (float(t.x) + 0.5) * tsz, (float(t.y) + 0.5) * tsz)
		var td: Dictionary = region.call("_tile", t.x, t.y)
		var hs := float(region.call("height_at", c.x, c.y)) if not td.is_empty() else NAN
		if not is_finite(hs):
			dark.append(str(t))
	ok("every expansion tile streams its 16 m ground", (se["tiles"] as Array).size() >= 10 and dark.is_empty(),
		"%d tiles, without ground: %s" % [(se["tiles"] as Array).size(), str(dark)])
	var far_t := Vector2i(int((idx["tile"] as Dictionary)["i"][1]) + 3, 0)
	ok("  negative: a tile 48 km past the box is not baked", not have.has(far_t))

	# 2. the seams, with Greater Xanadu's own tiles and between two new ones (each baked alone, met at their mean, their notches
	# relaxed: bake_se_expansion.py _relax_seams): the ground bends across one no more than it bends within 72 m on either side,
	# plus 1 m and a quarter of that. The bend, not the step: a gully that runs along a seam (Ricochet's worn faces) has a step
	# across it and level ground beside, and a steep slope steps everywhere; so read, smaller faults are caught too. That both tiles
	# hold the same heights on the edge they share is bake_natural_land.py --check's to prove
	var se_set := {}
	for t_v: Variant in (se["tiles"] as Array):
		se_set[Vector2i(int(t_v[0]), int(t_v[1]))] = true
	var worst := {"gx": -INF, "new": -INF}
	var worst_at := {"gx": "", "new": ""}
	var n_seam := {"gx": 0, "new": 0}
	var neg_gap := 0.0
	var least: Array[float] = []          # how far one side must stand off, up or down, to be caught there
	var seams: Array = []
	region.call("laying_out", true)       # (the bake's own ground: the land's shapes bank as steeply as this rule's bends anywhere)
	for t: Vector2i in se_set.keys():
		for nb: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			var o := t + nb
			if not have.has(o):
				continue
			var kind := "new" if se_set.has(o) else "gx"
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
				# beside it on this row and on the two 16 m along the seam: a cliff's brink that crosses the seam bends there as well
				# (2026-12-29: one at -192000,-107750, both tiles' posts on it the same), a fault of the seam's own does not
				var beside := 0.0
				var bend := 0.0
				for row: float in [-16.0, 16.0, 0.0]:
					var rx := sx + absf(d.y) * row
					var rz := sz + absf(d.x) * row
					var st: Array[float] = []        # from 72 m this side to 72 m beyond: nine steps of 16 m, the fifth across the seam
					for i: int in 9:
						var s0 := float(i) * 16.0 - 72.0
						st.append(_h_sphere(region, rx + d.x * (s0 + 16.0), rz + d.y * (s0 + 16.0)) - _h_sphere(region, rx + d.x * s0, rz + d.y * s0))
					for i: int in [1, 2, 6, 7]:
						beside = maxf(beside, absf(st[i] - 0.5 * (st[i - 1] + st[i + 1])))
					bend = st[4] - 0.5 * (st[3] + st[5])
				var bar := 1.25 * beside + 1.0
				n_seam[kind] += 1
				least.append(absf(bend) + bar)
				if absf(bend) - bar > float(worst[kind]):
					worst[kind] = absf(bend) - bar
					worst_at[kind] = "%s|%s at %.0f,%.0f: a bend of %.1f m, beside %.1f" % [str(t), str(o), sx, sz, bend, beside]
				neg_gap = maxf(neg_gap, absf(_h_sphere(region, sx + d.x * 1000.0, sz + d.y * 1000.0) - _h_sphere(region, sx - d.x * 1000.0, sz - d.y * 1000.0)))
	ok("the ground is one ground across the seams with Greater Xanadu's tiles", int(n_seam["gx"]) > 0 and float(worst["gx"]) <= 0.0,
		"%d samples, worst excess %.2f m (%s)" % [n_seam["gx"], worst["gx"], worst_at["gx"]])
	ok("the ground is one ground across the seams between the expansion's own tiles", int(n_seam["new"]) > 0 and float(worst["new"]) <= 0.0,
		"%d samples, worst excess %.2f m (%s)" % [n_seam["new"], worst["new"], worst_at["new"]])
	ok("  negative: points 2 km apart across the seams do differ", neg_gap > 5.0, "%.0f m" % neg_gap)
	least.sort()
	ok("  negative: with one side of every seam 4 m higher or lower, 19 of 20 are caught", least[int(0.95 * least.size())] < 4.0,
		"%d of %d; 19 of 20 from %.1f m on" % [least.bsearch(4.0), least.size(), least[int(0.95 * least.size())]])
	region.call("laying_out", false)
	if region.get("land_shape") != null:
		var e: Dictionary = preload("res://tests/seam_edges.gd").look(seams, func(x: float, z: float) -> float: return _h_sphere(region, x, z))
		ok("nor is there an edge on a seam with the land's shapes on it", int(e["n"]) > 0 and float(e["worst"]) <= 0.0, "%d places, the worst %.2f m (%s)" % [e["n"], e["worst"], e["at"]])
		var some: float = (e["least"] as Array)[int(0.95 * int(e["n"]))]
		ok("  negative: with one side of every seam a metre higher or lower, 19 of 20 are caught", some < 1.0, "19 of 20 from %.2f m on" % some)

	# 3. the Bowl is a basin under its walls
	var pins: Dictionary = se.get("pins", {})
	var hp := func(id: String) -> float:
		var p: Dictionary = pins.get(id, {})
		if p.is_empty():
			return NAN
		return _h_sphere(region, float(p["drawn"][0]), float(p["drawn"][1]))
	var h_mantis: float = hp.call("settlement:slw9dufqfs")
	var h_solta: float = hp.call("settlement:s0zgu7u6yb")
	var h_crest: float = hp.call("station:seouterwall:crest")
	var h_babal: float = hp.call("station:seouterwall:babalhawa")
	ok("the Bowl's floor lies a kilometre and more (real) under the SE outer wall's Godsgate",
		is_finite(h_mantis) and is_finite(h_babal) and h_babal - maxf(h_mantis, h_solta) > 1000.0 / sqrt(20.0),
		"Mantis %.0f, Solta %.0f, the Godsgate %.0f, the crest station %.0f m drawn" % [h_mantis, h_solta, h_babal, h_crest])
	ok("  negative: the same test with the two swapped fails", not (maxf(h_mantis, h_solta) - h_babal > 1000.0 / sqrt(20.0)))

	# 4. one level a lake: the rows of one water (strips of a tile's lake, touching along z or across a tile's edge) share one level
	var rows: Array = []
	for L_v: Variant in (idx.get("lakes", []) as Array):
		if str((L_v as Dictionary).get("id", "")).begins_with("gxse."):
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
	var wr: Dictionary = se.get("water_rule", {})
	print("  note: water rule ", JSON.stringify(wr))

	# 5. the stations
	ok("the SE expansion's stations are mounted (xanadu/xa_bowl_se_sites.gd)", bs != null)
	if bs == null:
		return
	var placed: Dictionary = bs.get("placed")
	ok("every station is placed (%d) and none missing" % N_STATIONS, int(placed.get("stations", 0)) == N_STATIONS and (bs.get("missing") as Array).is_empty(),
		"%s, missing %s" % [str(placed), str(bs.get("missing"))])
	var left := int(bs.call("massifs_left"))
	ok("no page massif or far peak ring stands in the open world (near felsenmeer only)", left == 0, "%d left" % left)
	var any_look: Node3D = (bs.get("looks") as Dictionary).values()[0] if not (bs.get("looks") as Dictionary).is_empty() else null
	if any_look != null:
		var dummy := Node3D.new()
		dummy.name = "MountainMassif_999"
		any_look.add_child(dummy)
		ok("  negative: a planted massif is counted", int(bs.call("massifs_left")) == left + 1)
		dummy.free()
	var els: Array = bs.call("elements")
	var bad := []
	var wet := []
	var n_seat := 0
	var caught := 0
	for e: Array in els:
		var look: Node3D = e[3]
		var nd: Node3D = e[4]
		if nd == null or not is_instance_valid(nd):
			continue
		var q: Vector3 = (bs as Node3D).to_local(nd.global_position)
		var g := _seat_y(region, look, nd, str(e[1]), q)
		n_seat += 1
		if absf(q.y - g) > SEAT_TOL:
			bad.append("%s/%s %+.1f" % [e[0], e[1], q.y - g])
		if absf(q.y + 4.0 - g) > SEAT_TOL:
			caught += 1
		var L: Dictionary = region.call("lake_at", q.x, q.z)
		if not L.is_empty() and float(L["level"]) > q.y + 0.5:
			wet.append("%s/%s %.1f m under" % [e[0], e[1], float(L["level"]) - q.y])
	ok("every station element stands on the drawn ground", n_seat > 20 and bad.is_empty(), "%d elements, off: %s" % [n_seat, str(bad.slice(0, 12))])
	ok("  negative: each lifted 4 m is caught", caught == n_seat, "%d of %d" % [caught, n_seat])
	ok("no station element stands under a lake's water", wet.is_empty(), str(wet.slice(0, 10)))
	# the stations' caravans walk at their stations (2026-12-29: their tracks, laid in the station's frame, were read in the world's)
	var wide: Array = []
	var n_walk := 0
	var n_far := 0
	var n_off := 0
	for sid: String in (bs.get("looks") as Dictionary).keys():
		var look_c: Node3D = bs.get("looks")[sid]
		if look_c.get("_living") == null:
			continue
		var g_box: Vector4 = look_c.get_meta("gate_box") if look_c.has_meta("gate_box") else Vector4(-900.0, -900.0, 900.0, 900.0)
		for nd: Node3D in (look_c.get("_living") as Object).call("caravan_nodes"):
			var in_look := look_c.to_local(nd.global_position)
			var q: Vector3 = (bs as Node3D).to_local(nd.global_position)
			n_walk += 1
			if in_look.x < g_box.x - 40.0 or in_look.x > g_box.z + 40.0 or in_look.z < g_box.y - 40.0 or in_look.z > g_box.w + 40.0:
				wide.append("%s/%s %.0f m off" % [sid, nd.name, Vector2(in_look.x, in_look.z).length()])
			elif absf(q.y - maxf(float(region.call("height_at", q.x, q.z)), _water_y(region, q))) > CARAVAN_TOL:
				wide.append("%s/%s %+.1f m" % [sid, nd.name, q.y - float(region.call("height_at", q.x, q.z))])
			# (as they were: what is their place in the station taken for a place in the world. The two are near one another at the
			# station this test starts beside, for the world's origin is there)
			if Vector2(look_c.global_position.x, look_c.global_position.z).length() > 4000.0:
				var was: Vector3 = look_c.to_local(in_look)
				n_off += 1
				n_far += int(was.x < g_box.x - 40.0 or was.x > g_box.z + 40.0 or was.z < g_box.y - 40.0 or was.z > g_box.w + 40.0)
	if n_walk == 0:
		print("  note: no caravan is drawn: the animals' pack is not here (git lfs pull --include=\"godot/data/vehicles/*\")")
	else:
		ok("the stations' caravans walk on their stations' ground", wide.is_empty(), "%d beasts, carts and leaders, off: %s" % [n_walk, str(wide.slice(0, 12))])
		ok("  negative: their places taken for the world's are off", n_far == n_off and n_off > n_walk / 2, "%d of %d" % [n_far, n_off])

	# 5b. the near felsenmeer: every boulder's mesh bottom at or under the lowest drawn ground of its footprint (none floating)
	var n_rock := 0
	var floating: Array = []
	var lifted_rock := 0
	var sinks: Array = []
	for mmi_n: Node in (bs as Node).find_children("FelsenmeerMM_*", "MultiMeshInstance3D", true, false):
		var mmi := mmi_n as MultiMeshInstance3D
		var mm := mmi.multimesh
		var ab := mm.mesh.get_aabb()
		var xfs: Array = mmi.get_meta("xforms", [])         # the dummy renderer keeps no MultiMesh transforms
		for i: int in xfs.size():
			var xf := mmi.global_transform * (xfs[i] as Transform3D)
			var q: Vector3 = (bs as Node3D).to_local(xf.origin)
			var sc := xf.basis.get_scale()
			var bottom := q.y + ab.position.y * sc.y
			var r := maxf(sc.x, sc.z) * 0.65
			var lo := float(region.call("height_at", q.x, q.z))
			for co: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
				lo = minf(lo, float(region.call("height_at", q.x + co.x, q.z + co.y)))
			n_rock += 1
			sinks.append(lo - bottom)
			if bottom > lo + 0.10:
				var lk_n: Node = mmi
				while lk_n != null and not str(lk_n.name).begins_with("BowlSE_"):
					lk_n = lk_n.get_parent()
				var dl := region.call("lake_at", q.x, q.z) as Dictionary
				floating.append("%s at %.0f,%.0f r %.1f %+.2f (ground %.2f, %s)" % [lk_n.name if lk_n != null else "?", q.x, q.z, r, bottom - lo, float(region.call("height_at", q.x, q.z)), "lake %.1f" % float(dl["level"]) if not dl.is_empty() else "dry"])
			if bottom + sc.y * ab.size.y > lo + 0.10:
				lifted_rock += 1
	sinks.sort()
	var sink_note := "min %.2f, median %.2f, max %.2f m" % [sinks[0], sinks[sinks.size() / 2], sinks[-1]] if not sinks.is_empty() else "-"
	ok("the stations' boulders sit in the drawn ground (none floating)", n_rock > 50 and floating.is_empty(), "%d boulders, floating %d: %s" % [n_rock, floating.size(), str(floating.slice(0, 8))])
	ok("  negative: each boulder lifted by its own height is caught", lifted_rock == n_rock, "%d of %d (sunk %s)" % [lifted_rock, n_rock, sink_note])

	# 5c. the rest of what the builders stand up: none of it in the sky, none under the ground
	var stray: Array = []
	var n_rest := 0
	var lifted_rest := 0
	for sid: String in (bs.get("looks") as Dictionary).keys():
		var lk: Node3D = (bs.get("looks") as Dictionary)[sid]
		var aloft := {}                    # what its builder has flying, and how high
		if lk.get("_living") != null:
			for w: Dictionary in (lk.get("_living") as Object).get("_wild_units"):
				if bool(w["flying"]):
					aloft[w["root"]] = float(w["fly_alt"])
		for at: String in ["BowlAndMountainCaravansPass", "BowlAndMountainCaravansPass/CordilleranMountainRelief"]:
			for ch: Node in lk.get_node(at).get_children() if lk.has_node(at) else []:
				var b := _mesh_box(lk, ch)
				if str(ch.name) == "CordilleranMountainRelief" or b.size == Vector3.ZERO:
					continue
				if str(ch.name).begins_with("CtbCaravanAndFaunaSpawner"):
					continue               # (its caravans were asked for above, beast by beast)
				var lo := INF
				for k: int in 49:
					var q := lk.position + b.position + b.size * Vector3((k % 7) / 6.0, 0.0, (k / 7) / 6.0)
					lo = minf(lo, float(region.call("height_at", q.x, q.z)))
				var foot := lk.position.y + b.position.y
				n_rest += 1
				lifted_rest += int(foot + b.size.y + 4.0 - lo > 3.0)
				if aloft.has(ch):
					if absf(foot - lo - float(aloft[ch])) > 8.0:
						stray.append("%s/%s flies %+.0f m, not %.0f" % [sid, ch.name, foot - lo, aloft[ch]])
				elif foot - lo > 3.0 or foot + b.size.y < lo:
					stray.append("%s/%s %+.0f m" % [sid, ch.name, foot - lo])
	ok("whatever else a station stands up lies on the drawn ground", n_rest > 20 and stray.is_empty(), "%d things, off: %s" % [n_rest, str(stray.slice(0, 12))])
	ok("  negative: each lifted by its own height and 4 m is caught", lifted_rest == n_rest, "%d of %d" % [lifted_rest, n_rest])

	# 6. the pins
	var off: Array = []
	var n_pin := 0
	for pid: String in pins.keys():
		var p: Dictionary = pins[pid]
		var dr: Array = p["drawn"]
		var t := Vector2i(floori(float(dr[0]) / tsz), floori(float(dr[1]) / tsz))
		n_pin += 1
		if not have.has(t) or not is_finite(_h_sphere(region, float(dr[0]), float(dr[1]))):
			off.append(pid)
	ok("every pin of the plan lies on baked ground", n_pin >= 30 and off.is_empty(), "%d pins, off %s" % [n_pin, str(off)])
	_steppe(region)
	_flowers_and_rocks(region)
	for nt: Variant in bs.get("notes"):
		print("  note: ", nt)


## the water a station's caravan wades through: its lake's level, or none
func _water_y(region: RefCounted, q: Vector3) -> float:
	var L: Dictionary = region.call("lake_at", q.x, q.z)
	return float(L["level"]) if not L.is_empty() else -INF


## the box round a node's meshes in its look's frame (MultiMeshes left out: the dummy renderer keeps none); an empty one where it has none
func _mesh_box(look: Node3D, n: Node) -> AABB:
	var out := AABB()
	for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var b := (look.global_transform.affine_inverse() * mi.global_transform) * mi.mesh.get_aabb()
		out = b if out.size == Vector3.ZERO else out.merge(b)
	return out


## 7. THE STEPPE (xanadu/xa_flora.gd zones, STEPPE_MM; xanadu/xa_sampler.gd grass_cell_dens): the Gatehouse's cool dry country
## (about 320 mm, 10 C) thins its trees and takes no hot-country plant; the Bowl's floor (912 mm, 24 C) is as it was. The negative
## turns the steppe off at the same points
func _tree_tally(fl: Node, c: Vector2, on: bool) -> Dictionary:
	fl.set("steppe_on", on)
	var n := 0
	var hot := 0
	var orn := 0
	var orn_list: Array = fl.get("VALE_ORNAMENT")
	var hot_list: Array = (fl.get("HOT_DRY") as Array) + (fl.get("VALE_ORNAMENT") as Array)
	# and a town's lowland garden trees (the cool steppe's towns plant COOL_GARDEN)
	var cool: Array = fl.get("COOL_GARDEN")
	for kind: Variant in (fl.get("GARDEN_TREES") as Dictionary):
		for g: Variant in (fl.get("GARDEN_TREES") as Dictionary)[kind]:
			if not cool.has(g) and not hot_list.has(g):
				hot_list.append(g)
	for j in range(-30, 31):
		for i in range(-30, 31):
			var x := c.x + float(i) * 12.0
			var z := c.y + float(j) * 12.0
			var hh: int = KRand.cell(9001, i, j)
			var sp := str(fl.call("_tree_species", x, z, float(scene.get("region").call("height_at", x, z)),
				KRand.unit(hh), KRand.unit(KRand.mix32(hh + 1))))
			if sp != "":
				n += 1
				if hot_list.has(sp):
					hot += 1
				if orn_list.has(sp):
					orn += 1
	fl.set("steppe_on", true)
	return {"n": n, "hot": hot, "orn": orn}


func _steppe(region: RefCounted) -> void:
	var fl: Node = scene.get("flora")
	if fl == null:
		ok("the steppe: the flora is up", false)
		return
	var gate := Vector2(61961.0, -31739.0)
	var bowl := Vector2(31125.0, -39588.0)
	var zg: Dictionary = fl.call("zones", gate.x, gate.y, float(region.call("height_at", gate.x, gate.y)))
	var zb: Dictionary = fl.call("zones", bowl.x, bowl.y, float(region.call("height_at", bowl.x, bowl.y)))
	ok("the steppe: the Gatehouse is cool steppe, the Bowl's floor is not", float(zg.get("cold_steppe", 0.0)) > 0.5 and float(zb.get("steppe", 1.0)) == 0.0,
		"gate steppe %.2f cold %.2f (rain %.0f, %.1f C); bowl steppe %.2f (rain %.0f)" % [float(zg.get("steppe", 0.0)),
		float(zg.get("cold_steppe", 0.0)), float(zg.get("rain", 0.0)), float(zg.get("temp", 0.0)), float(zb.get("steppe", 1.0)), float(zb.get("rain", 0.0))])
	var g_on := _tree_tally(fl, gate, true)
	var g_off := _tree_tally(fl, gate, false)
	var b_on := _tree_tally(fl, bowl, true)
	var b_off := _tree_tally(fl, bowl, false)
	# a hot-country plant may stand where a pass before the country's own chose it (a town's garden): at most 2 % of the trees
	ok("the steppe: the Gatehouse's trees thinned, its hot-country plants gone", int(g_on["hot"]) * 50 <= int(g_on["n"]) and int(g_on["n"]) * 2 < int(g_off["n"]),
		"on %s, off %s" % [str(g_on), str(g_off)])
	ok("  negative: without the steppe the same ground grows hot-country woodland", int(g_off["hot"]) > 0 and int(g_off["n"]) > 20, str(g_off))
	# the warm steppe below the Gatehouse (about 16-17 C: not cold_steppe) keeps its dry-country plants, never the vale's
	# garden ornamentals (the purple and orange crowns of the 2026-12-22 shots)
	var w_on := _tree_tally(fl, Vector2(61700.0, -32300.0), true)
	var w_off := _tree_tally(fl, Vector2(61700.0, -32300.0), false)
	ok("the steppe: no garden ornamentals on the warm steppe below the Gatehouse", int(w_on["orn"]) == 0 and int(w_on["n"]) > 50,
		"on %s" % str(w_on))
	ok("  negative: without the steppe the same ground grows them", int(w_off["orn"]) > 0, str(w_off))
	ok("the steppe: the Bowl's floor is unchanged", b_on == b_off and int(b_on["n"]) > 0, "on %s, off %s" % [str(b_on), str(b_off)])
	var XaS: GDScript = load("res://xanadu/xa_sampler.gd")
	var smp: RefCounted = XaS.new(region)
	var dg := float(smp.call("grass_cell_dens", gate.x - 20.0, gate.y - 20.0, gate.x + 20.0, gate.y + 20.0, 0.85))
	var db := float(smp.call("grass_cell_dens", bowl.x - 20.0, bowl.y - 20.0, bowl.x + 20.0, bowl.y + 20.0, 0.85))
	ok("the steppe's sward: tussocks at the Gatehouse (under 0.42), full on the Bowl's floor", dg < 0.42 and absf(db - 0.85) < 1e-4,
		"gate %.3f, bowl %.3f" % [dg, db])


## 8. WILDFLOWERS BY CLIMATE AND THE ROCK PACKS (the 2026-12-22 quality pass). The SE box's flowers follow the climate
## (xa_flora.gd se_flower_w): the Bowl's wet floor flowers, the dry desert floor past the wall does not (negative: a point 40 km
## outside the box takes no SE flower). The rock packs (krator/rocks/krock_stream.gd) draw round the Gatehouse when the
## licensed submodule is present, and every rock sits on the drawn ground (negative: each set its radius plus 1 m over the ground is caught)
func _flowers_and_rocks(region: RefCounted) -> void:
	var fl: Node = scene.get("flora")
	if fl != null:
		var wb := float(fl.call("se_flower_w", 31125.0, -39588.0))
		var wg := float(fl.call("se_flower_w", 61961.0, -31739.0))
		fl.call("_se_meadows")
		var bx: Rect2 = fl.get("_se_box")
		var out := not bx.has_point(Vector2(31125.0, -39588.0 - 40000.0 - bx.size.y))
		ok("wildflowers by climate: the Bowl's floor flowers, the Gatehouse's steppe a little or none", wb > 0.3 and wg < wb and bx.has_point(Vector2(31125.0, -39588.0)),
			"bowl %.2f, gate %.2f, box %s" % [wb, wg, str(bx)])
		ok("  negative: a point past the SE box is outside it", out and bx.size.x > 1000.0)
	var rk: Node = scene.get("rocks")
	if rk == null or rk.get("G") == null:
		print("  note: rocks idle (", "no stream" if rk == null else str((rk.get("stats") as Dictionary).get("off", "?")), "): no rock check")
		return
	var eye := Vector3(61961.0, 0.0, -31739.0)
	eye.y = float(region.call("height_at", eye.x, eye.z))
	rk.call("plan_now", eye)
	var st: Dictionary = rk.get("stats")
	var blocks: Dictionary = rk.get("_blocks")
	var n := 0
	var bad: Array = []
	var lifted := 0
	var deep := INF
	for bk: String in blocks:
		for r: Dictionary in (blocks[bk]["recs"] as Array):
			var o: Vector3 = (r["xf"] as Transform3D).origin
			var g := float(region.call("height_at", o.x, o.z))
			var rr := float(r["r"])
			n += 1
			if o.y - g > rr * 0.6 + 0.3 and bad.size() < 400:
				bad.append("%s %.0f,%.0f +%.2f r%.2f" % [str(r["cls"]), o.x, o.z, o.y - g, rr])
			deep = minf(deep, o.y - g)
			if (maxf(o.y, g) + rr + 1.0) - g > rr * 0.6 + 0.3:
				lifted += 1
	ok("the rock packs draw round the Gatehouse", int(st["instances"]) > 50, "instances %d, classes %s" % [int(st["instances"]), str(st["by_class"])])
	ok("every rock sits on the drawn ground (centre at most 0.6 r + 0.3 m above it)", n > 50 and bad.size() * 100 <= n,
		"%d rocks, high %d: %s" % [n, bad.size(), str(bad.slice(0, 6))])
	ok("  negative: each rock set its radius plus 1 m over the ground is caught", lifted == n,
		"%d of %d (deepest centre %.2f m under the ground)" % [lifted, n, -deep])


## the builders' seating rules (catch_twins_bowl/ctb_caravans_and_fauna.gd), read back on the drawn ground
func _seat_y(region: RefCounted, look: Node3D, nd: Node3D, nm: String, q: Vector3) -> float:
	var g := float(region.call("height_at", q.x, q.z))
	if nm.begins_with("TradeCargoStage"):
		return _min_corner(region, q, g, 1.4)
	if nm.begins_with("Vernacular_"):
		var s := nd.transform.basis.get_scale().x
		return _min_corner(region, q, g, 5.2 * s) - 0.22
	if nm.begins_with("Setpiece_") and absf(q.y - g) > SEAT_TOL and look.get("_living") != null:
		var rn := nm.trim_prefix("Setpiece_")
		var fp: AABB = (look.get("_living") as Object).call("_setpiece_footprint", rn, nd)
		var bs := nd.transform.basis
		var lo := INF
		var hi := -INF
		for iz: int in 5:
			for ix: int in 5:
				var wp := bs * Vector3(fp.position.x + fp.size.x * float(ix) / 4.0, 0.0, fp.position.z + fp.size.z * float(iz) / 4.0)
				var hh := float(region.call("height_at", q.x + wp.x, q.z + wp.z))
				lo = minf(lo, hh)
				hi = maxf(hi, hh)
		if is_finite(lo):
			return maxf(lo + 0.30 * (hi - lo), hi - 1.10) - 0.10
	if nd is KratorHeroStationRig and absf(q.y - g) > SEAT_TOL:
		return _min_corner(region, q, g, 2.2) - 0.06
	return g


func _min_corner(region: RefCounted, q: Vector3, g: float, r: float) -> float:
	var hmin := g
	for co: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
		hmin = minf(hmin, float(region.call("height_at", q.x + co.x, q.z + co.y)))
	return maxf(hmin, g - 2.6)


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


## the waters whose rows' levels differ by more than 0.5 m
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
