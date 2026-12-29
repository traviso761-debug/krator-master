extends RefCounted
## THE TOP OF THE HOUSE (PLAN.md, section 3): where one comes out when there are no more stairs. Forty clocks that do not agree, the people who watch the sky, and two roofs.
##   THE HALL OF HOURS  a wood, and somebody walking round in it with a lantern. Eight trees hold up a ring; on the ring lies a ring of eight beams, turned by half a beam so that its
##                      corners rest on the middles of the first, and on that another, four and twenty of them, each a little smaller: the inside of an hourglass's neck. Between them it
##                      is glazed with oiled paper. The roof is itself one of the forty: after dark one round more has a light behind it whenever it strikes. Out of the top of it come
##                      two lines: a thread of sand, straight down to a small table, and a cord with a lamp on it that goes round the table at the pace of somebody who is in no hurry.
##                      That lamp is most of the light there is, and so everything in the hall has a shadow that walks round the walls.
##   THE OBSERVATORY    a cone of timber on rollers over a round room, and in it a long glass that stands on a stone that touches nothing else. One goes up to it by the wall, past the same
##                      piece of the sky drawn on one night after another, in which one point is never where it was.
##   THE ROOFS          east: sundials, each right on its own day and as long as the shadow is on it, and somebody's washing. West: the Abbot's bees, and a harp nobody plays.
##   THE EASTERN WATCH  a stair round the wall of a shaft, to a floor with eight windows and a chair in each. Down the middle hang a bell's rope and a needle. The needle does not hang straight.
## All the clocks go round to the left: from this house the sun is seen to go by the north, from the right hand to the left. They go at their own pace, each of them.
## Axes: x east, z south, y up from the floor (76 m). Azimuths in degrees from north, eastward.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")
const Flora := preload("res://longsong/ls_tree.gd")

const SH := "res://longsong/shaders/"
const O := Vector3(0.0, 76.0, 134.0)       # where this zone's axes begin, in the world
const G := 7.4                             # what things weigh here: every pendulum is as slow as it is long

# the hall
const HX := 12.0
const HN := -15.6
const HS := 6.0
const C := Vector2(0.0, -5.0)              # the thread, the table, the middle of the roof
const AP := 7.02                           # from there to the middle of the first ring's beams
const RAD := 7.6                           # ... and to its corners, where the trees stand
const RING := 5.0                          # the underside of the first ring
const EACH := 0.5                          # so high is every ring
const ROUNDS := 24
const TURN := 0.92387953                   # and so much smaller than the one it lies on (the cosine of half a beam's turn)
const TOP := 17.0
const HEAD := 6.65                         # the walls
const BAYS := [-6.945, -2.315, 2.315, 6.945]      # the north windows are where the outside has them
const SLOW := 2.10                         # how far from the table the slow lamp goes
const LOW := 2.17                          # and how high over the floor
# the observatory
const OC := Vector2(0.0, 12.4)
const OR := 4.4
const DECK := 2.95                         # its gallery
const LOOK := 75.0                         # where the long glass has been left turned to
const ROUND := 15.0                        # ... and where it can be turned: to the giant's lower edge
const UP := 9.6
const PIVOT := Vector3(0.0, 5.0, 12.4)
# the watch
const WC := Vector2(38.0, 8.0)
const WA := 4.065                          # to the middle of its walls
const LOFT := 11.5                         # the floor with the chairs
# the stair's house, seen from the roof
const HOUSE := [13.0, -16.5, 21.6, -2.5]


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func V(r: float, y: float) -> Vector2:
	return Vector2(r, y)


## a place at so many degrees from north and so far from a middle
static func pol(c: Vector2, az: float, r: float, y := 0.0) -> Vector3:
	return S.pol(r, az, y) + Vector3(c.x, 0.0, c.y)


# ------------------------------------------------------------------ what one reads and looks at
const NOTES := [
	{"kind": "read", "id": "hou.cards", "name": "The cards, copied out", "say": "Read the cards", "sub": "On a stand by the door", "p": Vector3(10.7, 1.05, -11.35), "reach": 2.3, "toward": Vector3(10.7, 1.05, -11.6), "title": "The cards", "book": "hou.cards"},
	{"kind": "read", "id": "hou.wanderer", "name": "Observations", "say": "Read the last nights", "sub": "It lies open at last night", "p": Vector3(1.80, 0.86, 15.52), "reach": 2.2, "toward": Vector3(1.89, 0.80, 15.75), "title": "Vandrer. Observations", "book": "hou.wanderer"},
	{"kind": "look", "id": "left", "name": "The way they go round", "say": "Look at the hands", "sub": "All of them", "p": Vector3(10.9, 1.7, -7.60), "reach": 2.8, "toward": Vector3(11.7, 1.8, -7.60),
		"title": "To the left", "text": "Noon is at the top and midnight at the foot. The hands go round to the left, on this one and on all the others, as the shadow of a stick does out on the roof."},
	{"kind": "look", "id": "rings", "name": "Nine pins", "say": "Look at the pins", "sub": "Number 20", "p": Vector3(-4.3, 1.6, 5.2), "reach": 2.8, "toward": Vector3(-4.3, 1.75, 5.9),
		"title": "Nine pins", "text": "A slice of a tree, as wide as a cart. Wherever a new Abbot came somebody has put in a pin, and there are nine.\n\nAt the first of them the tree was as thick as a thumb."},
	{"kind": "look", "id": "cradle", "name": "The sill", "say": "Look at the sill", "sub": "Number 23 stands on it", "p": Vector3(14.10, 1.2, -0.35), "reach": 2.3, "toward": Vector3(14.55, 1.1, -0.40),
		"title": "The sill", "text": "A clock no bigger than a loaf, on two rockers.\n\nThere is dust on the sill to the left of it, and to the right of it."},
	{"kind": "look", "id": "washing", "name": "The washing", "say": "Look at the washing", "sub": "On a line from the Watch", "p": Vector3(22.6, 1.5, -1.0), "reach": 3.4, "toward": Vector3(22.05, 2.0, -1.45),
		"title": "The washing", "text": "The line runs on two wheels, up to a window of the Watch. Somebody has tied a slip to the post at this end.\n\nIt says: *Not on clear nights.*"},
	{"kind": "look", "id": "dials", "name": "Nine slabs", "say": "Look at the slabs", "sub": "Each a little longer than the one before", "p": Vector3(26.4, 0.7, -14.6), "reach": 3.2, "toward": Vector3(26.4, 0.4, -16.6), "wide": 3.6, "box": [22.40, 0.0, -18.70, 30.45, 0.40, -12.95],
		"title": "Nine noons", "text": "Each of them has one stud in it. That is where the shadow ends at noon, on one day in the year. The longest is midwinter's.\n\nOn all the other days they are nine stones."},
	{"kind": "look", "id": "bees", "name": "The Abbot's bees", "say": "Look at the hives", "sub": "Eight, out of the wind", "p": Vector3(-22.6, 1.0, -2.2), "reach": 3.0, "toward": Vector3(-22.9, 0.8, -1.2), "wide": 1.4,
		"title": "A strip of black", "text": "Eight hives, of plaited straw. Round this one somebody has tied a strip of black cloth.\n\nThe knot is new."},
	{"kind": "look", "id": "needle", "name": "The needle", "say": "Look under the needle", "sub": "It hangs from the top of the tower", "p": Vector3(38.5, 0.8, 7.5), "reach": 2.4, "toward": Vector3(38.0, 0.3, 8.0),
		"title": "Two scratches", "text": "It ought to hang over the middle of the plate. Under its point, a finger's breadth to the west, there are two scratches from two different years.\n\nOne has to go down on one's knees to see that they are two."},
	{"kind": "look", "id": "strokes", "name": "The stair wall", "say": "Look at the wall", "sub": "Beside the stair, all the way", "p": Vector3(36.72, 10.95, 11.80), "reach": 2.3, "toward": Vector3(36.64, 10.77, 12.06), "wide": 1.2,
		"title": "Strokes", "text": "Strokes in charcoal, seven and one across, beside the stair from the bottom to here. The oldest can only be felt.\n\nThere is one flight left."},
]
const HOLDS := [
	{"is": "chest", "id": "hou.parts", "p": Vector3(11.1, 0.0, 5.45), "yaw": 180.0, "w": 0.95, "d": 0.5, "h": 0.55, "name": "The menders' chest", "sub": "Under the bench there was no more room", "says": "What was left over, every time one of them was put together again. All of them went.",
		"in": [{"name": "Left over", "sub": "They went without it", "with": [["gear", 3], ["handwheel", 1], ["watch", 1]]}]},
	{"is": "basket", "id": "hou.pegs", "p": Vector3(22.95, 0.0, -2.30), "yaw": 0.0, "w": 0.5, "d": 0.4, "h": 0.36, "name": "Pegs", "sub": "Under the line", "says": "Pegs, and a glove, the left.",
		"in": [{"name": "Among the pegs", "sub": "Still damp", "with": [["scarf", 1], ["soap", 1]]}]},
]
const LIES := [["watch", 5.05, 0.78, 5.30, 20.0, "It is in pieces, in the order they came out", 1], ["lens", 1.17, 3.41, 15.86, 70.0, "It fits the long glass", 1], ["honey", -26.60, 0.62, -5.10, 0.0, "It is left out for whoever has been stung", 1]]
const HINTS := {
	"Put it on by a day": {"kind": "use", "id": "yesterday", "name": "Number 3", "sub": "Right yesterday"},
	"Lift the cover": {"kind": "use", "id": "notyet", "name": "Number 19", "sub": "A small cover, half way up"},
	"Hold the rope": {"kind": "use", "id": "rope", "name": "The bell's rope", "sub": "It comes down from the top of the tower"},
}


# ------------------------------------------------------------------ what it is made of
## the faces the clocks have (ls_hours_dial.gdshader): marks, stuff, how unequal, a figure at every so many marks
const NONE := Vector3.INF
static var WICKS: Array = []      # the clocks' small lamps: where the light of each is taken to stand, and which way its wall looks
const FACES := [Vector4(24, 5, 0.0, 3), Vector4(24, 0, 1.0, 3), Vector4(24, 1, 0.0, 3), Vector4(8, 3, 0.0, 1), Vector4(24, 4, 0.0, 3), Vector4(0, 2, 0.0, 0), Vector4(48, 2, 0.0, 6), Vector4(12, 0, 0.0, 0), Vector4(24, 3, 0.0, 6),
	Vector4(8, 1, 0.0, 0)]


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("hr.floor"):
		return
	var avg := func(lib: String) -> Vector3:
		var a: Color = m.call("avg", lib)
		return Vector3(a.r, a.g, a.b)
	var make := func(file: String) -> ShaderMaterial:
		var s := ShaderMaterial.new()
		s.shader = load(SH + file)
		return s
	# the floor: which way everybody has always gone
	var fl: ShaderMaterial = make.call("ls_hours_floor.gdshader")
	for q: Array in [["alb", m.call("tex", "wood.timber", "albedo")], ["nrm", m.call("tex", "wood.timber", "normal")], ["rgh", m.call("tex", "wood.timber", "roughness")], ["mean_c", avg.call("wood.timber")],
			["ring", Vector4(O.x + C.x, O.z + C.y, 2.55, 0.42)]]:
		fl.set_shader_parameter(q[0], q[1])
	var way := PackedVector4Array()
	for line: Array in [[[12.6, -9.6, 0.62, 0.66], [9.2, -9.7, 0.66, 0.60], [5.2, -9.3, 0.62, 0.55], [2.35, -7.1, 0.55, 0.50]], [[0.0, 6.6, 0.60, 0.55], [0.35, 3.0, 0.55, 0.50], [0.9, -1.9, 0.50, 0.50]],
			[[-12.6, -9.0, 0.50, 0.55], [-9.0, -9.1, 0.48, 0.50], [-5.2, -8.6, 0.44, 0.45], [-2.6, -6.8, 0.40, 0.45]], [[7.6, -9.0, 0.30, 0.42], [9.4, -5.0, 0.26, 0.42], [8.8, 0.6, 0.28, 0.42], [6.4, 4.1, 0.42, 0.55]]]:
		for j in line.size():
			var p: Array = line[j]
			way.append(Vector4(O.x + float(p[0]), O.z + float(p[1]), float(p[2]) * (-1.0 if j == line.size() - 1 else 1.0), p[3]))
	fl.set_shader_parameter("worn_n", way.size())
	way.resize(24)
	fl.set_shader_parameter("worn", way)
	m.call("add", "hr.floor", {"mat": fl, "gi": Color(0.17, 0.105, 0.062)})
	# the roof's paper
	var li: ShaderMaterial = make.call("ls_hours_lights.gdshader")
	li.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	li.set_shader_parameter("mid", O + Vector3(C.x, 0, C.y))
	m.call("add", "hr.lights", {"mat": li, "cast": false, "gi": Color(0.42, 0.34, 0.22)})
	# the cards, the faces, the drawings
	var ca: ShaderMaterial = make.call("ls_hours_card.gdshader")
	for q: Array in [["alb", m.call("tex", "paper.parchment", "albedo")], ["signs", m.call("signs")], ["digits", m.call("digits")]]:
		ca.set_shader_parameter(q[0], q[1])
	var who := PackedFloat32Array()
	for j in 41:
		who.append(float([0, 3, 0, 9, 1, 2, 4, 1, 3, 0, 2, 5, 6, 0, 2, 1, 3, 2, 4, 0, 1, 2, 3, 0, 2, 3, 1, 0, 2, 4, 1, 0, 3, 1, 2, 3, 0, 1, 0, 7, 0][j]))
	ca.set_shader_parameter("names", who)
	m.call("add", "hr.card", {"mat": ca, "gi": Color(0.55, 0.48, 0.36)})
	var di: ShaderMaterial = make.call("ls_hours_dial.gdshader")
	di.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
	di.set_shader_parameter("digits", m.call("digits"))
	var kinds := PackedVector4Array(FACES)
	kinds.resize(16)
	di.set_shader_parameter("kind", kinds)
	m.call("add", "hr.dial", {"mat": di, "gi": Color(0.4, 0.34, 0.24)})
	var fi: ShaderMaterial = make.call("ls_hours_field.gdshader")
	fi.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	fi.set_shader_parameter("signs", m.call("signs"))
	m.call("add", "hr.draw", {"mat": fi, "gi": Color(0.5, 0.44, 0.33)})
	var ey: ShaderMaterial = make.call("ls_hours_field.gdshader")
	ey.set_shader_parameter("eye", 1)
	ey.set_shader_parameter("cells", 4.0)
	m.call("add", "hr.eye", {"mat": ey, "cast": false, "gi": Color(0.0, 0.0, 0.0)})
	m.call("add", "hr.slab", {"mat": make.call("ls_hours_slab.gdshader"), "gi": Color(0.02, 0.03, 0.03)})
	# what is a shade off what the house has
	LsMats.variant(m, "m.lime", "hr.lime", {"tint": "f2e6d0", "gain": 1.30, "calm": 0.35})
	LsMats.variant(m, "m.timb", "hr.tree", {"lib": "wood.beam", "tile": 1.25, "tint": "f0d8b6", "gain": 1.95, "sat": 0.85, "nscale": 1.1})
	LsMats.variant(m, "m.pale", "hr.beam", {"tint": "e6bf8c", "gain": 0.74, "sat": 0.85, "nscale": 0.6})
	LsMats.variant(m, "m.timb", "hr.beamo", {"tint": "e2bd92", "gain": 1.02, "nscale": 0.8})
	LsMats.variant(m, "m.plank", "hr.boards", {"tint": "ecc9a0", "gain": 1.45, "sat": 0.9})
	LsMats.variant(m, "m.timb", "hr.old", {"tint": "c9a27c", "gain": 0.82, "nscale": 0.8})
	LsMats.variant(m, "m.timb", "hr.seat", {"tint": "f0cda0", "gain": 1.25, "rough_mul": 0.5, "nscale": 0.25})      # ... and what is sat on
	LsMats.variant(m, "m.timb", "hr.grey", {"lib": "wood.silver", "tile": 1.3, "tint": "d6d2c8", "gain": 1.0, "sat": 0.45, "nscale": 0.8})      # what has stood out on the roof
	LsMats.variant(m, "m.timb", "hr.slice", {"lib": "wood.endgrain", "tile": 2.6, "tint": "f0d2a8", "gain": 1.15, "nscale": 0.7})
	LsMats.variant(m, "m.brass", "hr.brass", {"gain": 1.0, "rough_add": 0.04})
	LsMats.variant(m, "m.lead", "hr.roll", {"gain": 1.25, "rough_add": 0.10})
	LsMats.variant(m, "m.lime", "hr.night", {"tint": "c8bca8", "gain": 0.78})
	LsMats.variant(m, "m.lime", "hr.oxide", {"tint": "93452f", "gain": 0.80, "calm": 0.55})      # a line of red round every arch, and the marks the stones go past
	LsMats.variant(m, "m.brass", "hr.horn", {"tint": "eab06a", "gain": 0.92, "rough_add": 0.13})
	LsMats.variant(m, "g.wax", "hr.far", {"glow": Vector3(1.0, 0.20, 0.05), "energy": 0.55, "flick": 0.0})
	LsMats.variant(m, "m.brass", "hr.copper", {"tint": "e08a5a", "gain": 0.95, "sat": 1.1, "rough_add": 0.08})
	LsMats.variant(m, "m.iron2", "hr.steel", {"tint": "e6e8ee", "gain": 1.5, "sat": 0.3, "rough_mul": 0.6})
	LsMats.variant(m, "m.pale", "hr.reed", {"tint": "c2ab62", "gain": 0.72, "sat": 0.5, "rough_mul": 0.7})
	LsMats.variant(m, "m.rope", "hr.straw", {"tint": "e8cf8e", "gain": 1.15, "sat": 0.9})
	LsMats.variant(m, "m.pale", "hr.leaf", {"both": true, "tint": "6f8f45", "gain": 0.42, "sat": 0.25, "rough_mul": 0.65, "spec": 0.45})
	LsMats.variant(m, "m.bark", "hr.stem", {"tint": "8a9a5c", "gain": 0.8})
	LsMats.variant(m, "g.wax", "hr.oil", {"glow": Vector3(1.0, 0.50, 0.10), "energy": 0.40, "flick": 0.0})
	LsMats.variant(m, "g.wax", "hr.sunspot", {"glow": Vector3(1.0, 0.90, 0.68), "energy": 3.2, "flick": 0.0, "rim": 1.0})
	LsMats.variant(m, "m.thread", "hr.thread", {"top": 92.4, "floor_y": 78.6, "deep": 2.6})
	var sm: ShaderMaterial = make.call("ls_table_steam.gdshader")
	for q: Array in [["tint", Vector3(0.78, 0.76, 0.73)], ["dens", 0.20], ["speed", 0.13], ["broad", 0.40], ["foot", 0.03], ["fine", 1.7]]:
		sm.set_shader_parameter(q[0], q[1])
	m.call("add", "hr.smoke", {"mat": sm, "cast": false, "gi": Color(0, 0, 0)})
	Flora.materials(m)
	LsMats.variant(m, "m.white", "hr.bloom", {"tint": Vector3(0.80, 0.74, 0.80), "both": true, "cast": false})
	m.call("add", "hr.strokes", {"mat": make.call("ls_hours_strokes.gdshader"), "cast": false, "gi": Color(0.5, 0.45, 0.38)})
	m.call("add", "hr.chalk", {"mat": make.call("ls_hours_chalk.gdshader"), "cast": false, "gi": Color(0.05, 0.05, 0.05)})
	m.call("add", "hr.ridge", {"mat": make.call("ls_hours_ridge.gdshader"), "cast": false, "gi": Color(0.6, 0.55, 0.46)})


# ------------------------------------------------------------------ shapes this zone needs
## a bar with its grain along it: w across, h deep, from a to b; o: up (which way its depth goes), caps, skip (of "tblr"), on (where on the log it was cut)
static func bar(k: Kit, key: String, a: Vector3, b: Vector3, w: float, h: float, o := {}) -> void:
	var l := (b - a).normalized()
	var up: Vector3 = o.get("up", Vector3.UP)
	var x := l.cross(up).normalized()
	var y := x.cross(l).normalized()
	var L := a.distance_to(b)
	var q: float = o.get("on", fposmod(a.x * 1.7 + a.z * 2.9 + a.y * 3.3, 7.0))
	var X := x * w * 0.5
	var Y := y * h * 0.5
	var skip: String = o.get("skip", "")
	for f: Array in [["t", Y, X, w], ["b", -Y, X, w], ["r", X, Y, h], ["l", -X, Y, h]]:
		if skip.contains(f[0]):
			continue
		var c: Vector3 = f[1]
		var e: Vector3 = f[2]
		var n := c.normalized()
		M.q4(k, key, [a + c - e, a + c + e, b + c + e, b + c - e], [n, n, n, n], [Vector2(q, q), Vector2(q + float(f[3]), q), Vector2(q + float(f[3]), q + L), Vector2(q, q + L)])
	if o.get("caps", true):
		k.face(key, PackedVector3Array([a - X - Y, a + X - Y, a + X + Y, a - X + Y]), -l)
		k.face(key, PackedVector3Array([b - X - Y, b + X - Y, b + X + Y, b - X + Y]), l)


## a disc that faces +z, its picture the id-th of a stuff that keeps many of them side by side
static func disc(k: Kit, key: String, id: int, c: Vector3, r: float, seg := 40) -> void:
	var n := [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]
	for j in seg:
		var a := TAU * j / seg
		var b := TAU * (j + 1) / seg
		var A := Vector2(cos(a), sin(a))
		var B := Vector2(cos(b), sin(b))
		var u := func(p: Vector2) -> Vector2: return Vector2(id + 0.5 + p.x * 0.498, 0.5 - p.y * 0.498)
		M.q4(k, key, [c, c + Vector3(A.x, A.y, 0) * r, c + Vector3(B.x, B.y, 0) * r, c + Vector3(B.x, B.y, 0) * r], n, [u.call(Vector2.ZERO), u.call(A), u.call(B), u.call(B)])


## a hoop round an axis that goes toward +z: prof (radius, how far toward +z)
static func hoop(k: Kit, key: String, c: Vector3, prof: PackedVector2Array, seg := 40) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
	k.lathe(key, prof, seg)
	k.pop()


## the ring a dial sits in
static func rim(k: Kit, key: String, c: Vector3, r: float, w: float, d: float) -> void:
	hoop(k, key, c, PackedVector2Array([V(r + w, -d * 0.4), V(r + w, d * 0.45), V(r + w * 0.7, d), V(r + w * 0.35, d), V(r, d * 0.55), V(r - 0.002, 0.0)]), 44)


## a hand that points up from the origin, l long: waisted, as everything here is that has to do with time
static func hand(k: Kit, key: String, l: float, w: float, tail := 0.22, z := 0.0) -> void:
	var p := PackedVector2Array([V(-w * 0.45, -l * tail), V(w * 0.45, -l * tail), V(w * 0.8, -l * tail * 0.7), V(w * 0.35, 0.0), V(w * 0.30, l * 0.52), V(w * 1.0, l * 0.70), V(w * 0.16, l * 0.80), V(0.0, l), V(-w * 0.16, l * 0.80), V(-w * 1.0, l * 0.70),
		V(-w * 0.30, l * 0.52), V(-w * 0.35, 0.0), V(-w * 0.8, -l * tail * 0.7)])
	P.slab(k, key, p, z, z + 0.004)
	k.lathe_z(key, Vector3(0, 0, z), w * 0.9, 0.010, 12)


## a pendulum hung from the origin: a rod of wood or a wire, and what is at the end of it
static func bob(k: Kit, l: float, rod: String, key: String, r: float, flat := true, wire := 0.006) -> void:
	k.tube(rod, PackedVector3Array([Vector3.ZERO, Vector3(0, -l, 0)]), wire, 6)
	if flat:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -l, 0)))
		k.lathe(key, PackedVector2Array([V(0.0, -r * 0.24), V(r * 0.55, -r * 0.20), V(r * 0.95, -r * 0.05), V(r, 0.0), V(r * 0.95, r * 0.05), V(r * 0.55, r * 0.20), V(0.0, r * 0.24)]), 30)
		k.pop()
	else:
		k.ball(key, Vector3(0, -l, 0), r, 18)
	k.tube("m.brass", PackedVector3Array([Vector3(0, -l - r * 0.9, 0), Vector3(0, -l - r * 1.55, 0)]), 0.004, 6, true)


## a small lamp, one to a clock: a saucer of brass to throw it back, a cup no larger than a thimble. On a wall, toward +z; out: nobody has filled this one
static func wick(k: Kit, xf: Transform3D, out := false) -> void:
	if not k.has_part("hr_wick"):
		var p := k.part("hr_wick", 45.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.048, 0.0)))
		p.lathe("hr.brass", PackedVector2Array([V(0.0, 0.002), V(0.036, 0.004), V(0.060, 0.012), V(0.068, 0.026), V(0.066, 0.028), V(0.058, 0.018), V(0.034, 0.010), V(0.0, 0.008)]), 22)
		p.pop()
		p.tube("hr.brass", Kit.bend(PackedVector3Array([Vector3(0, 0.020, 0.008), Vector3(0, -0.012, 0.026), Vector3(0, -0.006, 0.060)]), 0.014, 4), 0.0034, 6)
		p.lathe_at("hr.brass", V(0.0, 0.060), PackedVector2Array([V(0.0, -0.006), V(0.009, -0.006), V(0.017, 0.004), V(0.0195, 0.018), V(0.0175, 0.018), V(0.0155, 0.011)]), 14)
		p.lathe_at("m.days", V(0.0, 0.060), PackedVector2Array([V(0.0168, 0.0125), V(0.0, 0.0145)]), 12)
	k.push(xf)
	k.put("hr_wick", Transform3D.IDENTITY)
	if not out:
		k.put(P.flame(k, 0.016, 0.052), k.at(Vector3(0, 0.012, 0.060)))
		WICKS.append([k.xf * Vector3(0, 0.055, 0.29), k.xf.basis.z.normalized()])
	k.pop()


## a clock's card: its number, what is said of it, and who has set it right. On a wall or a post, its middle at the origin, toward +z (stick: on a stick of its own, so high); lamp: where from
## there the clock's lamp is, NONE for a clock that has another light or wants none
static func card(k: Kit, n: int, xf: Transform3D, stick := 0.0, lamp := Vector3(0, 0.150, 0)) -> void:
	k.push(xf)
	if stick > 0.5 and lamp != NONE:      # (the stick goes on behind the card and carries it)
		k.tube("m.iron", PackedVector3Array([Vector3(0, stick - 0.06, 0.0), Vector3(0, stick + 0.10, -0.062), Vector3(0, stick + 0.20, -0.066)]), 0.005, 6, true)
		wick(k, k.at(Vector3(0, stick + 0.155, -0.060)))
	elif stick == 0.0 and lamp != NONE:
		wick(k, k.at(Vector3(lamp.x, lamp.y, 0.0)))
	if stick > 0.0:
		k.lathe("m.iron", PackedVector2Array([V(0.085, 0.0), V(0.085, 0.012), V(0.012, 0.022), V(0.0, 0.022)]), 14)
		k.tube("m.iron", PackedVector3Array([Vector3(0, 0.012, 0), Vector3(0, stick - 0.05, 0), Vector3(0, stick + 0.02, 0.012)]), 0.006, 6)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0, stick, 0.012)))
	var w := 0.055
	var h := 0.080
	k.bx("hr.old", -w - 0.006, -h - 0.006, -0.008, w + 0.006, h + 0.006, 0.0, 0.002, "n")
	M.q4(k, "hr.card", [Vector3(-w, -h, 0.003), Vector3(w, -h, 0.003), Vector3(w, h, 0.003), Vector3(-w, h, 0.003)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [Vector2(n + 0.002, 1), Vector2(n + 0.998, 1), Vector2(n + 0.998, 0), Vector2(n + 0.002, 0)])
	k.ball("m.brass", Vector3(0, h - 0.0065, 0.003), 0.0032, 6)
	if stick > 0.0:
		k.pop()
	k.pop()


## one of the small things that lie about (part)
static func ware(k: Kit, id: String) -> String:
	var nm := "hr_w_" + id
	if not k.has_part(nm):
		Wares.draw(id, k.part(nm, 30.0))
	return nm


## a toothed wheel in the plane that faces +z
static func gear(k: Kit, key: String, c: Vector3, r: float, teeth: int, d := 0.010, spokes := 5) -> void:
	var p := PackedVector2Array()
	for j in teeth:
		for q: Array in [[0.0, 0.90], [0.18, 1.0], [0.46, 1.0], [0.64, 0.90]]:
			var a := TAU * (j + float(q[0])) / teeth
			p.append(V(cos(a), sin(a)) * r * float(q[1]))
	k.push(Transform3D(Basis.IDENTITY, c))
	if r > 0.06:
		# (its rim, and spokes: a wheel nobody has lightened is a lid)
		var n := p.size()
		for j in n:
			var a := p[j]
			var b := p[(j + 1) % n]
			var ia := a.normalized() * r * 0.76
			var ib := b.normalized() * r * 0.76
			for e: float in [0.0, d]:
				k.face(key, PackedVector3Array([Vector3(a.x, a.y, e), Vector3(b.x, b.y, e), Vector3(ib.x, ib.y, e), Vector3(ia.x, ia.y, e)]), Vector3(0, 0, 1.0 if e > 0.0 else -1.0))
			var m := (a + b) * 0.5
			k.face(key, PackedVector3Array([Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b.x, b.y, d), Vector3(a.x, a.y, d)]), Vector3(m.x, m.y, 0))
			k.face(key, PackedVector3Array([Vector3(ia.x, ia.y, 0), Vector3(ib.x, ib.y, 0), Vector3(ib.x, ib.y, d), Vector3(ia.x, ia.y, d)]), -Vector3(m.x, m.y, 0))
		for j in spokes:
			k.push(Transform3D(Basis(Vector3.BACK, TAU * j / spokes), Vector3.ZERO))
			k.bx(key, r * 0.10, -r * 0.05, d * 0.15, r * 0.80, r * 0.05, d * 0.85)
			k.pop()
		k.lathe_z(key, Vector3.ZERO, r * 0.17, d, 14)
	else:
		P.slab(k, key, p, 0.0, d)
	k.pop()


# ------------------------------------------------------------------ building it
static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(10.9, 0.1, -9.7), PI * 0.5 + 0.20])
	z.set_meta("swing", [])
	z.set_meta("hands", [])
	z.set_meta("ticks_at", [])
	WICKS.clear()
	_hall(k, m, z)
	_roof(k)
	_clocks(k, m, z)
	_middle(k, m, z)
	_round_it(k, z)
	_observatory(k, m, z)
	_east(k, m, z)
	_west(k, m, z)
	_watch(k, m, z)
	_go(z)
	_light(k, m, z)


# ------------------------------------------------------------------ the hall: its floor and its walls
static func _hall(k: Kit, m: RefCounted, z: Variant) -> void:
	# boards that lie round the middle as the beams do: a piece of floor to every piece of ceiling
	for q: Array in panels(0.0, 0.0, AP):
		var pts: PackedVector3Array = q[0]
		var e: Vector3 = q[1]
		var out: Vector3 = q[2]
		_lay(k, "hr.floor", pts, Vector3.UP, e, out)
	for j in 8:      # (inside the ring: eight wedges that meet under the table)
		var a := 45.0 * j
		var e := S.pol(1.0, a + 90.0)
		_lay(k, "hr.floor", PackedVector3Array([pol(C, a, 0.0), pol(C, a - 22.5, AP / TURN), pol(C, a + 22.5, AP / TURN)]), Vector3.UP, e, S.pol(1.0, a))
	k.sol_floor(R(-15.2, -18.6, 12.8, 8.0), 0.0, 0.5)
	var mid := Vector2(0, -5)
	var o := {"revkey": "hr.lime", "sillkey": "m.hone"}
	# north: four bays as deep as the wall is thick, and a window at the back of each
	var ops: Array = []
	for x: float in BAYS:
		ops.append({"s": x - (-HX), "w": 2.9, "h": 6.05, "rise": 1.85, "deep": 2.70, "nosill": true})
	M.wall(k, "hr.lime", M.Flat.new(V(-HX, HN), V(HX, HN), mid), 2.70, 0.0, HEAD, ops, o)
	for x: float in BAYS:
		_bay(k, z, V(x, HN), V(1, 0), V(0, -1), 2.70, x == BAYS[1])
	# west: the way out to the roof, and two bays more
	var w := M.Flat.new(V(-HX, HS), V(-HX, HN), mid)
	M.wall(k, "hr.lime", w, 2.95, 0.0, HEAD, [{"s": HS + 9.0, "w": 1.2, "h": 2.4, "rise": 1.15, "deep": 2.95}, {"s": HS + 5.0, "w": 2.9, "h": 6.05, "rise": 1.85, "deep": 2.95, "nosill": true}, {"s": HS + 0.08, "w": 2.9, "h": 6.05, "rise": 1.85, "deep": 2.95, "nosill": true}], o)
	for zz: float in [-5.0, -0.08]:
		_bay(k, z, V(-HX, zz), V(0, -1), V(-1, 0), 2.95, false)
	# east: the stair is behind it; south of the stair one bay
	M.wall(k, "hr.lime", M.Flat.new(V(HX, HN), V(HX, -2.3), mid), 0.8, 0.0, HEAD, [{"s": -9.6 - HN, "w": 1.6, "h": 2.6, "rise": 1.5, "trim": ["m.hone", 0.15, 0.04]}], o)
	M.wall(k, "hr.lime", M.Flat.new(V(HX, -2.3), V(HX, HS), mid), 2.95, 0.0, HEAD, [{"s": 2.3 - 0.08, "w": 2.9, "h": 6.05, "rise": 1.85, "deep": 2.95, "nosill": true}], o)
	_bay(k, z, V(HX, -0.08), V(0, 1), V(1, 0), 2.95, false)
	# south: closed. Behind the door they need it dark
	M.wall(k, "hr.lime", M.Flat.new(V(HX, HS), V(-HX, HS), mid), 2.94, 0.0, HEAD, [{"s": HX, "w": 1.2, "h": 2.3, "rise": 1.1, "deep": 2.94, "trim": ["m.hone", 0.13, 0.04]},
		{"s": HX, "w": 2.0 * EAR, "h": 2.0 * EAR, "y": EARY - EAR, "head": "flat", "deep": 0.004, "shut": true, "nosill": true}], o)
	_ear(k)
	# a line of red round every arch, and a thinner one outside it
	var bay := {"w": 2.9, "h": 6.05, "rise": 1.85}
	for q: Array in [[M.Flat.new(V(-HX, HN), V(HX, HN), mid), [BAYS[0] + HX, BAYS[1] + HX, BAYS[2] + HX, BAYS[3] + HX]], [w, [HS + 5.0, HS + 0.08]], [M.Flat.new(V(HX, -2.3), V(HX, HS), mid), [2.3 - 0.08]]]:
		for at: float in q[1]:
			bay["s"] = at
			M.band(k, "hr.oxide", q[0], bay, 0.100, 0.150, -0.0024, 0.0, false, 0.28)
			M.band(k, "hr.oxide", q[0], bay, 0.182, 0.196, -0.0024, 0.0, false, 0.28)
	for run: Array in [[M.Flat.new(V(-HX, HN), V(HX, HN), mid), _gaps(ops)], [w, [V(HS + 9.0 - 0.60, HS + 9.0 + 0.60), V(HS + 5.0 - 1.45, HS + 5.0 + 1.45), V(HS + 0.08 - 1.45, HS + 0.08 + 1.45)]],
			[M.Flat.new(V(HX, HN), V(HX, HS), mid), [V(6.0 - 0.95, 6.0 + 0.95), V(15.52 - 1.45, 15.52 + 1.45)]], [M.Flat.new(V(HX, HS), V(-HX, HS), mid), [V(HX - 0.73, HX + 0.73)]]]:
		P.mould(k, "hr.old", run[0], 0.0, PackedVector2Array([V(0.030, 0.0), V(0.030, 0.24), V(0.012, 0.275), V(0.0, 0.275)]), run[1])
		P.mould(k, "hr.beamo", run[0], HEAD - 0.24, PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.11, 0.05), V(0.11, 0.05), V(0.11, 0.24), V(0.0, 0.24)]))
	P.door(z, "hou.in", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(12.8, 0.0, -9.6)), 1.6, 2.6, {"rise": 1.5, "key": "m.lacr"})
	P.door(z, "hou.bees", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-12.8, 0.0, -9.0)), 1.2, 2.4, {"rise": 1.15, "one": true, "draw": func(q: Kit, w_: float, h_: float) -> void: leaf(q, w_, h_, 1.15, "hr.old")})
	P.door(z, "hou.dark", Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 7.2)), 1.2, 2.3, {"rise": 1.1, "one": true, "draw": func(q: Kit, w_: float, h_: float) -> void: leaf(q, w_, h_, 1.1, "hr.old")})


## THE EAR. Beyond this wall they work in the dark and have to know what time it is. Over the door the wall is hollow like the mouth of a horn, wider than anybody is broad, and goes in until it is as
## narrow as a wrist: what forty clocks say in here can be heard at its other end, where there is a cup for it (_ear_end)
const EAR := 0.98
const EARY := 4.35

static func _ear(k: Kit) -> void:
	k.push(to(0.0, EARY, HS, 0.0))
	for j in 64:      # (the wall, from the square the mason has left to the round)
		var a := TAU * j / 64.0
		var b := TAU * (j + 1) / 64.0
		var y := EAR if sin((a + b) * 0.5) > 0.0 else -EAR
		k.face("hr.lime", PackedVector3Array([Vector3(cos(a) * EAR, y, 0), Vector3(cos(b) * EAR, y, 0), Vector3(cos(b) * EAR, sin(b) * EAR, 0), Vector3(cos(a) * EAR, sin(a) * EAR, 0)]), Vector3.BACK)
	var inner := func(t: float) -> float: return 0.062 + (EAR - 0.062) * pow(1.0 - t, 2.3)
	var prof := PackedVector2Array()
	for j in 23:
		var t := pow(j / 22.0, 1.25)
		prof.append(V(inner.call(t), -2.92 * t))
	hoop(k, "hr.horn", Vector3.ZERO, prof, 64)
	hoop(k, "hr.brass", Vector3.ZERO, PackedVector2Array([V(EAR + 0.060, 0.0), V(EAR + 0.060, 0.014), V(EAR + 0.036, 0.034), V(EAR + 0.006, 0.034), V(EAR - 0.014, 0.016), V(EAR - 0.020, -0.012)]), 64)
	for j in 8:      # (eight sheets of it, and where one is riveted on the next)
		var a := TAU * (j + 0.5) / 8.0
		var pts := PackedVector3Array()
		for c in 12:
			var t := 0.86 * c / 11.0
			var r: float = (inner.call(t) as float) - 0.003
			pts.append(Vector3(cos(a) * r, sin(a) * r, -2.92 * t))
			if c > 0 and c < 10:
				k.ball("hr.brass", Vector3(cos(a + 0.034) * r, sin(a + 0.034) * r, -2.92 * t), 0.0085, 6)
		k.tube("hr.brass", pts, 0.0045, 5)
	k.lathe_z("hr.far", Vector3(0, 0, -2.915), 0.064, 0.001, 14)
	k.pop()


## its other end: a cup, and a stopper on a chain for when it is too much
static func _ear_end(k: Kit) -> void:
	k.push(to(0.0, EARY, NW, 180.0))
	hoop(k, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.165, 0.0), V(0.165, 0.010), V(0.105, 0.022), V(0.066, 0.052), V(0.060, 0.155), V(0.088, 0.194), V(0.108, 0.206), V(0.105, 0.211), V(0.084, 0.200), V(0.053, 0.158), V(0.050, 0.02)]), 32)
	k.lathe_z("m.black", Vector3(0, 0, 0.02), 0.052, 0.001, 14)
	k.tube("m.iron", _sag(Vector3(0.135, -0.05, 0.012), Vector3(0.150, -0.27, 0.030), 0.03), 0.0025, 5)
	k.lathe_at("hr.old", V(0.150, 0.030), PackedVector2Array([V(0.0, -0.375), V(0.024, -0.372), V(0.030, -0.310), V(0.040, -0.304), V(0.040, -0.286), V(0.014, -0.276), V(0.0, -0.272)]), 14)
	k.pop()


## WHAT DRIVES THEM. A clock of this kind is a stone that is let down slowly. From the clock a cord goes up to a wheel under the wall's beam, over to a second one and down to its stone, and the stone
## has eight marks to go past, one a day. One sees by them how long it is since somebody was here with the crank
const FALL := 6.12

static func _stone(q: Kit, kind: int) -> void:
	if kind == 0:
		q.prism("m.gran", Kit.cruci(0.098, 0.098, 2, 0.030), -0.52, -0.10, {"bot": true})
		q.prism("m.iron", Kit.cruci(0.101, 0.101, 2, 0.031), -0.22, -0.185, {"bot": true})
	elif kind == 1:
		q.lathe("hr.brass", PackedVector2Array([V(0.0, -0.47), V(0.080, -0.47), V(0.088, -0.462), V(0.088, -0.13), V(0.080, -0.118), V(0.022, -0.095), V(0.014, -0.05), V(0.0, -0.05)]), 26)
	else:
		q.ball("m.gran", Vector3(0, -0.33, 0), 0.150, 16, 1.18)
		for j in 7:
			var pts := PackedVector3Array()
			for c in 11:
				var a := lerpf(-0.5 * PI, 0.5 * PI, c / 10.0)
				var tw := TAU * j / 7.0 + 0.55 * a
				pts.append(Vector3(cos(tw) * cos(a) * 0.154, -0.33 + sin(a) * 0.182, sin(tw) * cos(a) * 0.154))
			q.tube("m.rope", pts, 0.0045, 5)
		q.tube("m.rope", PackedVector3Array([Vector3(0, -0.155, 0), Vector3(0, -0.05, 0)]), PackedFloat32Array([0.022, 0.012]), 7)
	hoop(q, "m.iron", Vector3(0, -0.032, 0), PackedVector2Array([V(0.034, -0.006), V(0.034, 0.006), V(0.022, 0.006), V(0.022, -0.006), V(0.034, -0.006)]), 16)
	if kind == 0:
		q.tube("m.iron", PackedVector3Array([Vector3(0, -0.105, 0), Vector3(0, -0.055, 0)]), 0.010, 6)


static func _falls(k: Kit, z: Variant) -> void:
	var p := k.part("hr_sheave", 60.0)
	p.bx("m.iron", -0.034, -0.105, 0.0, 0.034, 0.105, 0.010, 0.003, "n")
	p.bx("m.iron", -0.013, -0.013, 0.008, 0.013, 0.013, 0.150, 0.002, "n")
	hoop(p, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.0, 0.098), V(0.074, 0.098), V(0.074, 0.104), V(0.062, 0.110), V(0.062, 0.122), V(0.074, 0.128), V(0.074, 0.134), V(0.0, 0.134)]), 24)
	var list: Array = []
	var cord := func(nm: String) -> Node3D:
		var c := Kit.new()
		c.tube("m.rope", PackedVector3Array([Vector3.ZERO, Vector3(0, 1, 0)]), 0.0062, 6)
		return z.mover(nm, c)
	# number 2, number 28, the stars of number 30: [which wall, where its cord leaves the clock, where its stone comes down, the last mark, what it is, how many days ago]
	for q: Array in [[to(4.63, 0.0, HN, 180.0), V(0.0, 2.60), -0.64, 0.98, 0, 2.3], [to(-HX, 0.0, -11.05, 90.0), V(0.0, 3.00), -0.90, 1.92, 1, 5.7], [to(-7.62, 0.0, HS, 0.0), V(0.0, 3.13), 1.08, 0.82, 2, 4.1]]:
		var x0 := (q[1] as Vector2).x
		var x1: float = q[2]
		var sg := signf(x1 - x0)
		k.push(q[0])
		for x: float in [x0 + sg * 0.068, x1 - sg * 0.068]:
			k.put("hr_sheave", k.at(Vector3(x, FALL, 0.0)))
		k.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(x0, (q[1] as Vector2).y - 0.03, 0.05), Vector3(x0, FALL - 0.5, 0.116), Vector3(x0, FALL + 0.068, 0.116), Vector3(x1, FALL + 0.068, 0.116), Vector3(x1, FALL, 0.116)]), 0.064, 5), 0.0062, 6)
		for j in 9:
			var y := lerpf(FALL - 0.45, q[3], j / 8.0)
			k.bx("hr.oxide", x1 + 0.155 if sg > 0.0 else x1 - (0.265 if j % 8 == 0 else 0.225), y - 0.006, 0.0, x1 + (0.265 if j % 8 == 0 else 0.225) if sg > 0.0 else x1 - 0.155, y + 0.006, 0.0024, 0.0, "newtb")
		k.pop()
		var s := Kit.new()
		_stone(s, q[4])
		list.append([z.mover("Fall_%d" % list.size(), s), [[cord.call("Cord_%d" % list.size()), x1, x1]], q[0], x1, FALL - 0.45, q[3], q[5], -9.0])
	# the two of number 17 hang on one cord, and there is one stone for both
	var pr := to(3.12, 0.0, HS, 0.0)
	k.push(pr)
	for e: float in [-1.0, 1.0]:
		k.put("hr_sheave", k.at(Vector3(e * 0.242, FALL, 0.0)))
		k.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(e * 0.31, 2.74, 0.07), Vector3(e * 0.31, FALL - 0.5, 0.116), Vector3(e * 0.31, FALL + 0.068, 0.116), Vector3(e * 0.174, FALL + 0.068, 0.116), Vector3(e * 0.172, FALL, 0.116)]), 0.064, 5), 0.0062, 6)
	for j in 9:
		var y := lerpf(FALL - 0.60, 3.72, j / 8.0)
		k.bx("hr.oxide", 0.42, y - 0.006, 0.0, 0.53 if j % 8 == 0 else 0.49, y + 0.006, 0.0024, 0.0, "newtb")
	k.pop()
	var s2 := Kit.new()
	_stone(s2, 1)
	hoop(s2, "hr.old", Vector3(0, 0.055, 0), PackedVector2Array([V(0.0, -0.016), V(0.070, -0.016), V(0.062, -0.005), V(0.062, 0.005), V(0.070, 0.016), V(0.0, 0.016)]), 22)
	s2.bx("m.iron", -0.014, -0.03, 0.018, 0.014, 0.075, 0.024, 0.0, "")
	list.append([z.mover("Fall_17", s2), [[cord.call("Cord_17a"), -0.172, -0.066], [cord.call("Cord_17b"), 0.172, 0.066]], pr, 0.0, FALL - 0.60, 3.72, 6.6, -9.0])
	z.set_meta("falls", list)
	# number 36 has been asked to stop: its wheels have nothing to do, and its stone stands on the floor with the cord laid on it
	k.push(to(0.0, 0.0, HN, 180.0))
	for x: float in [0.0, -0.50]:
		k.put("hr_sheave", k.at(Vector3(x, FALL, 0.0)))
	k.push(k.at(Vector3(-0.46, 0.52, 0.22), 0.2))
	_stone(k, 0)
	for c in 3:
		var ring := PackedVector3Array()
		for j in 19:
			var a := TAU * j / 18.0
			ring.append(Vector3(cos(a) * (0.066 + 0.006 * c), -0.092 + 0.012 * c, sin(a) * (0.066 - 0.004 * c)))
		k.tube("m.rope", ring, 0.0062, 5)
	k.pop()
	k.sol_cyl(Vector3(-0.46, 0, 0.22), 0.12, 0.52)
	k.pop()
	# ... and so have number 13's
	k.push(to(12.0, 0.0, 3.35, 270.0))
	for x: float in [0.0, 0.62]:
		k.put("hr_sheave", k.at(Vector3(x, FALL, 0.0)))
	k.pop()


## where the stones are today
static func _fall_to(z: Variant, day: float) -> void:
	for q: Array in z.get_meta("falls", []):
		var y := lerpf(float(q[4]), float(q[5]), fposmod((day + float(q[6])) / 8.0, 1.0))
		if absf(y - float(q[7])) < 0.004:
			continue
		q[7] = y
		var at: Transform3D = q[2]
		(q[0] as Node3D).transform = at * Transform3D(Basis.IDENTITY, Vector3(q[3], y, 0.116))
		for c: Array in q[1]:
			var a := Vector3(c[1], FALL, 0.116)
			var b := Vector3(c[2], y + (0.055 if absf(float(c[2]) - float(q[3])) > 0.01 else -0.01), 0.116)
			(c[0] as Node3D).transform = at * Transform3D(Basis(Vector3.RIGHT, a - b, Vector3.BACK), b)


## WINDOWS. What the house's outside has where mine are, frames with paper in them under small roofs of their own, is there for whoever stands outside. While one is in the room behind them they are
## away, and one sees out. (the outside is a zone whose ticks do not run, and all its windows of one size are one part)
static func _see_out(z: Variant) -> void:
	var host: Node = z.host
	var st := {"in": -1, "got": []}
	var rooms: Array[AABB] = [AABB(Vector3(-15.0, -1.0, -18.9), Vector3(30.0, 19.0, 26.4)), AABB(Vector3(-4.7, -1.0, 7.5), Vector3(9.4, 17.0, 9.8)), AABB(Vector3(WC.x - 4.45, -1.0, WC.y - 4.45), Vector3(8.9, 20.0, 8.9))]
	var walls: Array[AABB] = [AABB(Vector3(-16.6, 0.5, -20.2), Vector3(33.2, 7.0, 30.4)), AABB(Vector3.ZERO, Vector3.ZERO), AABB(Vector3(WC.x - 6.5, -9.0, WC.y - 6.5), Vector3(13.0, 27.0, 13.0))]
	var put := func(r: int) -> void:
		for q: Array in st["got"]:
			var gone := int(q[0]) == r
			if q.size() == 2:
				(q[1] as Node3D).visible = not gone
			else:
				var xf: Transform3D = q[3]
				(q[1] as MultiMesh).set_instance_transform(q[2], xf.scaled_local(Vector3.ONE * 0.0005) if gone else xf)
		st["in"] = r
	z.tick(func(_dt: float) -> void:
		var e: Vector3 = (host.call("eye_feet") as Vector3) - O
		var r := -1
		for j in 3:
			if rooms[j].has_point(e):
				r = j
		if r == int(st["in"]):
			return
		var out: Node = host.get("out")
		if out == null:
			return
		if (st["got"] as Array).is_empty():
			for c: Node in out.get_children():
				if not (c is MultiMeshInstance3D):
					continue
				if str(c.name).begins_with("P_of_rib_0_1464"):      # (the ribs of the house's own cone over the telescope, across my slot)
					(st["got"] as Array).append([1, c])
				elif str(c.name).begins_with("P_of_win_"):
					var mm := (c as MultiMeshInstance3D).multimesh
					for j in mm.instance_count:
						var xf := mm.get_instance_transform(j)
						var p := (c as Node3D).global_transform * xf.origin - O
						for w in 3:
							if walls[w].has_point(p):
								(st["got"] as Array).append([w, mm, j, xf])
		put.call(r))
	(z as Node3D).visibility_changed.connect(func() -> void:
		if not (z as Node3D).is_visible_in_tree() and int(st["in"]) >= 0:
			put.call(-1))


static func _gaps(ops: Array) -> Array:
	var g: Array = []
	for op: Dictionary in ops:
		g.append(V(float(op["s"]) - float(op["w"]) * 0.5, float(op["s"]) + float(op["w"]) * 0.5))
	return g


## the back of a bay: a window as large as the outside has it, its glass in lead; the bay's own floor is of stone, since what is wet or on fire stands in there. `way`: where the
## bay goes; shut: it has a shutter with a hole in it
static func _bay(k: Kit, z: Variant, at: Vector2, along: Vector2, way: Vector2, deep: float, shut: bool) -> void:
	var b := at + way * deep
	var run := M.Flat.new(b - along * 1.56, b + along * 1.56, at)
	var op := {"s": 1.56, "w": 2.34, "h": 3.95, "y": 2.05, "rise": 1.45, "deep": 0.22, "shut": true, "fill": "glass", "fill_d": 0.17, "net": "x.quarry", "net_d": 0.155, "trim": ["hr.beamo", 0.11, 0.05, true]}
	M.wall(k, "hr.lime", run, 0.22, 0.0, 6.2, [op], {"revkey": "hr.lime", "sillkey": "hr.beamo", "back": true})
	var s := R(minf(at.x - absf(along.x) * 1.45, b.x - absf(along.x) * 1.45), minf(at.y - absf(along.y) * 1.45, b.y - absf(along.y) * 1.45), maxf(at.x + absf(along.x) * 1.45, b.x + absf(along.x) * 1.45), maxf(at.y + absf(along.y) * 1.45, b.y + absf(along.y) * 1.45))
	k.flat("f.flag", s, 0.012)
	if shut:
		_noon(k, z, at, deep)


## one leaf that fills a parabola by itself (P.door's `draw`)
static func leaf(q: Kit, w: float, h: float, rise: float, key: String, strap := "m.iron") -> void:
	var hd := func(x: float) -> float: return h - 0.012 - rise * pow(clampf((x - w * 0.5) / (w * 0.5), -1.0, 1.0), 2.0)
	var n := maxi(3, roundi(w / 0.19))
	for j in n:
		var a := w * j / n + 0.002
		var b := w * (j + 1) / n - 0.002
		var pl := PackedVector2Array([V(a, 0.004), V(b, 0.004)])
		for c in 5:
			var x := lerpf(b, a, c / 4.0)
			pl.append(V(x, hd.call(x)))
		P.slab(q, key, pl, -0.030, 0.030)
		if j > 0:
			P.slab(q, key, PackedVector2Array([V(a - 0.012, 0.01), V(a + 0.008, 0.01), V(a + 0.008, (hd.call(a) as float) - 0.02), V(a - 0.012, (hd.call(a) as float) - 0.02)]), -0.010, 0.010)
	for e: float in [-1.0, 1.0]:
		for y: float in [0.17, (h - rise) * 0.93]:
			q.bx(strap, 0.0, y - 0.030, minf(e * 0.030, e * 0.040), w - 0.16, y + 0.030, maxf(e * 0.030, e * 0.040), 0.003)
			for c in 4:
				q.put(P.stud(q), Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(0.10 + (w - 0.30) * c / 3.0, y, e * 0.040)))
		q.put(P.pull(q), Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(w - 0.17, 1.05, e * 0.034)))


# ------------------------------------------------------------------ eight pieces, of floor and of ceiling, between the ring and the walls
## [[its corners, which way the ring runs there, which way is out], ...]: at height yi along the ring and yo along the walls
static func panels(yi: float, yo: float, a: float) -> Array:
	var r := a / TURN
	var c: Array[Vector3] = []
	for j in 8:
		c.append(pol(C, 22.5 + 45.0 * j, r, yi))
	var ne := Vector3(HX, yo, HN)
	var se := Vector3(HX, yo, HS)
	var sw := Vector3(-HX, yo, HS)
	var nw := Vector3(-HX, yo, HN)
	return [
		[PackedVector3Array([c[7], c[0], ne, nw]), Vector3(1, 0, 0), Vector3(0, 0, -1)], [PackedVector3Array([c[0], c[1], ne]), S.pol(1.0, 135.0), S.pol(1.0, 45.0)],
		[PackedVector3Array([c[1], c[2], se, ne]), Vector3(0, 0, 1), Vector3(1, 0, 0)], [PackedVector3Array([c[2], c[3], se]), S.pol(1.0, 225.0), S.pol(1.0, 135.0)],
		[PackedVector3Array([c[3], c[4], sw, se]), Vector3(-1, 0, 0), Vector3(0, 0, 1)], [PackedVector3Array([c[4], c[5], sw]), S.pol(1.0, 315.0), S.pol(1.0, 225.0)],
		[PackedVector3Array([c[5], c[6], nw, sw]), Vector3(0, 0, -1), Vector3(-1, 0, 0)], [PackedVector3Array([c[6], c[7], nw]), S.pol(1.0, 45.0), S.pol(1.0, 315.0)]]


## a flat piece of boards that run along e; UV x along them, y across
static func _lay(k: Kit, key: String, pts: PackedVector3Array, n: Vector3, e: Vector3, out: Vector3, swap := false) -> void:
	var u := func(p: Vector3) -> Vector2:
		var a := p.dot(e)
		var b := (p - Vector3(C.x, 0, C.y)).dot(out)
		return Vector2(b, a) if swap else Vector2(a, b)
	var last := pts[3] if pts.size() > 3 else pts[2]
	M.q4(k, key, [pts[0], pts[1], pts[2], last], [n, n, n, n], [u.call(pts[0]), u.call(pts[1]), u.call(pts[2]), u.call(last)])


## where the line { p . e = s } comes into a flat piece and leaves it
static func _across(pts: PackedVector3Array, e: Vector3, s: float) -> PackedVector3Array:
	var got := PackedVector3Array()
	for j in pts.size():
		var a := pts[j]
		var b := pts[(j + 1) % pts.size()]
		var da := a.dot(e) - s
		var db := b.dot(e) - s
		if (da < 0.0) != (db < 0.0):
			got.append(a.lerp(b, da / (da - db)))
	return got


# ------------------------------------------------------------------ the wood: eight trees, what they carry, and the neck of the glass
static func _roof(k: Kit) -> void:
	for j in 8:
		var a := 22.5 + 45.0 * j
		var p := pol(C, a, RAD)
		k.put(_tree(k, j % 2), Transform3D(Basis(Vector3.UP, -deg_to_rad(a)), p))
		k.sol_cyl(p, 0.25, 4.6)
	# from the ring out to the walls: boards on rafters, and eight hips
	var yi := RING + EACH - 0.03
	for q: Array in panels(yi, HEAD, AP + 0.12):
		var pts: PackedVector3Array = q[0]
		var e: Vector3 = q[1]
		var out: Vector3 = q[2]
		var n := (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
		n = n if n.y < 0.0 else -n
		_lay(k, "hr.boards", pts, n, e, out, true)
		var mid := ((pts[0] + pts[1]) * 0.5).dot(e)
		for i in range(-20, 21):
			var c := _across(pts, e, mid + (i + 0.5) * 0.74)
			if c.size() == 2 and c[0].distance_to(c[1]) > 0.25:
				bar(k, "hr.beam", c[0] + n * 0.075, c[1] + n * 0.075, 0.085, 0.15, {"up": -n, "caps": false, "skip": "t"})
	var b := panels(yi, HEAD, AP + 0.12)
	for j: int in [1, 3, 5, 7]:
		var pts: PackedVector3Array = b[j][0]
		for i in 2:
			bar(k, "hr.beamo", pts[i] + Vector3(0, -0.13, 0), pts[2] + Vector3(0, -0.13, 0), 0.15, 0.24, {"caps": false, "skip": "t"})
	# round on round
	var A := AP
	for n in ROUNDS:
		var y := RING + EACH * n
		var turn := 22.5 * n
		var w := lerpf(0.32, 0.12, float(n) / ROUNDS)
		_round(k, n, A, y, turn, w)
		A *= TURN
	# what it ends in: a lid, a glass with the sand in it, and the hook the slow lamp hangs from
	var r := A / TURN
	k.push(k.at(Vector3(C.x, TOP, C.y)))
	k.flat("hr.old", P._disc(r + 0.1, 8), 0.02, false)
	k.lathe("hr.brass", PackedVector2Array([V(0.0, -0.62), V(0.012, -0.61), V(0.020, -0.52), V(0.085, -0.40), V(0.22, -0.30), V(0.24, -0.26), V(0.24, 0.02)]), 28)
	k.lathe("hr.brass", PackedVector2Array([V(0.30, -0.15), V(0.33, -0.15), V(0.33, -0.10), V(0.30, -0.10), V(0.30, -0.15)]), 28)
	for j in 4:
		k.push(Transform3D(Basis(Vector3.UP, TAU * (j + 0.5) / 4.0), Vector3.ZERO))
		k.bx("hr.old", 0.28, -0.20, -0.045, r + 0.1, -0.05, 0.045, 0.01)
		k.pop()
	k.pop()


## one ring of eight beams, seen from below and from within, and the eight papers between it and the next. A: from the middle to the middle of its beams
static func _round(k: Kit, n: int, A: float, y: float, turn: float, w: float) -> void:
	var y1 := y + EACH
	var ch := 0.035 if n < 12 else 0.018
	var wd: String = "hr.beam" if n % 7 != 3 else "hr.beamo"
	for j in 8:
		var a := turn + 45.0 * j
		var line := func(q: float, yy: float, e: float) -> Vector3: return pol(C, a + e * 22.5, (A + q) / TURN, yy)
		var m := S.pol(1.0, a)
		var L := (A * 2.0) * tan(deg_to_rad(22.5))
		var on := fposmod(n * 2.3 + j * 1.1, 5.0)
		var h := w * 0.5
		# its foot, its edge, and the side of it that looks at the middle; and of the first one the side that looks at the walls
		var sides: Array = [[h, y, -h + ch, y, Vector3.DOWN], [-h + ch, y, -h, y + ch, (Vector3.DOWN - m)], [-h, y + ch, -h, y1, -m]]
		if n == 0:
			sides.append([h, y1, h, y, m])
		for f: Array in sides:
			var nn := (f[4] as Vector3).normalized()
			var hh := V(f[0], f[1]).distance_to(V(f[2], f[3]))
			M.q4(k, wd, [line.call(f[0], f[1], -1.0), line.call(f[0], f[1], 1.0), line.call(f[2], f[3], 1.0), line.call(f[2], f[3], -1.0)], [nn, nn, nn, nn], [V(on, on), V(on, on + L), V(on + hh, on + L), V(on + hh, on)])
		if n < ROUNDS - 1:
			# the paper: from this ring's corner to the middles of the two beams that meet there
			var c := a + 22.5
			var yy := y1 + 0.045
			var R0 := (A + w * 0.4) / TURN
			var tri := [pol(C, c, R0, yy), pol(C, c - 22.5, A, yy), pol(C, c + 22.5, A, yy)]
			M.q4(k, "hr.lights", [tri[1], tri[2], tri[0], tri[0]], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(n + 0.03, 1.0), V(n + 0.97, 1.0), V(n + 0.5, 0.0), V(n + 0.5, 0.0)])
			if n < 9:      # (a batten down the middle of each, as long as they are large)
				bar(k, "hr.old", pol(C, c, R0, yy - 0.02), pol(C, c, A * TURN, yy - 0.02), 0.035, 0.035, {"caps": false, "skip": "t"})
	# where the next one's corners rest: eight pegs through both
	if n < 10:
		for j in 8:
			var p := pol(C, turn + 45.0 * j, A - w * 0.5 - 0.004, y + EACH * 0.52)
			k.push(Transform3D(Basis(Vector3.UP, P.face(turn + 45.0 * j + 180.0)), p))
			k.lathe_z("hr.old", Vector3.ZERO, 0.034 - 0.0016 * n, 0.022, 10)
			k.pop()


## a tree, without its bark (part): its middle at the origin, -z away from the middle of the room. Two boughs go up under the ring, one out under the hip, and a stump has been left
## for hanging things on
static func _tree(k: Kit, which: int) -> String:
	var nm := "hr_tree%d" % which
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var s := 1.0 if which == 0 else -1.0
	var pts := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 15:
		var t := j / 14.0
		pts.append(Vector3(s * 0.045 * sin(t * 5.2 + 0.5) * t * (1.0 - t) * 4.0, RING * t + 0.02, 0.05 * sin(t * 4.1) * (1.0 - t) * t * 4.0))
		rr.append(lerpf(0.215, 0.150, t) + 0.085 * exp(-t * 16.0) + 0.050 * exp(-pow((t - 0.62) * 9.0, 2.0)) + 0.05 * smoothstep(0.93, 1.0, t))
	p.tube("hr.tree", pts, rr, 14)
	var bough := func(a: Vector3, c: Vector3, b: Vector3, r0: float, r1: float, cap: bool) -> void:
		var q := PackedVector3Array()
		var w := PackedFloat32Array()
		for j in 11:
			var t := j / 10.0
			q.append(a.lerp(c, t).lerp(c.lerp(b, t), t))
			w.append(lerpf(r0, r1, pow(t, 0.7)))
		p.tube("hr.tree", q, w, 10, cap)
	for e: float in [-1.0, 1.0]:
		var y0 := 2.95 + 0.28 * e * s
		var L := 1.75 - 0.22 * e * s
		bough.call(Vector3(e * 0.05, y0, 0.0), Vector3(e * 0.62, y0 + 0.75, 0.20), Vector3(e * 0.9239 * L, RING + 0.03, 0.3827 * L), 0.125, 0.070, false)
	bough.call(Vector3(0, 3.30, -0.04), Vector3(s * 0.06, 4.35, -0.95), Vector3(0, RING + 0.55, -2.05), 0.120, 0.065, false)
	bough.call(Vector3(0, 3.42, 0.05), Vector3(0, 3.52, 0.32), Vector3(s * -0.05, 3.76, 0.60), 0.060, 0.036, true)
	p.lathe("m.gran", PackedVector2Array([V(0.36, 0.0), V(0.36, 0.07), V(0.34, 0.095), V(0.24, 0.12)]), 14)
	return nm


# ------------------------------------------------------------------ what goes
## where something stands, its front toward an azimuth
static func to(x: float, y: float, z: float, az: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, P.face(az)), Vector3(x, y, z))


## something that swings through its origin, so many degrees either way and so many seconds there and back. o: ax (the line it turns about), p (where in its swing it begins), tick (how
## loud), pitch, hold (Callable -> its period now)
static func swing(z: Variant, nm: String, q: Kit, xf: Transform3D, deg: float, T: float, o := {}) -> Node3D:
	var n: Node3D = z.mover(nm, q, xf)
	(z.get_meta("swing") as Array).append({"n": n, "b": xf.basis, "ax": o.get("ax", Vector3.BACK), "a": deg_to_rad(deg), "w": TAU / T, "p": float(o.get("p", 0.0)), "tick": float(o.get("tick", 0.0)), "pitch": float(o.get("pitch", 1.0)), "at": xf.origin, "was": 0})
	return n


## a hand that goes round to the left once in so many hours; off: by how much it is ahead of the house; step: it jumps, so many times in an hour
static func hands(z: Variant, nm: String, q: Kit, xf: Transform3D, per: float, off := 0.0, step := 0.0, sg := 1.0) -> Node3D:
	var n: Node3D = z.mover(nm, q, xf)
	(z.get_meta("hands") as Array).append({"n": n, "b": xf.basis, "per": per, "off": off, "step": step, "sg": sg})
	return n


## a face a day long, its rim, a long hand and a short one; at the origin of `xf`, toward +z
static func face_of(k: Kit, z: Variant, nm: String, xf: Transform3D, id: int, r: float, o := {}) -> void:
	k.push(xf)
	disc(k, "hr.dial", id, Vector3.ZERO, r)
	rim(k, o.get("rim", "hr.brass"), Vector3.ZERO, r, r * float(o.get("wide", 0.10)), float(o.get("deep", 0.03)))
	k.pop()
	var hk: String = o.get("hand", "m.lack")
	var a := Kit.new()
	hand(a, hk, r * 0.60, r * 0.055, 0.24, 0.006)
	var b := Kit.new()
	hand(b, hk, r * 0.86, r * 0.040, 0.20, 0.012)
	if o.has("stopped"):
		for q: Array in [[a, (float(o["stopped"]) - 12.0) / 24.0], [b, fposmod(float(o["stopped"]), 1.0)]]:
			z.mover("%s_%d" % [nm, int(q[0] == b)], q[0], xf * Transform3D(Basis(Vector3.BACK, TAU * float(q[1])), Vector3.ZERO))
		return
	hands(z, nm + "_h", a, xf, 24.0, float(o.get("off", 0.0)))
	if o.get("two", true):
		hands(z, nm + "_m", b, xf, 1.0, float(o.get("off", 0.0)) + 12.0, float(o.get("step", 60.0)))


## a case with a curved outline: rows of [half its width, height, half the width of the hole in its front], d deep, its back at z 0
static func shell(k: Kit, key: String, rows: Array, d: float, inner := "m.black") -> void:
	for j in rows.size() - 1:
		var a: Array = rows[j]
		var c: Array = rows[j + 1]
		var a0: float = a[0]
		var a1: float = a[1]
		var a2: float = a[2]
		var c0: float = c[0]
		var c1: float = c[1]
		var c2: float = c[2]
		var e := V(c1 - a1, a0 - c0).normalized()      # (which way the side looks: out, and up where it draws in)
		var f := V(c1 - a1, a2 - c2).normalized()
		var B := Vector3.BACK
		for s: float in [-1.0, 1.0]:
			M.q4(k, key, [Vector3(s * a2, a1, d), Vector3(s * a0, a1, d), Vector3(s * c0, c1, d), Vector3(s * c2, c1, d)], [B, B, B, B], [V(s * a2, a1), V(s * a0, a1), V(s * c0, c1), V(s * c2, c1)])
			var n := Vector3(s * e.x, e.y, 0)
			M.q4(k, key, [Vector3(s * a0, a1, 0), Vector3(s * a0, a1, d), Vector3(s * c0, c1, d), Vector3(s * c0, c1, 0)], [n, n, n, n], [V(0, a1), V(d, a1), V(d, c1), V(0, c1)])
			if a2 > 0.0 or c2 > 0.0:
				var g := Vector3(-s * f.x, -f.y, 0)
				M.q4(k, key, [Vector3(s * a2, a1, 0.02), Vector3(s * a2, a1, d), Vector3(s * c2, c1, d), Vector3(s * c2, c1, 0.02)], [g, g, g, g], [V(0, a1), V(d, a1), V(d, c1), V(0, c1)])
		if a2 > 0.0 or c2 > 0.0:
			M.q4(k, inner, [Vector3(-a2, a1, 0.02), Vector3(a2, a1, 0.02), Vector3(c2, c1, 0.02), Vector3(-c2, c1, 0.02)], [B, B, B, B], [V(-a2, a1), V(a2, a1), V(c2, c1), V(-c2, c1)])
	var h: Array = rows[rows.size() - 1]
	if float(h[0]) > 0.0:
		k.face(key, PackedVector3Array([Vector3(-h[0], h[1], 0), Vector3(h[0], h[1], 0), Vector3(h[0], h[1], d), Vector3(-h[0], h[1], d)]), Vector3.UP)


## a lamp's small glass with its flame, standing (put)
static func taper(k: Kit, p: Vector3, s := 1.0) -> void:
	P.light_butter(k, p, 0.0, s)


# ------------------------------------------------------------------ the forty
static func _clocks(k: Kit, m: RefCounted, z: Variant) -> void:
	_east_wall(k, m, z)
	_north_side(k, m, z)
	_west_side(k, m, z)
	_south_side(k, m, z)
	_among(k, m, z)
	_falls(k, z)
	_winder(k, to(9.35, 0.0, -6.75, 62.0))


## a plank on two brackets, on what faces +z
static func _shelf(k: Kit, w: float, d := 0.22, key := "hr.old") -> void:
	k.bx(key, -w * 0.5, -0.032, 0.0, w * 0.5, 0.0, d, 0.006)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * w * 0.34, 0, 0)))
		P.slab(k, key, PackedVector2Array([V(0.0, -0.032), V(0.0, -0.20), V(d * 0.25, -0.16), V(d * 0.55, -0.075), V(d * 0.86, -0.032)]), -0.016, 0.016)
		k.pop()


static func _east_wall(k: Kit, m: RefCounted, z: Variant) -> void:
	# 1: right, at Yuni. A tall thing with a body, as they build there: nothing in it is straight
	k.push(to(11.97, 0.0, -7.60, 270.0))
	shell(k, "m.maho", [[0.36, 0.0, 0.0], [0.37, 0.10, 0.0], [0.33, 0.24, 0.0], [0.29, 0.46, 0.0], [0.27, 0.62, 0.045], [0.255, 0.80, 0.115], [0.235, 1.05, 0.130], [0.215, 1.30, 0.110], [0.215, 1.50, 0.060], [0.24, 1.64, 0.0], [0.31, 1.80, 0.0], [0.345, 2.00, 0.0],
		[0.335, 2.18, 0.0], [0.27, 2.33, 0.0], [0.15, 2.44, 0.0], [0.05, 2.52, 0.0]], 0.26)
	k.ball("hr.brass", Vector3(0, 2.56, 0.13), 0.052, 12)
	card(k, 1, k.at(Vector3(-0.50, 1.42, 0.012)))
	k.pop()
	k.sol_box(11.70, 0.0, -7.97, 12.0, 2.5, -7.23)
	face_of(k, z, "Yuni", to(11.705, 1.99, -7.60, 270.0), 0, 0.225, {"off": -0.6667, "hand": "m.lack"})
	var q := Kit.new()
	bob(q, 0.92, "hr.old", "hr.brass", 0.082, true, 0.007)
	swing(z, "Pendulum_1", q, to(11.83, 1.66, -7.60, 270.0), 4.2, TAU * sqrt(0.92 / G), {"tick": 0.6, "pitch": 0.8})
	# 31: belongs to nobody; it goes as whoever stands before it goes
	k.push(to(12.0, 0.0, -5.45, 270.0))
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, 3.92, 0.0), Vector3(0, 3.98, 0.36), Vector3(0, 3.84, 0.62)]), 0.18, 5), 0.016, 8, true)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 3.50, 0.0), Vector3(0, 3.94, 0.34)]), 0.011, 7)
	k.lathe_z("m.iron", Vector3(0, 3.92, 0), 0.06, 0.02, 14)
	k.lathe_z("m.iron", Vector3(0, 3.50, 0), 0.05, 0.02, 14)
	card(k, 31, k.at(Vector3(0.0, 1.42, 0.012)))
	k.bx("hr.old", -0.42, 0.0, 0.30, 0.42, 0.030, 1.62, 0.010, "b")      # (a loose board; whoever stands on it moves a cord)
	k.tube("m.rope", PackedVector3Array([Vector3(0.36, 0.028, 0.34), Vector3(0.36, 0.05, 0.05), Vector3(0.36, 3.30, 0.03), Vector3(0.12, 3.86, 0.10), Vector3(0.02, 3.93, 0.46)]), 0.0045, 5)
	for y: float in [0.9, 2.1, 3.25]:
		k.tube("m.iron", PackedVector3Array([Vector3(0.36, y, -0.01), Vector3(0.36, y, 0.045)]), 0.006, 6, true)
	k.pop()
	q = Kit.new()
	bob(q, 2.72, "m.iron", "hr.brass", 0.125, false, 0.0045)
	var n := swing(z, "Pendulum_31", q, to(12.0, 0.0, -5.45, 270.0) * Transform3D(Basis.IDENTITY, Vector3(0, 3.83, 0.62)), 9.0, TAU * sqrt(2.72 / G), {"tick": 0.35, "pitch": 0.6})
	z.set_meta("pace", n)
	# 9: right twice a day, and has never got over it
	k.push(to(12.0, 0.0, -2.95, 270.0))
	k.bx("m.lacr", -0.62, 0.0, 0.0, 0.62, 0.16, 0.92, 0.012)
	k.bx("m.lacr", -0.48, 0.16, 0.0, 0.48, 0.34, 0.70, 0.012)
	k.bx("m.gilt", -0.625, 0.128, 0.0, 0.625, 0.142, 0.925, 0.0, "nb")
	k.bx("m.gilt", -0.485, 0.306, 0.0, 0.485, 0.322, 0.705, 0.0, "nb")
	k.push(k.at(Vector3(0, 0.34, 0.36)))
	k.prism("m.lack", Kit.cruci(0.30, 0.22, 2, 0.05), 0.0, 0.612, {})
	k.prism("m.gilt", Kit.cruci(0.33, 0.25, 2, 0.05), 0.0, 0.06, {})
	k.prism("m.gilt", Kit.cruci(0.33, 0.25, 2, 0.05), 0.56, 0.62, {})
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.lathe_at("m.gilt", V(sx * 0.235, sz * 0.16), PackedVector2Array([V(0.036, 0.62), V(0.036, 0.645), V(0.022, 0.67), V(0.020, 0.80), V(0.024, 1.02), V(0.020, 1.06), V(0.038, 1.10), V(0.038, 1.13)]), 14)
	k.prism("m.gilt", Kit.cruci(0.30, 0.225, 2, 0.05), 1.13, 1.18, {"bot": true})
	k.lathe("m.gilt", PackedVector2Array([V(0.21, 1.18), V(0.215, 1.22), V(0.185, 1.32), V(0.12, 1.40), V(0.05, 1.46), V(0.03, 1.50), V(0.055, 1.54), V(0.055, 1.57), V(0.02, 1.61), V(0.012, 1.68), V(0.0, 1.70)]), 24)
	for j in 16:
		k.push(Transform3D(Basis(Vector3.UP, TAU * j / 16.0), Vector3.ZERO))
		k.ball("m.gilt", Vector3(0, 1.20, 0.215), 0.016, 6)
		k.pop()
	k.pop()
	card(k, 9, k.at(Vector3(0.0, 0.245, 0.712)), 0.0, NONE)
	for s: float in [-1.0, 1.0]:      # (this one has two)
		P.light_butter(k, Vector3(s * 0.40, 0.34, 0.60), 0.0, 0.95)
	WICKS.append([k.xf * Vector3(0.0, 0.62, 0.78), k.xf.basis.z.normalized(), 0.0])
	for s: float in [-1.0, 1.0]:      # (a cord, so that nobody comes too near)
		k.lathe_at("m.gilt", V(s * 0.72, 1.10), PackedVector2Array([V(0.10, 0.0), V(0.10, 0.015), V(0.022, 0.04), V(0.015, 0.08), V(0.015, 0.78), V(0.034, 0.81), V(0.034, 0.84), V(0.0, 0.87)]), 14)
	k.tube("c.maro", _sag(Vector3(-0.72, 0.80, 1.10), Vector3(0.72, 0.80, 1.10), 0.20), 0.014, 7)
	k.pop()
	k.sol_box(11.05, 0.0, -3.60, 12.0, 1.5, -2.30)
	k.sol_box(10.83, 0.0, -3.72, 10.97, 0.82, -2.18)
	face_of(k, z, "Proud", to(11.42, 1.26, -2.95, 270.0), 4, 0.165, {"stopped": 9.23, "rim": "m.gilt", "hand": "m.gilt", "wide": 0.16, "deep": 0.05})
	P.hanging(k, m, "h.saff", 0.70, 1.30, {"p": Vector3(11.985, 2.18, -2.95), "yaw": P.face(270.0)})
	# 23: in the bay, on the sill. It is wound every evening for eleven months, and then it is not
	k.push(to(14.78, 0.0, -0.08, 270.0))
	k.bx("hr.beamo", -1.44, 1.04, 0.0, 1.44, 1.10, 0.46, 0.012)
	for s: float in [-1.0, 1.0]:
		k.bx("hr.beamo", s * 1.05 - 0.05, 0.0, 0.05, s * 1.05 + 0.05, 1.04, 0.40, 0.01)
	card(k, 23, k.at(Vector3(-0.62, 1.10, 0.26)), 0.10)
	P.light_butter(k, Vector3(1.02, 1.10, 0.24), 0.0, 0.85)
	WICKS.append([k.xf * Vector3(1.02, 1.30, 0.36), k.xf.basis.z.normalized(), 0.0])
	k.pop()
	k.sol_box(14.32, 0.0, -1.5, 14.8, 1.10, 1.36)
	q = Kit.new()
	for e: float in [-1.0, 1.0]:      # two rockers, and between them a drum on its side
		var ro := PackedVector2Array()
		for j in 13:
			var a := lerpf(-0.62, 0.62, j / 12.0)
			ro.append(V(sin(a) * 0.20, 0.20 - cos(a) * 0.20))
		for j in 13:
			var a := lerpf(0.62, -0.62, j / 12.0)
			ro.append(V(sin(a) * 0.182, 0.213 - cos(a) * 0.186))
		q.push(q.at(Vector3(0, 0, e * 0.052)))
		P.slab(q, "m.maho", ro, -0.008, 0.008)
		q.pop()
	hoop(q, "m.maho", Vector3(0, 0.125, -0.05), PackedVector2Array([V(0.0, 0.0), V(0.086, 0.0), V(0.094, 0.012), V(0.094, 0.085), V(0.086, 0.10), V(0.074, 0.10)]), 30)
	disc(q, "hr.dial", 8, Vector3(0, 0.125, 0.045), 0.074)
	q.tube("hr.brass", PackedVector3Array([Vector3(0.108, 0.125, 0.0), Vector3(0.145, 0.125, 0.0)]), 0.004, 6, true)
	P.slab(q, "hr.brass", PackedVector2Array([V(0.140, 0.103), V(0.172, 0.103), V(0.172, 0.147), V(0.140, 0.147)]), -0.003, 0.003)
	n = swing(z, "Cradle", q, to(14.55, 1.10, 0.62, 270.0), 5.0, 1.05, {"tick": 0.5, "pitch": 1.7})
	z.set_meta("cradle", n)
	var g := Kit.new()
	hand(g, "m.lack", 0.050, 0.0045, 0.2, 0.047)
	g.pid = 0
	for c: Node in [z.mover("Cradle_hand", g, Transform3D(Basis(Vector3.BACK, TAU * (18.4 - 12.0) / 24.0), Vector3(0, 0.125, 0)))]:
		c.get_parent().remove_child(c)
		n.add_child(c)
	# 13: a lighter place on the wall, a nail, a card. It strikes thirteen; it has been lent to the menders
	k.push(to(11.985, 0.0, 3.35, 270.0))
	var oct := PackedVector3Array()
	for j in 8:
		oct.append(Vector3(cos(TAU * (j + 0.5) / 8.0) * 0.40, 2.05 + sin(TAU * (j + 0.5) / 8.0) * 0.40, 0.0))
	k.face("m.lime", oct, Vector3.BACK)
	k.face("m.lime", PackedVector3Array([Vector3(-0.15, 1.18, 0.0), Vector3(0.15, 1.18, 0.0), Vector3(0.15, 1.69, 0.0), Vector3(-0.15, 1.69, 0.0)]), Vector3.BACK)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 2.30, -0.01), Vector3(0, 2.315, 0.05)]), 0.005, 6, true)
	card(k, 13, k.at(Vector3(0.36, 1.42, -0.003)), 0.0, NONE)
	wick(k, k.at(Vector3(0.36, 1.57, -0.003)), true)
	k.pop()


static func _sag(a: Vector3, b: Vector3, d: float, n := 12) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		p.append(a.lerp(b, t) - Vector3(0, d * 4.0 * t * (1.0 - t), 0))
	return p


static func _north_side(k: Kit, m: RefCounted, z: Variant) -> void:
	var W := HN
	# 2: right for whoever made it
	k.push(to(4.63, 0.0, W, 180.0))
	var fr := PackedVector2Array()
	for j in 8:
		fr.append(V(cos(TAU * (j + 0.5) / 8.0), sin(TAU * (j + 0.5) / 8.0)) * 0.50)
	k.push(k.at(Vector3(0, 2.12, 0)))
	P.relief(k, "hr.beamo", fr, 0.0, 0.10, 0.015)
	k.pop()
	k.bx("hr.beamo", -0.15, 1.20, 0.0, 0.15, 1.72, 0.10, 0.008)
	k.bx("m.black", -0.115, 1.24, 0.095, 0.115, 1.66, 0.1015, 0.0, "newtb")
	card(k, 2, k.at(Vector3(0.44, 1.42, 0.012)))
	k.pop()
	face_of(k, z, "Own", to(4.63, 2.12, W + 0.112, 180.0), 1, 0.385, {"off": 1.35, "wide": 0.07, "deep": 0.02})
	var q := Kit.new()
	bob(q, 0.42, "m.iron", "hr.brass", 0.052, true, 0.003)
	swing(z, "Pendulum_2", q, to(4.63, 1.78, W + 0.125, 180.0), 6.0, TAU * sqrt(0.42 / G), {"tick": 0.5, "pitch": 1.15})
	# 3: the wheel of the days. It shows yesterday
	k.push(to(-4.63, 0.0, W, 180.0))
	k.bx("hr.old", -0.055, 1.0, 0.0, 0.055, 2.62, 0.05, 0.008)
	k.bx("hr.old", -0.42, 1.60, 0.0, 0.42, 1.70, 0.045, 0.008)
	k.lathe_z("hr.brass", Vector3(0, 1.65, 0.04), 0.05, 0.11, 18)
	k.push(k.at(Vector3(0, 2.44, 0.05)))      # (what points at it: from above, with a red cloth)
	P.slab(k, "hr.brass", PackedVector2Array([V(-0.045, 0.10), V(0.045, 0.10), V(0.020, 0.0), V(0.0, -0.09), V(-0.020, 0.0)]), 0.09, 0.104)
	k.bx("hr.brass", -0.045, 0.06, 0.0, 0.045, 0.10, 0.104, 0.003)
	k.pop()
	card(k, 3, k.at(Vector3(0.0, 0.86, 0.012)), 0.0, Vector3(0.80, 0.70, 0))
	k.tube("m.rope", PackedVector3Array([Vector3(0.072, 0.93, 0.012), Vector3(0.078, 0.80, 0.016), Vector3(0.074, 0.70, 0.02)]), 0.0025, 5)      # a pencil on a string
	k.tube("m.lacr", PackedVector3Array([Vector3(0.074, 0.70, 0.02), Vector3(0.070, 0.61, 0.018)]), 0.0042, 6, true)
	k.pop()
	z.set_meta("days", [z.mover("Days", _days(), to(-4.63, 1.65, W + 0.075, 180.0)), to(-4.63, 1.65, W + 0.075, 180.0).basis])
	# 36: stopped, and right. A white scarf is over it
	k.push(to(0.0, 0.0, W, 180.0))
	shell(k, "hr.old", [[0.24, 1.20, 0.0], [0.25, 1.26, 0.0], [0.17, 1.42, 0.075], [0.15, 1.62, 0.085], [0.17, 1.84, 0.055], [0.27, 2.02, 0.0], [0.34, 2.26, 0.0], [0.34, 2.40, 0.0], [0.27, 2.62, 0.0], [0.14, 2.76, 0.0], [0.03, 2.84, 0.0]], 0.17)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 1.86, 0.09), Vector3(0, 1.48, 0.09)]), 0.003, 6)
	k.lathe_z("hr.brass", Vector3(0, 1.44, 0.075), 0.050, 0.022, 20)
	card(k, 36, k.at(Vector3(0.46, 1.42, 0.012)))
	k.pop()
	face_of(k, z, "Asked", to(0.0, 2.31, W + 0.175, 180.0), 7, 0.225, {"stopped": 16.35, "rim": "hr.old"})
	_scarf(k, to(0.0, 2.80, W + 0.10, 180.0))
	# 32: a cord with a knot for every year of the house, looped up on pegs
	k.push(to(9.35, 0.0, W, 180.0))
	_knots(k)
	card(k, 32, k.at(Vector3(-0.98, 1.42, 0.012)))
	k.pop()
	# 19: one of the Ancients', in the corner, where the wall is dark. It has a long way to go
	k.push(to(10.95, 0.0, -14.55, 225.0))
	k.bx("m.gran", -0.52, 0.0, -0.24, 0.52, 0.12, 0.24, 0.02)
	k.bx("m.black", -0.34, 0.12, -0.075, 0.34, 2.10, 0.070, 0.004)
	M.q4(k, "hr.slab", [Vector3(-0.334, 0.126, 0.075), Vector3(0.334, 0.126, 0.075), Vector3(0.334, 2.094, 0.075), Vector3(-0.334, 2.094, 0.075)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(0, 1), V(1, 1), V(1, 0), V(0, 0)])
	k.push(k.at(Vector3(0.0, 0.94, 0.075)))      # (the cover the house has put over the small button)
	k.bx("hr.brass", -0.060, -0.050, 0.0, 0.060, 0.050, 0.022, 0.004)
	k.tube("hr.brass", PackedVector3Array([Vector3(-0.055, 0.054, 0.010), Vector3(0.055, 0.054, 0.010)]), 0.006, 8, true)
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.07), Vector3(0, 0, 0.022)))
	k.put(P.sigil(k, 15, "m.lack", false), Transform3D.IDENTITY)
	k.pop()
	k.pop()
	card(k, 19, k.at(Vector3(0.62, 0.0, 0.30)), 1.18, NONE)
	k.pop()
	k.sol_hull(_box8(to(10.95, 0.0, -14.55, 225.0), Vector3(-0.52, 0.0, -0.24), Vector3(0.52, 2.1, 0.24)))
	# 21: a globe of hoops, for the sun and for the giant
	_hoops(k, z)
	# ---- the bays
	_bay_stone(k, m, z)
	_bay_giant(k, z)
	_bay_plant(k, m, z)


static func _box8(xf: Transform3D, a: Vector3, b: Vector3) -> PackedVector3Array:
	var p := PackedVector3Array()
	for x: float in [a.x, b.x]:
		for y: float in [a.y, b.y]:
			for q: float in [a.z, b.z]:
				p.append(xf * Vector3(x, y, q))
	return p


## the wheel of number 3: seven fields, a sign in each; its middle at the origin, toward +z
static func _days() -> Kit:
	var q := Kit.new()
	hoop(q, "m.lacr", Vector3.ZERO, PackedVector2Array([V(0.0, -0.02), V(0.66, -0.02), V(0.68, -0.008), V(0.68, 0.030), V(0.655, 0.040), V(0.625, 0.030), V(0.0, 0.030)]), 56)
	hoop(q, "m.gilt", Vector3.ZERO, PackedVector2Array([V(0.645, 0.034), V(0.645, 0.044), V(0.628, 0.044), V(0.628, 0.030)]), 56)
	hoop(q, "m.gilt", Vector3.ZERO, PackedVector2Array([V(0.225, 0.030), V(0.225, 0.040), V(0.208, 0.040), V(0.208, 0.030)]), 40)
	hoop(q, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.075, 0.030), V(0.075, 0.075), V(0.055, 0.090), V(0.0, 0.090)]), 24)
	var id: Array = [10, 5, 1, 7, 4, 2, 12]
	for j in 7:
		q.push(Transform3D(Basis(Vector3.BACK, TAU * j / 7.0), Vector3.ZERO))
		q.push(Transform3D(Basis(Vector3.BACK, PI / 7.0), Vector3.ZERO))
		q.bx("m.gilt", -0.006, 0.225, 0.028, 0.006, 0.630, 0.036)
		q.tube("hr.brass", PackedVector3Array([Vector3(0, 0.66, 0.01), Vector3(0, 0.755, 0.01)]), 0.013, 8, true)
		q.ball("hr.brass", Vector3(0, 0.765, 0.01), 0.022, 9)
		q.pop()
		q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.30, 0.30, 0.40)), Vector3(0, 0.44, 0.030)))
		q.put(P.sigil(q, id[j], "m.gilt", false), Transform3D.IDENTITY)
		q.pop()
		q.pop()
	return q


## a scarf laid over something: two ends hang down before it, one longer than the other
static func _scarf(k: Kit, xf: Transform3D) -> void:
	k.push(xf)
	for s: float in [-1.0, 1.0]:
		var L := 0.92 if s < 0.0 else 0.66
		var rows: Array = []
		for j in 13:
			var t := j / 12.0
			var row := PackedVector3Array()
			for c in 7:
				var u := c / 6.0 - 0.5
				var a := t * L
				var x := s * (0.02 + 0.36 * smoothstep(0.0, 0.36, a) + 0.02 * sin(a * 5.0))
				var y := 0.03 - 0.10 * smoothstep(0.0, 0.2, a) - a
				row.append(Vector3(x + u * lerpf(0.13, 0.19, t), y, 0.105 + 0.016 * sin(u * 11.0 + s) * (0.4 + 0.6 * t)))
			rows.append(row)
		P.cloth(k, "c.white", rows)
	k.pop()


## number 32: 797 knots, a red one at every hundredth
static func _knots(k: Kit) -> void:
	var p := k.part("hr_knots", 40.0)
	var n := 0
	var rows := 8
	for r in rows:
		var y := 3.05 - 0.235 * r
		var x0 := -0.80
		var x1 := 0.80
		if r % 2 == 1:
			x0 = 0.80
			x1 = -0.80
		var d := 0.20 + 0.05 * ((r * 5) % 3)
		var pts := PackedVector3Array()
		var many := 100 if r < rows - 1 else 97
		for j in many + 1:
			var t := float(j) / many
			pts.append(Vector3(lerpf(x0, x1, t), y - d * 4.0 * t * (1.0 - t) - 0.10 * t, 0.030 + 0.012 * sin(t * PI)))
		p.tube("m.rope", pts, 0.0035, 4)
		for j in many:
			n += 1
			var c := pts[j].lerp(pts[j + 1], 0.5)
			var rr := 0.0078
			for s: float in [1.0, -1.0]:      # (eight small faces: a knot is seen from two steps off)
				for a in 4:
					var u := Vector3(cos(TAU * a / 4.0), 0, sin(TAU * a / 4.0)) * rr
					var v := Vector3(cos(TAU * (a + 1) / 4.0), 0, sin(TAU * (a + 1) / 4.0)) * rr
					p.face("m.lacr" if n % 100 == 0 else "m.rope", PackedVector3Array([c + u, c + v, c + Vector3(0, s * rr * 1.1, 0)]), (u + v).normalized() + Vector3(0, s, 0))
		for x: float in [-0.80, 0.80]:
			p.tube("hr.old", PackedVector3Array([Vector3(x, y, -0.02), Vector3(x, y + 0.018, 0.075)]), 0.011, 7, true)
	k.put("hr_knots", Transform3D.IDENTITY)


## number 21, on a foot of stone: a horizon, a meridian, and two hoops that turn, one with a gilt ball on it, the other with a large grey one
static func _hoops(k: Kit, z: Variant) -> void:
	var at := Vector3(8.15, 0.0, -13.05)
	k.push(k.at(at))
	k.lathe("m.gran", PackedVector2Array([V(0.34, 0.0), V(0.34, 0.08), V(0.27, 0.12), V(0.13, 0.22), V(0.11, 0.42), V(0.17, 0.62), V(0.20, 0.66), V(0.0, 0.66)]), 24)
	k.lathe("hr.brass", PackedVector2Array([V(0.06, 0.66), V(0.045, 0.70), V(0.030, 0.72)]), 16)
	for j in 4:
		k.push(Transform3D(Basis(Vector3.UP, TAU * (j + 0.5) / 4.0), Vector3.ZERO))
		k.tube("hr.brass", Kit.bend(PackedVector3Array([Vector3(0, 0.67, 0.04), Vector3(0, 0.74, 0.50), Vector3(0, 1.26, 0.60)]), 0.30, 8), 0.014, 8)
		k.pop()
	k.push(k.at(Vector3(0, 1.28, 0)))
	k.lathe("hr.brass", PackedVector2Array([V(0.575, -0.012), V(0.645, -0.012), V(0.645, 0.012), V(0.575, 0.012), V(0.575, -0.012)]), 56)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	hoop(k, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.545, -0.012), V(0.572, -0.012), V(0.572, 0.012), V(0.545, 0.012), V(0.545, -0.012)]), 56)
	k.pop()
	k.ball("m.lack", Vector3.ZERO, 0.052, 16)
	k.pop()
	card(k, 21, k.at(Vector3(-0.42, 0.0, 0.42), PI * 1.02), 1.02)
	k.pop()
	k.sol_cyl(at, 0.62, 1.3)
	# the world's axis: up toward the south, as high as the house is far from the middle of the world
	var ax := Basis(Vector3.RIGHT, deg_to_rad(90.0 - 62.2))      # (its pole is over the south horizon)
	var c := at + Vector3(0, 1.28, 0)
	var q := Kit.new()
	q.lathe("hr.brass", PackedVector2Array([V(0.500, -0.010), V(0.522, -0.010), V(0.522, 0.010), V(0.500, 0.010), V(0.500, -0.010)]), 52)
	q.tube("hr.brass", PackedVector3Array([Vector3(0, -0.53, 0), Vector3(0, 0.53, 0)]), 0.006, 7, true)
	q.ball("m.gilt", Vector3(0, 0, -0.511), 0.034, 14)
	(z.get_meta("hands") as Array).append({"n": z.mover("Sun_hoop", q, Transform3D(ax, c)), "b": ax, "per": 24.0, "off": 0.0, "step": 0.0, "sg": 1.0, "ax": Vector3.UP})
	q = Kit.new()
	q.lathe("m.brz", PackedVector2Array([V(0.455, -0.008), V(0.474, -0.008), V(0.474, 0.008), V(0.455, 0.008), V(0.455, -0.008)]), 48)
	q.ball("m.lead", Vector3(0, 0, -0.42), 0.074, 18)
	q.tube("m.brz", PackedVector3Array([Vector3(0, 0, -0.47), Vector3(0, 0, -0.33), Vector3(0, 0, 0.47)]), 0.0045, 6)
	z.mover("Giant_hoop", q, Transform3D(ax * Basis(Vector3.UP, -deg_to_rad(17.0)), c))      # (this one has not moved)


# ---- the bays
## a stone, and a drip that goes through it (27); on the sill a funnel of pitch that lets go of a drop every eleven years (37)
static func _bay_stone(k: Kit, m: RefCounted, z: Variant) -> void:
	var c := Vector3(BAYS[0], 0.0, -16.95)
	var nz := FastNoiseLite.new()
	nz.seed = 27
	nz.frequency = 0.9
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for s in 33:
			var a := TAU * s / 32.0
			var r := 0.62 * sqrt(maxf(0.0, 1.0 - pow(maxf(t - 0.25, 0.0) / 0.75, 2.4))) * (1.06 - 0.16 * (1.0 - t))
			var d := Vector3(sin(a), t * 1.3, -cos(a))
			r *= 1.0 + 0.13 * nz.get_noise_3dv(d * 1.4)
			var y := 0.88 * t + 0.03 * nz.get_noise_3dv(d * 3.0 + Vector3(5, 0, 0))
			if t > 0.97:
				r = 0.0
			y -= 0.17 * exp(-r * r / 0.007) * smoothstep(0.6, 1.0, t)      # (so far it has got)
			row.append(Vector3(sin(a) * r * 1.12, y, -cos(a) * r * 0.92))
		rows.append(row)
	# (the hollow wants rows of its own)
	rows.resize(13)
	for q: Array in [[0.22, 0.885], [0.13, 0.880], [0.095, 0.862], [0.070, 0.80], [0.055, 0.72], [0.0, 0.70]]:
		var row := PackedVector3Array()
		for s in 33:
			var a := TAU * s / 32.0
			var f: float = q[0]
			row.append(Vector3(sin(a) * f * 1.05, float(q[1]) + (0.012 * sin(a * 3.0) if f > 0.2 else 0.0), -cos(a) * f))
		rows.append(row)
	k.push(k.at(c))
	k.sheet("m.rock", rows, true, -1.0)
	k.flat("water", P._disc(0.066, 16), 0.775, true)
	k.lathe("m.hone", PackedVector2Array([V(0.86, 0.0), V(0.86, 0.07), V(0.80, 0.09), V(0.76, 0.05), V(0.0, 0.05)]), 32)
	k.flat("water", P._disc(0.77, 28), 0.066, true)
	k.pop()
	k.sol_cyl(c, 0.70, 0.86)
	# the pipe it comes from: along the wall, out over the middle, a drop at the end of it
	var e := Vector3(c.x, 2.62, c.z)
	k.tube("hr.copper", Kit.bend(PackedVector3Array([Vector3(c.x - 1.43, 3.9, c.z), Vector3(c.x - 1.40, 3.0, c.z), Vector3(c.x - 0.10, 2.86, c.z), e]), 0.16, 6), 0.013, 9, true)
	var q := Kit.new()
	q.ball("glass", Vector3.ZERO, 0.0085, 8, 1.5)
	z.set_meta("drip", [z.mover("Drop_27", q, Transform3D(Basis.IDENTITY, e)), e.y - 0.02, 0.775])
	card(k, 27, to(c.x - 1.438, 1.42, -16.35, 90.0))
	# on the sill
	k.push(k.at(Vector3(c.x + 0.55, 0.0, -17.98)))
	k.bx("hr.old", -0.26, 1.02, -0.30, 0.26, 1.05, 0.16, 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("hr.old", s * 0.21 - 0.022, 0.0, -0.10, s * 0.21 + 0.022, 1.02, 0.12, 0.006)
	k.push(k.at(Vector3(0, 1.05, -0.05)))
	k.lathe("m.lack", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.13, 0.018), V(0.0, 0.018)]), 24)
	k.lathe("glass", PackedVector2Array([V(0.118, 0.018), V(0.118, 0.30), V(0.108, 0.36), V(0.07, 0.405), V(0.012, 0.42)]), 26)
	k.lathe("glass", PackedVector2Array([V(0.009, 0.20), V(0.010, 0.235), V(0.055, 0.29), V(0.062, 0.345)]), 20)
	k.lathe("m.lack", PackedVector2Array([V(0.0, 0.105), V(0.010, 0.110), V(0.015, 0.124), V(0.010, 0.142), V(0.0035, 0.165), V(0.0030, 0.19), V(0.0075, 0.20), V(0.0085, 0.235), V(0.050, 0.288), V(0.054, 0.312), V(0.0, 0.314)]), 16)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("hr.brass", PackedVector3Array([Vector3(cos(a) * 0.092, 0.018, sin(a) * 0.092), Vector3(cos(a) * 0.066, 0.335, sin(a) * 0.066)]), 0.0035, 6)
	k.lathe("m.lack", PackedVector2Array([V(0.0, 0.040), V(0.022, 0.034), V(0.040, 0.022), V(0.052, 0.018)]), 16)      # (what has come down so far: seven of them)
	k.pop()
	card(k, 37, k.at(Vector3(0.185, 1.05, 0.10)), 0.085)
	k.pop()
	k.sol_box(c.x + 0.27, 0.0, -18.30, c.x + 0.83, 1.4, -17.80)


## 4: a rod on a plate, turned to the giant. The giant does not move, so that there is one line
static func _bay_giant(k: Kit, z: Variant) -> void:
	var c := Vector3(BAYS[2], 0.0, -16.75)
	k.push(k.at(c))
	k.lathe("m.hone", PackedVector2Array([V(0.46, 0.0), V(0.46, 0.06), V(0.40, 0.09), V(0.30, 0.40), V(0.34, 0.70), V(0.52, 0.80), V(0.52, 0.86), V(0.0, 0.86)]), 32)
	k.lathe("hr.brass", PackedVector2Array([V(0.505, 0.860), V(0.505, 0.876), V(0.495, 0.880), V(0.0, 0.880)]), 48)
	for j in 72:      # (a rim divided as if it were going to be used)
		k.push(Transform3D(Basis(Vector3.UP, TAU * j / 72.0), Vector3(0, 0.8806, 0)))
		k.quad("m.lack", Vector3(-0.0016, 0, 0.435 if j % 6 == 0 else 0.455), Vector3(0.0016, 0, 0.435 if j % 6 == 0 else 0.455), Vector3(0.0016, 0, 0.482), Vector3(-0.0016, 0, 0.482), Vector3.UP)
		k.pop()
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0.875, 0), Vector3(0, 1.075, 0)]), 0.0065, 8, true)
	k.lathe("hr.brass", PackedVector2Array([V(0.026, 0.880), V(0.022, 0.892), V(0.010, 0.900)]), 14)
	k.push(Transform3D(Basis(Vector3.UP, P.face(198.0)), Vector3(0, 0.8812, 0)))      # the one line, and a stud where the shadow has always ended
	k.quad("m.lack", Vector3(-0.0035, 0, 0.03), Vector3(0.0035, 0, 0.03), Vector3(0.0035, 0, 0.41), Vector3(-0.0035, 0, 0.41), Vector3.UP)
	k.ball("m.gilt", Vector3(0, 0.0, 0.41), 0.010, 9, 0.5)
	k.pop()
	card(k, 4, k.at(Vector3(0.42, 0.0, 0.58)), 1.02)
	k.pop()
	k.sol_cyl(c, 0.52, 0.9)


## 14: a shutter with a hole in it, and a line of brass across the floor that ends on the opposite wall. When the sun stands on the line, it is noon
static func _noon(k: Kit, z: Variant, at: Vector2, deep: float) -> void:
	var x := at.x
	var wall := HN - deep
	# the shutter: boards over the window, one of them with a plate let into it
	k.push(k.at(Vector3(x, 0.0, wall + 0.012)))
	for j in 7:
		var a := -1.20 + 2.40 * j / 7.0
		var b := -1.20 + 2.40 * (j + 1) / 7.0
		if j == 3:
			k.bx("hr.old", a + 0.003, 1.98, 0.0, b - 0.003, 3.12, 0.045, 0.005)
			k.bx("hr.old", a + 0.003, 3.42, 0.0, b - 0.003, 6.02, 0.045, 0.005)
			for s: float in [-1.0, 1.0]:
				k.bx("hr.old", minf(s * 0.10, s * 0.168), 3.12, 0.0, maxf(s * 0.10, s * 0.168), 3.42, 0.045)
			continue
		k.bx("hr.old", a + 0.003, 1.98, 0.0, b - 0.003, 6.02 if absf(a + b) < 1.6 else 5.3, 0.045, 0.005)
	for y: float in [2.35, 4.4]:
		k.bx("hr.old", -1.22, y - 0.07, 0.045, 1.22, y + 0.07, 0.085, 0.01)
	k.push(k.at(Vector3(0, 3.27, 0.02)))
	k.bx("hr.brass", -0.12, -0.17, 0.02, -0.016, 0.17, 0.032)
	k.bx("hr.brass", 0.016, -0.17, 0.02, 0.12, 0.17, 0.032)
	k.bx("hr.brass", -0.016, 0.016, 0.02, 0.016, 0.17, 0.032)
	k.bx("hr.brass", -0.016, -0.17, 0.02, 0.016, -0.016, 0.032)
	hoop(k, "m.gilt", Vector3(0, 0, 0.03), PackedVector2Array([V(0.036, 0.0), V(0.034, 0.010), V(0.026, 0.012), V(0.020, 0.0)]), 24)
	k.pop()
	k.pop()
	# the line, with a mark for the noon of every month: from midsummer's, near the window, to midwinter's, up on the south wall
	var y := 0.0145
	k.bx("hr.brass", x - 0.011, 0.0, wall + 0.6, x + 0.011, y, HN, 0.0, "b")
	k.bx("hr.brass", x - 0.011, 0.0, HN, x + 0.011, 0.004, HS, 0.0, "b")
	k.bx("hr.brass", x - 0.011, 0.0, HS - 0.036, x + 0.011, 1.70, HS - 0.030, 0.0, "s")
	for a: float in [51.0, 49.6, 45.0, 37.5, 28.3, 19.0, 11.5]:
		var d := 3.27 / tan(deg_to_rad(a))
		var zz := wall + d
		if zz < HS - 0.3:
			k.lathe_at("m.gilt", V(x, zz), PackedVector2Array([V(0.045, 0.0), V(0.045, 0.004 if zz > HN else 0.016), V(0.0, 0.005 if zz > HN else 0.017)]), 18)
	for yy: float in [3.27 - 23.9 * tan(deg_to_rad(6.6)), 3.27 - 23.9 * tan(deg_to_rad(5.0))]:
		k.lathe_z("m.gilt", Vector3(x, yy, HS - 0.036), 0.045, -0.004, 18, true)
	card(k, 14, to(x - 1.438, 1.42, -16.35, 90.0))
	var q := Kit.new()      # the sun itself, as large as a plum
	q.flat("hr.sunspot", P._disc(1.0, 24), 0.0, true)
	var n: Node3D = z.mover("Sun_spot", q, Transform3D(Basis.IDENTITY, Vector3(x, 0.02, -10.0)))
	n.visible = false
	z.set_meta("noon", [n, Vector3(x, 3.27, wall + 0.03)])


## 16: a plant from the Catch. It shuts at a quarter to six
static func _bay_plant(k: Kit, _m: RefCounted, z: Variant) -> void:
	var c := Vector3(BAYS[3], 0.0, -16.85)
	k.push(k.at(c))
	k.lathe("m.terra", PackedVector2Array([V(0.0, 0.0), V(0.30, 0.0), V(0.33, 0.05), V(0.42, 0.42), V(0.43, 0.52), V(0.47, 0.54), V(0.47, 0.60), V(0.44, 0.61), V(0.40, 0.56), V(0.0, 0.55)]), 32)
	k.lathe("m.dry", PackedVector2Array([V(0.405, 0.548), V(0.20, 0.565), V(0.0, 0.572)]), 24)
	k.tube("hr.stem", PackedVector3Array([Vector3(0, 0.55, 0), Vector3(0.015, 0.72, 0.01), Vector3(-0.01, 0.92, 0.0)]), PackedFloat32Array([0.055, 0.042, 0.036]), 10)
	card(k, 16, k.at(Vector3(-0.62, 0.0, 0.66)), 1.02)
	k.pop()
	k.sol_cyl(c, 0.47, 0.8)
	var leaves: Array = []
	for j in 13:
		var q := Kit.new()
		var L := 0.95 - 0.045 * j if j < 8 else 0.52 - 0.03 * (j - 8)
		_leaf_of(q, L, 0.115 if j < 8 else 0.075)
		var a := 137.5 * j
		var y := 0.80 + 0.011 * j
		var n: Node3D = z.mover("Leaf_%d" % j, q, Transform3D(Basis(Vector3.UP, deg_to_rad(a)), c + Vector3(0, y, 0)))
		leaves.append([n, deg_to_rad(a), 0.10 + 0.055 * j])
	z.set_meta("plant", leaves)


## a long leaf that lies out along +z from the origin
static func _leaf_of(q: Kit, L: float, w: float) -> void:
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var h := w * (0.16 + 0.84 * sin(PI * pow(t, 0.75))) * (1.0 - smoothstep(0.86, 1.0, t))
		var y := 0.30 * L * sin(t * 1.9) - 0.32 * L * t * t
		var row := PackedVector3Array()
		for c in 5:
			var u := c / 2.0 - 1.0
			row.append(Vector3(u * h, y + 0.35 * h * u * u + 0.010 * sin(t * 26.0) * absf(u), t * L))
		rows.append(row)
	q.sheet("hr.leaf", rows, false, -1.0, true)


static func _west_side(k: Kit, m: RefCounted, z: Variant) -> void:
	var W := -HX
	# 28: the hand stands still, and what it points at goes by
	k.push(to(W, 0.0, -11.05, 90.0))
	k.lathe_z("hr.old", Vector3(0, 2.42, 0.0), 0.60, 0.035, 48)
	k.push(k.at(Vector3(0, 2.42, 0.0)))
	hoop(k, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.60, 0.0), V(0.60, 0.055), V(0.585, 0.065), V(0.565, 0.055), V(0.565, 0.035)]), 52)
	k.push(Transform3D(Basis(Vector3.BACK, PI), Vector3(0, 0.585, 0.075)))
	hand(k, "m.lacr", 0.30, 0.026, 0.12)
	k.pop()
	k.pop()
	card(k, 28, k.at(Vector3(0.52, 1.60, 0.012)))
	k.pop()
	var q := Kit.new()
	disc(q, "hr.dial", 6, Vector3.ZERO, 0.560, 56)
	hands(z, "Dial_28", q, to(W + 0.050, 2.42, -11.05, 90.0), 24.0, 0.2, 0.0, -1.0)
	# 29: a drum of brass that takes a day to come down a plank
	k.push(to(W, 0.0, -11.15, 90.0))
	k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(4.2)), Vector3(0, 1.10, 0)))
	k.bx("hr.beamo", -1.12, -0.045, 0.03, 1.12, 0.0, 0.31, 0.006)
	k.bx("hr.beamo", -1.12, 0.0, 0.03, 1.12, 0.030, 0.052, 0.004)
	k.bx("hr.beamo", -1.12, 0.0, 0.288, 1.12, 0.030, 0.31, 0.004)
	k.bx("hr.beamo", -1.12, 0.030, 0.03, -1.09, 0.17, 0.31, 0.005)
	for j in 25:
		var x := lerpf(0.98, -0.98, j / 24.0)
		k.bx("m.lack", x - 0.002, -0.034 if j % 6 == 0 else -0.022, 0.309, x + 0.002, -0.004, 0.3112, 0.0, "newtb")
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 0.80, 1.04 + s * 0.058, 0.0)))
		k.bx("hr.old", -0.03, -0.42, 0.0, 0.03, 0.0, 0.035, 0.005)
		bar(k, "hr.old", Vector3(0, -0.38, 0.02), Vector3(0, -0.02, 0.27), 0.05, 0.05, {"up": Vector3(0, 0.6, -0.8)})
		k.pop()
	card(k, 29, k.at(Vector3(0.72, 0.60, 0.012)), 0.0, NONE)
	k.pop()
	k.sol_box(W, 0.75, -12.3, W + 0.34, 1.25, -10.0)
	q = Kit.new()
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	q.lathe("hr.brass", PackedVector2Array([V(0.0, -0.095), V(0.066, -0.095), V(0.070, -0.088), V(0.105, -0.088), V(0.110, -0.080), V(0.110, 0.080), V(0.105, 0.088), V(0.070, 0.088), V(0.066, 0.095), V(0.0, 0.095)]), 40)
	q.pop()
	for j in 5:
		q.push(Transform3D(Basis(Vector3.BACK, TAU * j / 5.0), Vector3.ZERO))
		q.lathe_z("m.brz", Vector3(0, 0.085, 0.088), 0.009, 0.005, 10)
		q.pop()
	z.set_meta("drum", [z.mover("Drum_29", q), to(W, 0.0, -11.15, 90.0) * Transform3D(Basis(Vector3.BACK, deg_to_rad(4.2)), Vector3(0, 1.10, 0.17)), 0.98, 0.110])
	# 11: a ball that runs to and fro in a groove; where the groove ends the tray tips, and it runs back
	k.push(to(W, 0.0, -7.42, 90.0))
	k.put(P.table(k, 1.10, 0.62, {"key": "hr.old", "h": 0.80}), k.at(Vector3(0, 0, 0.40)))
	for s: float in [-1.0, 1.0]:
		k.lathe_at("hr.brass", V(s * 0.355, 0.40), PackedVector2Array([V(0.030, 0.80), V(0.030, 0.815), V(0.011, 0.83), V(0.009, 0.90), V(0.013, 0.985), V(0.0, 0.995)]), 12)
		k.lathe_at("hr.brass", V(s * 0.27, 0.13), PackedVector2Array([V(0.026, 0.80), V(0.026, 0.815), V(0.010, 0.83), V(0.010, 1.20), V(0.018, 1.22), V(0.010, 1.24)]), 12)
	k.bx("hr.brass", -0.30, 1.235, 0.115, 0.30, 1.255, 0.145, 0.003)
	k.push(k.at(Vector3(0, 1.405, 0.125)))
	k.lathe_z("hr.brass", Vector3(0, 0, -0.02), 0.150, 0.02, 32)
	k.pop()
	card(k, 11, k.at(Vector3(0.62, 1.42, 0.012)))
	# 33: a box. Nobody has seen into it
	k.push(k.at(Vector3(-0.42, 2.18, 0)))
	_shelf(k, 0.52, 0.24)
	k.bx("m.lack", -0.17, 0.0, 0.025, 0.17, 0.30, 0.215, 0.010)
	for j in 5:
		k.bx("m.black", -0.10 + 0.045 * j, 0.05, 0.2145, -0.08 + 0.045 * j, 0.056, 0.2156, 0.0, "newtb")
	card(k, 33, k.at(Vector3(0.0, -0.32, 0.012)), 0.0, NONE)
	k.pop()
	k.pop()
	k.sol_box(W, 0.0, -8.0, W + 0.74, 1.0, -6.85)
	face_of(k, z, "Ball_face", to(W + 0.15, 1.405, -7.42, 90.0), 7, 0.125, {"off": -0.3, "wide": 0.06, "deep": 0.012, "step": 120.0})
	q = Kit.new()
	q.bx("hr.brass", -0.32, -0.008, -0.17, 0.32, 0.0, 0.17, 0.002)
	for s: float in [-1.0, 1.0]:
		q.bx("hr.brass", minf(s * 0.312, s * 0.32), 0.0, -0.17, maxf(s * 0.312, s * 0.32), 0.016, 0.17)
		q.bx("hr.brass", -0.32, 0.0, minf(s * 0.162, s * 0.17), 0.32, 0.016, maxf(s * 0.162, s * 0.17))
	var way := _groove()
	for j in way.size() - 1:
		var d := (way[j + 1] - way[j]).normalized()
		var s := Vector3(d.z, 0, -d.x) * 0.0085
		q.face("m.lack", PackedVector3Array([way[j] - s, way[j + 1] - s, way[j + 1] + s, way[j] + s]), Vector3.UP)
	var ball := Kit.new()
	ball.ball("m.iron2", Vector3(0, 0.011, 0), 0.011, 12)
	var tray: Node3D = z.mover("Tray", q, to(W + 0.40, 1.0, -7.42, 90.0))
	z.set_meta("tray", [tray, tray.transform, z.mover("Ball", ball), way])
	# 8: eight glasses, each twice as long as the one before
	k.push(to(W, 0.0, -2.54, 90.0))
	k.bx("hr.old", -0.90, 1.10, 0.0, 0.90, 1.145, 0.30, 0.008)
	k.bx("hr.old", -0.90, 1.78, 0.0, 0.90, 1.815, 0.30, 0.008)
	for s: float in [-1.0, 1.0]:
		k.bx("hr.old", s * 0.88 - 0.025, 0.86, 0.0, s * 0.88 + 0.025, 1.90, 0.30, 0.008)
	k.bx("hr.old", -0.86, 1.145, 0.0, 0.86, 1.78, 0.022, 0.0, "tb")
	var x := 0.80
	for j in 8:
		var h := 0.118 * pow(1.23, j)
		var r := h * 0.235
		x -= r * 1.32
		k.push(k.at(Vector3(x, 1.145, 0.155)))
		P.hourglass(k, h, r, {"full": [0.0, 0.62, 0.30, 0.85, 0.50, 0.72, 0.88, 0.94][j] as float, "posts": 3, "seg": 18, "sand": ["m.days", "m.black", "m.white", "m.days", "m.terra", "m.days", "m.white", "m.days"][j]})
		k.pop()
		x -= r * 1.32 + 0.012
	card(k, 8, k.at(Vector3(0.0, 0.96, 0.012)), 0.0, Vector3(0.0, 1.13, 0))
	k.pop()
	k.sol_box(W, 0.86, -3.45, W + 0.30, 1.9, -1.63)
	_bay_water(k, m, z)
	_bay_smoke(k, m, z)
	# 12: eight bowls of copper, one over the other. Right in summer
	_steps(k, m, z)


## where the ball of number 11 goes: to and fro across the tray, from one end to the other
static func _groove() -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 13:
		p.append(Vector3(-0.285 + 0.57 * j / 12.0, 0.0012, 0.135 * (1.0 if j % 2 == 0 else -1.0)))
	return p


## 6 and 26: a reed that fills, tips, and knocks on a stone; and under it, in the basin it fills, a bowl with a small hole in it
static func _bay_water(k: Kit, _m: RefCounted, z: Variant) -> void:
	var c := Vector3(-13.35, 0.0, -5.0)
	P.basin(k, c, 0.52, 0.66, "m.hone", {"w": 0.10, "low": 0.09})
	var q := Kit.new()
	q.lathe("hr.brass", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.004), V(0.10, 0.030), V(0.128, 0.075), V(0.130, 0.080), V(0.124, 0.080), V(0.096, 0.036), V(0.0, 0.010)]), 26)
	z.set_meta("bowl", [z.mover("Bowl_6", q, Transform3D(Basis.IDENTITY, c + Vector3(0.16, 0.56, 0.12))), c + Vector3(0.16, 0.555, 0.12)])
	# the reed, on a forked stick behind the basin; water comes to it out of the wall by a spout
	var a := c + Vector3(-0.62, 0.0, -0.44)
	for s: float in [-1.0, 1.0]:
		k.tube("hr.reed", PackedVector3Array([a + Vector3(s * 0.085, 0.0, s * 0.0), a + Vector3(s * 0.085, 1.16, 0.0)]), 0.021, 9, true)
	k.tube("hr.reed", PackedVector3Array([Vector3(-14.75, 1.66, a.z), Vector3(a.x - 0.12, 1.60, a.z), Vector3(a.x + 0.10, 1.56, a.z)]), 0.024, 9, true)
	k.push(k.at(a + Vector3(0.0, 0.0, 0.0)))
	k.tube("hr.brass", PackedVector3Array([Vector3(-0.10, 1.02, 0), Vector3(0.10, 1.02, 0)]), 0.007, 7, true)
	k.pop()
	var st := a + Vector3(-0.46, 0.0, 0.0)
	k.push(k.at(st))
	k.lathe("m.rock", PackedVector2Array([V(0.19, 0.0), V(0.20, 0.20), V(0.17, 0.50), V(0.12, 0.72), V(0.05, 0.795), V(0.0, 0.80)]), 11)
	k.pop()
	q = Kit.new()      # (its mouth toward +x, cut slantwise; closed at the middle)
	q.tube("hr.reed", PackedVector3Array([Vector3(-0.50, 0, 0), Vector3(-0.02, 0, 0), Vector3(0.40, 0, 0)]), 0.043, 14)
	for x: float in [-0.50, -0.20, 0.06, 0.33]:
		q.tube("hr.reed", PackedVector3Array([Vector3(x - 0.007, 0, 0), Vector3(x + 0.007, 0, 0)]), 0.0475, 14, true)
	q.tube("m.black", PackedVector3Array([Vector3(0.396, 0, 0), Vector3(0.402, 0, 0)]), 0.036, 12, true)
	z.set_meta("reed", [z.mover("Reed_26", q, Transform3D(Basis.IDENTITY, a + Vector3(0, 1.02, 0))), a + Vector3(0, 1.02, 0), st + Vector3(0, 0.8, 0)])
	k.sol_cyl(a, 0.16, 1.2)
	k.sol_cyl(st, 0.2, 0.8)
	card(k, 6, to(-13.45, 1.42, -3.562, 0.0))
	card(k, 26, to(-14.10, 1.42, -6.438, 180.0))


## 22: a labyrinth of incense, laid in ash on a table of stone. It is told by the nose
static func _bay_smoke(k: Kit, _m: RefCounted, z: Variant) -> void:
	k.push(to(-13.35, 0.0, -0.08, 90.0))
	k.bx("m.hone", -0.66, 0.66, -0.46, 0.66, 0.76, 0.46, 0.015)
	for s: float in [-1.0, 1.0]:
		k.bx("m.hone", s * 0.44 - 0.09, 0.0, -0.32, s * 0.44 + 0.09, 0.66, 0.32, 0.02)
	k.bx("hr.brass", -0.50, 0.76, -0.36, 0.50, 0.80, 0.36, 0.008, "t")
	k.band("hr.brass", R(-0.494, -0.354, 0.494, 0.354), R(-0.470, -0.330, 0.470, 0.330), 0.80)
	k.flat("m.shell", R(-0.47, -0.33, 0.47, 0.33), 0.789, true)
	var way := _maze()
	var at := int(way.size() * 0.58)
	for j in way.size() - 1:
		var a := Vector3(way[j].x, 0.0, way[j].y)
		var b := Vector3(way[j + 1].x, 0.0, way[j + 1].y)
		var d := (b - a).normalized() * 0.0065
		bar(k, "m.black" if j < at else "hr.old", a - d + Vector3(0, 0.7905 if j < at else 0.7945, 0), b + d + Vector3(0, 0.7905 if j < at else 0.7945, 0), 0.013, 0.003 if j < at else 0.011, {"caps": false, "skip": "b"})
	var e := Vector3(way[at].x, 0.798, way[at].y)
	k.ball("g.valve", e, 0.0085, 8)
	k.put(_smoke(k), k.at(e + Vector3(0, 0.004, 0)))
	card(k, 22, k.at(Vector3(0.82, 0.0, 0.36)), 1.02)
	# the woods it is laid of, in eight small drawers in the wall
	k.push(k.at(Vector3(0.0, 1.02, -1.39)))
	k.bx("m.maho", -0.44, 0.0, 0.0, 0.44, 0.44, 0.20, 0.006)
	for j in 8:
		var x := -0.33 + 0.22 * (j % 4)
		var y := 0.115 + 0.21 * (j / 4)
		k.bx("m.carv", x - 0.098, y - 0.09, 0.199, x + 0.098, y + 0.09, 0.208, 0.003)
		k.ball("hr.brass", Vector3(x, y, 0.219), 0.012, 9)
	k.pop()
	k.pop()
	k.sol_box(-13.81, 0.0, -0.74, -12.89, 0.8, 0.58)
	k.sol_box(-14.95, 0.9, -0.6, -14.55, 1.5, 0.44)
	z.set_meta("smells", Vector3(-13.35, 0.8, -0.08))


## a thread of smoke (part): a card a metre and a half high that turns to whoever looks
static func _smoke(k: Kit) -> String:
	if not k.has_part("hr_smoke"):
		var p := k.part("hr_smoke", 26.0)
		k.shadeless("hr_smoke")
		p.panel("hr.smoke", Vector3(-0.22, 0, 0), Vector3(0.22, 0, 0), Vector3(0.22, 1.7, 0), Vector3(-0.22, 1.7, 0), Vector3.BACK, Vector2(0, 1))
	return "hr_smoke"


## one line that comes round to where it began without crossing itself: up and down in combs, on either side of a middle
static func _maze() -> PackedVector2Array:
	var p := PackedVector2Array([V(-0.43, 0.29)])
	for j in 11:
		var x := -0.43 + 0.0782 * j
		p.append(V(x, 0.29 if j % 2 == 0 else 0.045))
		p.append(V(x + 0.0782, 0.29 if j % 2 == 0 else 0.045))
	p.append(V(0.4302, -0.29))
	for j in 11:
		var x := 0.4302 - 0.0782 * j
		p.append(V(x, -0.29 if j % 2 == 0 else -0.045))
		p.append(V(x - 0.0782, -0.29 if j % 2 == 0 else -0.045))
	p.append(V(-0.43, 0.0))
	return p


## 12: water that comes down over eight bowls, a day to each round of them; the last has a float in it, and a rod
static func _steps(k: Kit, _m: RefCounted, z: Variant) -> void:
	var c := V(-10.1, -13.75)
	var last := Vector3.ZERO
	k.push(k.at(Vector3(c.x, 0, c.y)))
	k.lathe("m.hone", PackedVector2Array([V(1.18, 0.0), V(1.18, 0.10), V(1.12, 0.14), V(1.06, 0.10), V(0.0, 0.10)]), 40)
	k.flat("water", P._disc(1.07, 36), 0.115, true)
	k.lathe("hr.old", PackedVector2Array([V(0.095, 0.10), V(0.085, 0.30), V(0.075, 3.55), V(0.10, 3.62), V(0.10, 3.70), V(0.0, 3.74)]), 14)
	k.pop()
	for j in 9:      # (one goes down round a post as a stair does)
		var a := 205.0 - 54.0 * j
		var y := 3.42 - 0.385 * j
		var r := 0.235 + 0.012 * j if j < 8 else 0.30
		var p := pol(c, a, 0.56 + 0.028 * j, y) if j < 8 else pol(c, a, 0.70, 0.12)
		k.push(k.at(p))
		if j < 8:
			k.lathe("hr.copper", PackedVector2Array([V(0.0, -0.17), V(r * 0.45, -0.165), V(r * 0.85, -0.10), V(r, 0.0), V(r + 0.012, 0.004), V(r + 0.004, 0.012), V(r - 0.010, 0.0), V(r * 0.80, -0.095), V(0.0, -0.155)]), 30)
			k.flat("water", P._disc(r * 0.93, 24), -0.028, true)
		else:
			k.lathe("glass", PackedVector2Array([V(0.155, 0.0), V(0.155, 0.62), V(0.165, 0.63)]), 26)
			k.lathe("hr.copper", PackedVector2Array([V(0.0, 0.0), V(0.17, 0.0), V(0.17, 0.05), V(0.157, 0.055), V(0.156, 0.010), V(0.0, 0.010)]), 26)
			k.flat("water", P._disc(0.150, 24), 0.34, true)
			k.lathe("m.pale", PackedVector2Array([V(0.0, 0.335), V(0.085, 0.335), V(0.085, 0.365), V(0.0, 0.365)]), 18)
			k.tube("hr.brass", PackedVector3Array([Vector3(0, 0.36, 0), Vector3(0, 1.02, 0)]), 0.004, 6, true)
			k.ball("m.gilt", Vector3(0, 1.03, 0), 0.016, 9)
			k.bx("m.pale", 0.040, 0.63, -0.004, 0.075, 1.45, 0.004, 0.002)
			for q in 13:
				k.bx("m.lack", 0.041, 0.70 + 0.055 * q, -0.0052, 0.074 if q % 6 == 0 else 0.058, 0.703 + 0.055 * q, 0.0052, 0.0)
		k.pop()
		if j < 8:      # its arm, and the lip it runs out of
			var post := Vector3(c.x, y - 0.21, c.y)
			k.tube("hr.old", PackedVector3Array([post, Vector3(p.x, y - 0.185, p.z)]), 0.026, 8, true)
			k.lathe_at("hr.old", V(p.x, p.z), PackedVector2Array([V(0.085, y - 0.21), V(0.095, y - 0.165)]), 14)
		if j > 0:      # the water between the one and the next: a thread, from its lip
			var d := (p - last)
			d.y = 0.0
			var lip := last + d.normalized() * (0.235 + 0.012 * (j - 1)) + Vector3(0, -0.012, 0)
			var foot := lip + d.normalized() * 0.10
			foot.y = (y - 0.028) if j < 8 else 0.46
			var pts := PackedVector3Array()
			for q in 7:
				var t := q / 6.0
				pts.append(Vector3(lerpf(lip.x, foot.x, t), lerpf(lip.y, foot.y, t * t), lerpf(lip.z, foot.z, t)))
			k.tube("glass", pts, PackedFloat32Array([0.006, 0.0052, 0.0045, 0.004, 0.0036, 0.0034, 0.0045]), 6)
			k.tube("hr.copper", PackedVector3Array([lip - d.normalized() * 0.03 + Vector3(0, 0.004, 0), lip + d.normalized() * 0.035 + Vector3(0, -0.004, 0)]), 0.010, 7)
		last = p
	k.sol_cyl(Vector3(c.x, 0, c.y), 1.15, 0.6)
	k.sol_cyl(Vector3(c.x, 0, c.y), 0.9, 3.6)
	card(k, 12, to(-8.72, 0.0, -13.15, 140.0), 1.05)
	z.set_meta("stair", Vector3(c.x, 1.4, c.y))


static func _south_side(k: Kit, m: RefCounted, z: Variant) -> void:
	# 38: a box with no hole in it. It is right in the dark
	k.push(to(1.62, 0.0, HS, 0.0))
	k.push(k.at(Vector3(0, 1.18, 0)))
	_shelf(k, 0.60, 0.30)
	k.bx("m.black", -0.19, 0.0, 0.04, 0.19, 0.34, 0.27, 0.004)
	k.lathe_z("m.lack", Vector3(0, 0.17, 0.269), 0.036, 0.007, 20)
	k.pop()
	card(k, 38, k.at(Vector3(0.0, 0.90, 0.012)), 0.0, NONE)
	k.sol_box(-0.32, 0.95, 0.0, 0.32, 1.54, 0.31)
	k.pop()
	# 17: two on one board. They were hung as they are and have gone against one another ever since
	k.push(to(3.12, 0.0, HS, 0.0))
	k.bx("hr.beamo", -0.62, 2.12, 0.0, 0.62, 2.78, 0.045, 0.012)
	for s: float in [-1.0, 1.0]:
		k.bx("hr.old", s * 0.31 - 0.18, 2.20, 0.045, s * 0.31 + 0.18, 2.70, 0.135, 0.02)
	card(k, 17, k.at(Vector3(0.0, 1.42, 0.012)))
	k.pop()
	for s: float in [-1.0, 1.0]:
		face_of(k, z, "Pair_%d" % int(s), to(3.12 - s * 0.31, 2.46, HS - 0.142, 0.0), 0 if s < 0.0 else 7, 0.145, {"wide": 0.08, "deep": 0.012, "off": 0.08})
		var q := Kit.new()
		bob(q, 0.66, "m.iron", "hr.brass", 0.060, true, 0.0035)
		swing(z, "Pendulum_17_%d" % int(s), q, to(3.12 - s * 0.31, 2.205, HS - 0.10, 0.0), 6.5, TAU * sqrt(0.66 / G), {"p": 0.0 if s < 0.0 else PI, "tick": 0.5 if s < 0.0 else 0.0, "pitch": 1.3})
	# where they are mended: a bench, a lamp, four stools, and over it on the wall whatever has teeth
	_bench(k, m, z)
	# 20: a tree, as old as the house. A pin wherever a new Abbot came
	k.push(to(-4.30, 1.98, HS, 0.0))
	_slice(k)
	card(k, 20, k.at(Vector3(1.32, -0.55, 0.012)))
	k.pop()
	k.sol_box(-5.4, 0.75, HS - 0.16, -3.2, 3.2, HS)
	# 30: the stars as they stand over the house, and the mountains in front of them
	k.push(to(-7.62, 2.34, HS, 0.0))
	k.lathe_z("hr.old", Vector3.ZERO, 0.80, 0.03, 48)
	hoop(k, "hr.brass", Vector3.ZERO, PackedVector2Array([V(0.80, 0.0), V(0.80, 0.085), V(0.785, 0.095), V(0.755, 0.085), V(0.755, 0.030)]), 60)
	var hz := PackedVector2Array()
	for j in 41:
		var t := j / 40.0
		var a := lerpf(200.0, 340.0, t)
		hz.append(V(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * 0.757)
	for j in 41:
		var t := 1.0 - j / 40.0
		var x := lerpf(-0.711, 0.711, t)
		var ridge := -0.17 + 0.075 * absf(sin(x * 7.1 + 1.0)) + 0.045 * absf(sin(x * 15.7)) + 0.020 * sin(x * 41.0)
		hz.append(V(x, maxf(ridge, -sqrt(maxf(0.0, 0.757 * 0.757 - x * x)))))
	P.slab(k, "hr.brass", hz, 0.066, 0.074)
	card(k, 30, k.at(Vector3(0.0, -1.02, 0.012)))
	k.pop()
	hands(z, "Stars_30", _stars(), to(-7.62, 2.34, HS - 0.045, 0.0), 23.93, 0.0)
	# 35: a spring as large as a cart's wheel. Somebody winds it on the first day of the year, with a bar
	k.push(to(-10.75, 0.0, 5.30, 20.0))
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 0.46, 0, 0)))
		k.bx("hr.old", -0.05, 0.0, -0.24, 0.05, 0.09, 0.24, 0.01)
		bar(k, "hr.old", Vector3(-s * 0.02, 0.05, 0.0), Vector3(-s * 0.18, 0.78, 0.0), 0.10, 0.09, {"up": Vector3.BACK})
		k.pop()
	k.push(k.at(Vector3(0, 0.80, 0)))
	hoop(k, "m.iron", Vector3.ZERO, PackedVector2Array([V(0.62, -0.11), V(0.65, -0.11), V(0.65, 0.11), V(0.62, 0.11), V(0.62, -0.11)]), 52)
	k.lathe_z("m.iron", Vector3(0, 0, -0.105), 0.62, 0.012, 44)
	var in_ := PackedVector3Array()
	var out_ := PackedVector3Array()
	for j in 300:
		var a := j * 0.196
		var r := 0.085 + 0.52 * pow(j / 299.0, 0.86)
		in_.append(Vector3(cos(a) * r, sin(a) * r, -0.085))
		out_.append(Vector3(cos(a) * r, sin(a) * r, 0.080))
	k.sheet("hr.steel", [in_, out_], false, 1.0, true)
	k.lathe_z("hr.brass", Vector3(0, 0, -0.10), 0.075, 0.225, 22)
	k.bx("hr.brass", -0.026, -0.026, 0.12, 0.026, 0.026, 0.19, 0.003)
	gear(k, "hr.brass", Vector3(0, 0, 0.125), 0.20, 44, 0.014)
	k.pop()
	card(k, 35, k.at(Vector3(0.80, 0.0, 0.34)), 1.02)
	k.pop()
	k.sol_cyl(Vector3(-10.75, 0, 5.30), 0.58, 1.4)
	# 34: a rod that stands on its lower end and nods
	k.push(k.at(Vector3(-1.95, 0.0, 5.10)))
	k.prism("hr.old", Kit.cruci(0.20, 0.15, 2, 0.04), 0.0, 0.09, {})
	k.prism("hr.old", Kit.cruci(0.13, 0.10, 2, 0.03), 0.09, 0.46, {})
	card(k, 34, k.at(Vector3(0.0, 0.28, -0.104), PI), 0.0, NONE)
	k.pop()
	k.sol_box(-2.17, 0.0, 4.94, -1.73, 1.9, 5.26)
	var q := Kit.new()
	q.tube("m.iron", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(0, 1.36, 0)]), 0.006, 8, true)
	q.lathe("hr.brass", PackedVector2Array([V(0.0, 0.93), V(0.020, 0.93), V(0.052, 1.00), V(0.052, 1.04), V(0.020, 1.11), V(0.0, 1.11)]), 20)
	swing(z, "Rod_34", q, to(-1.95, 0.45, 5.10, 0.0), 13.0, 4.6, {"tick": 0.7, "pitch": 0.55})


## number 30's sky, a disc that turns: its middle at the origin, toward +z
static func _stars() -> Kit:
	var q := Kit.new()
	q.lathe_z("m.lack", Vector3(0, 0, -0.012), 0.752, 0.014, 56)
	var g := RandomNumberGenerator.new()
	g.seed = 30
	for j in 190:
		var r := 0.72 * sqrt(g.randf())
		var a := g.randf() * TAU
		var s := 0.0032 + 0.0085 * pow(g.randf(), 5.0)
		if absf(sin(a * 1.0 + 0.7) * r - 0.05) < 0.10:      # (they stand closer along one band)
			s *= 0.7
		var c := Vector3(cos(a) * r, sin(a) * r, 0.0032)
		var pts := PackedVector3Array()
		for e in 6:
			pts.append(c + Vector3(cos(TAU * e / 6.0), sin(TAU * e / 6.0), 0) * s)
		q.face("m.gilt", pts, Vector3.BACK)
	hoop(q, "m.gilt", Vector3(0.10, -0.06, 0.002), PackedVector2Array([V(0.502, 0.0), V(0.502, 0.004), V(0.494, 0.004), V(0.494, 0.0)]), 48)
	q.lathe_z("hr.brass", Vector3(0, 0, 0.002), 0.026, 0.03, 16)
	return q


## number 20: a slice of a tree, its bark on, and nine pins in it
static func _slice(k: Kit) -> void:
	var r := func(a: float) -> float: return 1.12 * (1.0 + 0.026 * sin(a * 3.0 + 0.6) + 0.016 * sin(a * 7.0 + 2.0) + 0.009 * sin(a * 17.0))
	var n := 56
	var B := Vector3.BACK
	var bark := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var b0 := PackedVector3Array()
	var b1 := PackedVector3Array()
	var b2 := PackedVector3Array()
	var uv := func(p: Vector3) -> Vector2: return V(p.x + 0.543 * 2.6, -p.y + 0.531 * 2.6)
	for j in n:
		var a := TAU * j / n
		var b := TAU * (j + 1) / n
		var A := Vector3(cos(a), sin(a), 0) * (r.call(a) as float) + Vector3(0, 0, 0.115)
		var C_ := Vector3(cos(b), sin(b), 0) * (r.call(b) as float) + Vector3(0, 0, 0.115)
		var O_ := Vector3(0, 0, 0.115)
		M.q4(k, "hr.slice", [O_, A, C_, C_], [B, B, B, B], [uv.call(O_), uv.call(A), uv.call(C_), uv.call(C_)])
	for j in n + 1:
		var a := TAU * j / n
		var d := Vector3(cos(a), sin(a), 0)
		var q: float = r.call(a)
		b0.append(d * (q - 0.004) + Vector3(0, 0, 0.115))
		b1.append(d * (q + 0.040) + Vector3(0, 0, 0.100))
		b2.append(d * (q + 0.045))
	bark = [b0, b1, b2]
	k.sheet("t.bark", bark, true, -1.0)
	for s: Array in [[-0.55, -0.92], [0.55, -0.92]]:      # (two hooks it stands on)
		k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(s[0], float(s[1]) - 0.16, 0.012), Vector3(s[0], float(s[1]) - 0.10, 0.15), Vector3(s[0], float(s[1]) + 0.05, 0.15)]), 0.05, 4), 0.014, 7, true)
	# (797 rings; a pin where each of nine came: 71 years, 89, 102, 87, 99, 82, 91, 102, and 74 till now)
	var y := 0
	for j in 9:
		var rr := 1.10 * pow(float(y) / 797.0, 0.72) + 0.012
		var a := 2.2 - 0.05 * j
		var p := Vector3(cos(a) * rr, sin(a) * rr, 0.115)
		k.tube("m.iron", PackedVector3Array([p, p + Vector3(0, 0, 0.030)]), 0.0035, 6)
		k.ball("m.gilt", p + Vector3(0, 0, 0.036), 0.0115, 10)
		k.tube("m.lacr", PackedVector3Array([p + Vector3(0, 0, 0.012), p + Vector3(0.012, -0.05 - 0.006 * (j % 3), 0.016)]), 0.0022, 5)
		k.quad("m.parch", p + Vector3(-0.012, -0.105, 0.014), p + Vector3(0.036, -0.105, 0.014), p + Vector3(0.036, -0.050, 0.016), p + Vector3(-0.012, -0.050, 0.016), B)
		y += [71, 89, 102, 87, 99, 82, 91, 102, 74][j] as int


## the menders' bench, against the south wall: four places at it, a clock in pieces, and the wall behind it full of wheels
static func _bench(k: Kit, m: RefCounted, z: Variant) -> void:
	k.push(to(6.65, 0.0, HS - 0.42, 0.0))
	k.put(P.table(k, 4.5, 0.74, {"key": "hr.old", "h": 0.78}), Transform3D.IDENTITY)
	var g := RandomNumberGenerator.new()
	g.seed = 39
	# on the wall: a board with pegs
	k.push(k.at(Vector3(0, 0, -0.42)))
	k.bx("hr.old", -2.16, 1.10, 0.0, 2.16, 2.42, 0.030, 0.010)
	k.bx("hr.beamo", -2.20, 2.42, 0.0, 2.20, 2.48, 0.075, 0.008)
	k.bx("hr.beamo", -2.20, 1.04, 0.0, 2.20, 1.10, 0.075, 0.008)
	var spots: Array = []
	for j in 46:
		for t in 40:
			var r := lerpf(0.185, 0.040, pow(j / 45.0, 0.6)) * g.randf_range(0.85, 1.1)
			var c := V(g.randf_range(-2.08 + r, 2.08 - r), g.randf_range(1.16 + r, 2.37 - r))
			var ok := true
			for s: Array in spots:
				if (s[0] as Vector2).distance_to(c) < float(s[1]) + r + 0.018:
					ok = false
					break
			if ok:
				spots.append([c, r])
				gear(k, ["hr.brass", "hr.brass", "m.brz", "m.iron2", "hr.steel"][j % 5], Vector3(c.x, c.y, 0.034), r, maxi(10, int(r * 260.0)), 0.007, 4 + j % 3)
				k.tube("m.iron", PackedVector3Array([Vector3(c.x, c.y, 0.02), Vector3(c.x, c.y, 0.062)]), 0.0045, 6, true)
				break
	k.pop()
	k.push(k.at(Vector3(0, 0, -0.42)))
	_faces(k)
	k.pop()
	k.sol_box(-2.25, 0.0, -0.37, 2.25, 0.78, 0.37)
	k.pop()
	for x: float in [5.05, 6.10, 7.20, 8.25]:
		k.put(P.stool(k, "hr.old"), k.at(Vector3(x, 0, 4.80), x))
		k.sol_cyl(Vector3(x, 0, 4.80), 0.18, 0.46)
	for q: Array in [[9.75, 5.60, 0.0], [10.12, 5.50, 0.8]]:
		k.put(P.jar(k, 0.14, 0.38, "m.pot", true), k.at(Vector3(q[0], 0, q[1]), q[2]))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.15, 0.4)


## each hangs from one nail, and says what it said when it was taken down; some have lost their hands, and of some there is only the hoop
static func _faces(k: Kit) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 40
	var spots: Array = [[V(-1.22, 4.22), 0.45], [V(0.98, 4.60), 0.35], [V(0.10, 3.36), 0.39], [V(-1.74, 3.10), 0.26], [V(1.68, 3.42), 0.33], [V(0.02, 4.98), 0.22]]
	for j in 44:
		for t in 60:
			var r := lerpf(0.23, 0.080, pow(j / 43.0, 0.6)) * g.randf_range(0.88, 1.12)
			var c := V(g.randf_range(-2.15 + r, 2.15 - r), g.randf_range(2.68 + r, 5.42 - r))
			if c.y + r > 5.48 - 0.16 * c.x * c.x:      # (they thin out toward the top)
				continue
			var ok := true
			for s: Array in spots:
				if (s[0] as Vector2).distance_to(c) < (float(s[1]) + r) * 1.10 + 0.030:
					ok = false
					break
			if ok:
				spots.append([c, r])
				break
	var ids: Array = [0, 3, 1, 8, 2, 7, 0, 4, 9, 3, 6, 8, 1]
	var rims: Array = ["hr.brass", "hr.old", "m.iron2", "hr.brass", "m.lack", "m.brz", "hr.old"]
	for j in spots.size():
		var c: Vector2 = spots[j][0]
		var r: float = spots[j][1]
		var empty := j % 9 == 7
		k.push(Transform3D(Basis(Vector3.BACK, g.randf_range(-0.20, 0.20)), Vector3(c.x, c.y, 0.014)))
		k.tube("m.iron", PackedVector3Array([Vector3(0, r * 1.11 + 0.010, -0.014), Vector3(0, r * 1.11 + 0.014, 0.022)]), 0.0030, 5, true)
		rim(k, rims[(j * 3) % 7], Vector3.ZERO, r, r * 0.09, 0.022 + 0.03 * r)
		if not empty:
			disc(k, "hr.dial", ids[j % 13], Vector3(0, 0, 0.001), r, 32)
			if j % 4 == 2:
				k.lathe_z("m.black", Vector3(0, 0, 0.0014), maxf(0.006, r * 0.045), 0.0006, 12)
			else:
				var dark := "m.lack" if int(ids[j % 13]) not in [2, 4] else "m.gilt"
				var at := g.randf() * TAU
				for q: Array in [[at, 0.58, 0.055, 0.004], [fposmod(at * 24.0, TAU), 0.84, 0.040, 0.009]]:
					k.push(Transform3D(Basis(Vector3.BACK, q[0]), Vector3.ZERO))
					hand(k, dark, r * float(q[1]), r * float(q[2]), 0.22, q[3])
					k.pop()
		k.pop()


## what whoever winds them pushes round the hall: four steps on wheels, a post to hold on to, and at its side the cranks. It has been left where the round had come to
static func _winder(k: Kit, xf: Transform3D) -> void:
	k.push(xf)
	var w := 0.30
	for e: float in [-1.0, 1.0]:
		bar(k, "hr.old", Vector3(e * w, 0.155, 0.66), Vector3(e * w, 0.155, -0.47), 0.050, 0.070, {})
		bar(k, "hr.old", Vector3(e * w, 0.17, 0.60), Vector3(e * w, 1.135, -0.01), 0.040, 0.13, {"up": Vector3(0, 0.55, 0.83), "caps": false})
		bar(k, "hr.old", Vector3(e * w, 0.12, -0.42), Vector3(e * w, 2.02, -0.42), 0.050, 0.050, {"up": Vector3.BACK})
		bar(k, "hr.old", Vector3(e * w, 0.62, -0.42), Vector3(e * w, 0.62, 0.29), 0.034, 0.050, {})
		k.tube("hr.brass", Kit.bend(PackedVector3Array([Vector3(e * w, 1.96, -0.42), Vector3(e * w, 1.96, -0.10), Vector3(e * w, 1.12, 0.56), Vector3(e * w, 0.19, 0.63)]), 0.10, 4), 0.0135, 9, true)
		for zz: float in [0.57, -0.38]:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(e * (w + 0.044), 0.075, zz)))
			k.lathe_z("m.iron", Vector3(0, 0, -0.013), 0.075, 0.026, 22, true)
			k.lathe_z("hr.brass", Vector3(0, 0, -0.022), 0.021, 0.044, 12, true)
			k.pop()
	bar(k, "hr.old", Vector3(-w, 2.00, -0.42), Vector3(w, 2.00, -0.42), 0.044, 0.050, {})
	bar(k, "hr.old", Vector3(-w, 1.58, -0.42), Vector3(w, 1.58, -0.42), 0.034, 0.040, {})
	for j in 3:
		var y := 0.29 * (j + 1)
		var zz := 0.60 - (y - 0.17) * 0.632
		k.bx("hr.old", -w - 0.004, y - 0.030, zz - 0.105, w + 0.004, y, zz + 0.105, 0.007)
	k.bx("hr.old", -w - 0.035, 1.128, -0.455, w + 0.035, 1.165, 0.075, 0.008)
	k.bx("hr.old", -w, 0.190, -0.44, w, 0.212, 0.36, 0.004)
	# its side: a board, and on it five cranks, no two alike
	k.bx("hr.beamo", w + 0.017, 0.70, -0.44, w + 0.036, 0.90, 0.13, 0.004)
	for j in 5:
		var l := 0.095 + 0.016 * j
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.10 * sin(j * 4.0)), Vector3(w + 0.038, 0.84, 0.075 - 0.112 * j)))
		k.lathe_z("hr.brass", Vector3(0, 0, 0.0), 0.0135, 0.046, 12)
		P.slab(k, "m.iron2", PackedVector2Array([V(-0.010, 0.014), V(0.010, 0.014), V(0.007, -l), V(0.0, -l - 0.010), V(-0.007, -l)]), 0.030, 0.037)
		k.lathe_z("hr.old", Vector3(0, -l + 0.004, 0.037), 0.0095, 0.058, 10)
		k.pop()
	# on its top the oil: a can with a long neck, a rag; below, a basket with what was taken off on the way
	k.push(k.at(Vector3(-0.14, 1.165, -0.25), 0.7))
	k.lathe("hr.brass", PackedVector2Array([V(0.070, 0.0), V(0.074, 0.010), V(0.070, 0.055), V(0.040, 0.100), V(0.016, 0.128), V(0.016, 0.150), V(0.021, 0.156), V(0.0, 0.158)]), 26)
	k.tube("hr.brass", PackedVector3Array([Vector3(0.050, 0.070, 0), Vector3(0.120, 0.150, 0), Vector3(0.225, 0.205, 0)]), PackedFloat32Array([0.0085, 0.0055, 0.0026]), 8, true)
	k.tube("hr.brass", Kit.bend(PackedVector3Array([Vector3(-0.030, 0.108, 0), Vector3(-0.100, 0.120, 0), Vector3(-0.112, 0.020, 0), Vector3(-0.068, 0.022, 0)]), 0.025, 4), 0.0045, 7)
	k.pop()
	var rows: Array = []
	for i in 9:
		var row := PackedVector3Array()
		for c in 13:
			var u := -1.0 + c / 6.0
			var over := maxf(0.0, (i - 5) / 3.0)
			row.append(Vector3(0.13 + u * 0.10 + 0.008 * sin(i * 1.7), 1.169 + 0.014 * (0.5 + 0.5 * sin(i * 1.3 + c * 1.1)) * (1.0 - over) - 0.17 * over, -0.10 + 0.182 * minf(1.0, i / 5.0) + 0.010 * sin(c * 1.4 + i) * over))
		rows.append(row)
	P.cloth(k, "c.white", rows)
	k.put(P.basket(k, 0.17, 0.24), k.at(Vector3(0.05, 0.212, -0.16)))
	k.ball("c.grey", Vector3(0.02, 0.405, -0.16), 0.115, 12, 0.45)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, 0.4), Vector3(0.09, 0.45, -0.13)))
	bob(k, 0.46, "hr.old", "hr.brass", 0.055)
	k.pop()
	k.sol_box(-w - 0.06, 0.0, -0.48, w + 0.09, 1.17, 0.12)
	k.sol_box(-w - 0.06, 0.0, 0.12, w + 0.06, 0.60, 0.68)
	k.sol_box(-w - 0.04, 1.17, -0.46, w + 0.04, 2.02, -0.38)
	k.pop()


## what stands between the trees and hangs from them
static func _among(k: Kit, m: RefCounted, z: Variant) -> void:
	# 5: a wheel that sand turns. Where the sand comes from one does not see; it is carried up again in the morning
	k.push(to(-8.75, 0.0, 2.55, 58.0))
	for e: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			bar(k, "hr.old", Vector3(s * 0.74, 0.05, e * 0.36), Vector3(s * 0.05, 3.30, e * 0.30), 0.11, 0.11, {"up": Vector3.BACK})
		k.bx("hr.old", -0.86, 0.0, e * 0.36 - 0.07, 0.86, 0.09, e * 0.36 + 0.07, 0.012)
		k.bx("hr.old", -0.50, 1.02, e * 0.345 - 0.035, 0.50, 1.12, e * 0.345 + 0.035, 0.008)
		k.push(k.at(Vector3(0, 1.62, e * 0.33)))
		k.lathe_z("hr.brass", Vector3(0, 0, -0.05), 0.075, 0.10, 18, true)
		k.pop()
	k.tube("m.iron", PackedVector3Array([Vector3(0, 1.62, -0.44), Vector3(0, 1.62, 0.44)]), 0.030, 12, true)
	k.push(k.at(Vector3(0.0, 0, 0)))      # the hopper, and what runs out of it
	k.taper("hr.old", R(-0.10, -0.10, 0.52, 0.10), 3.02, R(-0.36, -0.30, 0.72, 0.30), 3.50, {"bot": true})
	k.taper("m.days", R(-0.30, -0.24, 0.66, 0.24), 3.46, R(-0.06, -0.05, 0.42, 0.05), 3.60, {})
	k.lathe_at("hr.brass", V(0.40, 0.0), PackedVector2Array([V(0.035, 2.95), V(0.045, 3.03), V(0.0, 3.03)]), 12)
	k.tube("m.days", PackedVector3Array([Vector3(0.40, 2.96, 0), Vector3(0.40, 2.62, 0)]), PackedFloat32Array([0.007, 0.0045]), 6)
	k.pop()
	k.bx("hr.old", -0.80, 0.09, -0.29, 0.80, 0.13, 0.29, 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("hr.old", -0.80, 0.13, minf(s * 0.26, s * 0.29), 0.80, 0.30, maxf(s * 0.26, s * 0.29), 0.004)
		k.bx("hr.old", minf(s * 0.77, s * 0.80), 0.13, -0.26, maxf(s * 0.77, s * 0.80), 0.30, 0.26, 0.004)
	k.taper("m.days", R(-0.72, -0.255, 0.20, 0.255), 0.135, R(-0.36, -0.04, -0.20, 0.04), 0.34, {})
	card(k, 5, k.at(Vector3(0.86, 0.0, 0.62)), 1.02)
	k.sol_box(-0.86, 0.0, -0.44, 0.86, 2.9, 0.44)
	k.pop()
	var q := Kit.new()
	for e: float in [-1.0, 1.0]:
		q.push(q.at(Vector3(0, 0, e * 0.155)))
		P.wheel(q, 1.06, {"key": "hr.beamo", "spoke": "hr.beamo", "hub": "hr.brass", "d": 0.035, "rim": 0.10, "hubr": 0.13, "both": true, "glass": false, "lobes": false})
		q.pop()
	for j in 8:
		q.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
		# (a scoop: a floor, a back, two cheeks. It is filled at the top on the right, and lets go at the foot)
		q.bx("hr.copper", 0.93, -0.16, -0.135, 1.24, -0.148, 0.135, 0.002)
		q.bx("hr.copper", 1.228, -0.16, -0.135, 1.24, 0.13, 0.135, 0.002)
		for e: float in [-1.0, 1.0]:
			P.slab(q, "hr.copper", PackedVector2Array([V(0.93, -0.16), V(1.24, -0.16), V(1.24, 0.13)]), minf(e * 0.127, e * 0.135), maxf(e * 0.127, e * 0.135))
		q.pop()
	z.set_meta("sandwheel", [z.mover("Wheel_5", q, to(-8.75, 0.0, 2.55, 58.0) * Transform3D(Basis.IDENTITY, Vector3(0, 1.62, 0))), 0])
	# 7: a candle with a pin at every hour. When it has burnt so far the pin falls into the dish
	var c := pol(C, 247.5, RAD - 0.62)
	k.push(k.at(c))
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(sin(a) * 0.24, 0.012, cos(a) * 0.24), Vector3(sin(a) * 0.07, 0.10, cos(a) * 0.07), Vector3(0, 0.36, 0)]), 0.08, 4), 0.011, 7, true)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0.30, 0), Vector3(0, 0.98, 0)]), 0.012, 8)
	k.lathe("hr.brass", PackedVector2Array([V(0.0, 0.965), V(0.10, 0.970), V(0.150, 0.995), V(0.155, 1.012), V(0.148, 1.012), V(0.098, 0.985), V(0.0, 0.982)]), 28)
	k.lathe("m.days", PackedVector2Array([V(0.040, 0.982), V(0.037, 1.05), V(0.036, 1.43), V(0.033, 1.437), V(0.020, 1.430), V(0.0, 1.428)]), 18)
	for j in 7:      # (what has run down)
		var a := j * 0.9 + 0.3
		var h := 0.06 + 0.05 * ((j * 3) % 4)
		k.tube("m.days", PackedVector3Array([Vector3(sin(a) * 0.036, 1.43, cos(a) * 0.036), Vector3(sin(a) * 0.038, 1.43 - h, cos(a) * 0.038)]), PackedFloat32Array([0.005, 0.0075]), 6, true)
	for j in 9:
		var a := 2.4 * j
		var y := 1.40 - 0.046 * j
		k.tube("m.iron", PackedVector3Array([Vector3(sin(a) * 0.028, y, cos(a) * 0.028), Vector3(sin(a) * 0.060, y, cos(a) * 0.060)]), 0.0014, 5)
		k.ball("m.iron2", Vector3(sin(a) * 0.062, y, cos(a) * 0.062), 0.0042, 6)
	for j in 6:
		var a := 1.9 * j
		var p := Vector3(sin(a) * (0.065 + 0.008 * j), 0.989, cos(a) * (0.065 + 0.008 * j))
		k.tube("m.iron", PackedVector3Array([p, p + Vector3(cos(a * 3.0) * 0.034, 0.001, sin(a * 3.0) * 0.034)]), 0.0014, 5)
	k.put(P.flame(k, 0.024, 0.075), k.at(Vector3(0, 1.425, 0)))
	k.pop()
	k.sol_cyl(c, 0.16, 1.4)
	_on_tree(k, 7, 5, 90.0)
	# 10: a cord with knots in it, burning from below
	var h6 := pol(C, 292.5, RAD - 0.60)
	var pts := PackedVector3Array()
	for j in 15:
		pts.append(h6 + Vector3(0.006 * sin(j * 1.3), 3.78 - 2.42 * j / 14.0, 0.006 * cos(j * 1.7)))
	k.tube("m.rope", pts, 0.0075, 7)
	for j in 24:
		k.ball("m.rope", h6 + Vector3(0, 3.62 - 0.095 * j, 0), 0.0155, 8, 0.85)
	k.tube("m.rope", PackedVector3Array([h6 + Vector3(-0.03, 3.80, 0.03), h6 + Vector3(0.03, 3.80, -0.02), h6 + Vector3(0.0, 3.72, 0.0)]), 0.0075, 6)
	k.ball("g.valve", h6 + Vector3(0, 1.352, 0), 0.0105, 8, 1.3)
	k.push(k.at(Vector3(h6.x, 0, h6.z)))
	k.put(_smoke(k), k.at(Vector3(0.0, 1.36, 0.02)))
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.40), V(0.13, 0.41), V(0.21, 0.46), V(0.215, 0.475), V(0.20, 0.47), V(0.12, 0.43), V(0.0, 0.425)]), 26)
	k.lathe("m.shell", PackedVector2Array([V(0.150, 0.442), V(0.06, 0.465), V(0.0, 0.468)]), 18)
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		k.tube("m.iron", PackedVector3Array([Vector3(sin(a) * 0.20, 0.0, cos(a) * 0.20), Vector3(sin(a) * 0.13, 0.42, cos(a) * 0.13)]), 0.009, 7, true)
	k.pop()
	k.sol_cyl(Vector3(h6.x, 0, h6.z), 0.2, 0.47)
	_on_tree(k, 10, 6, 100.0)
	# 15: a lantern that its own lamp turns. What is cut out of it goes round the walls
	var h3 := pol(C, 157.5, RAD - 0.60)
	k.tube("m.rope", PackedVector3Array([h3 + Vector3(0, 3.80, 0), h3 + Vector3(0, 3.32, 0)]), 0.005, 6)
	k.push(k.at(h3))
	for j in 4:
		var a := TAU * j / 4.0
		k.tube("m.iron", PackedVector3Array([Vector3(0, 3.32, 0), Vector3(sin(a) * 0.10, 3.28, cos(a) * 0.10), Vector3(sin(a) * 0.05, 2.76, cos(a) * 0.05)]), 0.004, 6)
	k.lathe("hr.brass", PackedVector2Array([V(0.0, 2.70), V(0.05, 2.71), V(0.065, 2.75), V(0.058, 2.77), V(0.0, 2.755)]), 18)
	k.put(P.flame(k, 0.028, 0.085), k.at(Vector3(0, 2.765, 0)))
	k.pop()
	q = Kit.new()
	q.lathe("p.oil", PackedVector2Array([V(0.255, -0.27), V(0.245, 0.0), V(0.255, 0.27)]), 24)
	for y: float in [-0.27, 0.27]:
		q.lathe("m.lack", PackedVector2Array([V(0.246, y - 0.012), V(0.264, y - 0.012), V(0.264, y + 0.012), V(0.246, y + 0.012), V(0.246, y - 0.012)]), 24)
	for j in 8:      # (a fan of tin over the flame is what turns it)
		q.push(Transform3D(Basis(Vector3.UP, TAU * j / 8.0), Vector3(0, 0.27, 0)))
		q.face("hr.steel", PackedVector3Array([Vector3(-0.030, -0.012, 0.03), Vector3(0.030, 0.012, 0.03), Vector3(0.052, 0.018, 0.245), Vector3(-0.052, -0.018, 0.245)]), Vector3.UP)
		q.face("hr.steel", PackedVector3Array([Vector3(-0.030, -0.012, 0.03), Vector3(0.030, 0.012, 0.03), Vector3(0.052, 0.018, 0.245), Vector3(-0.052, -0.018, 0.245)]), Vector3.DOWN)
		q.pop()
		q.push(Transform3D(Basis(Vector3.UP, TAU * (j + 0.5) / 8.0), Vector3.ZERO))
		q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.155, 0.155, 0.10)), Vector3(0, -0.10 + 0.17 * (j % 2), 0.2535)))
		q.put(P.sigil(q, [8, 10, 6, 13, 9, 4, 14, 0][j], "m.lack", false), Transform3D.IDENTITY)
		q.pop()
		q.pop()
	z.set_meta("lantern", z.mover("Lantern_15", q, k.at(h3 + Vector3(0, 3.02, 0))))
	_on_tree(k, 15, 3, 340.0)
	# 18: fifteen, each a little shorter than the next. Every seventy-two seconds they are all of one mind
	k.bx("hr.old", 6.96, 4.45, -7.70, 7.08, 4.58, -2.30, 0.008)
	for zz: float in [-6.6, -3.4]:
		k.bx("m.iron", 6.945, 4.40, zz - 0.025, 7.095, 5.02, zz + 0.025, 0.0)
	for j in 15:
		var T := 72.0 / (20.0 + j)
		var L := G * pow(T / TAU, 2.0)
		var zz := -5.0 + 0.315 * (7 - j)
		q = Kit.new()
		bob(q, L, "m.iron", "hr.brass", 0.056, false, 0.0022)
		k.lathe_at("hr.brass", V(7.02, zz), PackedVector2Array([V(0.0, 4.435), V(0.014, 4.44), V(0.014, 4.452)]), 10)
		swing(z, "Wave_%d" % j, q, Transform3D(Basis.IDENTITY, Vector3(7.02, 4.44, zz)), 15.0, T, {"p": PI * 0.5})
	_on_tree(k, 18, 1, 60.0)
	# 24 is the roof. 25: a lamp whose oil is the clock
	_on_tree(k, 24, 0, 70.0)
	k.push(Transform3D(Basis(Vector3.UP, P.face(22.5)), pol(C, 202.5, RAD - 0.19)))
	k.push(k.at(Vector3(0, 1.62, 0)))
	k.bx("hr.old", -0.13, -0.03, -0.05, 0.13, 0.0, 0.24, 0.006)
	k.tube("m.iron", PackedVector3Array([Vector3(0, -0.24, 0.0), Vector3(0, -0.03, 0.19)]), 0.010, 6)
	k.lathe_at("m.lead", V(0, 0.12), PackedVector2Array([V(0.075, 0.0), V(0.075, 0.015), V(0.022, 0.04), V(0.016, 0.10), V(0.030, 0.14), V(0.030, 0.155), V(0.0, 0.155)]), 20)
	k.push(k.at(Vector3(0, 0.0, 0.12)))
	k.lathe("glass", PackedVector2Array([V(0.020, 0.155), V(0.058, 0.20), V(0.068, 0.26), V(0.060, 0.33), V(0.030, 0.375), V(0.018, 0.39)]), 22)
	k.lathe("hr.oil", PackedVector2Array([V(0.0, 0.158), V(0.018, 0.158), V(0.055, 0.20), V(0.064, 0.255), V(0.0, 0.256)]), 20)
	k.lathe("m.lead", PackedVector2Array([V(0.022, 0.385), V(0.026, 0.40), V(0.010, 0.42), V(0.0, 0.425)]), 14)
	k.bx("m.lead", 0.064, 0.17, -0.007, 0.071, 0.39, 0.007)
	for j in 9:
		k.bx("m.lack", 0.0705, 0.185 + 0.022 * j, -0.007, 0.0722, 0.188 + 0.022 * j, 0.007)
	k.tube("m.lead", PackedVector3Array([Vector3(0, 0.125, 0.0), Vector3(0, 0.150, 0.07), Vector3(0, 0.172, 0.115)]), PackedFloat32Array([0.012, 0.009, 0.007]), 8, true)
	k.put(P.flame(k, 0.020, 0.062), k.at(Vector3(0, 0.165, 0.116)))
	k.pop()
	k.pop()
	k.pop()
	_on_tree(k, 25, 4, 22.5, 1.22)
	_on_tree(k, 39, 7, 157.5)
	# the cards, copied out, on a stand by the door
	k.push(to(10.70, 0.0, -11.62, 180.0))
	k.lathe("m.gran", PackedVector2Array([V(0.21, 0.0), V(0.21, 0.05), V(0.16, 0.08), V(0.06, 0.10)]), 16)
	k.lathe("hr.old", PackedVector2Array([V(0.045, 0.08), V(0.040, 0.60), V(0.055, 0.88), V(0.09, 0.95), V(0.0, 0.95)]), 12)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.99, 0.0)))
	k.bx("hr.old", -0.33, -0.02, -0.22, 0.33, 0.012, 0.22, 0.006)
	k.bx("hr.old", -0.33, 0.012, 0.19, 0.33, 0.04, 0.22, 0.004)
	k.put(P.open_book(k), k.at(Vector3(0, 0.014, 0.0)))
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(10.70, 0, -11.62), 0.26, 1.0)
	_mending(k, m, z)


## a clock's card nailed to a tree: which tree, and which way it looks
static func _on_tree(k: Kit, n: int, tree: int, az: float, y := 1.45) -> void:
	var p := pol(C, 22.5 + 45.0 * tree, RAD, y) + S.pol(0.222, az)
	card(k, n, Transform3D(Basis(Vector3.UP, P.face(az)), p), 0.0, NONE if n in [7, 15, 25] else Vector3(0, 0.150, 0))


## what is on the menders' bench: a clock laid out in the order it came apart, a glass on an arm, a vice, small drawers
static func _mending(k: Kit, _m: RefCounted, _z: Variant) -> void:
	k.push(to(6.65, 0.78, HS - 0.42, 0.0))
	k.put(P.desk_lamp(k), k.at(Vector3(-0.42, 0, -0.20)))
	k.put(P.desk_lamp(k), k.at(Vector3(1.62, 0, -0.22)))
	k.flat("c.dark", R(0.72, -0.18, 1.46, 0.28), 0.003, true)
	var g := RandomNumberGenerator.new()
	g.seed = 13
	var x := 0.78
	for j in 16:      # (in two rows, from left to right, the largest first)
		var r := lerpf(0.050, 0.010, j / 15.0)
		if j == 8:
			x = 0.78
		k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(x + r, 0.004, -0.06 if j < 8 else 0.14)))
		gear(k, ["hr.brass", "hr.steel", "m.brz"][j % 3], Vector3.ZERO, r, maxi(8, int(r * 420.0)), 0.003)
		k.pop()
		x += r * 2.0 + 0.016
	for j in 14:
		var p := Vector3(0.80 + 0.045 * j, 0.0055, 0.235 + 0.008 * (j % 2))
		k.tube("hr.steel", PackedVector3Array([p, p + Vector3(0.010, 0, 0.020)]), 0.0022, 5, true)
	# a glass on an arm, over what is being looked at
	k.lathe_at("hr.brass", V(0.62, 0.02), PackedVector2Array([V(0.055, 0.0), V(0.055, 0.012), V(0.010, 0.022), V(0.007, 0.30), V(0.012, 0.32), V(0.0, 0.33)]), 14)
	k.tube("hr.brass", PackedVector3Array([Vector3(0.62, 0.30, 0.02), Vector3(0.88, 0.27, 0.05)]), 0.005, 6)
	k.lathe_at("hr.brass", V(0.97, 0.06), PackedVector2Array([V(0.088, 0.262), V(0.095, 0.262), V(0.095, 0.276), V(0.088, 0.276), V(0.088, 0.262)]), 26)
	k.lathe_at("glass", V(0.97, 0.06), PackedVector2Array([V(0.088, 0.269), V(0.05, 0.277), V(0.0, 0.280)]), 20)
	# number 13's own drawers, and a movement with its back off
	k.push(k.at(Vector3(-1.62, 0.0, -0.18)))
	k.bx("m.maho", -0.36, 0.0, -0.13, 0.36, 0.34, 0.13, 0.006)
	for j in 12:
		var a := -0.27 + 0.18 * (j % 4)
		var y := 0.06 + 0.108 * (j / 4)
		k.bx("m.carv", a - 0.082, y - 0.045, 0.129, a + 0.082, y + 0.045, 0.136 + (0.05 if j == 6 else 0.0), 0.002)
		k.ball("hr.brass", Vector3(a, y, 0.144 + (0.05 if j == 6 else 0.0)), 0.008, 8)
	k.pop()
	k.push(k.at(Vector3(-0.95, 0.0, 0.05)))
	for zz: float in [-0.05, 0.05]:
		k.bx("hr.brass", -0.11, 0.02, zz - 0.003, 0.11, 0.25, zz + 0.003, 0.004)
	for sx: float in [-1.0, 1.0]:
		for y: float in [0.04, 0.23]:
			k.tube("hr.brass", PackedVector3Array([Vector3(sx * 0.095, y, -0.07), Vector3(sx * 0.095, y, 0.07)]), 0.007, 8, true)
	for q: Array in [[0.0, 0.10, 0.066, 0.0], [0.045, 0.17, 0.042, 0.02], [-0.045, 0.185, 0.036, -0.02], [0.02, 0.215, 0.022, 0.03]]:
		gear(k, "hr.steel" if float(q[2]) < 0.04 else "hr.brass", Vector3(q[0], q[1], q[3]), q[2], int(float(q[2]) * 420.0), 0.004)
	k.pop()
	for j in 5:      # (files and drivers, laid by size)
		var a := Vector3(-0.10 + 0.045 * j, 0.008, 0.16)
		k.tube("hr.steel", PackedVector3Array([a, a + Vector3(0.004, 0, -0.10 - 0.012 * j)]), 0.0032, 6)
		k.tube("m.pale", PackedVector3Array([a, a + Vector3(0, 0, 0.085)]), 0.0085, 8, true)
	k.put(ware(k, "quire"), k.at(Vector3(0.28, 0.0, 0.10), 0.12))
	k.put(ware(k, "lens"), k.at(Vector3(0.52, 0.0, 0.22), 0.7))
	k.put(ware(k, "bowl"), k.at(Vector3(2.05, 0.0, 0.12), 0.0))
	k.pop()


# ------------------------------------------------------------------ the house's own, and the slow lamp
static func _middle(k: Kit, _m: RefCounted, z: Variant) -> void:
	k.push(k.at(Vector3(C.x, 0.0, C.y)))
	k.bx("hr.old", -0.42, 0.735, -0.42, 0.42, 0.775, 0.42, 0.008)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("hr.old", sx * 0.35 - 0.032, 0.0, sz * 0.35 - 0.032, sx * 0.35 + 0.032, 0.735, sz * 0.35 + 0.032, 0.006, "b")
	for e: float in [-1.0, 1.0]:
		k.bx("hr.old", -0.33, 0.625, e * 0.35 - 0.012, 0.33, 0.735, e * 0.35 + 0.012, 0.003, "ew")
		k.bx("hr.old", e * 0.35 - 0.012, 0.625, -0.33, e * 0.35 + 0.012, 0.735, 0.33, 0.003, "ns")
	# a tray, so that nothing of it is lost; a post, and a ridge on it for the beam to rock on
	k.lathe("hr.brass", PackedVector2Array([V(0.33, 0.775), V(0.36, 0.80), V(0.365, 0.80), V(0.34, 0.777), V(0.0, 0.777)]), 44)
	k.lathe("m.days", PackedVector2Array([V(0.30, 0.778), V(0.16, 0.783), V(0.05, 0.790), V(0.0, 0.790)]), 28)
	k.lathe("hr.brass", PackedVector2Array([V(0.075, 0.777), V(0.075, 0.792), V(0.020, 0.812), V(0.013, 0.84), V(0.011, 1.075), V(0.016, 1.09), V(0.0, 1.10)]), 16)
	card(k, 40, k.at(Vector3(0.0, 0.680, 0.3625)), 0.0, NONE)
	k.pop()
	k.sol_box(C.x - 0.42, 0.0, C.y - 0.42, C.x + 0.42, 0.80, C.y + 0.42)
	k.sol_cyl(Vector3(C.x, 0.8, C.y), 0.2, 0.5)
	var q := Kit.new()      # the beam, and on it a spout with a ridge in the middle: whichever side is up is given to
	P.slab(q, "hr.brass", PackedVector2Array([V(-0.285, -0.004), V(-0.02, -0.013), V(0.02, -0.013), V(0.285, -0.004), V(0.285, 0.004), V(0.03, 0.016), V(-0.03, 0.016), V(-0.285, 0.004)]), -0.005, 0.005)
	for s: float in [-1.0, 1.0]:
		q.tube("hr.brass", PackedVector3Array([Vector3(s * 0.285, 0.010, -0.012), Vector3(s * 0.285, 0.010, 0.012)]), 0.004, 7, true)
		q.face("hr.brass", PackedVector3Array([Vector3(0, 0.082, -0.022), Vector3(0, 0.082, 0.022), Vector3(s * 0.255, 0.034, 0.026), Vector3(s * 0.255, 0.034, -0.026)]), Vector3(s * 0.2, 1, 0))
		q.face("hr.brass", PackedVector3Array([Vector3(0, 0.079, -0.022), Vector3(0, 0.079, 0.022), Vector3(s * 0.255, 0.031, 0.026), Vector3(s * 0.255, 0.031, -0.026)]), Vector3(-s * 0.2, -1, 0))
		q.tube("hr.brass", PackedVector3Array([Vector3(s * 0.12, 0.010, 0), Vector3(s * 0.12, 0.056, 0)]), 0.0025, 5)
	var beam: Node3D = z.mover("Beam_40", q, k.at(Vector3(C.x, 1.10, C.y)))
	var pans: Array = [beam]
	for s: float in [-1.0, 1.0]:
		q = Kit.new()
		for j in 3:
			var a := TAU * j / 3.0
			q.tube("hr.brass", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(sin(a) * 0.082, -0.185, cos(a) * 0.082)]), 0.0012, 4)
		q.lathe("hr.brass", PackedVector2Array([V(0.0, -0.215), V(0.045, -0.212), V(0.080, -0.192), V(0.087, -0.184), V(0.082, -0.186), V(0.045, -0.206), V(0.0, -0.209)]), 24)
		q.lathe("m.days", PackedVector2Array([V(0.060, -0.200), V(0.030, -0.188 if s < 0.0 else -0.180), V(0.0, -0.178 if s < 0.0 else -0.160)]), 18)
		pans.append(z.mover("Pan_%d" % int(s), q, k.at(Vector3(C.x + s * 0.285, 1.10, C.y))))
	z.set_meta("balance", pans)
	# the thread
	q = Kit.new()
	q.quad("hr.thread", Vector3(-0.3, 1.19, 0), Vector3(0.3, 1.19, 0), Vector3(0.3, TOP - 0.62, 0), Vector3(-0.3, TOP - 0.62, 0), Vector3.BACK)
	var th: Node3D = z.mover("Day", q, k.at(Vector3(C.x, 0, C.y)))
	for c: Node in th.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).extra_cull_margin = 1.0
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.set_meta("thread", th)
	# 39: a lamp on a cord as long as the hall is high. It does not swing to and fro, it goes round
	var L := sqrt(pow(TOP - 0.16 - LOW, 2.0) + SLOW * SLOW)
	q = Kit.new()
	q.tube("m.rope", PackedVector3Array([Vector3.ZERO, Vector3(0, -L * 0.5, 0), Vector3(0, -L + 0.34, 0)]), 0.006, 6)
	q.push(q.at(Vector3(0, -L, 0)))
	q.lathe("m.iron", PackedVector2Array([V(0.0, 0.265), V(0.115, 0.232), V(0.122, 0.235), V(0.115, 0.245), V(0.020, 0.31), V(0.016, 0.345), V(0.0, 0.355)]), 24)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		q.tube("m.iron", PackedVector3Array([Vector3(sin(a) * 0.112, 0.238, cos(a) * 0.112), Vector3(sin(a) * 0.122, 0.10, cos(a) * 0.122), Vector3(sin(a) * 0.100, -0.045, cos(a) * 0.100)]), 0.0038, 6)
	q.lathe("g.oil", PackedVector2Array([V(0.088, -0.035), V(0.108, 0.06), V(0.104, 0.15), V(0.090, 0.22)]), 24)
	q.lathe("m.iron", PackedVector2Array([V(0.0, -0.105), V(0.035, -0.10), V(0.075, -0.07), V(0.104, -0.045), V(0.100, -0.036), V(0.0, -0.034)]), 24)
	q.pop()
	z.set_meta("slow", [z.mover("Slow", q, k.at(Vector3(C.x, TOP - 0.16, C.y))), L, TAU * sqrt((TOP - 0.16 - LOW) / G), atan2(SLOW, TOP - 0.16 - LOW)])


## outside the track one sits and listens: four benches, each cut to the curve of the beams overhead, and no two as long as each other
static func _round_it(k: Kit, z: Variant) -> void:
	k.push(k.at(Vector3(C.x, 0.0, C.y)))
	for b: Array in [[4.0, 50.0], [94.0, 162.0], [203.0, 266.0], [309.0, 351.0]]:
		var a0: float = b[0]
		var a1: float = b[1]
		var n := roundi((a1 - a0) / 3.5)
		k.prism("hr.seat", S.sector(4.40, 4.76, a0, a1, n), 0.412, 0.455, {"bot": true})
		var legs := roundi((a1 - a0) / 17.0)
		for j in legs + 1:
			k.push(S.turn(lerpf(a0 + 3.0, a1 - 3.0, j / float(legs)), 0.0))
			k.bx("hr.old", -0.026, 0.0, -4.715, 0.026, 0.413, -4.445, 0.008, "tb")
			k.pop()
		for j in legs:      # (a rail from leg to leg, for one's heels)
			var p0 := S.pol(4.58, lerpf(a0 + 3.0, a1 - 3.0, j / float(legs)), 0.135)
			var p1 := S.pol(4.58, lerpf(a0 + 3.0, a1 - 3.0, (j + 1) / float(legs)), 0.135)
			bar(k, "hr.old", p0, p1, 0.032, 0.05, {"caps": false})
		var m := roundi((a1 - a0) / 15.0)
		for j in m:
			k.sol_hull(_wedge(4.40, 4.76, lerpf(a0, a1, j / float(m)), lerpf(a0, a1, (j + 1) / float(m)), 0.0, 0.455))
	k.pop()
	var host: Node = z.host
	var p := S.pol(4.58, 232.0, 0.46) + Vector3(C.x, 0.0, C.y)
	z.use(p, "Sit down and listen", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * (p + Vector3(0, 0.72, 0)), z.transform * Vector3(C.x + 0.4, 3.6, C.y))):
			host.call("sound", "wood", z.transform * p, 0.3)
			host.call("toast", "From the middle", "After a while one does not hear forty any more. One hears one, and it is none of these.", 8.0)
		return true, {"id": "listen", "name": "A bench", "sub": "It goes round, like everything here", "reach": 2.3, "toward": p, "wide": 1.4})


# ------------------------------------------------------------------ the observatory
const WH := 5.15                           # its wall, and on it the rollers
const NW := 9.0                            # its flat side, where the door is
const STAIR := [248.0, 311.0]              # the stair's head and its foot (degrees round the wall)
const GAP := 0.74                          # the hole the pier goes through

static func _observatory(k: Kit, m: RefCounted, z: Variant) -> void:
	var c := OC
	var a0 := rad_to_deg(acos((c.y - NW) / OR))
	var x0 := sin(deg_to_rad(a0)) * OR
	var run := M.Bow.new(c, OR, a0, 360.0 - a0, true, 6.0)
	var face_ := M.Flat.new(V(-x0, NW), V(x0, NW), c)
	k.flat("f.brick", _round_floor(a0), 0.0, true)
	k.sol_floor(R(-5.2, 6.0, 5.2, 17.6), 0.0, 0.5)
	M.wall(k, "hr.night", run, 0.6, 0.0, WH, [], {})
	M.wall(k, "hr.night", face_, 0.9, 0.0, WH, [{"s": x0, "w": 1.2, "h": 2.3, "rise": 1.1, "deep": 0.05, "trim": ["hr.old", 0.10, 0.05], "nosill": true}], {"revkey": "hr.lime"})
	k.quad("m.hone", Vector3(-0.6, 0.004, 8.90), Vector3(0.6, 0.004, 8.90), Vector3(0.6, 0.004, NW + 0.02), Vector3(-0.6, 0.004, NW + 0.02), Vector3.UP)
	P.mould(k, "hr.old", run, 0.0, PackedVector2Array([V(0.028, 0.0), V(0.028, 0.20), V(0.012, 0.23), V(0.0, 0.23)]), [])
	# (a felt over the door: up here they work in the dark)
	P.hanging(k, m, "h.felt", 1.42, 2.42, {"p": Vector3(0.0, 2.50, NW + 0.055), "yaw": 0.0, "folds": 0.022})
	_rolls(k, x0)
	_ear_end(k)
	_pier(k)
	_deck(k, z, a0)
	_desk(k, m, z)
	_warm(k)
	_slate(k)
	_dome(k, z)
	_glass(k, m, z)


static func _round_floor(a0: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 41:
		var q := pol(OC, lerpf(a0, 360.0 - a0, j / 40.0), OR)
		p.append(V(q.x, q.z))
	return p


## the flat wall either side of the door: pigeonholes, and in them the years before, rolled up
static func _rolls(k: Kit, x0: float) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 374
	for s: float in [-1.0, 1.0]:
		var a := 0.86
		var b := x0 - 0.10
		k.push(k.at(Vector3(0, 0, NW)))
		var w := b - a
		var nx := 9
		var ny := 11
		var y0 := 0.34
		var ch := 0.205
		for j in nx + 1:
			var x := s * (a + w * j / nx)
			k.bx("hr.old", x - 0.008, y0, 0.0, x + 0.008, y0 + ch * ny, 0.26, 0.0)
		for j in ny + 1:
			k.bx("hr.old", minf(s * a, s * b) - 0.008, y0 + ch * j - 0.008, 0.0, maxf(s * a, s * b) + 0.008, y0 + ch * j + 0.008, 0.268, 0.0)
		k.bx("hr.old", minf(s * a, s * b) - 0.03, 0.0, 0.0, maxf(s * a, s * b) + 0.03, y0 - 0.008, 0.26, 0.006)
		k.bx("hr.old", minf(s * a, s * b) - 0.03, y0 + ch * ny + 0.008, 0.0, maxf(s * a, s * b) + 0.03, y0 + ch * ny + 0.05, 0.29, 0.006)
		var nm := "hr_roll"
		if not k.has_part(nm):
			var p := k.part(nm, 14.0)
			p.lathe_z("m.parch", Vector3(0, 0, -0.19), 0.030, 0.19, 9)
			p.lathe_z("m.black", Vector3(0, 0, 0.0), 0.010, 0.001, 7)
			p.tube("m.lacr", PackedVector3Array([Vector3(0.031, 0, -0.08), Vector3(0.0, 0.031, -0.08), Vector3(-0.031, 0, -0.08), Vector3(0, -0.031, -0.08), Vector3(0.031, 0, -0.08)]), 0.002, 4)
		for i in nx:
			for j in ny:
				if (i * 5 + j * 3) % 11 == 0:
					continue
				var n := g.randi_range(1, 5)
				var cx := s * (a + w * (i + 0.5) / nx)
				var cy := y0 + ch * j + 0.042
				for q in n:
					k.put(nm, Transform3D(Basis(Vector3.BACK, g.randf() * TAU), Vector3(cx + (0.034 * (q % 2) - 0.017) * (0.0 if n == 1 else 1.0), cy + 0.054 * floorf(q / 2.0), 0.235 + g.randf_range(-0.03, 0.035))))
		k.pop()
		k.sol_box(minf(s * a, s * b), 0.0, NW, maxf(s * a, s * b), 2.7, NW + 0.27)


## the stone the glass stands on. It goes down through the floor, and through the floor above, and touches neither
static func _pier(k: Kit) -> void:
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	k.flat("m.black", P._disc(0.70, 40), 0.003, true)
	k.lathe("m.gran", PackedVector2Array([V(0.62, -0.05), V(0.62, 0.42), V(0.58, 0.46), V(0.54, 0.46), V(0.50, 0.60), V(0.47, 2.2), V(0.45, 3.70), V(0.50, 3.80), V(0.54, 3.86), V(0.54, 3.98), V(0.50, 4.00), V(0.0, 4.00)]), 40)
	k.lathe("hr.brass", PackedVector2Array([V(0.735, 0.0), V(0.735, 0.010), V(0.70, 0.010), V(0.70, 0.0)]), 40)
	k.pop()
	k.sol_cyl(Vector3(OC.x, 0, OC.y), 0.60, 4.0)


## the floor one looks from, and the stair up to it along the wall
static func _deck(k: Kit, _z: Variant, a0: float) -> void:
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	var th := 0.17
	var ri := 3.27
	var from: float = STAIR[1] - 4.0      # (over the lowest steps it is closed again: there one has room enough)
	k.prism("hr.boards", S.sector(GAP, ri, 0.0, 180.0, 30), DECK - th, DECK, {"bot": true, "botkey": "hr.old"})
	k.prism("hr.boards", S.sector(GAP, ri, 180.0, 360.0, 30), DECK - th, DECK, {"bot": true, "botkey": "hr.old"})
	k.prism("hr.boards", S.sector(ri, OR + 0.05, from, 360.0 - a0 + 6.0, 4), DECK - th, DECK, {"bot": true, "botkey": "hr.old"})
	k.prism("hr.boards", S.sector(ri, OR + 0.05, a0 - 6.0, float(STAIR[0]), 40), DECK - th, DECK, {"bot": true, "botkey": "hr.old"})
	# (a chord of it north, up to the flat wall)
	for a in 12:
		var s := lerpf(-a0 - 6.0, a0 + 6.0, a / 12.0)
		var e := lerpf(-a0 - 6.0, a0 + 6.0, (a + 1) / 12.0)
		k.prism("hr.boards", S.sector(ri, minf(OR + 0.05, 3.46 / cos(deg_to_rad(maxf(absf(s), absf(e))))), s, e, 1), DECK - th, DECK, {"bot": true, "botkey": "hr.old"})
	for q: Array in [[GAP, ri, 0.0, 360.0], [ri, OR + 0.1, a0 - 6.0, STAIR[0]], [ri, OR + 0.1, from, 360.0 + a0 + 6.0]]:
		var n := ceili((float(q[3]) - float(q[2])) / 15.0)
		for j in n:
			k.sol_floor(S.sector(q[0], q[1], lerpf(q[2], q[3], float(j) / n), lerpf(q[2], q[3], float(j + 1) / n), 1), DECK, th)
	# eight beams go to the wall from a ring round the pier, and the ring stands on eight posts
	for j in 8:
		var a := 22.5 + 45.0 * j
		var p := S.pol(GAP + 0.16, a)
		var far := OR + 0.02 if j != 6 else ri - 0.10      # (one of them would go through whoever climbs: it ends in a piece that goes from the one before to the one after)
		bar(k, "hr.beamo", S.pol(GAP + 0.10, a, DECK - th - 0.10), S.pol(far, a, DECK - th - 0.10), 0.12, 0.20, {"caps": false, "skip": "t"})
		k.tube("hr.old", PackedVector3Array([p, p + Vector3(0, DECK - th - 0.18, 0)]), PackedFloat32Array([0.062, 0.052]), 10)
		k.sol_cyl(p, 0.07, 2.6)
	for a: float in [0.0, 90.0, 180.0, 270.0]:
		S.plate(k, "hr.beamo", [V(a, 0.0), V(a + 45.0, 0.0), V(a + 90.0, 0.0)], GAP, GAP + 0.10, DECK - th, 0.22, false)
	S.plate(k, "hr.beamo", [V(247.5, 0.0), V(262.5, 0.0), V(277.5, 0.0), V(292.5, 0.0), V(307.5, 0.0), V(322.5, 0.0), V(337.5, 0.0)], ri - 0.17, ri - 0.05, DECK - th, 0.22, false)
	# a low ring of brass, so that nobody puts a foot on the stone
	k.lathe("hr.brass", PackedVector2Array([V(GAP + 0.055, DECK), V(GAP + 0.055, DECK + 0.045), V(GAP + 0.03, DECK + 0.045), V(GAP + 0.03, DECK)]), 40)
	# the stair
	var up := 15
	S.flight(k, "hr_tread", ri, OR - 0.02, STAIR[0], STAIR[1], DECK, DECK, up, "hr.boards", "hr.old", {"th": 0.055})
	S.plate(k, "hr.old", [V(STAIR[0], DECK), V(float(STAIR[1]) + 2.0, 0.0)], ri - 0.045, ri + 0.01, 0.02, 0.30)
	S.rail(k, [V(STAIR[0], DECK), V(STAIR[1], DECK / up)], ri - 0.02, [], {"key": "hr.brass", "thin": "m.iron", "h": 0.95, "lines": [0.32, 0.63]})
	k.pop()
	# (round the opening, on the deck: along its inner side and across its far end)
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	var pts := PackedVector3Array()
	for j in 9:
		pts.append(S.pol(ri - 0.05, lerpf(float(STAIR[0]) + 9.0, from, j / 8.0), DECK + 0.95))
	pts.append(S.pol(OR - 0.03, from, DECK + 0.95))
	k.tube("hr.brass", pts, 0.021, 9, true)
	for h: float in [0.35, 0.65]:
		var low := PackedVector3Array()
		for p in pts:
			low.append(p - Vector3(0, 0.95 - h, 0))
		k.tube("m.iron", low, 0.009, 6)
	for j: int in [0, 3, 6, 8, 9]:
		k.tube("m.iron", PackedVector3Array([pts[j], pts[j] - Vector3(0, 0.95, 0)]), 0.014, 7)
	for j in 9:
		var h := PackedVector3Array()
		for p: Vector3 in [pts[j], pts[j + 1]]:
			for y: float in [0.0, 1.05]:
				h.append(Vector3(p.x, DECK + y, p.z))
				h.append(Vector3(p.x, DECK + y, p.z) + Vector3(-p.x, 0, -p.z).normalized() * 0.05)
		k.sol_hull(h)
	k.pop()


## a desk that follows the wall, and over it the same piece of the sky, night by night
static func _desk(k: Kit, _m: RefCounted, _z: Variant) -> void:
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	var a0 := 104.0
	var a1 := 232.0
	k.prism("hr.old", S.sector(3.52, OR - 0.005, a0, a1, 26), 0.735, 0.78, {"bot": true})
	for j in 7:
		var a := lerpf(a0 + 3.0, a1 - 3.0, j / 6.0)
		k.push(S.turn(a, 0.0))
		k.bx("hr.old", -0.03, 0.0, -OR + 0.03, 0.03, 0.735, -3.60, 0.005)
		k.pop()
	for j in 4:
		k.sol_hull(_wedge(3.52, OR, lerpf(a0, a1, j / 4.0), lerpf(a0, a1, (j + 1) / 4.0), 0.0, 0.78))
	# the drawings: two rows of twenty, the last night on the right
	var w := 0.33
	var h := 0.39
	for j in 40:
		var a := a1 - 7.0 - (j % 20) * rad_to_deg(0.352 / OR)
		var y := 1.17 if j < 20 else 1.60
		var id := j
		k.push(S.turn(a + 0.5 * sin(j * 5.0), y + 0.006 * sin(j * 3.0)))
		var d := OR - 0.012
		k.push(Transform3D(Basis(Vector3.BACK, 0.012 * sin(j * 7.0)), Vector3(0, 0, -d)))
		M.q4(k, "hr.draw", [Vector3(-w * 0.5, 0, 0), Vector3(w * 0.5, 0, 0), Vector3(w * 0.5, h, 0), Vector3(-w * 0.5, h, 0)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(id + 0.002, 1), V(id + 0.998, 1), V(id + 0.998, 0), V(id + 0.002, 0)])
		k.ball("hr.brass", Vector3(0, h - 0.012, 0.002), 0.006, 6)
		k.pop()
		k.pop()
	k.prism("hr.old", S.sector(OR - 0.05, OR, a0 + 4.0, a1 - 2.0, 26), 2.03, 2.055, {"bot": true})
	# what lies on it: three frames with beads, papers, a lamp to each
	for q: Array in [[124.0, 0.1], [165.0, -0.2], [207.0, 0.15]]:
		k.push(S.turn(q[0], 0.78))
		k.push(k.at(Vector3(0.0, 0, -3.86)))
		k.put(_abacus(k), k.at(Vector3(-0.36, 0, 0.02), 0.25 + float(q[1])))
		k.put(ware(k, "quire"), k.at(Vector3(0.06, 0, 0.08), PI + float(q[1])))
		k.put(ware(k, "pen"), k.at(Vector3(0.30, 0, 0.10), 0.5))
		k.put(ware(k, "ink"), k.at(Vector3(0.40, 0, -0.08), 0.0))
		k.pop()
		k.pop()
	for a: float in [124.0, 165.0, 207.0]:
		k.put(P.stool(k, "hr.old"), k.at(S.pol(3.12, a), a))
		k.sol_cyl(S.pol(3.12, a), 0.18, 0.46)
	k.push(S.turn(150.6, 0.78))      # (last night's book)
	k.put(P.open_book(k), k.at(Vector3(0, 0.0, -3.84)))
	k.pop()
	for a: float in [139.0, 186.0]:
		k.push(S.turn(a, 0.78))
		k.put(P.desk_lamp(k), k.at(Vector3(0, 0, -4.02)))
		k.pop()
	k.pop()


## round the wall over the deck a black band to write on, a ledge under it with what one writes with, and over it the degrees by which the roof is turned
static func _slate(k: Kit) -> void:
	var y0 := 3.67
	var y1 := 4.97
	var r := OR - 0.012
	for j in 92:
		var a := 42.0 + 3.0 * j
		var b := a + 3.0
		var na := -S.pol(1.0, a)
		var nb := -S.pol(1.0, b)
		var ua := deg_to_rad(a - 42.0) * r
		var ub := deg_to_rad(b - 42.0) * r
		M.q4(k, "hr.chalk", [pol(OC, a, r, y0), pol(OC, b, r, y0), pol(OC, b, r, y1), pol(OC, a, r, y1)], [na, nb, nb, na], [V(ua, 0.0), V(ub, 0.0), V(ub, y1 - y0), V(ua, y1 - y0)])
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	for q: Array in [[42.0, 180.0], [180.0, 318.0]]:
		k.prism("hr.old", S.sector(OR - 0.080, OR + 0.01, q[0], q[1], 24), y0 - 0.030, y0, {"bot": true})
		k.prism("hr.old", S.sector(OR - 0.030, OR + 0.01, q[0], q[1], 24), y1, y1 + 0.018, {"bot": true})
	for a: float in [42.0, 318.0]:
		k.push(S.turn(a, 0.0))
		k.bx("hr.old", -0.016, y0 - 0.030, -OR - 0.01, 0.016, y1 + 0.018, -OR + 0.034, 0.002)
		k.pop()
	var g := RandomNumberGenerator.new()
	g.seed = 27
	for j in 19:      # pieces of chalk, most of them no longer than a joint of a finger; three rags
		var a := g.randf_range(100.0, 243.0)
		var l := g.randf_range(0.018, 0.062)
		var t := g.randf_range(-0.5, 0.5)
		k.push(S.turn(a, y0 + 0.0052) * k.at(Vector3(0, 0, -OR + 0.052), t))
		k.tube("m.white", PackedVector3Array([Vector3(-l * 0.5, 0, 0), Vector3(l * 0.5, 0, 0)]), 0.0052, 7, true)
		k.pop()
	for q: Array in [[117.0, "c.grey"], [171.0, "c.white"], [226.0, "c.grey"]]:
		k.push(S.turn(q[0], y0) * k.at(Vector3(0, 0, -OR + 0.042), 0.2))
		var rows: Array = []
		for i in 7:
			var row := PackedVector3Array()
			for c in 13:
				var u := -1.0 + c / 6.0
				row.append(Vector3(u * 0.075 + 0.006 * sin(i * 2.1), 0.020 * (1.0 - u * u) * (0.6 + 0.4 * sin(i * 1.9 + c)) + 0.004 - (0.085 * maxf(0.0, (i - 4) / 2.0)), -0.030 + 0.075 * minf(1.0, i / 4.0) + 0.006 * sin(c * 1.3) * float(i > 4)))
			rows.append(row)
		P.cloth(k, q[1], rows)
		k.pop()
	k.pop()


## under the stair: what one puts on to sit up there with the roof open. Five pegs and four coats; and what the roof wants, grease and a broom, for the slot lets in the snow as well
static func _warm(k: Kit) -> void:
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	k.prism("hr.old", S.sector(OR - 0.028, OR, 235.5, 268.5, 10), 1.66, 1.76, {"bot": true})
	var pegs := [238.5, 245.5, 252.5, 259.5, 266.0]
	for j in 5:
		k.push(S.turn(pegs[j], 1.71))
		k.tube("hr.old", PackedVector3Array([Vector3(0, 0, -OR + 0.02), Vector3(0, 0.012, -OR + 0.095), Vector3(0, 0.030, -OR + 0.110)]), 0.010, 7, true)
		k.pop()
		if j != 3:
			k.push(S.turn(pegs[j], 1.70))
			k.put(_coat(k, ["c.maro", "c.grey", "c.maro", "", "c.grey"][j], j), k.at(Vector3(0, 0, -OR + 0.055), [0.05, -0.04, 0.03, 0.0, -0.06][j]))
			k.pop()
	k.push(S.turn(259.5, 1.72))      # (on the fourth peg a scarf, and a cap over it)
	k.tube("c.wool", PackedVector3Array([Vector3(-0.055, -0.62, -OR + 0.055), Vector3(-0.045, -0.20, -OR + 0.075), Vector3(-0.012, 0.030, -OR + 0.100), Vector3(0.030, -0.16, -OR + 0.085), Vector3(0.050, -0.78, -OR + 0.055)]), PackedFloat32Array([0.034, 0.030, 0.020, 0.030, 0.036]), 8, true)
	k.ball("c.maro", Vector3(0.0, 0.018, -OR + 0.125), 0.088, 12, 0.72)
	k.pop()
	# a bench under them, and the felt boots: three pairs on it, one before it
	k.prism("hr.old", S.sector(OR - 0.44, OR - 0.03, 236.5, 268.0, 8), 0.385, 0.425, {"bot": true})
	for a: float in [238.5, 252.2, 266.0]:
		k.push(S.turn(a, 0.0))
		k.bx("hr.old", -0.028, 0.0, -OR + 0.05, 0.028, 0.385, -OR + 0.40, 0.006, "tb")
		k.pop()
	for j in 2:
		k.sol_hull(_wedge(OR - 0.46, OR, lerpf(236.0, 268.5, j / 2.0), lerpf(236.0, 268.5, (j + 1) / 2.0), 0.0, 0.43))
	for q: Array in [[241.0, 0.425, OR - 0.36, 0.10], [248.2, 0.425, OR - 0.35, -0.12], [262.8, 0.425, OR - 0.37, 0.05], [255.6, 0.0, OR - 0.66, 0.35]]:
		for e: float in [-1.0, 1.0]:
			k.push(S.turn(q[0], q[1]))
			k.put(_boot(k), k.at(Vector3(e * 0.072, 0, -float(q[2])), float(q[3]) * e))
			k.pop()
	# the grease for the rollers, with its stick; the broom
	k.push(S.turn(275.0, 0.0))
	k.put(P.jar(k, 0.15, 0.30, "m.pot", false), k.at(Vector3(0, 0, -OR + 0.22)))
	k.lathe_at("m.black", V(0.0, -OR + 0.22), PackedVector2Array([V(0.088, 0.255), V(0.040, 0.262), V(0.0, 0.270)]), 14)
	k.tube("m.pale", PackedVector3Array([Vector3(0.02, 0.18, -OR + 0.22), Vector3(-0.07, 0.47, -OR + 0.17)]), 0.011, 6, true)
	k.sol_cyl(Vector3(0, 0, -OR + 0.22), 0.16, 0.45)
	k.pop()
	k.push(S.turn(271.2, 0.0) * Transform3D(Basis(Vector3.RIGHT, -0.10) * Basis(Vector3.BACK, 0.05), Vector3(0, 0.0, -OR + 0.20)))
	k.tube("m.pale", PackedVector3Array([Vector3(0, 0.34, 0), Vector3(0, 1.52, 0)]), 0.012, 7, true)
	for j in 22:
		var a := j * 2.39996
		var r := 0.022 * sqrt((j + 0.5) / 22.0)
		k.tube("m.reed", PackedVector3Array([Vector3(cos(a) * r, 0.44, sin(a) * r * 0.7), Vector3(cos(a) * r * 1.6, 0.26, sin(a) * r), Vector3(cos(a) * r * 4.2, 0.01, sin(a) * r * 1.6)]), PackedFloat32Array([0.0050, 0.0055, 0.0030]), 4)
	k.tube("m.rope", PackedVector3Array([Vector3(0.026, 0.335, 0), Vector3(0, 0.335, 0.020), Vector3(-0.026, 0.335, 0), Vector3(0, 0.335, -0.020), Vector3(0.026, 0.335, 0)]), 0.006, 5)
	k.pop()
	k.pop()


## a long coat of felt with the wool inside, hung by its loop (part): the peg at the origin, the wall behind it at -z
static func _coat(k: Kit, key: String, n: int) -> String:
	var nm := "hr_coat_%s_%d" % [key, n % 3]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 30.0)
	var f := 1.7 * (n % 3)
	var long := 1.12 - 0.07 * (n % 3)
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		var w := lerpf(0.05, 0.205, smoothstep(0.0, 0.17, t)) + 0.045 * t
		var d := lerpf(0.028, 0.085, smoothstep(0.0, 0.25, t)) + 0.020 * t
		for c in 21:
			var a := PI * c / 20.0
			var g := (0.010 + 0.026 * t) * sin(c * 1.55 + f + t * 1.2) * smoothstep(0.10, 0.35, t)
			row.append(Vector3(-cos(a) * (w + g * 0.4), -0.015 - long * t, sin(a) * (d + g) + 0.004))
		rows.append(row)
	P.cloth(p, key, rows)
	# its hem and its collar are the wool that lines it
	var hem := PackedVector3Array()
	for q: Vector3 in (rows[12] as PackedVector3Array):
		hem.append(q + Vector3(0, 0.004, 0.004))
	p.tube("c.wool", hem, 0.013, 6)
	p.tube("c.wool", PackedVector3Array([Vector3(-0.075, -0.085, 0.030), Vector3(-0.055, -0.025, 0.055), Vector3(0.0, -0.008, 0.066), Vector3(0.055, -0.025, 0.055), Vector3(0.075, -0.085, 0.030)]), 0.024, 8, true)
	# the edge where it closes, and its two sleeves
	p.tube("c.wool", PackedVector3Array([Vector3(0.012, -0.045, 0.076), Vector3(0.020, -0.40, 0.122), Vector3(0.026, -0.80, 0.132), Vector3(0.020, -long, 0.124)]), 0.009, 5)
	for e: float in [-1.0, 1.0]:
		var s := PackedVector3Array([Vector3(e * 0.165, -0.115, 0.030), Vector3(e * 0.222, -0.20, 0.042), Vector3(e * 0.245, -0.42, 0.050 + 0.012 * sin(f + e)), Vector3(e * 0.238, -0.69, 0.055)])
		p.tube(key, s, PackedFloat32Array([0.050, 0.062, 0.060, 0.056]), 9)
		p.tube("c.wool", PackedVector3Array([Vector3(e * 0.238, -0.675, 0.055), Vector3(e * 0.237, -0.715, 0.056)]), 0.061, 9, true)
	return nm


## a boot of felt (part), its heel near the origin, its toe toward +z
static func _boot(k: Kit) -> String:
	var nm := "hr_boot"
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 22.0)
	p.tube("c.grey", PackedVector3Array([Vector3(0, 0.345, -0.006), Vector3(0, 0.215, 0.0), Vector3(0, 0.115, 0.012), Vector3(0, 0.066, 0.060), Vector3(0, 0.053, 0.130), Vector3(0, 0.045, 0.190), Vector3(0, 0.040, 0.222)]), PackedFloat32Array([0.062, 0.057, 0.058, 0.060, 0.053, 0.043, 0.020]), 11, true)
	p.lathe_at("m.black", V(0.0, -0.006), PackedVector2Array([V(0.048, 0.3465), V(0.0, 0.3465)]), 12)
	p.lathe_at("c.maro", V(0.0, -0.006), PackedVector2Array([V(0.064, 0.312), V(0.065, 0.346), V(0.050, 0.349)]), 12)
	return nm


static func _wedge(r0: float, r1: float, a0: float, a1: float, y0: float, y1: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	var e := cos(deg_to_rad((a1 - a0) * 0.5))
	for a: float in [a0, a1]:
		for y: float in [y0, y1]:
			p.append(S.pol(r0, a, y))
			p.append(S.pol(r1, a, y))
	for y: float in [y0, y1]:
		p.append(S.pol(r1 / e, (a0 + a1) * 0.5, y))
	return p


## a frame with beads on ten wires (part): one reckons with it, and it says nothing
static func _abacus(k: Kit) -> String:
	if k.has_part("hr_abacus"):
		return "hr_abacus"
	var p := k.part("hr_abacus", 22.0)
	for s: float in [-1.0, 1.0]:
		p.bx("m.maho", -0.17, 0.0, s * 0.10 - 0.008, 0.17, 0.022, s * 0.10 + 0.008, 0.002)
		p.bx("m.maho", s * 0.17 - 0.008, 0.0, -0.108, s * 0.17 + 0.008, 0.022, 0.108, 0.002)
	p.bx("m.maho", -0.17, 0.0, -0.046, 0.17, 0.020, -0.036, 0.001)
	for j in 10:
		var x := -0.148 + 0.0329 * j
		p.tube("hr.brass", PackedVector3Array([Vector3(x, 0.011, -0.10), Vector3(x, 0.011, 0.10)]), 0.0016, 4)
		for b in 7:
			var z := (-0.030 + 0.016 * b if b < (j * 3) % 6 else 0.090 - 0.016 * (6 - b)) if b < 5 else (-0.056 - 0.017 * (b - 5) - (0.012 if (j + b) % 3 == 0 else 0.0))
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.011, z)))
			p.lathe("m.lacr" if j % 3 == 0 else "hr.old", PackedVector2Array([V(0.0, -0.0070), V(0.0065, -0.0055), V(0.0125, 0.0), V(0.0065, 0.0055), V(0.0, 0.0070)]), 9)
			p.pop()
	return "hr_abacus"


## the cone: it stands on rollers, it has a slot, and one goes round with it by a rope. The slot is toward -z of its own axes
static func _dome(k: Kit, z: Variant) -> void:
	# what it runs on
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	k.prism("hr.old", S.sector(OR - 0.13, OR + 0.55, 0.0, 180.0, 24), WH - 0.02, WH + 0.06, {"bot": true})
	k.prism("hr.old", S.sector(OR - 0.13, OR + 0.55, 180.0, 360.0, 24), WH - 0.02, WH + 0.06, {"bot": true})
	k.lathe("m.iron2", PackedVector2Array([V(OR + 0.02, WH + 0.06), V(OR + 0.02, WH + 0.085), V(OR + 0.07, WH + 0.085), V(OR + 0.07, WH + 0.06)]), 72)
	for j in 16:
		k.push(S.turn(22.5 * j + 7.0, WH + 0.145))
		k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0, -(OR + 0.09))))
		k.lathe_z("hr.brass", Vector3(0, 0, 0.0), 0.062, 0.05, 16, true)
		k.lathe_z("m.iron", Vector3(0, 0, 0.05), 0.018, 0.02, 10)
		k.pop()
		k.pop()
	k.pop()
	var q := Kit.new()
	var hw := 0.62
	var y0 := WH + 0.20
	var prof := func(y: float) -> float: return lerpf(OR + 0.10, 0.36, (y - y0) / (14.1 - y0))
	var top := 11.6
	var skin := func(ya: float, yb: float, slot: bool, n: int) -> void:
		var rows: Array = []
		for j in n + 1:
			var y := lerpf(ya, yb, float(j) / n)
			var r: float = prof.call(y)
			var s := rad_to_deg(asin(clampf(hw / r, 0.0, 0.999))) if slot else 0.0
			var row := PackedVector3Array()
			for c in 61:
				row.append(S.pol(r, lerpf(s, 360.0 - s, c / 60.0), y))
			rows.append(row)
		q.sheet("hr.boards", rows, false, 1.0)
	skin.call(y0, top, true, 7)
	skin.call(top, 14.1, false, 3)
	q.flat("hr.old", P._disc(0.40, 20), 14.08, false)
	# its ribs, its hoops, the two jambs of the slot and the lintel over it
	for j in 15:
		var a := 22.5 * (j + 1)
		bar(q, "hr.beamo", S.pol((prof.call(y0) as float) - 0.09, a, y0), S.pol((prof.call(13.6) as float) - 0.05, a, 13.6), 0.075, 0.15, {"up": S.pol(1.0, a, 0.52), "caps": false, "skip": "t"})
	for y: float in [6.9, 8.7, 10.5]:
		var r: float = prof.call(y)
		var s := rad_to_deg(asin(hw / r))
		for j in 16:
			var a := 22.5 * j if j > 0 else s
			var b := 22.5 * (j + 1) if j < 15 else 360.0 - s
			bar(q, "hr.old", S.pol(r - 0.10, a, y), S.pol(r - 0.10, b, y), 0.09, 0.09, {"caps": false})
	for s: float in [-1.0, 1.0]:
		var lo: float = prof.call(y0)
		var hi: float = prof.call(top)
		bar(q, "hr.beamo", Vector3(s * (hw + 0.055), y0, -sqrt(lo * lo - hw * hw) + 0.02), Vector3(s * (hw + 0.055), top, -sqrt(hi * hi - hw * hw) + 0.02), 0.11, 0.24, {"up": Vector3(0, 0.5, -1.0)})
	var ht: float = prof.call(top)
	q.bx("hr.beamo", -hw - 0.11, top - 0.03, -ht - 0.04, hw + 0.11, top + 0.12, -ht + 0.26, 0.01)
	# the ring at its foot, a skirt over the rollers, and the rope
	for j in 32:
		var a := 11.25 * j
		var r := OR + 0.10
		bar(q, "hr.beamo", S.pol(r, a, y0 + 0.02), S.pol(r, a + 11.25, y0 + 0.02), 0.20, 0.22, {"caps": false, "on": 1.0 + (j % 5)})
	var rope := PackedVector3Array()
	for j in 65:
		rope.append(S.pol(OR - 0.055, 360.0 * j / 64.0, y0 - 0.02 - 0.05 * absf(sin(TAU * j / 8.0 * 0.5))))
	q.tube("m.rope", rope, 0.013, 7)
	q.tube("hr.brass", Kit.bend(PackedVector3Array([Vector3(0, 5.33, -OR), Vector3(0, 5.33, -OR + 0.165), Vector3(0, 5.02, -OR + 0.165), Vector3(0, 4.952, -OR + 0.040)]), 0.03, 4), 0.0055, 7, true)      # (a finger of brass on it says which way the slot looks)
	for j in 8:      # (eight ends of it hang down within reach)
		var p := S.pol(OR - 0.07, 45.0 * j, y0 - 0.02)
		q.tube("m.rope", PackedVector3Array([p, p + Vector3(0.0, -0.55, 0.0), p + Vector3(0.01, -1.02, 0.01)]), 0.010, 6)
		q.ball("m.rope", p + Vector3(0.01, -1.05, 0.01), 0.024, 8)
	z.set_meta("cone", z.mover("Cone", q, S.turn(LOOK, 0.0).translated(Vector3(OC.x, 0, OC.y))))


## the long glass, on a fork that turns on the pier. Its far end is toward -z
static func _glass(k: Kit, m: RefCounted, z: Variant) -> void:
	k.push(k.at(Vector3(OC.x, 0, OC.y)))
	k.lathe("m.brz", PackedVector2Array([V(0.40, 4.00), V(0.40, 4.05), V(0.34, 4.08), V(0.20, 4.10), V(0.0, 4.10)]), 32)
	for j in 72:
		k.push(S.turn(5.0 * j, 4.0505))
		k.quad("m.lack", Vector3(-0.0018, 0, -0.395), Vector3(0.0018, 0, -0.395), Vector3(0.0018, 0, -0.360 if j % 6 == 0 else -0.378), Vector3(-0.0018, 0, -0.360 if j % 6 == 0 else -0.378), Vector3.UP)
		k.pop()
	k.pop()
	var f := Kit.new()      # the fork
	f.lathe("m.brz", PackedVector2Array([V(0.31, 4.085), V(0.31, 4.12), V(0.15, 4.18), V(0.11, 4.28), V(0.13, 4.36), V(0.0, 4.38)]), 28)
	f.bx("m.brz", -0.25, 4.32, -0.065, 0.25, 4.42, 0.065, 0.02)
	for s: float in [-1.0, 1.0]:
		f.bx("m.brz", s * 0.235 - 0.032, 4.38, -0.060, s * 0.235 + 0.032, 5.0, 0.060, 0.014)
		f.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3(s * 0.262, 5.0, 0)))
		f.lathe_z("hr.brass", Vector3.ZERO, 0.085, 0.045, 22, true)
		f.pop()
	f.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.31, 5.0, 0)))      # (the wheel by which it goes up and down)
	P.wheel(f, 0.17, {"key": "hr.brass", "d": 0.018, "glass": false, "lobes": true, "both": true})
	f.pop()
	var q := Kit.new()
	var ax := func(prof_: PackedVector2Array, key: String, seg: int) -> void:      # (turned about -z: x how far from the axis, y how far out)
		q.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
		q.lathe(key, prof_, seg)
		q.pop()
	ax.call(PackedVector2Array([V(0.0, -1.95), V(0.078, -1.95), V(0.078, -1.90), V(0.100, -1.88), V(0.106, -1.80), V(0.118, 0.0), V(0.128, 2.85), V(0.128, 2.90)]), "hr.brass", 30)
	ax.call(PackedVector2Array([V(0.128, 2.86), V(0.148, 2.88), V(0.150, 3.30), V(0.158, 3.31), V(0.158, 3.34), V(0.140, 3.34), V(0.138, 2.95)]), "hr.brass", 30)
	ax.call(PackedVector2Array([V(0.134, 2.96), V(0.07, 2.985), V(0.0, 2.992)]), "glass", 24)
	for y: float in [-1.35, -0.62, 0.72, 1.55, 2.35]:
		var r := lerpf(0.106, 0.128, (y + 1.8) / 4.65) + 0.001
		ax.call(PackedVector2Array([V(r, y - 0.035), V(r + 0.009, y - 0.030), V(r + 0.009, y + 0.030), V(r, y + 0.035)]), "m.brz", 30)
	ax.call(PackedVector2Array([V(0.16, -0.16), V(0.16, 0.16), V(0.118, 0.18), V(0.118, -0.18), V(0.16, -0.16)]), "m.brz", 30)
	ax.call(PackedVector2Array([V(0.046, -2.20), V(0.048, -1.93)]), "hr.brass", 22)
	ax.call(PackedVector2Array([V(0.032, -2.35), V(0.046, -2.33), V(0.052, -2.28), V(0.046, -2.20)]), "m.lack", 22)
	ax.call(PackedVector2Array([V(0.030, -2.335), V(0.046, -2.36), V(0.060, -2.415), V(0.062, -2.415), V(0.050, -2.355), V(0.044, -2.33)]), "m.black", 22)      # (a cup for the eye)
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 2.334)))
	disc(q, "hr.eye", 0, Vector3.ZERO, 0.0315, 32)
	q.pop()
	# a small glass on its back for finding things, and lead at the light end
	q.tube("hr.brass", PackedVector3Array([Vector3(0.0, 0.175, 1.92), Vector3(0.0, 0.180, 1.10)]), 0.022, 12, true)
	for y: float in [1.80, 1.22]:
		q.bx("m.brz", -0.012, 0.10, y - 0.012, 0.012, 0.165, y + 0.012, 0.002)
	ax.call(PackedVector2Array([V(0.115, -1.60), V(0.150, -1.59), V(0.150, -1.47), V(0.115, -1.46)]), "m.lead", 26)
	q.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-0.055, -0.0, 2.02)))
	P.wheel(q, 0.045, {"key": "hr.brass", "d": 0.008, "glass": false, "lobes": false, "both": true})
	q.pop()
	z.set_meta("glass", [z.mover("Fork", f, S.turn(LOOK, 0.0).translated(Vector3(OC.x, 0, OC.y))), z.mover("Glass", q, _aimed(LOOK))])
	# a small table by the wall, a chair, somebody's cap; a jar of water
	k.push(k.at(pol(OC, 160.0, 3.72, DECK), P.face(340.0)))
	k.put(P.low_table(k, 0.86, 0.44, 0.46, "hr.old"), Transform3D.IDENTITY)
	k.put(ware(k, "quire"), k.at(Vector3(-0.16, 0.46, 0.0), 0.2))
	k.put(ware(k, "pen"), k.at(Vector3(0.10, 0.46, 0.05), 0.9))
	P.light_butter(k, Vector3(0.30, 0.46, -0.05))
	k.sol_box(-0.43, 0.0, -0.22, 0.43, 0.46, 0.22)
	k.pop()
	for st: Array in [[178.0, 3.45], [232.0, 3.62]]:
		k.put(P.stool(k, "hr.old"), k.at(pol(OC, st[0], st[1], DECK)))
		k.sol_cyl(pol(OC, st[0], st[1], DECK), 0.18, 0.46)
	k.put(P.jar(k, 0.13, 0.34, "m.pot", true), k.at(pol(OC, 130.0, 4.02, DECK)))
	k.sol_cyl(pol(OC, 130.0, 4.02, DECK), 0.14, 0.42)


## how the glass lies in the world when it is turned to an azimuth
static func _aimed(az: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -deg_to_rad(az)) * Basis(Vector3.RIGHT, deg_to_rad(UP)), PIVOT)


# ------------------------------------------------------------------ the roofs
const LINE := [Vector3(22.05, 2.75, -1.45), Vector3(34.62, 12.95, 4.62)]      # the washing's line: its foot, and the window it runs up to

## lead, in sheets as wide as a man can turn over, a roll between every two
static func _lead(k: Kit, x0: float, z0: float, x1: float, z1: float) -> void:
	k.flat("m.lead", R(x0, z0, x1, z1), 0.0, true)
	k.sol_floor(R(x0, z0, x1, z1), 0.0, 0.5)
	var n := maxi(1, roundi((x1 - x0) / 0.92))
	for j in range(1, n):
		var x := lerpf(x0, x1, float(j) / n)
		k.bx("hr.roll", x - 0.024, 0.0, z0, x + 0.024, 0.030, z1, 0.011, "b")


## slats to walk on, from a to b
static func _duck(k: Kit, a: Vector2, b: Vector2, w := 1.30) -> void:
	var nm := "hr_duck_%d" % roundi(w * 100.0)
	if not k.has_part(nm):
		k.part(nm, 60.0).bx("hr.grey", -w * 0.5, 0.030, -0.046, w * 0.5, 0.054, 0.046, 0.005, "b")
	var d := (b - a).normalized()
	var L := a.distance_to(b)
	var yaw := atan2(-d.x, -d.y)
	var side := V(-d.y, d.x)
	for s: float in [-1.0, 1.0]:
		var o := side * s * (w * 0.5 - 0.16)
		bar(k, "hr.grey", Vector3(a.x + o.x, 0.016, a.y + o.y), Vector3(b.x + o.x, 0.016, b.y + o.y), 0.07, 0.032, {"skip": "b"})
	var n := int(L / 0.118)
	for j in n:
		var p := a + d * (0.05 + (L - 0.10) * j / (n - 1.0))
		k.put(nm, Transform3D(Basis(Vector3.UP, yaw + 0.010 * sin(j * 2.3)), Vector3(p.x, 0.0, p.y)))


static func _east(k: Kit, m: RefCounted, z: Variant) -> void:
	_lead(k, 21.6, -20.7, 30.9, 18.1)
	k.sol_box(30.9, -0.3, -21.2, 31.4, 1.25, 6.95)
	k.sol_box(30.9, -0.3, 9.05, 31.4, 1.25, 18.6)
	k.sol_box(21.0, -0.3, -21.2, 31.4, 1.25, -20.7)
	k.sol_box(15.0, -0.3, 18.1, 31.4, 1.25, 18.6)
	# the stair's house: red walls, a black band, a barrel of lead
	var x0: float = HOUSE[0]
	var z0: float = HOUSE[1]
	var x1: float = HOUSE[2]
	var z1: float = HOUSE[3]
	var e := M.Flat.new(V(x1, z1), V(x1, z0), V(40, -9))
	M.wall(k, "m.red", e, 0.50, 0.0, 6.0, [{"s": z1 + 9.6, "w": 1.2, "h": 2.4, "rise": 1.1, "trim": ["m.black", 0.16, 0.035]}], {"revkey": "m.red", "sillkey": "m.hone"})
	for q: Array in [[M.Flat.new(V(x1, z0), V(x0, z0), V(17, -30)), z0], [M.Flat.new(V(x0, z1), V(x1, z1), V(17, 20)), z1]]:
		M.wall(k, "m.red", q[0], 0.5, 0.0, 6.0, [], {})
	var vault := func(t: float) -> Vector2: return V((x0 + x1) * 0.5 + (x1 - x0 + 0.5) * 0.5 * t, 5.95 + 3.35 * (1.0 - t * t))
	var rows: Array = []
	for j in 2:
		var row := PackedVector3Array()
		for c in 21:
			var p: Vector2 = vault.call(-1.0 + 2.0 * c / 20.0)
			row.append(Vector3(p.x, p.y, (z0 - 0.35) if j == 0 else (z1 + 0.35)))
		rows.append(row)
	k.sheet("m.lead", rows, false, -1.0, true)
	for j in 15:
		var zz := lerpf(z0 - 0.33, z1 + 0.33, j / 14.0)
		var line := PackedVector3Array()
		for c in 21:
			var p: Vector2 = vault.call(-1.0 + 2.0 * c / 20.0)
			line.append(Vector3(p.x, p.y + 0.012, zz))
		k.tube("hr.roll", line, 0.024 if j > 0 and j < 14 else 0.055, 6)
	for q: Array in [[z0, -1.0], [z1, 1.0]]:
		var g := PackedVector3Array()
		for c in 21:
			var t := -1.0 + 2.0 * c / 20.0
			g.append(Vector3((x0 + x1) * 0.5 + (x1 - x0) * 0.5 * t, 6.0 + 3.25 * (1.0 - t * t), q[0]))
		k.face("m.red", g, Vector3(0, 0, q[1]))
	P.strip(k, "m.black", e, 5.25, 5.95, 0.05, [])
	P.mould(k, "m.giltm", e, 5.20, P.cornice(0.10, 0.09))
	P.mould(k, "m.hone", e, 0.0, PackedVector2Array([V(0.06, 0.0), V(0.06, 0.32), V(0.03, 0.36), V(0.0, 0.36)]), [V(z1 + 9.6 - 0.78, z1 + 9.6 + 0.78)])
	k.push(to(x1, 0.0, -9.6, 90.0))
	P.eaves(k, 1.05, 2.95, 0.62, "m.lacr")
	P.hanging(k, m, "h.white", 1.34, 0.62, {"p": Vector3(0, 2.86, 0.20), "rod": "m.lack", "hem": false, "folds": 0.02})
	k.pop()
	k.sol_box(x0, 0.0, z0, x1 - 0.5, 6.0, -10.4)
	k.sol_floor(R(20.9, -10.4, 21.7, -8.8), 0.0, 0.5)      # (under the door, where the stair's landing ends)
	P.door(z, "hou.out", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(21.05, 0.0, -9.6)), 1.2, 2.4, {"rise": 1.1, "one": true, "draw": func(q: Kit, w_: float, h_: float) -> void: leaf(q, w_, h_, 1.1, "hr.old")})
	# from its corner to the parapet: a wall with a coping. What is behind it is only the way round the hall for whoever clears the snow
	k.bx("m.red", 21.10, 0.0, -20.75, 21.60, 1.95, z0, 0.0, "sb")
	k.bx("m.lead", 21.02, 1.95, -20.75, 21.68, 2.02, z0, 0.02, "b")
	k.sol_box(21.10, 0.0, -20.7, 21.60, 2.0, z0)
	# south of it: a roof as flat as a hand held out, and its edge is a seat
	k.quad("m.lead", Vector3(15.3, 1.36, 18.1), Vector3(21.42, 0.50, 18.1), Vector3(21.42, 0.50, z1), Vector3(15.3, 1.36, z1), Vector3(0.139, 0.99, 0))
	for j in 22:
		var zz := lerpf(z1 + 0.5, 17.7, j / 21.0)
		bar(k, "hr.roll", Vector3(15.3, 1.373, zz), Vector3(21.42, 0.513, zz), 0.048, 0.028, {"skip": "b", "caps": false})
	k.bx("m.hone", 21.38, 0.0, z1, 21.62, 0.43, 18.1, 0.008, "nb")
	k.bx("m.lead", 21.36, 0.43, z1, 21.44, 0.56, 18.1, 0.006, "nb")
	k.bx("hr.grey", 21.44, 0.432, 0.4, 21.98, 0.472, 6.6, 0.008)
	for zz: float in [0.8, 2.6, 4.4, 6.2]:
		k.bx("hr.grey", 21.62, 0.0, zz - 0.04, 21.92, 0.432, zz + 0.04, 0.008)
	k.sol_hull(PackedVector3Array([Vector3(15.3, 0, z1), Vector3(21.6, 0, z1), Vector3(21.6, 0.5, z1), Vector3(15.3, 1.4, z1), Vector3(15.3, 0, 18.1), Vector3(21.6, 0, 18.1), Vector3(21.6, 0.5, 18.1), Vector3(15.3, 1.4, 18.1)]))
	k.sol_box(21.6, 0.0, 0.4, 21.98, 0.47, 6.6)
	_duck(k, V(21.7, -9.6), V(23.93, -9.6))
	_duck(k, V(24.6, -10.25), V(24.6, 8.65))
	_duck(k, V(25.3, 8.0), V(30.75, 8.0))
	_dials(k)
	_washing(k, m, z)
	_bridge(k, m, z)
	# by the seat: a low table with a pot on it; at the south end four junipers in tubs; a shovel or two for the snow
	k.put(P.low_table(k, 0.90, 0.46, 0.40, "hr.grey"), k.at(Vector3(22.85, 0, 3.5), PI * 0.5))
	k.sol_box(22.62, 0.0, 3.05, 23.08, 0.4, 3.95)
	k.put(ware(k, "bowl"), k.at(Vector3(22.80, 0.40, 3.28)))
	k.put(ware(k, "bowl"), k.at(Vector3(22.95, 0.40, 3.62)))
	for j in 4:
		var c := Vector3(22.8 + 2.25 * j, 0.0, 17.25)
		k.push(k.at(c))
		k.lathe("m.terra", PackedVector2Array([V(0.0, 0.0), V(0.30, 0.0), V(0.34, 0.06), V(0.43, 0.46), V(0.47, 0.50), V(0.47, 0.56), V(0.43, 0.57), V(0.40, 0.50), V(0.0, 0.50)]), 24)
		k.lathe("m.dry", PackedVector2Array([V(0.40, 0.51), V(0.0, 0.52)]), 16)
		k.put(Flora.juniper(k, j % 2, 1.7 + 0.25 * (j % 3)), k.at(Vector3(0, 0.48, 0), j * 1.7))
		k.pop()
		k.sol_cyl(c, 0.45, 1.5)
	for j in 3:
		k.push(Transform3D(Basis(Vector3.UP, -0.1 * j) * Basis(Vector3.BACK, 0.19 + 0.03 * j), Vector3(21.98 + 0.03 * j, 0.0, -17.35 - 0.34 * j)))
		k.tube("hr.grey", PackedVector3Array([Vector3(0, 0.30, 0), Vector3(0, 1.62, 0)]), 0.017, 8, true)
		k.bx("hr.grey", -0.012, 0.0, -0.17, 0.012, 0.42, 0.17, 0.004)
		k.pop()


## a slab for every one of nine noons, as long as the shadow is on that day; a stud where it ends. The longest is midwinter's
static func _dials(k: Kit) -> void:
	var g := 0.42
	var id: Array = [11, 3, 1, 6, 4, 9, 2, 14, 13]
	for j in 9:
		var alt: float = [51.0, 49.3, 44.0, 36.6, 28.3, 20.0, 12.8, 7.6, 5.0][j]
		var x := 22.75 + 0.92 * j
		var L := g / tan(deg_to_rad(alt))
		var z0 := -18.2
		var top := 0.36
		k.bx("m.hone" if j % 4 != 0 else "m.white", x - 0.31, 0.0, z0 - 0.46, x + 0.31, top, z0 + L + 0.28, 0.018, "b")
		k.sol_box(x - 0.31, 0.0, z0 - 0.46, x + 0.31, top, z0 + L + 0.28)
		# the gnomon: a leaf of bronze with an edge; the line, the stud, the day's sign
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, top, z0)))
		P.slab(k, "m.verd", PackedVector2Array([V(-0.005, 0.0), V(0.26, 0.0), V(0.17, 0.10), V(0.10, 0.23), V(0.02, g), V(-0.005, g)]), -0.006, 0.006)
		k.pop()
		k.bx("hr.brass", x - 0.004, top, z0 + 0.02, x + 0.004, top + 0.0025, z0 + L, 0.0, "b")
		k.lathe_at("m.gilt", V(x, z0 + L), PackedVector2Array([V(0.036, top), V(0.034, top + 0.006), V(0.0, top + 0.011)]), 16)
		k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.24), Vector3(x, top, z0 - 0.26)))
		k.put(P.sigil(k, id[j], "m.hone" if j % 4 != 0 else "m.white", false), Transform3D.IDENTITY)
		k.pop()


## a line that runs on two wheels from the roof up to a window of the Watch, and what is on it
static func _washing(k: Kit, _m: RefCounted, z: Variant) -> void:
	var A: Vector3 = LINE[0]
	var B: Vector3 = LINE[1]
	k.push(k.at(Vector3(A.x, 0, A.z)))
	k.tube("hr.grey", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 2.95, 0)]), PackedFloat32Array([0.075, 0.055]), 10, true)
	bar(k, "hr.grey", Vector3(-0.42, 0.02, -0.20), Vector3(-0.03, 1.55, -0.02), 0.07, 0.07, {"up": Vector3.BACK})
	k.bx("hr.grey", -0.50, 0.0, -0.26, 0.20, 0.05, 0.20, 0.008)
	k.push(k.at(Vector3(0.06, 1.42, 0.075), 0.3))
	k.bx("m.parch", -0.05, -0.045, 0.0, 0.05, 0.045, 0.0025)
	k.tube("m.pale", PackedVector3Array([Vector3(0, 0.035, 0.003), Vector3(0.0, 0.075, 0.012)]), 0.007, 6, true)
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(A.x, 0, A.z), 0.11, 2.9)
	var d := (B - A).normalized()
	var side := d.cross(Vector3.UP).normalized()
	for p: Vector3 in [A, B]:
		k.push(Transform3D(Basis(d, side.cross(d), side), p))
		k.lathe_z("hr.brass", Vector3(0, 0, -0.012), 0.085, 0.024, 22, true)
		k.lathe_z("m.iron", Vector3(0, 0, -0.03), 0.016, 0.06, 10, true)
		k.pop()
	bar(k, "hr.grey", B + Vector3(-0.05, 0.0, -0.05), B + Vector3(0.75, 0.22, 0.75), 0.07, 0.07, {})
	var up := side.cross(d).normalized()
	if up.y < 0.0:
		up = -up
	var q := Kit.new()
	var L := A.distance_to(B)
	var at := func(s: float, over: float) -> Vector3: return d * s + up * over - Vector3(0, 4.0 * 0.42 * (s / L) * (1.0 - s / L), 0)
	for over: float in [0.085, -0.085]:
		var pts := PackedVector3Array()
		for j in 25:
			pts.append(at.call(L * j / 24.0, over))
		q.tube("m.rope", pts, 0.0065, 5)
	var kinds: Array = [[0.13, 0, "c.maro"], [0.20, 1, "c.white"], [0.26, 2, "c.white"], [0.315, 2, "c.saff"], [0.385, 0, "c.saff"], [0.455, 1, "c.white"], [0.53, 0, "c.maro"], [0.60, 3, "c.wool"], [0.635, 3, "c.wool"], [0.70, 1, "c.white"], [0.775, 0, "c.white"], [0.85, 1, "c.white"], [0.905, 2, "c.maro"]]
	for r: Array in kinds:
		var s: float = float(r[0]) * L
		var hor := Vector3(d.x, 0.0, d.z).normalized()      # (cloth hangs straight down from a line that slopes)
		var o: Vector3 = at.call(s, -0.085)
		var slope := d.y / Vector2(d.x, d.z).length()
		q.push(Transform3D(Basis(hor, Vector3.UP, hor.cross(Vector3.UP)), o))
		_cloth_of(q, int(r[1]), r[2], slope, s)
		q.pop()
	swing(z, "Washing", q, Transform3D(Basis.IDENTITY, A), 7.0, 3.7, {"ax": d})


## 0 a robe by its sleeves, 1 a sheet, 2 a shirt, 3 a stocking; hung from a line that rises by `slope` toward +x
static func _cloth_of(q: Kit, kind: int, key: String, slope: float, seed_: float) -> void:
	var w: float = [1.25, 0.95, 0.62, 0.16][kind]
	var h: float = [1.35, 1.25, 0.72, 0.42][kind]
	var n := 9
	var mc := 12
	var rows: Array = []
	for j in n + 1:
		var t := float(j) / n
		var row := PackedVector3Array()
		var ww := w
		if kind == 0:
			ww = lerpf(w, 0.62, smoothstep(0.20, 0.26, t)) if t < 0.5 else lerpf(0.62, 0.86, (t - 0.5) * 2.0)
		elif kind == 2:
			ww = lerpf(w * 1.35, w * 0.72, smoothstep(0.30, 0.36, t))
		for c in mc + 1:
			var u := float(c) / mc - 0.5
			var x := u * ww
			var sag := 0.030 * cos(u * TAU * 1.5) * (1.0 - t)
			row.append(Vector3(x, slope * x * (1.0 - 0.35 * t) - h * t - sag, 0.05 * sin(u * 9.0 + seed_ * 3.0 + t * 2.0) * (0.15 + t)))
		rows.append(row)
	P.cloth(q, key, rows)
	for c: float in [-0.42, 0.42] if kind < 3 else [0.0]:
		q.tube("m.pale", PackedVector3Array([Vector3(c * w, slope * c * w - 0.03, 0.012), Vector3(c * w, slope * c * w + 0.06, 0.012)]), 0.008, 6, true)


static func _bridge(k: Kit, m: RefCounted, _z: Variant) -> void:
	for zz: float in [7.15, 8.0, 8.85]:
		k.bx("hr.beamo", 30.75, -0.26, zz - 0.09, 33.05, -0.045, zz + 0.09, 0.01)
	for j in 17:
		var x := 30.62 + 0.143 * j
		k.bx("hr.grey", x, -0.045, 7.0, x + 0.136, 0.014, 9.0, 0.006)
	k.sol_box(30.5, -0.45, 6.9, 33.2, 0.012, 9.1)
	for e: float in [-1.0, 1.0]:
		var zz := 8.0 + e * 1.0
		for x: float in [30.85, 31.55, 32.85]:
			k.bx("hr.beamo", x - 0.045, -0.24, zz - 0.045, x + 0.045, 1.12, zz + 0.045, 0.010)
		k.bx("hr.beamo", 30.80, 1.06, zz - 0.05, 32.90, 1.13, zz + 0.05, 0.012)
		for y: float in [0.36, 0.70]:
			k.bx("hr.beamo", 30.85, y, zz - 0.02, 32.85, y + 0.06, zz + 0.02, 0.006, "ew")
		k.sol_box(30.80, 0.0, zz - 0.05, 33.3, 1.15, zz + 0.05)
	# a hood over the Watch's door, and before it what keeps the wind out
	k.push(to(32.90, 0.0, 8.0, 270.0))
	P.eaves(k, 0.85, 2.52, 0.46, "m.lacr")
	P.hanging(k, m, "h.white", 1.24, 2.40, {"p": Vector3(0, 2.46, 0.0), "rod": "m.lack", "hem": false, "folds": 0.025})
	for s: float in [-1.0, 1.0]:
		k.bx("m.black", minf(s * 0.60, s * 0.74), 0.0, -0.02, maxf(s * 0.60, s * 0.74), 2.50, 0.03, 0.006, "b")
	k.pop()


static func _west(k: Kit, m: RefCounted, z: Variant) -> void:
	_lead(k, -30.9, -20.7, -15.35, -0.7)
	k.sol_box(-31.4, -0.3, -21.2, -30.9, 1.25, 0.0)
	k.sol_box(-31.4, -0.3, -21.2, -15.0, 1.25, -20.7)
	k.sol_box(-15.47, 0.0, -18.9, -14.95, 6.0, -9.6)
	k.sol_box(-15.47, 0.0, -8.4, -14.95, 6.0, 0.0)
	# before the door: two posts, a roof, a curtain
	k.push(to(-15.46, 0.0, -9.0, 270.0))
	for s: float in [-1.0, 1.0]:
		k.bx("m.lacr", s * 1.02 - 0.07, 0.0, 0.62, s * 1.02 + 0.07, 2.62, 0.76, 0.012)
		k.bx("m.gran", s * 1.02 - 0.12, 0.0, 0.57, s * 1.02 + 0.12, 0.14, 0.81, 0.015)
		k.bx("m.black", minf(s * 0.62, s * 0.80), 0.0, 0.0, maxf(s * 0.62, s * 0.80), 2.52, 0.05, 0.006, "b")
		k.sol_box(s * 1.02 - 0.09, 0.0, 0.60, s * 1.02 + 0.09, 2.6, 0.78)
	k.bx("m.lacr", -1.22, 2.62, 0.58, 1.22, 2.78, 0.80, 0.012)
	k.quad("m.lead", Vector3(-1.38, 2.74, 1.02), Vector3(1.38, 2.74, 1.02), Vector3(1.38, 3.06, 0.0), Vector3(-1.38, 3.06, 0.0), Vector3(0, 0.95, 0.30))
	k.quad("hr.grey", Vector3(-1.38, 2.70, 1.02), Vector3(1.38, 2.70, 1.02), Vector3(1.38, 3.02, 0.0), Vector3(-1.38, 3.02, 0.0), Vector3(0, -0.95, -0.30))
	k.bx("m.lead", -1.40, 2.69, 1.00, 1.40, 2.76, 1.04, 0.008)
	P.hanging(k, m, "h.white", 1.36, 2.46, {"p": Vector3(0, 2.50, 0.035), "rod": "m.lack", "hem": false, "folds": 0.025})
	k.pop()
	# between the hall and the parapet a cistern of lead: it catches what comes down from the roof
	k.bx("m.lead", -17.55, 0.0, -20.7, -15.2, 1.32, -18.75, 0.03, "b")
	for q: Array in [[-17.60, -20.72, -17.42, -18.70], [-17.60, -18.88, -15.2, -18.70]]:
		k.bx("hr.roll", q[0], 1.24, q[1], q[2], 1.36, q[3], 0.02)
	k.flat("water", R(-17.42, -20.70, -15.2, -18.88), 1.325, true)
	k.push(to(-16.4, 0.72, -18.70, 180.0))
	P.wheel(k, 0.20, {"key": "m.lead", "d": 0.03, "glass": false, "lobes": true})
	k.pop()
	k.sol_box(-17.6, 0.0, -20.7, -15.2, 1.36, -18.7)
	# the wall the wind does not come over, and the bees in it
	var y := 2.25
	var run := M.Flat.new(V(-30.9, -1.0), V(-15.4, -1.0), V(-22, -10))
	var ops: Array = []
	for j in 8:
		ops.append({"s": 2.3 + 1.42 * j, "w": 0.86, "h": 1.02, "y": 0.50, "rise": 0.66, "deep": 0.58, "shut": true, "fill": "m.lime", "fill_d": 0.55})
	M.wall(k, "m.lime", run, 0.62, 0.0, y, ops, {"cap": "m.lead", "revkey": "m.lime", "sillkey": "m.hone"})
	k.quad("m.lime", Vector3(-15.4, 0, -0.38), Vector3(-30.9, 0, -0.38), Vector3(-30.9, y, -0.38), Vector3(-15.4, y, -0.38), Vector3.BACK)
	k.bx("m.terra", -30.9, y, -1.16, -15.35, y + 0.09, -0.30, 0.02)
	k.bx("m.terra", -30.9, y + 0.09, -0.98, -15.35, y + 0.17, -0.48, 0.02)
	k.sol_box(-30.9, 0.0, -1.0, -15.35, y + 0.1, -0.38)
	for j in 8:
		k.put(_hive(k, j % 3), k.at(Vector3(-30.9 + 2.3 + 1.42 * j, 0.50, -0.72), 0.35 * sin(j * 2.0)))
		if j == 4:      # (a strip of black round the fifth, its two ends hanging)
			k.push(k.at(Vector3(-30.9 + 2.3 + 1.42 * j, 0.50, -0.72)))
			k.lathe("c.dark", PackedVector2Array([V(0.268, 0.115), V(0.272, 0.130), V(0.272, 0.165), V(0.268, 0.180)]), 28)
			for e: float in [-1.0, 1.0]:
				P.cloth(k, "c.dark", [PackedVector3Array([Vector3(e * 0.005 - 0.022, 0.165, -0.276), Vector3(e * 0.005 + 0.022, 0.165, -0.276)]), PackedVector3Array([Vector3(e * 0.035 - 0.024, 0.09, -0.292), Vector3(e * 0.035 + 0.024, 0.09, -0.290)]), PackedVector3Array([Vector3(e * 0.050 - 0.026, 0.01, -0.290), Vector3(e * 0.050 + 0.026, 0.01, -0.288)])])
			k.ball("c.dark", Vector3(0, 0.150, -0.284), 0.021, 8, 0.8)
			k.pop()
	k.bx("hr.grey", -29.6, 0.0, -1.62, -17.4, 0.05, -1.10, 0.008, "b")
	var swarm: Array = []
	for j in 16:
		var b := Kit.new()
		b.ball("m.black", Vector3.ZERO, 0.0065, 5, 0.8)
		var n: Node3D = z.mover("Bee_%d" % j, b, k.at(Vector3(-28.6 + 1.42 * (j % 8), 0.7, -1.4)))
		n.visible = false
		swarm.append(n)
	z.set_meta("swarm", swarm)
	# a bench on either side of the way, facing the sun; a harp on the corner, that nobody plays
	for x: float in [-20.6, -27.6]:
		k.put(P.bench(k, 2.3, "hr.grey", 0.40), k.at(Vector3(x, 0, -14.6)))
		k.sol_box(x - 1.15, 0.0, -14.8, x + 1.15, 0.45, -14.4)
	_harp(k, z)
	# and what the bees go to first: five long pots before the parapet, thyme and something white
	for j in 5:
		var x := -27.0 + 2.02 * j
		k.put(_trough(k, [0, 2, 1, 0, 2][j]), k.at(Vector3(x, 0.0, -18.86)))
		k.sol_box(x - 0.88, 0.0, -20.58, x + 0.88, 0.50, -20.14)
	for q: Array in [[-24.9, -17.3, 0], [-23.75, -17.75, 1], [-24.15, -16.75, 2]]:      # (three round ones, moved after the sun)
		k.put(_tub(k, int(q[2])), k.at(Vector3(q[0], 0.0, q[1]), float(q[2]) * 1.7))
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), 0.34, 0.5)
	_duck(k, V(-16.1, -9.0), V(-24.0, -9.0))
	_duck(k, V(-23.4, -8.31), V(-23.4, -2.0))
	# what the bees' keeper needs
	k.put(P.low_table(k, 0.95, 0.50, 0.62, "hr.grey"), k.at(Vector3(-26.55, 0, -5.2)))
	k.sol_box(-27.03, 0.0, -5.45, -26.07, 0.62, -4.95)
	k.put(P.jar(k, 0.11, 0.24, "m.pot", true), k.at(Vector3(-26.85, 0.62, -5.15)))
	k.put(P.jar(k, 0.09, 0.19, "m.terra", true), k.at(Vector3(-26.30, 0.62, -5.28)))
	k.push(k.at(Vector3(-26.42, 0.62, -5.03), 0.6))      # (a pot with a spout, for smoke)
	k.lathe("hr.copper", PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.060, 0.02), V(0.055, 0.12), V(0.020, 0.17), V(0.012, 0.19)]), 16)
	k.tube("hr.copper", PackedVector3Array([Vector3(0, 0.16, 0), Vector3(0.05, 0.21, 0), Vector3(0.12, 0.20, 0)]), PackedFloat32Array([0.016, 0.012, 0.009]), 8, true)
	k.pop()


## a low cushion of something that smells, r wide, and what is out on it
static func _cushion_of(p: Kit, c: Vector3, r: float, h: float, g: RandomNumberGenerator, white: int) -> void:
	var mid := c - Vector3(0, r * 0.6, 0)
	for j in 26:
		var a := 137.5 * j
		var t := sqrt((j + 0.5) / 26.0)
		var at := c + Vector3(cos(deg_to_rad(a)) * t * r * 0.80, -0.02, sin(deg_to_rad(a)) * t * r * 0.80)
		var d := (Vector3(cos(deg_to_rad(a)) * t * 0.9, 1.15 - 0.55 * t, sin(deg_to_rad(a)) * t * 0.9) + Vector3(g.randf_range(-0.15, 0.15), 0, g.randf_range(-0.15, 0.15))).normalized()
		Flora.leaf(p, "l.juniper", at, d, h * g.randf_range(0.75, 1.05), h * g.randf_range(0.85, 1.2) * (1.15 - 0.35 * t), g.randf_range(0.0, TAU), j % 9, mid)
	for j in white:
		var a := g.randf_range(0.0, TAU)
		var t := sqrt(g.randf()) * 0.9
		var o := c + Vector3(cos(a) * t * r, h * (0.95 - 0.40 * t * t) + g.randf_range(-0.02, 0.02), sin(a) * t * r)
		var n := Vector3(cos(a) * t * 0.7, 1.0, sin(a) * t * 0.7).normalized()
		var e := n.cross(Vector3(sin(a * 3.0), 0.0, cos(a * 3.0))).normalized() * g.randf_range(0.008, 0.013)
		var f := n.cross(e)
		p.quad("hr.bloom", o - e, o - f, o + e, o + f, n)
		if j % 3 == 0:
			p.tube("hr.stem", PackedVector3Array([o - Vector3(0, h * 0.5, 0), o]), 0.0016, 4)


## a long pot of terracotta with thyme in it (part): 1.72 long
static func _trough(k: Kit, n: int) -> String:
	var nm := "hr_trough%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.push(p.at(Vector3(0, 0, -1.5)))      # (it stands along the parapet, which is farther out than the plan's edge of this roof)
	for s: float in [-1.0, 1.0]:
		p.bx("m.gran", s * 0.60 - 0.07, 0.0, -0.17, s * 0.60 + 0.07, 0.07, 0.17, 0.01)
	p.taper("m.terra", R(-0.82, -0.16, 0.82, 0.16), 0.07, R(-0.86, -0.20, 0.86, 0.20), 0.44, {"bot": true})
	p.band("m.terra", R(-0.875, -0.215, 0.875, 0.215), R(-0.80, -0.14, 0.80, 0.14), 0.47)
	p.bx("m.terra", -0.875, 0.41, 0.200, 0.875, 0.47, 0.215, 0.0, "b")
	p.bx("m.terra", -0.875, 0.41, -0.215, 0.875, 0.47, -0.200, 0.0, "b")
	p.bx("m.terra", -0.875, 0.41, -0.200, -0.860, 0.47, 0.200, 0.0, "b")
	p.bx("m.terra", 0.860, 0.41, -0.200, 0.875, 0.47, 0.200, 0.0, "b")
	for q: Array in [[-0.80, -0.14, 0.80, -0.14, 0, 1], [0.80, 0.14, -0.80, 0.14, 0, -1], [-0.80, 0.14, -0.80, -0.14, 1, 0], [0.80, -0.14, 0.80, 0.14, -1, 0]]:
		p.quad("m.terra", Vector3(q[0], 0.40, q[1]), Vector3(q[2], 0.40, q[3]), Vector3(q[2], 0.47, q[3]), Vector3(q[0], 0.47, q[1]), Vector3(q[4], 0, q[5]))
	p.flat("m.dry", R(-0.80, -0.14, 0.80, 0.14), 0.415, true)
	var g := RandomNumberGenerator.new()
	g.seed = 41 + n
	for j in 5:
		_cushion_of(p, Vector3(-0.66 + 0.33 * j + g.randf_range(-0.03, 0.03), 0.42, g.randf_range(-0.03, 0.03)), 0.185, 0.17 + 0.05 * ((j + n) % 2), g, [34, 6, 26, 0, 40][(j + n * 2) % 5])
	p.pop()
	return nm


## a round one (part)
static func _tub(k: Kit, n: int) -> String:
	var nm := "hr_tub%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.lathe("m.terra", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.22, 0.02), V(0.29, 0.34), V(0.325, 0.36), V(0.325, 0.42), V(0.29, 0.42), V(0.275, 0.37)]), 26)
	p.flat("m.dry", P._disc(0.28, 20), 0.375, true)
	var g := RandomNumberGenerator.new()
	g.seed = 61 + n
	_cushion_of(p, Vector3(0, 0.39, 0), 0.25, 0.26 + 0.04 * n, g, 60 if n != 1 else 14)
	return nm


## a hive of plaited straw (part), its mouth toward -z
static func _hive(k: Kit, n: int) -> String:
	var nm := "hr_hive%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var h := 0.52 + 0.05 * n
	var r := 0.235 + 0.012 * n
	var rings := 13
	for j in rings:
		var t := float(j) / rings
		var rr := r * (1.0 if t < 0.35 else sqrt(maxf(0.0, 1.0 - pow((t - 0.35) / 0.68, 2.0))))
		var y := h * (j + 0.5) / rings
		var e := h * 0.5 / rings
		p.lathe("hr.straw", PackedVector2Array([V(rr - 0.012, y - e), V(rr + 0.008, y - e * 0.5), V(rr + 0.012, y), V(rr + 0.006, y + e * 0.6), V(rr - 0.016, y + e)]), 26)
	p.lathe("hr.straw", PackedVector2Array([V(0.075, h - 0.03), V(0.050, h + 0.01), V(0.018, h + 0.035), V(0.0, h + 0.04)]), 12)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.035, -r - 0.010)))
	p.face("m.black", PackedVector3Array([Vector3(-0.045, -0.02, 0.004), Vector3(0.045, -0.02, 0.004), Vector3(0.036, 0.018, 0.0), Vector3(0.0, 0.034, -0.002), Vector3(-0.036, 0.018, 0.0)]), Vector3.BACK)
	p.pop()
	p.lathe("hr.grey", PackedVector2Array([V(0.0, 0.0), V(r + 0.05, 0.0), V(r + 0.05, 0.018), V(0.0, 0.018)]), 20)
	return nm


## nineteen strings on a bent bough, at the corner where there is always wind
static func _harp(k: Kit, z: Variant) -> void:
	var c := Vector3(-29.3, 0.0, -19.2)
	k.push(k.at(c, deg_to_rad(38.0)))
	k.bx("m.gran", -1.15, 0.0, -0.30, 1.15, 0.24, 0.30, 0.03)
	var neck := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 21:
		var t := j / 20.0
		neck.append(Vector3(lerpf(-0.98, 0.96, t), 0.24 + 3.0 * pow(sin(PI * (0.06 + 0.62 * t)), 0.8) + 0.25 * t, 0))
		rr.append(lerpf(0.095, 0.045, t))
	k.tube("hr.grey", neck, rr, 10, true)
	k.taper("hr.beamo", R(-1.0, -0.17, 1.0, 0.17), 0.24, R(-0.96, -0.10, 0.96, 0.10), 0.60, {"top": true})
	k.tube("hr.grey", PackedVector3Array([Vector3(0.92, 0.55, 0), Vector3(1.02, 1.6, 0), neck[20]]), 0.050, 9, true)
	for j in 19:
		var x := -0.80 + 0.088 * j
		var y := 0.0
		for q in 20:
			if neck[q].x <= x and neck[q + 1].x >= x:
				y = lerpf(neck[q].y, neck[q + 1].y, (x - neck[q].x) / (neck[q + 1].x - neck[q].x))
		k.tube("hr.brass", PackedVector3Array([Vector3(x, 0.58, 0), Vector3(x, y, 0)]), 0.0022 + 0.0016 * (1.0 - j / 18.0), 4)
	k.sol_box(-1.15, 0.0, -0.30, 1.15, 2.4, 0.30)
	k.pop()
	z.set_meta("harp", c + Vector3(0, 1.6, 0))


# ------------------------------------------------------------------ the Eastern Watch
const RISE := 0.1825                       # one step of its stair
const IN := 2.90                           # ... which comes so near the middle of the shaft
const WELL := 0.92                         # the hole in the upper floor

## a corner of an eight-sided shape so far (to the middles of its sides) from the Watch's middle: the j-th stands at 22.5 + 45 j
static func _oct(a: float, j: int, y := 0.0) -> Vector3:
	return pol(WC, 22.5 + 45.0 * j, a / TURN, y)


static func _oct2(a: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 8:
		var q := _oct(a, j)
		p.append(V(q.x, q.z))
	return p


static func _watch(k: Kit, m: RefCounted, z: Variant) -> void:
	var c3 := Vector3(WC.x, 0, WC.y)
	var top := 17.4
	k.flat("f.flag", _oct2(WA), 0.0, true)
	k.sol_floor(_oct2(WA + 0.9), 0.0, 0.5)
	# its walls: the side s looks from the middle toward 45 s
	for s in 8:
		var a := _oct(WA, s - 1)
		var b := _oct(WA, s)
		var run := M.Flat.new(V(a.x, a.z), V(b.x, b.z), WC)
		var high := {"s": run.L * 0.5, "w": 1.05, "h": 1.62, "y": 12.46, "head": "flat", "shut": true, "deep": 0.64, "trim": ["hr.beamo", 0.09, 0.04, true]}
		if s != 7:      # (one of them stands open: the line goes out of it)
			high.merge({"fill": "glass", "fill_d": 0.58, "net": "x.quarry", "net_d": 0.565})
		var ops: Array = [high]
		if s == 6:
			ops.append({"s": run.L * 0.5, "w": 1.1, "h": 2.3, "rise": 1.0, "deep": 0.97})
		elif s != 0 and s != 1:
			ops.append({"s": run.L * 0.5, "w": 1.05, "h": 1.62, "y": 2.26, "head": "flat", "fill": "glass", "fill_d": 0.80, "net": "x.quarry", "net_d": 0.785, "shut": true, "deep": 0.86})
		M.wall(k, "hr.lime", run, 0.97, 0.0, top, ops, {"revkey": "hr.lime", "sillkey": "m.hone"})
	P.door(z, "hou.watch", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(33.6, 0.0, 8.0)), 1.1, 2.3, {"rise": 1.0, "one": true, "draw": func(q: Kit, w_: float, h_: float) -> void: leaf(q, w_, h_, 1.0, "hr.old")})
	# the stair: slabs let into the wall, nine to a side, and a slab in every corner
	var step := func(p: PackedVector3Array, y: float, th: float) -> void:
		var poly := PackedVector2Array()
		for q in p:
			poly.append(V(q.x, q.z))
		k.prism("m.gran", poly, y - th, y, {"bot": true})
	for f in 7:      # from the north-west side round to the south-west one: seven times nine
		var s := (7 + f) % 8
		var i0 := _oct(IN, s - 1)
		var i1 := _oct(IN, s)
		var d := (i1 - i0).normalized()
		var o := S.pol(1.0, 45.0 * s)
		var W := WA - IN + 0.02
		var g := i0.distance_to(i1) / 8.0
		var y0 := RISE * 9.0 * f
		for n in 8:
			var y := y0 + RISE * (n + 1)
			var a := i0 + d * (g * n - 0.02)
			var b := i0 + d * (g * (n + 1))
			step.call(PackedVector3Array([a, a + o * W, b + o * W, b]), y, 0.115)
		# (for the feet: one slope from corner to corner)
		var y1 := y0 + RISE * 9.0
		var hull := PackedVector3Array()
		for q: Array in [[i0 - d * 0.06, y0], [i1 - d * 0.02, y1]]:
			for r: float in [0.0, W]:
				for h: float in [0.0, -0.20]:
					hull.append((q[0] as Vector3) + o * r + Vector3(0, float(q[1]) + h, 0))
		k.sol_hull(hull)
		# the corner it comes to
		var o2 := S.pol(1.0, 45.0 * (s + 1))
		var kite := PackedVector3Array([i1, i1 + o * W, _oct(WA + 0.02, s), i1 + o2 * W])
		if f < 6:
			step.call(kite, y1, 0.14)
		var ks := PackedVector3Array()
		for q in kite:
			ks.append(q + Vector3(0, y1, 0))
			ks.append(q + Vector3(0, y1 - 0.20, 0))
		k.sol_hull(ks)
		# a rail, on the side where there is nothing
		_rail(k, [i0 + d * (0.10 if f == 0 else 0.0) + Vector3(0, y0 + (RISE if f == 0 else 0.0), 0), i1 + Vector3(0, y1, 0)])
	_loft(k, m, z)
	_strokes(k)
	# ---- what hangs down the middle
	var hk := Vector3(WC.x, 17.1, WC.y)
	for a: float in [0.0, 90.0]:
		bar(k, "hr.beamo", hk + S.pol(WA + 0.05, a, 0.0), hk - S.pol(WA + 0.05, a, 0.0), 0.20, 0.26, {"caps": false, "on": a * 0.01})
	k.push(k.at(Vector3(WC.x + 0.55, 16.72, WC.y + 0.55)))
	P.bell(k, 0.46, 0.66, "m.verd")
	k.pop()
	bar(k, "hr.beamo", Vector3(WC.x - 0.1, 16.93, WC.y + 1.2), Vector3(WC.x + 1.2, 16.93, WC.y - 0.1), 0.13, 0.16, {})
	var rope := PackedVector3Array()
	var rx := WC.x - 0.28
	var rz := WC.y + 0.22
	for j in 19:
		var t := j / 18.0
		rope.append(Vector3(rx + 0.012 * sin(j * 1.1), lerpf(16.4, 1.02, t), rz + 0.012 * cos(j * 1.4)))
	k.tube("c.white", rope, 0.017, 8)
	k.tube("c.maro", PackedVector3Array([Vector3(rx, 1.72, rz), Vector3(rx, 1.10, rz)]), 0.024, 10, true)
	k.ball("c.white", Vector3(rx, 0.99, rz), 0.042, 10)
	k.tube("m.iron", PackedVector3Array([Vector3(rx, 16.38, rz), Vector3(WC.x + 0.20, 16.62, WC.y + 0.30), Vector3(WC.x + 0.42, 16.30, WC.y + 0.48)]), 0.010, 6)
	# the needle: it ought to hang over the middle of the plate. It leans to the west, by a hair
	var foot := Vector3(WC.x, 0.0, WC.y) + S.pol(0.034, 275.0, 0.365)
	var from := Vector3(WC.x, 16.95, WC.y)
	k.tube("m.iron", PackedVector3Array([from, foot + Vector3(0, 0.42, 0)]), 0.0016, 5)
	k.push(k.at(foot))
	k.lathe("hr.brass", PackedVector2Array([V(0.0, 0.0), V(0.0035, 0.03), V(0.019, 0.16), V(0.024, 0.24), V(0.019, 0.32), V(0.007, 0.40), V(0.0, 0.42)]), 16)
	k.pop()
	k.push(k.at(c3))
	k.lathe("m.gran", PackedVector2Array([V(0.62, 0.0), V(0.62, 0.20), V(0.56, 0.27), V(0.0, 0.27)]), 8)
	k.lathe("hr.brass", PackedVector2Array([V(0.42, 0.27), V(0.42, 0.284), V(0.41, 0.288), V(0.0, 0.288)]), 48)
	for r: float in [0.10, 0.20, 0.30, 0.38]:
		k.lathe("m.lack", PackedVector2Array([V(r - 0.0012, 0.2883), V(r - 0.0012, 0.2888), V(r + 0.0012, 0.2888), V(r + 0.0012, 0.2883)]), 48)
	for j in 8:
		k.push(Transform3D(Basis(Vector3.UP, TAU * j / 8.0), Vector3(0, 0.2886, 0)))
		k.quad("m.lack", Vector3(-0.001, 0, 0.012), Vector3(0.001, 0, 0.012), Vector3(0.001, 0, 0.40), Vector3(-0.001, 0, 0.40), Vector3.UP)
		k.pop()
	for q: Array in [[0.024, 274.0], [0.031, 275.0]]:      # (two scratches, from two years)
		var p := S.pol(q[0], q[1], 0.2889)
		k.quad("m.gilt", p + Vector3(-0.0012, 0, -0.012), p + Vector3(0.0012, 0, -0.012), p + Vector3(0.0012, 0, 0.012), p + Vector3(-0.0012, 0, 0.012), Vector3.UP)
	k.pop()
	k.sol_cyl(c3, 0.60, 0.30)
	# the ground floor: wood for the brazier, a lantern on a hook, whoever is relieved leaves their overshoes
	for j in 26:
		var r := j / 9
		var p := Vector3(WC.x - 1.35 + 0.17 * (j % 9) + 0.08 * (r % 2), 0.085 + 0.145 * r, WC.y + 3.42)
		k.tube("m.bark", PackedVector3Array([p + Vector3(0, 0, -0.30), p + Vector3(0.01 * sin(j * 3.0), 0, 0.42)]), 0.078, 7)
		k.lathe_z("hr.slice", p + Vector3(0, 0, -0.301), 0.077, -0.001, 9, true)
	k.sol_box(WC.x - 1.5, 0.0, WC.y + 3.05, WC.x + 0.3, 0.5, WC.y + 3.95)
	for q: Array in [[35.25, 5.35, 0.7], [35.52, 5.10, 0.95]]:
		k.put(P.overshoe(k), k.at(Vector3(q[0], 0, q[1]), q[2]))


## beside the stair, over the wall's whole length but the last flight: strokes, seven and one across. There are two hundred and ninety thousand of them (that is one for every night
## of the house; nothing in the room says so)
static func _strokes(k: Kit) -> void:
	var foot := 0.42
	var high := 1.63
	for f in 6:
		var s := (7 + f) % 8
		var a := _oct(WA, s - 1)
		var b := _oct(WA, s)
		var L := a.distance_to(b)
		var d := (b - a) / L
		var n := -S.pol(1.0, 45.0 * s)
		var up := RISE * 9.0 / L
		var y0 := RISE * 9.0 * f
		var put := func(x0: float, x1: float, top: float) -> void:
			var p: Array = []
			var u: Array = []
			for q: Array in [[x0, 0.0], [x1, 0.0], [x1, high], [x0, high]]:
				var y: float = minf(y0 + up * float(q[0]) + foot + float(q[1]), top)
				p.append(a + d * float(q[0]) + n * 0.003 + Vector3(0, y, 0))
				u.append(V(L * f + float(q[0]), y - y0 - up * float(q[0]) - foot))
			M.q4(k, "hr.strokes", p, [n, n, n, n], u)
		if f == 0:      # (the window of the ground floor is in the way)
			put.call(0.30, L * 0.5 - 0.56, 99.0)
			put.call(L * 0.5 - 0.56, L * 0.5 + 0.56, 2.24)
			put.call(L * 0.5 + 0.56, L, 99.0)
		else:
			put.call(0.0, L, 99.0)


## a rail on posts, from a to b (points on the edge it guards)
static func _rail(k: Kit, pts: Array, solid := true) -> void:
	for j in pts.size() - 1:
		var a: Vector3 = pts[j]
		var b: Vector3 = pts[j + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 0.95))
		k.tube("hr.brass", PackedVector3Array([a + Vector3(0, 0.98, 0), b + Vector3(0, 0.98, 0)]), 0.020, 8, true)
		for h: float in [0.36, 0.67]:
			k.tube("m.iron", PackedVector3Array([a + Vector3(0, h, 0), b + Vector3(0, h, 0)]), 0.008, 5)
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			k.tube("m.iron", PackedVector3Array([p + Vector3(0, -0.06, 0), p + Vector3(0, 0.98, 0)]), 0.013, 7)
		var x := (b - a).cross(Vector3.UP).normalized() * 0.025
		var h := PackedVector3Array()
		for p: Vector3 in [a, b]:
			for y: float in [0.0, 1.02]:
				h.append(p + x + Vector3(0, y, 0))
				h.append(p - x + Vector3(0, y, 0))
		k.sol_hull(h)


## the upper floor: eight windows and a chair to each, a pan of coals, and a hole for what hangs down
static func _loft(k: Kit, _m: RefCounted, z: Variant) -> void:
	var th := 0.13
	# its boards go round the well in eight pieces; two of them are cut where the stair comes up
	var W := WA - IN + 0.02
	var south := 37.62
	var c4 := _oct(IN, 4)
	var c5 := _oct(IN, 5)
	var c5o := c5 + S.pol(W, 225.0)
	var open := PackedVector2Array([V(south, c4.z), V(c4.x, c4.z), V(c5.x, c5.z), V(c5o.x, c5o.z), V(_oct(WA + 0.1, 4).x, _oct(WA + 0.1, 4).z), V(south, WC.y + WA + 0.1)])
	for s in 8:
		var o := S.pol(1.0, 45.0 * s)
		var poly := PackedVector2Array()
		for q: Vector3 in [_oct(WELL, s - 1), _oct(WELL, s), _oct(WA + 0.04, s), _oct(WA + 0.04, s - 1)]:
			poly.append(V(q.x, q.z))
		for piece: PackedVector2Array in Geometry2D.clip_polygons(poly, open):
			if Geometry2D.is_polygon_clockwise(piece):
				piece.reverse()
			_boards(k, "hr.boards", piece, LOFT, true, S.pol(1.0, 45.0 * s + 90.0), o)
			_boards(k, "hr.old", piece, LOFT - th, false, S.pol(1.0, 45.0 * s + 90.0), o)
			k.sol_floor(piece, LOFT, 0.20)
	var edge: Array[Vector3] = [Vector3(south, LOFT, WC.y + WA), Vector3(south, LOFT, c4.z), Vector3(c4.x, LOFT, c4.z), Vector3(c5.x, LOFT, c5.z), Vector3(c5o.x, LOFT, c5o.z)]
	for j in 4:
		bar(k, "hr.beamo", edge[j] + Vector3(0, -0.101, 0), edge[j + 1] + Vector3(0, -0.101, 0), 0.09, 0.19, {"on": 1.0 + j})
	for j in 8:      # beams from corner to corner of the well, and out to the wall
		bar(k, "hr.beamo", _oct(WELL, j, LOFT - 0.100), _oct(WELL, (j + 1) % 8, LOFT - 0.100), 0.13, 0.19, {"caps": false})
		bar(k, "hr.beamo", _oct(WELL, j, LOFT - th - 0.11), _oct(WA + 0.05 if j != 4 else IN + 0.02, j, LOFT - th - 0.11), 0.15, 0.22, {"caps": j == 4})
	# the rails: round the well, and round the stair's hole on three sides
	for j in 8:
		_rail(k, [_oct(WELL + 0.04, j, LOFT), _oct(WELL + 0.04, (j + 1) % 8, LOFT)])
	_rail(k, [edge[0] + Vector3(0.05, 0, -0.06), edge[1] + Vector3(0.05, 0, -0.05), edge[2] + Vector3(0.02, 0, -0.05), edge[3] + Vector3(0.035, 0, -0.035)])
	# eight chairs. Seven look straight out; from one of those one sees as well who is coming up
	for s in 8:
		var a := 45.0 * s
		var p := pol(WC, a, WA - 0.52 if s != 5 else IN - 0.42, LOFT)
		var yaw := P.face(a + (-9.0 if s == 2 else 1.2 * sin(s * 4.0)))
		if s == 2:
			p.z -= 0.10
		k.put(P.chair(k, "m.maho" if s != 2 else "hr.old", "c.maro" if s != 2 else ""), k.at(p, yaw))
		k.push(k.at(p, yaw))
		k.sol_box(-0.25, 0.0, -0.28, 0.25, 0.46, 0.24)
		if s == 2:      # (its arms are bright, its seat is hollow, and the boards under one's heels)
			k.bx("m.pale", -0.262, 0.652, -0.05, -0.226, 0.702, 0.24, 0.012)
			k.bx("m.pale", 0.226, 0.652, -0.05, 0.262, 0.702, 0.24, 0.012)
			k.flat("m.pale", _oval(V(0.0, 0.50), 0.27, 0.15), 0.002, true)
		k.pop()
	# the roof: a tent of eight rafters over a ring, boards on them
	var y0 := 16.2
	for s in 8:
		var a := _oct(WA + 0.02, s - 1, y0 + 1.1)
		var b := _oct(WA + 0.02, s, y0 + 1.1)
		var e := Vector3(WC.x, 22.0, WC.y)
		var n := (b - a).cross(e - a).normalized()
		if n.y > 0.0:
			n = -n
		M.q4(k, "hr.boards", [a, b, e, e], [n, n, n, n], [V(-a.distance_to(b) * 0.5, 0), V(a.distance_to(b) * 0.5, 0), V(0, 5.6), V(0, 5.6)])
		bar(k, "hr.beamo", b + n * 0.06, e + Vector3(0, -0.1, 0), 0.10, 0.17, {"caps": false, "up": S.pol(1.0, 22.5 + 45.0 * s, 0.6)})
		for t: float in [0.33, 0.66]:
			bar(k, "hr.old", a.lerp(e, t) + n * 0.05, b.lerp(e, t) + n * 0.05, 0.08, 0.10, {"caps": false})
		bar(k, "hr.beamo", a + Vector3(0, -0.02, 0) - S.pol(0.06, 45.0 * s), b + Vector3(0, -0.02, 0) - S.pol(0.06, 45.0 * s), 0.16, 0.22, {"caps": false, "on": 1.0 + s})
	# the coals, on a slab, clear of everything
	var br := pol(WC, 305.0, 2.05, LOFT)
	k.push(k.at(br))
	k.prism("m.gran", Kit.cruci(0.48, 0.48, 2, 0.05), 0.0, 0.05, {})
	k.pop()
	P.brazier(k, br + Vector3(0, 0.05, 0), 0.30, 0.52)
	k.put(P.basket(k, 0.20, 0.28), k.at(br + Vector3(-0.1, 0.0, 0.62)))
	for j in 9:
		k.ball("m.black", br + Vector3(-0.1 + 0.075 * cos(j * 2.4), 0.27 + 0.02 * (j % 2), 0.62 + 0.075 * sin(j * 2.4)), 0.042, 6, 0.8)
	# the land, all the way round, as it was when somebody first sat here
	for s in 8:
		var a := _oct(WA, s - 1)
		var b := _oct(WA, s)
		var n := -S.pol(1.0, 45.0 * s)
		var L := a.distance_to(b)
		var p: Array = []
		for q: Array in [[a, 14.26], [b, 14.26], [b, 15.46], [a, 15.46]]:
			p.append((q[0] as Vector3) + n * 0.003 + Vector3(0, q[1], 0))
		M.q4(k, "hr.ridge", p, [n, n, n, n], [V(L * s, 0.0), V(L * (s + 1), 0.0), V(L * (s + 1), 1.20), V(L * s, 1.20)])
	# blankets: one over the back of a chair, one on a seat, three folded where one comes up; two pairs of felt boots under the coals
	k.push(k.at(pol(WC, 45.0, WA - 0.52, LOFT), P.face(45.0 + 1.2 * sin(4.0))))
	var rows: Array = []
	for i in 15:
		var t := i / 14.0
		var row := PackedVector3Array()
		for c in 17:
			var u := -1.0 + c / 8.0
			var side := 1.0 if t > 0.5 else -1.0
			var down := maxf(0.0, absf(t - 0.5) - 0.045) / 0.455 * (0.42 if side > 0.0 else 0.62)
			var f := 0.011 * sin(c * 1.25 + 2.0 * side) * smoothstep(0.03, 0.30, down)
			row.append(Vector3(u * (0.265 + 0.02 * down) + 0.01 * sin(i * 0.8), 1.083 - down + 0.012 * cos(clampf((t - 0.5) / 0.045, -1.0, 1.0) * PI * 0.5), -0.284 + clampf((t - 0.5) / 0.045, -1.0, 1.0) * 0.032 + (0.05 * down if side > 0.0 else -0.02 * down) + side * absf(f)))
		rows.append(row)
	P.cloth(k, "c.wool", rows)
	k.pop()
	k.push(k.at(pol(WC, 270.0, WA - 0.52, LOFT + 0.487), P.face(268.0) + 0.1))
	for j in 2:
		k.bx("c.grey", -0.20, 0.034 * j, -0.16, 0.20, 0.034 * j + 0.036, 0.18 - 0.02 * j, 0.015)
	k.pop()
	k.push(k.at(pol(WC, 292.0, 3.30, LOFT), 0.35))
	for j in 3:
		k.push(k.at(Vector3(0.01 * sin(j * 2.0), 0.056 * j, 0.0), 0.06 * sin(j * 3.0)))
		k.bx(["c.grey", "c.maro", "c.wool"][j], -0.27, 0.0, -0.20, 0.27, 0.058, 0.20, 0.024)
		k.pop()
	k.sol_box(-0.27, 0.0, -0.20, 0.27, 0.17, 0.20)
	k.pop()
	for q: Array in [[318.0, 2.40, 0.5], [326.0, 2.62, 2.2]]:
		for e: float in [-1.0, 1.0]:
			k.put(_boot(k), k.at(pol(WC, q[0], q[1], LOFT) + Basis(Vector3.UP, q[2]) * Vector3(e * 0.08, 0, 0.03 * e), float(q[2]) + 0.12 * e))
	# on the sills: a bowl, a book with a pen in it, a row of nine pebbles
	k.put(ware(k, "bowl"), k.at(pol(WC, 135.0, WA + 0.20, 12.466) + Vector3(0.16, 0, 0.16)))
	k.push(k.at(pol(WC, 0.0, WA + 0.24, 12.466), P.face(180.0)))
	k.put(P.open_book(k), k.at(Vector3(-0.12, 0, 0.0), 0.1))
	k.put(ware(k, "pen"), k.at(Vector3(0.24, 0, 0.04), 0.7))
	k.pop()
	for j in 9:
		k.put(ware(k, "pebble"), k.at(pol(WC, 270.0, WA + 0.13, 12.466) + Vector3(0.012 * sin(j * 2.7), 0, -0.376 + 0.094 * j), j * 1.3))
	# a glass for looking far on the sill, a pot
	k.put(P.jar(k, 0.10, 0.26, "m.pot", true), k.at(pol(WC, 283.5, 3.72, LOFT)))
	k.sol_cyl(pol(WC, 283.5, 3.72, LOFT), 0.11, 0.30)
	k.push(Transform3D(Basis(Vector3.UP, P.face(70.0)), pol(WC, 45.0, WA + 0.22, LOFT + 0.965)))
	k.tube("hr.brass", PackedVector3Array([Vector3(-0.22, 0.03, 0), Vector3(-0.02, 0.03, 0)]), 0.028, 12, true)
	k.tube("m.lack", PackedVector3Array([Vector3(-0.02, 0.03, 0), Vector3(0.16, 0.03, 0)]), 0.022, 12, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, P.face(315.0)), pol(WC, 315.0, WA + 0.56, 12.46)))
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-0.50, 0, 0)))
	k.push(Transform3D(Basis(Vector3.UP, 1.32), Vector3.ZERO))
	for q: Array in [[0.0, 0.0, 0.05, 1.60], [0.95, 0.0, 1.0, 1.60], [0.05, 0.0, 0.95, 0.05], [0.05, 1.55, 0.95, 1.60], [0.05, 0.78, 0.95, 0.81]]:
		k.bx("hr.beamo", q[0], q[1], -0.02, q[2], q[3], 0.02, 0.003)
	k.quad("glass", Vector3(0.05, 0.05, 0), Vector3(0.95, 0.05, 0), Vector3(0.95, 1.55, 0), Vector3(0.05, 1.55, 0), Vector3.BACK)
	k.pop()
	k.pop()
	k.pop()


static func _oval(c: Vector2, a: float, b: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 18:
		p.append(c + V(cos(TAU * j / 18.0) * a, sin(TAU * j / 18.0) * b))
	return p


## a level piece of boards that run along e (points round it in the ground's x, z)
static func _boards(k: Kit, key: String, poly: PackedVector2Array, y: float, up: bool, e: Vector3, o: Vector3) -> void:
	var n := Vector3.UP if up else Vector3.DOWN
	var u := func(p: Vector3) -> Vector2: return V(p.dot(o), p.dot(e))
	var t := Geometry2D.triangulate_polygon(poly)
	for j in range(0, t.size(), 3):
		var a := Vector3(poly[t[j]].x, y, poly[t[j]].y)
		var b := Vector3(poly[t[j + 1]].x, y, poly[t[j + 1]].y)
		var c := Vector3(poly[t[j + 2]].x, y, poly[t[j + 2]].y)
		M.q4(k, key, [a, b, c, c], [n, n, n, n], [u.call(a), u.call(b), u.call(c), u.call(c)])


# ------------------------------------------------------------------ and how all of it goes
static func _cue(host: Node, what: String, at: Vector3, k: float, pitch := 1.0) -> void:
	var a: Node = host.get("audio")
	if a != null:
		a.call("cue", what, O + at, k, pitch)


static func _go(z: Variant) -> void:
	var host: Node = z.host
	var st := {"t": 0.0, "tick": 0.0, "was": Vector3.ZERO, "v": 0.0, "pp": 0.0, "here": 0.0, "key": 0.0, "rock": 0.0, "drip": 1.0, "tray": 0.0, "side": 1.0, "bowl": 0.35, "down": 0.0, "reed": 6.0, "wheel": 12.0, "eighth": 0,
		"tip": 1.0, "lit": -1.0, "ear": 0.0, "patter": 0.0, "days": -99.0, "slow": 40.0, "turn": 0.0, "to": 0.0, "rumble": 0.0, "eye": 0.0, "harp": 2.0, "water": 0.0, "dim": -1.0, "smell": -1, "night": -1.0}
	z.set_meta("st", st)
	# (the cone is boards seen from within: the sun sees it from the other side)
	for nm: String in ["cone"]:
		for c: Node in (z.get_meta(nm) as Node).get_children():
			if c is GeometryInstance3D and (c as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	for c: Node in ((z.get_meta("slow") as Array)[0] as Node).get_children():      # (what the slow lamp is made of does not stand in its own light)
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eye(z, host, st)
	_uses(z, host, st)
	_see_out(z)
	_fall_to(z, 0.0)
	z.tick(func(dt: float) -> void:
		dt = minf(dt, 0.1)
		st["t"] = float(st["t"]) + dt
		var e: Vector3 = (host.call("eye_feet") as Vector3) - O
		var h: float = host.get("sim_hour")
		var day := floorf(float(host.get("sim_day")))
		if dt > 0.0:
			var w := (e - (st["was"] as Vector3)) * Vector3(1, 0, 1)
			st["v"] = lerpf(float(st["v"]), minf(w.length() / dt, 9.0), minf(1.0, dt * 5.0))
		st["was"] = e
		_swings(z, host, st, e, dt)
		if e.x > -19.0 and e.x < 14.0:
			_hands_go(z, h, day)
			_goods(z, host, st, e, h, day, dt)
			_waters(z, host, st, e, dt)
			_fall_to(z, day + h / 24.0)
		if float(st["ear"]) > 0.0:      # (forty of them through a wall three metres thick)
			st["ear"] = float(st["ear"]) - dt
			st["patter"] = float(st["patter"]) - dt
			if float(st["patter"]) <= 0.0:
				st["patter"] = randf_range(0.04, 0.15)
				_cue(host, "tick", Vector3(0.0, EARY, NW + 0.15), randf_range(0.05, 0.16), randf_range(0.7, 2.1))
		_turns(z, host, st, e, dt)
		if e.x < -13.0:
			_west_goes(z, host, st, e, dt))


## whatever swings. Those nearest to one are heard
static func _swings(z: Variant, host: Node, st: Dictionary, e: Vector3, dt: float) -> void:
	var t: float = st["t"]
	st["tick"] = float(st["tick"]) - dt
	var pace: Node3D = z.get_meta("pace")
	var cradle: Node3D = z.get_meta("cradle")
	# number 31 stands on a loose board: it hangs still, until somebody stands there, and then it goes as they do
	var on := Vector2(e.x - 10.9, e.z + 5.45).length() < 1.55 and absf(e.y) < 1.0
	st["here"] = move_toward(float(st["here"]), 1.0 if on else 0.0, dt * (0.55 if on else 0.16))
	st["pp"] = float(st["pp"]) + dt * (1.50 if float(st["v"]) < 0.4 else clampf(PI * float(st["v"]) / 0.78, 2.4, 7.5))
	# number 23 goes for as long as one turn of the key lasts
	st["key"] = maxf(0.0, float(st["key"]) - dt)
	st["rock"] = move_toward(float(st["rock"]), 1.0, dt * 0.5) if float(st["key"]) > 0.0 else float(st["rock"]) * exp(-dt / 5.0)
	for s: Dictionary in z.get_meta("swing"):
		var n: Node3D = s["n"]
		var at: Vector3 = s["at"]
		var d := at.distance_to(e)
		if d > 36.0:
			continue
		var a: float = s["a"]
		var ph := t * float(s["w"]) + float(s["p"])
		if n == pace:
			ph = st["pp"]
			a *= smoothstep(0.0, 1.0, float(st["here"]))
		elif n == cradle:
			a *= float(st["rock"])
		n.basis = (s["b"] as Basis) * Basis(s["ax"] as Vector3, a * sin(ph))
		var half := floori(ph / PI)
		if half != int(s["was"]):
			s["was"] = half
			if float(s["tick"]) > 0.0 and a > 0.012 and d < 7.5 and float(st["tick"]) <= 0.0:
				st["tick"] = 0.045
				_cue(host, "tick", at, float(s["tick"]) * 0.20, float(s["pitch"]) * (1.0 if half % 2 == 0 else 0.92))


## the hands go round to the left, and none of them asks another
static func _hands_go(z: Variant, h: float, day: float) -> void:
	for q: Dictionary in z.get_meta("hands"):
		var per: float = q["per"]
		var x := (day * 24.0 + h if per == 23.93 else h) + float(q["off"])
		var step: float = q["step"]
		if step > 0.0:
			x = floorf(x * step + 0.001) / step
		var a := float(q["sg"]) * TAU * fposmod((x - 12.0) / per, 1.0)
		if absf(a - float(q.get("a", 99.0))) > 0.0008:
			q["a"] = a
			(q["n"] as Node3D).basis = (q["b"] as Basis) * Basis(q.get("ax", Vector3.BACK) as Vector3, a)


## what goes by weight, by sand and by the sky
static func _goods(z: Variant, host: Node, st: Dictionary, e: Vector3, h: float, day: float, dt: float) -> void:
	var t: float = st["t"]
	var mats: Object = z.get("mats")
	var now: float = host.get("day_now")
	# 39: it goes round to the left, once in eight seconds and a half
	var s: Array = z.get_meta("slow")
	st["slow"] = fposmod(float(st["slow"]) - dt * 360.0 / float(s[2]), 360.0)
	var az := deg_to_rad(float(st["slow"]))
	var b := Basis(Vector3.UP, -az) * Basis(Vector3.RIGHT, float(s[3])) * Basis(Vector3.UP, az)
	(s[0] as Node3D).basis = b
	if z.has_meta("lamp39"):
		(z.get_meta("lamp39") as Node3D).position = Vector3(C.x, TOP - 0.16, C.y) + b * Vector3(0, -float(s[1]) + 0.09, 0)
	# 24, the roof: one round more has a light behind it whenever it strikes
	var li := mats.call("mat", "hr.lights") as ShaderMaterial
	var struck := floorf(h)
	if float(st["lit"]) < 0.0:
		st["lit"] = struck
		li.set_shader_parameter("lit", struck)
	elif absf(float(st["lit"]) - struck) > 0.001:
		if st.get("struck", struck) != struck:
			_cue(host, "chime", Vector3(C.x, 10.0, C.y), 0.55, 0.5)
		st["lit"] = move_toward(float(st["lit"]), struck, dt * (0.8 if struck > 0.0 else 9.0))
		li.set_shader_parameter("lit", st["lit"])
	st["struck"] = struck
	li.set_shader_parameter("day", now)
	li.set_shader_parameter("sun_k", host.get("sun_k"))
	li.set_shader_parameter("to_sun", host.get("sun_dir"))
	var night := (1.0 - smoothstep(0.15, 0.75, now)) * float(st["lit"]) / float(ROUNDS)
	if absf(night - float(st["night"])) > 0.015 and z.has_meta("neck"):
		st["night"] = night
		var nk: Array = z.get_meta("neck")
		for j in nk.size():
			var l: Light3D = nk[j]
			l.light_energy = float(l.get_meta("full")) * (1.0 - smoothstep(0.15, 0.75, now)) * clampf(float(st["lit"]) / float([9.0, 18.0][j]), 0.0, 1.0)
			l.visible = l.light_energy > 0.01
	# 3: a day behind, until somebody puts it on
	var set_: float = float(host.call("flag", "hour3", -1.0))
	var want := TAU / 7.0 * (posmod(int(day), 7) - 1 + (1 if set_ == day else 0))
	var dw: Array = z.get_meta("days")
	if float(st["days"]) < -90.0:
		st["days"] = want
		(dw[0] as Node3D).basis = (dw[1] as Basis) * Basis(Vector3.BACK, want)
	elif absf(angle_difference(float(st["days"]), want)) > 0.0005:
		st["days"] = float(st["days"]) + clampf(angle_difference(float(st["days"]), want), -dt * 1.3, dt * 1.3)
		(dw[0] as Node3D).basis = (dw[1] as Basis) * Basis(Vector3.BACK, float(st["days"]))
	# 14: the sun, as large as a plum, on the floor. When it lies on the line it is noon
	var sd: Vector3 = host.get("sun_dir")
	var nn: Array = z.get_meta("noon")
	var spot: Node3D = nn[0]
	var H: Vector3 = nn[1]
	spot.visible = float(host.get("sun_k")) > 0.04 and sd.z < -0.15 and sd.y > 0.03 and absf(sd.x) < -0.52 * sd.z
	if spot.visible:
		var tf := (H.y - 0.021) / sd.y
		var tw := (HS - 0.047 - H.z) / -sd.z
		var r := 0.018 + 0.0047 * minf(tf, tw)
		var p := H - sd * minf(tf, tw)
		var g := Vector3(sd.x, 0, sd.z).normalized()
		spot.transform = Transform3D(Basis(Vector3.UP.cross(g) * r, Vector3.UP, g * r / sd.y), p) if tf < tw else Transform3D(Basis(Vector3.RIGHT * r, Vector3.FORWARD, Vector3.UP * r / -sd.z), p)
	# 16: open from six to a quarter to six
	var open := smoothstep(5.9, 6.25, h) * (1.0 - smoothstep(17.75, 17.95, h))
	if absf(open - float(st.get("open", -1.0))) > 0.004:
		st["open"] = open
		for q: Array in z.get_meta("plant"):
			(q[0] as Node3D).basis = Basis(Vector3.UP, q[1]) * Basis(Vector3.RIGHT, -lerpf(1.18 + float(q[2]) * 0.22, float(q[2]) * 0.62, open))
	# 29: a day from the head of the plank to its foot
	var dr: Array = z.get_meta("drum")
	var f := fposmod(h - 12.0, 24.0) / 24.0
	var go := 2.0 * float(dr[2]) * f
	(dr[0] as Node3D).transform = (dr[1] as Transform3D) * Transform3D(Basis(Vector3.BACK, go / float(dr[3])), Vector3(float(dr[2]) - go, float(dr[3]), 0.0))
	# 15: its own warmth turns it
	(z.get_meta("lantern") as Node3D).basis = Basis(Vector3.UP, t * 0.19)
	# 5: an eighth of a turn whenever a scoop is full
	st["wheel"] = float(st["wheel"]) + dt
	var we: Array = z.get_meta("sandwheel")
	if float(st["wheel"]) > 36.0:
		st["wheel"] = 0.0
		st["eighth"] = (int(st["eighth"]) + 1) % 8
		if Vector2(e.x + 8.75, e.z - 2.55).length() < 11.0:
			_cue(host, "wood", we[0].position, 0.30, 0.6)
	if we.size() < 3:
		we.append((we[0] as Node3D).basis)
	var k := clampf(float(st["wheel"]) / 1.5, 0.0, 1.0)
	(we[0] as Node3D).basis = (we[2] as Basis) * Basis(Vector3.BACK, -TAU / 8.0 * (int(st["eighth"]) - 1 + smoothstep(0.0, 1.0, k) + 0.10 * sin(k * PI) * (1.0 - k)))
	# 40: whichever pan is full goes down; four times in an hour
	var side := 1.0 if int(h * 4.0) % 2 == 0 else -1.0
	var was: float = st["tip"]
	st["tip"] = move_toward(was, side, dt * 1.6)
	if was != side and float(st["tip"]) == side:
		_cue(host, "glass", Vector3(C.x, 1.0, C.y), 0.16, 1.4)
	var pans: Array = z.get_meta("balance")
	var tilt := deg_to_rad(7.5) * float(st["tip"]) + 0.004 * sin(t * 1.9)
	(pans[0] as Node3D).basis = Basis(Vector3.BACK, tilt)
	for i in 2:
		var sx := -1.0 if i == 0 else 1.0
		(pans[i + 1] as Node3D).position = Vector3(C.x, 1.10, C.y) + Basis(Vector3.BACK, tilt) * Vector3(sx * 0.285, 0.010, 0.0)
	# the thread: brighter when there is a day to come down with it
	var dim := lerpf(0.42, 1.0, now)
	if absf(dim - float(st["dim"])) > 0.02:
		st["dim"] = dim
		for c: Node in (z.get_meta("thread") as Node).get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).set_instance_shader_parameter("dim", dim)
	# 11: from one end of its tray to the other, and back
	var tr: Array = z.get_meta("tray")
	st["tray"] = float(st["tray"]) + dt / 14.0
	if float(st["tray"]) > 1.06:
		st["tray"] = 0.0
		st["side"] = -float(st["side"])
		if (tr[0] as Node3D).position.distance_to(e) < 8.0:
			_cue(host, "clack", (tr[0] as Node3D).position, 0.16, 1.5)
	var lean_ := float(st.get("lean", 0.0))
	lean_ = move_toward(lean_, float(st["side"]), dt * 9.0)
	st["lean"] = lean_
	(tr[0] as Node3D).transform = (tr[1] as Transform3D) * Transform3D(Basis(Vector3.BACK, -0.034 * lean_), Vector3.ZERO)
	var way: PackedVector3Array = tr[3]
	var u := clampf(float(st["tray"]), 0.0, 1.0) * (way.size() - 1)
	if float(st["side"]) < 0.0:
		u = way.size() - 1 - u
	var i0 := clampi(int(u), 0, way.size() - 2)
	var q0 := u - i0
	if float(st["side"]) > 0.0:
		q0 = pow(q0, 1.35)
	else:
		q0 = 1.0 - pow(1.0 - q0, 1.35)
	(tr[2] as Node3D).transform = (tr[0] as Node3D).transform * Transform3D(Basis.IDENTITY, way[i0].lerp(way[i0 + 1], q0))


## the drip, the bowl, the reed, the stair of bowls
static func _waters(z: Variant, host: Node, st: Dictionary, e: Vector3, dt: float) -> void:
	# 27
	st["drip"] = float(st["drip"]) + dt
	var dp: Array = z.get_meta("drip")
	var n: Node3D = dp[0]
	var tau := float(st["drip"]) - 4.4
	var fall_ := sqrt(2.0 * (float(dp[1]) - float(dp[2])) / G)
	n.scale = Vector3.ONE * clampf(float(st["drip"]) / 4.2, 0.05, 1.0)
	n.position.y = float(dp[1]) - (0.5 * G * tau * tau if tau > 0.0 else 0.0)
	if tau > fall_:
		st["drip"] = 0.0
		n.position.y = float(dp[1])
		if n.position.distance_to(e) < 9.0:
			_cue(host, "drop", Vector3(n.position.x, 0.8, n.position.z), 0.34)
	# 26: it fills, it tips, it knocks
	st["reed"] = float(st["reed"]) + dt
	var r: float = st["reed"]
	var rd: Array = z.get_meta("reed")
	var up := deg_to_rad(20.0)
	var a := up - deg_to_rad(5.0) * smoothstep(9.0, 16.4, r)
	if r > 16.4:
		a = lerpf(deg_to_rad(15.0), deg_to_rad(-30.0), pow(clampf((r - 16.4) / 0.42, 0.0, 1.0), 2.0))
	if r > 17.3:
		a = lerpf(deg_to_rad(-30.0), up, pow(clampf((r - 17.3) / 0.38, 0.0, 1.0), 1.7))
	if r > 17.68 and r < 18.1:
		a = up - deg_to_rad(4.5) * sin((r - 17.68) / 0.42 * PI)
		if not st.get("knocked", false):
			st["knocked"] = true
			if (rd[1] as Vector3).distance_to(e) < 13.0:
				_cue(host, "wood", rd[2], 0.42, 1.25)
	if r > 16.7 and not st.get("poured", false):
		st["poured"] = true
		if (rd[1] as Vector3).distance_to(e) < 9.0:
			_cue(host, "splash", (rd[1] as Vector3) + Vector3(0.6, -0.3, 0.3), 0.18, 1.3)
	if r > 18.1:
		st["reed"] = 0.0
		st["knocked"] = false
		st["poured"] = false
	(rd[0] as Node3D).basis = Basis(Vector3.BACK, a)
	# 6: it goes down once in twenty-four minutes, and lies there until it is lifted out
	var bo: Array = z.get_meta("bowl")
	var p: Vector3 = bo[1]
	var full: float = st["bowl"]
	if full < 1.0:
		full = minf(1.0, full + dt / 72.0)
		st["bowl"] = full
		(bo[0] as Node3D).position = p + Vector3(0.004 * sin(float(st["t"]) * 0.7), -0.052 * pow(full, 1.6) + 0.0015 * sin(float(st["t"]) * 1.7), 0.004 * cos(float(st["t"]) * 0.6))
		if full >= 1.0 and p.distance_to(e) < 9.0:
			_cue(host, "water", p, 0.22, 0.8)
	else:
		st["down"] = minf(1.0, float(st["down"]) + dt * 0.7)
		(bo[0] as Node3D).position = p + Vector3(0, -0.052 - 0.36 * smoothstep(0.0, 1.0, float(st["down"])), 0)
	# 12
	st["water"] = float(st["water"]) - dt
	var w: Vector3 = z.get_meta("stair")
	if float(st["water"]) <= 0.0:
		st["water"] = 1.7
		if w.distance_to(e) < 8.5:
			_cue(host, "drop", w + Vector3(0.4 * sin(float(st["t"]) * 7.0), sin(float(st["t"]) * 3.0), 0.3), 0.13, 0.75 + 0.25 * sin(float(st["t"]) * 5.0))


# ------------------------------------------------------------------ the roof that turns
static func _turns(z: Variant, host: Node, st: Dictionary, e: Vector3, dt: float) -> void:
	var goal: float = st["to"]
	var at: float = st["turn"]
	if at == goal:
		return
	at = move_toward(at, goal, dt / 13.0)
	st["turn"] = at
	var az := lerpf(LOOK, ROUND, smoothstep(0.0, 1.0, at))
	var c := S.turn(az, 0.0).translated(Vector3(OC.x, 0, OC.y))
	(z.get_meta("cone") as Node3D).transform = c
	var g: Array = z.get_meta("glass")
	(g[0] as Node3D).transform = c
	(g[1] as Node3D).transform = _aimed(az)
	if z.has_meta("slot"):
		var sl: Array = z.get_meta("slot")
		(sl[0] as Node3D).transform = c * (sl[1] as Transform3D)
	st["rumble"] = float(st["rumble"]) - dt
	if float(st["rumble"]) <= 0.0 and absf(e.x) < 6.0:
		st["rumble"] = 0.85
		_cue(host, "wheel", Vector3(OC.x, 5.3, OC.y) + S.pol(4.0, float(st["t"]) * 90.0), 0.42, 0.7)


## what stands in the glass: at night the field as it is drawn, with the one that will not keep its place; when it is light, or when it has been turned to the giant, what is there
static func _eye(z: Variant, host: Node, st: Dictionary) -> void:
	var mat := (z.get("mats") as Object).call("mat", "hr.eye") as ShaderMaterial
	var vp := SubViewport.new()
	vp.name = "Long_glass"
	vp.size = Vector2i(512, 512)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.positional_shadow_atlas_size = 0
	var cam := Camera3D.new()
	cam.cull_mask = 0xFFFFF
	cam.near = 0.5
	cam.far = 6000.0
	cam.fov = 5.0
	vp.add_child(cam)
	(z as Node).add_child(vp)
	mat.set_shader_parameter("view", vp.get_texture())
	z.set_meta("cam", cam)
	z.tick(func(dt: float) -> void:
		st["eye"] = float(st["eye"]) - dt
		if float(st["eye"]) > 0.0:
			return
		st["eye"] = 0.08
		var e: Vector3 = (host.call("eye_feet") as Vector3) - O
		if e.y < 2.0 or e.y > 6.5 or Vector2(e.x - OC.x, e.z - OC.y).length() > 4.5:
			return
		var turn: float = st["turn"]
		var d := maxf(smoothstep(0.25, 0.5, float(host.get("day_now"))), smoothstep(0.55, 0.9, turn))
		mat.set_shader_parameter("day", d)
		mat.set_shader_parameter("bright", 1.0 if turn == float(st["to"]) else 0.35)
		if d > 0.02:
			var x := _aimed(lerpf(LOOK, ROUND, smoothstep(0.0, 1.0, turn)))
			cam.transform = Transform3D(x.basis, x.origin - x.basis.z * 7.6)
			cam.fov = 5.0 if turn < 0.5 else 9.0
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE)


# ------------------------------------------------------------------ what one can do
static func _uses(z: Variant, host: Node, st: Dictionary) -> void:
	var W := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	var today := func() -> float: return floorf(float(host.get("sim_day")))
	# 3
	if float(host.call("flag", "hour3", -1.0)) >= 0.0:
		_sign(z)
	z.use(Vector3(-4.63, 1.55, HN + 0.10), "Put it on by a day", func(_c: Dictionary) -> bool:
		host.call("set_flag", "hour3", today.call())
		host.call("sound", "clack", W.call(Vector3(-4.63, 1.65, HN + 0.1)), 0.5)
		_sign(z)
		host.call("deed", "yesterday", "Number 3", "It is right. It will be right until midnight, and after that it will be right yesterday again.\n\nOn its card nine people have written their names, and one of them twice.")
		return true, {"id": "yesterday", "name": "Number 3", "sub": "Right yesterday", "reach": 2.6, "toward": Vector3(-4.63, 1.65, HN + 0.10), "wide": 1.0, "when": func() -> bool: return float(host.call("flag", "hour3", -1.0)) != float(today.call())})
	# 19
	var sl := to(10.95, 0.0, -14.55, 225.0)
	z.use(sl * Vector3(0, 0.96, 0.10), "Lift the cover", func(_c: Dictionary) -> bool:
		host.call("sound", "latch", W.call(sl * Vector3(0, 0.96, 0.10)), 0.3)
		host.call("toast", "Not yet", "There is a button under it, no bigger than a lentil. Round it, in eight hands, somebody has written the same two words: *not yet*.\n\nThe eighth hand is a child's.", 9.0)
		return true, {"id": "notyet", "name": "Number 19", "sub": "A small cover, half way up", "reach": 2.2, "toward": sl * Vector3(0, 0.96, 0.10)})
	# 23
	z.use(Vector3(14.10, 1.25, 0.60), "Wind it", func(_c: Dictionary) -> bool:
		st["key"] = 42.0
		for j in 3:
			_cue(host, "clack", Vector3(14.5, 1.2, 0.6), 0.10, 2.0 + 0.1 * j)
		host.call("deed", "cradle", "Number 23", "One turn, and it goes for about as long as it takes to fall asleep.")
		return true, {"id": "wind", "name": "Number 23", "sub": "The key is in it", "reach": 2.3, "toward": Vector3(14.52, 1.2, 0.60), "when": func() -> bool: return float(st["key"]) <= 0.0})
	# 6
	var bp: Vector3 = (z.get_meta("bowl") as Array)[1]
	z.use(bp + Vector3(0.25, 0.1, 0.0), "Lift the bowl out", func(_c: Dictionary) -> bool:
		host.call("sound", "splash", W.call(bp), 0.25)
		st["bowl"] = 0.0
		st["down"] = 0.0
		host.call("toast", "Number 6", "There is a hole in it, as wide as a straw. It is set on the water empty. When it has gone down, that is twenty-four minutes, and whoever is nearest gets a wet sleeve.", 8.0)
		return true, {"id": "bowl", "name": "Number 6", "sub": "It has gone down", "reach": 2.1, "toward": bp, "when": func() -> bool: return float(st["bowl"]) >= 1.0 and float(st["down"]) > 0.9})
	# the roof, and the glass, which stands in one of two places
	var still := func() -> bool: return float(st["turn"]) == float(st["to"])
	z.use(pol(OC, 203.0, 4.15, DECK + 1.40), "Pull the roof round", func(_c: Dictionary) -> bool:
		st["to"] = 1.0 - float(st["to"])
		host.call("sound", "rope", W.call(pol(OC, 203.0, 4.2, DECK + 1.4)), 0.5)
		host.call("deed", "roof", "It goes with one hand", "It weighs as much as eleven yaks. One pulls, and nothing happens, and one goes on pulling. After that one has to walk with it.")
		return true, {"id": "roof", "name": "An end of rope", "sub": "Eight of them hang from the roof", "reach": 2.1, "toward": pol(OC, 203.0, 4.3, DECK + 1.40), "when": still})
	for q: Array in [["eye", 255.0, 0.0], ["eye2", 195.0, 1.0]]:
		var at := pol(OC, q[1], 2.42, 4.60)
		z.use(at, "Look through the glass", func(_c: Dictionary) -> bool:
			var g: Node3D = (z.get_meta("glass") as Array)[1]
			if bool(host.call("lean", W.call(g.transform * Vector3(0, 0, 2.432)), W.call(g.transform * Vector3.ZERO))):
				if float(q[2]) > 0.5:
					host.call("toast", "The edge of the giant", "There is none. It grows thinner, and after a while one is looking at sky.", 7.0)
				elif float(host.get("day_now")) > 0.4:
					host.call("toast", "Something large and white", "It has a hem. There is a peg at either end of it.", 7.0)
				else:
					host.call("toast", "The field", "All of them twinkle but one, and that one is not where it has been drawn.", 7.0)
			return true, {"id": q[0], "name": "The long glass", "sub": "It has a cup for the eye", "reach": 1.9, "toward": at, "when": func() -> bool: return bool(still.call()) and float(st["to"]) == float(q[2])})
	# the ear
	z.use(Vector3(0.0, EARY, NW + 0.24), "Put an ear to it", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", W.call(Vector3(0.15, EARY + 0.03, NW + 0.36)), W.call(Vector3(2.0, EARY - 0.35, NW + 2.2)))):
			st["ear"] = 9.0
			host.call("toast", "The hall", "All of them at once and very small, like rain on a tent.\n\nWhoever keeps the book up here listens, and then writes down an hour. Asked which clock said so, they shrug.", 9.0)
		return true, {"id": "ear", "name": "A brass cup in the wall", "sub": "It has a stopper on a chain", "reach": 2.0, "toward": Vector3(0.0, EARY, NW + 0.16)})
	# the rope nobody pulls
	z.use(Vector3(WC.x - 0.28, 1.35, WC.y + 0.22), "Hold the rope", func(_c: Dictionary) -> bool:
		host.call("sound", "rope", W.call(Vector3(WC.x - 0.28, 1.35, WC.y + 0.22)), 0.3)
		host.call("deed", "rope", "To know where it is", "Everybody who keeps the watch holds it once, on their first night, with the lamps out.\n\nThere is nobody alive who has heard the bell. The rope is new every spring.")
		return true, {"id": "rope", "name": "The bell's rope", "sub": "It comes down from the top of the tower", "reach": 2.2, "toward": Vector3(WC.x - 0.28, 1.35, WC.y + 0.22)})
	# the eighth chair
	var ch := pol(WC, 90.0, WA - 0.52, LOFT) + Vector3(0, 0, -0.10)
	z.use(ch + Vector3(0, 0.7, 0), "Sit down", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", W.call(ch + Vector3(0.02, 1.16, 0)), W.call(ch + Vector3(0.02, 1.16, 0) + S.pol(10.0, 81.0, -0.10)))):
			host.call("sound", "wood", W.call(ch + Vector3(0, 0.45, 0)), 0.3)
			host.call("deed", "chair", "The eighth chair", "Seven of them look straight out. This one has been turned a little to the left.\n\nFar down the valley there is a stone with a hole in it. On two mornings in the year the hole is full.")
		return true, {"id": "chair", "name": "The chair in the east window", "sub": "It does not stand as the others do", "reach": 2.0, "toward": ch + Vector3(0, 0.6, 0)})
	# 22, by the nose
	var sm: Vector3 = z.get_meta("smells")
	z.snare(Vector3(sm.x + 0.55, 0.0, sm.z), 1.25, func() -> void:
		var j := int(fposmod(float(host.get("sim_hour")) - 5.0, 24.0) / 3.0)
		if j != int(st["smell"]):
			st["smell"] = j
			host.call("toast", ["Sandalwood", "Juniper", "Cedar", "Cloves", "Camphor", "Benzoin", "Myrrh", "Pine"][j], ["That is past five, and time to get up.", "That is past eight.", "That is past eleven.", "That is past two.", "That is past five.", "That is past eight.",
				"That is past eleven.", "That is past two."][j], 5.0), {"again": true})


## one name more on the card of number 3
static func _sign(z: Variant) -> void:
	var ca := (z.get("mats") as Object).call("mat", "hr.card") as ShaderMaterial
	var who: PackedFloat32Array = ca.get_shader_parameter("names")
	who[3] = 10.0
	ca.set_shader_parameter("names", who)


## on the west roof: the harp, when it likes, and the bees while it is light
static func _west_goes(z: Variant, host: Node, st: Dictionary, e: Vector3, dt: float) -> void:
	st["harp"] = float(st["harp"]) - dt
	if float(st["harp"]) <= 0.0:
		st["harp"] = 0.7 + 4.5 * randf() * randf()
		_cue(host, "chime", z.get_meta("harp"), 0.05 + 0.11 * randf(), [0.42, 0.50, 0.56, 0.63, 0.75][randi() % 5])
	var on := float(host.get("day_now")) > 0.45 and e.x < -13.0
	var t: float = st["t"]
	var all: Array = z.get_meta("swarm", [])
	for j in all.size():
		var n: Node3D = all[j]
		n.visible = on
		if on:
			var c := Vector3(-28.6 + 1.42 * (j % 8), 0.62, -1.25)
			var u := t * (0.50 + 0.07 * (j % 5)) + j * 1.7
			var far := 0.5 + 0.5 * sin(u * 0.7)
			n.position = c + Vector3(0.9 * sin(u * 1.9) * far + 0.05 * sin(u * 23.0), 0.15 + 1.1 * far + 0.05 * sin(u * 31.0), -2.2 * far * absf(cos(u * 0.6)))
			if j == 0 and fmod(t, 3.0) < dt and n.position.distance_to(e) < 9.0:
				_cue(host, "wheel", n.position, 0.03, 2.4)


# ------------------------------------------------------------------ the light
## a wall that only throws a shadow, from a to b, with holes in it: [how far along, how wide, its foot, how high]
static func _veil(z: Variant, a: Vector2, b: Vector2, y0: float, y1: float, holes := [], t := 0.24) -> void:
	var d := (b - a).normalized()
	var ba := Basis(Vector3.UP, atan2(-d.y, d.x))
	var put := func(s0: float, s1: float, h0: float, h1: float) -> void:
		if s1 - s0 > 0.02 and h1 - h0 > 0.02:
			var c := a + d * (s0 + s1) * 0.5
			(z.cast_only as Array).append([Transform3D(ba, Vector3(c.x, (h0 + h1) * 0.5, c.y)), Vector3(s1 - s0, h1 - h0, t)])
	var s := 0.0
	for q: Array in holes:
		var l := float(q[0]) - float(q[1]) * 0.5
		var r := float(q[0]) + float(q[1]) * 0.5
		put.call(s, l, y0, y1)
		put.call(l, r, y0, float(q[2]))
		put.call(l, r, float(q[2]) + float(q[3]), y1)
		s = r
	put.call(s, a.distance_to(b), y0, y1)


static func _light(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var amber := Color(1.0, 0.70, 0.40)
	var sky := Color(0.93, 0.95, 1.0)
	# ---- the hall. 39 is most of the light there is; what the walls throw back of it is taken from where it is on the whole: over the table
	var full := 3.4
	var at := Vector3(C.x, LOW + 0.09, C.y)
	z.set_meta("lamp39", z.omni(at + Vector3(0, 0, -SLOW), amber, full, 16.0, {"att": 1.10, "shadow": true, "size": 0.05, "nogi": true, "fog": 0.30, "spec": 0.5, "name": "Lamp39"}))
	z.omni(at, amber, 0.001, 16.0, {"att": 1.10, "gi": 1000.0 * full, "stands": "39"})
	# the neck: by night as much of it as has struck, by day the sky through paper
	var neck: Array = []
	for q: Array in [[8.0, 1.5, 7.5], [12.0, 1.1, 5.5]]:
		var l: Light3D = z.omni(Vector3(C.x, q[0], C.y), Color(1.0, 0.60, 0.26), q[1], q[2], {"att": 1.0, "fog": 0.35, "spec": 0.2, "stands": "the roof"})
		l.set_meta("full", q[1])
		neck.append(l)
	z.set_meta("neck", neck)
	z.lit(z.omni(Vector3(C.x, 9.2, C.y), Color(1.0, 0.95, 0.87), 2.3, 13.0, {"att": 0.9, "fog": 0.6, "spec": 0.3, "stands": "the roof"}), "day", 0.0)
	# the windows: the sky by day; by night what the giant sends, and there is a good deal of it
	for x: float in [BAYS[0], BAYS[2], BAYS[3]]:
		z.lit(z.area(Vector3(x, 3.9, HN - 2.45), Vector3(0, -0.22, 1), 2.2, 3.6, sky, 1.30, 14.0, {"att": 0.85, "spec": 0.4, "fog": 0.4, "gi": 1.3, "shadow": x == BAYS[2], "nbias": 3.0, "bias": 0.08, "stands": "a window"}), "day", 0.12)
	z.lit(z.area(Vector3(-HX - 2.70, 3.9, -2.54), Vector3(1, -0.22, 0), 6.6, 3.6, sky, 0.90, 14.0, {"att": 0.85, "spec": 0.4, "fog": 0.4, "gi": 1.3, "shadow": true, "nbias": 3.0, "bias": 0.08, "stands": "two windows"}), "day", 0.06)
	z.lit(z.area(Vector3(HX + 2.70, 3.9, -0.08), Vector3(-1, -0.22, 0), 2.2, 3.6, sky, 1.10, 13.0, {"att": 0.85, "spec": 0.4, "fog": 0.4, "gi": 1.3, "stands": "a window"}), "day", 0.05)
	z.sun("North", Vector3(0.0, 3.9, HN - 2.6), 8.7, 10.5, {"az": Vector2(-82, 82), "reach": 32.0, "soft": 0.12})
	z.sun("East", Vector3(HX + 2.8, 3.9, -0.08), 1.9, 10.5, {"az": Vector2(66, 150), "reach": 32.0, "soft": 0.10})
	z.sun("West", Vector3(-HX - 2.8, 3.6, -2.54), 4.2, 10.5, {"az": Vector2(210, 294), "reach": 32.0, "soft": 0.10})
	# (what the sun does not pass. A roof seen from below has no back)
	var bays: Array = []
	for x: float in BAYS:
		bays.append([x + 15.2, 3.10, 0.0, 6.2])
	_veil(z, V(-15.2, HN - 2.82), V(15.2, HN - 2.82), 0.0, 7.2, bays)
	_veil(z, V(-HX - 3.06, HN - 2.8), V(-HX - 3.06, 8.0), 0.0, 7.2, [[-9.0 - HN + 2.8, 1.2, 0.0, 2.4], [-5.0 - HN + 2.8, 3.10, 0.0, 6.2], [-0.08 - HN + 2.8, 3.10, 0.0, 6.2]])
	_veil(z, V(HX + 3.06, HN - 2.8), V(HX + 3.06, 8.0), 0.0, 7.2, [[-0.08 - HN + 2.8, 3.10, 0.0, 6.2]])
	var co: Array = z.cast_only
	for q: Array in [[-15.2, -18.6, 15.2, -12.4], [-15.2, 2.4, 15.2, 8.9], [-15.2, -12.4, -7.4, 2.4], [7.4, -12.4, 15.2, 2.4]]:
		co.append([Transform3D(Basis.IDENTITY, Vector3((float(q[0]) + float(q[2])) * 0.5, 7.2, (float(q[1]) + float(q[3])) * 0.5)), Vector3(float(q[2]) - float(q[0]), 0.2, float(q[3]) - float(q[1]))])
	for q: Array in [[V(-7.6, -12.6), V(7.6, -12.6)], [V(7.6, -12.6), V(7.6, 2.6)], [V(7.6, 2.6), V(-7.6, 2.6)], [V(-7.6, 2.6), V(-7.6, -12.6)]]:
		_veil(z, q[0], q[1], 7.1, 17.6)
	co.append([Transform3D(Basis.IDENTITY, Vector3(C.x, 17.7, C.y)), Vector3(15.4, 0.2, 15.4)])
	co.append([Transform3D(Basis.IDENTITY, Vector3(17.3, 4.6, -9.5)), Vector3(8.4, 9.2, 13.8)])      # (the stair's house, with the morning behind it)
	# the small ones
	z.omni(pol(C, 247.5, RAD - 0.62, 1.50), amber, 0.60, 3.8, {"att": 1.2, "fog": 0.5, "stands": "7"})
	z.omni(pol(C, 202.5, RAD - 0.48, 1.86), amber, 0.50, 3.4, {"att": 1.2, "fog": 0.5, "stands": "25"})
	z.omni(pol(C, 157.5, RAD - 0.60, 2.86), Color(1.0, 0.66, 0.34), 1.5, 8.5, {"att": 1.0, "fog": 0.2, "shadow": true, "size": 0.008, "nogi": true, "name": "Lantern15"})
	z.omni(to(10.95, 0.0, -14.55, 225.0) * Vector3(0, 1.45, 0.42), Color(0.66, 1.0, 0.84), 0.30, 3.2, {"att": 1.1, "fog": 0.3, "stands": "19"})
	for x: float in [7.07, 5.03]:
		z.lit(z.omni(Vector3(x, 1.20, 5.52), amber, 1.25, 4.8, {"att": 1.25, "fog": 0.4, "stands": "the bench"}), "night", 0.35)
	# the clocks' own: every one stands before its flame; what the walls throw back of it is taken together from those that hang near one another
	var sets: Array = []
	for q: Array in WICKS:
		var got := false
		for g: Array in sets:
			var c: Vector3 = g[0] / float(g[2])
			var n: Vector3 = g[1]
			if not got and n.dot(q[1]) > 0.8 and absf((c - (q[0] as Vector3)).dot(n)) < 0.3 and c.distance_to(q[0]) < 2.9:
				g[0] += q[0]
				g[2] += 1
				got = true
		if not got:
			sets.append([q[0], q[1], 1])
		z.lit(z.omni(q[0], amber, 0.44, 3.2, {"att": 1.25, "fog": 0.3, "spec": 0.3 if q.size() < 3 else 0.0, "nogi": true, "far": 34.0, "stands": "a clock's lamp"}), "night", 0.40)
	for g: Array in sets:
		z.omni(g[0] / float(g[2]), amber, 0.001, 4.4, {"att": 1.25, "gi": 450.0 + 120.0 * (int(g[2]) - 1), "stands": "the clocks' lamps"})
	# ---- the observatory: they work in the dark, and what light they have is small and near what it is for
	for a: float in [139.0, 186.0]:
		z.omni(pol(OC, a, 3.86, 1.20), Color(1.0, 0.63, 0.32), 0.95, 4.6, {"att": 1.3, "fog": 0.4, "stands": "the desk"})
	z.omni(pol(OC, 156.0, 3.60, DECK + 0.72), Color(1.0, 0.36, 0.16), 0.55, 4.2, {"att": 1.2, "fog": 0.4, "stands": "the small table"})
	var sl := Transform3D(Basis.looking_at(Vector3(0, -0.55, 1.0).normalized(), Vector3.UP), Vector3(0, 8.0, -3.0))
	var day_: Light3D = z.area(Vector3.ZERO, Vector3(0, -0.55, 1.0), 1.15, 5.4, sky, 2.0, 12.0, {"att": 0.85, "spec": 0.4, "fog": 0.8, "gi": 1.4, "stands": "the slot"})
	day_.transform = (z.get_meta("cone") as Node3D).transform * sl
	z.set_meta("slot", [day_, sl])
	z.lit(day_, "day", 0.08)
	# ---- the watch: coals, and the sky by eight windows
	var br := pol(WC, 305.0, 2.05, LOFT)
	z.omni(br + Vector3(0, 0.80, 0), Color(1.0, 0.45, 0.17), 1.9, 7.5, {"att": 1.1, "fog": 0.4, "shadow": true, "size": 0.12, "name": "Coals"})
	z.lit(z.omni(Vector3(WC.x, LOFT + 1.9, WC.y), sky, 1.8, 6.5, {"att": 0.9, "fog": 0.3, "spec": 0.2, "stands": "eight windows"}), "day", 0.10)
	z.lit(z.omni(Vector3(WC.x, 4.4, WC.y), sky, 1.35, 7.5, {"att": 0.9, "fog": 0.4, "spec": 0.2, "stands": "five windows"}), "day", 0.06)
	k.push(k.at(_oct(WA, 1, 5.55) - S.pol(0.02, 67.5)))
	k.push(Transform3D(Basis(Vector3.UP, P.face(247.5)), Vector3.ZERO))
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, -0.30, 0.0), Vector3(0, 0.0, 0.22), Vector3(0, 0.0, 0.62)]), 0.10, 5), 0.013, 7, true)
	k.put(P.lantern(k, 0.12, 0.17, 0.42), k.at(Vector3(0, 0.0, 0.62)))
	k.pop()
	k.pop()
	z.lit(z.omni(_oct(WA, 1, 4.86) - S.pol(0.78, 67.5), amber, 1.5, 8.5, {"att": 1.1, "fog": 0.4}), "night", 0.12)
	z.sun("Watch", Vector3(WC.x, LOFT + 1.7, WC.y), 5.0, 10.0, {"reach": 20.0, "soft": 0.06})
	for s in 8:
		var a := _oct(WA + 0.32, s - 1)
		var b := _oct(WA + 0.32, s)
		var w := a.distance_to(b)
		_veil(z, V(a.x, a.z), V(b.x, b.z), 5.0, 17.4, [[w * 0.5, 1.05, 12.46, 1.62]], 0.2)
	co.append([Transform3D(Basis.IDENTITY, Vector3(WC.x, 17.5, WC.y)), Vector3(9.4, 0.2, 9.4)])
	# ---- the roofs: a lantern to every door
	for q: Array in [[Vector3(22.10, 2.88, -8.55), 0.30], [Vector3(-16.02, 2.60, -8.25), 0.16], [Vector3(32.62, 2.50, 7.22), 0.18]]:
		var p: Vector3 = q[0]
		k.put(P.lantern(k, q[1], 0.15, 0.38), k.at(p))
		z.lit(z.omni(p - Vector3(0, float(q[1]) + 0.62, 0), amber, 1.5, 7.5, {"att": 1.2, "fog": 0.3}), "night", 0.0)
	# what the walls give back
	z.bounce(Vector3(-0.4, 4.0, -6.1), Vector3(31.4, 9.0, 26.4), {"energy": 1.2, "prop": 0.6})
	z.bounce(Vector3(WC.x, 8.6, WC.y), Vector3(10.4, 19.0, 10.4), {"energy": 1.1, "prop": 0.55, "more": true, "without": ["hr.strokes"]})
	z.probe(Vector3(0.0, 3.1, -4.8), Vector3(24.6, 7.2, 22.0), {"far": 32.0, "off": Vector3(0.0, -0.8, 0.0)})
	z.probe(Vector3(OC.x, 5.4, OC.y), Vector3(9.6, 10.8, 9.4), {"far": 14.0, "off": Vector3(1.6, -1.0, 1.2)})
	z.probe(Vector3(WC.x, LOFT + 2.2, WC.y), Vector3(8.6, 4.8, 8.6), {"far": 60.0, "off": Vector3(0.9, -0.5, 1.0)})
	z.probe(Vector3(WC.x, 5.6, WC.y), Vector3(8.6, 11.4, 8.6), {"far": 14.0, "off": Vector3(0.9, -3.4, -1.0)})
	z.set_meta("airs", [
		{"box": AABB(Vector3(-15.25, -0.5, -18.7), Vector3(28.4, 18.5, 26.2)), "pane": true, "sun": true, "amb": 0.6, "exp": 1.12, "fog": 1.1},
		{"box": AABB(Vector3(-5.2, -0.5, 7.5), Vector3(10.4, 16.0, 10.4)), "pane": true, "sun": true, "amb": 0.6, "exp": 1.55, "fog": 1.0},
		{"box": AABB(Vector3(WC.x - 4.95, -0.5, WC.y - 5.0), Vector3(10.0, 23.0, 10.0)), "pane": true, "sun": true, "amb": 0.6, "exp": 1.25, "fog": 1.0}])
	z.dust(Vector3(C.x, 3.6, C.y), Vector3(6.0, 3.0, 6.0), 80, Color(1.0, 0.90, 0.76), 0.005)


# ------------------------------------------------------------------ who works here, and what is kept
static func places() -> Array:
	var desk: Array = []
	for a: float in [124.0, 165.0, 207.0]:
		var p := pol(OC, a, 3.12)
		desk.append([snappedf(p.x, 0.01), 0.0, snappedf(p.z, 0.01), a])
	var win: Array = []
	for a: float in [0.0, 135.0]:
		var p := pol(WC, a, WA - 0.52, LOFT)
		win.append([snappedf(p.x, 0.01), LOFT, snappedf(p.z, 0.01), a])
	return [
		{"id": "hou.bench", "room": "hou.hall", "name": "The menders of clocks", "acts": ["WORK"], "work": "repair", "pose": "sit", "h": 0.46, "at": [[5.05, 0.0, 4.80, 180.0], [6.10, 0.0, 4.80, 180.0], [7.20, 0.0, 4.80, 180.0], [8.25, 0.0, 4.80, 180.0]]},
		{"id": "hou.desk", "room": "hou.obs", "name": "The desk under the drawings", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.46, "at": desk},
		{"id": "hou.windows", "room": "hou.watch", "name": "Two of the eight windows", "acts": ["GUARD"], "pose": "sit", "h": 0.46, "at": win},
		{"id": "hou.eastseat", "room": "hou.walk", "name": "The edge of the low roof", "acts": ["REST"], "pose": "sit", "h": 0.47, "at": [[21.74, 0.0, 1.25, 90.0], [21.74, 0.0, 2.35, 90.0], [21.74, 0.0, 4.85, 90.0], [21.74, 0.0, 5.95, 90.0]]},
		{"id": "hou.westseat", "room": "hou.west", "name": "Two benches by the bees", "acts": ["REST"], "pose": "sit", "h": 0.455, "at": [[-20.05, 0.0, -14.6, 0.0], [-21.15, 0.0, -14.6, 0.0], [-27.05, 0.0, -14.6, 0.0], [-28.15, 0.0, -14.6, 0.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "hou.clockwork", "room": "hou.hall", "kind": "drawers", "good": "clockwork", "kg": 60.0, "m3": 0.05, "p": [8.27, 0.78, 5.76], "n": 1},
		{"id": "hou.oil", "room": "hou.hall", "kind": "jar", "good": "lamp_oil", "kg": 26.0, "m3": 0.029, "p": [9.75, 0.0, 5.60], "n": 2},
	]


## (what is outlined for a use or a note that no box can find: the names of what stands in the zone)
const LINES := {"yesterday": ["Days"], "wind": ["Cradle"], "cradle": ["Cradle"], "bowl": ["Bowl_6"], "eye": ["Glass"], "eye2": ["Glass"], "washing": ["Washing"]}
