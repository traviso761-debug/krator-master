extends "res://tests/character/crowd_activity_test.gd"
## What a town's own sim has the crowd's bodies do: the town with its crowd, headless, taken through a day. Each act and each piece of
## work somebody is found standing at is looked at on the body that is doing it: its clip, and what is in its hands. And which way each
## body that stands there looks: at what it is at, or at whom it is with.
##   <godot> --headless --path godot --script res://tests/character/town_doings_test.gd -- esper
## (or battered_port, loj_twenny, erewhon, kautoa, valapo). Skipped in a checkout with no character pieces.

const KSeats := preload("res://krator/kseats.gd")
const HOURS := [5.0, 7.0, 8.5, 10.0, 11.5, 13.0, 14.5, 16.0, 17.5, 19.0, 21.0]
## what is stood through on purpose: a carter beside the cart, a wash, a cart being parked, a caravan's escort; and PLAY in Loj Twenny,
## where no child is drawn
const STOOD := {"battered_port": ["CART"], "loj_twenny": ["BATHE", "PARK", "PLAY"], "esper": ["ESCORT", "PACK", "MUSTER", "REST"], "erewhon": [], "kautoa": [], "valapo": []}
## what people do with one another, and so look at each other while they do it (at a well nobody drinks to another); and whom each looks to, by
## what they are there for: at a market a seller to who comes to buy or to talk, not to the next seller, and a buyer to the seller
const TOGETHER := ["SOCIALIZE", "PLAY", "RELAX", "COOL_OFF", "EAT", "DRINK", "FEAST", "MEET", "WAIT"]
const LOOK_TO := {"company": ["company", "seller"], "seller": ["company", "buyer"], "buyer": ["seller"], "": []}
const COME_ROUND := 60                        # frames in which a body looks round at who is by, and has turned to them

var town := "esper"
var scene: Node3D = null
var sim: Node3D = null
var table := {}
var doc := {}
var by_id := {}
## who was seen to look at what they should ("n"), and who was not, by what it is
var looked := {"thing": [], "rows": [], "company": [], "one spot": [], "still": []}
var looked_n := {"thing": 0, "rows": 0, "company": 0, "one spot": 0, "still": 0}


