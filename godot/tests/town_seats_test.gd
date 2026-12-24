extends SceneTree
## Whoever holds a seat sits on it. In Girder, Mav's Refuge and Pinnacle Rock one citizen in 20 (24) takes a seat near where he meets the
## others, at lunch and in the evening. Until 2026-12-24 the sims sent him back to that meeting place in the very next slice, and he sat
## there in the air: of 25, 77 and 52 with a seat at lunch, nobody was on it. And whoever has no seat stands beside the furniture, on a spot
## of his own (sim/town/ktown_places.gd): 25 to 51 of them stood on one spot, the middle of a bench as a rule. The towns run in their own
## scenes; two at a time in lanes:
##   godot --headless --path godot --script res://tests/town_seats_test.gd [-- --town=girder]

const KSeats := preload("res://krator/kseats.gd")
const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const ON_M := 0.05            # as near to the seat's place as counts as on it
const FRAME_S := 0.05         # the longest frame the towns step at once
const PUT_M := 0.7            # whoever goes farther than this in a frame did not walk (the longest step is the last, up onto a low seat)
const BODY_M := 0.6           # nearer than this to each other two people are in each other
const FLOOR_M := 0.2          # farther from the floor than this he is in the air, or sunk into it
const CELL := 4.0             # the grid the pieces of furniture are kept in

var fails := 0
var scene: Node
var sim: Node
var seats: RefCounted
var pieces: Dictionary        # _pieces()


func ok(label: String, cond: bool, detail: String) -> void:
	print("  %s  %s  (%s)" % ["ok  " if cond else "FAIL", label, detail])
	if not cond:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var one := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			one = a.trim_prefix("--town=")
	for town: String in TOWNS:
		if one == "" or one == town:
			print("== ", town)
			await _town(town)
	print("%d fails" % fails)
	quit(1 if fails > 0 else 0)


