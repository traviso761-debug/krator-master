extends SceneTree
## A crowd person whose waypoint or spec names an activity of data/characters/activities.json, and no clip, plays that activity's
## clips with its props (krator/sim_crowd.gd, _pick_idle_clip), and so does one whose sim says what they are doing ("doing"), headless:
##   <godot> --headless --path godot --script res://tests/character/crowd_activity_test.gd
## The first part asks the crowd for clips and needs only the tracked tables. The second walks real figures round their waypoints,
## and places them as a sim does, and reads what they play and hold; it is skipped in a checkout with no character pieces. The towns
## with a sim of their own are gone round in tests/character/town_doings_test.gd, and the whole table on open ground in crowd_table_test.gd.

const Crowd := preload("res://krator/sim_crowd.gd")
const KCharGround := preload("res://krator/character/kchar_ground.gd")
const DIR := "res://data/characters/"
const SEEDS := 40
## the sims whose people's activities the crowd is told, and the peoples it dresses there
const TOWNS := {"battered_port/bp_sim_layer.gd": ["battered_isle", "yonni"], "loj_twenny/lt_sim_layer.gd": ["tungang"], "esper/es_sim_layer.gd": ["dasri", "izani"],
	"erewhon/er_sim_layer.gd": ["xanadu"], "isles/is_sim_layer.gd": ["islanders"]}
## loops in which the feet pass each other and which are no walk: two dances, and boxing at a shadow
const STEPS := ["cham_shatter_leap", "cham_eruption_whirl", "shadow_box"]

var fails := 0
var passes := 0
var crowd: Node3D = null
var acts := {}
var scenes := {}                            # clip -> the pieces clips.json keyed it at
var known := {}                             # clip -> its record in the body's clip list
var stood := {}                             # clip -> somebody who was given it where they stand
var trod := {}                              # clip -> whether it is a walk (_treads)
var body: Node3D = null                     # the figure that clips are measured on (_moments)


## a body's clips, and no hands to hold anything
class Clips:
	var player: AnimationPlayer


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
	_towns()
	_bodies()
	crowd.free()
	if Crowd.has_character_pieces():
		await _figures()
		await _told_by_a_sim()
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
		stood[c] = [wp, spec]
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
	for trade: String in ["farmhands and ploughmen", "smiths and craftsmen", "lighthouse keepers", "miners"]:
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
	ok("the activity a spec names counts at a waypoint that names nothing", _all_in(_got(_at(""), {"role_act": "EAT"}), _listed("EAT")))
	ok("a waypoint's own word comes before it", _all_in(_got(_at("fire"), {"role_act": "EAT"}), Crowd.FIRE_WARM_CLIPS) and _all_in(_got(_at("idle"), {"role_act": "EAT"}), _listed("IDLE")))
	ok("a waypoint that names nothing, of a spec that does not either: they stand idle", _all_in(_got(_at("")), _listed("IDLE")))
	ok("a clip the waypoint names comes before any activity", _got(_at("WORK", {"clip": "sweep"})).keys() == ["sweep"])
	# work that is all walks, for one who stands at it
	var docker := _got(_at("WORK", {"trade": "dockers and stevedores"}))
	ok("a docker, whose own clip is a walk with a load, works as the others do", _listed("WORK", "by_trade", "dockers and stevedores") == ["walk_carry"]
		and _all_in(docker, ["ual_repair", "craft_bench"]), str(docker))
	var loaded := _got(_at("RELAX"), {"carry_hand": "L"})
	ok("one with a load in the hand relaxes too, and does not stretch with it", _all_in(loaded, ["ual_arms_folded", "idle_6", "sit_floor_doze"]) and loaded.size() > 1
		and _got(_at("RELAX")).has("stretch"), str(loaded))
	var patrol := _got(_at("PATROL"), {"people": "xanadu"})
	ok("a patrol, with nothing but walks to do, stands", _all_in(patrol, _listed("IDLE")), str(patrol))
	# the clock runs on between one dwell and the next: the person keeps to their clip as long as they stay, and may do another at another stop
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
	for act: String in ["idle", "market"]:
		var many := 0
		for s in SEEDS:
			var did := {}
			for stop in 4:
				did.merge(_got(_at(act), {"seed": s, "wp_idx": stop}, 1))
			many += 1 if did.size() > 1 else 0
		ok("%s: most do not do one thing at all their stops" % act, many > SEEDS * 0.9, "%d of %d do more" % [many, SEEDS])


