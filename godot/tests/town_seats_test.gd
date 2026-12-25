extends SceneTree
## Whoever holds a seat sits on it. In Girder, Mav's Refuge and Pinnacle Rock one citizen in 20 (24) takes a seat near where he meets the
## others, at lunch and in the evening. Until 2026-12-24 the sims sent him back to that meeting place in the very next slice, and he sat
## there in the air: of 25, 77 and 52 with a seat at lunch, nobody was on it. And whoever has no seat stands beside the furniture, on a spot
## of his own (sim/town/ktown_places.gd): 25 to 51 of them stood on one spot, the middle of a bench as a rule. Who is at work goes to and fro
## on a way of his own: of 2414, 4068 and 3622 at ten in the morning 1471, 1100 and 2941 stood in somebody else. And when the refuge bell
## rings (Mav's Refuge has none) everybody has a place of his own there: of 2600 in Girder 539 stood in a wall, of 3916 in Pinnacle Rock 1183
## in somebody else and 475 in the Garden's rock. None of these places and no seat is where a caravan or a porter comes along: 338, 526 and 128
## were. The towns run in their own scenes; two at a time in lanes:
##   godot --headless --path godot --script res://tests/town_seats_test.gd [-- --town=girder]

const KSeats := preload("res://krator/kseats.gd")
const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const ON_M := 0.05            # as near to the seat's place as counts as on it
const FRAME_S := 0.05         # the longest frame the towns step at once
const PUT_M := 0.7            # whoever goes farther than this in a frame did not walk (the longest step is the last, up onto a low seat)
const BODY_M := 0.6           # nearer than this to each other two people are in each other
const FLOOR_M := 0.2          # farther from the floor than this he is in the air, or sunk into it
const CELL := 4.0             # the grid the pieces of furniture are kept in
const KEPT_CLEAR := {"girder": Vector3(60.0, 35.2, 60.0), "pinnacle_rock": Vector3(0.0, 250.0, -186.0)}      # a tower's stairs, the Garden's rock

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

	# at work: in the morning, at once after the hour is set and when half of them are on the way to the other end, and at night
	_set_hour(10.0)
	_stand_well("at work in the morning", _standing())
	_live(12.0, 5.0)
	_stand_well("twelve minutes later, half of them on their way,", _standing())
	_set_hour(2.0)
	_live(6.0, 5.0)
	_stand_well("at work at night", _standing())
	_stand_well("wherever at work anybody goes", _ways())

	# the refuge bell, at both hours: it calls everybody, out of his bed as well
	if sim.has_method("toggle_refuge_bell"):
		for h: int in [2, 10]:
			_set_hour(h)
			await _ring(true)
			ok("the refuge bell rung at %d:00 calls everybody" % h, (sim.get("citizens") as Array).all(
				func(c: Dictionary) -> bool: return c["act"] == "REFUGE" and c["pos"] == c["refuge_pos"]), "%d" % (sim.get("citizens") as Array).size())
			_stand_well("at the refuge at %d:00" % h, _standing())
			await _ring(false)

	# what has no collider, or only a skin of one, nobody else would notice: a builder says what he keeps clear
	var there := _in_the_way()
	ok("nobody has a place on the stairs, in a doorway or whatever else is kept clear", there.is_empty(), "%d %s" % [there.size(), str(there).left(120)])
	if KEPT_CLEAR.has(town):
		var one: Dictionary = (sim.get("citizens") as Array)[0]
		var his: Vector3 = one["refuge_pos"]
		one["refuge_pos"] = KEPT_CLEAR[town]
		ok("NEG one of them whose place is there is found", _in_the_way() == [one["id"]], str(_in_the_way()))
		one["refuge_pos"] = his

	# the caravans and the porters come along day and night, and stop for nobody
	var by := _passers()
	var run_over := _run_over(by)
	ok("nobody has a place where a caravan or a porter comes along", run_over.is_empty(), "%d, looked at %d cells %s" % [run_over.size(), by.size(), str(run_over).left(120)])
	var two := (sim.get("citizens") as Array).slice(0, 2)
	var road: PackedVector2Array = sim.get("convoys")[0]["poly"]
	var on_road := road[0].lerp(road[1], 0.5)
	var theirs := two.map(func(c: Dictionary) -> Vector3: return c["social_pos"])
	two[0]["social_pos"] = Vector3(on_road.x, sim.get("layout").call("terrain_h", on_road.x, on_road.y), on_road.y)
	two[1]["social_pos"] = (_porters()[0]["path"] as PackedVector3Array)[1]
	ok("NEG two of them who meet the others on a road and on a porter's path are found", _run_over(by) == [two[0]["id"], two[1]["id"]], str(_run_over(by)))
	for i: int in 2:
		two[i]["social_pos"] = theirs[i]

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
	_stand_well("at lunch", _standing())
	await _negatives()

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
		await _ring(true)
		var ring := _held()
		_live(1.0, 1.0)
		var later := _held()
		ok("the refuge bell rings: they let go of their seats, and nobody takes one while it does", ring["n"] == 0 and later["n"] == 0 and _taken() == 0,
			"%d held, a minute later %d" % [ring["n"], later["n"]])
		_stand_well("at the refuge at lunch", _standing())
		await _ring(false)
		_sat_down("the all-clear given", _live(3.0, 1.0))

	_set_hour(13.14)
	_live(1.5, 5.0)
	ok("lunch over: every seat is given back", _held()["n"] == 0 and _taken() == 0, "%d held" % _taken())

	# the evening comes by itself, at 5x: who is at most 25 m off walks to where he meets the others first, 7.6 minutes at most
	_set_hour(17.97)
	_sat_down("in the evening", _live(15.0, 5.0))
	_stand_well("in the evening", _standing())
	ok("no seat has two sitters", (seats.call("audit") as Array).is_empty(), str(seats.call("audit")))

	# a seat's height is its mesh's, not a guess from the piece's: half a hand too high is in the air as well
	var off := _heights()
	ok("the seats are as high as the pieces drawn", int(off["pieces"]) > 0 and float(off["most"]) < 0.02, "%.3f m off at most, %d kinds of piece" % [off["most"], off["pieces"]])
	scene.queue_free()
	await process_frame


