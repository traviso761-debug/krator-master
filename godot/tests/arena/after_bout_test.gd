extends SceneTree
## A bout is over: the fallen are fetched and drawn off, and the set they fought in is struck. Every card, by the show's own steps
## (thunderdome_arena.gd `_process`), from the end of the bout until the last of the fallen is off stage. Nobody fights here, for many ends
## of a bout are wanted and few of its blows: the fighters are put down at drawn places in the circle, and the fight engine strikes a whole
## side of them down where they stand, and some of the other. In some bouts one of the winners falls too, as he walks out; and some are
## called off, with men down on both sides. Ten times a second all who are in sight are looked at from above: who stands by his shoulders, a
## man who lies by his bones, from his feet to his head, a beast by its mesh on its bones, a set piece by its box, and by its sledge's when it
## is hauled. Checks:
##   nobody who has fallen, lying or drawn off, is in a piece of the set or in the hands who haul it, and nor is an attendant who comes for him;
##   nobody is drawn through anybody else, and no attendant goes through anybody;
##   they have him by the shoulders all the way, and come and go, they and he, where nobody sees it;
##   all of it is done in half a change, at other paces of the show too.
## The fault it must catch: the attendants sent in only when the set is struck, as they once were.
##   <godot> --headless --path godot --script res://tests/arena/after_bout_test.gd

const Plan := preload("res://arena/arena_plan.gd")
const Solid := preload("res://tests/arena/solid_bodies_test.gd")
const STEP := 1.0 / 30.0
const LOOK := 3                    # frames between two looks
const SKIN := 0.1                  # two that touch by less than this are not in one another
const SIGHT_R := 24.0              # past the gates' corridors nobody sees them
const MAN_R := 0.25                # a man's shoulders, to either side of his middle
const PUT_OFF_S := 22.0            # (the fault: so much later than they do, they go in as the set is struck)

