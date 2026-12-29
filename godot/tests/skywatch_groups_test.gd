extends "res://tests/skywatch_stairs_test.gd"
## Skywatch's people who stand about and talk (sw_sim_layer.gd: `dyad`, _sway) and its caravans' visitors, headless:
##   <godot> --headless --path godot --script res://tests/skywatch_groups_test.gd
## The evening and the morning are gone through 0.6 s at a time. Nobody who socializes or rests, and no visitor, is anywhere
## it could not have walked to since the last look: not when a pair meets, nor when it parts, nor when one comes back to a
## place it has talked at before. Two who talk stand face to face. PASS or FAIL per check; any FAIL exits 1.
const LOOK := 0.6                        # seconds of the world from one look to the next
const FAR := 1.27                        # metres: what one walks in that at the towns' pace (0.86), and its own side of the way
var jumps := []
var guests := []
var talks := 0
var apart := 0.0
var askew := 0


func _run() -> void:
	for from: float in [17.5, 7.0]:
		sim.call("jump_to_clock", 45.0, from)
		sim.call("step_minutes", 12.0)
		_watch(1080.0)
	_returned()
	_guest()
	ok("nobody who stands about jumps", jumps.is_empty(), "%d jumps%s" % [jumps.size(), ": " + _worst(jumps) if not jumps.is_empty() else ""])
	ok("... nor a visitor who has a word with somebody", guests.is_empty(), "%d jumps%s" % [guests.size(), ": " + _worst(guests) if not guests.is_empty() else ""])
	ok("people talk to each other", talks > 1000, "%d looks at a pair" % talks)
	ok("... an arm's length apart and face to face", apart < 0.02 and askew == 0, "%.0f cm off at the most, %d not facing" % [apart * 100.0, askew])


func _worst(of: Array) -> String:
	of.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return "%.1f m, %s" % of[0]


func _watch(seconds: float) -> void:
	var people: Array = sim.get("citizens")
	var visitors: Array = sim.get("visitors")
	var was := PackedVector3Array()
	var act := []
	for c: Dictionary in people:
		was.append(c["pos"])
		act.append(c["act"])
	var there := visitors.map(func(v: Dictionary) -> Variant: return v["pos"] if v["in_town"] else null)
	for k in roundi(seconds / LOOK):
		sim.call("step_minutes", LOOK * SEC)
		for i in people.size():
			var c: Dictionary = people[i]
			var at: Vector3 = c["pos"]
			if at.distance_squared_to(was[i]) > FAR * FAR and c["act"] in ["SOCIALIZE", "RELAX"] and act[i] in ["SOCIALIZE", "RELAX"] and not c["hidden"]:
				jumps.append([at.distance_to(was[i]), "%s, %s at %s, %s to %s%s" % [c["name"], c["act"], c["place_id"], was[i], at, ", walking" if c["moving"] else ""]])
			was[i] = at
			act[i] = c["act"]
			var o := int(c["conv_partner_idx"])
			if o > i:
				talks += 1
				var to: Vector3 = (people[o]["pos"] as Vector3) - at
				apart = maxf(apart, absf(Vector2(to.x, to.z).length() - 1.15))
				if absf(angle_difference(float(c["yaw"]), atan2(to.x, to.z))) > 0.1 or absf(angle_difference(float(people[o]["yaw"]), atan2(-to.x, -to.z))) > 0.1:
					askew += 1
		for i in visitors.size():
			var v: Dictionary = visitors[i]
			if v["in_town"] and there[i] != null and not v["hidden"] and (v["pos"] as Vector3).distance_to(there[i]) > FAR and v["task"] != "wagon":
				guests.append([(v["pos"] as Vector3).distance_to(there[i]), "%s at %s" % [v["task"], v["place_id"]]])
			there[i] = v["pos"] if v["in_town"] else null


## two who have talked at a place go off, and come back to other spots of it
func _returned() -> void:
	var people: Array = sim.get("citizens")
	var pair := []
	for c: Dictionary in people:
		if int(c["conv_partner_idx"]) >= 0 and c["place_id"] == "sw_forecourt_plaza":
			pair = [c, people[int(c["conv_partner_idx"])]]
			break
	if pair.is_empty():
		return ok("two talk at the forecourt", false)
	var there: Vector3 = pair[0]["pos"]
	for back in 2:
		for i in 2:
			sim.call("_assign_task", pair[i], {"act": ["EAT", "SOCIALIZE"][back], "place_id": ["sw_chai_tavern", "sw_forecourt_plaza"][back], "dur": 600.0}, _now(), false)
			if back == 1:
				var over: Vector3 = there + Vector3(11.0, 0.0, 2.0 * i) - pair[i]["spot"]
				pair[i]["spot"] += over
				pair[i]["path_pts"][-1] += over
			pair[i]["travel_end_min"] = _now() + 1.8 * SEC
			pair[i]["stands_from"] = pair[i]["travel_end_min"]
			_set_down(pair[i])
		_watch_two(pair, 24.0)


func _watch_two(pair: Array, seconds: float) -> void:
	for k in roundi(seconds / LOOK):
		var was := pair.map(func(c: Dictionary) -> Vector3: return c["pos"])
		var stood := pair.map(func(c: Dictionary) -> bool: return _now() > float(c["travel_end_min"]) + 0.001)
		for i in 2:
			if not stood[i]:
				_set_down(pair[i])               # (a way that takes 1.8 s is nobody's walk: the mover would come after it at one)
		sim.call("step_minutes", LOOK * SEC)
		for i in 2:
			# (it has just come: from where its way ends)
			var from: Vector3 = was[i] if stood[i] else pair[i]["path_pts"][-1]
			if _now() > float(pair[i]["travel_end_min"]) + 0.001 and (pair[i]["pos"] as Vector3).distance_to(from) > FAR:
				jumps.append([(pair[i]["pos"] as Vector3).distance_to(from), "%s, back where it had talked before" % pair[i]["name"]])


## one of a caravan's people come to the forecourt, eight metres from the nearest of the town there
func _guest() -> void:
	var cv: Dictionary = sim.get("caravans")[0]
	cv["state"] = "trading"
	cv["exch_left"] = 0
	cv["next_event_min"] = _now() + 600.0
	var v: Dictionary = sim.call("_visitor", 0, 1)
	var last := Vector3(0.0, 0.0, -INF)
	for c: Dictionary in sim.get("citizens"):
		if c["place_id"] == "sw_forecourt_plaza" and not c["moving"] and not c["hidden"] and c["act"] != "SLEEP" and c["pos"].z > last.z:
			last = c["pos"]
	var at := last + Vector3(0.0, 0.0, 8.0)
	v.merge({"in_town": true, "hidden": false, "task": "look", "place_id": "sw_forecourt_plaza", "spot": at, "pos": at, "path_pts": [], "t0": 0.0, "t1": _now(), "until": _now() + 30.0, "acted": true, "has_look": false}, true)
	sim.call("step_minutes", LOOK * SEC)
	var chats := int(sim.get("metrics").get("visitor_chats", 0))
	sim.call("_visitor_arrived", v, _now())
	var was: Vector3 = v["pos"]
	for k in 20:
		sim.call("step_minutes", LOOK * SEC)
		if (v["pos"] as Vector3).distance_to(was) > FAR:
			guests.append([(v["pos"] as Vector3).distance_to(was), "up to one it has a word with"])
		was = v["pos"]
	ok("a visitor walks up to one who stands there, and has a word", int(sim.get("metrics").get("visitor_chats", 0)) > chats and not v["moving"] and v["has_look"] and Vector2(was.x - v["look"].x, was.z - v["look"].z).length() < 1.2)
