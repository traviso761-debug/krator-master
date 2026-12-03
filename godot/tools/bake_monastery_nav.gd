extends SceneTree
## Longsong's navmesh, baked from its case's collision in the valley scene (oidong/ov_monastery.gd bake_nav) and saved as
## tiles to res://data/oidong-valley/longsong/monastery-nav (tile_<x>_<z>.res, LFS) with nav.json (its settings, its
## tiles, its polygons). Run after the case, the station's site or the door opening changes:
##   & <godot> --headless --path godot --script res://tools/bake_monastery_nav.gd
const Monastery := preload("res://oidong/ov_monastery.gd")
var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	var a := PackedStringArray(["--no-flora", "--no-villages", "--no-shrines"])
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	var m: RefCounted = scene.get("monastery")
	if m == null:
		push_error("bake_monastery_nav: no monastery in the scene (is the case in this checkout?)")
		quit(1)
		return true
	var t0 := Time.get_ticks_msec()
	var tiles: Array = m.call("bake_nav")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Monastery.NAV_DIR))
	for f in DirAccess.get_files_at(Monastery.NAV_DIR):
		if f.ends_with(".res"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(Monastery.NAV_DIR.path_join(f)))
	var n := 0
	var rows: Array = []
	for t_v: Variant in tiles:
		var t: NavigationMesh = t_v
		var at: Array = t.get_meta("tile")
		t.remove_meta("tile")
		var name := "tile_%+05d_%+05d.res" % [int(at[0]), int(at[1])]
		ResourceSaver.save(t, Monastery.NAV_DIR.path_join(name), ResourceSaver.FLAG_COMPRESS)
		rows.append({"file": name, "x": at[0], "z": at[1], "polygons": t.get_polygon_count()})
		n += t.get_polygon_count()
	var doc := {"format": "krator-monastery-nav", "version": 1, "from": "godot/tools/bake_monastery_nav.gd (oidong/ov_monastery.gd bake_nav)",
		"frame": "the monastery case's own (page) frame: the regions are children of the case's node", "settings": Monastery.NAV,
		"tiles": rows, "polygons": n, "ms": Time.get_ticks_msec() - t0}
	var f := FileAccess.open(Monastery.NAV_DIR.path_join("nav.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " ") + "\n")
	f.close()
	print("bake_monastery_nav: %d tiles, %d polygons in %d ms" % [tiles.size(), n, int(doc["ms"])])
	quit(0)
	return true
