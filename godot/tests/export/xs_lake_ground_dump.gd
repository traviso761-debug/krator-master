extends SceneTree
## The open world's ground round each lake town, dumped for tools/fit_lake_town.py --ground xs01 (the towns fitted to the ground
## the player walks: xs01's bake, krator/xa_region_ground.gd's height_at, before any town's own cut):
##   & <godot> --headless --path godot --script res://tests/export/xs_lake_ground_dump.gd ['--' --town=<key>]
## Per town of godot/data/xanadu-lake/towns.json with a row in the town table: a grid in the sphere's frame (metres east and south
## of px 960,1540), centred on the table's pin, HALF m each way every CELL m, float32 little-endian rows north to south, west to
## east, written to settlements/xanadu-lake/ground-xs01/<key>.f32 with <key>.json (its frame and the ground's source).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const HALF := 3600.0
const CELL := 10.0
const OUT := "settlements/xanadu-lake/ground-xs01/"


func _initialize() -> void:
	var only := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			only = a.substr(7)
	var region: RefCounted = XaRegion.new()
	if not bool(region.call("load_data")):
		print("xs_lake_ground_dump: no ground (godot/data/xanadu-ground)")
		quit(1)
		return
	var root := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(root + OUT)
	var table: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	var gidx: Dictionary = KData.read_json("res://data/xanadu-ground/index.json")
	var n := int(round(2.0 * HALF / CELL)) + 1
	for r_v: Variant in (table["towns"] as Array):
		var r: Dictionary = r_v
		var key := str(r.get("tune_key", ""))
		if key == "" or str(r.get("kind", "")) != "lake-town" or (only != "" and key != only):
			continue
		var pin := Vector2(float(r["x"]), float(r["z"]))
		var buf := PackedFloat32Array()
		buf.resize(n * n)
		var t0 := Time.get_ticks_msec()
		for j in range(n):
			for i in range(n):
				var s: Vector2 = region.call("sphere_to_scene", pin.x - HALF + i * CELL, pin.y - HALF + j * CELL)
				buf[j * n + i] = float(region.call("height_at", s.x, s.y))
		var f := FileAccess.open(root + OUT + key + ".f32", FileAccess.WRITE)
		f.store_buffer(buf.to_byte_array())
		f.close()
		var meta := {"format": "krator-lake-ground-xs01", "key": key, "pin": [pin.x, pin.y], "half": HALF, "cell": CELL, "n": n,
			"frame": "the sphere's: metres east (x) and south (z) of px 960,1540; rows north to south (z up), west to east (x up)",
			"source": "krator/xa_region_ground.gd height_at, xs01's bake godot/data/xanadu-ground (%s)" % str(gidx.get("baked", gidx.get("version", ""))),
			"level": float(table.get("lake_level_m", -520.0))}
		var fm := FileAccess.open(root + OUT + key + ".json", FileAccess.WRITE)
		fm.store_string(JSON.stringify(meta, "  "))
		fm.close()
		print("%s: %d x %d in %d ms" % [key, n, n, Time.get_ticks_msec() - t0])
	quit(0)
