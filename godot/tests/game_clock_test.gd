extends SceneTree
## The shared clock control (krator/game_clock.gd, D12), headless: its levels, pause, the drop-back on an event (to
## normal, or paused: the player's option), the fight's cap, and `advance` (the world stepped in sub-steps: the same
## world time whatever the speed, never a jump). Every check with its negative.
##   <godot> --headless --path godot -s res://tests/game_clock_test.gd

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var host := Node.new()
	root.add_child(host)
	var c := KGameClock.attach(host, {})
	ok("starts at normal speed", c.scale() == 1.0 and not c.is_paused())
	ok("one shared control: KGameClock.of finds it from anywhere in the tree", KGameClock.of(host) == c)
	ok("the HUD row has a button a level", c.hud != null and c.hud.get_child_count() == c.levels.size())
	c.faster()
	c.faster()
	ok("= twice: two steps up", c.scale() == float(c.levels[3]), str(c.scale()))
	c.toggle_pause()
	ok("Space: paused", c.is_paused())
	var seen: Array = []
	c.advance(1.0, func(d: float) -> void: seen.append(d))
	ok("paused, the world does not step", seen.is_empty())
	c.toggle_pause()
	ok("Space again: back to the speed it had", c.scale() == float(c.levels[3]), str(c.scale()))
	for i in 20:
		c.faster()
	ok("never past the top step", c.level == c.levels.size() - 1)
	for i in 20:
		c.slower()
	ok("down to pause at the bottom", c.level == 0)

	# advance: sub-steps that add up to the speed times the frame
	var top := float(c.levels[-1])           # (the top step, KGamePace's)
	c.set_level(c.levels.size() - 1)
	seen.clear()
	var got := c.advance(0.1, func(d: float) -> void: seen.append(d))
	var longest := 0.0
	for d: float in seen:
		longest = maxf(longest, d)
	ok("the top step for 0.1 s: top x 0.1 s of the world's time", absf(got - top * 0.1) < 1e-6, "%.4f in %d steps" % [got, seen.size()])
	ok("in sub-steps no longer than max_sub (no jump)", longest <= c.max_sub + 1e-9 and seen.size() == int(ceil(top * 0.1 / c.max_sub - 1e-9)), "%d, longest %.3f" % [seen.size(), longest])
	# the same world time whatever the speed: 1x for 15 s and the top step for 15/top s, in the same sub-steps, step the same world
	var a := {"x": 0.0, "n": 0}
	var b := {"x": 0.0, "n": 0}
	var walk := func(st: Dictionary, d: float) -> void:
		st["x"] = float(st["x"]) + 1.35 * d + 0.01 * sin(float(st["x"]))
		st["n"] = int(st["n"]) + 1
	var ca := KGameClock.attach(host, {"max_sub": 0.05, "hud": false})
	var cb := KGameClock.attach(host, {"max_sub": 0.05, "hud": false})
	cb.set_level(cb.levels.size() - 1)
	for i in 300:
		ca.advance(0.05, func(d: float) -> void: walk.call(a, d))
	for i in int(300.0 / top):
		cb.advance(0.05, func(d: float) -> void: walk.call(b, d))
	ok("the top step: the same walk as 1x, in 1/top of the frames", absf(float(a["x"]) - float(b["x"])) < 1e-9 and int(a["n"]) == int(b["n"]),
		"%.6f vs %.6f, %d steps each" % [float(a["x"]), float(b["x"]), int(a["n"])])
	var e := {"x": 0.0, "n": 0}
	var ce := KGameClock.attach(host, {"max_sub": top * 0.05, "hud": false})
	ce.set_level(ce.levels.size() - 1)
	for i in int(300.0 / top):
		ce.advance(0.05, func(d: float) -> void: walk.call(e, d))
	ok("negative: one big step a frame (no sub-steps) is not the same walk", absf(float(a["x"]) - float(e["x"])) > 1e-6, "%.6f" % float(e["x"]))

	# a slow frame slows the world, never a spiral of sub-steps: a frame advances at most max_frame of real time
	var cf := KGameClock.attach(host, {"hud": false})
	cf.set_level(cf.levels.size() - 1)
	var got_f := cf.advance(2.0, func(_d: float) -> void: pass)
	ok("a 2 s frame advances max_frame of real time at the speed set, no more", absf(got_f - cf.max_frame * float(cf.levels[-1])) < 1e-6, "%.3f s of world" % got_f)
	var cg := KGameClock.attach(host, {"hud": false, "max_frame": 10.0})
	cg.set_level(cg.levels.size() - 1)
	ok("negative: with no such cap the 2 s frame runs it all", absf(cg.advance(2.0, func(_d: float) -> void: pass) - 2.0 * float(cg.levels[-1])) < 1e-6)
	# the drop-back: an event of note brings the speed back to normal, or pauses (the player's option)
	c.set_level(c.levels.size() - 1)
	c.event("encounter")
	ok("an encounter at the top speed: back to normal", c.scale() == 1.0 and str((c.drops[-1] as Dictionary)["why"]) == "encounter")
	var n_drops := c.drops.size()
	c.event("arrived")
	ok("negative: at normal speed an event changes nothing", c.scale() == 1.0 and c.drops.size() == n_drops)
	c.on_event = "pause"
	c.set_level(4)
	c.event("encounter")
	ok("the player's option: an event pauses", c.is_paused())
	c.on_event = "normal"

	# the fight's cap: a fight runs no faster than fight_cap, whatever the level set
	var fighting := {"on": true}
	c.cap_fn = func() -> float: return c.fight_cap if bool(fighting["on"]) else INF
	c.set_level(c.levels.size() - 1)
	ok("a fight on: capped at fight_cap", c.scale() == c.fight_cap, str(c.scale()))
	fighting["on"] = false
	ok("negative: the fight over, the level set is the speed again", c.scale() == float(c.levels[-1]), str(c.scale()))
	# a cap falling inside a frame holds the rest of that frame to it
	seen.clear()
	var k := {"n": 0}
	c.max_sub = 0.05
	var got2 := c.advance(0.1, func(d: float) -> void:
		k["n"] = int(k["n"]) + 1
		if int(k["n"]) == 2:
			fighting["on"] = true)
	ok("a fight starting mid-frame: the rest of the frame at the cap", got2 < float(c.levels[-1]) * 0.1 * 0.6 and got2 > 0.0, "%.3f s of world" % got2)

	# KGameMode takes it: {"clock": {}} gives the scene its clock, the HUD row drawn in game mode only
	var h2 := Node.new()
	root.add_child(h2)
	var gm := KGameMode.attach(h2, {"clock": {}})
	ok("KGameMode.attach {clock}: the mode has the clock", gm.clock != null and gm.clock.mode == gm)
	ok("its HUD row only in game mode", not gm.clock.hud.visible)
	gm.set_game(true)
	ok("... shown in game mode", gm.clock.hud.visible)
	print("game_clock_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
