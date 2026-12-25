extends SceneTree
## Nobody in the arena stands in anybody else. Whole bouts by the show's own steps (thunderdome_arena.gd `_process`): in by the gates, the
## fight, out again on foot or dragged; and five times a second everybody in sight against everybody else: a man by his shoulders, a beast
## by what is drawn of it, its mesh on its bones, seen from above. Checks:
##   krator/combat/kbody_room.gd: how far one room is clear of another, how far it is to a room's edge, and the way round one;
##   a beast's room is as long and as wide as its rig is drawn, whatever size the bestiary has it down for;
##   those of a side come in, and go out, one behind the other; nobody fights inside anybody, foe or comrade, and nobody stands or walks in
##   a beast that has fallen; both of two beasts get at the one man, not one waiting out of reach behind the other;
##   two beasts struck down lie clear of each other, and are dragged off one behind the other, by pairs of attendants who stand clear of them
##   and of one another, and walk every step of it.
## Each has a fault it must catch: the bodies not solid, no file kept at the gate, everybody sent off at once, every pair of attendants at once.
##   <godot> --headless --path godot --script res://tests/arena/solid_bodies_test.gd

const Plan := preload("res://arena/arena_plan.gd")
const Room := preload("res://krator/combat/kbody_room.gd")
const STEP := 1.0 / 30.0
const LOOK := 6                    # frames between two looks at who is in whom
const CELL := 0.1                  # a beast from above, in squares this wide
const SKIN := 0.1                  # two that touch by less than this are not in one another
const SIGHT_R := 24.0              # past the gates' corridors nobody sees them
const WAIT_S := 6.0                # a beast that can get at its man never goes this long without a blow (4.2 s in 12 bouts; one that cannot, 7 to 24)