## every activity of the table, with each of its overrides, for someone on open ground: nobody sits, lies or runs on nothing
func _places() -> void:
	print("--- clips that need a piece the person is not at")
	var asked := 0
	var still := 0                           # those that are not all walks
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
			var lists: Array = KChar.activity_layers(Crowd._activities_table, act, spec.merged({"role": spec["tier"]}))["layers"]
			if lists.any(func(l: Dictionary) -> bool: return (l.get("clips", []) as Array).any(func(c: String) -> bool: return Crowd._clip_need(c) < 3)):
				still += 1
				own += 1 if got.keys().any(func(c: String) -> bool: return not _listed("IDLE").has(c)) else 0
			for c: String in got:
				var speed: Variant = (known.get(c, {}) as Dictionary).get("root_speed")
				var on_it: bool = (scenes.get(c, []) as Array).any(func(s: Dictionary) -> bool: return s["at"][1] >= 0.0 and absf(s["at"][2]) < 0.3)
				if on_it or (speed is Array and absf(speed[2]) >= 0.5) or c in ["dozing", "lean_rail", "sprint"]:
					bad["%s %s" % [act, way]] = c
		for piece: String in e.get("by_furniture", {}):
			_got(_at(act, {"furniture": piece}), {"people": "nobody"}, 12)
	ok("no seat, bed or room to run is missing under anyone (%d activities and overrides)" % asked, bad.is_empty(), str(bad).left(300))
	ok("most that are not all walks have a clip of their own to play there", own > still * 0.85, "%d of %d" % [own, still])
	# those whose clips are a chair's: on the ground where there is none, on the seat where there is one
	for a: Array in [["LODGE", ["sit_crosslegged", "sit_floor"], ["ual_sit"]], ["DEBATE", ["ual_talk", "sit_floor_talk", "argue", "sit_floor"], ["ual_talk", "sit_answer", "argue", "ual_sit"]],
			["STUDY", ["sit_floor_read", "sit_floor"], ["read", "ual_sit"]], ["TEA", ["sit_floor_drink"], ["sit_drink"]], ["RULE", ["sit_floor", "sit_floor_talk"], ["sit", "sit_answer"]],
			["BOARD_FERRY", ["idle", "sit_floor"], ["idle", "sit"]]]:
		var down := _got(_at(a[0]), {"people": "nobody"})
		var up := _got(_at(a[0], {"furniture": "bench"}), {"people": "nobody"})
		ok("%s: on the ground, and on a bench on the bench" % a[0], down.size() == a[1].size() and _all_in(down, a[1]) and up.size() == a[2].size() and _all_in(up, a[2]), "%s, %s" % [down, up])
	var hands: Array = Crowd._clip_places["sit_drink"]["hands"]
	ok("one with a load in the hand does not drink with it, on the ground either", hands.size() == 1 and _all_in(_got(_at("TEA"), {"people": "nobody", "carry_hand": hands[0]}), _listed("IDLE")), str(hands))