func _initialize() -> void:
	doc = _json("activities.json")
	acts = doc["activities"]
	Crowd._ensure_peoples()
	for a: String in OS.get_cmdline_user_args():
		if STOOD.has(a):
			town = a
	if not Crowd.has_character_pieces():
		print("SKIP  no character pieces: nobody is drawn")
		quit(0)
		return
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate()
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	sim = scene.get("sim")
	crowd = sim.get("crowd")
	table = sim.get_script().get_script_constant_map().get("DOING", {})
	for c: Dictionary in sim.get("citizens"):
		by_id[str(c["id"])] = c
	crowd.call("flush_spawns")
	print("%s: %d people, %d bodies" % [town, (sim.get("citizens") as Array).size(), (crowd.get("npcs") as Array).size()])
	var seeds := {}
	for e: Dictionary in crowd.get("npcs"):
		seeds[e["seed"]] = true
	ok("each body has a seed of its own, or all would do a thing one way and in step", seeds.size() == (crowd.get("npcs") as Array).size(), "%d seeds" % seeds.size())
	_a_day()
	print("town_doings_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## where somebody stands at something, the word their sim's table would have it by ("" when it names none), or null when they are on the way,
## seated or out of sight
func _word(c: Dictionary) -> Variant:
	var at: Dictionary = sim.call("citizen_pos", c)
	if float(sim.get("clock_min")) < float(c["t1"]) or bool(at["moving"]) or at.has("seat") or not bool(at["drawn"] if town == "loj_twenny" else at["outdoor"]):
		return null
	var place: Dictionary = (sim.get("places") as Dictionary).get(str(c["place"]), {})
	for w: Variant in ([c.get("role"), place.get("key"), place.get("kind")] if str(c["act"]) == "WORK" else [c["act"]]):
		if table.has(w):
			return w
	return "" if STOOD[town].has(str(c["act"])) else "? %s %s %s %s" % [c["act"], c.get("role"), place.get("key"), place.get("kind")]


## Esper's midday rest out of doors is taken sat on the ground: its sim gives the body that clip itself, and its table has no word for it
func _rests() -> void:
	for hour: float in [12.5, 13.5]:
		_frame(hour, Vector2(1e6, 1e6), 0.0)
		for c: Dictionary in sim.get("citizens"):
			if str(c["act"]) != "REST" or _word(c) != "":
				continue
			for k in 20:
				_frame(hour, sim.call("citizen_pos", c)["pos"], 0.5 if k == 0 else 1.0 / 30.0)
			for slot: int in sim.get("_slot_to_cit"):
				var e: Dictionary = crowd.get("npcs")[slot]
				if str(sim.get("_slot_to_cit")[slot]) == str(c["id"]) and str(c["act"]) == "REST":
					var clip := str(e["fig"].get("_clip"))
					ok("who rests out of doors at midday sits on the ground", clip in [KSeats.CROSS_CLIP, KCharGround.of_chair(KSeats.CROSS_CLIP)], clip)
					return
	ok("who rests out of doors at midday sits on the ground", false, "nobody does")


## the sim's frame, its clock held at this hour, the viewer here; `dt` over the half second in which the bodies are given out again
func _frame(hour: float, eye: Vector2, dt: float) -> void:
	sim.call("tick_frame", dt, floorf(float(sim.get("clock_min")) / 1440.0), hour, Vector3(eye.x, float(scene.call("height_at", eye.x, eye.y)) if scene.has_method("height_at") else 0.0, eye.y))


func _a_day() -> void:
	var seen := {}
	var unnamed := {}
	var walking := []                         # those who stand and play a walk
	for hour: float in HOURS:
		_frame(hour, Vector2(1e6, 1e6), 0.0)
		var here := {}                          # word -> the first three found at it now
		for c: Dictionary in sim.get("citizens"):
			var w: Variant = _word(c)
			if w == null or w == "" or seen.has(w):
				continue
			if str(w).begins_with("?"):
				unnamed[w] = int(unnamed.get(w, 0)) + 1
			elif (here.get_or_add(w, []) as Array).size() < 3:
				here[w].append(c)
		for w: String in here:
			for c: Dictionary in here[w]:
				_frame(hour, sim.call("citizen_pos", c)["pos"], 0.5)
				for k in 20:
					_frame(hour, sim.call("citizen_pos", c)["pos"], 1.0 / 30.0)
				for slot: int in sim.get("_slot_to_cit"):
					var e: Dictionary = crowd.get("npcs")[slot]
					if not bool(e["moving"]) and _treads(str(e["fig"].get("_clip"))):
						walking.append([e["id"], e["fig"].get("_clip")])
					if str(sim.get("_slot_to_cit")[slot]) == str(c["id"]) and not seen.has(w):
						seen[w] = _does(e, table[w])
				_look(hour, sim.call("citizen_pos", c)["pos"])
	for w: String in seen:
		ok("%s: %s" % [w, str((table[w] as Dictionary).values())], seen[w][0], seen[w][1])
	ok("nobody stands at something the table does not name", unnamed.is_empty(), str(unnamed))
	if town == "esper":
		_rests()
	ok("nobody who stands walks on the spot", walking.is_empty(), str(walking))
	ok("who is at something looks at it (%d looked at)" % looked_n["thing"], looked["thing"].is_empty() and looked_n["thing"] > 0, _some(looked["thing"]))
	ok("who works in rows looks along them (%d)" % looked_n["rows"], looked["rows"].is_empty(), _some(looked["rows"]))
	ok("who is with others looks at one of them (%d)" % looked_n["company"], looked["company"].is_empty() and looked_n["company"] > 0, _some(looked["company"]))
	ok("those who stand on one spot look different ways (%d)" % looked_n["one spot"], looked["one spot"].is_empty(), _some(looked["one spot"]))
	ok("and there they stay: nobody goes on turning (%d)" % looked_n["still"], looked["still"].is_empty() and looked_n["still"] > 0, _some(looked["still"]))
	_talked_to()
	if sim.has_method("make_raid"):
		_raided()
	if sim.has_method("_berth_place"):
		_by_the_ships()


func _some(them: Array) -> String:
	return "%d: %s" % [them.size(), str(them.slice(0, 6))]


## the bodies that stand at something: slot -> [the citizen, its place, where it stands, the way the drawn body looks]
func _standing() -> Dictionary:
	var out := {}
	for slot: int in sim.get("_slot_to_cit"):
		var c: Dictionary = by_id.get(str(sim.get("_slot_to_cit")[slot]), {})
		if not c.is_empty() and _word(c) != null:
			out[slot] = [c, (sim.get("places") as Dictionary)[str(c["place"])], sim.call("citizen_pos", c)["pos"], (crowd.get("npcs")[slot]["actor"] as Node3D).rotation.y]
	return out


## the nearest thing to look at from a spot, passing over any that is underfoot: what the town's table has in the place, by the place's key
## or kind, what is laid there, or else its middle. In Loj Twenny who works or washes has the pieces of furniture for it: any of them
func _things(c: Dictionary, p: Dictionary, at: Vector2) -> Array:
	var consts: Dictionary = sim.get_script().get_script_constant_map()
	if town == "loj_twenny":
		var words: Array = consts["WORK_PIECES"].get(str(p["kind"]), []) if str(c["act"]) in ["WORK", "PAIL", "MOURN", "BATHE"] else []
		var pcs: Array = (sim.get("hold") as Object).call("pieces_of", str(p["id"]), words)
		if not pcs.is_empty():
			return pcs.map(func(f: Dictionary) -> Vector2: return Vector2(float(f["x"]), float(f["z"])))
	var t: Dictionary = consts.get("FACING", {})
	var all: Array = []                       # of each thing, the point nearest to them
	if p.has("look"):
		all.append(p["look"])
	else:
		for thing: Array in t.get(p.get("key"), t.get(p["kind"], [])):
			var a: Vector2 = sim.call("_lot_local", p["lot"], thing[0], thing[1])
			var b: Vector2 = sim.call("_lot_local", p["lot"], thing[-2], thing[-1])
			var near := a
			for k in 501:
				var q := a.lerp(b, k / 500.0)
				near = q if q.distance_to(at) < near.distance_to(at) else near
			all.append(near)
		for r: Dictionary in p.get("containers", []):
			all.append(Vector2(float(r["x"]), float(r["z"])))
		if all.is_empty():
			all.append(p.get("centre", p["door"]))
	all = all.filter(func(q: Vector2) -> bool: return q.distance_to(at) >= 0.4)
	all.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(at) < b.distance_squared_to(at))
	return all.slice(0, 1)


