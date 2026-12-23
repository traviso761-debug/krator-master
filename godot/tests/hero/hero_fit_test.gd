extends "res://tests/hero/hero_char_test.gd"
# The hero's clothes, skin, joints and stride on other builds than his own (krator/hero/hero_fit.gd), without a renderer.
#   python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tests/hero/hero_fit_test.gd
# Where things should be on three builds was worked out by the tool that made the file (tools/hero_cloth/fit.py, which also checks
# eighteen builds point by point: whether a garment goes into the body, how far its cloth is drawn out). Here: the game finds the
# same places, the man himself is left alone, and each build walks and runs on feet that hold.

const Fit := preload("res://krator/hero/hero_fit.gd")
const StandIn := preload("res://krator/hero/hero_stand_in.gd")
const BUILDS := {
	"a short, heavy man": {"body": "mpfb_male", "morph": {"height": -1.0, "weight": 1.0}},
	"a tall, strong man": {"body": "mpfb_male", "morph": {"height": 1.0, "muscle": 1.0}},
	"a woman": {"body": "mpfb_female"},
	"a short, thin woman": {"body": "mpfb_female", "morph": {"height": -1.0, "weight": -1.0}},
	"a giant": {"body": "mpfb_giant"},
}


# where a point of a garment comes to rest: its three rows on its average place
static func at(m: PackedVector4Array, i: int, x: Vector3) -> Vector3:
	var q := Vector4(x.x, x.y, x.z, 1.0)
	return Vector3(m[i * 3].dot(q), m[i * 3 + 1].dot(q), m[i * 3 + 2].dot(q))


static func v3(a: Array, i := 0) -> Vector3:
	return Vector3(a[i], a[i + 1], a[i + 2])


# the farthest any named point lies from where the tool put it; and how far it had to go
func golden(p: RefCounted, c: Dictionary) -> Array[float]:
	var f: RefCounted = Fit.of(c["rec"], p)
	var far := 0.0
	var went := 0.0
	for n: String in c["at"]:
		var worn := (p.head["cloth"] as Dictionary).has(n)
		var x: PackedFloat32Array = p.floats(n + (".mean" if worn else ".v"))
		var to: Variant = f.cloth(n) if worn else f.places(n)[0]
		for q: Array in c["at"][n]:
			var i := int(q[0])
			var o := i * (12 if worn else 3)
			var was := Vector3(x[o], x[o + 1], x[o + 2])
			var now: Vector3 = at(to, i, was) if worn else to[i]
			far = maxf(far, now.distance_to(v3(q, 1)))
			went = maxf(went, was.distance_to(v3(q, 1)))
	return [far, went]


