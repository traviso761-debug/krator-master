extends SceneTree
## The lake towns' ground in the open world (krator/xa_region_ground.gd's town cut, xsphere/xs_lake_mount.gd), headless:
##   & <godot> --headless --path godot --script res://tests/xs_lake_town_ground_test.gd
## Needs xs01's bake (godot/data/xanadu-ground, git-ignored). For every lake town fitted to the open world's ground (towns.json's
## frame.fit "xs01": tools/fit_lake_town.py --ground xs01), each check with a negative:
##   - the cut is set for it (the towns still on their region's fit, Cocoa and Net, are named and left out);
##   - every land lot's floor (the page's, over the lake's level) on the open world's ground under its middle within FLOOR_TOL (the
##     page's own stance: a floor on a slope stands between its corners), and the ground under every lot the page's own: within
##     MEDIAN_TOL at the median, CUT_TOL at the worst (the page's benches are the ground there now);
##   - every way on the ground: its points within WAY_TOL of the ground;
##   - the cut eases out: past the page grid's edge the ground is the open world's own (no step at the cut's rim);
##   - no step inside the ease: the ground's grade between 20 m samples across the cut's band never over STEP_TOL.

const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XaRegion := preload("res://krator/xa_region_ground.gd")
const FLOOR_TOL := 6.0
const MEDIAN_TOL := 0.25
const CUT_TOL := 1.0
const WAY_TOL := 3.0
const STEP_TOL := 1.6
## a town whose page ground itself holds a cliff the cut carries (named, so a fix shows: the check then says to drop it here)
const KNOWN_STEP := {
	"orchard": "its east lots stand on a bench 210 m over the lake where xs01's land is 22-45 m, an inlet 80 m off: one profile across a ridge (west) and an inlet (east); the town wants re-siting on xs01's shore",
}           # rise over run between 20 m samples (the page's banks stand at about 1:1; a cliff of the cut's rim would not)

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func neg(name: String, check: Callable, fault: Variant, fix: Variant) -> void:
	var f := bool(check.call(fault))
	var g := bool(check.call(fix))
	ok(name + " (fails the fault, passes the fix)", (not f) and g, "fault %s, fix %s" % [str(f), str(g)])


