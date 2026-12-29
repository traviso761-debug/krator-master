extends SceneTree
## Whoever holds a seat sits on it. In Girder, Mav's Refuge and Pinnacle Rock one citizen in 20 (24) takes a seat near where he meets the
## others, at lunch and in the evening. Until 2026-12-24 the sims sent him back to that meeting place in the very next slice, and he sat
## there in the air: of 25, 77 and 52 with a seat at lunch, nobody was on it. And whoever has no seat stands beside the furniture, on a spot
## of his own (sim/town/ktown_standing.gd): 25 to 51 of them stood on one spot, the middle of a bench as a rule. Who is at work goes to and fro
## on a way of his own: of 2414, 4068 and 3622 at ten in the morning 1471, 1100 and 2941 stood in somebody else. And when the refuge bell
## rings (Mav's Refuge has none) everybody has a place of his own there: of 2600 in Girder 539 stood in a wall, of 3916 in Pinnacle Rock 1183
## in somebody else and 475 in the Garden's rock. None of these places and no seat is where a caravan or a porter comes along: 338, 526 and 128
## were. And the caravans go round the houses, the tents, the trees and whatever else is built: 370 m of 2655 of their roads in Girder and 992 m
## of 5983 in Mav's Refuge led through them, and in Pinnacle Rock one went up a flight of steps, through a tent of the moot and into its fire.
## The towns run in their own scenes; two at a time in lanes:
##   godot --headless --path godot --script res://tests/town_seats_test.gd [-- --town=girder]

