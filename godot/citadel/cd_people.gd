extends "res://citadel/cd_folk.gd"
## THE HOUSEHOLD, SET DOWN (2026-12-26). The book says where a person is and what they do there (cd_sim_layer.gd `figure`); here that becomes a body in a place: feet on
## the floor that is drawn, hips on the seat that is drawn, a turn of the head's width instead of a snap, and nobody where the visitor cannot see. The nearest are solid.
## Used by the host (citadel.gd): begin(sim, host), live(dt, eye) every frame, still() before a picture, facing(eye, look) for whom one would speak to.

const Looks := preload("res://citadel/cd_folk_looks.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Contact := preload("res://citadel/cd_contact.gd")
const BODIES := 10                       # so many of the nearest stop whoever walks into them
const SOLID := 1 << 7                    # their layer: the visitor's feet know it and no ray of ours does
const FEET := 16.0                       # so near the eye a foot is set by a ray and not by the plan
const FOLK := 1 << 19                    # the people's layer (cd_zone.gd): every lamp finds it
const CHAIR := ["sit", "sit2", "sittalk", "sitdrink", "read", "write", "count", "clap", "weave", "hark", "rub", "squat", "squattalk", "sew"]
const LAP := {"sitdrink": "sup", "sittalk": "gab", "clap": "clapon", "doze": "nod", "write": "scribe", "read": "study", "sew": "cross"}      # what one does on a chair, done on the floor
const UP := {"write": "jot", "count": "tally", "read": "con", "sew": "wait"}      # and on one's feet: with a board on the arm, or a cord with knots in it
const ON_FLOOR := ["cross", "chant", "nod", "sup", "gab", "clapon", "horn", "scribe", "study"]
const ON_FOOT := ["walk", "stroll", "pace", "tray", "sack", "basket", "litter", "litter2", "kora", "push"]
const UNDER := {"litter": 1.0, "litter2": 1.0, "yoke": 1.0, "yoke2": 1.0, "kneel": 0.0, "kneel2": 0.0}      # who has the pole on his shoulder, or a hand on it
const GIVES_S := 0.9

var sim: Node = null
var host: Node3D = null
var _s: Array = []                        # as drawn: {p, off, yaw, key, y}
var _solid: Array = []
var _lean := {}
var _n := 0
var _snap := true
var drawn := 0
var _bath := {}                           # i -> what those who go to the bath wear there
var turned := {}                          # i -> [toward whom, till when]: whoever is spoken to turns to one
## what the Sultan is carried in (cd_sim_chair.gd says where it is): it hangs on the shoulders that are drawn, and he sits in it as it is drawn
var chair: Node3D = null
var _up := 0.0                            # how high it hangs over the floor its bearers stand on
var _box: StaticBody3D = null
var _party: Array = []                    # their numbers: the front pair, the back pair, he


func begin(p_sim: Node, p_host: Node3D) -> bool:
	sim = p_sim
	host = p_host
	if not setup():
		return false
	name = "People"
	for c: Dictionary in sim.get("everybody"):
		var i := int(c["i"])
		dress(i, c["look"])
		layers(i, FOLK)
		who[i]["seen"] = false
		_s.append({"p": Vector3.ZERO, "off": Vector3.ZERO, "yaw": 0.0, "key": "", "y": INF, "at": Vector3.INF, "sig": 0})
	for j in BODIES:
		var b := StaticBody3D.new()
		b.collision_layer = SOLID
		b.collision_mask = 0
		var q := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.25
		cy.height = 1.6
		q.shape = cy
		q.position.y = 0.85
		b.add_child(q)
		b.position = Vector3(0, -900.0 - 3.0 * j, 0)
		add_child(b)
		_solid.append(b)
	_make_chair()
	return true


func _make_chair() -> void:
	var mats: RefCounted = host.get("mats")
	if mats == null or (sim.call("chair_now") as Dictionary).is_empty():
		return
	var k := Cd.new()
	k.put(Regalia.chair(k), Transform3D.IDENTITY)
	mats.call("load_all", k.bufs.keys())
	chair = Node3D.new()
	chair.name = "Chair"
	add_child(chair)
	k.build(chair, mats, null, FOLK)
	for q: Node in chair.find_children("*", "GeometryInstance3D", true, false):
		(q as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_box = StaticBody3D.new()
	_box.collision_layer = SOLID
	_box.collision_mask = 0
	var q := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1.36, 1.5, 1.5)
	q.shape = bx
	q.position.y = 0.80
	_box.add_child(q)
	_box.position.y = -950.0
	add_child(_box)
	for c: Dictionary in sim.get("bearers"):
		_party.append(int(c["i"]))
	_party.append(int((sim.get("lord") as Dictionary)["i"]))


## before a picture: everybody is where they are, and in the middle of what they do
func still() -> void:
	_snap = true


var _beat := 0.0                       # what those who dance together go by
func live(dt: float, eye: Vector3) -> void:
	_n += 1
	_beat += dt * 0.9
	drawn = 0
	var zones: Dictionary = host.get("zones")
	var near: Array = []
	var space := get_world_3d().direct_space_state
	var late: Array = []
	for c: Dictionary in sim.get("everybody"):
		var i := int(c["i"])
		var d: Dictionary = who[i]
		if not d["seen"] and not _snap and not c.has("rides") and (_n + i) % 6 != 0:
			continue
		var q: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
		var hid := bool(c.get("hid", false))
		var steps := {}
		if hid and str(c["place"]) == "town":      # (on the way down to it, or up from it)
			steps = sim.call("on_the_steps", c)
			if not steps.is_empty():
				q = steps["at"]
				hid = false
		var far := q.distance_to(eye)
		var on: bool = not hid and far < NEAR[2]
		if on:
			var z: Variant = zones.get(str(c["zone"]) if steps.is_empty() else "land")
			on = z != null and (z as Node3D).visible
		if not on:
			d["seen"] = false
			_s[i]["key"] = ""
			continue
		drawn += 1
		if d["seen"] and far > 55.0 and (_n + i) % 3 != 0 and not _snap and not c.has("rides"):
			continue
		if far < 7.0:
			near.append([far, i])
		if c.has("rides") and int(c["rides"]) == 4:      # (he after the chair, and the chair after the four)
			late.append([c, i, d, far])
			continue
		_place(c, i, d, far, dt, space)
	_carry(dt, eye, zones, space)
	for q: Array in late:
		_place(q[0], q[1], q[2], q[3], dt, space)
	_solids(near, eye, dt)
	_snap = false
	draw(dt, eye)
	_feet(eye)


## the floor is dark under whoever stands on it (cd_contact.gd)
var _under: MultiMeshInstance3D = null
const UNDERFOOT := 120


func _feet(eye: Vector3) -> void:
	if _under == null:
		if not KFxSwitch.on("cd_contact"):
			return
		var l: Array = []
		for j in UNDERFOOT:
			l.append([Transform3D.IDENTITY, Vector2(0.10, 0.12), 0.34, 0.62])
		_under = MultiMeshInstance3D.new()
		_under.name = "Underfoot"
		_under.multimesh = Contact.sheet(l)
		_under.material_override = Contact.stuff()
		_under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_under.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_under.layers = FOLK
		_under.custom_aabb = AABB(Vector3(-600, -300, -600), Vector3(1400, 700, 1400))
		add_child(_under)
	var n := 0
	for i in _s.size():
		if n == UNDERFOOT:
			break
		var s: Dictionary = _s[i]
		if not (who[i] as Dictionary)["seen"] or not s.has("p") or not (str(s["key"]).begins_with("at") or str(s["key"]).begins_with("way") or str(s["key"]).begins_with("carry")):
			continue
		var p: Vector3 = s["p"]
		if p.distance_squared_to(eye) > 1300.0:
			continue
		_under.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, float(s["yaw"])) * Basis.from_scale(Vector3(0.44, 1.0, 0.46)), p + Vector3(0, 0.018, 0)))
		n += 1
	_under.multimesh.visible_instance_count = n


