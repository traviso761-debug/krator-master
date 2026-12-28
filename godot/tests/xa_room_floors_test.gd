extends SceneTree
## The hollow rooms' floors as colliders (xanadu/xa_rooms.gd _proto_shapes), headless: a rectangular floor is one box filling just the
## space of its polygon under its walking surface; any other floor is triangular slabs; no floor is lost.
##   godot --headless --path godot -s res://tests/xa_room_floors_test.gd

const XaRooms := preload("res://xanadu/xa_rooms.gd")
var passes := 0
var fails := 0


func ok(what: String, good: bool, note := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", what, "" if note == "" else "  (%s)" % note])


static func _area(poly: PackedVector2Array) -> float:
	var a := 0.0
	for k in poly.size():
		a += poly[k].cross(poly[(k + 1) % poly.size()])
	return absf(a) * 0.5


## a floor entry's plan area, top and bottom
static func _measure(e: Array) -> Array:
	var xf: Transform3D = e[1]
	if e[0] is BoxShape3D:
		var s := (e[0] as BoxShape3D).size
		return [s.x * s.z, xf.origin.y + s.y * 0.5, xf.origin.y - s.y * 0.5]
	var pts := (e[0] as ConvexPolygonShape3D).points
	var ys: Array = []
	var top := PackedVector2Array()
	for p: Vector3 in pts:
		ys.append(p.y)
	for p: Vector3 in pts:
		if is_equal_approx(p.y, float(ys.max())):
			top.append(Vector2(p.x, p.z))
	return [_area(top), ys.max(), ys.min()]


func _initialize() -> void:
	var items := XaRooms.items()
	var floors := 0
	var boxes := 0
	var hulls := 0
	var bad_area := 0
	var bad_y := 0
	var bad_box := 0
	for ik: String in items.keys():
		var fl: Array = ((items[ik] as Dictionary).get("walk", {}) as Dictionary).get("floors", [])
		if fl.is_empty():
			continue
		var tpl := XaRooms._proto_shapes(ik.get_slice("#", 0), int(ik.get_slice("#", 1)) if "#" in ik else 0)
		if XaRooms.item(ik.get_slice("#", 0), int(ik.get_slice("#", 1)) if "#" in ik else 0) != items[ik]:
			continue
		var want := {}
		var rects := {}
		for f: Dictionary in fl:
			var poly := PackedVector2Array()
			for q: Array in f["pts"]:
				poly.append(Vector2(float(q[0]), float(q[1])))
			var yk := roundi(float(f["y"]) * 1000.0)
			want[yk] = float(want.get(yk, 0.0)) + _area(poly)
			var r := Rect2(poly[0], Vector2.ZERO)
			for q: Vector2 in poly:
				r = r.expand(q)
			rects["%d|%.3f,%.3f,%.3f,%.3f" % [yk, r.get_center().x, r.get_center().y, r.size.x, r.size.y]] = true
			floors += 1
		var got := {}
		for e: Array in tpl["entries"]:
			if str(e[2]) != "RoomFloor":
				continue
			var m := _measure(e)
			var yk := roundi(float(m[1]) * 1000.0)
			got[yk] = float(got.get(yk, 0.0)) + float(m[0])
			if absf(float(m[1]) - float(m[2]) - XaRooms.FLOOR_T) > 0.001:
				bad_y += 1
			if e[0] is BoxShape3D:
				boxes += 1
				var c := (e[1] as Transform3D).origin
				var s := (e[0] as BoxShape3D).size
				if not rects.has("%d|%.3f,%.3f,%.3f,%.3f" % [yk, c.x, c.z, s.x, s.z]):
					bad_box += 1
			else:
				hulls += 1
		for yk: int in want.keys():
			if absf(float(got.get(yk, 0.0)) - float(want[yk])) > maxf(0.01, float(want[yk]) * 0.001):
				bad_area += 1
	ok("the record's floors were read", floors > 15000, "%d floors: %d boxes, %d slabs" % [floors, boxes, hulls])
	ok("most floors are one box", boxes > floors * 0.95 and hulls > 0)
	ok("every storey's floor area is kept", bad_area == 0, "%d storeys off" % bad_area)
	ok("every floor is FLOOR_T thick under its walking surface", bad_y == 0, "%d off" % bad_y)
	ok("every box is just its floor's rectangle", bad_box == 0, "%d off" % bad_box)
	var L := func(a: Array) -> Rect2:
		return XaRooms._rect_of(PackedVector2Array(a))
	ok("a rectangle is one, from any corner and either way round", L.call([Vector2(0, 0), Vector2(4, 0), Vector2(4, 3), Vector2(0, 3)]) == Rect2(0, 0, 4, 3)
		and L.call([Vector2(4, 3), Vector2(4, 0), Vector2(0, 0), Vector2(0, 3)]) == Rect2(0, 0, 4, 3))
	ok("  negative: a turned square, a trapezium, a crossed ring, an L and a sliver are none",
		not (L.call([Vector2(2, 0), Vector2(4, 2), Vector2(2, 4), Vector2(0, 2)]) as Rect2).has_area()
		and not (L.call([Vector2(0, 0), Vector2(4, 0), Vector2(3, 3), Vector2(0, 3)]) as Rect2).has_area()
		and not (L.call([Vector2(0, 0), Vector2(4, 3), Vector2(4, 0), Vector2(0, 3)]) as Rect2).has_area()
		and not (L.call([Vector2(0, 0), Vector2(4, 0), Vector2(4, 1), Vector2(1, 1), Vector2(1, 3), Vector2(0, 3)]) as Rect2).has_area()
		and not (L.call([Vector2(0, 0), Vector2(4, 0), Vector2(4, 0.01), Vector2(0, 0.01)]) as Rect2).has_area())
	print("xa_room_floors_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)