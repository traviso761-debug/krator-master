extends SceneTree
# A fight goes as fast as the game round it. Whoever holds one ticks its director once a step, and nothing in it runs by itself beside that: a blow
# lands as long after it is begun as it is meant to, a beast's jaws close when its clip has them closed, walking feet keep step with the ground, a
# game clock turned up takes the fight along, and while the game is paused the fight stands still. (The director used to run as a node of the scene
# as well as being ticked: every fight went at double speed, and on through a pause. A test that steps a fight by hand, with no frame of the game in
# between, does not see that. Here the frames really pass.) So too the guardians of Oidong's vault once they are let loose, and in the Thunderdome
# whoever is left standing when a bout is called a draw goes on breathing while the set is changed.
#   python tools/harness.py lock --lane auto --stall 60 --desc pace -- godot --headless --path godot --script res://tests/fight_pace_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female) and the rigged animals (data/vehicles/frontier_endemic_fauna_rigged.glb).
const KFight := preload("res://krator/party/kparty_combat.gd")
const Vault := preload("res://oidong/ov_monastery_vault.gd")
const Dome := preload("res://thunderdome_arena.tscn")
const OFF := 0.03                          # a clock may be this much of its speed out,
const STEP := 0.05                         # (a slow frame hands on no more than this, as in the scenes that have a fight)
const BLOW_OFF := STEP + 0.01              # a blow land so many seconds early or late,
const JAWS_OFF := 2.0 * STEP + 0.02        # and its clip be so many seconds from where it lands
const STIRS := 0.001                       # seconds a clock may go on in a pause
const FEW := 8                             # blows are enough to go by

var fails := 0
var passes := 0
var game_t := 0.0                          # the game's clock: seconds handed to what is watched
var clocks := {}                           # "what:whose" -> [seconds it went on, the game's seconds meanwhile]
var seen := {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _flat(_x: float, _z: float) -> float:
	return 0.0


# how far a clock has come since the last frame (`run` names what it counts: set back, or another blow or clip begun, that frame does not count)
func _note(what: String, now: float, run: String, dt: float, rate: float = 1.0) -> void:
	var was: Array = seen.get(what, [])
	seen[what] = [now, run]
	if was.is_empty() or was[1] != run or now < float(was[0]) or rate <= 0.0:
		return
	var c: Array = clocks.get(what, [0.0, 0.0])
	clocks[what] = [float(c[0]) + (now - float(was[0])) / rate, float(c[1]) + dt]


func _look(brains: Array, dt: float) -> void:
	for b_v: Variant in brains:
		var br := b_v as KCombatBrain
		if br == null or br.hitstop_remaining > 0.0:
			continue
		_note("clock:%d" % br.get_instance_id(), br.state_time, "%d %f" % [br.state, br.state_duration], dt)
		var fig := br.figure
		if fig == null or not fig.player.is_playing():
			continue
		var striking := br.state in [KCombatBrain.State.WINDUP, KCombatBrain.State.ACTIVE, KCombatBrain.State.RECOVERY]
		# (whoever is on his legs goes at the rate his way over the ground asks for: kcombat_brain.gd legs_rate, KCharStride.step)
		var rate := br.legs_rate if br.legs_rate > 0.0 and fig._clip in ["walk", "run"] else fig.player.speed_scale
		_note(("feet:%d" if fig._clip in ["walk", "run"] else "clip:%d") % br.get_instance_id(), fig.player.current_animation_position, fig._clip, dt,
			rate * fig.cadence * (br.stance_cadence_mult() if striking else 1.0))


# so many seconds of the game, frame after frame: `step` is what the keeper of a fight does with each
func _play(secs: float, brains: Callable, step: Callable) -> void:
	clocks.clear()
	seen.clear()
	var t := 0.0
	var gone := 0.0
	while t < secs:
		await process_frame
		# (looked at a frame later: by then the nodes of the scene have done what they do of themselves in it)
		_look(brains.call(), gone)
		gone = minf(root.get_process_delta_time(), STEP)
		step.call(gone)
		game_t += gone
		t += gone


# what they came to: every clock of the kind together, against the game's
func _speed(kind: String) -> Array:
	var s := 0.0
	var g := 0.0
	var n := 0
	for k: String in clocks:
		if k.begins_with(kind + ":") and float(clocks[k][1]) > 0.0:
			s += float(clocks[k][0])
			g += float(clocks[k][1])
			n += 1
	return [s / g if g > 0.0 else NAN, n, s]


func _paced(name: String, kind: String, want: float = 1.0) -> void:
	var v := _speed(kind)
	ok(name, int(v[1]) > 0 and absf(float(v[0]) - want) <= OFF * want, "%.2f seconds to the game's one, %d of them" % [v[0], v[1]])


func _stands(name: String) -> void:
	var c := float(_speed("clock")[2])
	var f := float(_speed("clip")[2]) + float(_speed("feet")[2])
	ok(name, int(_speed("clock")[1]) > 0 and c <= STIRS and f <= STIRS, "%.3f s on their clocks, %.3f s of their clips" % [c, f])


func _person(fight: Node, body: String, who: String, side: String, at: Vector3) -> Node3D:
	if not FileAccess.file_exists("res://data/characters/pieces/%s/base.glb" % body):
		return null
	var fig := KratorSimCrowd.create_cached_figure(body)
	fig.apply({"hold": {"R": "sword"}})
	var holder := Node3D.new()
	root.add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, who, _flat)
	root.add_child(b)
	# (hard to put down: the fight is to last)
	fight.call("add_body", b, side, 1.0, {"melee_atk": 50.0, "melee_def": 50.0, "dodge": 30.0, "toughness": 100.0})
	return b


