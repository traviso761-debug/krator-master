extends SceneTree
## Dev mode / game mode (krator/game_mode.gd), headless:
##   <godot> --headless --path godot --script res://tests/game_mode_test.gd
## 1. The toggle on its own: dev panels hidden in game mode and given back as they were, game panels the other way,
##    the cameras swapped, a panel registered late follows the mode, KGameMode.of finds it, F9 toggles it.
## 2. The Party Yard (the first scene to take it): two yards stepped side by side on the same fixed clock with the same
##    orders, one toggled into game mode and back twice on the way: their states (KGameMode.digest of game_state) are
##    equal at every check, and equal to before when toggled without stepping. The clock steps in both modes.
## 3. Negatives: a host whose mode change moves the party (or a digest that misses a change) is caught.
## PASS or FAIL per check; any FAIL exits 1.

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _unit()
	await _yards()
	print("game_mode_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _unit() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var dev_a := Control.new()
	var dev_b := Control.new()
	dev_b.visible = false                       # (a dev panel the player had closed)
	var game_a := Control.new()
	var c_dev := Camera3D.new()
	var c_game := Camera3D.new()
	for n: Node in [dev_a, dev_b, game_a, c_dev, c_game]:
		host.add_child(n)
	var seen: Array = []
	var gm := KGameMode.attach(host, {"dev": [dev_a, dev_b], "game": [game_a], "dev_camera": c_dev, "game_camera": c_game,
		"on_change": func(g: bool) -> void: seen.append(g)})
	await process_frame
	ok("starts in dev mode", gm.is_dev() and not gm.is_game())
	ok("dev mode: dev panel shown, game panel hidden, the closed one kept closed", dev_a.visible and not dev_b.visible and not game_a.visible)
	ok("dev mode: the dev camera is current", c_dev.current)
	ok("KGameMode.of finds the scene's toggle", KGameMode.of(dev_a) == gm)
	gm.set_game(true)
	ok("game mode: dev panels hidden, game panel shown", not dev_a.visible and not dev_b.visible and game_a.visible)
	ok("game mode: the game camera is current", c_game.current and not c_dev.current)
	var late := Control.new()
	host.add_child(late)
	gm.register_dev(late)
	ok("a dev panel registered in game mode is hidden at once", not late.visible)
	gm.set_game(false)
	ok("back in dev mode: each dev panel as it was (the closed one still closed)", dev_a.visible and not dev_b.visible and late.visible and not game_a.visible)
	ok("back in dev mode: the dev camera is current", c_dev.current)
	ok("on_change and the count follow every change", seen == [true, false] and gm.toggles == 2, str(seen))
	gm.set_game(false)
	ok("setting the mode it is already in does nothing", gm.toggles == 2)
	var ev := InputEventKey.new()
	ev.keycode = KEY_F9
	ev.pressed = true
	gm._unhandled_key_input(ev)
	ok("F9 toggles it", gm.is_game())
	gm.allow_key = false
	gm._unhandled_key_input(ev)
	ok("with allow_key off the key does nothing (a host toggling itself)", gm.is_game())
	ok("digest: equal states equal, a moved member not", KGameMode.digest({"a": Vector3(1, 2, 3), "b": [1, 2.0]}) == KGameMode.digest({"b": [1, 2.0], "a": Vector3(1, 2, 3)})
		and KGameMode.digest({"a": Vector3(1, 2, 3)}) != KGameMode.digest({"a": Vector3(1, 2, 3.01)}))
	host.queue_free()
	await process_frame


func _yard() -> Node3D:
	var y := (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(y)
	y.set_process(false)                        # (stepped here on a fixed clock, both alike)
	return y


func _step(y: Node3D, n: int) -> void:
	for i in range(n):
		(y.get("party") as Node).call("step", 0.05, Vector3.ZERO)
		(y.get("combat") as Node).call("step", 0.05)


func _d(y: Node3D) -> int:
	return KGameMode.digest(y.call("game_state"))


func _yards() -> void:
	var a := _yard()
	var b := _yard()
	await process_frame
	await process_frame
	var gma := a.get("game_mode") as KGameMode
	ok("the Party Yard takes the toggle", gma != null and gma.is_dev())
	if gma == null:
		return
	ok("the two yards start equal", _d(a) == _d(b))
	var before := _d(a)
	gma.set_game(true)
	gma.set_game(false)
	ok("toggled twice without stepping: the yard is as it was", _d(a) == before)
	ok("the spawn panel is a dev panel", gma.dev_nodes.has(a.get("spawn_ui")))
	# the same orders to both, and both stepped alike; `a` toggled on the way
	for y: Node3D in [a, b]:
		var p := y.get("party") as Node
		p.call("select_all")
		p.call("order_move", Vector3(6.0, 0.0, -4.0))
	_step(a, 20)
	_step(b, 20)
	gma.set_game(true)
	var spawn_ui := a.get("spawn_ui") as CanvasLayer
	ok("game mode: the spawn panel is hidden", spawn_ui != null and not spawn_ui.visible)
	_step(a, 30)
	_step(b, 30)
	ok("stepped in game mode the yard goes on as the other (the clock is not held)", _d(a) == _d(b) and _d(a) != before)
	gma.set_game(false)
	_step(a, 20)
	_step(b, 20)
	ok("back in dev mode: the spawn panel is back", spawn_ui.visible)
	ok("toggled twice while walking: the yard equals the untoggled one", _d(a) == _d(b))
	# a fight on both, toggled mid-fight
	for y2: Node3D in [a, b]:
		y2.call("raid", 2, 9.0, 0.5)
	_step(a, 30)
	_step(b, 30)
	gma.set_game(true)
	_step(a, 40)
	_step(b, 40)
	gma.set_game(false)
	_step(a, 30)
	_step(b, 30)
	ok("toggled twice mid-fight: the fight goes as the untoggled one", _d(a) == _d(b),
		"party %s/%s foe %s/%s" % [(a.call("game_state") as Dictionary)["party"], (b.call("game_state") as Dictionary)["party"],
			(a.call("game_state") as Dictionary)["foe"], (b.call("game_state") as Dictionary)["foe"]])
	# negatives: a host whose mode change moves the party is caught; so is a toggle that holds the clock
	var bad := func(g: bool) -> void:
		if g:
			var lead: Node3D = (a.get("party") as Node).call("leader")
			lead.call("place", lead.global_position + Vector3(0.5, 0.0, 0.0))
	gma.on_change = bad
	var b4 := _d(a)
	gma.set_game(true)
	gma.set_game(false)
	ok("negative: a mode change that moves the party is caught", _d(a) != b4)
	gma.on_change = Callable()
	var c := _yard()
	var dd := _yard()
	await process_frame
	await process_frame
	for y3: Node3D in [c, dd]:
		var p3 := y3.get("party") as Node
		p3.call("select_all")
		p3.call("order_move", Vector3(-6.0, 0.0, 5.0))
	_step(c, 20)
	_step(dd, 20)
	(c.get("game_mode") as KGameMode).set_game(true)
	_step(dd, 20)                             # (`c` held while in game mode: the fault the toggle must not have)
	(c.get("game_mode") as KGameMode).set_game(false)
	ok("negative: a yard whose clock was held through game mode differs from one that stepped", _d(c) != _d(dd))
	for y4: Node3D in [a, b, c, dd]:
		y4.queue_free()
	await process_frame
