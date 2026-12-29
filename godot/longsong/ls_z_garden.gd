extends RefCounted
## THE GARDEN OF DAYS, north-west of the Round (longsong/ZONES.md, `garden`): x east, y up from the boards, z south; its origin is the middle one of the nine moons.
##
##   THE SECTION. A walk of old boards a foot and a half over the sand, on three sides, under a roof that comes down to where a tall person need not stoop; on the fourth side
##   nothing but the line of that roof and four posts, standing on a wall one can lean on; and then the valley.
##   THE IMAGE. Sand, raked, with nine glass moons in it, and past its far edge a mountain.
##   THE SAND is flat; everything on it is worked out in shaders/ls_garden_sand.gdshader: which way the rake went, and what the sun does in the furrows.
##   UNDER IT is the Reading Room (ls_z_readers.gd): the glass of the moons, their lead, their brass and the lamp that is never put out agree with what it has.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Flora := preload("res://longsong/ls_tree.gd")

const X := 16.0                        # the walls, inside
const Z := 12.0
const HX := 13.0                       # the edge of the boards
const HZ := 9.0
const SAND := -0.42
const DRIP := 0.45                     # as far out as this what falls from the eaves falls on pebbles
const EAVE := 3.8                      # the roof, from the wall out
const WH := 5.6
const LOW := 0.95                      # the wall toward the valley
const OVER := 5.00                     # the beam over it
const GRID := Vector2(10.0, 6.6)       # the moons
const RIM := 1.62                      # how far the sand is heaped up round each
const TIMES := [1, 2, 3, 2, 3, 1, 2, 1, 2]      # how often the rake has gone round each (the shader has the same)
const CUT := [5.10, 7.60]              # the pane in which the years stand on edge: x, from and to; it goes a metre in
const WAY_O := Vector3(28.591, 0.0, 10.591)      # the joint with the Round
const WAY_W := 1.6
const WAY_END := 17.2
const PRINT := Vector2(0.15, 3.32)     # where the one print is
const RIDES := [["down on to the sand", Vector3(-2.3, 0.05, 9.7), Vector3(-2.3, SAND + 0.05, 7.8)]]      # (by the stone in the middle of the south side: for the walk test and the web of ways. From the others one gets down as well, but nobody is to cut across)

const NOTES := [
	{"kind": "read", "id": "prints", "name": "A book of prints", "say": "Read about the print", "sub": "It is measured, drawn, and raked out", "book": "gar.prints", "p": Vector3(9.6, 1.2, 10.55), "reach": 2.1, "toward": Vector3(9.6, 0.42, 11.28), "box": [9.36, 0.35, 11.10, 9.84, 0.46, 11.46]},
	{"kind": "look", "id": "soles", "name": "Feet, cut out of paper", "say": "Look at the paper feet", "sub": "All of them are left ones", "p": Vector3(11.4, 1.5, 10.6), "reach": 2.2, "toward": Vector3(11.4, 1.62, 11.95), "box": [10.35, 1.34, 11.86, 12.45, 1.92, 11.99],
		"title": "It fitted four hundred and eleven", "text": "They were cut out round the print, a new one whenever the last had worn through, and laid against the foot of everybody in the house.\n\nFour hundred and eleven were asked where they had been. In bed, they said, and looked at their foot."},
	{"kind": "look", "id": "sieves", "name": "Sieves, on a wall", "say": "Look at the sieves", "sub": "There are fourteen", "p": Vector3(14.2, 1.6, 5.4), "reach": 2.5, "toward": Vector3(15.9, 2.0, 5.4), "box": [15.80, 1.20, 3.30, 15.99, 2.90, 7.50],
		"title": "Borrowed", "text": "All the sand goes through them once in eight years, and comes back lighter by a cupful.\n\nThey are the kitchen's. The kitchen has written about it, and the letter was a little sandy, and has been sieved."},
	{"kind": "look", "id": "moon", "name": "One of the nine", "say": "Look into the glass", "sub": "It is as thick as a hand", "p": Vector3(0.0, 0.7, 8.3), "reach": 2.6, "toward": Vector3(0.0, -0.24, 6.8), "plate": [-1.4, -0.22, 5.2, 1.4, 8.0],
		"title": "There is a room under it", "text": "One's own head is in it, against the sky. In the head there is a lamp, a long way down, and beside the lamp a page.\n\nThe page has stopped turning. Whoever it is has looked up, and one takes one's foot away."},
	{"kind": "look", "id": "thread", "name": "A door that is shut", "say": "Look at the door", "sub": "Something is tied across it", "p": Vector3(-10.6, 1.3, 10.7), "reach": 2.2, "toward": Vector3(-10.6, 0.9, 11.95), "box": [-11.2, 0.0, 11.82, -10.0, 2.08, 12.02],
		"title": "A thread", "text": "It is tied across at the height of an ankle, from one nail to another, and has not been broken.\n\nThere is dust on it. On Tarsḍē mornings somebody comes and looks at the dust as well."},
	{"kind": "look", "id": "petals", "name": "Petals, on the sand", "say": "Look at the petals", "sub": "They have come over the wall", "p": Vector3(-5.2, 0.9, -10.0), "reach": 2.4, "toward": Vector3(-5.0, -0.4, -8.2), "plate": [-5.6, -0.42, -8.7, -4.4, -7.6],
		"title": "From the court below", "text": "When there is wind from the valley they come up the wall and lie down here, a few at a time.\n\nThey are raked out with everything else. A novice has left a furrow with a bend in it, to go round one, and has not been spoken to."},
	{"kind": "look", "id": "top", "name": "The uppermost year", "say": "Look at the top of the cut", "sub": "It is thicker than the others", "p": Vector3(4.55, 0.9, 9.4), "reach": 2.2, "toward": Vector3(5.35, -0.42, 8.05), "plate": [5.1, -0.44, 7.96, 7.6, 8.14],
		"title": "It has no line in it", "text": "A winter leaves a crust, and the crust is the line. The last one that anybody can find is eleven years down.\n\nThe gardeners say that the winters have been mild. They say it to one another, and not very often."},
]
const HOLDS := [
	{"is": "basket", "id": "gar.kept", "p": Vector3(14.95, 0.0, 9.75), "yaw": -60.0, "w": 0.42, "d": 0.34, "h": 0.24, "name": "What would not go through", "sub": "Under the fifteenth sieve", "says": "A year of the garden, a cupful. It ought to be thrown away, and somebody has been sorting it by colour.",
		"in": [{"name": "In the basket", "sub": "Whatever the sand gives back", "with": [["chip", 1], ["gear", 1], ["beads", 1], ["seal", 1]]}]},
]
const LIES := [["broom", -15.72, 0.0, -9.5, 90.0, "It has done the north side, and is resting", 1]]
const HINTS := {
	"Take a rake": {"kind": "use", "id": "rake", "name": "Three rakes", "sub": "Nine teeth each", "box": [15.45, 0.0, 0.75, 15.99, 2.1, 2.35]},
	"Look at the print": {"kind": "use", "id": "print", "name": "A print", "sub": "There is only the one", "plate": [-0.10, -0.42, 3.10, 0.40, 3.55]},
	"Move the lens": {"kind": "use", "id": "lens", "name": "A lens on four legs", "sub": "It goes from year to year"},
	"Look at the years": {"kind": "use", "id": "cut", "name": "A pane let into the sand", "sub": "The years stand on edge in it", "plate": [5.1, -0.62, 8.0, 7.6, 9.0]},
	"Lean on the wall": {"kind": "use", "id": "wall", "name": "A low wall", "sub": "It is hollow where people have leant", "box": [-1.201, 0.81, -13.19, 1.201, 0.96, -11.92]},
	"Shut the door": {"kind": "use", "id": "ajar", "name": "A cupboard", "sub": "Its door is a finger's width open"},
	"Sit until the shade has moved": {"kind": "use", "id": "sit", "name": "The edge of the boards", "sub": "One's feet do not reach the sand"},
}
const LENS := [[0.99256, "The black one", "It lies low down, among the first, and the lens finds a white thread in the middle of it. The mountain burned in that year, in the one book, and in the other two years later.\n\nNo more than one of the halves can be right, and there they both are."],
	[0.7454, "The one that is hardly there", "One comes on it only by counting. It is where two hundred and three ought to be, and is as thick as a breath on a pane.\n\nNothing blew in that year, and nothing fell, and nothing is written about it anywhere else."],
	[0.01227, "Last year, and the one before", "They are not there. There is pale sand, eleven years of it, with no line in it to say where one ended.\n\nThe lens has a worn place on its brass, where people have moved it on rather quickly."]]


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


# ------------------------------------------------------------------ stuffs
static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	Flora.materials(m)
	if (m.get("added") as Dictionary).has("gar.sand"):
		for q: String in ["gar.sand", "gar.moon", "gar.cut", "gar.lens", "gar.board", "gar.peb", "gar.pebf", "gar.oil", "gar.mesh", "gar.papern", "gar.paper", "gar.papero"]:
			LsMats.again(m, q)
		return
	var avg: Color = m.call("avg", "ground.sand.dune")
	var mean := Vector3(maxf(avg.r, 0.02), maxf(avg.g, 0.02), maxf(avg.b, 0.02))
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_garden_sand.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "ground.sand.dune", "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", "ground.sand.dune", "normal"))
	s.set_shader_parameter("mean_a", mean)
	m.call("add", "gar.sand", {"mat": s, "gi": Color(0.52, 0.47, 0.39), "cast": false})
	var g := ShaderMaterial.new()
	g.shader = load("res://longsong/shaders/ls_garden_moon.gdshader")
	g.set_shader_parameter("sand", m.call("tex", "ground.sand.dune", "albedo"))
	g.set_shader_parameter("mean_s", mean)
	m.call("add", "gar.moon", {"mat": g, "gi": Color(0.20, 0.23, 0.22), "cast": false})
	var c := ShaderMaterial.new()
	c.shader = load("res://longsong/shaders/ls_garden_cut.gdshader")
	c.set_shader_parameter("alb", m.call("tex", "ground.sand.dune", "albedo"))
	c.set_shader_parameter("mean_a", mean)
	m.call("add", "gar.cut", {"mat": c, "gi": Color(0.40, 0.36, 0.30), "cast": false})
	var l := c.duplicate() as ShaderMaterial
	l.set_shader_parameter("lens", 4.6)
	m.call("add", "gar.lens", {"mat": l, "gi": Color(0.40, 0.36, 0.30), "cast": false})
	LsMats.variant(m, "m.timb", "gar.board", {"tint": "b7a58e", "gain": 0.92, "sat": 0.62, "nscale": 0.5, "rough_mul": 0.72, "tile": 1.9})
	LsMats.variant(m, "m.bas", "gar.peb", {"tint": "c9ccd2", "gain": 1.9, "rough_mul": 1.0, "rough_add": 0.22, "tile": 0.7})
	m.call("add", "gar.pebf", {"lib": "ground.gravel019", "tile": 1.1, "tint": "8b9097", "gain": 0.55, "sat": 0.4, "cast": false})
	LsMats.variant(m, "p.oil", "gar.oil", {})
	LsMats.variant(m, "x.netb", "gar.mesh", {"cell": 0.019, "bar": 0.0011, "veil": 0.24})
	LsMats.variant(m, "m.parch", "gar.papern", {"tint": "e6c98f"})
	LsMats.variant(m, "m.parch", "gar.paper", {"tint": "b98d54", "macro_k": 0.5})
	LsMats.variant(m, "m.parch", "gar.papero", {"tint": "7d5832", "macro_k": 0.6})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(14.9, 0.1, -3.1), 45.0])
	for q: String in ["gar.sand", "gar.moon"]:
		(m.call("mat", q) as ShaderMaterial).set_shader_parameter("org", z.transform.origin)
	_sand(k)
	_moons(k)
	_cut(k)
	_boards(k)
	_walls(k, z)
	_roof(k)
	_north(k)
	_way(k, z)
	_things(k, m, z)
	_light(k, m, z)
	_do(k, z)