## how far off a heading is from the way to a point
func _off(heading: float, at: Vector2, to: Vector2) -> float:
	return absf(angle_difference(heading, atan2(to.x - at.x, to.y - at.y)))


## which way the bodies that stand look, once they have had the time to come round
func _look(hour: float, eye: Vector2) -> void:
	for k in COME_ROUND:
		_frame(hour, eye, 1.0 / 30.0)
	var facing: Dictionary = sim.get_script().get_script_constant_map().get("FACING", {})
	var them := _standing()
	var there := {}                           # slot -> [place id, where, what they are there for]: who sits there too
	for slot: int in sim.get("_slot_to_cit"):
		var c: Dictionary = by_id.get(str(sim.get("_slot_to_cit")[slot]), {})
		if not c.is_empty() and float(sim.get("clock_min")) >= float(c["t1"]):
			var kind := str(((sim.get("places") as Dictionary).get(str(c["place"]), {}) as Dictionary).get("kind", ""))
			var act := str(c["act"])
			there[slot] = [str(c["place"]), sim.call("citizen_pos", c)["pos"], ("" if act == "DRINK" and kind == "well" else "company") if act in TOGETHER
				else "" if kind != "market" else {"WORK": "seller", "BUY": "buyer", "DOLE": "buyer"}.get(act, "")]
	for slot: int in them:
		var c: Dictionary = them[slot][0]
		var p: Dictionary = them[slot][1]
		var at: Vector2 = them[slot][2]
		var heading: float = them[slot][3]
		var by: Array = there.keys().filter(func(o: int) -> bool: return o != slot and there[o][0] == there[slot][0] and (there[o][1] as Vector2).distance_to(at) < 4.0)
		var on: Array = by.filter(func(o: int) -> bool: return (there[o][1] as Vector2).distance_to(at) < 0.3)
		var others: Array = by.filter(func(o: int) -> bool: return not on.has(o) and (LOOK_TO[there[slot][2]] as Array).has(there[o][2]))
		var rows: Variant = facing.get(p.get("key"), facing.get(p["kind"]))
		var what := "one spot" if not on.is_empty() else "company" if not others.is_empty() else "rows" if rows is float and str(c["act"]) == "WORK" else "thing"
		var off := 0.0                        # how far off, and by how much it may be
		var least := 0.05
		match what:
			"one spot":
				least = 0.0 if on.all(func(o: int) -> bool: return not them.has(o) or absf(angle_difference(heading, them[o][3])) > 0.3) else -1.0
			"company":
				off = others.map(func(o: int) -> float: return _off(heading, at, there[o][1])).min()
				least = 0.05 if others.size() == 1 else PI / 3.0
			"rows":
				off = absf(sin(heading - float((p.get("lot", p) as Dictionary)["ry"]) - float(rows)))
			"thing":
				off = _things(c, p, at).map(func(q: Vector2) -> float: return _off(heading, at, q)).reduce(minf, INF)
				least = INF if is_inf(off) else 0.05        # (in the very middle of a bare place, any way)
		looked_n[what] += 1
		if off > least:
			looked[what].append([c["id"], c["act"], p["id"], snappedf(off, 0.01)])
	for k in 4:
		_frame(hour, eye, 1.0 / 30.0)
	var then := _standing()
	for slot: int in them:
		looked_n["still"] += 1
		if then[slot][3] != them[slot][3]:
			looked["still"].append([them[slot][0]["id"], them[slot][3], then[slot][3]])


