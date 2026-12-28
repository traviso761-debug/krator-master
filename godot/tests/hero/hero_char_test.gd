extends SceneTree
# The hero's body, clothes and motion without a renderer.
#   godot --headless --path godot --script res://tests/hero/hero_char_test.gd
# He is walked over flat ground, a slope and rough ground, started, stopped, turned and run. Measured: how far a planted foot
# slides, how well soles meet the ground, from side to side too, whether knees stay knees, and whether any joint jumps between two frames.

const HeroChar := preload("res://krator/hero/hero_char.gd")
const Walker := preload("res://krator/hero/hero_walker.gd")
const Pack := preload("res://krator/hero/hero_pack.gd")
const M := preload("res://krator/hero/hero_motion.gd")
const DT := 1.0 / 60.0
const FLAT := 3.0                          # degrees a foot that bears him may lie over to a side, on level ground

var bad := 0


func ok(what: String, good: bool, said := "") -> void:
	print("%s %s%s" % ["ok  " if good else "FAIL", what, "  (" + said + ")" if said != "" else ""])
	if not good:
		bad += 1


static func flat(_x: float, _z: float) -> float: return 0.0
static func ramp(_x: float, z: float) -> float: return z * 0.30                          # 17 degrees, uphill along +z
static func rough(x: float, z: float) -> float: return sin(x * 2.1) * 0.04 + sin(z * 1.7 + 1.0) * 0.06 + sin((x + z) * 5.0) * 0.012


static func normal(f: Callable) -> Callable:
	return func(x: float, z: float) -> Vector3:
		var e := 0.05
		return Vector3(f.call(x - e, z) - f.call(x + e, z), 2.0 * e, f.call(x, z - e) - f.call(x, z + e)).normalized()


# one walk: paces is a list of [seconds, metres a second, radians a second]; what he did, measured at the end of each sole that bears him
func walk(h: Node3D, f: Callable, paces: Array) -> Dictionary:
	h.position = Vector3.ZERO
	h.stand(f, normal(f))
	var out := {"slide": 0.0, "sink": 0.0, "float": 0.0, "edge": 0.0, "jump": 0.0, "bone": "", "knee": 180.0, "steps": 0, "nan": false}
	var was: Array[Quaternion] = []
	var at := [Vector3.INF, Vector3.INF]
	var end := [-1, -1]
	var yaw := 0.0
	var v := 0.0
	var first := true
	for p: Array in paces:
		for i in int(p[0] / DT):
			v = move_toward(v, p[1], DT * 3.5 * h.metre)
			yaw += p[2] * DT
			var vel := Vector3(sin(yaw), 0, cos(yaw)) * v
			h.position += vel * DT
			h.position.y = f.call(h.position.x, h.position.z)
			h.drive(DT, vel, yaw)
			var m: RefCounted = h.motion
			for s in 2:
				var so: Array[Vector3] = m.soles(s)
				var e := 0 if m._on_heel[s] else 1
				var w: Vector3 = h.transform * (so[e] * h.metre)
				if m._held[s] and m.contact[s] > 0.8:
					if at[s] != Vector3.INF and end[s] == e:
						out["slide"] = maxf(out["slide"], ((w - at[s]) * Vector3(1, 0, 1)).length() / DT)
					var lo := INF
					for x in so:
						var g: Vector3 = h.transform * (x * h.metre)
						lo = minf(lo, g.y - float(f.call(g.x, g.z)))
					out["sink"] = maxf(out["sink"], -lo)
					out["float"] = maxf(out["float"], lo)
					for b: int in [M.FOOT[s], M.TOE[s]]:                  # how far it lies over to a side
						var across: Vector3 = h.transform.basis * ((m.g[b] as Transform3D).basis * ((m.rest_i[b] as Transform3D).basis * Vector3.RIGHT))
						out["edge"] = maxf(out["edge"], rad_to_deg(absf(PI / 2.0 - across.angle_to(normal(f).call(w.x, w.z)))))
				if not m._held[s] and at[s] != Vector3.INF:
					out["steps"] += 1
				at[s] = w if m._held[s] else Vector3.INF
				end[s] = e
				var k: Vector3 = (m.g[M.UPLEG[s]] as Transform3D).origin - (m.g[M.LEG[s]] as Transform3D).origin
				out["knee"] = minf(out["knee"], rad_to_deg(k.angle_to((m.g[M.FOOT[s]] as Transform3D).origin - (m.g[M.LEG[s]] as Transform3D).origin)))
			for b in M.MAIN:
				if b in M.TOE:                  # toes do flick
					continue
				var q: Quaternion = m.q[b]
				if not q.is_finite():
					out["nan"] = true
				if not first and i > 2:
					var a := rad_to_deg(was[b].angle_to(q)) / DT
					if a > out["jump"]:
						out["jump"] = a
						out["bone"] = m.names[b]
			was.assign(m.q.slice(0, M.MAIN))
			first = false
	return out


