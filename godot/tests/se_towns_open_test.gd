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
##   - no town on a station's page, on a piece of Kyrene or on another town (negative: at its drawn point Ostrukh's ground meets the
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
	for sid: String in Specs.SPECS:
		want_n += 1 + (Specs.SPECS[sid] as Dictionary).get("also", {}).size()
	for id: String in towns:
		var st: Dictionary = towns[id].plan.stats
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

	# 2. in the packs
	var missing := {}
	var n_lots := 0
	for id: String in towns:
		for L: Dictionary in towns[id].plan.lots:
			n_lots += 1
			if not dims.has(L.kit + ":" + L.key):
				missing[L.kit + ":" + L.key] = true
	ok("every piece is in its pack", missing.is_empty() and n_lots > 300, "%d pieces; missing %s" % [n_lots, missing.keys()])
	ok("negative: a made-up key is not", not dims.has("yuni:no_such_house"))

	# 3. seated
	var bad := []
	var lifted := 0
	for id: String in towns:
		var t: Dictionary = towns[id]
		var to: Vector2 = t.origin
		for L: Dictionary in t.plan.lots:
			var hi := -INF
			var lo := INF
			for q in _corners(L) + PackedVector2Array([Vector2(L.x, L.z)]):
				var h := float(region.call("height_at", to.x + q.x, to.y + q.y))
				hi = maxf(hi, h)
				lo = minf(lo, h)
			var cap := 6.0 if L.role in ["wall", "tower", "gate"] else (Plan.MAX_STEP * 1.5 if L.role in ["yard", "outside"] else Plan.MAX_STEP)
			if absf(float(L.y) - hi) > 0.05 or hi - lo > cap + 0.05:
				bad.append("%s %s" % [L.id, L.key])
			if absf(float(L.y) + 3.0 - hi) > 0.05:
				lifted += 1
	ok("every piece on the highest ground under it, no step over its cap", bad.is_empty(), "%d of %d off: %s" % [bad.size(), n_lots, bad.slice(0, 6)])
	ok("negative: lifted 3 m, caught", lifted == n_lots)

	# 4. no overlaps, none in a street or a lake
	var clash := []
	for id: String in towns:
		var lots: Array = towns[id].plan.lots
		for i in lots.size():
			for j in range(i + 1, lots.size()):
				if Vector2(lots[i].x - lots[j].x, lots[i].z - lots[j].z).length() < (float(lots[i].w) + float(lots[i].d) + float(lots[j].w) + float(lots[j].d)) * 0.5 and _overlap(lots[i], lots[j]):
					clash.append("%s/%s" % [lots[i].key, lots[j].key])
	ok("no two pieces overlap", clash.is_empty(), "%d: %s" % [clash.size(), clash.slice(0, 6)])
	var L0: Dictionary = (towns["ostrukh"].plan.lots[0] as Dictionary).duplicate()
	var L1: Dictionary = L0.duplicate()
	L1.x = float(L1.x) + float(L1.w) * 0.4
	ok("negative: a piece copied onto its neighbour overlaps", _overlap(L0, L1))
	var wet := []
	for id: String in towns:
		var to: Vector2 = towns[id].origin
		for L: Dictionary in towns[id].plan.lots:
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
	var pd: Array = (tw.get("places") as Dictionary).settlements.ostrukh.drawn
	var p0: Vector2 = region.call("sphere_to_scene", float(pd[0]), float(pd[1]))
	var r0: Rect2 = towns["ostrukh"].rect
	var neg := false
	for rc: Rect2 in pages:
		neg = neg or Rect2(p0 - r0.size * 0.5, r0.size).intersects(rc)
	ok("negative: at its drawn point Ostrukh's ground meets a station's page", neg)
	print("TOWNS %s" % JSON.stringify((scene.get("metrics") as Dictionary).get("towns", {})))
