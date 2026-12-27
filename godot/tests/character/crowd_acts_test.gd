extends SceneTree
## What a town crowd (KratorSimCrowd) plays and holds at a stop, headless:
##   python3 tools/harness.py lock --desc "the crowd's acts" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/crowd_acts_test.gd
## Until 2026-12-26 the crowd looked its acts up beside activities.json's rows and found none of them, so it always fell back
## on its own lists; and a clip that plays once went back to the walk its figure had come in on, on the spot.
##   - every act with a row plays the row's clip, as someone standing takes the row (crowd_activity_test.gd has each people's and
##     role's), and what it holds is in the figure's hands: a drink or a food in the hand the clip lifts, beside what the figure
##     carries of its own (a tool for both hands in its place), which it has back at the next stop without one;
##   - nobody standing idle takes a fighter's guard, a leader keeps their own idle, and a stop's own clip comes first;
##   - on the crowd's own rounds and driven by a sim, a clip that plays once goes back to a stand;
##   - a Skywatch trader has what they bought at the tavern in the hand they lift, and their own kit back when they leave.
## Negatives: the old lookup, the old hold and KCharFigure.play alone fail the same measures.
## Skipped where the character pieces are not (they are not in git).

const DIR := "res://data/characters"
const TOWN := preload("res://skywatch/sw_sim_layer.gd")