const KSeats := preload("res://krator/kseats.gd")
const KTownCaravan := preload("res://krator/sim/town/ktown_caravan.gd")
const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")
const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const MEET := {"girder": [12.15, 13.15], "mavs_refuge": [18.0, 22.0], "pinnacle_rock": [12.15, 13.15]}      # the hours when they first meet the others
const ON_M := 0.05            # as near to the seat's place as counts as on it
const FRAME_S := 0.05         # the longest frame the towns step at once
const PUT_M := 0.7            # whoever goes farther than this in a frame did not walk (the longest step is the last, up onto a low seat)
const BODY_M := 0.6           # nearer than this to each other two people are in each other
const FLOOR_M := 0.2          # farther from the floor than this he is in the air, or sunk into it
const CELL := 4.0             # the grid the pieces of furniture are kept in
const STEP_M := 0.12          # what is lower than this a beast steps over
const DRAWN := 1 << 19        # the physics layer of what _drawn_near makes solid, and all the others
const SOLID := 0xFFFFFFFF ^ DRAWN
const NOT_BUILT := ["TerrainRoot", "WaterRoot", "HypertreesRoot", "FloraRoot", "SimRoot", "RuralCountryRoads"]     # the land and what grows on it, whoever goes about, the paving
# where a beast in Pinnacle Rock is in something all the same (x, z and how far round), and where none gets to, as they turn round 14 m from where a road
# begins: on the last steps of the Great Stair, and in the posts of the west gate and the north-west one. It may go through the forest gate, which is only
# kept clear of people, and south of 1600 m the ground has no collider
const NOT_YET := {"pinnacle_rock": [Vector3(-30, 753, 5), Vector3(-823, 475, 7), Vector3(-639, 69, 7),
	Vector3(0, 1259, 5), Vector3(0, 2000, 400)]}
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
	_stand_well("at work at night", _standing(), 30)          # (few work then)
	_stand_well("wherever at work anybody goes", _ways())

	# the refuge bell, at both hours: it calls everybody, out of his bed as well
	if sim.has_method("toggle_refuge_bell"):
		for h: int in [2, 10]:
			_set_hour(h)
			await _ring(true)
			var called := (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return c["act"] != "AWAY")          # (who has no bed in the town lives elsewhere)
			var late := called.filter(func(c: Dictionary) -> bool: return c["act"] != "REFUGE" or not (c["pos"] as Vector3).is_equal_approx(c["refuge_pos"]))
			ok("the refuge bell rung at %d:00 calls everybody" % h, called.size() > 400 and late.is_empty(), "%d, not there %d" % [called.size(), late.size()])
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
	var beasts := _beasts()
	ok("every caravan has its beasts", beasts.all(func(b: Array) -> bool: return b[1].size.x > 1.5), "looked at %d" % beasts.size())
	await _roads_clear(beasts.filter(func(b: Array) -> bool: return not NOT_YET.get(town, []).any(
		func(spot: Vector3) -> bool: return Vector2(b[0].origin.x - spot.x, b[0].origin.z - spot.y).length() < spot.z)))
	var turn := _turn_round()
	ok("at the ends of their roads the beasts stand and turn round slowly", turn[0] > 175.0 and turn[1] < 5.0 and turn[2] < 0.05, "%.0f degrees, %.1f and %.2f m a frame" % turn)
	var swing := _swing(1)
	ok("and through the bends they swing", swing > 0.0 and swing < 12.0, "%.1f degrees in 25 cm at most" % swing)
	ok("NEG on their roads' own line they would not", _swing(0) > 20.0, "%.1f degrees" % _swing(0))
	var paving := _paving_off()
	if paving[1] > 0.0:
		ok("the country roads are paved where the ground is drawn, and the caravans walk on that", paving[0] < paving[1] / 30.0, "%d of %d m2 off it" % paving)
		ok("NEG paved a foot over the ground they are found", _paving_off(0.3)[0] > paving[1] * 0.8, "")
	var by := _passers(beasts)
	var run_over := _run_over(by)
	ok("nobody has a place where a caravan or a porter comes along", run_over.is_empty(), "%d, looked at %d cells %s" % [run_over.size(), by.size(), str(run_over).left(120)])
	var two := (sim.get("citizens") as Array).slice(0, 2)
	var road: PackedVector2Array = sim.get("convoys")[0]["poly"]
	var on_road := road[0].lerp(road[1], 0.5)
	var theirs := two.map(func(c: Dictionary) -> Vector3: return c["social_pos"])
	two[0]["social_pos"] = Vector3(on_road.x, sim.get("ground_at").call(on_road.x, on_road.y), on_road.y)
	two[1]["social_pos"] = (_porters()[0]["path"] as PackedVector3Array)[1]
	ok("NEG two of them who meet the others on a road and on a porter's path are found", _run_over(by) == [two[0]["id"], two[1]["id"]], str(_run_over(by)))
	for i: int in 2:
		two[i]["social_pos"] = theirs[i]

	# when they meet, the hour set in every frame: nobody gets to walk, everybody is put at his goal each time, as Pinnacle Rock's sky did it
	# several times a second until 2026-12-24. Who looks for a seat is on it all the same
	var from: float = MEET[town][0]
	var when := "at lunch" if from < 17.0 else "in the evening"
	for i in range(10):
		_set_hour(from + 0.05 + 0.001 * i)
	var put := _held()
	ok("the hour set in every frame: whoever holds a seat is on it", put["n"] > 5 and put["on"] == put["n"], _told(put))
	_set_hour(from - 0.65)
	ok("back before that: every seat is given back", _held()["n"] == 0 and _taken() == 0, "%d held" % _taken())

	# that hour comes by itself, at 5x: they leave their work (an hour of it, from when the clock was set), and who looks for a seat goes on to it
	# from where he meets the others
	_set_hour(from - 0.99)
	_sat_down(when, _live(105.0, 5.0))
	_stand_well(when, _standing())
	await _negatives()

	# the hour set, by whatever means, is no reason to get up
	_set_hour(float(scene.get("sky").hour) + 0.02)
	var hold := _held()
	ok("the hour set, still %s: they are on their seats at once" % when, hold["n"] > 0 and hold["on"] == hold["n"], _told(hold))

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
		_stand_well("at the refuge %s" % when, _standing())
		await _ring(false)
		_live(3.0, 1.0)
		_sat_down("the all-clear given")          # (they are put back at once, as the bell called them)

	_set_hour(float(MEET[town][1]) - 0.01)
	_live(52.0, 5.0)          # (who has just met the others stays with them for half an hour, and the bands meet a quarter of an hour longer)
	ok("the hour over: every seat is given back", _held()["n"] == 0 and _taken() == 0, "%d held" % _taken())

	# and so does the evening. It is long, and they come and go: at any one time they may all be at supper, so it is looked at four times
	if from < 17.0:
		_set_hour(17.0)
		_live(55.0, 5.0)
		var took := 0
		var longest := 0.0
		for k: int in 4:
			var way := _live(40.0, 5.0)
			took += way["took"]
			longest = maxf(longest, way["longest"])
			_sat_down("in the evening at %.1f h" % float(scene.get("sky").hour), {}, 0)
		_they_walk("in the evening", took, longest)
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