func _set_hour(h: float) -> void:
	scene.get("sky").hour = h
	scene.call("_process", 1.0 / 600.0)


## the refuge bell as its key rings it (girder.gd): it calls in the bands too, who pitch all their tents and go on with what they do
func _ring(on: bool) -> void:
	sim.call("toggle_refuge_bell", on)
	scene.get("nomad_camp").call("set_war_muster", on)
	await physics_frame           # (the tents' colliders)
	await physics_frame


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
				_keep(grid, xf, box)
	return grid


func _keep(grid: Dictionary, xf: Transform3D, box: AABB) -> void:
	var b := xf * box
	for i: int in range(floori(b.position.x / CELL), floori(b.end.x / CELL) + 1):
		for j: int in range(floori(b.position.z / CELL), floori(b.end.z / CELL) + 1):
			(grid.get_or_add(Vector2i(i, j), []) as Array).append([xf.affine_inverse(), box])


## whether somebody who stands at `p` is in one of the boxes kept in a grid
func _hit(grid: Dictionary, p: Vector3) -> bool:
	return (grid.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), []) as Array).any(func(b: Array) -> bool:
		return (b[1] as AABB).intersects_segment(b[0] * (p + Vector3(0, 0.15, 0)), b[0] * (p + Vector3(0, 1.5, 0))) != null)


func _porters() -> Array:
	return sim.get("canopy_porters") if sim.get("town_porters") == null else sim.get("town_porters")