## somebody who stands at something is talked to, as the talk window has it (nobody in these crowds has a line to say yet): they come round to
## the player, and when it is over back to what they were at
func _talked_to() -> void:
	var hour: float = HOURS[3]
	_frame(hour, Vector2(1e6, 1e6), 0.0)
	for c: Dictionary in sim.get("citizens"):
		if _word(c) == null:
			continue
		var eye: Vector2 = sim.call("citizen_pos", c)["pos"]
		_frame(hour, eye, 0.5)
		for slot: int in sim.get("_slot_to_cit"):
			if str(sim.get("_slot_to_cit")[slot]) != str(c["id"]):
				continue
			var e: Dictionary = crowd.get("npcs")[slot]
			var way := func() -> float:
				for k in COME_ROUND:
					_frame(hour, eye, 1.0 / 30.0)
				return (e["actor"] as Node3D).rotation.y
			var first: float = way.call()
			e["talking"] = true
			e["talk_face_yaw"] = first + 2.0
			var talking: float = way.call()
			e["talking"] = false
			var after: float = way.call()
			ok("who is talked to comes round to the player, and then back to what they were at", absf(angle_difference(talking, first + 2.0)) < 0.05 and absf(angle_difference(after, first)) < 0.05,
				"%s: %.2f, then %.2f (the player at %.2f), then %.2f" % [c["id"], first, talking, first + 2.0, after])
			return


## whether a clip needs this hand: at a tool held with both, on a rope, or at the mouth
func _takes(clip: String, hand: String) -> bool:
	for c: Dictionary in _json("clips.json")["clips"]:
		if c["key"] == clip:
			return c.has("two_hands") or (c.get("fist", []) as Array).size() == 2 or (c.get("face", {}) as Dictionary).get("hand") == hand
	return false