## who holds a seat, and how many of them are on it, facing its way: {who, sat: who of them is on it, n, on, most: how far off the one farthest off is,
## turned}
func _held() -> Dictionary:
	var r := {"who": {}, "sat": {}, "n": 0, "on": 0, "most": 0.0, "turned": 0.0}
	for c: Dictionary in sim.get("citizens"):
		var id := str(seats.call("seat_of", str(c["id"])))
		if id == "":
			continue
		var f: Dictionary = seats.call("frame", id, "social", 99.0)
		var off := (c["pos"] as Vector3).distance_to(f["pos"])
		var turned := absf(angle_difference(float(c["yaw"]), float(f["yaw"])))
		r["who"][str(c["id"])] = id
		r["n"] += 1
		if off < ON_M and turned < 0.02 and not bool(c["moving"]):
			r["sat"][str(c["id"])] = id
			r["on"] += 1
		r["most"] = maxf(r["most"], off)
		r["turned"] = maxf(r["turned"], turned)
	return r


func _told(h: Dictionary) -> String:
	return "%d hold one, %d on it, %.2f m off at most, turned from it by %.2f at most" % [h["n"], h["on"], h["most"], h["turned"]]


## everybody who holds a seat is on it, and stays there (the next frames looked at one by one); and he has walked to it, if `way` (_live) is given.
## They come one after another, and take a seat from 6.5 m off: who is on his way to it is there within these frames, some four minutes of the town's
func _sat_down(when: String, way := {}, least := 6) -> void:
	var first := _held()
	var h := first
	var up := {}
	for i in range(45):
		scene.call("_process", FRAME_S)
		var next := _held()
		for id: String in h["sat"]:
			if next["who"].get(id) == h["sat"][id] and not next["sat"].has(id):
				up[id] = true
		h = next
	# (late: who was still on his way at the first look and is on his way now. Who sat then and is on his way now got up as his half hour was over,
	# gave the seat back, walked to the meeting place and took the same one anew; who gets up without giving it back is counted in `up`)
	var late := (first["who"] as Dictionary).keys().filter(func(id: String) -> bool:
		return h["who"].get(id) == first["who"][id] and not first["sat"].has(id) and not h["sat"].has(id))
	ok("%s everybody who holds a seat is on it or comes to it, and stays there" % when, first["n"] >= least and late.is_empty() and up.is_empty(),
		"%s; %d not there four minutes on, %d got up from it" % [_told(first), late.size(), up.size()])
	if not way.is_empty():
		_they_walk(when, way["took"], way["longest"])


func _they_walk(when: String, took: int, longest: float) -> void:
	ok("%s they walk to their seats, nobody is put there" % when, took > 0 and longest < PUT_M, "%d took one, %.2f m the longest way in a frame" % [took, longest])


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


