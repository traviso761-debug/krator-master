extends SceneTree
## What an isle town's people do where they stand (isles/is_sim_layer.gd, DOES; data/characters/activities.json), headless:
##   python3 tools/harness.py lock --desc "the isles' activities" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/isle_activities_test.gd -- --no-desert --town=valapo
## Until 2026-12-26 everyone not walking or in a seat stood in the plain idle. Here: every act that is done outdoors is named as
## the table names it; no clip they are given for it hangs in the air or sits where there is no chair; on the feast day the
## people drawn dance, cheer and talk on the greens and nobody walks on the spot; one who drinks has the cup in the hand and it
## is gone after; and as the viewer walks through a green each figure stays with the person it draws. The names want no more
## than the repository; the rest wants the town's ground (git lfs) and the characters' pieces (godot/tools/link_pieces.py), and
## a checkout without them skips it and says so.
const Sim := preload("res://isles/is_sim_layer.gd")
const Loco := preload("res://krator/character/kchar_locomotion.gd")
const CUP := "Sip_IslanderCoconutKavaCup"

var town := "valapo"
var scene: Node3D = null
var sim: Node3D = null
var crowd: KratorSimCrowd = null
var frame := 0
var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.get_slice("=", 1)
	_names()
	var near := "res://data/%s/near.bin" % town
	if FileAccess.get_file_as_bytes(near).size() < 1024 or not KratorSimCrowd.has_character_pieces():
		print("isle_activities_test: the town skipped, this checkout has no ground for it (git lfs) or no character pieces")
		return
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false                             # (a figure takes its poses once the tree runs)
	_stands()
	if scene != null:
		scene.set_process(false)
		scene.set_physics_process(false)
		sim = scene.get("sim")
		crowd = scene.get("crowd")
		if sim == null or crowd == null:
			ok(false, "%s has its sim and its crowd" % town)
		else:
			crowd.flush_spawns()
			_feast()
			_cup()
			_kept()
	print("isle_activities_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## what the sim calls the thing its people do is a row of the table, and the trade it gives has a row of its own there
func _names() -> void:
	KratorSimCrowd._ensure_peoples()
	var table: Dictionary = KratorSimCrowd._activities_table["activities"]
	var wrong := []
	for d: Dictionary in Sim.DOES.values() + Sim.DOES_AT_WORK.values():
		var row: Dictionary = table.get(d["act"], {})
		while row.has("alias"):
			row = table[row["alias"]]
		if row.is_empty() or (d.has("trade") and not (row.get("by_trade", {}) as Dictionary).has(d["trade"])):
			wrong.append(d)
	ok(wrong.is_empty(), "all %d activities the isles name are the table's%s" % [Sim.DOES.size() + Sim.DOES_AT_WORK.size(), "" if wrong.is_empty() else ": not " + str(wrong)])
	# and nothing done outdoors is left out: every place outdoors, by its own list of acts (the fields' are made in _role_for)
	var kinds: Dictionary = Sim.KIND_ROLE.duplicate()
	kinds["field"] = {"acts": ["WORK"], "outdoor": true}
	kinds["orchard"] = kinds["field"]
	var unnamed := []
	var n := 0
	for k: String in kinds:
		if not bool((kinds[k] as Dictionary).get("outdoor", false)):
			continue
		for act: String in (kinds[k] as Dictionary)["acts"]:
			if act in ["SLEEP", "REST", "EAT"]:
				continue                         # (indoors wherever it is: citizen_pos)
			n += 1
			if not (Sim.DOES_AT_WORK.has(k) if act == "WORK" else Sim.DOES.has(act)):
				unnamed.append("%s at %s" % [act, k])
	ok(n > 10 and unnamed.is_empty(), "each of the %d things done at a place outdoors has its name%s" % [n, "" if unnamed.is_empty() else ": not " + ", ".join(unnamed)])


## what they may be given to stand in, looked at on the body: a foot or a knee on the ground, and the weight over them. The rows
## as the table has them do not pass: children's play has a jump and a run, and the ease of a green a doze on a chair
func _stands() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("isle_activities_test: the balance skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
		return
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	root.add_child(fig)
	fig.set_process(false)
	var falls := []
	for table: Dictionary in [KratorSimCrowd._standing_table(fig), KratorSimCrowd._activities_table]:
		var clips := {}
		for d: Dictionary in Sim.DOES.values() + Sim.DOES_AT_WORK.values():
			for sd in 60:
				clips[KChar.activity(table, d["act"], {"seed": sd, "people": "islanders", "trade": d.get("trade", "")})["clip"]] = true
		falls.append((clips.keys() as Array).filter(func(c: String) -> bool: return fig.player.has_animation(c) and not _balanced(fig, c)))
		print("      %d clips" % clips.size())
	ok((falls[0] as Array).is_empty() and (falls[1] as Array).has("dozing") and (falls[1] as Array).has("ual_jump"), "every clip they stand in stands by itself: %s (as the table has the rows, not: %s)" % [falls[0], falls[1]])
	fig.queue_free()


func _balanced(fig: KCharFigure, clip: String) -> bool:
	var sk: Skeleton3D = fig.skeleton
	var at := func(b: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(b)).origin
	var off := 0.0                               # the weight's distance from what carries it, over one play
	fig.play(clip)
	for k in 24:
		fig.step_crowd_lod(fig.player.get_animation(clip).length / fig.cadence / 25.0, false)
		if k < 5:
			continue                              # (out of the clip before)
		sk.force_update_all_bone_transforms()
		var w: Vector3 = 0.08 * at.call("Head") + 0.30 * at.call("Spine2") + 0.22 * at.call("Hips")
		var held := PackedVector2Array()
		for s: String in ["Left", "Right"]:
			w += 0.05 * at.call(s + "UpLeg") + 0.08 * at.call(s + "Leg") + 0.03 * at.call(s + "Foot")
			w += 0.014 * at.call(s + "Arm") + 0.014 * at.call(s + "ForeArm") + 0.012 * at.call(s + "Hand")
			for b: String in ["Foot", "ToeBase", "Leg"]:
				var p: Vector3 = at.call(s + b)
				if p.y < 0.25:
					held.append(Vector2(p.x, p.z))
		if held.size() < 2:
			return false
		var hull := Geometry2D.convex_hull(held)
		var c := Vector2(w.x, w.z)
		if not Geometry2D.is_point_in_polygon(c, hull):
			var d := 9.0
			for i in hull.size() - 1:
				d = minf(d, c.distance_to(Geometry2D.get_closest_point_to_segment(c, hull[i], hull[i + 1])))
			off += d / 19.0
	return off < 0.12


## the green with the most people standing on it now
func _green() -> Vector2:
	var by := {}
	for c: Dictionary in sim.get("citizens"):
		var cp: Dictionary = sim.call("citizen_pos", c)
		if bool(cp["outdoor"]) and not bool(cp["moving"]) and not cp.has("seat") and str(sim.get("places")[c["place"]]["kind"]) == "square":
			by[c["place"]] = int(by.get(c["place"], 0)) + 1
	var ids := by.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return by[a] > by[b])
	return sim.get("places")[ids[0]]["centre"]


func _look(at: Vector2, secs: float, each: Callable = Callable()) -> void:
	for k in int(secs / 0.1):
		sim.call("_update_embodiment", Vector3(at.x, 0.0, at.y), 0.1, k % 5 == 0)
		if each.is_valid():
			each.call()


func _feast() -> void:
	sim.call("jump_to", Sim.FEAST_DAY, 16.0)
	sim.call("step_minutes", 60.0)
	sim.set("time_moves", true)
	var seen := {}                               # act -> clip -> looks
	var stood := {"n": 0, "named": 0, "walk": 0}
	_look(_green(), 40.0, func() -> void:
		for i: int in sim.get("_slot_to_cit"):
			var e: Dictionary = crowd.npcs[i]
			if bool(e["moving"]) or not (e["does"] as Dictionary).has("act"):
				continue
			var act := String(e["does"]["act"])
			var clip := String(e["fig"]._clip)
			stood["n"] += 1
			stood["walk"] += 1 if absf(Loco.root_speed(e["fig"].skel["clips"], clip)) > 0.05 or clip == "ual_carry" else 0
			if not seen.has(act):
				seen[act] = {}
			seen[act][clip] = int(seen[act].get(clip, 0)) + 1)
	for act: String in seen:
		print("      %s: %s" % [act, ", ".join((seen[act] as Dictionary).keys())])
	var fest: Dictionary = seen.get("FESTIVAL", {})
	ok(fest.has("dance_joyful") and fest.size() >= 5, "at the feast they dance and cheer (%d clips)" % fest.size())
	ok(int(stood["n"]) > 1000 and int(stood["walk"]) == 0, "nobody standing walks on the spot (%d of %d looks)" % [stood["walk"], stood["n"]])


func _cup() -> void:
	var at := _green()
	_look(at, 1.0)
	var slots: Dictionary = sim.get("_slot_to_cit")
	var i: int = slots.keys().filter(func(k: int) -> bool: return not (crowd.npcs[k]["does"] as Dictionary).is_empty())[0]
	var c: Dictionary = sim.call("_cit", slots[i])
	var fig: KCharFigure = crowd.npcs[i]["fig"]
	if not FileAccess.file_exists("res://data/characters/pieces/props/%s.glb" % CUP):
		print("isle_activities_test: the cup skipped, this checkout has no %s.glb" % CUP)
		return
	var act: String = c["act"]
	c["act"] = "DRINK"
	_look(at, 0.3)
	var clip: String = fig._clip
	var lifts: String = fig.clip_data.get(clip, {}).get("face", {}).get("hand", "")
	var cup: Variant = fig.held.get(lifts)
	c["act"] = act
	_look(at, 0.3)
	var after := [fig.held["R"], fig.held["L"]]
	ok(cup == CUP and clip in ["islander_kava_cup_clap_toast", "ual_consume"] and after == [null, null], "one who drinks on the green has the cup in the hand they lift (%s, %s: %s) and not after %s" % [clip, lifts, cup, after])


## a walk of 60 m through the green, the figures dealt again at each metre: whom each draws
func _kept() -> void:
	var at := _green()
	var was := {}
	var moved := 0
	var drawn := 0
	for k in 60:
		sim.call("_update_embodiment", Vector3(at.x - 30.0 + k, 0.0, at.y + 6.0), 0.1, true)
		var now: Dictionary = (sim.get("_slot_to_cit") as Dictionary).duplicate()
		for i: int in was:
			if now.get(i) != was[i] and now.values().has(was[i]):
				moved += 1
		drawn += now.size()
		was = now
	ok(drawn > 600 and moved == 0, "over a walk of 60 m each figure stays with its person (%d of %d changed hands)" % [moved, drawn])
