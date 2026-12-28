extends SceneTree
## A figure of the crowd that goes from one clip to another goes through the whole cross-fade (krator/character/kchar_fade.gd),
## as every other figure does, headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "crowd fade test" -- \
##     godot --headless --path godot --script res://tests/character/crowd_fade_test.gd
## The crowd's own code changes the clips: the pool a town's sim drives (KratorSimCrowd.step_external_pool), the crowd on its
## own schedules (step_crowd) and Skywatch's caravaneers (sw_sim_layer.gd, _step_caravaneer_actor). Four people of each body,
## one with a spear in both hands, near (stepped in full), in the light step with the hands' pass and without it, and further
## off, where a figure is stepped ten times a second. Whoever walks goes on down a road by himself (goes_with: nobody has him set off or stop
## foot by foot; krator/character/kchar_turn.gd has tests of its own). Each figure then goes through the same change by the fade alone, stepped
## when the crowd stepped it and by the time gone since, its new clip begun as far in: no hand goes further in a frame of the
## crowd than there, and no fade is shorter than a figure's own; one who gets up from a seat takes as long as that needs. (At every change
## the crowd stepped a figure once by 0.05 to 0.4 s, so that people do not move in step: the fade lasts 0.25 s, and a hand went half a metre
## in that frame.)
## People who change in the same frame are still out of step with each other. A clip that goes on under another name goes on.
## One who walks has the clip keep up with the ground from its first step, by every way into it (KratorSimCrowd.step_person).
## With the far meshes on, as Girder and Mav's Refuge have them: one who has come near from a far pose shared with others fades
## at the next change like anyone else, and one still on such a pose goes over to the new clip's without a step of its own.
## And a figure in a pose nobody has seen (just built, out of sight till now, or given to someone who stands elsewhere) has its
## clip's pose in its first frame.
## PASS or FAIL per check; phil's (a model of his own, in LFS) are skipped where this checkout has only its pointer.
const BODIES := ["mpfb_male", "mpfb_female"]
const SEEDS := [1, 4, 6, 8]              # these begin a clip 0.09, 0.20, 0.27 and 0.35 s in: less than the fade lasts, and more
const CHANGES := [["sit", "idle"], ["ual_talk", "walk"], ["walk", "talk_open"]]
const FAR := {"near": 3.0, "in the light step": 12.0, "in the light step without the hands' pass": 25.0, "ten steps a second": 45.0}
const AFAR := 45.0
const DT := 1.0 / 60.0
const HOUR := 12.0
const LEAD := 40                         # frames in the clip before
const AFTER := 40                        # and in the new one (the fade is over in 15)
const MORE := 0.0005                     # metres a hand may go further in a frame than by the fade alone
const OWN := 0.02                        # metres a hand, a foot or the head may be from its place in the clip's own pose
const PACE := 1.2                        # metres a second: how fast they walk
# a people with neither clothes nor hair: only the body is looked at, and a checkout may lack any of the rest
const BARE := {"id": "bare", "tiers": [["bare", 1.0]], "outfits": {
	"male": {"bare": {"hair": null, "beard": null}}, "female": {"bare": {"hair": null, "beard": null}}}}
const POOL := "the pool"
const TOWN := "the crowd on its schedule"
const ROAD := "the caravaneers"

