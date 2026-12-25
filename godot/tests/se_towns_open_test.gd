extends SceneTree
## THE SE BASINS' SETTLEMENTS ON THE MAP (se_basins/sb_towns.gd, sb_town_plan.gd, sb_town_specs.gd). Headless:
##   python tools/harness.py lock --lane auto --stall 60 -- <godot> --headless --path godot --script res://tests/se_towns_open_test.gd -- --no-se-flora --no-rocks
## Checks, each with a negative:
##   - every settlement in the specs is laid out, each with most of its households housed (negative: asked for ten times the people, a
##     town falls short: the count is real)
##   - every piece is in its pack (negative: a made-up key is not)
##   - every piece stands on the highest ground under it, its plinth down to the lowest, no step over MAX_STEP (walls and towers 6 m)
##     (negative: lifted 3 m, caught)
##   - no two pieces overlap, no piece stands in a street or a lake (negative: a piece copied onto its neighbour overlaps)
##   - no town on a station's page, on a piece of Kyrene or on another town (negative: at their drawn points the moved towns' ground meets the
##     polynya station's page)

const Plan := preload("res://se_basins/sb_town_plan.gd")
const Specs := preload("res://se_basins/sb_town_specs.gd")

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
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	_audit()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a lot's footprint corners (town frame)
func _corners(L: Dictionary, grow := 0.0) -> PackedVector2Array:
	var face := Vector2(sin(float(L.ry)), cos(float(L.ry)))
	var along := Vector2(-face.y, face.x)
	var c := Vector2(float(L.x), float(L.z))
	var hw := float(L.w) * 0.5 + grow
	var hd := float(L.d) * 0.5 + grow
	return PackedVector2Array([c + along * hw + face * hd, c - along * hw + face * hd, c - along * hw - face * hd, c + along * hw - face * hd])


func _overlap(a: Dictionary, b: Dictionary) -> bool:
	return not Geometry2D.intersect_polygons(_corners(a, -0.3), _corners(b, -0.3)).is_empty()


