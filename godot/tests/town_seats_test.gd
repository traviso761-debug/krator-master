extends SceneTree
## Whoever holds a seat sits on it. In Girder, Mav's Refuge and Pinnacle Rock one citizen in 20 (24) takes a seat near where he meets the
## others, at lunch and in the evening. Until 2026-12-24 the sims sent him back to that meeting place in the very next slice, and he sat
## there in the air: of 25, 77 and 52 with a seat at lunch, nobody was on it. The towns run in their own scenes; two at a time in lanes:
##   godot --headless --path godot --script res://tests/town_seats_test.gd [-- --town=girder]

const KSeats := preload("res://krator/kseats.gd")
const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const ON_M := 0.05            # as near to the seat's place as counts as on it
const FRAME_S := 0.05         # the longest frame the towns step at once
const PUT_M := 0.7            # whoever goes farther than this in a frame did not walk (the longest step is the last, up onto a low seat)

var fails := 0
var scene: Node
var sim: Node
var seats: RefCounted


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
	sim = scene.get("sim_layer")
	seats = sim.get("seats_reg")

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


func _taken() -> int:
	return int((seats.call("report") as Dictionary)["taken"])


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
