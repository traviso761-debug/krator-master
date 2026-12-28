extends "res://tests/esper_fight_end_test.gd"
## One who breaks and runs from a raid fought for real is let go (esper/es_fight.gd _let_go), headless:
##   <godot> --headless --path godot --script res://tests/esper_runaway_test.gd
## A raider whom lancers were sent at is made to run, and followed for LOOK_S. Nobody can fall. The lancers give him up out
## of reach and the fight stays by its target; before, they ran after him, all at one speed, till the fight's time limit.
## An order given from outside the fight (the player's) stands. PASS or FAIL per check; SKIP without the character pieces.

const LOOK_S := 30.0
const NEAR_M := 70.0             # as far from the raid's target as any of them may get: he stops 20 m from his last foe

var runner: KCombatAI = null
var chasers: Array = []
var kept_on: KCombatAI = null    # one sent at him again, as the player would
var broke_t := 0.0
var farthest := 0.0


func _ais(side: String) -> Array:
	var combat: Node = fight.get("combat")
	return (combat.call("standing", side) as Array).map(func(m: Node3D) -> KCombatAI: return (combat.call("fighter", m) as Dictionary)["ai"] as KCombatAI)


func _long() -> bool:
	_look()
	if runner == null:
		if t < 6.0:
			return false
		for r: KCombatAI in _ais("foe"):
			var on: Array = _ais("party").filter(func(a: KCombatAI) -> bool: return a.ordered == r)
			if on.size() > chasers.size():
				runner = r
				chasers = on
		ok("a raider has lancers sent at him", runner != null, "%d" % chasers.size())
		if runner == null:
			return _done()
		broke_t = t
	var st := runner.brain.stats
	st.morale = 0.0
	st.routed = true
	var tp: Vector2 = (sim.get("raid") as Dictionary)["target_pt"]
	for a: KCombatAI in _ais("party") + _ais("foe"):
		if a != kept_on and (kept_on == null or a != runner):
			farthest = maxf(farthest, Vector2(a.pos().x, a.pos().z).distance_to(tp))
	if t < broke_t + LOOK_S:
		return false
	if kept_on == null:
		ok("the lancers sent at him have let him go", chasers.all(func(a: KCombatAI) -> bool: return a.ordered != runner))
		ok("the fight stays by its target", farthest < NEAR_M, "the farthest got %.0f m from it in %.0f s" % [farthest, LOOK_S])
		kept_on = chasers[0]
		(fight.get("combat") as Node).call("order_attack", [kept_on.body], runner.body)
	if t < broke_t + LOOK_S + 3.0:
		return false
	ok("an order given from outside the fight stands", kept_on.ordered == runner)
	return _done()


func _done() -> bool:
	print("esper_runaway_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
