extends SceneTree
# A fight goes by the clock of the world that steps it, and by no other (krator/party/kparty_combat.gd, setup). In a running game the
# engine calls every _process that is on as well, so what moves itself in a fight is moved twice a frame there. Its director did: a blow
# landed in half the time its clip takes, and a fight went on through a pause, while the tests that only step a fight saw nothing of it.
#   python tools/harness.py lock --lane auto --stall 60 --desc clock -- godot --headless --path godot --script res://tests/fight_clock_test.gd
# Needs the man's and the woman's pieces (data/characters/pieces/mpfb_male, mpfb_female).
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const DT := 1.0 / 60.0
const SKILLS := {"melee_atk": 55.0, "melee_def": 55.0, "dodge": 50.0, "toughness": 60.0}
var bad := 0


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run()


# two who go for each other. `first`: the fight is set up before it is put in the tree (every host here puts it in first)
func _fight(first: bool) -> Node:
	var c := PartyCombat.new()
	if first:
		c.setup(null, false)
	root.add_child(c)
	if not first:
		c.setup(null, false)
	for who: Array in [["mpfb_male", 0.0, "party"], ["mpfb_female", 6.0, "foe"]]:
		var fig := KratorSimCrowd.create_cached_figure(who[0])
		fig.apply(KChar.blank(fig.kit))
		var holder := Node3D.new()
		c.add_child(holder)
		holder.position.z = who[1]
		holder.add_child(fig)
		var b := KFightBody.new().take(holder, fig, who[0], func(_x: float, _z: float) -> float: return 0.0)
		c.add_child(b)
		c.add_body(b, who[2], 1.0, SKILLS)
	return c


# a frame of a running game: the world steps the fight (`times` over, its clock set that fast), then the engine calls each _process that is on
func _frame(c: Node, times: int) -> void:
	for i in times:
		c.step(DT)
	for n: Node in c.find_children("*", "", true, false):
		if n.is_processing() and n.has_method("_process"):
			n._process(DT)


# where each fighter stands, what it is doing and how far on it is with it
func _stand(c: Node) -> Array:
	return c.fighters.map(func(f: Dictionary) -> Array:
		var br := f["brain"] as KCombatBrain
		return [(f["member"] as Node3D).position, br.state, br.state_time, br.figure.player.current_animation_position, br.stats.stamina])


func _run() -> void:
	await process_frame
	for sex: String in ["mpfb_male", "mpfb_female"]:
		if not FileAccess.file_exists("res://data/characters/pieces/%s/base.glb" % sex):
			ok("%s: the body's pieces are in this checkout" % sex, false)
			quit(1)
			return
	for way: Array in [["set up in the tree", false, 1], ["set up before it is put in the tree", true, 1], ["its world at three times the speed", false, 3]]:
		var c := _fight(way[1])
		var on := {"t": 0.0, "began": {}, "took": [], "off": 0.0}
		c.director.exchange_started.connect(func(ex: Dictionary) -> void: on["began"][ex["id"]] = on["t"])
		c.director.exchange_contact.connect(func(ex: Dictionary, _report: Dictionary) -> void:
			var took: float = on["t"] - on["began"][ex["id"]]
			on["took"].append("%.2f of %.2f" % [took, ex["contact_t"]])
			on["off"] = maxf(on["off"], absf(took - float(ex["contact_t"]))))
		while on["t"] < 12.0:
			_frame(c, way[2])
			on["t"] += DT * way[2]
		ok("a fight %s: each blow lands when its clip strikes" % way[0], on["took"].size() >= 4 and on["off"] < DT * (way[2] + 0.5),
			"%d blows, seconds from start to landing: %s" % [on["took"].size(), ", ".join(PackedStringArray(on["took"].slice(0, 6)))])
		c.free()
	# its world stopped in the middle of a blow (a pause: nobody steps the fight), and the engine's frames go on
	var c2 := _fight(false)
	var ex2 := {}
	c2.director.exchange_started.connect(func(ex: Dictionary) -> void: ex2.merge({"is": ex}))
	for i in 600:
		_frame(c2, 1)
		if ex2.has("is"):
			break
	for i in 4:
		_frame(c2, 1)
	var was := _stand(c2)
	for i in 20:
		await process_frame
	ok("a fight its world does not step stands still, a blow half struck", ex2.has("is") and not bool(ex2["is"]["contacted"]) and _stand(c2) == was,
		"%.3f s into it, %.3f when it was stopped" % [(c2.fighters[0]["brain"] as KCombatBrain).state_time, was[0][2]])
	c2.free()
	print("fight_clock_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
