extends Node3D
## THE HOUSE'S PEOPLE AS ONE SEES THEM. The sim (ls_sim_layer.gd) says of everybody where he is, what he does there and what he carries; here that is made into a movement, a
## thing in the hands and a place under the feet or the hips, and ls_bodies.gd draws it. Nobody is moved here: `citizen_pos` is the sim's word, this only turns people, sits
## them down where their seat is, and eases the one into the other.
##   _st        citizen id -> {at, yaw, tall, on, n, move, head}: for whoever speaks to them or draws a line round them (ls_touch.gd)
##   facing()   whom one is looking at, near enough to be spoken to

const Bodies := preload("res://longsong/ls_bodies.gd")
const Dress := preload("res://longsong/ls_dress.gd")
const FAR_M := 170.0
const FEET := 15.0                     # so near the eye a foot is set by a ray and not by the web of ways
const BODIES := 10                     # so many of the nearest stop whoever walks into them
const GIVES_S := 0.9
const LOW := 0.34                      # a seat lower than this is sat on with folded legs

# ------------------------------------------------------------------ an act (or what is worked at), by how one is placed there: [movement, how often]; the tunic's own come first where there are any
const STAND := {
	"GUARD": {"tunic": [["spear", 8], ["watch", 2]], "robe": [["behind", 3], ["folded", 3], ["watch", 1]]},
	"TALK": {"": [["talk", 5], ["tell", 4], ["agree", 4], ["folded", 2], ["listen", 0]]},
	"DEBATE": {"": [["debate", 7], ["talk", 2], ["agree", 1]]},
	"DRILL": {"tunic": [["kata", 6], ["spar", 1], ["block", 1]], "robe": [["watch", 1]]}, "DRILL.master": {"": [["watch", 4], ["point", 2], ["behind", 3]]},
	"WATCH": {"": [["watch", 5], ["folded", 4], ["behind", 2], ["stand", 2], ["talk", 1]]},
	"PRAY": {"": [["wait", 6], ["pray", 1], ["prostrate", 1]]}, "PILGRIM": {"": [["wait", 4], ["prostrate", 3], ["pray", 2], ["watch", 2]]},
	"RITE": {"": [["wait", 3], ["lamp", 1]]}, "RITE.horns": {"": [["orate", 1]]},
	"STUDY": {"": [["peer", 6], ["wait", 1]]}, "READ_IN": {"": [["peer", 6], ["wait", 1]]}, "KEEP": {"": [["peer", 2], ["wait", 2], ["behind", 2]]},
	"EAT": {"": [["eat", 1]]}, "WASH": {"": [["knead", 1]]}, "SWEEP": {"": [["sweep", 1]]}, "BOW": {"": [["bow", 1]]}, "SICK": {"": [["give", 1], ["wait", 2]]}, "AUDIENCE": {"": [["tell", 3], ["wait", 2], ["talk", 2]]},
	"STAND": {"": [["wait", 3], ["folded", 3], ["stand", 3], ["behind", 2]]}, "QUEUE": {"": [["wait", 3], ["folded", 2], ["stand", 3], ["talk", 1]]}, "REST": {"": [["folded", 3], ["talk", 3], ["agree", 2], ["behind", 2], ["stand", 2]]},
	"cook": {"": [["stir", 5], ["knead", 3], ["pour", 1]]}, "brew": {"": [["pour", 3], ["stir", 4]]}, "print": {"tunic": [["beat", 2], ["unload", 1], ["draw", 1]], "robe": [["knead", 3], ["peer", 1], ["draw", 1]]},
	"forge": {"tunic": [["beat", 4], ["bellows", 2]], "robe": [["tinker", 1]]}, "bind": {"": [["mend", 3], ["tinker", 2]]}, "mend": {"": [["mend", 3], ["tinker", 1]]}, "grind": {"tunic": [["crank", 3], ["unload", 1]], "robe": [["knead", 1]]},
	"weigh": {"": [["peer", 3], ["point", 1], ["give", 1]]}, "copy": {"": [["peer", 2], ["paint", 3]]}, "clerk": {"": [["peer", 3], ["agree", 1], ["point", 1]]}, "clean": {"": [["sweep", 4], ["knead", 1], ["water", 1]]},
	"launder": {"tunic": [["draw", 1], ["knead", 3], ["beat", 1]], "robe": [["knead", 1]]}, "garden": {"": [["plant", 4], ["water", 3], ["sweep", 1]]}, "repair": {"tunic": [["saw", 2], ["tinker", 2], ["beat", 1]], "robe": [["tinker", 2], ["lens", 1]]},
	"polish": {"": [["paint", 3], ["lens", 1]]}, "draw": {"": [["paint", 2], ["peer", 2]]}, "carry": {"tunic": [["unload", 3], ["wait", 1]], "robe": [["bear", 2], ["wait", 1]]}, "sweep": {"": [["sweep", 1]]},
	"fires": {"tunic": [["bellows", 1], ["stir", 2]], "robe": [["stir", 2], ["lamp", 1]]}, "porter": {"": [["behind", 2], ["folded", 2], ["agree", 1]]}, "arms": {"": [["paint", 2], ["behind", 1]]},
	"": {"": [["stand", 3], ["folded", 2], ["behind", 1]]},
}
const SIT := {
	"EAT": [["sitdrink", 8], ["sit", 2], ["hark", 3]], "STUDY": [["read", 5], ["write", 4], ["count", 1]], "READ_IN": [["read", 6], ["write", 3], ["hark", 0], ["doze", 0]], "WATCH": [["sit", 3], ["sit2", 3], ["sittalk", 1], ["hark", 2]],
	"REST": [["sit", 2], ["sit2", 2], ["sittalk", 4], ["doze", 1], ["sitdrink", 2]], "TALK": [["sittalk", 6], ["sit", 1], ["hark", 2]], "PRAY": [["sit2", 3], ["sit", 3]], "PILGRIM": [["sit", 3], ["sit2", 2], ["hark", 2]], "AUDIENCE": [["sittalk", 3], ["hark", 3]],
	"GUARD": [["sit", 2], ["sit2", 2]], "KEEP": [["hark", 2], ["write", 1], ["sit2", 2]], "clerk": [["write", 6], ["count", 2], ["read", 2]], "copy": [["write", 1]], "bind": [["count", 3], ["rub", 1]], "mend": [["rub", 1], ["count", 2]],
	"repair": [["count", 2], ["rub", 2]], "polish": [["rub", 1]], "draw": [["write", 1]], "weigh": [["count", 1]], "WASH": [["rub", 1]], "": [["sit", 3], ["sit2", 2], ["count", 1]],
}
const LAP := {
	"EAT": [["sup", 6], ["cross", 1]], "PRAY": [["chant", 6], ["cross", 2]], "PRAY.still": [["cross", 1]], "REST": [["cross", 3], ["gab", 3], ["nod", 1], ["sup", 1]], "STUDY": [["study", 4], ["scribe", 2]], "TALK": [["gab", 4], ["listen", 1], ["cross", 1]], "WATCH": [["cross", 3], ["listen", 1], ["gab", 1]],
	"KEEP": [["cross", 2], ["listen", 2]], "PILGRIM": [["cross", 2], ["chant", 1]], "WASH": [["cross", 1]], "clerk": [["scribe", 1]], "weigh": [["scribe", 1]], "polish": [["scribe", 1]], "garden": [["scribe", 1]], "": [["cross", 2], ["study", 1]],
}
const KNEEL := {"PRAY": [["pray", 5], ["prostrate", 2]], "PILGRIM": [["pray", 4], ["prostrate", 3]], "": [["pray", 1]]}
## what one walks with
const GOES := {"sack": "sack", "bale": "sack", "pack": "sack", "wood": "sack", "tray": "tray", "bowl": "tray", "basket": "basket", "jar": "basket", "pail": "basket"}
const WITH := {"staff": "staff", "broom": "broom", "lamp": "lamp", "book": "book"}
const NO_THING := ["lamp", "count", "eat", "horn"]      # (nothing in the hands there, or not always what HELD says)