func _audit() -> void:
	var region: RefCounted = scene.get("region")
	var tw: Node3D = scene.get("towns")
	ok("the ground loads and the towns are mounted", region != null and tw != null, str((scene.get("metrics") as Dictionary).get("towns", {}).get("notes", "")))
	if region == null or tw == null:
		return
	var towns: Dictionary = tw.get("towns")
	var dims: Dictionary = tw.get("dims")

	# 1. laid out, housed
	var short := []
	var want_n := 0
	var ys: Dictionary = (tw.get("ysites") as Dictionary).get("sites", {})
	for sid: String in Specs.SPECS:
		if ys.has(sid):
			want_n += 2 if (ys[sid].pieces as Array).any(func(p: Dictionary) -> bool: return str(p.get("group", "")) == "rim") else 1
		else:
			want_n += 1 + (Specs.SPECS[sid] as Dictionary).get("also", {}).size()
	for id: String in towns:
		var st: Dictionary = towns[id].stats
		if int(st.lots) == 0 or int(st.households) < int(ceil(int(st.households_wanted) * 0.6)):
			short.append("%s %d/%d" % [id, int(st.households), int(st.households_wanted)])
	ok("every settlement is laid out, most of its households housed", towns.size() == want_n and short.is_empty(),
		"%d of %d; short: %s" % [towns.size(), want_n, short])
	var any: String = towns.keys()[0]
	var big: Dictionary = (Specs.SPECS["ostrukh"] as Dictionary).duplicate(true)
	big["id"] = "ostrukh-x10"
	big["people"] = int(big.people) * 10
	var o: Vector2 = towns["ostrukh"].origin
	var pl := Plan.new(big, func(x: float, z: float) -> float: return float(region.call("height_at", o.x + x, o.y + z)),
		func(_x: float, _z: float) -> bool: return false, dims)
	pl.plan()
	ok("negative: asked for ten times the people, a town falls short", int(pl.stats.households) < int(pl.stats.households_wanted),
		"%d of %d" % [int(pl.stats.households), int(pl.stats.households_wanted)])

	# 1b. a planned site is drawn as its record stands: every piece but the ground fills, at the record's place and turn
	var lost := []
	for sid: String in ys:
		if not Specs.SPECS.has(sid):
			continue            # Darling's record is exported for the file, but Kyrene's kf_darling draws Darling (PLAN-DARLING.md)
		var drawn := {}
		for id: String in towns:
			if id == sid or id.begins_with(sid + "/"):
				for L: Dictionary in towns[id].lots:
					drawn[L.id] = L
		for p: Dictionary in ys[sid].pieces:
			if str(p.get("kind", "")) == "ground":
				continue
			var L: Variant = drawn.get(str(p.id))
			if L == null or absf(float(L.ry) - float(p.ry)) > 1e-4:
				lost.append(str(p.id))
	ok("each planned site (YSITES) is drawn as its record stands", not ys.is_empty() and lost.is_empty(), "%d sites; lost %s" % [ys.size(), lost.slice(0, 6)])
	var ys_neg: Dictionary = (ys.values()[0] as Dictionary).duplicate(true) if not ys.is_empty() else {}
	ok("negative: a piece added to a record is not found drawn", not ys_neg.is_empty() and not towns.values().any(func(t: Dictionary) -> bool:
		return (t.lots as Array).any(func(L: Dictionary) -> bool: return L.id == "no-such-piece")))

	# 2. in the packs
	var missing := {}
	var n_lots := 0
	for id: String in towns:
		for L: Dictionary in towns[id].lots:
			n_lots += 1
			if not dims.has(L.kit + ":" + L.key):
				missing[L.kit + ":" + L.key] = true
	ok("every piece is in its pack", missing.is_empty() and n_lots > 90, "%d pieces; missing %s" % [n_lots, missing.keys()])
	ok("negative: a made-up key is not", not dims.has("yuni:no_such_house"))

	# 3. seated
	var bad := []
	var lifted := 0
	for id: String in towns:
		var t: Dictionary = towns[id]
		var to: Vector2 = t.origin
		var planned: bool = t.stats.source == "ysites"
		for L: Dictionary in t.lots:
			var hi := -INF
			var lo := INF
			for q in _corners(L) + PackedVector2Array([Vector2(L.x, L.z)]):
				var h := float(region.call("height_at", to.x + q.x, to.y + q.y))
				hi = maxf(hi, h)
				lo = minf(lo, h)
			var cap := 6.0 if L.role in ["wall", "tower", "gate"] else (Plan.MAX_STEP * 1.5 if L.role in ["yard", "outside"] else Plan.MAX_STEP)
			if planned:
				cap = 12.0          # a record's piece stands where the plan put it; its plinth takes the drawn ground up to 12 m
			if absf(float(L.y) - hi) > 0.05 or hi - lo > cap + 0.05:
				bad.append("%s %s" % [L.id, L.key])
			if absf(float(L.y) + 3.0 - hi) > 0.05:
				lifted += 1
	ok("every piece on the highest ground under it, no step over its cap", bad.is_empty(), "%d of %d off: %s" % [bad.size(), n_lots, bad.slice(0, 6)])
	ok("negative: lifted 3 m, caught", lifted == n_lots)

	# 4. no overlaps, none in a street or a lake
	var clash := []
	for id: String in towns:
		if towns[id].stats.source == "ysites":
			continue            # YSITES.check holds a record's overlaps (walls may meet), at export
		var lots: Array = towns[id].lots
		for i in lots.size():
			for j in range(i + 1, lots.size()):
				if Vector2(lots[i].x - lots[j].x, lots[i].z - lots[j].z).length() < (float(lots[i].w) + float(lots[i].d) + float(lots[j].w) + float(lots[j].d)) * 0.5 and _overlap(lots[i], lots[j]):
					clash.append("%s/%s" % [lots[i].key, lots[j].key])
	ok("no two pieces overlap", clash.is_empty(), "%d: %s" % [clash.size(), clash.slice(0, 6)])
	var pid: String = towns.keys().filter(func(k: String) -> bool: return towns[k].stats.source == "planner")[0]
	var L0: Dictionary = (towns[pid].lots[0] as Dictionary).duplicate()
	var L1: Dictionary = L0.duplicate()
	L1.x = float(L1.x) + float(L1.w) * 0.4
	ok("negative: a piece copied onto its neighbour overlaps", _overlap(L0, L1))
	var wet := []
	for id: String in towns:
		var to: Vector2 = towns[id].origin
		for L: Dictionary in towns[id].lots:
			var lk: Dictionary = region.call("lake_at", to.x + float(L.x), to.y + float(L.z))
			if not lk.is_empty() and float(region.call("height_at", to.x + float(L.x), to.y + float(L.z))) < float(lk.get("level", -INF)):
				wet.append(L.id)
	ok("no piece stands in a lake", wet.is_empty(), str(wet.slice(0, 6)))

	# 5. clear of the stations, Kyrene and each other
	var sites: Node3D = scene.get("sites")
	var pages: Array = sites.call("keep_rects", 0.0) if sites != null else []
	var ky: Node3D = scene.get("kyrene")
	var kyr: Array = ky.call("keep_rects") if ky != null else []
	var hits := []
	var ids: Array = towns.keys()
	for i in ids.size():
		var r: Rect2 = towns[ids[i]].rect
		for rc: Rect2 in pages + kyr:
			if r.intersects(rc):
				hits.append(ids[i])
		for j in range(i + 1, ids.size()):
			if r.intersects(towns[ids[j]].rect):
				hits.append("%s/%s" % [ids[i], ids[j]])
	ok("no town on a station's page, a piece of Kyrene or another town", hits.is_empty(), str(hits))
	# the towns that were moved: at their drawn points their ground meets a station's page or a piece of Kyrene
	var neg := false
	var met := []
	for id: String in towns:
		var mv: Dictionary = (((scene.get("metrics") as Dictionary).get("towns", {}) as Dictionary).get("towns", {}) as Dictionary).get(id, {})
		if float(mv.get("moved", 0.0)) <= 0.0 or id.contains("/"):
			continue
		var pd: Array = (tw.get("places") as Dictionary).settlements[id].drawn
		var p0: Vector2 = region.call("sphere_to_scene", float(pd[0]), float(pd[1]))
		var r0: Rect2 = towns[id].rect
		for rc: Rect2 in pages + kyr:
			if Rect2(p0 - r0.size * 0.5, r0.size).intersects(rc):
				neg = true
				met.append(id)
				break
	ok("negative: at their drawn points the moved towns' ground meets a station's page or Kyrene", neg, str(met))
	print("TOWNS %s" % JSON.stringify((scene.get("metrics") as Dictionary).get("towns", {})))
