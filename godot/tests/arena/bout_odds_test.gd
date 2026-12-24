extends SceneTree
## How the arena's bouts come out: a card of arena/arena_plan.gd fought over and over by the arena's own fighters
## (thunderdome_arena.gd `_spawn_fighters`, `_start_fight`), each bout on its own dice, sixty steps a second, no waiting. Checks, on the
## beast bout ("one man, two beasts"):
##   its `skill` and `stands` reach its man in the fight and nobody else, and the champion of another card fights as he always did;
##   the man wins some of the bouts in the pit and loses most (the plan's own odds for it, `roll_winner`, are one in four), he never
##   runs, and no bout stalls until its time is up. Fault: without the two he runs, and never wins one in the pit.
##   <godot> --headless --path godot --script res://tests/arena/bout_odds_test.gd
## '--' --card=<key> fights any card and prints what came of it, no checks: a card's odds are set by this. --bouts=<n>, --from=<n> (other
## dice), --skill=<k> (side a's, instead of the card's own).

const Plan := preload("res://arena/arena_plan.gd")
const STEP := 1.0 / 60.0
const IN_PIT := Plan.PIT_R + 1.0                  # (nothing holds a fighter in the pit yet: one pressed into its wall is in it, one past it is not)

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
	var beasts := _card("swarm")
	var man := _made(beasts)
	var other := _made(_card("two_on_one"))
	var own := float(arena.call("_skills", "champion")["melee_atk"])
	var beetle := float((KCombatBestiary.FAMILIES["armoured"]["skills"] as Dictionary)["melee_atk"])
	ok("the beast bout's man fights at the card's own skill, and his nerve does not break",
		is_equal_approx(man["champion"].melee_attack, own * float(beasts["skill"]["a"])) and man["champion"].fearless, "%.1f, his own %.1f" % [man["champion"].melee_attack, own])
	ok("the beasts he meets are the bestiary's, nerve and all", is_equal_approx(man["beetle"].melee_attack, beetle) and not man["beetle"].fearless and not man["lizard"].fearless)
	ok("the champion of another card is as he was", is_equal_approx(other["champion"].melee_attack, own) and not other["champion"].fearless)

	var odds := pow(Plan.side_str(beasts["a"]), 1.6) / (pow(Plan.side_str(beasts["a"]), 1.6) + pow(Plan.side_str(beasts["b"]), 1.6))
	var got := await _fight(beasts, 1, 24)
	ok("the man wins some of the beast bouts in the pit, and loses most", got["a_in_pit"] >= 2 and got["a"] <= 12,
		"%d of %d, %d of them in the pit; the plan's odds are %.0f%%" % [got["a"], got["n"], got["a_in_pit"], odds * 100.0])
	ok("... and never runs", got["a_ran"] == 0, "%d" % got["a_ran"])
	ok("... and no bout stalls until its time is up", got["draw"] == 0, "%d" % got["draw"])
	beasts.erase("skill")
	beasts.erase("stands")
	var bare := await _fight(beasts, 1, 12)
	ok("without the card's skill and nerve he runs, and never wins one in the pit (fault)", bare["a_ran"] > 0 and bare["a_in_pit"] == 0,
		"ran in %d of %d, won %d in the pit and %d from outside it" % [bare["a_ran"], bare["n"], bare["a_in_pit"], bare["a"] - bare["a_in_pit"]])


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
## same dice, and each head's are hashed off its name: here each bout has its own, so that many of them say what the odds are)
func _enter(card: Dictionary, n: int) -> void:
	var plan: RefCounted = arena.get("plan")
	plan.set("card", card)
	plan.set("phase", "fight")
	plan.set("n_bouts", n)
	seed(n * 7919)
	arena.call("_spawn_fighters", card)
	for f: Dictionary in arena.get("fighters"):
		var way: Array = f["node"].get("path")
		if not way.is_empty():
			(f["node"] as Node3D).position = way[-1]
		f["node"].call("stop")
	arena.call("_start_fight")
	var fight: Node = arena.get("combat")
	(fight.get("director").get("rng") as RandomNumberGenerator).seed = n * 104729
	for r: Dictionary in fight.get("fighters"):
		(r["ai"].get("_rng") as RandomNumberGenerator).seed = hash("%s|%d" % [r["ai"].get("label"), n])


## `bouts` of a card, one after another: who won how many, how many of side a's wins were with somebody of it standing in the pit, and in
## how many bouts one of side a ran
func _fight(card: Dictionary, from: int, bouts: int) -> Dictionary:
	var got := {"n": bouts, "a": 0, "b": 0, "draw": 0, "a_in_pit": 0, "a_ran": 0}
	var lengths: Array = []
	for n in range(from, from + bouts):
		_enter(card, n)
		var fight: Node = arena.get("combat")
		var ours: Array = (fight.get("fighters") as Array).filter(func(r: Dictionary) -> bool: return r["side"] == "party")
		var ran := false
		var won := ["draw"]
		fight.connect("fight_over", func(w: String) -> void: won[0] = "a" if w == "party" else "b")
		var t := 0.0
		while t < Plan.FIGHT_MAX_S and won[0] == "draw":
			fight.call("step", STEP)
			arena.call("_step_bars", STEP)
			t += STEP
			for r: Dictionary in ours:
				ran = ran or r["stats"].routed
		var in_pit := false
		for f: Dictionary in arena.get("fighters"):
			var at := (f["node"] as Node3D).position
			in_pit = in_pit or f["side"] == "party" and not arena.call("_is_down", f["node"]) and Vector2(at.x, at.z).length() < IN_PIT
		got[won[0]] += 1
		got["a_in_pit"] += int(won[0] == "a" and in_pit)
		got["a_ran"] += int(ran)
		lengths.append(t)
		await process_frame                             # (the last bout's fighters are let go of)
	lengths.sort()
	print("BOUTS %s, side a at %s of its skill: a won %d (in the pit %d), b %d, undecided %d of %d; a ran in %d; half were over in %.0f s, all in %.0f s" % [
		card["key"], (card.get("skill", {}) as Dictionary).get("a", 1.0), got["a"], got["a_in_pit"], got["b"], got["draw"], bouts, got["a_ran"],
		lengths[lengths.size() / 2], lengths[-1]])
	return got