func _place(c: Dictionary, i: int, d: Dictionary, far: float, dt: float, space: PhysicsDirectSpaceState3D) -> void:
	var f: Dictionary = sim.call("figure", c)
	var s: Dictionary = _s[i]
	var how: String = f["how"]
	var kind: String = f["kind"]
	if str(c["zone"]) == "bath" or _bath.get(i, {}).get("on", false):
		_undress(c, i)
	var size: float = (d["look"] as Dictionary).get("size", 1.0)
	var at: Vector3 = f["at"]
	var yaw: float = f["yaw"]
	var h: float = f["h"]
	if turned.has(i) and Time.get_ticks_msec() < int(turned[i][1]) and kind == "at":
		var to: Vector3 = (turned[i][0] as Vector3) - at
		yaw = atan2(to.x, to.z)
	if kind == "seat" and h < 0.34 and how in CHAIR and not how.begins_with("squat"):      # (too low for a chair: one folds one's legs; or, if there is no room for that either, one squats)
		how = LAP.get(how, "cross")
	elif kind == "at" and UP.has(how):
		how = UP[how]
	var B: String = (d["look"] as Dictionary)["b"]
	if not (J["moves"][B] as Dictionary).has(how):
		how = "sit" if how in CHAIR else "walk" if how in ON_FOOT else "stand"
	var m: Dictionary = J["moves"][B][how]
	var front := Vector3(sin(yaw), 0.0, cos(yaw))
	var fresh: bool = _snap or not d["seen"] or s["key"] == ""
	match kind:
		"carry":
			if not f["lift"] and (far < FEET * 2.0 or _snap):
				var y := _floor(space, at)
				at.y = y if y != INF else at.y
		"ride":
			if chair != null:
				var t := chair.transform
				at = t * Vector3(0.0, h + 0.11 - float(m["hip"]) * size, -0.10 - float(m["z"][0]) * size)
		"seat":
			var y := at.y + 0.11 - float(m["hip"]) * size
			if how in CHAIR:      # (feet neither in the floor nor far over it)
				y = clampf(y, at.y - h - 0.03, at.y - h + 0.015 if how.begins_with("squat") else INF) if h < 0.5 else y - (0.0 if how in ["write", "count"] and h > 0.6 else minf(0.06, h - 0.45))      # (on a clerk's high stool: his feet are on the rail)
			at = Vector3(at.x, y, at.z) - front * (float(m["z"][0]) - (0.10 if how in ["write", "count"] else 0.0)) * size      # (whoever writes sits forward on the stool)
		"lie":
			if how == "sleep":      # (under a quilt that lies there already there is only the head to be seen: on its pillow)
				at += Vector3(0.0, 0.085, 0.0) - front * 0.13 if (c["bed"] as Dictionary).get("o", {}).get("quilt", false) else Vector3(0.0, 0.045, 0.0) - front * 0.17      # (the movement was made by one who slept lower down in the bed)
			else:
				at = Vector3(at.x, at.y + 0.11 - float(m["hip"]) * size, at.z) - front * float(m["z"][0]) * size
		"wheel":
			pass
		_:
			# on one's feet: the floor under them as it is built (a stair's tread, a kerb), looked for once where one stands and at every step where one walks
			if far < FEET or _snap:
				if kind == "way" or (s["at"] as Vector3).distance_squared_to(at) > 0.0004:
					s["y"] = _floor(space, at)
			else:
				s["y"] = INF
			s["at"] = at
			if float(s["y"]) != INF:
				at.y = float(s["y"])
	var key := kind + how
	if kind in ["carry", "ride"]:      # (all of one piece with what they carry: nothing smoothed but the floor's steps)
		if not fresh and (s["key"] as String).begins_with(kind) and not bool(f["lift"]) and kind == "carry":
			at.y = lerpf((s["p"] as Vector3).y, at.y, 1.0 - exp(-dt * 11.0))
		elif not fresh and not (s["key"] as String).begins_with("carry") and not (s["key"] as String).begins_with("ride"):
			var gap: Vector3 = (s["p"] as Vector3) - at
			s["off"] = gap if gap.length() < 1.2 else Vector3.ZERO
		s["key"] = key
		s["off"] = (s["off"] as Vector3) * exp(-dt * 4.5)
		s["yaw"] = yaw
		s["p"] = at + (s["off"] as Vector3)
		s["at"] = at
		d["seen"] = true
		var q := {"prop": Looks.held(d["look"], how), "blend": f["blend"]}
		if float(f["went"]) >= 0.0:
			q["went"] = f["went"]      # (in step: the four of them have one pole in common)
		if fresh:
			q["now"] = true
		put(i, s["p"], yaw, how, q)
		return
	if fresh:
		s["off"] = Vector3.ZERO
		s["yaw"] = yaw
	elif key != s["key"] and kind != "way" or (s["key"] as String).begins_with("seat") != (kind == "seat"):
		var gap: Vector3 = (s["p"] as Vector3) - at
		s["off"] = gap if gap.length() < 1.6 else Vector3.ZERO
	s["key"] = key
	s["off"] = (s["off"] as Vector3) * exp(-dt * 4.5)
	s["yaw"] = lerp_angle(float(s["yaw"]), yaw, 1.0 - exp(-dt * (7.0 if kind == "way" else 4.0)))
	var p: Vector3 = at + (s["off"] as Vector3)
	if not fresh and kind == "way":      # (a step is climbed, not jumped)
		p.y = lerpf((s["p"] as Vector3).y, at.y, 1.0 - exp(-dt * 11.0))
	s["p"] = p
	d["seen"] = true
	var o := {"prop": Looks.held(d["look"], how)}
	if how in ON_FOOT and float(f["went"]) >= 0.0:
		o["went"] = float(f["went"]) + 0.37 * i
	if fresh:
		o["now"] = true
	if str(c["place"]) == "feast.dance" and kind == "at" and how in ["round", "whirl", "vow"]:      # (they have all learnt it from the same woman)
		o["at"] = fposmod(_beat, float(m["secs"]))
	if kind == "lie":
		o["under"] = bool(((c["bed"] as Dictionary).get("o", {}) as Dictionary).get("quilt", false))
	put(i, p, float(s["yaw"]), how, o)