## the beasts of the caravans as they are drawn, with their loads, and the porters, put every half metre of their ways, and round each of them
## the half breadth of one who stands there (BODY_M is that of two)
func _passers() -> Dictionary:
	var grid := {}
	var narrowest := INF
	for cv: Dictionary in sim.get("convoys"):
		var box := AABB()
		for unit: Dictionary in cv["units"]:
			var beast: Node3D = unit["root"]
			for m: MeshInstance3D in beast.find_children("*", "MeshInstance3D", true, false):
				if m.is_visible_in_tree():
					box = box.merge(beast.global_transform.affine_inverse() * m.global_transform * m.get_aabb())
		narrowest = minf(narrowest, box.size.x)
		box = box.merge(Transform3D.FLIP_X * Transform3D.FLIP_Z * box).grow(BODY_M / 2)        # (it goes both ways)
		for i: int in ceili(cv["len"] * 2.0):
			var on: Dictionary = sim.call("_sample_poly", cv["poly"], cv["cum"], i * 0.5)
			var p: Vector2 = on["pos"]
			_keep(grid, Transform3D(Basis(Vector3.UP, atan2(on["dir"].x, on["dir"].y)), Vector3(p.x, sim.get("layout").call("terrain_h", p.x, p.y), p.y)), box)
	ok("every caravan has its beasts", narrowest > 1.5, "the narrowest %.1f m" % narrowest)
	var paths := {}
	for pt: Dictionary in _porters():
		paths[pt["path"]] = true
	for path: PackedVector3Array in paths:
		for i: int in range(1, path.size()):
			for k: int in ceili(path[i - 1].distance_to(path[i]) * 2.0):
				_keep(grid, Transform3D(Basis.IDENTITY, path[i - 1].move_toward(path[i], k * 0.5)), AABB(Vector3(-BODY_M, 0, -BODY_M), Vector3(BODY_M * 2, 1.7, BODY_M * 2)))
	return grid


## whose place at work, with the others, at the refuge or at his post is where these come by, and which seat is. (An envoy who comes in with his
## band, or leaves with it, has no place yet)
func _run_over(by: Dictionary) -> Array:
	var spots := _spots()
	for c: Dictionary in (sim.get("citizens") as Array) + _bands():
		for k: String in ["social_pos", "refuge_pos"]:
			if c.has(k):
				spots.append({"id": c["id"], "pos": c[k]})
	for s: Dictionary in seats.get("seats"):
		for p: Vector3 in [seats.call("frame", s["id"], "social", 99.0)["pos"], seats.call("stand_spot", s["id"])]:
			spots.append({"id": s["id"], "pos": p})
	var under_way := {}
	for band: Dictionary in scene.get("nomad_camp").get("slots"):
		if band["state"] in ["arriving", "departing"] and band["envoy_npc_idx"] >= 0:
			under_way[sim.get("named_npcs")[band["envoy_npc_idx"]]["id"]] = true
	var hit := {}
	for s: Dictionary in spots:
		if not under_way.has(s["id"]) and _hit(by, s["pos"]):
			hit[s["id"]] = true
	return hit.keys()


## those who have arrived where they meet the others, those at work or at the refuge, and those who have a post
func _standing() -> Dictionary:
	return _look(((sim.get("citizens") as Array) + (sim.get("named_npcs") as Array) + _bands()).filter(
		func(c: Dictionary) -> bool: return c["act"] == "WORK" or c["act"] in ["SOCIALIZE", "REFUGE"] and not c["moving"]))


## the people of the travelling bands that have pitched their tents
func _bands() -> Array:
	return (sim.get("nomad_members") as Array).filter(func(c: Dictionary) -> bool: return c["present"] and c["override_pos"] == null)


func _ways() -> Dictionary:
	return _look(_spots())


## every spot of everybody's way at work, as if he stood on all of them at once, and the posts
func _spots() -> Array:
	var spots := (sim.get("named_npcs") as Array).map(func(c: Dictionary) -> Dictionary: return {"id": c["id"], "pos": c["duty_pos"]})
	for c: Dictionary in (sim.get("citizens") as Array) + _bands():
		for i: int in range(7):
			spots.append({"id": c["id"], "pos": (c["work_pos"] as Vector3).lerp(c["work_pos_b"], i / 6.0)})
	return spots


