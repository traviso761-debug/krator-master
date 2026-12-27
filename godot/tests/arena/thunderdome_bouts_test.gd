extends SceneTree
## The Thunderdome's bouts are fought out in its circle, headless:
##   <godot> --headless --path godot --script res://tests/arena/thunderdome_bouts_test.gd
##   ... '--' --cards=duel,noxii --bouts=1        only these cards' bouts (all eight, two of each, without)
## Until 2026-12-26 they got out through the pit's wall in two ways. A beast with a long reach and a man with a short one
## walked in step, it backing off as fast as he came on, and neither struck a blow until the plan called a draw. And one
## whose nerve broke ran until he had "fled the field", behind the stands. And those who fought a beast stood in it, their
## distance taken from its middle. So: first the two rules that ended the running, with beasts of the bestiary that need no
## model file (KCombatAI: pressed, it stands and strikes; KPartyCombat.enclose: a closed field, where one who breaks turns
## at bay); then the arena's own bouts, card by card, the beasts' bodies among them (SKIP without the character pieces).
## Each rule has its fault made again. PASS or FAIL per check; any FAIL exits 1.
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Plan := preload("res://arena/arena_plan.gd")
const LONG := "br_staghorn_beetle"       # 1.87 m from its middle to its horn's tip
const SHORT := "suevite_lynx"            # 0.69 to its nose; quicker on its feet than the beetle
const LONGER := 0.8                      # metres a beast's reach is lengthened by here: left alone, two beasts want one distance, and it is a man with a spear and one with a dagger who want two
const STEPS := [1.0 / 60.0, 1.0 / 30.0, 1.0 / 20.0]      # frames: a good one, the shots' own, a full house's
const R := 6.0                           # the closed field of the first half
const OUT := 0.02                        # metres past an edge that are only the sum's rounding
const WAS_LONG := 2.65                   # metres: how long the bestiary had the tiger when it was fought from its middle
var fails := 0
var passes := 0
var arena: Node3D = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func arg(key: String, other: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key):
			return a.trim_prefix("--%s=" % key)
	return other


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_in_step()
	_closed_field()
	await process_frame
	await _arena_bouts()
	print("SUMMARY thunderdome_bouts passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ---- two beasts, no model files ----

## the lynx (the party's) and the beetle (the foe's), `apart` metres off each other about the middle; `longer`: metres more
## of reach than the beetle has
func _pair(apart: float, longer: float = 0.0) -> Dictionary:
	var flat := func(_x: float, _z: float) -> float: return 0.0
	var combat: Node = KPartyCombat.new()
	root.add_child(combat)
	combat.call("setup", null, false)
	var g := {"combat": combat, "over": "", "said": [], "blows": 0, "t": 0.0, "far": 0.0}
	for side: String in ["party", "foe"]:
		var c := KCombatCreature.new()
		var spec := KCombatBestiary.fauna(SHORT if side == "party" else LONG)
		spec["reach"] = float(spec["reach"]) + (longer if side == "foe" else 0.0)
		c._take(spec, Node3D.new(), null, "idle", "walk", flat)
		root.add_child(c)
		c.position = Vector3(0.0, 0.0, apart * (-0.5 if side == "party" else 0.5))
		g[side] = combat.call("add_creature", c, side)
	combat.connect("fight_over", func(w: String) -> void: g["over"] = w)
	combat.connect("said", func(x: String) -> void: (g["said"] as Array).append(x))
	(combat.get("director") as KCombatDirector).exchange_contact.connect(func(_ex: Dictionary, _r: Dictionary) -> void: g["blows"] = int(g["blows"]) + 1)
	return g


func _r(f: Dictionary) -> float:
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	return Vector2(p.x, p.z).length()


## between their middles
func _apart(g: Dictionary) -> float:
	return KCombatAI._flat((g["party"]["ai"] as KCombatAI).pos(), (g["foe"]["ai"] as KCombatAI).pos())


## how far from the lynx's middle the beetle's strike wants its own
func _wants(g: Dictionary) -> float:
	return float(((g["foe"]["member"] as KCombatCreature).spec)["reach"]) + KCombatAI.girth_toward(g["party"]["member"], (g["foe"]["ai"] as KCombatAI).pos())


## stepped as a host does until `done` or for `seconds`; "far" is the furthest anybody has been from the middle
func _fight(g: Dictionary, step: float, seconds: float, done: Callable) -> void:
	var t1 := float(g["t"]) + seconds
	while float(g["t"]) < t1 and not bool(done.call()):
		(g["combat"] as Node).call("step", step)
		g["t"] = float(g["t"]) + step
		g["far"] = maxf(float(g["far"]), maxf(_r(g["party"]), _r(g["foe"])))


func _end(g: Dictionary) -> void:
	for side: String in ["party", "foe"]:
		((g[side] as Dictionary)["member"] as Node3D).queue_free()
	(g["combat"] as Node).queue_free()


func _heard(g: Dictionary, what: String) -> bool:
	return (g["said"] as Array).any(func(x: String) -> bool: return x.contains(what))


## a long reach closed on by a short one
func _in_step() -> void:
	var blow := func(g: Dictionary) -> bool: return int(g["blows"]) > 0
	var good := true
	var say: PackedStringArray = []
	for step: float in STEPS:
		var g := _pair(3.35, LONGER)
		_fight(g, step, 10.0, blow.bind(g))
		good = good and int(g["blows"]) > 0 and float(g["t"]) < 3.0 and float(g["far"]) < 4.0
		say.append("%.0f fps: %.1f s, %.1f m" % [1.0 / step, g["t"], g["far"]])
		_end(g)
	ok("a beast that is followed as it backs off stands and strikes", good, "the first blow after " + "; ".join(say))

	var locked := 0
	say.clear()
	for step: float in STEPS:
		var g := _pair(3.35, LONGER)
		(g["foe"]["ai"] as KCombatAI).give_s = INF
		_fight(g, step, 10.0, blow.bind(g))
		locked += int(int(g["blows"]) == 0 and float(g["far"]) > 10.0)
		say.append("%.0f fps: %d blows, %.1f m" % [1.0 / step, g["blows"], g["far"]])
		_end(g)
	ok("NEG: let back off for ever, the two walk away in step and no blow falls", locked > 0, "in 10 s " + "; ".join(say))

	# an enemy who does not follow: it takes its distance first, as it always did
	var h := _pair(2.0)
	(h["party"]["member"] as Node3D).set("manual", true)       # (the player's, whose hands are off the keys)
	var foe := h["foe"]["ai"] as KCombatAI
	_fight(h, 1.0 / 30.0, 5.0, func() -> bool: return foe.attacks > 0)
	var from := _apart(h)
	ok("from an enemy who stands still it steps back to the distance of its strike first", foe.attacks > 0 and from >= _wants(h) - KCombatAI.TOO_CLOSE - 0.1,
		"it struck from %.2f m, its strike wants %.2f" % [from, _wants(h)])
	_end(h)


## a field with an edge (KPartyCombat.enclose), and the same on open ground
func _closed_field() -> void:
	var over := func(g: Dictionary) -> bool: return String(g["over"]) != ""
	for closed: bool in [true, false]:
		# the lynx's nerve goes at the first blow's distance
		var g := _pair(3.1)
		var combat: Node = g["combat"]
		if closed:
			combat.call("enclose", Vector3.ZERO, R)
		var st := g["party"]["stats"] as KCombatStats
		KCombatMorale.shift(st, -200.0)
		_fight(g, 1.0 / 30.0, 12.0, func() -> bool: return not st.routed)
		var at := _r(g["party"])
		var t := float(g["t"])
		if closed:
			var edge := float(combat.call("_field_for", g["party"]["member"]))     # (short of R by what of its length sticks out)
			ok("in a closed field one whose nerve goes runs to the edge and turns at bay", not st.routed and _heard(g, "turns at bay") and at > edge - 0.35 and t < KCombatAI.BAY_S,
				"%.2f m out of %.2f, %.1f s after it broke" % [at, edge, t])
			_fight(g, 1.0 / 30.0, 60.0, over.bind(g))
			ok("... and the fight goes on to a fall, nobody past the edge", String(g["over"]) != "" and float(g["far"]) <= R + OUT, "%s, the furthest %.2f m out" % [g["over"], g["far"]])
		else:
			ok("NEG: on open ground it runs on", float(g["far"]) > R + 3.0, "%.1f m out" % g["far"])
		_end(g)

		# the beetle a raiding band of one, its heart gone under BAND_BREAK
		g = _pair(4.0)
		if closed:
			(g["combat"] as Node).call("enclose", Vector3.ZERO, R)
		g["foe"]["band"] = "raiders"
		(g["foe"]["stats"] as KCombatStats).morale = 20.0
		_fight(g, 1.0 / 30.0, 40.0, func() -> bool: return bool(over.call(g)) or _heard(g, "fled the field"))
		if closed:
			ok("no band breaks and flees a closed field", String(g["over"]) != "" and not _heard(g, "break and run") and not _heard(g, "fled the field"), "%s after %.1f s" % [g["over"], g["t"]])
		else:
			ok("NEG: on open ground it flees the field", _heard(g, "fled the field"), str((g["said"] as Array).slice(-2)))
		_end(g)

	# held to it against a blast, an order and its own feet, until the field is opened
	var w := _pair(8.0)
	var fight: Node = w["combat"]
	fight.call("enclose", Vector3.ZERO, R)
	var lynx := w["party"]["member"] as Node3D
	var ai := w["party"]["ai"] as KCombatAI
	(w["foe"]["ai"] as KCombatAI).manual = true
	(w["foe"]["member"] as Node3D).set("manual", true)
	_fight(w, 1.0 / 30.0, 0.1, func() -> bool: return false)
	(fight.get("director") as KCombatDirector).explode(Vector3.ZERO, 12.0, 0.0, "fire", 30.0)
	_fight(w, 1.0 / 30.0, 1.5, func() -> bool: return false)
	ok("a blast throws nobody over the edge", float(w["far"]) > 4.5 and float(w["far"]) <= R + OUT, "the furthest %.2f m out" % w["far"])
	ai.hold_at(Vector3(0.0, 0.0, -30.0))
	_fight(w, 1.0 / 30.0, 12.0, func() -> bool: return not ai.marching)
	ok("sent to a place outside, it goes as far as the edge and stands there", not ai.marching and _r(w["party"]) > R - 1.0 and float(w["far"]) <= R + OUT, "%.2f m out" % _r(w["party"]))
	ai.manual = true
	lynx.set("manual", true)
	for opened: bool in [false, true]:
		if opened:
			fight.call("open_field")
		lynx.call("go_to", [Vector3(0.0, 0.0, -20.0)])
		_fight(w, 1.0 / 30.0, 3.0, func() -> bool: return false)
		if opened:
			ok("the field opened, it walks out", _r(w["party"]) > R + 3.0, "%.1f m out" % _r(w["party"]))
		else:
			ok("walked at the edge by another hand, it is held", _r(w["party"]) <= R + OUT, "%.2f m out" % _r(w["party"]))
	_end(w)


# ---- the arena's bouts, by the scene's own clock ----

## somebody on his feet stands in the body of a beast on its own (as long, before and behind, and as wide as the bestiary
## has it, which creature_fight_test.gd holds against the rigs)
func _in_a_beast(fighters: Array) -> bool:
	for b_v: Variant in fighters:
		var b := (b_v as Dictionary)["member"] as KCombatCreature
		if b == null or not KCombatBestiary.BODY.has(b.pid) or ((b_v as Dictionary)["ai"] as KCombatAI).out:
			continue
		var body: Array = KCombatBestiary.BODY[b.pid]
		for m_v: Variant in fighters:
			var m: Node3D = (m_v as Dictionary)["member"]
			if m is KCombatCreature or ((m_v as Dictionary)["ai"] as KCombatAI).out:
				continue
			var p: Vector3 = b.global_transform.affine_inverse() * (m.call("feet") as Vector3)
			if Vector2(p.x / float(body[2]), p.z / float(body[0] if p.z > 0.0 else body[1])).length() < 1.0:
				return true
	return false


## bout `k` of a card from the gates to the walk out: {full (all of them came), over (who won, "draw"), t, far (one standing),
## lie (one fallen), left (who stood at the end), stay (of them, who is still in the pit ten seconds later and going
## nowhere), beasts (how many fight in it), in (seconds somebody stood in one)}. With a fault made again: "open" (no closed
## field, no end to stepping back), until somebody is through the wall; "middle" (a beast is fought from its middle)
func _bout(c: Dictionary, k: int, fault: String = "") -> Dictionary:
	var plan: Object = arena.get("plan")
	plan.set("next_card", c)
	plan.set("n_bouts", k - 1)
	plan.call("_begin_bout")
	var old := fault == "open"
	var out := {"full": false, "over": "", "t": 0.0, "far": 0.0, "lie": 0.0, "left": 0, "stay": 0, "beasts": 0, "in": 0.0}
	var combat: Node = null
	var late := false
	arena.set("paused", false)
	while String(plan.get("phase")) in ["enter", "fight", "after"] and not (old and float(out["far"]) > Plan.PIT_R):
		var was := String(plan.get("phase"))
		arena.call("_process", 1.0 / 30.0)
		var ph := String(plan.get("phase"))
		if was == "enter" and ph == "fight":
			combat = arena.get("combat")
			if combat == null:
				break                              # (nobody at all could be made)
			out["full"] = bool(plan.get("external_fights")) and (combat.get("fighters") as Array).size() == (c["a"] as Array).size() + (c["b"] as Array).size()
			for f_v: Variant in combat.get("fighters") as Array:
				var beast := (f_v as Dictionary)["member"] as KCombatCreature
				out["beasts"] = int(out["beasts"]) + int(beast != null)
				if beast != null and fault == "middle":
					# (his distance from its middle, and its own from half the length the bestiary gave it then)
					beast.spec["body"] = [0.2, 0.2, 0.2]
					for l: Dictionary in ((f_v as Dictionary)["ai"] as KCombatAI).moves():
						l["dist_m"] = WAS_LONG * 0.5 + 0.7
				if old:
					((f_v as Dictionary)["ai"] as KCombatAI).give_s = INF
			if old:
				combat.call("open_field")
				combat.set("routs", true)
		if ph == "fight" or (was == "fight" and ph == "after"):
			out["t"] = plan.get("t") if ph == "fight" else out["t"]
			out["in"] = float(out["in"]) + (1.0 / 30.0 if ph == "fight" and _in_a_beast(combat.get("fighters")) else 0.0)
			for f_v: Variant in combat.get("fighters") as Array:
				var key := "lie" if ((f_v as Dictionary)["ai"] as KCombatAI).out else "far"
				out[key] = maxf(float(out[key]), _r(f_v))
				out["left"] = int(out["left"]) + int(ph == "after" and key == "far")
		if ph == "after" and not late and float(plan.get("t")) > 2.5:
			# (a long last blow: whoever is left is still drawing back from it when the walk out is called)
			late = true
			for f_v: Variant in combat.get("fighters") as Array:
				if not ((f_v as Dictionary)["ai"] as KCombatAI).out:
					((f_v as Dictionary)["brain"] as KCombatBrain)._set_state(KCombatBrain.State.RECOVERY, 3.0)
	arena.set("paused", true)
	if fault != "" or combat == null:
		return out
	out["over"] = String(plan.get("winner"))
	for f_v: Variant in combat.get("fighters") as Array:
		var f: Dictionary = f_v
		out["stay"] = int(out["stay"]) + int(not (f["ai"] as KCombatAI).out and _r(f) < Plan.GATE_R and ((f["member"] as Node3D).get("path") as Array).is_empty())
	return out


func _arena_bouts() -> void:
	if not Crowd.has_character_pieces():
		print("SKIP  the arena's own bouts: no character pieces in this checkout")
		return
	arena = (load("res://thunderdome_arena.tscn") as PackedScene).instantiate() as Node3D
	arena.set("pool_max", 1)                       # (nobody to watch: a full house takes longer than the bouts)
	root.add_child(arena)
	for i in 4:
		await process_frame
	arena.set("paused", true)                      # (its show stands still: the bouts are asked for here)
	var only := arg("cards", "").split(",", false)
	var by_key := {}
	for c: Dictionary in Plan.CARDS:
		by_key[c["key"]] = c
	for key: String in by_key:
		if not only.is_empty() and not only.has(key):
			continue
		var full := true
		var ended := true
		var far := 0.0
		var lie := 0.0
		var left := 0
		var stay := 0
		var beasts := 0
		var inside := 0.0
		var time := 0.0
		var say: PackedStringArray = []
		for k in int(arg("bouts", "2")):
			var b := _bout(by_key[key], k)
			await process_frame                    # (the last bout's are let go)
			full = full and bool(b["full"])
			ended = ended and String(b["over"]) in ["a", "b"]
			far = maxf(far, float(b["far"]))
			lie = maxf(lie, float(b["lie"]))
			left += int(b["left"])
			stay += int(b["stay"])
			beasts += int(b["beasts"])
			inside += float(b["in"])
			time += float(b["t"])
			say.append("%s in %.1f s" % [b["over"], b["t"]])
		ok("%s, both sides are in the pit" % key, full)
		ok("%s, fought until a side is down" % key, ended, ", ".join(say))
		ok("%s, nobody leaves the circle, and the fallen lie inside the wall" % key, far > 0.0 and far <= Plan.FIGHT_R + OUT and lie <= Plan.WALL_IN - 0.3, "%.2f m out, the fallen %.2f" % [far, lie])
		if beasts > 0:
			ok("%s, nobody stands in a beast to fight it" % key, inside <= 0.02 * time, "%.1f of %.1f s" % [inside, time])
		ok("%s, the bout over, the ones left standing walk out by their gate" % key, left > 0 and stay == 0, "%d left standing, %d still in the pit and going nowhere" % [left, stay])
	# NEG: the old field's rules on the bouts that get out most with them. (Until 2026-12-26 the man against the beetle did
	# too: with his distance taken from its middle the two wanted distances a metre apart)
	var gone: PackedStringArray = []
	for key: String in ["two_on_one", "three_two"]:
		if not only.is_empty() and not only.has(key):
			continue
		var n := 0
		for k in 2:
			n += int(float(_bout(by_key[key], k, "open")["far"]) > Plan.PIT_R)
			await process_frame
		gone.append("%s: %d of 2 bouts out through the wall" % [key, n])
		ok("NEG: %s with the field open and no end to backing off gets out" % key, n > 0, gone[-1])
	# NEG: the distances between a man and the tiger as they were
	if only.is_empty() or only.has("noxii"):
		var o := _bout(by_key["noxii"], 0, "middle")
		await process_frame
		ok("NEG: by its middle and its box, the tiger is fought from in its head", float(o["in"]) > 0.3 * float(o["t"]), "%.1f of %.1f s" % [o["in"], o["t"]])
	arena.queue_free()
	await process_frame
