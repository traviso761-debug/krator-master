extends SceneTree
## The core behind the wreck's hub: its way in on foot, its lock and its key, its fittings and what is in them.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_core_test.gd      Each check with a negative that must fail.

const Core := preload("res://kyrene_fall/kf_core.gd")
const Fit := preload("res://kyrene_fall/kf_fit.gd")
const Salvage := preload("res://kyrene_fall/kf_salvage.gd")
const KItems := preload("res://krator/items/kitems.gd")

var bad := 0
var s: Node3D
var core: RefCounted
var f: CharacterBody3D
var sc: CanvasLayer


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	root.add_child(s)
	await process_frame
	core = s._core
	await s.walk(-1420.0, 352.0, -1180.0, 304.0)
	f = s._foot
	sc = f.scavenge
	for k in 4:
		await physics_frame
	_fittings()
	# --- the passage is down, and the pump hall is the way round
	var way: PackedVector3Array = core.route()
	var a := _at(1500.0, 0.0, 0.1)
	var straight: bool = await _go([a, _at(1532.0, 0.0, 0.0)])
	var round: bool = await _go([a, _at(1484.0, 0.0, 0.0), _at(1484.0, 9.0, 0.0), _at(1547.0, 9.0, 0.0), _at(1547.0, 0.0, 0.0), _at(1532.0, 0.0, 0.0)])
	ok("the fall in the passage is passed by the pump hall and no other way", round, straight)
	# --- in at the front: shut out of the memory without the key
	var part: Array = Array(way).filter(func(p: Vector3) -> bool: return Vector2(p.x, p.z).dot(s._ax) < 1597.0)
	ok("from the hub's floor to the locked door", await _go(part), false)
	var past: bool = await _go([_at(1597.0, 0.0, 0.1), _at(1610.0, 0.0, -2.5)])
	f.position = _at(1597.5, 0.0, 0.1)
	_look(_at(1600.0, 0.0, 1.5))
	await _frames(10)
	var c: Dictionary = sc.picker.pick(sc._ctx())
	sc.use()
	var shut: bool = core.lock.locked
	# --- the key, where it is kept
	var safe := _of("safe")[0] as Array
	var astray: bool = await _beside(["safe", safe[1], safe[2], safe[3] + Vector2(3, 3)])
	ok("the safe is offered from in front of it", await _beside(safe), astray)
	sc.use()
	sc.at.left = 0.01
	await _frames(12)
	sc.use()
	ok("and the key is in it", sc.salvage.inv.count(Core.KEY) == 1, Salvage.new().inv.count(Core.KEY) == 1)
	f.position = _at(1597.5, 0.0, 0.1)
	_look(_at(1600.0, 0.0, 1.5))
	await _frames(12)
	var c2: Dictionary = sc.picker.pick(sc._ctx())
	sc.use()
	await _frames(3)
	var through: bool = await _go([_at(1597.0, 0.0, 0.1), _at(1624.0, 0.0, -6.0), _at(1640.0, 0.0, -6.0)])
	ok("locked (\"%s\") without the key, opened (\"%s\") with it" % [c.get("prompt", ""), c2.get("prompt", "")], shut and not core.lock.locked and through, past)
	# --- the memory
	var heart := _of("heart")[0] as Array
	ok("the memory can be searched", await _beside(heart), false)
	sc.use()
	sc.at.left = 0.01
	await _frames(12)
	var got: RefCounted = sc.there.inv
	ok("and always holds what is found nowhere so surely", sc.there.visible and got.count("archaeotech") > 0 and got.count("processor-cores") > 1, got.count("scrapgoods") > 0)
	sc.close()
	# --- F puts one down on the floor one looks from, and from out over the open on the sand
	var stood := []
	for v: Vector3 in [_at(1580.0, 0.0, 1.7), _at(1580.0, 0.0, 60.0)]:
		f.set_physics_process(false)
		s._cam.global_position = v
		s.walk_here()
		stood.append(absf(f.position.y - _at(0, 0, 0).y) < 0.5)
	ok("on foot from a view inside, one stands inside", stood[0], stood[1])
	# --- the bracket keys reach every view, those past the ninth too
	var seen := {}
	var k := InputEventKey.new()
	k.keycode = KEY_BRACKETRIGHT
	k.pressed = true
	for i in s.SHOTS[s.site].size():
		s._unhandled_key_input(k)
		seen[s._view] = true
	ok("the bracket keys step through all %d views" % seen.size(), seen.size() == s.SHOTS[s.site].size(), seen.size() <= 9)
	# --- dark within, light without; a floor to stand on at every step
	ok("it is dark inside and not outside", core.dark(_at(1580.0, 0, 1.7)) == 1.0 and core.dark(_at(1640.0, 5, -4.0)) == 1.0, core.dark(_at(1300.0, 0, 1.7)) > 0.0 or core.dark(_at(1580.0, 0, 30.0)) > 0.0)
	print("KYRENE CORE: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


func _at(a: float, c: float, y: float) -> Vector3:
	return core.at(a, c, y)


func _of(kind: String) -> Array:
	var out := []
	for b: Node in s._piece.find_children("*", "StaticBody3D", true, false):
		if b.has_meta("piece") and b.get_meta("piece")[0] == kind:
			out.append(b.get_meta("piece"))
	return out


func _frames(n: int) -> void:
	for k in n:
		await physics_frame


func _look(p: Vector3) -> void:
	var d := p - f.position
	f.yaw = atan2(-d.x, -d.z)
	f.pitch = atan2(d.y - f.EYE, Vector2(d.x, d.z).length())
	f.velocity = Vector3.ZERO


## walked from the first point through the others, never falling
func _go(way: Array) -> bool:
	f.position = way[0] + Vector3(0, 0.1, 0)
	f.velocity = Vector3.ZERO
	f.stuck = 0
	var go := PackedVector2Array()
	for p: Vector3 in way.slice(1):
		go.append(Vector2(p.x, p.z))
	f.go = go
	var end: float = way[-1].y
	for k in 6000:
		await physics_frame
		if f.go.is_empty():
			return absf(f.position.y - end) < 1.0
		if f.stuck > 60 or f.position.y < core.at(0, 0, -9.0).y:
			break
	f.go = PackedVector2Array()
	return false


func _beside(q: Array) -> bool:
	var z: Vector3 = (q[1] as Transform3D).basis.z
	f.position = Vector3(q[3].x, q[1].origin.y + 0.05, q[3].y) + z * (Fit.SIZE[q[0]].z * 0.5 + 0.8)
	_look(Vector3(q[3].x, q[1].origin.y + 0.8, q[3].y))
	await _frames(12)
	var c: Dictionary = sc.picker.pick(sc._ctx())
	return c.get("kind", "") == "search" and str(c.prompt).ends_with(Salvage.HOLDS[q[0]][0])


## each fitting in its room, on its floor, clear of the doors, the drop and each other
func _fittings() -> void:
	var sp := s.get_world_3d().direct_space_state
	var off := 0
	var out := 0
	var foul := 0
	var control := 0
	var all := Core.fitted_records()
	var box := []
	for q: Array in all:
		var size: Vector3 = Fit.SIZE[q[0]]
		var along: bool = absf(q[5].x) < 0.5                                     # it faces across, so it is as wide along the axis
		var mid := Vector2(q[2], q[3]) + (Vector2(0, signf(q[5].y)) if along else Vector2(signf(q[5].x), 0)) * size.z * 0.5
		var half := Vector2(size.x, size.z) * 0.5 if along else Vector2(size.z, size.x) * 0.5
		var r := Rect2(mid - half, half * 2.0)
		var room: Array = Core.ROOMS[q[1]]
		if not Rect2(room[0], room[2], room[1] - room[0], room[3] - room[2]).encloses(r):
			out += 1
			print("     out of the %s: %s %s" % [q[1], q[0], r])
		for o: Array in box:
			if o[1] == q[4] and o[0].intersects(r):
				foul += 1
				print("     %s in the %s on another at %s" % [q[0], q[1], r])
		if q[1] == "pump hall" and r.intersects(Rect2(Core.HOLE[0], Core.HOLE[2], Core.HOLE[1] - Core.HOLE[0], Core.HOLE[3] - Core.HOLE[2])):
			foul += 1
		for w: Array in Core.WALLS:
			var line := Rect2(w[2], w[1] - 0.2, w[3] - w[2], 0.4) if w[0] else Rect2(w[1] - 0.2, w[2], 0.4, w[3] - w[2])
			if w[4] == q[4] and line.intersects(r):
				foul += 1
				print("     %s in the %s through a wall at %s" % [q[0], q[1], r])
			for d: Array in w[6]:
				var at := Vector2(d[0], w[1]) if w[0] else Vector2(w[1], d[0])
				if w[4] == q[4] and r.grow(0.1).intersects(Rect2(at - Vector2.ONE * d[1] * 0.5, Vector2.ONE * d[1])):
					foul += 1
					print("     %s in the %s before a door at %s" % [q[0], q[1], at])
		box.append([r, q[4]])
		for m in 2:                                                             # under its front edge: the floor, and 3 m lower none
			var p: Vector3 = core.at(mid.x, mid.y, q[4] + 0.1 - 3.0 * m) + Vector3.ZERO
			var ray := PhysicsRayQueryParameters3D.create(p, p - Vector3(0, 0.4, 0))
			var got := []
			for n in 3:
				var hit := sp.intersect_ray(ray)
				if hit.is_empty():
					break
				if not hit.collider.has_meta("piece"):
					got = [hit]
					break
				ray.exclude = ray.exclude + [hit.rid]
			if m == 0 and got.is_empty():
				off += 1
				print("     no floor under %s %s" % [q[0], mid])
			control += 1 if m == 1 and not got.is_empty() else 0
	ok("%d fittings stand on their floors, in their rooms, clear of the doors and each other" % all.size(), all.size() > 100 and off + out + foul == 0, control > all.size() / 4)
	var most := {}
	for q: Array in _of("memory"):
		for g: Dictionary in Salvage.find(Salvage.key(s.site, q, 0), q):
			most[g.id] = most.get(g.id, 0) + g.n
	print("     the memory's racks: %s" % most)
