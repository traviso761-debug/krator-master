extends SceneTree
## WHAT STANDS OF A TOWN THAT LAYS NO GROUND OF ITS OWN: godot/data/xanadu-sphere/town_solids.json.
##
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tools/town_solids.gd [-- --check]
##
## The land's low humps (krator/land_shape.gd) come up to a town's own ground, its cut. Theodiga has none under its houses: they are seated on the
## bake's ground as it was read into its records (settlements/theodiga/world/lay_town.js), so no hump may run under one. This writes its lots, ways,
## fields, greens and waters, and its villages', as the mount keeps the wild plants off them (xanadu/xa_theodiga_mount.gd keep_plants), but for what
## lies on its benches' and its fields' own cuts: 4 m squares, merged, in drawn metres. RUN IT AGAIN when the town or a village is laid anew. --check: says whether the file is what the records give (exit 1)
const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaDam := preload("res://xanadu/xa_dam.gd")
const Mount := preload("res://xanadu/xa_theodiga_mount.gd")
const FILE := "res://data/xanadu-sphere/town_solids.json"
const CELL := 4.0


class Flora:
	extends RefCounted
	var trail_bins := {}


func _initialize() -> void:
	var g: RefCounted = XaRegion.new()
	var anchor := Node3D.new()
	root.add_child(anchor)
	g.set("anchor", anchor)
	g.call("use_drawn")
	if not g.call("load_data"):
		push_error("town_solids: no drawn land here (openworld/xanadu-sphere/tools)")
		quit(1)
		return
	var s: Dictionary = XaDam.site(g)
	var D: Dictionary = g.call("set_dam", s["c"], s["way"], float(s["foot"]))
	var frame := Node3D.new()
	anchor.add_child(frame)
	frame.position = Vector3((s["c"] as Vector2).x, float(s["foot"]), (s["c"] as Vector2).y)
	frame.rotation = Vector3(0.0, float(D["yaw"]), 0.0)
	var m: RefCounted = Mount.new()
	var fl := Flora.new()
	if not m.call("setup", frame):
		push_error("town_solids: Theodiga's records are not here")
		quit(1)
		return
	m.call("keep_plants", fl)
	# (what a cut lays ground under is held by it already: the benches and the fields)
	var off: Vector2 = g.get("off")
	for b: Array in (JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-sphere/stands.json")) as Dictionary)["boxes"]:
		if str(b[-1]).begins_with("cut:"):
			var r := Rect2(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - float(b[0]), float(b[3]) - float(b[1])).grow(-CELL)
			for c: Vector2i in fl.trail_bins.keys():
				if r.has_point(Vector2(c) * CELL + Vector2.ONE * 0.5 * CELL):
					fl.trail_bins.erase(c)
	var text := "{\"format\": \"krator-town-solids\", \"version\": 1, \"from\": \"godot/tools/town_solids.gd\", \"frame\": \"drawn metres\",\n \"towns\": {\n  \"%s\": [\n%s\n  ]\n }\n}\n" % [
		Mount.TABLE_ID, ",\n".join(_boxes(fl.trail_bins, g.get("off")))]
	var here := FileAccess.get_file_as_string(FILE)
	var same := here == text
	print("town_solids: %d squares of %d m, %d lines, %s" % [fl.trail_bins.size(), CELL, text.count("\n"), "as the file has them" if same else "NOT as the file has them"])
	if OS.get_cmdline_user_args().has("--check"):
		quit(0 if same else 1)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	quit()


# the squares as boxes: rows first, and rows that are alike together
func _boxes(cells: Dictionary, off: Vector2) -> PackedStringArray:
	var rows := {}
	for c: Vector2i in cells:
		(rows.get_or_add(c.y, []) as Array).append(c.x)
	var ys := rows.keys()
	ys.sort()
	var open := {}
	var out: Array = []
	for y: int in ys:
		var xs: Array = rows[y]
		xs.sort()
		var runs := {}
		var from: int = xs[0]
		for i in xs.size():
			if i == xs.size() - 1 or int(xs[i + 1]) != int(xs[i]) + 1:
				runs[Vector2i(from, xs[i])] = true
				if i < xs.size() - 1:
					from = xs[i + 1]
		var next := {}
		for r: Vector2i in runs:
			if open.has(r) and (open[r] as Vector2i).y == y - 1:
				next[r] = Vector2i((open[r] as Vector2i).x, y)
				open.erase(r)
			else:
				next[r] = Vector2i(y, y)
		for r: Vector2i in open:
			out.append([r.x, open[r].x, r.y + 1, open[r].y + 1])
		open = next
	for r: Vector2i in open:
		out.append([r.x, open[r].x, r.y + 1, open[r].y + 1])
	out.sort()
	var t := PackedStringArray()
	for b: Array in out:
		t.append("   " + JSON.stringify([snappedf(b[0] * CELL + off.x, 0.1), snappedf(b[1] * CELL + off.y, 0.1), snappedf(b[2] * CELL + off.x, 0.1), snappedf(b[3] * CELL + off.y, 0.1)]))
	return t
