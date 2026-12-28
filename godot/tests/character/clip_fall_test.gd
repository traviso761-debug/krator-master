extends SceneTree
## A fighter who goes down, or joins a fight, costs the others of the body nothing (krator/party/kparty_combat.gd _down,
## unboard, enlist; character_lab.gd _install_combat_clips_on;
## krator/character/kchar_figure.gd play, plays_once, stay_in_clip), headless, some 20 s a body:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "clip fall test" -- \
##     godot --headless --path godot --script res://tests/character/clip_fall_test.gd
## The figures of a body play the clips of one library. A clip whose loop mode is set, even to what it was, has the player of
## each of them throw away the tracks it has read (AnimationMixer.caches_cleared), and in its next step it reads those of all
## 374 clips afresh: 12 ms for twenty who walk, where a step of theirs takes 0.3.
## Twenty of the crowd walk by, and two with a library of their own load (a party member with a face of its own), while one of
## either kind goes down in a fight by each of its falls (DEATH_CLIPS): killed; knocked out and come to again; killed in the
## seat of a walker and taken off it; and while others join it, one lying there. Then a whole fight, bare hands, three to a side. No player of theirs may throw its
## tracks away, their next step may not take longer than one with nobody down, and who fell has to stay down where the fall
## ends. And what a clip's record says: every one that plays once goes back to the loop, a clip pack's too.
## PASS or FAIL per check.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const BODIES := ["mpfb_male", "mpfb_female", "mpfb_giant"]
const DT := 1.0 / 60.0
const CROWD := 20
const OWN := 2
const DEARER := 4.0              # the step after a fall may take this many times one with nobody down (it took forty)
const SKILL := {"martial_arts": 60.0, "melee_atk": 55.0, "melee_def": 40.0, "dodge": 30.0, "toughness": 40.0}

