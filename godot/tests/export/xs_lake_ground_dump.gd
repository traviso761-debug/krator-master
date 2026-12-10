extends SceneTree
## The open world's ground round each lake town, dumped for tools/fit_lake_town.py --ground xs01 (the towns fitted to the ground
## the player walks: xs01's bake, krator/xa_region_ground.gd's height_at, before any town's own cut):
##   & <godot> --headless --path godot --script res://tests/export/xs_lake_ground_dump.gd ['--' --town=<key>] [--drawn]
## Per town of godot/data/xanadu-lake/towns.json with a row in the town table: a grid in the sphere's frame (metres east and south
## of px 960,1540), centred on the table's pin, HALF m each way every CELL m, float32 little-endian rows north to south, west to
## east, written to settlements/xanadu-lake/ground-xs01/<key>.f32 with <key>.json (its frame and the ground's source).
## --drawn: THE DRAWN WORLD (xa_region_ground use_drawn: godot/data/xanadu-drawn, the open world the gallery opens, git-ignored:
## hard-link it from xs01's worktree). Each town at its drawn point (the bake's idx "towns": the table row's id), DRAWN_HALF m
## each way, to settlements/xanadu-lake/ground-drawn/. The ground before the open world's carves (dam, basins, lakes, rivers,
## gullies, trail: xanadu_open sets those; the dump is the bake's own)

const XaRegion := preload("res://krator/xa_region_ground.gd")
const HALF := 3600.0
const CELL := 10.0
const OUT := "settlements/xanadu-lake/ground-xs01/"
const OUT_DRAWN := "settlements/xanadu-lake/ground-drawn/"
const DRAWN_HALF := 3600.0


func _initialize() -> void:
	var only := ""
	var drawn := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			only = a.substr(7)
		elif a == "--drawn":
			drawn = true
	var region: RefCounted = XaRegion.new()
	if drawn:
		region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("xs_lake_ground_dump: no ground (godot/data/%s)" % ("xanadu-drawn" if drawn else "xanadu-ground"))
		quit(1)
		return
	var root := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/") + "/"
	var out := OUT_DRAWN if drawn else OUT
	var half := DRAWN_HALF if drawn else HALF
	DirAccess.make_dir_recursive_absolute(root + out)
	var table: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	var gidx: Dictionary = KData.read_json("res://data/xanadu-drawn/index.json" if drawn else "res://data/xanadu-ground/index.json")
	var n := int(round(2.0 * half / CELL)) + 1
	for r_v: Variant in (table["towns"] as Array):
		var r: Dictionary = r_v
		var key := str(r.get("tune_key", ""))
		if key == "" and str(r.get("id", "")) == "spher0north1":
			key = "pher"
		if key == "" or (str(r.get("kind", "")) != "lake-town" and key != "pher") or (only != "" and key != only):
			continue
		var pin := Vector2(float(r["x"]), float(r["z"]))
		if drawn:
			pin = region.call("drawn_point", str(r["id"]))
			if pin.x == INF:
				print("%s: no drawn point for %s" % [key, str(r["id"])])
				continue
		var buf := PackedFloat32Array()
		buf.resize(n * n)
		var t0 := Time.get_ticks_msec()
		for j in range(n):
			for i in range(n):
				var s: Vector2 = region.call("sphere_to_scene", pin.x - half + i * CELL, pin.y - half + j * CELL)
				buf[j * n + i] = float(region.call("height_at", s.x, s.y))
		var f := FileAccess.open(root + out + key + ".f32", FileAccess.WRITE)
		f.store_buffer(buf.to_byte_array())
		f.close()
		var meta := {"format": "krator-lake-ground-drawn" if drawn else "krator-lake-ground-xs01", "key": key, "pin": [pin.x, pin.y], "half": half, "cell": CELL, "n": n,
			"frame": "the sphere's: metres east (x) and south (z) of px 960,1540; rows north to south (z up), west to east (x up)",
			"source": "krator/xa_region_ground.gd height_at, xs01's bake godot/data/%s (%s)" % ["xanadu-drawn" if drawn else "xanadu-ground", str(gidx.get("baked", gidx.get("version", "")))], "table_pin": [float(r["x"]), float(r["z"])], "id": str(r["id"]),
			"level": float(table.get("lake_level_m", -520.0))}
		var fm := FileAccess.open(root + out + key + ".json", FileAccess.WRITE)
		fm.store_string(JSON.stringify(meta, "  "))
		fm.close()
		print("%s: %d x %d in %d ms" % [key, n, n, Time.get_ticks_msec() - t0])
	quit(0)
