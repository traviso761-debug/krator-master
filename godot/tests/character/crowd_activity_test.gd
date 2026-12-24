extends SceneTree
## A crowd person whose waypoint or spec names an activity of data/characters/activities.json, and no clip, plays that activity's
## clips with its props (krator/sim_crowd.gd, _pick_idle_clip), headless:
##   <godot> --headless --path godot --script res://tests/character/crowd_activity_test.gd
## The first part asks the crowd for clips and needs only the tracked tables. The second walks real figures round their waypoints
## and reads what they play and hold; it is skipped in a checkout with no character pieces.

const Crowd := preload("res://krator/sim_crowd.gd")
const DIR := "res://data/characters/"
const SEEDS := 40

var fails := 0
var passes := 0
var crowd: Node3D = null
var acts := {}
var scenes := {}                            # clip -> the pieces clips.json keyed it at
var known := {}                             # clip -> its record in the body's clip list


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _json(file: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(DIR + file))


func _initialize() -> void:
	acts = _json("activities.json")["activities"]
	for c: Dictionary in _json("clips.json")["clips"]:
		scenes[c["key"]] = c.get("scene", [])
	for c: Dictionary in _json("mpfb_male/skeleton.json")["clips"]:
		known[c["name"]] = c
	Crowd._ensure_peoples()
	crowd = Crowd.new()
	_clips()
	_places()
	_words()
	crowd.free()
	if Crowd.has_character_pieces():
		await _figures()
	else:
		print("SKIP  no character pieces: the figures' clips and props are not looked at")
	print("crowd_activity_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## the clips the table lists for an activity: its own, or an override's
func _listed(act: String, layer: String = "", key: String = "") -> Array:
	var e: Dictionary = acts[act]
	while e.has("alias"):
		e = acts[e["alias"]]
	var o: Variant = (e.get(layer, {}) as Dictionary).get(key) if layer != "" else e
	return [o] if o is String else (o as Dictionary).get("clips", e["clips"])


## the clips that n different people get at a waypoint: clip -> how many of them
func _got(wp: Dictionary, spec: Dictionary = {}, n: int = SEEDS) -> Dictionary:
	var out := {}
	for s in n:
		var e := {"seed": 100 + s * 37, "people": "jimjam", "tier": "", "body": "mpfb_male", "role_act": "idle", "fig": null}
		e.merge(spec, true)
		var c: String = crowd.call("_pick_idle_clip", e, wp)
		out[c] = int(out.get(c, 0)) + 1
	return out


func _at(act: String, more: Dictionary = {}) -> Dictionary:
	var wp: Dictionary = Crowd._wp(Vector3.ZERO, 5.0, act)
	wp.merge(more)
	return wp


func _all_in(got: Dictionary, want: Array) -> bool:
	return got.keys().all(func(c: String) -> bool: return want.has(c))


func _clips() -> void:
	print("--- the activity's clips, and its overrides")
	for act: String in ["WORK", "EAT", "DRINK", "SOCIALIZE", "BUY", "LOAD", "PLAY", "CONTEMPLATE", "UNLOAD"]:
		var got := _got(_at(act))
		ok("%s: everyone plays one of its clips" % act, _all_in(got, _listed(act)), str(got))
	ok("a crowd is not in step: people at one activity play different clips", _got(_at("SOCIALIZE")).size() >= 4)
	for trade: String in ["farmhands and ploughmen", "smiths and craftsmen", "dockers and stevedores", "miners"]:
		var want := _listed("WORK", "by_trade", trade)
		var by_wp := _got(_at("WORK", {"trade": trade}))
		ok("WORK by the waypoint's trade, %s" % trade, _all_in(by_wp, want), str(by_wp))
		ok("WORK by the spec's trade, %s" % trade, _all_in(_got(_at("WORK"), {"trade": trade}), want))
	for at: Array in [["EAT", "table"], ["DRINK", "stool"], ["SOCIALIZE", "bench"], ["REST", "bed"], ["CRAFT", "anvil"], ["TRAIN", "archery_butt"]]:
		var got := _got(_at(at[0], {"furniture": at[1]}))
		ok("%s at the %s" % at, _all_in(got, _listed(at[0], "by_furniture", at[1])), str(got))
	ok("the furniture's clips come before the trade's", _all_in(_got(_at("CRAFT", {"furniture": "bellows", "trade": "smiths and craftsmen"})),
		_listed("CRAFT", "by_furniture", "bellows")) and _listed("CRAFT", "by_furniture", "bellows") != _listed("CRAFT", "by_trade", "smiths and craftsmen"))
	ok("GUARD by the person's tier", _all_in(_got(_at("GUARD"), {"tier": "operative"}), _listed("GUARD", "by_role", "operative")))
	ok("GUARD by their people", _all_in(_got(_at("GUARD"), {"people": "chichani"}), _listed("GUARD", "by_people", "chichani")))
	ok("the activity a spec names counts at a waypoint that names nothing", _all_in(_got(_at("idle"), {"role_act": "EAT"}), _listed("EAT")))
	ok("a waypoint's own word comes before it", _all_in(_got(_at("fire"), {"role_act": "EAT"}), Crowd.FIRE_WARM_CLIPS))
	ok("a clip the waypoint names comes before any activity", _got(_at("WORK", {"clip": "sweep"})).keys() == ["sweep"])
	# the clock runs on between one dwell and the next: the person keeps to their clip
	var changed := 0
	for s in SEEDS:
		var e := {"seed": s, "people": "jimjam", "fig": null}
		crowd.set("_sim_clock_sec", 0.0)
		var first: String = crowd.call("_pick_idle_clip", e, _at("SOCIALIZE"))
		for k in 30:
			crowd.set("_sim_clock_sec", k * 6.7)
			if crowd.call("_pick_idle_clip", e, _at("SOCIALIZE")) != first or not _listed("SOCIALIZE").has(first):
				changed += 1
				break
	crowd.set("_sim_clock_sec", 0.0)
	ok("nobody changes their activity's clip from one dwell to the next", changed == 0, "%d of %d do" % [changed, SEEDS])


## every activity of the table, with each of its overrides, for someone on open ground: nobody sits, lies or runs on nothing
func _places() -> void:
	print("--- clips that need a piece the person is not at")
	var asked := 0
	var own := 0
	var bad := {}
	for act: String in acts:
		var e: Dictionary = acts[act]
		var ways := [{}]
		for layer: String in ["by_trade", "by_role", "by_people"]:
			for key: String in e.get(layer, {}):
				ways.append({layer.trim_prefix("by_"): key})
		for way: Dictionary in ways:
			var spec := {"tier": way.get("role", ""), "trade": way.get("trade", ""), "people": way.get("people", "nobody")}
			var got := _got(_at(act), spec, 12)
			asked += 1
			own += 1 if got.keys().any(func(c: String) -> bool: return not Crowd.IDLE_GESTURE_CLIPS.has(c)) else 0
			for c: String in got:
				var speed: Variant = (known.get(c, {}) as Dictionary).get("root_speed")
				var on_it: bool = (scenes.get(c, []) as Array).any(func(s: Dictionary) -> bool: return s["at"][1] >= 0.0 and absf(s["at"][2]) < 0.3)
				if on_it or (speed is Array and absf(speed[2]) >= 0.5) or c in ["sit_floor", "dozing", "lean_rail", "sprint"]:
					bad["%s %s" % [act, way]] = c
	ok("no seat, bed or room to run is missing under anyone (%d activities and overrides)" % asked, bad.is_empty(), str(bad).left(300))
	ok("most of them have a clip of their own to play there", own > asked * 0.85, "%d of %d" % [own, asked])
	ok("sitting on the floor is done on the floor", _got(_at("REST")).has("sit_crosslegged"), str(_got(_at("REST"))))
	ok("and at a bench it is the bench's height", _got(_at("DEBATE", {"furniture": "bench"})).has("sit_floor"), str(_got(_at("DEBATE", {"furniture": "bench"}))))


## the crowd's own words keep their pools, on purpose: "idle" is what a waypoint says when it is told nothing, "market" a stall's keeper
func _words() -> void:
	print("--- idle, market, sleep")
	ok("idle keeps the crowd's gestures", _all_in(_got(_at("idle")), Crowd.IDLE_GESTURE_CLIPS))
	ok("market keeps the stall keeper's", _all_in(_got(_at("market")), Crowd.MARKET_CLIPS))
	var idle_t := _got(_at("IDLE"))
	ok("IDLE, as the table spells it, is the table's", _all_in(idle_t, _listed("IDLE")) and idle_t.size() > 6, str(idle_t))
	ok("MARKET is the table's shopper", _all_in(_got(_at("MARKET")), _listed("BUY")))
	var sleep := _got(_at("sleep"))
	ok("sleep is the table's: they lie on the ground", _all_in(sleep, _listed("SLEEP")), str(sleep))


# ---- real figures -------------------------------------------------------------------------------------------------

func _props_here(want: Dictionary) -> Dictionary:
	var out := {}
	for side: String in ["R", "L"]:
		if want.get(side) != null and FileAccess.file_exists(DIR + "pieces/props/%s.glb" % want[side]):
			out[side] = want[side]
	return out


func _hands(e: Dictionary) -> Dictionary:
	var out := {}
	for side: String in ["R", "L"]:
		if (e["fig"].get("held") as Dictionary).get(side) != null:
			out[side] = e["fig"].get("held")[side]
	return out


## one person walks from stop to stop; returns, for each stop, what they did there: {clips: [what was playing, in turn], hands}
func _walk(stops: Array, hold: Dictionary) -> Array:
	var cam: Camera3D = root.get_camera_3d()
	var wps := [Crowd._wp(Vector3(0.0, 0.0, -2.0), 0.0)]
	for i in stops.size():
		var wp: Dictionary = Crowd._wp(Vector3(0.0, 0.0, i * 2.0), 12.0, stops[i].get("act", "idle"))
		wp.merge(stops[i], true)
		wps.append(wp)
	var c: Node3D = Crowd.new()
	var specs: Array[Dictionary] = [{"id": "WALKER", "people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "body": "mpfb_male", "seed": 100, "exact_start": true,
		"schedule_kind": "town", "walk_speed": 1.4, "hold": hold, "schedules": {"day": wps, "night": wps}}]
	c.set("spawn_specs", specs)
	root.add_child(c)
	c.call("flush_spawns")
	var e: Dictionary = c.get("npcs")[0]
	var out := []
	for i in stops.size():
		out.append({"clips": [], "hands": {}})
	for k in 30 * 16 * stops.size():
		c.call("step_crowd", 1.0 / 30.0, 12.0, 1.0, cam.global_position)
		var at: int = int(e["wp_idx"]) - 1
		if bool(e["moving"]) or at < 0:
			if at < 0 and k > 300:
				break
			continue
		var clips: Array = out[at]["clips"]
		if clips.is_empty() or clips[-1] != e["fig"].get("_clip"):
			clips.append(e["fig"].get("_clip"))
		out[at]["hands"] = _hands(e)
	c.free()
	return out


func _figures() -> void:
	print("--- figures at their waypoints")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	cam.look_at_from_position(Vector3(5.0, 1.6, 6.0), Vector3(0.0, 1.0, 2.0))
	await process_frame
	var own := _props_here({"L": "book"})
	var cup := _props_here({"L": "cup"})
	if own.is_empty() or cup.is_empty() or _props_here({"R": "hammer"}).is_empty():
		print("SKIP  the book, the cup or the hammer is not in this checkout")
		return
	# activities whose prop or clip is in no checkout, and one done with empty hands
	var A: Dictionary = Crowd._activities_table["activities"]
	A["TEST_LOST_PROP"] = {"clips": ["sweep"], "prop": {"R": "no_such_prop", "both": true}}
	A["TEST_EMPTY_HANDS"] = {"clips": ["no_such_clip", "sweep"], "prop": null}
	A["TEST_LOST_CLIP"] = {"clips": ["no_such_clip"]}
	var did := _walk([{"act": "DRINK"}, {"act": "SOCIALIZE"}, {"act": "WORK", "trade": "smiths and craftsmen"}, {"act": "TEST_LOST_PROP"}, {"act": "TEST_EMPTY_HANDS"},
		{"act": "idle", "clip": "nod"}, {"act": "sleep"}], own)
	ok("DRINK: they drink, a cup in the hand", (did[0]["clips"] as Array).has("drink") and did[0]["hands"] == cup, str(did[0]))
	ok("SOCIALIZE has no props: their own book is back", _listed("SOCIALIZE").has(did[1]["clips"][0]) and did[1]["hands"] == own, str(did[1]))
	ok("WORK, a smith: hammering, a hammer in the hand", did[2]["clips"] == ["hammer_anvil"] and did[2]["hands"] == {"R": "hammer"}, str(did[2]))
	ok("a prop that is not in the checkout: the movements, and their own hold", did[3]["clips"] == ["sweep"] and did[3]["hands"] == own, str(did[3]))
	ok("work done with empty hands empties them", did[4]["clips"] == ["sweep"] and did[4]["hands"] == {}, str(did[4]))
	ok("a stop with a clip of its own: their own hold", did[5]["hands"] == own, str(did[5]))
	ok("sleep: they lie down, the book out of their hands", _listed("SLEEP").has(did[6]["clips"][0]) and did[6]["hands"] == {}, str(did[6]))
	# a clip the body has not got: _resolve_anim would have them walk on the spot
	var one: Node3D = Crowd.new()
	var spec: Array[Dictionary] = [{"id": "ONE", "people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "body": "mpfb_male", "seed": 100,
		"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]}}]
	spec.append(spec[0].merged({"id": "NO_STOPS", "schedules": {"day": []}}, true))
	one.set("spawn_specs", spec)
	root.add_child(one)
	one.call("flush_spawns")
	ok("a person with no waypoints is there too, standing", one.get("npcs").size() == 2 and one.get("npcs")[-1]["idle_clip"] == "idle", str(one.get("npcs").size()))
	var fig: Node3D = one.get("npcs")[0]["fig"]
	var player: AnimationPlayer = fig.get("player")
	var lacking := {}
	for act: String in A:
		for s in 12:
			var got: String = one.call("_pick_idle_clip", {"seed": s, "people": "nobody", "fig": fig, "lock_hold": true}, _at(act))
			if not player.has_animation(got):
				lacking[act] = got
	# what follows a clip that plays once (after one step: the first is a jump in time, at which everyone picks a clip afresh)
	var after := {}
	one.call("step_crowd", 1.0 / 30.0, 12.0, 1.0, cam.global_position)
	for last: String in ["ual_talk", "walk", "hammer_anvil"]:
		fig.call("play", last)
		(one.get("npcs")[0] as Dictionary).merge({"dwell": 99.0, "idle_clip": "nod", "playing_clip": last}, true)
		for k in 30 * 8:
			one.call("step_crowd", 1.0 / 30.0, 12.0, 1.0, cam.global_position)
		after[last] = fig.get("_clip")
	ok("after a nod: the gesture before it, as ever, but not the walk, nor work they have left",
		after == {"ual_talk": "ual_talk", "walk": "idle", "hammer_anvil": "idle"}, str(after))
	one.free()
	for act: String in ["TEST_LOST_PROP", "TEST_EMPTY_HANDS", "TEST_LOST_CLIP"]:
		A.erase(act)
	ok("nobody is given a clip their body lacks", lacking.is_empty(), str(lacking).left(200))
	# clips that play once
	var ate: Dictionary = _walk([{"act": "BUY"}, {"act": "EAT", "dwell": 14.0}], {})[1]
	ok("EAT: a bite, a rest standing, and another bite", (ate["clips"] as Array).count("ual_consume") >= 2 and (ate["clips"] as Array).has("idle"), str(ate))
	var walked := did.any(func(d: Dictionary) -> bool: return (d["clips"] as Array).has("walk")) or (ate["clips"] as Array).has("walk")
	ok("nobody walks on the spot when a clip that plays once is over", not walked)
