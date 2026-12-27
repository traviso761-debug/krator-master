extends SceneTree
## Children running about where they play (krator/kplay.gd), its arithmetic alone: a green with two houses and a tree, people
## standing and walking there, twenty-six children of all ages through a game of a hundred seconds. Nobody runs into a house or
## another body, or jumps, or slides off sideways; everybody is home when the time is up; then what each check catches is made to
## happen (NEG), and the odd cases: no way out, too little time, someone in the way, held to talk, the game cut short; and that
## no script error was printed on the way. Headless:
##   <godot> --headless --path godot --script res://tests/kplay_test.gd
const KPlay := preload("res://krator/kplay.gd")

const HOUSES := [Rect2(-3.0, -2.5, 6.0, 5.0), Rect2(9.0, 4.0, 5.0, 6.0), Rect2(-9.2, 6.8, 0.4, 0.4)]      # (the last: a tree)
const GAME_S := 100.0

var fails := 0
var passes := 0
var errors := Errors.new()


## how many script errors were printed (one ends the call it is in and nothing else: no check would see it)
class Errors:
	extends Logger
	var n := 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		n += 1 if error_type == ERROR_TYPE_SCRIPT else 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## may a body go straight from a to b: no house nearer than its own half-width
func _clear(a: Vector2, b: Vector2) -> bool:
	for i in range(ceili(a.distance_to(b) / 0.1) + 1):
		var q := a.move_toward(b, 0.1 * i)
		for h: Rect2 in HOUSES:
			if h.grow(0.3).has_point(q):
				return false
	return true