## a word the table has is the table's, in either case; the crowd has pools of its own for those it has not got
func _words() -> void:
	print("--- idle, market, sleep, and the crowd's own words")
	for word: Array in [["idle", "IDLE", 15], ["market", "BUY", 4], ["sleep", "SLEEP", 2]]:      # (the last: how many different clips it lists)
		for as_said: String in [word[0], String(word[0]).to_upper()]:
			var got := _got(_at(as_said))
			ok("%s is the table's" % as_said, _all_in(got, _listed(word[1])) and got.size() >= mini(word[2], 7), str(got))
	var idlers := _got(_at("idle"), {}, 10 * SEEDS)
	var stances := ["idle_5", "idle_8", "idle_10", "idle_13", "idle_14"]
	ok("they have all of its idles but a fighter's stances (a brawler's, a crouch, a squat, a guard, a sparrer's turns)",
			_listed("IDLE").all(func(c: String) -> bool: return idlers.has(c) != stances.has(c)) and stances.all(_listed("IDLE").has), str(idlers))
	var named := [_got(_at("CONTEMPLATE")), _got(_at("MOURN"))]
	ok("an activity that names one of those has it: idle_5 in thought, idle_13 in mourning", named[0].has("idle_5") and named[1].has("idle_13"), str(named))
	for word: String in Crowd.ACT_POOLS:
		ok("%s, which it has not got, keeps its gestures" % word, not acts.has(word.to_upper()) and _all_in(_got(_at(word)), Crowd.ACT_POOLS[word]))
	ok("a word nobody knows: they stand idle", _all_in(_got(_at("no such word")), _listed("IDLE")))


## the towns' tables of what the crowd is to have their people do: nothing in them is a word the crowd does not know, or without a clip
func _towns() -> void:
	print("--- the towns' tables")
	for town: String in TOWNS:
		var table: Dictionary = (load("res://" + town) as GDScript).get_script_constant_map().get("DOING", {})
		var bad := {}
		for word: String in table:
			var d: Dictionary = table[word]
			var act: String = d["act"]
			if Crowd.ACT_POOLS.has(act):
				continue
			if not acts.has(act) or (d.has("trade") and not (acts[act]["by_trade"] as Dictionary).has(d["trade"])):
				bad[word] = d
				continue
			var e: Dictionary = acts[act] if not acts[act].has("alias") else acts[acts[act]["alias"]]
			var its_own: Array = (e["clips"] as Array).duplicate()
			for layer: String in ["by_trade", "by_people", "by_furniture"]:
				for o: Dictionary in (e.get(layer, {}) as Dictionary).values():
					its_own += o.get("clips", [])
			its_own += its_own.map(KCharGround.of_chair)
			for people: String in TOWNS[town]:
				var got := _got(d, {"people": people}, 12)
				if not _all_in(got, its_own):
					bad["%s, %s" % [word, people]] = got
		ok("%s: %d acts and pieces of work, each with a clip of its own" % [town.get_base_dir(), table.size()], table.size() > 5 and bad.is_empty(), str(bad))
	var t := {"SOCIALIZE": {"act": "SOCIALIZE"}, "guard": {"act": "GUARD"}, "et_x": {"act": "FARM"}, "field": {"act": "GATHER"}}
	var said := []
	for c: Array in [["SOCIALIZE", "guard"], ["WORK", "guard"], ["WORK", "hand"], ["SLEEP", "hand"]]:
		said.append((crowd.call("doing_of", {"act": c[0], "role": c[1]}, {"key": "et_x", "kind": "field"}, t) as Dictionary).get("act", ""))
	said.append((crowd.call("doing_of", {"act": "WORK", "role": "hand"}, {"key": "", "kind": "field"}, t) as Dictionary).get("act", ""))
	ok("at work the role comes first, then the place's key, then its kind", said == ["SOCIALIZE", "GUARD", "FARM", "", "GATHER"], str(said))


