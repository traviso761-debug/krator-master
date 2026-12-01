extends SceneTree
## The party at a fight (krator/party/kparty_combat.gd, krator/combat/kcombat_ai.gd; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/party_combat_test.gd
## The twin sisters in the yard, raiders in at the gate, and nobody at the keys: the autopilots close, strike and
## defend, somebody goes down, the fight ends. Then the player's orders: attack that one, hold here. PASS or FAIL per
## check; any FAIL exits 1.
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var f := 0
var fails := 0
var passes := 0
var said: Array = []
var downs: Array = []
var overs: Array = []
var crowd_worst := 99.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


## the yard's own frame, without its camera: the party, then the fight
func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


func ai_of(m: Node3D) -> KCombatAI:
	return (combat.call("fighter", m) as Dictionary).get("ai") as KCombatAI


func brain_of(m: Node3D) -> KCombatBrain:
	return (combat.call("fighter", m) as Dictionary).get("brain") as KCombatBrain


func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		print("FAIL  the run stopped on a script error")
		quit(1)
		return true
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here: no character pieces in this checkout")
		quit(0)
		return true
	combat.connect("said", func(t: String): said.append(t))
	combat.connect("fighter_down", func(m: Node3D, _by: Node3D, zone: String): downs.append([m, zone]))
	combat.connect("fight_over", func(w: String): overs.append(w))
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]

	# ---- peace: the party is its own, nothing of the fight on it
	run(0.5)
	ok("before any foe, nobody is enlisted", (combat.get("fighters") as Array).is_empty() and not (kira.get("pose_by") as Callable).is_valid())

	# ---- a raid, and nobody at the keys
	var raiders: Array = yard.call("raid", 3, 12.0, 0.7)
	ok("three raiders stand at the gate, each a fighter with its own head", raiders.size() == 3 and (combat.get("fighters") as Array).size() == 5,
		"%d raiders, %d fighters" % [raiders.size(), (combat.get("fighters") as Array).size()])
	if raiders.size() < 3:
		quit(1)
		return true
	ok("the sisters are enlisted with them, armed as they stand", ai_of(kira) != null and ai_of(kira).style == "sword" and brain_of(kira).idle_clip == "ual_sword_idle",
		"style %s, guard %s" % [ai_of(kira).style if ai_of(kira) != null else "-", brain_of(kira).idle_clip if brain_of(kira) != null else "-"])
	ok("each knows strikes it can make", ai_of(kira).moves().size() >= 3 and ai_of(raiders[0]).moves().size() >= 3,
		"sister %d, raider %d" % [ai_of(kira).moves().size(), ai_of(raiders[0]).moves().size()])
	var start_gap := flat(raiders[0].call("feet"), kira.call("feet"))
	run(1.0)
	ok("the raiders come on", flat(raiders[0].call("feet"), kira.call("feet")) < start_gap - 1.0 and bool(raiders[0].get("moving")),
		"%.1f m -> %.1f m" % [start_gap, flat(raiders[0].call("feet"), kira.call("feet"))])
	ok("a fight is on, and a fighter stands in her guard, posed by her brain", bool(combat.get("fighting")) and brain_of(kiri).drive_figure
		and (kiri.get("fig") as KCharFigure)._clip in ["ual_sword_idle", "combat_idle", "idle", "walk", "run"], str((kiri.get("fig") as KCharFigure)._clip))
	var t_first := run(30.0, func() -> bool: return int(combat.get("exchanges")) >= 1)
	ok("blows are traded with nobody at the keys", int(combat.get("exchanges")) >= 1, "first after %.1f s" % (t_first + 1.0))
	var t_fight := run(240.0, func() -> bool:
		for a_v: Variant in combat.get("fighters") as Array:
			for b_v: Variant in combat.get("fighters") as Array:
				var fa: Dictionary = a_v
				var fb: Dictionary = b_v
				if fa != fb and str(fa["side"]) == str(fb["side"]) and not (fa["ai"] as KCombatAI).out and not (fb["ai"] as KCombatAI).out:
					crowd_worst = minf(crowd_worst, flat((fa["member"] as Node3D).call("feet"), (fb["member"] as Node3D).call("feet")))
		return not overs.is_empty())
	var struck_p := 0
	var struck_f := 0
	for fv: Variant in combat.get("fighters") as Array:
		var fd: Dictionary = fv
		if str(fd["side"]) == "party":
			struck_p += (fd["ai"] as KCombatAI).attacks
		else:
			struck_f += (fd["ai"] as KCombatAI).attacks
	ok("nobody stands on a comrade", crowd_worst >= 0.5, "nearest two of a side %.2f m apart at their closest" % crowd_worst)
	ok("both sides strike of their own accord", struck_p >= 2 and struck_f >= 2, "the sisters %d, the raiders %d" % [struck_p, struck_f])
	ok("the fight comes to an end", overs.size() == 1, "%s after %.0f s, %d exchanges, %d down" % [str(overs), t_fight, int(combat.get("exchanges")), downs.size()])
	ok("somebody went down, and was said to", downs.size() >= 2 and said.size() >= downs.size(), "%d down; said: %s" % [downs.size(), str(said.slice(0, 4))])
	var lost: Array = combat.call("standing", "foe" if (not overs.is_empty() and str(overs[0]) == "party") else "party")
	ok("the losing side has nobody standing", lost.is_empty(), str(lost.size()))
	# nobody is left hung in a strike that will never land, or walking where they lie
	var stuck := PackedStringArray()
	var wandering := PackedStringArray()
	run(3.0)
	for fv2: Variant in combat.get("fighters") as Array:
		var fd2: Dictionary = fv2
		var br := fd2["brain"] as KCombatBrain
		var m2 := fd2["member"] as Node3D
		if not (fd2["ai"] as KCombatAI).out and br.state != KCombatBrain.State.IDLE:
			stuck.append("%s %d" % [str(m2.get("who")), int(br.state)])
		var p: Vector3 = m2.call("feet")
		if is_nan(p.x) or absf(p.x) > 40.0 or absf(p.z) > 40.0 or ((fd2["ai"] as KCombatAI).out and bool(m2.get("moving"))):
			wandering.append(str(m2.get("who")))
	ok("after it, the standing are at rest and the fallen lie still", stuck.is_empty() and wandering.is_empty(), "stuck %s, astray %s" % [str(stuck), str(wandering)])
	var winners: Array = combat.call("standing", str(overs[0]) if not overs.is_empty() else "party")
	if not winners.is_empty() and str(overs[0]) == "party":
		var w: Node3D = winners[0]
		ok("the fight over, a sister is her own again", not brain_of(w).drive_figure and (w.get("fig") as KCharFigure)._clip in ["idle", str(w.get("_idle"))],
			str((w.get("fig") as KCharFigure)._clip))
	var down_fig_ok := true
	for d_v: Variant in downs:
		var dm: Node3D = (d_v as Array)[0]
		if not ai_of(dm).out or brain_of(dm).state != KCombatBrain.State.DOWNED:
			down_fig_ok = false
	ok("the fallen stay down", down_fig_ok)

	# ---- orders: a second raid, the clock stopped while they are given
	var alive: Array = combat.call("standing", "party")
	if alive.size() >= 1:
		var raid2: Array = yard.call("raid", 2, 13.0, 0.45)
		var her: Node3D = alive[0]
		party.call("select", her)
		var far_one: Node3D = raid2[1] if flat(raid2[1].call("feet"), her.call("feet")) > flat(raid2[0].call("feet"), her.call("feet")) else raid2[0]
		# as the player gives it: a right click on him
		var o: Vector3 = (far_one.call("feet") as Vector3) + Vector3(0.2, 9.0, 0.3)
		var d: Vector3 = ((far_one.call("feet") as Vector3) + Vector3(0, 1.0, 0) - o).normalized()
		ok("the pointer on a raider says who he is and what a click does", str(combat.call("hover", o, d)).contains("attack") and str(combat.call("hover", o, d)).contains(str(far_one.get("who"))),
			str(combat.call("hover", o, d)).replace("\n", " / "))
		ok("a right click on him is taken as an attack order", bool(combat.call("click", o, d, true, false)) and ai_of(her).ordered == ai_of(far_one))
		run(0.6)
		ok("she goes for the one she was sent at, not the nearer", ai_of(her).target == ai_of(far_one), str(ai_of(her).target.label if ai_of(her).target != null else "nobody"))
		# a place to hold: she walks there though a raider is on her, and fights from it
		var post := Vector3(-9.0, 0.0, -9.0)
		party.call("order_move", post)
		combat.call("note_move", party.get("selected"))
		ok("sent to a place, she is marching and seeks no fight", ai_of(her).marching and ai_of(her).ordered == null and ai_of(her).post != null)
		run(0.4)
		ok("... and walks", bool(her.get("moving")) or brain_of(her).state != KCombatBrain.State.IDLE, "state %d" % int(brain_of(her).state))
		var t_hold := run(120.0, func() -> bool: return (combat.call("standing", "foe") as Array).is_empty() or (combat.call("standing", "party") as Array).is_empty())
		ok("the second fight ends too", (combat.call("standing", "foe") as Array).is_empty() or (combat.call("standing", "party") as Array).is_empty(), "%.0f s" % t_hold)
		if not ai_of(her).out:
			run(8.0)
			ok("one who holds ends at her post", flat(her.call("feet"), ai_of(her).post if ai_of(her).post != null else post) < HOLD_NEAR or ai_of(her).post == null,
				"%.1f m from it" % flat(her.call("feet"), post))
	# the clock stopped: nothing moves
	var dir := combat.get("director") as KCombatDirector
	var raid3: Array = yard.call("raid", 1, 14.0, 0.4)
	run(0.3)
	dir.set_tactical_pause(true)
	var at0: Vector3 = raid3[0].call("feet")
	for i in range(20):
		combat.call("step", 0.05)
	ok("the clock stopped, a raider stands where he was", flat(at0, raid3[0].call("feet")) < 0.001)
	dir.set_tactical_pause(false)
	run(1.0)
	ok("... and on again he comes", flat(at0, raid3[0].call("feet")) > 0.5 or brain_of(raid3[0]).state != KCombatBrain.State.IDLE)

	print("party_combat_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


const HOLD_NEAR := 5.0
