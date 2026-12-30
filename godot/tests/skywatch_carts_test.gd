extends "res://tests/skywatch_stairs_test.gd"
## Skywatch's carts and caravans (sw_sim_layer.gd: _drive_to, _cart_bay, _route_caravan), and people given another spot in the
## place they are in, headless:
##   <godot> --headless --path godot --script res://tests/skywatch_carts_test.gd
## A morning and an afternoon are gone through 1.2 s at a time, with caravans coming in and going out. Nothing on wheels is
## anywhere it could not have driven to since the last look, nor in another; a cart that would drive into one waits, and not
## for long; the freight apron has no more carts than bays. No cart, and no wagon anywhere along its caravan's way in or out, goes
## through a wall, a pier, a hillside or water. PASS or FAIL per check; any FAIL exits 1.
const Flora := preload("res://skywatch/sw_terrain_flora.gd")
const LOOK := 1.2                        # seconds of the world from one look to the next
const FAR := 2.6                         # metres: what a cart drives in that, on the outside of a corner
const ARC := 1.6                         # metres: no beast walks its cart round in less (it turns in 2.1)
const TOUCH := 1.2                       # metres between the middle lines of two vehicles: one is 1.4 m wide, its beast less
var jumps := []
var near := {}
var spins := []
var drove := 0.0
var hour := []                           # the hour under way: [minutes gone, minutes driven in it, minutes the carts had waited when it began]
var worst := 0.0                         # of what they drive in an hour, the share they stand and wait, at the most
var apron := 0
var trains := {}
var solid := {}                          # what was driven through: once for each thing and each vehicle
var box := PhysicsShapeQueryParameters3D.new()


func _run() -> void:
	var held := 0.0
	for from: float in [9.8, 15.5]:
		sim.call("jump_to_clock", 45.0, from)
		sim.call("step_minutes", 1.0)
		var had := float(sim.get("metrics").get("carts_held_min", 0.0))
		hour = [0.0, 0.0, had]
		_watch(960.0)
		# (they go out one after another, as they do of a morning)
		for cv: Dictionary in sim.get("caravans"):
			if cv["state"] == "trading":
				cv["depart_min"] = _now()
				_watch(270.0)
		held += float(sim.get("metrics").get("carts_held_min", 0.0)) - had
	ok("no cart and no wagon jumps", jumps.is_empty(), "%d jumps%s" % [jumps.size(), ": " + _worst(jumps) if not jumps.is_empty() else ""])
	ok("none turns on the spot, or swings round at once", spins.is_empty(), "%d times%s" % [spins.size(), ": " + _worst(spins).replace(" m, ", " degrees, ") if not spins.is_empty() else ""])
	ok("caravans were seen to come in, stand and go", trains.has("inbound") and trains.has("trading") and trains.has("outbound"), str(trains.keys()))
	ok("no two are in each other", near.is_empty(), "%d pairs%s" % [near.size(), ": " + "; ".join(near.values().slice(0, 9)) if not near.is_empty() else ""])
	# (at the one pace all twenty-two are on the road together for hours, some 24,000 minutes of it here, where they once drove 110: a caravan
	# goes before them, and one going over a crossing. Such hours cost them a fifth of their time; a jam has cost them a third and more)
	ok("a cart is on its way, more than it waits", drove > 3600.0 * SEC and held < drove * 0.25, "%.0f minutes driven, %.0f waited" % [drove, held])
	ok("and they get stuck in no jam", worst < 0.6, "they wait %.0f %% of the worst hour" % (worst * 100.0))
	ok("the freight apron has no more carts than bays", apron <= 4, "%d at the most" % apron)
	_caravan_ways()
	ok("none goes through a wall, a hillside or water", solid.is_empty(), "%d places%s" % [solid.size(), ": " + "; ".join(solid.values().slice(0, 9)) if not solid.is_empty() else ""])
	_porter()


