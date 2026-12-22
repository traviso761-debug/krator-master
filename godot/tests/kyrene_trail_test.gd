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
	var n_house: int = a.near("house", x, z, 8000.0).size()
	print("     at trail-slabs: %d house-sized within 8 km, %d car-sized within 3 km, %d sheets within 1 km, %d towers within 10 km" % [
		n_house, a.near("car", x, z, 3000.0).size(), a.near("sheet", x, z, 1000.0).size(), a.towers(x, z, 10000.0).size()])
	print("KYRENE TRAIL: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(bad)
