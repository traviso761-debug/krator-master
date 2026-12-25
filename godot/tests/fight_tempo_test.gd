extends SceneTree
## A fight keeps its owner's time (krator/combat/kcombat_director.gd), headless:
##   <godot> --headless --path godot --script res://tests/fight_tempo_test.gd
## Whoever owns a fight ticks it, once a frame, and nothing else does. The other fight tests step theirs in a loop inside one frame, so
## they cannot see what goes on between the steps. Here real frames pass: a director nobody ticks; a party fight
## (krator/party/kparty_combat.gd) stepped once a frame, then not at all (a paused scene); and the vault under Oidong, broken open
## (oidong/ov_monastery_vault.gd). Until 2026-12-24 the party fights ran at double speed, the vault's brains at three times and its
## clips at four. PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const Vault := preload("res://oidong/ov_monastery_vault.gd")
const STEP := 1.0 / 60.0
const FRAMES := 40

var fails := 0
var passes := 0
var frame := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run()


func _process(_dt: float) -> bool:
	frame += 1
	if frame > 20 * FRAMES:
		print("FAIL  the run stopped on a script error")
		quit(1)
	return false


## the engine's own frames, with real time between them; `step` is called once in each (without it nobody steps anything)
func let_pass(step: Callable = Callable()) -> void:
	for i in range(FRAMES):
		await process_frame
		OS.delay_msec(3)
		if step.is_valid():
			step.call()


## a fighter who stands and does nothing: how long he has stood is the time the fight has given him
func idler(dir: KCombatDirector, id: String) -> KCombatBrain:
	var b := KCombatBrain.new().setup(id, KCombatStats.new(), dir.links, dir)
	dir.add_child(b)
	dir.register_fighter(b)
	return b


func beast(key: String, at: Vector3) -> KCombatCreature:
	var c := KCombatCreature.new()
	c._take(KCombatBestiary.fauna(key), Node3D.new(), null, "idle", "walk", func(_x: float, _z: float) -> float: return 0.0)
	root.add_child(c)
	c.position = at
	return c


func _run() -> void:
	await process_frame
	# ---- a director, and nobody to tick it
	var dir := KCombatDirector.new()
	root.add_child(dir)
	var struck := idler(dir, "struck")
	var ex := dir.begin_exchange(idler(dir, "striker"), struck, "spear_thrust", "hit")
	await let_pass()
	ok("a director nobody ticks stands still, and its strike with it", float(ex["elapsed"]) == 0.0 and struck.state_time == 0.0,
		"the strike %.3f s on, the one it is for %.3f s" % [ex["elapsed"], struck.state_time])
	dir.queue_free()

	# ---- a party fight (too far apart to meet), stepped once a frame
	var fight := PartyCombat.new()
	root.add_child(fight)
	fight.setup(null, false)
	fight.add_creature(beast("horse", Vector3.ZERO), "party")
	fight.add_creature(beast("mule", Vector3(90.0, 0.0, 0.0)), "foe")
	var d := fight.director as KCombatDirector
	var clock := idler(d, "clock")
	var blow := d.begin_exchange(idler(d, "striker"), idler(d, "struck"), "spear_thrust", "hit")
	var t := [0.0, -1.0]                                  # how long it has been stepped, and how long when the blow landed
	d.exchange_contact.connect(func(e: Dictionary, _report: Dictionary) -> void:
		if int(e["id"]) == int(blow["id"]):
			t[1] = t[0])
	await let_pass(func() -> void:
		t[0] += STEP
		fight.step(STEP))
	ok("a party fight goes on by what it is stepped, and no more", absf(clock.state_time - t[0]) < 0.001, "%.3f s in %.3f s" % [clock.state_time, t[0]])
	ok("a strike in it lands at its own time", absf(t[1] - float(blow["contact_t"])) <= STEP + 0.001, "at %.3f s, its time %.3f s" % [t[1], blow["contact_t"]])
	var was := clock.state_time
	await let_pass()
	ok("with nobody to step it (a paused scene) it stands still", clock.state_time == was, "%.3f s on" % (clock.state_time - was))
	fight.queue_free()

	# ---- the vault under Oidong, broken open, and nobody near
	if KratorSimCrowd.has_character_pieces():
		var hall := Node3D.new()
		root.add_child(hall)
		var vault: RefCounted = Vault.new()
		vault.call("build", hall)
		vault.call("set_procrastinator_intact", false)
		await let_pass(func() -> void: vault.call("update", STEP))
		var want := STEP * FRAMES
		var brain_off := 0.0
		var clip_off := 0.0
		var said := ""
		for ent: Dictionary in vault.get("entities"):
			var b := ent["combat_brain"] as KCombatBrain
			var fig := ent["fig"] as KCharFigure
			var clip_t := fig.player.current_animation_position / fig.cadence
			brain_off = maxf(brain_off, absf(b.state_time - want))
			clip_off = maxf(clip_off, absf(clip_t - want))
			said = "the last of %d: its brain %.3f s, its clip %.3f s, in %.3f s" % [(vault.get("entities") as Array).size(), b.state_time, clip_t, want]
		ok("the vault's brains go on by what the vault is stepped, and no more", said != "" and brain_off < 0.001, said)
		ok("... and so do the clips they play", said != "" and clip_off < 0.001, said)
	else:
		print("SKIP  the vault's hostiles are not here: no character pieces in this checkout")

	print("FIGHT_TEMPO ", "PASS" if fails == 0 else "FAIL", " %d/%d" % [passes, passes + fails])
	quit(1 if fails > 0 else 0)