## a vehicle's bed and beast, 0.8 m over the ground: is it in anything solid; and its wheels, are they under the stream?
func _through(id: String, p: Vector3, yaw: float) -> void:
	if box.shape == null:
		box.shape = BoxShape3D.new()
		box.shape.size = Vector3(1.2, 1.0, 3.0)
	box.transform = Transform3D(Basis(Vector3.UP, yaw), p + Vector3(sin(yaw), 0.0, cos(yaw)) * 0.85 + Vector3(0.0, 1.3, 0.0))
	for h: Dictionary in root.get_world_3d().direct_space_state.intersect_shape(box, 4):
		var what := "%s/%s" % [h["collider"].get_parent().name, h["collider"].name]
		if h["collider"].name != "TalkHitbox":      # (a person, who is no wall)
			solid[id + what] = "%s in %s at %s" % [id, what, p]
	if absf(p.x) < 170.0 and absf(p.z - Flora.river_center_z(p.x)) < 13.5 and p.y < Flora.river_water_y(p.x) + 0.1:
		solid[id + "water"] = "%s %.1f m under water at %s" % [id, Flora.river_water_y(p.x) - p.y, p]


## every caravan's way in and its way out, a metre at a time, for the first wagon and the last
func _caravan_ways() -> void:
	var all: Array = sim.get("caravans")
	for inbound: bool in [true, false]:
		for vi in all.size():
			sim.call("_route_caravan", all[vi], vi, inbound, _now())
			for k: int in [0, 5]:
				var w: Dictionary = all[vi]["ways"][k]
				for d in int(w["path_total_m"]):
					var at: Dictionary = sim.call("_way_pose", w, float(d))
					_through("%s's wagon %d, %s," % [all[vi]["id"], k, "coming" if inbound else "going"], at["pos"], at["yaw"])


func _worst(of: Array) -> String:
	of.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return "%.1f m, %s" % of[0]


## how far apart the middle lines of two vehicles are, each with its beast before it
func _gap(a: Array, b: Array) -> float:
	if (a[0] as Vector3).distance_to(b[0]) > 9.0:
		return 9.0
	var ends := []
	for v: Array in [a, b]:
		var fore := Vector2(sin(v[1]), cos(v[1]))
		ends.append(Vector2(v[0].x, v[0].z) - fore * 0.8)
		ends.append(Vector2(v[0].x, v[0].z) + fore * 2.5)
	var two := Geometry2D.get_closest_points_between_segments(ends[0], ends[1], ends[2], ends[3])
	return two[0].distance_to(two[1])


func _wheels() -> Dictionary:
	var all := {}
	for c: Dictionary in sim.get("carts"):
		all[c["id"]] = [c["pos"], float(c["yaw"]), c["state"], c["moving"]]
	for cv: Dictionary in sim.get("caravans"):
		if cv["visible"]:
			trains[cv["state"]] = true
			for k in cv["wagon_poses"].size():
				all["%s's wagon %d" % [cv["id"], k]] = [cv["wagon_poses"][k]["pos"], float(cv["wagon_poses"][k]["yaw"]), cv["state"], cv["moving"]]
	return all


func _watch(seconds: float) -> void:
	var was := _wheels()
	for n in roundi(seconds / LOOK):
		sim.call("step_minutes", LOOK * SEC)
		var now := _wheels()
		for id: String in now:
			var fresh: bool = was.has(id) and was[id][2] == "outbound" and now[id][2] == "inbound"
			if was.has(id) and not fresh and (now[id][0] as Vector3).distance_to(was[id][0]) > FAR:
				jumps.append([(now[id][0] as Vector3).distance_to(was[id][0]), "%s, %s, %s to %s" % [id, now[id][2], was[id][0], now[id][0]]])
			if was.has(id) and not fresh:
				var by := absf(angle_difference(was[id][1], now[id][1]))
				if by > (now[id][0] as Vector3).distance_to(was[id][0]) / ARC + 0.04:
					spins.append([rad_to_deg(by), "%s, %s, %.2f m driven, at %s" % [id, now[id][2], (now[id][0] as Vector3).distance_to(was[id][0]), now[id][0]]])
		var there := 0
		for c: Dictionary in sim.get("carts"):
			drove += LOOK * SEC if c["moving"] else 0.0
			hour[1] += LOOK * SEC if c["moving"] else 0.0
			var p: Vector3 = c["pos"]
			there += int(not c["moving"] and p.x > -33.0 and p.x < -9.0 and p.z < 103.0)
		apron = maxi(apron, there)
		hour[0] += LOOK * SEC
		if hour[0] >= 60.0:
			var waited := float(sim.get("metrics").get("carts_held_min", 0.0))
			if hour[1] > 300.0:                 # (five of them on the road all the hour: one that waits for a caravan is no jam)
				worst = maxf(worst, (waited - hour[2]) / hour[1])
			hour = [0.0, 0.0, waited]
		if n % 5 == 0:
			for c: Dictionary in sim.get("carts"):
				_through(c["id"], c["pos"], float(c["yaw"]))
			var ids := now.keys()
			for i in ids.size():
				for j in range(i + 1, ids.size()):
					if _gap(now[ids[i]], now[ids[j]]) < TOUCH:
						near["%s %s" % [ids[i], ids[j]]] = "%s (%s) and %s (%s), at %s" % [ids[i], now[ids[i]][2], ids[j], now[ids[j]][2], now[ids[i]][0]]
		was = now