var sim: Node3D = null
var host: Node3D = null
var B: Node3D = null
var drawn := 0
var _st := {}
var _solid: Array = []
var _lean := {}
var _own: Array[RID] = []
var _turn := 0
var _near: Array = []
var _on := false
var _poses := PackedStringArray()       # a seat's posture by its number (one "stand"s in some of them)


func setup(p_sim: Node3D, p_host: Node3D, _mats: Object, layers: int) -> void:
	sim = p_sim
	host = p_host
	name = "Residents"
	B = Bodies.new()
	B.name = "Bodies"
	add_child(B)
	_on = B.call("setup", layers, (sim.get("citizens") as Array).size() + 32)
	if sim.get("P") is Object and (sim.get("P") as Object).get("s_pose") is PackedStringArray:
		_poses = (sim.get("P") as Object).get("s_pose")
	if not _on:
		push_warning("LONGSONG nobody is drawn: the cut cloth (longsong/data/folk) is not there")
		return
	for j in BODIES:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.27
		cy.height = 1.7
		cs.shape = cy
		cs.position.y = 0.85
		b.add_child(cs)
		b.position = Vector3(0, -900.0 - 4.0 * j, 0)
		add_child(b)
		_solid.append(b)
		_own.append(b.get_rid())


## how somebody of the sim is dressed: `c["look"]`; on the drill floor everybody whose dress is long wears the short one
func _look(c: Dictionary, short: bool) -> Dictionary:
	var kind := str(c["look"])
	if kind == "warden" and str(c.get("calling", "")).contains("porter"):
		kind = "servant"
	if short and str((Dress.KINDS.get(kind, Dress.KINDS["lay"]) as Dictionary)["cut"]) == "robe":
		kind = "drill"
	return Dress.look(kind, int(c["i"]), str(c.get("sex", "")), str(c.get("age", "")))