## the caravans led along the whole of their roads, half a metre at a time -> [where the first beast is drawn, how big the bulkiest of them is with
## its load, whichever way they go] each time; and where they turn round, every one of them, a sixteenth of the turn at a time
func _beasts() -> Array:
	var caravans: Array = sim.get("convoys")
	var boxes := []
	for cv: Dictionary in caravans:
		var box := AABB()
		for unit: Dictionary in cv["units"]:
			var beast: Node3D = unit["root"]
			for m: MeshInstance3D in beast.find_children("*", "MeshInstance3D", true, false):
				if m.is_visible_in_tree():
					box = box.merge(beast.global_transform.affine_inverse() * m.global_transform * m.get_aabb())
		boxes.append(box.merge(Transform3D.FLIP_X * Transform3D.FLIP_Z * box))
	var heads := caravans.map(func(cv: Dictionary) -> float: return cv["head_s"])
	var all := []
	for i: int in ceili(caravans.map(func(cv: Dictionary) -> float: return cv["len"]).max() * 2.0):
		for cv: Dictionary in caravans:
			cv["head_s"] = i * 0.5
			cv["turn"] = 0.0
		sim.call("_step_convoys_visual", 0.0, Vector3.INF)
		for c: int in caravans.size():
			if i * 0.5 < caravans[c]["len"]:
				all.append([(caravans[c]["units"][0]["root"] as Node3D).global_transform, boxes[c]])
	for end: String in ["x", "y"]:
		for k: int in 17:
			for cv: Dictionary in caravans:
				cv["head_s"] = cv["ends"][end]
				cv["turn"] = KTownCaravan.TURN_MIN * k / 16.0
			sim.call("_step_convoys_visual", 0.0, Vector3.INF)
			for c: int in caravans.size():
				for unit: Dictionary in caravans[c]["units"]:
					all.append([(unit["root"] as Node3D).global_transform, boxes[c]])
	for c: int in caravans.size():
		caravans[c]["head_s"] = heads[c]
		caravans[c]["turn"] = 0.0
	sim.call("_step_convoys_visual", 0.0, Vector3.INF)
	return all


## the caravans led to both ends of their roads and away again, frame by frame -> [how far a beast turned in all at the least, and the farthest it
## turned and it went in one frame while it did, in degrees and metres]
func _turn_round() -> Array:
	var r := [INF, 0.0, 0.0]
	for cv: Dictionary in sim.get("convoys"):
		var was := [cv["head_s"], cv["dir"]]
		for dir: float in [1.0, -1.0]:
			cv.merge({"dir": dir, "head_s": (cv["ends"].y if dir > 0.0 else cv["ends"].x) - dir * 0.01, "turn": 0.0}, true)
			var all := 0.0
			var beast: Node3D = cv["units"][-1]["root"]
			sim.call("_step_convoys_visual", 0.0, Vector3.INF)
			for i: int in 200:
				var before := beast.global_transform
				sim.call("_step_convoys_sim", FRAME_S / 3.0)
				sim.call("_step_convoys_visual", 0.0, Vector3.INF)
				if i > 0 and cv["turn"] == 0.0:
					break
				var by := rad_to_deg(before.basis.z.angle_to(beast.global_transform.basis.z))
				all += by
				r[1] = maxf(r[1], by)
				r[2] = maxf(r[2], before.origin.distance_to(beast.global_transform.origin))
			r[0] = minf(r[0], all)
		cv.merge({"head_s": was[0], "dir": was[1], "turn": 0.0}, true)
	sim.call("_step_convoys_visual", 0.0, Vector3.INF)
	return r


## how far a beast turns in 25 cm of its road at most, over its whole road (1), and how far the road itself does (0)
func _swing(how: int) -> float:
	var most := 0.0
	for cv: Dictionary in sim.get("convoys"):
		var poly: PackedVector2Array = cv["poly"]
		if how == 0:
			for i: int in range(2, poly.size()):
				most = maxf(most, absf(rad_to_deg((poly[i - 1] - poly[i - 2]).angle_to(poly[i] - poly[i - 1]))))
			continue
		var beast: Node3D = cv["units"][0]["root"]
		var was := [cv["head_s"], cv["turn"]]
		cv["turn"] = 0.0
		var before := Vector3.ZERO
		for i: int in int((cv["ends"].y - cv["ends"].x) * 4.0):
			cv["head_s"] = cv["ends"].x + i * 0.25
			sim.call("_step_convoys_visual", 0.0, Vector3.INF)
			if i > 0:
				most = maxf(most, rad_to_deg(before.angle_to(beast.global_basis.z)))
			before = beast.global_basis.z
		cv.merge({"head_s": was[0], "turn": was[1]}, true)
	sim.call("_step_convoys_visual", 0.0, Vector3.INF)
	return most