## whose place at work, with the others or at the refuge is in something a builder keeps clear of people (KTownPlaces.block)
func _in_the_way() -> Array:
	var places: Object = sim.get("interiors").get("places")
	return ((sim.get("citizens") as Array) + _bands()).filter(func(c: Dictionary) -> bool:
		return ["work_pos", "work_pos_b", "social_pos", "refuge_pos"].any(func(k: String) -> bool: return c.has(k) and not places.call("is_free", c[k], 0))
		).map(func(c: Dictionary) -> String: return c["id"])


## who of these has no seat and stands where nobody can, in a piece of furniture, in somebody else, off the floor, in a wall
func _look(here: Array) -> Dictionary:
	var r := {"n": 0, "piece": {}, "other": {}, "air": {}, "wall": {}}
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
		if _hit(pieces, p):
			r["piece"][id] = p
		for k: Vector2i in [Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)]:
			for o: Dictionary in near.get(k + Vector2i(floori(p.x), floori(p.z)), []):
				var d: Vector3 = o["pos"] - p
				if str(o["id"]) != id and Vector2(d.x, d.z).length() < BODY_M and absf(d.y) < 1.5:
					r["other"][id] = p
		var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1, 0), p - Vector3(0, FLOOR_M, 0)))
		if ground.is_empty() or ground["position"].y > p.y + FLOOR_M:
			r["air"][id] = p
		body.transform.origin = p + Vector3(0, 1.05, 0)
		if not space.intersect_shape(body, 1).is_empty():
			r["wall"][id] = p
	return r


func _stand_well(when: String, s: Dictionary) -> void:
	for what: Array in [["piece", "in a bench or another piece"], ["other", "in somebody else"], ["air", "off the floor"], ["wall", "in a wall"]]:
		var bad: Dictionary = s[what[0]]
		ok("%s nobody is %s" % [when, what[1]], s["n"] > 200 and bad.is_empty(), "%d, looked at %d %s" % [bad.size(), s["n"], str(bad).left(120)])


## the same look finds one who is put where they stood, in the middle of a bench, and one on another's spot, one in the air and one in a wall
func _negatives() -> void:
	var stands := (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return c["act"] == "SOCIALIZE" and str(seats.call("seat_of", str(c["id"]))) == "")
	var c: Dictionary = stands[0]
	var was: Vector3 = c["pos"]
	c["pos"] = (sim.get("interiors").get("council_seats") as Array).back()["pos"]
	ok("NEG one of them in the middle of a bench is found", _standing()["piece"].keys() == [c["id"]], str(_standing()["piece"]))
	c["pos"] = stands[1]["pos"]
	ok("NEG one of them on another's spot is found", _standing()["other"].size() == 2, str(_standing()["other"]))
	c["pos"] = was + Vector3(0, 0.3, 0)
	ok("NEG one of them a foot over the floor is found", _standing()["air"].keys() == [c["id"]], str(_standing()["air"]))
	c["pos"] = was
	var wall := StaticBody3D.new()
	wall.add_child(CollisionShape3D.new())
	wall.get_child(0).shape = BoxShape3D.new()
	wall.position = was + Vector3(0.3, 1.0, 0)
	scene.add_child(wall)
	await physics_frame
	await physics_frame
	ok("NEG one of them in a wall is found", _standing()["wall"].has(c["id"]), str(_standing()["wall"]))
	wall.free()
	var far_end: Vector3 = c["work_pos_b"]
	c["work_pos_b"] = stands[1]["work_pos"]
	ok("NEG one of them whose way at work leads into another's is found", _ways()["other"].has(c["id"]), str(_ways()["other"].size()))
	c["work_pos_b"] = far_end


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