var fails := 0
var passes := 0
var arena: Node3D = null
var drawn := {}                    # beast -> the cells its mesh is over, as it stands or as it lies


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
	arena.set("paused", true)
	(arena.get("crowd") as Node).free()             # (nobody watches: the bouts are what is looked at)
	arena.set("crowd", null)
	_rooms()
	_boxes()
	await _bouts()
	print("SUMMARY solid_bodies passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ---- the rooms, as plain figures ----

func _rooms() -> void:
	var man := func(x: float, z: float) -> Dictionary: return Room.circle(Vector2(x, z), 0.25)
	var bar := {"a": Vector2(0, -1), "b": Vector2(0, 1), "r": 0.5}          # a beast 3 m long and 1 m wide, along z
	var gaps := [Room.gap(man.call(0, 0), man.call(3, 0))["m"], Room.gap(man.call(1, 0.4), bar)["m"], Room.gap(man.call(0, 2), bar)["m"], Room.gap(man.call(0.5, -0.7), bar)["m"]]
	ok("two rooms are as far apart as what is clear between them, beside a beast or ahead of it, and one that is in another by less than nothing",
		_near(gaps, [2.5, 0.25, 0.25, -0.25]), str(gaps))
	ok("they are parted from the one to the other, along the shortest way", (Room.gap(bar, man.call(0.5, -0.7))["way"] as Vector2).is_equal_approx(Vector2.RIGHT))
	var edges := [Room.edge(bar, Vector2.ZERO, Vector2.DOWN), Room.edge(bar, Vector2.ZERO, Vector2.RIGHT), Room.edge(bar, Vector2(0, 0.5), Vector2.DOWN, 0.3), Room.edge(bar, Vector2.ZERO, Vector2(3, 4).normalized())]
	# (along (0.6, 0.8) it leaves by the round end: 0.8 + sqrt(0.25 - 0.36) has no answer, so by the side, at 0.5 / 0.6)
	ok("a room's edge is found by its end, by its side and slantwise", _near(edges, [1.5, 0.5, 1.3, 0.5 / 0.6]), str(edges))
	var from := Vector3(-4, 0, 0.2)
	var to := Vector3(4, 0, 0)
	var round := Room.way_round(from, [to], 0.25, [bar])
	var shut := Room.way_round(from, [to], 0.25, [bar], func(at: Vector3) -> bool: return at.z < 0.0)
	var long := [Plan.path_len([from] + round), Plan.path_len([from] + shut)]
	ok("a walk goes round a room in its way, clear of it, by the shorter side", _least(from, round, 0.25, bar) >= 0.0 and long[0] < long[1] and long[0] < 9.0 and (round[0] as Vector3).z > 0.0,
		"%.2f m clear, %.1f m long" % [_least(from, round, 0.25, bar), long[0]])
	ok("... or by the other, where that one is shut", _least(from, shut, 0.25, bar) >= 0.0 and long[1] < 9.5 and shut.slice(0, -1).all(func(p: Vector3) -> bool: return p.z < 0.0),
		"%.2f m clear, %.1f m long" % [_least(from, shut, 0.25, bar), long[1]])
	ok("straight on it goes through it (fault), and with nothing in its way it is left as it is", _least(from, [to], 0.25, bar) < -0.5 and Room.way_round(from, [to], 0.25, [man.call(0, 3)]) == [to])


static func _near(got: Array, want: Array) -> bool:
	return range(want.size()).all(func(i: int) -> bool: return absf(float(got[i]) - float(want[i])) < 0.001)


## the least that is clear between a walk, by one `r` to either side of it, and a room
static func _least(from: Vector3, pts: Array, r: float, room: Dictionary) -> float:
	var out := INF
	var a := Vector2(from.x, from.z)
	for p: Vector3 in pts:
		var b := Vector2(p.x, p.z)
		out = minf(out, Room.gap({"a": a, "b": b, "r": r}, room)["m"])
		a = b
	return out


# ---- the beasts, as they are drawn ----

func _boxes() -> void:
	var off := {}
	var far := 0.0
	for kind: String in Plan.KINDS:
		if not Plan.KINDS[kind].has("fauna"):
			continue
		var c := KCombatCreature.fauna(arena.get("spawner"), Plan.KINDS[kind]["fauna"])
		root.add_child(c)
		var is_at := _mesh_box(c)
		var box := c.drawn_box()
		off[kind] = "%.2f by %.2f m" % [box.size.x, box.size.z]
		far = maxf(far, maxf(box.position.distance_to(is_at.position), box.end.distance_to(is_at.end)))
		# (made half as long again it is read as that: off the rig, not off a list)
		c._box = AABB()
		c.rig.scale *= 1.5
		far = maxf(far, absf(c.drawn_box().size.z - is_at.size.z * 1.5))
		c.free()
	ok("a beast's room is its rig's, as it is drawn on its bones", off.size() == 3 and far < 0.02, "%s; %.3f m off" % [off, far])


func _mesh_box(c: KCombatCreature) -> AABB:
	var out := AABB()
	for p: Vector3 in _points(c):
		out = AABB(p, Vector3.ZERO) if out == AABB() else out.expand(p)
	return out


## the points of a beast's meshes where its bones have them, from its own middle
static func _points(c: KCombatCreature) -> PackedVector3Array:
	var out := PackedVector3Array()
	var home := c.global_transform.affine_inverse()
	for mi: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var bones := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var at: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if bones == null or mi.skin == null or arr[Mesh.ARRAY_BONES] == null:
				for p: Vector3 in at:
					out.append(home * mi.global_transform * p)
				continue
			var held: Array[Transform3D] = []
			for b in mi.skin.get_bind_count():
				var i := mi.skin.get_bind_bone(b)
				if i < 0:
					i = bones.find_bone(mi.skin.get_bind_name(b))
				held.append(home * bones.global_transform * bones.get_bone_global_pose(maxi(i, 0)) * mi.skin.get_bind_pose(b))
			var by: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var how: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var per := by.size() / at.size()
			for v in range(0, at.size(), maxi(1, at.size() / 9000)):
				var p := Vector3.ZERO
				var all := 0.0
				for k in per:
					p += held[by[v * per + k]] * at[v] * how[v * per + k]
					all += how[v * per + k]
				out.append(p / maxf(all, 1e-6))
	return out


func _cells(c: KCombatCreature, lies: bool) -> Dictionary:
	if not drawn.has([c, lies]):
		drawn[[c, lies]] = _over(c)
	return drawn[[c, lies]]


## the squares a beast is over now, between a man's shins and his head, what lies between two sides of it filled in
static func _over(c: KCombatCreature) -> Dictionary:
	var rows := {}
	for p: Vector3 in _points(c):
		if p.y > 0.15 and p.y < 1.8:
			(rows.get_or_add(roundi(p.z / CELL), {}) as Dictionary)[roundi(p.x / CELL)] = true
	var out := {}
	for z: int in rows:
		var xs: Array = rows[z].keys()
		xs.sort()
		for i in xs.size():
			for x in range(xs[i - 1] if i > 0 and xs[i] - xs[i - 1] <= 4 else xs[i], xs[i] + 1):
				out[Vector2i(x, z)] = true
	return out


# ---- the bouts ----

## how far one is in another, in metres (a man, from the nearest square of a beast; two beasts, the square root of what they share)
func _in(a: Node3D, b: Node3D, a_lies: bool, b_lies: bool) -> float:
	if a.position.distance_to(b.position) > 6.0:
		return 0.0
	if not a is KCombatCreature and not b is KCombatCreature:
		return maxf(0.0, 0.5 - Vector2(a.position.x - b.position.x, a.position.z - b.position.z).length())
	if a is KCombatCreature and b is KCombatCreature:
		var cells := _cells(b, b_lies)
		var over := 0
		for c: Vector2i in _cells(a, a_lies):
			var at := (b.global_transform.affine_inverse() * a.global_transform) * Vector3(c.x * CELL, 0, c.y * CELL)
			over += int(cells.has(Vector2i(roundi(at.x / CELL), roundi(at.z / CELL))))
		return sqrt(over) * CELL
	return _in_beast(b.position, a, a_lies) if a is KCombatCreature else _in_beast(a.position, b, b_lies)


func _in_beast(man: Vector3, beast: KCombatCreature, lies: bool) -> float:
	var cells := _cells(beast, lies)
	var at := beast.global_transform.affine_inverse() * man
	var near := INF
	for i in range(-3, 4):
		for j in range(-3, 4):
			var c := Vector2i(roundi(at.x / CELL) + i, roundi(at.z / CELL) + j)
			if cells.has(c):
				near = minf(near, Vector2(c.x * CELL - at.x, c.y * CELL - at.z).length())
	return maxf(0.0, 0.25 - near)


## bout `n` of a card, from the gates in to the gates out, and the fallen dragged off: {phase -> [looks at two who were near, how many of
## them found one in the other, the worst, who]}, and what else is asked of it. `faults`: what is taken out of it
func _bout(key: String, n: int, skill: float = 0.0, faults: Array = []) -> Dictionary:
	drawn.clear()
	var card := {}
	for c: Dictionary in Plan.CARDS:
		if c["key"] == key:
			card = c.duplicate(true)
	if skill > 0.0:
		card["skill"] = {"a": skill}
	var P := arena.get("plan") as KArenaPlan
	P.card = card
	P.n_bouts = n
	P.phase = "enter"
	P.t = 0.0
	P.stage_now = []
	P.pairs = []
	seed(n * 7919)
	arena.call("_spawn_fighters", card)
	var all: Array = (arena.get("fighters") as Array).duplicate()
	if faults.has("no file"):
		for side: String in ["party", "foe"]:
			var own := all.filter(func(f: Dictionary) -> bool: return f["side"] == side)
			for i in own.size():
				(own[i]["node"] as Node3D).position = Plan.offstage(own[i]["home"]) + Vector3(0, 0, 1.4 * i * (1.0 if own[i]["home"] == "W" else -1.0))
	var got := {"walk in": [0, 0, 0.0, ""], "fight": [0, 0, 0.0, ""], "walk out": [0, 0, 0.0, ""], "drag": [0, 0, 0.0, ""],
		"last": {}, "wait": {}, "won": "", "out": 0, "up": 0, "step": 0.0, "crew": INF, "dragged": 0, "gates": 0}
	var t := 0.0
	var hands := {}
	var gone := {}
	arena.set("paused", false)
	while t < 200.0:
		var was := P.phase
		if faults.has("no fight") and P.phase == "fight":
			break
		if faults.has("all at once") and P.phase == "after" and P.t > float(arena.get("SALUTE_S")) - 0.1:
			for f: Dictionary in all:
				if not arena.call("_is_down", f["node"]) and arena.call("_waits", f["node"]):
					f["node"].call("go_to", P.way_out(f["home"], f["node"].position))
		arena.call("_process", STEP)
		t += STEP
		if was == "enter" and P.phase == "fight":
			var fight: Node = arena.get("combat")
			(fight.get("director").get("rng") as RandomNumberGenerator).seed = n * 104729
			for r: Dictionary in fight.get("fighters"):
				(r["ai"].get("_rng") as RandomNumberGenerator).seed = hash("%s|%d" % [r["ai"].get("label"), n])
			if faults.has("not solid"):
				fight.set("solid", false)
			fight.get("director").connect("exchange_started", func(e: Dictionary) -> void:
				for f: Dictionary in all:
					if (e["attacker"] as KCombatBrain).actor_3d == f["node"]:
						got["last"][f["kind"]] = P.clock)
		# (how long each goes without a blow)
		if P.phase == "fight":
			for f: Dictionary in all:
				if not arena.call("_is_down", f["node"]):
					got["wait"][f["kind"]] = maxf(got["wait"].get(f["kind"], 0.0), P.clock - got["last"].get_or_add(f["kind"], P.clock))
		if was == "fight" and P.phase == "after":
			got["won"] = P.winner
		if P.phase == "change" and was != "change":
			got["dragged"] = P.pairs.size()
			got["gates"] = P.pairs.reduce(func(by: Dictionary, p: Dictionary) -> Dictionary: return by.merged({p["gate"]: true}), {}).size()
		if faults.has("all pairs at once"):
			_at_once(P.pairs.filter(func(p: Dictionary) -> bool: return p.has("from")))
		var pulled := P.pairs.any(func(p: Dictionary) -> bool: return p.has("road"))      # (sent in to them)
		var now := {}
		for i: int in arena.get("drag_hands"):
			var at: Vector3 = arena.get("drag_hands")[i]["pos"]
			now[i] = at
			if hands.has(i) and at.length() < SIGHT_R:
				got["step"] = maxf(got["step"], at.distance_to(hands[i]))
		hands = now
		for f: Dictionary in all:
			if P.phase in ["after", "change", "empty"] and is_instance_valid(f["node"]) and not arena.call("_is_down", f["node"]) and (f["node"] as Node3D).position.length() > SIGHT_R:
				gone[f["node"]] = true
		if P.phase in ["change", "empty"] and P.pairs.is_empty():
			break
		if roundi(t / STEP) % LOOK != 0:
			continue
		var phase: String = "drag" if pulled else {"enter": "walk in", "fight": "fight", "after": "walk out" if arena.get("_after_walk") else "fight"}.get(P.phase, "drag")
		_look(all.filter(func(f: Dictionary) -> bool: return is_instance_valid(f["node"])), got, phase)
		if pulled:
			got["crew"] = minf(got["crew"], _crew_room(all, now))
	arena.set("paused", true)
	got["up"] = all.filter(func(f: Dictionary) -> bool: return is_instance_valid(f["node"]) and not arena.call("_is_down", f["node"])).size()
	got["out"] = gone.size()
	await process_frame
	return got


## the fault: every pair takes theirs off at the same moment, to be at the gate together
static func _at_once(pairs: Array) -> void:
	for p: Dictionary in pairs:
		if not p.has("at once"):
			var there: float = pairs.map(func(o: Dictionary) -> float: return float(o["from"]) + float(o["L"]) / Plan.HAUL_MPS).max()
			var later := there - float(p["L"]) / Plan.HAUL_MPS - float(p["from"])
			p["at once"] = true
			for way: Array in p["ways"]:
				for leg: Array in way.slice(-(p["pull"] as Array).size()):
					leg[0] += later
			p["from"] += later


func _look(all: Array, got: Dictionary, phase: String) -> void:
	for i in all.size():
		for j in range(i + 1, all.size()):
			var a := all[i]["node"] as Node3D
			var b := all[j]["node"] as Node3D
			if a.position.distance_to(b.position) > 6.0 or a.position.length() > SIGHT_R or b.position.length() > SIGHT_R:
				continue
			var lies := [arena.call("_is_down", a), arena.call("_is_down", b)]
			# (over a man who is down one steps; and one still falling lies nowhere yet)
			if lies[0] and not a is KCombatCreature and not b is KCombatCreature or lies[1] and not b is KCombatCreature and not a is KCombatCreature:
				continue
			if [a, b].any(func(x: Node3D) -> bool: return arena.call("_is_down", x) and (arena.get("combat").call("fighter", x)["brain"] as KCombatBrain).state_time < 1.0):
				continue
			if phase != "drag" and (lies[0] and not a is KCombatCreature or lies[1] and not b is KCombatCreature):
				continue
			var into: Array = got["walk out" if phase == "drag" and not lies.has(true) else phase]
			var deep := _in(a, b, lies[0], lies[1])
			into[0] += 1
			into[1] += int(deep > SKIN)
			if deep > float(into[2]):
				into[2] = deep
				into[3] = "%s and %s" % [all[i]["kind"], all[j]["kind"]]


## the least that is clear between an attendant and a beast that is dragged, or a hand of another pair
func _crew_room(all: Array, hands: Dictionary) -> float:
	var out := INF
	for i: int in hands:
		var at: Vector3 = hands[i]
		if at.length() > SIGHT_R:
			continue
		for j: int in hands:
			if j / 2 != i / 2:
				out = minf(out, at.distance_to(hands[j]) - 0.5)
		for f: Dictionary in all:
			if is_instance_valid(f["node"]) and f["node"] is KCombatCreature and arena.call("_is_down", f["node"]):
				out = minf(out, SKIN - _in_beast(at, f["node"], true))
	return out


static func _say(got: Dictionary, phases: Array) -> String:
	return ", ".join(phases.map(func(p: String) -> String: return "%s %d of %d looks%s" % [p, got[p][1], got[p][0], " (%s, %.2f m)" % [got[p][3], got[p][2]] if got[p][1] > 0 else ""]))


static func _clear(got: Dictionary, phases: Array) -> bool:
	return phases.all(func(p: String) -> bool: return got[p][0] > 0 and got[p][1] == 0)


func _bouts() -> void:
	# one man and one beast, two men and one, men and men
	var foes := {}
	for key: String in ["shell", "noxii", "mixed", "hunt", "three_two"]:
		foes[key] = await _bout(key, 2)
	ok("nobody fights inside anybody, whoever is on the card", foes.values().all(func(g: Dictionary) -> bool: return _clear(g, ["fight"])),
		"; ".join(foes.keys().map(func(k: String) -> String: return "%s: %s" % [k, _say(foes[k], ["fight"])])))
	ok("nor do two of a side as they come in or go out", ["mixed", "hunt", "three_two"].all(func(k: String) -> bool: return foes[k]["walk in"][0] > 0 and foes[k]["walk in"][1] == 0 and foes[k]["walk out"][1] == 0),
		_say(foes["three_two"], ["walk in", "walk out"]))
	var loose := await _bout("shell", 2, 0.0, ["not solid"])
	ok("where bodies are not solid a man fights inside the beetle (fault)", loose["fight"][1] * 10 > loose["fight"][0], _say(loose, ["fight"]))

	# two beasts and one man, who falls: they come in, fight and go out
	var beasts := await _bout("swarm", 3, 0.8)
	ok("two beasts come in one behind the other, and fight one man in neither him nor each other", beasts["won"] == "b" and _clear(beasts, ["walk in", "fight"]), _say(beasts, ["walk in", "fight"]))
	ok("both live, and leave one behind the other", beasts["up"] == 2 and beasts["out"] == 2 and _clear(beasts, ["walk out"]), "%d of %d are out; %s" % [beasts["out"], beasts["up"], _say(beasts, ["walk out"])])
	var crush := await _bout("swarm", 3, 0.8, ["no file", "no fight"])
	ok("with no file kept at the gate they come in one inside the other (fault)", crush["walk in"][1] > 0, _say(crush, ["walk in"]))
	var rush := await _bout("swarm", 3, 0.8, ["all at once"])
	ok("sent off at once they go out one inside the other (fault)", rush["walk out"][1] > 0, _say(rush, ["walk out"]))

	# ... and both fall, the second where it would come down on the first
	# (they are taken off by the gate each lies nearer to: each by another, and both by one)
	var fallen := [await _bout("swarm", 2, 3.0), await _bout("swarm", 1, 3.0)]
	ok("both beasts get at him, not one waiting out of reach behind the other", ([beasts] + fallen).all(func(g: Dictionary) -> bool: return maxf(g["wait"]["beetle"], g["wait"]["lizard"]) < WAIT_S),
		"the longest without a blow, in seconds: %s" % "; ".join(([beasts] + fallen).map(func(g: Dictionary) -> String: return str(g["wait"]))))
	ok("two beasts struck down lie clear of each other, and are dragged off one behind the other, or each by a gate", fallen.map(func(g: Dictionary) -> int: return g["gates"]) == [2, 1]
		and fallen.all(func(g: Dictionary) -> bool: return g["won"] == "a" and g["dragged"] == 2 and _clear(g, ["drag"])), "; ".join(fallen.map(func(g: Dictionary) -> String: return _say(g, ["drag"]))))
	ok("by attendants who stand clear of them and of the other pair, and walk every step", fallen.all(func(g: Dictionary) -> bool: return g["crew"] > 0.0 and g["step"] < 0.15),
		"; ".join(fallen.map(func(g: Dictionary) -> String: return "%.2f m clear, %.2f m the longest step in a frame" % [g["crew"], g["step"]])))
	var heap := await _bout("swarm", 1, 3.0, ["all pairs at once"])
	ok("with both pairs at the gate at once they go through one another (fault)", heap["drag"][1] > 0 or heap["crew"] < 0.0, "%s; %.2f m clear" % [_say(heap, ["drag"]), heap["crew"]])
