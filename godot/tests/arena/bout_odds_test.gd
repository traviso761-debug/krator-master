extends SceneTree
## The Thunderdome's cards come out about as the show means them to (KArenaPlan.roll_winner's odds), fought headless with the
## arena's own gladiators, arms, skills, edge and ring:
##   <godot> --headless --path godot --script res://tests/arena/bout_odds_test.gd [-- <card,card> <fights> <first draw>]
## All eight cards at 40 fights take about ten minutes; split them over two runs. Checks per card: side a wins as often as is
## meant, give or take what so many fights leave to chance (2.6 standard errors) and SLACK; no draws. And a condemned man's
## hands are empty, whatever his people's draw would have put in them.
## Needs the character records and the rigged beasts; a weapon counts by its record, so its model may be missing.

const Plan := preload("res://arena/arena_plan.gd")
const DT := 0.05
const SLACK := 0.06
const SURE := 2.6

var fails := 0
var passes := 0
var spawner: KratorCaravanSpawner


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


## one bout of this card, fought out: "party", "foe" or "" (a draw); "?" if a fighter is missing
func _bout(card: Dictionary, sd: int, armed: PackedStringArray) -> String:
	var pit := (load("res://thunderdome_arena.gd") as GDScript).new() as Node3D
	var plan := Plan.new(5610)
	plan.card = card
	pit.set("plan", plan)
	var list: Array = pit.get("fighters")
	var missing := false
	for s in 2:
		var kinds: Array = card["a" if s == 0 else "b"]
		for i in kinds.size():
			var kind := String(kinds[i])
			var spec: Dictionary = Plan.KINDS[kind]
			var at := Vector3((-1.0 if s == 0 else 1.0) * (3.2 + 0.4 * float(i % 2)), 0.0, (float(i) - float(kinds.size() - 1) * 0.5) * 2.2)
			var n: Node3D = null
			if spec.has("fauna"):
				n = KCombatCreature.fauna(spawner, String(spec["fauna"]), _flat)
				if n != null:
					pit.add_child(n)
			else:
				n = pit.call("_gladiator", kind, String(spec.get("tier", "")), at, 7000 + sd * 13 + i * 3 + s * 50)
				if n != null:
					(n.get("fig") as KCharFigure).cloth = false
					var held: Variant = ((n.get("fig") as KCharFigure).held as Dictionary).get("R")
					if kind == "unarmed" and held != null:
						armed.append(str(held))
			if n == null:
				missing = true
				continue
			n.position = at
			list.append({"node": n, "side": "party" if s == 0 else "foe", "kind": kind, "home": "W", "creature": n is KCombatCreature})
	if missing:
		pit.free()
		return "?"
	seed(sd)
	pit.call("_start_fight")
	var combat := pit.get("combat") as Node
	(combat.get("director") as KCombatDirector).rng.seed = sd
	var over := [""]
	combat.connect("fight_over", func(w: String) -> void: over[0] = w)
	var t := 0.0
	while t < Plan.FIGHT_MAX_S and over[0] == "":
		combat.call("step", DT)
		t += DT
	pit.free()
	return over[0]


func _run() -> void:
	await process_frame
	spawner = KratorCaravanSpawner.new()
	root.add_child(spawner)
	var a := OS.get_cmdline_user_args()
	var only: PackedStringArray = a[0].split(",") if a.size() > 0 else PackedStringArray()
	var n := int(a[1]) if a.size() > 1 else 40
	var from := int(a[2]) if a.size() > 2 else 301
	var armed := PackedStringArray()
	var condemned := false
	for card: Dictionary in Plan.CARDS:
		var key := String(card["key"])
		if not only.is_empty() and not only.has(key):
			continue
		condemned = condemned or (card["a"] + card["b"]).has("unarmed")
		var won := {"party": 0, "foe": 0, "": 0, "?": 0}
		for sd in range(from, from + n):
			var w := _bout(card, sd, armed)
			won[w] = int(won[w]) + 1
		var wa := pow(Plan.side_str(card["a"]), 1.6)
		var wb := pow(Plan.side_str(card["b"]), 1.6)
		var want := wa / (wa + wb)
		var got := float(won["party"]) / float(n)
		ok("%s: %s against %s come out as the show means" % [key, card["a"], card["b"]], won["?"] == 0 and absf(got - want) <= SLACK + SURE * sqrt(want * (1.0 - want) / float(n)),
			"side a wins %.0f%% of %d, meant %.0f%%" % [got * 100.0, n, want * 100.0])
		ok("%s: no draws" % key, won[""] == 0, str(won[""]))
	if condemned:
		ok("a condemned man's hands are empty", armed.is_empty(), ", ".join(armed.slice(0, 5)))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
