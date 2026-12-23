extends SceneTree
## Darling's residents as they are placed: at a dozen hours of the day nobody stands or walks in a wall, everyone has ground or a floor under them,
## no two people stand in one place, a day has no jump in it, and the night finds the town in bed.
##   godot --headless --path godot -s res://tests/kyrene_people_test.gd
## After a change to darling.json or to what stands in the town, first `-- --dump` (darling-ground.json), then tools/darling-people.js.
## Needs the packs: tools/kit_pack.py --export-glb abyss-salvage --variants 3, and godot/data/vehicles/catalog-props.glb

const Rooms := preload("res://kyrene_fall/kf_rooms.gd")

var bad := 0
var sp: PhysicsDirectSpaceState3D
var q := PhysicsShapeQueryParameters3D.new()


func _init() -> void:
	var s: Node3D = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "kf-darling"
	root.add_child(s)
	await process_frame
	var d: RefCounted = s._darling
	while not d.solid():
		await process_frame
	s.set_process(false)
	var f: Node3D = d.people
	var all: Array = f.doc().people
	d.collide.near(Vector3.ZERO, INF, INF)
	for k in 3:
		await physics_frame
	sp = s.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.18
	cap.height = 1.0
	q.shape = cap
	if OS.get_cmdline_user_args().has("--dump"):
		cap.radius = 0.42
		_dump(f)
		quit()
		return
	var ids := {}
	for p: Dictionary in all:
		ids[p.id] = true
	_ok(ids.size() == all.size() and all.size() == d.plan().pieces.reduce(func(a: int, p: Dictionary) -> int: return a + int(p.live), 0), "one record for everyone the plan houses")
	var hit := {}
	var float_ := {}
	var stood := 0
	var sums := {}
	for hour in [0.5, 5.7, 6.6, 7.4, 9.0, 10.5, 12.3, 14.0, 16.5, 18.0, 19.5, 21.3]:
		var n := {"seen": 0, "walk": 0, "in": 0, "away": 0}
		var at := {}
		for i in all.size():
			var w: Dictionary = f.where(i, hour)
			if not w.seen:
				n.away += 1
				continue
			n.seen += 1
			n.walk += int(w.moving)
			n.in += int(w.indoors != "")
			if w.clip in ["sleep"] or w.clip.begins_with("sit") or w.clip.begins_with("ual_sit"):
				continue                                                        # on a bed or a seat: kseats.gd and the room's own test place those
			stood += 1
			var why := _stands(w.pos)
			if why != "":
				var k: String = why + (" on the way" if w.moving else " " + w.clip) + (" indoors" if w.indoors != "" else "")
				hit[k] = hit.get(k, []) + ["%s %s %.1f %.1v" % [all[i].id, all[i].job, hour, w.pos]]
			if not w.moving:
				var c := Vector3i((w.pos * 2.5).round())
				if at.has(c):
					float_[c] = "%s and %s at %.1f, %s" % [all[at[c]].id, all[i].id, hour, w.clip]
				at[c] = i
		print("%5.1f h: %d to be seen (%d walking, %d indoors), %d out of sight" % [hour, n.seen, n.walk, n.in, n.away])
		sums[hour] = n
	for k: String in hit:
		print("  %s: %d of %d, %s" % [k, hit[k].size(), stood, hit[k].slice(0, 4)])
	var many := 0
	for k: String in hit:
		many += hit[k].size()
	_ok(many == 0, "nobody stands or walks in a wall or on nothing (%d of %d)" % [many, stood])
	_ok(float_.is_empty(), "no two people stand in one place: %s" % [float_.values().slice(0, 4)])
	_ok(_stands(Rooms.world(d.rooms.lots[0], 0.0, 0.3, Rooms.doc().rooms[d.rooms.lots[0].key].box[1] - 0.45)) != "", "a person put in a wall is caught")
	_ok(sums[0.5].walk < 70 and sums[10.5].seen > 900, "the night is quiet and the day is not")

	var jump := []                                                              # two hundred people through a whole day, a minute at a time
	var most := float(f.doc().walk) * 1.1 / 60.0 + 0.6
	for i in range(0, all.size(), 10):
		var was: Dictionary = f.where(i, 23.99)
		for m in 1440:
			var w: Dictionary = f.where(i, m / 60.0)
			if w.seen and was.seen and w.pos.distance_to(was.pos) > most + (1.2 if "sleep" in [w.clip, was.clip] else 0.0):
				jump.append("%s %s %.2f h %.1f m %s to %s" % [all[i].id, all[i].job, m / 60.0, w.pos.distance_to(was.pos), was.clip, w.clip])
			was = w
	_ok(jump.is_empty(), "no day has a jump in it: %d %s" % [jump.size(), jump.slice(0, 6)])

	if KratorSimCrowd.has_character_pieces():
		var eye: Vector3 = f._ground(-200.0, 5.0) + Vector3(0, 1.7, 0)
		f.hour = 10.0
		f.settle(eye)
		var up := 0
		for e: Dictionary in f.crowd.npcs:
			up += int(e.actor.visible)
		_ok(up > 25 and up <= f.MOST, "people are drawn in the market: %d" % up)
		var one: Dictionary = f.crowd.npcs[0]
		_ok(one.actor.position.distance_to(f.where(int(one.who), 10.0).pos) < 0.01, "a figure stands where its person is")
	else:
		print("no character pieces in this checkout: nobody was drawn")
	print("KYRENE PEOPLE: %s" % ("PASS" if bad == 0 else "FAILED (%d)" % bad))
	quit(1 if bad > 0 else 0)


## the metres of the town's ground a body cannot stand on, as drawn: [first cell, how many, ...], a cell (s + 640) * 1160 + c + 460 (darling.js grid)
func _dump(f: Node3D) -> void:
	var runs := []
	for i in 760:
		var from := -1
		for j in 1161:
			var no := false
			if j < 1160:
				q.transform = Transform3D(Basis.IDENTITY, f._ground(i - 640, j - 460) + Vector3(0, 1.05, 0))
				no = not sp.intersect_shape(q, 1).is_empty()
			if no and from < 0:
				from = j
			elif not no and from >= 0:
				runs.append_array([i * 1160 + from, j - from])
				from = -1
	var o := FileAccess.open("res://kyrene_fall/darling-ground.json", FileAccess.WRITE)
	o.store_string(JSON.stringify({"note": "the ground a body cannot stand on, by the metre: kyrene_people_test.gd -- --dump; read by tools/darling-people.js", "runs": runs}) + "\n")
	print("%d runs" % (runs.size() / 2))


func _ok(good: bool, what: String) -> void:
	print("%s %s" % ["ok  " if good else "FAIL", what])
	bad += int(not good)


## what is wrong with a person's place: "" when they have room to stand and something to stand on
func _stands(p: Vector3) -> String:
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 1.05, 0))
	if not sp.intersect_shape(q, 1).is_empty():
		return "in something"
	if sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.5, 0), p - Vector3(0, 0.55, 0))).is_empty():
		return "nothing underfoot"
	return ""
