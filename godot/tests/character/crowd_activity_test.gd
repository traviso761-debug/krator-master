extends SceneTree
## A townsperson doing an activity of the table (data/characters/activities.json) plays one of its clips and holds its prop
## (krator/sim_crowd.gd, _pick_idle_clip and _hold_for_act), headless:
##   <godot> --headless --path godot --script res://tests/character/crowd_activity_test.gd
## The scripted crowd (step_crowd) walks people to a stop: Xanadu's shoppers, a smith, a miner, someone with nothing to do,
## one with a load and Phil. Each stop's clip is read off the figure's player and each prop off its hands. Then every
## activity of the table, with each of its overrides, is asked for by someone standing with no furniture, on both bodies:
## no clip the figure lacks, none that walks on the spot, and none that sits on air (measured on the pose itself, so a seat
## clip missing from KratorSimCrowd.SEAT_CLIPS is found here).
## Needs the character pieces and the props basket, hammer, pickaxe, scroll, xg_qud_purse (data/characters/pieces).

const DT := 0.05
const DIR := "res://data/characters"
const PROPS := ["basket", "hammer", "pickaxe", "scroll", "xg_qud_purse"]
# the weights and the points of _air(): roughly where a body's mass is, and what it can stand, kneel or lean on
const MASS := {"Hips": 0.22, "Spine1": 0.20, "Spine2": 0.16, "Head": 0.08, "LeftForeArm": 0.05, "RightForeArm": 0.05, "LeftUpLeg": 0.05,
	"RightUpLeg": 0.05, "LeftLeg": 0.05, "RightLeg": 0.05, "LeftFoot": 0.02, "RightFoot": 0.02}
const FEET := ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftLeg", "RightLeg", "LeftHand", "RightHand"]
const AIR_M := 0.16                      # (seats measure 0.21 to 0.46 m, everything done on one's own feet or knees under 0.13)

var crowd: KratorSimCrowd = null
var cam: Camera3D = null
var acts: Dictionary = {}
var specs: Array[Dictionary] = []
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## a person who walks 1.5 m to a stop and stays; `more` stops follow it, a second each
func _person(id: String, act: String, more: Array = [], extra: Dictionary = {}) -> void:
	var x := float(specs.size() % 8) * 1.1 - 4.0
	var z := -float(specs.size() / 8) * 4.0
	var route: Array = [KratorSimCrowd._wp(Vector3(x, 0.0, z), 0.0), KratorSimCrowd._wp(Vector3(x, 0.0, z + 1.5), 1.0 if more.size() > 0 else 600.0, act)]
	for k in more.size():
		route.append(KratorSimCrowd._wp(Vector3(x, 0.0, z + (0.0 if k % 2 == 0 else 1.5)), 1.0 if k < more.size() - 1 else 600.0, String(more[k])))
	var d := {"id": id, "people": "xanadu", "tier": "town", "body": "mpfb_male" if specs.size() % 2 == 0 else "mpfb_female",
		"seed": 4212 + specs.size() * 37, "exact_start": true, "schedule_kind": "town", "schedules": {"day": route}}
	d.merge(extra, true)
	specs.append(d)


