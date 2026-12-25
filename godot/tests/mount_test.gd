extends SceneTree
## Riding in the Xanadu sphere (sub-session 06; the owner, 2026-12-05: a yak or a horse, hired at a town's stable or
## bought with money or Dagod's Tokens, fought from the saddle), headless:
##   <godot> --headless --path godot --script res://tests/mount_test.gd
## 1. The beasts: KMount makes a horse and a yak from the fauna rigs, each a fighter with a saddle and a girth.
## 2. The stable: at a town with one, hire (the days kept in the hire book) and buy (from the purse: units or Dagod's
##    Tokens); negatives: no stable away from a town, a purse too thin.
## 3. In the saddle: the rider sat and raised to the saddle, her legs held astride; the beast under her as she goes, at
##    travel.mount's pace (walk and run), its clip by its speed, her needs at the rider's labour; negative: on foot she
##    goes at her own pace.
## 4. Led: down from the saddle she stands beside it, and it follows her.
## 5. From the saddle: a band met on the road; the riders strike from the saddle (their legs held), foes on foot keep the
##    girth off, the beast stays under its rider; a beast struck down throws its rider, who fights on on foot; a rider struck
##    down falls from the saddle. A dead hired beast is marked lost in the book.
## 6. Back at a stable: the hired beasts given back; the ferry refuses a party with beasts.
## PASS or FAIL per check; any FAIL exits 1.

const XsTowns := preload("res://xsphere/xs_towns.gd")

