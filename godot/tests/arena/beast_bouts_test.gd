extends SceneTree
## The Thunderdome's bouts with a beast in them, fought out headless with the arena's own _start_fight (its skills, its ring):
##   <godot> --headless --path godot --script res://tests/arena/beast_bouts_test.gd
## Per card (a tiger, a pit lizard, a shell beetle, a beetle and a lizard), five fights each, checks:
##   each is decided before the show calls it a draw; nobody leaves the pit, thrown or on foot; a man who fights a beast
##   stands before it, not in it; blows are struck on both sides.
## The bout over, who is left walks out through the gate. Then a man thrown at the wall comes to rest inside it, and one who runs with his back to it stands again.
## Before 2026-12-26 the beetle backed off from whoever came near, as fast as he came, out through the wall and on till the draw.

const Plan := preload("res://arena/arena_plan.gd")
const DT := 0.05
const FIGHTS := 5
const IN_IT := 0.75            # nearer its middle than this share of its half length (across it, its half width): in the beast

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


func _node(kind: String, at: Vector3, sd: int) -> Node3D:
	var spec: Dictionary = Plan.KINDS[kind]
	if spec.has("fauna"):
		var c := KCombatCreature.fauna(spawner, String(spec["fauna"]), _flat)
		if c != null:
			root.add_child(c)
			c.position = at
		return c
	var fig := KratorSimCrowd.create_cached_figure("mpfb_male" if sd % 5 != 0 else "mpfb_female")
	fig.cloth = false
	var holder := Node3D.new()
	root.add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, "%s %d" % [kind, sd], _flat)
	root.add_child(b)
	return b


## a pit with this card's fighters on their marks, the gong struck
func _pit(card: Dictionary, sd: int) -> Node3D:
	var pit := (load("res://thunderdome_arena.gd") as GDScript).new() as Node3D
	var plan := Plan.new(5610)
	plan.card = card
	pit.set("plan", plan)
	var list: Array = pit.get("fighters")
	for s in 2:
		var kinds: Array = card["a" if s == 0 else "b"]
		for i in kinds.size():
			var at := Vector3((-1.0 if s == 0 else 1.0) * (3.2 + 0.4 * float(i % 2)), 0.0, (float(i) - float(kinds.size() - 1) * 0.5) * 2.2)
			var n := _node(String(kinds[i]), at, sd * 100 + i * 3 + s * 50)
			if n == null:
				return null
			list.append({"node": n, "side": "party" if s == 0 else "foe", "kind": kinds[i], "home": "W", "creature": n is KCombatCreature})
	seed(sd)
	pit.call("_start_fight")
	((pit.get("combat") as Node).get("director") as KCombatDirector).rng.seed = sd
	return pit


func _strike(pit: Node3D) -> void:
	for f: Dictionary in pit.get("fighters"):
		var n: Variant = f["node"]
		if is_instance_valid(n):
			var h: Variant = (n as Node).get("holder")
			if h is Node and is_instance_valid(h):
				(h as Node).free()
			(n as Node).free()
	pit.free()


func _in_beast(c: KCombatCreature, p: Vector3) -> bool:
	var size: Vector3 = c.spec["size"]
	var q := (p - c.position).rotated(Vector3.UP, -c.yaw)
	return absf(q.x) < size.x * 0.5 * IN_IT and absf(q.z) < size.z * 0.5 * IN_IT


