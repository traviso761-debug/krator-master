extends SceneTree
## The drawn land round the long trails as the GAME leaves it, once every cut is laid (the towns' floors, the dam, the rivers' beds, the
## landforms), with every settlement's lots and ways. The bake that draws the trails comes before all of these and knows none of them: a line it
## chose by itself ran through Lake Erehwon's villages and into the gorge the dam's cut opens. openworld/xanadu-sphere/tools/lay_trail_lines.py
## lays and checks the trails' lines (openworld/xanadu-sphere/trails.json) on what this writes. RUN IT AGAIN when a town, a cut or a river by a
## trail is placed or moved, then that tool:
##   python tools/harness.py lock --lane auto --stall 60 --desc trail-ground -- godot --headless --path godot --script res://tools/xanadu_trail_ground.gd -- --drawn --no-flora --no-grass --no-life
## Writes openworld/xanadu-sphere/.cache/trail-ground/ (git-ignored), in drawn metres as the bake has them (the scene's and the region's `off`):
##   ground.f32, baked.f32, lake.f32   the ground, the bake's own there, and a lake's level (nan where there is none), CELL metres apart
##   land.json                         where those lie, the rivers' lines as they are cut, and the settlements' lots (corners) and ways; "floors": which
##                                     of them are Lake Erehwon's villages, that bring their own ground (xsphere/xs_lake_mount.gd)

const OUT := "res://../openworld/xanadu-sphere/.cache/trail-ground/"
const CELL := 16.0              # the bake's own
const MARGIN := 2400.0          # metres past the long trails' box: room to go round

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 20:
		return false
	var region: RefCounted = scene.get("region")
	var off: Vector2 = region.get("off")
	# the ground without the benches the game lays under the trails as they run now (krator/trail_bench.gd)
	region.call("set_trail_bench", {})
	var box := Rect2()
	for t: Dictionary in (region.get("idx") as Dictionary).get("trails", []):
		if str(t.get("id", "")).trim_prefix("xd.trail.").is_valid_int():
			for p: Array in t["pts"]:
				var q := Vector2(float(p[0]), float(p[1]))
				box = Rect2(q, Vector2.ZERO) if box == Rect2() else box.expand(q)
	box = box.grow(MARGIN)
	var s0 := floorf(box.position.x / CELL) * CELL
	var t0 := floorf(box.position.y / CELL) * CELL
	var nx := ceili((box.end.x - s0) / CELL) + 1
	var nz := ceili((box.end.y - t0) / CELL) + 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var what := {
		"ground": func(s: float, t: float) -> float: return region.call("height_at", s - off.x, t - off.y),
		"baked": func(s: float, t: float) -> float: return region.call("_region_h", s, t, 0, null),
		"lake": func(s: float, t: float) -> float: return float((region.call("lake_at", s - off.x, t - off.y) as Dictionary).get("level", NAN)),
	}
	for name: String in what:
		var v := PackedFloat32Array()
		v.resize(nx * nz)
		var f: Callable = what[name]
		for j in nz:
			for i in nx:
				v[j * nx + i] = f.call(s0 + i * CELL, t0 + j * CELL)
		_write(name + ".f32", v.to_byte_array())
		print("trail ground: %s, %d x %d" % [name, nx, nz])
	var villages: RefCounted = scene.get("lake_towns")
	var doc := {"s0": s0, "t0": t0, "cell": CELL, "nx": nx, "nz": nz, "rivers": [], "lots": [], "ways": [],
			"floors": [] if villages == null else (villages.get("towns") as Array).map(func(t: Dictionary) -> String: return str(t["key"]))}
	for st: Dictionary in region.get("region_streams"):
		if str(st["id"]).begins_with("xd.river."):
			doc["rivers"].append({"id": st["id"], "pts": (st["pts"] as Array).map(func(p: Variant) -> Array: return _at(Vector2(p[0], p[1]) + off))})
	for G: Dictionary in scene.call("settlement_grounds"):
		var xf: Transform3D = G["xf"]
		var to := func(x: float, z: float) -> Array:
			var p := xf * Vector3(x, 0.0, z)
			return _at(Vector2(p.x, p.z) + off)
		for L: Dictionary in G["lots"]:
			var a := Vector2.from_angle(-float(L.get("ry", 0.0))) * float(L.get("w", 8.0)) * 0.5
			var b := Vector2(-a.y, a.x).normalized() * float(L.get("d", 8.0)) * 0.5
			var c := Vector2(float(L.get("x", 0.0)), float(L.get("z", 0.0)))
			var q := [c - a - b, c + a - b, c + a + b, c - a + b]
			doc["lots"].append({"of": G["name"], "key": str(L.get("key", "")), "q": q.map(func(p: Vector2) -> Array: return to.call(p.x, p.y))})
		for w: Dictionary in G["ways"]:
			doc["ways"].append({"of": G["name"], "cls": str(w.get("cls", "")), "w": float(w.get("w", 4.5)), "pts": (w["pts"] as Array).map(func(p: Array) -> Array: return to.call(float(p[0]), float(p[1])))})
	_write("land.json", JSON.stringify(doc).to_utf8_buffer())
	print("trail ground: %d rivers, %d lots, %d ways -> openworld/xanadu-sphere/.cache/trail-ground" % [doc["rivers"].size(), doc["lots"].size(), doc["ways"].size()])
	quit(0)
	return true


func _at(p: Vector2) -> Array:
	return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)]


func _write(name: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path(OUT + name), FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()