## where these beasts and the porters come by, every half metre, and round each of them the half breadth of one who stands there (BODY_M is that
## of two)
func _passers(beasts: Array) -> Dictionary:
	var grid := {}
	for b: Array in beasts:
		_keep(grid, b[0], (b[1] as AABB).grow(BODY_M / 2))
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


## the caravans go through nothing, and on the ground or a bridge's planks
func _roads_clear(beasts: Array) -> void:
	var hit := await _run_into(beasts, scene)
	for what: Array in [["wall", "into a wall, a tent or a trunk"], ["kept", "over what a builder keeps clear"], ["drawn", "into anything else that is built, a bench or a rope"],
			["wood", "through a giant root or a fallen log"], ["air", "off the ground and the planks"]]:
		var bad: Dictionary = hit[what[0]]
		ok("no caravan runs %s" % what[1], beasts.size() > 4000 and bad.is_empty(), "%d, looked at %d %s" % [bad.size(), beasts.size(), str(bad).left(160)])
	# a negative: roads that lead straight from their one end to the other, a bench and a log on a road, and a beast a foot over the ground
	var shelf := Node3D.new()
	scene.add_child(shelf)
	var roads := (sim.get("convoys") as Array).map(func(cv: Dictionary) -> Array: return [cv["poly"], cv["cum"], cv["len"]])
	for cv: Dictionary in sim.get("convoys"):
		var ends := PackedVector2Array([cv["poly"][0], cv["poly"][-1]])
		cv.merge({"poly": ends, "cum": PackedFloat32Array([0.0, ends[0].distance_to(ends[1])]), "len": ends[0].distance_to(ends[1])}, true)
	hit = await _run_into(_beasts(), shelf)
	for c: int in roads.size():
		(sim.get("convoys")[c] as Dictionary).merge({"poly": roads[c][0], "cum": roads[c][1], "len": roads[c][2]}, true)
	ok("NEG on straight roads they run into walls and what is kept clear", hit["wall"].size() > 20 and hit["kept"].size() > 20, "%d and %d times" % [hit["wall"].size(), hit["kept"].size()])
	var at: Vector3 = beasts[0][0].origin
	var bench := MeshInstance3D.new()
	bench.mesh = BoxMesh.new()
	bench.mesh.size = Vector3(1.2, 0.4, 0.4)
	bench.position = at + Vector3(0, 0.2, 0)
	shelf.add_child(bench)
	var on_bench: Dictionary = await _run_into([beasts[0]], shelf)
	ok("NEG a bench on a road is found", on_bench["drawn"].size() == 1 and on_bench["wall"].is_empty(), str(on_bench["drawn"]))
	var wood: Array[PackedVector4Array] = scene.get("terrain_trees").get("floor_wood")
	wood.append(PackedVector4Array([Vector4(at.x - 5.0, at.y, at.z, 1.0), Vector4(at.x + 5.0, at.y, at.z, 1.0)]))
	ok("NEG a log across a road is found", (await _run_into([beasts[0]], shelf))["wood"].size() == 1, "%d roots and logs" % wood.size())
	wood.pop_back()
	ok("NEG one a foot over the ground is found", (await _run_into([[beasts[0][0].translated(Vector3(0, 0.3, 0)), beasts[0][1]]], shelf))["air"].size() == 1, "")
	shelf.free()