## three sides, each in a frame of its own: x along it (to the right, for somebody on the sand who looks at it), z 0 the edge of the boards and toward the sand
static func sides() -> Array:
	return [
		{"id": "s", "xf": Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, HZ)), "a": -HX, "b": HX, "wa": -X, "wb": X},
		{"id": "e", "xf": Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(HX, 0, 0)), "a": -HZ, "b": HZ, "wa": -HZ, "wb": Z},      # (x here is the garden's z)
		{"id": "w", "xf": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-HX, 0, 0)), "a": -HZ, "b": HZ, "wa": -Z, "wb": HZ}]      # (... and here it is -z)


# ------------------------------------------------------------------ what is raked
static func _sand(k: Kit) -> void:
	var e := HX - DRIP
	var s := HZ - DRIP
	k.flat("gar.sand", PackedVector2Array([V(-e, -HZ), V(e, -HZ), V(e, s), V(CUT[1] + 0.03, s), V(CUT[1] + 0.03, HZ - 1.03), V(CUT[0] - 0.03, HZ - 1.03), V(CUT[0] - 0.03, s), V(-e, s)]), SAND)
	k.sol_floor(PackedVector2Array([V(-X, -Z), V(X, -Z), V(X, Z), V(-X, Z)]), SAND - 0.20, 0.5)
	for q: Array in [[-X, -Z, X, HZ - 1.03], [-X, HZ - 1.03, CUT[0], Z], [CUT[1], HZ - 1.03, X, Z]]:
		k.sol_box(q[0], SAND - 0.30, q[1], q[2], SAND, q[3])
	k.sol_hull(PackedVector3Array([Vector3(CUT[0], SAND, HZ - 1.03), Vector3(CUT[1], SAND, HZ - 1.03), Vector3(CUT[0], SAND - 0.20, HZ), Vector3(CUT[1], SAND - 0.20, HZ), Vector3(CUT[0], SAND - 0.4, HZ - 1.03), Vector3(CUT[1], SAND - 0.4, HZ - 1.03),
		Vector3(CUT[0], SAND - 0.4, HZ), Vector3(CUT[1], SAND - 0.4, HZ)]))
	# pebbles, where the roof drips
	for q: Array in [[e, -HZ, HX + 0.6, HZ + 0.6], [-HX - 0.6, -HZ, -e, HZ + 0.6], [-e, s, CUT[0] - 0.03, HZ + 0.6], [CUT[1] + 0.03, s, e, HZ + 0.6]]:
		k.flat("gar.pebf", PackedVector2Array([V(q[0], q[1]), V(q[2], q[1]), V(q[2], q[3]), V(q[0], q[3])]), SAND + 0.004)
	var g := RandomNumberGenerator.new()
	for v in 3:
		var nm := "gar_peb%d" % v
		if not k.has_part(nm):
			var q := k.part(nm, 22.0)
			k.shadeless(nm)
			g.seed = 31 + v
			for j in 84:
				var a := g.randf_range(0, TAU)
				var r := 0.017 + 0.022 * g.randf() * g.randf()
				q.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, g.randf_range(-0.3, 0.3)) * Basis.from_scale(Vector3(1.0, 0.62, g.randf_range(0.65, 0.95))), Vector3(g.randf_range(-0.45, 0.45), 0.004 + r * 0.12, g.randf_range(-0.41, 0.23))))
				q.lathe("gar.peb", PackedVector2Array([V(r * 0.90, -r * 0.22), V(r, r * 0.16), V(r * 0.64, r * 0.70), V(0.0, r * 0.88)]), 7)
				q.pop()
	for s_: Dictionary in sides():
		var xf: Transform3D = s_["xf"]
		var n := roundi((float(s_["b"]) - float(s_["a"])) / 0.9)
		for j in n:
			var x := lerpf(s_["a"], s_["b"], (j + 0.5) / n)
			var p := xf * Vector3(x, SAND, 0.20)
			if s_["id"] == "s" and p.x > float(CUT[0]) - 0.45 and p.x < float(CUT[1]) + 0.45:
				continue
			k.put("gar_peb%d" % (j % 3), Transform3D(xf.basis * Basis(Vector3.UP, PI * float((j * 7) % 2)), xf * Vector3(x, SAND, 0.20 if (j * 7) % 2 == 0 else 0.04)))


static func moons() -> Array:
	var r: Array = []
	for i in 3:
		for j in 3:
			r.append(Vector3(GRID.x * (i - 1), 0.0, GRID.y * (j - 1)))
	return r


static func _moons(k: Kit) -> void:
	if not k.has_part("gar_moon"):
		var q := k.part("gar_moon", 0.0)
		var pr := PackedVector2Array()
		for j in 13:
			var r := 1.262 * (1.0 - j / 12.0)
			pr.append(V(r, -0.247 + 0.016 * (1.0 - pow(r / 1.262, 2.0))))
		q.lathe("gar.moon", pr, 64)
		# its rim, of brass; and the sand, which the rake has drawn up against it
		q.lathe("m.brass2", PackedVector2Array([V(1.352, -0.262), V(1.346, -0.232), V(1.330, -0.216), V(1.300, -0.212), V(1.274, -0.220), V(1.262, -0.236), V(1.258, -0.250)]), 72)
		q.lathe("gar.sand", PackedVector2Array([V(1.90, SAND + 0.001), V(1.80, SAND + 0.010), V(1.62, SAND + 0.062), V(1.46, SAND + 0.128), V(1.345, SAND + 0.172)]), 72)
	for c: Vector3 in moons():
		k.put("gar_moon", k.at(c))
		k.sol_cyl(c + Vector3(0, SAND, 0), RIM - 0.03, 0.20)


static func _cut(k: Kit) -> void:
	var x0: float = CUT[0]
	var x1: float = CUT[1]
	var z0 := HZ - 1.0
	var a := SAND - 0.004
	var b := SAND - 0.20
	var n := Vector3(0, 1.0, 0.196).normalized()
	M.q4(k, "gar.cut", [Vector3(x0, a, z0), Vector3(x1, a, z0), Vector3(x1, b, HZ), Vector3(x0, b, HZ)], [n, n, n, n], [V(0, 0), V(x1 - x0, 0), V(x1 - x0, 1), V(0, 1)])
	k.bx("m.brass2", x0 - 0.035, SAND - 0.05, z0 - 0.035, x1 + 0.035, SAND + 0.016, z0 + 0.006, 0.005, "b")
	for x: float in [x0 - 0.035, x1]:
		k.bx("m.brass2", x, b - 0.05, z0, x + 0.035, SAND + 0.016, HZ + 0.3, 0.005, "bn")
	k.quad("m.hone", Vector3(x0, b, HZ), Vector3(x1, b, HZ), Vector3(x1, b, HZ + 0.6), Vector3(x0, b, HZ + 0.6), Vector3.UP)
	k.quad("m.chisd", Vector3(x0, b, HZ + 0.55), Vector3(x1, b, HZ + 0.55), Vector3(x1, SAND + 0.02, HZ + 0.55), Vector3(x0, SAND + 0.02, HZ + 0.55), Vector3.FORWARD)
	for j in 9:      # (a stud of brass at every hundredth year)
		var t := j / 8.0
		k.ball("m.brass2", Vector3(x0 - 0.017, SAND + 0.018, lerpf(z0, HZ, t)), 0.011, 8, 0.6)


# ------------------------------------------------------------------ the walk
static func _boards(k: Kit) -> void:
	for s: Dictionary in sides():
		k.push(s["xf"])
		var a: float = s["a"]
		var b: float = s["b"]
		var wa: float = s["wa"]
		var wb: float = s["wb"]
		var u := Vector3.UP
		M.q4(k, "f.wood", [Vector3(a, 0, 0), Vector3(b, 0, 0), Vector3(wb, 0, -3), Vector3(wa, 0, -3)], [u, u, u, u], [V(a, 0), V(b, 0), V(wb, 3), V(wa, 3)])
		# its edge, one beam after another, and nothing under it for as far as an arm reaches
		var n := roundi((b - a) / 5.2)
		for j in n:
			k.bx("m.beam", lerpf(a, b, float(j) / n) + 0.003, -0.17, -0.12, lerpf(a, b, float(j + 1) / n) - 0.003, 0.004, 0.05, 0.022, "")
		k.quad("m.beamd", Vector3(a, -0.10, -0.6), Vector3(b, -0.10, -0.6), Vector3(b, -0.10, -0.1), Vector3(a, -0.10, -0.1), Vector3.DOWN)
		k.quad("m.chisd", Vector3(a, SAND, -0.55), Vector3(b, SAND, -0.55), Vector3(b, 0, -0.55), Vector3(a, 0, -0.55), Vector3.BACK)
		if not k.has_part("gar_foot"):
			var q := k.part("gar_foot", 40.0)
			q.bx("m.gran", -0.15, -0.06, -0.15, 0.15, 0.13, 0.13, 0.03, "b")
			q.bx("m.beam", -0.06, 0.13, -0.10, 0.06, 0.26, 0.04, 0.0, "tb")
		var c := roundi((b - a) / 1.75)
		for j in c:
			k.put("gar_foot", k.at(Vector3(lerpf(a, b, (j + 0.5) / c), SAND, -0.12), 0.15 * sin(j * 2.3)))
		k.pop()
	k.sol_box(HX, SAND, -Z, X, 0.0, Z)
	k.sol_box(-X, SAND, -Z, -HX, 0.0, Z)
	k.sol_box(-X, SAND, HZ, X, 0.0, Z)
	k.sol_box(-X, SAND, -Z, X, 0.0, -HZ)
	# stones to step up on
	for q: Array in steps():
		k.push(k.at(q[0], q[1]))
		var o := PackedVector2Array()
		for j in 20:
			var t := TAU * j / 20.0
			var e := pow(pow(absf(cos(t)), 3.2) + pow(absf(sin(t)), 3.2), -1.0 / 3.2) * (1.0 + 0.05 * sin(t * 3.0 + float(q[1]) * 2.0) + 0.03 * sin(t * 5.0))
			o.append(V(cos(t) * 0.62 * e, sin(t) * 0.27 * e))
		k.prism("m.gran", o, SAND - 0.02, -0.235, {"smooth": true, "top": false})
		var i := Kit.scaled(o, 0.93)
		k.taper("m.gran", o, -0.235, i, -0.205)
		k.flat("m.gran", i, -0.205)
		k.sol_box(-0.60, SAND, -0.26, 0.60, -0.205, 0.26)
		k.pop()


## where one can get up again: [where, which way it lies]
static func steps() -> Array:
	return [[Vector3(12.62, 0, -5.4), PI * 0.5 + 0.05], [Vector3(-12.62, 0, 1.5), PI * 0.5 - 0.06], [Vector3(-2.3, 0, 8.62), 0.04]]