func _brains(fight: Node) -> Array:
	return (fight.get("fighters") as Array).filter(func(f: Dictionary) -> bool: return not (f["ai"] as KCombatAI).out).map(
		func(f: Dictionary) -> KCombatBrain: return f["brain"])


func _a_fight() -> void:
	var fight := KFight.new()
	root.add_child(fight)
	fight.call("setup", null, false)
	var dir := fight.get("director") as KCombatDirector
	dir.rng.seed = 11
	var folk := [_person(fight, "mpfb_male", "a man", "party", Vector3(-3.0, 0.0, 0.0)), _person(fight, "mpfb_female", "a woman", "foe", Vector3(3.0, 0.0, 0.0)),
		_person(fight, "mpfb_male", "another man", "party", Vector3(-2.0, 0.0, 30.0))].filter(func(p: Variant) -> bool: return p != null)
	var spawner := KratorCaravanSpawner.new()
	root.add_child(spawner)
	var beast := KCombatCreature.fauna(spawner, "suevite_lynx", _flat)
	ok("there are people and a beast to fight", folk.size() == 3 and beast != null, "%d people" % folk.size())
	if folk.size() < 3 or beast == null:
		return
	root.add_child(beast)
	beast.position = Vector3(2.0, 0.0, 30.0)
	fight.call("add_creature", beast, "foe")
	(folk[2] as Node3D).set("manual", true)       # (he does not strike back: one good blow is the end of a lynx)
	fight.set("routs", false)

	# how long after it is begun each blow lands, and how far its clip has come by then
	var begun := {}
	var late: Array = []
	var jaws: Array = []
	dir.exchange_started.connect(func(ex: Dictionary) -> void: begun[int(ex["id"])] = game_t)
	dir.exchange_contact.connect(func(ex: Dictionary, _report: Dictionary) -> void:
		if not begun.has(int(ex["id"])):
			return
		late.append(game_t - float(begun[int(ex["id"])]) - float(ex["contact_t"]))
		if ex["attacker"] == beast.brain and beast.ap != null and beast.ap.is_playing():
			jaws.append(beast.ap.current_animation_position - float(ex["contact_t"])))
	var all := func() -> Array: return _brains(fight)
	var step := func(dt: float) -> void: fight.call("step", dt)
	await _play(4.0, all, step)
	_paced("a fighter's clock goes with the game's", "clock")
	_paced("so do their blows and guards", "clip")
	_paced("and their feet, walking up to each other", "feet")
	while late.size() < FEW or jaws.size() < 2:
		var had := late.size() + jaws.size()
		await _play(4.0, all, step)
		if late.size() + jaws.size() == had:
			break
	var worst := 0.0
	for s: float in late:
		worst = s if absf(s) > absf(worst) else worst
	ok("a blow lands when it is meant to", late.size() >= FEW and absf(worst) <= BLOW_OFF, "%d blows, the worst %+.2f s" % [late.size(), worst])
	worst = 0.0
	for s: float in jaws:
		worst = s if absf(s) > absf(worst) else worst
	ok("a beast's bite lands where its clip has it", jaws.size() >= 2 and absf(worst) <= JAWS_OFF, "%d bites, the worst %+.2f s" % [jaws.size(), worst])

	await _play(0.6, all, func(_dt: float) -> void: pass)
	_stands("while its keeper is paused a fight stands still")

	# (the shared game clock, turned up as far as a fight may go)
	var clock := KGameClock.attach(root, {"hud": false})
	clock.set_level(clock.levels.find(2.0))
	await _play(2.0, all, func(dt: float) -> void: clock.advance(dt, step))
	_paced("with the game's clock at twice its speed the fight goes at twice", "clock", 2.0)
	clock.toggle_pause()
	await _play(0.6, all, func(dt: float) -> void: clock.advance(dt, step))
	_stands("with the game's clock stopped it stands still")
	clock.queue_free()
	fight.queue_free()
	for n: Node3D in folk + [beast]:
		n.queue_free()


