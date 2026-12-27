extends SceneTree
## What the shared crowd (KratorSimCrowd) has people do at a waypoint that names an activity, and in a town whose sim says what
## they are doing (an entry's "does"), headless:
##   python3 tools/harness.py lock --desc "the crowd's activities" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/crowd_activity_test.gd
## Until 2026-12-26 _pick_idle_clip looked for the act beside data/activities.json's "activities" and not in it, so no act was
## ever found and every stop played a stock idle. Here: every act of the table, for every people and role it has a row for,
## plays a clip that row names, but never one that walks along or wants a rail or a chair that is not there (they stand); a
## stop with nothing named is an idle of the table's, and no fighter's; a clip the bake has not got is left alone; a cup is in the hand the
## clip lifts; an activity's prop goes into the hand and comes out again, the figure's own hold with it; and someone who hands
## a thing over does not walk on the spot afterwards. What needs the props' and the
## characters' pieces, which are not in git (godot/tools/link_pieces.py), is skipped in a checkout without them, and says so.

const DIR := "res://data/characters"
const CUP := "Sip_IslanderCoconutKavaCup"
const JUG := "Sip_PirateStonewareGrogJug"
const TOAST := "islander_kava_cup_clap_toast"
const LAYERS := ["by_furniture", "by_trade", "by_role", "by_people"]
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

var passes := 0
var fails := 0
var A := {}
var skel := {}
var clips_json := {}
var props := {}
var stubs: Array[Stub] = []