static func _pick(l: Array, r: float) -> String:
	var sum := 0.0
	for q: Array in l:
		sum += float(q[1])
	r *= sum
	for q: Array in l:
		r -= float(q[1])
		if r < 0.0:
			return q[0]
	return (l[0] as Array)[0]


## [movement, what is in the hands, how one is placed: "at" | "way" | "seat" | "lie"]
func _how(c: Dictionary, cp: Dictionary, seat: Dictionary, L: Dictionary, clock: float) -> Array:
	var act := str(c["act"])
	var work := str(c.get("work", ""))
	var load := str(c.get("load", ""))
	var i := int(c["i"])
	if bool(cp["moving"]):
		if act == "KORA":
			return ["kora", "wheel", "way"]
		if GOES.has(load):
			var g: String = GOES[load]
			return [g, g, "way"]
		if WITH.has(load):
			return ["pace", WITH[load], "way"]
		return ["walk" if i % 3 != 0 else "pace", "", "way"]
	var h := float(seat.get("h", 0.0))
	var pose := str(seat.get("pose", "sit")) if not seat.is_empty() else (_poses[int(c["seat"])] if int(c.get("seat", -1)) >= 0 and int(c["seat"]) < _poses.size() else "")
	if act in ["SLEEP", "SICK"] and pose != "stand" and (pose == "lie" or act == "SLEEP"):
		return ["sleep", "", "lie"]
	# now and then somebody does the other thing that is done there: each at his own time, between a third of a minute and one and a half
	var long: float = 18.0 + 60.0 * float(sim.call("_h", i, 71))
	var slot := int((Time.get_ticks_msec() * 0.001 + 97.0 * float(sim.call("_h", i, 73))) / long)
	var r: float = sim.call("_h", i * 31 + slot, 77)
	var cut: String = L["cut"]
	if not seat.is_empty() and pose != "stand":
		if pose == "kneel":
			var k: Array = KNEEL.get(act, KNEEL[""])
			return [_pick(k, r), "", "at"]
		var low := h < LOW
		var T: Dictionary = LAP if low else SIT
		var key := work if T.has(work) and work != "" else act
		if low and act == "PRAY" and bool(sim.get("still_day")):
			key = "PRAY.still"
		var m := _pick(T.get(key, T[""]), r)
		return [m, _held(L, m), "seat"]
	var T2: Dictionary = STAND.get(act + "." + work, STAND.get(work, STAND.get(act, STAND[""]))) if work != "" else STAND.get(act, STAND[""])
	var m2 := _pick(T2.get(cut, T2.get("", [["stand", 1]])), r)
	var prop := _held(L, m2)
	if prop == "" and act in ["STAND", "GUARD", "QUEUE", "REST"] and WITH.has(load):
		prop = WITH[load]
	return [m2, prop, "at"]


func _held(L: Dictionary, m: String) -> String:
	return "" if m in NO_THING else Dress.held(L, m)