func _initialize() -> void:
	OS.add_logger(errors)
	var goals := PackedVector2Array()
	for x in range(-10, 11):
		for z in range(-10, 11):
			var q := Vector2(x, z) * 1.5
			if q.length() < 15.0 and _clear(q, q):
				goals.append(q)
	var homes := {}
	for i in range(26):
		var at := Vector2.from_angle(TAU * i / 26.0) * (6.0 + 2.6 * (i % 4))
		if _clear(at, at):
			homes["child-%02d" % i] = at
	var stand := [[Vector2(5.5, -6.0), Vector2.ZERO], [Vector2(6.4, -6.0), Vector2.ZERO], [Vector2(-7.0, -3.0), Vector2.ZERO], [Vector2(0.0, 9.5), Vector2.ZERO]]

	var g := _game(homes, goals, stand, 1.0 / 60.0, GAME_S)
	ok("a game: all %d children run about, and stand about between" % homes.size(), int(g["least"]) >= 4 and float(g["running"]) > 0.2 and float(g["running"]) < 0.6,
		"%d runs, the fewest %d by one, running %.0f%% of the time" % [g["runs"], g["least"], float(g["running"]) * 100.0])
	ok("nobody runs into a house or a tree", float(g["wall"]) > 0.15, "the nearest %.2f m" % g["wall"])
	ok("nobody runs into anybody", float(g["body"]) > 0.4, "the nearest two %.2f m" % g["body"])
	ok("no one jumps or spins", float(g["jump"]) <= 1.01 and float(g["spin"]) <= 1.01, "%.2f of a stride, %.2f of a turn" % [g["jump"], g["spin"]])
	ok("they run the way they face", float(g["aside"]) < 0.7, "%.2f rad off at the most" % g["aside"])
	ok("playmates stand together some of the time, and turn to each other", float(g["with"]) > 0.03 and float(g["turned"]) > 0.9,
		"%.0f%% of the time, %.0f%% of them turned" % [float(g["with"]) * 100.0, float(g["turned"]) * 100.0])
	ok("when the time is up each is on its own spot, turned as it stood", float(g["home"]) < 0.01 and float(g["face"]) < 0.01, "%.3f m, %.3f rad" % [g["home"], g["face"]])
	var g2 := _game(homes, goals, stand, 1.0 / 60.0, 20.0)
	var g3 := _game(homes, goals, stand, 1.0 / 60.0, 20.0)
	ok("the same game twice is the same", g2["track"] == g3["track"] and (g2["track"] as PackedVector2Array).size() > 500, str((g2["track"] as PackedVector2Array).size()))
	var slow := _game(homes, goals, stand, 0.1, GAME_S)
	ok("ten frames a second do as well", float(slow["wall"]) > 0.15 and float(slow["body"]) > 0.3 and float(slow["jump"]) <= 1.01 and float(slow["home"]) < 0.01 and int(slow["least"]) >= 4,
		"wall %.2f, bodies %.2f, home %.3f, the fewest runs %d" % [slow["wall"], slow["body"], slow["home"], slow["least"]])

	# NEG: the same game with the module told nothing of the houses, or of the people, fails just those checks
	var blind := _game(homes, goals, stand, 1.0 / 60.0, 40.0, func(_a: Vector2, _b: Vector2) -> bool: return true)
	ok("NEG  children told of no house run into them", float(blind["wall"]) <= 0.15, "%.2f m" % blind["wall"])
	var alone := _game(homes, goals, stand, 1.0 / 60.0, 40.0, _clear, true)
	ok("NEG  children told of nobody else there run into them", float(alone["body"]) <= 0.4, "%.2f m" % alone["body"])

	_ends(homes, goals)
	_odd(goals)
	ok("no script error on the way", errors.n == 0, str(errors.n))
	print("kplay: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## one game, watched frame by frame: how near anybody came to a wall and to anybody else, and so on
func _game(homes: Dictionary, goals: PackedVector2Array, stand: Array, dt: float, secs: float, clear: Callable = _clear, unseen := false) -> Dictionary:
	var P: RefCounted = KPlay.new()
	var speed := {}
	var began := {}
	for id: String in homes:
		speed[id] = 2.3 + 0.05 * began.size()
		began[id] = 0
	var out := {"wall": INF, "body": INF, "jump": 0.0, "spin": 0.0, "aside": 0.0, "running": 0.0, "with": 0.0, "turned": 0.0, "home": 0.0, "face": 0.0}
	var track := PackedVector2Array()
	var was := {}
	var n := roundi(secs / dt)
	for f in range(n + 1):
		var t := f * dt
		# two grown people walk across, one each way
		var walks := [[Vector2(-16.0 + fposmod(1.3 * t, 32.0), 11.6), Vector2(1.3, 0.0)], [Vector2(-5.2, 16.0 - fposmod(1.3 * t, 32.0)), Vector2(0.0, -1.3)]]
		var others: Array = stand + walks
		var who := {}
		for id: String in homes:
			who[id] = {"home": homes[id], "yaw": 1.0, "speed": speed[id], "left": secs - t, "goals": goals, "clear": clear}
		P.call("step", dt, who, [] if unseen else others)
		var kids: Dictionary = P.get("kids")
		var ids: Array = kids.keys()
		for a in range(ids.size()):
			var k: Dictionary = kids[ids[a]]
			var at: Vector2 = k["pos"]
			for h: Rect2 in HOUSES:
				out["wall"] = minf(out["wall"], at.distance_to(at.clamp(h.position, h.end)))
			var runs: bool = float(k["v"]) > 0.0
			for b in range(a + 1, ids.size()):
				out["body"] = minf(out["body"], at.distance_to(kids[ids[b]]["pos"]))
			for o: Array in (others if unseen or not runs else stand):
				if runs:
					out["body"] = minf(out["body"], at.distance_to(o[0]))
			if was.has(ids[a]):
				var w: Dictionary = was[ids[a]]
				var d: Vector2 = at - (w["pos"] as Vector2)
				out["jump"] = maxf(out["jump"], d.length() / (float(speed[ids[a]]) * dt + 0.031))
				out["spin"] = maxf(out["spin"], absf(angle_difference(w["yaw"], k["yaw"])) / (KPlay.TURN * dt))
				if d.length() > 0.5 * float(speed[ids[a]]) * dt:
					out["aside"] = maxf(out["aside"], absf(angle_difference(atan2(d.x, d.y), k["yaw"])))
				if runs and not bool(w["runs"]):
					began[ids[a]] = int(began[ids[a]]) + 1
			if runs:
				out["running"] = float(out["running"]) + 1.0 / float(n * ids.size())
			elif bool(P.call("with", ids[a])):
				out["with"] = float(out["with"]) + 1.0 / float(n * ids.size())
				var to: Vector2 = (kids[k["mate"]]["pos"] as Vector2) - at
				if float(k["rest"]) < 0.8:
					out["turned"] = (out["turned"] as float) + (1.0 if absf(angle_difference(atan2(to.x, to.y), k["yaw"])) < 0.5 else 0.0)
					out["of"] = int(out.get("of", 0)) + 1
			was[ids[a]] = {"pos": at, "yaw": k["yaw"], "runs": runs}
			if f % 30 == 0:
				track.append(at)
	out["track"] = track
	out["turned"] = float(out["turned"]) / maxf(1.0, float(out.get("of", 0)))
	for id: String in homes:
		out["home"] = maxf(out["home"], (was[id]["pos"] as Vector2).distance_to(homes[id]))
		out["face"] = maxf(out["face"], absf(angle_difference(was[id]["yaw"], 1.0)))
	out["runs"] = began.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	out["least"] = began.values().min()
	return out


## a green whose children have to go one after another while the rest play on, every third with no warning (the clock was put
## forward): each is let go where its walk has got to
func _ends(homes: Dictionary, goals: PackedVector2Array) -> void:
	var P: RefCounted = KPlay.new()
	var dt := 1.0 / 60.0
	var ids: Array = homes.keys()
	var was := {}
	var jump := 0.0
	var drop := 0.0
	var after := {}                 # child -> s from the end of its game until it was let go
	for f in range(roundi((20.0 + 1.7 * ids.size()) / dt)):
		var who := {}
		for i in range(ids.size()):
			var home: Vector2 = homes[ids[i]]
			var left: float = 12.0 + 1.7 * i - f * dt
			if left > 0.0:
				who[ids[i]] = {"home": home, "yaw": 1.0, "speed": 2.6, "left": left + (30.0 if i % 3 == 0 else 0.0), "goals": goals, "clear": _clear}
			elif not after.has(ids[i]):
				who[ids[i]] = {"home": home - home.normalized() * 1.3 * left, "yaw": 1.0, "speed": 2.6, "over": true}
		P.call("step", dt, who, [])
		for id: String in who:
			var k: Dictionary = P.get("kids").get(id, {})
			var at: Vector2 = who[id]["home"] if k.is_empty() else k["pos"]
			if k.is_empty():
				after[id] = f * dt - 12.0 - 1.7 * ids.find(id)
				drop = maxf(drop, at.distance_to(was[id]))
			elif was.has(id):
				jump = maxf(jump, at.distance_to(was[id]) / (2.6 * dt))
			was[id] = at
	ok("games that end one by one: each child is let go where its walk is", after.size() == ids.size() and after.values().max() < 8.0 and jump < 1.51 and drop < 0.35,
		"%d of %d, the last %.1f s after, %.2f of a stride, %.2f m off" % [after.size(), ids.size(), after.values().max(), jump, drop])


## one child, step by step
func _odd(goals: PackedVector2Array) -> void:
	var home := Vector2(0.0, -6.0)
	var w := {"home": home, "yaw": 0.0, "speed": 2.6, "left": 60.0, "goals": goals, "clear": _clear}
	var dt := 1.0 / 60.0

	var P: RefCounted = KPlay.new()
	var shut: Dictionary = w.merged({"clear": func(_a: Vector2, _b: Vector2) -> bool: return false}, true)
	var far := 0.0
	for i in range(1200):
		P.call("step", dt, {"a": shut}, [])
		far = maxf(far, (P.get("kids")["a"]["pos"] as Vector2).distance_to(home))
	ok("a child with no clear way anywhere stays where it is", far == 0.0)

	P = KPlay.new()
	for i in range(600):
		P.call("step", dt, {"a": w.merged({"left": 6.0 - i * dt}, true)}, [])
		far = maxf(far, (P.get("kids")["a"]["pos"] as Vector2).distance_to(home))
	ok("with no time for a run there and back, it does not set off", far == 0.0)

	# on its way, and somebody steps into it: it stops short of them, waits, and turns back
	P = KPlay.new()
	var k := _off(P, w, dt)
	var run: Dictionary = k["run"]
	var start: Vector2 = k["pos"]
	var body: Vector2 = KPlay.along(run, minf(float(run["s"]) + 2.2, float(run["at"][-1])))
	var least := INF
	var stood := 0.0
	var back := false
	for i in range(240):
		P.call("step", dt, {"a": w}, [[body, Vector2.ZERO]])
		least = minf(least, (k["pos"] as Vector2).distance_to(body))
		stood += dt if float(k["v"]) == 0.0 and not (k["run"] as Dictionary).is_empty() else 0.0
		back = back or (stood > 0.8 and (k["pos"] as Vector2).distance_to(start) < 0.4)
	ok("somebody steps in its way: it stops short of them, and goes back", least > 0.4 and stood > 0.8 and back, "%.2f m off, %.1f s stood, back %s" % [least, stood, back])
	P = KPlay.new()
	k = _off(P, w, dt)
	least = INF
	for i in range(240):
		P.call("step", dt, {"a": w}, [])
		least = minf(least, (k["pos"] as Vector2).distance_to(body))
	ok("NEG  with nobody there it runs on through that spot", least < 0.2, "%.2f m" % least)

	# another child is there all at once, too near to pull up for: it stops dead
	P = KPlay.new()
	k = _off(P, w, dt)
	var b: Dictionary = shut.merged({"home": KPlay.along(k["run"], float(k["run"]["s"]) + 0.9)}, true)
	least = INF
	for i in range(90):
		P.call("step", dt, {"a": w, "b": b}, [])
		least = minf(least, (k["pos"] as Vector2).distance_to(b["home"]))
	ok("a child who is there all at once is not touched", least > KPlay.TOUCH - 0.01, "%.2f m" % least)

	# held where it is to talk, half way; let go, it runs on
	P = KPlay.new()
	k = _off(P, w, dt)
	var mid: Vector2 = k["pos"]
	for i in range(120):
		P.call("step", dt, {"a": w.merged({"still": true}, true)}, [])
	var kept: bool = k["pos"] == mid and float(k["v"]) == 0.0
	for i in range(20):
		P.call("step", dt, {"a": w}, [])
	ok("held to talk it stays where it is, and runs on after", kept and (k["pos"] as Vector2).distance_to(mid) > 0.3)

	# the game cut short out on the green: it runs after the walk it should be on, without a jump, and is let go there
	P = KPlay.new()
	k = _off(P, w, dt)
	var walk := home
	var step := 0.0
	var last: Vector2 = k["pos"]
	var secs := 0.0
	while (P.get("kids") as Dictionary).has("a") and secs < 20.0:
		walk += Vector2(0.0, -1.3) * dt
		P.call("step", dt, {"a": w.merged({"over": true, "home": walk}, true)}, [])
		step = maxf(step, (k["pos"] as Vector2).distance_to(last) / dt)
		last = k["pos"]
		secs += dt
	ok("its game cut short, it catches its walk up without a jump", secs < 5.0 and step < 4.0 and last.distance_to(walk) < 0.35, "%.1f s, %.1f m/s, %.2f m off" % [secs, step, last.distance_to(walk)])
	P.call("step", dt, {"a": w}, [])
	P.call("step", dt, {}, [])
	ok("a child no longer there is forgotten", (P.get("kids") as Dictionary).is_empty())

	# one is let go in the very frame another sets off
	P = KPlay.new()
	var n := 0
	while n < 2400 and ((P.get("kids") as Dictionary).get("b", {}) as Dictionary).get("run", {}).is_empty():
		P.call("step", dt, {"b": w}, [])
		n += 1
	P = KPlay.new()
	for i in range(n):
		P.call("step", dt, {"a": shut.merged({"home": Vector2(0.0, 14.0), "still": i < n - 1, "over": i == n - 1}, true), "b": w}, [])
	ok("one is let go in the frame another sets off", (P.get("kids") as Dictionary).keys() == ["b"] and not (P.get("kids")["b"]["run"] as Dictionary).is_empty())


## the child set off, and a metre and a half on
func _off(P: RefCounted, w: Dictionary, dt: float) -> Dictionary:
	for i in range(2400):
		P.call("step", dt, {"a": w}, [])
		var k: Dictionary = P.get("kids")["a"]
		if not (k["run"] as Dictionary).is_empty() and float(k["run"]["s"]) > 1.5 and float(k["run"]["at"][-1]) > 5.0 and float(k["run"]["s"]) < 1.7:
			return k
	return {}