# ------------------------------------------------------------------ walls
static func ry(t: float) -> float:      # the rafters' underside, t: from the wall
	return 4.72 - 0.48 * t


static func mouth_line() -> Dictionary:
	return {"w": 3.82, "h": 3.95, "rise": 2.2, "n": 30}


static func _walls(k: Kit, _z: Variant) -> void:
	var east := M.Flat.new(V(X, -Z), V(X, Z), V(0, 0))
	var south := M.Flat.new(V(X, Z), V(-X, Z), V(0, 0))
	var west := M.Flat.new(V(-X, Z), V(-X, -Z), V(0, 0))
	var way := mouth_line().merged({"s": 10.0, "deep": 0.002, "nosill": true})
	var shut_ := {"s": X + 10.6, "w": 1.10, "h": 2.05, "rise": 0.0, "deep": 0.16, "shut": true}
	var room := {"s": Z + 6.5, "w": 2.6, "h": 2.10, "rise": 0.0, "deep": 0.52, "shut": true, "fill": "m.plank", "fill_d": 0.52}
	var floor_ := {"s": Z, "w": 1.6, "h": 2.5, "rise": 1.2, "n": 20}
	for q: Array in [[east, [way], 0.35], [south, [shut_], 0.35], [west, [floor_, room], 1.0]]:
		var run: M.Run = q[0]
		var ops: Array = q[1]
		M.wall(k, "m.wall", run, q[2], 0.0, WH, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
		var gaps: Array = []
		for op: Dictionary in ops:
			var hw := float(op["w"]) * 0.5
			gaps.append(V(float(op["s"]) - hw - 0.12, float(op["s"]) + hw + 0.12))
		# boards behind whoever sits there
		P.strip(k, "gar.board", run, 0.0, 0.98, 0.028, gaps)
		P.strip(k, "m.beam", run, 0.98, 1.05, 0.05, gaps)
		P.strip(k, "m.beam", run, 0.0, 0.12, 0.045, gaps)
		# ... and what stands over the roof
		P.strip(k, "m.redd", run, 5.14, 5.44, 0.04)
		P.strip(k, "m.hone", run, 5.44, 5.60, 0.09)
	for q: Array in [[X - 0.09, -Z, X + 1.5, Z + 1.7], [-X - 1.5, -Z, -X + 0.09, Z + 1.7], [-X, Z - 0.09, X, Z + 1.7]]:
		k.quad("m.hone", Vector3(q[0], WH, q[1]), Vector3(q[2], WH, q[1]), Vector3(q[2], WH, q[3]), Vector3(q[0], WH, q[3]), Vector3.UP)
	# round the doors: timber
	M.band(k, "m.beam", west, floor_, 0.0, 0.11, -0.05, 0.0)
	M.band(k, "m.beam", east, way, 0.0, 0.12, -0.05, 0.0)
	M.band(k, "m.terra", east, way, 0.12, 0.17, -0.03, 0.0)
	for q: Array in [[south, shut_], [west, room]]:
		var run: M.Run = q[0]
		var op: Dictionary = q[1]
		var c: float = op["s"]
		var hw := float(op["w"]) * 0.5
		var h: float = op["h"]
		for e: float in [-1.0, 1.0]:
			_post_on(k, run, c + e * (hw + 0.055), 0.11, 0.0, h, 0.055)
		_post_on(k, run, c, 2.0 * hw + 0.34, h, h + 0.13, 0.075)


## a piece of timber on a wall: its middle, how wide, from what height to what, how far it stands out
static func _post_on(k: Kit, run: M.Run, s: float, w: float, y0: float, y1: float, d: float) -> void:
	var p := run.p(s, 0.0, 0.0)
	var n := run.n(s)
	k.push(k.at(Vector3(p.x, 0, p.z), atan2(n.x, n.z)))
	k.bx("m.beam", -w * 0.5, y0, 0.0, w * 0.5, y1, d, 0.010, "n")
	k.pop()


# ------------------------------------------------------------------ the roof
const NV := 12.25                      # it ends here, toward the valley
static func _roof(k: Kit) -> void:
	if not k.has_part("gar_raft"):
		var q := k.part("gar_raft", 0.0)
		P.slope(q, "m.beam", Vector3(0, ry(EAVE) + 0.06, EAVE - 3.0), Vector3(0, ry(0.0) + 0.06, -3.0), 0.09, 0.12)
	if not k.has_part("gar_eave"):
		var q := k.part("gar_eave", 60.0)
		q.lathe_z("m.tile", Vector3.ZERO, 0.064, 0.02, 10, true)
		q.bx("m.tile", -0.058, -0.02, -0.55, 0.058, 0.060, 0.0, 0.02, "nb")
	var ze := EAVE - 3.0
	var sl := Vector3(0, 1, 0.48).normalized()
	var y0 := ry(EAVE)
	var y1 := ry(0.0)
	for s: Dictionary in sides():
		k.push(s["xf"])
		var id: String = s["id"]
		# where it begins and ends, at the eaves and at the wall: a mitre where it meets another, square toward the valley
		var ea := -HX + ze if id == "s" else (-HZ + ze if id == "w" else -NV)
		var eb := HX - ze if id == "s" else (HZ - ze if id == "e" else NV)
		var wa := -X if id == "s" else (-Z if id == "w" else -NV)
		var wb := X if id == "s" else (Z if id == "e" else NV)
		M.q4(k, "m.plank", [Vector3(ea, y0 + 0.12, ze), Vector3(eb, y0 + 0.12, ze), Vector3(wb, y1 + 0.12, -3), Vector3(wa, y1 + 0.12, -3)], [-sl, -sl, -sl, -sl], [V(ea, 0), V(eb, 0), V(wb, 4.2), V(wa, 4.2)])
		M.q4(k, "m.tile", [Vector3(ea - 0.1, y0 + 0.19, ze + 0.1), Vector3(eb + 0.1, y0 + 0.19, ze + 0.1), Vector3(wb, y1 + 0.24, -3), Vector3(wa, y1 + 0.24, -3)], [sl, sl, sl, sl], [V(ea, 0), V(eb, 0), V(wb, -4.2), V(wa, -4.2)])
		k.bx("m.beam", ea - 0.04, y0 - 0.01, ze, eb + 0.04, y0 + 0.207, ze + 0.045, 0.0, "t")
		var u0 := y0 + 0.1755      # (and what one sees of the tiles from below, between that board and their edge)
		var u1 := u0 + 0.057 * 0.4807
		var ca := 1.0 if id == "s" or id == "w" else 0.0
		var cb := 1.0 if id == "s" or id == "e" else 0.0
		M.q4(k, "m.tile", [Vector3(ea + 0.10 * ca, u0, ze + 0.101), Vector3(eb - 0.10 * cb, u0, ze + 0.101), Vector3(eb - 0.04 * cb, u1, ze + 0.044), Vector3(ea + 0.04 * ca, u1, ze + 0.044)], [-sl, -sl, -sl, -sl], [V(ea, 0), V(eb, 0), V(eb, 0.06), V(ea, 0.06)])
		var n := roundi((eb - ea) / 0.60)
		for j in n + 1:
			k.put("gar_raft", k.at(Vector3(lerpf(ea + 0.1, eb - 0.1, float(j) / n), 0, 0)))
		for e: float in [-1.0, 1.0]:      # (those that only reach the valley beam)
			var from := ea if e < 0.0 else eb
			var to := wa if e < 0.0 else wb
			if absf(to - from) < 0.1:
				continue
			for j in range(1, 7):
				var x := from + e * (0.60 * j - 0.1)
				var zt := ze - (absf(x - from))
				if zt > -2.75:
					P.slope(k, "m.beam", Vector3(x, ry(3.0 + zt) + 0.06, zt), Vector3(x, y1 + 0.06, -3.0), 0.09, 0.12)
		var c := roundi((eb - ea) / 0.24)
		for j in c:
			k.put("gar_eave", Transform3D(Basis(Vector3.RIGHT, 0.448), Vector3(lerpf(ea, eb, (j + 0.5) / c), y0 + 0.195, ze + 0.11)))
		# the end of it that one sees from the valley
		for e: float in [ea, eb]:
			if absf(absf(e) - NV) < 0.01:
				var g := signf(e)
				P.slope(k, "m.beam", Vector3(e + g * 0.03, y0 + 0.06, ze + 0.08), Vector3(e + g * 0.03, y1 + 0.06, -3.0), 0.06, 0.30)
				k.face("m.tile", PackedVector3Array([Vector3(e + g * 0.02, y0 + 0.19, ze + 0.1), Vector3(e + g * 0.02, y1 + 0.24, -3), Vector3(e + g * 0.02, y1 + 0.1, -3), Vector3(e + g * 0.02, y0 + 0.05, ze + 0.1)]), Vector3(g, 0, 0))
		k.pop()
	for e: float in [-1.0, 1.0]:
		P.slope(k, "m.beam", Vector3(e * (HX - ze - 0.02), y0 + 0.01, HZ - ze - 0.02), Vector3(e * X, y1 + 0.01, Z), 0.16, 0.22)
	# what holds it up
	var by := ry(2.84)
	if not k.has_part("gar_post"):
		var q := k.part("gar_post", 0.0)
		q.prism("m.gran", Kit.cruci(0.17, 0.17, 1, 0.03), -0.02, 0.07)
		q.bx("m.beam", -0.10, 0.07, -0.10, 0.10, by - 0.48, 0.10, 0.022, "tb")
	if not k.has_part("gar_brack"):
		var q := k.part("gar_brack", 0.0)
		P.slab(q, "m.beam", PackedVector2Array([V(-0.74, 0.22), V(-0.74, 0.14), V(-0.60, 0.115), V(-0.50, 0.05), V(-0.36, 0.05), V(-0.27, 0.0), V(0.27, 0.0), V(0.36, 0.05), V(0.50, 0.05), V(0.60, 0.115), V(0.74, 0.14), V(0.74, 0.22)]), -0.09, 0.09)
	var c0 := HX + 0.16
	var c1 := HZ + 0.16
	for q: Array in posts():
		k.put("gar_post", k.at(Vector3(q[0], 0, q[1])))
		k.put("gar_brack", k.at(Vector3(q[0], by - 0.48, q[1]), q[2]))
		k.sol_box(float(q[0]) - 0.11, 0.0, float(q[1]) - 0.11, float(q[0]) + 0.11, 2.6, float(q[1]) + 0.11)
	k.bx("m.beam", -c0 - 0.4, by - 0.26, c1 - 0.11, c0 + 0.4, by, c1 + 0.11, 0.014, "")
	for e: float in [-1.0, 1.0]:
		k.bx("m.beam", e * c0 - 0.11, by - 0.26, -Z - 0.72, e * c0 + 0.11, by, c1 - 0.11, 0.014, "s")
		k.put("gar_brack", k.at(Vector3(e * c0, by - 0.48, c1), PI * 0.5))


## the posts of the walk: x, z, which way their brackets lie. In the east none stands where one comes in, nor in the west where one goes out
static func posts() -> Array:
	var a := HX + 0.16
	var b := HZ + 0.16
	return [[-a, b, 0.0], [-4.4, b, 0.0], [4.4, b, 0.0], [a, b, 0.0], [a, -0.2, PI * 0.5], [-a, 2.95, PI * 0.5], [-a, -3.35, PI * 0.5]]


# ------------------------------------------------------------------ the side that is open
## the stone in the middle of that wall, where people lean: two hollows for a pair of elbows, and two more, lower down on the edge of it, for somebody smaller
static func _leant_on(k: Kit) -> void:
	var hollow := func(x: float, zz: float) -> float:
		var d := 0.004 * exp(-pow(x / 0.55, 2.0))
		for e: float in [-0.205, 0.205]:
			d += 0.021 * exp(-pow((x - e) / 0.080, 2.0) - pow((zz + Z + 0.095) / 0.125, 2.0))
		for e: float in [0.610, 0.790]:
			d += 0.017 * exp(-pow((x - e) / 0.052, 2.0) - pow((zz + Z - 0.050) / 0.080, 2.0))
		return d
	var xs: Array = [-1.2, -1.1985, -1.1955, -1.193, -0.9, -0.6]
	for j in 60:
		xs.append(-0.42 + 0.0145 * j)
	for j in 39:
		xs.append(0.45 + 0.0130 * j)
	xs.append_array([1.05, 1.193, 1.1955, 1.1985, 1.2])
	# its line, from under the edge toward the garden up, over, and down at the back: z, y under the top, and how far it looks toward the front (or to the back)
	var edge: Array = [[0.070, -0.130, 1.0], [0.070, -0.080, 1.0], [0.070, -0.034, 1.0], [0.0692, -0.0265, 0.95], [0.0655, -0.0185, 0.8], [0.0595, -0.0105, 0.55], [0.0525, -0.0045, 0.3], [0.0455, -0.0010, 0.1], [0.038, 0.0, 0.0]]
	var line := edge.duplicate()
	for j in 24:
		line.append([0.026 - 0.0135 * j, 0.0, 0.0])
	line.append_array([[-0.36, 0.0, 0.0], [-0.60, 0.0, 0.0], [-0.90, 0.0, 0.0]])
	for j in range(edge.size() - 1, -1, -1):
		line.append([-1.11 - float(edge[j][0]), edge[j][1], -float(edge[j][2])])
	var rows: Array = []
	for q: Array in line:
		var row := PackedVector3Array()
		for x: float in xs:
			var c := maxf(0.0, absf(x) - 1.193) / 0.007      # (its ends are rounded off by as much as a joint is wide)
			var r := 0.007 * (1.0 - sqrt(maxf(0.0, 1.0 - c * c)))
			var zz := -Z + float(q[0]) - r * float(q[2])
			var low := float(hollow.call(x, zz)) * smoothstep(-0.130, -0.030, float(q[1]))
			row.append(Vector3(x, LOW + float(q[1]) - r * (1.0 - absf(float(q[2]))) - low, zz))
		rows.append(row)
	k.sheet("m.hone", rows, false, 1.0)
	for e: float in [-1.0, 1.0]:      # (the stones on either side end here)
		k.face("m.hone", PackedVector3Array([Vector3(e * 1.2, LOW - 0.13, -Z - 1.18), Vector3(e * 1.2, LOW - 0.025, -Z - 1.18), Vector3(e * 1.2, LOW, -Z - 1.155), Vector3(e * 1.2, LOW, -Z + 0.045), Vector3(e * 1.2, LOW - 0.025, -Z + 0.07), Vector3(e * 1.2, LOW - 0.13, -Z + 0.07)]), Vector3(-e, 0, 0))


static func _north(k: Kit) -> void:
	k.flat("f.gran", PackedVector2Array([V(-X, -Z), V(X, -Z), V(X, -HZ), V(-X, -HZ)]), 0.0)
	k.quad("m.chisd", Vector3(-X, SAND, -HZ), Vector3(X, SAND, -HZ), Vector3(X, 0, -HZ), Vector3(-X, 0, -HZ), Vector3.BACK)
	k.bx("m.gran", -HX, -0.16, -HZ - 0.02, HX, 0.006, -HZ + 0.05, 0.02, "nbew")
	var run := M.Flat.new(V(-X, -Z), V(X, -Z), V(0, 0))
	M.wall(k, "m.wall", run, 1.1, 0.0, LOW - 0.13, [])
	P.mould(k, "m.hone", run, 0.0, P.skirting(0.16, 0.04))
	k.bx("m.hone", -X, LOW - 0.13, -Z - 1.18, -1.2, LOW, -Z + 0.07, 0.025, "ewb")
	k.bx("m.hone", 1.2, LOW - 0.13, -Z - 1.18, X, LOW, -Z + 0.07, 0.025, "ewb")
	_leant_on(k)
	k.sol_box(-X, 0.0, -Z - 1.18, X, LOW, -Z + 0.05)
	# The roof's line goes on, on four posts; but it is the upper one, that of the ridge, and not that of the eaves: so whoever sits on the far side has the whole range between
	# the wall and the beam, with a finger's breadth of sky over it (it is seven to eight degrees high, and the wall hides the valley and the road)
	var by := OVER
	var c0 := HX + 0.16
	var zn := -Z - 0.56
	for x: float in [-c0, -4.4, 4.4, c0]:
		k.bx("m.beam", x - 0.11, LOW, zn - 0.11, x + 0.11, by - 0.48, zn + 0.11, 0.024, "tb")
		k.bx("m.gran", x - 0.18, LOW, zn - 0.18, x + 0.18, LOW + 0.05, zn + 0.18, 0.012, "b")
		k.put("gar_brack", k.at(Vector3(x, by - 0.48, zn)))
	k.bx("m.beam", -X - 0.30, by - 0.26, zn - 0.11, X + 0.30, by, zn + 0.11, 0.014, "")
	k.bx("m.tile", -X - 0.34, by, zn - 0.19, X + 0.34, by + 0.045, zn + 0.19, 0.016, "")      # (a course of tile on it, for the wet)


# ------------------------------------------------------------------ how one comes to it
static func _way_xf() -> Transform3D:      # (local -z goes in; the origin is the joint with the Round)
	var s := sqrt(0.5)
	return Transform3D(Basis(Vector3(s, 0, -s), Vector3.UP, Vector3(s, 0, s)), WAY_O)


static func _way_t(u: float) -> float:      # how far in the garden's wall stands, at u across
	return (WAY_O.x - WAY_END) / sqrt(0.5) + u


static func _way(k: Kit, z: Variant) -> void:
	k.push(_way_xf())
	var w := WAY_W
	k.flat("f.honey", PackedVector2Array([V(-w, 0), V(w, 0), V(w, -_way_t(w)), V(-w, -_way_t(-w))]), 0.0)
	k.sol_floor(PackedVector2Array([V(-w - 0.5, 0), V(w + 0.5, 0), V(w + 0.5, -_way_t(w) - 2.0), V(-w - 0.5, -_way_t(-w) - 2.0)]), 0.0, 0.42)
	var joint := M.Flat.new(V(-w, -0.7), V(w, -0.7), V(0, -5))
	var op := {"s": w, "w": 3.0, "h": 4.2, "rise": 2.3}
	M.wall(k, "m.wall", joint, 0.7, 0.0, 4.7, [op], {"revkey": "m.lime", "sillkey": "m.hone"})
	for q: Array in [[-0.034, 0.10, 0.072], [-0.056, -0.03, 0.040]]:
		M.band(k, "m.hone", joint, op, q[0], q[1], 0.70 - float(q[2]), 0.68 + float(q[2]))
		M.band(k, "m.hone", M.Flat.new(V(-w, q[2]), V(w, q[2]), V(0, 5)), op, q[0], q[1], 0.0, 0.02)
	k.bx("m.hone", -1.47, 0.0, -0.075, 1.47, 0.015, 0.075, 0.006, "b")
	var spring := 2.45
	var rise := 2.05
	for e: float in [-1.0, 1.0]:
		var run := M.Flat.new(V(e * w, 0), V(e * w, -_way_t(e * w)), V(0, -6))
		M.wall(k, "m.lime", run, 0.6, 0.0, spring, [])
		P.strip(k, "gar.board", M.Flat.new(V(e * w, -0.7), V(e * w, -_way_t(e * w)), V(0, -6)), 0.0, 0.98, 0.028)
		P.strip(k, "m.beam", M.Flat.new(V(e * w, -0.7), V(e * w, -_way_t(e * w)), V(0, -6)), 0.98, 1.05, 0.05)
		P.strip(k, "m.beam", M.Flat.new(V(e * w, -0.7), V(e * w, -_way_t(e * w)), V(0, -6)), 0.0, 0.12, 0.045)
	var n := 18
	var acc := 0.0
	for j in n:
		var a := -1.0 + 2.0 * j / n
		var b := -1.0 + 2.0 * (j + 1) / n
		var ya := spring + rise * (1.0 - a * a)
		var yb := spring + rise * (1.0 - b * b)
		var na := -Vector3(2.0 * rise * a / w, 1.0, 0).normalized()
		var nb := -Vector3(2.0 * rise * b / w, 1.0, 0).normalized()
		var l := V((b - a) * w, yb - ya).length()
		var ta := _way_t(a * w)
		var tb := _way_t(b * w)
		M.q4(k, "m.lime", [Vector3(a * w, ya, 0), Vector3(a * w, ya, -ta), Vector3(b * w, yb, -tb), Vector3(b * w, yb, 0)], [na, na, nb, nb], [V(0, -acc), V(ta, -acc), V(tb, -acc - l), V(0, -acc - l)])
		acc += l
	for t: float in [3.0, 6.2, 9.4, 12.6]:
		M.rib(k, "m.lime", Vector3(0, spring, -t), Vector3.RIGHT, 2.86, rise - 0.17, 0.30, 0.18, {"feet": 1.14, "line": "m.terra", "solid": false})
		for e: float in [-1.0, 1.0]:      # (each foot on a stone)
			var a_ := e * 1.415
			var b_ := e * (w + 0.01)
			k.taper("m.hone", PackedVector2Array([V(minf(a_, b_) if e < 0.0 else e * 1.54, -t - 0.11), V(b_ if e > 0.0 else e * 1.54, -t - 0.11), V(b_ if e > 0.0 else e * 1.54, -t + 0.11), V(b_ if e < 0.0 else e * 1.54, -t + 0.11)]), 1.05,
				PackedVector2Array([V(minf(a_, b_), -t - 0.17), V(maxf(a_, b_), -t - 0.17), V(maxf(a_, b_), -t + 0.17), V(minf(a_, b_), -t + 0.17)]), 1.31)
	# its back, for the sun: it lies in a block of the house that has no roof of its own just there
	var g0 := -0.05
	var g1 := -(_way_t(0.0) - 2.4)
	k.quad("m.wall", Vector3(-w - 0.7, 4.72, g1), Vector3(w + 0.7, 4.72, g1), Vector3(w + 0.7, 4.72, g0), Vector3(-w - 0.7, 4.72, g0), Vector3.UP)
	for e: float in [-1.0, 1.0]:
		k.quad("m.wall", Vector3(e * (w + 0.7), 0.0, g0), Vector3(e * (w + 0.7), 0.0, g1), Vector3(e * (w + 0.7), 4.72, g1), Vector3(e * (w + 0.7), 4.72, g0), Vector3(e, 0, 0))
	k.pop()
	# where it comes out, on the slant: its sides go on as they were going
	var end := M.Flat.new(V(WAY_END, 1.47), V(WAY_END, -3.06), V(40, 0))
	var out_ := mouth_line().merged({"s": 2.264, "deep": 0.002, "nosill": true})
	M.wall(k, "m.lime", end, 0.2, 0.0, 4.6, [out_], {"solid": false})
	var r0 := PackedVector3Array()
	var r1 := PackedVector3Array()
	for q: Array in M.line(out_, 2.264, 0.0):
		var p := end.p((q[0] as Vector2).x, (q[0] as Vector2).y, 0.0)
		r0.append(p)
		r1.append(p + Vector3(-1.2, 0, -1.206))
	k.sheet("m.lime", [r0, r1], false, -1.0)
	k.face("m.hone", PackedVector3Array([Vector3(17.2, 0.003, 1.116), Vector3(17.2, 0.003, -2.704), Vector3(16.0, 0.003, -3.91), Vector3(16.0, 0.003, -0.09)]), Vector3.UP)
	k.quad("m.hone", Vector3(16.0, -0.08, -3.95), Vector3(16.0, -0.08, -0.05), Vector3(16.0, 0.003, -0.05), Vector3(16.0, 0.003, -3.95), Vector3.LEFT)      # (it lies a hair higher than the boards, and than the tiles)
	k.quad("m.hone", Vector3(17.2, -0.08, 1.15), Vector3(17.2, -0.08, -2.74), Vector3(17.2, 0.003, -2.74), Vector3(17.2, 0.003, 1.15), Vector3.RIGHT)
	k.sol_hull(PackedVector3Array([Vector3(17.2, 0, 1.116), Vector3(17.2, 0, 1.6), Vector3(16.0, 0, 1.6), Vector3(16.0, 0, -0.084), Vector3(17.2, 3, 1.116), Vector3(17.2, 3, 1.6), Vector3(16.0, 3, 1.6), Vector3(16.0, 3, -0.084)]))
	k.sol_hull(PackedVector3Array([Vector3(17.2, 0, -2.704), Vector3(17.2, 0, -5.0), Vector3(16.0, 0, -5.0), Vector3(16.0, 0, -3.904), Vector3(17.2, 3, -2.704), Vector3(17.2, 3, -5.0), Vector3(16.0, 3, -5.0), Vector3(16.0, 3, -3.904)]))
	z.set_meta("way", true)


# ------------------------------------------------------------------ what is kept here
## where somebody sits before the sand: a cushion each, with their backs to the wall
static func sitters() -> Array:
	var r: Array = [[-12.45, 0.0, 10.92, 0.0]]
	for j in 15:
		r.append([snappedf(-9.05 + 1.16 * j, 0.001), 0.0, snappedf(10.90 + 0.05 * sin(j * 2.1), 0.001), snappedf(3.0 * sin(j * 1.3), 0.1)])
	for zz: float in [7.55, 6.35, 5.1, 3.9, 2.65, -2.45, -3.65, -9.0]:
		r.append([-14.92, 0.0, zz, 90.0])
	return r


## a cushion on which people have sat for years: sewn round the edge, drawn in between its corners, a hollow in it. v: one of two
static func _cushion(k: Kit, key: String, v := 0) -> String:
	var nm := "gar_cush%d_%s" % [v, key.replace(".", "_")]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 60.0)
	# (a palm high and stuffed with husks; one thread through the middle of it, so that they do not wander; and where it has been sat on, it knows)
	var at := func(u: float, w: float) -> Vector3:
		var full := pow(maxf(0.0, (1.0 - pow(absf(u), 3.4)) * (1.0 - pow(absf(w), 3.4))), 0.5)
		var r := V(u, w).length()
		var y := 0.074 + 0.046 * full - (0.026 if v == 0 else 0.012) * exp(-(pow(u - 0.10, 2.0) + pow(w + 0.06, 2.0)) / 0.24) - 0.014 * exp(-r * r / 0.02)
		y += 0.0042 * full * sin(atan2(w, u) * 7.0 + v * 2.0) * minf(1.0, r * 2.6) * exp(-r * 0.9)
		return Vector3(0.360 * u * sqrt(1.0 - 0.15 * w * w), y, 0.340 * w * sqrt(1.0 - 0.15 * u * u))
	var rows: Array = []
	for j in 13:
		var row := PackedVector3Array()
		for i in 13:
			row.append(at.call(-cos(PI * i / 12.0), -cos(PI * j / 12.0)))
		rows.append(row)
	q.sheet(key, rows, false, -1.0)
	var ring: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for j in 41:
		var t := (j % 40) / 10.0
		var c := -cos(PI * fposmod(t, 1.0))
		var e: Vector3 = at.call([c, 1.0, -c, -1.0][int(t)], [-1.0, c, 1.0, -c][int(t)])
		var o := Vector3(e.x, 0.0, e.z).normalized()
		for q_: Array in [[0, 0.0, e.y], [1, 0.013, 0.052], [2, 0.013, 0.024], [3, -0.004, 0.0]]:
			var l: PackedVector3Array = ring[q_[0]]
			l.append(Vector3(e.x, 0.0, e.z) + o * float(q_[1]) + Vector3(0, float(q_[2]), 0))
			ring[q_[0]] = l
	q.sheet(key, ring, true, 1.0)
	q.tube(key, ring[0], 0.0072, 4)
	var mid := (at.call(0.0, 0.0) as Vector3).y
	q.lathe("c.wool", PackedVector2Array([V(0.016, mid - 0.004), V(0.013, mid + 0.005), V(0.0, mid + 0.0075)]), 6)
	return nm