# how much of the circle round each wrist the edge of its cuff covers, in degrees: a hand can go out through the side of a sleeve
# while it is simulated, and the cuff then hangs beside the wrist. moved: the cloth set aside, to see that this is noticed
func cuffs(p: RefCounted, moved: Vector3) -> Array[float]:
	var rest: PackedFloat32Array = p.floats("rest")
	var mean: PackedFloat32Array = p.floats("tunica.mean")
	var c: PackedFloat32Array = p.floats("tunica.c0")
	var out: Array[float] = []
	for side in ["Left", "Right"]:
		var h: int = (p.head["bones"] as Array).find(side + "Hand") * 12
		var e: int = (p.head["bones"] as Array).find(side + "ForeArm") * 12
		var w := Vector3(rest[h + 3], rest[h + 7], rest[h + 11])
		var along := (w - Vector3(rest[e + 3], rest[e + 7], rest[e + 11])).normalized()
		var u := along.cross(Vector3.BACK).normalized()
		var v := along.cross(u)
		var seen := {}
		for i in mean.size() / 12:
			var x := Vector3(mean[i * 12], mean[i * 12 + 1], mean[i * 12 + 2]) + moved - w
			if c[i * 4 + 2] < 0.004 and x.length() < 0.16:
				seen[floori(atan2(x.dot(v), x.dot(u)) / TAU * 18.0)] = true
		out.append(seen.size() * 20.0)
	return out