## one goes into the hot rooms in a sheet: it is put on, and taken off again, in the undressing hall
func _undress(c: Dictionary, i: int) -> void:
	if str((who[i]["look"] as Dictionary)["b"]) == "s":
		return
	var room := str((sim.get("rooms") as Array)[(sim.get("node_room") as PackedInt32Array)[int(c["node"])]])
	var q: Dictionary = _bath.get_or_add(i, {"on": false, "own": who[i]["look"]})
	var want: bool = room.begins_with("bath.") and str(c["act"]) == "REST" and not room in ["bath.dress", "bath.fire"] if not q["on"] else not room in ["bath.dress", "bath.fire"] and room.begins_with("bath.")
	if want == q["on"]:
		return
	q["on"] = want
	if want and not q.has("sheet"):
		var l: Dictionary = Looks.look("bather", i, str(q["own"]["b"]))
		for k: String in ["face", "beard", "size", "old"]:
			if (q["own"] as Dictionary).has(k):
				l[k] = q["own"][k]
		q["sheet"] = l
	change(i, q["sheet"] if want else q["own"])


## the chair: between the shoulders of whoever has it, or on its own legs
func _carry(dt: float, eye: Vector3, zones: Dictionary, space: PhysicsDirectSpaceState3D) -> void:
	if chair == null:
		return
	var st: Dictionary = sim.call("chair_now")
	var at: Vector3 = st["at"]
	var z: Variant = zones.get(str((sim.get("zones") as Array)[(sim.get("node_zone") as PackedInt32Array)[int(st["node"])]]))
	chair.visible = z != null and (z as Node3D).visible and at.distance_to(eye) < NEAR[2]
	if not chair.visible:
		_box.position = Vector3(0, -950.0, 0)
		return
	var yaw: float = st["yaw"]
	var pitch := 0.0
	var share: float = st["up"]
	if share > 0.0:
		var y := [0.0, 0.0]      # the floor under the pair before and the pair behind
		var hang := 0.0
		for j in 4:
			var i: int = _party[j]
			var s: Dictionary = _s[i]
			var sees: bool = who[i]["seen"]
			y[j / 2] = float(y[j / 2]) + 0.5 * ((s["p"] as Vector3).y if sees else (st["front" if j < 2 else "back"] as Vector3).y)
			var m := move_of(i, str(who[i]["move"])) if sees else {}
			var size: float = (who[i]["look"] as Dictionary).get("size", 1.0)
			if m.has("pole") and float(UNDER.get(who[i]["move"], 0.0)) > 0.0:
				var P: Array = m["pole"]
				var u := fposmod(float(who[i]["at"]) / float(m["secs"]), 1.0) * (P.size() - 1)
				hang += 0.25 * lerpf(P[int(u)], P[mini(int(u) + 1, P.size() - 1)], u - int(u)) * size
			else:
				hang += 0.25 * 1.62
		hang -= Regalia.POLE.y
		_up = hang if _snap or share < 1.0 else lerpf(_up, hang, 1.0 - exp(-dt * 14.0))
		pitch = atan2(float(y[1]) - float(y[0]), 2.1)
		at.y = (float(y[0]) + float(y[1])) * 0.5 + _up * share
	else:
		_up = 0.0
		if at.distance_to(eye) < FEET * 2.0 or _snap:
			var y := _floor(space, at)
			at.y = y if y != INF else at.y
	chair.transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), at)
	_box.transform = chair.transform


