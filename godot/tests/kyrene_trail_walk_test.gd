extends SceneTree
## Can the debris field be walked, and is it solid? Two stops: a walk of 400 m by open sand, a walk into a wreck, and the field that comes along.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_trail_walk_test.gd      Each check with a negative that must fail.

var bad := 0
var s: Node3D


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "trail-chasms"
	root.add_child(s)
	await process_frame
	await _stop("trail-chasms")
	s.show_site("trail-slabs")
	await _stop("trail-slabs")
	print("KYRENE TRAIL WALK: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


func _stop(id: String) -> void:
	# --- into the side of a big piece
	var q: Array = s.field.nearest(12.0, 40.0)
	await _go(q[3] + Vector2(q[2] + 6.0, 0))
	var with := await _through(q)
	s.field.unstand()
	s.field._close = []                                                         # only the sand
	await _go(q[3] + Vector2(q[2] + 6.0, 0), false)
	s._foot.position.y += 0.5
	var without := await _through(q)
	ok("%s: a %s %d m across stops or lifts whoever walks into it" % [id, q[0], q[2]], with, without)
	# --- 400 m of open ground, bearing round what is in the way
	await _go(Vector2.ZERO)
	var from := Vector2(s._foot.position.x, s._foot.position.z)
	var to := from + Vector2(400, 0)
	var path := way(s, from, to)
	ok("%s: there is an open way 400 m on" % id, path.size() > 40, way(s, from, to, 60.0).size() > 40)
	s._foot.go = path.duplicate()
	var fell := 0
	var worst := 0
	var most := 0
	var frames := 0
	while not s._foot.go.is_empty() and frames < 12000 and s._foot.stuck < 180:
		await physics_frame
		frames += 1
		var p: Vector3 = s._foot.position
		if p.y < s.height(p.x, p.z) - 0.35:
			fell += 1
		worst = maxi(worst, s._foot.stuck)
		most = maxi(most, s.field.standing())
	var p := Vector2(s._foot.position.x, s._foot.position.z)
	print("     walked %d m of way in %d s; at most %d frames held up; %d solids at once" % [path.size() * 2, frames / 60, worst, most])
	ok("%s: it is walked to the end on the sand's own surface" % id, s._foot.go.is_empty() and fell == 0, p.distance_to(from) < 380.0)
	ok("%s: no more is solid than is near" % id, most < 260, most < 9)
	# --- the field came along, and it is the same field one finds by going straight there
	s.field.wait()
	var here := _names(s.field.gather(p), p, 500.0)
	s.field.clear()
	s.show_site(id)
	var fresh := _names(s.field.gather(p), p, 500.0)
	ok("%s: the field where the walk ends is the one that is always there (%d pieces within 500 m)" % [id, here.size()], here.size() > 50 and here == fresh, here == _names(s.field.gather(p + Vector2(3000, 0)), p, 500.0))


func _go(at: Vector2, all := true) -> void:
	await s.walk(at.dot(s._ax), at.dot(s._side), at.dot(s._ax) + 1.0, at.dot(s._side)) if all else null
	s._foot.go = PackedVector2Array()
	s._foot.velocity = Vector3.ZERO
	if not all:
		s._foot.position = Vector3(at.x, s.height(at.x, at.y) + 0.1, at.y)
	s._foot.stuck = 0


## walk straight at a piece's middle and out the other side: true if it stopped, turned or lifted the walker
func _through(q: Array) -> bool:
	var f: CharacterBody3D = s._foot
	f.go = PackedVector2Array([q[3], q[3] - Vector2(q[2] + 6.0, 0)])
	for k in 1500:
		await physics_frame
		if f.go.is_empty():
			return false
		var up: float = f.position.y - s.height(f.position.x, f.position.z)
		if f.stuck > 60 or up > q[2] * 0.2 + 0.8:
			f.go = PackedVector2Array()
			return true
	return true


## a way from a to b by open sand, a point every 2 m or so, `wide` metres clear of everything that stands; empty if there is none
static func way(on: Node3D, a: Vector2, b: Vector2, wide := 1.2) -> PackedVector2Array:
	var g := AStarGrid2D.new()
	var end := Vector2i(((b - a) / 2.0).round())
	g.region = Rect2i(Vector2i.ZERO, Vector2i.ONE).expand(end).grow(60)
	g.cell_size = Vector2(2, 2)
	g.offset = a
	g.update()
	var seen := {}
	for m in ceili(a.distance_to(b) / 200.0) + 1:
		var e := a.move_toward(b, m * 200.0)
		for q: Array in on.field.gather(e):
			if q[2] < 0.9 or q[0] in ["drift", "scar"] or q[3].distance_to(e) > 300.0 or seen.has(q[3]):
				continue
			seen[q[3]] = true
			var r: float = q[2] * 0.75 + wide
			var c := Vector2i(((q[3] - a) / 2.0).round())
			var n := ceili(r / 2.0)
			for i in range(-n, n + 1):
				for j in range(-n, n + 1):
					var k := c + Vector2i(i, j)
					if g.is_in_boundsv(k) and (a + Vector2(k) * 2.0).distance_to(q[3]) < r:
						g.set_point_solid(k)
	g.set_point_solid(Vector2i.ZERO, false)
	return g.get_point_path(Vector2i.ZERO, end, false)


func _names(all: Array, p: Vector2, r: float) -> Array:
	var out := all.filter(func(q: Array) -> bool: return q[3].distance_to(p) < r).map(func(q: Array) -> String: return "%s %s %.3f" % [q[0], q[1], q[2]])
	out.sort()
	return out