func _the_vault() -> void:
	var place := Node3D.new()
	root.add_child(place)
	var vault := Vault.new()
	vault.build(place)
	var all := func() -> Array: return vault.entities.map(func(e: Dictionary) -> KCombatBrain: return e.get("combat_brain")).filter(
		func(b: Variant) -> bool: return b != null)
	vault.set_procrastinator_intact(false)
	# (nobody near: they stand where they were let loose)
	await _play(1.5, all, func(dt: float) -> void: vault.update(dt, Vector3(0.0, 400.0, 0.0)))
	_paced("the vault's guardians, let loose, go at the game's speed", "clock")
	_paced("so do their bodies", "clip")
	await _play(0.6, all, func(_dt: float) -> void: pass)
	_stands("while the vault is not stepped they stand still")
	place.queue_free()


# a bout nobody wins, in the Thunderdome itself (few in the stands; its frames given it by hand, a thirtieth of a second each)
func _a_draw() -> void:
	const DT := 1.0 / 30.0
	var dome := Dome.instantiate()
	dome.set("pool_max", 1)
	root.add_child(dome)
	dome.set_process(false)
	await process_frame
	var plan: KArenaPlan = dome.get("plan")
	plan.card = KArenaPlan.CARDS.filter(func(c: Dictionary) -> bool: return c["key"] == "duel")[0]
	plan.phase = "enter"
	plan.t = KArenaPlan.ENTER_S * plan.pace
	plan.take_events()
	dome.call("_spawn_fighters", plan.card)
	for f: Dictionary in dome.get("fighters"):
		(f["node"] as Node3D).position = ((f["node"] as Node3D).get("path") as Array).back()
	dome.call("_process", DT)
	var fight := dome.get("combat") as Node
	ok("a bout is on in the Thunderdome", plan.phase == "fight" and fight != null, plan.phase)
	if fight != null:
		for f: Dictionary in fight.get("fighters"):
			(f["ai"] as KCombatAI).manual = true
			(f["member"] as Node3D).set("manual", true)          # (nobody strikes)
		plan.t = KArenaPlan.FIGHT_MAX_S * plan.pace
		while plan.phase != "change":
			dome.call("_process", DT)
		clocks.clear()
		seen.clear()
		var figs := (fight.get("fighters") as Array).map(func(f: Dictionary) -> KCombatBrain: return f["brain"])
		for i in 60:
			_look(figs, DT)
			dome.call("_process", DT)
		ok("it is called a draw, with both on their feet", plan.winner == "draw" and _brains(fight).size() == 2, "%s, %d" % [plan.winner, _brains(fight).size()])
		var v := _speed("clip")
		ok("who is left standing goes on breathing while the set is changed", int(v[1]) == 2 and absf(float(v[0]) - 1.0) <= OFF,
			"%.2f seconds to the game's one, %d of them" % [v[0], v[1]])
	dome.queue_free()


func _run() -> void:
	await process_frame
	await _a_fight()
	await _the_vault()
	await _a_draw()
	await process_frame
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