## a figure as the picker sees one: the clips its bake has, their records, and what is in its hands
class Stub:
	extends RefCounted
	var skel := {}
	var clip_data := {}
	var player := AnimationPlayer.new()
	var held := {"R": null, "L": null, "both": false}
	var mouth := KCharFigure.new()              # (no body in it: only what it knows of clips and props)

	func hold(want: Dictionary) -> void:
		held = {"R": want.get("R"), "L": want.get("L"), "both": bool(want.get("both", false))}

	func hold_for(clip: String, want: Dictionary) -> Dictionary:
		mouth.clip_data = clip_data
		return mouth.hold_for(clip, want)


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
	skel = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/mpfb_male/skeleton.json"))
	for c: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/clips.json"))["clips"]:
		clips_json[c["key"]] = c
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/props.json"))["props"]:
		props[p["id"]] = p
	KCharNativeKits.merge_props_map(DIR, props)
	var baked := {}
	for m in skel["clips"]:
		baked[String(m["name"])] = true
	_named(baked)
	_unnamed(baked)
	_said(baked)
	_lifted(baked)
	_hands(baked)
	_feet()
	_drawn()
	_drawn_by_a_sim()
	for f in stubs:
		f.player.free()
		f.mouth.free()
	print("crowd_activity_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _stub(clips: Dictionary) -> Stub:
	var f := Stub.new()
	f.skel = skel
	f.clip_data = clips_json
	f.mouth.props = props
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


func _walks(clip: String) -> bool:
	return (skel["clips"] as Array).any(func(m: Dictionary) -> bool: return m["name"] == clip and KratorSimCrowd._walks(m))


## [how many of the cases play what their row names, how many do not, the first that does not]
func _tally(crowd: KratorSimCrowd, fig: Stub, baked: Dictionary) -> Array:
	var good := 0
	var bad := 0
	var first := ""
	for c: Array in _cases():
		var own: Dictionary = c[1]
		var open: bool = not own.has("by_furniture")
		var stands := _row(c[0], own).filter(func(k: String) -> bool: return not _walks(k) and not (open and k in ["ual_jump", "lean_rail", "dozing"]))
		if stands.is_empty():
			stands = KratorSimCrowd.IDLE_GESTURE_CLIPS      # (a porter who has stopped, children between two runs)
		var row := stands.filter(func(k: String) -> bool: return baked.has(k))
		if row.is_empty():
			continue
		for sd in [3, 58, 411]:
			var wp := {"pos": Vector3.ZERO, "act": String(c[0]).to_lower(), "trade": own.get("by_trade", ""), "furniture": own.get("by_furniture", "")}
			var got: String = crowd._pick_idle_clip(_entry(fig, own.get("by_people", ""), own.get("by_role", ""), sd), wp)
			# (a row may name a clip no bake has: that draw is the crowd's own gesture)
			if row.has(got) or (row.size() < stands.size() and KratorSimCrowd.IDLE_GESTURE_CLIPS.has(got)):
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
	var real: Dictionary = KratorSimCrowd._standing_acts
	KratorSimCrowd._standing_acts = {"activities": real}
	t = _tally(crowd, fig, baked)
	ok(t[1] > 1000, "with the acts a level away the same check fails (%d of %d picks)" % [t[1], t[0] + t[1]])
	KratorSimCrowd._standing_acts = KratorSimCrowd._activities_table
	t = _tally(crowd, fig, baked)
	ok(t[1] > 50, "and with the rows as they are written people walk on the spot (%d picks: %s)" % [t[1], t[2]])
	KratorSimCrowd._standing_acts = real
	crowd.free()


func _unnamed(baked: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	var fig := _stub(baked)
	var seen := {}
	for sd in 60:
		seen[crowd._pick_idle_clip(_entry(fig, "islanders", "", sd), {"act": "idle"})] = true
	ok(seen.size() > 5 and seen.keys().all(func(k: String) -> bool: return A["IDLE"]["clips"].has(k) and not KratorSimCrowd.FIGHT_IDLES.has(k)), "a stop with nothing named is an idle of the table's, and no fighter's: %s" % ", ".join(seen.keys()))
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


## a town's sim says what one who stands is doing (step_external_pool's "does"): {act, clip seen} over `secs`
func _over(crowd: KratorSimCrowd, e: Dictionary, does: Dictionary, secs: float) -> Dictionary:
	var seen := {}
	e["does"] = does
	for k in int(secs * 4.0):
		crowd._sim_clock_sec += 0.25
		var clip: String = crowd._step_does(e, e["fig"])
		e["playing_clip"] = clip
		seen[clip] = int(seen.get(clip, 0)) + 1
	return seen


func _said(baked: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	crowd.external_sim_driven = true
	var e := _entry(_stub(baked), "islanders")
	e.merge({"moving": false, "idle_clip": "sit", "playing_clip": ""})
	var social := _over(crowd, e, {"act": "SOCIALIZE"}, 180.0)
	ok(social.size() > 4 and social.keys().all(func(k: String) -> bool: return _row("SOCIALIZE", {}).has(k)), "three minutes of company are more than one gesture: %s" % ", ".join(social.keys()))
	var farm := _over(crowd, e, {"act": "FARM", "trade": "orchardmen"}, 60.0)
	ok(farm.keys().all(func(k: String) -> bool: return ["pick_fruit", "collect"].has(k)), "in an orchard the farm row's orchardmen's: %s" % ", ".join(farm.keys()))
	ok(_over(crowd, e, {}, 5.0).keys() == ["sit"] and _over(crowd, e, {"act": "BATHE"}, 5.0).keys() == ["sit"], "nothing named, or nothing the table has: the clip the sim gave")
	e["moving"] = true
	ok(_over(crowd, e, {"act": "SOCIALIZE"}, 5.0).keys() == ["sit"], "nor on the way there")
	crowd.free()


func _in_hand(fig: Variant) -> Array:
	return [fig.held["R"], fig.held["L"]].filter(func(p: Variant) -> bool: return p != null)


## who drinks or eats what is in the other hand: [how many picks have a thing at the mouth, how many lift an empty hand, one]
func _empty_hands(crowd: KratorSimCrowd, fig: Stub) -> Array:
	var held := 0
	var empty := 0
	var first := ""
	for c: Array in _cases():
		var own: Dictionary = c[1]
		for sd in [3, 58, 411]:
			var wp := {"trade": own.get("by_trade", ""), "furniture": own.get("by_furniture", "")}
			var got: Dictionary = crowd._activity_of(_entry(fig, own.get("by_people", ""), own.get("by_role", ""), sd), wp, String(c[0]).to_lower())
			var face: Dictionary = clips_json.get(got.get("clip", ""), {}).get("face", {})
			# (the waterskin hangs from its sling: it stays where the row has it, sip_contact_test.gd)
			if face.get("at") != "sip" or not (got.get("prop") is Dictionary) or got["prop"].values().has("qirba_waterskin"):
				continue
			held += 1
			if got["prop"].get(face["hand"]) == null:
				empty += 1
				if first == "":
					first = "%s %s: %s with %s" % [c[0], own, got["clip"], got["prop"]]
	return [held, empty, first]


func _lifted(baked: Dictionary) -> void:
	var crowd := KratorSimCrowd.new()
	var fig := _stub(baked)
	var t := _empty_hands(crowd, fig)
	ok(t[0] > 150 and t[1] == 0, "whoever drinks or eats lifts the hand that has it: %d picks%s" % [t[0], "" if t[1] == 0 else ", %d lift an empty hand: %s" % [t[1], t[2]]])
	fig.clip_data = {}                              # (the hands as the rows name them)
	t = _empty_hands(crowd, fig)
	ok(t[1] > 50, "with the hands as the rows name them %d of %d lift an empty one (%s)" % [t[1], t[0], t[2]])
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
	var before := _in_hand(f)
	crowd.external_sim_driven = true
	ok(before == [CUP] and f.held["R"] == JUG, "a town's sim taking the crowd over finds its people with their own hold: %s" % f.held["R"])
	crowd._pick_idle_clip(x, {"act": "drink"})
	ok(f.held["R"] == JUG, "and the crowd's own schedule puts nothing in their hands after that: %s" % f.held["R"])
	x.merge({"moving": false, "idle_clip": "idle", "playing_clip": ""})
	_over(crowd, x, {"act": "DRINK"}, 20.0)
	before = _in_hand(f)
	x["moving"] = true                          # (they walk off before the sim has said anything else)
	_over(crowd, x, {"act": "DRINK"}, 1.0)
	ok(before.has(CUP) and _in_hand(f) == [JUG], "what the sim says they do is in their hands while they do it: %s, then %s" % [before, _in_hand(f)])
	crowd.free()


## the clips kept from people who stand are the ones whose feet step past each other, measured on the body: none of those is
## left to them but a dancer's, a boxer's and a swimmer's
func _feet() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("crowd_activity_test: the feet skipped, this checkout has no character pieces")
		return
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	root.add_child(fig)
	fig.set_process(false)
	var sk: Skeleton3D = fig.skeleton
	var feet := [sk.find_bone("LeftFoot"), sk.find_bone("RightFoot")]
	var missed := []
	var kept := []
	var n := 0
	for m: Dictionary in fig.skel["clips"]:
		var clip := String(m["name"])
		if not bool(m.get("loop", true)) or not fig.player.has_animation(clip):
			continue
		fig.play(clip)
		var ahead := Vector2(1e9, -1e9)         # the left foot before the right one, least and most, over one play
		var up := Vector2(1e9, -1e9)
		for k in 24:
			fig.step_crowd_lod(fig.player.get_animation(clip).length / fig.cadence / 24.0, false)
			sk.force_update_all_bone_transforms()
			var l := sk.get_bone_global_pose(feet[0]).origin
			var r := sk.get_bone_global_pose(feet[1]).origin
			ahead = Vector2(minf(ahead.x, l.z - r.z), maxf(ahead.y, l.z - r.z))
			up = Vector2(minf(up.x, minf(l.y, r.y)), maxf(up.y, maxf(l.y, r.y)))
		n += 1
		var steps: bool = minf(-ahead.x, ahead.y) > 0.3 and up.y - up.x > 0.1
		if steps and not KratorSimCrowd._walks(m) and not String(m["group"]) in ["social", "unarmed", "swim"]:
			missed.append(clip)
		if KratorSimCrowd._walks(m) and minf(-ahead.x, ahead.y) < 0.1:
			kept.append(clip)
	ok(n > 150 and missed.is_empty() and kept.is_empty(), "of %d loops the ones whose feet walk are the ones no one standing plays (missed: %s; kept back though they stand: %s)" % [n, missed, kept])
	fig.queue_free()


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
				walked += 0.05 if _walks(e["fig"]._clip) else 0.0
	ok(stood > 20.0 and clips.has("nod") and clips.has("take") and walked == 0.0, "two people handing things over and nodding for %.0f s, %.1f s of it walking on the spot (%s)" % [stood, walked, ", ".join(clips.keys())])
	# what the crowd has to see to: the figure by itself goes back to the walk it came with
	var fig: KCharFigure = c.npcs[0]["fig"]
	fig.play("walk")
	fig.play("nod")
	for k in 60:
		fig._process(0.05)
	ok(fig._clip == "walk", "left to itself a figure that walked up and nods is walking again after it: %s" % fig._clip)
	c.queue_free()


## the same two walked up by a town's sim, one with a load (Skywatch's carriers: a walk of their own only while they walk),
## and the sim then says what each is doing: a clip that plays once is played again and again, and nobody walks on the spot;
## nor do they when the sim names the clip itself
func _drawn_by_a_sim() -> void:
	if not KratorSimCrowd.has_character_pieces():
		return
	var c := KratorSimCrowd.new()
	c.mode = "esper"
	c.ground_fn = func(_x: float, _z: float) -> float: return 0.0
	c.external_sim_driven = true
	var specs: Array[Dictionary] = []
	for i in 2:
		specs.append({"id": "S%d" % i, "people": "xanadu", "tier": "town", "body": ["mpfb_male", "mpfb_female"][i], "seed": 300 + i * 37, "schedules": {"day": [KratorSimCrowd._wp(Vector3(i * 3.0, 0, 0), 5.0)]}})
	c.spawn_specs = specs
	root.add_child(c)
	c.flush_spawns()
	var walked := 0.0
	var picked := 0
	var was := ["", ""]
	var began := 0
	var cut := []
	for k in 1000:
		var walking: bool = k < 60 or (k >= 700 and k < 760)
		for i in 2:
			var e: Dictionary = c.npcs[i]
			e["world_pos"] = Vector3(i * 3.0, 0, 0.0)
			e["moving"] = walking
			e.erase("move_clip")
			if walking and i == 1:
				e["move_clip"] = "walk_carry"
			e["idle_clip"] = "idle" if k < 700 else ["nod", "take"][i]
			e["does"] = [{"act": "FARM", "trade": "orchardmen"}, {"act": "LOAD"}][i] if k < 700 and not walking else {}
		c.step_external_pool(0.05, Vector3(1.5, 1.6, 8.0), {0: "a", 1: "b"})
		for i in 2:
			var fig: KCharFigure = c.npcs[i]["fig"]
			if fig._clip != was[i]:
				picked += 1 if fig._clip in ["pick_fruit", "collect"] else 0
				if was[i] in ["pick_up", "pick_up_side"] and k < 700 and (k - began) * 0.05 < fig.player.get_animation(was[i]).length / fig.cadence / 1.2:
					cut.append(was[i])
				began = k if i == 1 else began
				was[i] = fig._clip
		if not walking:
			for e: Dictionary in c.npcs:
				walked += 0.05 if _walks(e["fig"]._clip) else 0.0
	ok(picked >= 3 and walked == 0.0, "stood by a town's sim for 44 s, one in an orchard picks %d times and nobody walks on the spot (%.1f s)" % [picked, walked])
	ok(cut.is_empty(), "and the other finishes each thing they bend for before the next%s" % ("" if cut.is_empty() else ": cut short " + str(cut)))
	# a load walked up with (carry_props: Esper's bag) and a drink on arriving: the cup in place of the load, then neither
	if FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, CUP]) and FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, JUG]):
		c.carry_props = true
		var e: Dictionary = c.npcs[0]
		e["people"] = "islanders"
		var hands := []
		for leg: Array in [[true, JUG, {}], [false, "", {"act": "DRINK"}], [true, "", {}], [true, JUG, {}]]:
			e["moving"] = leg[0]
			e["carry"] = leg[1]
			e["does"] = leg[2]
			c.step_external_pool(0.05, Vector3(1.5, 1.6, 8.0), {0: "a", 1: "b"})
			hands.append(_in_hand(e["fig"]))
		ok(hands == [[JUG], [CUP], [], [JUG]], "one who walks up with a load and stands to drink: %s" % [hands])
	c.queue_free()