static func _things(k: Kit, m: RefCounted, z: Variant) -> void:
	# cushions
	var keys := ["c.maro", "c.maro", "c.grey", "c.maro", "c.wool", "c.maro", "c.maro", "c.saff"]
	var i := 0
	for q: Array in sitters():
		k.put(_cushion(k, keys[(i * 5 + i / 7) % keys.size()], i % 2), k.at(Vector3(q[0], 0.001, q[2]), P.face(float(q[3]) + 4.0 * sin(i * 2.7))))
		i += 1
	# the book, on a desk as high as a knee, and what it is measured with
	k.put(P.low_table(k, 1.15, 0.50, 0.35), k.at(Vector3(9.75, 0, 11.30), PI))
	k.sol_box(9.17, 0.0, 11.05, 10.33, 0.35, 11.55)
	k.put(P.open_book(k), k.at(Vector3(9.6, 0.351, 11.28), PI + 0.06))
	k.bx("m.brass", 9.93, 0.351, 11.18, 10.21, 0.357, 11.205, 0.0015)
	for j in 15:
		k.bx("m.bas", 9.935 + 0.0193 * j, 0.357, 11.18, 9.9365 + 0.0193 * j, 0.3574, 11.18 + (0.018 if j % 5 == 0 else 0.010), 0.0)
	k.put(_cushion(k, "c.saff"), k.at(Vector3(9.65, 0.001, 10.55), P.face(180.0)))
	# paper feet on a cord
	k.tube("m.rope", PackedVector3Array([Vector3(10.30, 1.94, 11.94), Vector3(10.85, 1.895, 11.935), Vector3(11.4, 1.88, 11.93), Vector3(11.95, 1.895, 11.935), Vector3(12.50, 1.94, 11.94)]), 0.004, 5)
	for e: float in [10.30, 12.50]:
		k.lathe_z("m.brass", Vector3(e, 1.94, 11.94), 0.012, 0.03, 8)
	for old in 3:      # (as it is now; and what paper turns into)
		var nm := "gar_sole%d" % old
		if k.has_part(nm):
			continue
		var q := k.part(nm, 40.0)
		k.shadeless(nm)
		var key: String = ["gar.papern", "gar.paper", "gar.papero"][old]
		var o := sole()
		var pts := PackedVector3Array()
		for v: Vector2 in o:
			pts.append(Vector3(v.x, v.y - 0.128, 0.0))
		q.face(key, pts, Vector3.BACK)
		q.tube("m.rope", PackedVector3Array([Vector3(-0.012, 0.075, 0.001), Vector3(0.0, 0.118, 0.006), Vector3(0.012, 0.075, 0.001)]), 0.0012, 4)
		for t: Array in TOES:
			var c := PackedVector3Array()
			for j in 9:
				var a_ := TAU * j / 9.0
				c.append(Vector3(float(t[0]) + cos(a_) * float(t[2]), float(t[1]) - 0.128 + sin(a_) * float(t[2]) * 1.2, 0.0008))
			q.face(key, c, Vector3.BACK)
	for j in 9:
		var u := (j + 0.5) / 9.0
		var x := lerpf(10.34, 12.46, u)
		var y := 1.94 - 0.24 * u * (1.0 - u)
		k.put("gar_sole%d" % (j / 3), Transform3D(Basis(Vector3.UP, PI + 0.14 * sin(j * 2.3)) * Basis(Vector3.BACK, 0.10 * sin(j * 4.1)), Vector3(x, y - 0.115, 11.925)))
	# fourteen sieves, on the wall where they dry
	for q: Array in SIEVES:
		_sieve(k, q[2])
		k.put("gar_sv%d" % roundi(float(q[2]) * 100.0), Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.BACK, float(q[0]) * 2.0), Vector3(15.985, q[1], q[0])))
	# the fifteenth is at work: on three legs, over a cloth
	_sieve(k, 0.34)
	k.push(k.at(Vector3(14.6, 0, 8.55)))
	for j in 3:
		var a_ := TAU * j / 3.0 + 0.4
		k.tube("m.pale", PackedVector3Array([Vector3(cos(a_) * 0.52, 0.0, sin(a_) * 0.52), Vector3(cos(a_) * 0.05, 1.62, sin(a_) * 0.05)]), 0.022, 7, true)
	k.tube("m.rope", PackedVector3Array([Vector3(0.07, 1.50, 0), Vector3(0, 1.49, 0.07), Vector3(-0.07, 1.51, 0), Vector3(0, 1.52, -0.07), Vector3(0.07, 1.50, 0)]), 0.014, 6)
	for j in 3:
		var a_ := TAU * j / 3.0 + 1.3
		k.tube("m.rope", PackedVector3Array([Vector3(0, 1.48, 0), Vector3(cos(a_) * 0.33, 0.95, sin(a_) * 0.33)]), 0.005, 5)
	k.put("gar_sv34", k.at(Vector3(0, 0.98, 0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.flat("c.white", PackedVector2Array([V(-0.72, -0.66), V(0.70, -0.70), V(0.74, 0.68), V(-0.69, 0.71)]), 0.004)
	k.lathe("m.days", PackedVector2Array([V(0.50, 0.004), V(0.36, 0.055), V(0.20, 0.15), V(0.07, 0.235), V(0.0, 0.252)]), 26)
	k.sol_cyl(Vector3.ZERO, 0.55, 1.0)
	k.pop()
	# rakes: three to lean, and a fourth lying where somebody was called away
	# (and on the mornings when there is a print those three lie across the way out)
	var up_ := Kit.new()
	for q: Array in [[1.05, 0.13], [1.55, 0.10], [2.05, 0.15]]:
		up_.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -float(q[1])), Vector3(15.93 - 1.9 * sin(q[1]), 0.0, q[0])))
		_draw_rake(up_)
		up_.pop()
	var down_ := Kit.new()
	for q: Array in [[14.48, -2.22, 2.34], [15.46, -3.88, 5.52], [14.92, -1.90, 2.41]]:
		down_.push(Transform3D(Basis(Vector3.UP, q[2]) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], 0.036, q[1])))
		_draw_rake(down_)
		down_.pop()
	var lying: Node3D = z.mover("RakesLying", down_)
	lying.visible = false
	z.set_meta("rakes", [z.mover("RakesLeaning", up_), lying])
	k.put(_rake(k), Transform3D(Basis(Vector3.UP, 0.55) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(-7.2, SAND + 0.035, -3.3)))
	# the cupboard in the west: hats, and what one wants when it rains
	k.push(k.at(Vector3(-X, 0, -6.5), PI * 0.5))
	for x: float in [-0.86, 0.0, 0.86]:
		k.bx("m.beam", x - 0.03, 0.0, -0.51, x + 0.03, 2.10, -0.45, 0.006, "ntb")
	k.bx("m.beam", -1.29, 1.72, -0.52, 1.29, 1.80, -0.48, 0.006, "ewn")
	k.bx("m.timb", -1.29, 0.40, -0.52, 1.29, 0.44, -0.10, 0.008, "ewn")
	for j in 7:
		var x := -1.08 + 0.36 * j
		k.tube("m.brass", PackedVector3Array([Vector3(x, 1.76, -0.48), Vector3(x, 1.75, -0.40), Vector3(x, 1.79, -0.385)]), 0.007, 6)
		if j not in [2, 5]:
			k.put(_hat(k), Transform3D(Basis(Vector3.RIGHT, 1.35 + 0.05 * sin(j * 3.0)), Vector3(x, 1.52, -0.40 + 0.03 * (j % 2))))
	for q: Array in [[-0.95, 0.17], [-0.45, 0.20], [0.98, 0.18]]:
		k.put(P.basket(k, q[1], 0.26), k.at(Vector3(q[0], 0.44, -0.31)))
	k.put(P.jar(k, 0.17, 0.46), k.at(Vector3(0.45, 0.0, -0.30)))
	for j in 4:
		k.put(P.overshoe(k, "c.dark"), k.at(Vector3(-0.98 + 0.13 * j + 0.10 * (j / 2), 0.0, -0.44)))
	k.pop()
	# what is tied across the door
	k.tube("c.white", PackedVector3Array([Vector3(-11.20, 0.11, 11.93), Vector3(-10.6, 0.104, 11.925), Vector3(-10.0, 0.11, 11.93)]), 0.0011, 4)
	for e: float in [-11.21, -9.99]:
		k.lathe_z("m.iron", Vector3(e, 0.11, 11.955), 0.006, 0.05, 6)
	k.push(k.at(Vector3(-10.6, 0, 12.15), PI))
	P.leaf(k, 1.10, 2.05, {"key": "m.timb", "strap": "m.iron"})
	k.pop()
	# petals that have come over the wall
	k.put(Flora.petals(k, 6, 0.55, 5), k.at(Vector3(-5.0, SAND + 0.004, -8.15)))
	k.put(Flora.petals(k, 7, 1.6, 14), k.at(Vector3(-4.2, 0.001, -10.9), 1.0))
	k.put(Flora.petals(k, 8, 0.8, 4), k.at(Vector3(6.4, 0.001, -10.2), 2.0))
	# rain chains, from the two corners of the roof
	if not k.has_part("gar_chain"):
		var q := k.part("gar_chain", 0.0)
		q.tube("m.brz2", PackedVector3Array([Vector3(0, 0.12, 0), Vector3(0, -2.98, 0)]), 0.006, 5)
		for j in 15:
			q.push(q.at(Vector3(0, -0.10 - 0.19 * j, 0)))
			q.lathe("m.brz2", PackedVector2Array([V(0.010, -0.065), V(0.026, -0.044), V(0.040, 0.0), V(0.045, 0.010), V(0.038, 0.003), V(0.022, -0.040)]), 9)
			q.pop()
	for e: float in [-1.0, 1.0]:
		var c := Vector3(e * (HX - EAVE + 3.04), SAND, HZ - EAVE + 3.04)
		k.put("gar_chain", k.at(c + Vector3(0, ry(EAVE) - SAND + 0.02, 0)))
		k.push(k.at(c))
		k.lathe("m.gran", PackedVector2Array([V(0.24, -0.02), V(0.27, 0.08), V(0.35, 0.20), V(0.36, 0.25), V(0.36, 0.25), V(0.29, 0.26), V(0.29, 0.26), V(0.27, 0.18), V(0.0, 0.14)]), 22)
		k.flat("water", P._disc(0.278, 22), 0.225)
		k.pop()
		k.sol_cyl(c, 0.36, 0.26)
	# in the passage: shoes, on their shelves, for the boards are walked on in felt
	k.push(_way_xf())
	k.push(k.at(Vector3(-WAY_W, 0, -7.8), PI * 0.5))
	for y: float in [0.16, 0.44]:
		k.bx("m.timb", -1.45, y - 0.022, 0.03, 1.45, y, 0.36, 0.006, "n")
	for x: float in [-1.45, 0.0, 1.45]:
		k.bx("m.beam", x - 0.025, 0.0, 0.03, x + 0.025, 0.70, 0.36, 0.006, "nb")
	k.bx("m.timb", -1.50, 0.70, 0.0, 1.50, 0.745, 0.40, 0.012, "n")
	k.sol_box(-1.5, 0.0, 0.0, 1.5, 0.745, 0.40)
	for j in 24:
		var y := [0.0, 0.16, 0.44][j / 8] as float
		var x := -1.30 + 0.335 * (j % 8) + (0.12 if j % 8 > 3 else 0.0)
		if j in [3, 9, 14, 21]:
			continue
		for g: float in [-1.0, 1.0]:
			k.put(_sandal(k, j % 3), k.at(Vector3(x + 0.055 * g, y, 0.32), PI + 0.05 * g + 0.06 * sin(j * 3.0)))
	k.pop()
	# ... and across from them a cupboard for coats
	k.push(k.at(Vector3(WAY_W, 0, -7.8), -PI * 0.5))
	k.bx("m.plank", -0.72, 0.0, 0.0, 0.72, 0.10, 0.46, 0.010, "nb")
	k.bx("m.plank", -0.72, 2.02, 0.0, 0.72, 2.10, 0.50, 0.014, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("m.plank", minf(e * 0.66, e * 0.72), 0.10, 0.0, maxf(e * 0.66, e * 0.72), 2.02, 0.46, 0.008, "ntb")
	k.quad("m.black", Vector3(-0.66, 0.10, 0.02), Vector3(0.66, 0.10, 0.02), Vector3(0.66, 2.02, 0.02), Vector3(-0.66, 2.02, 0.02), Vector3.BACK)
	k.bx("m.plank", -0.66, 0.10, 0.42, 0.0, 2.02, 0.455, 0.008, "tb")      # (the leaf that has always been shut)
	k.bx("m.carv", -0.56, 1.10, 0.455, -0.10, 1.90, 0.462, 0.004, "n")
	k.bx("m.carv", -0.56, 0.22, 0.455, -0.10, 0.98, 0.462, 0.004, "n")
	k.lathe_z("m.brass", Vector3(-0.05, 1.04, 0.455), 0.022, 0.030, 12)
	k.sol_box(-0.72, 0.0, 0.0, 0.72, 2.1, 0.46)
	k.pop()
	k.pop()


const TOES := [[0.022, 0.232, 0.0145], [0.0, 0.238, 0.0100], [-0.0165, 0.2315, 0.0092], [-0.031, 0.221, 0.0088], [-0.043, 0.207, 0.0080]]
## a left foot without its toes, from the heel (0, 0) up; the big toe is to the right
static func sole() -> PackedVector2Array:
	var r := PackedVector2Array()
	for q: Array in [[0.0, 0.0], [0.018, 0.004], [0.029, 0.018], [0.030, 0.040], [0.021, 0.072], [0.014, 0.100], [0.018, 0.130], [0.031, 0.160], [0.035, 0.182], [0.030, 0.205], [0.012, 0.218], [-0.012, 0.214], [-0.032, 0.200], [-0.044, 0.180], [-0.043, 0.150], [-0.037, 0.110], [-0.034, 0.070], [-0.031, 0.034], [-0.022, 0.010], [-0.010, 0.002]]:
		r.append(V(q[0], q[1]))
	return r


const SIEVES := [[3.62, 1.52, 0.24], [3.75, 2.18, 0.30], [4.34, 1.66, 0.28], [4.42, 2.46, 0.20], [4.95, 2.08, 0.26], [5.05, 1.40, 0.18], [5.62, 1.62, 0.30], [5.50, 2.55, 0.24], [6.08, 2.22, 0.18], [6.42, 1.55, 0.22], [6.58, 2.26, 0.28], [6.98, 1.42, 0.16], [7.18, 1.86, 0.20], [7.22, 2.52, 0.16]]
static func _sieve(k: Kit, r: float) -> void:
	var nm := "gar_sv%d" % roundi(r * 100.0)
	if k.has_part(nm):
		return
	var q := k.part(nm, 0.0)      # (it hangs on what faces +z, and lies the other way up when it is turned)
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	q.lathe("m.pale", PackedVector2Array([V(r - 0.010, 0.0), V(r - 0.010, 0.0), V(r, 0.0), V(r, 0.0), V(r + 0.002, 0.045), V(r, 0.090), V(r, 0.090), V(r - 0.010, 0.090), V(r - 0.010, 0.090)]), 30)
	q.lathe("m.pale", PackedVector2Array([V(r - 0.010, 0.0), V(r - 0.010, 0.090)]), 30, 0.0, TAU, true)
	q.lathe("m.rope", PackedVector2Array([V(r + 0.001, 0.014), V(r + 0.008, 0.020), V(r + 0.001, 0.026)]), 30)
	q.pop()
	var ring := PackedVector3Array()
	for j in 24:
		ring.append(Vector3(cos(TAU * j / 24.0) * (r - 0.009), sin(TAU * j / 24.0) * (r - 0.009), 0.022))
	q.face("gar.mesh", ring, Vector3.BACK)      # (a net is drawn from both sides)


## a rake as wide as an arm is long, its nine teeth down: its head at the origin, its stick going up
static func _rake(k: Kit) -> String:
	if not k.has_part("gar_rake"):
		_draw_rake(k.part("gar_rake", 0.0))
	return "gar_rake"


static func _draw_rake(q: Kit) -> void:
	q.tube("m.pale", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0.004, 1.0, 0.004), Vector3(0, 1.92, 0)]), [0.017, 0.016, 0.014], 7, true)
	q.bx("m.timb", -0.275, 0.05, -0.020, 0.275, 0.105, 0.020, 0.008)
	for j in 9:
		q.taper("m.timb", PackedVector2Array([V(-0.264 + 0.06 * j, -0.012), V(-0.216 + 0.06 * j, -0.012), V(-0.216 + 0.06 * j, 0.012), V(-0.264 + 0.06 * j, 0.012)]), 0.055, PackedVector2Array([V(-0.243 + 0.06 * j, -0.004), V(-0.237 + 0.06 * j, -0.004), V(-0.237 + 0.06 * j, 0.004), V(-0.243 + 0.06 * j, 0.004)]), 0.0)
	for e: float in [-1.0, 1.0]:
		q.tube("m.pale", PackedVector3Array([Vector3(0.20 * e, 0.10, 0), Vector3(0, 0.46, 0.0)]), 0.008, 6)
	q.lathe("m.rope", PackedVector2Array([V(0.017, 0.43), V(0.026, 0.45), V(0.026, 0.50), V(0.017, 0.52)]), 9)