func _town(town: String) -> void:
	scene = (load(TOWNS[town]) as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	await physics_frame           # (the colliders are there from now on)
	await physics_frame
	sim = scene.get("sim_layer")
	seats = sim.get("seats_reg")
	pieces = _pieces()

	# lunch, the hour set in every frame: nobody gets to walk, everybody is put at his goal each time, as Pinnacle Rock's sky did it
	# several times a second until 2026-12-24. Who looks for a seat is on it all the same
	for i in range(10):
		_set_hour(12.2 + 0.001 * i)
	var put := _held()
	ok("the hour set in every frame: whoever holds a seat is on it", put["n"] > 5 and put["on"] == put["n"], _told(put))
	_set_hour(11.5)
	ok("back before lunch: every seat is given back", _held()["n"] == 0 and _taken() == 0, "%d held" % _taken())

	# lunch, the hour set once: everybody is put where he meets the others, and who looks for a seat has two minutes' walk to it at most
	_set_hour(12.2)
	_sat_down("at lunch", _live(3.0, 1.0))
	_stand_well("at lunch")
	_negatives()

	# the hour set, by whatever means, is no reason to get up
	_set_hour(float(scene.get("sky").hour) + 0.02)
	var hold := _held()
	ok("the hour set, still at lunch: they are on their seats at once", hold["n"] > 0 and hold["on"] == hold["n"], _told(hold))

	# a negative: the same look finds the one who is put back where he meets the others, as they all were
	for c: Dictionary in sim.get("citizens"):
		if str(seats.call("seat_of", str(c["id"]))) != "":
			var was: Vector3 = c["pos"]
			c["pos"] = c["social_pos"]
			var neg := _held()
			ok("NEG one of them back at his meeting place is found off his seat", neg["on"] == neg["n"] - 1, _told(neg))
			c["pos"] = was
			break

	if sim.has_method("toggle_refuge_bell"):
		sim.call("toggle_refuge_bell", true)
		var ring := _held()
		_live(1.0, 1.0)
		var later := _held()
		ok("the refuge bell rings: they let go of their seats, and nobody takes one while it does", ring["n"] == 0 and later["n"] == 0 and _taken() == 0,
			"%d held, a minute later %d" % [ring["n"], later["n"]])
		sim.call("toggle_refuge_bell", false)
		_sat_down("the all-clear given", _live(3.0, 1.0))

	_set_hour(13.14)
	_live(1.5, 5.0)
	ok("lunch over: every seat is given back", _held()["n"] == 0 and _taken() == 0, "%d held" % _taken())

	# the evening comes by itself, at 5x: who is at most 25 m off walks to where he meets the others first, 7.6 minutes at most
	_set_hour(17.97)
	_sat_down("in the evening", _live(15.0, 5.0))
	_stand_well("in the evening")
	ok("no seat has two sitters", (seats.call("audit") as Array).is_empty(), str(seats.call("audit")))

	# a seat's height is its mesh's, not a guess from the piece's: half a hand too high is in the air as well
	var off := _heights()
	ok("the seats are as high as the pieces drawn", int(off["pieces"]) > 0 and float(off["most"]) < 0.02, "%.3f m off at most, %d kinds of piece" % [off["most"], off["pieces"]])
	scene.queue_free()
	await process_frame


func _set_hour(h: float) -> void:
	scene.get("sky").hour = h
	scene.call("_process", 1.0 / 600.0)


## `mins` game minutes at a clock rate. -> how many took a seat meanwhile, and the longest way anybody with one went in a frame
func _live(mins: float, rate: float) -> Dictionary:
	scene.set("clock_rate", rate)
	var before := _held()["who"] as Dictionary
	var at := {}
	var longest := 0.0
	for i in range(ceili(mins * 60.0 * float(scene.get("sky").day_seconds) / 86400.0 / (rate * FRAME_S))):
		for c: Dictionary in sim.get("citizens"):
			if int(c["idx"]) % 4 == 0:                 # (one in 20 or 24 sits)
				at[c["id"]] = c["pos"]
		scene.call("_process", FRAME_S)
		for c: Dictionary in sim.get("citizens"):
			if int(c["idx"]) % 4 == 0 and str(seats.call("seat_of", str(c["id"]))) != "":
				longest = maxf(longest, (c["pos"] as Vector3).distance_to(at[c["id"]]))
	var took := 0
	for id: String in _held()["who"]:
		took += int(not before.has(id))
	return {"took": took, "longest": longest}


## who holds a seat, and how many of them are on it, facing its way: {who, n, on, most: how far off the one farthest off is, turned}
func _held() -> Dictionary:
	var r := {"who": {}, "n": 0, "on": 0, "most": 0.0, "turned": 0.0}
	for c: Dictionary in sim.get("citizens"):
		var id := str(seats.call("seat_of", str(c["id"])))
		if id == "":
			continue
		var f: Dictionary = seats.call("frame", id, "social", 99.0)
		var off := (c["pos"] as Vector3).distance_to(f["pos"])
		var turned := absf(angle_difference(float(c["yaw"]), float(f["yaw"])))
		r["who"][str(c["id"])] = id
		r["n"] += 1
		r["on"] += int(off < ON_M and turned < 0.02 and not bool(c["moving"]))
		r["most"] = maxf(r["most"], off)
		r["turned"] = maxf(r["turned"], turned)
	return r


func _told(h: Dictionary) -> String:
	return "%d hold one, %d on it, %.2f m off at most, turned from it by %.2f at most" % [h["n"], h["on"], h["most"], h["turned"]]


## everybody who holds a seat has walked to it, is on it, and stays there (the next frames looked at one by one)
func _sat_down(when: String, way: Dictionary) -> void:
	var worst := _held()
	for i in range(15):
		scene.call("_process", FRAME_S)
		var h := _held()
		if h["n"] - h["on"] > worst["n"] - worst["on"]:
			worst = h
	ok("%s everybody who holds a seat is on it, and stays there" % when, worst["n"] > 5 and worst["on"] == worst["n"], _told(worst))
	ok("%s they walk to their seats, nobody is put there" % when, way["took"] > 0 and way["longest"] < PUT_M,
		"%d took one, %.2f m the longest way in a frame" % [way["took"], way["longest"]])


## how many seats citizens hold (the elders and others with a post on a seat keep theirs for good)
func _taken() -> int:
	return (seats.get("seats") as Array).filter(func(s: Dictionary) -> bool: return s["by"] != "" and not str(s["by"]).begins_with("named_")).size()


## the furniture as far up as a head reaches, by cells of the ground: [its transform's inverse, the box of that part of its mesh]. A carpet can
## be stood on
func _pieces() -> Dictionary:
	var rooms: Object = sim.get("interiors")
	var grid := {}
	for dn: String in ["_placements_indoor", "_placements_outdoor"]:
		var placed: Dictionary = rooms.get(dn)
		for pk: String in placed:
			var low: Array[Vector3] = []
			for sf: Dictionary in (rooms.get("_loaded_protos") as Dictionary).get(pk, []):
				for v: Vector3 in sf["arrays"][Mesh.ARRAY_VERTEX]:
					if v.y < 1.6:
						low.append(v)
			if low.is_empty():
				continue
			var box := AABB(low[0], Vector3.ZERO)
			for v: Vector3 in low:
				box = box.expand(v)
			if box.end.y < 0.1:
				continue
			for xf: Transform3D in placed[pk]:
				var b := xf * box
				for i: int in range(floori(b.position.x / CELL), floori(b.end.x / CELL) + 1):
					for j: int in range(floori(b.position.z / CELL), floori(b.end.z / CELL) + 1):
						(grid.get_or_add(Vector2i(i, j), []) as Array).append([xf.affine_inverse(), box])
	return grid


## those who have arrived where they meet the others and have no seat, and those who have a post: who of them stands where nobody can, in a
## piece of furniture, in somebody else, off the floor, in a wall
func _standing() -> Dictionary:
	var r := {"n": 0, "piece": [], "other": [], "air": [], "wall": []}
	var here: Array = (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return c["act"] == "SOCIALIZE" and not c["moving"])
	here += (sim.get("named_npcs") as Array).filter(func(c: Dictionary) -> bool: return c["act"] != "SLEEP")
	var near := {}
	for c: Dictionary in here:
		(near.get_or_add(Vector2i(floori(c["pos"].x), floori(c["pos"].z)), []) as Array).append(c)
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var body := PhysicsShapeQueryParameters3D.new()
	body.shape = CylinderShape3D.new()
	body.shape.radius = 0.2
	body.shape.height = 1.3
	for c: Dictionary in here:
		var id := str(c["id"])
		if str(seats.call("seat_of", id)) != "":
			continue
		var p: Vector3 = c["pos"]
		r["n"] += 1
		for piece: Array in pieces.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), []):
			if (piece[1] as AABB).intersects_segment(piece[0] * (p + Vector3(0, 0.15, 0)), piece[0] * (p + Vector3(0, 1.5, 0))):
				r["piece"].append(id)
				break
		for k: Vector2i in [Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)]:
			for o: Dictionary in near.get(k + Vector2i(floori(p.x), floori(p.z)), []):
				var d: Vector3 = o["pos"] - p
				if o != c and Vector2(d.x, d.z).length() < BODY_M and absf(d.y) < 1.5 and not id in r["other"]:
					r["other"].append(id)
		var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1, 0), p - Vector3(0, FLOOR_M, 0)))
		if ground.is_empty() or ground["position"].y > p.y + FLOOR_M:
			r["air"].append(id)
		body.transform.origin = p + Vector3(0, 1.05, 0)
		if not space.intersect_shape(body, 1).is_empty():
			r["wall"].append(id)
	return r


