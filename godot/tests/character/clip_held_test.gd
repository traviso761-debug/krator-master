extends SceneTree
## One who stays where a clip ended (somebody knocked down) costs about what one that moves does per step
## (krator/character/kchar_figure.gd _advance, kchar_fade.gd last_pose), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "held clip test" -- \
##     godot --headless --path godot --script res://tests/character/clip_held_test.gd
## (under a minute; `-- mpfb_male mpfb_giant` at its end runs those bodies alone, and `-- mpfb_female` can go in the other lane)
## An AnimationPlayer that is advanced where a clip has ended finds that end again and throws away the tracks it has read, so
## each such step read those of all 374 clips afresh: 0.6 to 1.6 ms a figure, where one that moves takes 0.02. The figure
## leaves its player alone there, and has the last pose from the clip.
## Two of each body go through the same steps: the figure, and one whose player is advanced in every step (`Advanced`). They
## have to stand alike to the last bit, every joint, and their players have to read alike, in the full step and in the crowd's
## light one: laid down at once at the end of every clip; at the end of each that plays once, come to by itself; where a fade
## into the clip is still on as it ends; down, up again and down once more; and whatever a host does with the player of one
## who lies there. Meanwhile the figure's own player may work out no pose and throw away no tracks, and the other's throws them
## away in every step (or the count is no good). And the time of a step. PASS or FAIL per check.
const BODIES := ["mpfb_male", "mpfb_female", "mpfb_giant"]     # (the giant plays the man's own clips: one last pose for both)
const FALLS := ["knock_down", "fall_down", "die", "dead", "ual_death", "cmu_fall_face_cut", "cmu_rug_pull_fall_cut"]
const DT := 1.0 / 60.0
const DEARER := 2.0              # a held step may cost this many times a moving one: less in full, in the light step half as much
                                 # again, for one who lies is laid on the ground there (0.01 ms: kchar_lie.gd)

var f := 0
var fails := 0
var passes := 0
var two: Array[KCharFigure] = []     # the figure, and the one whose player is advanced in every step
var asked := [0, 0]                  # how often the player of each has worked out a pose ...
var threw := [0, 0]                  # ... and thrown its tracks away
var lain := 0                        # in a case: the steps they were held for ...
var held_asked := 0                  # ... what the figure's player did in those ...
var held_threw := [0, 0]             # ... and how often each threw its tracks away
var apart := ""                      # ... and where the two first differed


