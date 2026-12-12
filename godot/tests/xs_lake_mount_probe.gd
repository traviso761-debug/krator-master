extends SceneTree
## A probe (not a gate): how each lake town's page lots sit on the open world's ground (krator/xa_region_ground.gd, xs01's bake).
##   & <godot> --headless --path godot --script res://tests/xs_lake_mount_probe.gd
## Per town: the land lots' footprint relief on the open world's ground (max - min over the corners: what a dug-in footing
## must take), the page's floor against the open world's ground at the lot's middle, and the water pieces against the lake.

const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XaRegion := preload("res://krator/xa_region_ground.gd")


func _initialize() -> void:
	var region: RefCounted = XaRegion.new()
	if not bool(region.call("load_data")):
		print("no ground")
		quit(1)
		return
	var table: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	var rows := {}
	for r_v: Variant in (table["towns"] as Array):
		var r: Dictionary = r_v
		if r.has("tune_key"):
			rows[str(r["tune_key"])] = r
	var lake: Dictionary = KData.read_json(XsLakeMount.LAKE_TOWNS)
	for t_v: Variant in (lake["towns"] as Array):
		var t: Dictionary = t_v
		var key := str(t["key"])
		if not rows.has(key) or (t.get("lots", []) as Array).is_empty():
			print(key, ": no row or no lots")
			continue
		var row: Dictionary = rows[key]
		var pin := Vector2(float(row["x"]), float(row["z"]))
		# the open world's waterline along the page's own lakeward line through its landing (page (0, z), z toward the lake):
		# where its ground first falls under the level, against the page's landing at z 0
		var fr0: Dictionary = t["frame"]
		var cross := INF
		for k in range(-150, 151):
			var zz := float(k) * 20.0
			var o2: Vector2 = pin + XsLakeMount.page_to_offset(fr0, 0.0, -zz)
			var s2: Vector2 = region.call("sphere_to_scene", o2.x, o2.y)
			if float(region.call("height_at", s2.x, s2.y)) < float(fr0.get("level", -520.0)):
				cross = zz
				break
		var sp: Vector2 = region.call("sphere_to_scene", pin.x, pin.y)
		print("%-13s pin ground %.0f m; the open world's first water on the page's line at page z %s (the page's landing at 0, -3000 to 3000)" % [key, float(region.call("height_at", sp.x, sp.y)), str(cross)])
		var level := float((t["frame"] as Dictionary).get("level", -520.0))
		var relief: Array = []
		var dfloor: Array = []
		var wet := 0
		var water_dry := 0
		var n := 0
		for e_v: Variant in XsLakeMount.world_lots(t, pin):
			var e: Dictionary = e_v
			var L: Dictionary = e["lot"]
			var hs: Array = []
			for q_v: Variant in XsLakeMount.footprint(e["p"], float(e["yaw"]), float(L["w"]), float(L["d"])):
				var s: Vector2 = region.call("sphere_to_scene", (q_v as Vector2).x, (q_v as Vector2).y)
				hs.append(float(region.call("height_at", s.x, s.y)))
			if bool(L.get("water", false)):
				if float(hs[0]) > level + 1.0:
					water_dry += 1
				continue
			n += 1
			relief.append(float(hs.max()) - float(hs.min()))
			dfloor.append(level + float(L["y"]) - float(hs[0]))
			if float(hs.min()) < level:
				wet += 1
		relief.sort()
		dfloor.sort()
		var med := func(a: Array) -> float: return float(a[a.size() / 2]) if not a.is_empty() else 0.0
		var p90 := func(a: Array) -> float: return float(a[int(a.size() * 0.9)]) if not a.is_empty() else 0.0
		print("%-13s %4d land: relief med %.1f p90 %.1f max %.1f; page floor - ground med %.1f [%.1f .. %.1f]; under the lake %d; water pieces on dry ground %d" % [
			key, n, med.call(relief), p90.call(relief), float(relief.max()) if not relief.is_empty() else 0.0, med.call(dfloor),
			float(dfloor.min()) if not dfloor.is_empty() else 0.0, float(dfloor.max()) if not dfloor.is_empty() else 0.0, wet, water_dry])
	quit(0)