## who has which body when more people are about than there are bodies, or fewer
func _bodies() -> void:
	print("--- people keep their bodies")
	var first: Variant = crowd.call("keep_bodies", {}, [[1.0, "a"], [2.0, "b"], [3.0, "c"], [4.0, "d"]], [0, 1, 2])
	ok("the nearest have the bodies there are", first == {0: "a", 1: "b", 2: "c"}, str(first))
	var then: Variant = crowd.call("keep_bodies", first, [[0.5, "d"], [1.0, "c"], [1.5, "a"], [2.0, "b"]], [0, 1, 2])
	ok("one who comes nearer has the body of the one who leaves, and the others keep theirs", then == {0: "a", 1: "d", 2: "c"}, str(then))
	var left: Variant = crowd.call("keep_bodies", then, [[1.0, "c"], [9.0, "e"]], [0, 1, 2])
	ok("a body is free when its person has gone", left == {0: "e", 2: "c"}, str(left))
	var some: Variant = crowd.call("keep_bodies", {0: "a", 5: "x"}, [[1.0, "y"], [2.0, "x"]], [5, 6])
	ok("only the bodies asked for are given out", some == {5: "x", 6: "y"}, str(some))


# ---- real figures -------------------------------------------------------------------------------------------------

func _props_here(want: Dictionary) -> Dictionary:
	var out := {}
	for side: String in ["R", "L"]:
		if want.get(side) != null and FileAccess.file_exists(DIR + "pieces/props/%s.glb" % want[side]):
			out[side] = want[side]
	return out


## where some of a body's bones are at 32 moments of a clip: [[a place for each bone] for each moment], none of a clip it lacks
func _moments(clip: String, bones: Array) -> Array:
	if body == null:
		body = _sims_crowd({})
	var fig: Node3D = body.get("npcs")[0]["fig"]
	var player: AnimationPlayer = fig.get("player")
	var sk: Skeleton3D = fig.get("skeleton")
	var out := []
	if player.has_animation(clip):
		player.play(clip, 0.0)
		for k in 32:
			player.seek(player.current_animation_length * k / 32.0, true)
			out.append(bones.map(func(b: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(b)).origin))
	return out


## whether a clip is a walk: a loop in which both feet swing far, past each other and back
func _treads(clip: String) -> bool:
	if not trod.has(clip):
		var lo := [INF, INF]
		var hi := [-INF, -INF]
		var ahead := []                             # which foot leads, each time it is plain
		for at: Array in _moments(clip, ["LeftFoot", "RightFoot"]):
			for i in 2:
				lo[i] = minf(lo[i], at[i].z)
				hi[i] = maxf(hi[i], at[i].z)
			if absf(at[0].z - at[1].z) > 0.05 and (ahead.is_empty() or ahead[-1] != (at[0].z > at[1].z)):
				ahead.append(at[0].z > at[1].z)
		trod[clip] = (known.get(clip, {}) as Dictionary).get("loop", false) and not STEPS.has(clip) and ahead.size() > 1 and minf(hi[0] - lo[0], hi[1] - lo[1]) > 0.4
	return trod[clip]