func _card(card: Dictionary) -> void:
	var key := String(card["key"])
	var lasted := PackedStringArray()
	var undecided := 0
	var out := 0.0
	var men_t := 0.0
	var in_t := 0.0
	var idle := PackedStringArray()
	var won := {"party": 0, "foe": 0}
	for sd in range(1, FIGHTS + 1):
		var pit := _pit(card, sd)
		if pit == null:
			ok("%s: its beasts are here" % key, false)
			return
		var combat := pit.get("combat") as Node
		var over := [""]
		combat.connect("fight_over", func(w: String) -> void: over[0] = w)
		var t := 0.0
		while t < Plan.FIGHT_MAX_S and over[0] == "":
			combat.call("step", DT)
			t += DT
			for f: Dictionary in pit.get("fighters"):
				var n := f["node"] as Node3D
				var p := n.position
				out = maxf(out, Vector2(p.x, p.z).length())
				if n is KCombatCreature or (combat.call("fighter", n) as Dictionary).is_empty() or ((combat.call("fighter", n) as Dictionary)["ai"] as KCombatAI).out:
					continue
				men_t += DT
				for g: Dictionary in pit.get("fighters"):
					if g["node"] is KCombatCreature and not (g["node"] as KCombatCreature).brain.stats.is_incapacitated() and _in_beast(g["node"], p):
						in_t += DT
		lasted.append("%.0f" % t)
		if over[0] == "":
			undecided += 1
		else:
			won[over[0]] = int(won[over[0]]) + 1
		for s: String in ["party", "foe"]:
			var n_blows := 0
			for f: Dictionary in pit.get("fighters"):
				var fr: Dictionary = combat.call("fighter", f["node"])
				if f["side"] == s and not fr.is_empty():
					n_blows += (fr["ai"] as KCombatAI).attacks
			if n_blows == 0 and t > 6.0:             # (a quick end may come before the other's first blow)
				idle.append("%s in fight %d" % [s, sd])
		_strike(pit)
	ok("%s: every fight is decided" % key, undecided == 0, "%d undecided; lasted %s s; won %d:%d" % [undecided, ", ".join(lasted), won["party"], won["foe"]])
	ok("%s: nobody leaves the pit" % key, out < Plan.PIT_R, "%.1f m from the middle, the wall is at %.1f" % [out, Plan.PIT_R])
	ok("%s: men stand before the beast, not in it" % key, in_t < men_t * 0.05, "%.0f%% of the time in it" % (100.0 * in_t / maxf(men_t, DT)))
	ok("%s: both sides strike" % key, idle.is_empty(), ", ".join(idle))


func _wall() -> void:
	var pit := _pit({"a": ["armed"], "b": ["armed"]}, 7)
	var combat := pit.get("combat") as Node
	var a := (pit.get("fighters") as Array)[0]["node"] as Node3D
	var fa: Dictionary = combat.call("fighter", a)
	a.position = Vector3(-9.0, 0.0, 0.0)
	combat.call("_on_knocked", fa["brain"], Vector3(-12.0, 4.0, 0.0))
	ok("thrown at the wall: he is thrown", (combat.get("ragdolls") as Dictionary).has(a))
	var far := 0.0
	for i in 60:
		combat.call("step", DT)
		far = maxf(far, Vector2(a.position.x, a.position.z).length())
	ok("thrown at the wall: he comes to rest inside it", far < Plan.PIT_R and far > 9.0, "%.1f m" % far)
	_strike(pit)
	pit = _pit({"a": ["armed"], "b": ["armed"]}, 8)
	combat = pit.get("combat") as Node
	a = (pit.get("fighters") as Array)[0]["node"] as Node3D
	fa = combat.call("fighter", a)
	var st := fa["stats"] as KCombatStats
	st.morale = 0.0
	st.routed = true
	KCombatMorale.sync(st)
	far = 0.0
	var ran := 0.0
	while ran < 20.0 and st.routed:
		combat.call("step", DT)
		ran += DT
		far = maxf(far, Vector2(a.position.x, a.position.z).length())
	ok("running, with his back to the wall he stands again", not st.routed and far < Plan.PIT_R, "after %.1f s, %.1f m out" % [ran, far])
	_strike(pit)
	pit = _pit({"a": ["armed"], "b": ["armed"]}, 9)
	combat = pit.get("combat") as Node
	for f: Dictionary in pit.get("fighters"):
		(f["node"] as Node3D).set("manual", true)            # (nobody strikes)
	combat.call("step", DT)
	pit.call("_walk_out")
	for i in 240:
		combat.call("step", DT)
	a = (pit.get("fighters") as Array)[0]["node"] as Node3D
	far = Vector2(a.position.x, a.position.z).length()
	ok("the bout over, who is left walks out through the gate", far > Plan.PIT_R + 1.0, "%.1f m from the middle" % far)
	_strike(pit)


func _run() -> void:
	await process_frame
	spawner = KratorCaravanSpawner.new()
	root.add_child(spawner)
	for card: Dictionary in Plan.CARDS:
		if (card["a"] + card["b"]).any(func(k: String) -> bool: return (Plan.KINDS[k] as Dictionary).has("fauna")):
			_card(card)
	_wall()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
