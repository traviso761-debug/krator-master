extends SceneTree
## Out of Darling and back: from the stair's foot down Gate Street, out by the great gate, a kilometre into the wreckage and home again.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_darling_field_test.gd      Each check with a negative that must fail.
## Needs the kit's pack: python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3

const Walks := preload("res://tests/kyrene_trail_walk_test.gd")

var bad := 0
var s: Node3D
var jolt := 0.0                             # the most the walker's feet jumped in a frame
var under := 0                              # frames spent under the sand


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "kf-darling"
	root.add_child(s)
	await process_frame
	s.clock = null                                                              # its people stay as they are: they have their own test
	var d: RefCounted = s._darling
	var street := []
	for l: Dictionary in d.plan().streets:
		if l.id == "dl-gate":
			for v: Array in l.line:
				street.append(s._xz(v[0], v[1]))
	street.reverse()                                                            # from the stair out
	var road := _at(d.tube_at(0.0, -90.0))
	var far := _at(d.tube_at(0.0, -1000.0))
	await s.walk(street[0].dot(s._ax), street[0].dot(s._side), street[1].dot(s._ax), street[1].dot(s._side))
	# --- the gate is the way out
	var f: CharacterBody3D = s._foot
	var bar := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(40, 20, 40)
	bar.add_child(c)
	var gate := _at(d.tube_at(0.0, 0.0))
	bar.position = Vector3(gate.x, s.height(gate.x, gate.y), gate.y)
	s.add_child(bar)
	var barred: bool = await _follow(PackedVector2Array(street + [road]))
	bar.free()
	f.start(s, street[0], street[1] - street[0])
	var out: bool = await _follow(PackedVector2Array(street + [road]))
	ok("the great gate lets the walker out", out, barred)
	# --- on into the wreckage
	var here := Vector2(f.position.x, f.position.z)
	var path := Walks.way(s, here, far)
	ok("there is an open way on into the wreckage", path.size() > 200, Walks.way(s, here, far, 90.0).size() > 200)
	jolt = 0.0
	under = 0
	var there: bool = await _follow(path)
	here = Vector2(f.position.x, f.position.z)
	ok("it is walked, %d m from the gate, with solid sand all the way" % here.distance_to(gate), there and under == 0 and jolt < 0.7, here.distance_to(gate) < 800.0)
	print("     the most the feet rose or fell in a frame: %.2f m; %d solids standing" % [jolt, s.field.standing()])
	var round: Array = s.field.gather(here).filter(func(q: Array) -> bool: return q[2] > 0.9 and not q[0] in ["drift", "scar"] and q[3].distance_to(here) < 300.0)
	var town: Array = s.field.gather(here).filter(func(q: Array) -> bool: return s._cleared(q[3]))
	ok("wreckage lies round about there (%d pieces within 300 m), and none in the town" % round.size(), round.size() > 20 and town.is_empty(), town.size() > 20)
	var near: Array = s.field.nearest(8.0, 40.0, here)
	ok("and what lies there is solid", await _blocked(near, true), await _blocked(near, false))
	# --- home again
	f.start(s, here, gate - here)
	path.reverse()
	street.reverse()
	var home: bool = await _follow(path + PackedVector2Array(street))
	here = Vector2(f.position.x, f.position.z)
	ok("and home again to the stair", home and here.distance_to(street[-1]) < 3.0, here.distance_to(gate) < 3.0)
	# --- the long trail takes up where the town's pickings end
	var on: Vector2 = s._ax * 6000.0
	s.field.gather(on)
	var least := INF
	var n := 0
	for k: Array in s.field._cells:
		for q: Array in s.field._cells[k]:
			least = minf(least, q[3].length())
			n += 1
	ok("the trail is there 6 km up the track (%d pieces in reach), its nearest %.1f km from the town" % [n, least / 1000.0], n > 100 and least > 3500.0, least > 9000.0)
	print("KYRENE DARLING FIELD: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


func _at(v: Vector2) -> Vector2:
	return s._xz(v.x, v.y)


func _follow(go: PackedVector2Array) -> bool:
	var f: CharacterBody3D = s._foot
	f.go = go.duplicate()
	f.stuck = 0
	var last := f.position.y
	for k in 30000:
		await physics_frame
		jolt = maxf(jolt, absf(f.position.y - last)) if k > 30 else 0.0
		last = f.position.y
		if f.position.y < s.height(f.position.x, f.position.z) - 0.35:
			under += 1
		if f.go.is_empty():
			return true
		if f.stuck > 150:
			print("     held at s %.1f c %.1f" % [Vector2(f.position.x, f.position.z).dot(s._ax), Vector2(f.position.x, f.position.z).dot(s._side)])
			f.go = PackedVector2Array()
			return false
	return false


## does a piece stop or lift whoever walks at its middle
func _blocked(q: Array, solid: bool) -> bool:
	var f: CharacterBody3D = s._foot
	var from: Vector2 = q[3] + Vector2(q[2] + 4.0, 0)
	s.field.unstand()
	var was: Array = s.field._close
	if not solid:
		s.field._close = []
	else:
		s.field.now(from, true)
		s.field.stand(from, true)
		was = s.field._close
	f.start(s, from, Vector2(-1, 0))
	f.go = PackedVector2Array([q[3], q[3] - Vector2(q[2] + 4.0, 0)])
	f.stuck = 0
	var hit := false
	for k in 1500:
		await physics_frame
		if f.go.is_empty():
			break
		if f.stuck > 60 or f.position.y - s.height(f.position.x, f.position.z) > q[2] * 0.2 + 0.8:
			hit = true
			break
	f.go = PackedVector2Array()
	s.field._close = was
	return hit
