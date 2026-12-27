extends "res://tests/character/crowd_activity_test.gd"
## What a town's own sim has the crowd's bodies do: the town with its crowd, headless, taken through a day. Each act and each piece of
## work somebody is found standing at is looked at on the body that is doing it: its clip, and what is in its hands.
##   <godot> --headless --path godot --script res://tests/character/town_doings_test.gd -- esper
## (or battered_port, loj_twenny, erewhon, kautoa). Skipped in a checkout with no character pieces.

const HOURS := [5.0, 7.0, 8.5, 10.0, 11.5, 13.0, 14.5, 16.0, 17.5, 19.0, 21.0]
## what is stood through on purpose: a carter beside the cart, a wash, a cart being parked, a caravan's escort; and PLAY in Loj Twenny,
## where no child is drawn
const STOOD := {"battered_port": ["CART"], "loj_twenny": ["BATHE", "PARK", "PLAY"], "esper": ["ESCORT", "PACK", "MUSTER"], "erewhon": [], "kautoa": []}

var town := "esper"
var scene: Node3D = null
var sim: Node3D = null
var table := {}
var doc := {}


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
	for w: String in seen:
		ok("%s: %s" % [w, str((table[w] as Dictionary).values())], seen[w][0], seen[w][1])
	ok("nobody stands at something the table does not name", unnamed.is_empty(), str(unnamed))
	ok("nobody who stands walks on the spot", walking.is_empty(), str(walking))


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