func _stand_well(when: String) -> void:
	var s := _standing()
	for what: Array in [["piece", "in a bench or another piece"], ["other", "in somebody else"], ["air", "off the floor"], ["wall", "in a wall"]]:
		ok("%s nobody stands %s" % [when, what[1]], s["n"] > 500 and s[what[0]].is_empty(), "%d of %d %s" % [s[what[0]].size(), s["n"], s[what[0]].slice(0, 3)])


## the same look finds one who is put where they stood, in the middle of a bench, and one on another's spot, and one in the air
func _negatives() -> void:
	var stands := (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return c["act"] == "SOCIALIZE" and str(seats.call("seat_of", str(c["id"]))) == "")
	var c: Dictionary = stands[0]
	var was: Vector3 = c["pos"]
	c["pos"] = (sim.get("interiors").get("council_seats") as Array).back()["pos"]
	ok("NEG one of them in the middle of a bench is found", _standing()["piece"] == [c["id"]], str(_standing()["piece"]))
	c["pos"] = stands[1]["pos"]
	ok("NEG one of them on another's spot is found", _standing()["other"].size() == 2, str(_standing()["other"]))
	c["pos"] = was + Vector3(0, 0.3, 0)
	ok("NEG one of them a foot over the floor is found", _standing()["air"] == [c["id"]], str(_standing()["air"]))
	c["pos"] = was


## how far the seats' heights are off those of the pieces' own meshes, at the sizes they are placed in
func _heights() -> Dictionary:
	var rooms: Object = sim.get("interiors")
	var tops := {}                    # piece -> the heights its seats may have
	for dn: String in ["_placements_indoor", "_placements_outdoor"]:
		var placed: Dictionary = rooms.get(dn)
		for pk: String in placed:
			var key := pk.split("#")[0]
			var surfs: Variant = (rooms.get("_loaded_protos") as Dictionary).get(pk)
			if KSeats.kind_of(key) != "seat" or surfs == null:
				continue
			var top := KSeats.seat_height((surfs as Array).map(func(sf: Dictionary) -> Array: return sf["arrays"]))
			for xf: Transform3D in placed[pk]:
				(tops.get_or_add(key, {}) as Dictionary)[snappedf(top * xf.basis.get_scale().y, 0.001)] = true
	var most := 0.0
	for s: Dictionary in seats.get("seats"):
		if tops.has(s["key"]):
			most = maxf(most, (tops[s["key"]] as Dictionary).keys().map(func(t: float) -> float: return absf(t - float(s["h"]))).min())
	return {"pieces": tops.size(), "most": most}