# ------------------------------------------------------------------ every frame
func draw(dt: float, eye: Vector3, shows: Callable) -> void:
	if not _on:
		return
	_turn += 1
	drawn = 0
	_near.clear()
	var pool: Dictionary = sim.call("in_pool")
	var side: String = sim.get("side_seen")
	var clock: float = sim.get("clock_min")
	var by_id: Dictionary = (sim.get("seats") as RefCounted).get("by_id")
	var space := get_world_3d().direct_space_state
	for c: Dictionary in sim.get("citizens"):
		var id: String = c["id"]
		var gone: bool = str(c["side"]) != side or bool(c.get("hid", true)) or pool.has(id)
		var d := INF if gone else (c["mv_at"] as Vector3).distance_to(eye)
		if d > FAR_M:
			if _st.has(id):
				B.call("hide_", int((_st[id] as Dictionary)["n"]))
				B.call("drop", int((_st[id] as Dictionary)["n"]))
				_st.erase(id)
			continue
		var s: Dictionary = _st.get(id, {})
		if s.is_empty() or d < 42.0 or (_turn + int(c["i"])) % 3 == 0:
			_place(c, s, d, dt * (1.0 if d < 42.0 else 3.0), clock, by_id, shows, space)
			s = _st[id]
		if bool(s["on"]):
			drawn += 1
			if d < 6.5:
				_near.append([d, s["at"], id])
	_solids(eye, dt)
	B.call("draw", dt, eye)


func _place(c: Dictionary, s: Dictionary, d: float, dt: float, clock: float, by_id: Dictionary, shows: Callable, space: PhysicsDirectSpaceState3D) -> void:
	var cp: Dictionary = sim.call("citizen_pos", c)
	var seat: Dictionary = by_id.get(str(cp["seat"]), {}) if cp.has("seat") else {}
	var at: Vector3 = cp["pos3"]
	var fresh := s.is_empty()
	var short: bool = str(c["act"]) == "DRILL" and not bool(cp["moving"])
	if fresh or bool(s["short"]) != short:
		var L := _look(c, short)
		if not fresh:
			B.call("drop", int(s["n"]))
		s = {"n": B.call("add", L), "look": L, "short": short, "at": at, "yaw": float(cp["yaw"]), "off": Vector3.ZERO, "way": 0.0, "move": "", "kind": "", "tall": float(L["size"]), "y": INF, "was": Vector3.INF, "head": 1.6, "on": false, "real": at}
		_st[c["id"]] = s
		fresh = true
	s["on"] = bool(shows.call(at)) if shows.is_valid() else true
	if not bool(s["on"]):
		B.call("hide_", int(s["n"]))
		s["kind"] = ""
		return
	if s["kind"] == "":
		fresh = true
	var L: Dictionary = s["look"]
	var h := _how(c, cp, seat, L, clock)
	var move: String = h[0]
	var kind: String = h[2]
	var size: float = s["tall"]
	var m: Array = B.call("move_of", L["b"], move)
	var hang: Array = m[5]
	var yaw: float = cp["yaw"]
	var to := at
	match kind:
		"seat", "lie":
			var on := Vector3((seat["at"] as Vector3).x, float(seat["floor_y"]) + float(seat["h"]), (seat["at"] as Vector3).z) if not seat.is_empty() else at
			var y := on.y + 0.11 - float(hang[1]) * size if kind == "seat" else on.y + 0.05
			if kind == "seat" and not seat.is_empty() and float(seat["h"]) >= LOW:      # (feet neither in the floor nor far above it)
				y = clampf(y, float(seat["floor_y"]) - 0.03, float(seat["floor_y"]) + 0.10)
			to = Vector3(on.x, y, on.z) - Basis(Vector3.UP, yaw) * Vector3(float(hang[0]), 0.0, float(hang[2])) * size
		_:
			if d < FEET and (kind == "way" or (s["was"] as Vector3).distance_squared_to(at) > 0.0004):      # (the floor as it is built: a tread, a kerb, a mat)
				s["y"] = _floor(space, at)
				s["was"] = at
			elif d >= FEET:
				s["y"] = INF
				s["was"] = Vector3.INF
			if float(s["y"]) != INF:
				to.y = float(s["y"])
	if c.has("greet") and clock < float(c["greet"]):
		if kind == "at":
			var e: Vector3 = host.call("eye_feet")
			yaw = atan2(e.x - to.x, e.z - to.z)
			move = "talk" if B.call("has", L["b"], "talk") else move
			m = B.call("move_of", L["b"], move)
	var gone := Vector2(at.x - (s["real"] as Vector3).x, at.z - (s["real"] as Vector3).z).length()
	s["real"] = at
	if fresh:
		s["off"] = Vector3.ZERO
		s["yaw"] = yaw
	elif kind != s["kind"] and not (kind == "at" and s["kind"] == "way"):
		var gap: Vector3 = (s["at"] as Vector3) - to
		s["off"] = gap if gap.length() < 1.6 else Vector3.ZERO
	s["off"] = (s["off"] as Vector3) * exp(-dt * 4.2)
	s["yaw"] = lerp_angle(float(s["yaw"]), yaw, 1.0 - exp(-dt * (7.0 if kind == "way" else 4.0)))
	var p := to + (s["off"] as Vector3)
	if not fresh and kind == "way" and s["kind"] == "way":      # (a step is climbed, not jumped)
		p.y = lerpf((s["at"] as Vector3).y, to.y, 1.0 - exp(-dt * 11.0))
	s["at"] = p
	s["kind"] = kind
	s["move"] = move
	s["head"] = float(hang[4]) * size
	var o := {"prop": h[1]}
	if kind == "way" and float(m[3]) > 0.05:      # (in step with the ground one covers)
		s["way"] = float(s["way"]) + minf(gone, 1.0) / (float(m[3]) * size)
		o["row"] = fposmod(float(s["way"]) + float(sim.call("_h", int(c["i"]), 79)), 1.0)
	if fresh:
		o["blend"] = 0.0
	B.call("put", int(s["n"]), p, float(s["yaw"]), move, o)