## how much of the country roads' paving is farther from the ground as that is drawn than a beast steps, and how much there is, in m2. (Mav's
## Refuge has none)
func _paving_off(up := 0.0) -> Array:
	var m2 := [0.0, 0.0]
	for m: MeshInstance3D in scene.find_children("RuralCountryRoads", "MeshInstance3D", true, false):
		var f := m.mesh.get_faces()
		for k: int in range(0, f.size(), 3):
			var at := (f[k] + f[k + 1] + f[k + 2]) / 3.0
			var size := (f[k + 1] - f[k]).cross(f[k + 2] - f[k]).length() / 2.0
			m2[1] += size
			if absf(at.y + up - sim.get("ground_at").call(at.x, at.z)) > STEP_M:
				m2[0] += size
	return m2


## what `among` these nodes is built and drawn near the beasts, made solid on the layer DRAWN: a moot's benches and a lift's rope ladder have no
## collider
func _drawn_near(beasts: Array, among: Node) -> Array[StaticBody3D]:
	var near := {}
	var top := -INF
	for b: Array in beasts:
		var p: Vector3 = b[0].origin
		top = maxf(top, p.y + 5.0)
		for i: int in range(-3, 4):
			for j: int in range(-3, 4):
				near[Vector2i(floori(p.x) + i, floori(p.z) + j)] = p.y
	var bodies: Array[StaticBody3D] = []
	for m: MeshInstance3D in among.find_children("*", "MeshInstance3D", true, false):
		var path := str(scene.get_path_to(m))
		if m.mesh == null or m.skin != null or not m.is_visible_in_tree() or NOT_BUILT.any(func(n: String) -> bool: return path.contains(n)):
			continue
		if not _on_way(near, m.global_transform * m.mesh.get_aabb()):
			continue
		var faces := m.global_transform * m.mesh.get_faces()
		var some := PackedVector3Array()
		for k: int in range(0, faces.size(), 3):
			if faces[k].y > top and faces[k + 1].y > top and faces[k + 2].y > top:          # (most of a town in the trees)
				continue
			if _on_way(near, AABB(faces[k], Vector3.ZERO).expand(faces[k + 1]).expand(faces[k + 2])):
				some.append_array(faces.slice(k, k + 3))
		if some.is_empty():
			continue
		var body := StaticBody3D.new()
		body.name = path.validate_node_name()
		body.collision_layer = DRAWN
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		shape.shape = ConcavePolygonShape3D.new()
		shape.shape.backface_collision = true
		shape.shape.set_faces(some)
		body.add_child(shape)
		scene.add_child(body)
		bodies.append(body)
	await physics_frame
	await physics_frame
	return bodies


## whether this box in the scene reaches a cell where a beast comes along, at its height. (One that is longer than a hundred metres may well)
func _on_way(near: Dictionary, box: AABB) -> bool:
	if maxf(box.size.x, box.size.z) > 100.0:
		return true
	for i: int in range(floori(box.position.x), floori(box.end.x) + 1):
		for j: int in range(floori(box.position.z), floori(box.end.z) + 1):
			var y: float = near.get(Vector2i(i, j), INF)
			if box.position.y < y + 5.0 and box.end.y > y - 1.0:
				return true
	return false