## whether somebody on their feet throws the left hand, the one for loads, high over its shoulder in a clip
func _lifts(clip: String) -> bool:
	return _moments(clip, ["LeftHand", "LeftArm"]).any(func(at: Array) -> bool: return at[1].y > 1.0 and at[0].y - at[1].y > 0.3)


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
	var clips := Clips.new()
	clips.player = player
	var lacking := {}
	for act: String in A:
		for s in 12:
			var got: String = one.call("_pick_idle_clip", {"seed": s, "people": "nobody", "fig": clips}, _at(act))
			if not player.has_animation(got):
				lacking[act] = got
	# what follows a clip that plays once (after one step: the first is a jump in time, at which everyone picks a clip afresh)
	var after := {}
	one.call("step_crowd", 1.0 / 30.0, 12.0, 1.0, cam.global_position)
	for last: Array in [["ual_talk", ""], ["hammer_anvil", "WORK"]]:
		for now: Array in [last, ["nod", ""]]:
			(one.get("npcs")[0] as Dictionary).merge({"dwell": 99.0, "idle_clip": now[0], "activity": now[1]}, true)
			for k in 30 * 8:
				one.call("step_crowd", 1.0 / 30.0, 12.0, 1.0, cam.global_position)
		after[last[0]] = fig.get("_clip")
	ok("after a nod: the gesture before it, as ever, but not work they have left", after == {"ual_talk": "ual_talk", "hammer_anvil": "idle"}, str(after))
	one.free()
	for act: String in ["TEST_LOST_PROP", "TEST_EMPTY_HANDS", "TEST_LOST_CLIP"]:
		A.erase(act)
	ok("nobody is given a clip their body lacks", lacking.is_empty(), str(lacking).left(200))
	ok("a walk is known by its feet", ["walk", "walk_sack", "walk_carry", "ual_carry", "push", "spear_walk"].all(_treads) and not ["idle", "dig", "sweep", "ual_arms_folded", "hammer_anvil"].any(_treads), str(trod))
	var treads := stood.keys().filter(_treads)
	ok("nobody who stands is given a walk (of %d clips)" % stood.size(), treads.is_empty(), str(treads.map(func(c: String) -> Array: return [c, stood[c]])).left(400))
	var lifts := stood.keys().filter(func(c: String) -> bool: return _lifts(c) and not ((Crowd._clip_places.get(c, {}) as Dictionary).get("hands", []) as Array).has("L"))
	ok("every clip that throws the hand for loads over the head is known for it", lifts.is_empty() and ((load("res://krator/sim_crowd.gd") as GDScript).get_script_constant_map().get("ARMS_UP", []) as Array).all(_lifts) and not ["ual_talk", "pick_up", "nod"].any(_lifts), str(lifts))
	body.free()
	# clips that play once
	var ate: Dictionary = _walk([{"act": "BUY"}, {"act": "EAT", "dwell": 14.0}], {})[1]
	ok("EAT: a bite, a rest standing, and another bite", (ate["clips"] as Array).count("ual_consume") >= 2 and (ate["clips"] as Array).has("idle"), str(ate))
	var walked := did.any(func(d: Dictionary) -> bool: return (d["clips"] as Array).has("walk")) or (ate["clips"] as Array).has("walk")
	ok("nobody walks on the spot when a clip that plays once is over", not walked)