func _floor(space: PhysicsDirectSpaceState3D, at: Vector3) -> float:
	var w: Vector3 = host.call("there", at)
	var q := PhysicsRayQueryParameters3D.create(w + Vector3(0, 0.75, 0), w - Vector3(0, 0.75, 0), 1)
	var hit := space.intersect_ray(q)
	return (hit["position"] as Vector3).y - w.y + at.y if not hit.is_empty() and (hit["normal"] as Vector3).y > 0.5 else INF


## the nearest are solid. One who has walked into the visitor, or on whom one has leaned for a while, is let through until they are apart
func _solids(near: Array, eye: Vector3, dt: float) -> void:
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var feet: Vector3 = host.call("eye_feet")
	for j in BODIES:
		var b: StaticBody3D = _solid[j]
		if j >= near.size() or bool(host.call("seated")):
			b.position = Vector3(0, -900.0 - 3.0 * j, 0)
			continue
		var i: int = near[j][1]
		var p: Vector3 = _s[i]["p"]
		var gap := Vector2(p.x - feet.x, p.z - feet.z).length()
		if gap < 0.62 and absf(p.y - feet.y) < 1.4:
			_lean[i] = float(_lean.get(i, 0.0)) + dt
		elif gap > 0.8:
			_lean.erase(i)
		b.position = p if gap > 0.45 and float(_lean.get(i, 0.0)) < GIVES_S else Vector3(0, -900.0 - 3.0 * j, 0)