func _initialize() -> void:
	await process_frame
	var p: RefCounted = Pack.open("res://data/hero/char/hero.bin")
	ok("on his own build nothing is refitted", Fit.of({}, p) == null and Fit.of({"body": "mpfb_male", "morph": {"height": 0.0}}, p) == null)
	ok("nor for a body nobody has", Fit.of({"body": "a horse"}, p) == null)
	var tool: Dictionary = Pack.open(Fit.FILE).head
	for c: Dictionary in tool["check"]:
		var said := "%s %s" % [c["rec"].get("body", "mpfb_male"), c["rec"].get("morph", {})]
		var g := golden(p, c)
		ok("%s: skin, hair and clothes are where the tool puts them" % said, g[0] < 0.0006 and g[1] > 0.02, "%.2f mm off at the most; they went up to %.0f mm" % [g[0] * 1000.0, g[1] * 1000.0])
		var f: RefCounted = Fit.of(c["rec"], p)
		var far := 0.0
		var up: Array = p.head["parent"]
		var rest: PackedFloat32Array = p.floats("rest")
		var world: Array[Vector3] = []
		for i in up.size():                # its joints, put together again from its own frames
			var u := int(up[i])
			var o: Vector3 = f.rest_t[i]
			if u >= 0:
				o = world[u] + Basis(Vector3(rest[u * 12], rest[u * 12 + 4], rest[u * 12 + 8]), Vector3(rest[u * 12 + 1], rest[u * 12 + 5], rest[u * 12 + 9]), Vector3(rest[u * 12 + 2], rest[u * 12 + 6], rest[u * 12 + 10])) * o
			world.append(o)
			far = maxf(far, o.distance_to(v3(c["joints"][i])))
		for i in 2:
			far = maxf(far, (f.eye_at[i] as Vector3).distance_to(v3(c["eyes"][i])))
		ok("%s: and so are the joints and the eyes" % said, far < 0.0005, "%.2f mm" % (far * 1000.0))
		ok("%s: its hands are as near the skirt as the tool finds them" % said, absf(f.room - float(c["room"])) < 0.008, "%.0f mm more room than he has, by the tool %.0f" % [f.room * 1000.0, float(c["room"]) * 1000.0])
	for n: String in BUILDS:
		var h: Node3D = HeroChar.new()
		root.add_child(h)
		if not h.build({"land": true, "body": BUILDS[n]}):
			ok("%s is built" % n, false)
			continue
		var m: float = h.metre
		ok("%s: a beard only on a man" % n, h.parts.has("beard") == not n.contains("woman"))
		# all by its own legs: metres of his on it, so the same limits as on him (hero_char_test.gd)
		var w := walk(h, flat, [[1.0, 0.0, 0.0], [4.0, 1.4 * m, 0.0]])
		ok("%s, legs %.2f of his: walking, the foot that bears holds, on the ground" % [n, m], w["slide"] < 0.08 * m and w["sink"] < 0.010 * m and w["float"] < 0.014 * m, "%.0f mm/s, %.0f mm in, %.0f mm over" % [w["slide"] * 1000, w["sink"] * 1000, w["float"] * 1000])
		w = walk(h, flat, [[0.5, 0.0, 0.0], [1.5, 1.4 * m, 0.0], [1.0, 0.0, 0.0], [1.5, 4.0 * m, 1.0], [1.0, 0.0, 0.0]])
		ok("%s: walking, running, turning and stopping, nothing jumps" % n, w["jump"] < 2200.0 and w["float"] < 0.030 * m and not w["nan"], "%s %.0f degrees a second, %.0f mm over the ground as it stops" % [w["bone"], w["jump"], w["float"] * 1000])
		var g := func(x: float, z: float) -> float: return m * rough(x / m, z / m)
		var r := walk(h, g, [[1.0, 0.0, 0.0], [1.5, 1.4 * m, 0.0], [3.0, 4.0 * m, 0.2]])
		ok("%s: running over rough ground too" % n, r["slide"] < 0.20 * m and r["sink"] < 0.030 * m and r["float"] < 0.030 * m and r["knee"] > 45.0 and not r["nan"], "%.0f mm/s, %.0f mm in, %.0f mm over, knees %.0f degrees" % [r["slide"] * 1000, r["sink"] * 1000, r["float"] * 1000, r["knee"]])
		h.free()
	_moved()
	print("hero_fit_test: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(bad)


# in a world whose origin moves: a tall man's feet come along, though he counts in metres of his own
func _moved() -> void:
	var w := Node3D.new()
	root.add_child(w)
	var s: Node3D = StandIn.new()
	w.add_child(s)
	ok("he stands in for a walker on another build", s.setup(w, null, BUILDS["a tall, strong man"]) and s.hero.metre > 1.1)
	var x := Vector3.ZERO
	var far := [0.0, 0.0]
	for t in 2:                            # and again with the feet moved by the walker's metres
		for i in 90:
			x += Vector3(0, 0, 1.5 * DT)
			if i == 45:
				x += Vector3(900.0, 0.0, -600.0)
			s.sync(DT, x, Vector3(0, 0, 1.5), 0.0)
			if i == 45 and t == 1:
				s.hero.motion.shift(Vector3(900.0, 0.0, -600.0) * (1.0 - 1.0 / s.hero.metre))
				s.hero.drive(DT, Vector3(0, 0, 1.5), 0.0)
			if i >= 45 and i < 50:
				for k in 2:
					var foot: Vector3 = s.hero.global_transform * ((s.hero.motion.g[M.FOOT[k]] as Transform3D).origin * s.hero.metre)
					far[t] = maxf(far[t], (foot - x).length())
	ok("the world moved from under him: his feet come along", far[0] < 1.3, "%.2f m from him at the most" % far[0])
	ok("which they would not, moved by the walker's metres", far[1] > far[0] + 0.05, "%.2f m" % far[1])
