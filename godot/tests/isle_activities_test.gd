extends SceneTree
## What an isle town's people do where they stand (isles/is_sim_layer.gd, DOING; data/characters/activities.json), headless:
##   python3 tools/harness.py lock --desc "the isles' activities" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/isle_activities_test.gd -- --no-desert --town=valapo
## Until 2026-12-26 everyone not walking or in a seat stood in the plain idle. Here: every act that is done outdoors is named as
## the table names it; no clip they are given for it hangs in the air or sits where there is no chair; on the feast day the
## people drawn dance, cheer and talk on the greens and nobody walks on the spot; one who drinks has the cup in the hand and it
## is gone after; and as the viewer walks through a green each figure stays with the person it draws. The children (2026-12-27;
## until then grown men and women drew them, standing where they played): each is drawn by a child's figure of about their age,
## dressed, and runs about the green (krator/kplay.gd), through nothing and nobody, as fast as its feet go, and goes on from its
## own spot when the game is over. The names want no more than the repository; the rest wants the town's ground (git lfs) and
## the characters' pieces (godot/tools/link_pieces.py), and a checkout without them skips it and says so.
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
var errors := Errors.new()


## how many script errors the town's own layer and the children's play printed (one ends the call it is in and nothing else: no
## other check need see it)
class Errors:
	extends Logger
	var n := 0

	func _log_error(_function: String, file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		n += 1 if error_type == ERROR_TYPE_SCRIPT and (file.begins_with("res://isles/") or file == "res://krator/kplay.gd") else 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _initialize() -> void:
	OS.add_logger(errors)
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
			_children()
			ok(errors.n == 0, "no script error in the town's people or the children's play (%d)" % errors.n)
	print("isle_activities_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## what the sim calls the thing its people do is a row of the table, and the trade it gives has a row of its own there
func _names() -> void:
	KratorSimCrowd._ensure_peoples()
	var table: Dictionary = KratorSimCrowd._activities_table["activities"]
	var wrong := []
	for d: Dictionary in Sim.DOING.values():
		var row: Dictionary = table.get(d["act"], {})
		while row.has("alias"):
			row = table[row["alias"]]
		if row.is_empty() or (d.has("trade") and not (row.get("by_trade", {}) as Dictionary).has(d["trade"])):
			wrong.append(d)
	ok(wrong.is_empty(), "all %d activities the isles name are the table's%s" % [Sim.DOING.size(), "" if wrong.is_empty() else ": not " + str(wrong)])
	# and nothing done outdoors is left out: every place outdoors, by its own list of acts (the fields' are made in _role_for)
	var kinds: Dictionary = Sim.KIND_ROLE.duplicate()
	kinds["field"] = {"acts": ["WORK"], "outdoor": true}
	var unnamed: Array = (Sim.CROPS.keys() as Array).filter(func(f: String) -> bool: return not Sim.DOING.has(f))      # (and each crop's by its own name)
	var n := 0
	for k: String in kinds:
		if not bool((kinds[k] as Dictionary).get("outdoor", false)):
			continue
		for act: String in (kinds[k] as Dictionary)["acts"]:
			if act in ["SLEEP", "REST", "EAT"]:
				continue                         # (indoors wherever it is: citizen_pos)
			n += 1
			if not (Sim.DOING.keys().any(func(w: String) -> bool: return w == k or w.begins_with(k + ":")) if act == "WORK" else Sim.DOING.has(act)):
				unnamed.append("%s at %s" % [act, k])
	ok(n > 10 and unnamed.is_empty(), "each of the %d things done at a place outdoors has its name%s" % [n, "" if unnamed.is_empty() else ": not " + ", ".join(unnamed)])


## what they may be given to stand in, or to sit in on the ground, looked at on the body: a foot, a knee or the seat on the ground, and
## the weight over them. The rows as the table has them do not pass: the ease of a green has a doze on a chair
func _stands() -> void:
	if not KratorSimCrowd.has_character_pieces():
		print("isle_activities_test: the balance skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
		return
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	root.add_child(fig)
	fig.set_process(false)
	var falls := []
	var of := KratorSimCrowd.new()
	for as_listed: bool in [false, true]:
		var clips := {}
		for d: Dictionary in Sim.DOING.values():
			for sd in 60:
				clips[KChar.activity(KratorSimCrowd._activities_table, d["act"], {"seed": sd, "people": "islanders", "trade": d.get("trade", "")})["clip"] if as_listed
						else of._pick_idle_clip({"seed": sd, "people": "islanders", "tier": "", "fig": fig}, d)] = true
		falls.append((clips.keys() as Array).filter(func(c: String) -> bool: return fig.player.has_animation(c) and not _balanced(fig, c)))
		print("      %d clips" % clips.size())
	of.free()
	ok((falls[0] as Array).is_empty() and (falls[1] as Array).has("dozing"), "every clip they stand in stands by itself: %s (as the table has the rows, not: %s)" % [falls[0], falls[1]])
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
			for b: String in ["Foot", "ToeBase", "Leg", "UpLeg"]:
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
			if bool(e["moving"]) or not (e["doing"] as Dictionary).has("act"):
				continue
			var act := String(e["doing"]["act"])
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
	var i: int = slots.keys().filter(func(k: int) -> bool: return not (crowd.npcs[k]["doing"] as Dictionary).is_empty() and sim.call("_cit", slots[k])["age"] != "child")[0]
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

## a green with a good many children at play, the clock put on to when some of them have to go in the next half minute or so (12
## of the town's): its middle
func _game() -> Vector2:
	sim.call("jump_to", 3.0, 10.0)
	for k in 90:
		sim.call("step_minutes", 2.0)
		var now: float = sim.get("clock_min")
		var by := {}
		for c: Dictionary in sim.get("citizens"):
			if c["act"] == "PLAY" and float(c["t1"]) < now:
				by[c["place"]] = (by.get(c["place"], Vector2i.ZERO) as Vector2i) + Vector2i(1, 1 if absf(float(c["task_end"]) - now - 6.0) < 4.0 else 0)
		for p: String in by:
			if by[p].x > 24 and by[p].y > 3:
				return sim.get("places")[p]["centre"]
	return _green()


## the children of a green at play: who draws them, and 30 s of their game
func _children() -> void:
	var mid := _game()
	var eye := Vector3(mid.x, float(sim.get("ground").call("height_at", mid.x, mid.y)) + 1.7, mid.y + 13.0)
	for k in 20:
		_tick(eye, 1.0 / 30.0)                   # (the figures are dealt now and then, not every frame)
	var slots: Dictionary = sim.get("_slot_to_cit")
	if crowd.children_left_out > 0:
		var drawn: int = slots.values().filter(func(id: String) -> bool: return sim.call("_cit", id)["age"] == "child").size()
		ok(crowd.children_left_out == Sim.POOL_KIDS * 2 and drawn > 5, "without the children's clothes the children are drawn as they were, by grown figures (%d)" % drawn)
		print("isle_activities_test: the children skipped, this checkout has not got their clothes with a child's shape in them")
		return
	var wrong := []                              # drawn by the other kind of figure
	var bare := []
	var other := []                              # drawn by the other sex's, though one of their own was free
	var off := 0.0
	var kids := 0
	for i: int in slots:
		var e: Dictionary = crowd.npcs[i]
		var c: Dictionary = sim.call("_cit", slots[i])
		if KratorSimCrowd.is_child(e) != (c["age"] == "child"):
			wrong.append(c["id"])
		if not KratorSimCrowd.is_child(e):
			continue
		kids += 1
		if KChar.youth(e["fig"].record, e["fig"].kit).is_empty() or not KratorSimCrowd._child_here(e["fig"], e["fig"].record):
			bare.append(e["id"])
		if e["body"] != c["body"] and range(crowd.npcs.size()).any(func(k: int) -> bool:
				return KratorSimCrowd.is_child(crowd.npcs[k]) and crowd.npcs[k]["body"] == c["body"] and not slots.has(k)):
			other.append(c["id"])
		off = maxf(off, absf(float(e["age"]) - float(c["years"])))
	ok(kids > 15 and wrong.is_empty() and bare.is_empty() and other.is_empty(), "on a green of children at play all %d drawn are children's figures, dressed, a boy's for a boy, and everyone else's are grown (%.1f years off at the most)" % [kids, off])

	const FPS := 30.0
	var play: RefCounted = sim.get("play")
	var was := {}                                # citizen -> [the figure, where it was]
	var ran := {}                                # citizen -> m
	var jump := 0.0                              # the longest step of a frame, in what the child runs in one
	var feet := 0.0                              # how much faster than the feet the ground goes by, of their speed
	var body := INF
	var solid := 0
	var looks := 0
	var home := 0
	var astray := 0
	for f in int(30.0 * FPS):
		var playing: Array = play.get("kids").keys()
		_tick(eye, 1.0 / FPS)
		var now := {}
		var kid: Dictionary = play.get("kids")
		for i: int in sim.get("_slot_to_cit"):
			var e: Dictionary = crowd.npcs[i]
			var id: String = sim.get("_slot_to_cit")[i]
			var at := Vector2(e["world_pos"].x, e["world_pos"].z)
			now[id] = [i, at]
			if not KratorSimCrowd.is_child(e):
				continue
			var c: Dictionary = sim.call("_cit", id)
			var top: float = float(e["fig"].loco_natural_speed("ual_jog")) * float(e["cadence_jitter"])
			if was.has(id) and was[id][0] == i:
				var m: float = at.distance_to(was[id][1])
				jump = maxf(jump, m * FPS / top)
				if kid.has(id) and playing.has(id) and m > 0.001:
					ran[id] = float(ran.get(id, 0.0)) + m
					looks += 1
					feet = maxf(feet, m * FPS / top - 1.0)
					solid += 1 if _solid(at) else 0
			if playing.has(id) and not kid.has(id):
				home += 1                        # (its game is over: it goes on from here with its walk)
			if kid.has(id) and c["act"] == "PLAY" and (sim.call("citizen_pos", c)["pos"] as Vector2) != c["spot"]:
				astray += 1
		for id: String in now:
			if kid.has(id) and float(kid[id]["v"]) > 0.0:
				for o: String in now:
					if o != id:
						body = minf(body, (now[id][1] as Vector2).distance_to(now[o][1]))
		was = now
	var far: int = ran.values().filter(func(m: float) -> bool: return m > 5.0).size()
	ok(far > 10 and astray == 0, "%d of them run about in 30 s, %.0f m between them; the sim has them on their own spots all the while" % [far, ran.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0)])
	ok(looks > 500 and feet < 0.02 and jump < 1.6 and home > 0, "no faster than their feet go (%.1f%% over), and with no jump, nor as they go off when the game is over (%.2f of a stride; %d did)" % [feet * 100.0, jump, home])
	var walls: bool = (sim.get("laid")["lots"] as Array).slice(0, 20).any(func(L: Dictionary) -> bool: return _solid(Vector2(L["x"], L["z"])))
	ok(solid == 0 and body > 0.35 and walls, "through no house and no tree (%d of %d looks) and nobody else (%.2f m from the nearest)" % [solid, looks, body])

	# the clock stopped: everyone stays where they are
	var held := {}
	for k in 12:
		_tick(eye, 0.0)
		for i: int in sim.get("_slot_to_cit"):
			var e: Dictionary = crowd.npcs[i]
			if not held.has(i):
				held[i] = [e["world_pos"], true]
			held[i][1] = held[i][1] and e["world_pos"] == held[i][0] and not bool(e["moving"])
	ok(held.size() > 15 and held.values().all(func(h: Array) -> bool: return h[1]), "with the clock stopped nobody moves")
	# spoken to, a child stops, and turns to who speaks
	var runner := -1
	for f in 300:
		_tick(eye, 1.0 / FPS)
		for i: int in sim.get("_slot_to_cit"):
			if runner < 0 and KratorSimCrowd.is_child(crowd.npcs[i]) and bool(crowd.npcs[i]["moving"]) and crowd.npcs[i]["move_clip"] == "ual_jog":
				runner = i
		if runner >= 0:
			break
	var it: Dictionary = crowd.npcs[runner]
	var stood: Vector3 = it["world_pos"]
	it["talk_face_yaw"] = float(it["yaw"]) + 1.8
	it["talking"] = true
	for f in 45:
		_tick(eye, 1.0 / FPS)
	var still: bool = it["world_pos"] == stood and not bool(it["moving"]) and absf(angle_difference(it["yaw"], it["talk_face_yaw"])) < 0.15
	it["talking"] = false
	var on := 0.0
	for f in 240:
		_tick(eye, 1.0 / FPS)
		on = maxf(on, stood.distance_to(it["world_pos"]))
	ok(still and on > 1.0, "a child spoken to stops, turns to whoever speaks, and runs on after (%.1f m)" % on)


## a frame of the town as its host has it, the clock at its slowest pace (dt 0: stopped)
func _tick(eye: Vector3, dt: float) -> void:
	var t: float = float(sim.get("clock_min")) + 0.4 * dt
	sim.call("tick_frame", maxf(dt, 0.02), floorf(t / 1440.0), fposmod(t, 1440.0) / 60.0, eye)


## is there something solid at a child's chest here
func _solid(at: Vector2) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.2
	q.shape = ball
	q.transform.origin = Vector3(at.x, float(sim.get("ground").call("height_at", at.x, at.y)) + 0.65, at.y)
	return not sim.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