## one who works in the cellar is sent to another spot of it, and an astronomer to the eyepiece
func _porter() -> void:
	var c: Dictionary = {}
	for o: Dictionary in sim.get("citizens"):
		if o["act"] == "WORK" and not o["moving"] and not o["hidden"] and str(o.get("team_role", "")) == "" and not o.get("is_hero", false):
			c = o
			break
	for way: Array in [["sw_mesa_optics_cellar", Vector3(-26.0, 16.54, 5.0), Vector3(-19.0, 16.54, -4.0), "a porter sent to another spot in the cellar walks there"], ["sw_summit_observatory", Vector3(3.5, 77.16, -4.0), null, "an astronomer who takes the eyepiece walks up to it"]]:
		var role: String = c["role"]
		if way[2] == null:
			c["role"] = "Astronomer"
			for o: Dictionary in sim.get("citizens"):
				o["at_eyepiece"] = false
		c["act"] = "WORK"
		c["place_id"] = way[0]
		c["pos"] = way[1]
		_set_down(c)
		c["spot"] = way[1]
		c["path_pts"] = []
		c["moving"] = false
		var task := {"act": "WORK", "place_id": way[0], "dur": 60.0}
		if way[2] != null:
			task.merge({"custom_spot": way[2], "exact_spot": true, "exact_y": true})
		sim.call("_assign_task", c, task, _now(), false)
		var to: Vector3 = c["spot"]
		var far := 0.0
		var was: Vector3 = way[1]
		for k in 40:
			sim.call("step_minutes", 0.6 * SEC)
			far = maxf(far, (c["pos"] as Vector3).distance_to(was))
			was = c["pos"]
		ok(way[3], far < 1.2 and was.distance_to(to) < 0.3 and to.distance_to(way[1]) > 3.0, "%.1f m at once at the most; %.1f m from its spot" % [far, was.distance_to(to)])
		c["role"] = role
	# one who stood by the one it carried with, 11 m from its own spot, and goes on with its work alone
	c["act"] = "WORK"
	c["place_id"] = "sw_mesa_optics_cellar"
	c["pos"] = Vector3(-17.0, 16.54, -4.3)
	_set_down(c)
	c["spot"] = Vector3(-23.4, 16.54, 4.5)
	c["exact_spot"] = false
	c["at_eyepiece"] = false
	c["path_pts"] = []
	c["moving"] = false
	sim.call("_assign_task", c, {"act": "WORK", "place_id": "sw_mesa_optics_cellar", "dur": 60.0}, _now(), false)
	var most := 0.0
	var at: Vector3 = c["pos"]
	for k in 40:
		sim.call("step_minutes", 0.6 * SEC)
		most = maxf(most, (c["pos"] as Vector3).distance_to(at))
		at = c["pos"]
	ok("a porter who has carried with another walks back to its own spot", most < 1.2 and at.distance_to(c["spot"]) < 1.4, "%.1f m at once at the most; %.1f m from its spot" % [most, at.distance_to(c["spot"])])
