extends SceneTree
## The arena's bouts, fought over and over by the arena's own fighters (thunderdome_arena.gd `_spawn_fighters`, `_start_fight`,
## `_step_fight`), each on its own dice, sixty steps a second, no waiting. Checks:
##   on every card of arena/arena_plan.gd nobody leaves the pit, or the fighting circle but by a blow that throws them; nobody runs, however
##   low their nerve; and a bout is won when one side is all down, which hardly any is not before its time is up. A man thrown at the
##   pit's wall is held by it. Faults: without the circle and the wall the fight with the beetle wanders out of the pit; without the
##   rule on nerve a champion runs;
##   a bout whose time is up with both sides standing is over: nobody strikes any more, and all of them leave by their own gates, one who
##   is still at the end of a blow when the others go too. Fault: not called off, they fight on;
##   on the beast bout ("one man, two beasts") the card's `skill` reaches its man in the fight and nobody else, and he wins some and loses
##   most (the plan's own odds for it, `roll_winner`, are one in four). Fault: a man who fights worse than his plain skill never wins.
##   <godot> --headless --path godot --script res://tests/arena/bout_odds_test.gd
## '--' --card=<key> fights any card and prints what came of it, no checks: a card's odds are set by this. --bouts=<n>, --from=<n> (other
## dice), --skill=<k> (side a's, instead of the card's own).

const Plan := preload("res://arena/arena_plan.gd")
const STEP := 1.0 / 60.0
const THROWN := 2.0                # as far out of the fighting circle as a hard knock lays a man who stood at its edge