static func _hat(k: Kit) -> String:
	if not k.has_part("gar_hat"):
		var q := k.part("gar_hat", 40.0)
		q.lathe("m.reed", PackedVector2Array([V(0.215, 0.0), V(0.16, 0.040), V(0.105, 0.075), V(0.085, 0.13), V(0.045, 0.165), V(0.0, 0.172)]), 20)
		q.lathe("m.reed", PackedVector2Array([V(0.215, -0.002), V(0.100, 0.066), V(0.080, 0.118), V(0.0, 0.160)]), 20, 0.0, TAU, true)
		q.lathe("c.dark", PackedVector2Array([V(0.1005, 0.082), V(0.0925, 0.108)]), 20)
	return "gar_hat"


static func _sandal(k: Kit, n: int) -> String:
	var nm := "gar_sandal%d" % n
	if not k.has_part(nm):
		var q := k.part(nm, 24.0)
		k.shadeless(nm)
		var o := PackedVector2Array()
		for j in 14:
			var t := TAU * j / 14.0
			o.append(V(cos(t) * (0.042 + 0.006 * sin(t)), 0.13 + sin(t) * 0.13))
		q.prism(["m.reed", "m.maho", "m.reed"][n], o, 0.0, 0.016 if n != 1 else 0.026)
		q.tube(["c.dark", "c.maro", "c.grey"][n], PackedVector3Array([Vector3(-0.040, 0.016, 0.14), Vector3(-0.026, 0.044, 0.165), Vector3(0.0, 0.050, 0.185), Vector3(0.026, 0.044, 0.165), Vector3(0.040, 0.016, 0.14)]), 0.007, 5)
	return nm