## whom one is looking at, near enough to be spoken to; {} if nobody. `off` is by how much one looks past them, radians
var off := 0.0
func facing(eye: Vector3, fwd: Vector3, reach := 2.7) -> Dictionary:
	var best := -1
	var bs := INF
	for i in who.size():
		var d: Dictionary = who[i]
		if not d["seen"] or str(d["move"]) == "sleep":
			continue
		var top := head(i)
		if top.distance_to(eye) > reach:
			continue
		var foot := Vector3(top.x, maxf(top.y - 1.0, (_s[i]["p"] as Vector3).y + 0.2), top.z)
		var a := INF
		for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
			var to := top.lerp(foot, t) - eye
			a = minf(a, maxf(0.0, fwd.angle_to(to) - atan(0.20 / maxf(to.length(), 0.3))))
		if a < 0.5 and a + 0.10 * top.distance_to(eye) < bs:
			bs = a + 0.10 * top.distance_to(eye)
			best = i
			off = a
	return (sim.get("everybody") as Array)[best] if best >= 0 else {}


## about where the head of person i is
func head(i: int) -> Vector3:
	var s: Dictionary = _s[i]
	var key := str(s["key"])
	var y := 1.55
	if key.ends_with("sleep"):
		y = 0.2
	elif ON_FLOOR.any(func(q: String) -> bool: return key.ends_with(q)):
		y = 0.85
	elif key.begins_with("seat"):
		y = 1.2
	return (s["p"] as Vector3) + Vector3(0, y * float((who[i]["look"] as Dictionary).get("size", 1.0)), 0)