func _initialize() -> void:
	await process_frame                    # before that nothing is in the tree
	var h: Node3D = HeroChar.new()
	root.add_child(h)
	ok("he is built from the baked file", h.build({"land": true}))
	if bad > 0:
		quit(1)
		return
	ok("four garments, their points and shapes", h.garments.size() == 4 and h.parts.has("tunica") and h.parts["tunica"].mesh.get_faces().size() > 20000, "%d triangles in the tunica" % (h.parts["tunica"].mesh.get_faces().size() / 3))
	for g in h.garments:
		var sound := true
		for c: String in g.tables:
			sound = sound and g.tables[c].size() == g.frames[c] * g.k
		ok("%s: a table of amounts for every gait, %d shapes, no more than the pass takes" % [g.name, g.k], sound and g.k <= 96 and g.tables.size() == 6)
	var pack: RefCounted = Pack.open("res://data/hero/char/hero.bin")
	var round_ := cuffs(pack, Vector3.ZERO)
	ok("each cuff goes all the way round its wrist", round_.min() >= 340.0, "%.0f and %.0f degrees" % round_)
	var off := cuffs(pack, Vector3(0.0, -0.06, 0.0))
	ok("which a cuff hanging beside it would not", off.max() < 200.0, "%.0f and %.0f degrees" % off)
	var stand := walk(h, flat, [[3.0, 0.0, 0.0]])
	ok("standing, he keeps his feet still and on the ground", stand["slide"] < 0.005 and stand["sink"] < 0.006 and stand["float"] < 0.006, "%.1f mm/s" % (stand["slide"] * 1000))
	var w := walk(h, flat, [[1.0, 0.0, 0.0], [5.0, 1.4, 0.0], [2.0, 0.0, 0.0]])
	ok("walking, the foot that bears him stays put", w["slide"] < 0.08, "%.1f mm/s at the worst, over the three frames in which a landing settles" % (w["slide"] * 1000))
	ok("on the ground, neither in it nor over it", w["sink"] < 0.008 and w["float"] < 0.014, "%.0f mm in, %.0f mm over" % [w["sink"] * 1000, w["float"] * 1000])
	ok("flat from side to side, not on its edge", w["edge"] < FLAT, "%.1f degrees over at the most" % w["edge"])
	ok("and no joint jumps between two frames", w["jump"] < 900.0, "%s, %.0f degrees a second at the fastest" % [w["bone"], w["jump"]])
	var loose := unlocked(h)
	ok("which is the foot lock's doing: without it a foot slides", loose > 0.10, "%.0f mm/s" % (loose * 1000))
	var r := walk(h, flat, [[1.0, 0.0, 0.0], [1.5, 1.4, 0.0], [4.0, 4.3, 0.0], [2.5, 0.0, 0.0]])
	ok("walk to run to stand: the bearing foot holds", r["slide"] < 0.08 and r["sink"] < 0.008 and r["float"] < 0.014, "%.1f mm/s, %.0f mm in, %.0f mm over" % [r["slide"] * 1000, r["sink"] * 1000, r["float"] * 1000])
	ok("and nothing jumps", r["jump"] < 1300.0, "%s, %.0f degrees a second" % [r["bone"], r["jump"]])
	ok("knees bend one way and never shut", r["knee"] > 50.0 and w["knee"] > 80.0, "%.0f degrees at the tightest, running" % r["knee"])
	var c := walk(h, flat, [[1.0, 0.0, 0.0], [1.5, 1.4, 0.0], [4.0, 3.6, 0.8]])
	ok("running, and leaning into a turn, the bearing foot lies flat from side to side", r["edge"] < FLAT and c["edge"] < FLAT, "%.1f and %.1f degrees over at the most" % [r["edge"], c["edge"]])
	var u := walk(h, ramp, [[1.0, 0.0, 0.0], [5.0, 1.3, 0.0], [1.5, 0.0, 0.0]])
	ok("up a slope of 17 degrees his feet keep to the ground", u["sink"] < 0.025 and u["float"] < 0.025 and u["slide"] < 0.15, "%.0f mm in, %.0f mm over, %.0f mm/s" % [u["sink"] * 1000, u["float"] * 1000, u["slide"] * 1000])
	var d := walk(h, func(_x: float, z: float) -> float: return -z * 0.30, [[1.0, 0.0, 0.0], [5.0, 1.3, 0.0], [1.5, 0.0, 0.0]])
	ok("and down it", d["sink"] < 0.025 and d["float"] < 0.035 and d["slide"] < 0.15, "%.0f mm in, %.0f mm over, %.0f mm/s" % [d["sink"] * 1000, d["float"] * 1000, d["slide"] * 1000])
	var o := walk(h, rough, [[1.0, 0.0, 0.0], [6.0, 1.4, 0.35]])
	ok("on rough ground, turning", o["sink"] < 0.02 and o["float"] < 0.02 and o["slide"] < 0.10, "%.0f mm in, %.0f mm over, %.0f mm/s" % [o["sink"] * 1000, o["float"] * 1000, o["slide"] * 1000])
	var t := walk(h, flat, [[1.0, 0.0, 0.0], [1.6, 0.0, 1.9], [1.5, 0.0, 0.0]])
	ok("turned on the spot he steps round, one foot at a time", t["steps"] >= 4 and t["slide"] < 0.02 and t["jump"] < 900.0, "%d steps, %.1f mm/s, %s %.0f degrees a second" % [t["steps"], t["slide"] * 1000, t["bone"], t["jump"]])
	var dead := {"jump": 0.0, "bone": ""}
	for k in 16:                           # the keys let go: from a walk to nothing in one frame, at sixteen moments of his stride
		walk(h, flat, [[2.0 + k * 0.07, 1.4, 0.0]])
		var x := walk(h, flat, [[0.8, 0.0, 0.0]])
		if x["jump"] > dead["jump"]:
			dead = x
	ok("stopped dead at any moment of a stride, he comes to a stand without a jerk", dead["jump"] < 900.0, "%s, %.0f degrees a second at the fastest" % [dead["bone"], dead["jump"]])
	var rush := {"jump": 0.0, "bone": ""}
	for k in 14:                           # a walk, a stop, a run into a turn, a stop: no two of them on the same foot
		var x := walk(h, flat, [[0.4, 0.0, 0.0], [1.2 + k * 0.08, 1.4, 0.0], [0.5 + 0.05 * (k % 5), 0.0, 0.0], [1.4, 3.0 + 0.25 * (k % 7), 1.0 if k % 2 == 0 else -0.8], [0.9, 0.0, 0.0]])
		if x["jump"] > rush["jump"]:
			rush = x
	ok("nor when he stops and sets off again at any other", rush["jump"] < 1800.0, "%s, %.0f degrees a second at the fastest" % [rush["bone"], rush["jump"]])
	ok("never a broken number", not (w["nan"] or r["nan"] or u["nan"] or d["nan"] or o["nan"]))
	h.free()
	_player()
	print("hero_char_test: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(bad)


# the same walk with the lock off: how fast the foot the capture says is down moves over the ground
func unlocked(h: Node3D) -> float:
	h.position = Vector3.ZERO
	h.stand(flat, normal(flat))
	h.motion.plant = false
	var out := 0.0
	var was := [Vector3.INF, Vector3.INF]
	for i in 240:
		var vel := Vector3(0, 0, 1.25)
		h.position += vel * DT
		h.drive(DT, vel, 0.0)
		for s in 2:
			var w: Vector3 = h.transform * (h.motion.soles(s)[1] as Vector3)
			var down: bool = h.motion.contact[s] > 0.98
			if i > 60 and down and was[s] != Vector3.INF:
				out = maxf(out, ((w - was[s]) * Vector3(1, 0, 1)).length() / DT)
			was[s] = w if down else Vector3.INF
	h.motion.plant = true
	return out


# the player's hand: he gathers pace, turns before he sets off back, stops, and does not climb a wall
func _player() -> void:
	var pts := PackedVector3Array()
	for i in 60:
		pts.append(Vector3(sin(i * 0.12) * 3.0, 0.0, i * 1.0))
	var p: Node3D = Walker.new()
	root.add_child(p)
	if not p.setup({"height": flat, "normal": normal(flat), "path": pts}):
		ok("the walker is set up", false)
		return
	p.stand_at(Vector3.ZERO, 0.0)
	var first := 0.0
	for i in 120:
		p.go(DT, Vector3(0, 0, 1.45))
		if i == 5:
			first = p.velocity.length()
	ok("he gathers pace", first < 0.5 and absf(p.velocity.length() - 1.45) < 0.02, "%.2f m/s after a tenth of a second" % first)
	var far: float = p.hero.position.z
	var reached := far
	var aside := 0.0
	for i in 150:
		p.go(DT, Vector3(0, 0, -1.45))
		reached = maxf(reached, p.hero.position.z)
		aside = p.hero.position.x if absf(p.hero.position.x) > absf(aside) else aside
	ok("turned about, he goes back", p.velocity.z < -1.3 and reached < far + 0.5 and absf(aside) < 0.8, "%.2f m on and %.2f m aside in the turn" % [reached - far, aside])
	for i in 90:
		p.go(DT, Vector3.ZERO)
	ok("and stops", p.velocity.length() < 0.001)
	p.place(5, 1.4)
	var off := 0.0
	for i in 900:
		p.stroll(DT, 1.4)
		var best := INF
		for a in pts:
			best = minf(best, (a - p.hero.position).length())
		off = maxf(off, best)
	ok("by himself he keeps to the path", off < 0.75, "never more than %.2f m from its nearest mark" % off)
	p.free()
	var wall := func(_x: float, z: float) -> float: return maxf(0.0, (z - 2.0) * 3.0)
	var q: Node3D = Walker.new()
	root.add_child(q)
	q.setup({"height": wall, "normal": normal(wall)})
	q.stand_at(Vector3.ZERO, 0.0)
	for i in 300:
		q.go(DT, Vector3(0, 0, 1.45))
	ok("a wall stops him", q.hero.position.z < 2.4, "at %.2f m, the wall at 2" % q.hero.position.z)
	q.free()