## never held where a clip ended: its player goes on being advanced there
class Advanced extends KCharFigure:
	func _held_clip() -> Animation:
		return null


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
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		if not (OS.get_cmdline_user_args().is_empty() or body in OS.get_cmdline_user_args()):
			continue
		if not DirAccess.dir_exists_absolute("%s/pieces/%s" % [KratorSimCrowd.CHAR_DIR, body]):
			print("SKIP  ", body, ": its pieces are not in this checkout")
			continue
		two = [_figure(KCharFigure, body), _figure(Advanced, body)]
		# (a stand-in where the axe itself is not in the checkout: where the hands go is in props.json)
		var axe := "%s/%s" % [two[0].dir, String(two[0].props["axe"].get("glb", "pieces/props/axe.glb"))]
		if not KCharFigure._prop_cache.has(axe):
			KCharFigure._prop_cache[axe] = Node3D.new()
		for k in 2:
			two[k].player.mixer_applied.connect(func() -> void: asked[k] += 1)
			two[k].player.caches_cleared.connect(func() -> void: threw[k] += 1)
		for full: bool in [true, false]:
			var who := "%s, %s" % [body, "stepped in full" if full else "in the light step"]
			_every(who, full)
			_played(who, full)
			_fading(who, full)
			_up(who, full)
			_hosts(who, full)
			_cost(who, full)
		for g in two:
			g.free()
	print("clip_held_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 or passes == 0 else 0)
	return true


func _figure(script: GDScript, body: String) -> KCharFigure:
	var g: KCharFigure = script.new()
	g.crowd_lite = true
	g.load_body(KratorSimCrowd.CHAR_DIR, body)
	root.add_child(g)
	g.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(8800, g.kit, "beast_riders", "peasant", null)
	rec["hair"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	g.apply(rec)
	g.cloth = false
	return g


# ---- steps and measures

func _step(full: bool, dt := DT) -> void:
	for g in two:
		if full:
			g._process(dt)
		else:
			g.step_crowd_lod(dt, true)
	if apart == "":
		apart = _differ()


## what of the two is not the same, or ""
func _differ() -> String:
	var a := two[0]
	var b := two[1]
	for k in a.skeleton.get_bone_count():
		if a.skeleton.get_bone_pose_rotation(k) != b.skeleton.get_bone_pose_rotation(k) or a.skeleton.get_bone_pose_position(k) != b.skeleton.get_bone_pose_position(k):
			return "%s in %s" % [a.skeleton.get_bone_name(k), a._clip]
	var p := a.player
	var q := b.player
	if p.is_playing() != q.is_playing() or p.current_animation != q.current_animation or p.assigned_animation != q.assigned_animation:
		return "the player in %s: %s and %s" % [a._clip, p.is_playing(), q.is_playing()]
	if p.is_animation_active() != q.is_animation_active() or (p.is_animation_active() and p.current_animation_position != q.current_animation_position):
		return "the player's place in " + a._clip
	if a._clip != b._clip or a._at_end != b._at_end or (a._fade == null) != (b._fade == null):
		return "the clip, its end or its fade in " + a._clip
	return ""


## the same done to both
func _both(what: Callable) -> void:
	for g in two:
		what.call(g)


func _stand(full: bool) -> void:
	_both(func(g: KCharFigure) -> void:
		g.looping = "idle"
		g.play("idle"))
	for k in 8:
		_step(full, 0.05)


## a clip begun to stay in, as krator/party/kparty_combat.gd has a fall
func _begin(clip: String) -> void:
	_both(func(g: KCharFigure) -> void:
		g.play(clip)
		g.looping = clip)
	two[0]._loops(two[0].player.get_animation(clip), false)


## up to its end -> whether it came to one. In a few long steps to a tenth of a second before it, then in short ones
func _to_the_end(full: bool) -> bool:
	var left := two[0].player.current_animation_length / two[0].cadence - 0.1
	_step(full)
	for k in 6 if left > 0.25 else 0:    # (a clip as short as the fade into it: in short steps alone)
		_step(full, left / 6.0)
	for k in 40:
		if not two[0].player.is_playing():
			return true
		_step(full)
	return false


## held for `n` steps
func _lie(full: bool, n: int) -> void:
	var was := [asked[0], threw[0], threw[1]]
	for k in n:
		_step(full)
	lain += n
	held_asked += asked[0] - was[0]
	held_threw[0] += threw[0] - was[1]
	held_threw[1] += threw[1] - was[2]


## the verdict on a case, the next one begun
func _judge(name: String, good := true, detail := "") -> void:
	ok(name + ": it stands as with the player advanced", good and apart == "", apart if apart != "" else detail)
	ok(name + ": its player is left alone", lain > 0 and held_asked == 0 and held_threw[0] == 0 and held_threw[1] == lain,
		"%d steps held; it worked out %d poses and threw its tracks away %d times, the other %d" % [lain, held_asked, held_threw[0], held_threw[1]])
	lain = 0
	held_asked = 0
	held_threw = [0, 0]
	apart = ""


# ---- the cases

## every clip there is, whether it plays once or not: a host may hold any
func _every(who: String, full: bool) -> void:
	_stand(full)
	var clips := two[0].player.get_animation_list()
	for clip in clips:
		_both(func(g: KCharFigure) -> void:
			g.play(clip)
			g.stay_at_end())
		_lie(full, 2)
	_judge("%s: laid down at once at the end of each of %d clips" % [who, clips.size()], clips.size() > 100)


## each that plays once, and the falls, come to by itself and stayed in; with an axe in both hands in one of three
func _played(who: String, full: bool) -> void:
	var once := FALLS.filter(func(n: String) -> bool: return two[0].player.has_animation(n))
	for c: Dictionary in two[0].skel["clips"]:
		if c.get("loop", true) == false and two[0].player.has_animation(String(c["name"])) and not c["name"] in once:
			once.append(String(c["name"]))
	var ended := 0
	for k in once.size():
		_both(func(g: KCharFigure) -> void: g.hold({"R": "axe", "both": true} if k % 3 == 0 else {}))
		_stand(full)
		_begin(once[k])
		if _to_the_end(full):
			ended += 1
			_lie(full, 4)
	_both(func(g: KCharFigure) -> void: g.hold({}))
	_judge("%s: stayed in at the end of %d clips that play once" % [who, once.size()], ended == once.size() and ended > 100, "%d ended" % ended)


## a clip that ends before the fade into it is over: the fade goes on over the held pose, to its own end
func _fading(who: String, full: bool) -> void:
	var fading := 0
	var short := Array(two[0].player.get_animation_list()).filter(func(n: String) -> bool: return two[0].player.get_animation(n).length < 0.2)
	for clip: String in short:
		_stand(full)
		_begin(clip)
		_to_the_end(full)
		for k in 30:
			fading += 1 if two[0]._fade != null else 0
			_lie(full, 1)
	_judge("%s: a fade still on as the clip ends (%s)" % [who, ", ".join(short)], fading >= 5 and two[0]._fade == null, "%d held steps in a fade" % fading)


## down for a second, then up again, and down once more, seen from near and from afar by turns
func _up(who: String, full: bool) -> void:
	var ended := 0
	_stand(full)
	for n: int in [60, 10]:
		_begin("knock_down")
		ended += 1 if _to_the_end(full) else 0
		_lie(full, n)
		for k in 12 if n == 10 else 0:
			_lie(k % 2 == 0, 1)
		_both(func(g: KCharFigure) -> void:
			g.looping = "idle"
			g.play("ual_get_up"))
		for k in 40:
			_step(full, DT if k < 30 else 0.5)
	_judge("%s: down, up again and down once more" % who, ended == 2 and two[0]._clip == "idle")


## what a host may do with the player of one who lies there: the figure has to go on from it as it did
func _hosts(who: String, full: bool) -> void:
	var len := two[0].player.get_animation("knock_down").length
	var does := {
		"taken back into the clip": func(g: KCharFigure) -> void: g.player.seek(len - 0.3, true),
		"put past its end": func(g: KCharFigure) -> void: g.player.seek(len + 1.0),
		"given another clip": func(g: KCharFigure) -> void: g.player.play("attack", 0.0),
		"given the same one again": func(g: KCharFigure) -> void: g.player.play("knock_down", 0.0),
		"run backwards": func(g: KCharFigure) -> void: g.player.speed_scale = -1.0,
		"the clip set to loop": func(g: KCharFigure) -> void: g._loops(g.player.get_animation("knock_down"), true),
	}
	if not full:                         # (the passes of a step in full ask a stopped player for its place, and it complains)
		does["stopped"] = func(g: KCharFigure) -> void: g.player.stop()
		does["stopped, its pose kept"] = func(g: KCharFigure) -> void: g.player.stop(true)
	var bad := PackedStringArray()
	for what: String in does:
		_stand(full)
		_begin("knock_down")
		_to_the_end(full)
		_lie(full, 3)
		_both(does[what])
		for k in 30:
			_step(full)
		_both(func(g: KCharFigure) -> void: g.player.speed_scale = 1.0)
		if apart != "":
			bad.append("%s: %s" % [what, apart])
		apart = ""
	apart = "; ".join(bad)
	_judge("%s: %s" % [who, ", ".join(does.keys())])
	_stand(full)
	_begin("knock_down")
	_to_the_end(full)
	_both(func(g: KCharFigure) -> void: g.player.speed_scale = 0.0)
	_lie(full, 5)
	_both(func(g: KCharFigure) -> void: g.player.speed_scale = 1.0)
	_judge("%s: frozen as it lies" % who)


## the time of a step, held and moving, the median of 200
func _cost(who: String, full: bool) -> void:
	var ms := []
	for g in two:
		for clip: String in ["idle", "knock_down"]:
			g.looping = "idle"
			g.play("idle")
			for k in 30:
				g._process(DT)
			if clip != "idle":
				g.play(clip)
				g.stay_at_end()
				for k in 30:
					g._process(DT)
			var each := PackedInt64Array()
			for k in 200:
				var t := Time.get_ticks_usec()
				if full:
					g._process(DT)
				else:
					g.step_crowd_lod(DT, true)
				each.append(Time.get_ticks_usec() - t)
			each.sort()
			ms.append(each[100] / 1000.0)
	ok("%s: a held step costs about what a moving one does" % who, ms[1] <= DEARER * ms[0],
		"%.3f ms, moving %.3f; with the player advanced %.3f, moving %.3f" % [ms[1], ms[0], ms[3], ms[2]])