func _floor(space: PhysicsDirectSpaceState3D, at: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.55, 0), at - Vector3(0, 0.50, 0), 1)
	q.exclude = _own
	var r := space.intersect_ray(q)
	return INF if r.is_empty() else float((r["position"] as Vector3).y)


## the nearest are solid. Whoever is leaned upon, or has walked into one, lets one through until the two are apart
func _solids(eye: Vector3, dt: float) -> void:
	_near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var lean := {}
	for j in BODIES:
		var b: StaticBody3D = _solid[j]
		if j < _near.size():
			var at: Vector3 = _near[j][1]
			var q := Vector2(at.x - eye.x, at.z - eye.z).length()
			var t := float(_lean.get(_near[j][2], 0.0))
			t = minf(t + dt, 9.0) if q < 0.74 else (t if t >= GIVES_S and q < 1.15 else 0.0)
			lean[_near[j][2]] = t
			if q > 0.62 and t < GIVES_S:
				b.position = at
				continue
		b.position = Vector3(0, -900.0 - 4.0 * j, 0)
	_lean = lean


## whom one is looking at, within reach: a citizen drawn here, or {}
func facing(eye: Vector3, fwd: Vector3, reach := 2.6) -> Dictionary:
	var best := {}
	var bs := INF
	for q: Array in _near:
		var s: Dictionary = _st.get(q[2], {})
		if s.is_empty() or not bool(s["on"]) or s["kind"] == "lie":
			continue
		var top := (s["at"] as Vector3) + Vector3(0, float(s["head"]) + 0.08, 0)
		if top.distance_to(eye) > reach:
			continue
		var foot := Vector3(top.x, maxf(top.y - 0.9, (s["at"] as Vector3).y + 0.2), top.z)
		var a := INF
		for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
			var to := top.lerp(foot, t) - eye
			a = minf(a, maxf(0.0, fwd.angle_to(to) - atan(0.20 / maxf(to.length(), 0.3))))
		if a < 0.5 and a + 0.10 * top.distance_to(eye) < bs:
			bs = a + 0.10 * top.distance_to(eye)
			best = sim.call("_cit", q[2])
	return best


# ------------------------------------------------------------------ a line round somebody (ls_touch.gd)
## [mesh, the stuff a shadow of theirs is made of: its numbers pose the line too]
func shape(id: String) -> Array:
	var s: Dictionary = _st.get(id, {})
	if s.is_empty():
		return []
	var L: Dictionary = s["look"]
	return [Bodies.whole(L, 1, Bodies.grip(L, s["move"])), B.call("material", "%s_%s_shade" % [L["cut"], L["b"]])]


func now(id: String) -> Array:
	var s: Dictionary = _st.get(id, {})
	return [] if s.is_empty() else B.call("now", int(s["n"]))