var f := 0
var fails := 0
var passes := 0
var cam: Camera3D
var stage: Node3D                        # the caravaneers' own root
var layer: Object                        # Skywatch's sim, never in the tree: only its caravaneers' step is asked for
var road := 0.0                          # how far down it they have all come, metres


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
	else:
		_run()
	print("crowd_fade_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	KratorSimCrowd._ensure_peoples()
	KratorSimCrowd._peoples_by_id["bare"] = BARE
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	stage = Node3D.new()
	root.add_child(stage)
	layer = (load("res://skywatch/sw_sim_layer.gd") as GDScript).new()
	for body: String in BODIES:
		var crowd := _crowd(body, "bare")
		var road := _caravaneers(body)
		_first_frame(body, POOL, crowd, crowd.npcs)
		_first_frame(body, ROAD, null, road)
		var town := _crowd(body, "bare")
		_first_frame(body, TOWN, town, town.npcs)
		town.free()
		for place: String in [POOL, TOWN, ROAD]:
			var people: Array = road if place == ROAD else crowd.npcs
			for far: String in FAR:
				if place != POOL and far == "ten steps a second":
					continue
				for ch: Array in CHANGES:
					_change(body, place, crowd, people, ch[0], ch[1], far)
			_goes_on(body, place, crowd, people)
			_keeps_pace(body, place, crowd, people)
		_hidden(body, crowd)
		_given_away(body, crowd)
		_afar(body, crowd)
		crowd.free()
	_phil()
	(layer as Node).free()


# ---- the people ----

func _crowd(body: String, tier: String) -> KratorSimCrowd:
	var crowd := KratorSimCrowd.new()
	crowd.external_sim_driven = true
	crowd._last_hour = HOUR              # (or its first step on the schedule would put everyone on their way afresh)
	var specs: Array[Dictionary] = []
	for sd: int in (SEEDS if tier != "phil" else [6]):
		var s := {"id": "%s_%d" % [body, sd], "people": "bare", "tier": tier, "body": body, "seed": sd, "group": "x",
			"talk_lines": ["..."], "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
		if sd == SEEDS[-1]:
			s["hold"] = {"R": "spear"}
		specs.append(s)
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	return crowd


func _caravaneers(body: String) -> Array:
	var out: Array = []
	for sd: int in SEEDS:
		out.append(layer.call("_make_caravaneer_actor_entry", stage, "road_%s_%d" % [body, sd], sd, "bare", "bare", "Drover", body,
			{"R": "spear"} if sd == SEEDS[-1] else {}, {}))
	return out


## one frame: everyone in `clip`, a row across the camera's way, `dist` metres from it and `along` metres further down the road. Who `goes` gets on by
## a frame's way at PACE
func _frame(place: String, crowd: KratorSimCrowd, people: Array, clip: String, dist: float, along := 0.0, goes := clip == "walk") -> void:
	if goes:
		road += PACE * DT
	along += road
	cam.position = Vector3(0.0, 0.0, along - dist)
	cam.rotation = Vector3(0.0, PI, 0.0)
	var slots := {}
	for i in people.size():
		var e: Dictionary = people[i]
		var pos := Vector3(0.6 * (float(i) - 0.5 * float(people.size() - 1)), 0.0, along)
		if place == ROAD:
			layer.call("_step_caravaneer_actor", e, pos, 0.0, goes, "idle" if goes else clip, cam.position, DT, clip)
			continue
		# (nobody's activity: one who works or sits on the ground takes a clip up at a point of their own, KratorSimCrowd._moment)
		for k_v: Array in [["world_pos", pos], ["yaw", 0.0], ["moving", goes], ["move_clip", clip if goes else "walk"], ["idle_clip", "idle" if goes else clip], ["activity", ""],
				["goes_with", true], ["exact_y", true], ["floor_settled", true], ["dwell", 1e6]]:
			e[k_v[0]] = k_v[1]
		if place == TOWN and goes:           # (it walks its people itself: here to a point far down the road, from a frame's way back)
			e["walk_speed"] = PACE
			e["schedules"]["day"][0]["pos"] = pos + Vector3(0.0, 0.0, 1000.0)
			e["world_pos"] = pos - Vector3(0.0, 0.0, PACE * DT)
		slots[i] = str(e["id"])
	if place == POOL:
		crowd.step_external_pool(DT, cam.position, slots)
	elif place == TOWN:
		crowd.step_crowd(DT, HOUR, 1.0, cam.position)


# ---- a figure's pose, and the same without the crowd ----

const JOINTS := ["RightHand", "LeftHand", "RightFoot", "LeftFoot", "Head"]      # (the hands first)

func _pose(fig: Node3D) -> PackedVector3Array:
	var sk: Skeleton3D = fig.get("skeleton")
	var out := PackedVector3Array()
	for nm: String in JOINTS:
		var b := sk.find_bone(nm if fig is KCharFigure else "mixamorig_" + nm)
		out.append(sk.get_bone_global_pose(b).origin * sk.scale.x)
	return out


func _at(fig: Node3D) -> float:
	return (fig.get("player") as AnimationPlayer).current_animation_position


## how fast its clips run of themselves
func _pace(fig: Node3D) -> float:
	return (fig as KCharFigure).cadence if fig is KCharFigure else 1.0


## and how long the change goes on that it is in, or was in last
func _fades(fig: Node3D) -> float:
	return (fig as KCharFigure)._fade_s if fig is KCharFigure else KratorSimCrowd.HeroGlbFigure.MIX


func _rest(fig: Node3D) -> void:
	if fig is KCharFigure:
		(fig as KCharFigure).play("")
		(fig as KCharFigure).step_crowd_lod(0.0, false)      # (nor does it remember where its hands were on what it holds)
	else:
		(fig.get("player") as AnimationPlayer).stop()


## a step of `dt` seconds, for as long as which its clip plays at `rate`
func _step(fig: Node3D, dt: float, full: bool, hands: bool, rate := 1.0) -> void:
	fig.set("cloth", full)
	(fig.get("player") as AnimationPlayer).speed_scale = rate
	if full:
		fig.call("_process", dt)
	else:
		fig.call("step_crowd_lod", dt, hands)
	(fig.get("player") as AnimationPlayer).speed_scale = 1.0


## the pose of `clip` alone, `at` seconds in: a figure put into it from rest
func _own_pose(fig: Node3D, clip: String, at: float, full: bool) -> PackedVector3Array:
	_rest(fig)
	fig.call("play", clip)
	_step(fig, at / _pace(fig), full, true)
	return _pose(fig)


func _furthest(a: PackedVector3Array, b: PackedVector3Array, n: int) -> float:
	var d := 0.0
	for i in n:
		d = maxf(d, a[i].distance_to(b[i]))
	return d


# ---- one clip into another ----

## `from_afar`: the first half of the frames before the change are spent on a pose shared with others (_afar)
func _change(body: String, place: String, crowd: KratorSimCrowd, people: Array, from: String, to: String, far: String, from_afar := false) -> void:
	var dist: float = FAR[far]
	var full := far == "near"
	var hands := dist < 18.0 or place == TOWN
	var was: Array = []              # per person: its pose in each frame, and where its clip was; and how long its change goes on
	var clock: Array = []
	var fades: Array = []
	for e: Dictionary in people:
		_rest(e["fig"])
		e["playing_clip"] = ""
		was.append([])
		clock.append([])
		fades.append(0.0)
	for k in LEAD + AFTER:
		_frame(place, crowd, people, from if k < LEAD else to, AFAR if from_afar and k < LEAD / 2 else dist)
		for i in people.size():
			was[i].append(_pose(people[i]["fig"]))
			clock[i].append(_at(people[i]["fig"]))
			fades[i] = _fades(people[i]["fig"])
	var good := true
	var worst := -INF
	var said := ""
	var begun: Array = []
	for i in people.size():
		var e: Dictionary = people[i]
		var fig: Node3D = e["fig"]
		_rest(fig)
		fig.call("play", from)
		var frames := 0              # since the crowd's last step of it
		var changed := false
		var last := PackedVector3Array()
		var most := 0.0
		var alone := 0.0
		for k in LEAD + AFTER:
			var off := from_afar and k < LEAD / 2
			frames += 1
			if k == 0:
				_step(fig, float(clock[i][0]) / _pace(fig), full and not off, true)
				frames = 0
			elif was[i][k] != was[i][k - 1]:
				# (who stands has a time of his own, and who walks goes by the ground; as far on as it came in the crowd)
				var secs := DT * frames * (1.0 if (from if k < LEAD else to) == "walk" else float(e["cadence_jitter"]))
				var since := float(clock[i][k - 1])
				if k >= LEAD and not changed:
					changed = true
					since = KratorSimCrowd._ahead(e)
					begun.append(since)
					fig.call("play", to, since, fades[i])
				var on := fposmod(float(clock[i][k]) - since, (fig.get("player") as AnimationPlayer).current_animation_length)
				_step(fig, secs, full and not off, hands and not off, on / (secs * _pace(fig)))
				frames = 0
			var now := _pose(fig)
			if k >= LEAD:
				var by_fade := _furthest(now, last, 2)
				var in_crowd := _furthest(was[i][k], was[i][k - 1], 2)
				most = maxf(most, in_crowd)
				alone = maxf(alone, by_fade)
				good = good and in_crowd <= by_fade + MORE
			last = now
		good = good and changed and float(fades[i]) > (KCharFigure.POSTURE_FADE if fig is KCharFigure else KratorSimCrowd.HeroGlbFigure.MIX) - 1e-3
		if most - alone > worst:
			worst = most - alone
			said = "at most %.1f cm in a frame, by the fade alone %.1f, in %.2f s; seed %d" % [100.0 * most, 100.0 * alone, fades[i], int(e["seed"])]
	var at := far + (", come from afar" if from_afar else "")
	ok("%s, %s, %s: %s into %s, no hand goes further in a frame than the fade has it go" % [body, place, at, from, to], good, said)
	if people.size() < 2:
		return
	begun.sort()
	var apart := INF
	for i in range(1, begun.size()):
		apart = minf(apart, float(begun[i]) - float(begun[i - 1]))
	ok("%s, %s, %s: %s into %s, the four are out of step" % [body, place, at, from, to], begun.size() == people.size() and apart > 0.02,
		"the clip begun at %s s" % ", ".join(begun.map(func(t: float) -> String: return "%.2f" % t)))


## the clip wanted changes, and the figure has only the one it is in for it: that one goes on as it was
func _goes_on(body: String, place: String, crowd: KratorSimCrowd, people: Array) -> void:
	for k in LEAD:
		_frame(place, crowd, people, "walk", 12.0)
	var good := true
	var said := PackedStringArray()
	var at := people.map(func(e: Dictionary) -> float: return _at(e["fig"]))
	_frame(place, crowd, people, "no_such_clip", 12.0, 0.0, true)
	for i in people.size():
		var fig: KCharFigure = people[i]["fig"]
		var on := fposmod(_at(fig) - float(at[i]), fig.player.current_animation_length)
		good = good and fig.player.current_animation == "walk" and absf(on - _by_ground(people[i])) < 2e-4
		said.append("%.4f, by the ground %.4f" % [on, _by_ground(people[i])])
	ok("%s, %s: a clip that goes on under another name goes on" % [body, place], good, "s in one frame: %s" % "; ".join(said))


# ---- the pace of one who walks ----

## how far on in its walk the way of a frame takes it, seconds, for the feet to stay where they are put
func _by_ground(e: Dictionary) -> float:
	var fig: KCharFigure = e["fig"]
	return PACE * DT * fig.cadence / (float(KratorSimCrowd._legs_of(e)._own("walk")[0]) * (e["actor"] as Node3D).scale.z)


## the clip as far on in its first frame as the ground says
func _keeps_pace(body: String, place: String, crowd: KratorSimCrowd, people: Array) -> void:
	for seen: bool in [true, false]:
		for k in LEAD:
			_frame(place, crowd, people, "idle", 12.0)
		if not seen:
			_frame(place, crowd, people, "idle", 1000.0)
		_frame(place, crowd, people, "walk", 12.0)
		var at := people.map(func(e: Dictionary) -> float: return _at(e["fig"]))
		if not seen:                         # (that was in it at once, _ahead() seconds in: it has gone nowhere in those)
			_frame(place, crowd, people, "walk", 12.0)
		var good := true
		var said := PackedStringArray()
		for i in people.size():
			var on := _at(people[i]["fig"]) - (KratorSimCrowd._ahead(people[i]) if seen else float(at[i]))
			good = good and absf(on - _by_ground(people[i])) < 2e-4
			said.append("%.4f of %.4f" % [on, _by_ground(people[i])])
		ok("%s, %s, %s: the walk keeps up with the ground from its first step" % [body, place, "seen in another clip" if seen else "out of sight till now"],
			good, "s in one frame: %s" % ", ".join(said))


# ---- far meshes: past AFAR the figures of one body in one clip hang on one pose (sim_crowd.gd, _far_pose) ----

func _afar(body: String, crowd: KratorSimCrowd) -> void:
	crowd.far_mesh_dist = 24.0           # (Girder's and Mav's Refuge's)
	crowd.far_share_dist = 36.0
	crowd.far_build_ms = 60000.0
	for ch: Array in CHANGES:
		_change(body, POOL, crowd, crowd.npcs, ch[0], ch[1], "near", true)
	for k in LEAD:
		_frame(POOL, crowd, crowd.npcs, "sit", AFAR)
	var on := crowd.npcs.filter(func(e: Dictionary) -> bool: return e.get("far_pose_clip", "") == "sit")
	var was := on.map(func(e: Dictionary) -> PackedVector3Array: return _pose(e["fig"]))
	_frame(POOL, crowd, crowd.npcs, "walk", AFAR)
	var good := on.size() == SEEDS.size() - 1                # (the one with the spear keeps its own pose)
	for i in on.size():
		good = good and on[i]["far_pose_clip"] == "walk" and _pose(on[i]["fig"]) == was[i]
	ok("%s, %s, on a pose shared with others: on the new clip's in the same frame, with no step of its own" % [body, POOL], good, "%d of them" % on.size())
	for k in 2:
		was = on.map(func(e: Dictionary) -> float: return _at(e["fig"]))
		_frame(POOL, crowd, crowd.npcs, "walk", 12.0)
	var goes := range(on.size()).map(func(i: int) -> float: return fposmod(_at(on[i]["fig"]) - float(was[i]), (on[i]["fig"] as KCharFigure).player.current_animation_length))
	ok("%s, %s, ... and its own walk keeps up with the ground when it comes near" % [body, POOL],
		range(on.size()).all(func(i: int) -> bool: return absf(float(goes[i]) - _by_ground(on[i])) < 2e-4), "%s s in one frame" % str(goes))
	crowd.far_mesh_dist = 0.0
	crowd.far_share_dist = 0.0


# ---- a pose nobody has seen ----

## the frame a figure just built is first seen in: in the pose of the clip it is wanted in, and not of the one it was built in
func _first_frame(body: String, place: String, crowd: KratorSimCrowd, people: Array) -> void:
	_frame(place, crowd, people, "sit", FAR["near"])
	_in_its_own("%s, %s, just built: in the pose of sit in its first frame" % [body, place], people, "sit", true)


func _in_its_own(name: String, people: Array, clip: String, full: bool) -> void:
	var off := 0.0
	for e: Dictionary in people:
		var fig: Node3D = e["fig"]
		var seen := _pose(fig)
		off = maxf(off, _furthest(seen, _own_pose(fig, clip, _at(fig), full), JOINTS.size()))
	ok(name, off <= OWN, "at most %.1f cm from it" % (100.0 * off))


func _hidden(body: String, crowd: KratorSimCrowd) -> void:
	for clip: Array in [["idle", "sit"], ["sit", "walk"]]:
		for far: String in ["near", "in the light step"]:
			for k in LEAD:
				_frame(POOL, crowd, crowd.npcs, clip[0], FAR[far])
			crowd.step_external_pool(DT, cam.position, {})
			_frame(POOL, crowd, crowd.npcs, clip[1], FAR[far])
			_in_its_own("%s, %s, out of sight till now, %s: in the pose of %s in its first frame" % [body, POOL, far, clip[1]], crowd.npcs, clip[1], far == "near")


func _given_away(body: String, crowd: KratorSimCrowd) -> void:
	for far: String in ["near", "in the light step"]:
		for k in LEAD:
			_frame(POOL, crowd, crowd.npcs, "idle", FAR[far])
		_frame(POOL, crowd, crowd.npcs, "sit", FAR[far], 30.0)
		_in_its_own("%s, %s, given to someone 30 m off, %s: in the pose of sit in its first frame" % [body, POOL, far], crowd.npcs, "sit", far == "near")


# ---- a hero with a model of his own (KratorSimCrowd.HeroGlbFigure): his fade is the player's ----

func _phil() -> void:
	var path := KratorSimCrowd.CHAR_DIR + "/heroes/phil.glb"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 1024:
		print("SKIP  phil: his model is not in this checkout")
		return
	var crowd := _crowd("mpfb_male", "phil")
	for ch: Array in [["idle", "walk"], ["walk", "idle"]]:
		for far: String in ["near", "in the light step"]:
			_change("phil", POOL, crowd, crowd.npcs, ch[0], ch[1], far)
	crowd.free()