## whether a body plays one of its doing's clips (or stands between two goes at one) and holds what goes with it, a load it has with it
## in one hand all the while, which has nothing else to do (and then stands, if all its clips need that hand): [good, what it does]
func _does(e: Dictionary, d: Dictionary) -> Array:
	var fig: Object = e["fig"]
	var clip := str(e["doing_clip"])
	var plays := str(fig.get("_clip"))
	var said := "%s, holding %s" % [plays, str(_hands(e))]
	var act: String = d["act"]
	if Crowd.ACT_POOLS.has(act):
		return [(Crowd.ACT_POOLS[act] as Array).has(clip) and plays == clip, said]
	var who := {"people": e["people"], "role": e["tier"], "trade": d.get("trade", ""), "furniture": d.get("furniture", "")}
	var its := []
	for layer: Dictionary in KChar.activity_layers(doc, act, who)["layers"]:
		its += layer.get("clips", [])
	var prop: Variant = KChar.activity(doc, act, who).get("prop")
	var want: Dictionary = _props_here(prop) if prop is Dictionary else {}
	var bag: String = str(e.get("carry", "")) if bool(crowd.get("carry_props")) else ""
	var held: bool = _hands(e) == want
	if bag != "":
		var hand := "R" if str((fig.get("props") as Dictionary).get(bag, {}).get("hand", "L")) == "R" else "L"
		var other := "L" if hand == "R" else "R"
		held = _hands(e).get(hand) == bag and (not want.has(other) or _hands(e).get(other) == want[other]) and not _takes(clip, hand) and not _lifts(clip)
		if its.all(func(k: String) -> bool: return _takes(k, hand)):
			its = _listed("IDLE")
		said += " (%s is what they carry)" % bag
	elif prop is Dictionary and want.is_empty():
		held = true
		said += " (its props are not in this checkout)"
	its += its.map(KCharGround.of_chair)          # (what a chair's clip is with no chair there)
	return [its.has(clip) and (plays == clip or plays == "idle") and held, said]


## a raid is coming, and guards are where it is met: they look the way it comes
func _raided() -> void:
	sim.set("raid", {})
	var now: float = sim.get("clock_min")
	var raid: Dictionary = sim.call("make_raid", "fields", now + 40.0)
	var past: Array = []
	var guards: Array = (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return str(c["group"]) == "guard" and not c.has("seat"))
	var met_at: Array = (sim.get("places") as Dictionary).keys().filter(func(id: String) -> bool: return id.contains(".raid."))
	for id: String in met_at:
		for c: Dictionary in guards:
			sim.call("_assign", c, id, "DEFEND", 30.0)
			c.merge({"t0": now, "t1": now}, true)            # (there already)
			var at: Dictionary = sim.call("citizen_pos", c)
			if _off(at["yaw"], at["pos"], raid["dismount_pt"]) > PI / 3.0:
				past.append([c["id"], id, at["yaw"]])
	ok("who goes to meet a raid looks the way it comes (%d)" % (guards.size() * met_at.size()), past.is_empty() and not guards.is_empty() and met_at.size() == 2, _some(past))


## a ship in each of the port's berths: whoever loads or unloads one looks to where she lies, wherever on the quay they stand
func _by_the_ships() -> void:
	var past: Array = []
	var n := 0
	for b: Dictionary in (sim.get("laid") as Dictionary)["berths"]:
		var ship := {"berth": b["id"]}
		sim.call("_berth_place", ship)
		var p: Dictionary = (sim.get("places") as Dictionary)[ship["pplace"]]
		for spot: Vector2 in p["spots"]:
			n += 1
			if _off((sim.get("facing") as Object).call("at", p, spot, 0, "LOAD"), spot, Vector2(b["x"], b["z"])) > 0.05:
				past.append([b["id"], spot])
	ok("who loads or unloads a ship looks to her (%d)" % n, past.is_empty() and n > 0, _some(past))