var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _initialize() -> void:
	if not FileAccess.file_exists(DIR + "/pieces/mpfb_male/anims.glb"):
		print("crowd_acts_test: skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
		print("crowd_acts_test: 0 passed, 0 failed")
		quit(0)
		return
	_run()


func _run() -> void:
	await process_frame
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = Vector3(0, 1.6, 4)
	var crowd := _crowd([[Vector3.ZERO, 5.0, ""]], false)
	_rows(crowd)
	var props: bool = ["goad", "lantern", "feedbag", "chai_glass"].all(_here)
	if props:
		_hands(crowd)
	else:
		print("crowd_acts_test: the hands and the trader skipped, this checkout has no props' pieces")
	_idle(crowd)
	crowd.free()
	_plays_once(cam.global_position)
	if props:
		_trader(cam.global_position)
	print("crowd_acts_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## one figure, its stops [where, how long, the clip played there]
func _crowd(stops: Array, by_sim: bool) -> KratorSimCrowd:
	var c := KratorSimCrowd.new()
	c.mode = "esper"
	c.external_sim_driven = by_sim
	c.spawn_specs = [{"id": "one", "people": "xanadu", "tier": "town", "body": "mpfb_male", "seed": 100, "exact_start": true,
		"schedules": {"day": stops.map(func(s: Array) -> Dictionary: return KratorSimCrowd._wp(s[0], s[1], "idle", false, null, s[2]))}}] as Array[Dictionary]
	root.add_child(c)
	c.set_process(false)
	c.flush_spawns()
	return c


func _file() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(DIR + "/activities.json"))


# ---- the rows are found
func _rows(crowd: KratorSimCrowd) -> void:
	var table := _file()
	var fig: KCharFigure = crowd.npcs[0]["fig"]
	var stands := KratorSimCrowd._standing_table(fig)
	var e := {"seed": 7, "people": "jimjam", "tier": "", "fig": fig, "lock_hold": true}
	var off := []
	for act: String in table["activities"]:
		var row: Dictionary = KChar.activity(stands, act, {"seed": 7 * 13, "people": "jimjam", "role": "", "trade": "", "furniture": ""})
		var got := crowd._pick_idle_clip(e, {"act": act.to_lower()})
		# (a clip this bake has not got is left to the crowd's own gestures: it would be walked on the spot)
		if act != "IDLE" and got != row["clip"] and (fig.player.has_animation(row["clip"]) or not KratorSimCrowd.IDLE_GESTURE_CLIPS.has(got)):
			off.append(act)
	ok(table["activities"].size() > 200 and off.is_empty(), "each of the %d acts of activities.json plays its row's clip%s" % [table["activities"].size(), "" if off.is_empty() else ", NOT " + str(off)])
	ok(not table["activities"].keys().any(func(k: String) -> bool: return table.has(k)), "looked up beside the rows, as before, none of them is found")
	ok(crowd._pick_idle_clip(e, {"act": "fire"}) in KratorSimCrowd.FIRE_WARM_CLIPS, "an act without a row still draws from the crowd's list")


# ---- what the row holds
func _hands(crowd: KratorSimCrowd) -> void:
	var fig: KCharFigure = crowd.npcs[0]["fig"]
	var table := _file()
	var own := {"R": "goad", "L": "lantern"}
	var n := 0
	var wrong := []
	var before := 0
	for act: String in ["DRINK", "EAT", "TEA"]:
		for people: String in table["activities"][act].get("by_people", {}):
			for sd in 6:
				fig.hold(own)
				var e := {"seed": sd, "people": people, "tier": "", "fig": fig}
				var clip := crowd._pick_idle_clip(e, {"act": act})
				var row: Dictionary = KChar.activity(table, act, {"seed": sd * 13, "people": people, "role": "", "trade": "", "furniture": ""})["prop"]
				var face: Dictionary = fig.clip_data.get(clip, {}).get("face", {})
				# (a prop whose model is not here is left out, and the waterskin: it hangs from its sling, sip_contact_test.gd)
				if not face.get("at", "") in ["sip", "mouth"] or not row.values().all(_here) or row.values().has("qirba_waterskin"):
					continue
				n += 1
				var other := "L" if face["hand"] == "R" else "R"
				if fig._edible_kind(fig.held[face["hand"]]) == "" or (row.size() == 1 and fig.held[other] != own[other]):
					wrong.append("%s %s %s %s" % [act, people, clip, fig.held])
				KratorSimCrowd._equip_valid_hold(fig, row)
				before += int(fig._edible_kind(fig.held[face["hand"]]) == "")
	ok(n > 20 and wrong.is_empty(), "%d stops to eat or drink, the food or the drink in the hand lifted and the other hand's own thing kept%s" % [n, "" if wrong.is_empty() else ", NOT:\n        " + "\n        ".join(wrong)])
	ok(before > 0, "held as the row says, %d of them are not" % before)
	fig.hold(own)
	var e := {"seed": 4, "people": "historians", "tier": "", "fig": fig}
	crowd._pick_idle_clip(e, {"act": "drink", "role": "nobody"})
	var at := fig.held.duplicate()
	ok(at["R"] == "goad" and fig._edible_kind(at["L"]) == "drink", "a stop to drink puts the drink in the left hand, and the right keeps its own: %s" % at)
	crowd._pick_idle_clip(e, {"act": "idle"})
	ok(fig.held["R"] == "goad" and fig.held["L"] == "lantern", "at the next stop both hands have their own again: %s" % fig.held)
	KratorSimCrowd._equip_valid_hold(fig, {"L": at["L"]})
	ok(fig.held["R"] == null, "held as before, the right hand's own is gone")
	fig.hold(own)
	e = {"seed": 4, "people": "historians", "tier": "", "fig": fig, "lock_hold": true}
	crowd._pick_idle_clip(e, {"act": "drink"})
	ok(fig.held["R"] == "goad" and fig.held["L"] == "lantern", "a load in the hands stays there")
	e.erase("lock_hold")
	crowd._sync_act_prop(e, {"R": "lantern", "both": true})
	at = fig.held.duplicate()
	crowd._sync_act_prop(e, null)
	ok(at["R"] == "lantern" and at["L"] == null and at["both"] and fig.held["R"] == "goad" and fig.held["L"] == "lantern" and not fig.held["both"], "a tool for both hands has them to itself while it is used: %s" % at)


func _here(id: Variant) -> bool:
	return id is String and FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, id])


# ---- standing about
func _idle(crowd: KratorSimCrowd) -> void:
	var seen := {}
	for sd in 400:
		seen[crowd._pick_idle_clip({"seed": sd, "people": "xanadu", "tier": "town", "fig": crowd.npcs[0]["fig"]}, {"act": "idle"})] = true
	var fight := seen.keys().filter(func(c: String) -> bool: return KratorSimCrowd.FIGHT_IDLES.has(c))
	ok(seen.size() == 11 and fight.is_empty(), "400 people standing idle: %d ways to stand, no fighter's guard among them%s" % [seen.size(), "" if fight.is_empty() else ", NOT " + str(fight)])
	ok(KratorSimCrowd.FIGHT_IDLES.all(func(c: String) -> bool: return _file()["activities"]["IDLE"]["clips"].has(c)), "the file's own row has all four of those")
	var led := 0
	var not_own := []
	for people: String in KratorSimCrowd._peoples_by_id:
		var outs: Variant = KratorSimCrowd._peoples_by_id[people].get("outfits")
		for tier: String in (outs.get("male", {}) if outs is Dictionary and outs.get("male", {}) is Dictionary else {}):
			var e := {"seed": 3, "people": people, "tier": tier, "body": "mpfb_male"}
			var sig := KratorSimCrowd.signature_clip(e)
			if sig != "":
				led += 1
				if crowd._pick_idle_clip(e, {"act": "idle"}) != sig:
					not_own.append(tier)
	ok(led > 0 and not_own.is_empty(), "%d leaders stand in their own way%s" % [led, "" if not_own.is_empty() else ", NOT " + str(not_own)])
	ok(crowd._pick_idle_clip({"seed": 3}, {"act": "market", "clip": "sit"}) == "sit", "a stop's own clip comes before its act's")