# ------------------------------------------------------------------ light
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var amber := Color(1.0, 0.70, 0.40)
	z.bounce(Vector3(0.0, 2.4, 0.0), Vector3(35.0, 8.4, 26.6), {"interior": false, "energy": 1.15, "prop": 0.62, "without": ["m.beam", "m.brass2", "m.rope"]})
	z.bounce(_way_xf() * Vector3(0, 2.2, -8.4), Vector3(4.6, 5.4, 19.0), {"yaw": PI * 0.25, "energy": 1.0, "prop": 0.6, "more": true})
	z.probe(Vector3(0, 2.4, 0), Vector3(2.0 * X, 7.2, 2.0 * Z), {"interior": false, "off": Vector3(0, -0.8, 0), "far": 90.0})
	z.probe(_way_xf() * Vector3(0, 2.2, -8.0), Vector3(14.0, 4.8, 14.0), {"far": 18.0, "blend": 0.4, "box": false})
	for t: float in [4.6, 11.0]:
		k.push(_way_xf())
		k.put(P.lantern(k, 0.65, 0.20, 0.52), k.at(Vector3(0, 4.47, -t)))
		k.pop()
		z.lit(z.omni(_way_xf() * Vector3(0, 2.75, -t), amber, 1.15 if t < 8.0 else 0.8, 8.0, {"att": 1.25, "fog": 0.5}), "night", 0.30)
	# by day the light comes in from the sand
	z.lit(z.area(Vector3(17.05, 1.95, -0.95), Vector3(0.707, -0.06, 0.707), 3.2, 3.4, Color(0.80, 0.87, 1.0), 2.6, 15.0, {"att": 1.0, "fog": 0.6, "spec": 0.3}), "day", 0.02)
	# under the roof a lamp by each way out, and one by the book
	for q: Array in [[14.7, 0.6], [-14.7, 1.45]]:
		var c := Vector3(q[0], ry(16.0 - absf(q[0])) - 0.01, q[1])
		k.put(P.lantern(k, 0.95, 0.19, 0.50, "gar.oil"), k.at(c))
		z.lit(z.omni(c + Vector3(0, -1.2, 0), amber, 1.5, 8.5, {"att": 1.3, "fog": 0.5, "shadow": true, "cube": true}), "night", 0.0)
	k.put(P.stand_lamp(k, 0.95, 0.13, "gar.oil"), k.at(Vector3(8.72, 0, 11.35)))
	k.sol_cyl(Vector3(8.72, 0.0, 11.35), 0.15, 0.95)
	z.lit(z.omni(Vector3(8.72, 1.02, 11.18), amber, 0.95, 6.5, {"att": 1.3, "fog": 0.4}), "night", 0.0)
	# at night there is a room full of lamps under the sand
	for c: Vector3 in moons():
		z.lit(z.omni(c + Vector3(0, -0.02, 0), Color(1.0, 0.62, 0.30), 0.50, 4.4, {"att": 1.4, "fog": 1.4, "spec": 0.2}), "night", 0.12 if c.x > 5.0 and c.z < -5.0 else 0.0)
	z.set_meta("airs", [{"box": AABB(Vector3(-16, -1, -13), Vector3(32, 40, 25)), "fog": 0.45}, {"box": AABB(Vector3(16, 0, -5), Vector3(14, 5, 18)), "fog": 1.4}])
	if host.has_method("with_day"):
		host.call("with_day", "gar.moon", "up", 0.0, 1.0)
		host.call("with_day", "gar.oil", "energy", 0.0, 1.05)


