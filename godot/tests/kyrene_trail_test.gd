extends SceneTree
## The debris trail (godot/kyrene_fall/kf_trail.gd). Headless:  godot --headless --path godot -s res://tests/kyrene_trail_test.gd
## Each check has a negative: the same test on a case that must fail it.

var bad := 0


func ok(name: String, good: bool, neg: bool) -> void:
	print(("ok   " if good and not neg else "FAIL ") + name + ("" if not neg else "  (the negative passed too)"))
	if not good or neg:
		bad += 1


func _init() -> void:
	var F: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/fall.json"))
	var Trail: GDScript = load("res://kyrene_fall/kf_trail.gd")
	var a = Trail.new(F)
	var b = Trail.new(F)
	var s: Array = F.sites["trail-slabs"].px
	var x: float = s[0] * 2000.0
	var z: float = s[1] * 2000.0
	var c := Vector2i(floori(x / 500.0), floori(z / 500.0))
	var all := {}
	for j in range(-6, 7):
		for i in range(-6, 7):
			all[Vector2i(i, j)] = a.cell("house", c.x + i, c.y + j)
	var same := true
	var moved := true
	for j in range(6, -7, -1):                                                  # the other way round, from a fresh trail
		for i in range(6, -7, -1):
			same = same and str(b.cell("house", c.x + i, c.y + j)) == str(all[Vector2i(i, j)])
			moved = moved and str(b.cell("house", c.x + i + 1, c.y + j)) == str(all[Vector2i(i, j)])
	ok("a cell is the same alone, in any order", same, moved)
	var inside := func(kind: String, n: int) -> bool:
		for r in all.values():
			for p in r:
				if p[2] < Trail.SIZE[kind].x or p[2] > Trail.SIZE[kind].y or absf(p[0] - x) > 500.0 * n or absf(p[1] - z) > 500.0 * n:
					return false
		return true
	ok("every piece has its class's size and lies in its cell", inside.call("house", 8), inside.call("car", 8))
	var bare := func(px: Array) -> bool:
		return a.near("sheet", px[0] * 2000.0, px[1] * 2000.0, 1500.0).is_empty() and a.near("car", px[0] * 2000.0, px[1] * 2000.0, 1500.0).is_empty()
	var clear := true
	for q in F.trail.keep:
		clear = clear and bare.call(q)
	ok("nothing within 1.5 km of a settlement or a built station", clear, bare.call(s))
	ok("nothing 150 km off the line", bare.call([s[0] + 60.0, s[1] + 45.0]), bare.call(s))
	# what a big piece sheds: the same each time, on along the track, smaller than what shed it, and clear of its middle
	var shed: Array = Trail.spill(x, z, 30.0)
	ok("a piece sheds the same bits each time", str(shed) == str(Trail.spill(x, z, 30.0)), str(shed) == str(Trail.spill(x + 1.0, z, 30.0)))
	var fits := func(l: Array, d: float) -> bool:
		return l.all(func(p: Array) -> bool: return p[2] < d * 0.5 and Vector2(p[0] - x, p[1] - z).length() >= d * 0.41)
	ok("they are smaller than it and lie clear of it", shed.size() > 10 and fits.call(shed, 30.0), fits.call(shed, 60.0) or fits.call(shed, 10.0))
	var on := 0.0
	for p in shed:
		on += Vector2(p[0] - x, p[1] - z).dot(Trail.TRACK) / shed.size()
	ok("and were thrown on along the track", on > 0.0, on < 0.0)
	# the pieces themselves: each reaches the ground and under it, all of it hangs together, and far off it is light
	var Scrap: GDScript = load("res://kyrene_fall/kf_scrap.gd")
	for kind in Scrap.BIG + Scrap.SMALL:
		var near: ArrayMesh = Scrap.make(kind, 0)
		var far: ArrayMesh = Scrap.make(kind, 1)
		var thin: ArrayMesh = Scrap.make(kind, 2)
		var box := near.get_aabb()
		var lean := thin.get_aabb()
		ok("%s: the bare form is the same size at %d triangles" % [kind, thin.surface_get_array_len(0) / 3],
			lean.size.distance_to(box.size) < 30.0 and thin.surface_get_array_len(0) < far.surface_get_array_len(0) * 0.6, lean.size.distance_to(box.size * 2.0) < 30.0)
		var tris := [near.surface_get_array_len(0) / 3, far.surface_get_array_len(0) / 3]
		ok("%s: on the ground, about its size, %d and %d triangles" % [kind, tris[0], tris[1]],
			box.position.y < 0.0 and box.end.y > 5.0 and maxf(box.size.x, box.size.z) > 70.0 and maxf(box.size.x, box.size.z) < 130.0 and tris[0] < 6000 and tris[1] < 1600 and tris[1] < tris[0],
			box.position.y + box.size.y < 0.0 or tris[0] < tris[1])
		var f := near.get_faces()
		ok("%s: nothing of it hangs in the air" % kind, _loose(f) == 0, _loose(f + PackedVector3Array([Vector3(0, 300, 0), Vector3(4, 300, 0), Vector3(0, 300, 4)])) == 0)
	var n_house: int = a.near("house", x, z, 8000.0).size()
	print("     at trail-slabs: %d house-sized within 8 km, %d car-sized within 3 km, %d sheets within 1 km, %d towers within 10 km" % [
		n_house, a.near("car", x, z, 3000.0).size(), a.near("sheet", x, z, 1000.0).size(), a.towers(x, z, 10000.0).size()])
	print("KYRENE TRAIL: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(bad)


## how many parts of a piece reach neither the ground nor another part, by a grid of 3 units (the piece is 100 across)
static func _loose(f: PackedVector3Array) -> int:
	var cells := {}
	for i in range(0, f.size(), 3):
		var a := f[i]
		var u := f[i + 1] - a
		var w := f[i + 2] - a
		var n := maxi(1, ceili(maxf(maxf(u.length(), w.length()), (u - w).length()) / 2.0))
		for p in n + 1:
			for q in n + 1 - p:
				cells[Vector3i(((a + u * p / n + w * q / n) / 3.0).floor())] = true
	var parts := 0
	while not cells.is_empty():
		var q: Array = [cells.keys()[0]]
		cells.erase(q[0])
		var ground := false
		while not q.is_empty():
			var c: Vector3i = q.pop_back()
			ground = ground or c.y <= 0
			for x in range(-1, 2):
				for y in range(-1, 2):
					for z in range(-1, 2):
						if cells.erase(c + Vector3i(x, y, z)):
							q.append(c + Vector3i(x, y, z))
		if not ground:
			parts += 1
	return parts