# ---- a clip that plays once, for one who has walked up to where they stand
func _plays_once(eye: Vector3) -> void:
	for by_sim: bool in [false, true]:
		for clip: String in ["take", "ual_pickup_table", "ual_consume", "drink", "idle_3"]:
			var c := _crowd([[Vector3(-0.6, 0, 0), 0.0, ""], [Vector3(0.6, 0, 0), 60.0, clip]], by_sim)
			var e: Dictionary = c.npcs[0]
			var fig: KCharFigure = e["fig"]
			var seen := []
			for k in 260:                                        # a second's walk, then the ten seconds the longest takes
				if by_sim:
					e["moving"] = k < 20
					e["world_pos"] = Vector3(minf(-0.6 + k * 0.06, 0.6), 0, 0)
					e["idle_clip"] = clip
					c.step_external_pool(0.05, eye, {0: 0})
				else:
					c.step_crowd(0.05, 12.0, 1.0, eye)
				if seen.is_empty() or seen[-1] != fig._clip:
					seen.append(fig._clip)
			var want := ["walk", clip] if clip == "idle_3" else ["walk", clip, "idle"]
			ok(seen == want, "%s: %s" % ["driven by a sim" if by_sim else "on its own rounds", ", then ".join(seen)])
			c.free()
	var fig := _figure(root)
	for clip: String in ["walk", "take"]:
		fig.play(clip)
		for k in 60:
			fig.step_crowd_lod(0.05)
	ok(fig._clip == "walk", "played by the figure alone, a walk and then a take end in the %s again" % fig._clip)
	fig.free()


# ---- a caravan's trader at a tavern
func _trader(eye: Vector3) -> void:
	var town: Node3D = TOWN.new()
	var ground := Node3D.new()
	root.add_child(ground)
	var kit := {"R": "goad", "L": "feedbag"}
	var ce: Dictionary = town._make_caravaneer_actor_entry(ground, "Trader", 9400, "jimjam", "", "Teamster", "mpfb_male", kit, {})
	var fig := _figure(ce["actor"])
	fig.hold(kit)
	ce["fig"] = fig
	var v := {"task": "tavern", "moving": true, "acted": false, "bought": "", "has_look": false}
	var step := func(secs: float) -> void:
		for k in int(secs / 0.05):
			town._step_caravaneer_actor(ce, Vector3.ZERO, 0.0, v["moving"], TOWN._visitor_clip(v), eye, 0.05, "walk", TOWN._visitor_table_prop(v))
	step.call(1.0)
	v.merge({"moving": false, "acted": true, "bought": "spiced_chai"}, true)
	step.call(1.0)
	ok(fig._clip == "drink" and fig.held["L"] == "chai_glass" and fig.held["R"] == "goad", "a trader who bought chai drinks it, the feed bag out of the hand: %s, %s" % [fig._clip, fig.held])
	step.call(10.0)
	ok(fig._clip == "idle" and fig.held["L"] == "chai_glass", "and stands there with the glass after the sip (%s)" % fig._clip)
	v["moving"] = true
	step.call(0.5)
	ok(fig._clip == "walk" and fig.held["L"] == "feedbag" and fig.held["R"] == "goad", "gone from the tavern, they have their own kit again: %s" % fig.held)
	v.merge({"moving": false, "bought": ""}, true)
	step.call(0.5)
	ok(fig._clip == "idle_5" and fig.held["L"] == "feedbag", "where the tavern had nothing to sell they stand with their own kit (%s)" % fig._clip)
	ground.free()
	town.free()


func _figure(on: Node) -> KCharFigure:
	var fig := KCharFigure.new()
	fig.load_body(DIR, "mpfb_male")
	on.add_child(fig)
	fig.set_process(false)
	fig.apply({"sex": "male", "morph": {}})
	return fig