# ------------------------------------------------------------------ what there is to do
static func _do(_k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var at := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	var wd := func() -> int: return posmod(int(floorf(float(host.get("sim_day")))), 7)
	var s: ShaderMaterial = (z.mats as RefCounted).call("mat", "gar.sand")
	var glass: ShaderMaterial = (z.mats as RefCounted).call("mat", "gar.moon")
	var im := Image.create(104, 72, false, Image.FORMAT_RGBAF)
	im.fill(Color(0, 0, 0, 0))
	var tx := ImageTexture.create_from_image(im)
	s.set_shader_parameter("prints", tx)
	var st := {"from": Vector3(0, -9, 0), "left": false, "n": 0, "page": 4.0, "t": 0.0, "out": -1, "is": false, "hour": 12.0, "rake": 3.0, "clap": 1.0, "g": 0}
	# (is there a print this morning, and has nobody raked it out)
	var there := func() -> bool: return int(wd.call()) == 3 and float(host.get("sim_hour")) < 6.0 and int(st["out"]) != int(floorf(float(host.get("sim_day"))))
	var smooth := func() -> void:
		im.fill(Color(0, 0, 0, 0))
		tx.update(im)
		st["n"] = 0
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var d: Variant = host.get("sun_dir")
		if d is Vector3:
			s.set_shader_parameter("sun", d)
			glass.set_shader_parameter("sun", d)
			glass.set_shader_parameter("hid", float(host.get("hidden")))
		var up_: Variant = host.get("sky")      # (where the giant stands: it is in the glass as well)
		if up_ is Object and (up_ as Object).get("state") is Dictionary and ((up_ as Object).get("state") as Dictionary).has("giantDir"):
			glass.set_shader_parameter("giant", (up_ as Object).get("state")["giantDir"])
		var is_: bool = there.call()
		if is_ != bool(st["is"]):
			st["is"] = is_
			s.set_shader_parameter("foot", Vector4(PRINT.x, PRINT.y, FACE, 1.0 if is_ else 0.0))
			var r_: Array = z.get_meta("rakes")
			(r_[0] as Node3D).visible = not is_
			(r_[1] as Node3D).visible = is_
		var h: float = host.get("sim_hour")
		if float(st["hour"]) < 6.5 and h >= 6.5 and int(st["n"]) > 0:      # (it is raked every morning)
			smooth.call()
		st["hour"] = h
		# somebody is raking, somewhere on it; and in the hours of the debate it comes over the wall that they are at it down there
		var t: float = st["t"]
		if t > float(st["rake"]) and ((h > 6.5 and h < 9.6) or (h > 14.2 and h < 16.6)):
			st["g"] = int(st["g"]) + 1
			st["rake"] = t + 5.0 + 9.0 * absf(sin(float(st["g"]) * 12.9898))
			host.call("sound", "rake", at.call((moons()[int(st["g"]) * 5 % 9] as Vector3) + Vector3(2.2, SAND, 0.6)), 0.16)
		var day := int(wd.call())
		if t > float(st["clap"]) and day != 3 and h > 14.5 and h < (17.0 if day == 1 else 15.8):
			st["g"] = int(st["g"]) + 1
			st["clap"] = t + 1.2 + 6.5 * absf(sin(float(st["g"]) * 78.233))
			host.call("sound", "clack", at.call(Vector3(7.0 * sin(float(st["g"]) * 4.1), -6.0, -22.0)), 0.14)
		if not bool(host.get("walk_mode")):
			return
		var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		# whoever walks on it is written down
		if p.y < SAND + 0.12 and p.y > SAND - 0.3 and absf(p.x) < HX - DRIP and p.z > -HZ and p.z < HZ - DRIP:
			var f: Vector3 = st["from"]
			var go := V(p.x - f.x, p.z - f.z)
			if go.length() > 0.62:
				if f.y > -5.0 and go.length() < 2.0:
					var side := -1.0 if bool(st["left"]) else 1.0
					var u := go.normalized()
					var c := V(p.x, p.z) + V(-u.y, u.x) * 0.085 * side
					var i := Vector2i(int(floorf((c.x + 13.0) / 0.25)), int(floorf((c.y + 9.0) / 0.25)))
					if i.x >= 0 and i.y >= 0 and i.x < 104 and i.y < 72:
						im.set_pixelv(i, Color(c.x, c.y, atan2(u.x, -u.y) + 0.10 * side, 1.0 if side < 0.0 else 2.0))
						tx.update(im)
						st["n"] = int(st["n"]) + 1
						if int(st["n"]) == 5 and not bool(host.call("has", "gar_trod")):
							host.call("set_flag", "gar_trod")
							host.call("toast", "Twenty-four millimetres", "So deep does one go in. Behind one there are five of them already, and in front of one there are none, and each looks as if it had been meant.", 7.0)
				st["left"] = not bool(st["left"])
				st["from"] = p
		elif p.y > SAND + 0.2:
			st["from"] = Vector3(0, -9, 0)
		# at night, over the glass, one hears a page
		if float(host.get("day_now")) < 0.25 and float(st["t"]) > float(st["page"]):
			st["page"] = float(st["t"]) + 5.0 + 9.0 * absf(sin(float(st["t"]) * 12.9898))
			var near := Vector3.INF
			for c: Vector3 in moons():
				if V(c.x - p.x, c.z - p.z).length() < 2.6 and p.y < 0.6:
					near = c
			if near != Vector3.INF:
				host.call("sound", "paper", at.call(near + Vector3(0, -1.0, 0)), 0.22))
	# an hour with a rake
	z.use(Vector3(14.6, 1.2, 1.55), "Take a rake", func(_c: Dictionary) -> bool:
		if host.get("sim_hour") != null and bool(there.call()):
			host.call("toast", "Not this morning", "Somebody has laid the rakes down across the way out, and has gone to fetch the book.", 6.0)
			return true
		var again: bool = host.call("has", "gar_raked")
		host.call("sound", "rake", at.call(Vector3(10, SAND, 6.6)), 0.8)
		var t := ["An hour", "One has gone round one of them, twice, backwards. It is not possible to see what one is doing until one has done it.\n\nOne's own furrows are easy to find. They are the ones that wanted to be somewhere else."]
		if again:
			t = ["An hour", "One has gone round the same one, and it is a little better, and one has liked it a little less.\n\nSomebody who has done it for forty years has stood by, and has nodded at the worst place."]
		host.call("pass_time", 1.0, t[0], t[1], func() -> void:
			host.call("set_flag", "gar_raked")
			smooth.call()
			s.set_shader_parameter("mine", Vector4(1, 1, 1, 0.45 if again else 1.0)))
		return true, {"sub": "There is one to spare", "reach": 2.2, "toward": Vector3(15.8, 1.1, 1.55)})
	if bool(host.call("has", "gar_raked")):
		s.set_shader_parameter("mine", Vector4(1, 1, 1, 1.0))
	# the one print
	z.use(Vector3(PRINT.x, 0.6, PRINT.y + 0.5), "Look at the print", func(_c: Dictionary) -> bool:
		if not bool(host.call("has", "gar_print")):
			host.call("set_flag", "gar_print")
			host.call("toast", "A left foot", "Bare; as long as one's own, or nearly. Nothing leads up to it over the sand, and nothing leads away.\n\nThe toes are toward the mountain. It is a little warm.", 9.0)
			return true
		host.call("sound", "rake", at.call(Vector3(PRINT.x, SAND, PRINT.y)), 0.6)
		host.call("pass_time", 0.15, "From the heel forward", "So as not to be rude. It is entered at twenty-six, by eleven, toward the mountain, and whoever holds the pen asks one, without looking up, to take off one's left shoe.", func() -> void:
			st["out"] = int(floorf(float(host.get("sim_day"))))
			smooth.call())
		return true, {"sub": "There is only the one", "reach": 2.4, "toward": Vector3(PRINT.x, SAND, PRINT.y), "when": there})
	# the years
	z.lean(Vector3(5.75, 1.1, 9.55), Vector3(5.95, 0.42, 9.05), Vector3(5.98, -0.52, 8.46), "Look at the years", "They stand on edge", "Eight hundred lines",
		"Each is as fine as a hair, and is a winter. The garden is two hundred millimetres deep, and it has taken them seven hundred and ninety-seven years to come to it.\n\nOne has lost count, near the top, and begins again.", {"toward": Vector3(5.75, -0.50, 8.55), "reach": 2.3})
	# ... and the lens that goes from one to another
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.RIGHT, 0.197), Vector3.ZERO))
	q.lathe("m.brass2", PackedVector2Array([V(0.088, 0.100), V(0.100, 0.100), V(0.103, 0.107), V(0.100, 0.115), V(0.088, 0.115)]), 30)
	q.lathe("m.brass2", PackedVector2Array([V(0.088, 0.100), V(0.088, 0.115)]), 30, 0.0, TAU, true)
	q.panel("gar.lens", Vector3(-0.088, 0.108, 0.088), Vector3(0.088, 0.108, 0.088), Vector3(0.088, 0.108, -0.088), Vector3(-0.088, 0.108, -0.088), Vector3.UP)
	for j in 4:
		var a := PI * 0.25 + PI * 0.5 * j
		q.tube("m.brass2", PackedVector3Array([Vector3(cos(a) * 0.098, 0.104, sin(a) * 0.098), Vector3(cos(a) * 0.115, 0.05, sin(a) * 0.115), Vector3(cos(a) * 0.122, 0.004, sin(a) * 0.122)]), 0.005, 6, true)
		q.ball("m.brass2", Vector3(cos(a) * 0.122, 0.007, sin(a) * 0.122), 0.009, 8)
	q.pop()
	var place := func(t: float) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(6.95, lerpf(SAND - 0.004, SAND - 0.20, clampf(t, 0.14, 0.86)), lerpf(HZ - 1.0, HZ, clampf(t, 0.14, 0.86))))
	var lens: Node3D = z.mover("Lens", q, place.call(0.86))
	var ln := {"i": -1, "at": 0.86, "to": 0.86}
	var seen: ShaderMaterial = (z.mats as RefCounted).call("mat", "gar.lens")
	seen.set_shader_parameter("at", 0.86)
	z.tick(func(dt: float) -> void:
		if absf(float(ln["at"]) - float(ln["to"])) < 1e-4:
			return
		ln["at"] = move_toward(float(ln["at"]), float(ln["to"]), dt * 0.55)
		lens.transform = place.call(ln["at"])
		seen.set_shader_parameter("at", ln["at"]))
	z.use(Vector3(7.0, 1.1, 9.55), "Move the lens", func(_c: Dictionary) -> bool:
		ln["i"] = (int(ln["i"]) + 1) % LENS.size()
		var r: Array = LENS[int(ln["i"])]
		ln["to"] = r[0]
		host.call("sound", "tick", at.call(Vector3(6.95, SAND, 8.5)), 0.4)
		host.call("toast", r[1], r[2], 9.0)
		return true, {"sub": "From year to year", "reach": 2.2, "toward": Vector3(6.95, -0.45, 8.6), "like": "Lens", "seek": Vector3(6.95, -0.50, 8.7), "r": 0.8})
	# (the line round what is meant goes with the lens; and with the rakes, on the mornings when they are not where they lean)
	z.set_meta("lines", (z.get_meta("lines", {}) as Dictionary).merged({"lens": ["Lens"], "rake": func() -> Array: return [(z.get_meta("rakes") as Array)[1 if bool(st["is"]) else 0]]}))
	# the wall toward the valley
	z.lean(Vector3(0.0, 1.5, -11.2), Vector3(0.0, 1.62, -12.35), Vector3(3.0, -6.0, -60.0), "Lean on the wall", "It has been leant on before", "The road",
		"The stone has two hollows in it for a pair of elbows, and two more, lower down, for somebody who came with them.\n\nFrom up here the road is as thick as a thread. There is a knot in it, which moves.", {"toward": Vector3(0.0, 0.92, -12.3), "reach": 2.0})
	# an hour on the edge of the boards
	z.use(Vector3(-6.6, 0.9, 9.7), "Sit until the shade has moved", func(_c: Dictionary) -> bool:
		var h: float = host.get("sim_hour")
		var t := "It has gone over one of the nine, and has left it a little darker than the others.\n\nNobody has said anything. Somebody two cushions along has sighed, as one does over a good soup."
		if float(host.get("day_now")) < 0.3:
			t = "Somebody has put out a lamp under the sand, and then another. One of the nine is left.\n\nThe giant has been looking at the garden as well. It has not moved either."
		elif h < 9.0:
			t = "It has drawn back from the sand as far as the pebbles, and every furrow has come out from under it with an edge on both sides.\n\nSomebody has gone past with a rake, walking backwards."
		host.call("pass_time", 1.0, "An hour", t)
		return true, {"sub": "It takes about an hour", "reach": 2.0, "toward": Vector3(-6.6, 0.0, 9.05)})
	# the door that is neither the one nor the other (what the north-west of the house holds to; what it is held on account of stands far below)
	var lk := Kit.new()
	lk.bx("m.plank", -0.655, 0.10, -0.018, 0.0, 2.02, 0.017, 0.008)
	lk.bx("m.carv", -0.555, 1.10, 0.017, -0.10, 1.90, 0.024, 0.004, "n")
	lk.bx("m.carv", -0.555, 0.22, 0.017, -0.10, 0.98, 0.024, 0.004, "n")
	lk.lathe_z("m.brass", Vector3(-0.605, 1.04, 0.017), 0.022, 0.030, 12)
	var base := _way_xf() * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(WAY_W, 0, -7.8)) * Transform3D(Basis.IDENTITY, Vector3(0.66, 0, 0.438))
	var leaf: Node3D = z.mover("Ajar", lk, base)
	var dr := {"at": 0.07, "to": 0.07, "n": 0}
	leaf.transform = base * Transform3D(Basis(Vector3.UP, 0.07), Vector3.ZERO)
	var knob: Vector3 = base * Vector3(-0.60, 1.05, 0.10)
	z.tick(func(dt: float) -> void:
		if float(dr["to"]) < 0.01 and float(dr["at"]) < 0.001:      # (it does not stay shut; but it waits until nobody is looking)
			var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
			if p.distance_to(knob) > 11.0:
				dr["to"] = 0.07
				dr["at"] = 0.07
				leaf.transform = base * Transform3D(Basis(Vector3.UP, 0.07), Vector3.ZERO)
			return
		if float(dr["at"]) != float(dr["to"]):
			dr["at"] = move_toward(float(dr["at"]), float(dr["to"]), dt * 0.25)
			leaf.transform = base * Transform3D(Basis(Vector3.UP, float(dr["at"])), Vector3.ZERO))
	z.use(base * Vector3(-0.6, 1.3, 0.9), "Shut the door", func(_c: Dictionary) -> bool:
		dr["n"] = int(dr["n"]) + 1
		dr["to"] = 0.0
		host.call("sound", "latch", at.call(knob), 0.7)
		var n := int(dr["n"])
		if n == 1:
			host.call("toast", "Open, or shut", "On this side of the house nobody walks past a door that is neither. One shuts it, and somebody who had been about to nods, and goes on.\n\nThere are coats in it.", 8.0)
		elif n == 2:
			host.call("toast", "It was shut", "One is quite sure of it. The edge of the wood is worn, just there, by everybody who has ever gone this way and been quite sure.", 8.0)
		else:
			host.call("toast", "The hinge", "The carpenter has been to see it, and says that the hinge is all right.\n\nThe carpenter was asked whether anything was pushing. The carpenter said that it was only coats.", 8.0)
		return true, {"sub": "It is a finger's width open", "reach": 1.9, "toward": knob, "like": "Ajar", "when": func() -> bool: return float(dr["to"]) > 0.01})


