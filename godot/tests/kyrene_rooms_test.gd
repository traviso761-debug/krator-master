extends SceneTree
## Darling's rooms as they are drawn and as they stop a body: every room's own way in (from in front of its door, through it, along each walk its
## furniture was laid out with) has headroom for a person, in all the pieces; the floor is over the ground and under the feet; and a walker goes in by
## the door of one piece of each kind, and is stopped when that doorway is shut.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_rooms_test.gd
## Needs the packs: tools/kit_pack.py --export-glb abyss-salvage --variants 3, and godot/data/vehicles/catalog-props.glb

const Rooms := preload("res://kyrene_fall/kf_rooms.gd")

var s: Node3D
var bad := 0


func _init() -> void:
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "kf-darling"
	root.add_child(s)
	await process_frame
	var d: RefCounted = s._darling
	while not d.solid():
		await process_frame
	s.set_process(false)
	d.collide.near(Vector3.ZERO, INF, INF)
	for k in 3:
		await physics_frame
	var sp: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.22
	cap.height = 1.15
	q.shape = cap
	var hits := {}
	var falls := {}
	var pts := 0
	for l: Dictionary in d.rooms.lots:
		var r: Dictionary = d.rooms.doc().rooms[l.key]
		var way := {}
		way[Vector2(r.door.out[0], r.door.out[1])] = true
		for w: Dictionary in KratorHamletRooms.layout_for(l.key, l.id).routes:
			for p: Array in w.pts:
				way[Vector2(p[0], p[1])] = true
		for p: Vector2 in way:
			pts += 1
			q.transform = Transform3D(Basis.IDENTITY, Rooms.world(l, p.x, r.floor + 0.45 + 0.575, p.y))
			if not sp.intersect_shape(q, 1).is_empty():
				hits[l.key] = hits.get(l.key, []) + ["%s %.2v" % [l.id, p]]
			var f := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Rooms.world(l, p.x, r.floor + 0.6, p.y), Rooms.world(l, p.x, r.floor - 0.6, p.y)))
			if f.is_empty() or absf(f.position.y - l.y - r.floor) > 0.16:
				falls[l.key] = falls.get(l.key, []) + ["%s %.2v %s" % [l.id, p, "none" if f.is_empty() else "%.2f" % (f.position.y - l.y - r.floor)]]
	for k: String in hits:
		_no("no headroom in %s: %d, %s" % [k, hits[k].size(), hits[k].slice(0, 3)])
	for k: String in falls:
		_no("no floor in %s: %d, %s" % [k, falls[k].size(), falls[k].slice(0, 3)])
	print("%d rooms, %d places a person stands" % [d.rooms.lots.size(), pts])
	d.collide.near(Vector3(1e6, 0, 0), 0.0, 1.0)

	var seen := {}
	s.walk(-300.0, 0.0, -290.0, 0.0)
	await process_frame
	for l: Dictionary in d.rooms.lots:
		if seen.has(l.key):
			continue
		seen[l.key] = true
		var into := await _go(d, l)
		if not into:
			_no("could not walk into %s (%s): stood at %.2v" % [l.key, l.id, _local(l)])
		var gate := StaticBody3D.new()                                          # the same doorway, shut
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		var r: Dictionary = d.rooms.doc().rooms[l.key]
		c.shape.size = Vector3(r.door.w + 0.3, 3.0, 0.3)
		gate.transform = Transform3D(Basis(Vector3.UP, l.ry), Rooms.world(l, r.door.x, r.floor + 1.0, r.door.out[1] - 0.1))
		gate.add_child(c)
		s.add_child(gate)
		if await _go(d, l):
			_no("walked into %s with its door shut" % l.id)
		gate.free()
	print("walked into %d kinds of room; furniture not in the pack: %s" % [seen.size(), d.rooms.missing()])
	if not d.rooms.missing().is_empty():
		bad += 1
	print("KYRENE ROOMS: %s" % ("PASS" if bad == 0 else "FAILED (%d)" % bad))
	quit(0 if bad == 0 else 1)


func _no(t: String) -> void:
	bad += 1
	print("  ", t)


func _local(l: Dictionary) -> Vector3:
	return Basis(Vector3.UP, l.ry).inverse() * (s._foot.position - Vector3(l.x, l.y, l.z))


func _go(d: RefCounted, l: Dictionary) -> bool:
	var r: Dictionary = d.rooms.doc().rooms[l.key]
	var go := PackedVector2Array()
	var street: Array = r.door.way.duplicate()
	street.reverse()                                                            # in off the street, through the gap in a yard wall
	for e: Array in street:
		var p := Rooms.world(l, e[0], 0.0, e[1])
		go.append(Vector2(p.x, p.z))
	for q: Vector2 in [Vector2(r.door.stair[0], r.door.stair[1]), Vector2(r.door.stair[0], r.door.stair[2]), Vector2(r.door.x, r.door.out[1] + 0.8), Vector2(r.door.x, r.door.out[1]), Vector2(r.door.x, r.door.z - 0.5)]:
		var p := Rooms.world(l, q.x, 0.0, q.y)
		go.append(Vector2(p.x, p.z))
	var f: CharacterBody3D = s._foot
	var a := Rooms.world(l, r.door.stair[0], 0.0, r.door.stair[1] + 0.8)
	if not street.is_empty():
		a = Rooms.world(l, street[0][0], 0.0, street[0][1] + 0.8)
	f.start(s, Vector2(a.x, a.z), go[0] - Vector2(a.x, a.z))
	if l.use == "home" and String(l.id).contains("step"):
		f.position.y = l.y + 0.3                                                # on the end cap's plate, not the land under it
	d.collide.near(f.position, 30.0, 40.0)
	while d.rooms.near(f.position, 1.0 + Vector2(l.x - a.x, l.z - a.z).length(), 30.0, 9) == 0:
		pass
	await physics_frame
	f.stuck = 0
	f.go = go
	for k in 900:
		if f.go.is_empty() or f.stuck > 30:
			break
		await physics_frame
	return f.go.is_empty() and absf(_local(l).y - r.floor) < 0.3