var f := 0
var fails := 0
var passes := 0
var others: Array[KCharFigure] = []
var threw := 0                   # how often a player of theirs has thrown its tracks away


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
		for k in CROWD + OWN:
			var g := _figure(body, k >= CROWD)
			root.add_child(g)
			g.play("walk")
			g.player.caches_cleared.connect(func() -> void: threw += 1)
			others.append(g)
		for own: bool in [false, true]:
			_falls(body, own)
			_joins(body, own)
		_seat(body)
		_fight_out(body)
		_records(body)
		for g in others:
			g.free()
		others.clear()
	print("clip_fall_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 or passes == 0 else 0)
	return true


# ---- the figures and their fights

## of the crowd (KratorSimCrowd's library of the body), or with the library a figure loads for itself
func _figure(body: String, own: bool) -> KCharFigure:
	var g: KCharFigure = KCharFigure.new() if own else KratorSimCrowd.create_cached_figure(body)
	if own:
		g.crowd_lite = true
		g.load_body(KratorSimCrowd.CHAR_DIR, body)
	g.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(8800, g.kit, "beast_riders", "peasant", null)
	rec["hair"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	g.apply(rec)
	g.cloth = false
	return g


func _new_fight() -> Node:
	var c: Node = PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
	return c


func _fighter(c: Node, fig: KCharFigure, who: String, side: String, at: Vector3) -> KFightBody:
	var holder := Node3D.new()
	c.add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, who, func(_x: float, _z: float) -> float: return 0.0)
	c.add_child(b)
	c.add_body(b, side, 1.0, SKILL)
	return b


## a name whose bearer goes down by this clip (a fight has it by who one is)
func _name_for(clip: String) -> String:
	var k := 0
	while PartyCombat.DEATH_CLIPS[absi(hash("Fighter %d" % k)) % PartyCombat.DEATH_CLIPS.size()] != clip:
		k += 1
	return "Fighter %d" % k


func _run(c: Node, seconds: float) -> void:
	for k in roundi(seconds / DT):
		c.step(DT)


## a step of all the others, in ms
func _walk() -> float:
	var t := Time.get_ticks_usec()
	for g in others:
		g.step_crowd_lod(DT, true)
	return (Time.get_ticks_usec() - t) / 1000.0


func _median(ms: Array[float]) -> float:
	var a := ms.duplicate()
	a.sort()
	return a[a.size() / 2] if not a.is_empty() else 0.0


func _head(g: KCharFigure) -> float:
	return (g.skeleton.global_transform * g.skeleton.get_bone_global_pose(g.skeleton.find_bone("Head"))).origin.y


## what is wrong with how one who fell by this clip lies, or "": it is in the clip's last pose, or, a giant, whose clips go
## slower, where the time a fall is played for leaves it (cmu_fall_face_cut 0.13 s before its end)
func _not_down(g: KCharFigure, clip: String, stood: float) -> String:
	if g._clip != clip or g.looping != clip:
		return "%s, back to %s" % [g._clip, g.looping]
	var length := g.player.get_animation(clip).length
	if g.player.current_animation_position < minf(length, PartyCombat.FALL_S * g.cadence - DT):
		return "%s at %.2f of %.2f s" % [clip, g.player.current_animation_position, length]
	return "" if _head(g) < 0.35 * stood else "the head %.2f m up" % _head(g)


# ---- the cases

func _falls(body: String, own: bool) -> void:
	var who := "%s, %s" % [body, "a library of its own" if own else "of the crowd"]
	var dear: Array[float] = []
	var plain: Array[float] = []
	for clip: String in PartyCombat.DEATH_CLIPS:
		var c := _new_fight()
		var g := _figure(body, own)
		var b := _fighter(c, g, _name_for(clip), "party", Vector3.ZERO)
		var st: KCombatStats = c.fighter(b)["stats"]
		if not g.player.has_animation(clip):
			ok("%s: it has %s" % [who, clip], false)
			c.free()
			continue
		for k in 20:
			c.step(DT)
			var ms := _walk()
			if k >= 10:
				plain.append(ms)
		var stood := _head(g)
		# killed: the step it goes down in, the others' next one, and four seconds on (a fall is played for 1.7)
		threw = 0
		st.blood_pool = 0.0
		c.step(DT)
		var fell: String = g._clip
		dear.append(_walk())
		_run(c, 2.0)
		var lies := _not_down(g, clip, stood)
		var at := _head(g)
		_run(c, 2.0)
		ok("%s: killed, down by %s: no other's tracks thrown away" % [who, clip], fell == clip and threw == 0, "%d times; it went down by %s" % [threw, fell])
		ok("%s: ... and lies as it fell" % who, lies == "" and _not_down(g, clip, stood) == "" and _head(g) == at, lies if lies != "" else "the head %.2f m up, standing %.2f" % [at, stood])
		c.free()
		# knocked out by the pain, and come to as it goes
		c = _new_fight()
		g = _figure(body, own)
		b = _fighter(c, g, _name_for(clip), "party", Vector3.ZERO)
		st = c.fighter(b)["stats"]
		_run(c, 0.3)
		_walk()
		threw = 0
		st.pain = 2.0 * KCombatStats.KO_PAIN
		c.step(DT)
		fell = g._clip
		_run(c, 2.0)
		lies = _not_down(g, clip, stood)
		st.pain = 0.0
		_run(c, 8.0)
		ok("%s: knocked out by it and come to: no other's tracks thrown away" % who, fell == clip and threw == 0, "%d times; it went down by %s" % [threw, fell])
		ok("%s: ... it lay as it fell, and is up again" % who, lies == "" and not c.fighter(b)["ai"].out and g._clip == g.looping and _head(g) > 0.85 * stood,
			lies if lies != "" else "%s, the head %.2f m up" % [g._clip, _head(g)])
		c.free()
	ok("%s: the others' step after a fall takes no longer than one before it" % who, _median(dear) <= DEARER * _median(plain), "%.2f ms, before it %.2f" % [_median(dear), _median(plain)])


## three more take up the fight, one after another, where one lies already. (The first fighter of a body still costs a step: the
## fight's own clips go into the library then)
func _joins(body: String, own: bool) -> void:
	var who := "%s, %s" % [body, "a library of its own" if own else "of the crowd"]
	var c := _new_fight()
	var first := _figure(body, own)
	var b := _fighter(c, first, _name_for("knock_down"), "party", Vector3.ZERO)
	_run(c, 0.3)
	var stood := _head(first)
	(c.fighter(b)["stats"] as KCombatStats).blood_pool = 0.0
	_run(c, 2.0)
	var plain: Array[float] = []
	for k in 10:
		plain.append(_walk())
	threw = 0
	var dear: Array[float] = []
	for k in 3:
		_fighter(c, _figure(body, own), "Joins %d" % k, "party", Vector3(1.0 + k, 0.0, 0.0))
		dear.append(_walk())
	ok("%s: three more join the fight: no other's tracks thrown away" % who, threw == 0, "%d times" % threw)
	ok("%s: ... the others' step after it takes no longer than one before it" % who, _median(dear) <= DEARER * _median(plain), "%.2f ms, before it %.2f" % [_median(dear), _median(plain)])
	_run(c, 0.5)
	var lies := _not_down(first, "knock_down", stood)
	ok("%s: ... and the one who fell lies there still" % who, lies == "", lies)
	c.free()


## killed in the seat of a walker, and taken off it by another who wants the seat
func _seat(body: String) -> void:
	var c := _new_fight()
	var g := _figure(body, false)
	var b := _fighter(c, g, "Pilot", "party", Vector3(1.5, 0.0, 0.0))
	var w := KCombatCreature.new()
	c.add_child(w)
	w.crew = KMechCrew.attach(w, [{"id": "pilot", "role": "pilot", "at": [0.0, 1.2, 0.0], "board": [1.5, 0.0, 0.0]}], Vector3.ZERO)
	_run(c, 0.3)
	var stood := _head(g)
	var sat: String = c.board(b, w)
	w.crew.step(KMechCrew.CLIMB_S)
	_run(c, 0.5)
	_walk()
	threw = 0
	(c.fighter(b)["stats"] as KCombatStats).blood_pool = 0.0
	_run(c, 0.2)
	var off: bool = c.unboard(b)
	_run(c, 2.0)
	var lies := _not_down(g, "knock_down", stood)
	ok("%s: a pilot killed in the seat and taken off it: no other's tracks thrown away" % body, sat == "pilot" and off and threw == 0, "%d times" % threw)
	ok("%s: ... and lies beside the walker" % body, lies == "", lies)
	c.free()


## three to a side, bare hands (their strikes are clip packs' too), until one side is down
func _fight_out(body: String) -> void:
	var c := _new_fight()
	c.routs = false                      # (nobody runs)
	var all: Array[KFightBody] = []
	for k in 6:
		all.append(_fighter(c, _figure(body, false), "Bout %d" % k, "party" if k < 3 else "foe", Vector3(k % 3 - 1.0, 0.0, 1.0 if k < 3 else -1.0)))
	_run(c, DT)
	_walk()
	threw = 0
	var played := {}
	var t := 0.0
	while t < 240.0 and not (c.standing("party").is_empty() or c.standing("foe").is_empty()):
		c.step(0.05)
		t += 0.05
		for b in all:
			played[b.fig._clip] = true
	var down := all.filter(func(b: KFightBody) -> bool: return c.fighter(b)["ai"].out).size()
	var packs := played.keys().filter(func(n: String) -> bool: return _of_a_pack(others[0], n))
	ok("%s: a whole fight, three to a side: no other's tracks thrown away" % body, threw == 0 and down >= 3 and packs.size() >= 3,
		"%d times; %d down after %.0f s, %d clips played, of clip packs %s" % [threw, down, t, played.size(), ", ".join(packs)])
	c.free()


func _of_a_pack(g: KCharFigure, clip: String) -> bool:
	return g.clip_data.has(clip) and not g.skel["clips"].any(func(c: Dictionary) -> bool: return c["name"] == clip)


## what is said of a clip holds: one that plays once goes back to the loop at its end (sat down it goes on sitting, and up
## again standing: KSeats.THEN), one that loops is the loop. The body's own clip list says it, and a clip pack's record for
## the pack's clips
func _records(body: String) -> void:
	for own: bool in [false, true]:
		var who := "%s, %s" % [body, "a library of its own" if own else "of the crowd"]
		var g := others[CROWD if own else 0]
		var says := {}
		for clip in g.player.get_animation_list():
			says[clip] = g.clip_data.get(clip, {}).get("loop", true)
		for c: Dictionary in g.skel["clips"]:
			says[c["name"]] = c.get("loop", true)
		var wrong := PackedStringArray()
		var once := 0
		for clip in g.player.get_animation_list():
			g.play("walk")
			g.play(clip)
			var mode := g.player.get_animation(clip).loop_mode
			var then: String = (preload("res://krator/kseats.gd").THEN as Dictionary).get(clip, "walk")
			if (mode == Animation.LOOP_LINEAR) != says[clip] or g.looping != (clip if says[clip] else then):
				wrong.append(clip)
				continue
			if not says[clip] and _of_a_pack(g, clip):
				once += 1
				g.player.seek(g.player.get_animation(clip).length - 0.5 * DT)
				g.step_crowd_lod(DT, true)
				if g._clip != then:
					wrong.append(clip + " at its end")
		ok("%s: each clip loops or plays once as its record says" % who, wrong.is_empty() and once > 100, "%d of clip packs play once; wrong: %d %s" % [once, wrong.size(), ", ".join(wrong.slice(0, 5))])
	# and the count is good: a fall set to what it is has every one of them read its tracks afresh
	for k in 3:
		_walk()
	threw = 0
	var a := others[0].player.get_animation("knock_down")
	a.loop_mode = a.loop_mode
	var ms := _walk()
	ok("%s: NEG: a fall's loop mode set to what it is already throws them all away" % body, threw >= CROWD, "%d times, and the next step takes %.2f ms" % [threw, ms])