## a crowd that a sim drives, of so many people whose own hold is `hold`
func _sims_crowd(hold: Dictionary, n: int = 1) -> Node3D:
	var c: Node3D = Crowd.new()
	c.set("external_sim_driven", true)
	var specs: Array[Dictionary] = []
	for i in n:
		specs.append({"id": "SOMEONE_%d" % i, "people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "body": "mpfb_male", "seed": 100 + 37 * i,
			"hold": hold, "schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]}})
	c.set("spawn_specs", specs)
	root.add_child(c)
	c.call("flush_spawns")
	return c


## the sim says this of its person for so many seconds, and has them get on if they are `moving`; returns the clips they played, in turn
func _say(c: Node3D, seconds: float, said: Dictionary) -> Array:
	var e: Dictionary = c.get("npcs")[0]
	e.merge({"exact_y": true, "moving": false, "idle_clip": "idle", "doing": {}, "goes_with": true}, true)      # (put along: nobody has them set off foot by foot)
	if not e.has("placed"):
		e["placed"] = true
		e["world_pos"] = Vector3(0.0, 0.0, 1.0)
	e.merge(said, true)
	var clips := []
	for k in int(seconds * 30.0):
		if bool(e["moving"]):
			e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, 1.2 / 30.0)
		c.call("step_external_pool", 1.0 / 30.0, root.get_camera_3d().global_position, {0: "someone"})
		if clips.is_empty() or clips[-1] != e["fig"].get("_clip"):
			clips.append(e["fig"].get("_clip"))
	return clips


func _told_by_a_sim() -> void:
	print("--- a sim says what they are doing")
	var own := _props_here({"L": "book"})
	var cup := _props_here({"L": "cup"})
	if own.is_empty() or cup.is_empty() or [{"R": "hammer"}, {"L": "basket"}, {"R": "spear"}, {"R": "hoe"}].any(func(p: Dictionary) -> bool: return _props_here(p).is_empty()):
		print("SKIP  the book, the cup, the hammer, the basket, the spear or the hoe is not in this checkout")
		return
	var c := _sims_crowd(own)
	var e: Dictionary = c.get("npcs")[0]
	var smith := {"doing": {"act": "WORK", "trade": "smiths and craftsmen"}}
	var drinks := {"doing": {"act": "DRINK"}}
	var did := _say(c, 1.0, {})
	ok("nothing: they stand, their own book in the hand", did == ["idle"] and _hands(e) == own, str([did, _hands(e)]))
	did = _say(c, 2.0, smith)
	ok("a smith at work: hammering, a hammer in the hand", did == ["hammer_anvil"] and _hands(e) == {"R": "hammer"}, str([did, _hands(e)]))
	did = _say(c, 1.0, {"doing": {"act": "CRAFT", "trade": "smiths and craftsmen", "furniture": "bellows"}})
	ok("at the bellows: the furniture's clip, with empty hands", did == ["forge_pump_bellows"] and _hands(e) == {}, str([did, _hands(e)]))
	did = _say(c, 1.0, {"moving": true})
	ok("on the way: they walk, the book back in the hand", did == ["walk"] and _hands(e) == own, str([did, _hands(e)]))
	did = _say(c, 14.0, drinks)
	ok("a drink after the walk: a sip, a rest standing and another sip", did.count("drink") >= 2 and did.has("idle") and did.size() == did.count("drink") + did.count("idle") and _hands(e) == cup,
		str([did, _hands(e)]))
	did = _say(c, 1.0, drinks.merged({"idle_clip": "sit_crosslegged"}))
	ok("a clip the sim names itself comes first", did == ["sit_crosslegged"], str(did))
	# what the sim names itself and plays once
	_say(c, 1.0, {"moving": true})
	did = _say(c, 6.0, {"idle_clip": "nod"})
	ok("a nod after a walk: they stand when it is over, and do not walk on the spot", did == ["nod", "idle"], str(did))
	e["seat"] = {"id": "a bench"}              # (one of the town's: KratorSimCrowd.seat_person. Whoever gets up from any other for it stands then: setting_off_test.gd)
	_say(c, 1.0, {"idle_clip": "ual_sit_talk"})
	did = _say(c, 6.0, {"idle_clip": "nod"})
	ok("a nod in a seat: they are sitting still when it is over", did == ["nod", "ual_sit_talk"], str(did))
	e.erase("seat")
	# a load in the hand
	c.set("carry_props", true)
	_say(c, 0.5, smith)
	did = _say(c, 0.5, smith.merged({"carry": "basket"}))
	ok("a load taken up at work: in one hand, the hammer in the other", did == ["hammer_anvil"] and _hands(e) == {"R": "hammer", "L": "basket"}, str([did, _hands(e)]))
	did = _say(c, 0.5, drinks.merged({"carry": "basket"}))
	ok("nobody drinks out of their basket: they stand", not did.has("drink") and _all_in({did[-1]: 1}, _listed("IDLE")) and _hands(e) == {"L": "basket"}, str([did, _hands(e)]))
	did = _say(c, 0.5, {"doing": {"act": "WORK", "trade": "miners"}, "carry": "basket"})
	ok("nor swings it with a pickaxe", not did.has("dig") and _hands(e).get("L") == "basket", str([did, _hands(e)]))
	did = _say(c, 0.5, {"moving": true, "carry": "basket"})
	ok("on the way with it: the basket alone, their book not beside it", did[-1] == "walk" and _hands(e) == {"L": "basket"}, str([did, _hands(e)]))
	did = _say(c, 0.5, smith.merged({"carry": ""}))
	ok("the load put down: hammering, with the hammer", did[-1] == "hammer_anvil" and _hands(e) == {"R": "hammer"}, str([did, _hands(e)]))
	_say(c, 0.5, {})
	ok("the work done: the book, not the hammer", _hands(e) == own, str(_hands(e)))
	_say(c, 0.5, {"carry": "a load that is not in the checkout"})
	did = [_hands(e)]
	_say(c, 0.5, {"carry": ""})
	ok("a load that is not in the checkout: the book, and after it too", did == [own] and _hands(e) == own, str([did, _hands(e)]))
	# a fight puts its own weapon in their hands, and lets them go with no clip
	_say(c, 0.5, smith)
	e["fight"] = true
	e["fig"].call("hold", {"R": "spear"})
	_say(c, 0.5, smith)
	ok("in a fight the hands are the fight's", _hands(e) == {"R": "spear"}, str(_hands(e)))
	e.merge({"fight": false, "playing_clip": ""}, true)
	did = _say(c, 0.5, smith)
	ok("the fight over: hammering again, with the hammer", did == ["hammer_anvil"] and _hands(e) == {"R": "hammer"}, str([did, _hands(e)]))
	_say(c, 0.5, {})
	ok("and then the book", _hands(e) == own, str(_hands(e)))
	# a crew that is given its bodies at one moment
	var crew := _sims_crowd(own, 4)
	var written := []                         # (they share one library, and a write to any clip of it has each player take them all up anew)
	var note := func(clip: StringName) -> void: written.append(clip)
	var clips: AnimationLibrary = crew.get("npcs")[0]["fig"].player.get_animation_library("")
	clips.animation_changed.connect(note)
	for w: Dictionary in crew.get("npcs"):
		w.merge({"world_pos": Vector3(0.0, 0.0, 1.0), "exact_y": true, "moving": false, "idle_clip": "idle", "goes_with": true}, true)
		w.merge(smith, true)
	for k in 10:
		crew.call("step_external_pool", 1.0 / 30.0, root.get_camera_3d().global_position, {0: "a", 1: "b", 2: "c", 3: "d"})
	var at: Array = (crew.get("npcs") as Array).map(func(w: Dictionary) -> float: return w["fig"].player.current_animation_position / w["fig"].player.current_animation_length)
	at.sort()
	ok("four who start at one moment do not hammer in step", [at[1] - at[0], at[2] - at[1], at[3] - at[2], at[0] + 1.0 - at[3]].min() > 0.08, str(at))
	for said: Dictionary in [{"moving": true, "doing": {}}, smith.merged({"moving": false})]:
		for w: Dictionary in crew.get("npcs"):
			w.merge(said, true)
			if bool(w["moving"]):
				w["world_pos"] = (w["world_pos"] as Vector3) + Vector3(0.0, 0.0, 1.2 / 30.0)
		crew.call("step_external_pool", 1.0 / 30.0, root.get_camera_3d().global_position, {0: "a", 1: "b", 2: "c", 3: "d"})
	at = (crew.get("npcs") as Array).map(func(w: Dictionary) -> float: return w["fig"].player.current_animation_position)
	ok("four who have just walked up start at the first of their work", at.max() < 0.45, str(at))
	clips.animation_changed.disconnect(note)      # (the library outlives this script)
	ok("and none of this was a write to the clips they share", written.is_empty(), str(written))
	crew.free()
	# the props of all they may be told, read before they are wanted
	var hoe := DIR + "pieces/props/hoe.glb"
	var before: bool = KCharFigure._prop_cache.has(hoe)
	c.set("will_do", [{"act": "FARM", "trade": "farmhands and ploughmen"}, {"act": "observe"}, {"act": "SOCIALIZE"}])
	for k in 4:
		await process_frame
	ok("the props of what they will do are read beforehand", not before and KCharFigure._prop_cache.has(hoe))
	c.free()