## what these beasts are in: from half a metre over the ground on anything that has a collider (but the ground and the bridges), and what a
## builder keeps clear of people (but for the routes themselves); from STEP_M on whatever `among` these nodes is built, a giant root or a
## fallen log; and which of them stand on nothing
func _run_into(beasts: Array, among: Node) -> Dictionary:
	var r := {"wall": {}, "kept": {}, "drawn": {}, "wood": {}, "air": {}}
	var drawn := await _drawn_near(beasts, among)
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var slice := PhysicsShapeQueryParameters3D.new()
	slice.shape = BoxShape3D.new()
	slice.collision_mask = DRAWN
	var body := PhysicsShapeQueryParameters3D.new()
	body.shape = BoxShape3D.new()
	body.collision_mask = SOLID
	var floors: Array[RID] = []
	for floor_name: String in ["GroundCol", "BrookBridgesBody", "LogBridgeWalkBody"]:
		for f: Node in scene.find_children(floor_name, "StaticBody3D", true, false):
			floors.append((f as StaticBody3D).get_rid())
	body.exclude = floors
	var kept := KTownStanding.new()
	var blocks: Dictionary = sim.get("interiors").get("places").get("_blocks")
	for k: Vector2i in blocks:
		kept._blocks[k] = (blocks[k] as Array).filter(func(b: Dictionary) -> bool: return not b["route"])
	var wood := {}
	for line: PackedVector4Array in scene.get("terrain_trees").get("floor_wood"):
		for i: int in range(1, line.size()):
			var parts := ceili((line[i] - line[i - 1]).length() / 2.0)          # (they taper)
			for k: int in parts:
				var a := line[i - 1].lerp(line[i], float(k) / parts)
				var way := (line[i] - line[i - 1]) / parts
				var along := Vector3(way.x, way.y, way.z)
				_keep(wood, Transform3D(Basis.looking_at(along), Vector3(a.x, a.y, a.z) + along / 2.0),
					AABB(Vector3(-a.w, -a.w, -along.length() / 2.0), Vector3(a.w * 2.0, a.w * 2.0, along.length())))
	for b: Array in beasts:
		var at: Transform3D = b[0]
		var box: AABB = b[1]
		var p := at.origin
		body.shape.size = Vector3(box.size.x, box.end.y - 0.5, box.size.z)
		body.transform = at.translated_local(Vector3(box.get_center().x, 0.5 + body.shape.size.y / 2.0, box.get_center().z))
		for h: Dictionary in space.intersect_shape(body, 1):
			r["wall"][p.snappedf(0.1)] = str(scene.get_path_to(h["collider"]))
		slice.shape.size = Vector3(box.size.x, box.end.y - STEP_M, 0.5)             # (the ground under its head and its tail is not as high as under its middle)
		slice.transform = at.translated_local(Vector3(box.get_center().x, STEP_M + slice.shape.size.y / 2.0, 0))
		for h: Dictionary in space.intersect_shape(slice, 1):
			r["drawn"][p.snappedf(0.1)] = str(h["collider"].name)
		for i: int in 7:             # (across it: it is as long as it is on the way)
			var side := at * Vector3(lerpf(box.position.x, box.end.x, i / 6.0), 0.3, 0)
			if not (kept.is_free(side, 0) and kept.is_free(side + Vector3(0, 1.9, 0), 0)):
				r["kept"][p.snappedf(0.1)] = ""
			if _hit(wood, side):
				r["wood"][p.snappedf(0.1)] = ""
		var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1, 0), p - Vector3(0, FLOOR_M, 0), SOLID))
		if ground.is_empty() or ground["position"].y > p.y + FLOOR_M:
			r["air"][p.snappedf(0.1)] = ""
	for b: StaticBody3D in drawn:
		b.free()
	return r


## those who have arrived where they meet the others, those at work or at the refuge, and those who have a post
func _standing() -> Dictionary:
	return _look(((sim.get("citizens") as Array) + (sim.get("named_npcs") as Array) + _bands()).filter(
		func(c: Dictionary) -> bool: return bool(c.get("arrived", true)) and (c["act"] == "WORK" or c["act"] in ["SOCIALIZE", "REFUGE"] and not c["moving"])))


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


## whose place at work, with the others or at the refuge is in something a builder keeps clear of people (KTownStanding.block)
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


func _stand_well(when: String, s: Dictionary, least := 200) -> void:
	for what: Array in [["piece", "in a bench or another piece"], ["other", "in somebody else"], ["air", "off the floor"], ["wall", "in a wall"]]:
		var bad: Dictionary = s[what[0]]
		ok("%s nobody is %s" % [when, what[1]], s["n"] > least and bad.is_empty(), "%d, looked at %d %s" % [bad.size(), s["n"], str(bad).left(120)])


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