var fails := 0
var passes := 0
var arena: Node3D = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	arena = (load("res://thunderdome_arena.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(arena)
	await process_frame
	arena.set("paused", true)                       # (its show stands still: the bouts are stepped here)
	var opt := {"card": "", "bouts": "24", "from": "1", "skill": ""}
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		if kv.size() == 2 and opt.has(kv[0]):
			opt[kv[0]] = kv[1]
	if opt["card"] != "":
		var c := _card(opt["card"])
		if opt["skill"] != "":
			c["skill"] = {"a": float(opt["skill"])}
		await _fight(c, int(opt["from"]), int(opt["bouts"]))
		quit(0)
		return
	await _checks()
	print("SUMMARY bout_odds passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _checks() -> void:
	# every card: nobody leaves, by the wall or by running
	var all := {"n": 0, "far": 0.0, "ran": 0, "draw": 0, "left": 0}
	var beasts := {}
	for c: Dictionary in Plan.CARDS:
		var got := await _fight(c, 1, 20 if c["key"] == "swarm" else 2)
		if c["key"] == "swarm":
			beasts = got
		all["far"] = maxf(all["far"], got["far"])
		for k: String in ["n", "ran", "draw", "left"]:
			all[k] += got[k]
	ok("on every card the fighters stay in the fighting circle, but for a blow that throws them, and so in the pit",
		all["far"] < Plan.FIGHT_R + THROWN, "at most %.1f m from the middle in %d bouts" % [all["far"], all["n"]])
	ok("nobody runs", all["ran"] == 0, "in %d of them" % all["ran"])
	ok("a bout is won when one side is all down, and hardly any runs out of time first", all["left"] == 0 and all["draw"] * 10 <= all["n"],
		"in %d somebody of the beaten side was still up; %d undecided" % [all["left"], all["draw"]])
	var loose := await _fight(_card("shell"), 1, 1, false)
	ok("without the circle and the wall a fight wanders out of the pit (fault)", loose["far"] > Plan.PIT_R, "%.1f m from the middle" % loose["far"])
	var free := await _fight(_card("two_on_one"), 1, 1, false)
	ok("without the rule on nerve a beaten champion runs (fault)", free["ran"] == 1)
	_enter(_card("duel"), 1)
	var stopped := _thrown(true)
	var gone := _thrown(false)
	ok("a man thrown at the wall is held by it, every part of him", stopped <= Plan.WALL_IN, "%.2f m from the middle" % stopped)
	ok("without it he goes through (fault)", gone > Plan.PIT_R + 1.0, "%.2f m" % gone)
	var stop := _time_up(true)
	var on := _time_up(false)
	ok("a bout whose time is up with both sides standing is over: nobody strikes any more, and all leave by their own gates",
		stop[0] == 0 and stop[1] == 3 and stop[2] == 3, "%d strikes, %d of %d are out" % [stop[0], stop[2], stop[1]])
	ok("not called off, they fight on (fault)", on[0] > 0, "%d strikes" % on[0])

	# the beast bout: its odds
	var card := _card("swarm")
	var man := _made(card)
	var other := _made(_card("two_on_one"))
	var own := float(arena.call("_skills", "champion")["melee_atk"])
	var beetle := float((KCombatBestiary.FAMILIES["armoured"]["skills"] as Dictionary)["melee_atk"])
	ok("the beast bout's man fights at the card's own skill, the beasts at the bestiary's",
		is_equal_approx(man["champion"].melee_attack, own * float(card["skill"]["a"])) and is_equal_approx(man["beetle"].melee_attack, beetle), "%.1f, his own %.1f" % [man["champion"].melee_attack, own])
	ok("the champion of another card is as he was", is_equal_approx(other["champion"].melee_attack, own))
	var odds := pow(Plan.side_str(card["a"]), 1.6) / (pow(Plan.side_str(card["a"]), 1.6) + pow(Plan.side_str(card["b"]), 1.6))
	ok("he wins some of the beast bouts, and at most half", beasts["a"] >= 1 and beasts["a"] * 2 <= beasts["n"], "%d of %d; the plan's odds are %.0f%%" % [beasts["a"], beasts["n"], odds * 100.0])
	card["skill"] = {"a": 0.8}
	var weak := await _fight(card, 1, 6)
	ok("at 0.8 of his plain skill he never does (fault)", weak["a"] == 0, "%d of %d" % [weak["a"], weak["n"]])


## the beast bout by the show's own steps, its time up two seconds in, its man then a second longer at the end of a blow than they all
## salute: [strikes thrown from one second after that on, how many were still up then, how many of those crossed the wall's line in their
## own gate], sixteen seconds of it. Not `called` off: their sides are kept
func _time_up(called: bool) -> Array:
	_enter(_card("swarm"), 1)
	var plan := arena.get("plan") as KArenaPlan
	plan.t = Plan.FIGHT_MAX_S * plan.pace - 2.0
	var all: Array = (arena.get("combat").get("fighters") as Array).duplicate()
	var sides: Array = all.map(func(r: Dictionary) -> String: return r["side"])
	var thrown := func() -> int: return all.reduce(func(n: int, r: Dictionary) -> int: return n + int(r["ai"].attacks), 0)
	var before := 0
	var up: Array = []
	var gone := {}
	arena.set("paused", false)
	for i in 18 * 30:
		var on := plan.phase == "fight"
		arena.call("_process", 1.0 / 30.0)
		if on and plan.phase != "fight":
			(all[0]["brain"] as KCombatBrain)._set_state(KCombatBrain.State.RECOVERY, float(arena.get("SALUTE_S")) + 1.0)
		if plan.phase != "fight" and not called:
			for k in all.size():
				all[k]["side"] = sides[k]
				all[k]["ai"].side = sides[k]
		if i == 3 * 30:
			before = thrown.call()
			up = (arena.get("fighters") as Array).filter(func(f: Dictionary) -> bool: return not arena.call("_is_down", f["node"]))
		for f: Dictionary in up:
			var at := (f["node"] as Node3D).position
			if not gone.has(f["node"]) and Vector2(at.x, at.z).length() > Plan.PIT_R:
				gone[f["node"]] = at.distance_to(Plan.gate_pos(f["home"], Plan.PIT_R)) < 1.0
	arena.set("paused", true)
	return [int(thrown.call()) - before, up.size(), gone.values().count(true)]


func _card(key: String) -> Dictionary:
	for c: Dictionary in Plan.CARDS:
		if c["key"] == key:
			return c.duplicate(true)
	push_error("no card " + key)
	return {}


## the stats a card's fighters start with, by kind
func _made(card: Dictionary) -> Dictionary:
	_enter(card, 1)
	var out := {}
	for r: Dictionary in arena.get("combat").get("fighters"):
		for f: Dictionary in arena.get("fighters"):
			if f["node"] == r["member"]:
				out[f["kind"]] = r["stats"]
	return out


## a card's fighters on their marks and the fight begun, on the dice of bout `n`. (In the show every bout's director starts from the
## same dice, and each head's are hashed off its name: here each bout has its own, so that many of them say what the odds are.) They
## face the way they walked in: two beasts put down side by side facing nowhere start in each other's way, and lose more than they do
func _enter(card: Dictionary, n: int) -> void:
	var plan: RefCounted = arena.get("plan")
	plan.set("card", card)
	plan.set("phase", "fight")
	plan.set("n_bouts", n)
	seed(n * 7919)
	arena.call("_spawn_fighters", card)
	for f: Dictionary in arena.get("fighters"):
		var way: Array = f["node"].get("path")
		if way.size() > 1:
			var leg: Vector3 = way[-1] - way[-2]
			(f["node"] as Node3D).position = way[-1]
			f["node"].set("yaw", atan2(leg.x, leg.z))
		f["node"].call("stop")
	arena.call("_start_fight")
	var fight: Node = arena.get("combat")
	(fight.get("director").get("rng") as RandomNumberGenerator).seed = n * 104729
	for r: Dictionary in fight.get("fighters"):
		(r["ai"].get("_rng") as RandomNumberGenerator).seed = hash("%s|%d" % [r["ai"].get("label"), n])


## `bouts` of a card, one after another: who won how many; in how many somebody ran, or of the beaten side was still up at the end; and
## how far from the pit's middle anybody's body came. Not `kept`: as the fight engine has it, without the circle, the wall or the rule on
## nerve, and with bodies that are not solid (they shove one another about)
func _fight(card: Dictionary, from: int, bouts: int, kept: bool = true) -> Dictionary:
	var got := {"n": bouts, "a": 0, "b": 0, "draw": 0, "ran": 0, "left": 0, "far": 0.0}
	var lengths: Array = []
	for n in range(from, from + bouts):
		_enter(card, n)
		var fight: Node = arena.get("combat")
		var all: Array = (fight.get("fighters") as Array).duplicate()
		if not kept:
			fight.set("solid", false)
			fight.set("routs", true)
			for r: Dictionary in all:
				r["ai"].bounds = Callable()
				r["stats"].cornered = false
		var ran := false
		var won := ["draw"]
		fight.connect("fight_over", func(w: String) -> void: won[0] = "a" if w == "party" else "b")
		var t := 0.0
		while t < Plan.FIGHT_MAX_S and won[0] == "draw":
			if kept:
				arena.call("_step_fight", STEP)
			else:
				fight.call("step", STEP)
			arena.call("_step_bars", STEP)
			t += STEP
			for r: Dictionary in all:
				ran = ran or r["stats"].routed
				got["far"] = maxf(got["far"], _far(r["member"]))
		got[won[0]] += 1
		got["ran"] += int(ran)
		got["left"] += int(won[0] != "draw" and all.any(func(r: Dictionary) -> bool: return r["side"] != ("party" if won[0] == "a" else "foe") and not r["ai"].out))
		lengths.append(t)
		await process_frame                             # (the last bout's fighters are let go of)
	lengths.sort()
	print("BOUTS %s, side a at %s of its skill%s: a won %d, b %d, undecided %d of %d; somebody ran in %d; at most %.1f m out; half were over in %.0f s, all in %.0f s" % [
		card["key"], (card.get("skill", {}) as Dictionary).get("a", 1.0), "" if kept else ", not kept in", got["a"], got["b"], got["draw"], bouts, got["ran"], got["far"],
		lengths[lengths.size() / 2], lengths[-1]])
	return got


## how far from the pit's middle a fighter's body reaches
static func _far(node: Node3D) -> float:
	var half: Vector3 = ((node as KCombatCreature).drawn_box().size if node is KCombatCreature else Vector3(0.6, 2.0, 0.6)) * 0.5
	var far := 0.0
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var c := node.position + Basis(Vector3.UP, node.rotation.y) * Vector3(half.x * k.x, 0, half.z * k.y)
		far = maxf(far, Vector2(c.x, c.z).length())
	return far


## the first man of the bout stood by the wall and thrown at it hard: how far from the pit's middle any part of him comes in two seconds
func _thrown(kept: bool) -> float:
	var node: Node3D = arena.get("fighters")[0]["node"]
	var fight: Node = arena.get("combat")
	node.call("place", Vector3(0, 0, Plan.PIT_R - 1.5))
	node.call("sync_holder")
	fight.call("_on_knocked", fight.get("by_member")[node]["brain"], Vector3(0, 0, 7.0))
	var body: KRagdoll = fight.get("ragdolls")[node]
	var far := 0.0
	for i in range(120):
		arena.call("_step_fight", STEP)
		if not kept:
			body.bounds = Callable()
		for p: Vector3 in body.pos.values():
			far = maxf(far, Vector2(p.x, p.z).length())
	body.stop()
	fight.get("ragdolls").erase(node)
	return far