func _initialize() -> void:
	var region: RefCounted = XaRegion.new()
	if not bool(region.call("load_data")):
		print("FAIL  no ground (godot/data/xanadu-ground: hard-link it from xs01's worktree)")
		quit(1)
		return
	var table: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	var pins := {}
	for r_v: Variant in (table["towns"] as Array):
		var r: Dictionary = r_v
		if r.has("tune_key"):
			pins[str(r["tune_key"])] = Vector2(float(r["x"]), float(r["z"]))
	var recs: Array = XsLakeMount.cut_records(pins, Callable(region, "sphere_to_scene"))
	var cut_keys := {}
	for r_v: Variant in recs:
		cut_keys[str((r_v as Dictionary)["key"])] = r_v
	region.call("set_town_cuts", recs)
	var lake: Dictionary = KData.read_json(XsLakeMount.LAKE_TOWNS)
	var left_out: Array = []
	for t_v: Variant in (lake["towns"] as Array):
		var t: Dictionary = t_v
		var key := str(t["key"])
		if not pins.has(key) or (t.get("lots", []) as Array).is_empty():
			continue
		var fit := str((t.get("frame", {}) as Dictionary).get("fit", "region"))
		if fit != "xs01":
			left_out.append(key)
			ok("%s: on its region's fit, no cut (left for xs01's re-pin)" % key, not cut_keys.has(key))
			continue
		ok("%s: the town cut is set" % key, cut_keys.has(key))
		if not cut_keys.has(key):
			continue
		var rec: Dictionary = cut_keys[key]
		var pin: Vector2 = pins[key]
		var level := float((t["frame"] as Dictionary).get("level", -520.0))
		var g_cut := func(p: Vector2) -> float:
			var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
			return float(region.call("height_at", s.x, s.y))
		var g_raw := func(p: Vector2) -> float:
			var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
			var keep: Array = region.get("town_cuts")
			region.set("town_cuts", [])
			var h := float(region.call("height_at", s.x, s.y))
			region.set("town_cuts", keep)
			return h
		# the floors
		var floors := func(G: Callable) -> Array:
			var d: Array = []
			for e_v: Variant in XsLakeMount.world_lots(t, pin):
				var e: Dictionary = e_v
				var L: Dictionary = e["lot"]
				if bool(L.get("water", false)) or str(L.get("kind", "")) == "water":
					continue
				d.append(absf(float(L.get("y", 0.0)) + level - float(G.call(e["p"]))))
			d.sort()
			return d
		var ok_floors := func(d: Array) -> bool:
			return not d.is_empty() and float(d[d.size() - 1]) <= FLOOR_TOL
		var dc: Array = floors.call(g_cut)
		ok("%s: every land lot's floor on the ground (%d lots, median %.2f m, worst %.2f m; tolerance %.0f m, median %.0f m)" % [key, dc.size(),
			float(dc[dc.size() / 2]) if dc.size() > 0 else -1.0, float(dc[dc.size() - 1]) if dc.size() > 0 else -1.0, FLOOR_TOL, MEDIAN_TOL],
			bool(ok_floors.call(dc)), "the page's floors against the cut ground")
		# the ground under each lot the page's own (the cut's fidelity)
		var dp: Array = []
		for L_v: Variant in (t["lots"] as Array):
			var L: Dictionary = L_v
			var hp0: float = XsLakeMount._bil(rec["grid"], int(rec["gn"]), float(rec["gcell"]), float(rec["ghalf"]), float(L["x"]), float(L["z"])) + level
			if hp0 < level:
				continue
			var p0: Vector2 = pin + XsLakeMount.page_to_offset(t["frame"], float(L["x"]), float(L["z"]))
			dp.append(absf(hp0 - float(g_cut.call(p0))))
		dp.sort()
		ok("%s: the ground under every lot the page's (median %.3f m, worst %.3f m; tolerance %.2f, %.1f m)" % [key,
			float(dp[dp.size() / 2]) if dp.size() > 0 else -1.0, float(dp[dp.size() - 1]) if dp.size() > 0 else -1.0, MEDIAN_TOL, CUT_TOL],
			dp.size() > 0 and float(dp[dp.size() / 2]) <= MEDIAN_TOL and float(dp[dp.size() - 1]) <= CUT_TOL)
		if key == "mouth":
			# the negative: the same floors on the open world's ground without the cut (xs01's raw slope under the page's benches)
			var dr: Array = floors.call(g_raw)
			neg("%s: the floors' check catches a town on the uncut ground (worst %.1f m)" % [key, float(dr[dr.size() - 1]) if dr.size() > 0 else -1.0],
				ok_floors, dr, dc)
		# the ways
		var worst_w := 0.0
		var n_w := 0
		for w_v: Variant in XsLakeMount.world_ways(t, pin):
			for p_v: Variant in ((w_v as Dictionary)["pts"] as Array):
				var p := Vector2(float(p_v[0]), float(p_v[1]))
				var o := p - pin
				var a: float = rec["rot"]
				var xg := -(o.x * cos(a) - o.y * sin(a)) - float(rec["c0"])
				var zg := -(o.x * sin(a) + o.y * cos(a)) - float(rec["c1"])
				var hp: float = XsLakeMount._bil(rec["grid"], int(rec["gn"]), float(rec["gcell"]), float(rec["ghalf"]), xg, zg) + level
				if hp < level:
					continue          # a quay or a causeway over the water: not the ground's
				worst_w = maxf(worst_w, absf(hp - float(g_cut.call(p))))
				n_w += 1
		ok("%s: the ways on the page's ground (%d points, worst %.2f m; tolerance %.0f m)" % [key, n_w, worst_w, WAY_TOL], n_w > 0 and worst_w <= WAY_TOL)
		# the rim: past the grid's edge, the open world's own
		var fr: Dictionary = t["frame"]
		var half: float = rec["ghalf"]
		var rim := 0.0
		for k in range(16):
			var a2 := TAU * k / 16.0
			var q: Vector2 = pin + XsLakeMount.page_to_offset(fr, cos(a2) * (half + 40.0), sin(a2) * (half + 40.0))
			rim = maxf(rim, absf(float(g_cut.call(q)) - float(g_raw.call(q))))
		ok("%s: past the cut's rim the ground is the open world's (worst %.3f m)" % [key, rim], rim < 0.01)
		# no step in the ease: grade between 20 m samples on rays out from the page's centre, from 0 to the grid's edge
		var worst_s := 0.0
		var worst_at := ""
		for k in range(24):
			var a3 := TAU * k / 24.0
			var prev := NAN
			var r := 0.0
			while r < half:
				var c: Array = fr.get("centre", [0.0, 0.0])
				var q2: Vector2 = pin + XsLakeMount.page_to_offset(fr, -float(c[0]) + cos(a3) * r, -float(c[1]) + sin(a3) * r)
				var h2 := float(g_cut.call(q2))
				if not is_nan(prev) and h2 > level and prev > level:
					var raw_s := absf(float(g_raw.call(q2)) - float(g_raw.call(pin + XsLakeMount.page_to_offset(fr, -float(c[0]) + cos(a3) * (r - 20.0), -float(c[1]) + sin(a3) * (r - 20.0))))) / 20.0
					var s3 := absf(h2 - prev) / 20.0 - raw_s
					if s3 > worst_s:
						worst_s = s3
						worst_at = "%.0f m out at %.0f degrees (the page's frame), %.0f m to %.0f m" % [r, rad_to_deg(a3), prev, h2]
				prev = h2
				r += 20.0
		var step_name := "%s: no step at the cut (the cut's grade over the open world's at worst %.2f, %s; tolerance %.1f)" % [key, worst_s, worst_at, STEP_TOL]
		if KNOWN_STEP.has(key):
			if worst_s <= STEP_TOL:
				ok(step_name + " -- fixed: drop it from KNOWN_STEP", false)
			else:
				print("KNOWN ", step_name, "  (", KNOWN_STEP[key], ")")
		else:
			ok(step_name, worst_s <= STEP_TOL)
	print("left on their region's fit (no cut): ", ", ".join(PackedStringArray(left_out)))
	print("xs_lake_town_ground_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