const FACE := -0.13                    # which way the one print points: seven degrees west of north, where on the map of the world the mountain stands that burned


# ------------------------------------------------------------------ who comes here, and what is kept
static func places() -> Array:
	return [
		{"id": "gar.rakes", "room": "gar.days", "name": "On the sand, with a rake", "acts": ["WORK"], "work": "garden", "pose": "stand", "h": 0.0, "at": [[-6.4, SAND, -2.7, 60.0], [4.9, SAND, 2.3, 250.0], [5.6, SAND, -7.6, 100.0]]},
		{"id": "gar.cushions", "room": "gar.days", "name": "Before the sand", "acts": ["PRAY"], "work": "", "pose": "cushion", "h": 0.085, "at": sitters()},
		{"id": "gar.round", "room": "gar.days", "name": "Round the walk", "acts": ["WALK"], "work": "", "pose": "stand", "h": 0.0, "at": [[13.7, 0.0, -6.6, 190.0], [13.8, 0.0, 6.2, 185.0], [2.4, 0.0, 9.75, 270.0], [-13.8, 0.0, 4.6, 0.0], [-8.2, 0.0, -10.6, 90.0], [7.4, 0.0, -10.4, 80.0]]},
		{"id": "gar.edge", "room": "gar.days", "name": "On the edge of the boards", "acts": ["REST", "TALK"], "work": "", "pose": "sit", "h": 0.42, "at": [[-3.9, SAND, 8.72, 0.0], [-4.9, SAND, 8.72, 6.0], [-0.7, SAND, 8.72, 354.0], [0.4, SAND, 8.72, 0.0], [-7.4, SAND, 8.72, 0.0], [2.6, SAND, 8.72, 350.0]]},
		{"id": "gar.book", "room": "gar.days", "name": "At the book", "acts": ["WORK"], "work": "clerk", "pose": "cushion", "h": 0.085, "at": [[9.65, 0.0, 10.55, 180.0]]},
	]


static func stores() -> Array:
	return [{"id": "gar.bed", "room": "gar.days", "kind": "the garden itself: not for use", "good": "sand", "kg": 146000.0, "m3": 92.0, "p": [0.0, SAND, 0.0], "n": 1}]