var fails := 0
var passes := 0
var arena: Node3D = null
var drawn := {}                    # beast -> the squares its mesh is over, as it lies or as it stands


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
	(arena.get("crowd") as Node).free()             # (nobody watches: who goes over the sand is what is looked at)
	arena.set("crowd", null)

	var ends: Array = []
	for card: Dictionary in Plan.CARDS:
		for how: String in ["won", "won late", "called off" if card["a"].size() + card["b"].size() > 2 else "won"]:
			ends.append(await _end_of(card, how, ends.size()))
	var all := _sum(ends)
	print("ENDS  %d bouts, %d fallen, %d of them as they walked out; the last is off the sand %.1f s after the set begins to be struck, and off stage at %.1f s" % [
		ends.size(), all["fallen"], all["late"], all["sand"], all["off"]])
	ok("nobody who has fallen lies in a piece of the set, or is drawn through one", _clear(all, ["fallen, set"]), _say(all, ["fallen, set"]))
	ok("... or through the hands who come to haul it", _clear(all, ["fallen, crew"]), _say(all, ["fallen, crew"]))
	ok("no attendant goes through a piece or through those hands", _clear(all, ["attendant, set", "attendant, crew"]), _say(all, ["attendant, set", "attendant, crew"]))
	# (one who falls in the way of those who are running in already, they do not go round)
	var due := _sum(ends.filter(func(e: Dictionary) -> bool: return e["late"] == 0))
	ok("nobody is drawn through anybody else, on his feet or down", _clear(due, ["drawn, anybody"]), _say(due, ["drawn, anybody"]))
	ok("no attendant goes through anybody, or another pair", _clear(due, ["attendant, anybody"]), _say(due, ["attendant, anybody"]))
	ok("everybody who falls is fetched, and is off stage before the next set comes in", all["left"] == 0 and all["fallen"] > ends.size() and all["off"] < Plan.CHANGE_S * 0.5,
		"%d of %d are left; %.1f s of %.0f" % [all["left"], all["fallen"], all["off"], Plan.CHANGE_S * 0.5])
	ok("his attendants have him by the shoulders, or a beast by its end, all the way", all["held"] < 0.8 and all["held"] > 0.0, "%.2f m from it at the most" % all["held"])
	ok("they come from off stage and go off it, and so does he", all["seen"] > SIGHT_R + 1.0, "no nearer than %.1f m" % all["seen"])
	ok("and they run, or walk with him, every step of it", all["step"] < Plan.RUN_MPS * STEP * 1.1, "%.2f m the longest step in a frame" % all["step"])

	var paces: Array = []
	for pace: float in [0.25, 2.0]:
		for key: String in ["three_two", "swarm"]:
			paces.append(await _end_of(_card(key), "won late", ends.size() + paces.size(), pace))
	var other := _sum(paces)
	ok("so it is when the show goes four times as fast, or half as fast", _clear(other, ["fallen, set", "fallen, crew", "attendant, set", "attendant, crew"]) and other["left"] == 0 and other["off"] < Plan.CHANGE_S * 0.5,
		"%s; %d of %d are left, %.1f s" % [_say(other, ["fallen, set", "fallen, crew", "attendant, set", "attendant, crew"]), other["left"], other["fallen"], other["off"]])

	var old := _sum([await _end_of(_card("three_two"), "won", 6, 1.0, PUT_OFF_S), await _end_of(_card("swarm"), "won", 18, 1.0, PUT_OFF_S)])
	ok("attendants who are sent in only as the set is struck drag them through it, and go through it themselves (fault)",
		["fallen, set", "fallen, crew", "attendant, set", "attendant, crew"].all(func(k: String) -> bool: return old["looks"][k][1] > 0), _say(old, old["looks"].keys()))
	print("SUMMARY after_bout passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


static func _card(key: String) -> Dictionary:
	return Plan.CARDS.filter(func(c: Dictionary) -> bool: return c["key"] == key)[0]


static func _blank() -> Dictionary:
	var looks := {}
	for k: String in ["fallen, set", "fallen, crew", "attendant, set", "attendant, crew", "drawn, anybody", "attendant, anybody"]:
		looks[k] = [0, 0, 0.0, ""]
	return {"looks": looks, "fallen": 0, "late": 0, "left": 0, "sand": -INF, "off": -INF, "held": 0.0, "seen": INF, "step": 0.0}


static func _sum(ends: Array) -> Dictionary:
	var out := _blank()
	for e: Dictionary in ends:
		for k: String in out["looks"]:
			var into: Array = out["looks"][k]
			var one: Array = e["looks"][k]
			out["looks"][k] = [into[0] + one[0], into[1] + one[1], maxf(into[2], one[2]), one[3] if one[2] > into[2] else into[3]]
		for k: String in ["fallen", "late", "left"]:
			out[k] += e[k]
		for k: String in ["sand", "off", "held", "step"]:
			out[k] = maxf(out[k], e[k])
		out["seen"] = minf(out["seen"], e["seen"])
	return out


static func _clear(got: Dictionary, kinds: Array) -> bool:
	return kinds.all(func(k: String) -> bool: return got["looks"][k][0] > 0 and got["looks"][k][1] == 0)


static func _say(got: Dictionary, kinds: Array) -> String:
	return "; ".join(kinds.map(func(k: String) -> String:
		var one: Array = got["looks"][k]
		return "%s: %d of %d looks%s" % [k, one[1], one[0], " (%s, %.2f m)" % [one[3], one[2]] if one[1] > 0 else ""]))


# ---- the end of a bout ----

## a bout of this card that ends so (`how`), its places and its fallen drawn by `n`, until all of them are off stage: {looks: {who, and in whom ->
## [looks at two who were near, how many of them found one in the other, the worst, who and when]}, and what else is asked of it}
func _end_of(card: Dictionary, how: String, n: int, pace: float = 1.0, put_off: float = 0.0) -> Dictionary:
	var P := arena.get("plan") as KArenaPlan
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 17
	drawn.clear()
	P.pace = pace
	P.card = card
	P.next_card = {}
	P.n_bouts = n
	P.bout_i = 0
	P.pairs = []
	P.stage_now = []
	P.call("_set_stage", card, P.clock - 500.0 * pace)               # (it has long been in)
	P.phase = "enter"
	P.t = Plan.ENTER_S * pace - STEP * 0.5
	arena.call("_spawn_fighters", card)
	var all: Array = (arena.get("fighters") as Array).duplicate()
	for f: Dictionary in all:
		var way: Array = f["node"].get("path")
		_put(f["node"], way[-1], Plan.inward_yaw(f["home"]))
	arena.set("paused", false)
	arena.call("_process", STEP)                                     # (the gong)
	var late := _strike(all, how, rng)
	if how == "called off":
		P.t = Plan.FIGHT_MAX_S * pace - STEP * 0.5

	var got := _blank()
	var fell := {}                 # which of them lies -> [since when, where he is, at the last look]
	var hands := {}
	var k := 0
	while k < 60.0 / STEP * maxf(1.0, pace) * 2.0:
		arena.call("_process", STEP)
		k += 1
		var T := P.t / pace - (Plan.AFTER_S if P.phase == "after" else 0.0)
		if P.phase == "fight":
			continue
		if not late.is_empty() and is_instance_valid(late["node"]) and not arena.call("_is_down", late["node"]) \
				and (T >= late["at"] if late.has("at") else absf(late["node"].position.x) >= late["x"]):
			_down(late["node"])
			got["late"] += 1
		if put_off > 0.0:
			for p: Dictionary in P.pairs:
				if p.has("from") and not p.has("put off"):
					p["put off"] = true
					p["from"] += put_off
					p["ready"] += put_off
					for way: Array in p["ways"]:
						for leg: Array in way:
							leg[0] += put_off
		# where they come from and go to, and how fast
		var now := {}
		for i: int in arena.get("drag_hands"):
			now[i] = arena.get("drag_hands")[i]["pos"]
			if not hands.has(i):
				got["seen"] = minf(got["seen"], now[i].length())
			elif now[i].length() < SIGHT_R:
				got["step"] = maxf(got["step"], now[i].distance_to(hands[i]) * pace)
		for i: int in hands:
			if not now.has(i):
				got["seen"] = minf(got["seen"], hands[i].length())
		hands = now
		for i in all.size():
			if _is_there(all[i]):
				var node: Node3D = all[i]["node"]
				if arena.call("_is_down", node):
					fell[i] = [fell[i][0] if fell.has(i) else P.clock, node.position]
					if absf(node.position.x) < Plan.PIT_GATE[0]:
						got["sand"] = maxf(got["sand"], T)
			elif fell.has(i) and fell[i][1] != Vector3.INF:
				got["seen"] = minf(got["seen"], fell[i][1].length())
				got["off"] = maxf(got["off"], T)
				fell[i][1] = Vector3.INF
		if k % LOOK == 0:
			_look(P, all, fell, T, got)
		if P.phase == "change" and (T > Plan.CHANGE_S * 0.5 or now.is_empty() and fell.values().all(func(l: Array) -> bool: return l[1] == Vector3.INF)):
			break
	arena.set("paused", true)
	got["fallen"] = fell.size()
	got["left"] = fell.values().filter(func(l: Array) -> bool: return l[1] != Vector3.INF).size()
	P.pace = 1.0
	await process_frame
	return got


static func _is_there(f: Dictionary) -> bool:
	return is_instance_valid(f["node"]) and not (f["node"] as Node3D).is_queued_for_deletion()


static func _put(node: Node3D, at: Vector3, yaw: float) -> void:
	node.call("stop")
	node.position = at
	node.set("yaw", yaw)
	node.rotation = Vector3(0, yaw, 0)
	if node.has_method("sync_holder"):
		node.call("sync_holder")


func _down(node: Node3D) -> void:
	var fight: Node = arena.get("combat")
	fight.call("_down", fight.call("fighter", node), {}, "", "dead")


## puts the fighters down here and there in the circle, none in another, and strikes down those who are to fall in the bout. Back comes
## the one who is to fall as he walks out, if one is: {node, and at: the second of the change, or x: how far out}
func _strike(all: Array, how: String, rng: RandomNumberGenerator) -> Dictionary:
	var spots: Array = []
	for f: Dictionary in all:
		# (none at the very edge: a man falls about as far as this from where he stood, and is not to fall on the set)
		var reach := maxf((arena.call("_size", f["node"]) as Vector3).z * 0.5, 1.2)
		var at := Vector3.ZERO
		for i in range(200):
			at = Plan.in_circle(Vector3(0, 0, Plan.FIGHT_R * sqrt(rng.randf())).rotated(Vector3.UP, rng.randf() * TAU), reach)
			if spots.all(func(s: Array) -> bool: return at.distance_to(s[0]) > reach + s[1]):
				break
		spots.append([at, reach])
		_put(f["node"], at, rng.randf() * TAU)
	var sides: Array = ["party", "foe"].map(func(s: String) -> Array: return all.filter(func(f: Dictionary) -> bool: return f["side"] == s))
	if rng.randf() < 0.5:
		sides.reverse()
	if how != "called off":
		for f: Dictionary in sides[0]:
			_down(f["node"])
	for side: Array in sides if how == "called off" else [sides[1]]:
		for f: Dictionary in side.slice(1):
			if rng.randf() < 0.6:
				_down(f["node"])
	if how != "won late":
		return {}
	return {"node": sides[1][0]["node"], "at": rng.randf_range(-9.0, -1.0)} if rng.randf() < 0.5 else {"node": sides[1][0]["node"], "x": rng.randf_range(7.0, 23.0)}


# ---- who is in whom ----

func _look(P: KArenaPlan, all: Array, fell: Dictionary, T: float, got: Dictionary) -> void:
	var by := {}                   # who is drawn off, or about to be -> his pair
	for p: Dictionary in P.pairs:
		if p.has("who"):
			by[p["who"]["node"]] = p
	var others: Array = []         # [from above, what he is, node]: the fighters
	for i in all.size():
		if not _is_there(all[i]):
			continue
		var node: Node3D = all[i]["node"]
		var lies: bool = arena.call("_is_down", node)
		if lies and P.clock - fell[i][0] < P.pace:
			continue               # (still falling, he lies nowhere yet)
		others.append([_beast(node, lies) if node is KCombatCreature else (_man(node) if lies else _shape([_flat(node.position)], MAN_R)), all[i]["kind"], node, lies])
	var attendants: Array = []     # [from above, which, node: whom he comes for]
	for i: int in arena.get("drag_hands"):
		var his: Array = by.values().filter(func(p: Dictionary) -> bool: return p["n"] == i / 2)
		attendants.append([_shape([_flat(arena.get("drag_hands")[i]["pos"])], MAN_R), i, his[0]["who"]["node"] if not his.is_empty() else null])
	var set_now: Array = []
	var crews: Array = []
	for s: Dictionary in P.stage_now:
		var at: Dictionary = P.piece_at(s)
		if at["shown"]:
			var half := Vector2(Plan.PIECES[s["kind"]][2], Plan.PIECES[s["kind"]][3]) + (Vector2(0.25, 0.1) if at["moving"] else Vector2.ZERO)
			set_now.append([Transform3D(Basis(Vector3.UP, at["yaw"]), at["pos"]).affine_inverse(), half, s["kind"]])
		for h: Dictionary in at["hands"]:
			crews.append([_shape([_flat(h["pos"])], MAN_R), "a hand of the %s" % s["kind"]])

	for o: Array in others:
		if not o[3] or (o[0][2] as Vector2).length() > SIGHT_R:
			continue
		for s: Array in set_now:
			_note(got, "fallen, set", _in_box(o[0], s), "%s in the %s" % [o[1], s[2]], T)
		for c: Array in crews:
			_note(got, "fallen, crew", _in(o[0], c[0]), "%s and %s" % [o[1], c[1]], T)
		var pair: Dictionary = by.get(o[2], {})
		if P.clock < float(pair.get("from", INF)) * P.pace:
			continue
		for q: Array in others:
			if q != o:
				_note(got, "drawn, anybody", _in(o[0], q[0]), "%s and %s" % [o[1], q[1]], T)
		for a: Array in attendants:
			if a[2] != o[2]:
				_note(got, "drawn, anybody", _in(o[0], a[0]), "%s and an attendant" % o[1], T)
		# (brought round to the way he is drawn, his attendants have him by this end)
		if P.clock > (float(pair["from"]) + float(arena.get("ROUND_S"))) * P.pace:
			var mine: Array = attendants.filter(func(a: Array) -> bool: return a[2] == o[2])
			var grip: Vector2 = (mine[0][0][2] + mine[1][0][2]) * 0.5
			got["held"] = maxf(got["held"], (o[0][0] as Array).map(func(p: Vector2) -> float: return p.distance_to(grip)).min())
	for a: Array in attendants:
		if (a[0][2] as Vector2).length() > SIGHT_R:
			continue
		for s: Array in set_now:
			_note(got, "attendant, set", _in_box(a[0], s), "one in the %s" % s[2], T)
		for c: Array in crews:
			_note(got, "attendant, crew", _in(a[0], c[0]), "one and %s" % c[1], T)
		for o: Array in others:
			if o[2] != a[2]:
				_note(got, "attendant, anybody", _in(a[0], o[0]), "one and %s" % o[1], T)
		for b: Array in attendants:
			if b[1] / 2 > a[1] / 2:
				_note(got, "attendant, anybody", _in(a[0], b[0]), "one and one of another pair", T)


## (less than none: they are so far apart; -INF: not near)
static func _note(got: Dictionary, kind: String, deep: float, who: String, T: float) -> void:
	if deep == -INF:
		return
	var into: Array = got["looks"][kind]
	into[0] += 1
	into[1] += int(deep > SKIN)
	if deep > into[2]:
		into[2] = deep
		into[3] = "%s at %.1f s" % [who, T]


static func _flat(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z)


## one from above: [his points, how far he is to every side of them, their middle, how far all of him is from there]
static func _shape(pts: Array, r: float) -> Array:
	var mid := Vector2.ZERO
	for p: Vector2 in pts:
		mid += p / pts.size()
	return [pts, r, mid, pts.map(func(p: Vector2) -> float: return p.distance_to(mid)).max() + r]


## a man as he lies: between his feet, his hips, his head
func _man(body: Node3D) -> Array:
	body.call("sync_holder")
	var bones: Skeleton3D = body.get("fig").skeleton
	var line: Array = [["LeftFoot", "RightFoot"], ["Hips"], ["Head"]].map(func(ids: Array) -> Vector2:
		var at := Vector2.ZERO
		for id: String in ids:
			at += _flat(bones.global_transform * bones.get_bone_global_pose(bones.find_bone(id)).origin) / ids.size()
		return at)
	var pts: Array = []
	for i in range(1, line.size()):
		for j in range(6):
			pts.append((line[i - 1] as Vector2).lerp(line[i], j / 5.0))
	return _shape(pts, MAN_R)


func _beast(c: KCombatCreature, lies: bool) -> Array:
	if not drawn.has([c, lies]):
		drawn[[c, lies]] = Solid._over(c).keys()
	var at := c.global_transform
	return _shape((drawn[[c, lies]] as Array).map(func(s: Vector2i) -> Vector2: return _flat(at * Vector3(s.x * Solid.CELL, 0, s.y * Solid.CELL))), Solid.CELL * 0.5)


## how deep two are in one another
static func _in(a: Array, b: Array) -> float:
	if (a[2] as Vector2).distance_to(b[2]) > a[3] + b[3] + 0.5:
		return -INF
	var near := INF
	for p: Vector2 in a[0]:
		for q: Vector2 in b[0]:
			near = minf(near, p.distance_squared_to(q))
	return a[1] + b[1] - sqrt(near)


## how deep one is in what stands or is hauled there: [into its own space, half its size]
static func _in_box(a: Array, box: Array) -> float:
	var half: Vector2 = box[1]
	var mid: Vector3 = (box[0] as Transform3D) * Vector3(a[2].x, 0, a[2].y)
	if Vector2(mid.x, mid.z).length() > half.length() + a[3] + 0.5:
		return -INF
	var deep := -INF
	for p: Vector2 in a[0]:
		var at: Vector3 = (box[0] as Transform3D) * Vector3(p.x, 0, p.y)
		var by := Vector2(absf(at.x), absf(at.z)) - half
		deep = maxf(deep, a[1] - by.max(Vector2.ZERO).length() - minf(0.0, maxf(by.x, by.y)))
	return deep