func _initialize() -> void:
	KratorSimCrowd._ensure_peoples()
	acts = KratorSimCrowd._activities_table.get("activities", {})
	# activities of this test's own: what a checkout that lacks a clip or a prop meets
	acts["TEST_NO_PROP"] = {"clips": ["ual_talk"], "prop": {"R": "no_such_prop"}}
	acts["TEST_NO_PROP_2H"] = {"clips": ["ual_talk"], "prop": {"R": "no_such_prop", "both": true}}
	acts["TEST_NO_CLIP"] = {"clips": ["no_such_clip"], "prop": {"R": "hammer"}}
	acts["TEST_ONE_CLIP"] = {"clips": ["no_such_clip", "ual_repair", "no_such_clip"]}
	acts["TEST_ROLE_CLIP"] = {"clips": ["ual_repair"], "by_people": {"xanadu": {"clips": ["no_such_clip"]}}}
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	cam.position = Vector3(0.0, 1.6, 8.0)
	for i in 8:
		_person("shopper_%d" % i, "market")
	_person("smith", "craft")
	_person("miner", "mine")
	_person("idler_0", "idle")
	_person("idler_1", "idle")
	_person("watcher", "observe")
	_person("scholar", "craft", ["idle"], {"hold": {"L": "scroll"}})
	_person("carrier", "market")
	_person("no_prop", "test_no_prop", [], {"hold": {"L": "scroll"}})
	_person("no_prop_2h", "test_no_prop_2h", [], {"hold": {"L": "scroll"}})
	_person("no_clip", "test_no_clip")
	_person("one_clip", "test_one_clip")
	_person("role_clip", "test_role_clip")
	_person("phil", "market", [], {"people": "izani", "tier": "phil"})
	crowd = KratorSimCrowd.new()
	crowd.external_sim_driven = true         # (this test steps it)
	crowd.current_hour = 12.0
	crowd.spawn_specs = specs
	root.add_child(crowd)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("FAIL  no character pieces in godot/data/characters/pieces (godot/tools/sync_core.py after core/charactermodels' build)")
		quit(1)
		return true
	for id: String in PROPS:
		if not FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, id]):
			print("FAIL  the prop %s is not in godot/data/characters/pieces/props (core/charactermodels/tools/make_props.py; xg_qud_purse: godot/tools/godot_native_garments)" % id)
			quit(1)
			return true
	crowd.flush_spawns()
	_stops()
	_table()
	print("crowd_activity_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _step(seconds: float, each: Callable = Callable()) -> void:
	for k in ceili(seconds / DT):
		crowd.step_crowd(DT, 12.0, 0.0, cam.position)
		if each.is_valid():
			each.call()


func _of(id: String) -> Dictionary:
	for e in crowd.npcs:
		if String(e["id"]) == id:
			return e
	return {}


func _held(e: Dictionary) -> Dictionary:
	var out := {}
	for side: String in ["R", "L"]:
		if (e["fig"].get("held") as Dictionary).get(side) != null:
			out[side] = e["fig"].get("held")[side]
	return out


## what the figure's hands really have in them: the prop's meshes under the hand, not only its id in `held`
func _in_hand(e: Dictionary, side: String) -> bool:
	return not ((e["fig"] as KCharFigure)._holder(side) as Node3D).find_children("*", "MeshInstance3D", true, false).is_empty()


func _playing(e: Dictionary) -> String:
	return String((e["fig"].get("player") as AnimationPlayer).current_animation)


func _stops() -> void:
	var buy: Array = acts["BUY"]["clips"]
	var load_e := _of("carrier")
	load_e["carry"] = "basket"
	KratorSimCrowd._sync_carry(load_e, load_e["fig"])
	# every clip seen on a figure that has stopped, from the moment it stops
	var seen := {}
	var scholar_at_work := {}
	var look := func() -> void:
		for e in crowd.npcs:
			if not bool(e["moving"]):
				var s: Dictionary = seen.get_or_add(e["id"], {})
				s[_playing(e)] = true
		var sch := _of("scholar")
		if not bool(sch["moving"]) and int(sch["wp_idx"]) == 1:
			scholar_at_work.merge(_held(sch), true)
	_step(9.0, look)

	var got := []
	var right := 0
	for i in 8:
		var e := _of("shopper_%d" % i)
		var first: String = String(e["idle_clip"])
		var good: bool = not bool(e["moving"]) and buy.has(first) and (seen[e["id"]] as Dictionary).has(first)
		right += 1 if good else 0
		got.append(first)
	ok("a shopper at a market stop plays one of BUY's clips", right == 8, "%d of 8 play one of %s: %s" % [right, buy, got])
	var kinds := {}
	for c in got:
		kinds[c] = true
	ok("shoppers do not all play the same one", kinds.size() > 1, str(kinds.keys()))
	right = 0
	for i in 8:
		var e := _of("shopper_%d" % i)
		right += 1 if _held(e) == {"L": "xg_qud_purse"} and _in_hand(e, "L") else 0
	ok("a Xanadu shopper holds the purse BUY gives their people", right == 8, "%d of 8; the first holds %s" % [right, _held(_of("shopper_0"))])
	var smith := _of("smith")
	ok("a smith plays one of CRAFT's clips", (acts["CRAFT"]["clips"] as Array).has(_playing(smith)), "%s of %s" % [_playing(smith), acts["CRAFT"]["clips"]])
	ok("and holds the hammer", _held(smith) == {"R": "hammer"} and _in_hand(smith, "R"), str(_held(smith)))
	var miner := _of("miner")
	ok("a miner plays one of MINE's clips and holds the pickaxe", (acts["MINE"]["clips"] as Array).has(_playing(miner)) and _held(miner) == {"R": "pickaxe"},
		"%s, %s" % [_playing(miner), _held(miner)])

	# play once and stand: nobody who has stopped walks on the spot, whatever they came to do
	var walkers := []
	for id: String in seen:
		if (seen[id] as Dictionary).has("walk"):
			walkers.append("%s after %s" % [id, _of(id)["idle_clip"]])
	ok("someone who has stopped never walks on the spot, not after a clip that plays once either", walkers.is_empty(), str(walkers))

	# what stays as it was
	right = 0
	for id: String in ["idler_0", "idler_1"]:
		right += 1 if KratorSimCrowd.IDLE_GESTURE_CLIPS.has(String(_of(id)["idle_clip"])) and _held(_of(id)).is_empty() else 0
	ok("idle is still the crowd's gestures, with empty hands", right == 2, "%s, %s" % [_of("idler_0")["idle_clip"], _of("idler_1")["idle_clip"]])
	ok("an act that is not in the table still takes its pool", KratorSimCrowd.OBSERVE_CLIPS.has(String(_of("watcher")["idle_clip"])), String(_of("watcher")["idle_clip"]))
	var phil := _of("phil")
	ok("Phil (his own model, with none of BUY's clips and no hands to hold with) stands", phil["fig"] is KratorSimCrowd.HeroGlbFigure and _playing(phil).begins_with("idle"), _playing(phil))
	var phil_walks := []
	for pool: Array in [KratorSimCrowd.IDLE_GESTURE_CLIPS, KratorSimCrowd.OBSERVE_CLIPS, KratorSimCrowd.FIRE_WARM_CLIPS, KratorSimCrowd.MARKET_CLIPS, KratorSimCrowd.MONK_CONTEMPLATE_CLIPS]:
		for c: String in pool:
			if KratorSimCrowd._resolve_anim(phil["fig"], c) == "walk":
				phil_walks.append(c)
	ok("and none of the crowd's gestures has him walk on the spot", phil_walks.is_empty(), str(phil_walks))

	# one's own things, a load, and what a checkout may lack
	ok("a scholar at a bench has the hammer in hand, the scroll put away", scholar_at_work == {"R": "hammer"}, str(scholar_at_work))
	ok("and at the next stop has the scroll back and no hammer", _held(_of("scholar")) == {"L": "scroll"} and int(_of("scholar")["wp_idx"]) == 2, str(_held(_of("scholar"))))
	ok("someone with a load keeps it at a market stop", _held(load_e) == {"L": "basket"} and buy.has(String(load_e["idle_clip"])), "%s, %s" % [_held(load_e), load_e["idle_clip"]])
	load_e["carry"] = ""
	KratorSimCrowd._sync_carry(load_e, load_e["fig"])
	ok("and has empty hands once it is put down", _held(load_e).is_empty(), str(_held(load_e)))
	load_e["idle_clip"] = crowd._pick_idle_clip(load_e, {"act": "market"})
	ok("then takes the purse at the next pick", _held(load_e) == {"L": "xg_qud_purse"}, str(_held(load_e)))
	load_e["carry"] = "basket"
	KratorSimCrowd._sync_carry(load_e, load_e["fig"])
	crowd._pick_idle_clip(load_e, {"act": "craft"})
	ok("a load taken up while shopping is kept too", _held(load_e) == {"L": "basket"}, str(_held(load_e)))
	load_e["carry"] = ""
	KratorSimCrowd._sync_carry(load_e, load_e["fig"])
	crowd._pick_idle_clip(load_e, {"act": "idle"})
	ok("and afterwards the hands are empty again, as they were", _held(load_e).is_empty(), str(_held(load_e)))
	for id: String in ["no_prop", "no_prop_2h"]:
		ok("%s: a prop that is not in the checkout: the clip plays and one's own things stay" % id, _held(_of(id)) == {"L": "scroll"} and _playing(_of(id)) == "ual_talk",
			"%s, %s" % [_playing(_of(id)), _held(_of(id))])
	ok("a clip that is not in the checkout: the crowd's gestures", KratorSimCrowd.IDLE_GESTURE_CLIPS.has(String(_of("no_clip")["idle_clip"])), String(_of("no_clip")["idle_clip"]))
	ok("one clip of a list in the checkout: that one", String(_of("one_clip")["idle_clip"]) == "ual_repair", String(_of("one_clip")["idle_clip"]))
	ok("a people's own clip not in the checkout: the activity's", String(_of("role_clip")["idle_clip"]) == "ual_repair", String(_of("role_clip")["idle_clip"]))


## every activity, plain and with each of its overrides, as someone standing at a waypoint would do it
func _table() -> void:
	for body: String in ["mpfb_male", "mpfb_female"]:
		var fig := KratorSimCrowd.create_cached_figure(body)
		root.add_child(fig)
		fig.set_process(false)
		var by_clip := {}                    # clip -> the first activity that gave it
		var lost := []
		var asked := 0
		for id: String in acts:
			if (acts[id] as Dictionary).has("alias"):
				continue
			var ways := [{}]
			for over: Array in [["by_people", "people"], ["by_trade", "trade"], ["by_role", "role"]]:
				for key: String in ((acts[id] as Dictionary).get(over[0], {}) as Dictionary):
					ways.append({over[1]: key})
			for way: Dictionary in ways:
				for s in 6:
					var e := {"seed": 101 + s * 53, "people": way.get("people", ""), "tier": way.get("role", ""), "trade": way.get("trade", ""), "fig": fig, "lock_hold": true}
					var c := crowd._pick_idle_clip(e, {"act": id.to_lower()})
					asked += 1
					if not fig.player.has_animation(c):
						lost.append("%s: %s" % [id, c])
					elif not by_clip.has(c):
						by_clip[c] = id
		ok("%s: every activity gives a clip the figure has" % body, lost.is_empty(), "%d asked; %d lost: %s" % [asked, lost.size(), lost.slice(0, 6)])
		var gaits := []
		var air := []
		for c: String in by_clip:
			var rec := {}
			for r in fig.skel["clips"]:
				if r["name"] == c:
					rec = r
			if String(rec.get("group", "")) == "move" or (rec.has("root_speed") and KChar._v(rec["root_speed"]).length() > 0.25):
				gaits.append("%s: %s" % [by_clip[c], c])
			elif body == "mpfb_male" and not String(by_clip[c]).begins_with("XP_"):   # (the extraplanar hover: that is what they do)
				var a := _air(fig, c)
				if a > AIR_M:
					air.append("%s: %s %.2f m" % [by_clip[c], c, a])
		ok("%s: none of them walks on the spot" % body, gaits.is_empty(), "%d clips; %s" % [by_clip.size(), gaits.slice(0, 12)])
		if body == "mpfb_male":
			ok("nobody sits on air where the stop names no furniture", air.is_empty(), "%d clips measured; %s" % [by_clip.size(), air.slice(0, 12)])
			var chair := {}
			for s in 24:
				chair[crowd._pick_idle_clip({"seed": 7 + s * 31, "fig": fig, "lock_hold": true}, {"act": "rest", "furniture": "chair"})] = true
			var seats := 0
			for c: String in chair:
				seats += 1 if _air(fig, c) > AIR_M else 0
			ok("a stop that names a chair seats them", seats == chair.size(), str(chair.keys()))
			# the list the crowd goes by, against the poses (read off the script, so this file still runs on a crowd without one)
			var listed: Array = (load("res://krator/sim_crowd.gd") as Script).get_script_constant_map().get("SEAT_CLIPS", [])
			var stands := []
			for c: String in listed:
				if fig.player.has_animation(c) and _air(fig, c) <= AIR_M:
					stands.append("%s %.2f m" % [c, _air(fig, c)])
			ok("the crowd's list of seat clips names no clip that stands", not listed.is_empty() and stands.is_empty(), "%d listed; %s" % [listed.size(), stands])
		fig.queue_free()


## how far a body's weight hangs from what holds it up, metres, the mean of five times of the clip: the distance on the
## ground from the centre of its mass to the box round the feet, knees and hands that are down (and the hips of someone
## sitting on the ground). Past AIR_M it is a pose for a seat; 1 when nothing touches the ground at all
func _air(fig: KCharFigure, clip: String) -> float:
	var sk := fig.skeleton
	var sum := 0.0
	fig.player.stop()
	fig.player.play(clip, 0.0)
	for i in 5:
		sk.set_bone_pose_position(fig._hips, KChar._v(fig.skel["joints"][fig._hips]["t"]))
		fig.player.seek(fig.player.get_animation(clip).length * (0.1 + 0.2 * i), true)
		sk.set_bone_pose_position(fig._hips, fig._hips_clip() + fig.morph["d"][fig._hips])
		var com := Vector3.ZERO
		for b: String in MASS:
			com += (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin) * float(MASS[b])
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for b: String in FEET + ["Hips"]:
			var p := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin
			if p.y < (0.32 if b == "Hips" else 0.16):
				lo = lo.min(Vector2(p.x, p.z))
				hi = hi.max(Vector2(p.x, p.z))
		var at := Vector2(com.x, com.z)
		sum += minf(1.0, at.distance_to(at.clamp(lo, hi))) if lo.x <= hi.x else 1.0
	return sum / 5.0
