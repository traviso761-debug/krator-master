extends SceneTree
## What the shared crowd (KratorSimCrowd on its own schedules) has people do at a waypoint that names an activity, headless:
##   python3 tools/harness.py lock --desc "the crowd's activities" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/crowd_activity_test.gd
## Until 2026-12-26 _pick_idle_clip looked for the act beside data/activities.json's "activities" and not in it, so no act was
## ever found and every stop played a stock idle. Here: every act of the table, for every people and role it has a row for,
## plays a clip that row names; a stop with nothing named keeps the crowd's gestures; a clip the bake has not got is left
## alone; an activity's prop goes into the hand and comes out again, the figure's own hold with it; and someone who hands a
## thing over does not walk on the spot afterwards. The last two want the props' and the characters' pieces, which are not in
## git (godot/tools/link_pieces.py): a checkout without them skips those and says so.

const DIR := "res://data/characters"
const CUP := "Sip_IslanderCoconutKavaCup"
const JUG := "Sip_PirateStonewareGrogJug"
const TOAST := "islander_kava_cup_clap_toast"
const LAYERS := ["by_furniture", "by_trade", "by_role", "by_people"]

var passes := 0
var fails := 0
var A := {}
var stubs: Array[Stub] = []


## a figure as the picker sees one: the clips its bake has and what is in its hands
class Stub:
	extends RefCounted
	var player := AnimationPlayer.new()
	var held := {"R": null, "L": null, "both": false}

	func hold(want: Dictionary) -> void:
		held = {"R": want.get("R"), "L": want.get("L"), "both": bool(want.get("both", false))}


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	KratorSimCrowd._ensure_peoples()
	A = KratorSimCrowd._activities_table["activities"]
	var baked := {}
	for m in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/mpfb_male/skeleton.json"))["clips"]:
		baked[String(m["name"])] = true
	_named(baked)
	_unnamed(baked)
	_hands(baked)
	_drawn()
	for f in stubs:
		f.player.free()
	print("crowd_activity_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _stub(clips: Dictionary) -> Stub:
	var f := Stub.new()
	var lib := AnimationLibrary.new()
	for c: String in clips:
		lib.add_animation(c, Animation.new())
	f.player.add_animation_library("", lib)
	stubs.append(f)
	return f


func _entry(fig: Stub, people: String, tier: String = "", seed_i: int = 7) -> Dictionary:
	return {"seed": seed_i, "people": people, "tier": tier, "role_act": "idle", "fig": fig}


## the clips the table names for an act, read here without KChar.activity: the first of the figure's own rows that has any
func _row(act: String, own: Dictionary) -> Array:
	var rec: Dictionary = A[act]
	while rec.has("alias"):
		rec = A[rec["alias"]]
	for k: String in LAYERS:
		var o: Variant = (rec.get(k, {}) as Dictionary).get(own.get(k, ""))
		if o is String:
			return [o]
		if o is Dictionary and (o as Dictionary).has("clips"):
			return o["clips"]
	return rec["clips"]


## every act, for the plain figure and for each row of its own the table has: {act, own (by_people: "islanders"), wp}
func _cases() -> Array:
	var out := []
	for act: String in A:
		if act == "IDLE":
			continue
		out.append([act, {}])
		var rec: Dictionary = A[act]
		while rec.has("alias"):
			rec = A[rec["alias"]]
		for k: String in LAYERS:
			for id: String in rec.get(k, {}):
				out.append([act, {k: id}])
	return out


## [how many of the cases play what their row names, how many do not, the first that does not]
func _tally(crowd: KratorSimCrowd, fig: Stub, baked: Dictionary) -> Array:
	var good := 0
	var bad := 0
	var first := ""
	for c: Array in _cases():
		var own: Dictionary = c[1]
		var row := _row(c[0], own).filter(func(k: String) -> bool: return baked.has(k))
		if row.is_empty():
			continue
		for sd in [3, 58, 411]:
			var wp := {"pos": Vector3.ZERO, "act": String(c[0]).to_lower(), "trade": own.get("by_trade", ""), "furniture": own.get("by_furniture", "")}
			var got: String = crowd._pick_idle_clip(_entry(fig, own.get("by_people", ""), own.get("by_role", ""), sd), wp)
			# (a row may name a clip no bake has: that draw is the crowd's own gesture)
			if row.has(got) or (row.size() < _row(c[0], own).size() and KratorSimCrowd.IDLE_GESTURE_CLIPS.has(got)):
				good += 1
			else:
				bad += 1
				if first == "":
					first = "%s %s played %s, not one of %s" % [c[0], own, got, row]
	return [good, bad, first]


func _named(baked: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	var fig := _stub(baked)
	var t := _tally(crowd, fig, baked)
	ok(t[0] > 1500 and t[1] == 0, "every activity plays what its row names: %d picks%s" % [t[0], "" if t[1] == 0 else ", %d wrong: %s" % [t[1], t[2]]])
	for c: Array in [["islanders", "tea", TOAST], ["ring_sea_mariners", "tea", "pirate_grog_jug_raucous_toast"], ["hookfleet", "keep", "hookfleet_truce_seal_decree"], ["zeijani", "fight", "zeijani_obsidian_atlatl_cast"]]:
		var got: String = crowd._pick_idle_clip(_entry(fig, c[0]), {"act": c[1]})
		ok(got == c[2], "%s, %s: %s" % [c[0], c[1], got])
	# the old fault, as the picker met it: the acts a level away from where it looks
	var real: Dictionary = KratorSimCrowd._activities_table
	KratorSimCrowd._activities_table = {"activities": real}
	t = _tally(crowd, fig, baked)
	KratorSimCrowd._activities_table = real
	ok(t[1] > 1000, "with the acts a level away the same check fails (%d of %d picks)" % [t[1], t[0] + t[1]])
	crowd.free()


func _unnamed(baked: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	var fig := _stub(baked)
	var seen := {}
	for sd in 60:
		seen[crowd._pick_idle_clip(_entry(fig, "islanders", "", sd), {"act": "idle"})] = true
	ok(seen.size() > 5 and seen.keys().all(func(k: String) -> bool: return KratorSimCrowd.IDLE_GESTURE_CLIPS.has(k)), "a stop with nothing named keeps the crowd's gestures: %s" % ", ".join(seen.keys()))
	var got: String = crowd._pick_idle_clip(_entry(fig, "lizardmen", "tuatara_crest_priest", 4), {"act": "idle"})
	ok(got == "idle", "a crest priest standing idle plays the table's idle for them: %s" % got)
	got = crowd._pick_idle_clip(_entry(fig, "jimjam", "", 5), {"act": "observe"})
	ok(KratorSimCrowd.OBSERVE_CLIPS.has(got), "an act the table has not got is the crowd's own: observe, %s" % got)
	got = crowd._pick_idle_clip(_entry(fig, "islanders"), {"act": "drink", "clip": "sit_table"})
	ok(got == "sit_table", "a clip the waypoint names itself comes first: %s" % got)
	var without := baked.duplicate()
	without.erase(TOAST)
	got = crowd._pick_idle_clip(_entry(_stub(without), "islanders"), {"act": "tea"})
	ok(KratorSimCrowd.IDLE_GESTURE_CLIPS.has(got), "a clip the bake has not got is left alone, not walked on the spot: %s" % got)
	crowd.free()


func _hands(baked: Dictionary) -> void:
	for p in [CUP, JUG]:
		if not FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, p]):
			print("crowd_activity_test: the hands skipped, this checkout has no %s.glb" % p)
			return
	var crowd := KratorSimCrowd.new()
	for own in [{}, {"R": JUG}, {"L": JUG, "both": true}]:
		var fig := _stub(baked)
		fig.hold(own)
		var was := fig.held.duplicate()
		var e := _entry(fig, "islanders")
		crowd._pick_idle_clip(e, {"act": "drink"})
		var drinking := fig.held.duplicate()
		crowd._pick_idle_clip(e, {"act": "drink"})
		var still: bool = fig.held == drinking
		crowd._pick_idle_clip(e, {"act": "idle"})
		ok(drinking["R"] == CUP and still and fig.held == was, "holding %s: the cup is in the hand to drink and gone after, %s" % [own, fig.held])
	var f := _stub(baked)
	f.hold({"R": JUG})
	var x := _entry(f, "islanders")
	x["lock_hold"] = true
	crowd._pick_idle_clip(x, {"act": "drink"})
	ok(f.held["R"] == JUG, "a locked hand keeps what it carries: %s" % f.held["R"])
	x["lock_hold"] = false
	crowd._pick_idle_clip(x, {"act": "drink"})
	crowd.npcs.append(x)
	var before = f.held["R"]
	crowd.external_sim_driven = true
	ok(before == CUP and f.held["R"] == JUG, "a town's sim taking the crowd over finds its people with their own hold: %s" % f.held["R"])
	crowd._pick_idle_clip(x, {"act": "drink"})
	ok(f.held["R"] == JUG, "and the crowd puts nothing in their hands after that: %s" % f.held["R"])
	crowd.free()


## two people on a round of two stops, each stop a clip that plays once: how long they walk while they stand
func _drawn() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("crowd_activity_test: the walk skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
		return
	var c := KratorSimCrowd.new()
	c.mode = "esper"
	c.ground_fn = func(_x: float, _z: float) -> float: return 0.0
	c.external_sim_driven = true                # (_process leaves the crowd alone: it is stepped here)
	var specs: Array[Dictionary] = []
	for i in 2:
		specs.append({"id": "P%d" % i, "people": "xanadu", "tier": "town", "body": ["mpfb_male", "mpfb_female"][i], "seed": 300 + i * 37, "schedules": {"day": [
			KratorSimCrowd._wp(Vector3(i * 3.0, 0, 0), 5.0, "market", false, null, "nod"), KratorSimCrowd._wp(Vector3(i * 3.0, 0, 3.0), 5.0, "market", false, null, "take")]}})
	c.spawn_specs = specs
	root.add_child(c)
	c.flush_spawns()
	c.external_sim_driven = false
	var stood := 0.0
	var walked := 0.0
	var clips := {}
	for k in 500:
		c._manual_step_this_frame = true
		c.step_crowd(0.05, 12.0, 0.0, Vector3(1.5, 1.6, 8.0))
		for e: Dictionary in c.npcs:
			if not bool(e["moving"]):
				stood += 0.05
				clips[e["fig"]._clip] = true
				walked += 0.05 if e["fig"]._clip == "walk" else 0.0
	ok(stood > 20.0 and clips.has("nod") and clips.has("take") and walked == 0.0, "two people handing things over and nodding for %.0f s, %.1f s of it walking on the spot (%s)" % [stood, walked, ", ".join(clips.keys())])
	# what the crowd has to see to: the figure by itself goes back to the walk it came with
	var fig: KCharFigure = c.npcs[0]["fig"]
	fig.play("walk")
	fig.play("nod")
	for k in 60:
		fig._process(0.05)
	ok(fig._clip == "walk", "left to itself a figure that walked up and nods is walking again after it: %s" % fig._clip)
	c.queue_free()
