extends SceneTree
## A fight's pace against the game's clock, through real frames, headless:
##   <godot> --headless --path godot --script res://tests/fight_pace_test.gd
## The other fight tests step a fight by hand between two frames, so they cannot see something that also steps itself:
## until 2026-12-25 every fight in the running game went at twice its pace (KCombatDirector had a _process of its own
## beside KPartyCombat.step's tick, and a set_process(false) before add_child does not hold), and the monastery vault's
## freed beings at three times theirs. Here the frames go by as in the game: a party fight (kparty_combat.gd) stepped once
## a frame, then the vault (ov_monastery_vault.gd) updated once a frame. A fighter's clock goes as fast as the game's, a
## blow lands when its data say, what is not stepped stands still. These need no model files; the clips' own pace is
## checked where the character pieces are built (SKIP without). PASS or FAIL per check; any FAIL exits 1.
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KParty := preload("res://krator/party/kparty.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const Vault := preload("res://oidong/ov_monastery_vault.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const TOL := 0.05                # how far off 1 a pace may read (a frame at either end of a measure)
const MIN_FRAMES := 30           # one long frame proves nothing: something stepping itself shows from the next one on
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func near(pace: float, want: float) -> bool:
	return absf(pace - want) <= TOL * maxf(want, 1.0)


## real frames for `seconds` of the game's time, each one's own time handed to `each` as a host's _process is; returns the
## time that went by. It ends at the start of a frame `each` was not called in, so all that ran in the last one is counted
func frames(seconds: float, each: Callable) -> float:
	var t := 0.0
	var n := 0
	while t < seconds or n < MIN_FRAMES:
		await process_frame
		var dt := root.get_process_delta_time()
		each.call(dt)
		t += dt
		n += 1
	await process_frame
	return t


## how fast a brain's clock goes beside the game's (1: as fast), it standing in its guard all the while
func clock_pace(b: KCombatBrain, seconds: float, each: Callable) -> float:
	var t0 := b.state_time
	var t: float = await frames(seconds, each)
	return (b.state_time - t0) / t


## how fast a figure plays the clip it is in beside the game's clock (its own cadence taken out), the clip a loop
func clip_pace(fig: KCharFigure, seconds: float, each: Callable) -> float:
	var played := [0.0, fig.player.current_animation_position]
	var ln := fig.player.get_animation(fig._clip).length
	var t: float = await frames(seconds, func(dt: float) -> void:
		var p := fig.player.current_animation_position
		played[0] += fposmod(p - float(played[1]), ln)
		played[1] = p
		each.call(dt))
	played[0] += fposmod(fig.player.current_animation_position - float(played[1]), ln)
	return float(played[0]) / t / fig.cadence


## what a build has cost goes by: its long frame is no part of a measure, nor of a fight
func settle() -> void:
	for i: int in 4:
		await process_frame


func _initialize() -> void:
	_run()


func _run() -> void:
	await _party_fight()
	await _vault()
	print("fight_pace_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ---- the party's fight ----

func _party_fight() -> void:
	var flat := func(_x: float, _z: float) -> float: return 0.0
	var party: Node3D = KParty.new()
	party.set("ground_y", flat)
	party.set_meta("stepped_by_host", true)
	root.add_child(party)
	var combat: Node = KPartyCombat.new()
	root.add_child(combat)
	combat.call("setup", party, false)
	# two that fight without a model file: predatory plants (KCombatCreature.flora), rooted out of each other's reach
	var pair: Array = []
	for i: int in 2:
		var c := KCombatCreature.flora("numbthorn", Node3D.new(), flat)
		root.add_child(c)
		c.position = Vector3(0.0, 0.0, 30.0 * float(i))
		pair.append((combat.call("add_creature", c, "party" if i == 0 else "foe") as Dictionary)["brain"])
	var a: KCombatBrain = pair[0]
	var b: KCombatBrain = pair[1]
	var dir := combat.get("director") as KCombatDirector
	var host := func(dt: float) -> void:
		party.call("step", dt, Vector3.ZERO)
		combat.call("step", dt)
	await settle()
	await frames(0.1, host)
	ok("a fight is on, both on their guard", bool(combat.get("fighting")) and a.state == KCombatBrain.State.IDLE and b.state == KCombatBrain.State.IDLE)

	var p := await clock_pace(a, 1.0, host)
	ok("stepped once a frame, a fighter's clock goes as fast as the game's", near(p, 1.0), "x%.2f" % p)
	# a blow: from its start to its landing, by the game's clock, against what its data say (it lands in the first frame
	# past its time, so it can be late by that one frame and never early)
	var seen := {"t": 0.0, "at": -1.0, "long": 0.0}
	dir.exchange_contact.connect(func(_ex: Dictionary, _r: Dictionary) -> void: seen["at"] = seen["t"])
	var ex := dir.begin_exchange(a, b, String(((combat.call("fighter", a.actor_3d) as Dictionary)["ai"] as KCombatAI).moves()[0]["attack"]), "hit")
	var want := float(ex.get("contact_t", 0.0))
	await frames(want * 1.5, func(dt: float) -> void:
		seen["t"] = float(seen["t"]) + dt
		seen["long"] = maxf(float(seen["long"]), dt)
		host.call(dt))
	var late := float(seen["at"]) - want
	ok("a blow lands when its data say", want > 0.1 and late > -0.001 and late < float(seen["long"]) + 0.001, "%.2f s, its data %.2f s" % [seen["at"], want])
	# a host whose own clock stands (the yard's at II, an arena's pause) does not step its fight
	await frames(2.0, host)
	p = await clock_pace(a, 0.5, func(_dt: float) -> void: pass)
	ok("not stepped, the fight stands still", near(p, 0.0), "x%.2f" % p)
	# NEG: the fault itself, a director that is stepped by the frame as well as by its host
	var extra := func() -> void: dir.tick(root.get_process_delta_time())
	process_frame.connect(extra)
	p = await clock_pace(a, 0.5, host)
	process_frame.disconnect(extra)
	ok("NEG: a director stepped twice a frame reads as twice the pace", near(p, 2.0), "x%.2f" % p)

	# a member of the party, whose brain poses her figure while the fight is on
	var kira := {}
	for v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		if str((v as Dictionary).get("id", "")) == "pc_kira":
			kira = v
	if not Crowd.has_character_pieces() or kira.is_empty():
		print("SKIP  a fighter's clip against the game's clock: no character pieces in this checkout")
	else:
		var m: Node3D = party.call("add_member", kira, Vector3(-30.0, 0.0, 0.0), 0.0)
		var f: Dictionary = combat.call("enlist", m, "party")
		await settle()
		await frames(0.1, host)
		var fig := m.get("fig") as KCharFigure
		ok("a member in a fight is posed by her brain", (f["brain"] as KCombatBrain).drive_figure and fig.player.is_playing(), fig._clip)
		p = await clip_pace(fig, 1.0, host)
		ok("her clip plays as fast as the game's clock goes", near(p, 1.0), "%s x%.2f" % [fig._clip, p])
	combat.queue_free()
	party.queue_free()
	for br_v: Variant in pair:
		(br_v as KCombatBrain).actor_3d.queue_free()
	await process_frame


# ---- the monastery vault's freed beings ----

func _vault() -> void:
	var house := Node3D.new()
	root.add_child(house)
	var v: RefCounted = Vault.new()
	v.call("build", house)
	var beings: Array = v.get("entities")
	# one more, in the vault's own list as its seven are but with no body: it needs no model file
	var at := Node3D.new()
	house.add_child(at)
	var br := KCombatBrain.new()
	br.setup("bodiless", KCombatStats.new(), v.get("combat_links"), v.get("combat_director"))
	at.add_child(br)
	(v.get("combat_director") as KCombatDirector).register_fighter(br)
	beings.append({"id": "bodiless", "node": at, "combat_brain": br, "fig": null, "meshes": [], "temporal_frozen": true})
	var host := func(dt: float) -> void: v.call("update", dt)
	v.call("set_procrastinator_intact", true)
	await settle()
	var p := await clock_pace(br, 0.5, host)
	ok("the vault: held by the Procrastinator, a being's clock stands still", near(p, 0.0), "x%.2f" % p)
	v.call("set_procrastinator_intact", false)
	p = await clock_pace(br, 1.0, host)
	ok("the vault: freed, a being's clock goes as fast as the game's", near(p, 1.0), "x%.2f" % p)
	if beings.size() < 2:
		print("SKIP  a freed being's clip against the game's clock: no character pieces in this checkout")
	else:
		var fig := (beings[0] as Dictionary)["fig"] as KCharFigure
		p = await clip_pace(fig, 1.0, host)
		ok("the vault: a freed being's clip plays as fast as the game's clock goes", near(p, 1.0), "%s x%.2f" % [fig._clip, p])
	house.queue_free()
	await process_frame
