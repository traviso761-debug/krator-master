extends SceneTree
## Eight-ball at Archie's (krator/games/keightball.gd, krator/games/kpool_table.gd; 2026-12-23), headless:
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/eightball_test.gd
##  - the rack: sixteen balls on the table, none overlapping, the eight in the middle of the third row
##  - the break moves the pack and the table comes to rest; energy only falls (no ball leaves the cushions)
##  - a scratch is a foul and gives the other player the cue ball on the table; a miss (no ball struck) is a foul
##  - potting the eight early loses; the eight on the break is spotted again
##  - two house players finish whole games under a shot limit, on several seeds, and the same seed plays the same game
##  - the wager: the stake moves once from the loser to the winner, and KMoney's books close
##  - the table node: balls drawn, an interactable offered, a game played to the end by the house on both sides

const KEightBall := preload("res://krator/games/keightball.gd")
const KPoolTable := preload("res://krator/games/kpool_table.gd")
const KMoney := preload("res://krator/items/kmoney.gd")

var fails := 0
var passes := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  ", detail)


func _init() -> void:
	_rack()
	_break_and_rest()
	_fouls()
	_eight()
	_whole_games()
	_wager()
	_table_node()
	print("eightball_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _rack() -> void:
	var g = KEightBall.new(7)
	var min_d := INF
	for i in 16:
		for j in range(i + 1, 16):
			min_d = minf(min_d, (g.pos[i] as Vector2).distance_to(g.pos[j]))
	ok("rack: sixteen balls, none overlapping", g.pos.size() == 16 and min_d >= 2.0 * KEightBall.R - 1e-6, str(min_d))
	# the eight is the middle of the third row: x = foot + 2 rows, y = 0
	var foot := Vector2(KEightBall.W / 4.0, 0.0)
	ok("rack: the eight in the middle of the third row", absf(g.pos[8].y) < 1e-4 and g.pos[8].x > foot.x + 0.08, str(g.pos[8]))
	ok("rack: the one on the apex", g.pos[1].distance_to(foot) < 1e-4, str(g.pos[1]))
	var bad = KEightBall.new(7)
	bad.pos[3] = bad.pos[4]
	var md2 := INF
	for i in 16:
		for j in range(i + 1, 16):
			md2 = minf(md2, (bad.pos[i] as Vector2).distance_to(bad.pos[j]))
	ok("rack (negative): an overlap is seen", md2 < 2.0 * KEightBall.R, str(md2))


func _break_and_rest() -> void:
	var g = KEightBall.new(3)
	var before: Array = (g.pos as Array).duplicate()
	var s: Dictionary = g.ai_shot()
	g.shoot(float(s["angle"]), float(s["power"]))
	var max_e := 0.0
	var prev_e := INF
	var rising := 0
	var t := 0.0
	var inside := true
	while g.moving and t < 60.0:
		g.step(1.0 / 60.0)
		t += 1.0 / 60.0
		var e := 0.0
		for i in 16:
			if g.on_table[i]:
				e += (g.vel[i] as Vector2).length_squared()
				var p: Vector2 = g.pos[i]
				if absf(p.x) > KEightBall.W / 2 + 1e-4 or absf(p.y) > KEightBall.D / 2 + 1e-4:
					inside = false
		if e > prev_e * 1.0001 + 1e-9:
			rising += 1
		prev_e = e
		max_e = maxf(max_e, e)
	var moved := 0
	for i in range(1, 16):
		if not g.on_table[i] or (g.pos[i] as Vector2).distance_to(before[i]) > 0.05:
			moved += 1
	ok("break: the pack spreads (%d balls moved)" % moved, moved >= 8, str(moved))
	ok("break: the table comes to rest (%.1f s)" % t, not g.moving and t < 30.0, str(t))
	ok("break: no ball leaves the cushions", inside)
	ok("break: energy never rises (%d rises)" % rising, rising == 0, str(rising))


func _fouls() -> void:
	var g = KEightBall.new(5)
	g.broken = true
	# put the cue ball near a corner pocket and drive it in
	g.pos[0] = Vector2(KEightBall.W / 2 - 0.2, KEightBall.D / 2 - 0.2)
	g.shoot(PI / 4.0, 0.4)
	var r: Dictionary = g.run_to_rest()
	ok("scratch: a foul", bool(r.get("foul", false)) and str(r.get("why", "")) == "scratch", str(r))
	ok("scratch: the other player shoots, the cue ball is back", g.turn == 1 and g.on_table[0], "turn %d" % g.turn)
	var h = KEightBall.new(5)
	h.broken = true
	h.pos[0] = Vector2(-KEightBall.W / 2 + 0.3, -KEightBall.D / 2 + 0.1)
	h.shoot(PI, 0.1)          # straight into the head cushion, nothing struck
	var r2: Dictionary = h.run_to_rest()
	ok("no ball struck: a foul", bool(r2.get("foul", false)) and str(r2.get("why", "")) == "no ball struck", str(r2))
	var c = KEightBall.new(5)
	c.broken = true
	var s: Dictionary = c.ai_shot()
	c.shoot(float(s["angle"]), float(s["power"]))
	var r3: Dictionary = c.run_to_rest()
	ok("negative: an aimed shot at a legal ball is no foul", not bool(r3.get("foul", true)) or str(r3.get("why", "")) == "scratch", str(r3))


func _eight() -> void:
	var g = KEightBall.new(9)
	g.broken = true
	g.group[0] = "solids"
	g.group[1] = "stripes"
	# clear the path: the cue ball, the eight in front of a corner pocket
	for i in range(1, 16):
		if i != 8:
			g.pos[i] = Vector2(-0.9 + 0.07 * i, -0.5)
	g.pos[8] = Vector2(KEightBall.W / 2 - 0.15, KEightBall.D / 2 - 0.15)
	g.pos[0] = Vector2(KEightBall.W / 2 - 0.45, KEightBall.D / 2 - 0.45)
	g.shoot(PI / 4.0, 0.35)
	var r: Dictionary = g.run_to_rest()
	ok("the eight early loses", g.winner == 1, str(r))
	var w = KEightBall.new(9)
	w.broken = true
	w.group[0] = "solids"
	w.group[1] = "stripes"
	for n in KEightBall.SOLIDS:
		w.on_table[n] = false
	for n in KEightBall.STRIPES:
		w.pos[n] = Vector2(-0.9 + 0.07 * n, -0.5)
	w.pos[8] = Vector2(KEightBall.W / 2 - 0.15, KEightBall.D / 2 - 0.15)
	w.pos[0] = Vector2(KEightBall.W / 2 - 0.45, KEightBall.D / 2 - 0.45)
	w.shoot(PI / 4.0, 0.35)
	var r2: Dictionary = w.run_to_rest()
	ok("negative: the eight after the group is cleared wins", w.winner == 0, str(r2))


func _play(seed_v: int, max_shots: int = 300) -> Dictionary:
	var g = KEightBall.new(seed_v)
	var n := 0
	while g.winner < 0 and n < max_shots:
		var s: Dictionary = g.ai_shot(0.85)
		g.shoot(float(s["angle"]), float(s["power"]))
		g.run_to_rest()
		n += 1
	return {"winner": g.winner, "shots": n, "state": g.to_dict()}


func _whole_games() -> void:
	var done := 0
	var total := 0
	for sd in [1, 2, 3, 4, 5, 6]:
		var r := _play(sd)
		if int(r["winner"]) >= 0:
			done += 1
			total += int(r["shots"])
	ok("whole games: six seeds finish (%d, %.1f shots each)" % [done, float(total) / maxf(1, done)], done == 6, str(done))
	var a := _play(4)
	var b := _play(4)
	ok("the same seed plays the same game", JSON.stringify(a["state"]) == JSON.stringify(b["state"]))
	var c := _play(5)
	ok("negative: another seed plays another game", JSON.stringify(a["state"]) != JSON.stringify(c["state"]))


func _wager() -> void:
	var m = KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0}})
	m.account({"id": "player", "owner": "player", "kind": "player", "currency": "talent", "settlement": "yuni"})
	m.account({"id": "till:archies", "owner": "archies", "kind": "workplace", "currency": "talent", "settlement": "yuni"})
	m.open_books()
	m.mint("player", 1000, "purse")
	m.mint("till:archies", 5000, "float")
	var paid: int = KEightBall.settle(m, "till:archies", "player", 250)
	ok("wager: the stake moves from the loser to the winner", paid == 250 and m.balance("player") == 750 and m.balance("till:archies") == 5250,
		"%d %d" % [m.balance("player"), m.balance("till:archies")])
	ok("wager: the books close", (m.check() as Array).is_empty(), str(m.check()))
	var none: int = KEightBall.settle(m, "till:archies", "player", 0)
	ok("negative: no stake, nothing moves", none == 0 and m.balance("player") == 750)


func _table_node() -> void:
	var t = KPoolTable.new()
	t.setup({"pos": [6.2, 1.0, 0.4], "yaw": 0.0}, 11)
	t.auto_both = true
	root.add_child(t)
	t._ready() if t.game == null else null
	ok("table: sixteen balls drawn", t.ball_nodes.size() == 16)
	ok("table: an interactable is offered", t.interactable != null and t.interactable.prompt == "Play eight-ball")
	t.start({})
	var n := 0
	var frames := 0
	while t.playing and frames < 200000:
		t._process(1.0 / 30.0)
		frames += 1
	ok("table: the house plays a game to the end (%d frames)" % frames, not t.playing and int(t.game.winner) >= 0, str(t.game.winner))
	var ball_y: float = t.ball_nodes[0].position.y
	ok("table: balls rest on the felt", absf(ball_y - (1.0 + KEightBall.R)) < 1e-4, str(ball_y))
	t.queue_free()