var fails := 0
var passes := 0
var sp: Node3D = null
const DT := 1.0 / 30.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	sp = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sp)
	await process_frame
	await process_frame
	sp.set_process(false)
	(sp.get("game_mode") as KGameMode).set_game(true)
	_beasts()
	_stable()
	await _saddle()
	await _led()
	await _fight()
	_back()
	print("mount_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _xp() -> Node3D:
	return sp.get("xs_party") as Node3D


func _members() -> Array:
	return (_xp().get("party") as Node3D).get("members")


func _steps(sec: float) -> void:
	var t := 0.0
	while t < sec:
		_xp().call("step", DT)
		t += DT
		if int(t / DT) % 120 == 0:
			await process_frame


func _beasts() -> void:
	var xp := _xp()
	var party: Node3D = xp.get("party")
	for s: String in ["horse", "yak"]:
		var k := KMount.make(xp.call("_spawner"), s, Callable(xp, "ground_local"), party)
		ok("a %s made from its rig, a fighter with a saddle and a girth" % s, k != null and k.creature != null and k.creature.ap != null
			and k.creature.ap.has_animation("walk") and float(k.creature.girth) > 0.5 and float(k.spec["saddle_y"]) > 1.0,
			str(k.creature.ap.get_animation_list()) if k != null and k.creature != null and k.creature.ap != null else "none")
		if k != null:
			k.creature.queue_free()
	ok("negative: no riding spider in Xanadu's stables", KMount.make(xp.call("_spawner"), "riding_spider", Callable(xp, "ground_local"), party) == null)


func _stable() -> void:
	var xp := _xp()
	var here: Dictionary = xp.call("stable_here")
	ok("Erehwon has a stable", not here.is_empty() and str(here["name"]) == "Erehwon", str(here.get("name", "")))
	var ms := _members()
	var r: Dictionary = xp.call("hire_mount", "horse", ms[0])
	ok("the leader hires a horse and is in its saddle", bool(r["ok"]) and ms[0].get("mount") != null, str(r))
	var book: Array = xp.get("hire_book")
	ok("... its days kept in the hire book (owed, unpriced)", book.size() == 1 and str(book[0]["state"]) == "out" and str(book[0]["species"]) == "horse")
	var thin: Dictionary = xp.call("buy_mount", "yak", "units", ms[1])
	ok("negative: an empty purse buys no yak", not bool(thin["ok"]) and str(thin["why"]) == "not enough" and ms[1].get("mount") == null)
	(xp.get("purse") as Dictionary)["dagod_tokens"] = 5
	var y: Dictionary = xp.call("buy_mount", "yak", "dagod_tokens", ms[1])
	ok("bought with Dagod's Tokens: the yak is hers, the tokens spent", bool(y["ok"]) and ms[1].get("mount") != null
		and int((xp.get("purse") as Dictionary)["dagod_tokens"]) == 5 - int((XsParty_price("yak"))["dagod_tokens"]), str((xp.get("purse") as Dictionary)))
	ok("... not in the hire book", (xp.get("hire_book") as Array).size() == 1)
	# away from any town: no stable
	var lw: Vector3 = xp.call("leader_world")
	var e := XsTowns.find(sp.get("towns"), "Erehwon")
	var away := Vector3(lw.x + float(e["mount_r"]) * 3.0, 0.0, lw.z)
	var keep := (ms[2] as Node3D).position
	for m_v: Variant in ms:
		(m_v as Node3D).position += Vector3(float(e["mount_r"]) * 3.0, 0.0, 0.0)
	ok("negative: away from a town there is no stable, and nothing is hired", (xp.call("stable_here") as Dictionary).is_empty()
		and not bool((xp.call("hire_mount", "horse", ms[2]) as Dictionary)["ok"]))
	for m_v: Variant in ms:
		(m_v as Node3D).position -= Vector3(float(e["mount_r"]) * 3.0, 0.0, 0.0)
	ok("(back at Erehwon)", not (xp.call("stable_here") as Dictionary).is_empty() and (ms[2] as Node3D).position.distance_to(keep) < 0.01)
	var r3: Dictionary = xp.call("hire_mount", "horse", ms[2])
	ok("the guard hires a horse too", bool(r3["ok"]))


func XsParty_price(s: String) -> Dictionary:
	return _xp().call("mount_price", s) as Dictionary


func _saddle() -> void:
	var xp := _xp()
	var ms := _members()
	var m: Node3D = ms[0]
	var k := m.get("mount") as KMount
	var fig := m.get("fig") as KCharFigure
	ok("the rider is raised to the saddle and sat", absf(fig.position.y - (float(k.spec["saddle_y"]) - KMount.RIDER_SEAT)) < 0.001 and fig._clip == "sit", "%.2f %s" % [fig.position.y, fig._clip])
	ok("... her legs held astride", fig.seated_legs())
	# the march: the party sets out for the nearest town
	var e := XsTowns.find(sp.get("towns"), "Erehwon")
	var best: Dictionary = {}
	var bd := INF
	for r_v: Variant in sp.get("towns"):
		var r: Dictionary = r_v
		var d := (r["pin"] as Vector2).distance_to(e["pin"] as Vector2)
		if str(r["id"]) != str(e["id"]) and d < bd:
			bd = d
			best = r
	xp.call("travel_to", best)
	await _steps(1.0)
	var p0 := m.position
	await _steps(6.0)
	var went := Vector2(m.position.x - p0.x, m.position.z - p0.z).length() / 6.0
	var want := k.speed(true)
	ok("ridden, she goes at the horse's run (travel.mount run_ms)", absf(went - want) < want * 0.12 and absf(float(xp.call("travel_mps", m)) - want) < 0.01,
		"%.2f m/s, want %.2f" % [went, want])
	var foot: Node3D = null
	for m_v: Variant in ms:
		if (m_v as Node3D).get("mount") == null:
			foot = m_v
	ok("negative: (all three ride now; on foot the pace is the walker's own)", foot == null or float(xp.call("travel_mps", foot)) < want)
	var under := Vector2(k.creature.position.x - m.position.x, k.creature.position.z - m.position.z).length()
	ok("the horse stays under its rider as she goes", under < float(k.spec["saddle_z"]) + 0.3 and absf(k.creature.yaw - float(m.get("yaw"))) < 0.01, "%.2f m" % under)
	ok("... going at a trot or a run, not its walk", k.creature.move_clip in ["trot", "run"] and k.creature.moving, k.creature.move_clip)
	ok("her needs go by the rider's labour", str(xp.call("gait_of", m)) == "mount" and absf(float((xp.call("needs_ctx_of", "mount") as Dictionary)["labour"]) - float(KGamePace.LABOUR.get("mount", 0.15))) < 1e-6)
	xp.call("toggle_walk", true)
	await _steps(1.0)
	ok("R: the party walks, the horse at its walk", absf(float(xp.call("travel_mps", m)) - k.speed(false)) < 0.01 and absf(float(m.call("speed_now")) - k.speed(false)) < 0.05,
		"%.2f" % float(m.call("speed_now")))
	xp.call("toggle_walk", true)
	(xp.get("march") as Array).clear()
	xp.call("march_hold")
	await _steps(1.5)
	ok("halted, the horse stands", not k.creature.moving)


func _led() -> void:
	var xp := _xp()
	var ms := _members()
	var m: Node3D = ms[0]
	var k := m.get("mount") as KMount
	var n := int(xp.call("toggle_mount", [m]))
	ok("M: down from the saddle, she stands beside it on her own legs", n == 1 and m.get("mount") == null and not k.is_ridden()
		and absf((m.get("fig") as KCharFigure).position.y) < 0.001 and not (m.get("fig") as KCharFigure).seated_legs()
		and Vector2(m.position.x - k.creature.position.x, m.position.z - k.creature.position.z).length() < 1.6)
	var to := m.position + Vector3(0.0, 0.0, 25.0)
	m.call("go_to", [Vector3(to.x, float(xp.call("ground_local", to.x, to.z)), to.z)])
	await _steps(12.0)
	var d := Vector2(m.position.x - k.creature.position.x, m.position.z - k.creature.position.z).length()
	ok("led, the horse follows her", d < KMount.LEAD_BACK + KMount.LEAD_SIDE + 0.8, "%.1f m" % d)
	k.creature.position += Vector3(30.0, 0.0, 0.0)
	k.keeper = null
	var far := int(xp.call("toggle_mount", [m]))
	ok("negative: a beast 30 m off is not mounted", far == 0 and m.get("mount") == null)
	k.keeper = m
	k.creature.position -= Vector3(30.0, 0.0, 0.0)
	await _steps(0.5)
	ok("M again: back in the saddle", int(xp.call("toggle_mount", [m])) == 1 and m.get("mount") == k)


func _fight() -> void:
	var xp := _xp()
	var sim: Node = sp.get("world_sim")
	var ms := _members()
	var combat: Node = xp.get("combat")
	var enc: RefCounted = sim.get("encounters")
	var src: Dictionary = enc.call("source", "bf07_tin_skulls")
	var lw: Vector3 = xp.call("leader_world")
	var rec: Dictionary = enc.call("make", src, Vector2(lw.x, lw.z), int(sim.call("hour")))
	rec["n"] = 4
	var band: Array = xp.call("begin_fight", rec)
	ok("a band on the road, the beasts in the fight on the party's side", band.size() == 4
		and (xp.get("mounts") as Array).all(func(k: KMount) -> bool: return not (combat.call("fighter", k.creature) as Dictionary).is_empty()))
	ok("the beasts do not hold the field: three standing for the party, not six", (combat.call("standing", "party") as Array).size() == 3)
	var ended := [{}]
	xp.connect("fight_ended", func(r: Dictionary) -> void: ended[0] = r)
	var rider: Node3D = ms[0]
	var k0 := rider.get("mount") as KMount
	var seat_strike := false
	var worst_under := 0.0
	var nearest_foe := INF
	var near_why := ""
	var thrown_ok := false
	var fell_ok := false
	var t := 0.0
	var done_throw := false
	var done_fall := false
	while t < 150.0 and (ended[0] as Dictionary).is_empty():
		sim.call("step", DT)
		xp.call("step", DT)
		t += DT
		var f0: Dictionary = combat.call("fighter", rider)
		if k0.is_ridden() and not f0.is_empty():
			var br := f0["brain"] as KCombatBrain
			if br.state in [KCombatBrain.State.WINDUP, KCombatBrain.State.ACTIVE] and (rider.get("fig") as KCharFigure).seated_legs():
				seat_strike = true
			worst_under = maxf(worst_under, Vector2(k0.creature.position.x - rider.position.x, k0.creature.position.z - rider.position.z).length())
			for b_v: Variant in band:
				var b := b_v as Node3D
				var bf: Dictionary = combat.call("fighter", b) if is_instance_valid(b) else {}
				# (a foe on its feet: one knocked down by her blow may lie where it was thrown)
				if not bf.is_empty() and not (bf["ai"] as KCombatAI).out and (bf["brain"] as KCombatBrain).state != KCombatBrain.State.DOWNED:
					var bd := Vector2(b.position.x - rider.position.x, b.position.z - rider.position.z).length()
					if bd < nearest_foe:
						nearest_foe = bd
						var bai := bf["ai"] as KCombatAI
						near_why = "t %.1f, its state %s, its target %s, the rider's state %s, moving %s" % [t,
							KCombatBrain.State.keys()[(bf["brain"] as KCombatBrain).state], bai.target.label if bai.target != null else "none",
							KCombatBrain.State.keys()[br.state], str(b.get("moving"))]
		# after 12 s: the second rider's yak struck down (she is thrown and fights on); after 16 s the guard struck down
		# in her saddle (she falls from it)
		if t > 12.0 and not done_throw:
			done_throw = true
			var r1: Node3D = ms[1]
			var k1 := r1.get("mount") as KMount
			if k1 != null:
				combat.call("_down", combat.call("fighter", k1.creature), {}, "chest")
				var f1: Dictionary = combat.call("fighter", r1)
				thrown_ok = r1.get("mount") == null and not k1.is_ridden() and not (f1["ai"] as KCombatAI).out \
					and absf((r1.get("fig") as KCharFigure).position.y) < 0.001
		if t > 16.0 and not done_fall:
			done_fall = true
			var r2: Node3D = ms[2]
			var k2 := r2.get("mount") as KMount
			if k2 != null:
				combat.call("_down", combat.call("fighter", r2), {}, "head")
				fell_ok = r2.get("mount") == null and not k2.is_ridden() and not (k2.state()["down"] as bool)
		if int(t / DT) % 300 == 0:
			await process_frame
	ok("the leader struck from the saddle (her legs held through the strike)", seat_strike)
	ok("the horse stayed under her through the fight", worst_under < float(k0.spec["saddle_z"]) + 0.35, "%.2f m" % worst_under)
	ok("foes on foot kept the girth off her (no one stood inside the horse)", nearest_foe > float(k0.spec["girth"]) * 0.8, "%.2f m; %s" % [nearest_foe, near_why])
	ok("a yak struck down threw its rider, who fights on on foot", thrown_ok)
	ok("a rider struck down fell from the saddle (her horse left standing)", fell_ok)
	ok("the fight came to an end", not (ended[0] as Dictionary).is_empty(), "%.0f s" % t)
	# (the foes may kill a horse too: every beast that died is gone, a hired one marked lost in the book, the yak not in it)
	var book: Array = xp.get("hire_book")
	var alive: Array = (xp.get("mounts") as Array).map(func(k: KMount) -> String: return k.id)
	var yak_gone := not (xp.get("mounts") as Array).any(func(k: KMount) -> bool: return k.species == "yak")
	var book_ok := book.all(func(b: Dictionary) -> bool: return (str(b["state"]) == "out") == alive.has(str(b["id"])) and str(b["state"]) in ["out", "lost"])
	ok("the dead yak (the party's own) is gone and in no book; a horse the foes killed is marked lost", yak_gone and book_ok, "%s %s" % [str(alive), str(book)])
	ok("the living beasts let go by the fight", (xp.get("mounts") as Array).all(func(k: KMount) -> bool: return k.creature.brain == null))


func _back() -> void:
	var xp := _xp()
	# (the foes may have killed every hired horse: then she hires another, for there to be one the ferry can refuse and she can give back)
	if not (xp.get("mounts") as Array).any(func(k: KMount) -> bool: return k.hired):
		var r: Dictionary = xp.call("hire_mount", "horse", _members()[0])
		ok("(the hired horses all killed: another hired)", bool(r["ok"]), str(r))
	var g: Dictionary = xp.call("ride_board")
	ok("the ferry takes no beasts", not bool(g.get("ok", true)) and (str(g.get("why", "")) == "beasts with the party" or str(g.get("why", "")) in ["no transport in this world", "no quay here"]), str(g))
	var out := (xp.get("hire_book") as Array).filter(func(b: Dictionary) -> bool: return str(b["state"]) == "out").size()
	var n := int(xp.call("give_back"))
	var book: Array = xp.get("hire_book")
	ok("back at the stable: the hired horses still with the party given back, their days closed", n == out and n >= 1
		and book.all(func(b: Dictionary) -> bool: return str(b["state"]) in ["back", "lost"]) and (xp.get("mounts") as Array).is_empty(), "%d %s" % [n, str(book)])
	ok("nobody rides now", _members().all(func(m: Node3D) -> bool: return m.get("mount") == null))
